{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote de systeme de fichiers installable OS/2 FAT32.IFS
                (FAT32, FAT16 et FAT12 avec les noms longs VFAT) de
                OS2-Zero : lecture, ecriture, formatage, verification et
                demarrage du systeme sur une partition FAT32.
}

Library FAT32;

{ Compilation : OS2PC FAT32.PAS FAT32.IFS   (produit FAT32.IFS)

  FAT32.IFS est le pilote de systeme de fichiers (FSD) FAT d'OS2-Zero. Il
  est charge par le noyau OS2KRNL d'apres une ligne IFS= de CONFIG.SYS :

    IFS=C:\FAT32.IFS /CACHE:64 /AUTOCHECK:C

  puis le noyau lui presente chaque volume (partition de type 0Bh ou 0Ch,
  FAT32, ou 01h, 04h, 06h, 0Eh, FAT12 et FAT16, d'un disque dur IDE,
  SATA ou d'une cle USB ; aussi un disque sans table de partitions qui
  commence par un secteur d'amorce FAT) par FS_MOUNT. Le pilote reconnait
  les volumes dont le secteur d'amorce porte un BPB FAT valide (octets
  par secteur, secteurs par cluster, FAT). Un volume reconnu recoit une
  lettre d'unite et les fonctions de fichiers du noyau, donc
  DOSCALLS.DLL, CMD.EXE et tous les programmes, passent alors par les
  points d'entree FS_* de ce pilote.

  Le code FAT vient de Pasdows 95 (projet gladir/Pasdows95 : partie 3b
  de KERNEL/VMM32.PAS, "Disques durs ATA et systemes de fichiers FAT12,
  FAT16 et FAT32 (noms longs VFAT), en lecture et en ecriture", et son
  formatage FAT32 FatFormat ; secteur d'amorce SETUP/BOOT32.ASM), adapte
  a l'interface IFS d'OS2-Zero (service de secteurs FSH_DOVOLIO du noyau
  au lieu des disques ATA de Pasdows, objets fichiers partages, verrous,
  recherches et notifications comme HPFS.IFS et NTFS.IFS).

  Format sur disque (FAT32 de Windows 95 OSR2 et suivants) :
    secteur 0       secteur d'amorce : BPB (octets par secteur,
                    secteurs par cluster, secteurs reserves, nombre de
                    FAT, taille d'une FAT, cluster de la racine, secteur
                    FSInfo, copie du secteur d'amorce au secteur 6),
                    numero de serie, nom de volume, "FAT32   " en +52h,
                    code d'amorcage (voir plus bas) et 55AAh
    secteur 1       FSInfo : clusters libres et prochain cluster libre
                    ("RRaA" en +0, "rrAa" en +1E4h)
    FAT (x2)        une entree de 28 bits par cluster : 0 libre, 2 a
                    0FFFFFF6h cluster suivant, 0FFFFFF7h defectueux,
                    0FFFFFF8h et plus fin de chaine ; l'entree 1 porte
                    le bit 27 "volume ferme proprement"
    donnees         clusters numerotes a partir de 2 ; la racine est une
                    chaine de clusters comme un repertoire ordinaire
  Un repertoire est une suite d'entrees de 32 octets : nom 8.3 (11
  octets), attributs (+0Bh), indicateurs de casse (+0Ch), dates de
  creation (+0Dh a +11h), d'acces (+12h) et de modification (+16h),
  premier cluster (+14h poids fort, +1Ah poids faible) et taille (+1Ch).
  Le nom long (VFAT) precede l'entree 8.3 en entrees d'attribut 0Fh de
  13 caracteres UTF-16 chacune (ordre inverse, somme de controle du nom
  court en +0Dh). Une entree libre commence par E5h, la fin du
  repertoire par 00h. FAT12 et FAT16 ont une racine fixe (apres les FAT)
  et des entrees de FAT de 12 ou 16 bits ; le type est donne par le
  nombre de clusters (moins de 4085 : FAT12, moins de 65525 : FAT16) ou,
  comme Linux, par une taille de FAT de 16 bits nulle (FAT32).

  Les noms longs sont convertis entre UTF-16 et la page de codes 850
  d'OS2-Zero (les caracteres absents deviennent '_') et compares sans
  tenir compte de la casse ; un nom qui n'est pas un nom 8.3 en
  majuscules recoit un nom long et un nom court NOM~N.EXT, comme
  Windows. Un nom qui contient un caractere hors ASCII (lettre
  accentuee) recoit toujours un nom long ; son nom court n'a que des
  caracteres ASCII, les lettres accentuees y perdent leur accent (ete.txt
  -> ETE~1.TXT), comme Windows : le nom court se lit de la meme facon
  quelle que soit la page de codes du systeme qui lit le disque. Un nom
  8.3 ecrit par un autre systeme avec les indicateurs de minuscules de
  Windows NT (octet +0Ch) est mis en minuscules, lettres accentuees
  comprises (table Lower). Les fichiers de 4 Go - 1 octet sont permis par FAT32, mais
  le noyau d'OS2-Zero travaille en 32 bits signes : 2 Go - 1 octet au
  plus. Les volumes de 2 To au plus sont geres.

  Identite des fichiers : un repertoire est designe par son premier
  cluster (la racine : son cluster sous FAT32, 0 sous FAT12/16) ; un
  fichier par la position de son entree 8.3 (10000000h + secteur * 16 +
  numero de l'entree, relativement au debut de la zone des
  repertoires), unique sur les volumes de 56 Go au plus (au-dela, deux
  entrees eloignees de 56 Go peuvent partager une cle : seul le partage
  des fichiers ouverts en serait trouble).

  Antememoire : les secteurs des FAT, des repertoires et des structures
  du volume passent par une antememoire (/CACHE:n Ko, 128 Ko au plus) a
  ecriture differee : chaque point d'entree qui modifie les repertoires
  ecrit les secteurs modifies avant de rendre la main (VolCommit), dans
  l'ordre du disque, les secteurs consecutifs en une seule commande
  (moins de commandes : meilleur debit ; le noyau ne vide plus
  l'antememoire du disque apres chaque ecriture, mais au repos, 2 s apres
  la derniere ecriture, et avant l'arret). Les donnees des fichiers sont lues
  et ecrites directement, par groupes de clusters contigus, sauf les
  petites ecritures (moins de 8 Ko, comme les blocs de 1000 octets de
  COPY) et les secteurs partiels, qui passent par l'antememoire ; FS_WRITE
  les y laisse (avec la FAT) jusqu'a la fermeture, FS_COMMIT, FS_FLUSHBUF
  ou leur remplacement dans l'antememoire. Le bit "volume ferme
  proprement" de la FAT (entree 1) est efface a la premiere modification
  et remis a chaque vidage (FS_FLUSHBUF, FS_COMMIT, FS_SHUTDOWN, derniere
  fermeture d'un fichier) avec les compteurs de FSInfo ; un volume trouve
  mal ferme au montage est verifie et corrige si sa lettre est citee par
  /AUTOCHECK.

  Demarrage sur FAT32 : le formatage ecrit dans le secteur d'amorce un
  code (voir FmBootCode, partie 10) qui, apres le BPB, trouve OS2LDR dans
  la racine (chaine des clusters, noms 8.3), le charge en 2000:0000,
  depose le bloc d'information d'amorcage en 0000:0500 ('OB', unite,
  'FT' en +34h, debut de la partition en +38h, BPB) et lui passe la main ;
  OS2LDR lit alors OS2KRNL et FAT32.IFS dans la racine du volume (il
  sait lire la FAT32), et le noyau monte la partition en C: par ce
  pilote. Un disque installe par INSTALL.EXE demarre aussi par le MBR
  d'OS2-Zero et sa zone d'amorcage (OS2LDR, OS2KRNL, FAT32.IFS), comme
  pour HPFS et NTFS.

  Interface (adaptee a OS2-Zero : toutes les valeurs sont de 32 bits, les
  pointeurs sont des adresses lineaires ; convention _System) : la meme
  que HPFS.IFS (DLL/HPFS.PAS).

  Structures fournies par le noyau
    VPFSI  (volume, 44 octets)
      +0 vpi_vid (numero de serie)  +4 vpi_hDEV  +8 vpi_bsize (512)
      +12 vpi_totsec  +16 vpi_trksec  +20 vpi_nhead
      +24 vpi_text[12] (nom de volume)  +36 vpi_drive (0 = A:)  +40 vpi_unit
    VPFSD  (zone du pilote dans le VPB, 64 octets)
    CDFSI  (repertoire courant, 272 octets)
      +0 cdi_hVPB  +4 cdi_end  +8 cdi_flags  +12 cdi_curdir[260]
    CDFSD  (zone du pilote, 16 octets)
    SFFSI  (fichier ouvert, 64 octets)
      +0 sfi_mode  +4 sfi_hVPB  +8 sfi_ctime  +12 sfi_atime  +16 sfi_mtime
      (dates et heures DOS : date shl 16 or heure)  +20 sfi_size
      +24 sfi_position  +28 sfi_UID  +32 sfi_PID  +36 sfi_PDB
      +40 sfi_selfsfn  +44 sfi_tstamp  +48 sfi_type  +52 sfi_DOSattr
    SFFSD  (zone du pilote, 32 octets)
    FSFSI  (recherche, 8 octets) : +0 fsi_hVPB
    FSFSD  (zone du pilote, 32 octets)
  Le hVPB d'un volume est le numero de son unite (3 = D:).

  Services du noyau utilises (exportations du noyau, stdcall)
    FSH_DOVOLIO(Op, fAllowed, hVPB, pData, pcSec, iSec)
      lecture (Op = 0) ou ecriture (Op = 1) de secteurs du volume
    GetLocalTime, GetProcessHeap, HeapAlloc, HeapFree

  Points d'entree (43, exportes par nom) :
    FS_ALLOCATEPAGESPACE FS_ATTACH FS_ATTRIBUTE (donnee) FS_CANCELLOCKREQUEST
    FS_CHDIR FS_CHGFILEPTR FS_CLOSE FS_COMMIT FS_COPY FS_DELETE
    FS_DOPAGEIO FS_EXIT FS_FILEATTRIBUTE FS_FILEINFO FS_FILEIO
    FS_FILELOCKS FS_FINDCLOSE FS_FINDFIRST FS_FINDFROMNAME FS_FINDNEXT
    FS_FINDNOTIFYCLOSE FS_FINDNOTIFYFIRST FS_FINDNOTIFYNEXT FS_FLUSHBUF
    FS_FSCTL FS_FSINFO FS_INIT FS_IOCTL FS_MKDIR FS_MOUNT FS_MOVE
    FS_NAME (donnee) FS_NEWSIZE FS_NMPIPE FS_OPENCREATE FS_OPENPAGEFILE
    FS_PATHINFO FS_PROCESSNAME FS_READ FS_RMDIR FS_SETSWAP FS_SHUTDOWN
    FS_WRITE
  Le detail des parametres de chacun est donne avec sa fonction
  (partie 13). Fonctions privees de FS_FSCTL : 8000h formater un volume
  (FAT32, ou FAT16 s'il est trop petit pour FAT32), 8001h verifier un
  volume (comme CHKDSK), 8002h statistiques (memes numeros que HPFS.IFS
  et NTFS.IFS : le noyau les emploie pour formater (MountBlk, KrnDiskCtl
  11) et pour /AUTOCHECK), 8003h ecrire le code d'amorcage FAT32 dans le
  secteur d'amorce d'un volume (comme SYS : pParm = hVPB, debut de la
  partition sur le disque).

  Organisation :
    Partie 1  - Constantes, types et variables
    Partie 2  - Services du noyau
    Partie 3  - Utilitaires (memoire, chaines, dates, noms, UTF-16)
    Partie 4  - Volumes et antememoire des secteurs
    Partie 5  - FAT : table d'allocation et chaines de clusters
    Partie 6  - Repertoires et noms longs (VFAT)
    Partie 7  - Montage, etat du volume et vidage
    Partie 8  - Creation, suppression, renommage et informations
    Partie 9  - Chemins
    Partie 10 - Formatage, code d'amorcage et verification
    Partie 11 - Objets fichiers, verrous et notifications
    Partie 12 - Lecture et ecriture des donnees
    Partie 13 - Points d'entree FS_*
    Exportations et initialisation }

{$R-,S-,I-}
{$IMAGEBASE $00800000}

{ ==================================================================== }
{ Partie 1 - Constantes, types et variables                            }
{ ==================================================================== }

Const
  { donnees exportees : nom du systeme de fichiers et attributs du pilote
    (FSA_LVL7 : FAT32 est local, sans verrou de serveur) }
  FS_NAME      = 'FAT32';
  FS_ATTRIBUTE = 8;

  NO_ERROR                = 0;
  ERROR_INVALID_FUNCTION  = 1;
  ERROR_FILE_NOT_FOUND    = 2;
  ERROR_PATH_NOT_FOUND    = 3;
  ERROR_TOO_MANY_OPEN_FILES = 4;
  ERROR_ACCESS_DENIED     = 5;
  ERROR_INVALID_HANDLE    = 6;
  ERROR_NOT_ENOUGH_MEMORY = 8;
  ERROR_INVALID_ACCESS    = 12;
  ERROR_INVALID_DATA      = 13;
  ERROR_INVALID_DRIVE     = 15;
  ERROR_CURRENT_DIRECTORY = 16;
  ERROR_NOT_SAME_DEVICE   = 17;
  ERROR_NO_MORE_FILES     = 18;
  ERROR_WRITE_PROTECT     = 19;
  ERROR_NOT_READY         = 21;
  ERROR_NOT_DOS_DISK      = 26;
  ERROR_SECTOR_NOT_FOUND  = 27;
  ERROR_WRITE_FAULT       = 29;
  ERROR_READ_FAULT        = 30;
  ERROR_SHARING_VIOLATION = 32;
  ERROR_LOCK_VIOLATION    = 33;
  ERROR_NOT_SUPPORTED     = 50;
  ERROR_FILE_EXISTS       = 80;
  ERROR_CANNOT_MAKE       = 82;
  ERROR_INVALID_PARAMETER = 87;
  ERROR_BUFFER_OVERFLOW   = 111;
  ERROR_DISK_FULL         = 112;
  ERROR_INVALID_CATEGORY  = 117;
  ERROR_INVALID_NAME      = 123;
  ERROR_INVALID_LEVEL     = 124;
  ERROR_NEGATIVE_SEEK     = 131;
  ERROR_DIR_NOT_EMPTY     = 145;
  ERROR_PATH_BUSY         = 148;
  ERROR_FILENAME_EXCED_RANGE = 206;
  ERROR_CANNOT_COPY       = 266;
  ERROR_DIRECTORY         = 267;
  ERROR_EAS_NOT_SUPPORTED = 282;
  ERROR_TIMEOUT           = 640;

  { attributs DOS }
  ATTR_READONLY  = $01;
  ATTR_HIDDEN    = $02;
  ATTR_SYSTEM    = $04;
  ATTR_LABEL     = $08;
  ATTR_DIRECTORY = $10;
  ATTR_ARCHIVE   = $20;
  ATTR_LFN       = $0F;

  { FSH_DOVOLIO }
  DVIO_OPREAD    = 0;
  DVIO_OPWRITE   = 1;

  FAT_EOC    = $0FFFFFFF;   { fin de chaine (valeur normalisee) }
  FAT_BAD    = $0FFFFFF7;   { cluster defectueux }
  KEY_BASE   = $10000000;   { cles des fichiers (au-dela des clusters) }

  MaxVol   = 8;
  CacheMax = 256;           { antememoire : 256 secteurs au plus }
  MaxObj   = 32;            { fichiers ouverts (objets) }
  MaxOpen  = 64;            { ouvertures (SFT) }
  MaxFind  = 32;
  MaxLock  = 64;
  MaxNote  = 8;
  MaxLog   = 64;
  IoMax    = 128;           { secteurs par transfert direct }

  { page de codes 850 -> UNICODE (caracteres 128 a 255) }
  Cp850Hi : Array[0..127] Of Word = (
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

Type
  PLong = ^LongInt;
  PWord = ^Word;
  PByte = ^Byte;

  TVol = Record
    Used     : Boolean;
    Mounted  : Boolean;     { FAT reconnue (sinon : acceptee pour formatage) }
    HVpb     : LongInt;
    TotSec   : LongInt;     { secteurs de la partition (noyau) }
    Drive    : LongInt;
    PVpfsi   : LongInt;
    Serial   : LongInt;
    Dirty    : Boolean;     { modifie depuis le dernier vidage }
    WasDirty : Boolean;     { volume mal ferme au montage (FAT[1]) }
    RO       : Boolean;     { lecture seule (FAT active unique, ...) }
    FatType  : LongInt;     { 12, 16 ou 32 }
    Spc      : LongInt;     { secteurs par cluster }
    Cb       : LongInt;     { octets par cluster }
    CbShift  : LongInt;     { log2(Cb) }
    Rsvd     : LongInt;     { secteurs reserves (debut de la 1re FAT) }
    NFats    : LongInt;
    FatSz    : LongInt;     { secteurs par FAT }
    ActFat   : LongInt;     { FAT active (-1 : toutes, en miroir) }
    RootSec  : LongInt;     { racine fixe (FAT12/16) }
    RootCnt  : LongInt;     { entrees de la racine fixe }
    DataSec  : LongInt;     { premier secteur du cluster 2 }
    VolSec   : LongInt;     { secteurs du volume (BPB) }
    NClus    : LongInt;     { clusters de donnees }
    Root     : LongInt;     { repertoire racine : cluster (FAT32) ou 0 }
    FsInfo   : LongInt;     { secteur FSInfo (0 : aucun) }
    FreeClus : LongInt;
    NextFree : LongInt;
    Lbl      : String[11];
    KeyBase  : LongInt;     { premier secteur des repertoires (cles) }
    FsiDirty : Boolean;     { compteurs de FSInfo a ecrire }
  End;

  { fichier ouvert, partage par les ouvertures d'une meme entree }
  TObj = Record
    Used     : Boolean;
    Vol      : LongInt;
    Rec      : LongInt;     { cle de l'entree 8.3 }
    Dir      : LongInt;     { repertoire parent (cluster) }
    Idx      : LongInt;     { numero de l'entree 8.3 dans Dir }
    NEnt     : LongInt;     { entrees du nom (nom long + 8.3) }
    Name     : String;      { nom exact (page de codes 850) }
    Clus     : LongInt;     { premier cluster (0 : fichier vide) }
    Size     : LongInt;
    Attr     : LongInt;
    CTime, ATime, MTime : LongInt;   { secondes depuis 1970 }
    Refs     : LongInt;
    Dirty    : Boolean;
    Swap     : Boolean;
    CIdx     : LongInt;     { dernier cluster atteint : rang et numero }
    CClus    : LongInt;
  End;

  TOpen = Record
    Used     : Boolean;
    Obj      : LongInt;
    Mode     : LongInt;
    Sffsi    : LongInt;
    Pid      : LongInt;
  End;

  TFind = Record
    Used     : Boolean;
    Vol      : LongInt;
    Dir      : LongInt;
    Parent   : LongInt;
    Mask     : String;
    Attr     : LongInt;
    Dots     : LongInt;     { 0 : rendre ".", 1 : "..", 2 : entrees, 3 fini, 4 nom exact }
    Pid      : LongInt;
    FPos     : LongInt;     { entrees rendues }
    Idx      : LongInt;     { prochaine entree du repertoire }
  End;

  TLock = Record
    Used     : Boolean;
    Obj      : LongInt;
    Owner    : LongInt;     { adresse du SFFSI de l'ouverture }
    Pid      : LongInt;
    Ofs, Len : LongInt;
    Shared   : Boolean;
  End;

  TNote = Record
    Used     : Boolean;
    Vol      : LongInt;
    Dir      : LongInt;
    Mask     : String;
    Attr     : LongInt;
    Seen     : LongInt;     { position dans le journal }
    Pid      : LongInt;
  End;

  TLogRec = Record
    Vol      : LongInt;
    Dir      : LongInt;
    Action   : LongInt;     { 1 cree, 2 supprime, 3 modifie }
    Name     : String;
  End;

Var
  Vols      : Array[0..MaxVol - 1] Of TVol;
  Objs      : Array[0..MaxObj - 1] Of TObj;
  Opens     : Array[0..MaxOpen - 1] Of TOpen;
  Finds     : Array[0..MaxFind - 1] Of TFind;
  Locks     : Array[0..MaxLock - 1] Of TLock;
  Notes     : Array[0..MaxNote - 1] Of TNote;
  ChgLog    : Array[0..MaxLog - 1] Of TLogRec;
  LogCount  : LongInt;

  { antememoire des secteurs de structure (ecriture differee) }
  CacheN    : LongInt;
  CacheVol  : Array[0..CacheMax - 1] Of LongInt;
  CacheSec  : Array[0..CacheMax - 1] Of LongInt;
  CacheAge  : Array[0..CacheMax - 1] Of LongInt;
  CacheMod  : Array[0..CacheMax - 1] Of Boolean;
  CacheData : LongInt;                 { CacheMax * 512 octets (tas) }
  CacheTick : LongInt;
  CacheHits, CacheMiss : LongInt;
  IoErr     : LongInt;                 { premiere erreur d'E/S de l'operation }

  { entree de repertoire trouvee (DirNext, Lookup, DirCreate) }
  DeRecV    : LongInt;                 { cle (fichier) ou cluster (repertoire) }
  DeNm      : String;                  { nom long, sinon nom court }
  DeShort   : String;                  { nom court (NOM.EXT) }
  DeAt      : LongInt;
  DeSz      : LongInt;
  DeCl      : LongInt;                 { premier cluster }
  DeCT, DeAcc, DeMT : LongInt;          { dates (secondes depuis 1970) }
  DeDir     : LongInt;                 { repertoire qui contient l'entree }
  DeIdx     : LongInt;                 { numero de l'entree 8.3 }
  DeNE      : LongInt;                 { entrees du nom (nom long + 8.3) }
  LfnW      : Array[0..279] Of Word;   { nom long en cours de lecture }
  KeyName   : String;                  { nom cherche (Lookup) }

  { parcours de repertoire : dernier cluster atteint }
  DcVol, DcDir, DcK, DcClus : LongInt;

  { tampons de travail }
  IoBuf     : Array[0..511] Of Byte;   { secteur partiel des donnees }
  SecBuf    : Array[0..511] Of Byte;
  ZeroBuf   : Array[0..4095] Of Byte;
  BigBuf    : Array[0..4095] Of Byte;  { copie de fichiers }
  TimeBuf   : Array[0..7] Of Word;
  FmBuf     : LongInt;                 { 32 Ko (formatage, verification) }
  WbBuf     : Array[0..32767] Of Byte; { vidage : secteurs consecutifs }

  { analyse d'un chemin }
  PComp     : Array[0..31] Of String;
  NComp     : LongInt;
  WDir      : LongInt;                 { repertoire parent du dernier composant }
  WFound    : Boolean;                 { dernier composant trouve (De*) }
  WIsRoot   : Boolean;

  Upper     : Array[0..255] Of Byte;   { majuscules (page de codes 850) }
  Lower     : Array[0..255] Of Byte;   { minuscules (inverse de Upper) }
  InitDone  : Boolean;
  OptCache  : LongInt;
  OptAuto   : String;
  ChkErrors, ChkLost, ChkDirs, ChkFiles, ChkRecs, ChkUsed : LongInt;
  ShutDown  : Boolean;
  LastErr   : LongInt;
  ProcName  : String;

{ ==================================================================== }
{ Partie 2 - Services du noyau                                         }
{ ==================================================================== }
{ Les fonctions de la couche de base du noyau sont stdcall ; FSH_DOVOLIO
  est le service d'entree/sortie de volume offert aux pilotes IFS. }

Function FSH_DoVolIO(Op, Allowed, HVpb, PData, PcSec, ISec : LongInt) : LongInt; External 'DOSCALLS' Name 'FSH_DOVOLIO';
Function KGetLocalTime(P : LongInt) : LongInt; External 'DOSCALLS' Name 'GetLocalTime';
Function KGetProcessHeap : LongInt; External 'DOSCALLS' Name 'GetProcessHeap';
Function KHeapAlloc(H, Flags, Size : LongInt) : LongInt; External 'DOSCALLS' Name 'HeapAlloc';
Function KHeapFree(H, Flags, P : LongInt) : LongInt; External 'DOSCALLS' Name 'HeapFree';
Function KGetCurrentProcessId : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';

{ ==================================================================== }
{ Partie 3 - Utilitaires                                               }
{ ==================================================================== }
{ Le code FAT de Pasdows accede a la memoire par Mem[0:A], MemW[0:A] et
  MemL[0:A] : OS2PC ne les traduit en acces directs aux adresses
  lineaires que dans le noyau ; dans une DLL, ils sont remplaces par
  RdB/RdW/RdL (lecture) et WrB/WrW/WrL (ecriture). }

Function RdL(A : LongInt) : LongInt;
Var P : PLong;
Begin
  P := Pointer(A);
  RdL := P^;
End;

Procedure WrL(A, V : LongInt);
Var P : PLong;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  P^ := V;
End;

Function RdW(A : LongInt) : LongInt;
Var P : PWord;
Begin
  P := Pointer(A);
  RdW := P^;
End;

Procedure WrW(A, V : LongInt);
Var P : PWord;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  P^ := V And $FFFF;
End;

Function RdB(A : LongInt) : LongInt;
Var P : PByte;
Begin
  P := Pointer(A);
  RdB := P^;
End;

Procedure WrB(A, V : LongInt);
Var P : PByte;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  P^ := V And $FF;
End;

Procedure MoveMem(Src, Dst, N : LongInt);
Var PS, PD : PByte;
Begin
  If (N <= 0) Or (Src = 0) Or (Dst = 0) Then Exit;
  PS := Pointer(Src);
  PD := Pointer(Dst);
  Move(PS^, PD^, N);
End;

Procedure FillMem(Dst, N, V : LongInt);
Var PD : PByte;
Begin
  If (N <= 0) Or (Dst = 0) Then Exit;
  PD := Pointer(Dst);
  FillChar(PD^, N, V);
End;

{ Memoire du tas partage du noyau (tas 2 : jamais liberee a la fin d'un
  processus, le pilote sert tous les processus) ; mise a zero }
Function HAlloc(Size : LongInt) : LongInt;
Begin
  If Size < 16 Then Size := 16;
  HAlloc := KHeapAlloc(2, 8, Size);
End;

Procedure HFree(A : LongInt);
Begin
  If A <> 0 Then KHeapFree(2, 0, A);
End;

{ Chaine ASCIIZ -> chaine Pascal (255 caracteres au plus) }
Function GetStr(A : LongInt) : String;
Var S : String; N, C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    N := 0;
    C := RdB(A);
    While (C <> 0) And (N < 255) Do
    Begin
      S := S + Chr(C);
      Inc(N);
      C := RdB(A + N);
    End;
  End;
  GetStr := S;
End;

{ Chaine Pascal -> ASCIIZ en A (Max octets au plus, zero compris) }
Procedure PutStr(A : LongInt; S : String; Max : LongInt);
Var I, L : LongInt;
Begin
  If (A = 0) Or (Max <= 0) Then Exit;
  L := Length(S);
  If L > Max - 1 Then L := Max - 1;
  For I := 1 To L Do WrB(A + I - 1, Ord(S[I]));
  WrB(A + L, 0);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Min(A, B : LongInt) : LongInt;
Begin
  If A < B Then Min := A Else Min := B;
End;

Function Max(A, B : LongInt) : LongInt;
Begin
  If A > B Then Max := A Else Max := B;
End;

{ Table des majuscules : ASCII et page de codes 850 }
Procedure InitUpper;
Var I : LongInt;
Begin
  For I := 0 To 255 Do Upper[I] := I;
  For I := 97 To 122 Do Upper[I] := I - 32;
  Upper[129] := 154; Upper[130] := 144; Upper[131] := 182; Upper[132] := 142;
  Upper[133] := 183; Upper[134] := 143; Upper[135] := 128; Upper[136] := 210;
  Upper[137] := 211; Upper[138] := 212; Upper[139] := 216; Upper[140] := 215;
  Upper[141] := 222; Upper[145] := 146; Upper[147] := 226; Upper[148] := 153;
  Upper[149] := 227; Upper[150] := 234; Upper[151] := 235; Upper[155] := 157;
  Upper[160] := 181; Upper[161] := 214; Upper[162] := 224; Upper[163] := 233;
  Upper[164] := 165; Upper[198] := 199; Upper[208] := 209; Upper[213] := 73;
  Upper[228] := 229; Upper[231] := 232; Upper[236] := 237;
  { minuscules : inverse de Upper (lettres accentuees comprises) }
  For I := 0 To 255 Do Lower[I] := I;
  For I := 0 To 255 Do
    If (Upper[I] <> I) And (I <> 213) Then Lower[Upper[I]] := I;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := Chr(Upper[Ord(S[I])]);
  UpStr := S;
End;

{ --- page de codes 850 <-> UTF-16 --- }

Function C2U(C : LongInt) : LongInt;
Begin
  C := C And $FF;
  If C < 128 Then C2U := C Else C2U := Cp850Hi[C - 128];
End;

Function U2C(W : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  If W < 128 Then R := W
  Else
  Begin
    R := 95;                                     { '_' }
    For K := 0 To 127 Do
      If Cp850Hi[K] = W Then R := K + 128;
  End;
  U2C := R;
End;

{ --- dates : secondes depuis le 1er janvier 1970 (heure locale) --- }

Function DaysFrom(Y, M, D : LongInt) : LongInt;
Var A, Era, Yoe, Doy, Doe : LongInt;
Begin
  { algorithme "days from civil" (calendrier gregorien) }
  If M <= 2 Then Y := Y - 1;
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then A := M - 3 Else A := M + 9;
  Doy := (153 * A + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFrom := Era * 146097 + Doe - 719468;
End;

{ Secondes depuis 1970 -> date et heure DOS (date shl 16 or heure) }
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
  If Dt = 0 Then
  Begin
    DosToUnix := 0;
    Exit;
  End;
  Y := 1980 + (Dt Shr 9);
  M := (Dt Shr 5) And 15;
  D := Dt And 31;
  If (M < 1) Or (M > 12) Then M := 1;
  If D < 1 Then D := 1;
  DosToUnix := DaysFrom(Y, M, D) * 86400 + (Tm Shr 11) * 3600 + ((Tm Shr 5) And 63) * 60 +
               (Tm And 31) * 2;
End;

Function NowUnix : LongInt;
Begin
  KGetLocalTime(LongInt(@TimeBuf));
  NowUnix := DaysFrom(TimeBuf[0], TimeBuf[1], TimeBuf[3]) * 86400 +
             TimeBuf[4] * 3600 + TimeBuf[5] * 60 + TimeBuf[6];
End;

{ --- noms de fichiers --- }

{ Nom valide pour un nom long VFAT : 1 a 255 caracteres, sans < > | " /
  \ : * ? ni caractere de controle ; rend un code d'erreur }
Function CheckName(S : String) : LongInt;
Var I, C, R : LongInt;
Begin
  R := NO_ERROR;
  If (Length(S) = 0) Or (S = '.') Or (S = '..') Then R := ERROR_INVALID_NAME
  Else
    For I := 1 To Length(S) Do
    Begin
      C := Ord(S[I]);
      If (C < 32) Or (C = 34) Or (C = 42) Or (C = 47) Or (C = 58) Or (C = 60) Or
         (C = 62) Or (C = 63) Or (C = 92) Or (C = 124) Then R := ERROR_INVALID_NAME;
    End;
  CheckName := R;
End;

{ Comparaison avec un masque * et ? (sans tenir compte de la casse), selon
  les regles d'OS/2 : "*" et "*.*" acceptent tout ; "NOM.*" accepte aussi
  "NOM" ; un masque termine par un point ("*.", "A*.") ne designe que les
  noms sans extension (sans point) ; "?" accepte aussi l'absence de
  caractere en fin de nom ou devant le point du nom (A?.TXT : A.TXT) }
Function Glob(S, P : String) : Boolean;
Var I, J, StarI, StarJ : LongInt; R, Done : Boolean;
Begin
  I := 1; J := 1; StarI := 0; StarJ := 0;
  R := True; Done := False;
  While (I <= Length(S)) And Not Done Do
  Begin
    If (J < Length(P)) And (P[J] = '?') And (S[I] = '.') And
       ((P[J + 1] = '.') Or (P[J + 1] = '?')) Then
      Inc(J)                       { "?" sans caractere devant le point }
    Else If (J <= Length(P)) And ((P[J] = '?') Or (P[J] = S[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(P)) And (P[J] = '*') Then
    Begin
      StarJ := J; StarI := I; Inc(J);
    End
    Else If StarJ > 0 Then
    Begin
      J := StarJ + 1; Inc(StarI); I := StarI;
    End
    Else
    Begin
      R := False;
      Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(P)) And ((P[J] = '*') Or (P[J] = '?')) Do Inc(J);
    R := J > Length(P);
  End;
  Glob := R;
End;

Function MatchMask(Name, Mask : String) : Boolean;
Var N, M : String; R : Boolean;
Begin
  N := UpStr(Name); M := UpStr(Mask);
  If (M = '*.*') Or (M = '*') Or (M = '') Then R := True
  Else If (Length(M) > 1) And (M[Length(M)] = '.') And (N <> '.') And (N <> '..') Then
  Begin
    { "*.", "A*." : noms sans extension (OS/2 et DOS) }
    While (M <> '') And (M[Length(M)] = '.') Do Delete(M, Length(M), 1);
    R := (M <> '') And (Pos('.', N) = 0) And Glob(N, M);
  End
  Else
  Begin
    R := Glob(N, M);
    If (Not R) And (Length(M) > 2) And (Copy(M, Length(M) - 1, 2) = '.*') And (Pos('.', N) = 0) Then
      R := Glob(N, Copy(M, 1, Length(M) - 2));
  End;
  MatchMask := R;
End;

Function HasWild(S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0);
End;

{ ==================================================================== }
{ Partie 4 - Volumes et antememoire des secteurs                       }
{ ==================================================================== }
{ Les secteurs des structures (secteur d'amorce, FSInfo, FAT,
  repertoires) passent par une antememoire a ecriture differee : SecGet
  rend l'adresse d'une copie en memoire (valable jusqu'au prochain acces
  a l'antememoire), SecMark la marque modifiee et VolCommit ecrit les
  secteurs modifies d'un volume. Les donnees des fichiers sont lues et
  ecrites directement (DevIO) ; une ecriture directe met a jour les
  copies en antememoire. }

Function FindVol(HVpb : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To MaxVol - 1 Do
    If Vols[I].Used And (Vols[I].HVpb = HVpb) Then R := I;
  FindVol := R;
End;

{ Volume FAT monte (sinon -1) }
Function MVol(HVpb : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := FindVol(HVpb);
  If V >= 0 Then
    If Not Vols[V].Mounted Then V := -1;
  MVol := V;
End;

{ Entree/sortie physique par le noyau }
Function DevIO(V, Op, Sec, N, Addr : LongInt) : LongInt;
Var Cnt, R : LongInt;
Begin
  If (Sec < 0) Or (N <= 0) Or (Sec + N > Vols[V].TotSec) Then
    R := ERROR_SECTOR_NOT_FOUND
  Else
  Begin
    Cnt := N;
    R := FSH_DoVolIO(Op, 0, Vols[V].HVpb, Addr, LongInt(@Cnt), Sec);
    If (R = NO_ERROR) And (Cnt <> N) Then
    Begin
      If Op = DVIO_OPWRITE Then R := ERROR_WRITE_FAULT Else R := ERROR_READ_FAULT;
    End;
  End;
  If (R <> NO_ERROR) And (IoErr = NO_ERROR) Then IoErr := R;
  DevIO := R;
End;

Function CacheFind(V, Sec : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  I := 0;
  While (I < CacheN) And (R < 0) Do
  Begin
    If (CacheVol[I] = V) And (CacheSec[I] = Sec) Then R := I;
    Inc(I);
  End;
  CacheFind := R;
End;

Procedure MarkDirty(V : LongInt); Forward;

{ Ecrire la copie I de l'antememoire si elle est modifiee }
Procedure CacheWrite(I : LongInt);
Begin
  If (I < 0) Or (I >= CacheN) Then Exit;
  If CacheMod[I] And (CacheVol[I] >= 0) Then
  Begin
    DevIO(CacheVol[I], DVIO_OPWRITE, CacheSec[I], 1, CacheData + I * 512);
    CacheMod[I] := False;
  End;
End;

{ Ecrire les secteurs modifies du volume V, dans l'ordre du disque ;
  rend la premiere erreur d'E/S }
Function VolCommit(V : LongInt) : LongInt;
Var I, Best, BestSec, N, C : LongInt; Done : Boolean;
Begin
  Done := False;
  While Not Done Do
  Begin
    Best := -1; BestSec := 0;
    For I := 0 To CacheN - 1 Do
      If CacheMod[I] And (CacheVol[I] = V) Then
        If (Best < 0) Or (CacheSec[I] < BestSec) Then
        Begin
          Best := I;
          BestSec := CacheSec[I];
        End;
    If Best < 0 Then Done := True
    Else
    Begin
      { les secteurs modifies qui suivent sont ecrits avec lui en une
        seule commande (moins de commandes au disque) }
      MoveMem(CacheData + Best * 512, LongInt(@WbBuf), 512);
      CacheMod[Best] := False;
      N := 1;
      C := CacheFind(V, BestSec + 1);
      While (N < 64) And (C >= 0) Do
      Begin
        If Not CacheMod[C] Then C := -1
        Else
        Begin
          MoveMem(CacheData + C * 512, LongInt(@WbBuf) + N * 512, 512);
          CacheMod[C] := False;
          Inc(N);
          C := CacheFind(V, BestSec + N);
        End;
      End;
      DevIO(V, DVIO_OPWRITE, BestSec, N, LongInt(@WbBuf));
    End;
  End;
  VolCommit := IoErr;
End;

{ Place C de l'antememoire reprise : si elle est modifiee, tout le
  volume est vide (en groupes de secteurs consecutifs) }
Procedure CacheEvict(C : LongInt);
Begin
  If (C < 0) Or (C >= CacheN) Then Exit;
  If CacheMod[C] And (CacheVol[C] >= 0) Then VolCommit(CacheVol[C]);
End;

Procedure CacheDropVol(V : LongInt);
Var I : LongInt;
Begin
  For I := 0 To CacheMax - 1 Do
    If CacheVol[I] = V Then
    Begin
      CacheVol[I] := -1;
      CacheMod[I] := False;
    End;
  If DcVol = V Then DcVol := -1;
End;

{ Oublier les copies des secteurs Sec..Sec+N-1 (clusters liberes : une
  copie modifiee ne doit pas ecraser plus tard les donnees d'un fichier) }
Procedure CacheDropRange(V, Sec, N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To CacheN - 1 Do
    If (CacheVol[I] = V) And (CacheSec[I] >= Sec) And (CacheSec[I] < Sec + N) Then
    Begin
      CacheVol[I] := -1;
      CacheMod[I] := False;
    End;
End;

Function CacheVictim : LongInt;
Var I, R, Best : LongInt;
Begin
  R := 0; Best := 2147483647;
  For I := 0 To CacheN - 1 Do
  Begin
    If CacheVol[I] < 0 Then
    Begin
      If Best > -1 Then
      Begin
        R := I;
        Best := -1;
      End;
    End
    Else If (Best >= 0) And (CacheAge[I] < Best) Then
    Begin
      R := I;
      Best := CacheAge[I];
    End;
  End;
  CacheVictim := R;
End;

{ Adresse de la copie en memoire du secteur Sec du volume V ; en cas
  d'erreur de lecture, un secteur de zeros (IoErr est pose) }
Function SecGet(V, Sec : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := CacheFind(V, Sec);
  If C < 0 Then
  Begin
    Inc(CacheMiss);
    C := CacheVictim;
    CacheEvict(C);
    CacheVol[C] := -1;
    CacheMod[C] := False;
    If DevIO(V, DVIO_OPREAD, Sec, 1, CacheData + C * 512) <> NO_ERROR Then
    Begin
      FillMem(LongInt(@SecBuf), 512, 0);
      SecGet := LongInt(@SecBuf);
      Exit;
    End;
    CacheVol[C] := V;
    CacheSec[C] := Sec;
  End
  Else
    Inc(CacheHits);
  Inc(CacheTick);
  CacheAge[C] := CacheTick;
  SecGet := CacheData + C * 512;
End;

{ Secteur Sec du volume V entierement reecrit : copie sans lecture }
Function SecNew(V, Sec : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := CacheFind(V, Sec);
  If C < 0 Then
  Begin
    C := CacheVictim;
    CacheEvict(C);
    CacheVol[C] := V;
    CacheSec[C] := Sec;
  End;
  Inc(CacheTick);
  CacheAge[C] := CacheTick;
  FillMem(CacheData + C * 512, 512, 0);
  CacheMod[C] := True;
  MarkDirty(V);
  SecNew := CacheData + C * 512;
End;

{ Le secteur Sec (deja obtenu par SecGet) est modifie }
Procedure SecMark(V, Sec : LongInt);
Var C : LongInt;
Begin
  C := CacheFind(V, Sec);
  If C >= 0 Then
  Begin
    CacheMod[C] := True;
    MarkDirty(V);
  End;
End;

{ E/S directe de N secteurs (donnees des fichiers) ; une ecriture met a
  jour les copies en antememoire, une lecture rend les copies modifiees }
Function DataIO(V, Sec, N, Addr : LongInt; Wr : Boolean) : LongInt;
Var I, C, R, K : LongInt;
Begin
  R := NO_ERROR;
  K := 0;
  While (R = NO_ERROR) And (K < N) Do
  Begin
    C := Min(N - K, IoMax);
    If Wr Then
    Begin
      MarkDirty(V);
      R := DevIO(V, DVIO_OPWRITE, Sec + K, C, Addr + K * 512);
    End
    Else R := DevIO(V, DVIO_OPREAD, Sec + K, C, Addr + K * 512);
    K := K + C;
  End;
  If R = NO_ERROR Then
    For I := 0 To CacheN - 1 Do
      If (CacheVol[I] = V) And (CacheSec[I] >= Sec) And (CacheSec[I] < Sec + N) Then
      Begin
        If Wr Then
        Begin
          MoveMem(Addr + (CacheSec[I] - Sec) * 512, CacheData + I * 512, 512);
          CacheMod[I] := False;
        End
        Else If CacheMod[I] Then MoveMem(CacheData + I * 512, Addr + (CacheSec[I] - Sec) * 512, 512);
      End;
  DataIO := R;
End;

{ ==================================================================== }
{ Partie 5 - FAT : table d'allocation et chaines de clusters           }
{ ==================================================================== }
{ (Pasdows 95, VMM32.PAS : FatGet, FatSet, FatAlloc, FatFreeChain) Les
  entrees de 12 bits (FAT12) peuvent chevaucher deux secteurs : elles
  sont lues et ecrites octet par octet. Les ecritures vont dans toutes
  les FAT (miroir), ou dans la seule FAT active quand le BPB le dit. }

Function ClusOk(V, C : LongInt) : Boolean;
Begin
  ClusOk := (C >= 2) And (C < Vols[V].NClus + 2);
End;

Function ClusSec(V, C : LongInt) : LongInt;
Begin
  ClusSec := Vols[V].DataSec + (C - 2) * Vols[V].Spc;
End;

Function FatByte(V, F, Off : LongInt) : LongInt;
Begin
  FatByte := RdB(SecGet(V, Vols[V].Rsvd + F * Vols[V].FatSz + Off Div 512) + Off Mod 512);
End;

Procedure FatPutByte(V, F, Off, B : LongInt);
Var S : LongInt;
Begin
  S := Vols[V].Rsvd + F * Vols[V].FatSz + Off Div 512;
  WrB(SecGet(V, S) + Off Mod 512, B);
  SecMark(V, S);
End;

{ Entree C de la FAT (FAT_EOC pour une fin de chaine, FAT_BAD pour un
  cluster defectueux) }
Function FatGet(V, C : LongInt) : LongInt;
Var F, Off, R, A : LongInt;
Begin
  F := Vols[V].ActFat;
  If F < 0 Then F := 0;
  Case Vols[V].FatType Of
    32 :
      Begin
        Off := C * 4;
        A := SecGet(V, Vols[V].Rsvd + F * Vols[V].FatSz + Off Div 512);
        R := RdL(A + Off Mod 512) And $0FFFFFFF;
        If R >= $0FFFFFF8 Then R := FAT_EOC;
      End;
    16 :
      Begin
        Off := C * 2;
        A := SecGet(V, Vols[V].Rsvd + F * Vols[V].FatSz + Off Div 512);
        R := RdW(A + Off Mod 512);
        If R >= $FFF8 Then R := FAT_EOC
        Else If R = $FFF7 Then R := FAT_BAD;
      End;
  Else
    Off := C + C Div 2;
    R := FatByte(V, F, Off) Or (FatByte(V, F, Off + 1) Shl 8);
    If (C And 1) <> 0 Then R := R Shr 4 Else R := R And $FFF;
    If R >= $FF8 Then R := FAT_EOC
    Else If R = $FF7 Then R := FAT_BAD;
  End;
  FatGet := R;
End;

Procedure FatSet(V, C, Val : LongInt);
Var F, Off, A, S, Old : LongInt;
Begin
  If Not ClusOk(V, C) Then Exit;
  For F := 0 To Vols[V].NFats - 1 Do
    If (Vols[V].ActFat < 0) Or (F = Vols[V].ActFat) Then
      Case Vols[V].FatType Of
        32 :
          Begin
            Off := C * 4;
            S := Vols[V].Rsvd + F * Vols[V].FatSz + Off Div 512;
            A := SecGet(V, S) + Off Mod 512;
            WrL(A, (RdL(A) And LongInt($F0000000)) Or (Val And $0FFFFFFF));
            SecMark(V, S);
          End;
        16 :
          Begin
            Off := C * 2;
            S := Vols[V].Rsvd + F * Vols[V].FatSz + Off Div 512;
            A := SecGet(V, S) + Off Mod 512;
            WrW(A, Val And $FFFF);
            SecMark(V, S);
          End;
      Else
        Off := C + C Div 2;
        Val := Val And $FFF;
        If (C And 1) <> 0 Then
        Begin
          Old := FatByte(V, F, Off);
          FatPutByte(V, F, Off, (Old And $0F) Or ((Val And $0F) Shl 4));
          FatPutByte(V, F, Off + 1, (Val Shr 4) And $FF);
        End
        Else
        Begin
          FatPutByte(V, F, Off, Val And $FF);
          Old := FatByte(V, F, Off + 1);
          FatPutByte(V, F, Off + 1, (Old And $F0) Or ((Val Shr 8) And $0F));
        End;
      End;
End;

{ Compter les clusters libres (FSInfo absent ou invalide) : la FAT est
  lue par blocs de 32 Ko, sans passer par l'antememoire }
Procedure CountFree(V : LongInt);
Var S, N, K, I, C, Free0, Per, E : LongInt;
Begin
  If Vols[V].FatType = 12 Then
  Begin
    Free0 := 0;
    For C := 2 To Vols[V].NClus + 1 Do
      If FatGet(V, C) = 0 Then Inc(Free0);
    Vols[V].FreeClus := Free0;
    Exit;
  End;
  If FmBuf = 0 Then
  Begin
    Vols[V].FreeClus := 0;
    Exit;
  End;
  VolCommit(V);
  If Vols[V].FatType = 32 Then Per := 128 Else Per := 256;
  Free0 := 0;
  C := 0;
  S := 0;
  N := (Vols[V].NClus + 2 + Per - 1) Div Per;
  While S < N Do
  Begin
    K := Min(N - S, 64);
    I := Vols[V].ActFat;
    If I < 0 Then I := 0;
    If DevIO(V, DVIO_OPREAD, Vols[V].Rsvd + I * Vols[V].FatSz + S, K, FmBuf) <> NO_ERROR Then Break;
    For I := 0 To K * Per - 1 Do
    Begin
      If (C >= 2) And (C < Vols[V].NClus + 2) Then
      Begin
        If Per = 128 Then E := RdL(FmBuf + I * 4) And $0FFFFFFF Else E := RdW(FmBuf + I * 2);
        If E = 0 Then Inc(Free0);
      End;
      Inc(C);
    End;
    S := S + K;
  End;
  Vols[V].FreeClus := Free0;
End;

{ Ecrire des zeros dans N secteurs du volume }
Function ZeroSecs(V, S, N : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := NO_ERROR;
  FillMem(LongInt(@ZeroBuf), 4096, 0);
  While (R = NO_ERROR) And (N > 0) Do
  Begin
    K := Min(N, 8);
    R := DataIO(V, S, K, LongInt(@ZeroBuf), True);
    S := S + K; N := N - K;
  End;
  ZeroSecs := R;
End;

{ Nouveau cluster (fin de chaine), chaine apres Prev ; 0 si le volume
  est plein. Zero : le cluster est rempli de zeros (repertoires). }
Function FatAlloc(V, Prev : LongInt; Zero : Boolean) : LongInt;
Var C, K, N, R : LongInt;
Begin
  R := 0;
  N := Vols[V].NClus;
  If Vols[V].FreeClus <> 0 Then
  Begin
    C := Vols[V].NextFree;
    If Not ClusOk(V, C) Then C := 2;
    K := 0;
    While (R = 0) And (K < N) Do
    Begin
      If FatGet(V, C) = 0 Then R := C;
      Inc(C);
      If C >= N + 2 Then C := 2;
      Inc(K);
      If IoErr <> NO_ERROR Then K := N;
    End;
  End;
  FatAlloc := R;
  If R = 0 Then Exit;
  FatSet(V, R, FAT_EOC);
  If Prev <> 0 Then FatSet(V, Prev, R);
  Vols[V].NextFree := R + 1;
  If Vols[V].FreeClus > 0 Then Dec(Vols[V].FreeClus);
  Vols[V].FsiDirty := True;
  CacheDropRange(V, ClusSec(V, R), Vols[V].Spc);
  If Zero Then ZeroSecs(V, ClusSec(V, R), Vols[V].Spc);
End;

{ Liberer la chaine qui commence au cluster C }
Procedure FatFreeChain(V, C : LongInt);
Var N, K : LongInt;
Begin
  K := 0;
  While ClusOk(V, C) And (K <= Vols[V].NClus) Do
  Begin
    N := FatGet(V, C);
    FatSet(V, C, 0);
    CacheDropRange(V, ClusSec(V, C), Vols[V].Spc);
    If Vols[V].FreeClus >= 0 Then Inc(Vols[V].FreeClus);
    If C < Vols[V].NextFree Then Vols[V].NextFree := C;
    C := N;
    Inc(K);
  End;
  Vols[V].FsiDirty := True;
  If DcVol = V Then DcVol := -1;
End;

{ Nombre de clusters de la chaine C (borne : NClus) }
Function ChainLen(V, C : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While ClusOk(V, C) And (K <= Vols[V].NClus) Do
  Begin
    C := FatGet(V, C);
    Inc(K);
  End;
  ChainLen := K;
End;

{ ==================================================================== }
{ Partie 6 - Repertoires et noms longs (VFAT)                          }
{ ==================================================================== }
{ (Pasdows 95, VMM32.PAS : DirEnt, DirNext, DirFind, MakeShort,
  DirCreate, DirErase) Un repertoire est designe par son premier cluster
  (0 : racine fixe de FAT12/16). L'entree trouvee est decrite par les
  variables De* (DeOut de NTFS.IFS). }

{ Adresse (antememoire) de l'entree Idx du repertoire Dir ; Sec : son
  secteur. 0 apres la fin (Grow : agrandir le repertoire d'un cluster
  rempli de zeros). }
Function DirEnt(V, Dir, Idx : LongInt; Var Sec : LongInt; Grow : Boolean) : LongInt;
Var EPC, K, I, C, N : LongInt;
Begin
  DirEnt := 0;
  If (Idx < 0) Or (Idx >= 65536) Then Exit;
  If (Dir = 0) And (Vols[V].FatType <> 32) Then
  Begin
    If Idx >= Vols[V].RootCnt Then Exit;
    Sec := Vols[V].RootSec + Idx Div 16;
  End
  Else
  Begin
    If Not ClusOk(V, Dir) Then Exit;
    EPC := Vols[V].Spc * 16;
    K := Idx Div EPC;
    If (DcVol = V) And (DcDir = Dir) And (DcK <= K) And (DcK >= 0) Then
    Begin
      I := DcK; C := DcClus;
    End
    Else
    Begin
      I := 0; C := Dir;
    End;
    While I < K Do
    Begin
      N := FatGet(V, C);
      If Not ClusOk(V, N) Then
      Begin
        If (Not Grow) Or Vols[V].RO Then Exit;
        N := FatAlloc(V, C, True);
        If N = 0 Then Exit;
      End;
      C := N;
      Inc(I);
    End;
    DcVol := V; DcDir := Dir; DcK := K; DcClus := C;
    Sec := ClusSec(V, C) + (Idx Mod EPC) Div 16;
  End;
  DirEnt := SecGet(V, Sec) + (Idx Mod 16) * 32;
End;

{ Cle d'un fichier : position de son entree 8.3 }
Function EntKey(V, Sec, Idx : LongInt) : LongInt;
Var X : LongInt;
Begin
  X := (Sec - Vols[V].KeyBase) * 16 + (Idx Mod 16);
  If X < 0 Then X := -X;
  EntKey := KEY_BASE + (X Mod $6FFFFFFF);
End;

Function LfnSum(SN : String) : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 1 To 11 Do
    S := ((((S And 1) Shl 7) + (S Shr 1)) + Ord(SN[I])) And $FF;
  LfnSum := S;
End;

{ Nom court affichable (NOM.EXT) d'une entree ; Raw : les 11 octets }
Function ShortOf(A : LongInt; Var Raw : String) : String;
Var I, C : LongInt; B, E : String;
Begin
  Raw := '';
  For I := 0 To 10 Do Raw := Raw + Chr(RdB(A + I));
  If Raw[1] = #5 Then Raw[1] := #229;
  B := ''; E := '';
  For I := 1 To 8 Do
    If Raw[I] <> ' ' Then
    Begin
      C := Ord(Raw[I]);
      If (RdB(A + 12) And 8) <> 0 Then C := Lower[C];
      B := B + Chr(C);
    End;
  For I := 9 To 11 Do
    If Raw[I] <> ' ' Then
    Begin
      C := Ord(Raw[I]);
      If (RdB(A + 12) And 16) <> 0 Then C := Lower[C];
      E := E + Chr(C);
    End;
  If E <> '' Then ShortOf := B + '.' + E Else ShortOf := B;
End;

{ Remplir De* d'apres l'entree 8.3 en A (secteur Sec, numero Idx) }
Procedure DeFill(V, Dir, Idx, Sec, A : LongInt);
Begin
  DeAt := RdB(A + 11) And $3F;
  DeCl := RdW(A + 26);
  If Vols[V].FatType = 32 Then DeCl := DeCl Or (RdW(A + 20) Shl 16);
  DeSz := RdL(A + 28);
  If (DeAt And ATTR_DIRECTORY) <> 0 Then DeSz := 0
  Else If DeSz < 0 Then DeSz := $7FFFFFFF;             { 2 Go et plus }
  DeCT := DosToUnix((RdW(A + 16) Shl 16) Or RdW(A + 14));
  DeAcc := DosToUnix(RdW(A + 18) Shl 16);
  DeMT := DosToUnix((RdW(A + 24) Shl 16) Or RdW(A + 22));
  If DeCT = 0 Then DeCT := DeMT;
  If DeAcc = 0 Then DeAcc := DeMT;
  DeDir := Dir;
  DeIdx := Idx;
  If ((DeAt And ATTR_DIRECTORY) <> 0) And ClusOk(V, DeCl) Then DeRecV := DeCl
  Else DeRecV := EntKey(V, Sec, Idx);
End;

{ Entree suivante (a partir de Idx) : De* ; False a la fin. Les entrees
  "." et "..", les noms de volume et les entrees libres sont sautes. }
Function DirNext(V, Dir : LongInt; Var Idx : LongInt) : Boolean;
Var A, Sec, B, Seq, K, W, LN, LStart, Ck, P, N : LongInt; Raw, Nm : String; Ok : Boolean;
Begin
  DirNext := False;
  LN := 0; LStart := -1; Ck := -1;
  Repeat
    A := DirEnt(V, Dir, Idx, Sec, False);
    If A = 0 Then Exit;
    B := RdB(A);
    If B = 0 Then Exit;
    Inc(Idx);
    If B = $E5 Then LN := 0
    Else If (RdB(A + 11) And $3F) = ATTR_LFN Then
    Begin
      Seq := B And $1F;
      If (B And $40) <> 0 Then
      Begin
        LN := Seq; LStart := Idx - 1; Ck := RdB(A + 13);
        For K := 0 To 279 Do LfnW[K] := 0;
      End;
      If (LN = 0) Or (Seq < 1) Or (Seq > 20) Or (RdB(A + 13) <> Ck) Then LN := 0
      Else
      Begin
        P := (Seq - 1) * 13;
        For K := 0 To 12 Do
        Begin
          If K < 5 Then W := RdW(A + 1 + K * 2)
          Else If K < 11 Then W := RdW(A + 14 + (K - 5) * 2)
          Else W := RdW(A + 28 + (K - 11) * 2);
          If P + K < 280 Then LfnW[P + K] := W;
        End;
      End;
    End
    Else If (RdB(A + 11) And ATTR_LABEL) <> 0 Then LN := 0      { nom de volume }
    Else
    Begin
      DeShort := ShortOf(A, Raw);
      If (DeShort = '.') Or (DeShort = '..') Then LN := 0
      Else
      Begin
        Nm := '';
        Ok := (LN > 0) And (LfnSum(Raw) = Ck) And (Idx - 1 - LStart = LN);
        If Ok Then
        Begin
          N := 0;
          While (N < 255) And (LfnW[N] <> 0) And (LfnW[N] <> $FFFF) Do
          Begin
            Nm := Nm + Chr(U2C(LfnW[N]));
            Inc(N);
          End;
        End;
        If Nm = '' Then
        Begin
          DeNm := DeShort;
          DeNE := 1;
        End
        Else
        Begin
          DeNm := Nm;
          DeNE := LN + 1;
        End;
        DeFill(V, Dir, Idx - 1, Sec, A);
        DirNext := True;
        Exit;
      End;
    End;
  Until False;
End;

{ Chercher KeyName (sans tenir compte de la casse) dans le repertoire
  Dir : nom long ou nom court }
Function Lookup(V, Dir : LongInt) : Boolean;
Var Idx : LongInt; U : String;
Begin
  Lookup := False;
  Idx := 0;
  U := UpStr(KeyName);
  While DirNext(V, Dir, Idx) Do
    If (UpStr(DeNm) = U) Or (UpStr(DeShort) = U) Then
    Begin
      Lookup := True;
      Exit;
    End;
End;

{ Relire l'entree 8.3 Idx du repertoire Dir (et son nom Name) dans De* }
Function DeReload(V, Dir, Idx, NEnt : LongInt; Name : String) : Boolean;
Var A, Sec : LongInt; Raw : String;
Begin
  DeReload := False;
  A := DirEnt(V, Dir, Idx, Sec, False);
  If A = 0 Then Exit;
  If (RdB(A) = 0) Or (RdB(A) = $E5) Then Exit;
  DeShort := ShortOf(A, Raw);
  DeNm := Name;
  DeNE := NEnt;
  DeFill(V, Dir, Idx, Sec, A);
  DeReload := True;
End;

Function Valid83Ch(C : Char) : Boolean;
Var S : String; I : LongInt; R : Boolean;
Begin
  R := ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or (Ord(C) >= 128);
  S := '!#$%&''()-@^_`{}~';
  For I := 1 To Length(S) Do
    If S[I] = C Then R := True;
  Valid83Ch := R;
End;

{ Caractere d'un nom court cree par OS2-Zero : les lettres accentuees de
  la page 850 deviennent leur lettre ASCII sans accent (E pour e aigu,
  comme la "meilleure correspondance" de Windows), les autres caracteres
  hors ASCII deviennent '_' : le nom court se lit alors de la meme facon
  quelle que soit la page de codes du systeme qui lit le disque (Windows,
  Linux, DOS) ; le nom exact est dans le nom long (UTF-16) }
Function Fold83(C : Char) : Char;
Const
  FoldHi : String[128] = 'CUEAAAACEEEIIIAAE__OOOUUYOUO_O_FAIOUNN_______________AAA________' +
    '______AA________DDEEEIIII_____I_OSOOOO___UUUYY__________________';
Begin
  If Ord(C) >= 128 Then Fold83 := FoldHi[Ord(C) - 127] Else Fold83 := C;
End;

{ Nom 8.3 deja present dans le repertoire ? (SN : 11 caracteres) }
Function ShortTaken(V, Dir : LongInt; SN : String) : Boolean;
Var Idx, A, Sec, I : LongInt; Same : Boolean;
Begin
  ShortTaken := False;
  Idx := 0;
  Repeat
    A := DirEnt(V, Dir, Idx, Sec, False);
    If A = 0 Then Exit;
    If RdB(A) = 0 Then Exit;
    If (RdB(A) <> $E5) And ((RdB(A + 11) And $3F) <> ATTR_LFN) Then
    Begin
      Same := True;
      For I := 0 To 10 Do
        If RdB(A + I) <> Ord(SN[I + 1]) Then Same := False;
      If Same Then
      Begin
        ShortTaken := True;
        Exit;
      End;
    End;
    Inc(Idx);
  Until False;
End;

{ Le texte S est-il en minuscules seules (Lo), en majuscules seules (Up) ? }
Procedure CaseOf(S : String; Var Lo, Up : Boolean);
Var I : LongInt;
Begin
  Lo := False; Up := False;
  For I := 1 To Length(S) Do
  Begin
    If (S[I] >= 'a') And (S[I] <= 'z') Then Lo := True;
    If (S[I] >= 'A') And (S[I] <= 'Z') Then Up := True;
    If (Ord(S[I]) >= 128) And (Upper[Ord(S[I])] <> Ord(S[I])) Then Lo := True;
  End;
End;

{ Nom 8.3 (11 caracteres) pour Disp ; NeedLfn si un nom long est
  requis ; CaseFl : indicateurs de casse de Windows NT (8 : nom en
  minuscules, 16 : extension en minuscules) quand le nom 8.3 suffit }
Function MakeShort(V, Dir : LongInt; Disp : String; Var NeedLfn : Boolean; Var CaseFl : LongInt) : String;
Var U, B, E, OB, OE, SN, T : String; I, P, N : LongInt; Ok, Lossy, L1, U1, L2, U2 : Boolean;
Begin
  CaseFl := 0;
  U := UpStr(Disp);
  P := 0;
  For I := 1 To Length(U) Do
    If U[I] = '.' Then P := I;
  If P > 0 Then
  Begin
    B := Copy(U, 1, P - 1); E := Copy(U, P + 1, 255);
    OB := Copy(Disp, 1, P - 1); OE := Copy(Disp, P + 1, 255);
  End
  Else
  Begin
    B := U; E := ''; OB := Disp; OE := '';
  End;
  Ok := (Length(B) >= 1) And (Length(B) <= 8) And (Length(E) <= 3) And Not ((P > 0) And (E = ''));
  { un caractere hors ASCII (lettre accentuee...) exige un nom long : le
    nom court seul depend de la page de codes de celui qui lit le disque,
    et les indicateurs de minuscules de Windows NT ne valent que pour
    A a Z (avant : ete.txt ecrit en ETE 8.3 seul, relu EtE.txt) }
  For I := 1 To Length(Disp) Do
    If Ord(Disp[I]) >= 128 Then Ok := False;
  For I := 1 To Length(B) Do
    If Not Valid83Ch(B[I]) Then Ok := False;
  For I := 1 To Length(E) Do
    If Not Valid83Ch(E[I]) Then Ok := False;
  If Ok Then
  Begin
    { forme 8.3 : sans nom long si chaque partie a une seule casse }
    CaseOf(OB, L1, U1);
    CaseOf(OE, L2, U2);
    NeedLfn := (L1 And U1) Or (L2 And U2);
    If Not NeedLfn Then
    Begin
      If L1 Then CaseFl := CaseFl Or 8;
      If L2 Then CaseFl := CaseFl Or 16;
    End;
    SN := B;
    While Length(SN) < 8 Do SN := SN + ' ';
    SN := SN + E;
    While Length(SN) < 11 Do SN := SN + ' ';
    If (Not NeedLfn) Or Not ShortTaken(V, Dir, SN) Then
    Begin
      MakeShort := SN;
      Exit;
    End;
  End;
  NeedLfn := True;
  CaseFl := 0;
  { base : caracteres valides, sans espaces ni points }
  T := '';
  Lossy := False;
  For I := 1 To Length(B) Do
    If (B[I] <> ' ') And (B[I] <> '.') Then
    Begin
      If Ord(B[I]) >= 128 Then
      Begin
        T := T + Fold83(B[I]);
        Lossy := True;
      End
      Else If Valid83Ch(B[I]) Then T := T + B[I]
      Else
      Begin
        T := T + '_';
        Lossy := True;
      End;
    End
    Else Lossy := True;
  If T = '' Then T := 'FICHIER';
  B := T;
  T := '';
  For I := 1 To Length(E) Do
    If (E[I] <> ' ') And (Length(T) < 3) Then
    Begin
      If Ord(E[I]) >= 128 Then T := T + Fold83(E[I])
      Else If Valid83Ch(E[I]) Then T := T + E[I] Else T := T + '_';
    End;
  E := T;
  While Length(E) < 3 Do E := E + ' ';
  N := 1;
  Repeat
    T := '~' + IStr(N);
    SN := Copy(B, 1, 8 - Length(T)) + T;
    While Length(SN) < 8 Do SN := SN + ' ';
    SN := SN + E;
    Inc(N);
  Until Not ShortTaken(V, Dir, SN) Or (N > 99999);
  MakeShort := SN;
End;

{ Ecrire les champs d'une entree 8.3 (cluster, taille, attributs, dates
  en secondes ; -1 : inchange) }
Procedure EntPut(V, A, Clus, Size, Attr, C, Ac, M : LongInt);
Var T : LongInt;
Begin
  If Clus >= 0 Then
  Begin
    WrW(A + 26, Clus And $FFFF);
    If Vols[V].FatType = 32 Then WrW(A + 20, (Clus Shr 16) And $FFFF);
  End;
  If Size >= 0 Then WrL(A + 28, Size);
  If Attr >= 0 Then WrB(A + 11, Attr And $3F);
  If C >= 0 Then
  Begin
    T := UnixToDos(C);
    WrB(A + 13, 0);
    WrW(A + 14, T And $FFFF);
    WrW(A + 16, (T Shr 16) And $FFFF);
  End;
  If Ac >= 0 Then WrW(A + 18, (UnixToDos(Ac) Shr 16) And $FFFF);
  If M >= 0 Then
  Begin
    T := UnixToDos(M);
    WrW(A + 22, T And $FFFF);
    WrW(A + 24, (T Shr 16) And $FFFF);
  End;
End;

{ Mettre a jour l'entree 8.3 Idx du repertoire Dir }
Function EntSet(V, Dir, Idx, Clus, Size, Attr, C, Ac, M : LongInt) : LongInt;
Var A, Sec : LongInt;
Begin
  A := DirEnt(V, Dir, Idx, Sec, False);
  If A = 0 Then
  Begin
    EntSet := ERROR_FILE_NOT_FOUND;
    Exit;
  End;
  EntPut(V, A, Clus, Size, Attr, C, Ac, M);
  SecMark(V, Sec);
  EntSet := NO_ERROR;
End;

{ Creer l'entree Disp (casse conservee) dans Dir ; De* la decrit.
  Rend un code d'erreur. }
Function DirCreate(V, Dir : LongInt; Disp : String; Attr, Clus : LongInt) : LongInt;
Var SN : String; NeedLfn : Boolean;
    Cnt, Idx, Run, Start, A, Sec, K, Seq, P, W, Ck, J, Now, CaseFl : LongInt;
Begin
  If Vols[V].RO Then
  Begin
    DirCreate := ERROR_WRITE_PROTECT;
    Exit;
  End;
  DirCreate := ERROR_DISK_FULL;
  SN := MakeShort(V, Dir, Disp, NeedLfn, CaseFl);
  Cnt := 1;
  If NeedLfn Then Cnt := (Length(Disp) + 12) Div 13 + 1;
  { Cnt entrees libres consecutives (le repertoire grandit au besoin) }
  Idx := 0; Run := 0; Start := -1;
  Repeat
    A := DirEnt(V, Dir, Idx, Sec, True);
    If A = 0 Then
    Begin
      If (Dir = 0) And (Vols[V].FatType <> 32) Then DirCreate := ERROR_CANNOT_MAKE;
      Exit;
    End;
    If (RdB(A) = 0) Or (RdB(A) = $E5) Then
    Begin
      Inc(Run);
      If Run = Cnt Then Start := Idx - Cnt + 1;
    End
    Else Run := 0;
    Inc(Idx);
  Until Start >= 0;
  Ck := LfnSum(SN);
  { entrees du nom long (ordre inverse) }
  For Seq := 1 To Cnt - 1 Do
  Begin
    A := DirEnt(V, Dir, Start + Cnt - 1 - Seq, Sec, False);
    FillMem(A, 32, 0);
    If Seq = Cnt - 1 Then WrB(A, Seq Or $40) Else WrB(A, Seq);
    WrB(A + 11, ATTR_LFN);
    WrB(A + 13, Ck);
    For K := 0 To 12 Do
    Begin
      P := (Seq - 1) * 13 + K;
      If P < Length(Disp) Then W := C2U(Ord(Disp[P + 1]))
      Else If P = Length(Disp) Then W := 0
      Else W := $FFFF;
      If K < 5 Then J := A + 1 + K * 2
      Else If K < 11 Then J := A + 14 + (K - 5) * 2
      Else J := A + 28 + (K - 11) * 2;
      WrW(J, W);
    End;
    SecMark(V, Sec);
  End;
  { entree 8.3 }
  A := DirEnt(V, Dir, Start + Cnt - 1, Sec, False);
  FillMem(A, 32, 0);
  For K := 1 To 11 Do WrB(A + K - 1, Ord(SN[K]));
  If RdB(A) = $E5 Then WrB(A, 5);
  WrB(A + 12, CaseFl);
  Now := NowUnix;
  EntPut(V, A, Clus, 0, Attr, Now, Now, Now);
  SecMark(V, Sec);
  DeNm := Disp;
  DeNE := Cnt;
  DeShort := '';
  DeFill(V, Dir, Start + Cnt - 1, Sec, A);
  If DcVol = V Then DcVol := -1;
  DirCreate := IoErr;
End;

{ Effacer l'entree 8.3 Idx et ses NEnt - 1 entrees de nom long }
Procedure DirErase(V, Dir, Idx, NEnt : LongInt);
Var K, A, Sec : LongInt;
Begin
  For K := Idx - NEnt + 1 To Idx Do
  Begin
    A := DirEnt(V, Dir, K, Sec, False);
    If A <> 0 Then
    Begin
      WrB(A, $E5);
      SecMark(V, Sec);
    End;
  End;
End;

{ Repertoire vide (hors . et ..) ? }
Function DirEmpty(V, Dir : LongInt) : Boolean;
Var Idx : LongInt;
Begin
  Idx := 0;
  DirEmpty := Not DirNext(V, Dir, Idx);
End;

{ Repertoire parent de Dir (entree ".." ; la racine pour 0) }
Function DirParent(V, Dir : LongInt) : LongInt;
Var A, Sec, P : LongInt;
Begin
  P := Vols[V].Root;
  If Dir <> Vols[V].Root Then
  Begin
    A := DirEnt(V, Dir, 1, Sec, False);
    If A <> 0 Then
      If (RdB(A) = 46) And (RdB(A + 1) = 46) Then
      Begin
        P := RdW(A + 26);
        If Vols[V].FatType = 32 Then P := P Or (RdW(A + 20) Shl 16);
        If P = 0 Then P := Vols[V].Root;
      End;
  End;
  DirParent := P;
End;

{ ==================================================================== }
{ Partie 7 - Montage, etat du volume et vidage                         }
{ ==================================================================== }

{ Marquer un secteur de l'antememoire modifie sans toucher a l'etat du
  volume (vidage) }
Procedure SecMarkRaw(V, Sec : LongInt);
Var C : LongInt;
Begin
  C := CacheFind(V, Sec);
  If C >= 0 Then CacheMod[C] := True;
End;

{ Bit "volume ferme proprement" de l'entree 1 de chaque FAT (FAT32 :
  bit 27, FAT16 : bit 15 ; FAT12 n'en a pas) }
Procedure SetCleanBit(V : LongInt; Clean : Boolean);
Var F, S, A, X : LongInt;
Begin
  If Vols[V].FatType = 12 Then Exit;
  For F := 0 To Vols[V].NFats - 1 Do
  Begin
    S := Vols[V].Rsvd + F * Vols[V].FatSz;
    A := SecGet(V, S);
    If Vols[V].FatType = 32 Then
    Begin
      X := RdL(A + 4);
      If Clean Then X := X Or $08000000 Else X := X And Not $08000000;
      WrL(A + 4, X);
    End
    Else
    Begin
      X := RdW(A + 2);
      If Clean Then X := X Or $8000 Else X := X And Not $8000;
      WrW(A + 2, X);
    End;
    SecMarkRaw(V, S);
  End;
End;

{ Premiere modification depuis le dernier vidage : le volume est marque
  "mal ferme" dans la FAT }
Procedure MarkDirty(V : LongInt);
Begin
  If (V < 0) Or (V >= MaxVol) Then Exit;
  If Vols[V].Dirty Or Not Vols[V].Mounted Then Exit;
  Vols[V].Dirty := True;
  SetCleanBit(V, False);
End;

{ Compteurs de FSInfo (clusters libres, prochain cluster libre) }
Procedure FsInfoSave(V : LongInt);
Var A : LongInt;
Begin
  If (Vols[V].FatType <> 32) Or (Vols[V].FsInfo <= 0) Or (Vols[V].FsInfo >= Vols[V].Rsvd) Then Exit;
  A := SecGet(V, Vols[V].FsInfo);
  If (RdL(A) = $41615252) And (RdL(A + 484) = $61417272) Then
  Begin
    WrL(A + 488, Vols[V].FreeClus);
    WrL(A + 492, Vols[V].NextFree);
    SecMarkRaw(V, Vols[V].FsInfo);
  End;
End;

{ Ecrire tout ce qui concerne le volume et le marquer ferme proprement }
Function FlushVol(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := NO_ERROR;
  If Vols[V].Mounted And Not Vols[V].RO Then
  Begin
    IoErr := NO_ERROR;
    If Vols[V].FsiDirty Or Vols[V].Dirty Then
    Begin
      FsInfoSave(V);
      Vols[V].FsiDirty := False;
    End;
    If Vols[V].Dirty Then SetCleanBit(V, True);
    R := VolCommit(V);
    If R = NO_ERROR Then Vols[V].Dirty := False;
  End;
  FlushVol := R;
End;

{ Fin d'une operation qui modifie le volume : ecrire les secteurs
  modifies ; rend R, ou l'erreur d'E/S. Sans fichier ouvert sur le
  volume (DEL, MD, RD, REN...), le volume est aussi vide : FSInfo et bit
  "ferme proprement" (un arret brutal laisse alors un volume propre). }
Function VolDone(V, R : LongInt) : LongInt;
Var E, I : LongInt; Busy : Boolean;
Begin
  If (V >= 0) And (V < MaxVol) Then
    If Vols[V].Used Then
    Begin
      E := VolCommit(V);
      If (R = NO_ERROR) And (E <> NO_ERROR) Then R := E;
      If Vols[V].Dirty Or Vols[V].FsiDirty Then
      Begin
        Busy := False;
        For I := 0 To MaxObj - 1 Do
          If Objs[I].Used And (Objs[I].Vol = V) Then Busy := True;
        If Not Busy Then
        Begin
          E := FlushVol(V);
          If (R = NO_ERROR) And (E <> NO_ERROR) Then R := E;
        End;
      End;
    End;
  VolDone := R;
End;

{ Secteur d'amorce FAT valide en A ? }
Function BpbOk(A : LongInt) : Boolean;
Var Spc : LongInt;
Begin
  Spc := RdB(A + 13);
  BpbOk := (RdW(A + 11) = 512) And (Spc > 0) And ((Spc And (Spc - 1)) = 0) And
           (RdB(A + 16) >= 1) And (RdB(A + 16) <= 4) And (RdW(A + 14) >= 1) And
           ((RdB(A + 21) >= $F0) Or (RdB(A + 21) = 0)) And
           ((RdW(A + 19) <> 0) Or (RdL(A + 32) <> 0)) And
           ((RdW(A + 22) <> 0) Or (RdL(A + 36) <> 0));
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #0)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ Reconnaitre le volume d'apres son secteur d'amorce (copie en Boot) }
Function MountVol(V, Boot : LongInt) : LongInt;
Var Tot, FatSz, RootSecs, DataSecs, K, A, Sec, X, Bits : LongInt; S : String; Fat32 : Boolean;
Begin
  MountVol := ERROR_NOT_DOS_DISK;
  If (RdB(Boot + 510) <> $55) Or (RdB(Boot + 511) <> $AA) Then Exit;
  If Not BpbOk(Boot) Then Exit;
  { pas un volume NTFS, HPFS ou exFAT dont le BPB ressemblerait a FAT }
  If (RdL(Boot + 3) = $5346544E) Or (RdL(Boot + 3) = $41465845) Or (RdL(Boot + 54) = $53465048) Then Exit;
  Vols[V].Spc := RdB(Boot + 13);
  Vols[V].Cb := Vols[V].Spc * 512;
  Vols[V].CbShift := 9;
  K := Vols[V].Spc;
  While K > 1 Do
  Begin
    Inc(Vols[V].CbShift);
    K := K Shr 1;
  End;
  Vols[V].Rsvd := RdW(Boot + 14);
  Vols[V].NFats := RdB(Boot + 16);
  Vols[V].RootCnt := RdW(Boot + 17);
  Tot := RdW(Boot + 19);
  If Tot = 0 Then Tot := RdL(Boot + 32);
  FatSz := RdW(Boot + 22);
  Fat32 := FatSz = 0;
  If Fat32 Then FatSz := RdL(Boot + 36);
  If (Tot <= 0) Or (FatSz <= 0) Then Exit;
  If Tot > Vols[V].TotSec Then Tot := Vols[V].TotSec;
  Vols[V].VolSec := Tot;
  Vols[V].FatSz := FatSz;
  RootSecs := (Vols[V].RootCnt * 32 + 511) Div 512;
  Vols[V].RootSec := Vols[V].Rsvd + Vols[V].NFats * FatSz;
  Vols[V].DataSec := Vols[V].RootSec + RootSecs;
  DataSecs := Tot - Vols[V].DataSec;
  If DataSecs <= 0 Then Exit;
  Vols[V].NClus := DataSecs Div Vols[V].Spc;
  If Fat32 And (Vols[V].RootCnt = 0) Then Vols[V].FatType := 32
  Else If Vols[V].NClus < 4085 Then Vols[V].FatType := 12
  Else If Vols[V].NClus < 65525 Then Vols[V].FatType := 16
  Else Exit;
  { la FAT doit pouvoir decrire tous les clusters }
  Bits := Vols[V].FatType;
  X := (FatSz * 4096) Div Bits - 2;
  If Vols[V].FatType = 32 Then X := FatSz * 128 - 2;
  If Vols[V].NClus > X Then Vols[V].NClus := X;
  If Vols[V].NClus < 1 Then Exit;
  Vols[V].ActFat := -1;
  Vols[V].FreeClus := -1;
  Vols[V].NextFree := 2;
  Vols[V].FsInfo := 0;
  Vols[V].Root := 0;
  Vols[V].RO := False;
  If Vols[V].FatType = 32 Then
  Begin
    Vols[V].Root := RdL(Boot + 44) And $0FFFFFFF;
    If (RdW(Boot + 40) And $80) <> 0 Then
    Begin
      Vols[V].ActFat := RdW(Boot + 40) And 15;
      If Vols[V].ActFat >= Vols[V].NFats Then Vols[V].ActFat := 0;
    End;
    Vols[V].FsInfo := RdW(Boot + 48);
    Vols[V].Serial := RdL(Boot + 67);
    S := '';
    For K := 0 To 10 Do S := S + Chr(RdB(Boot + 71 + K));
    If RdB(Boot + 66) <> $29 Then S := '';
    Vols[V].KeyBase := Vols[V].DataSec;
    If Not ClusOk(V, Vols[V].Root) Then Exit;
  End
  Else
  Begin
    Vols[V].Serial := RdL(Boot + 39);
    S := '';
    For K := 0 To 10 Do S := S + Chr(RdB(Boot + 43 + K));
    If RdB(Boot + 38) <> $29 Then S := '';
    Vols[V].KeyBase := Vols[V].RootSec;
  End;
  If S = 'NO NAME    ' Then S := '';
  Vols[V].Lbl := Trim(S);
  Vols[V].Mounted := True;
  Vols[V].Dirty := False;
  Vols[V].FsiDirty := False;
  IoErr := NO_ERROR;
  { FSInfo : clusters libres et prochain cluster libre }
  If (Vols[V].FatType = 32) And (Vols[V].FsInfo > 0) And (Vols[V].FsInfo < Vols[V].Rsvd) Then
  Begin
    A := SecGet(V, Vols[V].FsInfo);
    If (RdL(A) = $41615252) And (RdL(A + 484) = $61417272) Then
    Begin
      If (RdL(A + 488) > 0) And (RdL(A + 488) <= Vols[V].NClus) Then Vols[V].FreeClus := RdL(A + 488);
      If ClusOk(V, RdL(A + 492)) Then Vols[V].NextFree := RdL(A + 492);
    End
    Else Vols[V].FsInfo := 0;
  End;
  If Vols[V].FreeClus < 0 Then CountFree(V);
  { volume mal ferme ? (bit de l'entree 1 de la FAT) }
  Vols[V].WasDirty := False;
  If Vols[V].FatType <> 12 Then
  Begin
    K := Vols[V].ActFat;
    If K < 0 Then K := 0;
    A := SecGet(V, Vols[V].Rsvd + K * FatSz);
    If Vols[V].FatType = 32 Then Vols[V].WasDirty := (RdL(A + 4) And $08000000) = 0
    Else Vols[V].WasDirty := (RdW(A + 2) And $8000) = 0;
  End;
  { nom de volume dans la racine (prioritaire, comme Windows) }
  K := 0;
  Repeat
    A := DirEnt(V, Vols[V].Root, K, Sec, False);
    If (A = 0) Or (RdB(A) = 0) Then K := 9999
    Else If (RdB(A) <> $E5) And ((RdB(A + 11) And $3F) <> ATTR_LFN) And ((RdB(A + 11) And ATTR_LABEL) <> 0) Then
    Begin
      S := '';
      For X := 0 To 10 Do S := S + Chr(RdB(A + X));
      Vols[V].Lbl := Trim(S);
      K := 9999;
    End;
    Inc(K);
  Until K > 512;
  If IoErr <> NO_ERROR Then
  Begin
    Vols[V].Mounted := False;
    MountVol := IoErr;
    Exit;
  End;
  MountVol := NO_ERROR;
End;

Function GetLabel(V : LongInt) : String;
Begin
  GetLabel := Vols[V].Lbl;
End;

{ Changer le nom de volume : entree de la racine (attribut 08h) et
  secteur d'amorce (et sa copie FAT32) }
Function SetLabel(V : LongInt; S : String) : LongInt;
Var K, A, Sec, Found, I, Bs, Now, Off : LongInt; U : String;
Begin
  If Vols[V].RO Then
  Begin
    SetLabel := ERROR_WRITE_PROTECT;
    Exit;
  End;
  IoErr := NO_ERROR;
  U := UpStr(Copy(S, 1, 11));
  { entree existante }
  Found := -1;
  K := 0;
  Repeat
    A := DirEnt(V, Vols[V].Root, K, Sec, False);
    If (A = 0) Or (RdB(A) = 0) Then K := 99999
    Else If (RdB(A) <> $E5) And ((RdB(A + 11) And $3F) <> ATTR_LFN) And ((RdB(A + 11) And ATTR_LABEL) <> 0) Then
    Begin
      Found := K;
      K := 99999;
    End;
    Inc(K);
  Until K > 99999;
  If (Found < 0) And (U <> '') Then
  Begin
    { nouvelle entree : premiere entree libre de la racine }
    K := 0;
    Repeat
      A := DirEnt(V, Vols[V].Root, K, Sec, True);
      If A = 0 Then K := 99999
      Else If (RdB(A) = 0) Or (RdB(A) = $E5) Then
      Begin
        Found := K;
        FillMem(A, 32, 0);
        K := 99999;
      End;
      Inc(K);
    Until K > 99999;
  End;
  If Found >= 0 Then
  Begin
    A := DirEnt(V, Vols[V].Root, Found, Sec, False);
    If U = '' Then WrB(A, $E5)
    Else
    Begin
      FillMem(A, 11, 32);
      For I := 1 To Length(U) Do WrB(A + I - 1, Ord(U[I]));
      WrB(A + 11, ATTR_LABEL);
      Now := UnixToDos(NowUnix);
      WrW(A + 22, Now And $FFFF);
      WrW(A + 24, (Now Shr 16) And $FFFF);
    End;
    SecMark(V, Sec);
  End;
  { secteur d'amorce et sa copie }
  If Vols[V].FatType = 32 Then Off := 71 Else Off := 43;
  For Bs := 0 To 1 Do
    If (Bs = 0) Or ((Vols[V].FatType = 32) And (Vols[V].Rsvd > 6)) Then
    Begin
      If Bs = 0 Then Sec := 0 Else Sec := 6;
      A := SecGet(V, Sec);
      If (RdB(A + 510) = $55) And (RdB(A + Off - 5) = $29) Then
      Begin
        FillMem(A + Off, 11, 32);
        If U = '' Then
        Begin
          U := 'NO NAME';
          For I := 1 To Length(U) Do WrB(A + Off + I - 1, Ord(U[I]));
          U := '';
        End
        Else
          For I := 1 To Length(U) Do WrB(A + Off + I - 1, Ord(U[I]));
        SecMark(V, Sec);
      End;
    End;
  Vols[V].Lbl := U;
  SetLabel := VolDone(V, IoErr);
End;

{ ==================================================================== }
{ Partie 8 - Creation, suppression, renommage et informations          }
{ ==================================================================== }

{ Ecrire les entrees "." et ".." du nouveau repertoire C (parent P) }
Procedure DotEntries(V, C, P : LongInt);
Var A, Sec, PC, Now : LongInt;
Begin
  Now := NowUnix;
  If P = Vols[V].Root Then PC := 0 Else PC := P;
  A := DirEnt(V, C, 0, Sec, False);
  If A = 0 Then Exit;
  FillMem(A, 64, 0);
  FillMem(A, 11, 32); WrB(A, 46);
  FillMem(A + 32, 11, 32); WrB(A + 32, 46); WrB(A + 33, 46);
  EntPut(V, A, C, 0, ATTR_DIRECTORY, Now, Now, Now);
  EntPut(V, A + 32, PC, 0, ATTR_DIRECTORY, Now, Now, Now);
  SecMark(V, Sec);
End;

{ Creer un fichier vide ou un repertoire Name dans Dir ; rend un code
  d'erreur (De* decrit l'entree creee) }
Function FatCreate(V, Dir : LongInt; Name : String; Attr : LongInt; IsDir : Boolean) : LongInt;
Var C, R : LongInt;
Begin
  If Vols[V].RO Then
  Begin
    FatCreate := ERROR_WRITE_PROTECT;
    Exit;
  End;
  IoErr := NO_ERROR;
  If IsDir Then
  Begin
    C := FatAlloc(V, 0, True);
    If C = 0 Then
    Begin
      FatCreate := VolDone(V, ERROR_DISK_FULL);
      Exit;
    End;
    DotEntries(V, C, Dir);
    R := DirCreate(V, Dir, Name, ATTR_DIRECTORY Or (Attr And (ATTR_HIDDEN Or ATTR_SYSTEM Or ATTR_READONLY Or ATTR_ARCHIVE)), C);
    If R <> NO_ERROR Then FatFreeChain(V, C);
  End
  Else
    R := DirCreate(V, Dir, Name, (Attr And $27) Or ATTR_ARCHIVE, 0);
  FatCreate := VolDone(V, R);
End;

{ Supprimer l'entree decrite par De* (fichier, ou repertoire vide) }
Function FatRemove(V : LongInt; IsDir : Boolean) : LongInt;
Var Dir, Idx, NE, C : LongInt;
Begin
  If Vols[V].RO Then
  Begin
    FatRemove := ERROR_WRITE_PROTECT;
    Exit;
  End;
  IoErr := NO_ERROR;
  Dir := DeDir; Idx := DeIdx; NE := DeNE; C := DeCl;
  If IsDir Then
  Begin
    If Not ClusOk(V, C) Then
    Begin
      FatRemove := ERROR_ACCESS_DENIED;
      Exit;
    End;
    If Not DirEmpty(V, C) Then
    Begin
      FatRemove := ERROR_DIR_NOT_EMPTY;
      Exit;
    End;
  End;
  DirErase(V, Dir, Idx, NE);
  If ClusOk(V, C) Then FatFreeChain(V, C);
  If DcVol = V Then DcVol := -1;
  FatRemove := VolDone(V, IoErr);
End;

{ Renommer ou deplacer l'entree (SDir, SIdx, SNE) vers le nom DName du
  repertoire DDir ; De* decrit la nouvelle entree. Un repertoire deplace
  recoit un nouveau "..". }
Function FatRename(V, SDir, SIdx, SNE, DDir : LongInt; DName : String) : LongInt;
Var A, Sec, R, K, P : LongInt; Ent : Array[0..31] Of Byte; IsDir : Boolean;
    SN : String; NeedLfn : Boolean; CaseFl, OldNE : LongInt;
Begin
  If Vols[V].RO Then
  Begin
    FatRename := ERROR_WRITE_PROTECT;
    Exit;
  End;
  IoErr := NO_ERROR;
  A := DirEnt(V, SDir, SIdx, Sec, False);
  If A = 0 Then
  Begin
    FatRename := ERROR_FILE_NOT_FOUND;
    Exit;
  End;
  MoveMem(A, LongInt(@Ent), 32);
  IsDir := (Ent[11] And ATTR_DIRECTORY) <> 0;
  OldNE := SNE;
  If SDir = DDir Then
  Begin
    { meme repertoire : l'ancien nom est efface d'abord (le nom court
      peut rester le meme), puis retabli si la creation echoue }
    DirErase(V, SDir, SIdx, SNE);
    R := DirCreate(V, DDir, DName, Ent[11], 0);
    If R <> NO_ERROR Then
    Begin
      For K := SIdx - SNE + 1 To SIdx Do
      Begin
        A := DirEnt(V, SDir, K, Sec, False);
        If A <> 0 Then
        Begin
          { premier octet d'origine : nom long (numero) ou nom court }
          If K = SIdx Then WrB(A, Ent[0])
          Else
          Begin
            P := SIdx - K;
            If K = SIdx - SNE + 1 Then WrB(A, P Or $40) Else WrB(A, P);
          End;
          SecMark(V, Sec);
        End;
      End;
      FatRename := VolDone(V, R);
      Exit;
    End;
  End
  Else
  Begin
    R := DirCreate(V, DDir, DName, Ent[11], 0);
    If R <> NO_ERROR Then
    Begin
      FatRename := VolDone(V, R);
      Exit;
    End;
    DirErase(V, SDir, SIdx, OldNE);
  End;
  { la nouvelle entree 8.3 recoit les champs de l'ancienne (sauf le nom
    et les indicateurs de casse) }
  A := DirEnt(V, DeDir, DeIdx, Sec, False);
  If A <> 0 Then
  Begin
    MoveMem(LongInt(@Ent) + 11, A + 11, 1);
    MoveMem(LongInt(@Ent) + 13, A + 13, 19);
    SecMark(V, Sec);
    DeReload(V, DeDir, DeIdx, DeNE, DName);
  End;
  { repertoire deplace : son entree ".." }
  If IsDir And (SDir <> DDir) And ClusOk(V, DeCl) Then
  Begin
    A := DirEnt(V, DeCl, 1, Sec, False);
    If A <> 0 Then
      If (RdB(A) = 46) And (RdB(A + 1) = 46) Then
      Begin
        If DDir = Vols[V].Root Then P := 0 Else P := DDir;
        WrW(A + 26, P And $FFFF);
        If Vols[V].FatType = 32 Then WrW(A + 20, (P Shr 16) And $FFFF);
        SecMark(V, Sec);
      End;
  End;
  If DcVol = V Then DcVol := -1;
  FatRename := VolDone(V, IoErr);
End;

{ ==================================================================== }
{ Partie 9 - Chemins                                                   }
{ ==================================================================== }
{ Un chemin complet (D:\REP\NOM) est decoupe en composants (PComp) ;
  Walk parcourt les repertoires et laisse le repertoire parent du dernier
  composant dans WDir et son entree (si elle existe) dans De*. }

Function ParsePath(A : LongInt) : LongInt;
Var S, C : String; I, R : LongInt;
Begin
  R := NO_ERROR;
  S := GetStr(A);
  If (Length(S) >= 2) And (S[2] = ':') Then Delete(S, 1, 2);
  NComp := 0;
  C := '';
  For I := 1 To Length(S) + 1 Do
  Begin
    If (I > Length(S)) Or (S[I] = '\') Or (S[I] = '/') Then
    Begin
      If (C = '') Or (C = '.') Then
      Else If C = '..' Then
      Begin
        If NComp > 0 Then Dec(NComp);
      End
      Else If NComp >= 32 Then R := ERROR_FILENAME_EXCED_RANGE
      Else
      Begin
        PComp[NComp] := C;
        Inc(NComp);
      End;
      C := '';
    End
    Else
      C := C + S[I];
  End;
  ParsePath := R;
End;

Function LastComp : String;
Begin
  If NComp > 0 Then LastComp := PComp[NComp - 1] Else LastComp := '';
End;

{ Entree fictive de la racine dans De* }
Procedure RootDe(V : LongInt);
Begin
  DeRecV := Vols[V].Root;
  DeNm := '';
  DeShort := '';
  DeAt := ATTR_DIRECTORY;
  DeSz := 0;
  DeCl := Vols[V].Root;
  DeCT := 0; DeAcc := 0; DeMT := 0;
  DeDir := -1;
  DeIdx := -1;
  DeNE := 0;
End;

Function DeIsDir : Boolean;
Begin
  DeIsDir := (DeAt And ATTR_DIRECTORY) <> 0;
End;

Function Walk(V, A : LongInt) : LongInt;
Var I, Dir, R : LongInt;
Begin
  IoErr := NO_ERROR;
  R := ParsePath(A);
  Dir := Vols[V].Root;
  WFound := False;
  WIsRoot := False;
  I := 0;
  While (R = NO_ERROR) And (I < NComp - 1) Do
  Begin
    KeyName := PComp[I];
    If HasWild(PComp[I]) Or (Length(PComp[I]) > 255) Then R := ERROR_PATH_NOT_FOUND
    Else If Not Lookup(V, Dir) Then R := ERROR_PATH_NOT_FOUND
    Else If Not DeIsDir Then R := ERROR_PATH_NOT_FOUND
    Else If Not ClusOk(V, DeCl) Then R := ERROR_PATH_NOT_FOUND
    Else Dir := DeCl;
    Inc(I);
  End;
  WDir := Dir;
  If R = NO_ERROR Then
  Begin
    If NComp = 0 Then
    Begin
      WIsRoot := True;
      WFound := True;
      RootDe(V);
    End
    Else If Length(LastComp) > 255 Then R := ERROR_FILENAME_EXCED_RANGE
    Else If Not HasWild(LastComp) Then
    Begin
      KeyName := LastComp;
      WFound := Lookup(V, Dir);
    End;
  End;
  If (R = NO_ERROR) And (IoErr <> NO_ERROR) Then R := IoErr;
  Walk := R;
End;

{ ==================================================================== }
{ Partie 10 - Formatage, code d'amorcage et verification               }
{ ==================================================================== }
{ Le formatage suit les regles de Microsoft (fatgen103) : FAT32 a partir
  de 65525 clusters (volumes de 33 Mo et plus : 32 secteurs reserves,
  2 FAT, racine au cluster 2, FSInfo au secteur 1, copie du secteur
  d'amorce au secteur 6), sinon FAT16 (racine fixe de 512 entrees) et,
  sous 4 Mo, FAT12. Les secteurs sont ecrits directement (FmBuf : 64
  secteurs de zeros a la fois). }

Const
  { code d'amorcage FAT32 (secteur d'amorce, octets 5Ah a 1FDh), voir
    "Demarrage sur FAT32" en tete du fichier :
      - lit la racine (chaine de clusters) par INT 13h etendue (AH=42h)
        et y cherche l'entree 8.3 "OS2LDR" ;
      - charge OS2LDR en 2000:0000 en suivant sa chaine dans la FAT ;
      - prepare le bloc 0000:0500 ('OB', unite en +2, 'FT' en +34h,
        debut de la partition en +38h) et saute en 2000:0000 (DL = unite) ;
      - messages "OS2LDR ?" (absent) et "Erreur E/S".
    Les octets ci-dessous sont l'assemblage de ce source (syntaxe NASM,
    org 7C00h), garde ici pour reference :

    ; secteur d'amorce FAT32 d'OS2-Zero (code apres le BPB)
            org 0x7C00
            bits 16
            jmp short start
            nop
            times 0x5A - ($ - $$) db 0
    start:
            cli
            xor ax, ax
            mov ds, ax
            mov es, ax
            mov ss, ax
            mov sp, 0x7C00
            sti
            cld
            mov [0x7C40], dl            ; unite (champ du BPB, en memoire)
            ; debut de la FAT et des donnees (absolus)
            movzx eax, word [0x7C0E]    ; secteurs reserves
            add eax, [0x7C1C]           ; secteurs caches (debut de la partition)
            mov [fatlba], eax
            movzx ecx, byte [0x7C10]    ; nombre de FAT
            mov ebx, [0x7C24]           ; secteurs par FAT
    .fats:  add eax, ebx
            loop .fats
            mov [datalba], eax
            ; racine : chercher 'OS2LDR     '
            mov eax, [0x7C2C]
    .dclus: push eax
            call clus_lba
            movzx cx, byte [0x7C0D]
    .dsec:  push eax
            push cx
            mov word [dap_seg], 0
            mov word [dap_off], 0x7E00
            call read
            mov di, 0x7E00
    .ent:   cmp byte [di], 0
            je notfound
            mov si, ldrname
            mov cx, 11
            push di
            repe cmpsb
            pop di
            je found
            add di, 32
            cmp di, 0x8000
            jb .ent
            pop cx
            pop eax
            inc eax
            loop .dsec
            pop eax
            call fat_next
            cmp eax, 0x0FFFFFF8
            jb .dclus
    notfound:
            mov si, msg_nf
    fatal:  lodsb
            or al, al
            jz .h
            mov ah, 0x0E
            mov bx, 7
            int 0x10
            jmp fatal
    .h:     hlt
            jmp .h

    found:  ; premier cluster d'OS2LDR -> 2000:0000 (chaine entiere)
            mov ax, [di + 20]
            shl eax, 16
            mov ax, [di + 26]
            mov word [dap_seg], 0x2000
    .lclus: push eax
            call clus_lba
            movzx cx, byte [0x7C0D]
    .lsec:  mov word [dap_off], 0
            call read
            add word [dap_seg], 32
            inc eax
            loop .lsec
            pop eax
            call fat_next
            cmp eax, 0x0FFFFFF8
            jb .lclus
            ; bloc d'information d'amorcage pour OS2LDR
            mov di, 0x500
            mov cx, 0x50
            xor al, al
            rep stosb
            mov word [0x500], 0x424F    ; 'OB'
            mov dl, [0x7C40]
            mov [0x502], dl
            mov word [0x534], 0x5446    ; 'FT' : demarrage d'une partition FAT32
            mov eax, [0x7C1C]
            mov [0x538], eax
            jmp 0x2000:0x0000

    ; eax = cluster -> eax = LBA absolu de son premier secteur
    clus_lba:
            sub eax, 2
            movzx ecx, byte [0x7C0D]
            mul ecx
            add eax, [datalba]
            ret

    ; eax = cluster -> eax = cluster suivant (FAT32)
    fat_next:
            shl eax, 2
            mov bx, ax
            and bx, 511
            shr eax, 9
            add eax, [fatlba]
            push bx
            push word [dap_seg]
            mov word [dap_seg], 0
            mov word [dap_off], 0x8000
            call read
            pop word [dap_seg]
            pop bx
            mov eax, [bx + 0x8000]
            and eax, 0x0FFFFFFF
            ret

    ; lire le secteur eax (INT 13h etendue) vers dap_seg:dap_off
    read:   pushad
            mov [dap_lba], eax
            mov si, dap
            mov dl, [0x7C40]
            mov ah, 0x42
            int 0x13
            jc .err
            popad
            ret
    .err:   mov si, msg_rd
            jmp fatal

    fatlba  dd 0
    datalba dd 0
    dap     db 16, 0
            dw 1
    dap_off dw 0
    dap_seg dw 0
    dap_lba dd 0, 0
    ldrname db 'OS2LDR     '
    msg_nf  db 'OS2LDR ?', 0
    msg_rd  db 'Erreur E/S', 0
            times 510 - ($ - $$) db 0
            dw 0xAA55
  }
  BootCode : Array[0..419] Of Byte = (
    $FA, $31, $C0, $8E, $D8, $8E, $C0, $8E, $D0, $BC, $00, $7C, $FB, $FC, $88, $16,
    $40, $7C, $66, $0F, $B7, $06, $0E, $7C, $66, $03, $06, $1C, $7C, $66, $A3, $BF,
    $7D, $66, $0F, $B6, $0E, $10, $7C, $66, $8B, $1E, $24, $7C, $66, $01, $D8, $E2,
    $FB, $66, $A3, $C3, $7D, $66, $A1, $2C, $7C, $66, $50, $E8, $C0, $00, $0F, $B6,
    $0E, $0D, $7C, $66, $50, $51, $C7, $06, $CD, $7D, $00, $00, $C7, $06, $CB, $7D,
    $00, $7E, $E8, $F4, $00, $BF, $00, $7E, $80, $3D, $00, $74, $29, $BE, $D7, $7D,
    $B9, $0B, $00, $57, $F3, $A6, $5F, $74, $31, $83, $C7, $20, $81, $FF, $00, $80,
    $72, $E6, $59, $66, $58, $66, $40, $E2, $CA, $66, $58, $E8, $93, $00, $66, $3D,
    $F8, $FF, $FF, $0F, $72, $B3, $BE, $E2, $7D, $AC, $08, $C0, $74, $09, $B4, $0E,
    $BB, $07, $00, $CD, $10, $EB, $F2, $F4, $EB, $FD, $8B, $45, $14, $66, $C1, $E0,
    $10, $8B, $45, $1A, $C7, $06, $CD, $7D, $00, $20, $66, $50, $E8, $4F, $00, $0F,
    $B6, $0E, $0D, $7C, $C7, $06, $CB, $7D, $00, $00, $E8, $8C, $00, $83, $06, $CD,
    $7D, $20, $66, $40, $E2, $EE, $66, $58, $E8, $46, $00, $66, $3D, $F8, $FF, $FF,
    $0F, $72, $D7, $BF, $00, $05, $B9, $50, $00, $30, $C0, $F3, $AA, $C7, $06, $00,
    $05, $4F, $42, $8A, $16, $40, $7C, $88, $16, $02, $05, $C7, $06, $34, $05, $46,
    $54, $66, $A1, $1C, $7C, $66, $A3, $38, $05, $EA, $00, $00, $00, $20, $66, $83,
    $E8, $02, $66, $0F, $B6, $0E, $0D, $7C, $66, $F7, $E1, $66, $03, $06, $C3, $7D,
    $C3, $66, $C1, $E0, $02, $89, $C3, $81, $E3, $FF, $01, $66, $C1, $E8, $09, $66,
    $03, $06, $BF, $7D, $53, $FF, $36, $CD, $7D, $C7, $06, $CD, $7D, $00, $00, $C7,
    $06, $CB, $7D, $00, $80, $E8, $11, $00, $8F, $06, $CD, $7D, $5B, $66, $8B, $87,
    $00, $80, $66, $25, $FF, $FF, $FF, $0F, $C3, $66, $60, $66, $A3, $CF, $7D, $BE,
    $C7, $7D, $8A, $16, $40, $7C, $B4, $42, $CD, $13, $72, $03, $66, $61, $C3, $BE,
    $EB, $7D, $E9, $24, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $10, $00, $01,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $4F, $53, $32,
    $4C, $44, $52, $20, $20, $20, $20, $20, $4F, $53, $32, $4C, $44, $52, $20, $3F,
    $00, $45, $72, $72, $65, $75, $72, $20, $45, $2F, $53, $00, $00, $00, $00, $00,
    $00, $00, $00, $00);

{ Ecrire N secteurs de zeros a partir de S (ecriture directe) }
Function FmZero(V, S, N : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := NO_ERROR;
  FillMem(FmBuf, 32768, 0);
  While (R = NO_ERROR) And (N > 0) Do
  Begin
    K := Min(N, 64);
    R := DevIO(V, DVIO_OPWRITE, S, K, FmBuf);
    S := S + K; N := N - K;
  End;
  FmZero := R;
End;

{ Copier le code d'amorcage FAT32 dans le secteur d'amorce en A }
Procedure PutBootCode(A : LongInt);
Var I : LongInt;
Begin
  WrB(A, $EB); WrB(A + 1, $58); WrB(A + 2, $90);
  For I := 0 To 419 Do WrB(A + $5A + I, BootCode[I]);
  WrB(A + 510, $55); WrB(A + 511, $AA);
End;

{ Formater le volume V (Lbl : nom de volume ; Hid : debut de la
  partition sur le disque, mis dans le BPB pour le code d'amorcage) }
Function FormatVol(V : LongInt; Lbl : String; Hid : LongInt) : LongInt;
Var Tot, Ft, Spc, Rsvd, RootCnt, RootSecs, FatSz, NCl, T1, T2, R, A, I, Heads, Ser, Now : LongInt;
    U : String;
Begin
  R := NO_ERROR;
  IoErr := NO_ERROR;
  Tot := Vols[V].TotSec;
  If (Tot < 128) Or (FmBuf = 0) Then
  Begin
    If FmBuf = 0 Then FormatVol := ERROR_NOT_ENOUGH_MEMORY Else FormatVol := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  If Hid < 0 Then Hid := 0;
  Heads := 16;
  If Vols[V].PVpfsi <> 0 Then
    If (RdL(Vols[V].PVpfsi + 20) > 0) And (RdL(Vols[V].PVpfsi + 20) <= 255) Then Heads := RdL(Vols[V].PVpfsi + 20);
  { FAT32 : taille de cluster de Microsoft }
  Ft := 32;
  If Tot <= 532480 Then Spc := 1
  Else If Tot <= 16777216 Then Spc := 8
  Else If Tot <= 33554432 Then Spc := 16
  Else If Tot <= 67108864 Then Spc := 32
  Else Spc := 64;
  Rsvd := 32;
  RootCnt := 0;
  T1 := Tot - Rsvd;
  T2 := (256 * Spc + 2) Div 2;
  FatSz := (T1 + T2 - 1) Div T2;
  NCl := (Tot - Rsvd - 2 * FatSz) Div Spc;
  If NCl < 65525 Then
  Begin
    { FAT16 (racine fixe de 512 entrees), FAT12 sous 4085 clusters }
    Rsvd := 1;
    RootCnt := 512;
    RootSecs := 32;
    Spc := 1;
    Repeat
      T1 := Tot - Rsvd - RootSecs;
      NCl := T1 Div Spc;
      If NCl < 4085 Then Ft := 12 Else Ft := 16;
      If Ft = 16 Then FatSz := ((NCl + 2) * 2 + 511) Div 512
      Else FatSz := ((NCl + 2) * 3 Div 2 + 1 + 511) Div 512;
      NCl := (T1 - 2 * FatSz) Div Spc;
      If NCl > 65524 Then Spc := Spc * 2;
    Until (NCl <= 65524) Or (Spc > 64);
    If (Ft = 16) And (NCl < 4085) Then Ft := 12;
    If Ft = 12 Then FatSz := ((NCl + 2) * 3 Div 2 + 1 + 511) Div 512;
    If (NCl < 16) Or (Spc > 64) Then
    Begin
      FormatVol := ERROR_INVALID_PARAMETER;
      Exit;
    End;
  End
  Else
    RootSecs := 0;
  Now := NowUnix;
  Ser := Now Xor (Tot Shl 7) Xor $4F53325A;
  U := UpStr(Copy(Trim(Lbl), 1, 11));
  { zones systeme a zero : secteurs reserves, FAT, racine fixe, premier
    cluster (racine FAT32) }
  R := FmZero(V, 0, Rsvd + 2 * FatSz + RootSecs);
  If (R = NO_ERROR) And (Ft = 32) Then R := FmZero(V, Rsvd + 2 * FatSz, Spc);
  { secteur d'amorce }
  If R = NO_ERROR Then
  Begin
    A := FmBuf;
    FillMem(A, 512, 0);
    WrB(A, $EB); WrB(A + 2, $90);
    If Ft = 32 Then WrB(A + 1, $58) Else WrB(A + 1, $3C);
    For I := 0 To 7 Do WrB(A + 3 + I, Ord('OS2-ZERO'[I + 1]));
    WrW(A + 11, 512);
    WrB(A + 13, Spc);
    WrW(A + 14, Rsvd);
    WrB(A + 16, 2);
    WrW(A + 17, RootCnt);
    If (Ft <> 32) And (Tot < 65536) Then WrW(A + 19, Tot) Else WrL(A + 32, Tot);
    WrB(A + 21, $F8);
    WrW(A + 24, 63);
    WrW(A + 26, Heads);
    WrL(A + 28, Hid);
    If Ft = 32 Then
    Begin
      WrL(A + 36, FatSz);
      WrL(A + 44, 2);
      WrW(A + 48, 1);
      WrW(A + 50, 6);
      I := 64;
    End
    Else
    Begin
      WrW(A + 22, FatSz);
      I := 36;
    End;
    WrB(A + I, $80);
    WrB(A + I + 2, $29);
    WrL(A + I + 3, Ser);
    FillMem(A + I + 7, 11, 32);
    If U = '' Then
    Begin
      For T1 := 1 To 7 Do WrB(A + I + 6 + T1, Ord('NO NAME'[T1]));
    End
    Else
      For T1 := 1 To Length(U) Do WrB(A + I + 6 + T1, Ord(U[T1]));
    If Ft = 32 Then
    Begin
      For T1 := 1 To 8 Do WrB(A + I + 17 + T1, Ord('FAT32   '[T1]));
      PutBootCode(A);
    End
    Else
    Begin
      If Ft = 16 Then U := 'FAT16   ' Else U := 'FAT12   ';
      For T1 := 1 To 8 Do WrB(A + I + 17 + T1, Ord(U[T1]));
      { pas de code d'amorcage : INT 18h (le BIOS essaie l'unite suivante) }
      WrB(A + $3E, $CD); WrB(A + $3F, $18);
      WrB(A + 510, $55); WrB(A + 511, $AA);
    End;
    R := DevIO(V, DVIO_OPWRITE, 0, 1, A);
    If (R = NO_ERROR) And (Ft = 32) Then R := DevIO(V, DVIO_OPWRITE, 6, 1, A);
  End;
  { FSInfo (FAT32) et sa copie }
  If (R = NO_ERROR) And (Ft = 32) Then
  Begin
    A := FmBuf;
    FillMem(A, 512, 0);
    WrL(A, $41615252);
    WrL(A + 484, $61417272);
    WrL(A + 488, NCl - 1);
    WrL(A + 492, 3);
    WrL(A + 508, LongInt($AA550000));
    R := DevIO(V, DVIO_OPWRITE, 1, 1, A);
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 7, 1, A);
    { secteur 2 : fin du code d'amorcage de Windows (signature seule) }
    FillMem(A, 512, 0);
    WrL(A + 508, LongInt($AA550000));
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 2, 1, A);
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, 8, 1, A);
  End;
  { debut des deux FAT : support, etat propre, fin de chaine de la racine }
  If R = NO_ERROR Then
  Begin
    A := FmBuf;
    FillMem(A, 512, 0);
    Case Ft Of
      32 :
        Begin
          WrL(A, $0FFFFFF8);
          WrL(A + 4, $0FFFFFFF);
          WrL(A + 8, $0FFFFFFF);
        End;
      16 :
        Begin
          WrW(A, $FFF8);
          WrW(A + 2, $FFFF);
        End;
    Else
      WrB(A, $F8); WrB(A + 1, $FF); WrB(A + 2, $FF);
    End;
    R := DevIO(V, DVIO_OPWRITE, Rsvd, 1, A);
    If R = NO_ERROR Then R := DevIO(V, DVIO_OPWRITE, Rsvd + FatSz, 1, A);
  End;
  { nom de volume dans la racine }
  If (R = NO_ERROR) And (Trim(Lbl) <> '') Then
  Begin
    U := UpStr(Copy(Trim(Lbl), 1, 11));
    A := FmBuf;
    FillMem(A, 512, 0);
    FillMem(A, 11, 32);
    For I := 1 To Length(U) Do WrB(A + I - 1, Ord(U[I]));
    WrB(A + 11, ATTR_LABEL);
    T1 := UnixToDos(Now);
    WrW(A + 22, T1 And $FFFF);
    WrW(A + 24, (T1 Shr 16) And $FFFF);
    R := DevIO(V, DVIO_OPWRITE, Rsvd + 2 * FatSz, 1, A);
  End;
  FormatVol := R;
End;

{ Ecrire le code d'amorcage FAT32 dans le secteur d'amorce (et sa copie)
  d'un volume monte ; Hid >= 0 : nouveau debut de la partition }
Function WriteBoot(V, Hid : LongInt) : LongInt;
Var A, Bs, Sec : LongInt;
Begin
  If Vols[V].FatType <> 32 Then
  Begin
    WriteBoot := ERROR_NOT_SUPPORTED;
    Exit;
  End;
  IoErr := NO_ERROR;
  For Bs := 0 To 1 Do
    If (Bs = 0) Or (Vols[V].Rsvd > 6) Then
    Begin
      If Bs = 0 Then Sec := 0 Else Sec := 6;
      A := SecGet(V, Sec);
      If (Bs = 0) Or ((RdB(A + 510) = $55) And (RdB(A + 511) = $AA)) Then
      Begin
        PutBootCode(A);
        If Hid >= 0 Then WrL(A + 28, Hid);
        SecMarkRaw(V, Sec);
      End;
    End;
  WriteBoot := VolCommit(V);
End;

{ --- verification (CHKDSK) --- }
{ Une carte des clusters (1 bit par cluster) est remplie en parcourant
  l'arbre des repertoires depuis la racine : chaque chaine est suivie
  dans la FAT. Sont signales (et corriges si Fix) : chaine coupee ou trop
  courte pour la taille (taille reduite), chaine trop longue (coupee a
  la taille), clusters croises (le second fichier est coupe), repertoire
  qui boucle, puis clusters perdus (alloues sans proprietaire : liberes).
  Le nombre de clusters libres est recompte. }

Var
  ChkMap   : LongInt;                      { carte des clusters (tas) }
  ChkStack : Array[0..255] Of LongInt;     { repertoires a parcourir }
  ChkSp    : LongInt;

Function MapGet(C : LongInt) : Boolean;
Begin
  MapGet := (RdB(ChkMap + C Shr 3) And (1 Shl (C And 7))) <> 0;
End;

Procedure MapSet(C : LongInt);
Begin
  WrB(ChkMap + C Shr 3, RdB(ChkMap + C Shr 3) Or (1 Shl (C And 7)));
End;

{ Suivre la chaine C : au plus Lim clusters marques (Lim < 0 : toute la
  chaine) ; rend le nombre de clusters ; Bad : chaine coupee, croisee ou
  trop longue. Fix : la chaine est terminee au dernier cluster garde. }
Function ChkChain(V, C, Lim : LongInt; Fix : Boolean; Var Bad : Boolean) : LongInt;
Var K, Prev, Nx : LongInt;
Begin
  K := 0; Prev := 0;
  Bad := False;
  While ClusOk(V, C) And Not Bad Do
  Begin
    If (Lim >= 0) And (K >= Lim) Then
    Begin
      { chaine plus longue que la taille }
      Bad := True;
      If Fix And (Prev <> 0) Then FatSet(V, Prev, FAT_EOC);
    End
    Else If MapGet(C) Then
    Begin
      { cluster croise (ou boucle) }
      Bad := True;
      If Fix And (Prev <> 0) Then FatSet(V, Prev, FAT_EOC);
    End
    Else
    Begin
      MapSet(C);
      Inc(K);
      Nx := FatGet(V, C);
      If Nx = FAT_EOC Then C := 0
      Else If Not ClusOk(V, Nx) Then
      Begin
        { lien invalide (libre, defectueux ou hors du volume) }
        Bad := True;
        If Fix Then FatSet(V, C, FAT_EOC);
      End
      Else
      Begin
        Prev := C;
        C := Nx;
      End;
    End;
  End;
  ChkChain := K;
End;

Function CheckVol(V : LongInt; Fix : Boolean; Var Lost : LongInt) : LongInt;
Var Dir, Idx, K, Need, Sz, S, N, Per, I, E, C, Cb : LongInt; Bad, IsDir : Boolean;
Begin
  ChkErrors := 0; ChkLost := 0; ChkDirs := 0; ChkFiles := 0; ChkRecs := 0; ChkUsed := 0;
  Lost := 0;
  IoErr := NO_ERROR;
  If FmBuf = 0 Then
  Begin
    CheckVol := ERROR_NOT_ENOUGH_MEMORY;
    Exit;
  End;
  ChkMap := HAlloc((Vols[V].NClus + 2) Div 8 + 16);
  If ChkMap = 0 Then
  Begin
    CheckVol := ERROR_NOT_ENOUGH_MEMORY;
    Exit;
  End;
  Cb := Vols[V].Cb;
  DcVol := -1;
  { racine }
  If Vols[V].FatType = 32 Then
  Begin
    K := ChkChain(V, Vols[V].Root, -1, Fix, Bad);
    If Bad Then Inc(ChkErrors);
  End;
  ChkSp := 0;
  ChkStack[0] := Vols[V].Root;
  ChkSp := 1;
  While (ChkSp > 0) And (IoErr = NO_ERROR) Do
  Begin
    Dec(ChkSp);
    Dir := ChkStack[ChkSp];
    Inc(ChkDirs);
    Idx := 0;
    While DirNext(V, Dir, Idx) Do
    Begin
      ChkRecs := ChkRecs + DeNE;
      IsDir := DeIsDir;
      If IsDir Then
      Begin
        If ClusOk(V, DeCl) And Not MapGet(DeCl) Then
        Begin
          K := ChkChain(V, DeCl, -1, Fix, Bad);
          If Bad Then Inc(ChkErrors);
          If ChkSp <= 255 Then
          Begin
            ChkStack[ChkSp] := DeCl;
            Inc(ChkSp);
          End;
        End
        Else
        Begin
          { repertoire sans cluster, ou deja vu (boucle, croisement) }
          Inc(ChkErrors);
          If Fix Then
          Begin
            DirErase(V, Dir, DeIdx, DeNE);
            DcVol := -1;
          End;
        End;
      End
      Else
      Begin
        Inc(ChkFiles);
        Sz := DeSz;
        If Sz = 0 Then Need := 0 Else Need := (Sz - 1) Div Cb + 1;
        If ClusOk(V, DeCl) And (Need > 0) Then
        Begin
          K := ChkChain(V, DeCl, Need, Fix, Bad);
          If Bad Or (K < Need) Then
          Begin
            Inc(ChkErrors);
            If Fix And (K < Need) Then
            Begin
              { taille ramenee aux clusters presents }
              If K = 0 Then EntSet(V, Dir, DeIdx, 0, 0, -1, -1, -1, -1)
              Else EntSet(V, Dir, DeIdx, -1, K * Cb, -1, -1, -1, -1);
            End;
          End;
        End
        Else If (Need > 0) Or ((DeCl <> 0) And (Need = 0)) Then
        Begin
          { taille sans cluster, cluster invalide, ou fichier vide qui
            garde des clusters (ils deviennent perdus) }
          Inc(ChkErrors);
          If Fix Then EntSet(V, Dir, DeIdx, 0, 0, -1, -1, -1, -1);
        End;
      End;
    End;
  End;
  { clusters perdus : FAT lue par blocs (comme CountFree) }
  If IoErr = NO_ERROR Then
  Begin
    VolCommit(V);
    If Vols[V].FatType = 32 Then Per := 128
    Else If Vols[V].FatType = 16 Then Per := 256
    Else Per := 0;
    If Per = 0 Then
    Begin
      For C := 2 To Vols[V].NClus + 1 Do
      Begin
        E := FatGet(V, C);
        If MapGet(C) Then Inc(ChkUsed)
        Else If (E <> 0) And (E <> FAT_BAD) Then
        Begin
          Inc(Lost);
          If Fix Then FatSet(V, C, 0);
        End;
      End;
    End
    Else
    Begin
      C := 0; S := 0;
      N := (Vols[V].NClus + 2 + Per - 1) Div Per;
      I := Vols[V].ActFat;
      If I < 0 Then I := 0;
      While (S < N) And (IoErr = NO_ERROR) Do
      Begin
        K := Min(N - S, 64);
        If DevIO(V, DVIO_OPREAD, Vols[V].Rsvd + I * Vols[V].FatSz + S, K, FmBuf) <> NO_ERROR Then Break;
        For Idx := 0 To K * Per - 1 Do
        Begin
          If (C >= 2) And (C < Vols[V].NClus + 2) Then
          Begin
            If Per = 128 Then E := RdL(FmBuf + Idx * 4) And $0FFFFFFF Else E := RdW(FmBuf + Idx * 2);
            If MapGet(C) Then Inc(ChkUsed)
            Else If (E <> 0) And Not (((Per = 256) And (E = $FFF7)) Or ((Per = 128) And (E = $0FFFFFF7))) Then
            Begin
              { alloue sans proprietaire (les clusters defectueux restent) }
              Inc(Lost);
              If Fix Then FatSet(V, C, 0);
            End;
          End;
          Inc(C);
        End;
        S := S + K;
      End;
    End;
    ChkLost := Lost;
    If Fix Then
    Begin
      VolCommit(V);
      CountFree(V);
      Vols[V].NextFree := 2;
      Vols[V].FsiDirty := True;
    End;
  End;
  HFree(ChkMap);
  ChkMap := 0;
  DcVol := -1;
  If Fix Then CheckVol := VolDone(V, IoErr) Else CheckVol := IoErr;
End;

{ Partie 11 - Objets fichiers, ouvertures, verrous et notifications    }
{ ==================================================================== }
{ Un objet represente un fichier ouvert (une entree 8.3, designee par sa
  cle) ; chaque ouverture (SFT du noyau) le designe par sa zone SFFSD :
    +0 numero d'ouverture + 1   +4 signature 'FAT3'   +8 cle }

Const
  SFD_MAGIC = $33544146;     { 'FAT3' }

Function ObjFind(V, Rec : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To MaxObj - 1 Do
    If Objs[I].Used And (Objs[I].Vol = V) And (Objs[I].Rec = Rec) Then R := I;
  ObjFind := R;
End;

{ Objet du fichier decrit par l'entree De* (repertoire Dir) }
Function ObjGet(V, Dir : LongInt) : LongInt;
Var I, R, Rec : LongInt;
Begin
  Rec := DeRecV;
  R := ObjFind(V, Rec);
  If R < 0 Then
  Begin
    For I := MaxObj - 1 DownTo 0 Do
      If Not Objs[I].Used Then R := I;
    If R >= 0 Then
    Begin
      Objs[R].Used := True;
      Objs[R].Vol := V;
      Objs[R].Rec := Rec;
      Objs[R].Dir := DeDir;
      Objs[R].Idx := DeIdx;
      Objs[R].NEnt := DeNE;
      Objs[R].Name := DeNm;
      Objs[R].Clus := DeCl;
      If Not ClusOk(V, DeCl) Then Objs[R].Clus := 0;
      Objs[R].Size := DeSz;
      Objs[R].Attr := DeAt;
      Objs[R].CTime := DeCT;
      Objs[R].ATime := DeAcc;
      Objs[R].MTime := DeMT;
      Objs[R].Refs := 0;
      Objs[R].Dirty := False;
      Objs[R].Swap := False;
      Objs[R].CIdx := -1;
      Objs[R].CClus := 0;
    End;
  End;
  If R >= 0 Then Inc(Objs[R].Refs);
  ObjGet := R;
End;

{ Ecrire premier cluster, taille, attributs et dates de l'objet dans
  son entree 8.3, puis les secteurs modifies du volume }
Function ObjSync(O : LongInt) : LongInt;
Var R, V : LongInt;
Begin
  R := NO_ERROR;
  If Objs[O].Used And Objs[O].Dirty Then
  Begin
    V := Objs[O].Vol;
    If Vols[V].RO Then R := ERROR_WRITE_PROTECT
    Else
    Begin
      IoErr := NO_ERROR;
      R := EntSet(V, Objs[O].Dir, Objs[O].Idx, Objs[O].Clus, Objs[O].Size, Objs[O].Attr,
                  Objs[O].CTime, Objs[O].ATime, Objs[O].MTime);
      If R = NO_ERROR Then R := IoErr;
      R := VolDone(V, R);
    End;
    If R = NO_ERROR Then Objs[O].Dirty := False;
  End;
  ObjSync := R;
End;

{ Derniere fermeture : l'objet est libere et le volume vide (FSInfo, bit
  "ferme proprement") }
Procedure ObjRelease(O : LongInt);
Var I, V : LongInt;
Begin
  If (O < 0) Or (O >= MaxObj) Then Exit;
  If Not Objs[O].Used Then Exit;
  Dec(Objs[O].Refs);
  If Objs[O].Refs <= 0 Then
  Begin
    ObjSync(O);
    V := Objs[O].Vol;
    Objs[O].Used := False;
    For I := 0 To MaxLock - 1 Do
      If Locks[I].Used And (Locks[I].Obj = O) Then Locks[I].Used := False;
    If Vols[V].Dirty Then FlushVol(V);
  End;
End;

{ Fichier en cours d'utilisation ? }
Function InUse(V, Rec : LongInt) : Boolean;
Begin
  InUse := ObjFind(V, Rec) >= 0;
End;

{ Acces : 0 lecture, 1 ecriture, 2 les deux ; partage : 1 refus total,
  2 refus d'ecriture, 3 refus de lecture, 4 (ou 0) aucun refus }
Function WantsRead(Mode : LongInt) : Boolean;
Begin
  WantsRead := ((Mode And 7) = 0) Or ((Mode And 7) = 2);
End;

Function WantsWrite(Mode : LongInt) : Boolean;
Begin
  WantsWrite := ((Mode And 7) = 1) Or ((Mode And 7) = 2);
End;

Function DeniesRead(Mode : LongInt) : Boolean;
Begin
  DeniesRead := (((Mode Shr 4) And 7) = 1) Or (((Mode Shr 4) And 7) = 3);
End;

Function DeniesWrite(Mode : LongInt) : Boolean;
Begin
  DeniesWrite := (((Mode Shr 4) And 7) = 1) Or (((Mode Shr 4) And 7) = 2);
End;

{ Nouvelle ouverture de l'objet O ; rend son numero ou -1 (LastErr) }
Function OpenNew(O, Mode, Sffsi : LongInt) : LongInt;
Var I, R, M : LongInt;
Begin
  R := -1;
  LastErr := NO_ERROR;
  For I := 0 To MaxOpen - 1 Do
    If Opens[I].Used And (Opens[I].Obj = O) Then
    Begin
      M := Opens[I].Mode;
      If (WantsRead(Mode) And DeniesRead(M)) Or (WantsWrite(Mode) And DeniesWrite(M)) Or
         (WantsRead(M) And DeniesRead(Mode)) Or (WantsWrite(M) And DeniesWrite(Mode)) Then
        LastErr := ERROR_SHARING_VIOLATION;
    End;
  If LastErr = NO_ERROR Then
  Begin
    For I := MaxOpen - 1 DownTo 0 Do
      If Not Opens[I].Used Then R := I;
    If R < 0 Then LastErr := ERROR_TOO_MANY_OPEN_FILES
    Else
    Begin
      Opens[R].Used := True;
      Opens[R].Obj := O;
      Opens[R].Mode := Mode;
      Opens[R].Sffsi := Sffsi;
      Opens[R].Pid := RdL(Sffsi + 32);
    End;
  End;
  OpenNew := R;
End;

{ Ouverture designee par la zone SFFSD, ou -1 }
Function OpenOf(Sffsd : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  If Sffsd <> 0 Then
    If RdL(Sffsd + 4) = SFD_MAGIC Then
    Begin
      I := RdL(Sffsd) - 1;
      If (I >= 0) And (I < MaxOpen) Then
        If Opens[I].Used Then R := I;
    End;
  OpenOf := R;
End;

{ Verrous : la plage [Ofs, Ofs+Len) chevauche-t-elle un verrou pose par
  une autre ouverture ? Exclusive : acces en ecriture ou verrou exclusif
  (sinon seuls les verrous exclusifs des autres genent) }
Function LockConflict(O, Owner, Ofs, Len : LongInt; Exclusive : Boolean) : Boolean;
Var I : LongInt; R : Boolean;
Begin
  R := False;
  If Len > 0 Then
    For I := 0 To MaxLock - 1 Do
      If Locks[I].Used And (Locks[I].Obj = O) And (Locks[I].Owner <> Owner) Then
        If (Ofs < Locks[I].Ofs + Locks[I].Len) And (Locks[I].Ofs < Ofs + Len) Then
          If Exclusive Or Not Locks[I].Shared Then R := True;
  LockConflict := R;
End;

{ Journal des modifications (DosFindNotify) }
Procedure LogChange(V, Dir, Action : LongInt; Name : String);
Var I : LongInt;
Begin
  I := LogCount Mod MaxLog;
  ChgLog[I].Vol := V;
  ChgLog[I].Dir := Dir;
  ChgLog[I].Action := Action;
  ChgLog[I].Name := Name;
  Inc(LogCount);
End;

{ ==================================================================== }
{ ==================================================================== }
{ Partie 12 - Lecture et ecriture des donnees                          }
{ ==================================================================== }
{ Les donnees d'un fichier sont dans la chaine de clusters qui commence
  a Objs[O].Clus. Le dernier cluster atteint (rang CIdx, numero CClus)
  est memorise : une lecture sequentielle ne relit pas toute la chaine.
  Les clusters qui se suivent sur le disque sont lus ou ecrits en un seul
  transfert ; seuls les secteurs partiels passent par IoBuf. }

{ Numero du cluster de rang K du fichier (0 : au-dela de la chaine) }
Function ClusAt(O, K : LongInt) : LongInt;
Var V, I, C : LongInt;
Begin
  V := Objs[O].Vol;
  If (Objs[O].CIdx >= 0) And (Objs[O].CIdx <= K) And ClusOk(V, Objs[O].CClus) Then
  Begin
    I := Objs[O].CIdx;
    C := Objs[O].CClus;
  End
  Else
  Begin
    I := 0;
    C := Objs[O].Clus;
  End;
  While (I < K) And ClusOk(V, C) Do
  Begin
    C := FatGet(V, C);
    Inc(I);
  End;
  If Not ClusOk(V, C) Then C := 0
  Else
  Begin
    Objs[O].CIdx := I;
    Objs[O].CClus := C;
  End;
  ClusAt := C;
End;

{ Nombre de clusters pour E octets }
Function ClusFor(V, E : LongInt) : LongInt;
Begin
  If E <= 0 Then ClusFor := 0 Else ClusFor := ((E - 1) Shr Vols[V].CbShift) + 1;
End;

{ Transferer N octets a la position FPos (clusters deja alloues) ; Cnt :
  octets transferes }
Function XferAt(O, FPos, Buf, N : LongInt; Wr : Boolean; Var Cnt : LongInt) : LongInt;
Var V, R, K, Off, C, Run, Need, SecIn, BOff, Sec, Avail, L, Nx, A : LongInt; Small : Boolean;
Begin
  V := Objs[O].Vol;
  R := NO_ERROR;
  Cnt := 0;
  Small := N < 8192;
  While (R = NO_ERROR) And (N > 0) Do
  Begin
    K := FPos Shr Vols[V].CbShift;
    Off := FPos And (Vols[V].Cb - 1);
    C := ClusAt(O, K);
    If C = 0 Then R := ERROR_INVALID_DATA
    Else
    Begin
      { clusters contigus qui suivent (au plus ceux qu'il faut) }
      Need := ((Off + N - 1) Shr Vols[V].CbShift) + 1;
      Run := 1;
      While (Run < Need) And (Run < 4096) Do
      Begin
        Nx := FatGet(V, C + Run - 1);
        If Nx = C + Run Then Inc(Run) Else Need := Run;
      End;
      { repere de ClusAt sur le cluster courant (pas sur la fin de la
        suite : le secteur suivant peut etre encore dans celui-ci) }
      Objs[O].CIdx := K;
      Objs[O].CClus := C;
      SecIn := Off Shr 9;
      BOff := Off And 511;
      Sec := ClusSec(V, C) + SecIn;
      Avail := Run * Vols[V].Spc - SecIn;
      If (BOff <> 0) Or (N < 512) Or (Wr And Small) Then
      Begin
        { secteur partiel, ou petite ecriture (les blocs de 1000 octets
          de CMD.EXE) : par l'antememoire, videe par groupes de secteurs
          consecutifs ; un secteur au-dela de la fin du fichier n'est
          pas relu }
        L := Min(512 - BOff, N);
        IoErr := NO_ERROR;
        If Wr And ((L = 512) Or (FPos - BOff >= Objs[O].Size)) Then A := SecNew(V, Sec)
        Else A := SecGet(V, Sec);
        R := IoErr;
        If R = NO_ERROR Then
          If Wr Then
          Begin
            MoveMem(Buf + Cnt, A + BOff, L);
            SecMark(V, Sec);
          End
          Else
            MoveMem(A + BOff, Buf + Cnt, L);
      End
      Else
      Begin
        L := Min(N Shr 9, Avail);
        R := DataIO(V, Sec, L, Buf + Cnt, Wr);
        L := L Shl 9;
      End;
      If R = NO_ERROR Then
      Begin
        FPos := FPos + L;
        Cnt := Cnt + L;
        N := N - L;
      End;
    End;
  End;
  XferAt := R;
End;

{ La chaine du fichier doit compter au moins Need clusters ; Have :
  clusters disponibles a la fin (moins que Need si le volume est plein).
  Les clusters deja chaines au-dela de la taille sont repris. }
Function Grow(O, Need : LongInt; Var Have : LongInt) : LongInt;
Var V, Cur, Last, C, Cur0, Last0 : LongInt;
Begin
  Grow := NO_ERROR;
  V := Objs[O].Vol;
  Cur := ClusFor(V, Objs[O].Size);
  Have := Cur;
  If Need <= Cur Then Exit;
  If Cur = 0 Then Last := 0 Else Last := ClusAt(O, Cur - 1);
  If (Cur > 0) And (Last = 0) Then
  Begin
    Grow := ERROR_INVALID_DATA;
    Exit;
  End;
  Cur0 := Cur; Last0 := Last;
  While Cur < Need Do
  Begin
    If Last = 0 Then C := Objs[O].Clus Else C := FatGet(V, Last);
    If Not ClusOk(V, C) Then
    Begin
      C := FatAlloc(V, Last, False);
      If C = 0 Then
      Begin
        Have := Cur;
        Grow := ERROR_DISK_FULL;
        Exit;
      End;
      If Last = 0 Then
      Begin
        Objs[O].Clus := C;
        Objs[O].Dirty := True;
      End;
    End;
    Last := C;
    Inc(Cur);
  End;
  Have := Cur;
  { le repere de ClusAt reste sur l'ancien dernier cluster : l'ecriture
    qui suit commence le plus souvent dans celui-ci (sinon chaque bloc
    qui franchit un cluster reparcourait toute la chaine) }
  If Cur0 > 0 Then
  Begin
    Objs[O].CIdx := Cur0 - 1;
    Objs[O].CClus := Last0;
  End
  Else
  Begin
    Objs[O].CIdx := 0;
    Objs[O].CClus := Objs[O].Clus;
  End;
End;

Function ReadData(O, FPos, Buf, N : LongInt; Var Got : LongInt) : LongInt;
Begin
  Got := 0;
  ReadData := NO_ERROR;
  If (FPos < 0) Or (N <= 0) Or (FPos >= Objs[O].Size) Then Exit;
  If N > Objs[O].Size - FPos Then N := Objs[O].Size - FPos;
  IoErr := NO_ERROR;
  ReadData := XferAt(O, FPos, Buf, N, False, Got);
End;

Function SetSize(O, NewSize : LongInt) : LongInt; Forward;

{ Ecrire N octets a la position FPos (le fichier grandit au besoin ;
  le trou eventuel est rempli de zeros) }
Function WriteData(O, FPos, Buf, N : LongInt; Var Done : LongInt) : LongInt;
Var V, R, E, Have, Cap : LongInt; Full : Boolean;
Begin
  Done := 0;
  V := Objs[O].Vol;
  If Vols[V].RO Then
  Begin
    WriteData := ERROR_WRITE_PROTECT;
    Exit;
  End;
  If FPos < 0 Then
  Begin
    WriteData := ERROR_NEGATIVE_SEEK;
    Exit;
  End;
  WriteData := NO_ERROR;
  If N <= 0 Then Exit;
  { 2 Go - 1 octet au plus }
  E := FPos + N;
  If E < FPos Then
  Begin
    N := $7FFFFFFF - FPos;
    E := $7FFFFFFF;
  End;
  IoErr := NO_ERROR;
  R := NO_ERROR;
  Full := False;
  If FPos > Objs[O].Size Then R := SetSize(O, FPos);
  If R = NO_ERROR Then
  Begin
    R := Grow(O, ClusFor(V, E), Have);
    If R = ERROR_DISK_FULL Then
    Begin
      { ce qui tient dans les clusters obtenus }
      Full := True;
      If Have >= ($7FFFFFFF Shr Vols[V].CbShift) Then Cap := $7FFFFFFF
      Else Cap := Have Shl Vols[V].CbShift;
      If Cap > FPos Then
      Begin
        N := Min(N, Cap - FPos);
        R := NO_ERROR;
      End;
    End;
  End;
  If R = NO_ERROR Then R := XferAt(O, FPos, Buf, N, True, Done);
  If Done > 0 Then
  Begin
    If FPos + Done > Objs[O].Size Then Objs[O].Size := FPos + Done;
    Objs[O].MTime := NowUnix;
    Objs[O].Attr := Objs[O].Attr Or ATTR_ARCHIVE;
    Objs[O].Dirty := True;
  End;
  If (R = NO_ERROR) And Full And (Done = 0) Then R := ERROR_DISK_FULL;
  { la FAT et les secteurs partiels restent dans l'antememoire jusqu'a
    la fermeture du fichier, FS_COMMIT, FS_FLUSHBUF ou leur remplacement
    dans l'antememoire (le volume est deja marque mal ferme) }
  If (R = NO_ERROR) And (IoErr <> NO_ERROR) Then R := IoErr;
  WriteData := R;
End;

{ Changer la taille du fichier : troncature (clusters liberes) ou
  extension (clusters alloues et remplis de zeros) }
Function SetSize(O, NewSize : LongInt) : LongInt;
Var V, R, Keep, L, Nx, Have, P, K, Cnt : LongInt;
Begin
  V := Objs[O].Vol;
  If NewSize < 0 Then
  Begin
    SetSize := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  If Vols[V].RO Then
  Begin
    SetSize := ERROR_WRITE_PROTECT;
    Exit;
  End;
  IoErr := NO_ERROR;
  R := NO_ERROR;
  If NewSize < Objs[O].Size Then
  Begin
    Keep := ClusFor(V, NewSize);
    If Keep = 0 Then
    Begin
      If ClusOk(V, Objs[O].Clus) Then FatFreeChain(V, Objs[O].Clus);
      Objs[O].Clus := 0;
    End
    Else
    Begin
      L := ClusAt(O, Keep - 1);
      If L <> 0 Then
      Begin
        Nx := FatGet(V, L);
        FatSet(V, L, FAT_EOC);
        If ClusOk(V, Nx) Then FatFreeChain(V, Nx);
      End;
    End;
    Objs[O].CIdx := -1;
    Objs[O].Size := NewSize;
  End
  Else If NewSize > Objs[O].Size Then
  Begin
    R := Grow(O, ClusFor(V, NewSize), Have);
    If R = NO_ERROR Then
    Begin
      { zeros de l'ancienne fin a la nouvelle }
      FillMem(LongInt(@ZeroBuf), 4096, 0);
      P := Objs[O].Size;
      While (R = NO_ERROR) And (P < NewSize) Do
      Begin
        K := Min(NewSize - P, 4096 - (P And 4095));
        R := XferAt(O, P, LongInt(@ZeroBuf), K, True, Cnt);
        P := P + Cnt;
        If Cnt = 0 Then P := NewSize;
      End;
      If R = NO_ERROR Then Objs[O].Size := NewSize;
    End;
  End;
  If R = NO_ERROR Then
  Begin
    Objs[O].MTime := NowUnix;
    Objs[O].Attr := Objs[O].Attr Or ATTR_ARCHIVE;
    Objs[O].Dirty := True;
  End;
  SetSize := VolDone(V, R);
End;

{ Partie 13 - Points d'entree FS_*                                     }
{ ==================================================================== }

{ --- utilitaires communs --- }

{ Tampons du pilote (tas partage), alloues au premier besoin }
Procedure InitBufs;
Begin
  If CacheData = 0 Then CacheData := HAlloc(CacheMax * 512);
  If FmBuf = 0 Then FmBuf := HAlloc(32768);
End;

{ Volume d'une operation sur un chemin : hVPB du CDFSI, sinon la lettre
  d'unite du chemin }
Function VolOf(Pcdfsi, PName : LongInt) : LongInt;
Var V, I, D : LongInt;
Begin
  V := -1;
  If Pcdfsi <> 0 Then V := MVol(RdL(Pcdfsi));
  If (V < 0) And (PName <> 0) Then
    If RdB(PName + 1) = 58 Then
    Begin
      D := Upper[RdB(PName)] - 65;
      For I := 0 To MaxVol - 1 Do
        If Vols[I].Used And Vols[I].Mounted And (Vols[I].Drive = D) Then V := I;
    End;
  VolOf := V;
End;

Procedure PutDT(A, T : LongInt);
Var D : LongInt;
Begin
  D := UnixToDos(T);
  WrW(A, (D Shr 16) And $FFFF);
  WrW(A + 2, D And $FFFF);
End;

{ Date et heure (FDATE, FTIME) en A -> secondes, ou -1 si nulles }
Function GetDT(A : LongInt) : LongInt;
Begin
  If (RdW(A) = 0) And (RdW(A + 2) = 0) Then GetDT := -1
  Else GetDT := DosToUnix((RdW(A) Shl 16) Or RdW(A + 2));
End;

{ Taille allouee (clusters entiers) }
Function AllocOf(V, Size : LongInt) : LongInt;
Var Cb : LongInt;
Begin
  Cb := Vols[V].Cb;
  AllocOf := ((Size + Cb - 1) Div Cb) * Cb;
End;

{ FILESTATUS3 (niveau 1, 24 octets) ou FILESTATUS4 (niveau 2, 28) }
Function PutStatus(V, A, Cb, Level, Attr, Size, C, Ac, M : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := NO_ERROR;
  If (Level = 1) And (Cb < 24) Then R := ERROR_BUFFER_OVERFLOW
  Else If (Level = 2) And (Cb < 28) Then R := ERROR_BUFFER_OVERFLOW
  Else
  Begin
    PutDT(A, C);
    PutDT(A + 4, Ac);
    PutDT(A + 8, M);
    WrL(A + 12, Size);
    WrL(A + 16, AllocOf(V, Size));
    WrL(A + 20, Attr And $37);
    If Level = 2 Then WrL(A + 24, 4);              { pas d'EA : FEA2LIST vide }
  End;
  PutStatus := R;
End;

{ Taille d'une FEA2LIST (EAOP2 : +4 adresse) ; les EA ne sont pas
  enregistres : une liste non vide est refusee }
Function EaListOk(PEaop : LongInt) : LongInt;
Var F : LongInt;
Begin
  EaListOk := NO_ERROR;
  If PEaop <> 0 Then
  Begin
    F := RdL(PEaop + 4);
    If F <> 0 Then
      If RdL(F) > 4 Then EaListOk := ERROR_EAS_NOT_SUPPORTED;
  End;
End;

{ Le fichier passe-t-il le filtre d'attributs de recherche ? (octet bas :
  attributs caches/systeme/repertoire admis ; octet haut : obligatoires) }
Function AttrOk(FAttr, SAttr : LongInt) : Boolean;
Var Must : LongInt;
Begin
  Must := (SAttr Shr 8) And $37;
  AttrOk := ((FAttr And Not SAttr And (ATTR_HIDDEN Or ATTR_SYSTEM Or ATTR_DIRECTORY)) = 0) And
            ((FAttr And Must) = Must);
End;

{ Le repertoire Dir est-il Anc ou un de ses descendants ? }
Function IsInside(V, Dir, Anc : LongInt) : Boolean;
Var X, N : LongInt; R : Boolean;
Begin
  R := False;
  X := Dir;
  N := 0;
  While (N < 64) And Not R Do
  Begin
    If X = Anc Then R := True
    Else If X = Vols[V].Root Then N := 64
    Else X := DirParent(V, X);
    Inc(N);
  End;
  IsInside := R;
End;

{ Informations de l'entree De* (objet O ou -1) }
Procedure DeInfo(V, O : LongInt; Var Attr, Size, C, Ac, M : LongInt);
Begin
  If O >= 0 Then
  Begin
    Attr := Objs[O].Attr; Size := Objs[O].Size;
    C := Objs[O].CTime; Ac := Objs[O].ATime; M := Objs[O].MTime;
  End
  Else
  Begin
    Attr := DeAt; Size := DeSz;
    C := DeCT; Ac := DeAcc; M := DeMT;
  End;
End;

{ Creer un fichier ou un repertoire vide Name dans Dir ; rend sa cle
  (-1 si echec, erreur dans LastErr) ; l'entree creee est dans De* }
Function CreateNode(V, Dir : LongInt; Name : String; Attr : LongInt; IsDir : Boolean) : LongInt;
Var N, R : LongInt;
Begin
  N := -1;
  R := CheckName(Name);
  If R = NO_ERROR Then R := FatCreate(V, Dir, Name, Attr, IsDir);
  If R = NO_ERROR Then
  Begin
    N := DeRecV;
    LogChange(V, Dir, 1, Name);
  End;
  LastErr := R;
  CreateNode := N;
End;

{ Supprimer le fichier (non repertoire) d'entree De* du repertoire Dir }
Function RemoveFile(V, Dir : LongInt) : LongInt;
Var R : LongInt; Name : String;
Begin
  Name := DeNm;
  R := FatRemove(V, False);
  If R = NO_ERROR Then LogChange(V, Dir, 2, Name);
  RemoveFile := R;
End;

{ Remplir le SFFSI d'apres l'objet O }
Procedure FillSffsi(Sffsi, O : LongInt);
Begin
  WrL(Sffsi + 8, UnixToDos(Objs[O].CTime));
  WrL(Sffsi + 12, UnixToDos(Objs[O].ATime));
  WrL(Sffsi + 16, UnixToDos(Objs[O].MTime));
  WrL(Sffsi + 20, Objs[O].Size);
  WrL(Sffsi + 52, Objs[O].Attr And $37);
End;

{ ---------------------------------------------------------------------
  FS_INIT(szParm, pDevHlp, pMiniFSD)
    Initialisation du pilote. szParm : parametres de la ligne IFS=
    (/CACHE:n Ko d'antememoire, 8 a 128 ; /AUTOCHECK:lettres). L'ecriture
    differee des structures demande au moins 16 secteurs d'antememoire. }
Function FS_INIT(PParm, PDevHlp, PMiniFsd : LongInt) : LongInt;
Var S, U : String; I, P, N, C : LongInt;
Begin
  InitUpper;
  If Not InitDone Then
  Begin
    For I := 0 To MaxVol - 1 Do
    Begin
      Vols[I].Used := False;
      Vols[I].Mounted := False;
    End;
    For I := 0 To MaxObj - 1 Do Objs[I].Used := False;
    For I := 0 To MaxOpen - 1 Do Opens[I].Used := False;
    For I := 0 To MaxFind - 1 Do Finds[I].Used := False;
    For I := 0 To MaxLock - 1 Do Locks[I].Used := False;
    For I := 0 To MaxNote - 1 Do Notes[I].Used := False;
    For I := 0 To CacheMax - 1 Do CacheVol[I] := -1;
    LogCount := 0;
    DcVol := -1;
    CacheTick := 0; CacheHits := 0; CacheMiss := 0;
  End;
  InitBufs;
  { parametres (un nouvel appel ne change que les options) }
  OptCache := 32;
  OptAuto := '';
  S := GetStr(PParm);
  U := UpStr(S);
  P := Pos('/CACHE:', U);
  If P > 0 Then
  Begin
    N := 0;
    I := P + 7;
    While (I <= Length(U)) And (U[I] >= '0') And (U[I] <= '9') Do
    Begin
      N := N * 10 + Ord(U[I]) - 48;
      Inc(I);
    End;
    OptCache := N;
  End;
  P := Pos('/AUTOCHECK:', U);
  If P > 0 Then
  Begin
    I := P + 11;
    While (I <= Length(U)) And (U[I] <> ' ') And (U[I] <> '/') Do
    Begin
      OptAuto := OptAuto + U[I];
      Inc(I);
    End;
  End;
  C := OptCache * 2;
  If C > CacheMax Then C := CacheMax;
  If C < 16 Then C := 16;
  For I := 0 To CacheMax - 1 Do CacheVol[I] := -1;
  CacheN := C;
  ShutDown := False;
  InitDone := True;
  FS_INIT := NO_ERROR;
End;

{ ---------------------------------------------------------------------
  FS_MOUNT(flag, pvpfsi, pvpfsd, hVPB, pBoot)
    flag 0 : reconnaitre le volume (pBoot = son secteur d'amorce : BPB
    FAT valide) ; 1 : volume retire ; 2 : liberer le volume ; 3 : accepter
    un volume non reconnu (pour le formater par FS_FSCTL 8000h). }
Function FS_MOUNT(Flag, PVpfsi, PVpfsd, HVpb, PBoot : LongInt) : LongInt;
Var V, I, R : LongInt; S : String;
Begin
  R := NO_ERROR;
  InitBufs;
  If CacheN < 16 Then CacheN := Max(16, Min(OptCache * 2, CacheMax));
  V := FindVol(HVpb);
  Case Flag Of
    0, 3 :
      Begin
        If (Flag = 0) And (PBoot <> 0) Then
          If (RdW(PBoot + 510) <> $AA55) Or Not BpbOk(PBoot) Or (RdL(PBoot + 3) = $5346544E) Or
             (RdL(PBoot + 54) = $53465048) Then
          Begin
            { pas un volume FAT (HPFS, NTFS...) : rien n'est garde }
            FS_MOUNT := ERROR_NOT_DOS_DISK;
            Exit;
          End;
        If V < 0 Then
          For I := MaxVol - 1 DownTo 0 Do
            If Not Vols[I].Used Then V := I;
        If V < 0 Then R := ERROR_TOO_MANY_OPEN_FILES
        Else If (CacheData = 0) Or (FmBuf = 0) Then R := ERROR_NOT_ENOUGH_MEMORY
        Else
        Begin
          CacheDropVol(V);
          Vols[V].Used := True;
          Vols[V].Mounted := False;
          Vols[V].HVpb := HVpb;
          Vols[V].TotSec := RdL(PVpfsi + 12);
          Vols[V].Drive := RdL(PVpfsi + 36);
          Vols[V].PVpfsi := PVpfsi;
          Vols[V].Dirty := False;
          If Flag = 0 Then
          Begin
            If PBoot = 0 Then R := ERROR_NOT_DOS_DISK
            Else R := MountVol(V, PBoot);
            If R = NO_ERROR Then
            Begin
              WrL(PVpfsi, Vols[V].Serial);
              S := Copy(GetLabel(V), 1, 11);
              PutStr(PVpfsi + 24, S, 12);
              WrL(PVpfsd, V + 1);
              WrL(PVpfsd + 4, SFD_MAGIC);
            End
            Else
            Begin
              Vols[V].Used := False;
            End;
          End;
        End;
      End;
    1, 2 :
      If V >= 0 Then
      Begin
        For I := 0 To MaxObj - 1 Do
          If Objs[I].Used And (Objs[I].Vol = V) Then
          Begin
            ObjSync(I);
            Objs[I].Used := False;
          End;
        FlushVol(V);
        CacheDropVol(V);
        Vols[V].Used := False;
        Vols[V].Mounted := False;
      End;
  Else
    R := ERROR_INVALID_PARAMETER;
  End;
  FS_MOUNT := R;
End;

{ ---------------------------------------------------------------------
  FS_ATTACH(flag, pDev, pvpfsd, pcdfsd, pParm, pLen)
    Rattachement d'une unite distante : FAT est un systeme de fichiers
    local (pas de redirection). }
Function FS_ATTACH(Flag, PDev, PVpfsd, PCdfsd, PParm, PLen : LongInt) : LongInt;
Begin
  FS_ATTACH := ERROR_NOT_SUPPORTED;
End;

{ ---------------------------------------------------------------------
  FS_OPENCREATE(pcdfsi, pcdfsd, pName, iCurDirEnd, psffsi, psffsd,
                ulOpenMode, usOpenFlag, pusAction, usAttr, pcEABuf,
                pfgenflag)
    Ouvrir ou creer un fichier. usOpenFlag : bits 0-3 si le fichier
    existe (0 echec, 1 ouvrir, 2 remplacer), bits 4-7 s'il n'existe pas
    (0 echec, 1 creer). pusAction <- 1 existait, 2 cree, 3 remplace.
    pcEABuf : EAOP2 (EA du fichier cree ou remplace, ignores) ou 0. }
Function FS_OPENCREATE(Pcdfsi, Pcdfsd, PName, ICurDirEnd, Psffsi, Psffsd, OpenMode, OpenFlag,
                       PAction, Attr, PEABuf, PGenFlag : LongInt) : LongInt;
Var V, R, O, H, Dir, Act, Rec, IfEx, IfNew, FA, Sz, C, Ac, M : LongInt; Name : String;
Begin
  R := NO_ERROR;
  Act := 0;
  V := MVol(RdL(Psffsi + 4));
  If V < 0 Then V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE
  Else If (OpenMode And $8000) <> 0 Then R := ERROR_NOT_SUPPORTED    { DASD }
  Else R := Walk(V, PName);
  If (R = NO_ERROR) And WIsRoot Then R := ERROR_ACCESS_DENIED;
  If (R = NO_ERROR) And HasWild(LastComp) Then R := ERROR_INVALID_NAME;
  IfEx := OpenFlag And $0F;
  IfNew := (OpenFlag Shr 4) And $0F;
  Dir := WDir;
  Name := LastComp;
  If R = NO_ERROR Then
  Begin
    If WFound Then
    Begin
      DeInfo(V, ObjFind(V, DeRecV), FA, Sz, C, Ac, M);
      If DeIsDir Then R := ERROR_ACCESS_DENIED
      Else If IfEx = 0 Then R := 110                   { ERROR_OPEN_FAILED }
      Else If (IfEx = 2) Or WantsWrite(OpenMode) Then
      Begin
        If (FA And ATTR_READONLY) <> 0 Then R := ERROR_ACCESS_DENIED
        Else If Vols[V].RO Then R := ERROR_WRITE_PROTECT;
      End;
      If (R = NO_ERROR) And (IfEx = 2) Then Act := 3 Else Act := 1;
      If (R = NO_ERROR) And (IfEx > 2) Then R := ERROR_INVALID_PARAMETER;
    End
    Else If IfNew = 1 Then
    Begin
      Rec := CreateNode(V, Dir, Name, Attr, False);
      If Rec < 0 Then R := LastErr Else Act := 2;
    End
    Else
      R := 110;
  End;
  O := -1;
  If R = NO_ERROR Then
  Begin
    O := ObjGet(V, Dir);
    If O < 0 Then R := ERROR_TOO_MANY_OPEN_FILES;
  End;
  H := -1;
  If R = NO_ERROR Then
  Begin
    H := OpenNew(O, OpenMode, Psffsi);
    If H < 0 Then R := LastErr;
  End;
  If (R = NO_ERROR) And (Act = 3) Then
  Begin
    R := SetSize(O, 0);
    If R = NO_ERROR Then
    Begin
      Objs[O].Attr := (Objs[O].Attr And ATTR_DIRECTORY) Or (Attr And $27) Or ATTR_ARCHIVE;
      Objs[O].Dirty := True;
      R := ObjSync(O);
    End;
  End;
  If R = NO_ERROR Then
  Begin
    WrL(Psffsd, H + 1);
    WrL(Psffsd + 4, SFD_MAGIC);
    WrL(Psffsd + 8, Objs[O].Rec);
    WrL(Psffsi + 24, 0);
    FillSffsi(Psffsi, O);
    WrL(PAction, Act);
    WrL(PGenFlag, 0);
  End
  Else
  Begin
    If H >= 0 Then Opens[H].Used := False;
    If O >= 0 Then ObjRelease(O);
  End;
  FS_OPENCREATE := R;
End;

{ ---------------------------------------------------------------------
  FS_CLOSE(type, IOflag, psffsi, psffsd)
    type 0 : fermeture ordinaire, 1 : fin du processus, 2 : derniere
    fermeture (liberation de l'ouverture). }
Function FS_CLOSE(CType, IOFlag, Psffsi, Psffsd : LongInt) : LongInt;
Var H, O, I, R : LongInt;
Begin
  R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    O := Opens[H].Obj;
    { les verrous de cette ouverture sont leves }
    For I := 0 To MaxLock - 1 Do
      If Locks[I].Used And (Locks[I].Owner = Psffsi) Then Locks[I].Used := False;
    R := ObjSync(O);
    If CType = 2 Then
    Begin
      Opens[H].Used := False;
      WrL(Psffsd + 4, 0);
      ObjRelease(O);
    End;
  End;
  FS_CLOSE := R;
End;

{ ---------------------------------------------------------------------
  FS_READ(psffsi, psffsd, pData, pLen, IOflag)
    Lire *pLen octets a la position sfi_position ; *pLen <- lus. }
Function FS_READ(Psffsi, Psffsd, PData, PLen, IOFlag : LongInt) : LongInt;
Var H, O, R, N, Got, FPos : LongInt;
Begin
  Got := 0;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If Not WantsRead(Opens[H].Mode) Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    O := Opens[H].Obj;
    N := RdL(PLen);
    FPos := RdL(Psffsi + 24);
    If LockConflict(O, Psffsi, FPos, N, False) Then R := ERROR_LOCK_VIOLATION
    Else R := ReadData(O, FPos, PData, N, Got);
    WrL(Psffsi + 24, FPos + Got);
  End;
  WrL(PLen, Got);
  FS_READ := R;
End;

{ ---------------------------------------------------------------------
  FS_WRITE(psffsi, psffsd, pData, pLen, IOflag)
    Ecrire *pLen octets a la position sfi_position (le fichier grandit
    au besoin) ; *pLen <- ecrits. }
Function FS_WRITE(Psffsi, Psffsd, PData, PLen, IOFlag : LongInt) : LongInt;
Var H, O, R, N, Done, FPos : LongInt;
Begin
  Done := 0;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If Not WantsWrite(Opens[H].Mode) Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    O := Opens[H].Obj;
    N := RdL(PLen);
    FPos := RdL(Psffsi + 24);
    If LockConflict(O, Psffsi, FPos, N, True) Then R := ERROR_LOCK_VIOLATION
    Else R := WriteData(O, FPos, PData, N, Done);
    WrL(Psffsi + 24, FPos + Done);
    FillSffsi(Psffsi, O);
    If (IOFlag And $10) <> 0 Then ObjSync(O);       { ecriture immediate }
  End;
  WrL(PLen, Done);
  FS_WRITE := R;
End;

{ ---------------------------------------------------------------------
  FS_CHGFILEPTR(psffsi, psffsd, offset, type, IOflag)
    Deplacer sfi_position : type 0 debut, 1 position courante, 2 fin. }
Function FS_CHGFILEPTR(Psffsi, Psffsd, Offset, MType, IOFlag : LongInt) : LongInt;
Var H, R, NP : LongInt;
Begin
  R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    Case MType Of
      0 : NP := Offset;
      1 : NP := RdL(Psffsi + 24) + Offset;
      2 : NP := Objs[Opens[H].Obj].Size + Offset;
    Else
      Begin
        NP := 0;
        R := ERROR_INVALID_FUNCTION;
      End;
    End;
    If (R = NO_ERROR) And (NP < 0) Then R := ERROR_NEGATIVE_SEEK;
    If R = NO_ERROR Then WrL(Psffsi + 24, NP);
  End;
  FS_CHGFILEPTR := R;
End;

{ ---------------------------------------------------------------------
  FS_NEWSIZE(psffsi, psffsd, len, IOflag)
    Changer la taille du fichier (troncature ou extension par des zeros). }
Function FS_NEWSIZE(Psffsi, Psffsd, Len, IOFlag : LongInt) : LongInt;
Var H, R, O : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If Not WantsWrite(Opens[H].Mode) Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    O := Opens[H].Obj;
    R := SetSize(O, Len);
    FillSffsi(Psffsi, O);
  End;
  FS_NEWSIZE := R;
End;

{ ---------------------------------------------------------------------
  FS_COMMIT(type, IOflag, psffsi, psffsd)
    Ecrire sur le disque la taille, les dates et les attributs du
    fichier (DosResetBuffer). }
Function FS_COMMIT(CType, IOFlag, Psffsi, Psffsd : LongInt) : LongInt;
Var H, R : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    R := ObjSync(Opens[H].Obj);
    If R = NO_ERROR Then R := FlushVol(Objs[Opens[H].Obj].Vol);
  End;
  FS_COMMIT := R;
End;

{ --- informations sur les fichiers --- }

{ Modifier attributs et dates de l'entree De* (-1 : inchange) }
Function FatSetEnt(V, Attr, C, Ac, M : LongInt) : LongInt;
Begin
  If Vols[V].RO Then FatSetEnt := ERROR_WRITE_PROTECT
  Else If DeIdx < 0 Then FatSetEnt := ERROR_ACCESS_DENIED
  Else
  Begin
    IoErr := NO_ERROR;
    FatSetEnt := VolDone(V, EntSet(V, DeDir, DeIdx, -1, -1, Attr, C, Ac, M));
  End;
End;

{ Interroger ou modifier les informations du fichier de cle Rec
  (repertoire Dir, objet O, ou -1 : l'entree De*). Niveaux :
  1 FILESTATUS3, 2 FILESTATUS4 (cbList), 3 EA choisis (EAOP2), 4 tous
  les EA (EAOP2) : les EA ne sont pas enregistres sur un volume FAT
  (liste vide). }
Function InfoOp(V, Dir, Rec, O : LongInt; SetIt : Boolean; Level, PData, CbData : LongInt) : LongInt;
Var R, Attr, Size, C, Ac, M, T, F : LongInt;
Begin
  R := NO_ERROR;
  If O >= 0 Then
  Begin
    Attr := Objs[O].Attr; Size := Objs[O].Size;
    C := Objs[O].CTime; Ac := Objs[O].ATime; M := Objs[O].MTime;
  End
  Else
  Begin
    Attr := DeAt; Size := DeSz;
    C := DeCT; Ac := DeAcc; M := DeMT;
  End;
  If R <> NO_ERROR Then
  Else If Not SetIt Then
  Begin
    Case Level Of
      1, 2 : R := PutStatus(V, PData, CbData, Level, Attr, Size, C, Ac, M);
      3, 4 :
        If CbData < 12 Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          F := RdL(PData + 4);
          If F <> 0 Then
          Begin
            If RdL(F) < 4 Then R := ERROR_BUFFER_OVERFLOW Else WrL(F, 4);
          End;
        End;
    Else
      R := ERROR_INVALID_LEVEL;
    End;
  End
  Else If (O < 0) And (DeIdx < 0) Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    Case Level Of
      1 :
        If CbData < 22 Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          T := GetDT(PData); If T >= 0 Then C := T;
          T := GetDT(PData + 4); If T >= 0 Then Ac := T;
          T := GetDT(PData + 8); If T >= 0 Then M := T;
          If CbData >= 24 Then
          Begin
            T := RdL(PData + 20);
            If (T And Not $37) <> 0 Then R := ERROR_ACCESS_DENIED
            Else If ((T Xor Attr) And ATTR_DIRECTORY) <> 0 Then R := ERROR_ACCESS_DENIED
            Else Attr := (Attr And ATTR_DIRECTORY) Or (T And $27);
          End;
          If R = NO_ERROR Then
            If O >= 0 Then
            Begin
              Objs[O].Attr := Attr; Objs[O].CTime := C; Objs[O].ATime := Ac; Objs[O].MTime := M;
              Objs[O].Dirty := True;
              R := ObjSync(O);
              LogChange(V, Dir, 3, Objs[O].Name);
            End
            Else
            Begin
              R := FatSetEnt(V, Attr, C, Ac, M);
              LogChange(V, Dir, 3, DeNm);
            End;
        End;
      2 :
        If CbData < 12 Then R := ERROR_BUFFER_OVERFLOW
        Else R := EaListOk(PData);
    Else
      R := ERROR_INVALID_LEVEL;
    End;
  End;
  InfoOp := R;
End;

{ ---------------------------------------------------------------------
  FS_FILEINFO(flag, psffsi, psffsd, level, pData, cbData, IOflag)
    flag 0 : interroger, 1 : modifier les informations d'un fichier
    ouvert (niveaux de InfoOp). }
Function FS_FILEINFO(Flag, Psffsi, Psffsd, Level, PData, CbData, IOFlag : LongInt) : LongInt;
Var H, O, R, V : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    O := Opens[H].Obj;
    V := Objs[O].Vol;
    ObjSync(O);
    If ((Flag And 1) <> 0) And Not WantsWrite(Opens[H].Mode) Then R := ERROR_ACCESS_DENIED
    Else
    Begin
      R := InfoOp(V, Objs[O].Dir, Objs[O].Rec, O, (Flag And 1) <> 0, Level, PData, CbData);
      FillSffsi(Psffsi, O);
    End;
  End;
  FS_FILEINFO := R;
End;

{ Nom complet du chemin analyse, avec la casse enregistree (Exact) ou
  telle que donnee }
Function FullName(V : LongInt; Exact : Boolean) : String;
Var S : String; I, Dir : LongInt;
Begin
  S := Chr(65 + Vols[V].Drive) + ':';
  Dir := Vols[V].Root;
  For I := 0 To NComp - 1 Do
  Begin
    KeyName := PComp[I];
    If Exact And Lookup(V, Dir) Then
    Begin
      S := S + '\' + DeNm;
      Dir := DeCl;
    End
    Else
      S := S + '\' + PComp[I];
  End;
  If NComp = 0 Then S := S + '\';
  FullName := S;
End;

{ ---------------------------------------------------------------------
  FS_PATHINFO(flag, pcdfsi, pcdfsd, pName, iCurDirEnd, level, pData,
              cbData)
    Informations d'un fichier ou repertoire designe par son chemin :
    niveaux de InfoOp, plus 5 (nom complet) et 7 (nom complet avec la
    casse enregistree) en interrogation. }
Function FS_PATHINFO(Flag, Pcdfsi, Pcdfsd, PName, ICurDirEnd, Level, PData, CbData : LongInt) : LongInt;
Var V, R, O, Dir, Rec : LongInt; S : String;
Begin
  V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PName);
  If (R = NO_ERROR) And HasWild(LastComp) Then R := ERROR_INVALID_NAME;
  If R = NO_ERROR Then
  Begin
    Dir := WDir;
    If ((Level = 5) Or (Level = 7)) And ((Flag And 1) = 0) Then
    Begin
      S := FullName(V, Level = 7);
      If Length(S) + 1 > CbData Then R := ERROR_BUFFER_OVERFLOW Else PutStr(PData, S, CbData);
    End
    Else If Not WFound Then R := ERROR_FILE_NOT_FOUND
    Else
    Begin
      Rec := DeRecV;
      O := ObjFind(V, Rec);
      If (O >= 0) And ((Flag And 1) <> 0) Then ObjSync(O);
      If WIsRoot And ((Flag And 1) <> 0) Then R := ERROR_ACCESS_DENIED
      Else R := InfoOp(V, Dir, Rec, O, (Flag And 1) <> 0, Level, PData, CbData);
    End;
  End;
  FS_PATHINFO := R;
End;

{ ---------------------------------------------------------------------
  FS_FILEATTRIBUTE(flag, pcdfsi, pcdfsd, pName, iCurDirEnd, pAttr)
    flag 0 : lire les attributs DOS dans *pAttr, 1 : les modifier. }
Function FS_FILEATTRIBUTE(Flag, Pcdfsi, Pcdfsd, PName, ICurDirEnd, PAttr : LongInt) : LongInt;
Var V, R, O, A, Attr, Size, C, Ac, M : LongInt;
Begin
  V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PName);
  If (R = NO_ERROR) And Not WFound Then R := ERROR_FILE_NOT_FOUND;
  If R = NO_ERROR Then
  Begin
    O := ObjFind(V, DeRecV);
    If WIsRoot Then Attr := ATTR_DIRECTORY
    Else DeInfo(V, O, Attr, Size, C, Ac, M);
    If (Flag And 1) = 0 Then WrL(PAttr, Attr And $37)
    Else If WIsRoot Then R := ERROR_ACCESS_DENIED
    Else
    Begin
      A := RdL(PAttr);
      If ((A And Not $37) <> 0) Or (((A Xor Attr) And ATTR_DIRECTORY) <> 0) Then R := ERROR_ACCESS_DENIED
      Else
      Begin
        Attr := (Attr And ATTR_DIRECTORY) Or (A And $27);
        If O >= 0 Then
        Begin
          Objs[O].Attr := Attr;
          Objs[O].Dirty := True;
          R := ObjSync(O);
        End
        Else R := FatSetEnt(V, Attr, -1, -1, -1);
      End;
    End;
  End;
  FS_FILEATTRIBUTE := R;
End;

{ --- noms : creation, suppression, deplacement, copie --- }

{ ---------------------------------------------------------------------
  FS_DELETE(pcdfsi, pcdfsd, pFile, iCurDirEnd)
    Supprimer un fichier (pas un repertoire, ni un fichier en lecture
    seule ou ouvert). }
Function FS_DELETE(Pcdfsi, Pcdfsd, PFile, ICurDirEnd : LongInt) : LongInt;
Var V, R, Attr, Size, C, Ac, M : LongInt;
Begin
  V := VolOf(Pcdfsi, PFile);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PFile);
  If (R = NO_ERROR) And (WIsRoot Or HasWild(LastComp)) Then R := ERROR_ACCESS_DENIED;
  If (R = NO_ERROR) And Not WFound Then R := ERROR_FILE_NOT_FOUND;
  If R = NO_ERROR Then
  Begin
    DeInfo(V, -1, Attr, Size, C, Ac, M);
    If DeIsDir Or ((Attr And ATTR_READONLY) <> 0) Then R := ERROR_ACCESS_DENIED
    Else If InUse(V, DeRecV) Then R := ERROR_SHARING_VIOLATION
    Else R := RemoveFile(V, WDir);
  End;
  FS_DELETE := R;
End;

{ ---------------------------------------------------------------------
  FS_MKDIR(pcdfsi, pcdfsd, pName, iCurDirEnd, pEABuf, flags)
    Creer un repertoire ; pEABuf : EAOP2 de ses EA (ignores) ou 0. }
Function FS_MKDIR(Pcdfsi, Pcdfsd, PName, ICurDirEnd, PEABuf, Flags : LongInt) : LongInt;
Var V, R, Rec : LongInt;
Begin
  V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PName);
  If (R = NO_ERROR) And (WIsRoot Or WFound) Then R := ERROR_ACCESS_DENIED;
  If (R = NO_ERROR) And HasWild(LastComp) Then R := ERROR_INVALID_NAME;
  If R = NO_ERROR Then
  Begin
    Rec := CreateNode(V, WDir, LastComp, 0, True);
    If Rec < 0 Then R := LastErr;
  End;
  FS_MKDIR := R;
End;

{ ---------------------------------------------------------------------
  FS_RMDIR(pcdfsi, pcdfsd, pName, iCurDirEnd)
    Supprimer un repertoire vide. }
Function FS_RMDIR(Pcdfsi, Pcdfsd, PName, ICurDirEnd : LongInt) : LongInt;
Var V, R : LongInt; Name : String;
Begin
  V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PName);
  If (R = NO_ERROR) And WIsRoot Then R := ERROR_ACCESS_DENIED;
  If (R = NO_ERROR) And Not WFound Then R := ERROR_PATH_NOT_FOUND;
  If (R = NO_ERROR) And Not DeIsDir Then R := ERROR_DIRECTORY;
  If R = NO_ERROR Then
  Begin
    Name := DeNm;
    R := FatRemove(V, True);
    If R = NO_ERROR Then LogChange(V, WDir, 2, Name);
  End;
  FS_RMDIR := R;
End;

{ ---------------------------------------------------------------------
  FS_MOVE(pcdfsi, pcdfsd, pSrc, iSrcCurDirEnd, pDst, iDstCurDirEnd,
          flags)
    Renommer ou deplacer un fichier ou un repertoire sur le volume (le
    changement de casse seule est permis). }
Function FS_MOVE(Pcdfsi, Pcdfsd, PSrc, ISrcEnd, PDst, IDstEnd, Flags : LongInt) : LongInt;
Var V, R, SrcDir, DstDir, Rec, O, SIdx, SNE : LongInt; SrcName, DstName : String; IsDir : Boolean;
Begin
  V := VolOf(Pcdfsi, PSrc);
  If V < 0 Then R := ERROR_INVALID_DRIVE
  Else If VolOf(Pcdfsi, PDst) <> V Then R := ERROR_NOT_SAME_DEVICE
  Else R := Walk(V, PSrc);
  If (R = NO_ERROR) And (WIsRoot Or HasWild(LastComp)) Then R := ERROR_ACCESS_DENIED;
  If (R = NO_ERROR) And Not WFound Then R := ERROR_FILE_NOT_FOUND;
  If R = NO_ERROR Then
  Begin
    SrcDir := WDir;
    SrcName := DeNm;
    Rec := DeRecV;
    SIdx := DeIdx;
    SNE := DeNE;
    IsDir := DeIsDir;
    R := Walk(V, PDst);
    If (R = NO_ERROR) And (WIsRoot Or HasWild(LastComp)) Then R := ERROR_ACCESS_DENIED;
    DstDir := WDir;
    DstName := LastComp;
    If R = NO_ERROR Then R := CheckName(DstName);
    If (R = NO_ERROR) And WFound Then
      If DeRecV <> Rec Then R := ERROR_ACCESS_DENIED;
    If (R = NO_ERROR) And IsDir Then
      If IsInside(V, DstDir, Rec) Then R := ERROR_ACCESS_DENIED;
    If (R = NO_ERROR) And (SrcDir = DstDir) And (SrcName = DstName) Then
    Begin
      FS_MOVE := NO_ERROR;
      Exit;
    End;
  End;
  If R = NO_ERROR Then
  Begin
    O := ObjFind(V, Rec);
    If O >= 0 Then ObjSync(O);
    R := FatRename(V, SrcDir, SIdx, SNE, DstDir, DstName);
    If R = NO_ERROR Then
    Begin
      { l'entree a change de place : nouvelle cle du fichier ouvert }
      If O >= 0 Then
      Begin
        Objs[O].Dir := DeDir;
        Objs[O].Idx := DeIdx;
        Objs[O].NEnt := DeNE;
        Objs[O].Rec := DeRecV;
        Objs[O].Name := DstName;
      End;
      LogChange(V, SrcDir, 2, SrcName);
      LogChange(V, DstDir, 1, DstName);
    End;
  End;
  FS_MOVE := R;
End;

{ ---------------------------------------------------------------------
  FS_COPY(flag, pcdfsi, pcdfsd, pSrc, iSrcCurDirEnd, pDst, iDstCurDirEnd,
          nameType)
    Copier un fichier (donnees, attributs et dates) sur le volume.
    flag bit 0 : remplacer la destination. Un repertoire n'est pas copie
    par le pilote (ERROR_CANNOT_COPY : le noyau le fait lui-meme). }
Function FS_COPY(Flag, Pcdfsi, Pcdfsd, PSrc, ISrcEnd, PDst, IDstEnd, NameType : LongInt) : LongInt;
Var V, R, SrcDir, DstDir, Rec, OS, OD, FPos, Got, Done, Attr, Size, C, Ac, M : LongInt; DstName : String;
Begin
  V := VolOf(Pcdfsi, PSrc);
  OS := -1; OD := -1;
  If V < 0 Then R := ERROR_INVALID_DRIVE
  Else If VolOf(Pcdfsi, PDst) <> V Then R := ERROR_CANNOT_COPY
  Else R := Walk(V, PSrc);
  If (R = NO_ERROR) And (WIsRoot Or HasWild(LastComp)) Then R := ERROR_CANNOT_COPY;
  If (R = NO_ERROR) And Not WFound Then R := ERROR_FILE_NOT_FOUND;
  If (R = NO_ERROR) And DeIsDir Then R := ERROR_CANNOT_COPY;
  If R = NO_ERROR Then
  Begin
    SrcDir := WDir;
    Rec := DeRecV;
    OS := ObjGet(V, SrcDir);
    If OS < 0 Then R := ERROR_TOO_MANY_OPEN_FILES
    Else ObjSync(OS);
  End;
  If R = NO_ERROR Then
  Begin
    R := Walk(V, PDst);
    If (R = NO_ERROR) And (WIsRoot Or HasWild(LastComp)) Then R := ERROR_ACCESS_DENIED;
    DstDir := WDir;
    DstName := LastComp;
    If (R = NO_ERROR) And WFound Then
    Begin
      DeInfo(V, -1, Attr, Size, C, Ac, M);
      If DeRecV = Rec Then R := ERROR_ACCESS_DENIED
      Else If (Flag And 1) = 0 Then R := ERROR_FILE_EXISTS
      Else If DeIsDir Or ((Attr And ATTR_READONLY) <> 0) Then R := ERROR_ACCESS_DENIED
      Else If InUse(V, DeRecV) Then R := ERROR_SHARING_VIOLATION
      Else R := RemoveFile(V, DstDir);
    End;
  End;
  If R = NO_ERROR Then
  Begin
    If CreateNode(V, DstDir, DstName, Objs[OS].Attr, False) < 0 Then R := LastErr
    Else
    Begin
      OD := ObjGet(V, DstDir);
      If OD < 0 Then R := ERROR_TOO_MANY_OPEN_FILES;
    End;
  End;
  If R = NO_ERROR Then
  Begin
    { donnees }
    FPos := 0;
    While (R = NO_ERROR) And (FPos < Objs[OS].Size) Do
    Begin
      R := ReadData(OS, FPos, FmBuf, 32768, Got);
      If (R = NO_ERROR) And (Got > 0) Then R := WriteData(OD, FPos, FmBuf, Got, Done);
      If Got <= 0 Then FPos := Objs[OS].Size Else FPos := FPos + Got;
    End;
    { dates et attributs d'origine }
    Objs[OD].Attr := Objs[OS].Attr;
    Objs[OD].CTime := Objs[OS].CTime;
    Objs[OD].MTime := Objs[OS].MTime;
    Objs[OD].Dirty := True;
    If R = NO_ERROR Then R := ObjSync(OD);
  End;
  If OS >= 0 Then ObjRelease(OS);
  If OD >= 0 Then ObjRelease(OD);
  FS_COPY := R;
End;

{ ---------------------------------------------------------------------
  FS_CHDIR(flag, pcdfsi, pcdfsd, pDir, iCurDirEnd)
    flag 0 : changer de repertoire courant (verifier pDir et remplir la
    zone CDFSD : +0 enregistrement, +4 volume) ; 1 : verifier que le
    repertoire courant (cdi_curdir) existe toujours ; 2 : liberer la zone
    CDFSD. }
Function FS_CHDIR(Flag, Pcdfsi, Pcdfsd, PDir, ICurDirEnd : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  R := NO_ERROR;
  Case Flag Of
    0, 1 :
      Begin
        If Flag = 1 Then PDir := Pcdfsi + 12;
        V := VolOf(Pcdfsi, PDir);
        If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PDir);
        If (R = NO_ERROR) And Not WFound Then R := ERROR_PATH_NOT_FOUND;
        If (R = NO_ERROR) And Not DeIsDir Then R := ERROR_PATH_NOT_FOUND;
        If R = NO_ERROR Then
        Begin
          WrL(Pcdfsd, DeRecV);
          WrL(Pcdfsd + 4, V);
        End;
      End;
    2 : WrL(Pcdfsd, 0);
  Else
    R := ERROR_INVALID_PARAMETER;
  End;
  FS_CHDIR := R;
End;

{ --- recherche de fichiers --- }

{ Ecrire une entree de recherche en Dst (Room octets) ; niveaux 1
  (FILEFINDBUF3), 2 (FILEFINDBUF4 : cbList) et 3 (FILEFINDBUF3 suivi
  d'une FEA2LIST vide). Rend la longueur ou -1. }
Function PutFind(V, Dst, Room, Level : LongInt; Name : String; Attr, Size, C, Ac, M : LongInt) : LongInt;
Var Need, NPos, R : LongInt;
Begin
  R := -1;
  If Level = 1 Then NPos := 28 Else NPos := 32;
  Need := NPos + 2 + Length(Name);
  If Need <= Room Then
  Begin
    R := Need;
    WrL(Dst, 0);
    PutDT(Dst + 4, C);
    PutDT(Dst + 8, Ac);
    PutDT(Dst + 12, M);
    WrL(Dst + 16, Size);
    WrL(Dst + 20, AllocOf(V, Size));
    WrL(Dst + 24, Attr And $37);
    If Level >= 2 Then WrL(Dst + 28, 4);           { cbList / FEA2LIST vide }
    WrB(Dst + NPos, Length(Name));
    PutStr(Dst + NPos + 1, Name, Length(Name) + 1);
  End;
  PutFind := R;
End;

{ Entree "." ou ".." du repertoire Rec : dates et attributs }
Procedure DotInfo(V, Rec : LongInt; Var Attr, C, Ac, M : LongInt);
Var A, Sec : LongInt;
Begin
  C := 0; Ac := 0; M := 0;
  If Rec <> Vols[V].Root Then
  Begin
    A := DirEnt(V, Rec, 0, Sec, False);
    If A <> 0 Then
      If RdB(A) = 46 Then
      Begin
        M := DosToUnix((RdW(A + 24) Shl 16) Or RdW(A + 22));
        C := DosToUnix((RdW(A + 16) Shl 16) Or RdW(A + 14));
        If C = 0 Then C := M;
        Ac := M;
      End;
  End;
  Attr := ATTR_DIRECTORY;
End;

{ Remplir pData avec au plus *pcMatch entrees de la recherche F ; le
  repertoire est parcouru dans l'ordre de ses entrees (Finds[F].Idx :
  prochaine entree), un nom est retenu si son nom long ou son nom court
  correspond au masque }
Function DoFind(F, PData, CbData, PcMatch, Level, Flags : LongInt) : LongInt;
Var V, Want, Cnt, FPos, Prev, L, R, Start, SaveDots, SaveIdx, Idx,
    Attr, Size, C, Ac, M : LongInt;
    Name : String; Have, Stop : Boolean;
Begin
  R := NO_ERROR;
  V := Finds[F].Vol;
  Want := RdL(PcMatch);
  If Want <= 0 Then Want := 1;
  If (Level < 1) Or (Level > 3) Then
  Begin
    DoFind := ERROR_INVALID_LEVEL;
    Exit;
  End;
  IoErr := NO_ERROR;
  Start := 0;
  If Level = 3 Then Start := 12;
  Cnt := 0; FPos := Start; Prev := -1;
  Stop := False;
  While (Cnt < Want) And Not Stop Do
  Begin
    SaveDots := Finds[F].Dots;
    SaveIdx := Finds[F].Idx;
    Have := False;
    Attr := 0; Size := 0; C := 0; Ac := 0; M := 0;
    If Finds[F].Dots = 0 Then
    Begin
      Finds[F].Dots := 1;
      If (Finds[F].Dir <> Vols[V].Root) And MatchMask('.', Finds[F].Mask) And
         AttrOk(ATTR_DIRECTORY, Finds[F].Attr) Then
      Begin
        Name := '.';
        DotInfo(V, Finds[F].Dir, Attr, C, Ac, M);
        Have := True;
      End;
    End
    Else If Finds[F].Dots = 1 Then
    Begin
      Finds[F].Dots := 2;
      If (Finds[F].Dir <> Vols[V].Root) And MatchMask('..', Finds[F].Mask) And
         AttrOk(ATTR_DIRECTORY, Finds[F].Attr) Then
      Begin
        Name := '..';
        { la racine n'a pas de dates : celles du repertoire lui-meme }
        If Finds[F].Parent = Vols[V].Root Then DotInfo(V, Finds[F].Dir, Attr, C, Ac, M)
        Else DotInfo(V, Finds[F].Parent, Attr, C, Ac, M);
        Have := True;
      End;
    End
    Else If Finds[F].Dots = 4 Then
    Begin
      Finds[F].Dots := 3;
      KeyName := Finds[F].Mask;
      If Lookup(V, Finds[F].Dir) Then
      Begin
        Name := DeNm;
        DeInfo(V, ObjFind(V, DeRecV), Attr, Size, C, Ac, M);
        If AttrOk(Attr, Finds[F].Attr) Then Have := True;
      End;
    End
    Else If Finds[F].Dots = 3 Then
      Stop := True                                    { nom exact deja rendu }
    Else
    Begin
      Idx := Finds[F].Idx;
      If Not DirNext(V, Finds[F].Dir, Idx) Then Stop := True
      Else
      Begin
        Finds[F].Idx := Idx;
        Name := DeNm;
        DeInfo(V, ObjFind(V, DeRecV), Attr, Size, C, Ac, M);
        If (MatchMask(Name, Finds[F].Mask) Or MatchMask(DeShort, Finds[F].Mask)) And
           AttrOk(Attr, Finds[F].Attr) Then Have := True;
      End;
    End;
    If Have Then
    Begin
      If Prev >= 0 Then FPos := (FPos + 3) And Not 3;
      L := PutFind(V, PData + FPos, CbData - FPos, Level, Name, Attr, Size, C, Ac, M);
      If L < 0 Then
      Begin
        { plus de place : l'entree sera rendue au prochain appel }
        Finds[F].Dots := SaveDots;
        Finds[F].Idx := SaveIdx;
        If Cnt = 0 Then R := ERROR_BUFFER_OVERFLOW;
        Stop := True;
      End
      Else
      Begin
        If Prev >= 0 Then WrL(PData + Prev, FPos - Prev);
        Prev := FPos;
        FPos := FPos + L;
        Inc(Cnt);
        Inc(Finds[F].FPos);
      End;
    End;
  End;
  WrL(PcMatch, Cnt);
  If (R = NO_ERROR) And (Cnt = 0) Then
  Begin
    R := ERROR_NO_MORE_FILES;
    If IoErr <> NO_ERROR Then R := IoErr;
  End;
  DoFind := R;
End;

Function FindOf(Pfsfsd : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  If Pfsfsd <> 0 Then
    If RdL(Pfsfsd + 4) = SFD_MAGIC Then
    Begin
      I := RdL(Pfsfsd) - 1;
      If (I >= 0) And (I < MaxFind) Then
        If Finds[I].Used Then R := I;
    End;
  FindOf := R;
End;

{ ---------------------------------------------------------------------
  FS_FINDFIRST(pcdfsi, pcdfsd, pName, iCurDirEnd, attr, pfsfsi, pfsfsd,
               pData, cbData, pcMatch, level, flags)
    Commencer une recherche (jokers * et ?) ; *pcMatch : nombre d'entrees
    voulues, puis rendues. Niveau 3 : pData commence par un EAOP2. }
Function FS_FINDFIRST(Pcdfsi, Pcdfsd, PName, ICurDirEnd, Attr, Pfsfsi, Pfsfsd, PData, CbData,
                      PcMatch, Level, Flags : LongInt) : LongInt;
Var V, R, F, I : LongInt;
Begin
  V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PName);
  F := -1;
  If R = NO_ERROR Then
  Begin
    For I := MaxFind - 1 DownTo 0 Do
      If Not Finds[I].Used Then F := I;
    If F < 0 Then R := ERROR_TOO_MANY_OPEN_FILES;
  End;
  If R = NO_ERROR Then
  Begin
    Finds[F].Used := True;
    Finds[F].Vol := V;
    Finds[F].Dir := WDir;
    Finds[F].Parent := Vols[V].Root;
    If WDir <> Vols[V].Root Then Finds[F].Parent := DirParent(V, WDir);
    Finds[F].Attr := Attr;
    Finds[F].Idx := 0;
    Finds[F].Dots := 0;
    Finds[F].FPos := 0;
    Finds[F].Pid := KGetCurrentProcessId;
    If NComp = 0 Then Finds[F].Mask := '*' Else Finds[F].Mask := LastComp;
    { nom exact : une seule entree au plus }
    If (NComp > 0) And Not HasWild(LastComp) Then Finds[F].Dots := 4;
    WrL(Pfsfsd, F + 1);
    WrL(Pfsfsd + 4, SFD_MAGIC);
    R := DoFind(F, PData, CbData, PcMatch, Level, Flags);
    If R <> NO_ERROR Then
    Begin
      Finds[F].Used := False;
      WrL(Pfsfsd + 4, 0);
    End;
  End
  Else
    WrL(PcMatch, 0);
  FS_FINDFIRST := R;
End;

{ ---------------------------------------------------------------------
  FS_FINDNEXT(pfsfsi, pfsfsd, pData, cbData, pcMatch, level, flag)
    Entrees suivantes de la recherche. }
Function FS_FINDNEXT(Pfsfsi, Pfsfsd, PData, CbData, PcMatch, Level, Flag : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  F := FindOf(Pfsfsd);
  If F < 0 Then R := ERROR_INVALID_HANDLE
  Else R := DoFind(F, PData, CbData, PcMatch, Level, Flag);
  FS_FINDNEXT := R;
End;

{ ---------------------------------------------------------------------
  FS_FINDFROMNAME(pfsfsi, pfsfsd, pData, cbData, pcMatch, level,
                  position, pName, flags)
    Reprendre la recherche apres le fichier pName (nom sans chemin). }
Function FS_FINDFROMNAME(Pfsfsi, Pfsfsd, PData, CbData, PcMatch, Level, Position, PName, Flags : LongInt) : LongInt;
Var F, R, Idx : LongInt; S : String; Found : Boolean;
Begin
  F := FindOf(Pfsfsd);
  If F < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    S := UpStr(GetStr(PName));
    If (S = '.') Or (S = '..') Then
    Begin
      If S = '.' Then Finds[F].Dots := 1 Else Finds[F].Dots := 2;
      Finds[F].Idx := 0;
    End
    Else If Finds[F].Dots <> 3 Then
    Begin
      { reprendre apres l'entree de ce nom (sinon : ou l'on etait) }
      Finds[F].Dots := 2;
      Idx := 0;
      Found := False;
      While (Not Found) And DirNext(Finds[F].Vol, Finds[F].Dir, Idx) Do
        If (UpStr(DeNm) = S) Or (UpStr(DeShort) = S) Then Found := True;
      If Found Then Finds[F].Idx := Idx;
    End;
    R := DoFind(F, PData, CbData, PcMatch, Level, Flags);
  End;
  FS_FINDFROMNAME := R;
End;

{ ---------------------------------------------------------------------
  FS_FINDCLOSE(pfsfsi, pfsfsd)
    Terminer une recherche. }
Function FS_FINDCLOSE(Pfsfsi, Pfsfsd : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  R := NO_ERROR;
  F := FindOf(Pfsfsd);
  If F < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    Finds[F].Used := False;
    WrL(Pfsfsd + 4, 0);
  End;
  FS_FINDCLOSE := R;
End;

{ --- notification des changements (DosFindNotifyFirst/Next/Close) --- }

{ Rendre les changements notes depuis la derniere fois pour N }
Function NoteCollect(N, PData, CbData, PcMatch, Level : LongInt) : LongInt;
Var Want, Cnt, FPos, Prev, L, I, V, Size, Attr, C, Ac, M : LongInt;
Begin
  V := Notes[N].Vol;
  Want := RdL(PcMatch);
  If Want <= 0 Then Want := 1;
  If Notes[N].Seen < LogCount - MaxLog Then Notes[N].Seen := LogCount - MaxLog;
  Cnt := 0; FPos := 0; Prev := -1;
  While (Notes[N].Seen < LogCount) And (Cnt < Want) Do
  Begin
    I := Notes[N].Seen Mod MaxLog;
    Inc(Notes[N].Seen);
    If (ChgLog[I].Vol = V) And (ChgLog[I].Dir = Notes[N].Dir) And MatchMask(ChgLog[I].Name, Notes[N].Mask) Then
    Begin
      Size := 0; Attr := 0; C := 0; Ac := 0; M := 0;
      KeyName := ChgLog[I].Name;
      If Lookup(V, Notes[N].Dir) Then DeInfo(V, ObjFind(V, DeRecV), Attr, Size, C, Ac, M);
      If Prev >= 0 Then FPos := (FPos + 3) And Not 3;
      L := PutFind(V, PData + FPos, CbData - FPos, 1, ChgLog[I].Name, Attr, Size, C, Ac, M);
      If L < 0 Then
      Begin
        Dec(Notes[N].Seen);
        Want := Cnt;
      End
      Else
      Begin
        If Prev >= 0 Then WrL(PData + Prev, FPos - Prev);
        Prev := FPos;
        FPos := FPos + L;
        Inc(Cnt);
      End;
    End;
  End;
  WrL(PcMatch, Cnt);
  NoteCollect := Cnt;
End;

{ ---------------------------------------------------------------------
  FS_FINDNOTIFYFIRST(pcdfsi, pcdfsd, pName, iCurDirEnd, attr, pHandle,
                     pData, cbData, pcMatch, level, timeout)
    Commencer la surveillance des changements d'un repertoire (masque
    pName) ; *pHandle <- numero de surveillance. Les changements sont
    rendus par FS_FINDNOTIFYNEXT (le pilote n'attend pas). }
Function FS_FINDNOTIFYFIRST(Pcdfsi, Pcdfsd, PName, ICurDirEnd, Attr, PHandle, PData, CbData, PcMatch,
                            Level, Timeout : LongInt) : LongInt;
Var V, R, N, I : LongInt;
Begin
  V := VolOf(Pcdfsi, PName);
  If V < 0 Then R := ERROR_INVALID_DRIVE Else R := Walk(V, PName);
  If (R = NO_ERROR) And (Level <> 1) Then R := ERROR_INVALID_LEVEL;
  N := -1;
  If R = NO_ERROR Then
  Begin
    For I := MaxNote - 1 DownTo 0 Do
      If Not Notes[I].Used Then N := I;
    If N < 0 Then R := ERROR_TOO_MANY_OPEN_FILES;
  End;
  If R = NO_ERROR Then
  Begin
    Notes[N].Used := True;
    Notes[N].Vol := V;
    Notes[N].Dir := WDir;
    If NComp = 0 Then Notes[N].Mask := '*' Else Notes[N].Mask := LastComp;
    Notes[N].Attr := Attr;
    Notes[N].Seen := LogCount;
    Notes[N].Pid := KGetCurrentProcessId;
    WrL(PHandle, N + 1);
    WrL(PcMatch, 0);
  End;
  FS_FINDNOTIFYFIRST := R;
End;

{ ---------------------------------------------------------------------
  FS_FINDNOTIFYNEXT(handle, pData, cbData, pcMatch, level, timeout)
    Rendre les changements survenus (entrees de niveau 1) ;
    ERROR_TIMEOUT s'il n'y en a aucun. }
Function FS_FINDNOTIFYNEXT(Handle, PData, CbData, PcMatch, Level, Timeout : LongInt) : LongInt;
Var N, R : LongInt;
Begin
  N := Handle - 1;
  If (N < 0) Or (N >= MaxNote) Then R := ERROR_INVALID_HANDLE
  Else If Not Notes[N].Used Then R := ERROR_INVALID_HANDLE
  Else If Level <> 1 Then R := ERROR_INVALID_LEVEL
  Else If NoteCollect(N, PData, CbData, PcMatch, Level) = 0 Then R := ERROR_TIMEOUT
  Else R := NO_ERROR;
  FS_FINDNOTIFYNEXT := R;
End;

{ ---------------------------------------------------------------------
  FS_FINDNOTIFYCLOSE(handle)
    Terminer une surveillance. }
Function FS_FINDNOTIFYCLOSE(Handle : LongInt) : LongInt;
Var N, R : LongInt;
Begin
  R := NO_ERROR;
  N := Handle - 1;
  If (N < 0) Or (N >= MaxNote) Then R := ERROR_INVALID_HANDLE
  Else If Not Notes[N].Used Then R := ERROR_INVALID_HANDLE
  Else Notes[N].Used := False;
  FS_FINDNOTIFYCLOSE := R;
End;

{ --- volume --- }

{ ---------------------------------------------------------------------
  FS_FSINFO(flag, hVPB, pData, cbData, level)
    flag 0 : interroger ; niveau 1 FSALLOCATE (idFileSystem, cSectorUnit
    = secteurs par cluster, cUnit = clusters, cUnitAvail = clusters
    libres, cbSector : 18 octets), niveau 2 FSINFO (numero de serie,
    longueur et texte du nom de volume, 11 caracteres au plus). flag 1,
    niveau 2 : changer le nom de volume (VOLUMELABEL : longueur, texte). }
Function FS_FSINFO(Flag, HVpb, PData, CbData, Level : LongInt) : LongInt;
Var V, R, L : LongInt; S : String;
Begin
  R := NO_ERROR;
  V := MVol(HVpb);
  If V < 0 Then R := ERROR_INVALID_DRIVE
  Else If (Flag And 1) = 0 Then
  Begin
    Case Level Of
      1 :
        If CbData < 18 Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          WrL(PData, 0);
          WrL(PData + 4, Vols[V].Spc);
          WrL(PData + 8, Vols[V].NClus);
          WrL(PData + 12, Vols[V].FreeClus);
          WrW(PData + 16, 512);
        End;
      2 :
        If CbData < 17 Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          S := Copy(GetLabel(V), 1, 11);
          WrL(PData, Vols[V].Serial);
          WrB(PData + 4, Length(S));
          PutStr(PData + 5, S, 12);
        End;
    Else
      R := ERROR_INVALID_LEVEL;
    End;
  End
  Else If Level = 2 Then
  Begin
    L := RdB(PData);
    S := '';
    While Length(S) < L Do S := S + Chr(RdB(PData + 1 + Length(S)));
    If (L > 32) Or (CheckName(S) <> NO_ERROR) And (L > 0) Then R := ERROR_INVALID_NAME
    Else
    Begin
      R := SetLabel(V, S);
      If (R = NO_ERROR) And (Vols[V].PVpfsi <> 0) Then PutStr(Vols[V].PVpfsi + 24, Copy(S, 1, 11), 12);
    End;
  End
  Else
    R := ERROR_INVALID_LEVEL;
  FS_FSINFO := R;
End;

{ ---------------------------------------------------------------------
  FS_FLUSHBUF(hVPB, flag)
    Ecrire tout ce qui concerne le volume (tailles et dates des fichiers
    ouverts, etat du volume). }
Function FS_FLUSHBUF(HVpb, Flag : LongInt) : LongInt;
Var V, I, R : LongInt;
Begin
  V := MVol(HVpb);
  If V < 0 Then R := ERROR_INVALID_DRIVE
  Else
  Begin
    For I := 0 To MaxObj - 1 Do
      If Objs[I].Used And (Objs[I].Vol = V) Then ObjSync(I);
    R := FlushVol(V);
  End;
  FS_FLUSHBUF := R;
End;

{ ---------------------------------------------------------------------
  FS_SHUTDOWN(type, reserved)
    type 0 : debut de l'arret du systeme (tout ecrire) ; type 1 : fin
    (les volumes sont marques fermes proprement). }
Function FS_SHUTDOWN(SType, Reserved : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To MaxObj - 1 Do
    If Objs[I].Used Then ObjSync(I);
  For I := 0 To MaxVol - 1 Do
    If Vols[I].Used And Vols[I].Mounted Then FlushVol(I);
  If SType = 1 Then ShutDown := True;
  FS_SHUTDOWN := NO_ERROR;
End;

{ Message d'une erreur propre a FAT (FSCTL_ERROR_INFO) }
Function ErrText(E : LongInt) : String;
Var S : String;
Begin
  Case E Of
    ERROR_INVALID_DATA      : S := 'Structure FAT endommagee (lancer la verification du volume).';
    ERROR_DISK_FULL         : S := 'Le volume FAT est plein.';
    ERROR_CANNOT_MAKE       : S := 'Le repertoire racine (FAT12 ou FAT16) est plein.';
    ERROR_EAS_NOT_SUPPORTED : S := 'Les attributs etendus ne sont pas enregistres sur un volume FAT.';
    ERROR_NOT_DOS_DISK      : S := 'Ce volume n''est pas un volume FAT.';
    ERROR_WRITE_PROTECT     : S := 'Volume FAT en lecture seule.';
    ERROR_FILENAME_EXCED_RANGE : S := 'Nom de fichier trop long (255 caracteres au plus).';
  Else
    S := '';
  End;
  ErrText := S;
End;

{ ---------------------------------------------------------------------
  FS_FSCTL(pArgdat, iArgType, func, pParm, lenParm, plenParmIO, pData,
           lenData, plenDataIO)
    Fonctions de controle du pilote :
      1      FSCTL_ERROR_INFO : *pParm = code -> texte dans pData
      2      FSCTL_MAX_EASIZE : pData <- taille maximale d'un EA (2
             octets) et d'une liste d'EA (4 octets) : 0 (pas d'EA)
      8000h  formater (FAT32, ou FAT16 sous 64 Mo, FAT12 sous 8 Mo) :
             pParm = hVPB, adresse du nom de volume (ou 0), debut de la
             partition sur le disque (secteurs caches du BPB, si lenParm
             >= 12) ; le volume doit avoir ete presente au pilote
             (FS_MOUNT 0 ou 3) ; le code d'amorcage est ecrit
      8001h  verifier : pParm = hVPB, options (bit 0 : corriger) ;
             pData <- erreurs, clusters perdus, repertoires, fichiers,
             entrees de repertoire en service, clusters utilises,
             clusters libres, total des clusters, 0 (36 octets)
      8002h  statistiques : pParm = hVPB ; pData <- lectures servies par
             l'antememoire, lectures du disque, clusters libres, total
             des clusters, 0, octets par cluster,
             volume modifie, fichiers ouverts, volume mal ferme au montage,
             verification automatique demandee (/AUTOCHECK)
      8003h  ecrire le code d'amorcage FAT32 (comme SYS) : pParm =
             hVPB, debut de la partition (si lenParm >= 8 ; -1 : garder
             les secteurs caches du BPB) }
Function FS_FSCTL(PArgdat, IArgType, Func, PParm, LenParm, PLenParmIO, PData, LenData, PLenDataIO : LongInt) : LongInt;
Var V, R, I, Lost, N, Hid : LongInt; S : String;
Begin
  R := NO_ERROR;
  Case Func Of
    1 :
      Begin
        S := ErrText(RdL(PParm));
        If S = '' Then R := ERROR_INVALID_PARAMETER
        Else If Length(S) + 1 > LenData Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          PutStr(PData, S, LenData);
          WrL(PLenDataIO, Length(S) + 1);
        End;
      End;
    2 :
      If LenData < 6 Then R := ERROR_BUFFER_OVERFLOW
      Else
      Begin
        WrW(PData, 0);
        WrL(PData + 2, 0);
        WrL(PLenDataIO, 6);
      End;
    $8000 :
      Begin
        V := FindVol(RdL(PParm));
        If V < 0 Then R := ERROR_INVALID_DRIVE
        Else
        Begin
          For I := 0 To MaxObj - 1 Do
            If Objs[I].Used And (Objs[I].Vol = V) Then R := ERROR_PATH_BUSY;
          If R = NO_ERROR Then
          Begin
            Vols[V].Mounted := False;
            CacheDropVol(V);
            If LenParm >= 8 Then S := GetStr(RdL(PParm + 4)) Else S := '';
            If LenParm >= 12 Then Hid := RdL(PParm + 8) Else Hid := 0;
            R := FormatVol(V, S, Hid);
            If R = NO_ERROR Then R := DevIO(V, DVIO_OPREAD, 0, 1, LongInt(@SecBuf));
            If R = NO_ERROR Then R := MountVol(V, LongInt(@SecBuf));
            If (R = NO_ERROR) And (Vols[V].PVpfsi <> 0) Then
            Begin
              WrL(Vols[V].PVpfsi, Vols[V].Serial);
              PutStr(Vols[V].PVpfsi + 24, Copy(GetLabel(V), 1, 11), 12);
            End;
          End;
        End;
      End;
    $8001 :
      Begin
        V := MVol(RdL(PParm));
        If V < 0 Then R := ERROR_INVALID_DRIVE
        Else If LenData < 36 Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          For I := 0 To MaxObj - 1 Do
            If Objs[I].Used And (Objs[I].Vol = V) Then ObjSync(I);
          N := 0;
          If LenParm >= 8 Then N := RdL(PParm + 4);
          If ((N And 1) <> 0) And Vols[V].RO Then R := ERROR_WRITE_PROTECT
          Else R := CheckVol(V, (N And 1) <> 0, Lost);
          If (R = NO_ERROR) And ((N And 1) <> 0) Then
          Begin
            { volume corrige : il n'est plus marque modifie }
            Vols[V].Dirty := True;
            If FlushVol(V) = NO_ERROR Then Vols[V].WasDirty := False;
          End;
          If R = NO_ERROR Then
          Begin
            WrL(PData, ChkErrors);
            WrL(PData + 4, Lost);
            WrL(PData + 8, ChkDirs);
            WrL(PData + 12, ChkFiles);
            WrL(PData + 16, ChkRecs);
            WrL(PData + 20, ChkUsed);
            WrL(PData + 24, Vols[V].FreeClus);
            WrL(PData + 28, Vols[V].NClus);
            WrL(PData + 32, 0);
            WrL(PLenDataIO, 36);
          End;
        End;
      End;
    $8002 :
      Begin
        V := MVol(RdL(PParm));
        If V < 0 Then R := ERROR_INVALID_DRIVE
        Else If LenData < 32 Then R := ERROR_BUFFER_OVERFLOW
        Else
        Begin
          N := 0;
          For I := 0 To MaxObj - 1 Do
            If Objs[I].Used And (Objs[I].Vol = V) Then Inc(N);
          WrL(PData, CacheHits);
          WrL(PData + 4, CacheMiss);
          WrL(PData + 8, Vols[V].FreeClus);
          WrL(PData + 12, Vols[V].NClus);
          WrL(PData + 16, 0);
          WrL(PData + 20, Vols[V].Cb);
          If Vols[V].Dirty Then WrL(PData + 24, 1) Else WrL(PData + 24, 0);
          WrL(PData + 28, N);
          If LenData >= 40 Then
          Begin
            If Vols[V].WasDirty Then WrL(PData + 32, 1) Else WrL(PData + 32, 0);
            If Pos(Chr(65 + Vols[V].Drive), OptAuto) > 0 Then WrL(PData + 36, 1) Else WrL(PData + 36, 0);
            WrL(PLenDataIO, 40);
          End
          Else
            WrL(PLenDataIO, 32);
        End;
      End;
    $8003 :
      Begin
        V := MVol(RdL(PParm));
        If V < 0 Then R := ERROR_INVALID_DRIVE
        Else If Vols[V].RO Then R := ERROR_WRITE_PROTECT
        Else
        Begin
          If LenParm >= 8 Then Hid := RdL(PParm + 4) Else Hid := -1;
          R := WriteBoot(V, Hid);
        End;
      End;
  Else
    R := ERROR_INVALID_FUNCTION;
  End;
  FS_FSCTL := R;
End;

{ ---------------------------------------------------------------------
  FS_IOCTL(psffsi, psffsd, cat, func, pParm, lenMaxParm, plenInOutParm,
           pData, lenMaxData, plenInOutData)
    Controle de peripherique sur un fichier ouvert du volume.
    Categorie 8 (disque), fonction 63h : parametres du peripherique
    (BPB du volume, cylindres, type, attributs : 31 octets). }
Function FS_IOCTL(Psffsi, Psffsd, Cat, Func, PParm, LenMaxParm, PLenParm, PData, LenMaxData, PLenData : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  R := NO_ERROR;
  V := MVol(RdL(Psffsi + 4));
  If V < 0 Then R := ERROR_INVALID_DRIVE
  Else If Cat <> 8 Then R := ERROR_INVALID_CATEGORY
  Else If Func <> $63 Then R := ERROR_INVALID_FUNCTION
  Else If LenMaxData < 31 Then R := ERROR_BUFFER_OVERFLOW
  Else
  Begin
    R := DevIO(V, DVIO_OPREAD, 0, 1, LongInt(@SecBuf));
    If R = NO_ERROR Then
    Begin
      MoveMem(LongInt(@SecBuf) + 11, PData, 25);
      WrW(PData + 25, Vols[V].TotSec Div (63 * 16));
      WrB(PData + 27, 5);
      WrW(PData + 28, 1);
      WrB(PData + 30, 0);
      WrL(PLenData, 31);
    End;
  End;
  FS_IOCTL := R;
End;

{ --- verrous et entrees/sorties groupees --- }

Function DoUnlock(O, Owner, Ofs, Len : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := ERROR_LOCK_VIOLATION;
  For I := 0 To MaxLock - 1 Do
    If (R <> NO_ERROR) And Locks[I].Used And (Locks[I].Obj = O) And (Locks[I].Owner = Owner) And
       (Locks[I].Ofs = Ofs) And (Locks[I].Len = Len) Then
    Begin
      Locks[I].Used := False;
      R := NO_ERROR;
    End;
  DoUnlock := R;
End;

Function DoLock(O, Owner, Ofs, Len : LongInt; Shared : Boolean) : LongInt;
Var I, R, F : LongInt;
Begin
  R := NO_ERROR;
  If (Ofs < 0) Or (Len < 0) Then R := ERROR_INVALID_PARAMETER
  Else If LockConflict(O, Owner, Ofs, Len, Not Shared) Then R := ERROR_LOCK_VIOLATION
  Else
  Begin
    F := -1;
    For I := MaxLock - 1 DownTo 0 Do
      If Not Locks[I].Used Then F := I;
    If F < 0 Then R := 36                               { ERROR_SHARING_BUFFER_EXCEEDED }
    Else
    Begin
      Locks[F].Used := True;
      Locks[F].Obj := O;
      Locks[F].Owner := Owner;
      Locks[F].Pid := RdL(Owner + 32);
      Locks[F].Ofs := Ofs;
      Locks[F].Len := Len;
      Locks[F].Shared := Shared;
    End;
  End;
  DoLock := R;
End;

{ ---------------------------------------------------------------------
  FS_FILELOCKS(psffsi, psffsd, pUnLockRange, pLockRange, timeout, flags)
    Lever puis poser un verrou de plage (FILELOCK : debut, longueur ;
    0 = aucun). flags bit 0 : verrou partage. Le pilote n'attend pas :
    une plage deja verrouillee rend ERROR_LOCK_VIOLATION. }
Function FS_FILELOCKS(Psffsi, Psffsd, PUnlock, PLock, Timeout, Flags : LongInt) : LongInt;
Var H, O, R : LongInt;
Begin
  R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    O := Opens[H].Obj;
    If PUnlock <> 0 Then
      If RdL(PUnlock + 4) > 0 Then R := DoUnlock(O, Psffsi, RdL(PUnlock), RdL(PUnlock + 4));
    If (R = NO_ERROR) And (PLock <> 0) Then
      If RdL(PLock + 4) > 0 Then R := DoLock(O, Psffsi, RdL(PLock), RdL(PLock + 4), (Flags And 1) <> 0);
  End;
  FS_FILELOCKS := R;
End;

{ ---------------------------------------------------------------------
  FS_CANCELLOCKREQUEST(psffsi, psffsd, pLockRange)
    Annuler une demande de verrou en attente : le pilote ne met jamais
    une demande en attente, il n'y a donc rien a annuler. }
Function FS_CANCELLOCKREQUEST(Psffsi, Psffsd, PLockRange : LongInt) : LongInt;
Begin
  If OpenOf(Psffsd) < 0 Then FS_CANCELLOCKREQUEST := ERROR_INVALID_HANDLE
  Else FS_CANCELLOCKREQUEST := NO_ERROR;
End;

{ ---------------------------------------------------------------------
  FS_FILEIO(psffsi, psffsd, pCmdList, cbCmdList, poError, IOflag)
    Suite de commandes (format de DosFileIO) : 0 verrouiller (cmd,
    nombre, delai ; puis partage, debut, longueur), 1 deverrouiller
    (cmd, nombre ; puis debut, longueur), 2 deplacer (cmd, methode,
    distance, position rendue), 3 lire et 4 ecrire (cmd, tampon,
    longueur, longueur traitee). *poError <- position de la commande
    en erreur. }
Function FS_FILEIO(Psffsi, Psffsd, PCmd, CbCmd, POError, IOFlag : LongInt) : LongInt;
Var H, P, Stop, Cmd, N, I, R, Len : LongInt;
Begin
  R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE;
  P := PCmd;
  Stop := PCmd + CbCmd;
  While (P < Stop) And (R = NO_ERROR) Do
  Begin
    Cmd := RdW(P);
    Case Cmd Of
      0 :
        Begin
          N := RdW(P + 2);
          For I := 0 To N - 1 Do
            If R = NO_ERROR Then
              R := DoLock(Opens[H].Obj, Psffsi, RdL(P + 8 + I * 10 + 2), RdL(P + 8 + I * 10 + 6),
                          (RdW(P + 8 + I * 10) And 1) <> 0);
          If R = NO_ERROR Then P := P + 8 + N * 10;
        End;
      1 :
        Begin
          N := RdW(P + 2);
          For I := 0 To N - 1 Do
            If R = NO_ERROR Then R := DoUnlock(Opens[H].Obj, Psffsi, RdL(P + 4 + I * 8), RdL(P + 4 + I * 8 + 4));
          If R = NO_ERROR Then P := P + 4 + N * 8;
        End;
      2 :
        Begin
          R := FS_CHGFILEPTR(Psffsi, Psffsd, RdL(P + 4), RdW(P + 2), IOFlag);
          If R = NO_ERROR Then
          Begin
            WrL(P + 8, RdL(Psffsi + 24));
            P := P + 12;
          End;
        End;
      3, 4 :
        Begin
          Len := RdW(P + 6);
          If Cmd = 3 Then R := FS_READ(Psffsi, Psffsd, RdL(P + 2), LongInt(@Len), IOFlag)
          Else R := FS_WRITE(Psffsi, Psffsd, RdL(P + 2), LongInt(@Len), IOFlag);
          WrW(P + 8, Len);
          If R = NO_ERROR Then P := P + 10;
        End;
    Else
      R := ERROR_INVALID_FUNCTION;
    End;
  End;
  If R <> NO_ERROR Then WrL(POError, P - PCmd);
  FS_FILEIO := R;
End;

{ --- processus, tuyaux nommes, noms --- }

{ ---------------------------------------------------------------------
  FS_EXIT(uid, pid, pdb)
    Fin d'un processus : ses verrous, recherches et surveillances sont
    liberes. }
Function FS_EXIT(Uid, Pid, Pdb : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To MaxLock - 1 Do
    If Locks[I].Used And (Locks[I].Pid = Pid) Then Locks[I].Used := False;
  For I := 0 To MaxFind - 1 Do
    If Finds[I].Used And (Finds[I].Pid = Pid) Then Finds[I].Used := False;
  For I := 0 To MaxNote - 1 Do
    If Notes[I].Used And (Notes[I].Pid = Pid) Then Notes[I].Used := False;
  FS_EXIT := NO_ERROR;
End;

{ ---------------------------------------------------------------------
  FS_NMPIPE(psffsi, psffsd, OpType, pOpRec, pData, pName)
    Operations sur les tuyaux nommes : les tuyaux nommes ne sont pas sur
    un volume FAT (ils relevent du noyau). }
Function FS_NMPIPE(Psffsi, Psffsd, OpType, POpRec, PData, PName : LongInt) : LongInt;
Begin
  FS_NMPIPE := ERROR_NOT_SUPPORTED;
End;

{ ---------------------------------------------------------------------
  FS_PROCESSNAME(pNameBuf)
    Mettre un nom sous sa forme canonique (en place) : les points et
    espaces de fin de chaque composant sont retires (regle Win32). }
Function FS_PROCESSNAME(PNameBuf : LongInt) : LongInt;
Var S, T, C : String; I : LongInt;
Begin
  S := GetStr(PNameBuf);
  T := '';
  C := '';
  For I := 1 To Length(S) + 1 Do
  Begin
    If (I > Length(S)) Or (S[I] = '\') Or (S[I] = '/') Then
    Begin
      If (C <> '.') And (C <> '..') Then
        While (Length(C) > 0) And ((C[Length(C)] = '.') Or (C[Length(C)] = ' ')) Do Delete(C, Length(C), 1);
      T := T + C;
      If I <= Length(S) Then T := T + S[I];
      C := '';
    End
    Else
      C := C + S[I];
  End;
  PutStr(PNameBuf, T, Length(T) + 1);
  ProcName := T;
  FS_PROCESSNAME := NO_ERROR;
End;

{ --- fichier d'echange (pagination) --- }

{ ---------------------------------------------------------------------
  FS_SETSWAP(psffsi, psffsd)
    Le fichier ouvert devient le fichier d'echange du systeme. }
Function FS_SETSWAP(Psffsi, Psffsd : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then FS_SETSWAP := ERROR_INVALID_HANDLE
  Else
  Begin
    Objs[Opens[H].Obj].Swap := True;
    FS_SETSWAP := NO_ERROR;
  End;
End;

{ ---------------------------------------------------------------------
  FS_OPENPAGEFILE(pFlags, pcMaxReq, pName, psffsi, psffsd, ulOpenMode,
                  usOpenFlag, usAttr, Reserved)
    Ouvrir ou creer le fichier d'echange ; *pcMaxReq <- nombre maximal de
    pages par appel de FS_DOPAGEIO, *pFlags <- 0 (adresses lineaires). }
Function FS_OPENPAGEFILE(PFlags, PcMaxReq, PName, Psffsi, Psffsd, OpenMode, OpenFlag, Attr, Reserved : LongInt) : LongInt;
Var R, Act, Gen, H : LongInt;
Begin
  R := FS_OPENCREATE(0, 0, PName, -1, Psffsi, Psffsd, OpenMode, OpenFlag, LongInt(@Act), Attr, 0, LongInt(@Gen));
  If R = NO_ERROR Then
  Begin
    H := OpenOf(Psffsd);
    Objs[Opens[H].Obj].Swap := True;
    WrL(PcMaxReq, 16);
    WrL(PFlags, 0);
  End;
  FS_OPENPAGEFILE := R;
End;

{ ---------------------------------------------------------------------
  FS_ALLOCATEPAGESPACE(psffsi, psffsd, lSize, lWantContig)
    Fixer la taille du fichier d'echange a lSize octets (allocation aussi
    contigue que possible). }
Function FS_ALLOCATEPAGESPACE(Psffsi, Psffsd, LSize, LWantContig : LongInt) : LongInt;
Var H, O, R : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    O := Opens[H].Obj;
    R := SetSize(O, LSize);
    FillSffsi(Psffsi, O);
    If R = NO_ERROR Then R := ObjSync(O);
  End;
  FS_ALLOCATEPAGESPACE := R;
End;

{ ---------------------------------------------------------------------
  FS_DOPAGEIO(psffsi, psffsd, pList)
    Lire ou ecrire des pages de 4 Ko du fichier d'echange. Liste :
      +0 nombre de commandes, +4 options, +8 options rendues, puis par
      commande (16 octets) : commande (1 lire, 2 ecrire, 3 verifier),
      etat rendu (0 ou code d'erreur), adresse de la page, position dans
      le fichier. }
Function FS_DOPAGEIO(Psffsi, Psffsd, PList : LongInt) : LongInt;
Var H, O, R, N, I, E, Got, Done, St : LongInt;
Begin
  R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    O := Opens[H].Obj;
    N := RdL(PList);
    WrL(PList + 8, 0);
    For I := 0 To N - 1 Do
    Begin
      E := PList + 12 + I * 16;
      Case RdL(E) Of
        1 :
          Begin
            St := ReadData(O, RdL(E + 12), RdL(E + 8), 4096, Got);
            If (St = NO_ERROR) And (Got < 4096) Then FillMem(RdL(E + 8) + Got, 4096 - Got, 0);
          End;
        2 : St := WriteData(O, RdL(E + 12), RdL(E + 8), 4096, Done);
        3 : St := ReadData(O, RdL(E + 12), LongInt(@BigBuf), 4096, Got);
      Else
        St := ERROR_INVALID_FUNCTION;
      End;
      WrL(E + 4, St);
      If St <> NO_ERROR Then
      Begin
        R := St;
        WrL(PList + 8, 1);
      End;
    End;
    FillSffsi(Psffsi, O);
  End;
  FS_DOPAGEIO := R;
End;

{ ==================================================================== }
{ Exportations et initialisation                                       }
{ ==================================================================== }

exports
  FS_ALLOCATEPAGESPACE, FS_ATTACH, FS_ATTRIBUTE, FS_CANCELLOCKREQUEST,
  FS_CHDIR, FS_CHGFILEPTR, FS_CLOSE, FS_COMMIT, FS_COPY, FS_DELETE,
  FS_DOPAGEIO, FS_EXIT, FS_FILEATTRIBUTE, FS_FILEINFO, FS_FILEIO,
  FS_FILELOCKS, FS_FINDCLOSE, FS_FINDFIRST, FS_FINDFROMNAME, FS_FINDNEXT,
  FS_FINDNOTIFYCLOSE, FS_FINDNOTIFYFIRST, FS_FINDNOTIFYNEXT, FS_FLUSHBUF,
  FS_FSCTL, FS_FSINFO, FS_INIT, FS_IOCTL, FS_MKDIR, FS_MOUNT, FS_MOVE,
  FS_NAME, FS_NEWSIZE, FS_NMPIPE, FS_OPENCREATE, FS_OPENPAGEFILE,
  FS_PATHINFO, FS_PROCESSNAME, FS_READ, FS_RMDIR, FS_SETSWAP, FS_SHUTDOWN,
  FS_WRITE;

BEGIN
  InitDone := False;
  CacheData := 0; FmBuf := 0;
  FS_INIT(0, 0, 0);
END.
