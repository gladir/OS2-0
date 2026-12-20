{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2KRNL)
  @description: Noyau OS/2-0 32 bits (OS2KRNL).
}

Program OS2KRNL;

{ Compilation : OS2PC -COS2KRNL OS2KRNL.PAS   (produit le fichier OS2KRNL)

  OS2KRNL est une image PE 80386 liee a l'adresse 00100000h (1 Mo).
  OS2LDR la recopie a cette adresse, passe en mode protege (GDT plate,
  08h = code, 10h = donnees) et saute au programme principal avec une
  pile en 00090000h. Le bloc d'information d'amorcage est en 00000500h.

  Le noyau est ecrit en un seul fichier, par parties :

    Partie 1  - Constantes, types et variables
    Partie 2  - Utilitaires (memoire, chaines, nombres)
    Partie 3  - Console VGA texte et port serie COM1 (journal)
    Partie 4  - Processeur : GDT, IDT, exceptions (ecran TRAP), PIC
    Partie 5  - Minuterie (PIT), horloge temps reel (CMOS), haut-parleur
    Partie 6  - Clavier (IRQ 1) et editeur de ligne de commande
    Partie 6a - Presse-papiers texte du systeme : Maj+Inser (coller) et
                Ctrl+Inser (marquer) en plein ecran, KrnTaskCtl 140-142
    Partie 6b - Souris PS/2 (IRQ 12), lue par MOUCALLS.DLL
    Partie 6c - Imprimante (ports paralleles) et moniteurs (MONCALLS.DLL)
    Partie 7  - Memoire : tas du noyau et memoire physique
    Partie 8  - Pagination : fenetre des processus (00400000h-007FFFFFh)
    Partie 9  - Pilote ATAPI (CD-ROM IDE, mode PIO)
    Partie 9b - Peripheriques bloc : disques durs IDE (PIO) et disque
                virtuel pour les systemes de fichiers installables
    Partie 10 - Systeme de fichiers ISO 9660 et disque virtuel en memoire
    Partie 11 - Table des handles, chemins et repertoire courant
    Partie 11b- Systemes de fichiers installables (IFS= : HPFS.IFS),
                FSH_DOVOLIO et aiguillage des unites D: a Z:
    Partie 12 - Couche API (DOSCALLS) utilisee par le runtime de OS2PC
    Partie 13 - Chargeur de programmes PE et processus
    Partie 14 - Demarrage du systeme : CONFIG.SYS et CMD.EXE
    Partie 13f- Programmes compresses (format OS2Z de MKZEXE) : inflate
                en Pascal, ExeUnpack dans LoadProgram, KrnTaskCtl 130-132
    Partie 13e- Virtualisation materielle (KrnVirt) : AMD-V (SVM + NPT),
                Intel VT-x (VMX + EPT, invite sans restriction) ou mode
                virtuel 8086, pour les machines de VIRTUAL.EXE
    Partie 13g- Hotes 16 bits de WIN-OS/2 (WINOS2.EXE) : selecteurs de la
                LDT, appels de code 16 bits a l'anneau 3 et rappels,
                fautes renvoyees a l'hote, KrnTaskCtl 220-227
    Video     - appel du BIOS en mode reel (KERNEL/BIOSCALL.ASM, recopie
                en 0000:7000) et modes VESA du BIOS VBE : KrnVideo
                (liste des modes a memoire lineaire, passage a un mode
                VESA ou a un mode du BIOS), utilise par VIOCALLS.DLL

  Couche API : le runtime genere par OS2PC (WriteLn, ReadLn, unites Crt
  et Dos, fichiers...) appelle des fonctions de style Win32 (WriteFile,
  CreateFileA, FindFirstFileA...). Pour la cible -COS2KRNL, le compilateur
  relie chacun de ces appels a la procedure Pascal du noyau de meme nom
  et les publie dans la table d'exportation DOSCALLS.DLL de l'image. Le
  meme runtime sert donc au noyau lui-meme et aux programmes OS/2-0
  (CMD.EXE compile avec OS2PC -COS2), dont les importations sont liees
  par le chargeur de la partie 13. Les parametres de ces procedures sont
  des valeurs 32 bits (LongInt) : les pointeurs sont des adresses
  lineaires lues et ecrites avec Mem, MemW et MemL[0:adresse].

  Unites : C: est le CD-ROM d'amorcage (avec un disque virtuel superpose
  pour les fichiers crees) ; les volumes reconnus par un pilote IFS
  (partitions de type 07h des disques durs IDE, puis disque virtuel
  /RAMDISK:n) recoivent les lettres D: et suivantes, et leurs fichiers
  sont confies aux points d'entree FS_* du pilote.

  Les programmes s'executent en anneau 0, dans une fenetre de 4 Mo
  (00400000h-007FFFFFh) propre a chaque processus (pagination).

  Multitache : chaque fil d'execution est une tache (la tache 0 est le
  noyau) ; CtxSwitch change de pile. Une attente (Idle) cede le
  processeur aux autres taches (arret du processeur quand toutes
  attendent) ; la minuterie (100 Hz) interrompt toutes les 30 ms une
  tache qui execute le code de son programme : le noyau et les DLL, dont
  les donnees sont globales, ne sont jamais interrompus, et un programme
  de PM (PMWIN.DLL appelle ses procedures de fenetre) n'est pas preempte.
  CreateProcessA est asynchrone (WaitForSingleObject attend la fin) ;
  KrnTaskCtl sert DOSCALLS.DLL (fils, attentes, etat des processus).

  Sessions : une session a son ecran (tampon video logique de 32 Ko), sa
  console (curseur, attribut, lignes) et sa file du clavier. La table de
  pages des 4 premiers Mo est propre a chaque session : celle qui est au
  premier plan voit le VGA en 000A0000h et 000B8000h, les autres leur
  tampon (et une zone perdue pour la memoire graphique). Les ports du VGA
  ne sont programmes que par la session au premier plan (VIOCALLS,
  PMWIN, PMGPI). Alt+Echap passe a la session suivante, Ctrl+Echap
  revient a Presentation Manager ; KrnSesCtl cree les sessions, les met
  au premier plan et fait entrer les programmes de PM dans la session de
  PM. }

{$R-,S-,I-}

{ ==================================================================== }
{ Partie 1 - Constantes, types et variables                            }
{ ==================================================================== }

Const
  KVersion      = '0.1';
  BootInfo      = $00000500;
  E820Table     = $00000600;
  VideoBase     = $000B8000;
  ScrCols       = 80;
  ScrRows       = 25;
  Com1          = $3F8;

  { Selecteurs de la GDT }
  SelCode       = $08;
  SelData       = $10;

  { Fenetre des processus }
  ProcWinBase   = $00400000;
  ProcWinSize   = $00400000;
  ProcStackSize = $00040000;   { 256 Ko de pile par processus }
  PhysProcBase  = $01000000;   { memoire physique des processus (>= 16 Mo) }
  { region des DLL (8 Mo - 16 Mo), partagee ; quand elle est pleine, une
    DLL va dans un bloc de memoire physique pris a la demande (PAlloc) :
    la memoire des processus n'est reduite que si c'est necessaire }
  DllBase       = $00800000;
  DllTop        = $01000000;
  ModFirstCap   = 16;          { table des modules : 16 entrees, doublee au besoin }
  DllAlign      = $00010000;   { placement des DLL relogees : 64 Ko }

  { Memoire physique geree : les adresses sont des LongInt signes ; au-dela
    de 2 Go, PhysTop (MemTotalKb * 1024) devenait negatif et le noyau se
    bloquait au demarrage (VirtualBox propose souvent 2 a 4 Go). Le reste
    de la memoire est ignore. }
  MaxPhysKb     = 1792 * 1024;

  { Tas du noyau }
  HeapMagicUsed = $55534544;   { 'DESU' }
  HeapMagicFree = $45455246;   { 'FREE' }

  { Handles }
  HStdIn        = $10;
  HStdOut       = $11;
  HStdErr       = $12;
  HFileBase     = $100;
  HFindBase     = $200;
  HProcBase     = $300;
  MaxFiles      = 128;
  MaxFinds      = 64;
  MaxProcs      = 64;
  MaxTasks      = 128;         { taches (fils d'execution) ; la 0 est le noyau }
  MaxSess       = 16;          { sessions (ecran et clavier) }
  MaxPBlk       = 2304;        { blocs de memoire physique des processus }
  HThreadBase   = $400;        { handles de fils (CreateProcessA) }
  ThreadStackMin = $00010000;  { pile minimale d'un fil (64 Ko) }
  MaxRamFiles   = 128;

  { Codes d'erreur (GetLastError, compatibles DOS/Win32) }
  ErrNone       = 0;
  ErrFileNotFound = 2;
  ErrPathNotFound = 3;
  ErrTooManyOpen  = 4;
  ErrAccessDenied = 5;
  ErrInvalidHandle = 6;
  ErrNotEnoughMem = 8;
  ErrBadFormat    = 11;
  ErrInvalidDrive = 15;
  ErrCurrentDir   = 16;
  ErrNoMoreFiles  = 18;
  ErrWriteProtect = 19;
  ErrNotReady     = 21;
  ErrFileExists   = 80;
  ErrInvalidParam = 87;
  ErrDirNotEmpty  = 145;
  ErrAlreadyExists = 183;

  FileAttrReadOnly  = $01;
  FileAttrHidden    = $02;
  FileAttrSystem    = $04;
  FileAttrDirectory = $10;
  FileAttrArchive   = $20;
  FileAttrNormal    = $80;

Type
  TGate = Record
    OfsLo  : Word;
    Sel    : Word;
    Flags  : Word;
    OfsHi  : Word;
  End;

  TDescPtr = Record
    Limit  : Word;
    Base   : LongInt;
  End;

  { Fichier ouvert }
  TOpenFile = Record
    Used     : Boolean;
    IsRam    : Boolean;      { fichier du disque virtuel }
    RamIdx   : LongInt;
    Lba      : LongInt;      { premier secteur ISO 9660 }
    Size     : LongInt;
    Pos      : LongInt;
    CanWrite : Boolean;
    IsNul    : Boolean;      { peripherique NUL }
    IsCon    : Boolean;      { peripherique CON }
    IsPrn    : Boolean;      { imprimante PRN, LPT1 a LPT3 }
    PrnIdx   : LongInt;      { 0 = LPT1 }
    Time     : LongInt;      { date et heure DOS }
    Owner    : LongInt;      { processus proprietaire }
    Name     : String[127];
    IsIfs    : Boolean;      { fichier d'un volume IFS (HPFS.IFS...) }
    IfsDrv   : LongInt;      { unite (3 = D:) }
    IsFlp    : Boolean;      { fichier de la disquette A: (Lba = 1er cluster) }
    ShAcc    : LongInt;      { SHARE : acces demande (bit 0 lecture, 1 ecriture) }
    ShMode   : LongInt;      { SHARE : partage permis (bit 0 lecture, 1 ecriture) }
    Sffsi    : Array[0..63] Of Byte;   { SFT : partie du noyau }
    Sffsd    : Array[0..31] Of Byte;   { SFT : partie du pilote }
  End;

  { Recherche FindFirst/FindNext }
  TFind = Record
    Used     : Boolean;
    Dir      : String[127];  { repertoire (chemin complet) }
    Mask     : String[12];
    IsoIdx   : LongInt;      { position dans le repertoire ISO }
    RamIdx   : LongInt;      { position dans le disque virtuel }
    Owner    : LongInt;
    IsIfs    : Boolean;      { recherche sur un volume IFS }
    IfsDrv   : LongInt;
    IsFlp    : Boolean;      { recherche sur la disquette A: (IsoIdx : entree) }
    FlpClus  : LongInt;      { cluster du repertoire (0 : racine) }
    Fsfsi    : Array[0..7] Of Byte;
    Fsfsd    : Array[0..31] Of Byte;
  End;

  { Fichier ou repertoire du disque virtuel (cree en cours d'execution) }
  TRamFile = Record
    Used     : Boolean;
    Path     : String[127];  { chemin complet en majuscules, ex. C:\TMP\A.TXT }
    Attr     : LongInt;
    Data     : LongInt;      { adresse du contenu dans le tas }
    Size     : LongInt;
    Cap      : LongInt;
    Time     : LongInt;      { date et heure au format DOS }
    Deleted  : Boolean;      { masque un fichier du CD-ROM (suppression) }
  End;

  { Processus }
  TProcess = Record
    Used      : Boolean;
    Running   : Boolean;
    Parent    : LongInt;
    PhysBase  : LongInt;     { memoire physique de la fenetre }
    PhysSize  : LongInt;
    PageTable : LongInt;     { table des pages de la fenetre }
    ExitCode  : LongInt;
    SavedEsp  : LongInt;     { pile du parent (retour de ExitProcess) }
    Filter    : LongInt;     { SetUnhandledExceptionFilter }
    CmdBuf    : LongInt;     { ligne de commande ASCIIZ (GetCommandLineA) }
    PtAlloc   : LongInt;     { bloc du tas de la table des pages }
    ImageSize : LongInt;
    ImgBase   : LongInt;     { adresse de l'image si elle n'est pas dans la
                               fenetre (programme LX de plus de 4 Mo, charge
                               a son adresse physique) ; 0 : 00400000h }
    CmdLine   : String;
    Name      : String[63];
    Path      : String[127];
    Serial    : LongInt;     { identificateur de processus (PID) unique }
    StdOutH   : LongInt;     { sortie standard redirigee (0 : console) }
    StdInH    : LongInt;     { entree standard redirigee (0 : clavier) :
                               cote droit d'un tube de CMD.EXE }
    CurDir    : String[127];
    MemLive   : Boolean;     { memoire physique pas encore rendue }
    HandleOpen : Boolean;    { handle du processus ouvert (code de sortie) }
    NoPreempt : Boolean;     { pas de preemption (programme de PM) }
    PrioCls   : LongInt;     { classe de priorite (DosSetPriority) : 1 temps
                               libre (tranche de 10 ms au lieu de 30) }
    NextTid   : LongInt;     { prochain identificateur de fil }
    Sess      : LongInt;     { session (ecran et clavier) }
    ConSess   : LongInt;     { session de la console (sortie standard) }
    IsLx      : Boolean;     { programme LX d'OS/2 (partie 13c) }
    LxEip     : LongInt;     { point d'entree }
    LxTib     : LongInt;     { bloc d'information de tache (FS:0) }
    LxFs      : LongInt;     { selecteur de FS }
    { debogage (OS2-Zero Debugger, KrnTaskCtl 60 a 69) : debogueur (indice
      + 1, 0 : aucun), point d'entree ou s'arreter au depart, cadre de la
      derniere interruption (registres sur la pile du fil arrete), evenement
      (0 depart, 1 pas a pas ou arret, 3 point d'arret, autre : exception),
      tache arretee, pas a pas demande a la reprise, CR2 }
    DbgOwner  : LongInt;
    DbgEntry  : LongInt;
    DbgFrame  : LongInt;
    DbgEvent  : LongInt;
    DbgTask   : LongInt;
    DbgStep   : Boolean;
    DbgCr2    : LongInt;
    DbgEOff   : LongInt;      { 4 : code d'erreur empile avant EIP }
    DbgHw     : LongInt;      { point d'arret materiel temporaire (DR0) }
  End;

Var
  { Console }
  CurRow, CurCol   : LongInt;
  ConRows          : LongInt;       { lignes de la console (les lignes du bas
                                      peuvent etre reservees, ex. FKA.DLL) }
  ConRowsOwner     : LongInt;       { processus qui a reduit la console }
  TextAttr         : LongInt;
  SerialOk         : Boolean;
  SerialMute       : Boolean;       { pas de copie serie (edition de ligne) }

  { Processeur }
  Gdt              : Array[0..19] Of LongInt;
  GdtPtr           : TDescPtr;
  Idt              : Array[0..255] Of TGate;
  IdtPtr           : TDescPtr;
  TrapFrame        : LongInt;
  DbgArm           : LongInt;       { debogueur (indice + 1) du prochain processus lance }
  DrOn             : Boolean;       { DR7 arme (point d'arret materiel) }
  CdLetter         : LongInt;       { demarrage d'un disque dur : lettre du CD-ROM (-1 aucune) }
  DbgBuf           : Array[0..4095] Of Byte;   { copie de la memoire d'un processus debogue }

  { Minuterie }
  Ticks            : LongInt;

  { Clavier }
  KbdBuf           : Array[0..63] Of LongInt;   { (scan shl 8) or ascii }
  KbdHead, KbdTail : LongInt;
  KbdXt, KbdTm     : Array[0..63] Of LongInt;   { etat et heure (ms) }
  KbdState         : LongInt;       { etat des touches (fsState d'OS/2) }
  KbdMode          : LongInt;       { 1 changements d'etat, 2 relachements }
  KbdE1            : LongInt;
  KbdMonOn         : Boolean;       { moniteurs KBD$ actifs (MONCALLS.DLL) }
  KbdMonPid        : LongInt;
  MonKV, MonKX, MonKT : Array[0..63] Of LongInt;   { frappes pour les moniteurs }
  MonKHead, MonKTail : LongInt;
  KbdShift, KbdCtrl, KbdAlt, KbdCaps, KbdNum, KbdE0 : Boolean;
  History          : Array[0..15] Of String[127];
  HistCount        : LongInt;
  HistOn           : Boolean;       { KEYS ON : rappel par les fleches }
  HistLast         : String[127];   { derniere ligne (F3, meme KEYS OFF) }
  LineBuf          : String;
  LinePos          : LongInt;       { prochain caractere a rendre par ReadFile }
  LineReady        : Boolean;

  { Memoire }
  HeapStart, HeapEnd : LongInt;
  MemTotalKb       : LongInt;
  MemUseKb         : LongInt;      { memoire geree (MemTotalKb plafonnee a MaxPhysKb) }
  PhysTop          : LongInt;

  { Pagination }
  PageDir          : LongInt;
  PagingOn         : Boolean;

  { ATAPI }
  AtaBase, AtaCtrl : LongInt;
  AtaSlave         : Boolean;
  AtaFound         : Boolean;
  SectBuf          : Array[0..2047] Of Byte;
  SectBufLba       : LongInt;
  UseBiosCache     : Boolean;

  { ISO 9660 }
  RootLba, RootSize : LongInt;

  { Fichiers, recherches, disque virtuel }
  Files            : Array[0..MaxFiles - 1] Of TOpenFile;
  Finds            : Array[0..MaxFinds - 1] Of TFind;
  RamFiles         : Array[0..MaxRamFiles - 1] Of TRamFile;
  LastError        : LongInt;

  { Processus }
  Procs            : Array[0..MaxProcs - 1] Of TProcess;
  CurProc          : LongInt;       { -1 = noyau }
  KernelDir        : String[127];
  EnvBlock         : Array[0..2047] Of Byte;  { NOM=VALEUR#0...#0#0 }
  EnvSize          : LongInt;
  ShellPath        : String[127];
  KCmdLine         : Array[0..255] Of Byte;
  ExcFilter        : LongInt;
  LibPath          : String;        { LIBPATH= de CONFIG.SYS }
  { JOIN : unite virtuelle -> repertoire (X:\REP, ou X:\ pour une
    unite entiere) ; '' : pas d'unite virtuelle }
  JoinTgt          : Array[0..25] Of String[80];
  { FSACCESS (sessions DOS) : '' meme unite, '!' unite cachee, sinon
    unite ou repertoire d'OS/2 (X:\ ou X:\REP) vu par la lettre DOS }
  FsaTgt           : Array[0..25] Of String[80];
  NextSerial       : LongInt;       { prochain PID }
  { MAXWAIT= (CONFIG.SYS) : secondes au bout desquelles une tache prete
    qui n'a pas eu le processeur passe devant les autres (3 par defaut) ;
    nombre de fois ou c'est arrive }
  MaxWaitSec, MaxWaitBoosts : LongInt;
  { MEMMAN= : bit 0 SWAP, 1 MOVE, 2 COMMIT, 3 PROTECT ; bit 8 : ligne
    MEMMAN= lue dans CONFIG.SYS }
  MemManFlags      : LongInt;
  { MODE : ports serie COM1 a COM4 (vitesse, bits de donnees, parite,
    bits d'arret x 10, reprise) et paralleles LPT1 a LPT3 (colonnes,
    lignes par pouce, reprise, redirection vers COMn : 0 aucune) ; page
    de codes choisie pour les sessions DOS (MODE CON CODEPAGE) et pages
    preparees }
  ComBaud, ComData, ComStop : Array[0..3] Of LongInt;
  ComPar, ComRetry : Array[0..3] Of Char;
  LptCols, LptLpi, LptRedir : Array[0..2] Of LongInt;
  LptRetry         : Array[0..2] Of Char;
  ModeCp, ModePrepCnt : LongInt;
  ModePrep         : Array[0..1] Of LongInt;
  { THREADS= : nombre maximal de taches (fils) du systeme (64 a 4095,
    limite a MaxTasks) ; TIMESLICE=x,y : tranche minimale et maximale en
    millisecondes et en tops de 10 ms (une tache qui garde le processeur
    jusqu'au bout de sa tranche voit la suivante allongee de x, jusqu'a y ;
    elle revient a x quand elle cede le processeur) }
  ThreadsMax       : LongInt;
  SliceMinMs, SliceMaxMs, SliceMinT, SliceMaxT : LongInt;
  { TRACE= / TRACEBUF= et commande TRACE : tampon circulaire d'evenements
    (enregistrements de 64 octets) ; codes majeurs actifs (bits), PID
    surveille (0 : tous), suspendu (/S) }
  TrcOn, TrcSusp   : Boolean;
  TrcMask          : Array[0..7] Of LongInt;
  TrcPid, TrcBuf, TrcCap, TrcHead, TrcCount, TrcTotal, TrcUnits : LongInt;
  { TRAPDUMP= : bit 0 ON (toute trappe), 1 R0/HF (trappes du code du
    systeme), 2 EF (exceptions des programmes), 3 LS (alertes et erreurs
    internes -> TRAPLOG.TXT) ; unite de chaque genre ; texte de la ligne }
  TrapDF           : LongInt;
  TrapDrvSys, TrapDrvExc, TrapDrvLog : Char;
  TrapCfg          : String[80];
  { SETVER : version de DOS rendue a certains programmes des sessions DOS
    (C:\SETVER.DAT : lignes NOM.EXT n.nn) }
  SvCount          : LongInt;
  SvName           : Array[0..63] Of String[12];
  SvVer            : Array[0..63] Of LongInt;    { majeure + mineure * 256 }
  { SHARE : controle du partage des fichiers et des verrous (actif apres la
    commande SHARE) ; place pour les noms (/F) et nombre de verrous (/L) }
  ShareOn          : Boolean;
  ShareSpace, ShareLocks : LongInt;
  LkFile, LkOwner, LkOff, LkLen : Array[0..255] Of LongInt;
  LkUsed           : LongInt;
  { DELDIR : suppression definitive demandee (DosForceDelete, purge) }
  DelForce         : Boolean;
  KOpenShare       : LongInt;   { partage des ouvertures de KOpenFile (3, sauf INT 21h 3Dh) }

  { Taches (multitache) : la tache 0 est le noyau ; chaque processus a son
    fil 1 et ses fils crees par KrnTaskCtl }
  TkUsed           : Array[0..MaxTasks - 1] Of LongInt;   { 0 libre, 1 active, 2 morte }
  TkSkip : Array[0..MaxTasks - 1] Of LongInt;   { tours a laisser passer (classe temps libre) }
  TkLastRun : Array[0..MaxTasks - 1] Of LongInt; { Ticks du dernier passage (MAXWAIT) }
  TkSlice : Array[0..MaxTasks - 1] Of LongInt;   { tranche courante en tops (TIMESLICE) }
  { fil de calcul d'un programme de PM (KrnTaskCtl 37) : preempte comme
    un programme ordinaire, alors que le fil des fenetres ne l'est pas }
  TkPreOk : Array[0..MaxTasks - 1] Of Boolean;
  TkProc, TkEsp, TkStack, TkLastErr, TkTid, TkFn, TkArg : Array[0..MaxTasks - 1] Of LongInt;
  CurTask, NTasks, IdleStreak, SliceStart, SwSave, SwNew, SwWin, TmpIntEbp : LongInt;
  SwPde            : LongInt;       { entree 0 du repertoire de la tache reprise }
  FpuInit          : Array[0..27] Of LongInt;  { etat x87 initial (FNSAVE, 108 octets) }
  SessNoPde        : Boolean;       { SessSwap sans changer l'entree 0 }
  TkEsp0           : Array[0..MaxTasks - 1] Of LongInt;  { pile de l'anneau 0 (TSS) }
  W16Tk            : Array[0..MaxTasks - 1] Of Byte;     { fil de code 16 bits d'un hote WIN-OS/2 (partie 13g) }
  TkFs             : Array[0..MaxTasks - 1] Of LongInt;  { selecteur FS (TIB des programmes LX) }
  { temps du processeur (Gestionnaire des taches, KrnTaskCtl 34 et 35) :
    tops de la minuterie passes processeur arrete (hlt), dans le noyau,
    et par processus (PrCpuSer : PID auquel le compte appartient) }
  InHlt            : Boolean;
  IdleTicks, KrnTicks, SysTicks, TmpEip : LongInt;
  PrCpu, PrCpuSer  : Array[0..MaxProcs - 1] Of LongInt;
  FsTmp            : LongInt;
  Tss              : Array[0..31] Of LongInt;            { TSS du processeur (InitTss) }
  TssBase          : LongInt;
  { machine virtuelle DOS (partie 13b) : en cours, sa tache, sa session,
    son processus, son premier Mo (memoire physique) }
  VmOn             : Boolean;
  VmTask, VmSess, VmPid, VmRamPhys : LongInt;
  { session montree dans une fenetre de PM (PMVIOP lit son ecran) ; plein
    ecran automatique d'un mode graphique }
  VmWinSeen, VmAutoFs : Boolean;
  { parametres DOS de la machine (DOS_RMSIZE, EMS_MEMORY_LIMIT... comme
    les "Parametres DOS" d'OS/2 Warp ; VsLoad, partie 13b) et ceux que
    CreateProcessA a recus pour la session suivante (VsPend : entrees
    NOM=VALEUR du bloc d'environnement de DosExecPgm) }
  VsPend           : Array[0..2047] Of Byte;
  VsPendN          : LongInt;
  VsRmKB, VsFiles, VsLastDrv, VsEmsKB, VsEmsSeg, VsXmsKB, VsXmsH, VsXmsHma : LongInt;
  VsDpmiMB, VsIdleSec, VsIdleSens, VsKbdByp, VsVidRestr, VsIdleT : LongInt;
  VsHigh, VsUmb, VsBreak, VsNoSound, VsBgExec : Boolean;
  VsAutoexec, VsShell : String;
  VsStartup : String;              { DOS_STARTUP_DRIVE : A: ou fichier image }
  VsVerN           : LongInt;
  VsVerName        : Array[0..31] Of String[12];
  VsVerVal, VsVerCnt : Array[0..31] Of LongInt;
  { machine de VIRTUAL.EXE en mode V86 (partie 13e) : en cours, sa tache,
    retour force a l'application par la minuterie (CS:IP sauves) }
  VxV86On, VxTramp : Boolean;
  VxTask, VxSavIp, VxSavCs : LongInt;
  { memoire physique des processus : blocs tries par adresse }
  PBase, PSize     : Array[0..MaxPBlk - 1] Of LongInt;
  PCount           : LongInt;

  { Sessions : chaque session a son ecran (tampon video logique de 32 Ko,
    projete en 000B8000h quand elle n'est pas au premier plan), sa
    console et sa file du clavier }
  SUsed, SNew, SPause, SPrompt : Array[0..MaxSess - 1] Of Boolean;
  SPT, SLvb, SMode, SRet : Array[0..MaxSess - 1] Of LongInt;
  { historique des lignes sorties en haut de l'ecran (fenetres OS/2) :
    tampon circulaire, capacite (lignes), prochaine ligne, lignes gardees,
    lignes poussees depuis le debut }
  SHist, SHistCap, SHistHead, SHistCnt, SHistTot : Array[0..MaxSess - 1] Of LongInt;
  SCurRow, SCurCol, SAttr, SConRows, SConOwn, SKbdMode, SKbdHead, SKbdTail, SLinePos : Array[0..MaxSess - 1] Of LongInt;
  SLineReady       : Array[0..MaxSess - 1] Of Boolean;
  SLineBuf         : Array[0..MaxSess - 1] Of String;
  STitle           : Array[0..MaxSess - 1] Of String[47];
  SKbdBuf, SKbdXt, SKbdTm : Array[0..MaxSess * 64 - 1] Of LongInt;
  SesFlags         : Array[0..7] Of LongInt;   { lus par les DLL (KrnSesCtl 15) }
  FgSess, CurSess, Epoch, Switching, PmSess, PendSwitch, NextSess, SwHook : LongInt;
  { Ctrl+Alt+Suppr (KrnSesCtl 24) : processus du bureau qui le recoit
    (boite Securite d'OS/2, PMSHELL.EXE), appui en attente, ecran verrouille }
  SasProc, SasSer, SasT : LongInt;
  SasPend, SasLock : Boolean;
  KernPT, GfxScratch : LongInt;
  PauseMsg         : String;

{ ==================================================================== }
{ Partie 2 - Utilitaires                                               }
{ ==================================================================== }

{ Copier N octets de Src a Dst (adresses lineaires) }
Procedure MoveMem(Src, Dst, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    cmp esi,edi
    jae @fwd
    add esi,ecx
    add edi,ecx
    dec esi
    dec edi
    std
    rep movsb
    cld
    jmp @done
  @fwd:
    rep movsb
  @done:
    pop edi
    pop esi
  end;
End;

{ Remplir N octets a partir de Dst avec la valeur B }
Procedure FillMem(Dst, N, B : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,Dst
    mov ecx,N
    mov eax,B
    cld
    rep stosb
    pop edi
  end;
End;

{ Chaine ASCIIZ (adresse lineaire) -> chaine Pascal }
Function PStr(A : LongInt) : String;
Var S : String; N : LongInt; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    N := 0;
    C := Mem[0:A];
    While (C <> 0) And (N < 255) Do
    Begin
      S := S + Chr(C);
      Inc(N);
      C := Mem[0:A + N];
    End;
  End;
  PStr := S;
End;

{ Chaine Pascal -> ASCIIZ a l'adresse A (au plus Max octets, zero compris) }
Procedure PutPStr(A : LongInt; S : String; Max : LongInt);
Var I, L : LongInt;
Begin
  L := Length(S);
  If L > Max - 1 Then L := Max - 1;
  For I := 1 To L Do Mem[0:A + I - 1] := Ord(S[I]);
  Mem[0:A + L] := 0;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
  UpStr := S;
End;

Function IntStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IntStr := S;
End;

Function HexStr(V : LongInt; Digits : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 1 To Digits Do
  Begin
    S := Hx[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ ecran de demarrage graphique (partie 25) : actif, console de la
  session 0 redirigee dans son tampon, Echap demande la console }
Var
  SplOn, SplRedir, SplWantText : Boolean;
  SplSnap : LongInt;          { etat du VGA en mode texte avant l'ecran }

Procedure SplToText; Forward;
Procedure SplPmEnd; Forward;
Procedure SplTick; Forward;

{ ==================================================================== }
{ Partie 3 - Console VGA texte et port serie COM1                      }
{ ==================================================================== }

{ Port serie COM1 (3F8h, IRQ 4) : journal du noyau et console serie
  (console serie d'AWS EC2, terminal sur COM1, 115200 bauds 8N1).

  Emission : les caracteres vont dans un tampon circulaire de 16 Ko que
  l'interruption "registre d'emission vide" vide par paquets de 16 (FIFO du
  16550) : le noyau n'attend plus le port a chaque caractere (a 115200
  bauds, 87 us par caractere : un DIR de 2000 caracteres figeait le
  systeme 0,17 s). Le tampon plein, ou les interruptions pas encore en
  place (demarrage, ecran TRAP), on ecrit directement en attendant le
  port, comme avant.

  Reception : l'interruption range les octets recus dans un tampon de
  1 Ko et ne fait rien d'autre. Rien ne tourne tant que personne n'ecrit
  sur le port : la console serie (une session CMD.EXE) ne demarre qu'a la
  premiere touche recue (SerPoll, tache du noyau) ; ensuite, la sortie de
  cette session (et les messages du noyau) va au terminal, en UTF-8, et
  ses touches (fleches, Suppr, Debut, Fin : sequences VT100/xterm ;
  caracteres accentues en UTF-8) arrivent dans sa file du clavier.
  SET SERIALCONSOLE=NON dans CONFIG.SYS : journal seulement. }

Const
  SerTxSize = 16384;
  SerRxSize = 1024;
  { CP850 (80h a FFh) -> Unicode : texte de la console vers un terminal UTF-8 }
  Cp850Uni : Array[0..127] Of Word = (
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
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0
  );

Var
  SerTx : Array[0..SerTxSize - 1] Of Byte;
  SerRx : Array[0..SerRxSize - 1] Of Byte;
  SerTxHead, SerTxTail, SerRxHead, SerRxTail : LongInt;
  SerTxBusy, SerIrqOn, SerConAllowed, SerHintDone : Boolean;
  SerIer : LongInt;               { IER sans l'emission : 1 reception, 0 rien }
  SerStuck : Boolean;             { port bloque (terminal qui ne lit pas) }
  { console serie : session, messages du noyau en cours }
  SerConOn, SerKLog : Boolean;
  SerSess : LongInt;
  SerRxTotal, SerTxTotal, SerRxLost : LongInt;
  { decodage des touches recues : sequence d'echappement, UTF-8 }
  SerEsc, SerEscNum, SerEscT, SerUtfNeed, SerUtfCp : LongInt;
  SerLastCr : Boolean;
  SerKeySess : LongInt;           { session qui recoit les touches decodees (-1 : la console serie) }

{ --- pseudo-terminaux (SSHSRV.EXE, KrnSesCtl 25 a 29) : une session
  CMD.EXE dont l'ecran est traduit comme pour la console serie (sequences
  ANSI, UTF-8) dans un tampon, et dont le clavier recoit les octets d'un
  terminal distant (meme decodeur que la console serie) --- }
Const
  MaxPty = 4; PtySize = 16384;
Var
  PtyUsed : Array[0..MaxPty - 1] Of Boolean;
  PtySess, PtyPid, PtyPidSer, PtyBuf, PtyHead, PtyTail, PtyOwner : Array[0..MaxPty - 1] Of LongInt;
  PtyEsc, PtyEscNum, PtyEscT, PtyUtfNeed, PtyUtfCp : Array[0..MaxPty - 1] Of LongInt;
  PtyLastCr : Array[0..MaxPty - 1] Of Boolean;

Procedure Yield; Forward;

{ pseudo-terminal de la session qui s'execute (-1 : aucun) }
Function PtyCur : LongInt;
Var K : LongInt;
Begin
  PtyCur := -1;
  For K := 0 To MaxPty - 1 Do
    If PtyUsed[K] And (PtySess[K] = CurSess) Then PtyCur := K;
End;

{ un octet pour le terminal distant ; tampon plein : le programme attend
  que SSHSRV le vide (au plus environ 2 s, puis l'octet est perdu) }
Procedure PtyByte(K, B : LongInt);
Var N, T : LongInt;
Begin
  T := 0;
  N := (PtyTail[K] + 1) And (PtySize - 1);
  While (N = PtyHead[K]) And (T < 200) And PtyUsed[K] Do
  Begin
    Yield;
    Inc(T);
  End;
  If (N = PtyHead[K]) Or Not PtyUsed[K] Then Exit;
  Mem[0:PtyBuf[K] + PtyTail[K]] := B;
  PtyTail[K] := N;
End;

{ caractere CP850 -> UTF-8 }
Procedure PtyChar(K : LongInt; C : Char);
Var U : LongInt;
Begin
  If Ord(C) >= 128 Then
  Begin
    U := Cp850Uni[Ord(C) - 128];
    If U < $800 Then
    Begin
      PtyByte(K, $C0 Or (U Shr 6)); PtyByte(K, $80 Or (U And 63));
    End
    Else
    Begin
      PtyByte(K, $E0 Or (U Shr 12)); PtyByte(K, $80 Or ((U Shr 6) And 63)); PtyByte(K, $80 Or (U And 63));
    End;
  End
  Else PtyByte(K, Ord(C));
End;

Procedure SerialInit;
Begin
  Port[Com1 + 1] := $00;          { pas d'interruption }
  Port[Com1 + 3] := $80;          { DLAB }
  Port[Com1 + 0] := $01;          { 115200 bauds }
  Port[Com1 + 1] := $00;
  Port[Com1 + 3] := $03;          { 8N1 }
  Port[Com1 + 2] := $C7;          { FIFO }
  Port[Com1 + 4] := $03;
  SerialOk := Port[Com1 + 5] <> $FF;
  SerTxHead := 0; SerTxTail := 0; SerRxHead := 0; SerRxTail := 0;
  SerTxBusy := False; SerIrqOn := False; SerConAllowed := True; SerIer := 0; SerStuck := False;
  SerConOn := False; SerKLog := False; SerSess := -1; SerKeySess := -1;
  SerRxTotal := 0; SerTxTotal := 0; SerRxLost := 0;
  SerEsc := 0; SerEscNum := 0; SerEscT := 0; SerUtfNeed := 0; SerUtfCp := 0; SerLastCr := False;
End;

{ ecriture directe (attente du registre d'emission) ; False : le port
  n'a pas repris (l'octet est perdu) }
Function SerPollPut(B : LongInt) : Boolean;
Var N : LongInt;
Begin
  N := 0;
  While ((Port[Com1 + 5] And $20) = 0) And (N < 100000) Do Inc(N);
  SerPollPut := N < 100000;
  Port[Com1] := B;
End;

{ vider le tampon d'emission en attendant le port (ecran TRAP, arret) }
Procedure SerialFlushSync;
Begin
  If Not SerialOk Then Exit;
  asm
    pushfd
    cli
  end;
  While SerTxHead <> SerTxTail Do
  Begin
    If Not SerPollPut(SerTx[SerTxHead]) Then SerTxTail := SerTxHead
    Else SerTxHead := (SerTxHead + 1) And (SerTxSize - 1);
  End;
  asm
    popfd
  end;
End;

Procedure SerByte(B : LongInt);
Var N : LongInt;
Begin
  Inc(SerTxTotal);
  If Not SerIrqOn Then
  Begin
    If SerStuck And ((Port[Com1 + 5] And $20) <> 0) Then SerStuck := False;
    If Not SerStuck Then SerStuck := Not SerPollPut(B);
    Exit;
  End;
  N := (SerTxTail + 1) And (SerTxSize - 1);
  If N = SerTxHead Then
  Begin
    { tampon plein : les interruptions masquees depuis longtemps, on vide
      en attendant le port (rapide : aucune donnee du journal perdue) ;
      un port bloque (terminal qui ne lit plus) n'arrete pas le systeme :
      l'octet est perdu, sans attente, jusqu'a ce que le port reprenne }
    If SerStuck And ((Port[Com1 + 5] And $20) <> 0) Then SerStuck := False;
    If SerStuck Then Exit;
    asm
      pushfd
      cli
    end;
    If ((SerTxTail + 1) And (SerTxSize - 1)) = SerTxHead Then
    Begin
      If Not SerPollPut(SerTx[SerTxHead]) Then SerStuck := True;
      SerTxHead := (SerTxHead + 1) And (SerTxSize - 1);
    End;
    asm
      popfd
    end;
    If SerStuck Then Exit;
  End;
  asm
    pushfd
    cli
  end;
  SerTx[SerTxTail] := B;
  SerTxTail := (SerTxTail + 1) And (SerTxSize - 1);
  { l'interruption "emission vide" prend le relais (elle se declenche tout
    de suite si le registre est vide) }
  If Not SerTxBusy Then
  Begin
    SerTxBusy := True;
    Port[Com1 + 1] := SerIer Or $02;
  End;
  asm
    popfd
  end;
End;

{ caractere de la console (CP850) : UTF-8 vers le terminal de la console serie }
Procedure SerChar(C : Char);
Var U : LongInt;
Begin
  If SerConOn And (Ord(C) >= 128) Then
  Begin
    U := Cp850Uni[Ord(C) - 128];
    If U < $800 Then
    Begin
      SerByte($C0 Or (U Shr 6)); SerByte($80 Or (U And 63));
    End
    Else
    Begin
      SerByte($E0 Or (U Shr 12)); SerByte($80 Or ((U Shr 6) And 63)); SerByte($80 Or (U And 63));
    End;
  End
  Else SerByte(Ord(C));
End;

Procedure SerialPut(C : Char);
Var K : LongInt;
Begin
  If SerialMute Then Exit;
  { session d'un pseudo-terminal : son terminal distant (pas le port) }
  K := PtyCur;
  If (K >= 0) And Not SerKLog Then
  Begin
    PtyChar(K, C);
    Exit;
  End;
  If Not SerialOk Then Exit;
  { console serie ouverte : seulement sa session et les messages du noyau }
  If SerConOn And Not SerKLog And (CurSess <> SerSess) Then Exit;
  SerChar(C);
End;

{ texte pour le terminal de la console serie (echo de ReadLine, messages) }
Procedure SerOut(S : String);
Var I, K : LongInt;
Begin
  K := PtyCur;
  If (K >= 0) And Not SerKLog Then
  Begin
    For I := 1 To Length(S) Do PtyChar(K, S[I]);
    Exit;
  End;
  If Not SerialOk Then Exit;
  For I := 1 To Length(S) Do SerChar(S[I]);
End;

Procedure IrqSerial; Interrupt;
Var Iir, N, B : LongInt;
Begin
  N := 0;
  Repeat
    Iir := Port[Com1 + 2];
    If (Iir And 1) <> 0 Then Break;
    Case (Iir Shr 1) And 3 Of
      2 :
        { donnees recues (ou delai de la FIFO) }
        While (Port[Com1 + 5] And 1) <> 0 Do
        Begin
          B := Port[Com1];
          Inc(SerRxTotal);
          If ((SerRxTail + 1) And (SerRxSize - 1)) <> SerRxHead Then
          Begin
            SerRx[SerRxTail] := B;
            SerRxTail := (SerRxTail + 1) And (SerRxSize - 1);
          End
          Else Inc(SerRxLost);
        End;
      1 :
        Begin
          { emission vide : 16 octets dans la FIFO }
          SerStuck := False;
          B := 16;
          While (B > 0) And (SerTxHead <> SerTxTail) Do
          Begin
            Port[Com1] := SerTx[SerTxHead];
            SerTxHead := (SerTxHead + 1) And (SerTxSize - 1);
            Dec(B);
          End;
          If SerTxHead = SerTxTail Then
          Begin
            SerTxBusy := False;
            Port[Com1 + 1] := SerIer;
          End;
        End;
      3 : B := Port[Com1 + 5];
    Else
      B := Port[Com1 + 6];
    End;
    Inc(N);
  Until N >= 16;
  Port[$20] := $20;
End;

{ la session qui s'execute a-t-elle un terminal (console serie ou
  pseudo-terminal) ? }
Function TermOn : Boolean;
Begin
  TermOn := (SerConOn And (CurSess = SerSess)) Or (PtyCur >= 0);
End;

{ etat des sessions publie pour les DLL : 0 premier plan, 1 session
  courante, 2 compteur des bascules, 3 bascule en cours, 4 session PM }
Procedure SyncFlags;
Begin
  SesFlags[0] := FgSess; SesFlags[1] := CurSess; SesFlags[2] := Epoch;
  SesFlags[3] := Switching; SesFlags[4] := PmSess;
End;

Procedure UpdateCursor;
Var P : LongInt;
Begin
  If (CurSess <> FgSess) And (Switching = 0) Then Exit;
  P := CurRow * ScrCols + CurCol;
  Port[$3D4] := $0F; Port[$3D5] := P And $FF;
  Port[$3D4] := $0E; Port[$3D5] := (P Shr 8) And $FF;
End;

Procedure ScrollUp;
Var I : LongInt;
Begin
  { la ligne qui sort de l'ecran va dans l'historique de la session }
  If (CurSess >= 0) And (CurSess < MaxSess) And (SHist[CurSess] <> 0) And (SHistCap[CurSess] > 0) Then
  Begin
    MoveMem(VideoBase, SHist[CurSess] + SHistHead[CurSess] * ScrCols * 2, ScrCols * 2);
    SHistHead[CurSess] := (SHistHead[CurSess] + 1) Mod SHistCap[CurSess];
    If SHistCnt[CurSess] < SHistCap[CurSess] Then Inc(SHistCnt[CurSess]);
    Inc(SHistTot[CurSess]);
  End;
  MoveMem(VideoBase + ScrCols * 2, VideoBase, ScrCols * (ConRows - 1) * 2);
  For I := 0 To ScrCols - 1 Do
    MemW[0:VideoBase + ((ConRows - 1) * ScrCols + I) * 2] := (TextAttr Shl 8) Or $20;
End;

Procedure ClearScreen;
Var I : LongInt;
Begin
  For I := 0 To ScrCols * ConRows - 1 Do
    MemW[0:VideoBase + I * 2] := (TextAttr Shl 8) Or $20;
  CurRow := 0; CurCol := 0;
  UpdateCursor;
  { terminal de la console serie : effacer aussi }
  If TermOn Then SerOut(#27'[H'#27'[2J');
End;

Procedure Beep(Freq, Dur : LongInt); Forward;

{ Afficher un caractere (sans mise a jour du curseur materiel) }
Procedure ConPutRaw(C : Char);
Begin
  SerialPut(C);
  Case C Of
    #13 : CurCol := 0;
    #10 : Inc(CurRow);
    #8  : If CurCol > 0 Then Dec(CurCol);
    #9  : CurCol := (CurCol + 8) And Not 7;
    #7  : Beep(800, 100);
  Else
    Begin
      MemW[0:VideoBase + (CurRow * ScrCols + CurCol) * 2] := (TextAttr Shl 8) Or Ord(C);
      Inc(CurCol);
    End;
  End;
  If CurCol >= ScrCols Then
  Begin
    CurCol := 0;
    Inc(CurRow);
  End;
  If CurRow >= ConRows Then
  Begin
    ScrollUp;
    CurRow := ConRows - 1;
  End;
End;

Procedure ConPutC(C : Char);
Begin
  ConPutRaw(C);
  UpdateCursor;
End;

Procedure ConPutS(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ConPutRaw(S[I]);
  UpdateCursor;
End;

Procedure ConPutLn(S : String);
Begin
  ConPutS(S + #13#10);
End;

{ ==================================================================== }
{ TRACE : tampon circulaire des evenements du systeme                  }
{ ==================================================================== }
{ Comme TRACE= / TRACEBUF= de CONFIG.SYS et la commande TRACE d'OS/2 :
  quand le tracage est actif (TRACE ON), les points de tracage du noyau
  ecrivent un enregistrement de 64 octets dans un tampon circulaire de
  TRACEBUF=x tranches de 4 Ko (4 par defaut : 256 evenements) ; le plus
  ancien est remplace quand le tampon est plein. TRACEFMT les montre du
  plus recent au plus ancien.
    +0 top (10 ms)  +4 numero  +8 code majeur  +9 code mineur
    +10 longueur du texte  +12 PID  +16 TID  +20 texte (44 octets)
  Codes majeurs (TrcNames) : 1 PROC (debut/fin des processus), 2 THREAD
  (fils), 3 MODULE (DLL chargees/liberees), 4 FILE (ouverture, creation,
  suppression), 5 SESSION (bascules), 6 EXCEPT (trappes), 7 VDM (sessions
  DOS et programmes qu'elles lancent), 8 MEM (allocations de memoire),
  9 LOG (messages du journal du noyau). }
Const
  TrcMaxMaj = 9;
  TrcNames : Array[1..TrcMaxMaj] Of String[7] = (
    'PROC', 'THREAD', 'MODULE', 'FILE', 'SESSION', 'EXCEPT', 'VDM', 'MEM', 'LOG');

Var
  TrcTmp : String;
  { TRAPDUMP=LS : alertes en attente d'ecriture dans TRAPLOG.TXT }
  TrapLogQ : Array[0..15] Of String[120];
  TrapLogN : LongInt;

Procedure TraceEv(Maj, Min : LongInt; S : String);
Var A, Pid, Tid, K : LongInt;
Begin
  If (Not TrcOn) Or TrcSusp Or (TrcBuf = 0) Or (Maj < 1) Or (Maj > 255) Then Exit;
  If (TrcMask[Maj Shr 5] And (1 Shl (Maj And 31))) = 0 Then Exit;
  Pid := 0; Tid := 0;
  If (CurProc >= 0) And (CurProc < MaxProcs) Then
  Begin
    Pid := Procs[CurProc].Serial;
    Tid := TkTid[CurTask];
  End;
  If (TrcPid <> 0) And (Pid <> TrcPid) Then Exit;
  If Length(S) > 44 Then S := Copy(S, 1, 44);
  asm
    pushfd
    cli
  end;
  A := TrcBuf + TrcHead * 64;
  TrcHead := (TrcHead + 1) Mod TrcCap;
  If TrcCount < TrcCap Then Inc(TrcCount);
  Inc(TrcTotal);
  MemL[0:A] := Ticks; MemL[0:A + 4] := TrcTotal;
  Mem[0:A + 8] := Maj; Mem[0:A + 9] := Min And 255;
  Mem[0:A + 10] := Length(S); Mem[0:A + 11] := 0;
  MemL[0:A + 12] := Pid; MemL[0:A + 16] := Tid;
  For K := 1 To Length(S) Do Mem[0:A + 19 + K] := Ord(S[K]);
  asm
    popfd
  end;
End;

{ Commande TRACE (et ligne TRACE= de CONFIG.SYS) :
    ON | OFF [code|nom,...] [/P:pid] [/S] [/R] [/C]
  code : 1 a 255 (code majeur), nom : PROC, THREAD... (TrcNames) ou ALL ;
  ON sans code : tous ; OFF sans code : arret complet ; /P:pid (ou
  /P:ALL) : un seul processus ; /S suspendre (definitions gardees) ; /R
  reprendre ; /C vider le tampon. Rend 0, ou 87 (parametre non valable). }
Function TraceCmd(Arg : String) : LongInt;
Var I, K, V, Mode, Any, NPid : LongInt; T, W : String; M : Array[0..7] Of LongInt; Bad, PidSet : Boolean;
Begin
  TraceCmd := 87;
  For K := 1 To Length(Arg) Do
  Begin
    Arg[K] := UpCase(Arg[K]);
    If (Arg[K] = ',') Or (Arg[K] = #9) Or (Arg[K] = ';') Then Arg[K] := ' ';
  End;
  Mode := 0; Any := 0; NPid := TrcPid; Bad := False; PidSet := False;
  For K := 0 To 7 Do M[K] := 0;
  W := Arg + ' ';
  { premier passage : verifier tout, sans rien changer }
  While W <> '' Do
  Begin
    I := Pos(' ', W);
    T := Copy(W, 1, I - 1);
    W := Copy(W, I + 1, 255);
    If T = '' Then Continue;
    If T = 'ON' Then Mode := 1
    Else If T = 'OFF' Then Mode := 2
    Else If (T = '/S') Or (T = '/R') Or (T = '/C') Then
    Else If Copy(T, 1, 3) = '/P:' Then
    Begin
      T := Copy(T, 4, 255);
      PidSet := True;
      If T = 'ALL' Then NPid := 0
      Else
      Begin
        V := 0;
        If T = '' Then Bad := True;
        For K := 1 To Length(T) Do
          If T[K] In ['0'..'9'] Then V := V * 10 + Ord(T[K]) - 48 Else Bad := True;
        NPid := V;
      End;
    End
    Else If T = 'ALL' Then
    Begin
      For K := 0 To 7 Do M[K] := -1;
      Any := 1;
    End
    Else
    Begin
      V := 0;
      For K := 1 To TrcMaxMaj Do
        If TrcNames[K] = T Then V := K;
      If (V = 0) And (T[1] In ['0'..'9']) Then
      Begin
        { code majeur, ou majeur.mineur (le mineur n'est pas filtre) }
        If Pos('.', T) > 0 Then T := Copy(T, 1, Pos('.', T) - 1);
        For K := 1 To Length(T) Do
          If T[K] In ['0'..'9'] Then V := V * 10 + Ord(T[K]) - 48 Else Bad := True;
      End;
      If (V < 1) Or (V > 255) Then Bad := True
      Else
      Begin
        M[V Shr 5] := M[V Shr 5] Or (1 Shl (V And 31));
        Any := 1;
      End;
    End;
  End;
  If Bad Then Exit;
  If Mode = 1 Then
  Begin
    If Any = 0 Then
      For K := 0 To 7 Do M[K] := -1;
    For K := 0 To 7 Do TrcMask[K] := TrcMask[K] Or M[K];
    TrcOn := True; TrcSusp := False;
    If PidSet Then TrcPid := NPid;
  End
  Else If Mode = 2 Then
  Begin
    If Any = 0 Then
    Begin
      For K := 0 To 7 Do TrcMask[K] := 0;
      TrcOn := False;
    End
    Else
    Begin
      V := 0;
      For K := 0 To 7 Do
      Begin
        TrcMask[K] := TrcMask[K] And Not M[K];
        V := V Or TrcMask[K];
      End;
      If V = 0 Then TrcOn := False;
    End;
  End
  Else If PidSet Then TrcPid := NPid;
  { options /S, /R, /C }
  W := Arg + ' ';
  While W <> '' Do
  Begin
    I := Pos(' ', W);
    T := Copy(W, 1, I - 1);
    W := Copy(W, I + 1, 255);
    If T = '/S' Then TrcSusp := True
    Else If T = '/R' Then TrcSusp := False
    Else If T = '/C' Then
    Begin
      TrcHead := 0; TrcCount := 0;
    End;
  End;
  TraceCmd := 0;
End;

{ Journal du noyau : console et port serie }
Procedure KLog(S : String);
Begin
  TraceEv(9, 1, S);
  If ((TrapDF And 8) <> 0) And (Copy(S, 1, 3) = 'SYS') And (TrapLogN < 16) Then
  Begin
    TrapLogQ[TrapLogN] := Copy(S, 1, 120);
    Inc(TrapLogN);
  End;
  { une erreur : la console texte revient (ecran de demarrage) }
  If SplOn And ((Copy(S, 1, 3) = 'SYS') Or (Copy(S, 1, 8) = 'OS2KRNL:')) Then SplToText;
  SerKLog := True;
  ConPutLn(S);
  SerKLog := False;
End;

{ message d'information du noyau pour la console serie (COM1) seulement :
  il ne s'affiche pas dans la fenetre ou l'ecran du programme }
Procedure KSerLog(S : String);
Begin
  SerKLog := True;
  SerOut(S + #13#10);
  SerKLog := False;
End;

{ ==================================================================== }
{ Partie 4 - Processeur : GDT, IDT, exceptions, PIC                    }
{ ==================================================================== }

Procedure SetGate(N, Addr : LongInt);
Begin
  Idt[N].OfsLo := Addr And $FFFF;
  Idt[N].Sel := SelCode;
  Idt[N].Flags := $8E00;          { porte d'interruption 32 bits, DPL 0 }
  Idt[N].OfsHi := (Addr Shr 16) And $FFFF;
End;

Procedure InitGdt;
Begin
  Gdt[0] := 0;          Gdt[1] := 0;
  Gdt[2] := $0000FFFF;  Gdt[3] := $00CF9A00;    { 08h code 32 bits }
  Gdt[4] := $0000FFFF;  Gdt[5] := $00CF9200;    { 10h donnees 32 bits }
  Gdt[6] := $0000FFFF;  Gdt[7] := $00CF9200;    { 18h donnees 32 bits }
  Gdt[8] := 0;          Gdt[9] := 0;
  Gdt[10] := 0;         Gdt[11] := 0;           { 28h TSS (InitTss) }
  Gdt[12] := 0;         Gdt[13] := 0;           { 30h LDT (InitTss) }
  Gdt[14] := 0;         Gdt[15] := 0;
  Gdt[16] := $0400FFFF; Gdt[17] := $0000F200;   { 40h donnees du BIOS, anneau 3 (DPMI) }
  Gdt[18] := 0;         Gdt[19] := 0;
  GdtPtr.Limit := 10 * 8 - 1;
  GdtPtr.Base := LongInt(@Gdt);
  asm
    lgdt GdtPtr
    mov ax,10h
    mov ds,ax
    mov es,ax
    mov fs,ax
    mov gs,ax
    mov ss,ax
  end;
End;

Procedure KillCurrentProcess(Code : LongInt); Forward;

Var
  ExcRec    : Array[0..19] Of LongInt;   { EXCEPTION_RECORD }
  ExcPtrs   : Array[0..1] Of LongInt;    { EXCEPTION_POINTERS }
  FilterAdr : LongInt;
  FilterArg : LongInt;
  { derniere exception d'un processus (KrnTaskCtl 21 : le bureau l'affiche
    dans une boite SYS3175, l'ecran texte du noyau etant cache par PM) }
  TrapSeq   : LongInt;
  TrapMsg   : String;
  TrapProc  : LongInt;    { processus de la derniere exception }
  { APPEND des sessions DOS (partie 13b) : liste des repertoires, /X:ON,
    /PATH:ON ; KrnTaskCtl 90/91 }
  VmAppDirs : String;
  VmAppX    : Boolean;
  VmAppPath : Boolean;
  VmAppBuf  : Array[0..319] Of Byte;
  ShLevel   : LongInt;    { COMMAND imbriques dans l'interpreteur interne }

Const
  ExcNames : Array[0..19] Of String[40] = (
    'Division par zero', 'Debogage', 'NMI', 'Point d''arret',
    'Debordement', 'Hors limites', 'Code operation invalide',
    'Coprocesseur absent', 'Double faute', 'Depassement coprocesseur',
    'TSS invalide', 'Segment absent', 'Faute de pile',
    'Protection generale', 'Faute de page', 'Reserve',
    'Erreur virgule flottante', 'Alignement', 'Verification machine',
    'Exception SIMD');

{ Ecran TRAP (a la maniere d'OS/2) puis fin du processus fautif ou arret.
  Frame : valeur de EBP de la procedure Interrupt (PUSHAD en EBP+4). }
{ debogage : pas a pas (INT 1) et point d'arret (INT 3) d'un programme
  debogue ; exception d'un programme debogue (montree au debogueur) }
Function DbgTrap(Vec : LongInt) : Boolean; Forward;
Procedure DbgHold(F, Vec : LongInt); Forward;

{ DUMPPROCESS=unite : fichier de vidage du processus (partie 13) }
Procedure ProcDump(Vec, Err, Eip, FaultAdr, F, Ebp0, Esp0 : LongInt; Nm : String); Forward;
{ TRAPDUMP= : cliche du systeme lors d'une trappe, alertes (TRAPLOG.TXT) }
Procedure TrapDump(Vec, Err, Eip, FaultAdr, F, Ebp0, Esp0 : LongInt; Nm : String); Forward;
Procedure TrapLogFlush; Forward;
Function TrapDumpCfg(A : String) : Boolean; Forward;
Procedure SvLoad; Forward;

Procedure Trap(Vec : LongInt; HasErr : Boolean);
Var F, Eip, Err, FaultAdr, K, Ebp0, Esp0, Bp, N : LongInt; Nm, Calls : String;
Begin
  asm
    mov eax,[ebp]
    mov F,eax
    mov eax,cr2
    mov FaultAdr,eax
  end;
  { DS et ES sauves apres PUSHAD (procedures Interrupt du noyau) }
  F := F + 8;
  If HasErr Then
  Begin
    Err := MemL[0:F + 36];
    Eip := MemL[0:F + 40];
  End
  Else
  Begin
    Err := 0;
    Eip := MemL[0:F + 36];
  End;
  If Vec <= 19 Then Nm := ExcNames[Vec] Else Nm := 'Exception';
  TraceEv(6, Vec, 'TRAP ' + HexStr(Vec, 4) + ' EIP=' + HexStr(Eip, 8));
  { cadre (depuis F) : DS, puis PUSHAD (EDI ESI EBP ESP EBX EDX ECX EAX),
    puis le code d'erreur eventuel, EIP, CS, EFLAGS ; EBP et ESP du
    programme au moment de la faute (en anneau 0, la pile ne change pas) }
  Ebp0 := MemL[0:F + 12];
  Esp0 := F + 36 + Ord(HasErr) * 4 + 12;
  { adresses de retour par la chaine des EBP (diagnostic), seulement
    dans la memoire des processus ou dans la fenetre de l'image }
  Calls := '';
  Bp := Ebp0; N := 0;
  While (N < 4) And (Bp > Esp0 - 4) And (((Bp >= PhysProcBase) And (Bp < MemUseKb * 1024 - 8)) Or
        ((CurProc >= 0) And (Procs[CurProc].ImgBase = 0) And (Bp >= ProcWinBase) And
         (Bp < ProcWinBase + Procs[CurProc].ImageSize - 8))) Do
  Begin
    Calls := Calls + ' ' + HexStr(MemL[0:Bp + 4], 8);
    If MemL[0:Bp] <= Bp Then Break;
    Bp := MemL[0:Bp];
    Inc(N);
  End;
  { programme debogue : le debogueur voit l'exception avant la fin }
  If (CurProc >= 0) And (Procs[CurProc].DbgOwner <> 0) Then
  Begin
    Procs[CurProc].DbgEOff := Ord(HasErr) * 4;
    DbgHold(F, Vec);
  End;
  If SplOn And (CurProc < 0) Then SplToText;
  If CurProc >= 0 Then
  Begin
    Inc(TrapSeq);
    TrapProc := CurProc;
    TrapMsg := 'SYS3175 : ' + Procs[CurProc].Name + ' a provoque une exception et a ete arrete. TRAP ' +
               HexStr(Vec, 4) + ' (' + Nm + ')  EIP=' + HexStr(Eip, 8) + '  CR2=' + HexStr(FaultAdr, 8) +
               '  EBP=' + HexStr(Ebp0, 8) + '  ESP=' + HexStr(Esp0, 8);
    If Calls <> '' Then TrapMsg := TrapMsg + '  Appels :' + Calls;
  End;
  { DUMPPROCESS=unite (CONFIG.SYS ou commande DUMPPROCESS) : vidage du
    processus dans unite:\PDUMP.nnn avant sa fin }
  If CurProc >= 0 Then
    ProcDump(Vec, Err, Eip, FaultAdr, F, Ebp0, Esp0, Nm);
  { TRAPDUMP=ON|R0|HF|EF|LS : cliche du systeme, alertes }
  TrapDump(Vec, Err, Eip, FaultAdr, F, Ebp0, Esp0, Nm);
  { un programme OS2PC installe un filtre (SetUnhandledExceptionFilter) qui
    affiche "Runtime error N at ..." et termine le processus }
  If (CurProc >= 0) And (Procs[CurProc].Filter <> 0) Then
  Begin
    { journal (port serie seulement) : le programme n'affichera que
      "Runtime error N at ..." ; ici le detail, pour le diagnostic }
    Nm := 'EXCEPTION ' + HexStr(Vec, 2) + ' ' + Procs[CurProc].Name + ' EIP=' + HexStr(Eip, 8) +
          ' CR2=' + HexStr(FaultAdr, 8) + ' EBP=' + HexStr(Ebp0, 8) + ' ESP=' + HexStr(Esp0, 8) +
          ' EAX=' + HexStr(MemL[0:F + 32], 8) + ' ESI=' + HexStr(MemL[0:F + 8], 8) + #13#10;
    For K := 1 To Length(Nm) Do SerialPut(Nm[K]);
    { pile au moment de la faute (adresses de retour : diagnostic) }
    Nm := 'PILE';
    For K := 0 To 23 Do Nm := Nm + ' ' + HexStr(MemL[0:F + 36 + Ord(HasErr) * 4 + 12 + K * 4], 8);
    Nm := Nm + #13#10;
    For K := 1 To Length(Nm) Do SerialPut(Nm[K]);
    If Vec <= 19 Then Nm := ExcNames[Vec] Else Nm := 'Exception';
    Case Vec Of
      0  : ExcRec[0] := LongInt($C0000094);
      4  : ExcRec[0] := LongInt($C0000095);
      6  : ExcRec[0] := LongInt($C000001D);
      16 : ExcRec[0] := LongInt($C0000090);
    Else
      ExcRec[0] := LongInt($C0000005);
    End;
    ExcRec[1] := 0; ExcRec[2] := 0; ExcRec[3] := Eip;
    ExcPtrs[0] := LongInt(@ExcRec); ExcPtrs[1] := 0;
    FilterAdr := Procs[CurProc].Filter;
    Procs[CurProc].Filter := 0;
    FilterArg := LongInt(@ExcPtrs);
    asm
      mov eax,FilterArg
      push eax
      mov eax,FilterAdr
      call eax
    end;
  End;
  TextAttr := $1F;
  ConPutLn('');
  If CurProc >= 0 Then
  Begin
    ConPutLn('SYS3175: Le processus ' + Procs[CurProc].Name +
             ' a provoque une exception et a ete arrete.');
  End
  Else
    ConPutLn('Le systeme a detecte une erreur interne et a ete arrete.');
  ConPutLn('TRAP ' + HexStr(Vec, 4) + ' (' + Nm + ')  ERRCD=' + HexStr(Err, 4) +
           '  EIP=' + HexStr(Eip, 8) + '  CR2=' + HexStr(FaultAdr, 8));
  ConPutLn('EAX=' + HexStr(MemL[0:F + 32], 8) + ' EBX=' + HexStr(MemL[0:F + 20], 8) +
           ' ECX=' + HexStr(MemL[0:F + 28], 8) + ' EDX=' + HexStr(MemL[0:F + 24], 8));
  ConPutLn('ESI=' + HexStr(MemL[0:F + 8], 8) + ' EDI=' + HexStr(MemL[0:F + 4], 8) +
           ' EBP=' + HexStr(Ebp0, 8) + ' ESP=' + HexStr(Esp0, 8));
  TextAttr := $07;
  If CurProc >= 0 Then
    KillCurrentProcess(-1);
  ConPutLn('Redemarrez l''ordinateur.');
  SerialFlushSync;
  asm
    cli
  @h:
    hlt
    jmp @h
  end;
End;

Procedure Exc00; Interrupt; Begin Trap(0, False) End;
Procedure Exc01; Interrupt; Begin If Not DbgTrap(1) Then Trap(1, False) End;
Procedure Exc02; Interrupt; Begin Trap(2, False) End;
Procedure Exc03; Interrupt; Begin If Not DbgTrap(3) Then Trap(3, False) End;
Procedure Exc04; Interrupt; Begin Trap(4, False) End;
Procedure Exc05; Interrupt; Begin Trap(5, False) End;
Procedure Exc06; Interrupt; Begin Trap(6, False) End;
Procedure Exc07; Interrupt; Begin Trap(7, False) End;
Procedure Exc08; Interrupt; Begin Trap(8, True) End;
Procedure Exc09; Interrupt; Begin Trap(9, False) End;
Procedure Exc0A; Interrupt; Begin Trap(10, True) End;
Procedure Exc0B; Interrupt; Begin Trap(11, True) End;
Procedure Exc0C; Interrupt; Begin Trap(12, True) End;
Procedure Exc0D; Interrupt; Begin Trap(13, True) End;
Procedure Exc0E; Interrupt; Begin Trap(14, True) End;
Procedure Exc10; Interrupt; Begin Trap(16, False) End;
Procedure Exc11; Interrupt; Begin Trap(17, True) End;
Procedure Exc12; Interrupt; Begin Trap(18, False) End;
Procedure Exc13; Interrupt; Begin Trap(19, False) End;
Procedure ExcOther; Interrupt; Begin Trap(255, False) End;

{ Programmer les deux 8259A : IRQ 0-7 -> 20h-27h, IRQ 8-15 -> 28h-2Fh }
Procedure InitPic;
Begin
  Port[$20] := $11; Port[$A0] := $11;
  Port[$21] := $20; Port[$A1] := $28;
  Port[$21] := $04; Port[$A1] := $02;
  Port[$21] := $01; Port[$A1] := $01;
  { IRQ 0 (minuterie), 1 (clavier) et 2 (cascade) seulement }
  Port[$21] := $F8; Port[$A1] := $FF;
End;

Procedure IrqMaster; Interrupt;
Begin
  Port[$20] := $20;
End;

Procedure IrqSlave; Interrupt;
Begin
  Port[$A0] := $20;
  Port[$20] := $20;
End;

Procedure IrqTimer; Interrupt; Forward;
Procedure IrqKeyboard; Interrupt; Forward;
{ machine virtuelle DOS (partie 13b) }
Procedure DosKeyIn(Up : Boolean; Sc : LongInt; Ext : Boolean; Ch : LongInt); Forward;
Function VmRawScan(Sc : LongInt) : LongInt; Forward;
Procedure DosMouAbs(R, C, Btn : LongInt); Forward;
Procedure DosMouIn(Dx, Dy, Btn : LongInt); Forward;
Procedure VmTick(B : LongInt); Forward;
Procedure VmSwitchOut; Forward;
Procedure VmSwitchIn; Forward;
Procedure DosStop; Forward;
Function IsDosFile(Path : String) : Boolean; Forward;
Function LoadDosProgram(Path, CmdLine : String) : LongInt; Forward;
{ chargeur LX (partie 13c) }
Function LxHeader(Buf, Size : LongInt) : LongInt; Forward;
Function LxLoadDll(Path : String; Buf, Size, M : LongInt) : Boolean; Forward;
Function LxLoadExe(Path, CmdLine : String; Buf, Size : LongInt) : LongInt; Forward;
Function LxLastErr : String; Forward;
Procedure SelFree(Sel, N : LongInt); Forward;
{ programmes 16 bits (partie 13d) }
Function NeIsOs2(Buf, Size : LongInt) : LongInt; Forward;
Function NeLoadExe(Path, CmdLine : String; Buf, Size : LongInt) : LongInt; Forward;
Procedure NeKill(Pid : LongInt); Forward;
Procedure NeBoot; Forward;
{ hotes 16 bits WIN-OS/2 (partie 13g) }
Function W16Ctl(Op, P1, P2, P3 : LongInt) : LongInt; Forward;
Procedure W16Kill(Pid : LongInt); Forward;
Function W16IsWin(Buf, Size : LongInt) : Boolean; Forward;
Function W16Launch(Path, CmdLine : String) : LongInt; Forward;
Function NeFlat(Sel, Ofs : LongInt) : LongInt; Forward;
Function GetLogicalDrives : LongInt; Forward;

Procedure InitIdt;
Var I : LongInt;
Begin
  For I := 0 To 255 Do SetGate(I, LongInt(@ExcOther));
  SetGate(0, LongInt(@Exc00));  SetGate(1, LongInt(@Exc01));
  SetGate(2, LongInt(@Exc02));  SetGate(3, LongInt(@Exc03));
  SetGate(4, LongInt(@Exc04));  SetGate(5, LongInt(@Exc05));
  SetGate(6, LongInt(@Exc06));  SetGate(7, LongInt(@Exc07));
  SetGate(8, LongInt(@Exc08));  SetGate(9, LongInt(@Exc09));
  SetGate(10, LongInt(@Exc0A)); SetGate(11, LongInt(@Exc0B));
  SetGate(12, LongInt(@Exc0C)); SetGate(13, LongInt(@Exc0D));
  SetGate(14, LongInt(@Exc0E)); SetGate(16, LongInt(@Exc10));
  SetGate(17, LongInt(@Exc11)); SetGate(18, LongInt(@Exc12));
  SetGate(19, LongInt(@Exc13));
  For I := $20 To $27 Do SetGate(I, LongInt(@IrqMaster));
  For I := $28 To $2F Do SetGate(I, LongInt(@IrqSlave));
  SetGate($20, LongInt(@IrqTimer));
  SetGate($21, LongInt(@IrqKeyboard));
  IdtPtr.Limit := 256 * 8 - 1;
  IdtPtr.Base := LongInt(@Idt);
  asm
    lidt IdtPtr
  end;
End;

{ ==================================================================== }
{ Partie 5 - Minuterie, horloge temps reel, haut-parleur               }
{ ==================================================================== }

Procedure Preempt; Forward;

{ Minuterie : a la fin de la tranche (30 ms), une tache interrompue dans le
  code de son programme (fenetre 00400000h-007FFFFFh) cede la place ; le
  noyau et les DLL ne sont jamais interrompus (donnees globales). }
Procedure PasteFeed; Forward;
Procedure MarkSync; Forward;

Procedure IrqTimer;
Begin
  Inc(Ticks);
  Port[$20] := $20;
  IdleStreak := 0;
  asm
    mov eax,ebp
    mov TmpIntEbp,eax
  end;
  { collage du presse-papiers en cours (Maj+Inser, partie 6a) }
  If PasteOn Then PasteFeed;
  If MkReq <> 0 Then MarkSync;
  { temps du processeur : inactif (hlt), par processus, et temps du noyau
    (code interrompu hors du programme : noyau et DLL du systeme) }
  If InHlt Then Inc(IdleTicks)
  Else
  Begin
    If (CurProc >= 0) And (CurProc < MaxProcs) Then
    Begin
      If PrCpuSer[CurProc] <> Procs[CurProc].Serial Then
      Begin
        PrCpuSer[CurProc] := Procs[CurProc].Serial;
        PrCpu[CurProc] := 0;
      End;
      Inc(PrCpu[CurProc]);
    End
    Else Inc(SysTicks);
    TmpEip := MemL[0:TmpIntEbp + 44];
    If Not (((TmpEip >= ProcWinBase) And (TmpEip < ProcWinBase + ProcWinSize)) Or
            ((Procs[CurProc].ImgBase <> 0) And (TmpEip >= Procs[CurProc].ImgBase) And
             (TmpEip < Procs[CurProc].ImgBase + Procs[CurProc].ImageSize)) Or
            ((MemL[0:TmpIntEbp + 48] And 3) = 3) Or ((MemL[0:TmpIntEbp + 52] And $20000) <> 0)) Then
      Inc(KrnTicks);
  End;
  { machine de VIRTUAL.EXE en mode V86 : l'invite est detournee vers le
    HLT de F000:FF00 qui rend la main a l'application (partie 13e) }
  If VxV86On And (CurTask = VxTask) And ((MemL[0:TmpIntEbp + 52] And $20000) <> 0) Then
  Begin
    If Not VxTramp Then
    Begin
      VxSavIp := MemL[0:TmpIntEbp + 44] And $FFFF;
      VxSavCs := MemL[0:TmpIntEbp + 48] And $FFFF;
      MemL[0:TmpIntEbp + 44] := $FF00;
      MemL[0:TmpIntEbp + 48] := $F000;
      VxTramp := True;
    End;
    Exit;
  End;
  { code 16 bits de la machine virtuelle DOS (mode V86) ou de son client
    DPMI (anneau 3) : interruptions virtuelles, puis partage du temps }
  If VmOn And (CurTask = VmTask) And (((MemL[0:TmpIntEbp + 52] And $20000) <> 0) Or
     ((MemL[0:TmpIntEbp + 48] And 3) = 3)) Then
  Begin
    VmTick(TmpIntEbp + 12);
    If (NTasks > 1) And (Ticks - SliceStart >= TkSlice[CurTask]) Then Preempt;
    Exit;
  End;
  { tranche de temps : 30 ms (TIMESLICE= : de x a y), 10 ms pour un
    programme de la classe "temps libre" (serveur Web : il ne ralentit pas
    les autres) }
  If (NTasks > 1) And (CurTask > 0) And ((Ticks - SliceStart >= TkSlice[CurTask]) Or
     ((Ticks - SliceStart >= 1) And (CurProc >= 0) And (Procs[CurProc].PrioCls = 1))) Then
  Begin
    If ((MemL[0:TmpIntEbp + 44] >= ProcWinBase) And (MemL[0:TmpIntEbp + 44] < ProcWinBase + ProcWinSize)) Or
       ((CurProc >= 0) And (Procs[CurProc].ImgBase <> 0) And (MemL[0:TmpIntEbp + 44] >= Procs[CurProc].ImgBase) And
        (MemL[0:TmpIntEbp + 44] < Procs[CurProc].ImgBase + Procs[CurProc].ImageSize)) Or
       ((MemL[0:TmpIntEbp + 48] And 3) = 3) Then
      Preempt;
  End;
End;

{ PIT canal 0 a 100 Hz }
Procedure InitTimer;
Begin
  Port[$43] := $36;
  Port[$40] := 11932 And $FF;
  Port[$40] := 11932 Shr 8;
End;

{ Attente : les autres taches s'executent ; quand toutes attendent depuis
  la derniere interruption, le processeur s'arrete jusqu'a la suivante }
Procedure Idle;
Begin
  If NTasks > 1 Then
  Begin
    Inc(IdleStreak);
    If IdleStreak > NTasks * 2 Then
    Begin
      IdleStreak := 0;
      HdFlushIdle;
      InHlt := True;
      asm
        sti
        hlt
      end;
      InHlt := False;
    End
    Else Yield;
  End
  Else
  Begin
    HdFlushIdle;
    InHlt := True;
    asm
      sti
      hlt
    end;
    InHlt := False;
  End;
End;

{ Attendre Ms millisecondes }
Procedure KDelay(Ms : LongInt);
Var Target : LongInt;
Begin
  { Sleep(0), DosSleep(0) : ceder le reste de la tranche de temps aux autres
    taches pretes (un programme de PM n'est pas preempte : ses fils de
    calcul cedent ainsi le processeur au fil des fenetres) }
  If Ms <= 0 Then
  Begin
    If NTasks > 1 Then Yield;
    Exit;
  End;
  Target := Ticks + (Ms + 9) Div 10;
  While Ticks < Target Do Idle;
End;

Procedure Beep(Freq, Dur : LongInt);
Var D, B : LongInt;
Begin
  If Freq < 37 Then Freq := 37;
  D := 1193180 Div Freq;
  Port[$43] := $B6;
  Port[$42] := D And $FF;
  Port[$42] := (D Shr 8) And $FF;
  B := Port[$61];
  Port[$61] := B Or 3;
  KDelay(Dur);
  Port[$61] := B And $FC;
End;

Function CmosRead(R : LongInt) : LongInt;
Begin
  Port[$70] := R;
  CmosRead := Port[$71];
End;

Function Bcd(V : LongInt) : LongInt;
Begin
  If (CmosRead($0B) And 4) <> 0 Then Bcd := V
  Else Bcd := (V Shr 4) * 10 + (V And 15);
End;

Var
  RtcYear, RtcMonth, RtcDay, RtcHour, RtcMin, RtcSec, RtcDow : LongInt;

Procedure ReadRtc;
Var N : LongInt;
Begin
  N := 0;
  While ((CmosRead($0A) And $80) <> 0) And (N < 100000) Do Inc(N);
  RtcSec := Bcd(CmosRead($00));
  RtcMin := Bcd(CmosRead($02));
  RtcHour := Bcd(CmosRead($04) And $7F);
  RtcDay := Bcd(CmosRead($07));
  RtcMonth := Bcd(CmosRead($08));
  RtcYear := Bcd(CmosRead($09)) + 2000;
  RtcDow := Bcd(CmosRead($06)) - 1;
  If (RtcDow < 0) Or (RtcDow > 6) Then RtcDow := 0;
End;

{ Date et heure au format DOS (date shl 16 or heure) }
Function DosNow : LongInt;
Begin
  ReadRtc;
  DosNow := (((RtcYear - 1980) Shl 9) Or (RtcMonth Shl 5) Or RtcDay) Shl 16 Or
            ((RtcHour Shl 11) Or (RtcMin Shl 5) Or (RtcSec Div 2));
End;

{ ==================================================================== }
{ Partie 6 - Clavier et editeur de ligne de commande                   }
{ ==================================================================== }

Const
  { table scancode -> ASCII (jeu 1, clavier americain). Les touches sans
    caractere sont notees X (minuscules) ou x (majuscules) ; Echap, Retour
    arriere, Tab et Entree sont traitees a part. }
  KeyLow  = 'XX1234567890-=XXqwertyuiop[]XXasdfghjkl;''`X\zxcvbnm,./X*X ';
  KeyHigh = 'xx!@#$%^&*()_+xxQWERTYUIOP{}xxASDFGHJKL:"~x|ZXCVBNM<>?x*x ';

Var
  KeyLowV, KeyHighV : String;   { copies des tables (indexation fiable) }

{ Etat des touches au format fsState d'OS/2 (KBDCALLS.DLL) :
  0001h Maj droite, 0002h Maj gauche, 0004h Ctrl, 0008h Alt,
  0010h/0020h/0040h/0080h Arret defil/Verr num/Verr maj/Inser actifs,
  0100h Ctrl gauche, 0200h Alt gauche, 0400h Ctrl droite, 0800h Alt
  droite, 1000h/2000h/4000h Arret defil/Verr num/Verr maj enfoncees,
  8000h Syst. }
Procedure KbdSyncFlags;
Begin
  KbdShift := (KbdState And $0003) <> 0;
  KbdCtrl := (KbdState And $0004) <> 0;
  KbdAlt := (KbdState And $0008) <> 0;
  KbdNum := (KbdState And $0020) <> 0;
  KbdCaps := (KbdState And $0040) <> 0;
End;

{ Ranger une touche ; Xt : etat des touches (bits 0 a 15), 10000h
  prefixe E0h, 20000h touche relachee, 40000h changement d'etat seul }
Function KbdPushRaw(V, Xt, Tm : LongInt) : Boolean;
Var N, B : LongInt;
Begin
  KbdPushRaw := False;
  If FgSess <> CurSess Then
  Begin
    { la session au premier plan n'est pas celle de la tache courante :
      file sauvee de la session }
    B := FgSess * 64;
    N := (SKbdHead[FgSess] + 1) And 63;
    If N = SKbdTail[FgSess] Then Exit;
    SKbdBuf[B + SKbdHead[FgSess]] := V;
    SKbdXt[B + SKbdHead[FgSess]] := Xt;
    SKbdTm[B + SKbdHead[FgSess]] := Tm;
    SKbdHead[FgSess] := N;
    KbdPushRaw := True;
    Exit;
  End;
  N := (KbdHead + 1) And 63;
  If N = KbdTail Then Exit;      { tampon plein }
  KbdBuf[KbdHead] := V;
  KbdXt[KbdHead] := Xt;
  KbdTm[KbdHead] := Tm;
  KbdHead := N;
  KbdPushRaw := True;
End;

{ Avec des moniteurs KBD$ (MONCALLS.DLL), la frappe va d'abord a la
  chaine de moniteurs, qui la rend au tampon (KrnMonIo) ; 80000h :
  touche deja traduite (caractere et code rendus par les moniteurs,
  fbStatus dans les bits 24 a 31) }
Procedure KbdPushX(V, Xt : LongInt);
Var N : LongInt; D : Boolean;
Begin
  If KbdMonOn Then
  Begin
    N := (MonKTail + 1) And 63;
    If N = MonKHead Then Exit;
    MonKV[MonKTail] := V;
    MonKX[MonKTail] := Xt;
    MonKT[MonKTail] := Ticks * 10;
    MonKTail := N;
  End
  Else
    D := KbdPushRaw(V, Xt, Ticks * 10);
End;

Procedure KbdPush(V : LongInt);
Begin
  KbdPushX(V, KbdState);
End;

Procedure KbdSetBit(B : LongInt; On : Boolean);
Begin
  If On Then KbdState := KbdState Or B
  Else KbdState := KbdState And Not B;
End;

{ Voyants du clavier d'apres les verrouillages }
Procedure KbdLeds;
Var N, L : LongInt;
Begin
  { pas de controleur du clavier (machine sans 8042) : rien a attendre }
  If Port[$64] = $FF Then Exit;
  L := 0;
  If (KbdState And $10) <> 0 Then L := L Or 1;
  If (KbdState And $20) <> 0 Then L := L Or 2;
  If (KbdState And $40) <> 0 Then L := L Or 4;
  N := 0;
  While ((Port[$64] And 2) <> 0) And (N < 100000) Do Inc(N);
  Port[$60] := $ED;
  N := 0;
  While ((Port[$64] And 2) <> 0) And (N < 100000) Do Inc(N);
  Port[$60] := L;
End;

{ session suivante pour Alt+Echap : sessions qui ont un processus, et la
  session de Presentation Manager }
Function NextSessOf(S : LongInt) : LongInt;
Var I, T, P : LongInt; Ok : Boolean;
Begin
  NextSessOf := S;
  For I := 1 To MaxSess Do
  Begin
    T := (S + I) Mod MaxSess;
    If SUsed[T] Then
    Begin
      Ok := T = PmSess;
      For P := 0 To MaxProcs - 1 Do
        If Procs[P].Used And Procs[P].Running And (Procs[P].Sess = T) Then Ok := True;
      If Ok Then
      Begin
        NextSessOf := T;
        Exit;
      End;
    End;
  End;
End;

{ Disposition du clavier (KEYB.EXE, KrnKbdCtl 6) : tables de 88 codes de
  balayage (0 a 57 et la touche 56h des claviers a 102 touches, < > en
  Europe) pour les plans normal, Maj et Alt Gr (Alt de droite), drapeaux
  par touche (1/2/4 : touche morte dans le plan normal, Maj, Alt Gr ;
  16 : lettre, Verr maj inverse les plans normal et Maj) et combinaisons
  des touches mortes (morte, base, resultat). Sans disposition chargee :
  KeyLow/KeyHigh (clavier americain). Les caracteres sont dans la page
  de codes choisie par KEYB. }
Var
  KeyAltV    : String;                 { plan Alt Gr }
  KeyFlg     : Array[0..87] Of Byte;
  KbdLayOn   : Boolean;
  KbdLayName : String[15];
  KbdLayCp, KbdLayId, KbdDeadN : LongInt;
  KbdDeadT   : Array[0..767] Of Byte;  { 256 combinaisons au plus }
  KbdDeadCh  : LongInt;                { touche morte en attente }
  KbdDeadOut : LongInt;                { touche morte a rendre avant }
  KbdTypematic : LongInt;              { delai Shl 8 + cadence (MODE CON) }

{ caractere de la touche Sc (< 58, ou 56h avec KEYB ; sans E0h) ; -1 :
  touche morte retenue }
Function KbdLayChar(Sc : LongInt) : LongInt;
Var Ch, F, I : LongInt; Sh, AltGr : Boolean;
Begin
  KbdDeadOut := 0;
  If Not KbdLayOn Then
  Begin
    If KbdShift Then
    Begin
      Ch := Ord(KeyHighV[Sc + 1]);
      If Ch = Ord('x') Then Ch := 0;
    End
    Else
    Begin
      Ch := Ord(KeyLowV[Sc + 1]);
      If Ch = Ord('X') Then Ch := 0;
    End;
    If KbdCaps And (Chr(Ch) In ['a'..'z']) Then Ch := Ch - 32
    Else If KbdCaps And (Chr(Ch) In ['A'..'Z']) Then Ch := Ch + 32;
  End
  Else
  Begin
    F := KeyFlg[Sc];
    AltGr := (KbdState And $0800) <> 0;
    Sh := KbdShift;
    If KbdCaps And ((F And 16) <> 0) Then Sh := Not Sh;
    If AltGr Then
    Begin
      Ch := Ord(KeyAltV[Sc + 1]);
      F := F And 4;
    End
    Else If Sh Then
    Begin
      Ch := Ord(KeyHighV[Sc + 1]);
      F := F And 2;
    End
    Else
    Begin
      Ch := Ord(KeyLowV[Sc + 1]);
      F := F And 1;
    End;
    If (F <> 0) And (Ch <> 0) And Not KbdCtrl Then
    Begin
      { touche morte : retenue jusqu'a la touche suivante (deux de suite :
        la premiere est rendue telle quelle) }
      If KbdDeadCh <> 0 Then KbdDeadOut := KbdDeadCh;
      KbdDeadCh := Ch;
      If KbdDeadOut <> 0 Then
      Begin
        KbdDeadCh := 0;
        KbdLayChar := KbdDeadOut;
        KbdDeadOut := 0;
        Exit;
      End;
      KbdLayChar := -1;
      Exit;
    End;
    If KbdDeadCh <> 0 Then
    Begin
      If Ch = 32 Then Ch := KbdDeadCh
      Else If Ch <> 0 Then
      Begin
        I := 0;
        While (I < KbdDeadN) And Not ((KbdDeadT[I * 3] = KbdDeadCh) And (KbdDeadT[I * 3 + 1] = Ch)) Do Inc(I);
        If I < KbdDeadN Then Ch := KbdDeadT[I * 3 + 2] Else KbdDeadOut := KbdDeadCh;
      End;
      KbdDeadCh := 0;
    End;
    If AltGr Then
    Begin
      KbdLayChar := Ch;
      Exit;
    End;
  End;
  Case Sc Of
    $01 : Ch := 27;
    $0E : Ch := 8;
    $0F : Ch := 9;
    $1C : Ch := 13;
  End;
  If KbdCtrl And (Chr(Ch) In ['a'..'z']) Then Ch := Ch - 96
  Else If KbdCtrl And (Chr(Ch) In ['A'..'Z']) Then Ch := Ch - 64;
  If KbdAlt Then Ch := 0;
  KbdLayChar := Ch;
End;

{ caractere d'une touche enfoncee (comme ci-dessous ; session DOS) ;
  -1 : touche morte retenue }
Function VmKeyChar(Sc : LongInt) : LongInt;
Var Ch : LongInt;
Begin
  Ch := 0;
  If KbdE0 Then
  Begin
    If Sc = $1C Then Ch := 13
    Else If Sc = $35 Then Ch := Ord('/');
  End
  Else If (Sc < 58) Or ((Sc = $56) And KbdLayOn) Then
  Begin
    Ch := KbdLayChar(Sc);
    KbdDeadOut := 0;
  End;
  VmKeyChar := Ch;
End;

{ ==================================================================== }
{ Partie 6a - Presse-papiers texte du systeme, collage et marquage     }
{ ==================================================================== }
{ Un seul texte (32 Ko au plus) partage par tout le systeme :
    - KrnTaskCtl 140 (P1 = texte, P2 = longueur ou -1 pour une chaine
      ASCIIZ) le remplace et rend le nouveau numero de version ;
      141 (P1 = tampon ou 0, P2 = taille du tampon) le recopie (termine
      par 0) et rend sa longueur ; 142 rend le numero de version (il
      change a chaque copie).
    - PMWIN.DLL le tient egal au contenu CF_TEXT du presse-papiers de
      Presentation Manager (dans les deux sens, toutes les 300 ms, meme
      quand une session plein ecran est au premier plan) ; le presse-
      papiers de VirtualBox passe par PM (VBOXGST.DLL) : un texte copie
      sur l'hote arrive donc aussi ici, et un texte copie ici part vers
      l'hote.
    - Session plein ecran en mode texte (OS/2 Plein ecran, bash...) :
      Maj+Inser colle le texte comme s'il etait tape au clavier (la
      minuterie en verse quelques caracteres a chaque tic, Retour pour
      chaque fin de ligne ; Echap arrete un long collage) ;
      Ctrl+Inser passe en mode de marquage : un rectangle en video
      inverse part du curseur, les fleches (Debut, Fin, Page prec., Page
      suiv.) en deplacent le coin, Ctrl+A prend tout l'ecran ; Entree (ou
      Ctrl+Inser) copie le rectangle (lignes sans les espaces de droite),
      Echap abandonne. Les touches du marquage ne vont pas au programme.
  Le marquage travaille dans l'ecran texte (80 x 25) de la session : la
  memoire du VGA n'est visible en B8000h que dans la table de pages du
  noyau (KernPT) ou de la session au premier plan (chaque session a la
  sienne : les autres y voient leur tampon) : MarkSync, appele par
  l'interruption du clavier (MkReq : demande notee par MarkKey), met
  KernPT dans le repertoire de pages le temps du travail, comme DoSwitch ;
  dans le tampon de la session (SLvb) si elle n'est plus au premier plan. }
Procedure FlushTlb; Forward;

Var
  ClipBuf : Array[0..32767] Of Byte;
  ClipLen, ClipSeq : LongInt;
  PasteOn : Boolean;
  PastePos, PasteSess, PasteSeq, PastePrev : LongInt;
  MarkOn : Boolean;
  MarkSess, MkR0, MkC0, MkR1, MkC1, MkReq : LongInt;
  MkAttr, MkSet : Array[0..1999] Of Byte;

{ KrnTaskCtl 140 : remplacer le texte }
Function ClipSetText(A, N : LongInt) : LongInt;
Var I : LongInt;
Begin
  If A = 0 Then N := 0
  Else If N < 0 Then
  Begin
    N := 0;
    While (N < 32767) And (Mem[0:A + N] <> 0) Do Inc(N);
  End;
  If N > 32767 Then N := 32767;
  asm
    cli
  end;
  For I := 0 To N - 1 Do ClipBuf[I] := Mem[0:A + I];
  ClipBuf[N] := 0;
  ClipLen := N;
  Inc(ClipSeq);
  If ClipSeq = 0 Then ClipSeq := 1;
  asm
    sti
  end;
  ClipSetText := ClipSeq;
End;

{ KrnTaskCtl 141 : recopier le texte }
Function ClipGetText(A, Sz : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  ClipGetText := ClipLen;
  If (A = 0) Or (Sz <= 0) Then Exit;
  N := ClipLen;
  If N > Sz - 1 Then N := Sz - 1;
  For I := 0 To N - 1 Do Mem[0:A + I] := ClipBuf[I];
  Mem[0:A + N] := 0;
End;

{ session plein ecran en mode texte au premier plan (ni PM, ni DOS) }
Function ClipTextSess : Boolean;
Begin
  ClipTextSess := (FgSess >= 0) And (FgSess < MaxSess) And SUsed[FgSess] And (FgSess <> PmSess) And
                  (SMode[FgSess] = 0) And Not (VmOn And (FgSess = VmSess));
End;

{ Maj+Inser : coller le presse-papiers dans la session au premier plan }
Procedure PasteStart;
Begin
  If ClipLen <= 0 Then Exit;
  PastePos := 0; PasteSess := FgSess; PasteSeq := ClipSeq; PastePrev := 0;
  PasteOn := True;
End;

{ a chaque tic de la minuterie (100 Hz) : quelques caracteres de plus,
  tant que le tampon du clavier a de la place }
Procedure PasteFeed;
Var N, C, V, Sc, I : LongInt;
Begin
  If (FgSess <> PasteSess) Or (ClipSeq <> PasteSeq) Then
  Begin
    PasteOn := False;
    Exit;
  End;
  N := 0;
  While (N < 16) And (PastePos < ClipLen) Do
  Begin
    C := ClipBuf[PastePos];
    V := -1;
    If C = 13 Then V := $1C0D
    Else If C = 10 Then
    Begin
      If PastePrev <> 13 Then V := $1C0D;
    End
    Else If C = 9 Then V := $0F09
    Else If C >= 32 Then
    Begin
      Sc := 0;
      For I := 58 DownTo 1 Do
        If (Sc = 0) And ((Ord(KeyLowV[I]) = C) Or (Ord(KeyHighV[I]) = C)) Then Sc := I - 1;
      If C = 32 Then Sc := $39;
      V := (Sc Shl 8) Or C;
    End;
    If V <> -1 Then
    Begin
      If Not KbdPushRaw(V, 0, Ticks * 10) Then Exit;
      Inc(N);
    End;
    PastePrev := C;
    Inc(PastePos);
  End;
  If PastePos >= ClipLen Then PasteOn := False;
End;

{ attribut en video inverse (fond et texte echanges) }
Function MarkHi(A : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := ((A And 7) Shl 4) Or ((A Shr 4) And 7) Or (A And 8);
  If H = A Then H := $70;
  MarkHi := H;
End;

{ dessiner le rectangle marque (et effacer l'ancien) }
Procedure MarkPaint(V : LongInt; Clear : Boolean);
Var R, C, K, A, Ra, Rb, Ca, Cb : LongInt; Inside : Boolean;
Begin
  If MkR0 < MkR1 Then Begin Ra := MkR0; Rb := MkR1; End Else Begin Ra := MkR1; Rb := MkR0; End;
  If MkC0 < MkC1 Then Begin Ca := MkC0; Cb := MkC1; End Else Begin Ca := MkC1; Cb := MkC0; End;
  For R := 0 To ScrRows - 1 Do
    For C := 0 To ScrCols - 1 Do
    Begin
      K := R * ScrCols + C;
      Inside := (Not Clear) And (R >= Ra) And (R <= Rb) And (C >= Ca) And (C <= Cb);
      A := Mem[0:V + K * 2 + 1];
      If Inside And (MkSet[K] = 0) Then
      Begin
        MkAttr[K] := A;
        Mem[0:V + K * 2 + 1] := MarkHi(A);
        MkSet[K] := 1;
      End
      Else If (Not Inside) And (MkSet[K] <> 0) Then
      Begin
        If A = MarkHi(MkAttr[K]) Then Mem[0:V + K * 2 + 1] := MkAttr[K];
        MkSet[K] := 0;
      End;
    End;
End;

{ Ctrl+Inser : debut du marquage au curseur de la session }
Procedure MarkStart;
Var K : LongInt;
Begin
  For K := 0 To 1999 Do MkSet[K] := 0;
  If CurSess = FgSess Then Begin MkR0 := CurRow; MkC0 := CurCol; End
  Else Begin MkR0 := SCurRow[FgSess]; MkC0 := SCurCol[FgSess]; End;
  If (MkR0 < 0) Or (MkR0 >= ScrRows) Then MkR0 := 0;
  If (MkC0 < 0) Or (MkC0 >= ScrCols) Then MkC0 := 0;
  MkR1 := MkR0; MkC1 := MkC0;
  MarkSess := FgSess;
  MarkOn := True;
  MkReq := 1;
End;

{ copier le rectangle marque dans le presse-papiers }
Procedure MarkCopy(V : LongInt);
Var R, C, Ra, Rb, Ca, Cb, N, L, K, Ch : LongInt;
Begin
  If MkR0 < MkR1 Then Begin Ra := MkR0; Rb := MkR1; End Else Begin Ra := MkR1; Rb := MkR0; End;
  If MkC0 < MkC1 Then Begin Ca := MkC0; Cb := MkC1; End Else Begin Ca := MkC1; Cb := MkC0; End;
  N := 0;
  For R := Ra To Rb Do
  Begin
    L := N;
    For C := Ca To Cb Do
    Begin
      K := R * ScrCols + C;
      Ch := Mem[0:V + K * 2];
      If Ch = 0 Then Ch := 32;
      ClipBuf[N] := Ch;
      Inc(N);
      If Ch <> 32 Then L := N;
    End;
    N := L;
    If R < Rb Then
    Begin
      ClipBuf[N] := 13; ClipBuf[N + 1] := 10;
      N := N + 2;
    End;
  End;
  ClipBuf[N] := 0;
  ClipLen := N;
  Inc(ClipSeq);
  If ClipSeq = 0 Then ClipSeq := 1;
End;

{ fin du marquage : Cp = copier d'abord }
Procedure MarkEnd(Cp : Boolean);
Begin
  If Cp Then MkReq := 2 Else MkReq := 3;
  MarkOn := False;
End;

{ faire la demande de dessin ou de copie (MkReq : 1 dessiner, 2 copier
  puis effacer, 3 effacer), quand l'ecran de la session est accessible }
Procedure MarkSync;
Var V, Pde : LongInt;
Begin
  If MkReq = 0 Then Exit;
  If (MarkSess < 0) Or (MarkSess >= MaxSess) Or Not SUsed[MarkSess] Then
  Begin
    MkReq := 0; MarkOn := False;
    Exit;
  End;
  Pde := -1;
  If FgSess = MarkSess Then
  Begin
    V := VideoBase;
    If (CurSess <> FgSess) And (KernPT <> 0) Then
    Begin
      Pde := MemL[0:PageDir];
      MemL[0:PageDir] := KernPT Or 7;
      FlushTlb;
    End;
  End
  Else V := SLvb[MarkSess];
  If V = 0 Then Exit;
  Case MkReq Of
    1 : MarkPaint(V, False);
    2 : Begin
          MarkCopy(V);
          MarkPaint(V, True);
        End;
    3 : MarkPaint(V, True);
  End;
  MkReq := 0;
  If Pde <> -1 Then
  Begin
    MemL[0:PageDir] := Pde;
    FlushTlb;
  End;
End;

{ une touche enfoncee pendant le marquage }
Procedure MarkKey(Sc : LongInt);
Begin
  If FgSess <> MarkSess Then
  Begin
    MarkEnd(False);
    Exit;
  End;
  Case Sc Of
    $48 : If MkR1 > 0 Then Dec(MkR1);
    $50 : If MkR1 < ScrRows - 1 Then Inc(MkR1);
    $4B : If MkC1 > 0 Then Dec(MkC1);
    $4D : If MkC1 < ScrCols - 1 Then Inc(MkC1);
    $47 : MkC1 := 0;
    $4F : MkC1 := ScrCols - 1;
    $49 : MkR1 := 0;
    $51 : MkR1 := ScrRows - 1;
    $1E : If (KbdState And 4) <> 0 Then
          Begin
            MkR0 := 0; MkC0 := 0; MkR1 := ScrRows - 1; MkC1 := ScrCols - 1;
          End;
    $1C, $52 : Begin
                 MarkEnd(True);
                 Exit;
               End;
    $01 : Begin
            MarkEnd(False);
            Exit;
          End;
  End;
  MkReq := 1;
End;

{ un octet du clavier (jeu 1) : interruption du clavier, ou code rendu par
  KrnKbdCtl 5 (Serveur Bureau a distance) ; l'appelant envoie la fin
  d'interruption }
Procedure KbdScanIn(Sc : LongInt);
Var Ch, Up, Old, Ext, B : LongInt; Toggle : Boolean;
Begin
  If SplOn And (Sc = 1) Then SplWantText := True;
  If Sc = $E0 Then
  Begin
    KbdE0 := True;
    Exit;
  End;
  If Sc = $E1 Then
  Begin
    KbdE1 := 2;                  { Pause : E1 1D 45 E1 9D C5 }
    Exit;
  End;
  If (Sc = $FA) Or (Sc = $FE) Or (KbdE1 > 0) Then
  Begin
    { accuse de reception (voyants) ou suite de Pause }
    If KbdE1 > 0 Then
    Begin
      Dec(KbdE1);
      If (KbdE1 = 0) And (Sc = $45) Then KbdPushX($4500, KbdState Or $10000);
    End;
    KbdE0 := False;
    Exit;
  End;
  Up := Sc And $80;
  Sc := Sc And $7F;
  Ext := 0;
  If KbdE0 Then Ext := $10000;
  Old := KbdState;
  Toggle := False;
  B := 0;
  If KbdE0 And ((Sc = $2A) Or (Sc = $36)) Then
    Sc := 0                      { fausses touches Maj (Impr. ecran...) }
  Else
    Case Sc Of
      $2A : KbdSetBit($0002, Up = 0);
      $36 : KbdSetBit($0001, Up = 0);
      $1D : Begin
              If KbdE0 Then KbdSetBit($0400, Up = 0) Else KbdSetBit($0100, Up = 0);
              KbdSetBit($0004, (KbdState And $0500) <> 0);
            End;
      $38 : Begin
              If KbdE0 Then KbdSetBit($0800, Up = 0) Else KbdSetBit($0200, Up = 0);
              KbdSetBit($0008, (KbdState And $0A00) <> 0);
            End;
      $3A : B := $40;
      $45 : B := $20;
      $46 : If Not KbdE0 Then B := $10;
      $54 : KbdSetBit($8000, Up = 0);
    End;
  If B <> 0 Then
  Begin
    { touche de verrouillage : bascule a l'enfoncement (sans la
      repetition automatique) }
    If Up = 0 Then
    Begin
      If (KbdState And (B Shl 8)) = 0 Then
      Begin
        KbdState := KbdState Xor B;
        Toggle := True;
      End;
      KbdState := KbdState Or (B Shl 8);
    End
    Else
      KbdState := KbdState And Not (B Shl 8);
  End;
  KbdSyncFlags;
  { Ctrl+Alt+Suppr : comme sous Windows NT, le bureau (PMSHELL, KrnSesCtl
    24) ouvre la boite Securite d'OS/2 (Presentation Manager revient au
    premier plan) ; sans lui (demarrage, installation, bureau termine), ou
    si un appui precedent attend depuis plus de 5 s (bureau bloque) :
    redemarrage (impulsion de remise a zero du controleur du clavier) }
  If (Up = 0) And (Sc = $53) And ((KbdState And $000C) = $000C) Then
  Begin
    If (SasSer <> 0) And (SasProc >= 0) And (SasProc < MaxProcs) And Procs[SasProc].Used And
       (Procs[SasProc].Serial = SasSer) And Not (SasPend And (Ticks - SasT > 500)) Then
    Begin
      If Not SasPend Then SasT := Ticks;
      SasPend := True;
      If (PmSess >= 0) And (FgSess <> PmSess) Then PendSwitch := PmSess;
      KbdE0 := False;
      Exit;
    End;
    Port[$64] := $FE;
  End;
  { presse-papiers (partie 6a) : marquage en cours, Echap pendant un
    collage, Ctrl+Inser (marquer) et Maj+Inser (coller) dans une session
    plein ecran en mode texte }
  If MarkOn Then
  Begin
    If (Up = 0) And (Sc <> 0) And (KbdState = Old) Then MarkKey(Sc);
    MarkSync;
    If Toggle Then KbdLeds;
    KbdE0 := False;
    Exit;
  End;
  If PasteOn And (Up = 0) And (Sc = $01) Then
  Begin
    PasteOn := False;
    KbdE0 := False;
    Exit;
  End;
  If (Up = 0) And (Sc = $52) And ((KbdState And $0008) = 0) And ((KbdState And $0007) <> 0) And
     (KbdE0 Or Not KbdNum) And ClipTextSess Then
  Begin
    If (KbdState And $0004) = 0 Then PasteStart
    Else If MkReq = 0 Then
    Begin
      MarkStart;
      MarkSync;
    End;
    KbdE0 := False;
    Exit;
  End;
  { Alt+Echap : session suivante ; Ctrl+Echap (hors de PM) : retour a
    Presentation Manager (pas quand l'ordinateur est verrouille) }
  { KBD_CTRL_BYPASS de la session DOS au premier plan : Alt+Echap
    (ALT_ESC) ou Ctrl+Echap (CTRL_ESC) laisse au programme DOS }
  If (Up = 0) And (Sc = $01) And Not KbdE0 And ((KbdState And $000C) <> 0) And Not SasLock And
     Not (VmOn And (FgSess = VmSess) And
          (((VsKbdByp = 1) And ((KbdState And $0008) <> 0)) Or
           ((VsKbdByp = 2) And ((KbdState And $0008) = 0)))) Then
    If ((KbdState And $0008) <> 0) Or ((PmSess >= 0) And (FgSess <> PmSess)) Then
    Begin
      If (KbdState And $0008) <> 0 Then PendSwitch := NextSessOf(FgSess) Else PendSwitch := PmSess;
      KbdE0 := False;
      Exit;
    End;
  { session DOS au premier plan : codes de balayage vers la machine }
  If VmOn And (FgSess = VmSess) Then
  Begin
    If (Sc <> 0) And ((KbdState <> Old) Or (Up <> 0) Or (Sc = $54)) Then
      DosKeyIn(Up <> 0, Sc, KbdE0, 0)
    Else If (Sc <> 0) And (Up = 0) Then
    Begin
      If (Sc = $52) And (KbdE0 Or Not KbdNum Or KbdShift) Then KbdState := KbdState Xor $0080;
      Ch := VmKeyChar(Sc);
      If Ch >= 0 Then DosKeyIn(False, Sc, KbdE0, Ch);
    End;
    If Toggle Then KbdLeds;
    KbdE0 := False;
    Exit;
  End;
  If (Sc = 0) Or (KbdState <> Old) Or (Sc = $54) Then
  Begin
    { touche d'etat : signalee seulement en mode de rapport }
    If (Sc <> 0) And (KbdState <> Old) And (((KbdMode And 1) <> 0) Or KbdMonOn) Then
    Begin
      If Up <> 0 Then KbdPushX(Sc Shl 8, KbdState Or Ext Or $60000)
      Else KbdPushX(Sc Shl 8, KbdState Or Ext Or $40000);
    End;
    If Toggle Then KbdLeds;
  End
  Else If Up <> 0 Then
  Begin
    If ((KbdMode And 2) <> 0) Or KbdMonOn Then KbdPushX(Sc Shl 8, KbdState Or Ext Or $20000);
  End
  Else
  Begin
    { Inser bascule l'etat d'insertion }
    If (Sc = $52) And (KbdE0 Or Not KbdNum Or KbdShift) Then KbdState := KbdState Xor $0080;
    Ch := 0;
    If KbdE0 Then
    Begin
      { touches etendues : fleches, Inser, Suppr, Debut, Fin... }
      If Sc = $1C Then Ch := 13
      Else If Sc = $35 Then Ch := Ord('/');
    End
    Else If (Sc < 58) Or ((Sc = $56) And KbdLayOn) Then
    Begin
      Ch := KbdLayChar(Sc);
      If Ch < 0 Then
      Begin
        { touche morte (KEYB) : rien avant la touche suivante }
        KbdE0 := False;
        Exit;
      End;
      If KbdDeadOut <> 0 Then
      Begin
        KbdPushX((Sc Shl 8) Or KbdDeadOut, KbdState Or Ext);
        KbdDeadOut := 0;
      End;
    End
    Else If (Sc >= $47) And (Sc <= $53) And KbdNum And Not KbdShift Then
    Begin
      { pave numerique }
      Case Sc Of
        $47 : Ch := Ord('7'); $48 : Ch := Ord('8'); $49 : Ch := Ord('9');
        $4A : Ch := Ord('-'); $4B : Ch := Ord('4'); $4C : Ch := Ord('5');
        $4D : Ch := Ord('6'); $4E : Ch := Ord('+'); $4F : Ch := Ord('1');
        $50 : Ch := Ord('2'); $51 : Ch := Ord('3'); $52 : Ch := Ord('0');
        $53 : Ch := Ord('.');
      End;
    End
    Else If (Sc = $4A) Or (Sc = $4E) Then
    Begin
      If Sc = $4A Then Ch := Ord('-') Else Ch := Ord('+');
    End;
    KbdPushX((Sc Shl 8) Or Ch, KbdState Or Ext);
  End;
  KbdE0 := False;
End;

Procedure IrqKeyboard;
Begin
  KbdScanIn(Port[$60]);
  Port[$20] := $20;
End;

{ Vider le tampon de sortie du controleur 8042 (une donnee restee depuis
  le BIOS bloquerait les interruptions suivantes du clavier) }
Procedure InitKeyboard;
Var N, X : LongInt;
Begin
  KeyLowV := KeyLow;
  KeyHighV := KeyHigh;
  KeyAltV := '';
  KbdLayOn := False; KbdLayName := 'US'; KbdLayCp := 437; KbdLayId := 103;
  KbdDeadN := 0; KbdDeadCh := 0; KbdDeadOut := 0;
  KbdTypematic := $010B;               { 500 ms, 10,9 car./s (BIOS) }
  HistOn := True; HistLast := '';
  KbdHead := 0; KbdTail := 0;
  KbdState := 0; KbdMode := 0; KbdE1 := 0;
  KbdMonOn := False; KbdMonPid := 0; MonKHead := 0; MonKTail := 0;
  KbdSyncFlags;
  N := 0;
  While ((Port[$64] And 1) <> 0) And (N < 64) Do
  Begin
    X := Port[$60];
    Inc(N);
  End;
End;

Function KeyAvail : Boolean;
Begin
  KeyAvail := KbdHead <> KbdTail;
End;

{ Lire une touche : (scancode shl 8) or ascii }
Function GetKey : LongInt;
Var V, X : LongInt;
Begin
  Repeat
    While KbdHead = KbdTail Do Idle;
    asm
      cli
    end;
    V := KbdBuf[KbdTail];
    X := KbdXt[KbdTail];
    KbdTail := (KbdTail + 1) And 63;
    asm
      sti
    end;
  Until (X And $60000) = 0;     { relachements et changements d'etat ignores }
  { touche traduite par un moniteur : E0h (touche grise) -> 00h }
  If ((X And $80000) <> 0) And ((V And $FF) = $E0) And (((V Shr 8) And $FF) <> $E0) Then
    V := V And $FF00;
  GetKey := V;
End;

{ Editeur de ligne : saisie avec echo, retour arriere, fleches gauche et
  droite, Debut, Fin, Suppr, Echap, historique (fleches haut et bas, avec
  KEYS ON : KrnTaskCtl 98/99), F3 (derniere ligne) }
Procedure ReadLine(Var S : String);
Var
  K, Ch, Sc, Pos, I, StartRow, StartCol, HistIdx, OldLen, EPos : LongInt;
  Echo, ET : String; SerEcho : Boolean;

  { terminal de la console serie : seule la partie changee de la ligne est
    renvoyee (retour arriere jusqu'au premier caractere different, la fin
    de la ligne, des espaces sur l'ancien texte, puis retour au curseur) }
  Procedure SerRedraw;
  Var J, C : LongInt;
  Begin
    C := 0;
    While (C < Length(S)) And (C < Length(Echo)) And (S[C + 1] = Echo[C + 1]) Do Inc(C);
    If (C >= Length(S)) And (Length(S) = Length(Echo)) Then
    Begin
      { le curseur seul : retour arriere, ou reecriture vers la droite }
      If Pos < EPos Then
      Begin
        ET := '';
        For J := Pos + 1 To EPos Do ET := ET + #8;
        SerOut(ET);
      End
      Else If Pos > EPos Then SerOut(Copy(S, EPos + 1, Pos - EPos));
      EPos := Pos;
      Exit;
    End;
    If C > Pos Then C := Pos;
    ET := '';
    For J := C + 1 To EPos Do ET := ET + #8;
    If EPos < C Then ET := ET + Copy(S, EPos + 1, C - EPos);
    SerOut(ET);
    SerOut(Copy(S, C + 1, 255));
    ET := '';
    For J := Length(S) + 1 To Length(Echo) Do ET := ET + ' ';
    SerOut(ET);
    J := Length(S) + Length(ET) - Pos;
    ET := '';
    While J > 0 Do Begin ET := ET + #8; Dec(J) End;
    SerOut(ET);
    Echo := S; EPos := Pos;
  End;

  Procedure Redraw;
  Var J : LongInt;
  Begin
    If SerEcho Then SerRedraw;
    SerialMute := True;
    CurRow := StartRow; CurCol := StartCol;
    For J := 1 To Length(S) Do ConPutRaw(S[J]);
    For J := Length(S) + 1 To OldLen Do ConPutRaw(' ');
    { la saisie a pu faire defiler l'ecran }
    While (StartRow > 0) And ((StartRow * ScrCols + StartCol + OldLen) > ConRows * ScrCols - 1) Do
      Dec(StartRow);
    CurRow := StartRow + (StartCol + Pos) Div ScrCols;
    CurCol := (StartCol + Pos) Mod ScrCols;
    If CurRow >= ConRows Then CurRow := ConRows - 1;
    UpdateCursor;
    If Length(S) > OldLen Then OldLen := Length(S);
    SerialMute := False;
  End;

Begin
  If SplOn Then SplToText;
  S := ''; Pos := 0; OldLen := 0;
  Echo := ''; EPos := 0;
  SerEcho := (SerConOn And (CurSess = SerSess) And SerialOk) Or (PtyCur >= 0);
  StartRow := CurRow; StartCol := CurCol;
  HistIdx := HistCount;
  Repeat
    K := GetKey;
    Ch := K And $FF;
    Sc := (K Shr 8) And $FF;
    If Ch = 13 Then Break;
    If Ch = 8 Then
    Begin
      If Pos > 0 Then
      Begin
        Delete(S, Pos, 1);
        Dec(Pos);
        Redraw;
      End;
    End
    Else If Ch = 27 Then
    Begin
      S := ''; Pos := 0;
      Redraw;
    End
    Else If Ch = 0 Then
    Begin
      Case Sc Of
        $4B : If Pos > 0 Then Begin Dec(Pos); Redraw End;               { gauche }
        $4D : If Pos < Length(S) Then Begin Inc(Pos); Redraw End;       { droite }
        $47 : Begin Pos := 0; Redraw End;                               { Debut }
        $4F : Begin Pos := Length(S); Redraw End;                       { Fin }
        $53 : If Pos < Length(S) Then Begin Delete(S, Pos + 1, 1); Redraw End;
        $3D : If Length(HistLast) > Length(S) Then                      { F3 }
              Begin
                S := S + Copy(HistLast, Length(S) + 1, 255); Pos := Length(S);
                Redraw;
              End;
        $48 : If HistOn And (HistIdx > 0) Then                          { haut }
              Begin
                Dec(HistIdx);
                S := History[HistIdx]; Pos := Length(S);
                Redraw;
              End;
        $50 : If HistOn And (HistIdx < HistCount) Then                  { bas }
              Begin
                Inc(HistIdx);
                If HistIdx = HistCount Then S := '' Else S := History[HistIdx];
                Pos := Length(S);
                Redraw;
              End;
      End;
    End
    Else If ((Ch >= 32) Or (Ch = 26)) And (Length(S) < 250) Then
    Begin
      { Ctrl+Z (26) est garde : en tete de ligne, ReadFile rend 0 octet
        (fin de fichier au clavier : SORT, FIND, WC sans fichier) }
      Insert(Chr(Ch), S, Pos + 1);
      Inc(Pos);
      Redraw;
    End;
  Until False;
  Pos := Length(S);
  Redraw;
  If Not SerEcho Then
    For I := 1 To Length(S) Do SerialPut(S[I]);
  ConPutS(#13#10);
  If (S <> '') And (S[1] <> #26) Then HistLast := S;
  If (S <> '') And (S[1] <> #26) And HistOn And ((HistCount = 0) Or (History[HistCount - 1] <> S)) Then
  Begin
    If HistCount = 16 Then
    Begin
      For I := 0 To 14 Do History[I] := History[I + 1];
      HistCount := 15;
    End;
    History[HistCount] := S;
    Inc(HistCount);
  End;
End;

{ ==================================================================== }
{ Partie 6b - Souris PS/2 (port auxiliaire du 8042, IRQ 12)            }
{ ==================================================================== }
{ Le pilote assemble les paquets de 3 octets de la souris (boutons,
  deplacements X et Y en mickeys) dans une file ; MOUCALLS.DLL les lit
  par KrnMouRead et gere position, evenements et pointeur. Une souris a
  molette (protocole IntelliMouse : frequences 200, 100 puis 80, identite
  3) envoie des paquets de 4 octets ; le 4e (deplacement Z, signe) est
  rendu dans les bits 8 a 15 des boutons. }

Const
  MouQSize = 128;

Var
  MouOk      : Boolean;
  MouVirt    : Boolean;     { souris rendue par un programme (Bureau a distance) }
  MouPk      : Array[0..3] Of LongInt;
  MouPkLen   : LongInt;                 { 3, ou 4 avec la molette }
  MouIdx     : LongInt;
  MouQDx, MouQDy, MouQBtn, MouQTime : Array[0..MouQSize - 1] Of LongInt;
  MouHead, MouTail, MouLost : LongInt;
  MouMonOn  : Boolean;                  { moniteurs MOUSE$ actifs }
  MouMonPid : LongInt;
  MouMDx, MouMDy, MouMBtn, MouMTime : Array[0..MouQSize - 1] Of LongInt;
  MouMHead, MouMTail : LongInt;

{ Ranger un paquet de la souris pour MOUCALLS.DLL (Y vers le bas) }
Function MouPush(Dx, Dy, Btn, Tm : LongInt) : Boolean;
Var N : LongInt;
Begin
  MouPush := False;
  N := (MouTail + 1) Mod MouQSize;
  If N = MouHead Then Exit;
  MouQDx[MouTail] := Dx;
  MouQDy[MouTail] := Dy;
  MouQBtn[MouTail] := Btn;
  MouQTime[MouTail] := Tm;
  MouTail := N;
  MouPush := True;
End;

{ un octet de la souris PS/2 (interruption 12, ou octet reste dans le
  8042 apres un appel du BIOS) }
Procedure MouByteIn(B : LongInt);
Var N, Dx, Dy, Dz : LongInt;
Begin
  Begin
    { premier octet : bit 3 toujours a 1 (resynchronisation) }
    If (MouIdx = 0) And ((B And 8) = 0) Then
    Else
    Begin
      MouPk[MouIdx] := B;
      Inc(MouIdx);
      If MouIdx >= MouPkLen Then
      Begin
        MouIdx := 0;
        Dz := 0;
        If MouPkLen = 4 Then
        Begin
          Dz := MouPk[3] And 255;
          If Dz >= 128 Then Dz := Dz - 256;
        End;
        Dx := MouPk[1];
        If (MouPk[0] And $10) <> 0 Then Dx := Dx - 256;
        Dy := MouPk[2];
        If (MouPk[0] And $20) <> 0 Then Dy := Dy - 256;
        If (MouPk[0] And $C0) <> 0 Then
        Begin
          Dx := 0; Dy := 0;                 { debordement : paquet ignore }
        End;
        If VmOn And (FgSess = VmSess) Then DosMouIn(Dx, -Dy, MouPk[0] And 7)
        Else If MouMonOn Then
        Begin
          { vers la chaine de moniteurs MOUSE$ }
          N := (MouMTail + 1) Mod MouQSize;
          If N = MouMHead Then Inc(MouLost)
          Else
          Begin
            MouMDx[MouMTail] := Dx;
            MouMDy[MouMTail] := -Dy;
            MouMBtn[MouMTail] := MouPk[0] And 7;
            MouMTime[MouMTail] := Ticks * 10;
            MouMTail := N;
          End;
        End
        Else If Not MouPush(Dx, -Dy, (MouPk[0] And 7) Or ((Dz And 255) Shl 8), Ticks * 10) Then Inc(MouLost);
      End;
    End;
  End;
End;

Procedure IrqMouse; Interrupt;
Begin
  If (Port[$64] And $21) = $21 Then MouByteIn(Port[$60]);
  Port[$A0] := $20;
  Port[$20] := $20;
End;

{ Attendre que le 8042 accepte une ecriture }
Function MouWaitIn : Boolean;
Var N : LongInt;
Begin
  N := 0;
  While ((Port[$64] And 2) <> 0) And (N < 100000) Do Inc(N);
  MouWaitIn := N < 100000;
End;

{ Attendre une donnee du 8042 ; rend -1 si rien }
Function MouReadByte : LongInt;
Var N, R : LongInt;
Begin
  N := 0;
  R := -1;
  While (R < 0) And (N < 200000) Do
  Begin
    If (Port[$64] And 1) <> 0 Then R := Port[$60];
    Inc(N);
  End;
  MouReadByte := R;
End;

{ Commande a la souris (D4h puis l'octet) ; vrai si FAh (ACK) }
Function MouCmd(B : LongInt) : Boolean;
Begin
  MouWaitIn;
  Port[$64] := $D4;
  MouWaitIn;
  Port[$60] := B;
  MouCmd := MouReadByte = $FA;
End;

Procedure InitMouse;
Var Cb, Cb2, X, Id : LongInt;
Begin
  MouOk := False;
  MouVirt := False;
  MouIdx := 0; MouHead := 0; MouTail := 0; MouLost := 0; MouPkLen := 3;
  MouMonOn := False; MouMonPid := 0; MouMHead := 0; MouMTail := 0;
  asm
    cli
  end;
  MouWaitIn;
  Port[$64] := $A8;                       { activer le port auxiliaire }
  MouWaitIn;
  Port[$64] := $20;                       { octet de commande }
  Cb := MouReadByte;
  If Cb >= 0 Then
  Begin
    { IRQ 12 coupee pendant la configuration }
    MouWaitIn;
    Port[$64] := $60;
    MouWaitIn;
    Port[$60] := (Cb And Not $22) And $FF;
    If MouCmd($F6) Then                   { valeurs par defaut }
    Begin
      { molette (IntelliMouse) : frequences 200, 100, 80 puis identite ;
        3 : paquets de 4 octets }
      If MouCmd($F3) Then If MouCmd(200) Then
        If MouCmd($F3) Then If MouCmd(100) Then
          If MouCmd($F3) Then If MouCmd(80) Then
            If MouCmd($F2) Then
            Begin
              Id := MouReadByte;
              If Id = 3 Then MouPkLen := 4;
            End;
      If MouCmd($F3) Then X := Ord(MouCmd(100));
      If MouCmd($F4) Then                 { envoi des paquets }
        MouOk := True;
    End;
    { octet en trop eventuel : attente courte (chaque lecture du port 64h
      est une sortie de la machine virtuelle sous VirtualBox/Hyper-V ;
      200 000 lectures retardaient le demarrage) }
    Cb2 := 0;
    While ((Port[$64] And 1) = 0) And (Cb2 < 2000) Do Inc(Cb2);
    If (Port[$64] And 1) <> 0 Then X := Port[$60];
    If MouOk Then Cb := (Cb Or 2) And Not $20 Else Cb := Cb And Not 2;
    MouWaitIn;
    Port[$64] := $60;
    MouWaitIn;
    Port[$60] := Cb And $FF;
  End;
  If MouOk Then
  Begin
    SetGate($2C, LongInt(@IrqMouse));
    Port[$A1] := Port[$A1] And Not $10;   { IRQ 12 }
  End;
  asm
    sti
  end;
End;

{ KrnMouRead(P) : paquet suivant de la souris dans P (deplacement X,
  deplacement Y vers le bas en mickeys, boutons : bit 0 gauche, bit 1
  droit, bit 2 milieu, bits 8 a 15 : rotation de la molette, signee ;
  instant en ms) ; rend 1, ou 0 si la file est vide }
Function KrnMouRead(P : LongInt) : LongInt;
Begin
  KrnMouRead := 0;
  If MouHead <> MouTail Then
  Begin
    MemL[0:P] := MouQDx[MouHead];
    MemL[0:P + 4] := MouQDy[MouHead];
    MemL[0:P + 8] := MouQBtn[MouHead];
    MemL[0:P + 12] := MouQTime[MouHead];
    MouHead := (MouHead + 1) Mod MouQSize;
    KrnMouRead := 1;
  End;
End;

{ KrnMouInfo(P) : souris presente (1/0), nombre de boutons, paquets
  perdus, resolution (mickeys par cm) ; rend 1 si la souris est presente }
Function KrnMouInfo(P : LongInt) : LongInt;
Begin
  If MouOk Or MouVirt Then MemL[0:P] := 1 Else MemL[0:P] := 0;
  MemL[0:P + 4] := 3;
  MemL[0:P + 8] := MouLost;
  MemL[0:P + 12] := 40;
  If MouOk Or MouVirt Then KrnMouInfo := 1 Else KrnMouInfo := 0;
End;

{ KrnKbdRead(P, Flags) : touche suivante du clavier (KBDCALLS.DLL).
  P^ : (scan shl 8) or ascii, etat et indicateurs (voir KbdPushX), heure
  en ms. Flags : 1 lire sans retirer, 2 attendre une touche. Rend 1 si
  une touche est rendue, 0 si le tampon est vide. }
Function KrnKbdRead(P, Flags : LongInt) : LongInt;
Begin
  KrnKbdRead := 0;
  { un programme en mode texte lit le clavier : la console revient }
  If SplOn Then SplToText;
  If (Flags And 2) <> 0 Then
    While KbdHead = KbdTail Do Idle;
  If KbdHead <> KbdTail Then
  Begin
    MemL[0:P] := KbdBuf[KbdTail];
    MemL[0:P + 4] := KbdXt[KbdTail];
    MemL[0:P + 8] := KbdTm[KbdTail];
    If (Flags And 1) = 0 Then KbdTail := (KbdTail + 1) And 63;
    KrnKbdRead := 1;
  End;
End;

{ KrnKbdCtl(Op, V) : 0 etat des touches ; 1 changer les verrouillages
  (bits 10h a 80h de V, voyants mis a jour) ; 2 mode (1 changements
  d'etat, 2 relachements ; rend l'ancien) ; 3 vider le tampon ;
  4 nombre de touches en attente ; 5 code de touche V (jeu 1, E0h
  avant une touche etendue) traite comme une frappe du clavier ;
  6 disposition du clavier (KEYB) : V = 0 clavier americain, sinon bloc :
  +0 plan normal, +88 Maj, +176 Alt Gr (88 octets chacun, indices = codes
  de balayage 0 a 87, 0 = rien), +264 drapeaux (88 octets : 1/2/4 touche
  morte, 16 lettre), +352 nombre N de combinaisons (<= 256), +356 page de
  codes, +360 identificateur du clavier (/ID), +364 nom (ASCIIZ, 16
  octets), +380 N fois (morte, base, resultat) ; 7 disposition courante dans V (24 octets : nom ASCIIZ en
  +0, page de codes en +16, identificateur en +20) ; rend 1 si une
  disposition de KEYB est chargee ; 8 caractere (plan normal) du code de
  balayage V (lettres des mnemoniques Alt+lettre de PM) }
Function KrnKbdCtl(Op, V : LongInt) : LongInt;
Var R, I : LongInt;
Begin
  R := 0;
  Case Op Of
    0 : R := KbdState;
    1 : Begin
          KbdState := (KbdState And Not $F0) Or (V And $F0);
          KbdSyncFlags;
          KbdLeds;
          R := KbdState;
        End;
    2 : Begin
          R := KbdMode;
          KbdMode := V And 3;
        End;
    3 : KbdTail := KbdHead;
    4 : R := (KbdHead - KbdTail + 64) And 63;
    5 : Begin
          { code de touche rendu comme s'il venait du clavier (Serveur
            Bureau a distance : RDPSRV) }
          asm
            pushfd
            cli
          end;
          KbdScanIn(V And 255);
          asm
            popfd
          end;
          R := 1;
        End;
    6 : Begin
          asm
            pushfd
            cli
          end;
          KbdDeadCh := 0; KbdDeadOut := 0;
          If V = 0 Then
          Begin
            KeyLowV := KeyLow;
            KeyHighV := KeyHigh;
            KeyAltV := '';
            KbdLayOn := False; KbdLayName := 'US'; KbdLayCp := 437; KbdLayId := 103;
            KbdDeadN := 0;
          End
          Else
          Begin
            KeyLowV[0] := Chr(88); KeyHighV[0] := Chr(88); KeyAltV[0] := Chr(88);
            For I := 0 To 87 Do
            Begin
              KeyLowV[I + 1] := Chr(Mem[0:V + I]);
              KeyHighV[I + 1] := Chr(Mem[0:V + 88 + I]);
              KeyAltV[I + 1] := Chr(Mem[0:V + 176 + I]);
              KeyFlg[I] := Mem[0:V + 264 + I];
            End;
            KbdDeadN := MemL[0:V + 352];
            If (KbdDeadN < 0) Or (KbdDeadN > 256) Then KbdDeadN := 0;
            For I := 0 To KbdDeadN * 3 - 1 Do KbdDeadT[I] := Mem[0:V + 380 + I];
            KbdLayCp := MemL[0:V + 356];
            KbdLayId := MemL[0:V + 360];
            KbdLayName := Copy(PStr(V + 364), 1, 15);
            KbdLayOn := True;
          End;
          asm
            popfd
          end;
          R := 1;
        End;
    7 : Begin
          If V <> 0 Then
          Begin
            PutPStr(V, KbdLayName, 16);
            MemL[0:V + 16] := KbdLayCp;
            MemL[0:V + 20] := KbdLayId;
          End;
          R := Ord(KbdLayOn);
        End;
    8 : If (V > 0) And ((V < 58) Or ((V = $56) And KbdLayOn)) Then
        Begin
          If KbdLayOn Then R := Ord(KeyLowV[V + 1])
          Else
          Begin
            R := Ord(KeyLowV[V + 1]);
            If R = Ord('X') Then R := 0;
          End;
        End;
    { 9 : cadence de repetition (MODE CON RATE= DELAY=, KBD_SETTYPAMATICRATE)
          V = delai (0 a 3 : 250 a 1000 ms) Shl 8 + code de cadence du 8042
          (0 : 30 car./s a 31 : 2 car./s) ; -1 : lire ; rend la valeur }
    9 : Begin
          If V >= 0 Then
          Begin
            KbdTypematic := ((V Shr 8) And 3) Shl 8 Or (V And 31);
            If Port[$64] <> $FF Then
            Begin
              I := 0;
              While ((Port[$64] And 2) <> 0) And (I < 100000) Do Inc(I);
              Port[$60] := $F3;
              I := 0;
              While ((Port[$64] And 2) <> 0) And (I < 100000) Do Inc(I);
              Port[$60] := (((KbdTypematic Shr 8) And 3) Shl 5) Or (KbdTypematic And 31);
            End;
          End;
          R := KbdTypematic;
        End;
  End;
  KrnKbdCtl := R;
End;


{ ==================================================================== }
{ Partie 6c - Imprimante (ports paralleles) et moniteurs               }
{ ==================================================================== }

{ Les ecritures sur PRN et LPT1 a LPT3 vont au port parallele (adresses
  du BIOS en 0408h) ; avec des moniteurs (MONCALLS.DLL), elles passent
  d'abord par la chaine de moniteurs, par paquets de 64 octets au plus.
  KrnMonIo sert les chaines de KBD$, MOUSE$ et LPT1 a LPT3. }

Const
  PrnMQSize = 32;
  PrnPkMax  = 64;

Var
  PrnMonOn  : Array[0..2] Of Boolean;
  PrnMonPid : Array[0..2] Of LongInt;
  PrnMLpt, PrnMLen : Array[0..PrnMQSize - 1] Of LongInt;
  PrnMData  : Array[0..PrnMQSize * PrnPkMax - 1] Of Byte;
  PrnMHead, PrnMTail : LongInt;

{ MODE COMn : adresse du port COMn (zone du BIOS, 0 : absent) }
Function ComBase(K : LongInt) : LongInt;
Begin
  ComBase := 0;
  If (K >= 0) And (K <= 3) Then ComBase := MemW[0:$400 + K * 2];
End;

{ Programmer l'UART du port K d'apres la table de MODE : diviseur
  115200 / bauds, registre de ligne (bits de donnees, d'arret, parite) }
Procedure ComProgram(K : LongInt);
Var B, D, L : LongInt;
Begin
  B := ComBase(K);
  If (B = 0) Or (ComBaud[K] <= 0) Then Exit;
  D := 115200 Div ComBaud[K];
  If D < 1 Then D := 1;
  L := (ComData[K] - 5) And 3;
  If ComStop[K] > 10 Then L := L Or 4;
  Case ComPar[K] Of
    'O' : L := L Or $08;
    'E' : L := L Or $18;
    'M' : L := L Or $28;
    'S' : L := L Or $38;
  End;
  Port[B + 3] := $80 Or L;               { DLAB : diviseur }
  Port[B + 0] := D And $FF;
  Port[B + 1] := (D Shr 8) And $FF;
  Port[B + 3] := L;
End;

{ Envoyer N octets au port serie K (MODE LPTn=COMm) ; RETRY=R : un port
  occupe est considere comme pret ; rend le nombre d'octets envoyes }
Function ComOut(K, Buf, N : LongInt) : LongInt;
Var B, I, T, Lim : LongInt;
Begin
  B := ComBase(K);
  If B = 0 Then
  Begin
    ComOut := -1;
    Exit;
  End;
  Lim := 200000;
  If ComRetry[K] In ['B', 'E', 'P'] Then Lim := 2000000;
  For I := 0 To N - 1 Do
  Begin
    T := 0;
    While ((Port[B + 5] And $20) = 0) And (T < Lim) Do Inc(T);
    If (T >= Lim) And (ComRetry[K] <> 'R') Then
    Begin
      ComOut := I;
      Exit;
    End;
    Port[B] := Mem[0:Buf + I];
  End;
  ComOut := N;
End;

Function LptBase(Lpt : LongInt) : LongInt;
Begin
  LptBase := 0;
  If (Lpt >= 0) And (Lpt <= 2) Then LptBase := MemW[0:$408 + Lpt * 2];
End;

{ Envoyer N octets au port parallele ; rend le nombre d'octets envoyes
  (-1 : pas de port) }
Function PrnOut(Lpt, Buf, N : LongInt) : LongInt;
Var B, I, T, Lim : LongInt;
Begin
  B := LptBase(Lpt);
  If B = 0 Then
  Begin
    PrnOut := -1;
    Exit;
  End;
  { MODE LPTn RETRY= : B, E, P attendent plus longtemps ; R fait comme
    si l'imprimante occupee etait prete (rend N) }
  Lim := 500000;
  If LptRetry[Lpt] In ['B', 'E', 'P'] Then Lim := 5000000;
  I := 0;
  While I < N Do
  Begin
    T := 0;
    While ((Port[B + 1] And $80) = 0) And (T < Lim) Do Inc(T);   { occupee }
    If T >= Lim Then
    Begin
      If LptRetry[Lpt] = 'R' Then PrnOut := N Else PrnOut := I;
      Exit;
    End;
    Port[B] := Mem[0:Buf + I];
    Port[B + 2] := $0D;                   { impulsion STROBE }
    Port[B + 2] := $0C;
    Inc(I);
  End;
  PrnOut := N;
End;

{ Ecriture sur l'imprimante Lpt : rend le nombre d'octets acceptes }
Function PrnWrite(Lpt, Buf, N : LongInt) : LongInt;
Var Done, C, Nx : LongInt;
Begin
  If PrnMonOn[Lpt] Then
  Begin
    Done := 0;
    While Done < N Do
    Begin
      Nx := (PrnMTail + 1) Mod PrnMQSize;
      If Nx = PrnMHead Then
      Begin
        PrnWrite := Done;
        Exit;
      End;
      C := N - Done;
      If C > PrnPkMax Then C := PrnPkMax;
      MoveMem(Buf + Done, LongInt(@PrnMData) + PrnMTail * PrnPkMax, C);
      PrnMLpt[PrnMTail] := Lpt;
      PrnMLen[PrnMTail] := C;
      PrnMTail := Nx;
      Done := Done + C;
    End;
    PrnWrite := Done;
  End
  Else If LptRedir[Lpt] > 0 Then
    PrnWrite := ComOut(LptRedir[Lpt] - 1, Buf, N)    { MODE LPTn=COMm }
  Else
    PrnWrite := PrnOut(Lpt, Buf, N);
End;

Function ProcAlive(Pid : LongInt) : Boolean;
Var I : LongInt; R : Boolean;
Begin
  R := Pid = 1;
  For I := 0 To MaxProcs - 1 Do
    If Procs[I].Running And (Procs[I].Serial = Pid) Then R := True;
  ProcAlive := R;
End;

Function MonPid : LongInt;
Begin
  If CurProc >= 0 Then MonPid := Procs[CurProc].Serial Else MonPid := 1;
End;

{ Arreter la surveillance du peripherique Dev : les paquets en attente
  sont rendus au peripherique }
Procedure MonStop(Dev : LongInt);
Var D : Boolean; L : LongInt;
Begin
  asm
    cli
  end;
  If Dev = 0 Then
  Begin
    While MonKHead <> MonKTail Do
    Begin
      D := KbdPushRaw(MonKV[MonKHead], MonKX[MonKHead], MonKT[MonKHead]);
      MonKHead := (MonKHead + 1) And 63;
    End;
    KbdMonOn := False;
  End
  Else If Dev = 1 Then
  Begin
    While MouMHead <> MouMTail Do
    Begin
      D := MouPush(MouMDx[MouMHead], MouMDy[MouMHead], MouMBtn[MouMHead], MouMTime[MouMHead]);
      MouMHead := (MouMHead + 1) Mod MouQSize;
    End;
    MouMonOn := False;
  End
  Else If (Dev >= 2) And (Dev <= 4) Then
    PrnMonOn[Dev - 2] := False;
  asm
    sti
  end;
  If (Dev >= 2) And (Dev <= 4) Then
    While PrnMHead <> PrnMTail Do
    Begin
      L := PrnOut(PrnMLpt[PrnMHead], LongInt(@PrnMData) + PrnMHead * PrnPkMax, PrnMLen[PrnMHead]);
      PrnMHead := (PrnMHead + 1) Mod PrnMQSize;
    End;
End;

{ KrnMonIo(Dev, Op, P) : chaines de moniteurs (MONCALLS.DLL).
  Dev : 0 KBD$, 1 MOUSE$, 2 a 4 LPT1 a LPT3.
  Op 0 : surveillance activee (P <> 0) ou arretee (P = 0 ; paquets en
         attente rendus au peripherique) ; rend l'ancien etat (1/0).
  Op 1 : paquet suivant pour la chaine dans P ; rend 1, ou 0 si aucun.
  Op 2 : rendre le paquet P au peripherique (fin de la chaine) ; rend 1,
         ou 0 si le peripherique ne peut le prendre.
  Op 3 : nombre de paquets en attente pour la chaine.
  Op 4 : le processus P est-il actif ? (1/0)
  Op 5 : adresse du port de LPTn (0 : absent) ; souris presente pour
         MOUSE$.
  Paquets : clavier P^ = touche ((code shl 8) or caractere), etat et
  indicateurs (KbdPushX), heure ; souris P^ = dx, dy, boutons, heure ;
  imprimante P^ = longueur puis octets (64 au plus). }
Function KrnMonIo(Dev, Op, P : LongInt) : LongInt;
Var R, L : LongInt; On : Boolean;
Begin
  R := 0;
  Case Op Of
    0 : Begin
          On := P <> 0;
          If Dev = 0 Then
          Begin
            If KbdMonOn Then R := 1;
            If On And Not KbdMonOn Then
            Begin
              MonKHead := 0; MonKTail := 0;
              KbdMonPid := MonPid;
              KbdMonOn := True;
            End
            Else If (Not On) And KbdMonOn Then MonStop(0);
          End
          Else If Dev = 1 Then
          Begin
            If MouMonOn Then R := 1;
            If On And Not MouMonOn Then
            Begin
              MouMHead := 0; MouMTail := 0;
              MouMonPid := MonPid;
              MouMonOn := True;
            End
            Else If (Not On) And MouMonOn Then MonStop(1);
          End
          Else If (Dev >= 2) And (Dev <= 4) Then
          Begin
            If PrnMonOn[Dev - 2] Then R := 1;
            If On And Not PrnMonOn[Dev - 2] Then
            Begin
              PrnMonPid[Dev - 2] := MonPid;
              PrnMonOn[Dev - 2] := True;
            End
            Else If (Not On) And PrnMonOn[Dev - 2] Then MonStop(Dev);
          End;
        End;
    1 : If Dev = 0 Then
        Begin
          If MonKHead <> MonKTail Then
          Begin
            MemL[0:P] := MonKV[MonKHead];
            MemL[0:P + 4] := MonKX[MonKHead];
            MemL[0:P + 8] := MonKT[MonKHead];
            MonKHead := (MonKHead + 1) And 63;
            R := 1;
          End;
        End
        Else If Dev = 1 Then
        Begin
          If MouMHead <> MouMTail Then
          Begin
            MemL[0:P] := MouMDx[MouMHead];
            MemL[0:P + 4] := MouMDy[MouMHead];
            MemL[0:P + 8] := MouMBtn[MouMHead];
            MemL[0:P + 12] := MouMTime[MouMHead];
            MouMHead := (MouMHead + 1) Mod MouQSize;
            R := 1;
          End;
        End
        Else If (Dev >= 2) And (Dev <= 4) Then
        Begin
          If (PrnMHead <> PrnMTail) And (PrnMLpt[PrnMHead] = Dev - 2) Then
          Begin
            L := PrnMLen[PrnMHead];
            MemL[0:P] := L;
            MoveMem(LongInt(@PrnMData) + PrnMHead * PrnPkMax, P + 4, L);
            PrnMHead := (PrnMHead + 1) Mod PrnMQSize;
            R := 1;
          End;
        End;
    2 : If Dev = 0 Then
        Begin
          If KbdPushRaw(MemL[0:P], MemL[0:P + 4], MemL[0:P + 8]) Then R := 1;
        End
        Else If Dev = 1 Then
        Begin
          { une souris rendue par un programme (Serveur Bureau a distance) :
            OS/2-0 en a une meme sans souris PS/2 (machine virtuelle sans
            8042 : AWS EC2) }
          MouVirt := True;
          If MouPush(MemL[0:P], MemL[0:P + 4], MemL[0:P + 8], MemL[0:P + 12]) Then R := 1;
        End
        Else If (Dev >= 2) And (Dev <= 4) Then
        Begin
          L := MemL[0:P];
          If (L >= 0) And (L <= 256) Then
            If PrnOut(Dev - 2, P + 4, L) = L Then R := 1;
        End;
    3 : If Dev = 0 Then R := (MonKTail - MonKHead + 64) And 63
        Else If Dev = 1 Then R := (MouMTail - MouMHead + MouQSize) Mod MouQSize
        Else If (Dev >= 2) And (Dev <= 4) Then
          If (PrnMHead <> PrnMTail) And (PrnMLpt[PrnMHead] = Dev - 2) Then R := 1;
    4 : If ProcAlive(P) Then R := 1;
    5 : If Dev = 1 Then
        Begin
          If MouOk Then R := 1;
        End
        Else If Dev = 0 Then R := 1
        Else R := LptBase(Dev - 2);
  End;
  KrnMonIo := R;
End;

{ Fin d'un processus : ses chaines de moniteurs sont arretees }
Procedure MonProcessExit(Pid : LongInt);
Var I : LongInt;
Begin
  If KbdMonOn And (KbdMonPid = Pid) Then MonStop(0);
  If MouMonOn And (MouMonPid = Pid) Then MonStop(1);
  For I := 0 To 2 Do
    If PrnMonOn[I] And (PrnMonPid[I] = Pid) Then MonStop(I + 2);
End;

{ ==================================================================== }
{ Partie 7 - Memoire : tas du noyau et memoire physique                }
{ ==================================================================== }
{ Le tas est une suite de blocs : en-tete de 16 octets
    +0 signature (utilise / libre)  +4 taille totale du bloc
    +8 processus proprietaire        +12 reserve                       }

Procedure HeapInit(Start, Stop : LongInt);
Begin
  HeapStart := (Start + 15) And Not 15;
  HeapEnd := Stop And Not 15;
  MemL[0:HeapStart] := HeapMagicFree;
  MemL[0:HeapStart + 4] := HeapEnd - HeapStart;
  MemL[0:HeapStart + 8] := -1;
End;

Function KAlloc(Size : LongInt) : LongInt;
Var P, BS, Need : LongInt;
Begin
  KAlloc := 0;
  If Size <= 0 Then Size := 1;
  Need := ((Size + 15) And Not 15) + 16;
  P := HeapStart;
  While P < HeapEnd Do
  Begin
    BS := MemL[0:P + 4];
    If BS <= 0 Then Exit;   { tas corrompu }
    If (MemL[0:P] = HeapMagicFree) Then
    Begin
      { fusionner les blocs libres suivants }
      While (P + BS < HeapEnd) And (MemL[0:P + BS] = HeapMagicFree) Do
      Begin
        BS := BS + MemL[0:P + BS + 4];
        MemL[0:P + 4] := BS;
      End;
      If BS >= Need Then
      Begin
        If BS - Need >= 32 Then
        Begin
          MemL[0:P + Need] := HeapMagicFree;
          MemL[0:P + Need + 4] := BS - Need;
          MemL[0:P + 4] := Need;
        End;
        MemL[0:P] := HeapMagicUsed;
        MemL[0:P + 8] := -1;          { proprietaire : noyau (voir HeapAlloc) }
        KAlloc := P + 16;
        Exit;
      End;
    End;
    P := P + BS;
  End;
End;

Procedure PFree(Base : LongInt); Forward;
Function PAlloc(Size : LongInt) : LongInt; Forward;

Var
  FBufs : Array[0..15] Of LongInt;   { tampons de FileAlloc (memoire physique) }

Procedure KFree(A : LongInt);
Var I : LongInt;
Begin
  { gros tampon en memoire physique (FileAlloc) }
  If A >= PhysProcBase Then
  Begin
    For I := 0 To 15 Do
      If FBufs[I] = A Then
      Begin
        FBufs[I] := 0;
        PFree(A);
      End;
    Exit;
  End;
  If (A < HeapStart + 16) Or (A >= HeapEnd) Then Exit;
  If MemL[0:A - 16] <> HeapMagicUsed Then Exit;
  MemL[0:A - 16] := HeapMagicFree;
End;

Function KBlockSize(A : LongInt) : LongInt;
Begin
  If (A >= HeapStart + 16) And (A < HeapEnd) And (MemL[0:A - 16] = HeapMagicUsed) Then
    KBlockSize := MemL[0:A - 12] - 16
  Else
    KBlockSize := -1;
End;

Var
  KUse : Array[0..MaxProcs - 1] Of LongInt;   { octets du tas du noyau pris par chaque processus (HeapAlloc) }

{ Liberer tous les blocs d'un processus termine }
Procedure KFreeOwner(Pid : LongInt);
Var P, BS : LongInt;
Begin
  If (Pid >= 0) And (Pid < MaxProcs) Then KUse[Pid] := 0;
  P := HeapStart;
  While P < HeapEnd Do
  Begin
    BS := MemL[0:P + 4];
    If BS <= 0 Then Exit;
    If (MemL[0:P] = HeapMagicUsed) And (MemL[0:P + 8] = Pid) Then
      MemL[0:P] := HeapMagicFree;
    P := P + BS;
  End;
End;

Function HeapFreeBytes : LongInt;
Var P, BS, T : LongInt;
Begin
  T := 0;
  P := HeapStart;
  While P < HeapEnd Do
  Begin
    BS := MemL[0:P + 4];
    If BS <= 0 Then Break;
    If MemL[0:P] = HeapMagicFree Then T := T + BS;
    P := P + BS;
  End;
  HeapFreeBytes := T;
End;

{ ==================================================================== }
{ Partie 8 - Pagination                                                }
{ ==================================================================== }
{ Le repertoire de pages projette les 4 Go a l'identique par pages de
  4 Mo (PSE), sauf l'entree 1 (00400000h-007FFFFFh) qui designe la table
  de pages du processus courant. }

Procedure InitPaging;
Var I : LongInt;
Begin
  PageDir := KAlloc(8192);
  PageDir := (PageDir + 4095) And Not 4095;
  For I := 0 To 1023 Do
    MemL[0:PageDir + I * 4] := (I Shl 22) Or $87;     { present, R/W, utilisateur (DPMI), 4 Mo }
  MemL[0:PageDir + 4] := 0;                           { fenetre vide }
  asm
    mov eax,cr4
    or eax,10h
    mov cr4,eax
    mov eax,PageDir
    mov cr3,eax
    mov eax,cr0
    or eax,80000020h
    mov cr0,eax
  end;
  { CR0.NE (bit 5) : une exception x87 non masquee arrive en TRAP 0010
    (#MF), comme sous VirtualBox et VMware (VT-x l'impose) ; sans lui,
    QEMU la changeait en IRQ 13 ignoree et les essais ne voyaient rien }
  PagingOn := True;
End;

Procedure FlushTlb;
Begin
  asm
    mov eax,cr3
    mov cr3,eax
  end;
End;

{ Installer la fenetre du processus Pid (ou aucune si Pid < 0) }
Procedure MapWindow(Pid : LongInt);
Var A : LongInt;
Begin
  If (Pid >= 0) And Procs[Pid].Used And (Procs[Pid].PageTable <> 0) Then
    MemL[0:PageDir + 4] := Procs[Pid].PageTable Or $07
  Else
    MemL[0:PageDir + 4] := 0;
  FlushTlb;
  { point d'arret materiel d'un programme debogue (code partage des DLL,
    ou INT 3 tuerait les autres processus) : DR0 et DR7 seulement pendant
    que ce processus s'execute }
  If (Pid >= 0) And Procs[Pid].Used And (Procs[Pid].DbgHw <> 0) Then
  Begin
    A := Procs[Pid].DbgHw;
    asm
      mov eax,A
      db 0Fh,23h,0C0h
      mov eax,1
      db 0Fh,23h,0F8h
    end;
    DrOn := True;
  End
  Else If DrOn Then
  Begin
    asm
      xor eax,eax
      db 0Fh,23h,0F8h
    end;
    DrOn := False;
  End;
End;

{ Construire la table de pages d'un processus dans le bloc Alloc (8 Ko) :
  la fenetre virtuelle 00400000h + i*4 Ko -> PhysBase + i*4 Ko }
Function BuildPageTableAt(Alloc, PhysBase, PhysSize : LongInt) : LongInt;
Var T, I, NPages : LongInt;
Begin
  BuildPageTableAt := 0;
  If Alloc = 0 Then Exit;
  T := (Alloc + 4095) And Not 4095;
  NPages := PhysSize Div 4096;
  For I := 0 To 1023 Do
    If I < NPages Then MemL[0:T + I * 4] := (PhysBase + I * 4096) Or $03
    Else MemL[0:T + I * 4] := 0;
  BuildPageTableAt := T;
End;

{ Bloc de la table de pages d'un processus : une page de memoire physique
  au-dela de 16 Mo (PAlloc rend des pages alignees), sinon 8 Ko du tas du
  noyau. Le tas du noyau (moins de 1 Mo de libre) est partage par tout le
  systeme : quand quelques programmes l'avaient rempli, KAlloc(8192)
  rendait 0, la table n'etait pas construite et le programme demarrait
  sans fenetre (SYS3175 TRAP 000E a sa premiere instruction, CR2 = EIP). }
Function PtNew : LongInt;
Var A : LongInt;
Begin
  A := PAlloc(4096);
  If A = 0 Then A := KAlloc(8192);
  PtNew := A;
End;

Procedure PtFree(A : LongInt);
Begin
  If A = 0 Then Exit;
  If A >= PhysProcBase Then PFree(A) Else KFree(A);
End;

{ ==================================================================== }
{ Partie 9 - Pilote ATAPI (CD-ROM IDE, mode PIO, sans interruption)    }
{ ==================================================================== }

Const
  CacheSlots = 16;

  CdRaMax    = 16;          { secteurs lus d'avance (32 Ko) par CdSector }

Var
  CacheLba  : Array[0..CacheSlots - 1] Of LongInt;
  CacheData : Array[0..CacheSlots - 1] Of LongInt;   { 2 Ko chacun }
  CacheNext : LongInt;
  CdRaBuf   : LongInt;       { tampon de lecture anticipee (CdRaMax secteurs) }
  CdRaLba   : LongInt;       { premier secteur du tampon }
  CdRaCnt   : LongInt;       { secteurs valides du tampon (0 : vide) }

{ ==================================================================== }
{ Pilote AHCI (SATA) : CD-ROM ATAPI et disques ATA                      }
{ ==================================================================== }
{ VirtualBox branche souvent le disque et le lecteur de CD-ROM sur un
  controleur SATA AHCI (classe PCI 01h, sous-classe 06h) et non sur
  l'IDE. Un peripherique AHCI est designe par Base = AhciTag + port
  (aucun port IDE ne depasse FFFFh) : HdIOx, AtaReadSector et la table
  Disks servent ainsi aux deux. Transferts par DMA (une table de
  commande, une entree PRDT) dans un tampon du noyau (memoire basse,
  projetee a l'identique), recopie ensuite a l'adresse demandee. }

Const
  AhciTag    = $10000;
  AhciMaxP   = 32;
  AhciBufLen = 65536;                 { 128 secteurs de 512 octets }

Var
  AhciAbar    : LongInt;              { registres du controleur (0 : absent) }
  AhciScanned : Boolean;
  AhciKind    : Array[0..AhciMaxP - 1] Of LongInt;   { 0 rien, 1 disque ATA, 2 ATAPI }
  AhciMem     : Array[0..AhciMaxP - 1] Of LongInt;   { liste de commandes, FIS recus, table }
  AhciBuf     : LongInt;              { tampon DMA }

Function PciRead(Bus, Dev, Fn, Reg : LongInt) : LongInt;
Var A, V : LongInt;
Begin
  A := LongInt($80000000) Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8) Or (Reg And $FC);
  asm
    mov eax,A
    mov dx,0CF8h
    out dx,eax
    mov dx,0CFCh
    in eax,dx
    mov V,eax
  end;
  PciRead := V;
End;

Procedure PciWrite(Bus, Dev, Fn, Reg, Val : LongInt);
Var A : LongInt;
Begin
  A := LongInt($80000000) Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8) Or (Reg And $FC);
  asm
    mov eax,A
    mov dx,0CF8h
    out dx,eax
    mov eax,Val
    mov dx,0CFCh
    out dx,eax
  end;
End;

Function AhciPort(P : LongInt) : LongInt;
Begin
  AhciPort := AhciAbar + $100 + P * $80;
End;

{ Arreter le moteur de commandes du port (ST puis FRE) }
Procedure AhciStop(P : LongInt);
Var R, N : LongInt;
Begin
  R := AhciPort(P);
  MemL[0:R + $18] := MemL[0:R + $18] And Not 1;
  N := 0;
  While ((MemL[0:R + $18] And $8000) <> 0) And (N < 1000000) Do Inc(N);
  MemL[0:R + $18] := MemL[0:R + $18] And Not $10;
  N := 0;
  While ((MemL[0:R + $18] And $4000) <> 0) And (N < 1000000) Do Inc(N);
End;

{ Preparer le port : liste de commandes (1 Ko), FIS recus (256 o),
  table de commande (128 o d'en-tete + 1 entree PRDT), puis demarrer }
Function AhciStart(P : LongInt) : Boolean;
Var R, M, I : LongInt;
Begin
  AhciStart := False;
  R := AhciPort(P);
  If AhciMem[P] = 0 Then
  Begin
    M := KAlloc(4096);
    If M = 0 Then Exit;
    M := (M + 1023) And Not 1023;
    For I := 0 To 2047 Do Mem[0:M + I] := 0;
    AhciMem[P] := M;
  End;
  M := AhciMem[P];
  AhciStop(P);
  MemL[0:R] := M; MemL[0:R + 4] := 0;                 { CLB }
  MemL[0:R + 8] := M + 1024; MemL[0:R + 12] := 0;     { FB }
  MemL[0:R + $30] := LongInt($FFFFFFFF);              { SERR }
  MemL[0:R + $10] := LongInt($FFFFFFFF);              { IS }
  MemL[0:R + $14] := 0;                               { pas d'interruption }
  MemL[0:R + $18] := MemL[0:R + $18] Or $10;          { FRE }
  MemL[0:R + $18] := MemL[0:R + $18] Or 1;            { ST }
  AhciStart := True;
End;

{ Commande sur le port P, emplacement 0 : FIS H2D (Cmd, Lba, Count,
  Feat), paquet ATAPI facultatif (Pkt : 12 octets), Len octets en DMA
  vers ou depuis AhciBuf. Vrai si la commande aboutit sans erreur. }
Function AhciCmd(P, Cmd, Lba, Count, Feat, Pkt, Len : LongInt; Wr : Boolean) : Boolean;
Var R, M, T, H, N, I, Fl, T0 : LongInt; Ok, Restarted : Boolean;
Begin
  AhciCmd := False;
  If (AhciAbar = 0) Or (AhciMem[P] = 0) Then Exit;
  R := AhciPort(P);
  M := AhciMem[P];
  T := M + 1280;                                      { table de commande (128 o) }
  { attendre que le peripherique soit libre }
  N := 0;
  While ((MemL[0:R + $20] And $88) <> 0) And (N < 2000000) Do Inc(N);
  If (MemL[0:R + $20] And $88) <> 0 Then Exit;
  For I := 0 To 255 Do Mem[0:T + I] := 0;
  { FIS H2D }
  Mem[0:T] := $27; Mem[0:T + 1] := $80; Mem[0:T + 2] := Cmd; Mem[0:T + 3] := Feat And $FF;
  Mem[0:T + 4] := Lba And $FF; Mem[0:T + 5] := (Lba Shr 8) And $FF; Mem[0:T + 6] := (Lba Shr 16) And $FF;
  Mem[0:T + 7] := $40;
  Mem[0:T + 8] := (Lba Shr 24) And $FF;
  Mem[0:T + 12] := Count And $FF; Mem[0:T + 13] := (Count Shr 8) And $FF;
  If Pkt <> 0 Then
    For I := 0 To 11 Do Mem[0:T + $40 + I] := Mem[0:Pkt + I];
  { une entree PRDT }
  If Len > 0 Then
  Begin
    MemL[0:T + $80] := AhciBuf; MemL[0:T + $84] := 0;
    MemL[0:T + $8C] := Len - 1;
  End;
  { en-tete de commande 0 : 5 doubles mots de FIS, A (ATAPI), W (ecriture) }
  Fl := 5;
  If Pkt <> 0 Then Fl := Fl Or $20;
  If Wr Then Fl := Fl Or $40;
  If Len > 0 Then Fl := Fl Or $10000;
  H := M;
  MemL[0:H] := Fl; MemL[0:H + 4] := 0; MemL[0:H + 8] := T; MemL[0:H + 12] := 0;
  MemL[0:R + $10] := LongInt($FFFFFFFF);
  MemL[0:R + $38] := 1;                               { CI : emplacement 0 }
  Ok := True;
  N := 0;
  T0 := Ticks;
  While (MemL[0:R + $38] And 1) <> 0 Do
  Begin
    If (MemL[0:R + $10] And $40000000) <> 0 Then      { TFES : erreur de fichier de taches }
    Begin
      Ok := False;
      Break;
    End;
    Inc(N);
    { delai : 30 s a la minuterie (un FLUSH CACHE peut durer plusieurs
      secondes, voir HdWaitMs) ; 20 millions de lectures si la minuterie
      n'avance pas }
    If ((Ticks - T0) > 3000) Or ((N > 20000000) And (Ticks = T0)) Then
    Begin
      Ok := False;
      Break;
    End;
  End;
  If (MemL[0:R + $20] And 1) <> 0 Then Ok := False;
  If Not Ok Then
  Begin
    { relancer le port apres une erreur }
    AhciStop(P);
    MemL[0:R + $30] := LongInt($FFFFFFFF);
    Restarted := AhciStart(P);
  End;
  AhciCmd := Ok;
End;

{ Chercher le controleur AHCI et ses peripheriques (une seule fois) }
Procedure AhciScan;
Var Bus, Dev, Fn, V, Cls, P, Pi, R, Sig, Nf : LongInt;
Begin
  If AhciScanned Then Exit;
  AhciScanned := True;
  AhciAbar := 0;
  For P := 0 To AhciMaxP - 1 Do
  Begin
    AhciKind[P] := 0; AhciMem[P] := 0;
  End;
  For Bus := 0 To 7 Do
    For Dev := 0 To 31 Do
    Begin
      Nf := 1;
      V := PciRead(Bus, Dev, 0, 0);
      If (V And $FFFF) <> $FFFF Then
      Begin
        If (PciRead(Bus, Dev, 0, $0C) And $00800000) <> 0 Then Nf := 8;
        For Fn := 0 To Nf - 1 Do
          If (AhciAbar = 0) And ((PciRead(Bus, Dev, Fn, 0) And $FFFF) <> $FFFF) Then
          Begin
            Cls := (PciRead(Bus, Dev, Fn, 8) Shr 8) And $FFFFFF;
            If Cls = $010601 Then
            Begin
              AhciAbar := PciRead(Bus, Dev, Fn, $24) And Not $F;
              { memoire et maitre du bus (DMA) }
              PciWrite(Bus, Dev, Fn, 4, PciRead(Bus, Dev, Fn, 4) Or 6);
              KLog('Controleur SATA AHCI : PCI ' + IntStr(Bus) + ':' + IntStr(Dev) + '.' + IntStr(Fn) +
                   ', registres en ' + HexStr(AhciAbar, 8) + 'h.');
            End;
          End;
      End;
    End;
  If AhciAbar = 0 Then Exit;
  AhciBuf := KAlloc(AhciBufLen + 4096);
  If AhciBuf = 0 Then
  Begin
    AhciAbar := 0;
    Exit;
  End;
  AhciBuf := (AhciBuf + 4095) And Not 4095;
  MemL[0:AhciAbar + 4] := MemL[0:AhciAbar + 4] Or LongInt($80000000);   { GHC.AE }
  Pi := MemL[0:AhciAbar + $0C];
  For P := 0 To AhciMaxP - 1 Do
    If (Pi And (1 Shl P)) <> 0 Then
    Begin
      R := AhciPort(P);
      If (MemL[0:R + $28] And $0F) = 3 Then            { SSTS.DET : peripherique present }
      Begin
        Sig := MemL[0:R + $24];
        If Sig = LongInt($EB140101) Then AhciKind[P] := 2
        Else If Sig = $00000101 Then AhciKind[P] := 1;
        If (AhciKind[P] <> 0) And Not AhciStart(P) Then AhciKind[P] := 0;
      End;
    End;
End;

{ Premier lecteur ATAPI du controleur AHCI (-1 : aucun) }
Function AhciCdPort : LongInt;
Var P, R : LongInt;
Begin
  AhciScan;
  R := -1;
  For P := AhciMaxP - 1 DownTo 0 Do
    If AhciKind[P] = 2 Then R := P;
  AhciCdPort := R;
End;

{ Lire N secteurs consecutifs de 2048 octets (N <= 16 : 32 Ko, dans
  AhciBuf) d'un lecteur ATAPI AHCI, en une commande }
Function AhciAtapiRead(P, Lba, N, Dst : LongInt) : Boolean;
Var Pk : Array[0..11] Of Byte; Tries : LongInt; Ok : Boolean;
Begin
  Ok := False;
  If (N < 1) Or (N * 2048 > AhciBufLen) Then
  Begin
    AhciAtapiRead := False;
    Exit;
  End;
  For Tries := 1 To 3 Do
    If Not Ok Then
    Begin
      Pk[0] := $28; Pk[1] := 0;
      Pk[2] := (Lba Shr 24) And $FF; Pk[3] := (Lba Shr 16) And $FF;
      Pk[4] := (Lba Shr 8) And $FF; Pk[5] := Lba And $FF;
      Pk[6] := 0; Pk[7] := (N Shr 8) And $FF; Pk[8] := N And $FF; Pk[9] := 0; Pk[10] := 0; Pk[11] := 0;
      { PACKET (A0h), DMA (caracteristique 1) ; N * 2048 octets }
      Ok := AhciCmd(P, $A0, ((N * 2048) And $FFFF) Shl 8, 0, 1, LongInt(@Pk), N * 2048, False);
    End;
  If Ok Then MoveMem(AhciBuf, Dst, N * 2048);
  AhciAtapiRead := Ok;
End;

{ IDENTIFY DEVICE d'un disque AHCI : secteurs adressables (LBA 28 bits,
  ou 48 bits) ; les 512 octets d'IDENTIFY sont recopies en Dst }
Function AhciIdentify(P, Dst : LongInt; Var Sectors : LongInt) : Boolean;
Var S48 : LongInt; Ok : Boolean;
Begin
  Sectors := 0;
  Ok := AhciCmd(P, $EC, 0, 0, 0, 0, 512, False);
  If Ok Then
  Begin
    MoveMem(AhciBuf, Dst, 512);
    Sectors := MemW[0:AhciBuf + 120] Or (MemW[0:AhciBuf + 122] Shl 16);
    S48 := MemL[0:AhciBuf + 200];
    If (MemL[0:AhciBuf + 204] = 0) And (S48 > Sectors) Then Sectors := S48;
    Ok := Sectors > 0;
  End;
  AhciIdentify := Ok;
End;

{ Ports AHCI ecrits depuis le dernier FLUSH CACHE (un bit par port) et
  heure de la derniere ecriture : le vidage est differe comme pour l'IDE
  (voir HdFlushAll) }
Var
  AhciDirty, AhciLastWr : LongInt;

{ Lire ou ecrire N secteurs (1 a 128) d'un disque AHCI }
Function AhciIO(P, Lba, N, Addr : LongInt; Wr : Boolean) : Boolean;
Var Ok : Boolean; Tries : LongInt;
Begin
  Ok := False;
  If (N < 1) Or (N > 128) Then
  Begin
    AhciIO := False;
    Exit;
  End;
  If Wr Then MoveMem(Addr, AhciBuf, N * 512);
  For Tries := 1 To 3 Do
    If Not Ok Then
    Begin
      { READ DMA EXT (25h) ou WRITE DMA EXT (35h) }
      If Wr Then Ok := AhciCmd(P, $35, Lba, N, 0, 0, N * 512, True)
      Else Ok := AhciCmd(P, $25, Lba, N, 0, 0, N * 512, False);
    End;
  If Ok And Wr Then
  Begin
    { FLUSH CACHE EXT differe (HdFlushIdle) }
    AhciDirty := AhciDirty Or (LongInt(1) Shl (P And 31));
    AhciLastWr := Ticks;
  End;
  If Ok And Not Wr Then MoveMem(AhciBuf, Addr, N * 512);
  AhciIO := Ok;
End;

{ Attendre que BSY retombe ; rend le registre d'etat ou -1 }
Function AtaWaitBusy : LongInt;
Var N, St : LongInt;
Begin
  N := 0;
  Repeat
    St := Port[AtaBase + 7];
    If (St And $80) = 0 Then
    Begin
      AtaWaitBusy := St;
      Exit;
    End;
    Inc(N);
  Until N > 2000000;
  AtaWaitBusy := -1;
End;

Procedure AtaDelay;
Var I, X : LongInt;
Begin
  For I := 1 To 4 Do X := Port[AtaCtrl];
End;

Procedure AtaSelect;
Begin
  If (AtaBase = 0) Or (AtaBase >= AhciTag) Then Exit;   { lecteur AHCI : rien a selectionner }
  If AtaSlave Then Port[AtaBase + 6] := $B0 Else Port[AtaBase + 6] := $A0;
  AtaDelay;
End;

{ IDENTIFY PACKET DEVICE (A1h) : vrai si un lecteur ATAPI repond }
Function AtaProbe(Base, Ctrl : LongInt; Slave : Boolean) : Boolean;
Var St, I, X : LongInt;
Begin
  AtaProbe := False;
  AtaBase := Base; AtaCtrl := Ctrl; AtaSlave := Slave;
  If Port[Base + 7] = $FF Then Exit;          { bus absent }
  Port[Ctrl] := 2;                             { nIEN : pas d'IRQ }
  AtaSelect;
  { etat 0 : pas de peripherique, sauf un lecteur ATAPI qui n'a encore
    recu aucune commande (DRDY reste a 0 apres la remise a zero) ; il se
    reconnait a sa signature 14h/EBh dans les registres du cylindre }
  If (Port[Base + 7] = 0) And ((Port[Base + 4] <> $14) Or (Port[Base + 5] <> $EB)) Then Exit;
  Port[Base + 7] := $A1;
  AtaDelay;
  St := AtaWaitBusy;
  If (St < 0) Or ((St And 1) <> 0) Or ((St And 8) = 0) Then Exit;
  For I := 0 To 255 Do X := PortW[Base];
  AtaProbe := True;
End;

Procedure AtaInit;
Var P : LongInt;
Begin
  AtaFound := AtaProbe($170, $376, False);
  If Not AtaFound Then AtaFound := AtaProbe($170, $376, True);
  If Not AtaFound Then AtaFound := AtaProbe($1F0, $3F6, False);
  If Not AtaFound Then AtaFound := AtaProbe($1F0, $3F6, True);
  If Not AtaFound Then
  Begin
    { lecteur de CD-ROM SATA (controleur AHCI) }
    P := AhciCdPort;
    If P >= 0 Then
    Begin
      AtaBase := AhciTag + P; AtaCtrl := 0; AtaSlave := False;
      AtaFound := True;
      KLog('Lecteur de CD-ROM SATA (AHCI, port ' + IntStr(P) + ').');
    End;
  End;
End;

{ Lire N secteurs consecutifs de 2048 octets (commande PACKET, READ(10))
  a l'adresse Dst, en une seule commande : le lecteur les rend par blocs
  de 2048 octets au plus (limite donnee dans les registres du cylindre).
  Une commande par secteur coutait cher sous VirtualBox (chaque commande
  ATAPI y passe par le fil d'E/S de l'hyperviseur) : charger un gros
  programme du CD figeait le bureau de longues secondes }
Function AtaReadRun(Lba, N, Dst : LongInt) : Boolean;
Var St, Cnt, Got, Tries, B, Total : LongInt;
Begin
  AtaReadRun := False;
  If Not AtaFound Then Exit;
  If (N < 1) Or (N > 16) Then Exit;
  If AtaBase >= AhciTag Then
  Begin
    AtaReadRun := AhciAtapiRead(AtaBase - AhciTag, Lba, N, Dst);
    Exit;
  End;
  Total := N * 2048;
  For Tries := 1 To 3 Do
  Begin
    AtaSelect;
    If AtaWaitBusy < 0 Then Continue;
    Port[AtaBase + 1] := 0;                   { PIO }
    Port[AtaBase + 4] := 2048 And $FF;
    Port[AtaBase + 5] := 2048 Shr 8;
    Port[AtaBase + 7] := $A0;                 { PACKET }
    AtaDelay;
    St := AtaWaitBusy;
    If (St < 0) Or ((St And 8) = 0) Then Continue;
    { paquet READ(10) : 12 octets }
    PortW[AtaBase] := $0028;
    PortW[AtaBase] := ((Lba Shr 24) And $FF) Or (((Lba Shr 16) And $FF) Shl 8);
    PortW[AtaBase] := ((Lba Shr 8) And $FF) Or ((Lba And $FF) Shl 8);
    PortW[AtaBase] := (N Shr 8) And $FF;       { octet 7 : nombre (poids fort) }
    PortW[AtaBase] := N And $FF;              { octet 8 : nombre (poids faible) }
    PortW[AtaBase] := $0000;
    Got := 0;
    Repeat
      AtaDelay;
      St := AtaWaitBusy;
      If (St < 0) Or ((St And 1) <> 0) Then Break;
      If (St And 8) = 0 Then Break;
      Cnt := Port[AtaBase + 4] Or (Port[AtaBase + 5] Shl 8);
      If (Cnt <= 0) Or (Got + Cnt > Total) Then Break;
      B := Dst + Got;
      asm
        push edi
        mov edi,B
        mov ecx,Cnt
        shr ecx,1
        mov edx,AtaBase
        cld
        rep insw
        pop edi
      end;
      Got := Got + Cnt;
    Until Got >= Total;
    AtaWaitBusy;
    If Got = Total Then
    Begin
      AtaReadRun := True;
      Exit;
    End;
  End;
End;

{ Lire un secteur de 2048 octets a l'adresse Dst }
Function AtaReadSector(Lba, Dst : LongInt) : Boolean;
Begin
  AtaReadSector := AtaReadRun(Lba, 1, Dst);
End;

{ Secteur Lba via l'antememoire ; rend l'adresse des 2048 octets ou 0 }
Function CdSector(Lba : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To CacheSlots - 1 Do
    If (CacheLba[I] = Lba) And (CacheData[I] <> 0) Then
    Begin
      CdSector := CacheData[I];
      Exit;
    End;
  I := CacheNext;
  CacheNext := (CacheNext + 1) Mod CacheSlots;
  If CacheData[I] = 0 Then CacheData[I] := KAlloc(2048);
  CacheLba[I] := -1;
  If CacheData[I] = 0 Then
  Begin
    CdSector := 0;
    Exit;
  End;
  { lecture anticipee : un defaut lit CdRaMax secteurs d'un coup (les
    fichiers du CD sont contigus) ; le secteur est recopie dans une case
    de l'antememoire, comme avant, pour que l'adresse rendue reste valable
    aussi longtemps. En fin de disque (lecture refusee) : secteur seul }
  If Not ((CdRaCnt > 0) And (Lba >= CdRaLba) And (Lba < CdRaLba + CdRaCnt)) Then
  Begin
    CdRaCnt := 0;
    If CdRaBuf = 0 Then CdRaBuf := KAlloc(CdRaMax * 2048);
    If (CdRaBuf <> 0) And AtaReadRun(Lba, CdRaMax, CdRaBuf) Then
    Begin
      CdRaLba := Lba;
      CdRaCnt := CdRaMax;
    End;
  End;
  If (CdRaCnt > 0) And (Lba >= CdRaLba) And (Lba < CdRaLba + CdRaCnt) Then
  Begin
    MoveMem(CdRaBuf + (Lba - CdRaLba) * 2048, CacheData[I], 2048);
    CacheLba[I] := Lba;
    CdSector := CacheData[I];
  End
  Else If AtaReadSector(Lba, CacheData[I]) Then
  Begin
    CacheLba[I] := Lba;
    CdSector := CacheData[I];
  End
  Else
    CdSector := 0;
End;

{ Commande ATAPI sans donnees ou en lecture (Len octets au plus, recopies
  en Dst) : TEST UNIT READY, REQUEST SENSE... Vrai si le lecteur l'a
  acceptee (pas de CHECK CONDITION) }
Function AtapiCmd(Pk, Len, Dst : LongInt) : Boolean;
Var St, Cnt, Got, I, W, F : LongInt;
Begin
  AtapiCmd := False;
  If Not AtaFound Then Exit;
  If AtaBase >= AhciTag Then
  Begin
    F := 0;
    If Len > 0 Then F := 1;
    If AhciCmd(AtaBase - AhciTag, $A0, (Len And $FFFF) Shl 8, 0, F, Pk, Len, False) Then
    Begin
      If Len > 0 Then MoveMem(AhciBuf, Dst, Len);
      AtapiCmd := True;
    End;
    Exit;
  End;
  AtaSelect;
  If AtaWaitBusy < 0 Then Exit;
  Port[AtaBase + 1] := 0;                     { PIO }
  Port[AtaBase + 4] := Len And $FF;
  Port[AtaBase + 5] := (Len Shr 8) And $FF;
  Port[AtaBase + 7] := $A0;                   { PACKET }
  AtaDelay;
  St := AtaWaitBusy;
  If (St < 0) Or ((St And 1) <> 0) Or ((St And 8) = 0) Then Exit;
  For I := 0 To 5 Do PortW[AtaBase] := Mem[0:Pk + I * 2] Or (Mem[0:Pk + I * 2 + 1] Shl 8);
  Got := 0;
  Repeat
    AtaDelay;
    St := AtaWaitBusy;
    If (St < 0) Or ((St And 1) <> 0) Then Exit;
    If (St And 8) = 0 Then Break;
    Cnt := Port[AtaBase + 4] Or (Port[AtaBase + 5] Shl 8);
    If Cnt <= 0 Then Break;
    For I := 0 To (Cnt + 1) Div 2 - 1 Do
    Begin
      W := PortW[AtaBase];
      If Got < Len Then Mem[0:Dst + Got] := W And $FF;
      If Got + 1 < Len Then Mem[0:Dst + Got + 1] := (W Shr 8) And $FF;
      Got := Got + 2;
    End;
  Until False;
  St := AtaWaitBusy;
  AtapiCmd := (St >= 0) And ((St And 1) = 0);
End;

{ Attendre environ Ms millisecondes (minuterie ; si elle n'avance pas,
  Ms milliers de lectures d'un port) }
Procedure CdWait(Ms : LongInt);
Var N, T0, X : LongInt;
Begin
  N := 0;
  T0 := Ticks;
  Repeat
    X := Port[$61];
    Inc(N);
  Until ((Ticks - T0) * 10 >= Ms) Or (N > Ms * 1000);
End;

{ Le lecteur est-il pret ? TEST UNIT READY, et REQUEST SENSE apres un
  refus : UNIT ATTENTION (6/28h, support change ; 6/29h, remise a zero)
  est consomme et note dans Changed, NOT READY 2/04h (le disque tourne)
  est attendu jusqu'a WaitMs millisecondes ; 2/3Ah : pas de disque.
  VirtualBox rend UNIT ATTENTION aux premieres commandes qui suivent la
  mise sous tension : au demarrage d'un CD-ROM, le BIOS les a deja
  consommees, mais pas au demarrage d'un disque dur.
  Rend 0 (pret), 1 (pret, support peut-etre change) ou -1 (pas pret) }
Function CdUnitReady(WaitMs : LongInt) : LongInt;
Var Pk : Array[0..11] Of Byte; Sense : Array[0..17] Of Byte;
    I, N, T0, Key, Asc : LongInt; Changed : Boolean;
Begin
  CdUnitReady := -1;
  If Not AtaFound Then Exit;
  Changed := False;
  N := 0;
  T0 := Ticks;
  Repeat
    For I := 0 To 11 Do Pk[I] := 0;            { TEST UNIT READY (00h) }
    If AtapiCmd(LongInt(@Pk), 0, 0) Then
    Begin
      If Changed Then CdUnitReady := 1 Else CdUnitReady := 0;
      Exit;
    End;
    For I := 0 To 11 Do Pk[I] := 0;
    Pk[0] := $03; Pk[4] := 18;                 { REQUEST SENSE }
    For I := 0 To 17 Do Sense[I] := 0;
    Key := -1; Asc := 0;
    If AtapiCmd(LongInt(@Pk), 18, LongInt(@Sense)) Then
    Begin
      Key := Sense[2] And $0F;
      Asc := Sense[12];
    End;
    Inc(N);
    If Key = 6 Then Changed := True
    Else If (Key = 2) And (Asc = $3A) Then Exit  { pas de disque }
    Else If ((Ticks - T0) * 10 >= WaitMs) And (N > 4) Then Exit
    Else CdWait(100);
  Until N > 60;
End;

{ Lire le descripteur de volume (secteur 16) du CD-ROM d'un demarrage du
  disque dur : racine de l'ISO 9660 ; vide l'antememoire du CD-ROM }
Var
  CdMedia : Boolean;      { demarrage du disque dur : un CD ISO 9660 est lu }
  CdChkT  : LongInt;      { heure de la derniere verification du lecteur }

Function CdReadPvd : Boolean;
Var A, I : LongInt;
Begin
  CdReadPvd := False;
  CdMedia := False;
  For I := 0 To CacheSlots - 1 Do CacheLba[I] := -1;
  CdRaCnt := 0;
  A := CdSector(16);
  If A = 0 Then Exit;
  If (Mem[0:A] <> 1) Or (Mem[0:A + 1] <> Ord('C')) Or (Mem[0:A + 2] <> Ord('D')) Or
     (Mem[0:A + 3] <> Ord('0')) Or (Mem[0:A + 4] <> Ord('0')) Or (Mem[0:A + 5] <> Ord('1')) Then Exit;
  RootLba := GetD(A + 156 + 2);
  RootSize := GetD(A + 156 + 10);
  CdMedia := True;
  CdReadPvd := True;
End;

{ Avant un acces au CD-ROM d'un demarrage du disque dur : le lecteur est
  verifie (au plus toutes les 2 s) ; un disque insere ou change est lu
  (OS/2 donne une lettre au lecteur meme vide) }
Function CdEnsure : Boolean;
Var R : LongInt;
Begin
  CdEnsure := True;
  If Not HdBoot Then Exit;
  CdEnsure := False;
  If (CdLetter < 0) Or Not AtaFound Then Exit;
  If CdMedia And (Ticks >= CdChkT) And (Ticks - CdChkT < 200) Then
  Begin
    CdEnsure := True;
    Exit;
  End;
  CdChkT := Ticks;
  If CdMedia Then R := CdUnitReady(0) Else R := CdUnitReady(2000);
  If R < 0 Then CdMedia := False
  Else If (R = 1) Or Not CdMedia Then
  Begin
    If CdReadPvd Then KLog('Unite ' + Chr(65 + CdLetter) + ': disque ISO 9660 lu.');
  End;
  CdEnsure := CdMedia;
End;

{ ==================================================================== }
{ Passage de commandes ATAPI (MMC) : graveurs de CD et de DVD          }
{ ==================================================================== }
{ KrnDiskCtl 23 et 24 (Graveur CD/DVD, GRAVEUR.EXE) : un programme
  envoie a un lecteur ATAPI un paquet de 12 octets (commandes MMC :
  INQUIRY, GET CONFIGURATION, READ DISC INFORMATION, MODE SELECT,
  WRITE(10), SYNCHRONIZE CACHE, CLOSE TRACK/SESSION, BLANK...), sans
  donnees, en lecture ou en ecriture (64 Ko au plus par commande), et
  recoit les donnees de REQUEST SENSE quand le lecteur refuse (CHECK
  CONDITION). Lecteurs : les quatre places IDE (1F0h/170h, maitre et
  esclave ; mode PIO, sans interruption), puis les ports ATAPI du
  controleur SATA AHCI (DMA dans AhciBuf). Le delai d'une commande est
  donne par l'appelant (10 s par defaut, 120 s au plus) : les longues
  operations (effacement, fermeture de session) se lancent avec le bit
  IMMED et l'appelant attend avec TEST UNIT READY. Apres une commande
  qui peut changer le disque (ecriture, effacement, fermeture, ejection,
  formatage), l'antememoire du CD-ROM du noyau est videe. }

Const
  MmcMax = 8;
  MmcPB : Array[0..3] Of LongInt = ($1F0, $1F0, $170, $170);
  MmcPC : Array[0..3] Of LongInt = ($3F6, $3F6, $376, $376);

Var
  MmcScanned : Boolean;
  MmcN       : LongInt;
  MmcBase    : Array[0..MmcMax - 1] Of LongInt;   { >= AhciTag : port AHCI }
  MmcCtrl    : Array[0..MmcMax - 1] Of LongInt;
  MmcSlave   : Array[0..MmcMax - 1] Of Boolean;

{ Lecteurs ATAPI (une seule fois) : le lecteur du noyau, puis les autres
  places IDE qui repondent a IDENTIFY PACKET DEVICE, puis l'AHCI }
Procedure MmcScan;
Var I, SB, SC : LongInt; SS, SF, Sl, Ok : Boolean;
Begin
  If MmcScanned Then Exit;
  MmcScanned := True;
  MmcN := 0;
  SB := AtaBase; SC := AtaCtrl; SS := AtaSlave; SF := AtaFound;
  For I := 0 To 3 Do
  Begin
    Sl := (I And 1) = 1;
    If SF And (SB = MmcPB[I]) And (SS = Sl) Then Ok := True
    Else Ok := AtaProbe(MmcPB[I], MmcPC[I], Sl);
    If Ok And (MmcN < MmcMax) Then
    Begin
      MmcBase[MmcN] := MmcPB[I]; MmcCtrl[MmcN] := MmcPC[I]; MmcSlave[MmcN] := Sl;
      Inc(MmcN);
    End;
  End;
  AtaBase := SB; AtaCtrl := SC; AtaSlave := SS; AtaFound := SF;
  AtaSelect;
  AhciScan;
  If AhciAbar <> 0 Then
    For I := 0 To AhciMaxP - 1 Do
      If (AhciKind[I] = 2) And (MmcN < MmcMax) Then
      Begin
        MmcBase[MmcN] := AhciTag + I; MmcCtrl[MmcN] := 0; MmcSlave[MmcN] := False;
        Inc(MmcN);
      End;
End;

{ Attendre que BSY retombe (au plus Ms millisecondes) ; etat ou -1 }
Function MmcWait(Base, Ms : LongInt) : LongInt;
Var N, St, T0 : LongInt;
Begin
  N := 0;
  T0 := Ticks;
  Repeat
    St := Port[Base + 7];
    If (St And $80) = 0 Then
    Begin
      MmcWait := St;
      Exit;
    End;
    Inc(N);
  Until ((Ticks - T0) * 10 > Ms) Or ((Ticks = T0) And (N > Ms * 2000));
  MmcWait := -1;
End;

{ Commande PACKET sur un lecteur IDE, mode PIO : 0 acceptee, 1 refusee
  (ERR : CHECK CONDITION), 2 delai ou lecteur absent. Done : octets
  transferes (les octets demandes au-dela de Len sont lus et perdus, ou
  ecrits a zero) }
Function MmcIde(Base, Ctrl : LongInt; Slave : Boolean; Pk, Dir, Buf, Len, Ms : LongInt; Var Done : LongInt) : LongInt;
Var St, Cnt, I, W, B, Lim, Nw : LongInt;
Begin
  Done := 0;
  MmcIde := 2;
  If Slave Then Port[Base + 6] := $B0 Else Port[Base + 6] := $A0;
  For I := 1 To 4 Do St := Port[Ctrl];
  If MmcWait(Base, 2000) < 0 Then Exit;
  Lim := Len;
  If (Lim <= 0) Or (Lim > $F800) Then Lim := $F800;
  Port[Base + 1] := 0;                        { PIO }
  Port[Base + 4] := Lim And $FF;
  Port[Base + 5] := (Lim Shr 8) And $FF;
  Port[Base + 7] := $A0;                      { PACKET }
  For I := 1 To 4 Do St := Port[Ctrl];
  St := MmcWait(Base, 2000);
  If St < 0 Then Exit;
  If (St And 1) <> 0 Then
  Begin
    MmcIde := 1;
    Exit;
  End;
  If (St And 8) = 0 Then Exit;
  For I := 0 To 5 Do PortW[Base] := Mem[0:Pk + I * 2] Or (Mem[0:Pk + I * 2 + 1] Shl 8);
  Repeat
    For I := 1 To 4 Do St := Port[Ctrl];
    St := MmcWait(Base, Ms);
    If St < 0 Then Exit;
    If (St And 1) <> 0 Then
    Begin
      MmcIde := 1;
      Exit;
    End;
    If (St And 8) = 0 Then Break;
    Cnt := Port[Base + 4] Or (Port[Base + 5] Shl 8);
    If Cnt <= 0 Then Break;
    Nw := (Cnt + 1) Div 2;
    If (Dir = 2) And (Done + Nw * 2 <= Len) Then
    Begin
      B := Buf + Done;
      asm
        push esi
        mov esi,B
        mov ecx,Nw
        mov edx,Base
        cld
        rep outsw
        pop esi
      end;
    End
    Else If Dir = 2 Then
    Begin
      For I := 0 To Nw - 1 Do
      Begin
        W := 0;
        If Done + I * 2 < Len Then W := Mem[0:Buf + Done + I * 2];
        If Done + I * 2 + 1 < Len Then W := W Or (Mem[0:Buf + Done + I * 2 + 1] Shl 8);
        PortW[Base] := W;
      End;
    End
    Else If (Dir = 1) And (Done + Nw * 2 <= Len) Then
    Begin
      B := Buf + Done;
      asm
        push edi
        mov edi,B
        mov ecx,Nw
        mov edx,Base
        cld
        rep insw
        pop edi
      end;
    End
    Else
    Begin
      For I := 0 To Nw - 1 Do
      Begin
        W := PortW[Base];
        If (Dir = 1) And (Done + I * 2 < Len) Then Mem[0:Buf + Done + I * 2] := W And $FF;
        If (Dir = 1) And (Done + I * 2 + 1 < Len) Then Mem[0:Buf + Done + I * 2 + 1] := (W Shr 8) And $FF;
      End;
    End;
    Done := Done + Cnt;
  Until False;
  If Done > Len Then Done := Len;
  St := Port[Base + 7];
  If (St And 1) <> 0 Then MmcIde := 1 Else MmcIde := 0;
End;

{ Une commande sur le lecteur Ix (sans REQUEST SENSE) }
Function MmcRun(Ix, Pk, Dir, Buf, Len, Ms : LongInt; Var Done : LongInt) : LongInt;
Var P, F : LongInt;
Begin
  Done := 0;
  If MmcBase[Ix] < AhciTag Then
  Begin
    MmcRun := MmcIde(MmcBase[Ix], MmcCtrl[Ix], MmcSlave[Ix], Pk, Dir, Buf, Len, Ms, Done);
    Exit;
  End;
  P := MmcBase[Ix] - AhciTag;
  If (Dir = 2) And (Len > 0) Then MoveMem(Buf, AhciBuf, Len);
  F := 0;
  If Len > 0 Then F := 1;                     { DMA }
  If AhciCmd(P, $A0, (Len And $FFFF) Shl 8, 0, F, Pk, Len, Dir = 2) Then
  Begin
    Done := MemL[0:AhciMem[P] + 4];           { PRDBC : octets transferes }
    If (Done <= 0) Or (Done > Len) Then Done := Len;
    If (Dir = 1) And (Done > 0) Then MoveMem(AhciBuf, Buf, Done);
    MmcRun := 0;
  End
  Else
    MmcRun := 1;
End;

{ KrnDiskCtl 24 : bloc Blk = [paquet (12 octets), sens (0 sans donnees,
  1 lecture, 2 ecriture), tampon, longueur, sense (18 octets ou 0),
  delai en ms (0 : 10 s), octets transferes (rendu)] ; rend 0 (acceptee),
  1 (refusee : sense rempli), 2 (delai ou erreur du bus), 15 (lecteur
  inconnu), 87 (parametre) }
Function MmcPass(Ix, Blk : LongInt) : LongInt;
Var Pk, Dir, Buf, Len, Sns, Ms, R, Done, D2, I, Op, Key : LongInt;
    Rq : Array[0..11] Of Byte; Sn : Array[0..31] Of Byte;
Begin
  MmcScan;
  MmcPass := 15;
  If (Ix < 0) Or (Ix >= MmcN) Then Exit;
  MmcPass := 87;
  If Blk = 0 Then Exit;
  Pk := MemL[0:Blk]; Dir := MemL[0:Blk + 4]; Buf := MemL[0:Blk + 8]; Len := MemL[0:Blk + 12];
  Sns := MemL[0:Blk + 16]; Ms := MemL[0:Blk + 20];
  MemL[0:Blk + 24] := 0;
  If (Pk = 0) Or (Dir < 0) Or (Dir > 2) Or (Len < 0) Or (Len > 65536) Then Exit;
  If (Len > 0) And (Buf = 0) Then Exit;
  If Dir = 0 Then Len := 0;
  If Ms <= 0 Then Ms := 10000;
  If Ms > 120000 Then Ms := 120000;
  For I := 0 To 31 Do Sn[I] := 0;
  R := MmcRun(Ix, Pk, Dir, Buf, Len, Ms, Done);
  If R = 1 Then
  Begin
    { REQUEST SENSE : cle, ASC, ASCQ ; a defaut, la cle du registre
      d'erreur IDE (bits 7-4) }
    Key := 0;
    If MmcBase[Ix] < AhciTag Then Key := (Port[MmcBase[Ix] + 1] Shr 4) And $0F;
    For I := 0 To 11 Do Rq[I] := 0;
    Rq[0] := $03; Rq[4] := 18;
    If MmcRun(Ix, LongInt(@Rq), 1, LongInt(@Sn), 18, 2000, D2) <> 0 Then
    Begin
      For I := 0 To 31 Do Sn[I] := 0;
      Sn[0] := $70; Sn[2] := Key; Sn[7] := 10;
      If (Key = 0) And (MmcBase[Ix] >= AhciTag) Then R := 2;
    End
    Else If (MmcBase[Ix] >= AhciTag) And ((Sn[2] And $0F) = 0) And (Sn[12] = 0) Then R := 2;
    If Sns <> 0 Then
      For I := 0 To 17 Do Mem[0:Sns + I] := Sn[I];
  End;
  MemL[0:Blk + 24] := Done;
  Op := Mem[0:Pk];
  If (Dir = 2) Or (Op = $A1) Or (Op = $5B) Or (Op = $1B) Or (Op = $04) Or (Op = $5D) Or (Op = $53) Then
  Begin
    For I := 0 To CacheSlots - 1 Do CacheLba[I] := -1;
    CdRaCnt := 0;
    CdChkT := 0;
  End;
  AtaSelect;
  MmcPass := R;
End;

{ KrnDiskCtl 23 : P1 = -1 : 4D4D4300h + nombre de lecteurs ATAPI ;
  P1 = lecteur : P2 = [bus (1 IDE, 2 AHCI), port de base IDE ou numero
  du port AHCI, esclave (0/1), 1 si c'est le lecteur de CD-ROM lu par le
  noyau] ; rend 0, ou 15 (lecteur inconnu) }
Function MmcInfo(Ix, P : LongInt) : LongInt;
Begin
  MmcScan;
  If Ix = -1 Then
  Begin
    MmcInfo := $4D4D4300 Or MmcN;
    Exit;
  End;
  MmcInfo := 15;
  If (Ix < 0) Or (Ix >= MmcN) Or (P = 0) Then Exit;
  If MmcBase[Ix] >= AhciTag Then
  Begin
    MemL[0:P] := 2; MemL[0:P + 4] := MmcBase[Ix] - AhciTag; MemL[0:P + 8] := 0;
  End
  Else
  Begin
    MemL[0:P] := 1; MemL[0:P + 4] := MmcBase[Ix]; MemL[0:P + 8] := Ord(MmcSlave[Ix]);
  End;
  MemL[0:P + 12] := 0;
  If AtaFound And (AtaBase = MmcBase[Ix]) And ((AtaBase >= AhciTag) Or (AtaSlave = MmcSlave[Ix])) Then
    MemL[0:P + 12] := 1;
  MmcInfo := 0;
End;

{ ==================================================================== }
{ Partie 9b - Peripheriques bloc : disques durs IDE et disque virtuel  }
{ ==================================================================== }
{ Les volumes des systemes de fichiers installables (IFS) sont sur des
  peripheriques bloc de secteurs de 512 octets : partitions d'un disque
  dur IDE/ATA (mode PIO 28 bits, sans interruption) ou disque virtuel en
  memoire (/RAMDISK:n de la ligne IFS=). Les pilotes IFS y accedent par
  FSH_DOVOLIO (secteurs relatifs au debut du volume). }

Const
  MaxBlk  = 8;
  BlkAta  = 1;
  BlkRam  = 2;

Type
  TBlk = Record
    Used   : Boolean;
    Kind   : LongInt;
    Base   : LongInt;       { ports ATA }
    Ctrl   : LongInt;
    Slave  : Boolean;
    Start  : LongInt;       { premier secteur (LBA) du volume sur le disque }
    Count  : LongInt;       { nombre de secteurs }
    Mem    : LongInt;       { disque virtuel : adresse en memoire }
    PType  : LongInt;       { type de partition (07h = HPFS/IFS) }
    Disk   : LongInt;       { disque dur (table Disks), -1 : disque virtuel }
    Seen   : Boolean;       { deja presente aux pilotes IFS }
  End;

  { disque dur IDE (KrnDiskCtl : partitionnement et installation) }
  TDisk = Record
    Base, Ctrl : LongInt;
    Slave      : Boolean;
    Sectors    : LongInt;
    Model      : String[40];
  End;

  { pilote IFS charge (IFS= de CONFIG.SYS) : points d'entree FS_* }
  TIfs = Record
    Used     : Boolean;
    Module   : LongInt;
    Name     : String[15];      { FS_NAME : HPFS... }
    FInit, FMount, FOpen, FClose, FRead, FWrite, FSeek, FNewSize, FCommit : LongInt;
    FFileInfo, FPathInfo, FFileAttr, FDelete, FMkDir, FRmDir, FMove, FChDir : LongInt;
    FFindFirst, FFindNext, FFindClose, FFsInfo, FFlush, FFsCtl, FExit, FShutdown : LongInt;
    FAttach  : LongInt;         { FS_ATTACH : unites distantes (SMB.IFS) }
  End;

  { volume monte par un IFS : unite D: a Z: (le hVPB est le numero
    d'unite, 3 = D:) }
  TIfsVol = Record
    Mounted  : Boolean;
    Blk      : LongInt;
    Ifs      : LongInt;
    Vpfsi    : Array[0..43] Of Byte;
    Vpfsd    : Array[0..63] Of Byte;
    Remote   : Boolean;         { unite attachee (DosFSAttach), sans peripherique bloc }
  End;

Const
  MaxIfs = 8;      { HPFS, NTFS, FAT32, SMB, VBOXSF... }
  MaxRun = 8;
  MaxDisk = 8;     { disques IDE, AHCI et du BIOS }

Var
  Blks   : Array[0..MaxBlk - 1] Of TBlk;
  NBlk   : LongInt;
  HdBuf  : Array[0..511] Of Byte;
  Ifss   : Array[0..MaxIfs - 1] Of TIfs;
  NIfs   : LongInt;
  IfsVols : Array[0..25] Of TIfsVol;
  IfsLines : Array[0..MaxIfs - 1] Of String;   { lignes IFS= de CONFIG.SYS }
  RamDiskKb : LongInt;                           { /RAMDISK:n de la ligne IFS= }
  NIfsLines : LongInt;
  RunLines : Array[0..MaxRun - 1] Of String;   { lignes RUN= de CONFIG.SYS }
  NRunLines : LongInt;
  Disks  : Array[0..MaxDisk - 1] Of TDisk;
  NDisk  : LongInt;
  { amorcage depuis un disque dur (MBR d'OS/2-0, zone d'amorcage) : C:
    est la partition active (HPFS ou NTFS) ; OS2LDR a charge son pilote
    (HPFS.IFS ou NTFS.IFS) en memoire }
  HdBoot      : Boolean;
  BootDisk    : LongInt;  { disque d'amorcage du BIOS (cle USB) ; -1 : celui de l'IDE ou de l'AHCI }
  BootPartLba : LongInt;
  BootIfsBuf  : LongInt;
  BootIfsSize : LongInt;
  BootIfsName : String;   { pilote de C: charge par OS2LDR : HPFS.IFS, NTFS.IFS ou FAT32.IFS }
  FmtIfs      : LongInt;  { pilote demande pour formater (KrnDiskCtl 11), -1 : defaut }

Function HdWait(Base : LongInt) : LongInt;
Var N, St : LongInt;
Begin
  N := 0;
  St := -1;
  Repeat
    St := Port[Base + 7];
    Inc(N);
  Until ((St And $80) = 0) Or (N > 1000000);
  If (St And $80) <> 0 Then St := -1;
  HdWait := St;
End;

{ Attendre que BSY retombe pendant au plus Ms millisecondes (minuterie a
  100 Hz) ; rend le registre d'etat ou -1. Sert apres une ecriture : le
  vidage du cache du disque (CACHE FLUSH) peut durer plusieurs secondes
  (jusqu'a 30 s selon la norme ATA), bien plus que le million de lectures
  de HdWait. Celle-ci faisait echouer au hasard les ecritures longues et
  le formatage des disques de plus de 256 Mo (nombreuses bandes, donc
  nombreux vidages : erreur 29, SYS1719). Si la minuterie n'avance pas
  (interruptions masquees), la limite devient Ms milliers de lectures. }
Function HdWaitMs(Base, Ms : LongInt) : LongInt;
Var N, St, T0 : LongInt;
Begin
  N := 0;
  T0 := Ticks;
  Repeat
    St := Port[Base + 7];
    Inc(N);
  Until ((St And $80) = 0) Or ((Ticks - T0) * 10 > Ms) Or (N > Ms * 1000);
  If (St And $80) <> 0 Then St := -1;
  HdWaitMs := St;
End;

{ Vidage differe du cache des disques ATA. Chaque ecriture etait suivie
  d'un CACHE FLUSH (E7h) attendu dans le noyau (qui n'est pas preempte) :
  un programme qui ecrit beaucoup de petits morceaux (la traduction d'un
  programme Pascal/4 : plus de 20 000 ecritures d'un secteur) figeait tout
  le systeme, souris comprise, pendant 20 a 40 s. Les disques ecrits sont
  maintenant notes ici ; le vidage est fait quand le systeme attend (Idle,
  2 s apres la derniere ecriture) et avant l'arret (FlushAllVolumes).
  Les disques SATA (AHCI) suivent la meme regle (AhciDirty). }
Const
  MaxHdDirty = 8;
Var
  HdDBase, HdDCtrl : Array[0..MaxHdDirty - 1] Of LongInt;
  HdDSlave : Array[0..MaxHdDirty - 1] Of Boolean;
  HdNDirty, HdLastWr : LongInt;

Procedure HdMarkDirty(Base, Ctrl : LongInt; Slave : Boolean);
Var I : LongInt;
Begin
  HdLastWr := Ticks;
  For I := 0 To HdNDirty - 1 Do
    If (HdDBase[I] = Base) And (HdDSlave[I] = Slave) Then Exit;
  If HdNDirty >= MaxHdDirty Then Exit;
  HdDBase[HdNDirty] := Base; HdDCtrl[HdNDirty] := Ctrl; HdDSlave[HdNDirty] := Slave;
  Inc(HdNDirty);
End;

{ CACHE FLUSH sur chaque disque ATA ecrit depuis le dernier vidage }
Procedure HdFlushAll;
Var I, X, St, Base : LongInt;
Begin
  For I := 0 To HdNDirty - 1 Do
  Begin
    Base := HdDBase[I];
    If HdDSlave[I] Then Port[Base + 6] := $F0 Else Port[Base + 6] := $E0;
    For X := 1 To 4 Do St := Port[HdDCtrl[I]];
    If HdWaitMs(Base, 5000) >= 0 Then
    Begin
      Port[Base + 7] := $E7;                      { CACHE FLUSH }
      St := HdWaitMs(Base, 30000);
    End;
  End;
  HdNDirty := 0;
  { disques SATA (AHCI) : FLUSH CACHE EXT }
  If AhciDirty <> 0 Then
    For I := 0 To 31 Do
      If (AhciDirty And (LongInt(1) Shl I)) <> 0 Then
        If AhciCmd(I, $EA, 0, 0, 0, 0, 0, False) Then;
  AhciDirty := 0;
End;

{ vidage differe : 2 s sans ecriture }
Procedure HdFlushIdle;
Begin
  If ((HdNDirty > 0) And (Ticks - HdLastWr >= 200))
    Or ((AhciDirty <> 0) And (Ticks - AhciLastWr >= 200)) Then HdFlushAll;
End;

{ IDENTIFY DEVICE (ECh) : vrai si un disque ATA repond ; Sectors <-
  nombre de secteurs adressables (LBA 28 bits) }
Function HdIdentify(Base, Ctrl : LongInt; Slave : Boolean; Var Sectors : LongInt) : Boolean;
Var St, I, X, A : LongInt; R : Boolean;
Begin
  R := False;
  Sectors := 0;
  If Port[Base + 7] <> $FF Then
  Begin
    Port[Ctrl] := 2;
    If Slave Then Port[Base + 6] := $B0 Else Port[Base + 6] := $A0;
    For I := 1 To 4 Do X := Port[Ctrl];
    Port[Base + 2] := 0; Port[Base + 3] := 0; Port[Base + 4] := 0; Port[Base + 5] := 0;
    Port[Base + 7] := $EC;
    For I := 1 To 4 Do X := Port[Ctrl];
    St := Port[Base + 7];
    If St <> 0 Then
    Begin
      St := HdWait(Base);
      { un lecteur ATAPI repond par la signature 14h/EBh et une erreur }
      If (St >= 0) And (Port[Base + 4] = 0) And (Port[Base + 5] = 0) Then
      Begin
        I := 0;
        Repeat
          St := Port[Base + 7];
          Inc(I);
        Until ((St And 9) <> 0) Or (I > 1000000);
        If (St And 9) = 8 Then
        Begin
          A := LongInt(@HdBuf);
          asm
            push edi
            mov edi,A
            mov ecx,256
            mov edx,Base
            cld
            rep insw
            pop edi
          end;
          Sectors := MemW[0:A + 120] Or (MemW[0:A + 122] Shl 16);
          R := Sectors > 0;
        End;
      End;
    End;
  End;
  HdIdentify := R;
End;

{ ==================================================================== }
{ Disques du BIOS (INT 13h etendue) : cle USB et tout disque que le BIOS }
{ presente comme disque dur (80h, 81h...) sans pilote dans le noyau.     }
{ Le noyau n'a pas de pilote USB : le BIOS (prise en charge USB          }
{ "legacy", celle qui permet de demarrer d'une cle) fait le travail, par }
{ BIOSCALL (retour en mode reel). C'est aussi le disque de C: quand      }
{ OS/2-0 demarre d'une cle USB.                                          }
{ ==================================================================== }
Const
  BiosTag  = $20000;          { Disks[].Base : BiosTag + unite du BIOS (80h...) }
  BdParm   = $7E00;           { registres de BIOSCALL (BiosParm) }
  BdDap    = $7F00;           { paquet d'adresse du disque (16 octets) }
  BdEdd    = $7F20;           { parametres du disque (AH = 48h, 74 octets) }
  BdBuf    = $00060000;       { tampon de 32 Ko en memoire basse (60000h) }
  BdMaxSec = 64;

Procedure BiosInt(N : LongInt); Forward;
Procedure BiosRegs(RAx, RBx, RCx, RDx, RSi, RDi, REs : LongInt); Forward;

Function BdCarry : Boolean;
Begin
  BdCarry := (MemL[0:BdParm + $1C] And 1) <> 0;
End;

{ N secteurs (64 au plus) a partir de Lba, unite U du BIOS : AH = 42h
  (lire) ou 43h (ecrire, sans verification) ; donnees dans BdBuf }
Function BdCall(U, Lba, N : LongInt; Wr : Boolean) : Boolean;
Var Ax : LongInt;
Begin
  FillMem(BdDap, 16, 0);
  Mem[0:BdDap] := 16;
  MemW[0:BdDap + 2] := N;
  MemW[0:BdDap + 4] := 0;
  MemW[0:BdDap + 6] := BdBuf Shr 4;
  MemL[0:BdDap + 8] := Lba;
  If Wr Then Ax := $4300 Else Ax := $4200;
  BiosRegs(Ax, 0, 0, U, BdDap, 0, 0);
  BiosInt($13);
  BdCall := Not BdCarry;
End;

{ lire ou ecrire N secteurs du disque U du BIOS (par paquets de 32 Ko,
  trois essais, remise a zero du disque entre deux) }
Function BiosDiskIO(U, Lba, N, Addr : LongInt; Wr : Boolean) : Boolean;
Var Done, K, Try_ : LongInt; Ok : Boolean;
Begin
  BiosDiskIO := False;
  Done := 0;
  While Done < N Do
  Begin
    K := N - Done;
    If K > BdMaxSec Then K := BdMaxSec;
    If Wr Then MoveMem(Addr + Done * 512, BdBuf, K * 512);
    Try_ := 0;
    Repeat
      Ok := BdCall(U, Lba + Done, K, Wr);
      If Not Ok Then
      Begin
        BiosRegs(0, 0, 0, U, 0, 0, 0);
        BiosInt($13);
      End;
      Inc(Try_);
    Until Ok Or (Try_ >= 3);
    If Not Ok Then Exit;
    If Not Wr Then MoveMem(BdBuf, Addr + Done * 512, K * 512);
    Done := Done + K;
  End;
  BiosDiskIO := True;
End;

{ Lire ou ecrire N secteurs (1 a 128) a partir de Lba (disque IDE aux
  ports Base et Ctrl) }
Function HdIOx(Base, Ctrl : LongInt; Slave : Boolean; Lba, N, Addr : LongInt; Wr : Boolean) : Boolean;
Var St, I, X, A, Tries : LongInt; Ok : Boolean;
Begin
  If Base >= BiosTag Then
  Begin
    HdIOx := BiosDiskIO(Base - BiosTag, Lba, N, Addr, Wr);
    Exit;
  End;
  If Base >= AhciTag Then
  Begin
    HdIOx := AhciIO(Base - AhciTag, Lba, N, Addr, Wr);
    Exit;
  End;
  Ok := False;
  Tries := 0;
  While (Not Ok) And (Tries < 3) Do
  Begin
    Inc(Tries);
    Ok := True;
    If Slave Then Port[Base + 6] := $F0 Or ((Lba Shr 24) And $0F)
    Else Port[Base + 6] := $E0 Or ((Lba Shr 24) And $0F);
    For I := 1 To 4 Do X := Port[Ctrl];
    If HdWait(Base) < 0 Then Ok := False;
    If Ok Then
    Begin
      Port[Base + 1] := 0;
      Port[Base + 2] := N And $FF;
      Port[Base + 3] := Lba And $FF;
      Port[Base + 4] := (Lba Shr 8) And $FF;
      Port[Base + 5] := (Lba Shr 16) And $FF;
      If Wr Then Port[Base + 7] := $30 Else Port[Base + 7] := $20;
      I := 0;
      While Ok And (I < N) Do
      Begin
        For X := 1 To 4 Do St := Port[Ctrl];
        St := HdWait(Base);
        If (St < 0) Or ((St And 1) <> 0) Or ((St And 8) = 0) Then Ok := False
        Else
        Begin
          A := Addr + I * 512;
          If Wr Then
          Begin
            asm
              push esi
              mov esi,A
              mov ecx,256
              mov edx,Base
              cld
              rep outsw
              pop esi
            end;
          End
          Else
          Begin
            asm
              push edi
              mov edi,A
              mov ecx,256
              mov edx,Base
              cld
              rep insw
              pop edi
            end;
          End;
          Inc(I);
        End;
      End;
      If Ok And Wr Then
      Begin
        { fin de l'ecriture ; le CACHE FLUSH est differe (HdFlushIdle) }
        St := HdWaitMs(Base, 5000);
        If (St < 0) Or ((St And 1) <> 0) Then Ok := False
        Else HdMarkDirty(Base, Ctrl, Slave);
      End;
    End;
  End;
  HdIOx := Ok;
End;

Function HdIO(B, Lba, N, Addr : LongInt; Wr : Boolean) : Boolean;
Begin
  HdIO := HdIOx(Blks[B].Base, Blks[B].Ctrl, Blks[B].Slave, Lba, N, Addr, Wr);
End;

Function NewBlk : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If NBlk < MaxBlk Then
  Begin
    R := NBlk;
    Inc(NBlk);
    Blks[R].Used := True;
    Blks[R].Kind := 0; Blks[R].Base := 0; Blks[R].Ctrl := 0; Blks[R].Slave := False;
    Blks[R].Start := 0; Blks[R].Count := 0; Blks[R].Mem := 0; Blks[R].PType := 0;
    Blks[R].Disk := -1; Blks[R].Seen := False;
  End;
  NewBlk := R;
End;

{ Volumes d'un disque : partitions principales de la table du secteur 0
  (type 07h : HPFS ou NTFS ; 01h, 04h, 06h, 0Bh, 0Ch, 0Eh : FAT12, FAT16
  et FAT32, montees par FAT32.IFS), ou disque entier s'il commence par
  un secteur d'amorce HPFS ou FAT (sans table de partitions : cle USB
  "superdisquette") }

{ Le secteur en HdBuf est-il un secteur d'amorce FAT (et non un MBR) ?
  Saut EBh/E9h, 512 octets par secteur, secteurs par cluster puissance
  de 2, 1 a 4 FAT, nom "FAT" en +36h (FAT12/16) ou +52h (FAT32) }
Function HdFatBoot : Boolean;
Var Spc : LongInt;
Begin
  Spc := HdBuf[13];
  HdFatBoot := ((HdBuf[0] = $EB) Or (HdBuf[0] = $E9)) And (HdBuf[11] = 0) And (HdBuf[12] = 2) And
               (Spc > 0) And ((Spc And (Spc - 1)) = 0) And (HdBuf[16] >= 1) And (HdBuf[16] <= 4) And
               (((HdBuf[54] = Ord('F')) And (HdBuf[55] = Ord('A')) And (HdBuf[56] = Ord('T'))) Or
                ((HdBuf[82] = Ord('F')) And (HdBuf[83] = Ord('A')) And (HdBuf[84] = Ord('T'))));
End;

{ Type de partition reconnu (HPFS/NTFS, FAT) }
Function PartTypeOk(T : LongInt) : Boolean;
Begin
  PartTypeOk := (T = 7) Or (T = 1) Or (T = 4) Or (T = 6) Or (T = $0B) Or (T = $0C) Or (T = $0E);
End;
Procedure ScanDisk(Dk : LongInt);
Var B, I, E, T, S, N, Base, Ctrl, Sectors : LongInt; Found, Slave : Boolean;
Begin
  Base := Disks[Dk].Base; Ctrl := Disks[Dk].Ctrl; Slave := Disks[Dk].Slave; Sectors := Disks[Dk].Sectors;
  B := NewBlk;
  If B < 0 Then Exit;
  Blks[B].Kind := BlkAta; Blks[B].Base := Base; Blks[B].Ctrl := Ctrl; Blks[B].Slave := Slave;
  Blks[B].Start := 0; Blks[B].Count := Sectors; Blks[B].Disk := Dk;
  If Not HdIO(B, 0, 1, LongInt(@HdBuf), False) Then
  Begin
    Dec(NBlk);
    Exit;
  End;
  Found := False;
  If (HdBuf[54] = Ord('H')) And (HdBuf[55] = Ord('P')) And (HdBuf[56] = Ord('F')) And (HdBuf[57] = Ord('S')) Then
  Begin
    Blks[B].PType := 7;
    Found := True;
  End
  Else If HdFatBoot And (HdBuf[510] = $55) And (HdBuf[511] = $AA) Then
  Begin
    { disque entier en FAT (sans table de partitions) }
    If HdBuf[82] = Ord('F') Then Blks[B].PType := $0C Else Blks[B].PType := 6;
    Found := True;
  End
  Else If (HdBuf[510] = $55) And (HdBuf[511] = $AA) Then
  Begin
    Dec(NBlk);
    For I := 0 To 3 Do
    Begin
      E := LongInt(@HdBuf) + 446 + I * 16;
      T := Mem[0:E + 4];
      S := MemL[0:E + 8];
      N := MemL[0:E + 12];
      If PartTypeOk(T) And (N > 0) And (S + N <= Sectors) Then
      Begin
        B := NewBlk;
        If B >= 0 Then
        Begin
          Blks[B].Kind := BlkAta; Blks[B].Base := Base; Blks[B].Ctrl := Ctrl; Blks[B].Slave := Slave;
          Blks[B].Start := S; Blks[B].Count := N; Blks[B].PType := T; Blks[B].Disk := Dk;
          Found := True;
        End;
      End;
    End;
  End
  Else
    Dec(NBlk);
  If Found Then
  Begin
    If Base >= BiosTag Then
      KLog('Disque du BIOS ' + HexStr(Base - BiosTag, 2) + 'h : ' + IntStr(Sectors Div 2048) + ' Mo, volume(s) HPFS, NTFS ou FAT.')
    Else If Base >= AhciTag Then
      KLog('Disque SATA (AHCI, port ' + IntStr(Base - AhciTag) + ') : ' +
           IntStr(Sectors Div 2048) + ' Mo, volume(s) HPFS, NTFS ou FAT.')
    Else
      KLog('Disque IDE ' + HexStr(Base, 3) + 'h ' + IntStr(Ord(Slave)) + ' : ' +
           IntStr(Sectors Div 2048) + ' Mo, volume(s) HPFS, NTFS ou FAT.');
  End;
End;

{ Disques durs du BIOS (80h et suivants, nombre en 0:0475) qui ne sont
  pas deja dans la table : interface ATA ou SATA dans les parametres EDD
  (AH = 48h), ou meme taille et meme secteur 0 qu'un disque IDE ou AHCI
  releve : c'est le meme disque, lu par son pilote. Les autres (cle USB
  surtout) sont ajoutes comme disques du BIOS. }
Procedure BiosDiskScan;
Var U, Cnt, Sec, I, K : LongInt; Ifc, M : String; Same : Boolean; S0, S1 : Array[0..511] Of Byte;
Begin
  Cnt := Mem[0:$475];
  If Cnt > 8 Then Cnt := 8;
  For U := $80 To $80 + Cnt - 1 Do
    If NDisk < MaxDisk Then
    Begin
      { extensions (AH = 41h) avec acces par paquets }
      BiosRegs($4100, $55AA, 0, U, 0, 0, 0);
      BiosInt($13);
      If BdCarry Or ((MemL[0:BdParm + 4] And $FFFF) <> $AA55) Or ((MemL[0:BdParm + 8] And 1) = 0) Then Continue;
      FillMem(BdEdd, 80, 0);
      MemW[0:BdEdd] := $4A;
      BiosRegs($4800, 0, 0, U, BdEdd, 0, 0);
      BiosInt($13);
      If BdCarry Then Continue;
      Sec := MemL[0:BdEdd + $10];
      If (MemL[0:BdEdd + $14] <> 0) Or (Sec < 0) Then Sec := $7FFFFFFF;
      K := MemW[0:BdEdd + $18];
      If ((K <> 0) And (K <> 512)) Or (Sec < 2048) Then Continue;
      { type d'interface (EDD 3.0 : cle BEDDh, puis "ATA", "SATA", "USB"...) }
      Ifc := '';
      If (MemW[0:BdEdd] >= $42) And (MemW[0:BdEdd + $1E] = $BEDD) Then
        For K := 0 To 7 Do
          If (Mem[0:BdEdd + $28 + K] > 32) And (Mem[0:BdEdd + $28 + K] < 127) Then Ifc := Ifc + Chr(Mem[0:BdEdd + $28 + K]);
      If (Copy(Ifc, 1, 3) = 'ATA') Or (Copy(Ifc, 1, 4) = 'SATA') Then Continue;
      If Not BiosDiskIO(U, 0, 1, LongInt(@S0), False) Then Continue;
      { secteur 0 sans signature 55AAh : lecture invalide. C'est le cas d'un
        disque SATA, deja pris par le pilote AHCI du noyau : la liste de
        commandes du port a ete deplacee et le BIOS lit des zeros. Le
        disque paraissait alors different du disque SATA, devenait le
        disque d'amorce, et C: ne pouvait plus etre monte. }
      If (S0[510] <> $55) Or (S0[511] <> $AA) Then Continue;
      Same := False;
      For I := 0 To NDisk - 1 Do
        If (Not Same) And (Disks[I].Base < BiosTag) And (Disks[I].Sectors = Sec) Then
          If HdIOx(Disks[I].Base, Disks[I].Ctrl, Disks[I].Slave, 0, 1, LongInt(@S1), False) Then
          Begin
            Same := True;
            For K := 0 To 511 Do
              If S0[K] <> S1[K] Then Same := False;
          End;
      If Same Then Continue;
      If Ifc = 'USB' Then M := 'Cle USB (BIOS ' + HexStr(U, 2) + 'h)'
      Else If Ifc <> '' Then M := 'Disque ' + Ifc + ' (BIOS ' + HexStr(U, 2) + 'h)'
      Else M := 'Disque du BIOS ' + HexStr(U, 2) + 'h (cle USB ou autre)';
      Disks[NDisk].Base := BiosTag + U; Disks[NDisk].Ctrl := 0; Disks[NDisk].Slave := False;
      Disks[NDisk].Sectors := Sec; Disks[NDisk].Model := M;
      If HdBoot And (U = Mem[0:BootInfo + 2]) Then BootDisk := NDisk;
      Inc(NDisk);
      KLog(M + ' : ' + IntStr(Sec Div 2048) + ' Mo (INT 13h du BIOS).');
      ScanDisk(NDisk - 1);
    End;
End;

{ Chercher les disques durs IDE (sauf le lecteur de CD-ROM) : table des
  disques (KrnDiskCtl) et volumes de type 07h }
Procedure HdInit;
Var I, K, Base, Ctrl, Sectors : LongInt; Slave : Boolean; M : String;
Begin
  If NDisk > 0 Then Exit;
  For I := 0 To 3 Do
  Begin
    If I < 2 Then
    Begin
      Base := $1F0; Ctrl := $3F6;
    End
    Else
    Begin
      Base := $170; Ctrl := $376;
    End;
    Slave := Odd(I);
    If Not (AtaFound And (Base = AtaBase) And (Slave = AtaSlave)) Then
      If HdIdentify(Base, Ctrl, Slave, Sectors) And (NDisk < MaxDisk) Then
      Begin
        { modele : mots 27 a 46 d'IDENTIFY (octets inverses) }
        M := '';
        For K := 0 To 19 Do M := M + Chr(HdBuf[54 + K * 2 + 1]) + Chr(HdBuf[54 + K * 2]);
        While (Length(M) > 0) And ((M[Length(M)] = ' ') Or (M[Length(M)] = #0)) Do Delete(M, Length(M), 1);
        Disks[NDisk].Base := Base; Disks[NDisk].Ctrl := Ctrl; Disks[NDisk].Slave := Slave;
        Disks[NDisk].Sectors := Sectors; Disks[NDisk].Model := M;
        Inc(NDisk);
        ScanDisk(NDisk - 1);
      End;
  End;
  { disques SATA (controleur AHCI) }
  AhciScan;
  For I := 0 To AhciMaxP - 1 Do
    If (AhciKind[I] = 1) And (NDisk < MaxDisk) Then
      If AhciIdentify(I, LongInt(@HdBuf), Sectors) Then
      Begin
        M := '';
        For K := 0 To 19 Do M := M + Chr(HdBuf[54 + K * 2 + 1]) + Chr(HdBuf[54 + K * 2]);
        While (Length(M) > 0) And ((M[Length(M)] = ' ') Or (M[Length(M)] = #0)) Do Delete(M, Length(M), 1);
        Disks[NDisk].Base := AhciTag + I; Disks[NDisk].Ctrl := 0; Disks[NDisk].Slave := False;
        Disks[NDisk].Sectors := Sectors; Disks[NDisk].Model := M;
        Inc(NDisk);
        ScanDisk(NDisk - 1);
      End;
  { disques que seul le BIOS connait (cle USB) }
  BiosDiskScan;
  { le lecteur de CD-ROM redevient le peripherique selectionne }
  AtaSelect;
End;

{ Disque virtuel de Kb Ko pris en haut de la memoire physique }
Function RamDiskNew(Kb : LongInt) : LongInt;
Var B, Size : LongInt;
Begin
  RamDiskNew := -1;
  Size := ((Kb * 1024) + 4095) And Not 4095;
  If (Size < 512 * 1024) Or (PhysTop - Size < PhysProcBase + $00800000) Then Exit;
  B := NewBlk;
  If B < 0 Then Exit;
  PhysTop := PhysTop - Size;
  Blks[B].Kind := BlkRam; Blks[B].Disk := -1;
  Blks[B].Mem := PhysTop;
  Blks[B].Count := Size Div 512;
  Blks[B].PType := 7;
  FillMem(PhysTop, Size, 0);
  RamDiskNew := B;
End;

{ Entree/sortie de secteurs d'un peripherique bloc }
Function BlkIO(B, Op, Sec, N, Addr : LongInt) : LongInt;
Var R, K, Done : LongInt;
Begin
  R := 0;
  If (B < 0) Or (B >= NBlk) Or (Blks[B].Kind = 0) Then R := 21
  Else If (Sec < 0) Or (N < 0) Or (Sec + N > Blks[B].Count) Then R := 27   { secteur introuvable }
  Else If Blks[B].Kind = BlkRam Then
  Begin
    If (Op And 1) <> 0 Then MoveMem(Addr, Blks[B].Mem + Sec * 512, N * 512)
    Else MoveMem(Blks[B].Mem + Sec * 512, Addr, N * 512);
  End
  Else
  Begin
    Done := 0;
    While (R = 0) And (Done < N) Do
    Begin
      K := N - Done;
      If K > 128 Then K := 128;
      If Not HdIO(B, Blks[B].Start + Sec + Done, K, Addr + Done * 512, (Op And 1) <> 0) Then
      Begin
        If (Op And 1) <> 0 Then R := 29 Else R := 30;
      End
      Else
        Done := Done + K;
    End;
    AtaSelect;
  End;
  BlkIO := R;
End;

{ ==================================================================== }
{ Partie 10 - ISO 9660 et disque virtuel en memoire                    }
{ ==================================================================== }
{ Le CD-ROM d'amorcage est l'unite C:. Il est en lecture seule : les
  fichiers et repertoires crees en cours d'execution (redirections, MD,
  COPY...) sont places dans un disque virtuel en memoire superpose au
  CD-ROM (perdu a l'arret). }

Function GetD(A : LongInt) : LongInt;
Begin
  GetD := MemL[0:A];
End;

{ Date ISO 9660 (7 octets) -> date et heure DOS }
Function IsoTime(A : LongInt) : LongInt;
Var Y : LongInt;
Begin
  Y := Mem[0:A] + 1900;
  If Y < 1980 Then Y := 1980;
  IsoTime := (((Y - 1980) Shl 9) Or (Mem[0:A + 1] Shl 5) Or Mem[0:A + 2]) Shl 16 Or
             ((Mem[0:A + 3] Shl 11) Or (Mem[0:A + 4] Shl 5) Or (Mem[0:A + 5] Div 2));
End;

{ Entree numero Index (0 = premiere) d'un repertoire ISO 9660.
  Les entrees "." et ".." ne sont rendues que hors de la racine. }
Var
  IsoCLba, IsoCIdx, IsoCSect, IsoCOfs : LongInt;   { position du dernier IsoDirEntry }

Function IsoDirEntry(DirLba, DirSize, Index : LongInt; Var Name : String;
                     Var Lba, Size, Attr, Time : LongInt) : Boolean;
Var Sect, NSect, A, Ofs, Len, N, I, Cnt, NL, S0, O0 : LongInt; C : Char;
Begin
  IsoDirEntry := False;
  Cnt := 0;
  NSect := (DirSize + 2047) Div 2048;
  { reprise de la position de l'appel precedent (parcours d'un repertoire :
    sans elle, lire l'entree n relisait les n - 1 precedentes) }
  S0 := 0; O0 := 0;
  If (IsoCLba = DirLba) And (IsoCIdx <= Index) And (IsoCIdx > 0) Then
  Begin
    S0 := IsoCSect; O0 := IsoCOfs; Cnt := IsoCIdx;
  End;
  For Sect := S0 To NSect - 1 Do
  Begin
    A := CdSector(DirLba + Sect);
    If A = 0 Then Exit;
    If Sect = S0 Then Ofs := O0 Else Ofs := 0;
    While Ofs < 2048 Do
    Begin
      Len := Mem[0:A + Ofs];
      If Len = 0 Then Ofs := 2048
      Else
      Begin
        NL := Mem[0:A + Ofs + 32];
        Name := '';
        If (NL = 1) And (Mem[0:A + Ofs + 33] = 0) Then Name := '.'
        Else If (NL = 1) And (Mem[0:A + Ofs + 33] = 1) Then Name := '..'
        Else
          For I := 0 To NL - 1 Do
          Begin
            C := Chr(Mem[0:A + Ofs + 33 + I]);
            If C = ';' Then Break;
            Name := Name + UpCase(C);
          End;
        If (Length(Name) > 1) And (Name[Length(Name)] = '.') Then
          Delete(Name, Length(Name), 1);
        If Not (((Name = '.') Or (Name = '..')) And (DirLba = RootLba)) Then
        Begin
          If Cnt = Index Then
          Begin
            IsoCLba := DirLba; IsoCIdx := Index + 1; IsoCSect := Sect; IsoCOfs := Ofs + Len;
            Lba := GetD(A + Ofs + 2);
            Size := GetD(A + Ofs + 10);
            If (Mem[0:A + Ofs + 25] And 2) <> 0 Then Attr := FileAttrDirectory Or FileAttrReadOnly
            Else Attr := FileAttrReadOnly Or FileAttrArchive;
            If (Mem[0:A + Ofs + 25] And 1) <> 0 Then Attr := Attr Or FileAttrHidden;
            Time := IsoTime(A + Ofs + 18);
            IsoDirEntry := True;
            Exit;
          End;
          Inc(Cnt);
        End;
        Ofs := Ofs + Len;
      End;
    End;
  End;
End;

{ Chercher le nom Comp (majuscules) dans un repertoire : une seule passe,
  comparaison des octets (sans fabriquer de chaines) }
Function IsoFind(DirLba, DirSize : LongInt; Var Comp : String; Var Lba, Size, Attr, Time : LongInt) : Boolean;
Var Sect, NSect, A, Ofs, Len, NL, K, I : LongInt; Ok : Boolean;
Begin
  IsoFind := False;
  NSect := (DirSize + 2047) Div 2048;
  For Sect := 0 To NSect - 1 Do
  Begin
    A := CdSector(DirLba + Sect);
    If A = 0 Then Exit;
    Ofs := 0;
    While Ofs < 2048 Do
    Begin
      Len := Mem[0:A + Ofs];
      If Len = 0 Then Break;
      NL := Mem[0:A + Ofs + 32];
      K := 0;
      While (K < NL) And (Mem[0:A + Ofs + 33 + K] <> 59) Do Inc(K);
      If (K > 1) And (Mem[0:A + Ofs + 33 + K - 1] = 46) Then Dec(K);
      If (K = Length(Comp)) And Not ((NL = 1) And (Mem[0:A + Ofs + 33] <= 1)) Then
      Begin
        Ok := True;
        For I := 1 To K Do
          If UpCase(Chr(Mem[0:A + Ofs + 32 + I])) <> Comp[I] Then
          Begin
            Ok := False;
            Break;
          End;
        If Ok Then
        Begin
          Lba := GetD(A + Ofs + 2);
          Size := GetD(A + Ofs + 10);
          If (Mem[0:A + Ofs + 25] And 2) <> 0 Then Attr := FileAttrDirectory Or FileAttrReadOnly
          Else Attr := FileAttrReadOnly Or FileAttrArchive;
          If (Mem[0:A + Ofs + 25] And 1) <> 0 Then Attr := Attr Or FileAttrHidden;
          Time := IsoTime(A + Ofs + 18);
          IsoFind := True;
          Exit;
        End;
      End;
      Ofs := Ofs + Len;
    End;
  End;
End;

{ Chercher un chemin complet (C:\A\B) sur le CD-ROM }
Function IsoLookup(Path : String; Var Lba, Size, Attr, Time : LongInt) : Boolean;
Var Rest, Comp, Nm : String; P, I : LongInt; Found : Boolean;
    ELba, ESize, EAttr, ETime : LongInt;
Begin
  IsoLookup := False;
  If Not CdEnsure Then Exit;
  Lba := RootLba; Size := RootSize; Attr := FileAttrDirectory Or FileAttrReadOnly; Time := 0;
  Rest := Copy(Path, 4, 255);
  While Rest <> '' Do
  Begin
    P := Pos('\', Rest);
    If P > 0 Then
    Begin
      Comp := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 1, 255);
    End
    Else
    Begin
      Comp := Rest; Rest := '';
    End;
    If Comp = '' Then Continue;
    If (Attr And FileAttrDirectory) = 0 Then Exit;
    If (Comp = '.') Or (Comp = '..') Then Continue;
    If Not IsoFind(Lba, Size, Comp, ELba, ESize, EAttr, ETime) Then Exit;
    Lba := ELba; Size := ESize; Attr := EAttr; Time := ETime;
  End;
  IsoLookup := True;
End;

{ Disque virtuel : chercher une entree par chemin complet }
Function RamFind(Path : String) : LongInt;
Var I : LongInt;
Begin
  RamFind := -1;
  For I := 0 To MaxRamFiles - 1 Do
    If RamFiles[I].Used And (RamFiles[I].Path = Path) Then
    Begin
      RamFind := I;
      Exit;
    End;
End;

Function RamNew(Path : String; Attr : LongInt) : LongInt;
Var I : LongInt;
Begin
  RamNew := -1;
  For I := 0 To MaxRamFiles - 1 Do
    If Not RamFiles[I].Used Then
    Begin
      RamFiles[I].Used := True;
      RamFiles[I].Deleted := False;
      RamFiles[I].Path := Path;
      RamFiles[I].Attr := Attr;
      RamFiles[I].Data := 0;
      RamFiles[I].Size := 0;
      RamFiles[I].Cap := 0;
      RamFiles[I].Time := DosNow;
      RamNew := I;
      Exit;
    End;
End;

{ Repertoire parent d'un chemin complet (C:\A\B -> C:\A ; C:\A -> C:\) }
Function ParentDir(Path : String) : String;
Var P : LongInt;
Begin
  P := Length(Path);
  While (P > 3) And (Path[P] <> '\') Do Dec(P);
  If P <= 3 Then ParentDir := Copy(Path, 1, 3) Else ParentDir := Copy(Path, 1, P - 1);
End;

Function BaseName(Path : String) : String;
Var P : LongInt;
Begin
  P := Length(Path);
  While (P > 0) And (Path[P] <> '\') Do Dec(P);
  BaseName := Copy(Path, P + 1, 255);
End;

Function IfsDrive(Path : String) : LongInt; Forward;
Function IfsStat(Path : String; Var Attr, Size, Time : LongInt) : LongInt; Forward;

{ ==================================================================== }
{ Partie 10b - Lecteur de disquettes A: (765, DMA, FAT12)              }
{ ==================================================================== }
{ Le lecteur A: (declare dans le CMOS, registre 10h) : controleur 765
  (ports 3F0h-3F7h, IRQ 6), DMA canal 2 par un tampon de 512 octets du
  tas du noyau (sous 16 Mo, sans traverser une page de 64 Ko) ; debit
  essaye a 500 kbit/s (1,44 Mo), puis 250 (720 Ko) et 300 (360 Ko),
  geometrie d'apres le BPB (pilote repris de Pasdows 95). Systeme de
  fichiers FAT12 (et FAT16) en lecture : repertoires, chaines de
  clusters ; un changement de disquette (ligne DSKCHG, port 3F7h) est
  detecte a chaque acces et le volume est relu. Les fichiers de A: sont
  vus par toutes les API de fichiers du noyau (CMD, sessions DOS). }

Var
  FdOk, FdMounted, FdIrqF, Fat16 : Boolean;
  FdRate, FdSpt, FdHeads, FdSecs, FdLastCyl, FdBuf, FdBlk : LongInt;
  FdRes : Array[0..6] Of LongInt;
  FlpSpc, FlpRes, FlpNFat, FlpRootN, FlpSpf, FlpRootLba, FlpDataLba, FlpClusN : LongInt;
  FlpFat, FlpSec, FlpSecLba : LongInt;      { FAT entiere ; secteur en cache }
  FlpLabel : String[11];
  FlpSerial : LongInt;

Procedure IrqFloppy; Interrupt;
Begin
  FdIrqF := True;
  Port[$20] := $20;
End;

Function FdWaitIrq : Boolean;
Var T : LongInt;
Begin
  T := Ticks + 150;
  While Not FdIrqF And (Ticks - T < 0) Do Idle;
  FdWaitIrq := FdIrqF;
  FdIrqF := False;
End;

Function FdOut(B : LongInt) : Boolean;
Var N : LongInt;
Begin
  FdOut := False;
  N := 0;
  While (Port[$3F4] And $C0) <> $80 Do
  Begin
    Inc(N);
    If N > 200000 Then Exit;
  End;
  Port[$3F5] := B;
  FdOut := True;
End;

Function FdIn : LongInt;
Var N : LongInt;
Begin
  FdIn := -1;
  N := 0;
  While (Port[$3F4] And $C0) <> $C0 Do
  Begin
    Inc(N);
    If N > 200000 Then Exit;
  End;
  FdIn := Port[$3F5];
End;

Procedure FdSense;
Begin
  FdOut($08);
  FdRes[0] := FdIn;
  FdRes[1] := FdIn;
End;

Procedure FdReset;
Var I : LongInt;
Begin
  FdIrqF := False;
  Port[$3F2] := 0;
  For I := 1 To 1000 Do Port[$80] := 0;
  Port[$3F2] := $1C;
  FdWaitIrq;
  For I := 1 To 4 Do FdSense;
  Port[$3F7] := FdRate;
  FdOut($03); FdOut($DF); FdOut($02);
  FdLastCyl := -1;
End;

Function FdSeek(C, H : LongInt) : Boolean;
Begin
  FdIrqF := False;
  If C = 0 Then
  Begin
    FdOut($07); FdOut(0);
  End
  Else
  Begin
    FdOut($0F); FdOut(H Shl 2); FdOut(C);
  End;
  FdWaitIrq;
  FdSense;
  FdSeek := (FdRes[0] And $C0) = 0;
  If (FdRes[0] And $C0) = 0 Then FdLastCyl := C Else FdLastCyl := -1;
End;

{ un secteur Lba lu par le tampon DMA }
Function FdXfer(Lba, Buf : LongInt) : Boolean;
Var C, H, S, T, I : LongInt;
Begin
  FdXfer := False;
  If (FdSpt <= 0) Or (FdHeads <= 0) Then Exit;
  C := Lba Div (FdSpt * FdHeads);
  H := (Lba Div FdSpt) Mod FdHeads;
  S := Lba Mod FdSpt + 1;
  For T := 1 To 3 Do
  Begin
    If FdLastCyl <> C Then FdSeek(C, H);
    { DMA canal 2 : 512 octets en FdBuf }
    Port[$0A] := 6;
    Port[$0C] := 0;
    Port[$0B] := $46;
    Port[$04] := FdBuf And $FF; Port[$04] := (FdBuf Shr 8) And $FF;
    Port[$81] := (FdBuf Shr 16) And $FF;
    Port[$05] := $FF; Port[$05] := 1;
    Port[$0A] := 2;
    FdIrqF := False;
    FdOut($E6);
    FdOut(H Shl 2);
    FdOut(C); FdOut(H); FdOut(S); FdOut(2);
    FdOut(FdSpt); FdOut($1B); FdOut($FF);
    FdWaitIrq;
    For I := 0 To 6 Do FdRes[I] := FdIn;
    If (FdRes[0] And $C0) = 0 Then
    Begin
      MoveMem(FdBuf, Buf, 512);
      FdXfer := True;
      Exit;
    End;
    FdReset;
  End;
End;

{ un secteur Lba lu (Wr False) ou ecrit (Wr True) par le tampon DMA ;
  0, 19 (disquette protegee en ecriture) ou 29/30 (erreur d'ecriture ou de
  lecture) }
Function FdIo(Lba, Buf : LongInt; Wr : Boolean) : LongInt;
Var C, H, S, T, I : LongInt;
Begin
  If Wr Then FdIo := 29 Else FdIo := 30;
  If (FdSpt <= 0) Or (FdHeads <= 0) Then Exit;
  C := Lba Div (FdSpt * FdHeads);
  H := (Lba Div FdSpt) Mod FdHeads;
  S := Lba Mod FdSpt + 1;
  If Wr Then MoveMem(Buf, FdBuf, 512);
  For T := 1 To 3 Do
  Begin
    If FdLastCyl <> C Then FdSeek(C, H);
    { DMA canal 2 : 46h (vers la memoire) ou 4Ah (vers le controleur) }
    Port[$0A] := 6;
    Port[$0C] := 0;
    If Wr Then Port[$0B] := $4A Else Port[$0B] := $46;
    Port[$04] := FdBuf And $FF; Port[$04] := (FdBuf Shr 8) And $FF;
    Port[$81] := (FdBuf Shr 16) And $FF;
    Port[$05] := $FF; Port[$05] := 1;
    Port[$0A] := 2;
    FdIrqF := False;
    If Wr Then FdOut($C5) Else FdOut($E6);
    FdOut(H Shl 2);
    FdOut(C); FdOut(H); FdOut(S); FdOut(2);
    FdOut(FdSpt); FdOut($1B); FdOut($FF);
    FdWaitIrq;
    For I := 0 To 6 Do FdRes[I] := FdIn;
    If (FdRes[0] And $C0) = 0 Then
    Begin
      If Not Wr Then MoveMem(FdBuf, Buf, 512);
      FdIo := 0;
      Exit;
    End;
    If Wr And ((FdRes[1] And 2) <> 0) Then
    Begin
      FdIo := 19;
      FdReset;
      Exit;
    End;
    FdReset;
  End;
End;

{ formater la piste C, face H (commande 4Dh : FdSpt secteurs de 512
  octets, octet de remplissage Fill) ; meme code de retour que FdIo }
Function FdFormatTrack(C, H, Fill : LongInt) : LongInt;
Var T, I, Gap : LongInt;
Begin
  FdFormatTrack := 29;
  If (FdSpt <= 0) Or (FdHeads <= 0) Then Exit;
  { identifiants des secteurs (C, H, R, N) dans le tampon DMA }
  For I := 0 To FdSpt - 1 Do
  Begin
    Mem[0:FdBuf + I * 4] := C; Mem[0:FdBuf + I * 4 + 1] := H;
    Mem[0:FdBuf + I * 4 + 2] := I + 1; Mem[0:FdBuf + I * 4 + 3] := 2;
  End;
  If FdSpt >= 36 Then Gap := $53
  Else If FdSpt >= 18 Then Gap := $6C
  Else If FdSpt >= 15 Then Gap := $54
  Else Gap := $50;
  For T := 1 To 3 Do
  Begin
    If FdLastCyl <> C Then FdSeek(C, H);
    Port[$0A] := 6;
    Port[$0C] := 0;
    Port[$0B] := $4A;
    Port[$04] := FdBuf And $FF; Port[$04] := (FdBuf Shr 8) And $FF;
    Port[$81] := (FdBuf Shr 16) And $FF;
    Port[$05] := (FdSpt * 4 - 1) And $FF; Port[$05] := (FdSpt * 4 - 1) Shr 8;
    Port[$0A] := 2;
    FdIrqF := False;
    FdOut($4D);
    FdOut(H Shl 2);
    FdOut(2); FdOut(FdSpt); FdOut(Gap); FdOut(Fill And $FF);
    FdWaitIrq;
    For I := 0 To 6 Do FdRes[I] := FdIn;
    If (FdRes[0] And $C0) = 0 Then
    Begin
      FdFormatTrack := 0;
      Exit;
    End;
    If (FdRes[1] And 2) <> 0 Then
    Begin
      FdFormatTrack := 19;
      FdReset;
      Exit;
    End;
    FdReset;
  End;
End;

{ KrnDiskCtl 20 : acces direct a la disquette A: (FORMAT, Formatage, Copie
  de disque) ; P2 = [a, b, adresse ou octet de remplissage, secteurs par
  piste, faces, debit (0 500 kbit/s, 1 300, 2 250, 3 1 Mbit/s)] }
Function FdDirect(Op, P : LongInt) : LongInt;
Var I, R, Spt, Hd, Rt : LongInt;
Begin
  FdDirect := 0;
  If Op = 0 Then
  Begin
    If FdOk Then FdDirect := CmosRead($10) Shr 4;
    Exit;
  End;
  If Not FdOk Then
  Begin
    FdDirect := 15;
    Exit;
  End;
  If Op = 4 Then
  Begin
    FdMounted := False;
    FlpSecLba := -1;
    Exit;
  End;
  If P = 0 Then
  Begin
    FdDirect := 87;
    Exit;
  End;
  Spt := MemL[0:P + 12]; Hd := MemL[0:P + 16]; Rt := MemL[0:P + 20] And 3;
  If (Spt < 8) Or (Spt > 36) Or (Hd < 1) Or (Hd > 2) Then
  Begin
    FdDirect := 87;
    Exit;
  End;
  FdMounted := False;
  FlpSecLba := -1;
  Port[$3F2] := $1C;
  If (FdRate <> Rt) Or (FdSpt <> Spt) Or (FdHeads <> Hd) Or (FdLastCyl < 0) Then
  Begin
    FdRate := Rt; FdSpt := Spt; FdHeads := Hd;
    FdReset;
    FdSeek(0, 0);
  End;
  R := 0;
  Case Op Of
    1, 2 :
      For I := 0 To MemL[0:P + 4] - 1 Do
        If R = 0 Then R := FdIo(MemL[0:P] + I, MemL[0:P + 8] + I * 512, Op = 2);
    3 : R := FdFormatTrack(MemL[0:P], MemL[0:P + 4], MemL[0:P + 8]);
  Else
    R := 1;
  End;
  FdDirect := R;
End;

{ debits essayes : 500 kbit/s (1,44 Mo), 1 Mbit/s (2,88 Mo), 250 (720 Ko),
  300 (360 Ko) }
Function FdRate3(I : LongInt) : LongInt;
Begin
  If I = 0 Then FdRate3 := 0 Else If I = 1 Then FdRate3 := 3
  Else If I = 2 Then FdRate3 := 2 Else FdRate3 := 1;
End;

{ secteur 0 de la disquette : debit et geometrie ; False sans disquette }
Function FdProbe : Boolean;
Var I : LongInt;
Begin
  FdProbe := False;
  For I := 0 To 3 Do
  Begin
    FdRate := FdRate3(I);
    FdReset;
    FdSpt := 18; FdHeads := 2;
    FdSeek(0, 0);
    If FdXfer(0, FlpSec) Then
    Begin
      If (MemW[0:FlpSec + 11] = 512) And (MemW[0:FlpSec + 24] >= 8) And
         (MemW[0:FlpSec + 24] <= 36) And (MemW[0:FlpSec + 26] >= 1) And
         (MemW[0:FlpSec + 26] <= 2) Then
      Begin
        FdSpt := MemW[0:FlpSec + 24];
        FdHeads := MemW[0:FlpSec + 26];
        FdSecs := MemW[0:FlpSec + 19];
        FdProbe := True;
      End;
      Exit;
    End;
  End;
End;

Procedure FdInit;
Begin
  FdOk := (CmosRead($10) Shr 4) <> 0;
  FdMounted := False;
  If Not FdOk Then Exit;
  FdBlk := KAlloc(2048);
  FdBuf := (FdBlk + 511) And Not 511;
  If (FdBuf And $FFFF) > $FE00 Then FdBuf := FdBuf + 512;
  FlpSec := KAlloc(512);
  FlpFat := KAlloc(512 * 12);
  FlpSecLba := -1;
  FdRate := 0;
  SetGate($26, LongInt(@IrqFloppy));
  Port[$21] := Port[$21] And Not $40;
End;

{ monter la disquette : BPB et FAT }
Function FlpMount : Boolean;
Var I : LongInt;
Begin
  FlpMount := False;
  FdMounted := False;
  FlpSecLba := -1;
  If Not FdProbe Then Exit;
  FlpSpc := Mem[0:FlpSec + 13];
  FlpRes := MemW[0:FlpSec + 14];
  FlpNFat := Mem[0:FlpSec + 16];
  FlpRootN := MemW[0:FlpSec + 17];
  FlpSpf := MemW[0:FlpSec + 22];
  If (FlpSpc = 0) Or (FlpSpf = 0) Or (FlpSpf > 12) Then Exit;
  FlpLabel := '';
  For I := 0 To 10 Do FlpLabel := FlpLabel + Chr(Mem[0:FlpSec + 43 + I]);
  FlpSerial := MemL[0:FlpSec + 39];
  If Mem[0:FlpSec + 38] <> $29 Then
  Begin
    FlpLabel := ''; FlpSerial := 0;
  End;
  FlpRootLba := FlpRes + FlpNFat * FlpSpf;
  FlpDataLba := FlpRootLba + (FlpRootN * 32 + 511) Div 512;
  FlpClusN := (FdSecs - FlpDataLba) Div FlpSpc + 2;
  Fat16 := FlpClusN > 4085;
  For I := 0 To FlpSpf - 1 Do
    If Not FdXfer(FlpRes + I, FlpFat + I * 512) Then Exit;
  FdMounted := True;
  FlpMount := True;
End;

{ disquette changee (ligne DSKCHG) ou pas encore lue : la relire }
Function FlpReady : Boolean;
Begin
  FlpReady := False;
  If Not FdOk Then Exit;
  Port[$3F2] := $1C;
  If (Port[$3F7] And $80) <> 0 Then
  Begin
    FdMounted := False;
    FdSeek(1, 0);
    FdSeek(0, 0);
  End;
  If Not FdMounted Then FlpMount;
  FlpReady := FdMounted;
End;

Function FlpSector(Lba : LongInt) : LongInt;
Begin
  FlpSector := 0;
  If FlpSecLba <> Lba Then
  Begin
    FlpSecLba := -1;
    If Not FdXfer(Lba, FlpSec) Then Exit;
    FlpSecLba := Lba;
  End;
  FlpSector := FlpSec;
End;

Function FlpNext(C : LongInt) : LongInt;
Var O, V : LongInt;
Begin
  If Fat16 Then FlpNext := MemW[0:FlpFat + C * 2]
  Else
  Begin
    O := C * 3 Div 2;
    V := Mem[0:FlpFat + O] Or (Mem[0:FlpFat + O + 1] Shl 8);
    If (C And 1) <> 0 Then V := V Shr 4 Else V := V And $FFF;
    If V >= $FF8 Then V := $FFFF;
    FlpNext := V;
  End;
End;

{ entree Idx (32 octets) d'un repertoire (Clus 0 : racine) ; adresse
  ou 0 a la fin }
Function FlpDirEnt(Clus, Idx : LongInt) : LongInt;
Var Lba, N, C, A : LongInt;
Begin
  FlpDirEnt := 0;
  If Clus = 0 Then
  Begin
    If Idx >= FlpRootN Then Exit;
    Lba := FlpRootLba + Idx Div 16;
  End
  Else
  Begin
    N := Idx Div (16 * FlpSpc);
    C := Clus;
    While (N > 0) And (C >= 2) And (C < $FF0) Do
    Begin
      C := FlpNext(C);
      Dec(N);
    End;
    If (C < 2) Or (C >= $FF0) Then Exit;
    Lba := FlpDataLba + (C - 2) * FlpSpc + (Idx Div 16) Mod FlpSpc;
  End;
  A := FlpSector(Lba);
  If A = 0 Then Exit;
  A := A + (Idx Mod 16) * 32;
  If Mem[0:A] = 0 Then Exit;
  FlpDirEnt := A;
End;

Function FlpEntName(A : LongInt) : String;
Var N, E : String; I : LongInt;
Begin
  N := ''; E := '';
  For I := 0 To 7 Do If Mem[0:A + I] <> 32 Then N := N + Chr(Mem[0:A + I]);
  For I := 8 To 10 Do If Mem[0:A + I] <> 32 Then E := E + Chr(Mem[0:A + I]);
  If Mem[0:A] = 5 Then N[1] := Chr($E5);
  If E <> '' Then N := N + '.' + E;
  FlpEntName := N;
End;

{ entree utilisable (pas supprimee, pas d'etiquette ni de nom long) }
Function FlpEntOk(A : LongInt) : Boolean;
Begin
  FlpEntOk := (Mem[0:A] <> $E5) And ((Mem[0:A + 11] And 8) = 0);
End;

{ chercher A:\X\Y : cluster, attributs, taille, date ; Path complet }
Function FlpLookup(Path : String; Var Clus, Attr, Size, Time : LongInt) : Boolean;
Var Rest, Comp : String; P, I, A, C : LongInt; Found : Boolean;
Begin
  FlpLookup := False;
  If Not FlpReady Then Exit;
  Clus := 0; Attr := $10; Size := 0; Time := 0;
  Rest := Copy(Path, 4, 255);
  While Rest <> '' Do
  Begin
    P := Pos('\', Rest);
    If P > 0 Then
    Begin
      Comp := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 1, 255);
    End
    Else
    Begin
      Comp := Rest;
      Rest := '';
    End;
    If Comp = '' Then Continue;
    If (Attr And $10) = 0 Then Exit;
    C := Clus;
    Found := False;
    I := 0;
    A := FlpDirEnt(C, I);
    While (A <> 0) And Not Found Do
    Begin
      If FlpEntOk(A) And (FlpEntName(A) = Comp) Then
      Begin
        Found := True;
        Clus := MemW[0:A + 26];
        Attr := Mem[0:A + 11];
        Size := MemL[0:A + 28];
        Time := (MemW[0:A + 24] Shl 16) Or MemW[0:A + 22];
      End
      Else
      Begin
        Inc(I);
        A := FlpDirEnt(C, I);
      End;
    End;
    If Not Found Then Exit;
  End;
  FlpLookup := True;
End;

Function FlpPath(Path : String) : Boolean;
Begin
  FlpPath := FdOk And (Length(Path) >= 2) And (Path[1] = 'A') And (Path[2] = ':');
End;

{ lire N octets du fichier (1er cluster Clus, taille Size) a Pos }
Function FlpRead(Clus, Size, P0, Buf, N : LongInt) : LongInt;
Var Got, CB, K, C, Ofs, Chunk, A, Lba : LongInt;
Begin
  FlpRead := -1;
  If Not FlpReady Then Exit;
  If P0 + N > Size Then N := Size - P0;
  Got := 0;
  CB := FlpSpc * 512;
  While Got < N Do
  Begin
    K := (P0 + Got) Div CB;
    C := Clus;
    While (K > 0) And (C >= 2) And (C < $FF0) Do
    Begin
      C := FlpNext(C);
      Dec(K);
    End;
    If (C < 2) Or (C >= $FF0) Then Break;
    Ofs := (P0 + Got) Mod CB;
    Lba := FlpDataLba + (C - 2) * FlpSpc + Ofs Div 512;
    A := FlpSector(Lba);
    If A = 0 Then Exit;
    Chunk := 512 - Ofs Mod 512;
    If Chunk > N - Got Then Chunk := N - Got;
    MoveMem(A + Ofs Mod 512, Buf + Got, Chunk);
    Got := Got + Chunk;
  End;
  FlpRead := Got;
End;

{ Existence d'un chemin (volume IFS, ou disque virtuel puis CD-ROM) }
Function PathInfo(Path : String; Var Attr, Size, Time, Lba, RamIdx : LongInt) : Boolean;
Var R : LongInt;
Begin
  PathInfo := False;
  RamIdx := -1; Lba := 0;
  If FlpPath(Path) Then
  Begin
    RamIdx := -3;
    PathInfo := FlpLookup(Path, Lba, Attr, Size, Time);
    Exit;
  End;
  If IfsDrive(Path) >= 0 Then
  Begin
    RamIdx := -2;
    PathInfo := IfsStat(Path, Attr, Size, Time) = 0;
    Exit;
  End;
  If Length(Path) = 3 Then
  Begin
    Attr := FileAttrDirectory; Size := 0; Time := 0; Lba := RootLba;
    PathInfo := True;
    Exit;
  End;
  R := RamFind(Path);
  If R >= 0 Then
  Begin
    If RamFiles[R].Deleted Then Exit;
    RamIdx := R;
    Attr := RamFiles[R].Attr; Size := RamFiles[R].Size; Time := RamFiles[R].Time;
    PathInfo := True;
    Exit;
  End;
  PathInfo := IsoLookup(Path, Lba, Size, Attr, Time);
End;

Function IsDir(Path : String) : Boolean;
Var A, S, T, L, R : LongInt;
Begin
  IsDir := PathInfo(Path, A, S, T, L, R) And ((A And FileAttrDirectory) <> 0);
End;

{ Comparaison avec un masque DOS (* et ?) }
Function MatchMask(Name, Mask : String) : Boolean;
Var N, M : String; PN, PM : LongInt;

  Function Glob(S, P : String) : Boolean;
  Var I, J, StarI, StarJ : LongInt;
  Begin
    I := 1; J := 1; StarI := 0; StarJ := 0;
    While I <= Length(S) Do
    Begin
      If (J <= Length(P)) And ((P[J] = '?') Or (P[J] = S[I])) Then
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
        Glob := False;
        Exit;
      End;
    End;
    While (J <= Length(P)) And (P[J] = '*') Do Inc(J);
    Glob := J > Length(P);
  End;

Begin
  N := UpStr(Name); M := UpStr(Mask);
  If (M = '*.*') Or (M = '*') Or (M = '') Then
  Begin
    MatchMask := True;
    Exit;
  End;
  { NOM.EXT : comparer nom et extension separement (comme DOS) }
  PN := Pos('.', N); PM := Pos('.', M);
  If (PM > 0) And (N <> '.') And (N <> '..') Then
  Begin
    If PN = 0 Then
      MatchMask := Glob(N, Copy(M, 1, PM - 1)) And Glob('', Copy(M, PM + 1, 255))
    Else
      MatchMask := Glob(Copy(N, 1, PN - 1), Copy(M, 1, PM - 1)) And
                   Glob(Copy(N, PN + 1, 255), Copy(M, PM + 1, 255));
  End
  Else
    MatchMask := Glob(N, M);
End;

{ Contenu d'un fichier du disque virtuel : tas du noyau, ou memoire
  physique pour les gros fichiers (le tas ne compte que quelques Mo) }
Function RamAlloc(N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If N >= 65536 Then A := PAlloc(N);
  If A = 0 Then A := KAlloc(N);
  RamAlloc := A;
End;

Procedure RamFree(A : LongInt);
Begin
  If A >= PhysProcBase Then PFree(A) Else KFree(A);
End;

{ Agrandir le contenu d'un fichier du disque virtuel }
Function RamReserve(R, NewSize : LongInt) : Boolean;
Var NewCap, NewData : LongInt;
Begin
  RamReserve := True;
  If NewSize <= RamFiles[R].Cap Then Exit;
  NewCap := RamFiles[R].Cap * 2;
  If NewCap < NewSize Then NewCap := NewSize;
  If NewCap < 1024 Then NewCap := 1024;
  NewData := RamAlloc(NewCap);
  If NewData = 0 Then
  Begin
    RamReserve := False;
    Exit;
  End;
  FillMem(NewData, NewCap, 0);
  If RamFiles[R].Data <> 0 Then
  Begin
    MoveMem(RamFiles[R].Data, NewData, RamFiles[R].Size);
    RamFree(RamFiles[R].Data);
  End;
  RamFiles[R].Data := NewData;
  RamFiles[R].Cap := NewCap;
End;

{ ==================================================================== }
{ Partie 11 - Handles, chemins et repertoire courant                   }
{ ==================================================================== }

Function CurDir : String;
Begin
  If CurProc >= 0 Then CurDir := Procs[CurProc].CurDir Else CurDir := KernelDir;
End;

{ Chemin complet en majuscules : C:\REP\FICHIER (unite, ., .., / acceptes),
  avant JOIN et FSACCESS (repertoire courant d'un processus) }
Function FullPathR(Name : String; Up : Boolean) : String;
Var Base, Res, Comp : String; P : LongInt;
Begin
  If Up Then Name := UpStr(Trim(Name))
  Else
  Begin
    Name := Trim(Name);
    If (Length(Name) >= 2) And (Name[2] = ':') Then Name[1] := UpCase(Name[1]);
  End;
  For P := 1 To Length(Name) Do If Name[P] = '/' Then Name[P] := '\';
  If (Length(Name) >= 2) And (Name[2] = ':') Then
  Begin
    If Name[1] = Copy(CurDir, 1, 1) Then Base := CurDir Else Base := Name[1] + ':\';
    Name := Copy(Name, 3, 255);
  End
  Else
    Base := CurDir;
  If (Length(Name) > 0) And (Name[1] = '\') Then
  Begin
    Res := Copy(Base, 1, 3);
    Name := Copy(Name, 2, 255);
  End
  Else
    Res := Base;
  While Name <> '' Do
  Begin
    P := Pos('\', Name);
    If P > 0 Then
    Begin
      Comp := Copy(Name, 1, P - 1);
      Name := Copy(Name, P + 1, 255);
    End
    Else
    Begin
      Comp := Name; Name := '';
    End;
    If (Comp = '') Or (Comp = '.') Then Continue;
    If Comp = '..' Then
    Begin
      Res := ParentDir(Res);
      Continue;
    End;
    If Res[Length(Res)] <> '\' Then Res := Res + '\';
    Res := Res + Comp;
  End;
  FullPathR := Res;
End;

{ T (X:\ ou X:\REP) suivi du reste Rest (\..., au moins \) d'un chemin }
Function AliasJoin(T, Rest : String) : String;
Begin
  If Rest = '' Then Rest := '\';
  If T[Length(T)] = '\' Then AliasJoin := T + Copy(Rest, 2, 255)
  Else If Rest = '\' Then AliasJoin := T
  Else AliasJoin := T + Rest;
End;

{ Chemin reel d'un chemin complet : unites de FSACCESS (programme d'une
  session DOS), puis unites virtuelles de JOIN. Une unite cachee par
  FSACCESS devient ?: (unite non valide). }
Function AliasPath(Res : String) : String;
Var D : LongInt;
Begin
  AliasPath := Res;
  If (Length(Res) < 2) Or (Res[2] <> ':') Then Exit;
  D := Ord(UpCase(Res[1])) - 65;
  If (D < 0) Or (D > 25) Then Exit;
  If VmOn And (CurProc >= 0) And (CurProc = VmPid) And (FsaTgt[D] <> '') Then
  Begin
    If FsaTgt[D] = '!' Then
    Begin
      AliasPath := '?' + Copy(Res, 2, 255);
      Exit;
    End;
    Res := AliasJoin(FsaTgt[D], Copy(Res, 3, 255));
    D := Ord(Res[1]) - 65;
  End;
  If JoinTgt[D] <> '' Then Res := AliasJoin(JoinTgt[D], Copy(Res, 3, 255));
  AliasPath := Res;
End;

Function FullPathX(Name : String; Up : Boolean) : String;
Begin
  FullPathX := AliasPath(FullPathR(Name, Up));
End;

Function FullPath(Name : String) : String;
Begin
  FullPath := FullPathX(Name, True);
End;

{ Unite d'un volume IFS monte (3 = D:...), ou -1 }
Function IfsDrive(Path : String) : LongInt;
Var D : LongInt;
Begin
  IfsDrive := -1;
  If (Length(Path) >= 2) And (Path[2] = ':') Then
  Begin
    D := Ord(UpCase(Path[1])) - 65;
    { C: aussi, quand le systeme a demarre d'un disque dur (HPFS) }
    If (D >= 2) And (D <= 25) Then
      If IfsVols[D].Mounted Then IfsDrive := D;
  End;
End;

{ Chemin complet : en majuscules, sauf sur un volume IFS (HPFS conserve
  la casse des noms) }
Function FullPathOf(A : LongInt) : String;
Var S, P : String;
Begin
  S := PStr(A);
  P := FullPath(S);
  If IfsDrive(P) >= 0 Then P := FullPathX(S, False);
  FullPathOf := P;
End;

{ Unite C: (CD-ROM + disque virtuel) et volumes IFS montes }
Function DriveOk(Path : String) : Boolean;
Begin
  DriveOk := ((Length(Path) >= 3) And (Path[1] = 'C')) Or (IfsDrive(Path) >= 0) Or
             ((CdLetter >= 0) And (Length(Path) >= 3) And (UpCase(Path[1]) = Chr(65 + CdLetter))) Or
             ((Length(Path) >= 3) And FlpPath(Path) And FlpReady);
End;

Function FileSlot(H : LongInt) : LongInt;
Begin
  FileSlot := -1;
  If (H >= HFileBase) And (H < HFileBase + MaxFiles) Then
    If Files[H - HFileBase].Used Then FileSlot := H - HFileBase;
End;

Function NewFileSlot : LongInt;
Var I : LongInt;
Begin
  NewFileSlot := -1;
  For I := 0 To MaxFiles - 1 Do
    If Not Files[I].Used Then
    Begin
      Files[I].Used := True;
      Files[I].IsRam := False; Files[I].IsNul := False; Files[I].IsCon := False;
      Files[I].IsPrn := False; Files[I].PrnIdx := 0;
      Files[I].RamIdx := -1; Files[I].Lba := 0; Files[I].Size := 0; Files[I].Pos := 0;
      Files[I].CanWrite := False; Files[I].Time := 0;
      Files[I].Owner := CurProc;
      Files[I].Name := '';
      Files[I].IsIfs := False;
      Files[I].ShAcc := 0; Files[I].ShMode := 3;
      Files[I].IsFlp := False;
      NewFileSlot := I;
      Exit;
    End;
End;

Procedure SessSwap(NS : LongInt); Forward;

{ Sequences ANSI de la sortie d'un programme (DosWrite sur la console),
  comme ANSI ON d'OS/2 : ESC [ ... m (couleurs : 0 1 2 5 7 22 25 27,
  30-37, 39, 40-47, 49, 90-97, 100-107), J (effacer l'ecran ou une partie),
  K (effacer la ligne), H et f (placer le curseur), A B C D (deplacer),
  s et u (memoriser et retablir la position). Les octets de la sequence
  vont tels quels a la console serie et aux pseudo-terminaux (SerialPut),
  qui les interpretent eux-memes. }
Const
  AnsiCol : Array[0..7] Of Byte = (0, 4, 2, 6, 1, 5, 3, 7);

Var
  AnsiSt, AnsiSR, AnsiSC : LongInt;
  AnsiPar : String[47];

Procedure AnsiFill(P0, P1 : LongInt);
Var I : LongInt;
Begin
  If P0 < 0 Then P0 := 0;
  If P1 > ScrCols * ConRows Then P1 := ScrCols * ConRows;
  For I := P0 To P1 - 1 Do
    MemW[0:VideoBase + I * 2] := (TextAttr Shl 8) Or $20;
End;

Procedure AnsiDo(Fin : Char);
Var Ps : Array[0..7] Of LongInt; Np, I, V, A, P : LongInt; C : Char;
Begin
  Np := 0; V := -1;
  For I := 0 To 7 Do Ps[I] := -1;
  For I := 1 To Length(AnsiPar) Do
  Begin
    C := AnsiPar[I];
    If (C >= '0') And (C <= '9') Then
    Begin
      If V < 0 Then V := 0;
      If V < 10000 Then V := V * 10 + Ord(C) - 48;
    End
    Else If C = ';' Then
    Begin
      If Np < 8 Then Ps[Np] := V;
      Inc(Np);
      V := -1;
    End;
  End;
  If Np < 8 Then Ps[Np] := V;
  Inc(Np);
  If Np > 8 Then Np := 8;
  P := CurRow * ScrCols + CurCol;
  Case Fin Of
    'm' :
      For I := 0 To Np - 1 Do
      Begin
        V := Ps[I];
        If V < 0 Then V := 0;
        A := TextAttr;
        If V = 0 Then A := $07
        Else If V = 1 Then A := A Or 8
        Else If (V = 2) Or (V = 22) Then A := A And Not 8
        Else If V = 5 Then A := A Or $80
        Else If V = 25 Then A := A And $7F
        Else If (V = 7) Or (V = 27) Then A := (A And $88) Or ((A And 7) Shl 4) Or ((A Shr 4) And 7)
        Else If (V >= 30) And (V <= 37) Then A := (A And $F8) Or AnsiCol[V - 30]
        Else If V = 39 Then A := (A And $F8) Or 7
        Else If (V >= 40) And (V <= 47) Then A := (A And $8F) Or (AnsiCol[V - 40] Shl 4)
        Else If V = 49 Then A := A And $8F
        Else If (V >= 90) And (V <= 97) Then A := (A And $F0) Or AnsiCol[V - 90] Or 8
        Else If (V >= 100) And (V <= 107) Then A := (A And $0F) Or ((AnsiCol[V - 100] Or 8) Shl 4);
        TextAttr := A And $FF;
      End;
    'J' :
      Begin
        V := Ps[0];
        If V = 1 Then AnsiFill(0, P + 1)
        Else If V >= 2 Then
        Begin
          AnsiFill(0, ScrCols * ConRows);
          CurRow := 0; CurCol := 0;
        End
        Else AnsiFill(P, ScrCols * ConRows);
      End;
    'K' :
      Begin
        V := Ps[0];
        If V = 1 Then AnsiFill(CurRow * ScrCols, P + 1)
        Else If V >= 2 Then AnsiFill(CurRow * ScrCols, (CurRow + 1) * ScrCols)
        Else AnsiFill(P, (CurRow + 1) * ScrCols);
      End;
    'H', 'f' :
      Begin
        V := Ps[0]; If V < 1 Then V := 1;
        A := -1; If Np > 1 Then A := Ps[1];
        If A < 1 Then A := 1;
        CurRow := V - 1; CurCol := A - 1;
      End;
    'A', 'B', 'C', 'D' :
      Begin
        V := Ps[0]; If V < 1 Then V := 1;
        If Fin = 'A' Then CurRow := CurRow - V
        Else If Fin = 'B' Then CurRow := CurRow + V
        Else If Fin = 'C' Then CurCol := CurCol + V
        Else CurCol := CurCol - V;
      End;
    's' : Begin AnsiSR := CurRow; AnsiSC := CurCol; End;
    'u' : Begin CurRow := AnsiSR; CurCol := AnsiSC; End;
  End;
  If CurRow < 0 Then CurRow := 0;
  If CurRow > ConRows - 1 Then CurRow := ConRows - 1;
  If CurCol < 0 Then CurCol := 0;
  If CurCol > ScrCols - 1 Then CurCol := ScrCols - 1;
End;

Procedure ConWrite0(Buf, N : LongInt);
Var I : LongInt; C : Char;
Begin
  For I := 0 To N - 1 Do
  Begin
    C := Chr(Mem[0:Buf + I]);
    If AnsiSt = 0 Then
    Begin
      If C = #27 Then
      Begin
        AnsiSt := 1;
        SerialPut(C);
      End
      Else ConPutRaw(C);
    End
    Else If AnsiSt = 1 Then
    Begin
      { ESC [ : debut d'une sequence ; un autre caractere : ESC seul }
      SerialPut(C);
      If C = '[' Then
      Begin
        AnsiSt := 2;
        AnsiPar := '';
      End
      Else AnsiSt := 0;
    End
    Else
    Begin
      SerialPut(C);
      If ((C >= '0') And (C <= '9')) Or (C = ';') Or (C = '?') Or (C = '=') Then
      Begin
        If Length(AnsiPar) < 47 Then AnsiPar := AnsiPar + C;
      End
      Else
      Begin
        AnsiSt := 0;
        If ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Then AnsiDo(C);
      End;
    End;
  End;
  UpdateCursor;
End;

{ un processus passe dans une autre session (programme de PM lance depuis
  une invite de commandes) ecrit toujours dans la console de la session
  ou il a ete lance }
Procedure ConWrite(Buf, N : LongInt);
Var Old : LongInt;
Begin
  If (CurProc >= 0) And (Procs[CurProc].ConSess <> CurSess) And SUsed[Procs[CurProc].ConSess] Then
  Begin
    Old := CurSess;
    asm
      cli
    end;
    SessSwap(Procs[CurProc].ConSess);
    asm
      sti
    end;
    ConWrite0(Buf, N);
    asm
      cli
    end;
    SessSwap(Old);
    asm
      sti
    end;
  End
  Else ConWrite0(Buf, N);
End;

{ ==================================================================== }
{ Partie 11b - Systemes de fichiers installables (IFS)                 }
{ ==================================================================== }
{ Les fichiers des unites D: a Z: montees par un pilote IFS (HPFS.IFS)
  sont confies aux points d'entree FS_* du pilote, appeles selon la
  convention _System (parametres de droite a gauche, pile nettoyee par
  l'appelant). Les structures passees sont decrites dans DLL\HPFS.PAS. }

Var
  IfsArg   : Array[0..15] Of LongInt;
  IfsName  : Array[0..263] Of Byte;    { chemin ASCIIZ }
  IfsName2 : Array[0..263] Of Byte;
  IfsCd    : Array[0..271] Of Byte;    { CDFSI }
  IfsCdd   : Array[0..15] Of Byte;     { CDFSD }
  IfsInfo  : Array[0..511] Of Byte;
  IfsCnt   : LongInt;
  IfsAct   : LongInt;

{ Appeler le point d'entree Fn avec les N parametres de IfsArg }
Function IfsCall(Fn, N : LongInt) : LongInt;
Var R, A : LongInt;
Begin
  R := 1;
  A := LongInt(@IfsArg);
  If Fn <> 0 Then
  Begin
    asm
      push ebx
      push esi
      push edi
      mov ecx,N
      mov esi,A
    @lp:
      cmp ecx,0
      je @go
      dec ecx
      mov eax,ecx
      shl eax,2
      add eax,esi
      mov edx,[eax]
      push edx
      jmp @lp
    @go:
      mov eax,Fn
      call eax
      mov ecx,N
      shl ecx,2
      add esp,ecx
      mov R,eax
      pop edi
      pop esi
      pop ebx
    end;
  End;
  IfsCall := R;
End;

Procedure IfsArgs4(A0, A1, A2, A3 : LongInt);
Begin
  IfsArg[0] := A0; IfsArg[1] := A1; IfsArg[2] := A2; IfsArg[3] := A3;
End;

Procedure IfsArgs8(A4, A5, A6, A7 : LongInt);
Begin
  IfsArg[4] := A4; IfsArg[5] := A5; IfsArg[6] := A6; IfsArg[7] := A7;
End;

{ Preparer le chemin et le CDFSI d'une operation sur l'unite D }
Procedure IfsPrep(D : LongInt; Path : String);
Begin
  PutPStr(LongInt(@IfsName), Path, 260);
  FillMem(LongInt(@IfsCd), 272, 0);
  MemL[0:LongInt(@IfsCd)] := D;
  MemL[0:LongInt(@IfsCd) + 4] := -1;
  If Copy(CurDir, 1, 1) = Copy(Path, 1, 1) Then PutPStr(LongInt(@IfsCd) + 12, CurDir, 260)
  Else PutPStr(LongInt(@IfsCd) + 12, Copy(Path, 1, 2) + '\', 260);
  FillMem(LongInt(@IfsCdd), 16, 0);
End;

Function IfsOf(D : LongInt) : LongInt;
Begin
  IfsOf := IfsVols[D].Ifs;
End;

{ Attributs, taille et date (DOS) d'un chemin d'un volume IFS ; rend le
  code d'erreur OS/2 }
Function IfsStat(Path : String; Var Attr, Size, Time : LongInt) : LongInt;
Var D, R, A : LongInt;
Begin
  D := IfsDrive(Path);
  IfsPrep(D, Path);
  A := LongInt(@IfsInfo);
  IfsArgs4(0, LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName));
  IfsArgs8(-1, 1, A, 24);
  R := IfsCall(Ifss[IfsOf(D)].FPathInfo, 8);
  If R = 0 Then
  Begin
    Attr := MemL[0:A + 20];
    Size := MemL[0:A + 12];
    Time := (MemW[0:A + 8] Shl 16) Or MemW[0:A + 10];
  End;
  IfsStat := R;
End;

{ Operation sur un chemin : FS_DELETE, FS_RMDIR (4 parametres) }
Function IfsPathOp(Fn : LongInt; Path : String) : LongInt;
Var D : LongInt;
Begin
  D := IfsDrive(Path);
  IfsPrep(D, Path);
  IfsArgs4(LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName), -1);
  IfsPathOp := IfsCall(Fn, 4);
End;

{ Ouvrir ou creer un fichier d'un volume IFS dans l'entree H de Files }
Function IfsOpen(H : LongInt; Path : String; Access, Share, Disp : LongInt) : LongInt;
Var D, I, R, Mode, Flag : LongInt; Exists : Boolean;
Begin
  D := IfsDrive(Path);
  I := IfsOf(D);
  Files[H].IsIfs := True;
  Files[H].IfsDrv := D;
  FillMem(LongInt(@Files[H].Sffsi), 64, 0);
  FillMem(LongInt(@Files[H].Sffsd), 32, 0);
  MemL[0:LongInt(@Files[H].Sffsi) + 4] := D;
  If CurProc >= 0 Then MemL[0:LongInt(@Files[H].Sffsi) + 32] := Procs[CurProc].Serial
  Else MemL[0:LongInt(@Files[H].Sffsi) + 32] := 1;
  { acces et partage OS/2 }
  If ((Access And $40000000) <> 0) And ((Access And $80000000) <> 0) Then Mode := 2
  Else If (Access And $40000000) <> 0 Then Mode := 1
  Else Mode := 0;
  Case Share And 3 Of
    0 : Mode := Mode Or $10;
    1 : Mode := Mode Or $20;
    2 : Mode := Mode Or $30;
  Else
    Mode := Mode Or $40;
  End;
  MemL[0:LongInt(@Files[H].Sffsi)] := Mode;
  Case Disp Of
    1 : Flag := $10;          { CREATE_NEW }
    2 : Flag := $12;          { CREATE_ALWAYS }
    3 : Flag := $01;          { OPEN_EXISTING }
    4 : Flag := $11;          { OPEN_ALWAYS }
    5 : Flag := $02;          { TRUNCATE_EXISTING }
  Else
    Flag := $01;
  End;
  IfsPrep(D, Path);
  IfsArgs4(LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName), -1);
  IfsArgs8(LongInt(@Files[H].Sffsi), LongInt(@Files[H].Sffsd), Mode, Flag);
  IfsArg[8] := LongInt(@IfsAct);
  IfsArg[9] := 0;
  IfsArg[10] := 0;
  IfsArg[11] := LongInt(@IfsCnt);
  R := IfsCall(Ifss[I].FOpen, 12);
  If R = 110 Then
  Begin
    { ERROR_OPEN_FAILED : le fichier existe (CREATE_NEW) ou n'existe pas }
    If Disp = 1 Then R := ErrFileExists Else R := ErrFileNotFound;
  End;
  If R = 0 Then
  Begin
    Files[H].CanWrite := (Mode And 7) <> 0;
    Files[H].Time := MemL[0:LongInt(@Files[H].Sffsi) + 16];
  End
  Else
    Files[H].IsIfs := False;
  IfsOpen := R;
End;

Function IfsClose(F : LongInt) : LongInt;
Var I, D, R : LongInt;
Begin
  D := Files[F].IfsDrv;
  I := IfsOf(D);
  IfsArgs4(2, 0, LongInt(@Files[F].Sffsi), LongInt(@Files[F].Sffsd));
  R := IfsCall(Ifss[I].FClose, 4);
  IfsArg[0] := D; IfsArg[1] := 0;
  IfsCall(Ifss[I].FFlush, 2);
  Files[F].IsIfs := False;
  IfsClose := R;
End;

{ FS_READ / FS_WRITE : N octets ; rend le code et le nombre traite }
Function IfsRW(F, Buf, N : LongInt; Wr : Boolean; Var Done : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  I := IfsOf(Files[F].IfsDrv);
  IfsCnt := N;
  IfsArgs4(LongInt(@Files[F].Sffsi), LongInt(@Files[F].Sffsd), Buf, LongInt(@IfsCnt));
  IfsArg[4] := 0;
  If Wr Then R := IfsCall(Ifss[I].FWrite, 5) Else R := IfsCall(Ifss[I].FRead, 5);
  Done := IfsCnt;
  IfsRW := R;
End;

{ Fermer les fichiers et recherches IFS d'un processus termine }
Procedure IfsProcessExit(Pid : LongInt);
Var I, J, Serial : LongInt;
Begin
  For I := 0 To MaxFiles - 1 Do
    If Files[I].Used And (Files[I].Owner = Pid) And Files[I].IsIfs Then IfsClose(I);
  For I := 0 To MaxFinds - 1 Do
    If Finds[I].Used And (Finds[I].Owner = Pid) And Finds[I].IsIfs Then
    Begin
      IfsArg[0] := LongInt(@Finds[I].Fsfsi); IfsArg[1] := LongInt(@Finds[I].Fsfsd);
      IfsCall(Ifss[IfsOf(Finds[I].IfsDrv)].FFindClose, 2);
      Finds[I].IsIfs := False;
    End;
  If Pid >= 0 Then Serial := Procs[Pid].Serial Else Serial := 1;
  For J := 0 To NIfs - 1 Do
  Begin
    IfsArg[0] := 0; IfsArg[1] := Serial; IfsArg[2] := 0;
    IfsCall(Ifss[J].FExit, 3);
  End;
End;

{ FSH_DOVOLIO(Op, fAllowed, hVPB, pData, pcSec, iSec) : service offert
  aux pilotes IFS : lire (Op bit 0 = 0) ou ecrire *pcSec secteurs du
  volume hVPB a partir du secteur iSec ; *pcSec <- secteurs traites. }
Function FSH_DoVolIO(Op, Allowed, HVpb, PData, PcSec, ISec : LongInt) : LongInt;
Var R, N : LongInt;
Begin
  If (HVpb < 0) Or (HVpb > 25) Then R := ErrInvalidDrive
  Else If IfsVols[HVpb].Blk < 0 Then R := ErrInvalidDrive
  Else
  Begin
    N := MemL[0:PcSec];
    R := BlkIO(IfsVols[HVpb].Blk, Op, ISec, N, PData);
    If R <> 0 Then MemL[0:PcSec] := 0;
  End;
  FSH_DoVolIO := R;
End;

{ ==================================================================== }
{ Partie 12 - Couche API (exportee sous le nom DOSCALLS.DLL)           }
{ ==================================================================== }
{ Ces procedures sont appelees par le runtime de OS2PC (dans le noyau et
  dans les programmes). Les noms et l'ordre des parametres sont ceux de
  l'API Win32 que le runtime utilise ; les pointeurs sont des adresses
  lineaires (LongInt). }

{ --- Processus et memoire --- }

Function GetStdHandle(N : LongInt) : LongInt;
Begin
  Case N Of
    -10 : GetStdHandle := HStdIn;
    -11 : GetStdHandle := HStdOut;
    -12 : GetStdHandle := HStdErr;
  Else
    GetStdHandle := -1;
  End;
End;

{ SetStdHandle(N, H) : rediriger la sortie standard (N = -11) du
  processus vers le fichier H (HStdOut : retour a la console), ou son
  entree standard (N = -10) depuis le fichier H (HStdIn ou 0 : retour
  au clavier ; tube de CMD.EXE : DIR | SORT). Les processus lances
  ensuite heritent de la redirection. }
Function SetStdHandle(N, H : LongInt) : LongInt;
Begin
  SetStdHandle := 0;
  If (N = -10) And (CurProc >= 0) Then
  Begin
    If (H = HStdIn) Or (H = 0) Then Procs[CurProc].StdInH := 0
    Else If FileSlot(H) >= 0 Then Procs[CurProc].StdInH := H
    Else
    Begin
      LastError := ErrInvalidHandle;
      Exit;
    End;
    SetStdHandle := 1;
    Exit;
  End;
  If (N <> -11) Or (CurProc < 0) Then
  Begin
    LastError := ErrInvalidHandle;
    Exit;
  End;
  If (H = HStdOut) Or (H = 0) Then Procs[CurProc].StdOutH := 0
  Else If FileSlot(H) >= 0 Then Procs[CurProc].StdOutH := H
  Else
  Begin
    LastError := ErrInvalidHandle;
    Exit;
  End;
  SetStdHandle := 1;
End;

Function GetProcessHeap : LongInt;
Begin
  GetProcessHeap := 1;
End;

Function XBlkAlloc(Size : LongInt) : LongInt; Forward;
Function XBlkFree(A : LongInt) : Boolean; Forward;
Function XBlkSize(A : LongInt) : LongInt; Forward;
Function ArAlloc(Size : LongInt) : LongInt; Forward;
Function ArFree(A : LongInt) : Boolean; Forward;
Function ArSize(A : LongInt) : LongInt; Forward;

{ tas d'un processus (GetMem, New des programmes OS2PC) : les blocs de
  64 Ko et plus sont de grands blocs du processus (memoire physique
  au-dela de 16 Mo, comme DosAllocMem). Le tas du noyau ne compte que
  quelques Mo, partages par tout le systeme : un processus y prend au
  plus KUseMax octets, le reste de ses petits blocs vient de ses arenes
  (Partie 9, memoire physique au-dela de 16 Mo). Sans cette limite, un
  gros programme (OS2PC.EXE compilant un jeu) epuisait le tas du noyau :
  GetMem rendait alors Nil et le systeme entier manquait de memoire.
  64 Ko par processus (et non 256 Ko) : avec quatre ou cinq programmes
  ouverts (bureau, Norton Commander, Pascal/4 Developer...), 256 Ko
  chacun suffisaient a remplir le tas du noyau, et le systeme ne pouvait
  plus charger une DLL (erreur 127), lire un programme (erreur 8) ni
  construire la table des pages d'un nouveau processus. }
Const
  KUseMax = 65536;

Function HeapAlloc(Heap, Flags, Size : LongInt) : LongInt;
Var A : LongInt;
Begin
  { un octet de plus : une chaine d'OS2PC finit par un NUL apres ses
    caracteres, et l'idiome de Turbo Pascal GetMem(P, Length(S) + 1);
    P^ := S (SORT, FIND...) ecrit donc un octet au-dela du bloc. Quand
    Length(S) + 1 est un multiple de 16, ce NUL ecrasait l'en-tete du
    bloc suivant du tas du noyau : le reste du tas etait perdu (unite C:
    pleine, erreur 8 au chargement des programmes). }
  Size := Size + 1;
  If Size >= 4096 Then TraceEv(8, 1, 'allocation de ' + IntStr(Size) + ' octets (tas ' + IntStr(Heap) + ')');
  If (Heap = 1) And (Size >= 65536) Then
  Begin
    A := XBlkAlloc(Size);
    If A <> 0 Then
    Begin
      HeapAlloc := A;
      Exit;
    End;
  End;
  A := 0;
  If (Heap = 1) And (CurProc >= 0) And (KUse[CurProc] + Size > KUseMax) Then
    A := ArAlloc(Size);
  If A <> 0 Then
  Begin
    If (Flags And 8) <> 0 Then FillMem(A, Size, 0);
    HeapAlloc := A;
    Exit;
  End;
  A := KAlloc(Size);
  { tas du noyau plein : arenes du processus }
  If (A = 0) And (Heap = 1) And (CurProc >= 0) Then
  Begin
    A := ArAlloc(Size);
    If (A <> 0) And ((Flags And 8) <> 0) Then FillMem(A, Size, 0);
    HeapAlloc := A;
    Exit;
  End;
  If A <> 0 Then
  Begin
    { tas 2 : memoire partagee (DLL, DosAllocSharedMem), jamais liberee a
      la fin du processus ; sinon liberee a la fin du processus }
    If (Heap = 2) Or (CurProc < 0) Then MemL[0:A - 8] := -1
    Else
    Begin
      MemL[0:A - 8] := CurProc;
      KUse[CurProc] := KUse[CurProc] + MemL[0:A - 12];
    End;
    If (Flags And 8) <> 0 Then FillMem(A, Size, 0);
  End;
  HeapAlloc := A;
End;

Function HeapFree(Heap, Flags, A : LongInt) : LongInt;
Var O : LongInt;
Begin
  If A <> 0 Then
    If Not ArFree(A) Then
      If Not XBlkFree(A) Then
      Begin
        If KBlockSize(A) >= 0 Then
        Begin
          O := MemL[0:A - 8];
          If (O >= 0) And (O < MaxProcs) Then
          Begin
            KUse[O] := KUse[O] - MemL[0:A - 12];
            If KUse[O] < 0 Then KUse[O] := 0;
          End;
        End;
        KFree(A);
      End;
  HeapFree := 1;
End;

Function HeapSize(Heap, Flags, A : LongInt) : LongInt;
Begin
  If ArSize(A) >= 0 Then HeapSize := ArSize(A)
  Else If XBlkSize(A) > 0 Then HeapSize := XBlkSize(A)
  Else HeapSize := KBlockSize(A);
End;

Function SetUnhandledExceptionFilter(F : LongInt) : LongInt;
Begin
  If CurProc >= 0 Then
  Begin
    SetUnhandledExceptionFilter := Procs[CurProc].Filter;
    Procs[CurProc].Filter := F;
  End
  Else
  Begin
    SetUnhandledExceptionFilter := ExcFilter;
    ExcFilter := F;
  End;
End;

Function GetLastError : LongInt;
Begin
  GetLastError := LastError;
End;

Function GetVersion : LongInt;
Begin
  { comme OS/2 2.x : DosVersion rend 20.00 }
  GetVersion := 20;
End;

Function ModuleHandleByName(Name : String) : LongInt; Forward;

Function GetModuleHandleA(Name : LongInt) : LongInt;
Begin
  If Name <> 0 Then
    GetModuleHandleA := ModuleHandleByName(PStr(Name))
  Else If (CurProc >= 0) And (Procs[CurProc].ImgBase <> 0) Then GetModuleHandleA := Procs[CurProc].ImgBase
  Else If CurProc >= 0 Then GetModuleHandleA := ProcWinBase
  Else GetModuleHandleA := $00100000;
End;

Function GetCommandLineA : LongInt;
Begin
  If CurProc >= 0 Then GetCommandLineA := Procs[CurProc].CmdBuf
  Else GetCommandLineA := LongInt(@KCmdLine);
End;

Function GetEnvironmentStringsA : LongInt;
Begin
  GetEnvironmentStringsA := LongInt(@EnvBlock);
End;

{ Chercher NOM= dans l'environnement ; rend l'adresse de la valeur ou 0 }
Function EnvFind(Name : String) : LongInt;
Var P, Q : LongInt; S : String;
Begin
  EnvFind := 0;
  P := 0;
  While (P < EnvSize) And (EnvBlock[P] <> 0) Do
  Begin
    S := PStr(LongInt(@EnvBlock) + P);
    Q := Pos('=', S);
    If (Q > 0) And (UpStr(Copy(S, 1, Q - 1)) = UpStr(Name)) Then
    Begin
      EnvFind := LongInt(@EnvBlock) + P + Q;
      Exit;
    End;
    P := P + Length(S) + 1;
    { une variable de plus de 255 caracteres }
    While (P < EnvSize) And (EnvBlock[P - 1] <> 0) Do Inc(P);
  End;
End;

Function GetEnvironmentVariableA(Name, Buf, Size : LongInt) : LongInt;
Var A : LongInt; S : String;
Begin
  A := EnvFind(PStr(Name));
  If A = 0 Then
  Begin
    LastError := 203;
    GetEnvironmentVariableA := 0;
    Exit;
  End;
  S := PStr(A);
  If Length(S) + 1 > Size Then
    GetEnvironmentVariableA := Length(S) + 1
  Else
  Begin
    PutPStr(Buf, S, Size);
    GetEnvironmentVariableA := Length(S);
  End;
End;

{ Definir NOM=VALEUR dans l'environnement (CONFIG.SYS) }
Procedure EnvSet(AName, AValue : String);
Var P, Q, L : LongInt; S, Item, Name, Value : String;
Begin
  { copies locales : les parametres peuvent designer l'anneau des
    resultats de fonctions chaine du runtime }
  Name := AName; Value := AValue;
  { retirer l'ancienne valeur }
  P := 0;
  While (P < EnvSize) And (EnvBlock[P] <> 0) Do
  Begin
    S := PStr(LongInt(@EnvBlock) + P);
    L := Length(S) + 1;
    Q := Pos('=', S);
    If (Q > 0) And (UpStr(Copy(S, 1, Q - 1)) = UpStr(Name)) Then
    Begin
      MoveMem(LongInt(@EnvBlock) + P + L, LongInt(@EnvBlock) + P, EnvSize - P - L);
      EnvSize := EnvSize - L;
    End
    Else
      P := P + L;
  End;
  If Value = '' Then Exit;
  Item := UpStr(Name) + '=' + Value;
  If EnvSize + Length(Item) + 2 > SizeOf(EnvBlock) Then Exit;
  PutPStr(LongInt(@EnvBlock) + EnvSize - 1, Item, 256);
  EnvSize := EnvSize + Length(Item) + 1;
  EnvBlock[EnvSize - 1] := 0;
End;

{ --- Temps --- }

Function GetTickCount : LongInt;
Begin
  GetTickCount := Ticks * 10;
End;

Procedure Sleep(Ms : LongInt);
Begin
  KDelay(Ms);
End;

{ millisecondes de GetLocalTime : comptees depuis le changement de seconde
  du RTC (Ticks Mod 100 n'etait pas aligne sur la seconde : l'heure pouvait
  reculer d'une fraction de seconde, et MASM affichait une duree de 86399 s) }
Var GltSec, GltTick0 : LongInt;

Procedure GetLocalTime(P : LongInt);
Var Ms : LongInt;
Begin
  ReadRtc;
  If (RtcSec <> GltSec) Or (Ticks - GltTick0 > 200) Or (Ticks < GltTick0) Then
  Begin
    { seconde nouvelle (ou appel apres une longue pause : phase inconnue,
      on repart de 0, ce qui garde l'heure croissante) }
    GltTick0 := Ticks;
    GltSec := RtcSec;
  End;
  Ms := (Ticks - GltTick0) * 10;
  If Ms > 990 Then Ms := 990;
  MemW[0:P] := RtcYear;
  MemW[0:P + 2] := RtcMonth;
  MemW[0:P + 4] := RtcDow;
  MemW[0:P + 6] := RtcDay;
  MemW[0:P + 8] := RtcHour;
  MemW[0:P + 10] := RtcMin;
  MemW[0:P + 12] := RtcSec;
  MemW[0:P + 14] := Ms;
End;

Function ToBcd(V : LongInt) : LongInt;
Begin
  If (CmosRead($0B) And 4) <> 0 Then ToBcd := V
  Else ToBcd := ((V Div 10) Shl 4) Or (V Mod 10);
End;

Procedure CmosWrite(R, V : LongInt);
Begin
  Port[$70] := R;
  Port[$71] := V;
End;

Function SetLocalTime(P : LongInt) : LongInt;
Var Y : LongInt;
Begin
  Y := MemW[0:P];
  If (Y >= 1980) And (MemW[0:P + 2] >= 1) And (MemW[0:P + 2] <= 12) And
     (MemW[0:P + 6] >= 1) And (MemW[0:P + 6] <= 31) Then
  Begin
    CmosWrite($09, ToBcd(Y Mod 100));
    CmosWrite($08, ToBcd(MemW[0:P + 2]));
    CmosWrite($07, ToBcd(MemW[0:P + 6]));
  End;
  If (MemW[0:P + 8] <= 23) And (MemW[0:P + 10] <= 59) And (MemW[0:P + 12] <= 59) Then
  Begin
    CmosWrite($04, ToBcd(MemW[0:P + 8]));
    CmosWrite($02, ToBcd(MemW[0:P + 10]));
    CmosWrite($00, ToBcd(MemW[0:P + 12]));
  End;
  SetLocalTime := 1;
End;

{ Les FILETIME du noyau contiennent directement la date et l'heure DOS
  (mot double bas) et la signature 'OS2T' (mot double haut). }
Function FileTimeToLocalFileTime(Src, Dst : LongInt) : LongInt;
Var A, B : LongInt;
Begin
  A := MemL[0:Src]; B := MemL[0:Src + 4];
  MemL[0:Dst] := A; MemL[0:Dst + 4] := B;
  FileTimeToLocalFileTime := 1;
End;

Function LocalFileTimeToFileTime(Src, Dst : LongInt) : LongInt;
Begin
  LocalFileTimeToFileTime := FileTimeToLocalFileTime(Src, Dst);
End;

Function FileTimeToDosDateTime(Ft, PDate, PTime : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := MemL[0:Ft];
  MemW[0:PDate] := (T Shr 16) And $FFFF;
  MemW[0:PTime] := T And $FFFF;
  FileTimeToDosDateTime := 1;
End;

Function DosDateTimeToFileTime(DDate, DTime, Ft : LongInt) : LongInt;
Begin
  MemL[0:Ft] := ((DDate And $FFFF) Shl 16) Or (DTime And $FFFF);
  MemL[0:Ft + 4] := $5432534F;
  DosDateTimeToFileTime := 1;
End;

{ --- Console --- }

{ terminal de la console serie : couleurs en sequences ANSI (l'ordre des
  couleurs du texte VGA, bleu-vert-rouge, est l'inverse de celui d'ANSI) }
Procedure SerAttr(A : LongInt);
Const Ansi : Array[0..7] Of Byte = (0, 4, 2, 6, 1, 5, 3, 7);
Var F, B : LongInt;
Begin
  If Not TermOn Or SerialMute Then Exit;
  If A = $07 Then
  Begin
    SerOut(#27'[0m');
    Exit;
  End;
  F := Ansi[A And 7]; B := Ansi[(A Shr 4) And 7];
  If (A And 8) <> 0 Then F := F + 90 Else F := F + 30;
  SerOut(#27'[0;' + IntStr(F) + ';' + IntStr(B + 40) + 'm');
End;

{ terminal de la console serie : deplacement du curseur (relatif : le
  terminal fait defiler comme la console) }
Procedure SerMove(OR0, OC0 : LongInt);
Var K : LongInt; T : String;
Begin
  If Not TermOn Or SerialMute Then Exit;
  If (CurRow = OR0) And (CurCol = OC0) Then Exit;
  T := '';
  If CurRow < OR0 Then T := #27'[' + IntStr(OR0 - CurRow) + 'A'
  Else For K := OR0 + 1 To CurRow Do T := T + #10;
  If CurCol < OC0 Then T := T + #13;
  If (CurCol < OC0) And (CurCol > 0) Then T := T + #27'[' + IntStr(CurCol) + 'C'
  Else If CurCol > OC0 Then T := T + #27'[' + IntStr(CurCol - OC0) + 'C';
  SerOut(T);
End;

Function SetConsoleTextAttribute(H, Attr : LongInt) : LongInt;
Begin
  If (Attr And $FF) <> TextAttr Then SerAttr(Attr And $FF);
  TextAttr := Attr And $FF;
  SetConsoleTextAttribute := 1;
End;

Function SetConsoleCursorPosition(H, Coord : LongInt) : LongInt;
Var OR0, OC0 : LongInt;
Begin
  OR0 := CurRow; OC0 := CurCol;
  CurCol := Coord And $FFFF;
  CurRow := (Coord Shr 16) And $FFFF;
  If CurCol >= ScrCols Then CurCol := ScrCols - 1;
  If CurRow >= ConRows Then CurRow := ConRows - 1;
  SerMove(OR0, OC0);
  UpdateCursor;
  SetConsoleCursorPosition := 1;
End;

Function GetConsoleScreenBufferInfo(H, P : LongInt) : LongInt;
Begin
  MemW[0:P] := ScrCols;       MemW[0:P + 2] := ConRows;
  MemW[0:P + 4] := CurCol;    MemW[0:P + 6] := CurRow;
  MemW[0:P + 8] := TextAttr;
  MemW[0:P + 10] := 0;        MemW[0:P + 12] := 0;
  MemW[0:P + 14] := ScrCols - 1; MemW[0:P + 16] := ConRows - 1;
  MemW[0:P + 18] := ScrCols;  MemW[0:P + 20] := ConRows;
  GetConsoleScreenBufferInfo := 1;
End;

{ Hauteur de la zone de defilement de la console (80 colonnes, 1 a 25
  lignes) : les lignes du bas restent libres pour l'application (zone des
  touches de fonction de FKA.DLL). Retablie a la fin du processus. }
Function SetConsoleScreenBufferSize(H, Size : LongInt) : LongInt;
Var Rows : LongInt;
Begin
  SetConsoleScreenBufferSize := 0;
  Rows := (Size Shr 16) And $FFFF;
  If (Rows < 1) Or (Rows > ScrRows) Or ((Size And $FFFF) <> ScrCols) Then
  Begin
    LastError := ErrInvalidParam;
    Exit;
  End;
  ConRows := Rows;
  If Rows < ScrRows Then ConRowsOwner := CurProc Else ConRowsOwner := -2;
  While CurRow >= ConRows Do
  Begin
    ScrollUp;
    Dec(CurRow);
  End;
  UpdateCursor;
  SetConsoleScreenBufferSize := 1;
End;

Function FillConsoleOutputCharacterA(H, Ch, Len, Coord, PWritten : LongInt) : LongInt;
Var P, I : LongInt;
Begin
  P := ((Coord Shr 16) And $FFFF) * ScrCols + (Coord And $FFFF);
  { terminal de la console serie : ecran efface, fin de ligne effacee }
  If TermOn And ((Ch And $FF) = 32) Then
    If (P = 0) And (Len >= ScrCols * ConRows) Then SerOut(#27'[H'#27'[2J')
    Else If (P = CurRow * ScrCols + CurCol) And ((P Mod ScrCols) + Len >= ScrCols) Then SerOut(#27'[K');
  I := 0;
  While (I < Len) And (P + I < ScrCols * ScrRows) Do
  Begin
    Mem[0:VideoBase + (P + I) * 2] := Ch And $FF;
    Inc(I);
  End;
  If PWritten <> 0 Then MemL[0:PWritten] := I;
  FillConsoleOutputCharacterA := 1;
End;

Function FillConsoleOutputAttribute(H, Attr, Len, Coord, PWritten : LongInt) : LongInt;
Var P, I : LongInt;
Begin
  P := ((Coord Shr 16) And $FFFF) * ScrCols + (Coord And $FFFF);
  I := 0;
  While (I < Len) And (P + I < ScrCols * ScrRows) Do
  Begin
    Mem[0:VideoBase + (P + I) * 2 + 1] := Attr And $FF;
    Inc(I);
  End;
  If PWritten <> 0 Then MemL[0:PWritten] := I;
  FillConsoleOutputAttribute := 1;
End;

{ Deplacer un rectangle de l'ecran ; les cellules liberees prennent Fill }
Function ScrollConsoleScreenBufferA(H, PRect, PClip, Dest, PFill : LongInt) : LongInt;
Var L, T, R, B, DX, DY, W, Hh, X, Y, Tmp, FillCell, SX, SY : LongInt;
Begin
  ScrollConsoleScreenBufferA := 1;
  L := MemW[0:PRect]; T := MemW[0:PRect + 2];
  R := MemW[0:PRect + 4]; B := MemW[0:PRect + 6];
  If R >= ScrCols Then R := ScrCols - 1;
  If B >= ScrRows Then B := ScrRows - 1;
  DX := Dest And $FFFF; DY := (Dest Shr 16) And $FFFF;
  W := R - L + 1; Hh := B - T + 1;
  If (W <= 0) Or (Hh <= 0) Then Exit;
  FillCell := (MemW[0:PFill + 2] Shl 8) Or (MemW[0:PFill] And $FF);
  Tmp := KAlloc(W * Hh * 2);
  If Tmp = 0 Then Exit;
  For Y := 0 To Hh - 1 Do
    MoveMem(VideoBase + ((T + Y) * ScrCols + L) * 2, Tmp + Y * W * 2, W * 2);
  { liberer la source }
  For Y := T To B Do
    For X := L To R Do
      MemW[0:VideoBase + (Y * ScrCols + X) * 2] := FillCell;
  { recopier a la destination }
  For Y := 0 To Hh - 1 Do
  Begin
    SY := DY + Y;
    If (SY >= 0) And (SY < ScrRows) Then
      For X := 0 To W - 1 Do
      Begin
        SX := DX + X;
        If (SX >= 0) And (SX < ScrCols) Then
          MemW[0:VideoBase + (SY * ScrCols + SX) * 2] := MemW[0:Tmp + (Y * W + X) * 2];
      End;
  End;
  KFree(Tmp);
End;

Function GetConsoleMode(H, PMode : LongInt) : LongInt;
Begin
  If PMode <> 0 Then MemL[0:PMode] := 7;
  GetConsoleMode := 1;
End;

Function SetConsoleMode(H, Mode : LongInt) : LongInt;
Begin
  SetConsoleMode := 1;
End;

Function FlushConsoleInputBuffer(H : LongInt) : LongInt;
Begin
  KbdTail := KbdHead;
  FlushConsoleInputBuffer := 1;
End;

{ Code de touche virtuelle Win32 d'apres le code de balayage }
Function VirtKey(Sc, Ch : LongInt) : LongInt;
Begin
  Case Sc Of
    $48 : VirtKey := $26; $50 : VirtKey := $28; $4B : VirtKey := $25; $4D : VirtKey := $27;
    $47 : VirtKey := $24; $4F : VirtKey := $23; $49 : VirtKey := $21; $51 : VirtKey := $22;
    $52 : VirtKey := $2D; $53 : VirtKey := $2E; $1C : VirtKey := $0D; $01 : VirtKey := $1B;
    $0E : VirtKey := $08; $0F : VirtKey := $09; $39 : VirtKey := $20;
    $3B..$44 : VirtKey := $70 + Sc - $3B;
  Else
    If (Ch >= Ord('a')) And (Ch <= Ord('z')) Then VirtKey := Ch - 32
    Else VirtKey := Ch;
  End;
End;

{ Remplir un INPUT_RECORD (20 octets) avec la touche K }
Procedure MakeKeyRecord(P, K : LongInt);
Var St : LongInt;
Begin
  FillMem(P, 20, 0);
  MemW[0:P] := 1;                             { KEY_EVENT }
  MemL[0:P + 4] := 1;                         { touche enfoncee }
  MemW[0:P + 8] := 1;
  MemW[0:P + 10] := VirtKey((K Shr 8) And $FF, K And $FF);
  MemW[0:P + 12] := (K Shr 8) And $FF;
  Mem[0:P + 14] := K And $FF;
  St := 0;
  If KbdShift Then St := St Or $10;
  If KbdCtrl Then St := St Or $08;
  If KbdAlt Then St := St Or $02;
  MemL[0:P + 16] := St;
End;

Function GetNumberOfConsoleInputEvents(H, PCount : LongInt) : LongInt;
Begin
  MemL[0:PCount] := (KbdHead - KbdTail + 64) And 63;
  GetNumberOfConsoleInputEvents := 1;
End;

Function PeekConsoleInputA(H, P, N, PRead : LongInt) : LongInt;
Begin
  { relachements et changements d'etat (moniteurs, KBDCALLS) ecartes }
  If KbdMode = 0 Then
    While KeyAvail And ((KbdXt[KbdTail] And $60000) <> 0) Do KbdTail := (KbdTail + 1) And 63;
  If KeyAvail And (N > 0) Then
  Begin
    MakeKeyRecord(P, KbdBuf[KbdTail]);
    MemL[0:PRead] := 1;
  End
  Else
    MemL[0:PRead] := 0;
  PeekConsoleInputA := 1;
End;

Function ReadConsoleInputA(H, P, N, PRead : LongInt) : LongInt;
Begin
  MakeKeyRecord(P, GetKey);
  MemL[0:PRead] := 1;
  ReadConsoleInputA := 1;
End;

{ --- Fichiers --- }

{ SHARE : acces et partage d'un fichier ; 0, 32 (violation de partage)
  ou 36 (espace de partage epuise, /F de SHARE) }
Function ShareCheck(Slot : LongInt; Path : String; Access, Share : LongInt) : LongInt;
Var I, Acc, Tot, R : LongInt; U : String;
Begin
  R := 0;
  Acc := 0;
  If (Access And $80000000) <> 0 Then Acc := Acc Or 1;
  If (Access And $40000000) <> 0 Then Acc := Acc Or 2;
  If (Access And $10000000) <> 0 Then Acc := 3;
  If Acc = 0 Then Acc := 1;
  Files[Slot].ShAcc := Acc;
  Files[Slot].ShMode := Share And 3;
  If ShareOn Then
  Begin
    U := UpStr(Path);
    Tot := Length(U) + 11;
    For I := 0 To MaxFiles - 1 Do
      If Files[I].Used And (I <> Slot) Then
      Begin
        Tot := Tot + Length(Files[I].Name) + 11;
        If (R = 0) And (UpStr(Files[I].Name) = U) Then
        Begin
          { chacun doit permettre l'acces de l'autre }
          If (Acc And Not Files[I].ShMode) <> 0 Then R := 32
          Else If (Files[I].ShAcc And Not (Share And 3)) <> 0 Then R := 32;
        End;
      End;
    If (R = 0) And (Tot > ShareSpace) Then R := 36;
    If R <> 0 Then TraceEv(4, 3, 'partage refuse ' + U);
  End;
  ShareCheck := R;
End;

Function CreateFileA(PName, Access, Share, Sec, Disp, Flags, Templ : LongInt) : LongInt;
Var Path, Nm : String; H, R, Attr, Size, Time, Lba, Ram : LongInt; Exists, Wr : Boolean;
Begin
  CreateFileA := -1;
  Nm := UpStr(Trim(PStr(PName)));
  TraceEv(4, 1, Nm);
  H := NewFileSlot;
  If H < 0 Then
  Begin
    LastError := ErrTooManyOpen;
    Exit;
  End;
  Wr := (Access And $40000000) <> 0;
  { peripheriques }
  If (Nm = 'CON') Or (Nm = 'CON:') Then
  Begin
    Files[H].IsCon := True; Files[H].CanWrite := True; Files[H].Name := 'CON';
    CreateFileA := HFileBase + H;
    Exit;
  End;
  If (Nm = 'NUL') Or (Nm = 'NUL:') Then
  Begin
    Files[H].IsNul := True; Files[H].CanWrite := True; Files[H].Name := 'NUL';
    CreateFileA := HFileBase + H;
    Exit;
  End;
  If (Length(Nm) = 5) And (Nm[5] = ':') And (Copy(Nm, 1, 3) = 'LPT') Then Nm := Copy(Nm, 1, 4);
  If (Nm = 'PRN') Or (Nm = 'PRN:') Or (Nm = 'LPT1') Or (Nm = 'LPT2') Or (Nm = 'LPT3') Then
  Begin
    { imprimante : port parallele }
    Files[H].IsPrn := True; Files[H].CanWrite := True;
    If (Nm = 'PRN') Or (Nm = 'PRN:') Then Files[H].PrnIdx := 0
    Else Files[H].PrnIdx := Ord(Nm[4]) - Ord('1');
    Files[H].Name := Nm;
    CreateFileA := HFileBase + H;
    Exit;
  End;
  Path := FullPath(Nm);
  Files[H].Name := Path;
  R := ShareCheck(H, Path, Access, Share);
  If R <> 0 Then
  Begin
    Files[H].Used := False;
    LastError := R;
    Exit;
  End;
  If IfsDrive(Path) >= 0 Then
  Begin
    { volume IFS : FS_OPENCREATE }
    Path := FullPathOf(PName);
    Files[H].Name := Path;
    R := IfsOpen(H, Path, Access, Share, Disp);
    If R <> 0 Then
    Begin
      Files[H].Used := False;
      LastError := R;
      Exit;
    End;
    CreateFileA := HFileBase + H;
    Exit;
  End;
  If Not DriveOk(Path) Then
  Begin
    Files[H].Used := False;
    LastError := ErrPathNotFound;
    Exit;
  End;
  Exists := PathInfo(Path, Attr, Size, Time, Lba, Ram);
  If Exists And ((Attr And FileAttrDirectory) <> 0) Then
  Begin
    Files[H].Used := False;
    LastError := ErrAccessDenied;
    Exit;
  End;
  { 1 CREATE_NEW, 2 CREATE_ALWAYS, 3 OPEN_EXISTING, 4 OPEN_ALWAYS, 5 TRUNCATE_EXISTING }
  If (Disp = 3) Or (Disp = 5) Then
    If Not Exists Then
    Begin
      Files[H].Used := False;
      LastError := ErrFileNotFound;
      Exit;
    End;
  If (Disp = 1) And Exists Then
  Begin
    Files[H].Used := False;
    LastError := ErrFileExists;
    Exit;
  End;
  If FlpPath(Path) And (Not Exists Or Wr Or (Disp = 2) Or (Disp = 5)) Then
  Begin
    { disquette A: : lecture seule }
    Files[H].Used := False;
    If Exists Then LastError := 19 Else LastError := ErrFileNotFound;
    Exit;
  End;
  If Exists And (Ram < 0) Then
  Begin
    { fichier du CD-ROM ou de la disquette : lecture seule }
    Files[H].IsFlp := Ram = -3;
    If Wr Or (Disp = 2) Or (Disp = 5) Then
    Begin
      Files[H].Used := False;
      LastError := ErrAccessDenied;
      Exit;
    End;
    Files[H].Lba := Lba; Files[H].Size := Size; Files[H].Time := Time;
    CreateFileA := HFileBase + H;
    Exit;
  End;
  If Not Exists Then
  Begin
    If Not IsDir(ParentDir(Path)) Then
    Begin
      Files[H].Used := False;
      LastError := ErrPathNotFound;
      Exit;
    End;
    R := RamFind(Path);
    If R >= 0 Then
    Begin
      { reutiliser une entree supprimee }
      RamFiles[R].Deleted := False; RamFiles[R].Size := 0;
      RamFiles[R].Attr := FileAttrArchive; RamFiles[R].Time := DosNow;
    End
    Else
      R := RamNew(Path, FileAttrArchive);
    If R < 0 Then
    Begin
      Files[H].Used := False;
      LastError := ErrTooManyOpen;
      Exit;
    End;
    Ram := R;
  End;
  If (Disp = 2) Or (Disp = 5) Then
  Begin
    RamFiles[Ram].Size := 0;
    RamFiles[Ram].Time := DosNow;
  End;
  If Wr And ((RamFiles[Ram].Attr And FileAttrReadOnly) <> 0) Then
  Begin
    Files[H].Used := False;
    LastError := ErrAccessDenied;
    Exit;
  End;
  Files[H].IsRam := True; Files[H].RamIdx := Ram;
  Files[H].CanWrite := Wr;
  Files[H].Time := RamFiles[Ram].Time;
  CreateFileA := HFileBase + H;
End;

{ SHARE : verrous de regions de fichiers (DosSetFileLocks, INT 21h 5Ch) }
Function FilePosOf(F : LongInt) : LongInt;
Begin
  If Files[F].IsIfs Then FilePosOf := MemL[0:LongInt(@Files[F].Sffsi) + 24]
  Else FilePosOf := Files[F].Pos;
End;

{ une autre poignee du meme fichier verrouille-t-elle [Off, Off+Len[ ? }
Function LockConflict(F, Off, Len : LongInt) : Boolean;
Var I : LongInt; U : String;
Begin
  LockConflict := False;
  If (LkUsed = 0) Or (Len <= 0) Then Exit;
  U := UpStr(Files[F].Name);
  For I := 0 To LkUsed - 1 Do
    If (LkFile[I] <> F) And Files[LkFile[I]].Used Then
      If (Off < LkOff[I] + LkLen[I]) And (LkOff[I] < Off + Len) Then
        If UpStr(Files[LkFile[I]].Name) = U Then
        Begin
          LockConflict := True;
          Exit;
        End;
End;

Procedure LockDel(I : LongInt);
Begin
  LkFile[I] := LkFile[LkUsed - 1]; LkOwner[I] := LkOwner[LkUsed - 1];
  LkOff[I] := LkOff[LkUsed - 1]; LkLen[I] := LkLen[LkUsed - 1];
  LkUsed := LkUsed - 1;
End;

Procedure LockFreeSlot(F : LongInt);
Var I : LongInt;
Begin
  I := 0;
  While I < LkUsed Do
    If LkFile[I] = F Then LockDel(I) Else I := I + 1;
End;

{ verrouiller (Lock) ou deverrouiller une region : 0, 6, 33, 36, 158 }
Function LockRegion(H, Off, Len : LongInt; Lock : Boolean) : LongInt;
Var F, I, Max : LongInt;
Begin
  LockRegion := 0;
  F := FileSlot(H);
  If F < 0 Then
  Begin
    LockRegion := 6;
    Exit;
  End;
  If Len <= 0 Then Exit;
  If Not Lock Then
  Begin
    For I := 0 To LkUsed - 1 Do
      If (LkFile[I] = F) And (LkOff[I] = Off) And (LkLen[I] = Len) Then
      Begin
        LockDel(I);
        TraceEv(4, 5, 'deverrouille ' + Files[F].Name);
        Exit;
      End;
    LockRegion := 158;
    Exit;
  End;
  If LockConflict(F, Off, Len) Then
  Begin
    LockRegion := 33;
    Exit;
  End;
  For I := 0 To LkUsed - 1 Do
    If (LkFile[I] = F) And (Off < LkOff[I] + LkLen[I]) And (LkOff[I] < Off + Len) Then
    Begin
      LockRegion := 33;
      Exit;
    End;
  Max := 256;
  If ShareOn And (ShareLocks < Max) Then Max := ShareLocks;
  If LkUsed >= Max Then
  Begin
    LockRegion := 36;
    Exit;
  End;
  LkFile[LkUsed] := F; LkOwner[LkUsed] := CurProc;
  LkOff[LkUsed] := Off; LkLen[LkUsed] := Len;
  LkUsed := LkUsed + 1;
  TraceEv(4, 4, 'verrouille ' + Files[F].Name);
End;

Function CloseHandle(H : LongInt) : LongInt;
Var F : LongInt;
Begin
  CloseHandle := 1;
  F := FileSlot(H);
  If F >= 0 Then
  Begin
    If Files[F].IsIfs Then IfsClose(F);
    If LkUsed > 0 Then LockFreeSlot(F);
    Files[F].Used := False;
    Exit;
  End;
  If (H >= HProcBase) And (H < HProcBase + MaxProcs) Then
  Begin
    Procs[H - HProcBase].HandleOpen := False;
    If Not Procs[H - HProcBase].Running And Not Procs[H - HProcBase].MemLive Then
      Procs[H - HProcBase].Used := False;
    Exit;
  End;
  If (H >= HThreadBase) And (H < HThreadBase + MaxProcs) Then Exit;
  If (H = HStdIn) Or (H = HStdOut) Or (H = HStdErr) Then Exit;
  LastError := ErrInvalidHandle;
  CloseHandle := 0;
End;

{ Point de preemption au retour d'une lecture ou d'une ecriture (ReadFile,
  WriteFile) appelee par le code d'un programme. La minuterie ne preempte
  une tache que si elle l'interrompt dans le code de son programme ; un
  programme qui fait surtout des entrees/sorties (PASCAL4 ecrivant le
  programme traduit : des milliers de petites ecritures, chacune attendue
  dans le noyau par AhciCmd ou HdWait) est presque toujours interrompu dans
  le noyau et gardait le processeur : sur un disque lent (VirtualBox sans
  antememoire de l'hote), souris, clavier et bureau figes une dizaine de
  secondes a chaque compilation. Ici, quand la tranche de temps est
  epuisee, la tache cede le processeur comme si la minuterie l'avait
  interrompue juste apres l'appel : seulement pour un appel venu du code du
  programme (Ret : adresse de retour dans l'appelant du thunk _TPX_ de
  l'exportation ; pas d'une DLL ni du noyau), d'un
  programme preemptible (pas de PM), interruptions permises (pas dans le
  filtre d'exception appele par Trap). }
Procedure IoPreempt(Ret : LongInt);
Var Fl : LongInt;
Begin
  If (NTasks <= 1) Or (CurTask <= 0) Or (CurProc < 0) Then Exit;
  If Procs[CurProc].NoPreempt And Not TkPreOk[CurTask] Then Exit;
  If Ticks - SliceStart < TkSlice[CurTask] Then Exit;
  If Not (((Ret >= ProcWinBase) And (Ret < ProcWinBase + ProcWinSize)) Or
          ((Procs[CurProc].ImgBase <> 0) And (Ret >= Procs[CurProc].ImgBase) And
           (Ret < Procs[CurProc].ImgBase + Procs[CurProc].ImageSize))) Then Exit;
  Fl := 0;
  asm
    pushfd
    pop eax
    mov Fl,eax
  end;
  If (Fl And $200) = 0 Then Exit;
  Yield;
End;

Function SetFilePointer(H, Dist, PHigh, Method : LongInt) : LongInt; Forward;

{ Entree standard du processus courant : 0 (clavier) ou handle de
  fichier (SetStdHandle -10, cote droit d'un tube de CMD.EXE) }
Function StdInTarget : LongInt;
Var T : LongInt;
Begin
  T := 0;
  If CurProc >= 0 Then T := Procs[CurProc].StdInH;
  If (T <> 0) And (FileSlot(T) < 0) Then T := 0;     { fichier ferme }
  StdInTarget := T;
End;

Function ReadFile(H, Buf, N, PRead, Ovl : LongInt) : LongInt;
Var F, Got, A, Sect, Ofs, Chunk, Ram, IR : LongInt; S : String; Ret : LongInt;
    Redir : Boolean; K : LongInt;
Begin
  ReadFile := 1;
  Got := 0;
  If LkUsed > 0 Then
  Begin
    F := FileSlot(H);
    If F >= 0 Then
      If LockConflict(F, FilePosOf(F), N) Then
      Begin
        LastError := 33;
        If PRead <> 0 Then MemL[0:PRead] := 0;
        ReadFile := 0;
        Exit;
      End;
  End;
  { entree standard redirigee (tube de CMD.EXE) : lire le fichier ; 0
    octet lu a sa fin (fin de fichier pour le programme) }
  Redir := False;
  If H = HStdIn Then
    If StdInTarget <> 0 Then Begin H := StdInTarget; Redir := True; End;
  If (H = HStdIn) Or ((FileSlot(H) >= 0) And Files[FileSlot(H)].IsCon) Then
  Begin
    { lecture de la console en mode ligne : echo, edition, CR LF final }
    If Not LineReady Then
    Begin
      ReadLine(S);
      If (Length(S) > 0) And (S[1] = #26) Then
      Begin
        { Ctrl+Z puis Entree : fin de fichier (0 octet lu), comme OS/2 }
        If PRead <> 0 Then MemL[0:PRead] := 0;
        Exit;
      End;
      LineBuf := S + #13#10;
      LinePos := 1;
      LineReady := True;
    End;
    While (Got < N) And (LinePos <= Length(LineBuf)) Do
    Begin
      Mem[0:Buf + Got] := Ord(LineBuf[LinePos]);
      Inc(Got); Inc(LinePos);
    End;
    If LinePos > Length(LineBuf) Then LineReady := False;
  End
  Else
  Begin
    F := FileSlot(H);
    If F < 0 Then
    Begin
      LastError := ErrInvalidHandle;
      If PRead <> 0 Then MemL[0:PRead] := 0;
      ReadFile := 0;
      Exit;
    End;
    If Files[F].IsIfs Then
    Begin
      IR := IfsRW(F, Buf, N, False, Got);
      If IR <> 0 Then
      Begin
        LastError := IR;
        ReadFile := 0;
      End;
    End
    Else If Files[F].IsNul Or Files[F].IsPrn Then
      Got := 0
    Else If Files[F].IsFlp Then
    Begin
      Got := FlpRead(Files[F].Lba, Files[F].Size, Files[F].Pos, Buf, N);
      If Got < 0 Then
      Begin
        Got := 0;
        LastError := ErrNotReady;
        ReadFile := 0;
      End;
      Files[F].Pos := Files[F].Pos + Got;
    End
    Else If Files[F].IsRam Then
    Begin
      Ram := Files[F].RamIdx;
      Got := RamFiles[Ram].Size - Files[F].Pos;
      If Got > N Then Got := N;
      If Got < 0 Then Got := 0;
      MoveMem(RamFiles[Ram].Data + Files[F].Pos, Buf, Got);
      Files[F].Pos := Files[F].Pos + Got;
    End
    Else
    Begin
      While (Got < N) And (Files[F].Pos < Files[F].Size) Do
      Begin
        Sect := Files[F].Pos Div 2048;
        Ofs := Files[F].Pos Mod 2048;
        A := CdSector(Files[F].Lba + Sect);
        If A = 0 Then
        Begin
          LastError := ErrNotReady;
          ReadFile := 0;
          Break;
        End;
        Chunk := 2048 - Ofs;
        If Chunk > N - Got Then Chunk := N - Got;
        If Chunk > Files[F].Size - Files[F].Pos Then Chunk := Files[F].Size - Files[F].Pos;
        MoveMem(A + Ofs, Buf + Got, Chunk);
        Got := Got + Chunk;
        Files[F].Pos := Files[F].Pos + Chunk;
      End;
    End;
  End;
  { entree standard redirigee : mode ligne, comme la console (une lecture
    rend au plus une ligne, LF compris) ; le reste est relu ensuite }
  If Redir And (Got > 1) Then
  Begin
    K := 0;
    While (K < Got) And (Mem[0:Buf + K] <> 10) Do Inc(K);
    If K < Got - 1 Then
    Begin
      SetFilePointer(H, (K + 1) - Got, 0, 1);
      Got := K + 1;
    End;
  End;
  If PRead <> 0 Then MemL[0:PRead] := Got;
  { adresse de retour dans l'appelant du thunk _TPX_ (programme, DLL ou noyau) }
  asm
    mov eax,[ebp]
    mov eax,[eax+4]
    mov Ret,eax
  end;
  IoPreempt(Ret);
End;

{ Sortie standard du processus courant : 0 (console) ou handle de
  fichier (SetStdHandle, redirection > de CMD) }
Function StdOutTarget : LongInt;
Var T : LongInt;
Begin
  T := 0;
  If CurProc >= 0 Then T := Procs[CurProc].StdOutH;
  If (T <> 0) And (FileSlot(T) < 0) Then T := 0;     { fichier ferme }
  StdOutTarget := T;
End;

Function WriteFile(H, Buf, N, PWritten, Ovl : LongInt) : LongInt;
Var F, Ram, IR, Done, Ret : LongInt;
Begin
  WriteFile := 1;
  If LkUsed > 0 Then
  Begin
    F := FileSlot(H);
    If F >= 0 Then
      If LockConflict(F, FilePosOf(F), N) Then
      Begin
        LastError := 33;
        If PWritten <> 0 Then MemL[0:PWritten] := 0;
        WriteFile := 0;
        Exit;
      End;
  End;
  If H = HStdOut Then
    If StdOutTarget <> 0 Then H := StdOutTarget;
  If (H = HStdOut) Or (H = HStdErr) Then
    ConWrite(Buf, N)
  Else
  Begin
    F := FileSlot(H);
    If F < 0 Then
    Begin
      LastError := ErrInvalidHandle;
      WriteFile := 0;
      N := 0;
    End
    Else If Files[F].IsCon Then
      ConWrite(Buf, N)
    Else If Files[F].IsIfs Then
    Begin
      IR := IfsRW(F, Buf, N, True, Done);
      N := Done;
      If IR <> 0 Then
      Begin
        LastError := IR;
        WriteFile := 0;
      End;
    End
    Else If Files[F].IsNul Then
    Else If Files[F].IsPrn Then
    Begin
      Done := PrnWrite(Files[F].PrnIdx, Buf, N);
      If Done < 0 Then
      Begin
        LastError := ErrNotReady;
        WriteFile := 0;
        N := 0;
      End
      Else
        N := Done;
    End
    Else If Not (Files[F].IsRam And Files[F].CanWrite) Then
    Begin
      LastError := ErrAccessDenied;
      WriteFile := 0;
      N := 0;
    End
    Else
    Begin
      Ram := Files[F].RamIdx;
      If Not RamReserve(Ram, Files[F].Pos + N) Then
      Begin
        LastError := ErrNotEnoughMem;
        WriteFile := 0;
        N := 0;
      End
      Else
      Begin
        MoveMem(Buf, RamFiles[Ram].Data + Files[F].Pos, N);
        Files[F].Pos := Files[F].Pos + N;
        If Files[F].Pos > RamFiles[Ram].Size Then RamFiles[Ram].Size := Files[F].Pos;
        RamFiles[Ram].Time := DosNow;
      End;
    End;
  End;
  { le runtime passe parfois l'adresse en lpOverlapped (INT 21h AH=02h) }
  If PWritten <> 0 Then MemL[0:PWritten] := N;
  { adresse de retour dans l'appelant du thunk _TPX_ (programme, DLL ou noyau) }
  asm
    mov eax,[ebp]
    mov eax,[eax+4]
    mov Ret,eax
  end;
  IoPreempt(Ret);
End;

Function WriteConsoleA(H, Buf, N, PWritten, Res : LongInt) : LongInt;
Begin
  ConWrite(Buf, N);
  If PWritten <> 0 Then MemL[0:PWritten] := N;
  WriteConsoleA := 1;
End;

Function FileSizeOf(F : LongInt) : LongInt;
Begin
  If Files[F].IsIfs Then FileSizeOf := MemL[0:LongInt(@Files[F].Sffsi) + 20]
  Else If Files[F].IsRam Then FileSizeOf := RamFiles[Files[F].RamIdx].Size
  Else FileSizeOf := Files[F].Size;
End;

Function SetFilePointer(H, Dist, PHigh, Method : LongInt) : LongInt;
Var F, NP, R : LongInt;
Begin
  If H = HStdIn Then
    If StdInTarget <> 0 Then H := StdInTarget;   { entree redirigee (tube) }
  F := FileSlot(H);
  If F < 0 Then
  Begin
    LastError := ErrInvalidHandle;
    SetFilePointer := -1;
    Exit;
  End;
  If Files[F].IsIfs Then
  Begin
    IfsArgs4(LongInt(@Files[F].Sffsi), LongInt(@Files[F].Sffsd), Dist, Method);
    IfsArg[4] := 0;
    R := IfsCall(Ifss[IfsOf(Files[F].IfsDrv)].FSeek, 5);
    If R <> 0 Then
    Begin
      LastError := R;
      SetFilePointer := -1;
      Exit;
    End;
    NP := MemL[0:LongInt(@Files[F].Sffsi) + 24];
    Files[F].Pos := NP;
    If PHigh <> 0 Then MemL[0:PHigh] := 0;
    LastError := 0;
    SetFilePointer := NP;
    Exit;
  End;
  Case Method Of
    0 : NP := Dist;
    1 : NP := Files[F].Pos + Dist;
    2 : NP := FileSizeOf(F) + Dist;
  Else
    NP := -1;
  End;
  If NP < 0 Then
  Begin
    LastError := 131;
    SetFilePointer := -1;
    Exit;
  End;
  Files[F].Pos := NP;
  If PHigh <> 0 Then MemL[0:PHigh] := 0;
  LastError := 0;
  SetFilePointer := NP;
End;

Function GetFileSize(H, PHigh : LongInt) : LongInt;
Var F : LongInt;
Begin
  If H = HStdIn Then
    If StdInTarget <> 0 Then H := StdInTarget;   { entree redirigee (tube) }
  F := FileSlot(H);
  If PHigh <> 0 Then MemL[0:PHigh] := 0;
  If F < 0 Then GetFileSize := -1 Else GetFileSize := FileSizeOf(F);
End;

Function SetEndOfFile(H : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  SetEndOfFile := 0;
  F := FileSlot(H);
  If F >= 0 Then
    If Files[F].IsIfs Then
    Begin
      IfsArgs4(LongInt(@Files[F].Sffsi), LongInt(@Files[F].Sffsd), MemL[0:LongInt(@Files[F].Sffsi) + 24], 0);
      R := IfsCall(Ifss[IfsOf(Files[F].IfsDrv)].FNewSize, 4);
      If R = 0 Then SetEndOfFile := 1 Else LastError := R;
      Exit;
    End;
  If (F < 0) Or Not Files[F].IsRam Then Exit;
  If Files[F].Pos < RamFiles[Files[F].RamIdx].Size Then
    RamFiles[Files[F].RamIdx].Size := Files[F].Pos;
  SetEndOfFile := 1;
End;

Function FlushFileBuffers(H : LongInt) : LongInt;
Var F : LongInt;
Begin
  FlushFileBuffers := 1;
  F := FileSlot(H);
  If F >= 0 Then
    If Files[F].IsIfs Then
    Begin
      IfsArgs4(0, 0, LongInt(@Files[F].Sffsi), LongInt(@Files[F].Sffsd));
      If IfsCall(Ifss[IfsOf(Files[F].IfsDrv)].FCommit, 4) <> 0 Then FlushFileBuffers := 0;
    End;
End;

Function GetFileTime(H, PCreate, PAccess, PWrite : LongInt) : LongInt;
Var F, T : LongInt;
Begin
  GetFileTime := 0;
  F := FileSlot(H);
  If F < 0 Then Exit;
  T := Files[F].Time;
  If Files[F].IsRam Then T := RamFiles[Files[F].RamIdx].Time;
  If Files[F].IsIfs Then T := MemL[0:LongInt(@Files[F].Sffsi) + 16];
  If PWrite <> 0 Then DosDateTimeToFileTime(T Shr 16, T, PWrite);
  If PCreate <> 0 Then DosDateTimeToFileTime(T Shr 16, T, PCreate);
  If PAccess <> 0 Then DosDateTimeToFileTime(T Shr 16, T, PAccess);
  GetFileTime := 1;
End;

Function SetFileTime(H, PCreate, PAccess, PWrite : LongInt) : LongInt;
Var F, T, A : LongInt;
Begin
  SetFileTime := 0;
  F := FileSlot(H);
  If (F >= 0) And (PWrite <> 0) Then
    If Files[F].IsIfs Then
    Begin
      T := MemL[0:PWrite];
      A := LongInt(@IfsInfo);
      FillMem(A, 24, 0);
      MemW[0:A + 8] := (T Shr 16) And $FFFF;
      MemW[0:A + 10] := T And $FFFF;
      MemL[0:A + 20] := MemL[0:LongInt(@Files[F].Sffsi) + 52];
      IfsArgs4(1, LongInt(@Files[F].Sffsi), LongInt(@Files[F].Sffsd), 1);
      IfsArgs8(A, 24, 0, 0);
      If IfsCall(Ifss[IfsOf(Files[F].IfsDrv)].FFileInfo, 7) = 0 Then
      Begin
        MemL[0:LongInt(@Files[F].Sffsi) + 16] := T;
        SetFileTime := 1;
      End;
      Exit;
    End;
  If (F < 0) Or Not Files[F].IsRam Or (PWrite = 0) Then Exit;
  RamFiles[Files[F].RamIdx].Time := MemL[0:PWrite];
  SetFileTime := 1;
End;

Function GetFileAttributesA(PName : LongInt) : LongInt;
Var Path : String; A, S, T, L, R : LongInt;
Begin
  Path := FullPath(PStr(PName));
  If DriveOk(Path) And PathInfo(Path, A, S, T, L, R) Then
    GetFileAttributesA := A
  Else
  Begin
    LastError := ErrFileNotFound;
    GetFileAttributesA := -1;
  End;
End;

Function SetFileAttributesA(PName, Attr : LongInt) : LongInt;
Var Path : String; R, D, A : LongInt;
Begin
  SetFileAttributesA := 0;
  Path := FullPath(PStr(PName));
  If FlpPath(Path) Then
  Begin
    LastError := 19;          { disquette protegee en ecriture (lecture seule) }
    Exit;
  End;
  D := IfsDrive(Path);
  If D >= 0 Then
  Begin
    IfsPrep(D, FullPathOf(PName));
    A := Attr And $27;
    IfsArgs4(1, LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName));
    IfsArg[4] := -1;
    IfsArg[5] := LongInt(@A);
    R := IfsCall(Ifss[IfsOf(D)].FFileAttr, 6);
    If R = 0 Then SetFileAttributesA := 1 Else LastError := R;
    Exit;
  End;
  R := RamFind(Path);
  If (R < 0) Or RamFiles[R].Deleted Then
  Begin
    If GetFileAttributesA(PName) <> -1 Then LastError := ErrAccessDenied;
    Exit;
  End;
  RamFiles[R].Attr := (Attr And $27) Or (RamFiles[R].Attr And FileAttrDirectory);
  SetFileAttributesA := 1;
End;

Function MoveFileA(PSrc, PDst : LongInt) : LongInt; Forward;
Function CreateDirectoryA(PName, Sec : LongInt) : LongInt; Forward;
Function DeleteFileA(PName : LongInt) : LongInt; Forward;

{ UNDELETE : repertoires DELDIR (SET DELDIR=C:\DELETE,512;D:\DELETE,512;).
  Un fichier supprime est deplace dans <DELDIR>\xxxxxxxx.DEL et une ligne
  "xxxxxxxx|chemin d'origine|taille|AAAA-MM-JJ HH:MM" est ajoutee a
  <DELDIR>\DELDIR.LST ; au-dela de la limite (Ko), les plus anciens sont
  supprimes pour de bon. }
Var
  DlH, DlLen, DlPos : LongInt;
  DlBuf : Array[0..511] Of Byte;

Function DlLine(Var S : String) : Boolean;
Var C, Got : LongInt;
Begin
  S := '';
  DlLine := False;
  While True Do
  Begin
    If DlPos >= DlLen Then
    Begin
      Got := 0;
      If ReadFile(DlH, LongInt(@DlBuf), 512, LongInt(@Got), 0) = 0 Then Got := 0;
      DlLen := Got; DlPos := 0;
      If Got <= 0 Then
      Begin
        DlLine := S <> '';
        Exit;
      End;
    End;
    C := DlBuf[DlPos]; DlPos := DlPos + 1;
    DlLine := True;
    If C = 10 Then Exit;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  End;
End;

Procedure DlWrite(H : LongInt; S : String);
Var W : LongInt;
Begin
  S := S + #13#10;
  WriteFile(H, LongInt(@S[1]), Length(S), LongInt(@W), 0);
End;

{ taille (4e champ... 3e) d'une ligne de DELDIR.LST }
Function DlField(S : String; N : LongInt) : String;
Var P : LongInt;
Begin
  While N > 1 Do
  Begin
    P := Pos('|', S);
    If P = 0 Then S := '' Else Delete(S, 1, P);
    N := N - 1;
  End;
  P := Pos('|', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  DlField := S;
End;

{ repertoire DELDIR de l'unite de Path ('' si aucun) et sa limite en Ko }
Function DelDirOf(Path : String; Var Lim : LongInt) : String;
Var A, P, E2 : LongInt; E, It, Dir : String;
Begin
  DelDirOf := '';
  Lim := 512;
  A := EnvFind('DELDIR');
  If (A = 0) Or (Length(Path) < 2) Then Exit;
  E := UpStr(PStr(A));
  Dir := '';
  While (E <> '') And (Dir = '') Do
  Begin
    P := Pos(';', E);
    If P = 0 Then P := Length(E) + 1;
    It := Trim(Copy(E, 1, P - 1));
    Delete(E, 1, P);
    If (Length(It) > 2) And (It[1] = UpCase(Path[1])) And (It[2] = ':') Then
    Begin
      P := Pos(',', It);
      If P > 0 Then
      Begin
        Val(Trim(Copy(It, P + 1, 10)), Lim, E2);
        If (E2 <> 0) Or (Lim <= 0) Then Lim := 512;
        It := Copy(It, 1, P - 1);
      End;
      Dir := It;
    End;
  End;
  If (Dir <> '') And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
  DelDirOf := Dir;
End;

{ retirer les plus anciens fichiers de DELDIR tant que le total depasse Lim Ko }
Procedure DelPurge(Dir : String; Lim : LongInt);
Var Tot, Sz, E, K, Skip, H2 : LongInt; S : String; B1, B2 : Array[0..263] Of Byte;
Begin
  PutPStr(LongInt(@B1), Dir + '\DELDIR.LST', 260);
  DlH := CreateFileA(LongInt(@B1), $80000000, 3, 0, 3, $80, 0);
  If DlH = -1 Then Exit;
  DlLen := 0; DlPos := 0; Tot := 0;
  While DlLine(S) Do
  Begin
    Val(DlField(S, 3), Sz, E);
    If E = 0 Then Tot := Tot + Sz;
  End;
  CloseHandle(DlH);
  If Tot <= Lim * 1024 Then Exit;
  { premiere passe : supprimer les plus anciens }
  DlH := CreateFileA(LongInt(@B1), $80000000, 3, 0, 3, $80, 0);
  If DlH = -1 Then Exit;
  DlLen := 0; DlPos := 0; Skip := 0;
  PutPStr(LongInt(@B2), Dir + '\DELDIR.TMP', 260);
  H2 := CreateFileA(LongInt(@B2), $40000000, 3, 0, 2, $80, 0);
  While DlLine(S) Do
  Begin
    Val(DlField(S, 3), Sz, E);
    If E <> 0 Then Sz := 0;
    If (Tot > Lim * 1024) And (DlField(S, 1) <> '') Then
    Begin
      Tot := Tot - Sz;
      Skip := Skip + 1;
      PutPStr(LongInt(@B2), Dir + '\' + DlField(S, 1) + '.DEL', 260);
      DelForce := True;
      DeleteFileA(LongInt(@B2));
      DelForce := False;
    End
    Else If H2 <> -1 Then DlWrite(H2, S);
  End;
  CloseHandle(DlH);
  If H2 <> -1 Then
  Begin
    CloseHandle(H2);
    DelForce := True;
    DeleteFileA(LongInt(@B1));
    DelForce := False;
    PutPStr(LongInt(@B2), Dir + '\DELDIR.TMP', 260);
    MoveFileA(LongInt(@B2), LongInt(@B1));
  End;
  K := Skip;
  TraceEv(4, 6, 'DELDIR purge ' + IntStr(K));
End;

{ deplacer Path dans DELDIR au lieu de le supprimer ; True si fait }
Function DelSave(Path : String) : Boolean;
Var Lim, Sz, H, N, Tries : LongInt; Dir, Dst, Ln : String;
    B1, B2, B3 : Array[0..263] Of Byte; St : Array[0..7] Of Word;
Begin
  DelSave := False;
  If DelForce Then Exit;
  Dir := DelDirOf(Path, Lim);
  If Dir = '' Then Exit;
  If Copy(UpStr(Path), 1, Length(Dir) + 1) = Dir + '\' Then Exit;
  PutPStr(LongInt(@B1), Path, 260);
  H := GetFileAttributesA(LongInt(@B1));
  If (H = -1) Or ((H And (FileAttrDirectory Or FileAttrReadOnly)) <> 0) Then Exit;
  H := CreateFileA(LongInt(@B1), $80000000, 3, 0, 3, $80, 0);
  If H = -1 Then Exit;
  Sz := GetFileSize(H, 0);
  CloseHandle(H);
  If (Sz < 0) Or (Sz > Lim * 1024) Then Exit;
  PutPStr(LongInt(@B2), Dir, 260);
  If Not IsDir(Dir) Then CreateDirectoryA(LongInt(@B2), 0);
  If Not IsDir(Dir) Then Exit;
  N := Ticks; Tries := 0;
  Repeat
    Dst := HexStr(N, 8);
    PutPStr(LongInt(@B3), Dir + '\' + Dst + '.DEL', 260);
    N := N + 1; Tries := Tries + 1;
  Until (GetFileAttributesA(LongInt(@B3)) = -1) Or (Tries > 50);
  If MoveFileA(LongInt(@B1), LongInt(@B3)) = 0 Then Exit;
  GetLocalTime(LongInt(@St));
  Ln := Dst + '|' + UpStr(Path) + '|' + IntStr(Sz) + '|' + IntStr(St[0]) + '-' +
    Copy(IntStr(100 + St[1]), 2, 2) + '-' + Copy(IntStr(100 + St[3]), 2, 2) + ' ' +
    Copy(IntStr(100 + St[4]), 2, 2) + ':' + Copy(IntStr(100 + St[5]), 2, 2);
  PutPStr(LongInt(@B2), Dir + '\DELDIR.LST', 260);
  H := CreateFileA(LongInt(@B2), $40000000, 3, 0, 4, $80, 0);
  If H <> -1 Then
  Begin
    SetFilePointer(H, 0, 0, 2);
    DlWrite(H, Ln);
    CloseHandle(H);
  End;
  TraceEv(4, 2, 'DELDIR ' + Path);
  DelPurge(Dir, Lim);
  DelSave := True;
End;

Function DeleteFileA(PName : LongInt) : LongInt;
Var Path : String; R, I : LongInt;
Begin
  DeleteFileA := 0;
  Path := FullPath(PStr(PName));
  If FlpPath(Path) Then
  Begin
    LastError := 19;          { disquette protegee en ecriture (lecture seule) }
    Exit;
  End;
  If DelSave(Path) Then
  Begin
    DeleteFileA := 1;
    Exit;
  End;
  If IfsDrive(Path) >= 0 Then
  Begin
    R := IfsPathOp(Ifss[IfsOf(IfsDrive(Path))].FDelete, FullPathOf(PName));
    If R = 0 Then DeleteFileA := 1 Else LastError := R;
    Exit;
  End;
  R := RamFind(Path);
  If (R < 0) Or RamFiles[R].Deleted Then
  Begin
    If GetFileAttributesA(PName) <> -1 Then LastError := ErrAccessDenied
    Else LastError := ErrFileNotFound;
    Exit;
  End;
  If (RamFiles[R].Attr And (FileAttrDirectory Or FileAttrReadOnly)) <> 0 Then
  Begin
    LastError := ErrAccessDenied;
    Exit;
  End;
  For I := 0 To MaxFiles - 1 Do
    If Files[I].Used And Files[I].IsRam And (Files[I].RamIdx = R) Then
    Begin
      LastError := 32;     { partage }
      Exit;
    End;
  If RamFiles[R].Data <> 0 Then RamFree(RamFiles[R].Data);
  RamFiles[R].Used := False;
  DeleteFileA := 1;
End;

Function MoveFileA(PSrc, PDst : LongInt) : LongInt;
Var Src, Dst : String; R, A, S, T, L, Rr : LongInt;
Begin
  MoveFileA := 0;
  Src := FullPath(PStr(PSrc));
  Dst := FullPath(PStr(PDst));
  If FlpPath(Src) Or FlpPath(Dst) Then
  Begin
    LastError := 19;          { disquette protegee en ecriture (lecture seule) }
    Exit;
  End;
  If (IfsDrive(Src) >= 0) Or (IfsDrive(Dst) >= 0) Then
  Begin
    If IfsDrive(Src) <> IfsDrive(Dst) Then
    Begin
      LastError := 17;                       { ERROR_NOT_SAME_DEVICE }
      Exit;
    End;
    Src := FullPathOf(PSrc);
    Dst := FullPathOf(PDst);
    IfsPrep(IfsDrive(Src), Src);
    PutPStr(LongInt(@IfsName2), Dst, 260);
    IfsArgs4(LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName), -1);
    IfsArg[4] := LongInt(@IfsName2); IfsArg[5] := -1; IfsArg[6] := 0;
    R := IfsCall(Ifss[IfsOf(IfsDrive(Src))].FMove, 7);
    If R = 0 Then MoveFileA := 1 Else LastError := R;
    Exit;
  End;
  R := RamFind(Src);
  If (R < 0) Or RamFiles[R].Deleted Then
  Begin
    If GetFileAttributesA(PSrc) <> -1 Then LastError := ErrAccessDenied
    Else LastError := ErrFileNotFound;
    Exit;
  End;
  If PathInfo(Dst, A, S, T, L, Rr) Then
  Begin
    LastError := ErrAlreadyExists;
    Exit;
  End;
  If Not IsDir(ParentDir(Dst)) Then
  Begin
    LastError := ErrPathNotFound;
    Exit;
  End;
  RamFiles[R].Path := Dst;
  MoveFileA := 1;
End;

Function CreateDirectoryA(PName, Sec : LongInt) : LongInt;
Var Path : String; A, S, T, L, R : LongInt;
Begin
  CreateDirectoryA := 0;
  Path := FullPath(PStr(PName));
  If FlpPath(Path) Then
  Begin
    LastError := 19;          { disquette protegee en ecriture (lecture seule) }
    Exit;
  End;
  If IfsDrive(Path) >= 0 Then
  Begin
    IfsPrep(IfsDrive(Path), FullPathOf(PName));
    IfsArgs4(LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName), -1);
    IfsArg[4] := 0; IfsArg[5] := 0;
    R := IfsCall(Ifss[IfsOf(IfsDrive(Path))].FMkDir, 6);
    If R = 0 Then CreateDirectoryA := 1 Else LastError := R;
    Exit;
  End;
  If Not DriveOk(Path) Or (Length(Path) <= 3) Then
  Begin
    LastError := ErrPathNotFound;
    Exit;
  End;
  If PathInfo(Path, A, S, T, L, R) Then
  Begin
    LastError := ErrAccessDenied;
    Exit;
  End;
  If Not IsDir(ParentDir(Path)) Then
  Begin
    LastError := ErrPathNotFound;
    Exit;
  End;
  If RamNew(Path, FileAttrDirectory) < 0 Then
  Begin
    LastError := ErrAccessDenied;
    Exit;
  End;
  CreateDirectoryA := 1;
End;

Function RemoveDirectoryA(PName : LongInt) : LongInt;
Var Path, Pfx : String; R, I : LongInt;
Begin
  RemoveDirectoryA := 0;
  Path := FullPath(PStr(PName));
  If FlpPath(Path) Then
  Begin
    LastError := 19;          { disquette protegee en ecriture (lecture seule) }
    Exit;
  End;
  If IfsDrive(Path) >= 0 Then
  Begin
    If UpStr(Path) = UpStr(CurDir) Then
    Begin
      LastError := ErrCurrentDir;
      Exit;
    End;
    R := IfsPathOp(Ifss[IfsOf(IfsDrive(Path))].FRmDir, FullPathOf(PName));
    If R = 0 Then RemoveDirectoryA := 1 Else LastError := R;
    Exit;
  End;
  R := RamFind(Path);
  If (R < 0) Or ((RamFiles[R].Attr And FileAttrDirectory) = 0) Then
  Begin
    If IsDir(Path) Then LastError := ErrAccessDenied Else LastError := ErrPathNotFound;
    Exit;
  End;
  If Path = CurDir Then
  Begin
    LastError := ErrCurrentDir;
    Exit;
  End;
  Pfx := Path + '\';
  For I := 0 To MaxRamFiles - 1 Do
    If RamFiles[I].Used And Not RamFiles[I].Deleted And
       (Copy(RamFiles[I].Path, 1, Length(Pfx)) = Pfx) Then
    Begin
      LastError := ErrAccessDenied;
      Exit;
    End;
  RamFiles[R].Used := False;
  RemoveDirectoryA := 1;
End;

Function SetCurrentDirectoryA(PName : LongInt) : LongInt;
Var Path : String;
Begin
  SetCurrentDirectoryA := 0;
  Path := FullPath(PStr(PName));
  If Not DriveOk(Path) Then
  Begin
    LastError := ErrInvalidDrive;
    Exit;
  End;
  If Not IsDir(Path) Then
  Begin
    LastError := ErrPathNotFound;
    Exit;
  End;
  { le repertoire courant garde la lettre donnee (unite de JOIN ou de
    FSACCESS) : le chemin reel est refait a chaque usage }
  Path := FullPathR(PStr(PName), IfsDrive(Path) < 0);
  If CurProc >= 0 Then Procs[CurProc].CurDir := Path Else KernelDir := Path;
  SetCurrentDirectoryA := 1;
End;

Function GetCurrentDirectoryA(N, Buf : LongInt) : LongInt;
Var S : String;
Begin
  S := CurDir;
  If Length(S) + 1 > N Then
    GetCurrentDirectoryA := Length(S) + 1
  Else
  Begin
    PutPStr(Buf, S, N);
    GetCurrentDirectoryA := Length(S);
  End;
End;

Function GetFullPathNameA(PName, N, Buf, PFile : LongInt) : LongInt;
Var S : String; P : LongInt;
Begin
  { le chemin garde la lettre donnee (unite de JOIN ou de FSACCESS),
    comme le repertoire courant : GetDir(X) rend X:\... }
  S := FullPathR(PStr(PName), IfsDrive(FullPath(PStr(PName))) < 0);
  If Length(S) + 1 > N Then
  Begin
    GetFullPathNameA := Length(S) + 1;
    Exit;
  End;
  PutPStr(Buf, S, N);
  If PFile <> 0 Then
  Begin
    P := Length(S);
    While (P > 0) And (S[P] <> '\') Do Dec(P);
    MemL[0:PFile] := Buf + P;
  End;
  GetFullPathNameA := Length(S);
End;

Function GetDiskFreeSpaceA(PRoot, PSpc, PBps, PFree, PTotal : LongInt) : LongInt;
Var Root : String;
Begin
  GetDiskFreeSpaceA := 0;
  If PRoot <> 0 Then Root := UpStr(PStr(PRoot)) Else Root := CurDir;
  { unite de JOIN ou de FSACCESS : celle du repertoire reel }
  If (Length(Root) >= 2) And (Root[2] = ':') Then Root := Copy(FullPath(Copy(Root, 1, 2) + '\'), 1, 3);
  If FlpPath(Root) Then
  Begin
    If Not FlpReady Then
    Begin
      LastError := ErrNotReady;
      Exit;
    End;
    If PSpc <> 0 Then MemL[0:PSpc] := FlpSpc;
    If PBps <> 0 Then MemL[0:PBps] := 512;
    If PFree <> 0 Then MemL[0:PFree] := 0;
    If PTotal <> 0 Then MemL[0:PTotal] := FlpClusN - 2;
    GetDiskFreeSpaceA := 1;
    Exit;
  End;
  If IfsDrive(Root) >= 0 Then
  Begin
    IfsArg[0] := 0; IfsArg[1] := IfsDrive(Root); IfsArg[2] := LongInt(@IfsInfo);
    IfsArg[3] := 18; IfsArg[4] := 1;
    If IfsCall(Ifss[IfsOf(IfsDrive(Root))].FFsInfo, 5) <> 0 Then
    Begin
      LastError := ErrNotReady;
      Exit;
    End;
    MemL[0:PSpc] := MemL[0:LongInt(@IfsInfo) + 4];
    MemL[0:PBps] := MemW[0:LongInt(@IfsInfo) + 16];
    MemL[0:PFree] := MemL[0:LongInt(@IfsInfo) + 12];
    MemL[0:PTotal] := MemL[0:LongInt(@IfsInfo) + 8];
    GetDiskFreeSpaceA := 1;
    Exit;
  End;
  If (Root = '') Or ((Root[1] <> 'C') And Not ((CdLetter >= 0) And (Root[1] = Chr(65 + CdLetter)))) Then
  Begin
    LastError := ErrInvalidDrive;
    Exit;
  End;
  MemL[0:PSpc] := 1;
  MemL[0:PBps] := 2048;
  MemL[0:PFree] := HeapFreeBytes Div 2048;
  MemL[0:PTotal] := MemL[0:PFree] + RootSize Div 2048 + 2048;
  GetDiskFreeSpaceA := 1;
End;

{ --- Recherche de fichiers (FindFirstFileA / FindNextFileA) --- }

{ Remplir WIN32_FIND_DATAA (320 octets) }
Procedure FillFindData(P : LongInt; Name : String; Attr, Size, Time : LongInt);
Begin
  FillMem(P, 320, 0);
  MemL[0:P] := Attr;
  DosDateTimeToFileTime(Time Shr 16, Time, P + 4);
  DosDateTimeToFileTime(Time Shr 16, Time, P + 12);
  DosDateTimeToFileTime(Time Shr 16, Time, P + 20);
  MemL[0:P + 32] := Size;
  PutPStr(P + 44, Name, 260);
  PutPStr(P + 304, Name, 14);
End;

{ Entree suivante de la recherche F ; vrai si trouvee }
Function FindStep(F, P : LongInt) : Boolean;
Var Nm, Pfx, Rest : String; Lba, Size, Attr, Time, DLba, DSize, DAttr, DTime, I : LongInt;
Begin
  FindStep := False;
  { disquette A: }
  If Finds[F].IsFlp Then
  Begin
    If Not FlpReady Then Exit;
    I := FlpDirEnt(Finds[F].FlpClus, Finds[F].IsoIdx);
    While I <> 0 Do
    Begin
      Inc(Finds[F].IsoIdx);
      If FlpEntOk(I) Then
      Begin
        Nm := FlpEntName(I);
        If (Nm <> '.') And (Nm <> '..') And MatchMask(Nm, Finds[F].Mask) Then
        Begin
          FillFindData(P, Nm, Mem[0:I + 11], MemL[0:I + 28], (MemW[0:I + 24] Shl 16) Or MemW[0:I + 22]);
          FindStep := True;
          Exit;
        End;
      End;
      I := FlpDirEnt(Finds[F].FlpClus, Finds[F].IsoIdx);
    End;
    Exit;
  End;
  { 1) entrees du CD-ROM }
  If Finds[F].IsoIdx >= 0 Then
  Begin
    If IsoLookup(Finds[F].Dir, DLba, DSize, DAttr, DTime) And
       ((DAttr And FileAttrDirectory) <> 0) Then
    Begin
      While IsoDirEntry(DLba, DSize, Finds[F].IsoIdx, Nm, Lba, Size, Attr, Time) Do
      Begin
        Inc(Finds[F].IsoIdx);
        { une entree supprimee ou remplacee dans le disque virtuel est masquee }
        If Length(Finds[F].Dir) = 3 Then I := RamFind(Finds[F].Dir + Nm)
        Else I := RamFind(Finds[F].Dir + '\' + Nm);
        If I >= 0 Then Continue;
        If MatchMask(Nm, Finds[F].Mask) Then
        Begin
          FillFindData(P, Nm, Attr, Size, Time);
          FindStep := True;
          Exit;
        End;
      End;
    End;
    Finds[F].IsoIdx := -1;
  End;
  { 2) entrees du disque virtuel situees dans ce repertoire }
  If Length(Finds[F].Dir) = 3 Then Pfx := Finds[F].Dir Else Pfx := Finds[F].Dir + '\';
  While Finds[F].RamIdx < MaxRamFiles Do
  Begin
    I := Finds[F].RamIdx;
    Inc(Finds[F].RamIdx);
    If RamFiles[I].Used And Not RamFiles[I].Deleted And
       (Copy(RamFiles[I].Path, 1, Length(Pfx)) = Pfx) Then
    Begin
      Rest := Copy(RamFiles[I].Path, Length(Pfx) + 1, 255);
      If (Pos('\', Rest) = 0) And MatchMask(Rest, Finds[F].Mask) Then
      Begin
        FillFindData(P, Rest, RamFiles[I].Attr, RamFiles[I].Size, RamFiles[I].Time);
        FindStep := True;
        Exit;
      End;
    End;
  End;
End;

{ Recherche sur un volume IFS : entree de niveau 1 (FILEFINDBUF3) dans
  IfsInfo -> WIN32_FIND_DATAA }
Procedure IfsFillFind(P : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@IfsInfo);
  FillFindData(P, PStr(A + 29), MemL[0:A + 24], MemL[0:A + 16], (MemW[0:A + 12] Shl 16) Or MemW[0:A + 14]);
End;

Function IfsFindFirst(F : LongInt; Pattern : String; P : LongInt) : Boolean;
Var D, R : LongInt;
Begin
  D := IfsDrive(Pattern);
  Finds[F].IsIfs := True;
  Finds[F].IfsDrv := D;
  FillMem(LongInt(@Finds[F].Fsfsi), 8, 0);
  FillMem(LongInt(@Finds[F].Fsfsd), 32, 0);
  MemL[0:LongInt(@Finds[F].Fsfsi)] := D;
  IfsPrep(D, Pattern);
  IfsCnt := 1;
  IfsArgs4(LongInt(@IfsCd), LongInt(@IfsCdd), LongInt(@IfsName), -1);
  IfsArgs8($37, LongInt(@Finds[F].Fsfsi), LongInt(@Finds[F].Fsfsd), LongInt(@IfsInfo));
  IfsArg[8] := 300; IfsArg[9] := LongInt(@IfsCnt); IfsArg[10] := 1; IfsArg[11] := 0;
  R := IfsCall(Ifss[IfsOf(D)].FFindFirst, 12);
  If R = 0 Then IfsFillFind(P)
  Else
  Begin
    Finds[F].IsIfs := False;
    If R = 18 Then LastError := ErrFileNotFound Else LastError := R;
  End;
  IfsFindFirst := R = 0;
End;

Function FindFirstFileA(PName, P : LongInt) : LongInt;
Var Path, Dir, Mask : String; F, I, C1, A1, S1, T1 : LongInt;
Begin
  FindFirstFileA := -1;
  Path := FullPath(PStr(PName));
  If Not DriveOk(Path) Then
  Begin
    LastError := ErrPathNotFound;
    Exit;
  End;
  If Length(Path) = 3 Then
  Begin
    Dir := Path; Mask := '*.*';
  End
  Else
  Begin
    Dir := ParentDir(Path);
    Mask := BaseName(Path);
  End;
  If Not IsDir(Dir) Then
  Begin
    LastError := ErrPathNotFound;
    Exit;
  End;
  F := -1;
  For I := 0 To MaxFinds - 1 Do
    If Not Finds[I].Used Then
    Begin
      F := I;
      Break;
    End;
  If F < 0 Then
  Begin
    LastError := ErrTooManyOpen;
    Exit;
  End;
  Finds[F].Used := True;
  Finds[F].IsIfs := False;
  Finds[F].IsFlp := False;
  If FlpPath(Dir) Then
  Begin
    Finds[F].IsFlp := True;
    Finds[F].FlpClus := 0;
    If FlpLookup(Dir, C1, A1, S1, T1) Then Finds[F].FlpClus := C1;
  End;
  Finds[F].Dir := Dir;
  Finds[F].Mask := Mask;
  Finds[F].IsoIdx := 0;
  Finds[F].RamIdx := 0;
  Finds[F].Owner := CurProc;
  If IfsDrive(Path) >= 0 Then
  Begin
    Path := FullPathOf(PName);
    If Length(Path) = 3 Then Path := Path + '*';
    If IfsFindFirst(F, Path, P) Then FindFirstFileA := HFindBase + F
    Else Finds[F].Used := False;
  End
  Else If FindStep(F, P) Then
    FindFirstFileA := HFindBase + F
  Else
  Begin
    Finds[F].Used := False;
    LastError := ErrFileNotFound;
  End;
End;

Function FindNextFileA(H, P : LongInt) : LongInt;
Var F : LongInt;
Begin
  FindNextFileA := 0;
  F := H - HFindBase;
  If (F < 0) Or (F >= MaxFinds) Or Not Finds[F].Used Then
  Begin
    LastError := ErrInvalidHandle;
    Exit;
  End;
  If Finds[F].IsIfs Then
  Begin
    IfsCnt := 1;
    IfsArgs4(LongInt(@Finds[F].Fsfsi), LongInt(@Finds[F].Fsfsd), LongInt(@IfsInfo), 300);
    IfsArg[4] := LongInt(@IfsCnt); IfsArg[5] := 1; IfsArg[6] := 0;
    If IfsCall(Ifss[IfsOf(Finds[F].IfsDrv)].FFindNext, 7) = 0 Then
    Begin
      IfsFillFind(P);
      FindNextFileA := 1;
    End
    Else
      LastError := ErrNoMoreFiles;
  End
  Else If FindStep(F, P) Then FindNextFileA := 1
  Else LastError := ErrNoMoreFiles;
End;

Function FindClose(H : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := H - HFindBase;
  If (F >= 0) And (F < MaxFinds) Then
  Begin
    If Finds[F].Used And Finds[F].IsIfs Then
    Begin
      IfsArg[0] := LongInt(@Finds[F].Fsfsi); IfsArg[1] := LongInt(@Finds[F].Fsfsd);
      IfsCall(Ifss[IfsOf(Finds[F].IfsDrv)].FFindClose, 2);
      Finds[F].IsIfs := False;
    End;
    Finds[F].Used := False;
  End;
  FindClose := 1;
End;

{ --- Chaines (unite Strings) --- }

Function lstrlenA(P : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If P <> 0 Then
    While Mem[0:P + N] <> 0 Do Inc(N);
  lstrlenA := N;
End;

Function lstrcpyA(Dst, Src : LongInt) : LongInt;
Begin
  MoveMem(Src, Dst, lstrlenA(Src) + 1);
  lstrcpyA := Dst;
End;

Function lstrcatA(Dst, Src : LongInt) : LongInt;
Begin
  MoveMem(Src, Dst + lstrlenA(Dst), lstrlenA(Src) + 1);
  lstrcatA := Dst;
End;

Function lstrcmpA(A, B : LongInt) : LongInt;
Var I, CA, CB : LongInt;
Begin
  I := 0;
  Repeat
    CA := Mem[0:A + I]; CB := Mem[0:B + I];
    Inc(I);
  Until (CA <> CB) Or (CA = 0);
  lstrcmpA := CA - CB;
End;

Function lstrcmpiA(A, B : LongInt) : LongInt;
Var I, CA, CB : LongInt;
Begin
  I := 0;
  Repeat
    CA := Mem[0:A + I]; CB := Mem[0:B + I];
    If (CA >= 97) And (CA <= 122) Then CA := CA - 32;
    If (CB >= 97) And (CB <= 122) Then CB := CB - 32;
    Inc(I);
  Until (CA <> CB) Or (CA = 0);
  lstrcmpiA := CA - CB;
End;

{ --- sprintf et strtod (msvcrt) : formatage et lecture des reels ---
  Les runtimes d'OS2PC et de WPC formatent les reels (Str, Write) par
  sprintf(Buf, "%*.*f", largeur, decimales, valeur) ou
  sprintf(Buf, "% .*E", decimales, valeur) et les lisent (Val) par
  strtod ; seuls ces deux formats sont reconnus. Appel cdecl : la valeur
  (Double) occupe deux mots de 32 bits sur la pile.
  Ils tournent avec le mot de controle x87 du programme : celui des
  programmes OS2PC (1332h, comme Free Pascal) demasque le depassement,
  la division par zero et l'operation invalide. Sans precaution, une
  chaine comme "2e9137" (identifiant hexadecimal) fait deborder strtod :
  TRAP 0010 sur un vrai processeur (WEBSRV.EXE pendant l'installation
  d'UniPascal). Les deux fonctions masquent donc les exceptions pendant
  leur calcul (resultat infini, comme le strtod du C et le Val de Free
  Pascal), effacent les indicateurs (FNCLEX) et rendent le mot de
  controle du programme. }

{ masquer les exceptions x87 ; rend le mot de controle du programme }
Function FpuQuiet : LongInt;
Var Sv, Mk : LongInt;
Begin
  Sv := 0; Mk := 0;
  asm
    fnstcw Sv
    mov eax,Sv
    or eax,3Fh
    mov Mk,eax
    fldcw Mk
  end;
  FpuQuiet := Sv And $FFFF;
End;

{ oublier les exceptions survenues et reprendre le mot de controle Sv }
Procedure FpuRestore(Sv : LongInt);
Begin
  asm
    db 0DBh,0E2h          { fnclex }
    fldcw Sv
  end;
End;

Procedure KrnPutS(Var Dst : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    Mem[0:Dst] := Ord(S[K]);
    Inc(Dst);
  End;
End;

{ chiffres de V >= 0 (partie entiere, puis Prec decimales), arrondi }
Function KrnFixStr(V : Double; Prec : LongInt) : String;
Var S, T : String; IP, F, R : Double; K, Dg : LongInt;
Begin
  R := 0.5;
  For K := 1 To Prec Do R := R / 10;
  V := V + R;
  IP := Int(V); F := V - IP;
  T := '';
  If IP < 1 Then T := '0'
  Else
    While (IP >= 1) And (Length(T) < 250) Do
    Begin
      R := Int(IP / 10);
      Dg := Trunc(IP - R * 10 + 0.5);
      If Dg > 9 Then Dg := 9;
      If Dg < 0 Then Dg := 0;
      T := Chr(48 + Dg) + T;
      IP := R;
    End;
  S := T;
  If Prec > 0 Then
  Begin
    S := S + '.';
    For K := 1 To Prec Do
    Begin
      F := F * 10;
      Dg := Trunc(F);
      If Dg > 9 Then Dg := 9;
      If Dg < 0 Then Dg := 0;
      F := F - Dg;
      If Length(S) < 254 Then S := S + Chr(48 + Dg);
    End;
  End;
  KrnFixStr := S;
End;

Function sprintf(Buf, Fmt, A1, A2, A3, A4 : LongInt) : LongInt;
Var Q : Array[0..1] Of LongInt; V : Double; S, T, Num : String;
    W, Prec, E, K, D, Cw : LongInt; Neg, Sci : Boolean;
Begin
  Cw := FpuQuiet;
  { "%*.*f" : A1 largeur, A2 decimales, A3:A4 valeur ; "% .*E" : A1
    decimales, A2:A3 valeur }
  Sci := (Mem[0:Fmt + 1] = 32);
  If Sci Then
  Begin
    W := 0; Prec := A1; Q[0] := A2; Q[1] := A3;
  End
  Else
  Begin
    W := A1; Prec := A2; Q[0] := A3; Q[1] := A4;
  End;
  If Prec < 0 Then Prec := 6;
  If Prec > 40 Then Prec := 40;
  MoveMem(LongInt(@Q), LongInt(@V), 8);
  Neg := (Q[1] < 0);
  If Neg Then V := -V;
  If (Q[1] And $7FF00000) = $7FF00000 Then
  Begin
    If ((Q[1] And $000FFFFF) <> 0) Or (Q[0] <> 0) Then S := 'Nan'
    Else S := 'Inf';
  End
  Else If Not Sci Then S := KrnFixStr(V, Prec)
  Else
  Begin
    E := 0;
    If V <> 0 Then
    Begin
      While V >= 10 Do Begin V := V / 10; Inc(E); End;
      While V < 1 Do Begin V := V * 10; Dec(E); End;
      { arrondi : 9.99... peut devenir 10.0 }
      Num := KrnFixStr(V, Prec);
      If Copy(Num, 1, 2) = '10' Then
      Begin
        V := V / 10; Inc(E);
      End;
    End;
    Num := KrnFixStr(V, Prec);
    If E < 0 Then T := '-' Else T := '+';
    D := E; If D < 0 Then D := -D;
    Str(D, S);
    While Length(S) < 2 Do S := '0' + S;
    S := Num + 'E' + T + S;
  End;
  If Neg Then S := '-' + S
  Else If Sci Then S := ' ' + S;
  While Length(S) < W Do S := ' ' + S;
  K := Buf;
  KrnPutS(K, S);
  Mem[0:K] := 0;
  sprintf := Length(S);
  FpuRestore(Cw);
End;

Function strtod(PS, PEnd : LongInt) : Double;
Var P, C, E, ES, Dg, Cw : LongInt; V, Sc : Double; Neg, Any : Boolean;
Begin
  Cw := FpuQuiet;
  P := PS;
  While (Mem[0:P] = 32) Or (Mem[0:P] = 9) Do Inc(P);
  Neg := False;
  If Mem[0:P] = Ord('-') Then Begin Neg := True; Inc(P); End
  Else If Mem[0:P] = Ord('+') Then Inc(P);
  V := 0; Any := False;
  C := Mem[0:P];
  While (C >= 48) And (C <= 57) Do
  Begin
    V := V * 10 + (C - 48); Any := True;
    Inc(P); C := Mem[0:P];
  End;
  If C = Ord('.') Then
  Begin
    Inc(P); C := Mem[0:P]; Sc := 1;
    While (C >= 48) And (C <= 57) Do
    Begin
      Sc := Sc / 10; V := V + (C - 48) * Sc; Any := True;
      Inc(P); C := Mem[0:P];
    End;
  End;
  If Any And ((C = Ord('E')) Or (C = Ord('e'))) Then
  Begin
    E := P; Inc(P); ES := 1;
    If Mem[0:P] = Ord('-') Then Begin ES := -1; Inc(P); End
    Else If Mem[0:P] = Ord('+') Then Inc(P);
    C := Mem[0:P];
    If (C >= 48) And (C <= 57) Then
    Begin
      Dg := 0;
      While (C >= 48) And (C <= 57) Do
      Begin
        If Dg < 10000 Then Dg := Dg * 10 + (C - 48);
        Inc(P); C := Mem[0:P];
      End;
      { au-dela de 1E308 : infini ; en deca de 1E-324 : zero (pas de
        boucle inutile jusqu'a 10000) }
      While Dg > 0 Do
      Begin
        If ES > 0 Then
        Begin
          If V > 1.0E308 Then Break;
          V := V * 10;
        End
        Else
        Begin
          If V = 0 Then Break;
          V := V / 10;
        End;
        Dec(Dg);
      End;
    End
    Else P := E;
  End;
  If Not Any Then Begin P := PS; V := 0; End;
  If Neg Then V := -V;
  If PEnd <> 0 Then
  Begin
    Mem[0:PEnd] := P And 255; Mem[0:PEnd + 1] := (P Shr 8) And 255;
    Mem[0:PEnd + 2] := (P Shr 16) And 255; Mem[0:PEnd + 3] := (P Shr 24) And 255;
  End;
  strtod := V;
  FpuRestore(Cw);
End;

{ --- Fonction absente --- }

Procedure ApiMissing(Name : LongInt);
Begin
  TextAttr := $4F;
  ConPutLn('SYS1804: La fonction ' + PStr(Name) + ' de DOSCALLS.DLL n''est pas disponible.');
  TextAttr := $07;
  If CurProc >= 0 Then KillCurrentProcess(-1);
  ConPutLn('Le systeme est arrete.');
  asm
    cli
  @h:
    hlt
    jmp @h
  end;
End;

{ ==================================================================== }
{ Partie 13 - Chargeur de programmes PE et processus                   }
{ ==================================================================== }
{ Un programme OS/2-0 est une image PE 80386 liee a 00400000h (OS2PC
  -COS2). Sa memoire physique (image + pile) est prise au-dessus de 8 Mo
  et projetee dans la fenetre 00400000h-007FFFFFh ; la pile reste
  accessible a son adresse physique (projection a l'identique), ce qui
  permet de changer de fenetre sans perdre la pile. Les importations
  (DOSCALLS.DLL, ou kernel32/user32/gdi32/msvcrt d'un programme Win32 de
  TPCW32) sont liees par nom a la table d'exportation du noyau. }

Var
  ProcEntry : Array[0..MaxProcs - 1] Of LongInt;
  ProcStack : Array[0..MaxProcs - 1] Of LongInt;
  TmpEsp    : LongInt;
  KExpCount, KExpFuncs, KExpNames, KExpOrds : LongInt;

{ Table d'exportation du noyau (sa propre image PE, en 00100000h) }
Procedure InitExports;
Var Pe, Dir : LongInt;
Begin
  Pe := $00100000 + MemL[0:$0010003C];
  Dir := MemL[0:Pe + 24 + 96];
  KExpCount := 0;
  If Dir = 0 Then Exit;
  Dir := $00100000 + Dir;
  KExpCount := MemL[0:Dir + 24];
  KExpFuncs := $00100000 + MemL[0:Dir + 28];
  KExpNames := $00100000 + MemL[0:Dir + 32];
  KExpOrds := $00100000 + MemL[0:Dir + 36];
End;

{ Comparer (sans tenir compte de la casse) la chaine ASCIIZ en A avec U
  (en majuscules), sans chaine temporaire : les resultats de fonctions
  chaine du runtime occupent un anneau de tampons qu'une longue boucle
  ferait deborder. }
Function MemNameEq(A : LongInt; U : String) : Boolean;
Var I, C : LongInt;
Begin
  MemNameEq := False;
  For I := 1 To Length(U) Do
  Begin
    C := Mem[0:A + I - 1];
    If (C >= 97) And (C <= 122) Then C := C - 32;
    If C <> Ord(U[I]) Then Exit;
  End;
  MemNameEq := Mem[0:A + Length(U)] = 0;
End;

Function KernelExport(Name : String) : LongInt;
Var I, O : LongInt; U : String;
Begin
  KernelExport := 0;
  U := UpStr(Name);
  For I := 0 To KExpCount - 1 Do
    If MemNameEq($00100000 + MemL[0:KExpNames + I * 4], U) Then
    Begin
      O := MemW[0:KExpOrds + I * 2];
      KernelExport := $00100000 + MemL[0:KExpFuncs + O * 4];
      Exit;
    End;
End;

{ Lire tout un fichier dans un bloc du tas ; rend l'adresse ou 0 }
{ Tampon d'un fichier lu en entier : les fichiers de plus de 32 Ko (DLL,
  programmes) vont en memoire physique, le tas du noyau ne compte que quelques
  Mo ; KFree rend les deux genres de blocs }
Function FileAlloc(Size : LongInt) : LongInt;
Var A, I : LongInt;
Begin
  A := 0;
  { a partir de 32 Ko : memoire physique au-dela de 16 Mo, pour menager le
    tas du noyau (une DLL de 180 Ko n'y trouvait plus de bloc contigu) }
  If Size > 32 * 1024 Then
    For I := 0 To 15 Do
      If (A = 0) And (FBufs[I] = 0) Then
      Begin
        A := PAlloc(Size);
        FBufs[I] := A;
      End;
  If A = 0 Then A := KAlloc(Size);
  FileAlloc := A;
End;

Function ReadWholeFile(Path : String; Var Size : LongInt) : LongInt;
Var Attr, Time, Lba, Ram, Buf, Done, A, N, H, Got : LongInt;
Begin
  ReadWholeFile := 0;
  If IfsDrive(Path) >= 0 Then
  Begin
    { volume IFS : lecture par le pilote }
    H := NewFileSlot;
    If H < 0 Then
    Begin
      LastError := ErrTooManyOpen;
      Exit;
    End;
    N := IfsOpen(H, Path, $80000000, 3, 3);
    If N <> 0 Then
    Begin
      Files[H].Used := False;
      LastError := N;
      Exit;
    End;
    Size := MemL[0:LongInt(@Files[H].Sffsi) + 20];
    Buf := FileAlloc(Size + 1);
    If Buf <> 0 Then
    Begin
      N := IfsRW(H, Buf, Size, False, Got);
      If (N <> 0) Or (Got <> Size) Then
      Begin
        KFree(Buf);
        Buf := 0;
        LastError := ErrNotReady;
      End;
    End
    Else
      LastError := ErrNotEnoughMem;
    IfsClose(H);
    Files[H].Used := False;
    ReadWholeFile := Buf;
    Exit;
  End;
  If Not PathInfo(Path, Attr, Size, Time, Lba, Ram) Then
  Begin
    LastError := ErrFileNotFound;
    Exit;
  End;
  If (Attr And FileAttrDirectory) <> 0 Then
  Begin
    LastError := ErrAccessDenied;
    Exit;
  End;
  Buf := FileAlloc(Size + 1);
  If Buf = 0 Then
  Begin
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  If Ram >= 0 Then
    MoveMem(RamFiles[Ram].Data, Buf, Size)
  Else If Ram = -3 Then
  Begin
    { disquette A: (FAT12) : Lba est le premier cluster }
    If FlpRead(Lba, Size, 0, Buf, Size) <> Size Then
    Begin
      KFree(Buf);
      LastError := ErrNotReady;
      Exit;
    End;
  End
  Else
  Begin
    Done := 0;
    While Done < Size Do
    Begin
      A := CdSector(Lba + Done Div 2048);
      If A = 0 Then
      Begin
        KFree(Buf);
        LastError := ErrNotReady;
        Exit;
      End;
      N := Size - Done;
      If N > 2048 Then N := 2048;
      MoveMem(A, Buf + Done, N);
      Done := Done + N;
    End;
  End;
  Mem[0:Buf + Size] := 0;
  ReadWholeFile := Buf;
End;

Function FileExists(Path : String) : Boolean;
Var A, S, T, L, R : LongInt;
Begin
  FileExists := PathInfo(Path, A, S, T, L, R) And ((A And FileAttrDirectory) = 0);
End;

{ ==================================================================== }
{ Partie 13f - Programmes compresses (format OS2Z, decompression)      }
{ ==================================================================== }
{ Les EXE de plus de 755000 octets du CD-ROM sont compresses a la
  construction par TOOLS/MKZEXE.PAS (deflate, RFC 1951, dans une
  enveloppe zlib, RFC 1950). Le fichier compresse garde :
   - ses premiers octets tels quels (talon MZ, en-tete PE ou LX, table
     des sections ; 4096 octets) : un programme qui lit l'en-tete d'un
     EXE (DosQueryAppType, IsDosFile, le bureau...) le trouve comme avant ;
   - dans la zone reservee de l'en-tete MZ (1Ch a 3Bh, toujours nulle
     dans un EXE d'OS2PC) le descripteur, mots de 32 bits :
       1Ch 'OS2Z'                  20h taille d'origine
       24h octets gardes en tete   28h position de la table des zones
       2Ch zones (mot) et version  30h position du flux zlib
       34h longueur du flux        38h Adler-32 du fichier d'origine
   - la table des zones claires : copie non compressee de petites
     sections (table d'importation .idata, lue par le bureau pour
     reconnaitre un programme de PM), 12 octets par zone : position
     dans le fichier d'origine, longueur, position dans ce fichier ;
   - le flux zlib du fichier d'origine entier.
  LoadProgram decompresse le fichier lu (ExeUnpack) avant de l'analyser :
  PE, LX et NE se chargent ensuite comme avant (relocalisations, IAT,
  pages). Le decompresseur est un inflate ecrit ici en Pascal : tables
  de decodage de 10 bits (un acces par symbole), puis lecture bit a bit
  des codes plus longs ; la somme Adler-32 est verifiee.
  KrnTaskCtl 130 lit le fichier d'origine a une position donnee : la
  tete et les zones claires sans decompresser, le reste dans une copie
  decompressee gardee en memoire (une seule ; rendue au chargement du
  programme suivant ou par KrnTaskCtl 132) ; KrnTaskCtl 131 decrit le
  fichier (compresse ou non, tailles). Les DLL, le noyau, OS2LDR et
  OS2BOOT ne sont jamais compresses. }
Const
  ZxSig = $5A32534F;   { 'OS2Z' }
  ZxLBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13,
    15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163,
    195, 227, 258);
  ZxLExt : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  ZxDBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25,
    33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073,
    4097, 6145, 8193, 12289, 16385, 24577);
  ZxDExt : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  ZxClOrd : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5,
    11, 4, 12, 3, 13, 2, 14, 1, 15);

Var
  ZxIn, ZxInEnd, ZxBuf, ZxCnt, ZxOut, ZxOutEnd : LongInt;
  { deux arbres de Huffman (0 : litteraux et longueurs, ou codes des
    longueurs ; 1 : distances) : nombre de codes par longueur, symboles
    dans l'ordre canonique, table directe des codes de 10 bits au plus
    (symbole * 16 + longueur, 0 : code plus long) }
  ZxTCnt  : Array[0..31] Of LongInt;
  ZxTSym  : Array[0..639] Of LongInt;
  ZxFast  : Array[0..2047] Of LongInt;
  ZxLens  : Array[0..319] Of LongInt;
  ZxTmp   : Array[0..319] Of LongInt;
  { copie decompressee gardee pour KrnTaskCtl 130 }
  ZxCName : String;
  ZxCBuf, ZxCSize, ZxCAdler : LongInt;

{ au moins 24 bits dans le tampon (des zeros apres la fin du flux) }
Procedure ZxFill;
Begin
  While ZxCnt <= 23 Do
  Begin
    If ZxIn < ZxInEnd Then
    Begin
      ZxBuf := ZxBuf Or (LongInt(Mem[0:ZxIn]) Shl ZxCnt);
      Inc(ZxIn);
    End;
    ZxCnt := ZxCnt + 8;
  End;
End;

Function ZxBits(N : LongInt) : LongInt;
Begin
  ZxFill;
  ZxBits := ZxBuf And ((1 Shl N) - 1);
  ZxBuf := ZxBuf Shr N;
  ZxCnt := ZxCnt - N;
End;

{ arbre T a partir des longueurs ZxLens[0..N-1] ; Faux si les longueurs
  decrivent trop de codes }
Function ZxBuild(T, N : LongInt) : Boolean;
Var L, S, C, R, J, Left : LongInt; Offs, Next : Array[0..16] Of LongInt;
Begin
  ZxBuild := False;
  For L := 0 To 15 Do ZxTCnt[T * 16 + L] := 0;
  For S := 0 To N - 1 Do Inc(ZxTCnt[T * 16 + ZxLens[S]]);
  ZxTCnt[T * 16] := 0;
  Left := 1;
  For L := 1 To 15 Do
  Begin
    Left := Left * 2 - ZxTCnt[T * 16 + L];
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 14 Do Offs[L + 1] := Offs[L] + ZxTCnt[T * 16 + L];
  C := 0;
  Next[0] := 0;
  For L := 1 To 15 Do
  Begin
    C := (C + ZxTCnt[T * 16 + L - 1]) Shl 1;
    Next[L] := C;
  End;
  FillMem(LongInt(@ZxFast) + T * 4096, 4096, 0);
  For S := 0 To N - 1 Do
  Begin
    L := ZxLens[S];
    If L > 0 Then
    Begin
      ZxTSym[T * 320 + Offs[L]] := S;
      Inc(Offs[L]);
      C := Next[L];
      Inc(Next[L]);
      If L <= 10 Then
      Begin
        { codes ecrits du bit de poids fort au plus faible : inverser }
        R := 0;
        For J := 1 To L Do
        Begin
          R := (R Shl 1) Or (C And 1);
          C := C Shr 1;
        End;
        J := R;
        While J < 1024 Do
        Begin
          ZxFast[T * 1024 + J] := S * 16 + L;
          J := J + (1 Shl L);
        End;
      End;
    End;
  End;
  ZxBuild := True;
End;

{ symbole suivant de l'arbre T, -1 si le code n'existe pas }
Function ZxDecode(T : LongInt) : LongInt;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
  ZxFill;
  E := ZxFast[T * 1024 + (ZxBuf And 1023)];
  If E <> 0 Then
  Begin
    L := E And 15;
    ZxBuf := ZxBuf Shr L;
    ZxCnt := ZxCnt - L;
    ZxDecode := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Index := 0; B := ZxBuf;
  For L := 1 To 15 Do
  Begin
    Code := Code Or (B And 1);
    B := B Shr 1;
    Count := ZxTCnt[T * 16 + L];
    If (Code >= First) And (Code - First < Count) Then
    Begin
      ZxBuf := ZxBuf Shr L;
      ZxCnt := ZxCnt - L;
      ZxDecode := ZxTSym[T * 320 + Index + Code - First];
      Exit;
    End;
    Index := Index + Count;
    First := (First + Count) Shl 1;
    Code := Code Shl 1;
  End;
  ZxDecode := -1;
End;

{ inflate : flux deflate brut Src (SLen octets) -> Dst (DCap octets au
  plus) ; rend le nombre d'octets produits, -1 si le flux est invalide }
Function ZxInflate(Src, SLen, Dst, DCap : LongInt) : LongInt;
Var Last, Typ, N, I, Sym, Len, Dist, HLit, HDist, HCLen, P, Rep, V : LongInt;
Begin
  ZxInflate := -1;
  ZxIn := Src; ZxInEnd := Src + SLen; ZxBuf := 0; ZxCnt := 0;
  ZxOut := Dst; ZxOutEnd := Dst + DCap;
  Repeat
    Last := ZxBits(1);
    Typ := ZxBits(2);
    If Typ = 0 Then
    Begin
      { bloc stocke : aligne sur l'octet, longueur et son complement }
      I := ZxCnt And 7;
      ZxBuf := ZxBuf Shr I;
      ZxCnt := ZxCnt - I;
      N := ZxBits(16);
      If (N Xor ZxBits(16)) <> $FFFF Then Exit;
      If ZxOut + N > ZxOutEnd Then Exit;
      For I := 1 To N Do
      Begin
        Mem[0:ZxOut] := ZxBits(8);
        Inc(ZxOut);
      End;
    End
    Else If Typ = 1 Then
    Begin
      { codes fixes }
      For I := 0 To 143 Do ZxLens[I] := 8;
      For I := 144 To 255 Do ZxLens[I] := 9;
      For I := 256 To 279 Do ZxLens[I] := 7;
      For I := 280 To 287 Do ZxLens[I] := 8;
      If Not ZxBuild(0, 288) Then Exit;
      For I := 0 To 29 Do ZxLens[I] := 5;
      If Not ZxBuild(1, 30) Then Exit;
    End
    Else If Typ = 2 Then
    Begin
      { codes dynamiques : longueurs codees par un premier arbre }
      HLit := ZxBits(5) + 257;
      HDist := ZxBits(5) + 1;
      HCLen := ZxBits(4) + 4;
      If (HLit > 286) Or (HDist > 30) Then Exit;
      For I := 0 To 18 Do ZxLens[I] := 0;
      For I := 0 To HCLen - 1 Do ZxLens[ZxClOrd[I]] := ZxBits(3);
      If Not ZxBuild(0, 19) Then Exit;
      P := 0;
      While P < HLit + HDist Do
      Begin
        Sym := ZxDecode(0);
        If Sym < 0 Then Exit;
        If Sym < 16 Then
        Begin
          ZxTmp[P] := Sym;
          Inc(P);
        End
        Else
        Begin
          If Sym = 16 Then
          Begin
            If P = 0 Then Exit;
            V := ZxTmp[P - 1];
            Rep := 3 + ZxBits(2);
          End
          Else If Sym = 17 Then
          Begin
            V := 0;
            Rep := 3 + ZxBits(3);
          End
          Else
          Begin
            V := 0;
            Rep := 11 + ZxBits(7);
          End;
          If P + Rep > HLit + HDist Then Exit;
          While Rep > 0 Do
          Begin
            ZxTmp[P] := V;
            Inc(P);
            Dec(Rep);
          End;
        End;
      End;
      For I := 0 To HLit - 1 Do ZxLens[I] := ZxTmp[I];
      If Not ZxBuild(0, HLit) Then Exit;
      For I := 0 To HDist - 1 Do ZxLens[I] := ZxTmp[HLit + I];
      If Not ZxBuild(1, HDist) Then Exit;
    End
    Else Exit;
    If Typ <> 0 Then
      Repeat
        Sym := ZxDecode(0);
        If Sym < 256 Then
        Begin
          If (Sym < 0) Or (ZxOut >= ZxOutEnd) Then Exit;
          Mem[0:ZxOut] := Sym;
          Inc(ZxOut);
        End
        Else If Sym > 256 Then
        Begin
          Sym := Sym - 257;
          If Sym > 28 Then Exit;
          Len := ZxLBase[Sym] + ZxBits(ZxLExt[Sym]);
          Sym := ZxDecode(1);
          If (Sym < 0) Or (Sym > 29) Then Exit;
          Dist := ZxDBase[Sym] + ZxBits(ZxDExt[Sym]);
          If (Dist > ZxOut - Dst) Or (ZxOut + Len > ZxOutEnd) Then Exit;
          If Dist >= Len Then MoveMem(ZxOut - Dist, ZxOut, Len)
          Else
            For I := 0 To Len - 1 Do Mem[0:ZxOut + I] := Mem[0:ZxOut + I - Dist];
          ZxOut := ZxOut + Len;
        End;
      Until Sym = 256;
    If ZxIn > ZxInEnd Then Exit;
  Until Last = 1;
  ZxInflate := ZxOut - Dst;
End;

{ somme Adler-32 (RFC 1950) de N octets en A ; des tranches de 3800
  octets gardent les sommes sous 2^31 }
Function ZxAdler(A, N : LongInt) : LongInt;
Var S1, S2, K : LongInt;
Begin
  S1 := 1; S2 := 0;
  While N > 0 Do
  Begin
    K := N;
    If K > 3800 Then K := 3800;
    N := N - K;
    While K > 0 Do
    Begin
      S1 := S1 + Mem[0:A];
      S2 := S2 + S1;
      Inc(A);
      Dec(K);
    End;
    S1 := S1 Mod 65521;
    S2 := S2 Mod 65521;
  End;
  ZxAdler := (S2 Shl 16) Or S1;
End;

{ fichier lu en memoire (Buf, Size) compresse par MKZEXE ? }
Function ZxPacked(Buf, Size : LongInt) : Boolean;
Begin
  ZxPacked := (Size >= 64) And (MemW[0:Buf] = $5A4D) And (MemL[0:Buf + $1C] = ZxSig);
End;

{ decompresser un programme lu par ReadWholeFile : rend le tampon du
  fichier d'origine (Size devient sa taille) et libere Buf, ou rend Buf
  tel quel s'il n'est pas compresse ; 0 si le fichier est endommage ou
  si la memoire manque (Buf est alors libere) }
Function ExeUnpack(Buf : LongInt; Var Size : LongInt) : LongInt;
Var Orig, SOfs, SLen, Dst, N, B0, B1 : LongInt;
Begin
  ExeUnpack := Buf;
  If Not ZxPacked(Buf, Size) Then Exit;
  ExeUnpack := 0;
  Orig := MemL[0:Buf + $20];
  SOfs := MemL[0:Buf + $30];
  SLen := MemL[0:Buf + $34];
  LastError := ErrBadFormat;
  If (Orig < 64) Or (Orig > $08000000) Or (SOfs < 64) Or (SLen < 6) Or
     (SOfs + SLen > Size) Then
  Begin
    KLog('SYS0193: programme compresse endommage (descripteur OS2Z)');
    KFree(Buf);
    Exit;
  End;
  Dst := FileAlloc(Orig + 1);
  If Dst = 0 Then
  Begin
    LastError := ErrNotEnoughMem;
    KFree(Buf);
    Exit;
  End;
  { en-tete zlib : methode 8 (deflate), multiple de 31 }
  N := -1;
  B0 := Mem[0:Buf + SOfs];
  B1 := Mem[0:Buf + SOfs + 1];
  If ((B0 And 15) = 8) And (((B0 Shl 8) + B1) Mod 31 = 0) Then
    N := ZxInflate(Buf + SOfs + 2, SLen - 6, Dst, Orig);
  If (N <> Orig) Or (ZxAdler(Dst, Orig) <> MemL[0:Buf + $38]) Then
  Begin
    KLog('SYS0193: programme compresse endommage (flux deflate ou Adler-32)');
    KFree(Dst);
    KFree(Buf);
    Exit;
  End;
  KFree(Buf);
  Mem[0:Dst + Orig] := 0;
  Size := Orig;
  ExeUnpack := Dst;
End;

{ rendre la copie decompressee gardee par KrnTaskCtl 130 }
Procedure ZxCacheDrop;
Begin
  If ZxCBuf <> 0 Then KFree(ZxCBuf);
  ZxCBuf := 0;
  ZxCSize := 0;
  ZxCName := '';
End;

{ lire N octets a la position Pos du fichier ouvert H ; rend le nombre lu }
Function ZxReadAt(H, Pos, Dst, N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  ZxReadAt := 0;
  If N <= 0 Then Exit;
  SetFilePointer(H, Pos, 0, 0);
  Got := 0;
  If ReadFile(H, Dst, N, LongInt(@Got), 0) <> 0 Then ZxReadAt := Got;
End;

{ KrnTaskCtl 130 et 131 : lire Len octets du programme d'origine a la
  position Ofs (Info = False ; rend le nombre d'octets lus, -1 si le
  fichier ne s'ouvre pas), ou decrire le fichier (Info = True : Dst
  recoit 4 mots : 1 si compresse, taille d'origine, taille du fichier,
  longueur du flux zlib ; rend 1 si compresse, 0 sinon) }
Function ZxExeRead(Path : String; Ofs, Dst, Len : LongInt; Info : Boolean) : LongInt;
Var H, FSz, I, Orig, Hdr, ZT, NZ, Src, N, Buf, Sz : LongInt;
    D : Array[0..15] Of LongInt; Z : Array[0..2] Of LongInt; Nm : Array[0..259] Of Byte;
Begin
  ZxExeRead := -1;
  If (Ofs < 0) Or (Len < 0) Then Exit;
  PutPStr(LongInt(@Nm), Path, 256);
  H := CreateFileA(LongInt(@Nm), LongInt($80000000), 3, 0, 3, $80, 0);
  If (H = 0) Or (H = -1) Then Exit;
  FSz := GetFileSize(H, 0);
  FillMem(LongInt(@D), 64, 0);
  N := ZxReadAt(H, 0, LongInt(@D), 64);
  If Not ((N = 64) And ((D[0] And $FFFF) = $5A4D) And (D[7] = ZxSig)) Then
  Begin
    { fichier ordinaire }
    If Info Then
    Begin
      MemL[0:Dst] := 0; MemL[0:Dst + 4] := FSz;
      MemL[0:Dst + 8] := FSz; MemL[0:Dst + 12] := 0;
      ZxExeRead := 0;
    End
    Else ZxExeRead := ZxReadAt(H, Ofs, Dst, Len);
    CloseHandle(H);
    Exit;
  End;
  Orig := D[8]; Hdr := D[9]; ZT := D[10]; NZ := D[11] And $FFFF;
  If Info Then
  Begin
    MemL[0:Dst] := 1; MemL[0:Dst + 4] := Orig;
    MemL[0:Dst + 8] := FSz; MemL[0:Dst + 12] := D[13];
    ZxExeRead := 1;
    CloseHandle(H);
    Exit;
  End;
  If Ofs >= Orig Then Len := 0
  Else If Ofs + Len > Orig Then Len := Orig - Ofs;
  { tete gardee telle quelle, ou zone claire }
  Src := -1;
  If Ofs + Len <= Hdr Then Src := Ofs
  Else
    For I := 0 To NZ - 1 Do
      If (Src < 0) And (ZxReadAt(H, ZT + I * 12, LongInt(@Z), 12) = 12) And
         (Ofs >= Z[0]) And (Ofs + Len <= Z[0] + Z[1]) Then
        Src := Z[2] + Ofs - Z[0];
  If Src >= 0 Then
  Begin
    N := ZxReadAt(H, Src, Dst, Len);
    CloseHandle(H);
  End
  Else
  Begin
    { ailleurs : copie decompressee (gardee pour les lectures suivantes) }
    CloseHandle(H);
    If (ZxCBuf = 0) Or (ZxCName <> UpStr(Path)) Or (ZxCSize <> Orig) Or
       (ZxCAdler <> D[14]) Then
    Begin
      ZxCacheDrop;
      Buf := ReadWholeFile(Path, Sz);
      If Buf = 0 Then Exit;
      Buf := ExeUnpack(Buf, Sz);
      If Buf = 0 Then Exit;
      ZxCBuf := Buf; ZxCSize := Sz; ZxCAdler := D[14]; ZxCName := UpStr(Path);
    End;
    MoveMem(ZxCBuf + Ofs, Dst, Len);
    N := Len;
  End;
  { le descripteur occupe 1Ch-3Bh, nuls dans le fichier d'origine }
  For I := $1C To $3B Do
    If (I >= Ofs) And (I < Ofs + N) Then Mem[0:Dst + I - Ofs] := 0;
  ZxExeRead := N;
End;

{ Trouver un programme : nom tel quel puis .EXE, repertoire courant,
  repertoires de PATH, racine. Le resultat est calcule dans Res et
  affecte a la fin : le resultat d'une fonction chaine est un tampon de
  l'anneau du runtime, qui serait reutilise par les appels intermediaires. }
Function FindProgram(Name : String) : String;
Var Cands : Array[0..2] Of String; NC, I, P : LongInt; Dirs, D, Path, Res : String;
    Explicit : Boolean;
Begin
  Res := '';
  Name := UpStr(Trim(Name));
  NC := 0;
  If Name <> '' Then
  Begin
    If Pos('.', BaseName(Name)) > 0 Then
    Begin
      Cands[0] := Name; NC := 1;
    End
    Else
    Begin
      Cands[0] := Name + '.EXE'; Cands[1] := Name + '.COM'; Cands[2] := Name; NC := 3;
    End;
  End;
  For I := 0 To NC - 1 Do
    If Res = '' Then
    Begin
      Path := FullPath(Cands[I]);
      If DriveOk(Path) And FileExists(Path) Then Res := Path;
    End;
  Explicit := (Pos('\', Name) > 0) Or (Pos(':', Name) > 0);
  If (Res = '') And (NC > 0) And Not Explicit Then
  Begin
    P := EnvFind('PATH');
    If P <> 0 Then Dirs := PStr(P) Else Dirs := '';
    Dirs := Dirs + ';C:\';
    While (Dirs <> '') And (Res = '') Do
    Begin
      P := Pos(';', Dirs);
      If P > 0 Then
      Begin
        D := Copy(Dirs, 1, P - 1);
        Dirs := Copy(Dirs, P + 1, 255);
      End
      Else
      Begin
        D := Dirs; Dirs := '';
      End;
      D := Trim(D);
      If D <> '' Then
      Begin
        If D[Length(D)] <> '\' Then D := D + '\';
        For I := 0 To NC - 1 Do
          If Res = '' Then
          Begin
            Path := FullPath(D + Cands[I]);
            If DriveOk(Path) And FileExists(Path) Then Res := Path;
          End;
      End;
    End;
  End;
  { COMMAND.COM absent : l'interpreteur integre de la session DOS }
  If (Res = '') And ((Name = 'COMMAND') Or (Name = 'COMMAND.COM') Or
     (Copy(Name, Length(Name) - 11, 12) = '\COMMAND.COM')) Then Res := 'C:\COMMAND.COM';
  FindProgram := Res;
End;

{ --- Modules de liens dynamiques (DLL) ---
  Une DLL OS/2-0 (OS2PC, Library) est une image PE chargee (une seule
  fois) dans la region 00800000h-00FFFFFFh, projetee a l'identique et
  partagee par tous les processus. Elle est placee a sa base preferee
  (directive $IMAGEBASE d'OS2PC) si cette place est libre, sinon a la
  premiere place libre de la region : ses adresses absolues sont alors
  corrigees (section .reloc). Ses importations sont liees, puis son code
  d'initialisation (point d'entree) est execute. La table des modules est
  allouee dans le tas du noyau et doublee au besoin : le nombre de DLL
  n'est limite que par la place dans la region. }

Type
  TModule = Record
    Used     : Boolean;
    Name     : String[63];      { nom en majuscules, ex. DOSCALLS.DLL }
    Path     : String[127];
    Base     : LongInt;
    Size     : LongInt;
    NExp, Funcs, Names, Ords : LongInt;
    OrdBase, NFunc : LongInt;   { base des ordinaux, entrees de l'EAT }
  End;

  TModArr = Array[0..4095] Of TModule;
  PModArr = ^TModArr;

Var
  Mods      : PModArr;          { table des modules (tas du noyau) }
  ModCap    : LongInt;          { nombre d'entrees de la table }
  EntryTmp  : LongInt;

{ Entree libre de la table des modules (la table est doublee si elle est
  pleine) ; -1 si le tas du noyau est epuise }
Function NewModSlot : LongInt;
Var I, NC, A : LongInt;
Begin
  For I := 0 To ModCap - 1 Do
    If Not Mods^[I].Used Then
    Begin
      NewModSlot := I;
      Exit;
    End;
  If ModCap = 0 Then NC := ModFirstCap Else NC := ModCap * 2;
  NewModSlot := -1;
  A := KAlloc(NC * SizeOf(TModule));
  If A = 0 Then Exit;
  FillMem(A, NC * SizeOf(TModule), 0);
  If ModCap > 0 Then
  Begin
    MoveMem(LongInt(Mods), A, ModCap * SizeOf(TModule));
    KFree(LongInt(Mods));
  End;
  Mods := Pointer(A);
  NewModSlot := ModCap;
  ModCap := NC;
End;

{ La place [B, B + Sz[ de la region des DLL est-elle libre ? }
Function DllSpaceFree(B, Sz : LongInt) : Boolean;
Var I : LongInt; Ok : Boolean;
Begin
  Ok := (B >= DllBase) And (B + Sz <= DllTop) And (B + Sz <= PhysTop);
  For I := 0 To ModCap - 1 Do
    If Ok And Mods^[I].Used And (B < Mods^[I].Base + Mods^[I].Size) And (Mods^[I].Base < B + Sz) Then Ok := False;
  DllSpaceFree := Ok;
End;

{ Premiere place libre de Sz octets dans la region des DLL (0 : aucune) }
Function DllFindSpace(Sz : LongInt) : LongInt;
Var B, R : LongInt;
Begin
  R := 0;
  B := DllBase;
  While (R = 0) And (B + Sz <= DllTop) Do
  Begin
    If DllSpaceFree(B, Sz) Then R := B;
    B := B + DllAlign;
  End;
  DllFindSpace := R;
End;

{ Appliquer les relocalisations de base (IMAGE_REL_BASED_HIGHLOW) d'une
  image chargee a Base au lieu de sa base preferee (Delta) }
Procedure DllRelocate(Base, RelRva, RelSize, Delta : LongInt);
Var P, E, Page, BS, K, Ent, A : LongInt;
Begin
  P := Base + RelRva;
  E := P + RelSize;
  While P + 8 <= E Do
  Begin
    Page := MemL[0:P];
    BS := MemL[0:P + 4];
    If BS < 8 Then BS := E - P;              { bloc invalide : fin }
    For K := 0 To (BS - 8) Div 2 - 1 Do
    Begin
      Ent := MemW[0:P + 8 + K * 2];
      If (Ent Shr 12) = 3 Then
      Begin
        A := Base + Page + (Ent And 4095);
        MemL[0:A] := MemL[0:A] + Delta;
      End;
    End;
    P := P + BS;
  End;
End;

Function ModuleExport(M : LongInt; Name : String; Ordinal : LongInt) : LongInt;
Var I, O, Base : LongInt; U : String;
Begin
  ModuleExport := 0;
  If (M < 0) Or Not Mods^[M].Used Then Exit;
  Base := Mods^[M].Base;
  If Name = '' Then
  Begin
    { par ordinal (base des ordinaux de la DLL, entree non nulle) }
    I := Ordinal - Mods^[M].OrdBase;
    If (I >= 0) And (I < Mods^[M].NFunc) Then
      If MemL[0:Mods^[M].Funcs + I * 4] <> 0 Then
        ModuleExport := Base + MemL[0:Mods^[M].Funcs + I * 4];
    Exit;
  End;
  U := UpStr(Name);
  For I := 0 To Mods^[M].NExp - 1 Do
    If MemNameEq(Base + MemL[0:Mods^[M].Names + I * 4], U) Then
    Begin
      O := MemW[0:Mods^[M].Ords + I * 2];
      ModuleExport := Base + MemL[0:Mods^[M].Funcs + O * 4];
      Exit;
    End;
End;

Function FindModule(Name : String) : LongInt;
Var I : LongInt;
Begin
  FindModule := -1;
  Name := UpStr(BaseName(Name));
  If Pos('.', Name) = 0 Then Name := Name + '.DLL';
  For I := 0 To ModCap - 1 Do
    If Mods^[I].Used And (Mods^[I].Name = Name) Then
    Begin
      FindModule := I;
      Exit;
    End;
End;

Procedure CallEntry(E : LongInt);
Begin
  EntryTmp := E;
  asm
    pushad
    mov eax,EntryTmp
    call eax
    popad
  end;
End;

Function LoadModule(Name : String) : LongInt; Forward;

{ Adresse d'une importation : couche de base du noyau, puis DLL nommee }
Function ResolveImport(ADll, ANm : String) : LongInt;
Var A, M : LongInt; Dll, Nm : String;
Begin
  Dll := ADll; Nm := ANm;
  A := KernelExport(Nm);
  If A = 0 Then
  Begin
    M := LoadModule(Dll);
    If M >= 0 Then A := ModuleExport(M, Nm, 0);
  End;
  ResolveImport := A;
End;

{ Chercher le fichier d'une DLL : nom tel quel, LIBPATH, PATH, racine }
Function FindLibrary(Name : String) : String;
Var Dirs, D, Path, Res : String; P : LongInt;
Begin
  Res := '';
  Name := UpStr(Trim(Name));
  If Pos('.', BaseName(Name)) = 0 Then Name := Name + '.DLL';
  If (Pos('\', Name) > 0) Or (Pos(':', Name) > 0) Then
  Begin
    Path := FullPath(Name);
    If FileExists(Path) Then Res := Path;
  End
  Else
  Begin
    Dirs := LibPath + ';C:\;C:\DLL';
    P := EnvFind('PATH');
    If P <> 0 Then Dirs := Dirs + ';' + PStr(P);
    While (Dirs <> '') And (Res = '') Do
    Begin
      P := Pos(';', Dirs);
      If P > 0 Then
      Begin
        D := Trim(Copy(Dirs, 1, P - 1));
        Dirs := Copy(Dirs, P + 1, 255);
      End
      Else
      Begin
        D := Trim(Dirs); Dirs := '';
      End;
      If D <> '' Then
      Begin
        If D[Length(D)] <> '\' Then D := D + '\';
        Path := FullPath(D + Name);
        If DriveOk(Path) And FileExists(Path) Then Res := Path;
      End;
    End;
  End;
  FindLibrary := Res;
End;

Function LoadModule(Name : String) : LongInt;
Var
  M, I, Buf, Size, Pe, Opt, NSect, OptSize, Base, ImgSize, HdrSize, Entry : LongInt;
  Sec, VSize, VAddr, RawSize, RawPtr, N, ImpRva, ExpRva, Desc, Thunks, Iat, J, V, Adr : LongInt;
  Pref, RelRva, RelSize : LongInt;
  Path, Nm, Dll : String;
  SaveFilter, SaveProc : LongInt;
Begin
  M := FindModule(Name);
  LoadModule := M;
  If M >= 0 Then Exit;
  LoadModule := -1;
  SplTick;
  LastError := 126;                        { ERROR_MOD_NOT_FOUND }
  Buf := 0;
  If HdBoot And (Not IfsVols[2].Mounted) And (BootIfsSize > 0) And (UpStr(BaseName(Trim(Name))) = BootIfsName) Then
  Begin
    { demarrage d'un disque dur : le pilote de C: a ete charge en memoire
      par OS2LDR (zone d'amorcage), C: n'est pas encore monte }
    Path := 'C:\' + BootIfsName;
    Size := BootIfsSize;
    Buf := KAlloc(Size + 1);
    If Buf = 0 Then Exit;
    MoveMem(BootIfsBuf, Buf, Size);
  End
  Else
  Begin
    Path := FindLibrary(Name);
    If Path = '' Then Exit;
  End;
  M := NewModSlot;
  If M < 0 Then
  Begin
    If Buf <> 0 Then KFree(Buf);
    LastError := 8;                        { ERROR_NOT_ENOUGH_MEMORY }
    Exit;
  End;
  If Buf = 0 Then Buf := ReadWholeFile(Path, Size);
  If Buf = 0 Then Exit;
  LastError := ErrBadFormat;
  { DLL d'OS/2 au format LX }
  If LxHeader(Buf, Size) <> 0 Then
  Begin
    If LxLoadDll(Path, Buf, Size, M) Then
    Begin
      LastError := 0;
      LoadModule := M;
    End
    Else
    Begin
      ConPutLn('SYS0191: ' + Path + ' : ' + LxLastErr + '.');
      KLog('LX : ' + Path + ' : ' + LxLastErr);
    End;
    KFree(Buf);
    Exit;
  End;
  Pe := Buf + MemL[0:Buf + $3C];
  If (MemW[0:Buf] <> $5A4D) Or (MemL[0:Pe] <> $00004550) Or (MemW[0:Pe + 4] <> $014C) Then
  Begin
    KFree(Buf);
    Exit;
  End;
  NSect := MemW[0:Pe + 6];
  OptSize := MemW[0:Pe + 20];
  Opt := Pe + 24;
  Entry := MemL[0:Opt + 16];
  Pref := MemL[0:Opt + 28];
  ImgSize := (MemL[0:Opt + 56] + 4095) And Not 4095;
  HdrSize := MemL[0:Opt + 60];
  ExpRva := MemL[0:Opt + 96];
  ImpRva := MemL[0:Opt + 104];
  RelRva := MemL[0:Opt + 136];
  RelSize := MemL[0:Opt + 140];
  { place dans la region des DLL : la base preferee si elle est libre,
    sinon (DLL relocalisable) la premiere place libre }
  Base := Pref;
  If Not DllSpaceFree(Base, ImgSize) Then
  Begin
    If (RelRva = 0) Or (RelSize = 0) Then
    Begin
      ConPutLn('SYS0191: ' + Path + ' n''est pas relocalisable et sa place (' + HexStr(Pref, 8) +
               'h) est prise ou hors de la region des DLL (00800000h-00FFFFFFh).');
      KFree(Buf);
      Exit;
    End;
    Base := DllFindSpace(ImgSize);
    If Base = 0 Then
    Begin
      { region pleine : bloc de memoire physique (au-dela de 16 Mo, vu a la
        meme adresse par tous les processus), garde tant que la DLL l'est }
      Base := PAlloc((ImgSize + 4095) And Not 4095);
      If Base <> 0 Then
        KLog(UpStr(BaseName(Path)) + ' : region des DLL pleine, chargee en ' + HexStr(Base, 8) + 'h.');
    End;
    If Base = 0 Then
    Begin
      ConPutLn('SYS0191: plus de place dans la region des DLL pour ' + Path + '.');
      LastError := 8;
      KFree(Buf);
      Exit;
    End;
  End;
  FillMem(Base, ImgSize, 0);
  MoveMem(Buf, Base, HdrSize);
  Sec := Opt + OptSize;
  For I := 0 To NSect - 1 Do
  Begin
    VSize := MemL[0:Sec + 8];
    VAddr := MemL[0:Sec + 12];
    RawSize := MemL[0:Sec + 16];
    RawPtr := MemL[0:Sec + 20];
    N := RawSize;
    If (VSize > 0) And (N > VSize) Then N := VSize;
    If (N > 0) And (VAddr + N <= ImgSize) And (RawPtr + N <= Size) Then
      MoveMem(Buf + RawPtr, Base + VAddr, N);
    Sec := Sec + 40;
  End;
  KFree(Buf);
  If Base <> Pref Then
  Begin
    DllRelocate(Base, RelRva, RelSize, Base - Pref);
    MemL[0:Base + MemL[0:Base + $3C] + 52] := Base;     { ImageBase de l'en-tete }
    KLog(UpStr(BaseName(Path)) + ' relogee en ' + HexStr(Base, 8) + 'h (base ' + HexStr(Pref, 8) + 'h prise).');
  End;
  Mods^[M].Used := True;
  Mods^[M].Name := UpStr(BaseName(Path));
  Mods^[M].Path := Path;
  Mods^[M].Base := Base;
  Mods^[M].Size := ImgSize;
  Mods^[M].NExp := 0;
  Mods^[M].OrdBase := 1;
  Mods^[M].NFunc := 0;
  If ExpRva <> 0 Then
  Begin
    Mods^[M].NExp := MemL[0:Base + ExpRva + 24];
    Mods^[M].OrdBase := MemL[0:Base + ExpRva + 16];
    Mods^[M].NFunc := MemL[0:Base + ExpRva + 20];
    Mods^[M].Funcs := Base + MemL[0:Base + ExpRva + 28];
    Mods^[M].Names := Base + MemL[0:Base + ExpRva + 32];
    Mods^[M].Ords := Base + MemL[0:Base + ExpRva + 36];
  End;
  { importations }
  If ImpRva <> 0 Then
  Begin
    Desc := Base + ImpRva;
    While MemL[0:Desc + 12] <> 0 Do
    Begin
      Dll := PStr(Base + MemL[0:Desc + 12]);
      Thunks := MemL[0:Desc];
      Iat := MemL[0:Desc + 16];
      If Thunks = 0 Then Thunks := Iat;
      J := 0;
      V := MemL[0:Base + Thunks];
      While V <> 0 Do
      Begin
        Nm := PStr(Base + V + 2);
        Adr := KernelExport(Nm);
        If (Adr = 0) And (UpStr(Dll) <> Mods^[M].Name) Then
        Begin
          I := LoadModule(Dll);
          If I >= 0 Then Adr := ModuleExport(I, Nm, 0);
        End;
        If Adr = 0 Then Adr := ModuleExport(M, Nm, 0);
        If Adr = 0 Then
        Begin
          ConPutLn('SYS0191: ' + Nm + ' introuvable (' + Path + ').');
          Mods^[M].Used := False;
          LastError := 127;
          Exit;
        End;
        MemL[0:Base + Iat + J * 4] := Adr;
        Inc(J);
        V := MemL[0:Base + Thunks + J * 4];
      End;
      Desc := Desc + 20;
    End;
  End;
  { initialisation de la DLL (sans modifier le filtre d'exceptions) }
  If Entry <> 0 Then
  Begin
    If CurProc >= 0 Then SaveFilter := Procs[CurProc].Filter Else SaveFilter := ExcFilter;
    SaveProc := CurProc;
    CallEntry(Base + Entry);
    If SaveProc >= 0 Then Procs[SaveProc].Filter := SaveFilter Else ExcFilter := SaveFilter;
  End;
  LastError := 0;
  LoadModule := M;
  TraceEv(3, 1, 'charge ' + Path);
End;

{ Charger un programme PE ; rend le numero de processus ou -1 }
Function LoadProgram(Path, CmdLine : String) : LongInt;
Var
  Buf, Size, Pe, Opt, NSect, OptSize, Base, ImgSize, HdrSize, Entry : LongInt;
  Total, Phys, PhysSize, Pid, I, Sec, VSize, VAddr, RawSize, RawPtr, N : LongInt;
  ImpRva, Desc, Thunks, Iat, J, V, Adr, StkSz, PtA : LongInt;
  RelRva, RelSz, RelPos, RelEnd, RelPage, RelBlk, Delta : LongInt;
  Nm : String;
Begin
  LoadProgram := -1;
  { programme MS-DOS : machine virtuelle DOS }
  If IsDosFile(Path) Then
  Begin
    LoadProgram := LoadDosProgram(Path, CmdLine);
    Exit;
  End;
  { la copie decompressee gardee par KrnTaskCtl 130 rend sa memoire }
  ZxCacheDrop;
  Buf := ReadWholeFile(Path, Size);
  If Buf = 0 Then Exit;
  { programme compresse par MKZEXE (partie 13f) : decompresse ici, il se
    charge ensuite comme le fichier d'origine }
  Buf := ExeUnpack(Buf, Size);
  If Buf = 0 Then Exit;
  LastError := ErrBadFormat;
  { programme 16 bits d'OS/2 1.x (NE) }
  If NeIsOs2(Buf, Size) <> 0 Then
  Begin
    LoadProgram := NeLoadExe(Path, CmdLine, Buf, Size);
    KFree(Buf);
    Exit;
  End;
  { programme de Windows 3.x : une session WIN-OS/2 (partie 13g) }
  If W16IsWin(Buf, Size) Then
  Begin
    KFree(Buf);
    LoadProgram := W16Launch(Path, CmdLine);
    Exit;
  End;
  { programme d'OS/2 au format LX }
  If LxHeader(Buf, Size) <> 0 Then
  Begin
    LoadProgram := LxLoadExe(Path, CmdLine, Buf, Size);
    KFree(Buf);
    Exit;
  End;
  If (Size < 512) Or (MemW[0:Buf] <> $5A4D) Then
  Begin
    KFree(Buf);
    Exit;
  End;
  Pe := Buf + MemL[0:Buf + $3C];
  If (MemL[0:Pe] <> $00004550) Or (MemW[0:Pe + 4] <> $014C) Then
  Begin
    KFree(Buf);
    Exit;
  End;
  NSect := MemW[0:Pe + 6];
  OptSize := MemW[0:Pe + 20];
  Opt := Pe + 24;
  Entry := MemL[0:Opt + 16];
  Base := MemL[0:Opt + 28];
  ImgSize := MemL[0:Opt + 56];
  HdrSize := MemL[0:Opt + 60];
  ImpRva := MemL[0:Opt + 104];
  If Base <> ProcWinBase Then
  Begin
    ConPutLn('SYS0193: ' + Path + ' n''est pas lie a l''adresse 00400000h.');
    KFree(Buf);
    Exit;
  End;
  Total := (ImgSize + 4095) And Not 4095;
  { pile : 256 Ko, ou la reserve de l'en-tete PE (SizeOfStackReserve)
    quand le programme en demande plus de 1 Mo ({$M} d'OS2PC ; 1 Mo est
    la valeur par defaut), jusqu'a 8 Mo }
  StkSz := MemL[0:Opt + 72];
  If (StkSz > $100000) And (StkSz <= $800000) Then StkSz := (StkSz + 4095) And Not 4095
  Else StkSz := ProcStackSize;
  PhysSize := Total + StkSz;
  { programme de plus de 4 Mo (image et variables globales) : il ne tient
    pas dans la fenetre ; OS2PC lui ajoute alors une section .reloc
    (relocalisations de base) et l'image est chargee a son adresse
    physique, comme un LX de plus de 4 Mo (Procs[].ImgBase, pas de table
    des pages de fenetre) ; au plus 64 Mo }
  RelRva := 0; RelSz := 0;
  If OptSize >= 144 Then
  Begin
    RelRva := MemL[0:Opt + 136];
    RelSz := MemL[0:Opt + 140];
  End;
  If (Total > ProcWinSize) And ((RelRva = 0) Or (RelSz < 8) Or (RelRva + RelSz > Total) Or
     (Total > $04000000)) Then
  Begin
    LastError := ErrNotEnoughMem;
    KFree(Buf);
    Exit;
  End;
  Pid := -1;
  For I := MaxProcs - 1 DownTo 0 Do
    If Not Procs[I].Used Then Pid := I;
  If Pid < 0 Then
  Begin
    LastError := 164;   { plus de processus }
    KFree(Buf);
    Exit;
  End;
  Phys := PAlloc(PhysSize);
  If Phys = 0 Then
  Begin
    LastError := ErrNotEnoughMem;
    KFree(Buf);
    Exit;
  End;
  { table des pages : prise avant les importations, et verifiee (sans
    elle, le programme s'executerait sans fenetre) ; aucune pour un
    programme de plus de 4 Mo (charge a son adresse physique) }
  If Total > ProcWinSize Then PtA := -1 Else PtA := PtNew;
  If PtA = 0 Then
  Begin
    ConPutLn('SYS0008: memoire insuffisante pour la table des pages de ' + Path + '.');
    LastError := ErrNotEnoughMem;
    PFree(Phys);
    KFree(Buf);
    Exit;
  End;
  { image : en-tetes puis sections }
  FillMem(Phys, PhysSize, 0);
  MoveMem(Buf, Phys, HdrSize);
  Sec := Opt + OptSize;
  For I := 0 To NSect - 1 Do
  Begin
    VSize := MemL[0:Sec + 8];
    VAddr := MemL[0:Sec + 12];
    RawSize := MemL[0:Sec + 16];
    RawPtr := MemL[0:Sec + 20];
    N := RawSize;
    If (VSize > 0) And (N > VSize) Then N := VSize;
    If (N > 0) And (VAddr + N <= Total) And (RawPtr + N <= Size) Then
      MoveMem(Buf + RawPtr, Phys + VAddr, N);
    Sec := Sec + 40;
  End;
  KFree(Buf);
  { programme de plus de 4 Mo : relocalisations de base (blocs d'une page,
    entrees IMAGE_REL_BASED_HIGHLOW) de 00400000h vers l'adresse physique }
  If PtA = -1 Then
  Begin
    PtA := 0;
    Delta := Phys - ProcWinBase;
    RelPos := Phys + RelRva;
    RelEnd := RelPos + RelSz;
    While RelPos + 8 <= RelEnd Do
    Begin
      RelPage := MemL[0:RelPos];
      RelBlk := MemL[0:RelPos + 4];
      If (RelBlk < 8) Or (RelPos + RelBlk > RelEnd) Then Break;
      For J := 0 To (RelBlk - 8) Div 2 - 1 Do
      Begin
        V := MemW[0:RelPos + 8 + J * 2];
        If ((V Shr 12) = 3) And (RelPage + (V And $FFF) + 4 <= Total) Then
          MemL[0:Phys + RelPage + (V And $FFF)] := MemL[0:Phys + RelPage + (V And $FFF)] + Delta;
      End;
      RelPos := RelPos + RelBlk;
    End;
    KSerLog('PE : ' + Path + ' (' + IntStr(Total Div 1024) + ' Ko) charge en ' + HexStr(Phys, 8) + 'h.');
  End;
  { liaison des importations par nom }
  If ImpRva <> 0 Then
  Begin
    Desc := Phys + ImpRva;
    While MemL[0:Desc + 12] <> 0 Do
    Begin
      Thunks := MemL[0:Desc];
      Iat := MemL[0:Desc + 16];
      If Thunks = 0 Then Thunks := Iat;
      J := 0;
      V := MemL[0:Phys + Thunks];
      While V <> 0 Do
      Begin
        If V < 0 Then
        Begin
          ConPutLn('SYS0191: importation par ordinal non prise en charge.');
          PFree(Phys);
          PtFree(PtA);
          Exit;
        End;
        Nm := PStr(Phys + V + 2);
        Adr := ResolveImport(PStr(Phys + MemL[0:Desc + 12]), Nm);
        If Adr = 0 Then
        Begin
          ConPutLn('SYS0191: ' + Nm + ' introuvable dans ' +
                   PStr(Phys + MemL[0:Desc + 12]) + ' (' + Path + ').');
          LastError := 127;
          PFree(Phys);
          PtFree(PtA);
          Exit;
        End;
        MemL[0:Phys + Iat + J * 4] := Adr;
        Inc(J);
        V := MemL[0:Phys + Thunks + J * 4];
      End;
      Desc := Desc + 20;
    End;
  End;
  { processus }
  Procs[Pid].Used := True;
  Procs[Pid].Running := False;
  Procs[Pid].Parent := CurProc;
  Procs[Pid].PhysBase := Phys;
  Procs[Pid].PhysSize := PhysSize;
  Procs[Pid].ImageSize := Total;
  Procs[Pid].ImgBase := 0;
  Procs[Pid].PtAlloc := PtA;
  If Total > ProcWinSize Then
  Begin
    Procs[Pid].ImgBase := Phys;
    Procs[Pid].PageTable := 0;
  End
  Else
  Procs[Pid].PageTable := BuildPageTableAt(Procs[Pid].PtAlloc, Phys, Total);
  Procs[Pid].ExitCode := 259;
  Procs[Pid].Filter := 0;
  Procs[Pid].CmdLine := CmdLine;
  Procs[Pid].CmdBuf := KAlloc(Length(CmdLine) + 1);
  If Procs[Pid].CmdBuf <> 0 Then PutPStr(Procs[Pid].CmdBuf, CmdLine, 256);
  Procs[Pid].Name := BaseName(Path);
  Procs[Pid].Path := Path;
  If NextSerial < 2 Then NextSerial := 2;      { PID 1 : le noyau }
  Procs[Pid].Serial := NextSerial;
  Inc(NextSerial);
  { la redirection de la sortie et de l'entree standard est heritee du
    parent }
  Procs[Pid].StdOutH := 0;
  Procs[Pid].StdInH := 0;
  If CurProc >= 0 Then Procs[Pid].StdOutH := Procs[CurProc].StdOutH;
  If CurProc >= 0 Then Procs[Pid].StdInH := Procs[CurProc].StdInH;
  Procs[Pid].CurDir := CurDir;
  Procs[Pid].MemLive := True;
  Procs[Pid].HandleOpen := False;
  Procs[Pid].NoPreempt := False;
  Procs[Pid].PrioCls := 2;
  Procs[Pid].NextTid := 2;
  Procs[Pid].Sess := 0;
  If CurProc >= 0 Then Procs[Pid].Sess := Procs[CurProc].Sess;
  If (NextSess >= 0) And SUsed[NextSess] Then
  Begin
    Procs[Pid].Sess := NextSess;
    SNew[NextSess] := False;
    NextSess := -1;
  End;
  Procs[Pid].ConSess := Procs[Pid].Sess;
  Procs[Pid].IsLx := False; Procs[Pid].LxFs := 0; Procs[Pid].LxTib := 0;
  If Procs[Pid].ImgBase <> 0 Then ProcEntry[Pid] := Phys + Entry
  Else ProcEntry[Pid] := ProcWinBase + Entry;
  ProcStack[Pid] := Phys + PhysSize - 16;
  LastError := 0;
  LoadProgram := Pid;
End;

{ --- Memoire physique des processus (blocs tries par adresse) --- }
Function PAlloc(Size : LongInt) : LongInt;
Var I, J, Cand : LongInt;
Begin
  PAlloc := 0;
  Size := (Size + 4095) And Not 4095;
  If (Size <= 0) Or (PCount >= MaxPBlk) Then Exit;
  Cand := PhysProcBase;
  I := 0;
  While I < PCount Do
  Begin
    If Cand + Size <= PBase[I] Then Break;
    If PBase[I] + PSize[I] > Cand Then Cand := (PBase[I] + PSize[I] + 4095) And Not 4095;
    Inc(I);
  End;
  If Cand + Size > PhysTop Then Exit;
  For J := PCount DownTo I + 1 Do
  Begin
    PBase[J] := PBase[J - 1]; PSize[J] := PSize[J - 1];
  End;
  PBase[I] := Cand; PSize[I] := Size;
  Inc(PCount);
  PAlloc := Cand;
End;

{ grands blocs de memoire d'un processus (KrnTaskCtl 15 a 17 :
  DosAllocMem de 64 Ko et plus) : memoire physique au-dela de 16 Mo, vue
  a la meme adresse lineaire, rendue a la fin du processus }
Const
  MaxXBlk = 2048;
Var
  XBase, XOwner : Array[0..MaxXBlk - 1] Of LongInt;

Procedure PFree(Base : LongInt);
Var I, J : LongInt;
Begin
  For I := 0 To PCount - 1 Do
    If PBase[I] = Base Then
    Begin
      For J := I To PCount - 2 Do
      Begin
        PBase[J] := PBase[J + 1]; PSize[J] := PSize[J + 1];
      End;
      Dec(PCount);
      Exit;
    End;
End;

{ grand bloc du processus courant : Size octets de memoire physique au-dela
  de 16 Mo (mis a zero), rendu a la fin du processus ; 0 s'il n'y en a pas }
Function XBlkAlloc(Size : LongInt) : LongInt;
Var K, Sz, S : LongInt;
Begin
  XBlkAlloc := 0;
  If (CurProc < 0) Or (Size <= 0) Then Exit;
  K := 0;
  While (K < MaxXBlk) And (XBase[K] <> 0) Do Inc(K);
  If K >= MaxXBlk Then Exit;
  Sz := (Size + 4095) And Not 4095;
  S := PAlloc(Sz);
  If S = 0 Then Exit;
  FillMem(S, Sz, 0);
  XBase[K] := S; XOwner[K] := CurProc;
  XBlkAlloc := S;
End;

{ rendre le grand bloc A ; False si A n'en est pas un }
Function XBlkFree(A : LongInt) : Boolean;
Var K : LongInt;
Begin
  XBlkFree := False;
  If A < PhysProcBase Then Exit;
  For K := 0 To MaxXBlk - 1 Do
    If XBase[K] = A Then
    Begin
      PFree(A);
      XBase[K] := 0;
      XBlkFree := True;
      Exit;
    End;
End;

{ taille du grand bloc A (0 si A n'en est pas un) }
Function XBlkSize(A : LongInt) : LongInt;
Var K, I : LongInt;
Begin
  XBlkSize := 0;
  If A < PhysProcBase Then Exit;
  For K := 0 To MaxXBlk - 1 Do
    If XBase[K] = A Then
      For I := 0 To PCount - 1 Do
        If PBase[I] = A Then XBlkSize := PSize[I];
End;

{ --- Arenes des processus : petits blocs (moins de 64 Ko) au-dela du
  quota du tas du noyau. Une arene est un grand bloc du processus (rendu
  avec eux a la fin du processus) decoupe comme le tas du noyau (en-tete
  de 16 octets : signature, taille, proprietaire). Recherche du premier
  bloc libre a partir du dernier bloc donne (ArRover) ; ArFail retient
  la plus petite demande refusee depuis la derniere liberation, pour ne
  pas reparcourir une arene pleine. --- }
Const
  MaxAr = 256;
Var
  ArBase, ArEnd, ArOwner, ArRover, ArFail : Array[0..MaxAr - 1] Of LongInt;
  ArLast : LongInt;

Function ArFit(K, Need : LongInt) : LongInt;
Var P, BS, Start : LongInt; Wrap : Boolean;
Begin
  ArFit := 0;
  If Need >= ArFail[K] Then Exit;
  Start := ArRover[K];
  P := Start; Wrap := False;
  While True Do
  Begin
    If P >= ArEnd[K] Then
    Begin
      If Wrap Then Break;
      Wrap := True;
      P := ArBase[K];
    End;
    If Wrap And (P >= Start) Then Break;
    BS := MemL[0:P + 4];
    If (BS <= 0) Or (P + BS > ArEnd[K]) Then
    Begin
      ArFail[K] := 0;   { arene abimee : ne plus s'en servir }
      Exit;
    End;
    If MemL[0:P] = HeapMagicFree Then
    Begin
      While (P + BS < ArEnd[K]) And (MemL[0:P + BS] = HeapMagicFree) Do
      Begin
        BS := BS + MemL[0:P + BS + 4];
        MemL[0:P + 4] := BS;
      End;
      If (ArRover[K] > P) And (ArRover[K] < P + BS) Then ArRover[K] := P;
      If BS >= Need Then
      Begin
        If BS - Need >= 32 Then
        Begin
          MemL[0:P + Need] := HeapMagicFree;
          MemL[0:P + Need + 4] := BS - Need;
          MemL[0:P + Need + 8] := -1;
          MemL[0:P + 4] := Need;
        End;
        MemL[0:P] := HeapMagicUsed;
        MemL[0:P + 8] := ArOwner[K];
        ArRover[K] := P + MemL[0:P + 4];
        If ArRover[K] >= ArEnd[K] Then ArRover[K] := ArBase[K];
        ArFit := P + 16;
        Exit;
      End;
    End;
    P := P + BS;
  End;
  ArFail[K] := Need;
End;

Function ArAlloc(Size : LongInt) : LongInt;
Var K, Need, N, Sz, S, Free : LongInt;
Begin
  ArAlloc := 0;
  If (CurProc < 0) Or (Size <= 0) Or (Size > 65536) Then Exit;
  Need := ((Size + 15) And Not 15) + 16;
  { derniere arene servie, puis les autres du processus }
  If (ArLast >= 0) And (ArBase[ArLast] <> 0) And (ArOwner[ArLast] = CurProc) Then
  Begin
    S := ArFit(ArLast, Need);
    If S <> 0 Then
    Begin
      ArAlloc := S;
      Exit;
    End;
  End;
  N := 0; Free := -1;
  For K := 0 To MaxAr - 1 Do
    If ArBase[K] = 0 Then
    Begin
      If Free < 0 Then Free := K;
    End
    Else If ArOwner[K] = CurProc Then
    Begin
      Inc(N);
      If K <> ArLast Then
      Begin
        S := ArFit(K, Need);
        If S <> 0 Then
        Begin
          ArLast := K;
          ArAlloc := S;
          Exit;
        End;
      End;
    End;
  If Free < 0 Then Exit;
  { nouvelle arene : 256 Ko, puis plus grandes (jusqu'a 4 Mo) }
  Sz := 262144;
  While (N >= 2) And (Sz < 4194304) Do
  Begin
    Sz := Sz * 2;
    N := N - 2;
  End;
  S := XBlkAlloc(Sz);
  If S = 0 Then
  Begin
    Sz := 131072;
    S := XBlkAlloc(Sz);
    If S = 0 Then Exit;
  End;
  MemL[0:S] := HeapMagicFree;
  MemL[0:S + 4] := Sz;
  MemL[0:S + 8] := -1;
  ArBase[Free] := S; ArEnd[Free] := S + Sz; ArOwner[Free] := CurProc;
  ArRover[Free] := S; ArFail[Free] := $7FFFFFFF;
  ArLast := Free;
  ArAlloc := ArFit(Free, Need);
End;

{ arene contenant l'adresse A (-1 sinon) }
Function ArOf(A : LongInt) : LongInt;
Var K : LongInt;
Begin
  ArOf := -1;
  If A < PhysProcBase Then Exit;
  For K := 0 To MaxAr - 1 Do
    If (ArBase[K] <> 0) And (A > ArBase[K]) And (A < ArEnd[K]) Then
    Begin
      ArOf := K;
      Exit;
    End;
End;

{ liberer le bloc A d'une arene ; False si A n'est pas dans une arene }
Function ArFree(A : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := ArOf(A);
  ArFree := K >= 0;
  If K < 0 Then Exit;
  If MemL[0:A - 16] <> HeapMagicUsed Then Exit;
  MemL[0:A - 16] := HeapMagicFree;
  ArFail[K] := $7FFFFFFF;
End;

Function ArSize(A : LongInt) : LongInt;
Var K : LongInt;
Begin
  ArSize := -1;
  K := ArOf(A);
  If (K >= 0) And (MemL[0:A - 16] = HeapMagicUsed) Then ArSize := MemL[0:A - 12] - 16;
End;

{ fin du processus Pid : ses arenes (grands blocs, rendus par l'appelant) }
Procedure ArDrop(Pid : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxAr - 1 Do
    If (ArBase[K] <> 0) And (ArOwner[K] = Pid) Then ArBase[K] := 0;
  KUse[Pid] := 0;
End;

Function PhysFree : LongInt;
Var I, T : LongInt;
Begin
  T := PhysTop - PhysProcBase;
  For I := 0 To PCount - 1 Do T := T - PSize[I];
  PhysFree := T;
End;

{ --- Sessions --- }

Procedure SessMap(S : LongInt; Fg : Boolean);
Var I : LongInt;
Begin
  For I := 0 To 15 Do
    If Fg Then MemL[0:SPT[S] + ($A0 + I) * 4] := (($A0 + I) Shl 12) Or 7
    Else MemL[0:SPT[S] + ($A0 + I) * 4] := (GfxScratch + I * 4096) Or 7;
  For I := 0 To 7 Do
    If Fg Then MemL[0:SPT[S] + ($B8 + I) * 4] := (($B8 + I) Shl 12) Or 7
    Else MemL[0:SPT[S] + ($B8 + I) * 4] := (SLvb[S] + I * 4096) Or 7;
End;

Function NewSessAt(S : LongInt; Title : String; Mode : LongInt) : Boolean;
Var I : LongInt;
Begin
  NewSessAt := False;
  SPT[S] := PAlloc(4096);
  SLvb[S] := PAlloc(32768);
  If (SPT[S] = 0) Or (SLvb[S] = 0) Then Exit;
  For I := 0 To 1023 Do MemL[0:SPT[S] + I * 4] := (I Shl 12) Or 3;
  For I := 0 To 16383 Do MemW[0:SLvb[S] + I * 2] := $0720;
  SUsed[S] := True; SNew[S] := False; SPause[S] := False; SPrompt[S] := False; SMode[S] := Mode; STitle[S] := Title; SRet[S] := CurSess;
  SCurRow[S] := 0; SCurCol[S] := 0; SAttr[S] := 7; SConRows[S] := ScrRows; SConOwn[S] := -2;
  SKbdMode[S] := 0; SKbdHead[S] := 0; SKbdTail[S] := 0; SLinePos[S] := 0;
  SLineReady[S] := False; SLineBuf[S] := '';
  SessMap(S, False);
  NewSessAt := True;
End;

Function NewSess(Title : String; Mode : LongInt) : LongInt;
Var I, S : LongInt;
Begin
  S := -1;
  For I := MaxSess - 1 DownTo 1 Do
    If Not SUsed[I] Then S := I;
  If (S >= 0) And Not NewSessAt(S, Title, Mode) Then S := -1;
  NewSess := S;
End;

Procedure FreeSess(S : LongInt);
Var K : LongInt;
Begin
  { pseudo-terminal de cette session : plus de session (le numero peut
    resservir a une autre) }
  For K := 0 To MaxPty - 1 Do
    If PtyUsed[K] And (PtySess[K] = S) Then PtySess[K] := -1;
  PFree(SPT[S]); PFree(SLvb[S]);
  If SHist[S] <> 0 Then PFree(SHist[S]);
  SHist[S] := 0; SHistCap[S] := 0; SHistCnt[S] := 0; SHistHead[S] := 0; SHistTot[S] := 0;
  SUsed[S] := False;
  If PmSess = S Then PmSess := -1;
  SyncFlags;
End;

Procedure SaveSess(S : LongInt);
Var I : LongInt;
Begin
  SCurRow[S] := CurRow; SCurCol[S] := CurCol; SAttr[S] := TextAttr; SConRows[S] := ConRows;
  SConOwn[S] := ConRowsOwner; SKbdMode[S] := KbdMode; SKbdHead[S] := KbdHead; SKbdTail[S] := KbdTail;
  SLinePos[S] := LinePos; SLineReady[S] := LineReady; SLineBuf[S] := LineBuf;
  For I := 0 To 63 Do
  Begin
    SKbdBuf[S * 64 + I] := KbdBuf[I]; SKbdXt[S * 64 + I] := KbdXt[I]; SKbdTm[S * 64 + I] := KbdTm[I];
  End;
End;

Procedure LoadSess(S : LongInt);
Var I : LongInt;
Begin
  CurRow := SCurRow[S]; CurCol := SCurCol[S]; TextAttr := SAttr[S]; ConRows := SConRows[S];
  ConRowsOwner := SConOwn[S]; KbdMode := SKbdMode[S]; KbdHead := SKbdHead[S]; KbdTail := SKbdTail[S];
  LinePos := SLinePos[S]; LineReady := SLineReady[S]; LineBuf := SLineBuf[S];
  For I := 0 To 63 Do
  Begin
    KbdBuf[I] := SKbdBuf[S * 64 + I]; KbdXt[I] := SKbdXt[S * 64 + I]; KbdTm[I] := SKbdTm[S * 64 + I];
  End;
End;

{ la tache qui reprend appartient a la session NS (interruptions masquees) }
Procedure SessSwap(NS : LongInt);
Begin
  If (NS = CurSess) Or (NS < 0) Or Not SUsed[NS] Then Exit;
  SaveSess(CurSess);
  LoadSess(NS);
  CurSess := NS;
  If Not SessNoPde Then
  Begin
    MemL[0:PageDir] := SPT[NS] Or 7;
    FlushTlb;
  End;
  SyncFlags;
End;

{ entree 0 du repertoire de pages de la tache courante : la table de
  sa session, sauf pour les taches du noyau dans la session de la
  machine virtuelle DOS (pages d'identite) }
Function CurPde : LongInt;
Begin
  If VmOn And (VmSess = CurSess) And (TkProc[CurTask] < 0) Then CurPde := KernPT Or 7
  Else CurPde := SPT[CurSess] Or 7;
End;

Function SessProcs(S : LongInt) : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := 0 To MaxProcs - 1 Do
    If Procs[P].Used And Procs[P].Running And (Procs[P].Sess = S) Then Inc(N);
  SessProcs := N;
End;

{ Mettre la session T au premier plan : l'ecran de la session quittee est
  garde dans son tampon, celui de T est affiche (mode texte : crochet de
  VIOCALLS.DLL ; Presentation Manager se redessine en voyant changer le
  compteur des bascules) }
Procedure DoSwitch(T : LongInt);
Var From, H, R, C, P : LongInt;
Begin
  If (T < 0) Or (T >= MaxSess) Or Not SUsed[T] Or (T = FgSess) Then Exit;
  asm
    cli
  end;
  Switching := 1;
  From := FgSess;
  MemL[0:PageDir] := KernPT Or 7;
  FlushTlb;
  If VmOn And (From = VmSess) Then VmSwitchOut;
  { (ecran de demarrage : la session 0 ecrit deja dans son tampon) }
  If SUsed[From] And (SMode[From] = 0) And Not (SplRedir And (From = 0)) Then MoveMem($B8000, SLvb[From], 32768);
  If From = 0 Then SplRedir := False;
  If SUsed[From] Then SessMap(From, False);
  SessMap(T, True);
  FgSess := T;
  Inc(Epoch);
  TraceEv(5, 1, 'session ' + IntStr(From) + ' -> ' + IntStr(T));
  SyncFlags;
  If SMode[T] = 0 Then
  Begin
    H := SwHook;
    If H <> 0 Then
      asm
        push 0
        mov eax,H
        call eax
        add esp,4
      end;
    MoveMem(SLvb[T], $B8000, 32768);
    If T = CurSess Then
    Begin
      R := CurRow; C := CurCol;
    End
    Else
    Begin
      R := SCurRow[T]; C := SCurCol[T];
    End;
    P := R * ScrCols + C;
    Port[$3D4] := $0F; Port[$3D5] := P And $FF;
    Port[$3D4] := $0E; Port[$3D5] := (P Shr 8) And $FF;
  End;
  If VmOn And (T = VmSess) Then VmSwitchIn;
  MemL[0:PageDir] := CurPde;
  FlushTlb;
  Switching := 0;
  SyncFlags;
  asm
    sti
  end;
End;

Procedure CheckPending;
Var T : LongInt;
Begin
  If PendSwitch < 0 Then Exit;
  T := PendSwitch;
  PendSwitch := -1;
  DoSwitch(T);
End;

Procedure InitSessions;
Var I : LongInt;
Begin
  For I := 0 To MaxSess - 1 Do
  Begin
    SUsed[I] := False; SNew[I] := False;
    SHist[I] := 0; SHistCap[I] := 0; SHistHead[I] := 0; SHistCnt[I] := 0; SHistTot[I] := 0;
  End;
  KernPT := PAlloc(4096);
  For I := 0 To 1023 Do MemL[0:KernPT + I * 4] := (I Shl 12) Or 3;
  GfxScratch := PAlloc(65536);
  CurSess := 0; FgSess := 0; PmSess := -1; Epoch := 0; Switching := 0;
  PendSwitch := -1; NextSess := -1; SwHook := 0;
  PauseMsg := ' Programme termine. Appuyez sur une touche pour revenir au bureau.';
  If NewSessAt(0, 'Noyau', 0) Then
  Begin
    SessMap(0, True);
    MemL[0:PageDir] := SPT[0] Or 7;
    FlushTlb;
  End;
  SyncFlags;
End;

{ --- Taches --- }

{ Changer de pile : les registres et les drapeaux sont sauves sur la pile
  de la tache courante (ESP dans SwSave^), puis ceux de la tache dont la
  pile est SwNew sont repris ; on revient dans la tache reprise, a la
  sortie de son propre appel a CtxSwitch. }
Procedure CtxSwitch;
Begin
  { l'etat du coprocesseur (x87) est sauve aussi : chaque tache a ses
    registres flottants (FNSAVE, 108 octets sous les registres generaux) }
  asm
    pushfd
    cli
    pushad
    sub esp,108
    fnsave [esp]
    mov eax,SwSave
    mov [eax],esp
    mov eax,SwNew
    mov esp,eax
    mov eax,SwPde
    test eax,eax
    jz @nopde
    mov edx,PageDir
    mov [edx],eax
    mov eax,cr3
    mov cr3,eax
  @nopde:
    frstor [esp]
    add esp,108
    popad
    popfd
  end;
End;

Function NextTask : LongInt;
Var I, T, Skipped, Lim : LongInt;
Begin
  NextTask := CurTask;
  { MAXWAIT : une tache prete qui attend depuis MaxWaitSec secondes passe
    avant les autres, meme si elle devait laisser passer des tours
    (classe temps libre) }
  If MaxWaitSec > 0 Then
  Begin
    Lim := MaxWaitSec * 100;
    For I := 1 To MaxTasks - 1 Do
    Begin
      T := (CurTask + I) Mod MaxTasks;
      If (TkUsed[T] = 1) And (Ticks - TkLastRun[T] >= Lim) Then
      Begin
        TkSkip[T] := 0;
        Inc(MaxWaitBoosts);
        NextTask := T;
        Exit;
      End;
    End;
  End;
  Skipped := -1;
  For I := 1 To MaxTasks Do
  Begin
    T := (CurTask + I) Mod MaxTasks;
    If TkUsed[T] = 1 Then
    Begin
      { tache "temps libre" interrompue par la minuterie : elle laisse
        passer deux tours (serveur Web charge : le reste ne ralentit pas) }
      If (TkSkip[T] > 0) And (T <> CurTask) Then
      Begin
        Dec(TkSkip[T]);
        If Skipped < 0 Then Skipped := T;
        Continue;
      End;
      NextTask := T;
      Exit;
    End;
  End;
  If Skipped >= 0 Then NextTask := Skipped;
End;

{ Passer a la tache N (interruptions masquees par l'appelant) }
Procedure SwitchTo(N : LongInt);
Begin
  If (N = CurTask) Or (N < 0) Then Exit;
  TkLastErr[CurTask] := LastError;
  SessNoPde := True;
  If TkProc[N] >= 0 Then SessSwap(Procs[TkProc[N]].Sess) Else SessSwap(0);
  SessNoPde := False;
  { entree 0 du repertoire (table de la session) changee par CtxSwitch
    apres le changement de pile (la pile de la tache 0 est en memoire
    basse) ; dans la session de la machine virtuelle DOS, dont le premier
    Mo est celui de la machine, les taches du noyau gardent les pages
    d'identite }
  If VmOn And (VmSess = CurSess) And (TkProc[N] < 0) Then SwPde := KernPT Or 7
  Else SwPde := SPT[CurSess] Or 7;
  { fenetre du processus de la tache elue : reinstallee des que l'entree
    du repertoire differe (et non seulement quand le numero du processus
    change : un numero repris par un nouveau processus, ou une fenetre
    laissee par un autre chemin, ferait executer le code d'un programme
    dans l'image d'un autre) }
  SwWin := 0;
  If (TkProc[N] >= 0) And Procs[TkProc[N]].Used And (Procs[TkProc[N]].PageTable <> 0) Then
    SwWin := Procs[TkProc[N]].PageTable Or 7;
  If (TkProc[N] <> TkProc[CurTask]) Or (MemL[0:PageDir + 4] <> SwWin) Then MapWindow(TkProc[N]);
  SwSave := LongInt(@TkEsp) + CurTask * 4;
  SwNew := TkEsp[N];
  If TkEsp0[N] <> 0 Then Tss[1] := TkEsp0[N];
  { FS : TIB des programmes LX (sinon les donnees du noyau) }
  asm
    xor eax,eax
    mov ax,fs
    mov FsTmp,eax
  end;
  TkFs[CurTask] := FsTmp;
  FsTmp := TkFs[N];
  If FsTmp = 0 Then FsTmp := $10;
  asm
    mov eax,FsTmp
    mov fs,ax
  end;
  CurTask := N;
  CurProc := TkProc[N];
  LastError := TkLastErr[N];
  SliceStart := Ticks;
  TkLastRun[N] := Ticks;
  CtxSwitch;
End;

{ Rendre la memoire des taches et des processus termines }
Procedure Reap;
Var T, P, K : LongInt; Alive : Boolean;
Begin
  For T := 1 To MaxTasks - 1 Do
    If (TkUsed[T] = 2) And (T <> CurTask) Then
    Begin
      If TkStack[T] <> 0 Then PFree(TkStack[T]);
      TkStack[T] := 0;
      TkUsed[T] := 0;
    End;
  For P := 0 To MaxProcs - 1 Do
    If Procs[P].Used And Not Procs[P].Running And Procs[P].MemLive Then
    Begin
      Alive := False;
      For K := 0 To MaxTasks - 1 Do
        If (TkUsed[K] <> 0) And (TkProc[K] = P) Then Alive := True;
      If Not Alive Then
      Begin
        ArDrop(P);
        For K := 0 To MaxXBlk - 1 Do
          If (XBase[K] <> 0) And (XOwner[K] = P) Then
          Begin
            PFree(XBase[K]);
            XBase[K] := 0;
          End;
        PFree(Procs[P].PhysBase);
        PtFree(Procs[P].PtAlloc);
        Procs[P].PtAlloc := 0;
        { ligne de commande (KAlloc a la creation) : rendue au tas }
        If Procs[P].CmdBuf <> 0 Then KFree(Procs[P].CmdBuf);
        Procs[P].CmdBuf := 0;
        Procs[P].MemLive := False;
        If Not Procs[P].HandleOpen Then Procs[P].Used := False;
      End;
    End;
  { sessions sans processus : retour a la session d'origine, puis fin }
  For P := 1 To MaxSess - 1 Do
    If SUsed[P] And Not SNew[P] And (P <> CurSess) And (P <> NextSess) And (SessProcs(P) = 0) Then
    Begin
      If FgSess = P Then
      Begin
        { pause a la fin : invite sur la derniere ligne, puis une touche }
        If SPause[P] Then
        Begin
          If Not SPrompt[P] Then
          Begin
            SPrompt[P] := True;
            SKbdTail[P] := SKbdHead[P];
            MemL[0:PageDir] := KernPT Or 7;
            FlushTlb;
            For K := 0 To ScrCols - 1 Do
              If K < Length(PauseMsg) Then MemW[0:$B8000 + (24 * ScrCols + K) * 2] := $7000 Or Ord(PauseMsg[K + 1])
              Else MemW[0:$B8000 + (24 * ScrCols + K) * 2] := $7020;
            MemL[0:PageDir] := CurPde;
            FlushTlb;
          End
          Else If SKbdHead[P] <> SKbdTail[P] Then SPause[P] := False;
        End;
        If Not SPause[P] Then
        Begin
          K := 0;
          If SUsed[SRet[P]] And (SRet[P] <> P) Then K := SRet[P]
          Else If (PmSess >= 0) And (PmSess <> P) Then K := PmSess;
          PendSwitch := K;
        End;
      End
      Else FreeSess(P);
    End;
End;

{ Ceder le processeur (attente cooperative) }
Procedure Yield;
Begin
  { TIMESLICE : la tache qui cede le processeur revient a la tranche
    minimale }
  TkSlice[CurTask] := SliceMinT;
  CheckPending;
  asm
    cli
  end;
  Reap;
  SwitchTo(NextTask);
  asm
    sti
  end;
End;

{ Preemption par la minuterie (interruptions masquees) }
Procedure Preempt;
Begin
  If (CurProc >= 0) And Procs[CurProc].NoPreempt And Not TkPreOk[CurTask] Then Exit;
  If (CurProc >= 0) And (Procs[CurProc].PrioCls = 1) Then TkSkip[CurTask] := 2;
  { TIMESLICE : tache qui a garde le processeur jusqu'au bout de sa
    tranche : la suivante est plus longue, jusqu'a la tranche maximale }
  If TkSlice[CurTask] < SliceMaxT Then
  Begin
    TkSlice[CurTask] := TkSlice[CurTask] + SliceMinT;
    If TkSlice[CurTask] > SliceMaxT Then TkSlice[CurTask] := SliceMaxT;
  End;
  SwitchTo(NextTask);
End;

Procedure EndThread(Code : LongInt); Forward;

{ Premiere execution d'une tache : fil 1 d'un processus (point d'entree du
  programme) ou fil cree par KrnTaskCtl (fonction _System (argument)) }
Procedure TaskStart;
Var F, A, R : LongInt;
Begin
  asm
    sti
  end;
  F := TkFn[CurTask]; A := TkArg[CurTask];
  If TkTid[CurTask] = 1 Then
  Begin
    { programme debogue : pas a pas (TF) jusqu'a son point d'entree, ou
      DbgTrap l'arrete pour le debogueur }
    If (CurProc >= 0) And (Procs[CurProc].DbgOwner <> 0) And (Procs[CurProc].DbgEntry <> 0) Then
    Begin
      asm
        pushfd
        pop eax
        or eax,256
        push eax
        popfd
      end;
    End;
    asm
      mov eax,F
      call eax
    end;
    KillCurrentProcess(0);
  End;
  R := 0;
  asm
    mov eax,A
    push eax
    mov eax,F
    call eax
    add esp,4
    mov R,eax
  end;
  EndThread(R);
End;

{ Nouvelle tache du processus Proc ; pile dont le sommet est StackTop
  (bloc physique StackBlk a rendre a la fin, 0 pour la pile du processus) }
Function NewTask(Proc, Fn, Arg, StackTop, StackBlk, Tid : LongInt) : LongInt;
Var T, S, F, E, K : LongInt;
Begin
  NewTask := -1;
  T := -1;
  For K := MaxTasks - 1 DownTo 1 Do
    If TkUsed[K] = 0 Then T := K;
  If T < 0 Then Exit;
  { THREADS= : nombre maximal de taches du systeme }
  If NTasks >= ThreadsMax Then
  Begin
    KSerLog('THREADS=' + IntStr(ThreadsMax) + ' : nombre maximal de fils atteint.');
    Exit;
  End;
  S := StackTop And Not 15;
  MemL[0:S - 4] := LongInt(@TaskStart);
  MemL[0:S - 8] := 0;
  F := S - 8;
  E := F - 36;
  For K := 0 To 8 Do MemL[0:E + K * 4] := 0;
  MemL[0:E + 8] := F;          { EBP repris par POPAD }
  MemL[0:E + 32] := $202;      { EFLAGS : IF }
  { etat x87 initial, repris par FRSTOR dans CtxSwitch }
  E := E - 108;
  For K := 0 To 26 Do MemL[0:E + K * 4] := FpuInit[K];
  TkEsp[T] := E;
  TkProc[T] := Proc; TkStack[T] := StackBlk; TkLastErr[T] := 0; TkTid[T] := Tid;
  TkFn[T] := Fn; TkArg[T] := Arg;
  TkFs[T] := 0; TkEsp0[T] := 0; W16Tk[T] := 0;
  If (Proc >= 0) And Procs[Proc].IsLx Then TkFs[T] := Procs[Proc].LxFs;
  asm
    cli
  end;
  TkSkip[T] := 0;
  TkLastRun[T] := Ticks;
  TkSlice[T] := SliceMinT;
  TkPreOk[T] := False;
  TkUsed[T] := 1;
  Inc(NTasks);
  asm
    sti
  end;
  NewTask := T;
  If Proc >= 0 Then TraceEv(2, 1, 'fil ' + IntStr(Tid) + ' de ' + Procs[Proc].Name);
End;

{ Demarrer le fil 1 d'un processus charge }
Function StartProcess(Pid : LongInt) : Boolean;
Var Ok : Boolean;
Begin
  Procs[Pid].Running := True;
  Procs[Pid].NextTid := 2;
  { OS2-Zero Debugger : le processus lance apres KrnTaskCtl 60 est debogue
    et s'arrete a son point d'entree }
  Procs[Pid].DbgOwner := 0; Procs[Pid].DbgEntry := 0; Procs[Pid].DbgEvent := -1;
  Procs[Pid].DbgFrame := 0; Procs[Pid].DbgTask := -1; Procs[Pid].DbgStep := False;
  Procs[Pid].DbgEOff := 0; Procs[Pid].DbgHw := 0;
  If (DbgArm <> 0) And (DbgArm - 1 = CurProc) Then
  Begin
    Procs[Pid].DbgOwner := DbgArm;
    If Procs[Pid].IsLx Then Procs[Pid].DbgEntry := Procs[Pid].LxEip Else Procs[Pid].DbgEntry := ProcEntry[Pid];
  End;
  DbgArm := 0;
  Ok := NewTask(Pid, ProcEntry[Pid], 0, ProcStack[Pid], 0, 1) >= 0;
  If Not Ok Then Procs[Pid].Running := False
  Else TraceEv(1, 1, 'debut ' + Procs[Pid].Name + ' (PID ' + IntStr(Procs[Pid].Serial) + ')');
  TrapLogFlush;
  StartProcess := Ok;
End;

{ Fin de la tache courante (sans retour) }
Procedure EndThread(Code : LongInt);
Var K : LongInt; Others : Boolean;
Begin
  Others := False;
  For K := 1 To MaxTasks - 1 Do
    If (K <> CurTask) And (TkUsed[K] = 1) And (TkProc[K] = CurProc) Then Others := True;
  If (Not Others) Or (TkTid[CurTask] = 1) Then KillCurrentProcess(Code);
  TraceEv(2, 2, 'fin du fil ' + IntStr(TkTid[CurTask]) + ' code ' + IntStr(Code));
  asm
    cli
  end;
  TkUsed[CurTask] := 2;
  Dec(NTasks);
  SwitchTo(NextTask);
End;

{ Fin du processus courant : ses ressources sont rendues, ses fils
  arretes ; la tache passe la main et ne reprend jamais. }
Procedure KillOther(P, Code : LongInt); Forward;

Procedure KillCurrentProcess(Code : LongInt);
Var Pid, I : LongInt;
Begin
  Pid := CurProc;
  If Pid < 0 Then Exit;
  TraceEv(1, 2, 'fin ' + Procs[Pid].Name + ' code ' + IntStr(Code));
  { debogueur qui se termine : ses programmes debogues aussi }
  For I := 0 To MaxProcs - 1 Do
    If Procs[I].Used And Procs[I].Running And (Procs[I].DbgOwner = Pid + 1) And (I <> Pid) Then KillOther(I, 1);
  If VmOn And (Pid = VmPid) Then DosStop;
  NeKill(Pid);
  If Procs[Pid].IsLx And (Procs[Pid].LxFs <> 0) Then
  Begin
    SelFree(Procs[Pid].LxFs, 1);
    Procs[Pid].LxFs := 0;
    asm
      mov ax,10h
      mov fs,ax
    end;
  End;
  Procs[Pid].ExitCode := Code;
  KbdMode := 0;
  MonProcessExit(Procs[Pid].Serial);
  IfsProcessExit(Pid);
  For I := 0 To MaxFiles - 1 Do
    If Files[I].Used And (Files[I].Owner = Pid) Then Files[I].Used := False;
  For I := 0 To MaxFinds - 1 Do
    If Finds[I].Used And (Finds[I].Owner = Pid) Then Finds[I].Used := False;
  KFreeOwner(Pid);
  { console reduite par ce processus : rendre toutes les lignes }
  If (ConRows < ScrRows) And (ConRowsOwner = Pid) Then
  Begin
    For I := ConRows * ScrCols To ScrRows * ScrCols - 1 Do
      MemW[0:VideoBase + I * 2] := $0720;
    ConRows := ScrRows;
    ConRowsOwner := -2;
  End;
  KFree(Procs[Pid].CmdBuf);
  Procs[Pid].CmdBuf := 0;
  LineReady := False;
  asm
    cli
  end;
  Procs[Pid].Running := False;
  For I := 1 To MaxTasks - 1 Do
    If ((TkUsed[I] = 1) Or (TkUsed[I] = 3)) And (TkProc[I] = Pid) Then
    Begin
      TkUsed[I] := 2;
      Dec(NTasks);
    End;
  SwitchTo(NextTask);
  { jamais atteint }
  asm
    cli
  @h:
    hlt
    jmp @h
  end;
End;

Procedure ExitProcess(Code : LongInt);
Var Nm : String;
Begin
  { programme de la session de PM arrete sur une erreur d'execution
    Pascal (Runtime error 200 a 217, ecrite sur une sortie que personne
    ne voit) : le bureau l'affiche (KrnTaskCtl 21) }
  If (CurProc >= 0) And (Code >= 200) And (Code <= 217) And (Procs[CurProc].Sess = PmSess) And
     (TrapProc <> CurProc) Then
  Begin
    Case Code Of
      200 : Nm := 'division par zero';
      201 : Nm := 'hors limites';
      202 : Nm := 'debordement de pile';
      203 : Nm := 'memoire insuffisante (tas)';
      204 : Nm := 'pointeur non valable';
      205 : Nm := 'debordement flottant';
      207 : Nm := 'operation flottante non valable';
      215 : Nm := 'debordement entier';
      216 : Nm := 'acces memoire non valable';
    Else
      Nm := 'erreur d''execution';
    End;
    Inc(TrapSeq);
    TrapMsg := 'SYS3175 : ' + Procs[CurProc].Name + ' s''est arrete : Runtime error ' + IntStr(Code) + ' (' + Nm + ').';
  End;
  If (CurProc >= 0) And (TrapProc = CurProc) Then TrapProc := -1;
  If CurProc >= 0 Then KillCurrentProcess(Code);
  ConPutLn('OS2KRNL: fin du noyau.');
  asm
    cli
  @h:
    hlt
    jmp @h
  end;
End;

{ ==================================================================== }
{ Parametres DOS des sessions (DOS_RMSIZE, EMS_MEMORY_LIMIT...)        }
{ ==================================================================== }
{ Comme les "Parametres DOS" d'un objet programme d'OS/2 Warp, chaque
  machine virtuelle DOS (partie 13b) recoit ses reglages sous la forme
  NOM=VALEUR :
  - dans le bloc d'environnement passe a DosExecPgm (pEnv), donc a
    CreateProcessA (lpEnvironment) : le bureau y met les parametres DOS
    de l'objet programme. CreateProcessA garde les entrees reconnues
    (VsTake, tampon VsPend) pour la machine que LoadProgram va creer, puis
    les oublie (un programme OS/2 ne les voit pas) ;
  - dans l'environnement du systeme (SET DOS_RMSIZE=256 dans CONFIG.SYS
    ou a l'invite de commandes) : valeur de toutes les sessions DOS
    lancees ensuite, sauf si l'objet en donne une autre.
  LoadDosProgram (VsLoad) part des valeurs par defaut d'OS/2 Warp,
  applique l'environnement du systeme puis les parametres de l'objet ;
  VmSetup et les services de la machine les utilisent. Valeurs : ON/OFF
  (ou 1/0), nombres (ramenes dans les bornes de Warp), choix (AUTO,
  NONE, CGA...) ; les valeurs de plusieurs lignes (DOS_VERSION) separent
  leurs lignes par des ; (ou des retours a la ligne). Les parametres que
  la machine n'applique pas encore (DOS_DEVICE, COM_*, PRINT_*...) sont
  acceptes et ignores. }

Procedure VsVersions(Txt : String); Forward;

{ valeurs par defaut de Warp 3 (DPMI : 64 Mo, comme Warp 4). DOS_VERSION :
  la liste d'origine de Warp, sans les entrees de WIN-OS/2 (EXCEL.EXE,
  WIN200.BIN) ; la meme liste est le defaut du carnet du bureau }
Const
  VsVerDef = 'DCJSS02.EXE,3,40,255;DFIA0MOD.SYS,3,40,255;DXMA0MOD.SYS,3,40,255;FD16-700.SYS,3,40,255;' +
             'LANMSGDD.SYS,3,40,255;NET3.COM,3,40,255;NETWKSTA.EXE,3,40,255;PSCPG.COM,3,40,255;SAF.EXE,3,40,255';

Procedure VsDefaults;
Begin
  VsRmKB := 640; VsFiles := 20; VsLastDrv := 26;
  VsEmsKB := 2048; VsEmsSeg := $E000;
  VsXmsKB := 2048; VsXmsH := 32; VsXmsHma := 0; VsDpmiMB := 64;
  VsIdleSec := 0; VsIdleSens := 75; VsIdleT := 0; VsKbdByp := 0; VsVidRestr := 0;
  VsHigh := False; VsUmb := False; VsBreak := False; VsNoSound := False;
  VsBgExec := True;
  VsAutoexec := ''; VsShell := ''; VsStartup := '';
  VsVersions(VsVerDef);
End;

{ nombre entre Lo et Hi (Def si le texte n'est pas un nombre) }
Function VsNum(Txt : String; Lo, Hi, Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(Trim(Txt), V, E);
  If E <> 0 Then V := Def;
  If V < Lo Then V := Lo;
  If V > Hi Then V := Hi;
  VsNum := V;
End;

Function VsBool(Txt : String; Def : Boolean) : Boolean;
Begin
  Txt := UpStr(Trim(Txt));
  If (Txt = 'ON') Or (Txt = '1') Or (Txt = 'YES') Or (Txt = 'OUI') Then VsBool := True
  Else If (Txt = 'OFF') Or (Txt = '0') Or (Txt = 'NO') Or (Txt = 'NON') Then VsBool := False
  Else VsBool := Def;
End;

{ segment hexadecimal (C000, D400h...) ; -1 s'il n'est pas valable }
Function VsHex(Txt : String) : LongInt;
Var I, V : LongInt; C : Char;
Begin
  VsHex := -1;
  Txt := UpStr(Trim(Txt));
  If (Length(Txt) > 0) And (Txt[Length(Txt)] = 'H') Then Txt := Copy(Txt, 1, Length(Txt) - 1);
  If (Length(Txt) = 0) Or (Length(Txt) > 4) Then Exit;
  V := 0;
  For I := 1 To Length(Txt) Do
  Begin
    C := Txt[I];
    If C In ['0'..'9'] Then V := V * 16 + Ord(C) - 48
    Else If C In ['A'..'F'] Then V := V * 16 + Ord(C) - 55
    Else Exit;
  End;
  VsHex := V;
End;

{ DOS_VERSION : lignes NOM.EXT,majeure,mineure,fois (fois = 255 : a
  chaque appel ; sinon le nombre d'appels de l'INT 21h 30h qui recoivent
  cette version) ; NOM * : tous les programmes (extension d'OS2-Zero) }
Procedure VsVersions(Txt : String);
Var L, F : String; P, K, N, V, E : LongInt; Fv : Array[0..3] Of LongInt;
Begin
  VsVerN := 0;
  For P := 1 To Length(Txt) Do
    If Txt[P] In [#10, #13, '|'] Then Txt[P] := ';';
  Txt := Txt + ';';
  While (Txt <> '') And (VsVerN < 32) Do
  Begin
    P := Pos(';', Txt);
    L := UpStr(Trim(Copy(Txt, 1, P - 1))) + ',';
    Delete(Txt, 1, P);
    K := Pos(',', L);
    If K < 2 Then Continue;
    F := Trim(Copy(L, 1, K - 1));
    Delete(L, 1, K);
    Fv[0] := -1; Fv[1] := 0; Fv[2] := 255;
    N := 0;
    While (L <> '') And (N < 3) Do
    Begin
      K := Pos(',', L);
      Val(Trim(Copy(L, 1, K - 1)), V, E);
      Delete(L, 1, K);
      If E = 0 Then Fv[N] := V;
      Inc(N);
    End;
    If (Fv[0] < 1) Or (Fv[0] > 99) Or (Fv[1] < 0) Or (Fv[1] > 99) Or (Length(F) > 12) Then Continue;
    If (Fv[2] < 1) Or (Fv[2] > 255) Then Fv[2] := 255;
    VsVerName[VsVerN] := F;
    VsVerVal[VsVerN] := Fv[0] + Fv[1] * 256;
    VsVerCnt[VsVerN] := Fv[2];
    Inc(VsVerN);
  End;
End;

{ un parametre DOS ; faux si le nom n'en est pas un }
Function VsIsName(N : String) : Boolean;
Begin
  N := UpStr(N);
  VsIsName := (Copy(N, 1, 4) = 'DOS_') Or (Copy(N, 1, 5) = 'DPMI_') Or (Copy(N, 1, 4) = 'EMS_') Or
              (Copy(N, 1, 4) = 'XMS_') Or (Copy(N, 1, 3) = 'HW_') Or (Copy(N, 1, 5) = 'IDLE_') Or
              (Copy(N, 1, 4) = 'KBD_') Or (Copy(N, 1, 6) = 'VIDEO_') Or (Copy(N, 1, 4) = 'MEM_') Or
              (Copy(N, 1, 4) = 'COM_') Or (Copy(N, 1, 6) = 'PRINT_') Or (Copy(N, 1, 6) = 'MOUSE_') Or
              (Copy(N, 1, 6) = 'TOUCH_') Or (N = 'INT_DURING_IO');
End;

Procedure VsSet(N, V : String);
Var K : LongInt;
Begin
  N := UpStr(Trim(N));
  If N = 'DOS_RMSIZE' Then VsRmKB := VsNum(V, 128, 640, 640)
  Else If N = 'DOS_FILES' Then VsFiles := VsNum(V, 20, 255, 20)
  Else If N = 'DOS_LASTDRIVE' Then
  Begin
    V := UpStr(Trim(V));
    If (Length(V) >= 1) And (V[1] In ['C'..'Z']) Then VsLastDrv := Ord(V[1]) - 64;
  End
  Else If N = 'DOS_BREAK' Then VsBreak := VsBool(V, False)
  Else If N = 'DOS_HIGH' Then VsHigh := VsBool(V, False)
  Else If N = 'DOS_UMB' Then VsUmb := VsBool(V, False)
  Else If N = 'DOS_VERSION' Then VsVersions(V)
  Else If N = 'DOS_AUTOEXEC' Then VsAutoexec := Trim(V)
  Else If N = 'DOS_SHELL' Then VsShell := Trim(V)
  Else If N = 'DOS_STARTUP_DRIVE' Then VsStartup := Trim(V)
  Else If N = 'DOS_BACKGROUND_EXECUTION' Then VsBgExec := VsBool(V, True)
  Else If N = 'EMS_MEMORY_LIMIT' Then VsEmsKB := VsNum(V, 0, 32768, 2048)
  Else If N = 'EMS_FRAME_LOCATION' Then
  Begin
    V := UpStr(Trim(V));
    If (V = 'AUTO') Or (V = '') Then VsEmsSeg := $E000
    Else If V = 'NONE' Then VsEmsSeg := 0
    Else
    Begin
      K := VsHex(V);
      If (K >= 0) And ((K And $3FF) = 0) And
         (((K >= $8000) And (K <= $9000)) Or ((K >= $C000) And (K <= $E000))) Then VsEmsSeg := K;
    End;
  End
  Else If N = 'XMS_MEMORY_LIMIT' Then VsXmsKB := VsNum(V, 0, 16384, 2048)
  Else If N = 'XMS_HANDLES' Then VsXmsH := VsNum(V, 0, 128, 32)
  Else If N = 'XMS_MINIMUM_HMA' Then VsXmsHma := VsNum(V, 0, 63, 0)
  Else If N = 'DPMI_MEMORY_LIMIT' Then VsDpmiMB := VsNum(V, 0, 512, 64)
  Else If N = 'HW_NOSOUND' Then VsNoSound := VsBool(V, False)
  Else If N = 'IDLE_SECONDS' Then VsIdleSec := VsNum(V, 0, 60, 0)
  Else If N = 'IDLE_SENSITIVITY' Then VsIdleSens := VsNum(V, 1, 100, 75)
  Else If N = 'KBD_CTRL_BYPASS' Then
  Begin
    V := UpStr(Trim(V));
    If V = 'ALT_ESC' Then VsKbdByp := 1
    Else If V = 'CTRL_ESC' Then VsKbdByp := 2
    Else VsKbdByp := 0;
  End
  Else If N = 'VIDEO_MODE_RESTRICTION' Then
  Begin
    V := UpStr(Trim(V));
    If Copy(V, 1, 3) = 'CGA' Then VsVidRestr := 1
    Else If Copy(V, 1, 4) = 'MONO' Then VsVidRestr := 2
    Else VsVidRestr := 0;
  End;
End;

{ entrees NOM=VALEUR d'un bloc d'environnement (A, N octets au plus ;
  N = 0 : jusqu'au double zero) ; Keep : les garder dans VsPend au lieu
  de les appliquer }
Procedure VsScan(A, N : LongInt; Keep : Boolean);
Var P, Q, L : LongInt; S : String;
Begin
  If A = 0 Then Exit;
  P := 0;
  While ((N = 0) Or (P < N)) And (Mem[0:A + P] <> 0) And (P < 32768) Do
  Begin
    L := 0;
    While Mem[0:A + P + L] <> 0 Do Inc(L);
    S := PStr(A + P);
    Q := Pos('=', S);
    If (Q > 1) And VsIsName(Trim(Copy(S, 1, Q - 1))) Then
    Begin
      If Not Keep Then VsSet(Copy(S, 1, Q - 1), Copy(S, Q + 1, 255))
      Else If VsPendN + Length(S) + 2 < SizeOf(VsPend) Then
      Begin
        PutPStr(LongInt(@VsPend) + VsPendN, S, 256);
        VsPendN := VsPendN + Length(S) + 1;
        VsPend[VsPendN] := 0;
      End;
    End;
    P := P + L + 1;
  End;
End;

{ CreateProcessA : parametres DOS du bloc d'environnement de l'appelant }
Procedure VsTake(Env : LongInt);
Begin
  VsPendN := 0;
  VsPend[0] := 0;
  VsScan(Env, 0, True);
End;

{ parametres de la machine qui va etre creee : defauts, environnement du
  systeme, puis ceux de l'objet (CreateProcessA) ; texte des valeurs qui
  different du defaut, pour le journal (COM1) }
Function VsLoad : String;
Var S : String;
Begin
  VsDefaults;
  VsScan(LongInt(@EnvBlock), EnvSize, False);
  If VsPendN > 0 Then VsScan(LongInt(@VsPend), VsPendN, False);
  VsPendN := 0;
  S := '';
  If VsRmKB <> 640 Then S := S + ' DOS_RMSIZE=' + IntStr(VsRmKB);
  If VsFiles <> 20 Then S := S + ' DOS_FILES=' + IntStr(VsFiles);
  If VsLastDrv <> 26 Then S := S + ' DOS_LASTDRIVE=' + Chr(64 + VsLastDrv);
  If VsHigh Then S := S + ' DOS_HIGH=ON';
  If VsUmb Then S := S + ' DOS_UMB=ON';
  If VsBreak Then S := S + ' DOS_BREAK=ON';
  If VsVerN > 0 Then S := S + ' DOS_VERSION=' + IntStr(VsVerN);
  If VsEmsKB <> 2048 Then S := S + ' EMS_MEMORY_LIMIT=' + IntStr(VsEmsKB);
  If VsEmsSeg <> $E000 Then S := S + ' EMS_FRAME_LOCATION=' + HexStr(VsEmsSeg, 4);
  If VsXmsKB <> 2048 Then S := S + ' XMS_MEMORY_LIMIT=' + IntStr(VsXmsKB);
  If VsXmsH <> 32 Then S := S + ' XMS_HANDLES=' + IntStr(VsXmsH);
  If VsDpmiMB <> 64 Then S := S + ' DPMI_MEMORY_LIMIT=' + IntStr(VsDpmiMB);
  If VsNoSound Then S := S + ' HW_NOSOUND=ON';
  If Not VsBgExec Then S := S + ' DOS_BACKGROUND_EXECUTION=OFF';
  If (VsIdleSens <> 75) Or (VsIdleSec <> 0) Then
    S := S + ' IDLE=' + IntStr(VsIdleSec) + '/' + IntStr(VsIdleSens);
  If VsKbdByp <> 0 Then S := S + ' KBD_CTRL_BYPASS=' + IntStr(VsKbdByp);
  If VsVidRestr <> 0 Then S := S + ' VIDEO_MODE_RESTRICTION=' + IntStr(VsVidRestr);
  If VsAutoexec <> '' Then S := S + ' DOS_AUTOEXEC';
  If VsShell <> '' Then S := S + ' DOS_SHELL';
  If VsStartup <> '' Then S := S + ' DOS_STARTUP_DRIVE=' + VsStartup;
  VsLoad := S;
End;

Function CreateProcessA(App, Cmd, PAttr, TAttr, Inherit, Flags, Env, Dir, SInfo, PInfo : LongInt) : LongInt;
Var CmdS, Prog, Path : String; P, Pid : LongInt;
Begin
  CreateProcessA := 0;
  CmdS := Trim(PStr(Cmd));
  If App <> 0 Then
    Prog := PStr(App)
  Else If (Length(CmdS) > 0) And (CmdS[1] = '"') Then
  Begin
    P := Pos('"', Copy(CmdS, 2, 255));
    If P = 0 Then P := Length(CmdS);
    Prog := Copy(CmdS, 2, P - 1);
  End
  Else
  Begin
    P := Pos(' ', CmdS);
    If P = 0 Then Prog := CmdS Else Prog := Copy(CmdS, 1, P - 1);
  End;
  Path := FindProgram(Prog);
  If Path = '' Then
  Begin
    KLog('Programme introuvable : ' + Prog);
    LastError := ErrFileNotFound;
    Exit;
  End;
  { parametres DOS du bloc d'environnement (machine virtuelle DOS) }
  VsPendN := 0;
  If Env <> 0 Then VsTake(Env);
  Pid := LoadProgram(Path, CmdS);
  VsPendN := 0;
  If Pid < 0 Then
  Begin
    KLog('Impossible de charger ' + Path + ' (erreur ' + IntStr(LastError) + ')');
    Exit;
  End;
  If Dir <> 0 Then Procs[Pid].CurDir := FullPath(PStr(Dir));
  If PInfo <> 0 Then
  Begin
    MemL[0:PInfo] := HProcBase + Pid;
    MemL[0:PInfo + 4] := HThreadBase + Pid;
    MemL[0:PInfo + 8] := Procs[Pid].Serial;
    MemL[0:PInfo + 12] := 1;
  End;
  { le processus s'execute en parallele ; WaitForSingleObject attend sa fin }
  Procs[Pid].HandleOpen := True;
  If Not StartProcess(Pid) Then
  Begin
    Procs[Pid].HandleOpen := False;
    LastError := 164;
    Exit;
  End;
  CreateProcessA := 1;
End;

{ Attendre la fin d'un processus (handle de CreateProcessA) ; Ms -1 :
  sans limite. Rend 0 (termine) ou 258 (delai ecoule). }
Function WaitForSingleObject(H, Ms : LongInt) : LongInt;
Var P, T0 : LongInt;
Begin
  WaitForSingleObject := 0;
  If (H < HProcBase) Or (H >= HProcBase + MaxProcs) Then Exit;
  P := H - HProcBase;
  T0 := Ticks;
  While Procs[P].Used And Procs[P].Running Do
  Begin
    If (Ms <> -1) And ((Ticks - T0) * 10 >= Ms) Then
    Begin
      WaitForSingleObject := 258;
      Exit;
    End;
    Idle;
  End;
End;

Function GetExitCodeProcess(H, PCode : LongInt) : LongInt;
Begin
  GetExitCodeProcess := 0;
  If (H < HProcBase) Or (H >= HProcBase + MaxProcs) Then Exit;
  If PCode <> 0 Then
  Begin
    If Procs[H - HProcBase].Running Then MemL[0:PCode] := 259     { STILL_ACTIVE }
    Else MemL[0:PCode] := Procs[H - HProcBase].ExitCode;
  End;
  GetExitCodeProcess := 1;
End;

{ KrnTaskCtl(op, p1, p2, p3) : taches et processus (DOSCALLS.DLL)
    0 ceder le processeur
    1 creer un fil : p1 fonction _System (argument), p2 argument, p3
      taille de la pile ; rend l'identificateur du fil (0 : erreur)
    2 attendre la fin du processus de PID p1 (p2 delai en ms, -1 sans
      limite) : 0 termine, 258 delai ecoule, -1 inconnu
    3 etat du processus de PID p1 : 1 en cours, 0 termine (p2^ : code de
      sortie), -1 inconnu
    4 preemption du processus courant permise (p1 = 0) ou non (p1 = 1)
    5 arreter le processus de PID p1 (code p2)
    6 identificateur du fil courant
    7 attendre la fin du fil p1 du processus (p2 delai) : 0 ou 258
    8 terminer le fil courant (code p1)
    9 etat du fil p1 du processus : 1 actif, 0 termine
   10 nombre de taches actives
   11 PID du parent du processus de PID p1
   12 nombre de taches qui peuvent encore agir pour l'appelant (autres
      fils du processus, autres processus qui ne sont pas ses ancetres)
   13 arreter le fil p1 du processus (pas le fil courant)
   14 identificateur du prochain fil cree (p1)
   36 classe de priorite du processus courant (p1 : 1 temps libre, 2
      normale, 3 critique, 4 serveur ; 0 : inchangee) ; rend la classe }
Function ProcBySerial(S : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To MaxProcs - 1 Do
    If Procs[I].Used And (Procs[I].Serial = S) Then R := I;
  ProcBySerial := R;
End;

Function TaskOfTid(Tid : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 1 To MaxTasks - 1 Do
    If (TkUsed[K] = 1) And (TkProc[K] = CurProc) And (TkTid[K] = Tid) Then R := K;
  TaskOfTid := R;
End;

Procedure KillOther(P, Code : LongInt);
Var K : LongInt;
Begin
  If VmOn And (P = VmPid) Then DosStop;
  NeKill(P);
  If Procs[P].IsLx And (Procs[P].LxFs <> 0) Then
  Begin
    SelFree(Procs[P].LxFs, 1);
    Procs[P].LxFs := 0;
  End;
  For K := 0 To MaxFiles - 1 Do
    If Files[K].Used And (Files[K].Owner = P) Then Files[K].Used := False;
  For K := 0 To MaxFinds - 1 Do
    If Finds[K].Used And (Finds[K].Owner = P) Then Finds[K].Used := False;
  MonProcessExit(Procs[P].Serial);
  KFreeOwner(P);
  asm
    cli
  end;
  Procs[P].ExitCode := Code;
  Procs[P].Running := False;
  For K := 1 To MaxTasks - 1 Do
    If ((TkUsed[K] = 1) Or (TkUsed[K] = 3)) And (TkProc[K] = P) Then
    Begin
      TkUsed[K] := 2;
      Dec(NTasks);
    End;
  asm
    sti
  end;
End;

{ ==================================================================== }
{ Debogage (OS2-Zero Debugger)                                          }
{ ==================================================================== }
{ Le programme debogue s'execute en anneau 0 sur sa propre pile : une
  interruption (INT 1 pas a pas, INT 3 point d'arret, exception) laisse
  ses registres dans le cadre F de la procedure Interrupt (F+0 DS, F+4
  EDI, F+8 ESI, F+12 EBP, F+20 EBX, F+24 EDX, F+28 ECX, F+32 EAX, F+36
  EIP, F+40 CS, F+44 EFLAGS ; ESP = F+48). Son fil est alors arrete (etat
  3 : l'ordonnanceur ne le reprend pas) jusqu'a ce que le debogueur le
  relance (KrnTaskCtl 66), en pas a pas (TF) ou non. La memoire du
  programme est lue et ecrite par le noyau avec la fenetre de ce
  processus (00400000h), le reste de la memoire etant commun. }

{ arreter le fil courant (programme debogue) jusqu'a sa reprise }
Procedure DbgHold(F, Vec : LongInt);
Var P, A : LongInt;
Begin
  P := CurProc;
  asm
    mov eax,cr2
    mov A,eax
  end;
  Procs[P].DbgFrame := F; Procs[P].DbgEvent := Vec; Procs[P].DbgTask := CurTask;
  Procs[P].DbgCr2 := A;
  asm
    cli
  end;
  TkUsed[CurTask] := 3;
  asm
    sti
  end;
  While (TkUsed[CurTask] = 3) And Procs[P].Running Do Yield;
  Procs[P].DbgEvent := -1;
  Procs[P].DbgFrame := 0;
End;

Function DbgTrap(Vec : LongInt) : Boolean;
Var F, P, Eip, D6 : LongInt;
Begin
  DbgTrap := False;
  P := CurProc;
  If (P < 0) Or (Procs[P].DbgOwner = 0) Then Exit;
  asm
    mov eax,[ebp]
    mov F,eax
  end;
  F := F + 8;
  DbgTrap := True;
  Eip := MemL[0:F + 36];
  If Vec = 1 Then
  Begin
    { DR6 : point d'arret materiel (B0) atteint ? }
    asm
      db 0Fh,21h,0F0h
      mov D6,eax
      xor eax,eax
      db 0Fh,23h,0F0h
    end;
    If ((D6 And 1) <> 0) And (Procs[P].DbgHw <> 0) Then
    Begin
      Procs[P].DbgHw := 0;
      asm
        xor eax,eax
        db 0Fh,23h,0F8h
      end;
      DrOn := False;
      Vec := 3;
    End
    { depart : pas a pas jusqu'au point d'entree du programme }
    Else If Procs[P].DbgEntry <> 0 Then
    Begin
      If Eip <> Procs[P].DbgEntry Then Exit;
      Procs[P].DbgEntry := 0;
      Vec := 256;         { evenement 256 : point d'entree atteint }
    End;
    MemL[0:F + 44] := MemL[0:F + 44] And Not $100;
  End
  Else MemL[0:F + 36] := Eip - 1;
  Procs[P].DbgEOff := 0;      { INT 3 : EIP sur l'instruction CCh }
  DbgHold(F, Vec);
  If Procs[P].DbgStep Then MemL[0:F + 44] := MemL[0:F + 44] Or $100
  Else MemL[0:F + 44] := MemL[0:F + 44] And Not $100;
End;

{ adresse A lisible ou modifiable dans le processus P (N octets) }
Function DbgAddrOk(P, A, N : LongInt) : Boolean;
Begin
  DbgAddrOk := False;
  If (N <= 0) Or (A < $1000) Then Exit;
  { fenetre du processus : l'image seulement (la pile est hors fenetre) }
  If (A >= $00400000) And (A < $00800000) Then
    DbgAddrOk := A + N <= $00400000 + Procs[P].ImageSize
  Else
    DbgAddrOk := (A + N <= MemUseKb * 1024) And Not ((A < $00800000) And (A + N > $00400000));
End;

{ copie entre la memoire du processus P (adresse A) et DbgBuf }
Procedure DbgCopy(P, A, N : LongInt; ToBuf : Boolean);
Begin
  asm
    cli
  end;
  MapWindow(P);
  If ToBuf Then MoveMem(A, LongInt(@DbgBuf), N) Else MoveMem(LongInt(@DbgBuf), A, N);
  MapWindow(CurProc);
  asm
    sti
  end;
End;

{ processus debogue par l'appelant (numero de processus S) ; -1 sinon }
Function DbgProc(S : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := ProcBySerial(S);
  If (P >= 0) And (Procs[P].DbgOwner <> CurProc + 1) Then P := -1;
  DbgProc := P;
End;

{ KrnTaskCtl 60 a 69 : 60 armer (le prochain processus lance par l'appelant
  est debogue) ; 61 etat (0 s'execute, 1 arrete : evenement en P2 (256 point
  d'entree, 1 pas, 3 point d'arret, sinon exception), 2
  termine : code de sortie en P2) ; 62 registres (16 x 4 octets en P2 :
  EAX EBX ECX EDX ESI EDI EBP ESP EIP EFLAGS CS DS ES FS evenement CR2) ;
  63 changer les registres (memes 10 premiers) ; 64 lire, 65 ecrire la
  memoire (P2 : adresse, longueur, tampon) ; 66 reprendre (P2 : 1 pas a pas) ;
  67 arreter ; 68 terminer ; 69 informations (entree, base, taille, LX) ;
  70 point d'arret materiel temporaire en P2 (0 : aucun ; une DLL partagee) }
Function KrnDebug(Op, P1, P2 : LongInt) : LongInt;
Var P, F, A, N, B, K, T, E : LongInt;
Begin
  KrnDebug := -1;
  If Op = 60 Then
  Begin
    If CurProc >= 0 Then DbgArm := CurProc + 1;
    KrnDebug := 0;
    Exit;
  End;
  P := DbgProc(P1);
  If P < 0 Then Exit;
  KrnDebug := 0;
  Case Op Of
    61 :
      If Not Procs[P].Running Then
      Begin
        KrnDebug := 2;
        If P2 <> 0 Then MemL[0:P2] := Procs[P].ExitCode;
      End
      Else If (Procs[P].DbgTask >= 0) And (TkUsed[Procs[P].DbgTask] = 3) Then
      Begin
        KrnDebug := 1;
        If P2 <> 0 Then MemL[0:P2] := Procs[P].DbgEvent;
      End;
    62, 63 :
      Begin
        F := Procs[P].DbgFrame;
        If (F = 0) Or (P2 = 0) Or (Procs[P].DbgTask < 0) Or (TkUsed[Procs[P].DbgTask] <> 3) Then
        Begin
          KrnDebug := -1;
          Exit;
        End;
        If Op = 62 Then
        Begin
          DbgCopy(P, F - 4, 56, True);
          B := LongInt(@DbgBuf) + 4;                { B = F }
          E := Procs[P].DbgEOff;
          MemL[0:P2] := MemL[0:B + 32];             { EAX }
          MemL[0:P2 + 4] := MemL[0:B + 20];         { EBX }
          MemL[0:P2 + 8] := MemL[0:B + 28];         { ECX }
          MemL[0:P2 + 12] := MemL[0:B + 24];        { EDX }
          MemL[0:P2 + 16] := MemL[0:B + 8];         { ESI }
          MemL[0:P2 + 20] := MemL[0:B + 4];         { EDI }
          MemL[0:P2 + 24] := MemL[0:B + 12];        { EBP }
          MemL[0:P2 + 28] := F + 48 + E;                { ESP }
          MemL[0:P2 + 32] := MemL[0:B + 36 + E];        { EIP }
          MemL[0:P2 + 36] := MemL[0:B + 44 + E];        { EFLAGS }
          MemL[0:P2 + 40] := MemL[0:B + 40 + E] And $FFFF;   { CS }
          MemL[0:P2 + 44] := MemL[0:B] And $FFFF;   { DS }
          MemL[0:P2 + 48] := MemL[0:B - 4] And $FFFF;    { ES }
          MemL[0:P2 + 52] := TkFs[Procs[P].DbgTask] And $FFFF;
          MemL[0:P2 + 56] := Procs[P].DbgEvent;
          MemL[0:P2 + 60] := Procs[P].DbgCr2;
        End
        Else
        Begin
          DbgCopy(P, F - 4, 56, True);
          B := LongInt(@DbgBuf) + 4;
          E := Procs[P].DbgEOff;
          MemL[0:B + 32] := MemL[0:P2];
          MemL[0:B + 20] := MemL[0:P2 + 4];
          MemL[0:B + 28] := MemL[0:P2 + 8];
          MemL[0:B + 24] := MemL[0:P2 + 12];
          MemL[0:B + 8] := MemL[0:P2 + 16];
          MemL[0:B + 4] := MemL[0:P2 + 20];
          MemL[0:B + 12] := MemL[0:P2 + 24];
          MemL[0:B + 36 + E] := MemL[0:P2 + 32];
          MemL[0:B + 44 + E] := (MemL[0:P2 + 36] And $00000CD5) Or (MemL[0:B + 44 + E] And Not $00000CD5);
          DbgCopy(P, F - 4, 56, False);
        End;
      End;
    64, 65 :
      Begin
        If P2 = 0 Then Begin KrnDebug := -1; Exit; End;
        A := MemL[0:P2]; N := MemL[0:P2 + 4]; B := MemL[0:P2 + 8];
        If (N < 0) Or (N > 4096) Or (B = 0) Or Not DbgAddrOk(P, A, N) Then
        Begin
          KrnDebug := -1;
          Exit;
        End;
        If Op = 64 Then
        Begin
          DbgCopy(P, A, N, True);
          MoveMem(LongInt(@DbgBuf), B, N);
        End
        Else
        Begin
          MoveMem(B, LongInt(@DbgBuf), N);
          DbgCopy(P, A, N, False);
        End;
        KrnDebug := N;
      End;
    66 :
      If (Procs[P].DbgTask >= 0) And (TkUsed[Procs[P].DbgTask] = 3) Then
      Begin
        Procs[P].DbgStep := P2 <> 0;
        asm
          cli
        end;
        TkUsed[Procs[P].DbgTask] := 1;
        asm
          sti
        end;
      End
      Else KrnDebug := -1;
    67 :
      Begin
        { les fils qui s'executent : TF dans les drapeaux sauves par
          CtxSwitch (FNSAVE 108 octets, PUSHAD 32, puis EFLAGS) }
        asm
          cli
        end;
        For T := 1 To MaxTasks - 1 Do
          If (TkUsed[T] = 1) And (TkProc[T] = P) And (T <> CurTask) Then
          Begin
            MapWindow(P);
            K := TkEsp[T] + 140;
            MemL[0:K] := MemL[0:K] Or $100;
            MapWindow(CurProc);
          End;
        asm
          sti
        end;
      End;
    68 : If Procs[P].Running Then KillOther(P, 1);
    70 : Procs[P].DbgHw := P2;
    69 :
      If P2 <> 0 Then
      Begin
        If Procs[P].IsLx Then MemL[0:P2] := Procs[P].LxEip Else MemL[0:P2] := ProcEntry[P];
        MemL[0:P2 + 4] := $00400000;
        MemL[0:P2 + 8] := Procs[P].ImageSize;
        MemL[0:P2 + 12] := Procs[P].PhysSize;
        MemL[0:P2 + 16] := Ord(Procs[P].IsLx);
        MemL[0:P2 + 20] := Procs[P].Serial;
      End;
  End;
End;

{ FSACCESS : la lettre DOS D (0 = A:) vers T ('' meme unite, '!' cachee,
  X, X: ou X:\REP) ; rend 0, 15 (unite non valide) ou 3 (repertoire
  introuvable) }
Function FsaSet(D : LongInt; T : String) : LongInt;
Begin
  FsaSet := 15;
  If (D < 0) Or (D > 25) Then Exit;
  T := UpStr(Trim(T));
  If (T = '') Or (T = '!') Then
  Begin
    FsaTgt[D] := T;
    FsaSet := 0;
    Exit;
  End;
  If Length(T) = 1 Then T := T + ':';
  If (Length(T) < 2) Or (T[2] <> ':') Or Not (T[1] In ['A'..'Z']) Then Exit;
  If Length(T) = 2 Then T := T + '\';
  T := FullPathR(T, True);
  If (Length(T) > 80) Or ((GetLogicalDrives And (1 Shl (Ord(T[1]) - 65))) = 0) Then Exit;
  If (Length(T) > 3) And Not IsDir(AliasPath(T)) Then
  Begin
    FsaSet := 3;
    Exit;
  End;
  { la meme unite sans repertoire : pas d'association }
  If T = Chr(65 + D) + ':\' Then T := '';
  FsaTgt[D] := T;
  FsaSet := 0;
End;

{ MODE CODEPAGE : page preparee numero I (0 ou 1) ; sans MODE CODEPAGE
  PREPARE, la liste CODEPAGE= de CONFIG.SYS (850,437 sans elle) ; 0 : aucune }
Function ModeCpPrep(I : LongInt) : LongInt;
Var S : String; K, N, V : LongInt;
Begin
  ModeCpPrep := 0;
  If ModePrepCnt > 0 Then
  Begin
    If (I >= 0) And (I < ModePrepCnt) Then ModeCpPrep := ModePrep[I];
    Exit;
  End;
  If EnvFind('CODEPAGE') = 0 Then
  Begin
    If I = 0 Then ModeCpPrep := 850
    Else If I = 1 Then ModeCpPrep := 437;
    Exit;
  End;
  S := PStr(EnvFind('CODEPAGE')) + ',';
  N := 0; V := 0;
  For K := 1 To Length(S) Do
    If S[K] In ['0'..'9'] Then V := V * 10 + Ord(S[K]) - 48
    Else If S[K] = ',' Then
    Begin
      If N = I Then
      Begin
        ModeCpPrep := V;
        Exit;
      End;
      Inc(N); V := 0;
    End;
End;

{ page de codes active des peripheriques (MODE CODEPAGE SELECT) }
Function ModeCpCur : LongInt;
Begin
  If ModeCp <> 0 Then ModeCpCur := ModeCp Else ModeCpCur := ModeCpPrep(0);
End;

Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt;
Var P, S, Sz, T0, K, J, M : LongInt; T : String;
Begin
  If (Op >= 60) And (Op <= 70) Then
  Begin
    KrnTaskCtl := KrnDebug(Op, P1, P2);
    Exit;
  End;
  { WIN-OS/2 : hotes 16 bits (partie 13g) }
  If (Op >= 220) And (Op <= 229) Then
  Begin
    KrnTaskCtl := W16Ctl(Op, P1, P2, P3);
    Exit;
  End;
  KrnTaskCtl := 0;
  Case Op Of
    0 : Yield;
    1 : If CurProc >= 0 Then
        Begin
          Sz := P3;
          If Sz < ThreadStackMin Then Sz := ThreadStackMin;
          Sz := (Sz + 4095) And Not 4095;
          S := PAlloc(Sz);
          If S <> 0 Then
          Begin
            K := NewTask(CurProc, P1, P2, S + Sz - 16, S, Procs[CurProc].NextTid);
            If K < 0 Then PFree(S)
            Else
            Begin
              KrnTaskCtl := Procs[CurProc].NextTid;
              Inc(Procs[CurProc].NextTid);
            End;
          End;
        End;
    2 : Begin
          P := ProcBySerial(P1);
          If P < 0 Then
          Begin
            KrnTaskCtl := -1;
            Exit;
          End;
          T0 := Ticks;
          While Procs[P].Used And Procs[P].Running And (Procs[P].Serial = P1) Do
          Begin
            If (P2 <> -1) And ((Ticks - T0) * 10 >= P2) Then
            Begin
              KrnTaskCtl := 258;
              Exit;
            End;
            Idle;
          End;
        End;
    3 : Begin
          P := ProcBySerial(P1);
          If P < 0 Then KrnTaskCtl := -1
          Else If Procs[P].Running Then KrnTaskCtl := 1
          Else If P2 <> 0 Then MemL[0:P2] := Procs[P].ExitCode;
        End;
    4 : If CurProc >= 0 Then Procs[CurProc].NoPreempt := P1 <> 0;
    { fil de calcul d'un programme de PM (ANYMP4 : conversions) : ce fil
      seul est preempte par la minuterie (son code ne touche pas aux
      fenetres ; le code des DLL ne l'est jamais), le bureau reste vivant
      pendant un long calcul. P1 = 0 : comme les autres fils du processus }
   37 : If CurProc >= 0 Then TkPreOk[CurTask] := P1 <> 0;
   36 : If CurProc >= 0 Then
        Begin
          { classe de priorite du processus (DosSetPriority) }
          If (P1 >= 1) And (P1 <= 4) Then Procs[CurProc].PrioCls := P1;
          KrnTaskCtl := Procs[CurProc].PrioCls;
        End;
    5 : Begin
          P := ProcBySerial(P1);
          If (P < 0) Or Not Procs[P].Running Then KrnTaskCtl := -1
          Else If P = CurProc Then KillCurrentProcess(P2)
          Else KillOther(P, P2);
        End;
    6 : If CurTask > 0 Then KrnTaskCtl := TkTid[CurTask] Else KrnTaskCtl := 1;
    7 : Begin
          T0 := Ticks;
          While TaskOfTid(P1) >= 0 Do
          Begin
            If (P2 <> -1) And ((Ticks - T0) * 10 >= P2) Then
            Begin
              KrnTaskCtl := 258;
              Exit;
            End;
            Idle;
          End;
        End;
    8 : EndThread(P1);
    9 : If TaskOfTid(P1) >= 0 Then KrnTaskCtl := 1;
   10 : KrnTaskCtl := NTasks;
   11 : Begin
          P := ProcBySerial(P1);
          If (P >= 0) And (Procs[P].Parent >= 0) Then KrnTaskCtl := Procs[Procs[P].Parent].Serial
          Else If P >= 0 Then KrnTaskCtl := 1;
        End;
   12 : Begin
          S := 0;
          For K := 1 To MaxTasks - 1 Do
            If (TkUsed[K] = 1) And (K <> CurTask) Then
            Begin
              { les ancetres de l'appelant attendent sa fin }
              P := CurProc; Sz := 0;
              If TkProc[K] <> CurProc Then
              Begin
                While (P >= 0) And (Sz = 0) Do
                Begin
                  P := Procs[P].Parent;
                  If P = TkProc[K] Then Sz := 1;
                End;
              End;
              If Sz = 0 Then Inc(S);
            End;
          KrnTaskCtl := S;
        End;
   13 : Begin
          K := TaskOfTid(P1);
          If (K > 0) And (K <> CurTask) Then
          Begin
            asm
              cli
            end;
            TkUsed[K] := 2;
            Dec(NTasks);
            asm
              sti
            end;
          End
          Else KrnTaskCtl := -1;
        End;
   14 : If (CurProc >= 0) And (P1 > 1) Then Procs[CurProc].NextTid := P1;
   18 : If (CurProc >= 0) And Procs[CurProc].IsLx Then KrnTaskCtl := Procs[CurProc].LxTib;
   { grands blocs de memoire du processus : 15 allouer (P1 octets),
     16 liberer (P1 adresse), 17 le bloc P1 existe-t-il ? }
   15 : If (CurProc >= 0) And (P1 > 0) Then KrnTaskCtl := XBlkAlloc(P1);
   { 21 : derniere exception d'un processus : rend son numero (0 : aucune) ;
     P1 : texte ASCIIZ (P2 octets au plus) }
   21 : Begin
          KrnTaskCtl := TrapSeq;
          If (P1 <> 0) And (P2 > 0) Then PutPStr(P1, TrapMsg, P2);
        End;
   { 19 : bloc permanent de P1 octets (sans proprietaire : jamais libere ;
     ecran fantome du VGA de PMWIN, vu par tous les processus) }
   19 : If P1 > 0 Then
        Begin
          Sz := (P1 + 4095) And Not 4095;
          S := PAlloc(Sz);
          If S <> 0 Then
          Begin
            FillMem(S, Sz, 0);
            KrnTaskCtl := S;
          End;
        End;
   16 : For K := 0 To MaxXBlk - 1 Do
          If (P1 <> 0) And (XBase[K] = P1) Then
          Begin
            PFree(P1);
            XBase[K] := 0;
            KrnTaskCtl := 1;
          End;
   17 : For K := 0 To MaxXBlk - 1 Do
          If (P1 <> 0) And (XBase[K] = P1) Then KrnTaskCtl := 1;
   { programmes 16 bits (API16.DLL) : adresse lineaire d'un pointeur
     16:16 (p1 selecteur, p2 deplacement) }
   30 : KrnTaskCtl := NeFlat(P1, P2);
   { unites presentes (bit 0 : A:, sans lire la disquette) }
   32 : KrnTaskCtl := GetLogicalDrives;
   { Gestionnaire des taches : 34 etat du systeme (P1 : 16 LongInt),
     35 processus de l'entree P1 (P2 : 256 octets) ; 1 si l'entree est
     un processus en cours }
   34 : If P1 <> 0 Then
        Begin
          For K := 0 To 15 Do MemL[0:P1 + K * 4] := 0;
          MemL[0:P1] := Ticks;
          MemL[0:P1 + 4] := IdleTicks;
          MemL[0:P1 + 8] := KrnTicks;
          MemL[0:P1 + 12] := MemTotalKb;
          MemL[0:P1 + 16] := PhysFree Div 1024;
          MemL[0:P1 + 20] := (PhysTop - PhysProcBase) Div 1024;
          MemL[0:P1 + 24] := HeapEnd - HeapStart;
          { tas du noyau : octets utilises, dont ceux des processus }
          P := HeapStart; S := 0; Sz := 0;
          While P < HeapEnd Do
          Begin
            K := MemL[0:P + 4];
            If K <= 0 Then Break;
            If MemL[0:P] = HeapMagicUsed Then
            Begin
              S := S + K;
              If MemL[0:P + 8] >= 0 Then Sz := Sz + K;
            End;
            P := P + K;
          End;
          MemL[0:P1 + 28] := S;
          MemL[0:P1 + 32] := Sz;
          MemL[0:P1 + 36] := NTasks;
          S := 0;
          For K := 0 To MaxProcs - 1 Do
            If Procs[K].Used And Procs[K].Running Then Inc(S);
          MemL[0:P1 + 40] := S;
          { handles : fichiers ouverts, recherches, processus, fils }
          S := S + NTasks;
          For K := 0 To MaxFiles - 1 Do
            If Files[K].Used Then Inc(S);
          For K := 0 To MaxFinds - 1 Do
            If Finds[K].Used Then Inc(S);
          MemL[0:P1 + 44] := S;
          S := 0;
          For K := 0 To MaxRamFiles - 1 Do
            If RamFiles[K].Used Then S := S + RamFiles[K].Size;
          MemL[0:P1 + 48] := S;
          MemL[0:P1 + 52] := PCount;
          MemL[0:P1 + 56] := SysTicks;
          KrnTaskCtl := 1;
        End;
   35 : If (P1 >= 0) And (P1 < MaxProcs) And (P2 <> 0) Then
          If Procs[P1].Used And Procs[P1].Running Then
          Begin
            For K := 0 To 63 Do MemL[0:P2 + K * 4] := 0;
            MemL[0:P2] := Procs[P1].Serial;
            If (Procs[P1].Parent >= 0) And (Procs[P1].Parent < MaxProcs) Then
              MemL[0:P2 + 4] := Procs[Procs[P1].Parent].Serial;
            S := 0;
            For K := 1 To MaxTasks - 1 Do
              If (TkUsed[K] = 1) And (TkProc[K] = P1) Then Inc(S);
            MemL[0:P2 + 8] := S;
            If PrCpuSer[P1] = Procs[P1].Serial Then MemL[0:P2 + 12] := PrCpu[P1];
            { memoire : fenetre du processus, blocs du tas, grands blocs }
            Sz := 0;
            If Procs[P1].MemLive Then Sz := Procs[P1].PhysSize;
            P := HeapStart;
            While P < HeapEnd Do
            Begin
              K := MemL[0:P + 4];
              If K <= 0 Then Break;
              If (MemL[0:P] = HeapMagicUsed) And (MemL[0:P + 8] = P1) Then Sz := Sz + K;
              P := P + K;
            End;
            For K := 0 To MaxXBlk - 1 Do
              If (XBase[K] <> 0) And (XOwner[K] = P1) Then
              Begin
                For S := 0 To PCount - 1 Do
                  If PBase[S] = XBase[K] Then Sz := Sz + PSize[S];
              End;
            MemL[0:P2 + 16] := Sz;
            MemL[0:P2 + 20] := Procs[P1].Sess;
            S := 0;
            If Procs[P1].IsLx Then S := S Or 1;
            If Procs[P1].NoPreempt Then S := S Or 2;
            If VmOn And (P1 = VmPid) Then S := S Or 4;
            If P1 = CurProc Then S := S Or 8;
            MemL[0:P2 + 24] := S;
            MemL[0:P2 + 28] := Procs[P1].ImageSize;
            PutPStr(P2 + 32, Procs[P1].Name, 63);
            PutPStr(P2 + 96, Procs[P1].Path, 127);
            KrnTaskCtl := 1;
          End;
   { 100 : MAXWAIT= : rend les secondes ; P2 <> 0 : MemL[P2] = nombre de
           taches relancees (passees devant les autres) depuis le demarrage }
   100 : Begin
           If P2 <> 0 Then MemL[0:P2] := MaxWaitBoosts;
           KrnTaskCtl := MaxWaitSec;
         End;
   { 101 : MEMMAN= : bit 0 SWAP, 1 MOVE, 2 COMMIT, 3 PROTECT, 8 ligne lue
           dans CONFIG.SYS }
   101 : KrnTaskCtl := MemManFlags;
   { 102 : module (DLL) numero P1 -> P2 (256 octets) : +0 base, +4 taille,
           +8 nom (64), +72 chemin (128) ; rend 1 (entree utilisee), 0
           (libre), -1 (au-dela de la table) }
   102 : If (P1 < 0) Or (P1 >= ModCap) Then KrnTaskCtl := -1
         Else If Mods^[P1].Used And (P2 <> 0) Then
         Begin
           MemL[0:P2] := Mods^[P1].Base;
           MemL[0:P2 + 4] := Mods^[P1].Size;
           PutPStr(P2 + 8, Mods^[P1].Name, 64);
           PutPStr(P2 + 72, Mods^[P1].Path, 128);
           KrnTaskCtl := 1;
         End;
   { 103 : memoire physique. P1 = -1 : resume en P2 (+0 debut de la zone
           des processus, +4 haut libre, +8 nombre de blocs, +12 Ko de
           memoire, +16 octets libres) ; P1 >= 0 : bloc P1 en P2 (+0 base,
           +4 taille, +8 sorte : 0 systeme, 1 programme, 2 DosAllocMem,
           3 pile de fil, 4 noyau, 5 machine DOS, 6 DLL ; +12 processus,
           +16 nom (48)) ; rend 1, ou -1 au-dela du dernier bloc }
   103 : If P2 = 0 Then KrnTaskCtl := -1
         Else If P1 < 0 Then
         Begin
           MemL[0:P2] := PhysProcBase;
           MemL[0:P2 + 4] := PhysTop;
           MemL[0:P2 + 8] := PCount;
           MemL[0:P2 + 12] := MemTotalKb;
           MemL[0:P2 + 16] := PhysFree;
           KrnTaskCtl := 1;
         End
         Else If P1 >= PCount Then KrnTaskCtl := -1
         Else
         Begin
           For K := 0 To 15 Do MemL[0:P2 + K * 4] := 0;
           MemL[0:P2] := PBase[P1];
           MemL[0:P2 + 4] := PSize[P1];
           MemL[0:P2 + 12] := -1;
           M := 0; T := '';
           For K := 0 To MaxProcs - 1 Do
             If (M = 0) And Procs[K].Used And Procs[K].MemLive And
                (Procs[K].PhysBase = PBase[P1]) Then
             Begin
               M := 1; J := K; T := Procs[K].Name;
             End;
           If M = 0 Then
             For K := 0 To MaxXBlk - 1 Do
               If (M = 0) And (XBase[K] = PBase[P1]) Then
               Begin
                 M := 2; J := XOwner[K];
                 If (J >= 0) And (J < MaxProcs) Then T := Procs[J].Name;
               End;
           If M = 0 Then
             For K := 1 To MaxTasks - 1 Do
               If (M = 0) And (TkUsed[K] = 1) And (TkStack[K] = PBase[P1]) Then
               Begin
                 M := 3; J := TkProc[K];
                 If (J >= 0) And (J < MaxProcs) Then T := Procs[J].Name;
               End;
           If (M = 0) And ((PBase[P1] = KernPT) Or (PBase[P1] = GfxScratch)) Then
           Begin
             M := 4; J := -1; T := 'OS2KRNL';
           End;
           If (M = 0) And (VmRamPhys <> 0) And (PBase[P1] = VmRamPhys) Then
           Begin
             M := 5; J := VmPid; T := 'DOS';
           End;
           If M = 0 Then
             For K := 0 To ModCap - 1 Do
               If (M = 0) And Mods^[K].Used And (Mods^[K].Base = PBase[P1]) Then
               Begin
                 M := 6; J := -1; T := Mods^[K].Name;
               End;
           MemL[0:P2 + 8] := M;
           If M <> 0 Then
           Begin
             If (J >= 0) And (J < MaxProcs) Then MemL[0:P2 + 12] := Procs[J].Serial;
             PutPStr(P2 + 16, T, 48);
           End;
           KrnTaskCtl := 1;
         End;
   { 104 : blocs (MCB) de la machine DOS : bloc numero P1 en P2 (+0
           segment, +4 proprietaire (PSP, 0 libre), +8 paragraphes, +12
           'M'/'Z', +16 nom (8 caracteres)) ; rend 1, ou -1 (pas de
           machine DOS, ou au-dela du dernier bloc) }
   104 : Begin
           KrnTaskCtl := -1;
           If VmOn And (VmRamPhys <> 0) And (P2 <> 0) And (P1 >= 0) Then
           Begin
             S := $0080;      { premier MCB (VmFirstMcb) }
             K := 0;
             While (S < $A000) And (Mem[0:VmRamPhys + S * 16] In [Ord('M'), Ord('Z')]) Do
             Begin
               If K = P1 Then
               Begin
                 For J := 0 To 7 Do MemL[0:P2 + J * 4] := 0;
                 MemL[0:P2] := S;
                 MemL[0:P2 + 4] := MemW[0:VmRamPhys + S * 16 + 1];
                 MemL[0:P2 + 8] := MemW[0:VmRamPhys + S * 16 + 3];
                 MemL[0:P2 + 12] := Mem[0:VmRamPhys + S * 16];
                 For J := 0 To 7 Do Mem[0:P2 + 16 + J] := Mem[0:VmRamPhys + S * 16 + 8 + J];
                 KrnTaskCtl := 1;
                 Break;
               End;
               If Mem[0:VmRamPhys + S * 16] = Ord('Z') Then Break;
               S := S + 1 + MemW[0:VmRamPhys + S * 16 + 3];
               Inc(K);
             End;
           End;
         End;
   { 105 : MODE COMn : port P1 (0 a 3) ; P2 = 0 lire, 1 ecrire ; P3 :
           +0 bauds, +4 bits de donnees, +8 arret (10, 15, 20), +12
           parite (N O E M S), +16 RETRY (B E P R N), +20 adresse du port
           (lecture) ; rend l'adresse du port (0 : absent), -1 : erreur }
   105 : If (P1 < 0) Or (P1 > 3) Or (P3 = 0) Then KrnTaskCtl := -1
         Else If P2 = 0 Then
         Begin
           MemL[0:P3] := ComBaud[P1]; MemL[0:P3 + 4] := ComData[P1];
           MemL[0:P3 + 8] := ComStop[P1];
           MemL[0:P3 + 12] := Ord(ComPar[P1]); MemL[0:P3 + 16] := Ord(ComRetry[P1]);
           MemL[0:P3 + 20] := ComBase(P1);
           KrnTaskCtl := ComBase(P1);
         End
         Else If ComBase(P1) = 0 Then KrnTaskCtl := 0
         Else If (MemL[0:P3] < 110) Or (MemL[0:P3] > 115200) Or
                 (MemL[0:P3 + 4] < 5) Or (MemL[0:P3 + 4] > 8) Or
                 Not (MemL[0:P3 + 8] In [10, 15, 20]) Or
                 Not (Chr(MemL[0:P3 + 12] And $FF) In ['N', 'O', 'E', 'M', 'S']) Or
                 Not (Chr(MemL[0:P3 + 16] And $FF) In ['B', 'E', 'P', 'R', 'N']) Then
           KrnTaskCtl := -1
         Else
         Begin
           ComBaud[P1] := MemL[0:P3]; ComData[P1] := MemL[0:P3 + 4];
           ComStop[P1] := MemL[0:P3 + 8];
           ComPar[P1] := Chr(MemL[0:P3 + 12] And $FF);
           ComRetry[P1] := Chr(MemL[0:P3 + 16] And $FF);
           ComProgram(P1);
           KrnTaskCtl := ComBase(P1);
         End;
   { 106 : MODE LPTn : imprimante P1 (0 a 2) ; P2 = 0 lire, 1 ecrire ;
           P3 : +0 colonnes (80, 132), +4 lignes par pouce (6, 8), +8
           redirection (0, ou m pour COMm), +12 RETRY, +16 adresse du port
           (lecture) ; rend l'adresse du port, -1 : erreur }
   106 : If (P1 < 0) Or (P1 > 2) Or (P3 = 0) Then KrnTaskCtl := -1
         Else If P2 = 0 Then
         Begin
           MemL[0:P3] := LptCols[P1]; MemL[0:P3 + 4] := LptLpi[P1];
           MemL[0:P3 + 8] := LptRedir[P1]; MemL[0:P3 + 12] := Ord(LptRetry[P1]);
           MemL[0:P3 + 16] := LptBase(P1);
           KrnTaskCtl := LptBase(P1);
         End
         Else If Not (MemL[0:P3] In [80, 132]) Or Not (MemL[0:P3 + 4] In [6, 8]) Or
                 (MemL[0:P3 + 8] < 0) Or (MemL[0:P3 + 8] > 4) Or
                 Not (Chr(MemL[0:P3 + 12] And $FF) In ['B', 'E', 'P', 'R', 'N']) Then
           KrnTaskCtl := -1
         Else
         Begin
           LptCols[P1] := MemL[0:P3]; LptLpi[P1] := MemL[0:P3 + 4];
           LptRedir[P1] := MemL[0:P3 + 8]; LptRetry[P1] := Chr(MemL[0:P3 + 12] And $FF);
           KrnTaskCtl := LptBase(P1);
         End;
   { 107 : MODE CODEPAGE : P1 = -1 rend la page active ; P1 > 0 la
           choisit (SELECT), si elle est preparee (sinon -1) }
   107 : If P1 < 0 Then KrnTaskCtl := ModeCpCur
         Else If (P1 > 0) And ((P1 = ModeCpPrep(0)) Or (P1 = ModeCpPrep(1))) Then
         Begin
           ModeCp := P1;
           KrnTaskCtl := P1;
         End
         Else KrnTaskCtl := -1;
   { 108 : MODE CODEPAGE PREPARE : P1 = -1 lit (P2 recoit 2 LongInt, rend
           le nombre) ; P1 = 1 ou 2 : prepare les P1 pages de P2 }
   108 : If P1 < 0 Then
         Begin
           K := 0;
           If ModeCpPrep(0) <> 0 Then Inc(K);
           If ModeCpPrep(1) <> 0 Then Inc(K);
           If P2 <> 0 Then
           Begin
             MemL[0:P2] := ModeCpPrep(0); MemL[0:P2 + 4] := ModeCpPrep(1);
           End;
           KrnTaskCtl := K;
         End
         Else If (P1 >= 1) And (P1 <= 2) And (P2 <> 0) Then
         Begin
           ModePrep[0] := MemL[0:P2]; ModePrep[1] := 0;
           If P1 = 2 Then ModePrep[1] := MemL[0:P2 + 4];
           ModePrepCnt := P1;
           If (ModeCp <> ModePrep[0]) And (ModeCp <> ModePrep[1]) Then ModeCp := 0;
           KrnTaskCtl := P1;
         End
         Else KrnTaskCtl := -1;
   { 90 : APPEND des sessions DOS : liste des repertoires (ASCIIZ) en P1
          (P2 octets) ; rend bit 0 /X:ON, bit 1 /PATH:ON, bit 2 liste non
          vide }
   90 : Begin
          If (P1 <> 0) And (P2 > 0) Then PutPStr(P1, VmAppDirs, P2);
          S := 0;
          If VmAppX Then S := S Or 1;
          If VmAppPath Then S := S Or 2;
          If VmAppDirs <> '' Then S := S Or 4;
          KrnTaskCtl := S;
        End;
   { 91 : APPEND : P1 = nouvelle liste (ASCIIZ ; 0 : inchangee ; "" :
          vider) ; P2 bit 8 : changer /X (bit 0 = ON), bit 9 : changer
          /PATH (bit 1 = ON) }
   91 : Begin
          If P1 <> 0 Then VmAppDirs := Copy(PStr(P1), 1, 250);
          If (P2 And $100) <> 0 Then VmAppX := (P2 And 1) <> 0;
          If (P2 And $200) <> 0 Then VmAppPath := (P2 And 2) <> 0;
          KrnTaskCtl := 1;
        End;
   { 98 : KEYS LIST : nombre de lignes de l'historique ; P1 >= 0 : la
          ligne P1 (0 = la plus ancienne) en P2 (P3 octets) }
   98 : Begin
          If (P1 >= 0) And (P1 < HistCount) And (P2 <> 0) And (P3 > 0) Then
            PutPStr(P2, History[P1], P3);
          KrnTaskCtl := HistCount;
        End;
   { 99 : KEYS : P1 = 0 OFF (l'historique est vide), 1 ON, autre :
          lire ; rend l'etat d'avant (1 ON) }
   99 : Begin
          KrnTaskCtl := Ord(HistOn);
          If (P1 = 0) Or (P1 = 1) Then HistOn := P1 = 1;
          If P1 = 0 Then HistCount := 0;
        End;
   { 92 : LIBPATH (repertoires des DLL) en P1 (P2 octets) ; rend sa
          longueur. 93 : nouveau LIBPATH (ASCIIZ en P1), jusqu'au
          redemarrage (LIBPATH= de CONFIG.SYS au demarrage) }
   92 : Begin
          If (P1 <> 0) And (P2 > 0) Then PutPStr(P1, LibPath, P2);
          KrnTaskCtl := Length(LibPath);
        End;
   93 : Begin
          If P1 <> 0 Then LibPath := Copy(Trim(PStr(P1)), 1, 250);
          KrnTaskCtl := 1;
        End;
   { 94 : JOIN de l'unite P1 (0 = A:) : repertoire en P2 (P3 octets) ;
          rend 1 si l'unite est virtuelle. 95 : JOIN de l'unite P1 vers
          le repertoire P2 (ASCIIZ ; 0 : retirer) ; rend 0, 15 (unite
          non valide ou deja reelle), 3 (repertoire introuvable), 85
          (unite deja associee) }
   94 : If (P1 >= 0) And (P1 <= 25) Then
        Begin
          If (P2 <> 0) And (P3 > 0) Then PutPStr(P2, JoinTgt[P1], P3);
          KrnTaskCtl := Ord(JoinTgt[P1] <> '');
        End;
   95 : Begin
          KrnTaskCtl := 15;
          If (P1 < 0) Or (P1 > 25) Then Exit;
          If P2 = 0 Then
          Begin
            If JoinTgt[P1] = '' Then Exit;
            JoinTgt[P1] := '';
            KrnTaskCtl := 0;
            Exit;
          End;
          If (RealDrives And (1 Shl P1)) <> 0 Then Exit;
          If JoinTgt[P1] <> '' Then
          Begin
            KrnTaskCtl := 85;
            Exit;
          End;
          T := FullPath(PStr(P2));
          If (Length(T) < 3) Or (T[2] <> ':') Or (Ord(T[1]) - 65 = P1) Or
             (Length(T) > 80) Or Not DriveOk(T) Then Exit;
          If (Length(T) > 3) And Not IsDir(T) Then
          Begin
            KrnTaskCtl := 3;
            Exit;
          End;
          JoinTgt[P1] := T;
          KrnTaskCtl := 0;
        End;
   { 96 : FSACCESS de la lettre DOS P1 en P2 (P3 octets : '' meme unite,
          '!' cachee, sinon X:\ ou X:\REP). 97 : changer (ASCIIZ en P2,
          meme forme ; X: seul devient X:\) ; rend 0, 15 ou 3 }
   96 : If (P1 >= 0) And (P1 <= 25) Then
        Begin
          If (P2 <> 0) And (P3 > 0) Then PutPStr(P2, FsaTgt[P1], P3);
          KrnTaskCtl := Ord(FsaTgt[P1] <> '');
        End;
   97 : If P2 <> 0 Then KrnTaskCtl := FsaSet(P1, PStr(P2)) Else KrnTaskCtl := 15;
   { 109 : commande TRACE (ASCIIZ en P1) ; rend 0 ou 87 }
   109 : If P1 <> 0 Then KrnTaskCtl := TraceCmd(PStr(P1)) Else KrnTaskCtl := 87;
   { 110 : etat du tracage en P1 (60 octets) : +0 actif, +4 PID (0 tous),
           +8 capacite, +12 evenements gardes, +16 total, +20 TRACEBUF,
           +24 masque des codes (8 x 32 bits), +56 suspendu ; rend actif }
   110 : Begin
           If P1 <> 0 Then
           Begin
             MemL[0:P1] := Ord(TrcOn); MemL[0:P1 + 4] := TrcPid;
             MemL[0:P1 + 8] := TrcCap; MemL[0:P1 + 12] := TrcCount;
             MemL[0:P1 + 16] := TrcTotal; MemL[0:P1 + 20] := TrcUnits;
             For K := 0 To 7 Do MemL[0:P1 + 24 + K * 4] := TrcMask[K];
             MemL[0:P1 + 56] := Ord(TrcSusp);
           End;
           KrnTaskCtl := Ord(TrcOn);
         End;
   { 111 : evenement P1 (0 = le plus recent) en P2 (64 octets) ; rend le
           nombre d'evenements gardes }
   111 : Begin
           If (P1 >= 0) And (P1 < TrcCount) And (P2 <> 0) And (TrcBuf <> 0) Then
           Begin
             S := TrcBuf + ((TrcHead - 1 - P1 + 2 * TrcCap) Mod TrcCap) * 64;
             For K := 0 To 15 Do MemL[0:P2 + K * 4] := MemL[0:S + K * 4];
           End;
           KrnTaskCtl := TrcCount;
         End;
   { 112 : THREADS= et TIMESLICE= en P1 (20 octets) : +0 THREADS, +4
           tranche minimale (ms), +8 maximale, +12 fils actifs, +16 limite
           du noyau ; rend THREADS }
   112 : Begin
           If P1 <> 0 Then
           Begin
             MemL[0:P1] := ThreadsMax; MemL[0:P1 + 4] := SliceMinMs;
             MemL[0:P1 + 8] := SliceMaxMs; MemL[0:P1 + 12] := NTasks;
             MemL[0:P1 + 16] := MaxTasks;
           End;
           KrnTaskCtl := ThreadsMax;
         End;
   { 113 : TRAPDUMP= en P1 (P2 octets) ; rend les drapeaux (1 ON, 2 R0/HF,
           4 EF, 8 LS) ; P3 <> 0 : nouvelle valeur (ASCIIZ), rend -1 si
           elle n'est pas valable }
   113 : Begin
           If P3 <> 0 Then
             If Not TrapDumpCfg(PStr(P3)) Then
             Begin
               KrnTaskCtl := -1;
               Exit;
             End;
           If (P1 <> 0) And (P2 > 0) Then PutPStr(P1, TrapCfg, P2);
           KrnTaskCtl := TrapDF;
         End;
   { 114 : relire C:\SETVER.DAT ; rend le nombre d'entrees }
   114 : Begin
           SvLoad;
           KrnTaskCtl := SvCount;
         End;
   { 115 : supprimer le fichier P1 (ASCIIZ) sans passer par DELDIR ;
           rend 0 ou le code d'erreur }
   115 : Begin
           DelForce := True;
           K := DeleteFileA(P1);
           DelForce := False;
           If K <> 0 Then KrnTaskCtl := 0 Else KrnTaskCtl := LastError;
         End;
   { 116 : SHARE : P1 = 1 activer (P2 = /F espace, P3 = /L verrous ; 0 :
           valeur par defaut), P1 = 0 desactiver, autre : lire ; P2 (si P1
           n'est pas 1) recoit +0 espace, +4 verrous, +8 verrous poses,
           +12 fichiers ouverts, +16 espace utilise ; rend 1 si actif }
   116 : Begin
           If P1 = 1 Then
           Begin
             If P2 > 0 Then ShareSpace := P2;
             If P3 > 0 Then ShareLocks := P3;
             If ShareLocks > 256 Then ShareLocks := 256;
             ShareOn := True;
             KLog('SHARE actif : /F:' + IntStr(ShareSpace) + ' /L:' + IntStr(ShareLocks));
           End
           Else If P1 = 0 Then ShareOn := False
           Else If P2 <> 0 Then
           Begin
             J := 0; M := 0;
             For K := 0 To MaxFiles - 1 Do
               If Files[K].Used And Not Files[K].IsCon And Not Files[K].IsNul And Not Files[K].IsPrn Then
               Begin
                 Inc(J);
                 M := M + Length(Files[K].Name) + 11;
               End;
             MemL[0:P2] := ShareSpace; MemL[0:P2 + 4] := ShareLocks;
             MemL[0:P2 + 8] := LkUsed; MemL[0:P2 + 12] := J; MemL[0:P2 + 16] := M;
           End;
           KrnTaskCtl := Ord(ShareOn);
         End;
   { 117 : verrouiller (119 : deverrouiller) la region P2, longueur P3, du
           fichier de poignee noyau P1 ; rend 0, 6, 33, 36 ou 158 }
   117 : KrnTaskCtl := LockRegion(P1, P2, P3, True);
   119 : KrnTaskCtl := LockRegion(P1, P2, P3, False);
   { 118 : P1 = -1 : nombre d'entrees de la table des fichiers ; sinon
           fichier ouvert numero P1 : nom en P2 (P3 octets), rend -1 (libre)
           ou acces (bits 0-1) + partage (bits 2-3) * 4 + PID * 256 }
   118 : If P1 = -1 Then KrnTaskCtl := MaxFiles
         Else If (P1 < 0) Or (P1 >= MaxFiles) Then KrnTaskCtl := -1
         Else If Not Files[P1].Used Or Files[P1].IsCon Or Files[P1].IsNul Or Files[P1].IsPrn Then KrnTaskCtl := -1
         Else
         Begin
           If (P2 <> 0) And (P3 > 0) Then PutPStr(P2, Files[P1].Name, P3);
           K := 0;
           If (Files[P1].Owner >= 0) And (Files[P1].Owner < MaxProcs) Then K := Procs[Files[P1].Owner].Serial;
           KrnTaskCtl := (Files[P1].ShAcc And 3) + (Files[P1].ShMode And 3) * 4 + K * 256;
         End;
   { programmes compresses (partie 13f) : 130 : lire le fichier d'origine
     (P1 = nom ASCIIZ, P2 = bloc de 3 mots : position, tampon, longueur ;
     rend les octets lus ou -1) ; 131 : decrire le fichier (P2 = 4 mots :
     compresse, taille d'origine, taille du fichier, longueur du flux ;
     rend 1 si compresse, 0 sinon, -1 si absent) ; 132 : rendre la copie
     decompressee gardee par 130 }
   130 : If (P1 <> 0) And (P2 <> 0) Then
           KrnTaskCtl := ZxExeRead(FullPathOf(P1), MemL[0:P2], MemL[0:P2 + 4], MemL[0:P2 + 8], False)
         Else KrnTaskCtl := -1;
   131 : If (P1 <> 0) And (P2 <> 0) Then
           KrnTaskCtl := ZxExeRead(FullPathOf(P1), 0, P2, 0, True)
         Else KrnTaskCtl := -1;
   132 : ZxCacheDrop;
   { presse-papiers texte du systeme (partie 6a) : 140 : remplacer (P1 =
     texte, P2 = longueur ou -1 : ASCIIZ ; rend la version) ; 141 :
     recopier (P1 = tampon ou 0, P2 = taille ; rend la longueur) ; 142 :
     version (change a chaque copie) }
   140 : KrnTaskCtl := ClipSetText(P1, P2);
   141 : KrnTaskCtl := ClipGetText(P1, P2);
   142 : KrnTaskCtl := ClipSeq;
  End;
End;

{ ==================================================================== }
{ Video : appel du BIOS en mode reel, modes VESA (VBE)                 }
{ ==================================================================== }
{ BiosCode : KERNEL/BIOSCALL.ASM assemble (nasm -f bin), recopie en
  0000:7000 ; bloc de parametres en 0000:7E00 (voir BIOSCALL.ASM) ;
  tampons du VBE : 0000:8000 (VbeInfoBlock, 512 octets) et 0000:8200
  (ModeInfoBlock, 256 octets). La memoire basse au-dessous de 80000h
  n'est plus utilisee apres le demarrage (OS2LDR). }
Const
  BiosCodeLen = 490;
  BiosCode : Array[0..BiosCodeLen - 1] Of Byte = (
    $60, $9C, $FA, $89, $25, $D8, $71, $00, $00, $0F, $01, $05, $CC, $71, $00, $00,
    $0F, $01, $0D, $D2, $71, $00, $00, $0F, $20, $C0, $A3, $DC, $71, $00, $00, $0F,
    $20, $D8, $A3, $E0, $71, $00, $00, $0F, $20, $E0, $A3, $E4, $71, $00, $00, $A0,
    $20, $7E, $00, $00, $A2, $CD, $70, $00, $00, $0F, $01, $15, $C0, $71, $00, $00,
    $EA, $47, $70, $00, $00, $18, $00, $B8, $20, $00, $8E, $D8, $8E, $C0, $8E, $E0,
    $8E, $E8, $8E, $D0, $0F, $20, $C0, $66, $25, $FE, $FF, $FF, $7F, $0F, $22, $C0,
    $EA, $65, $70, $00, $00, $31, $C0, $8E, $D8, $8E, $C0, $8E, $E0, $8E, $E8, $8E,
    $D0, $BC, $F0, $6F, $0F, $01, $1E, $C6, $71, $E4, $21, $A2, $E8, $71, $E4, $A1,
    $A2, $E9, $71, $B0, $11, $E6, $20, $E6, $A0, $B0, $08, $E6, $21, $B0, $70, $E6,
    $A1, $B0, $04, $E6, $21, $B0, $02, $E6, $A1, $B0, $01, $E6, $21, $E6, $A1, $B0,
    $FF, $E6, $21, $E6, $A1, $66, $A1, $00, $7E, $66, $8B, $1E, $04, $7E, $66, $8B,
    $0E, $08, $7E, $66, $8B, $16, $0C, $7E, $66, $8B, $36, $10, $7E, $66, $8B, $3E,
    $14, $7E, $FF, $36, $1A, $7E, $FF, $36, $18, $7E, $07, $1F, $CD, $10, $1E, $50,
    $31, $C0, $8E, $D8, $58, $66, $A3, $00, $7E, $66, $89, $1E, $04, $7E, $66, $89,
    $0E, $08, $7E, $66, $89, $16, $0C, $7E, $66, $89, $36, $10, $7E, $66, $89, $3E,
    $14, $7E, $8C, $06, $18, $7E, $8F, $06, $1A, $7E, $66, $9C, $66, $8F, $06, $1C,
    $7E, $FA, $B0, $11, $E6, $20, $E6, $A0, $B0, $20, $E6, $21, $B0, $28, $E6, $A1,
    $B0, $04, $E6, $21, $B0, $02, $E6, $A1, $B0, $01, $E6, $21, $E6, $A1, $A0, $E8,
    $71, $E6, $21, $A0, $E9, $71, $E6, $A1, $0F, $01, $16, $C0, $71, $0F, $20, $C0,
    $66, $83, $C8, $01, $0F, $22, $C0, $66, $EA, $3F, $71, $00, $00, $08, $00, $66,
    $B8, $10, $00, $8E, $D8, $8E, $C0, $8E, $E0, $8E, $E8, $8E, $D0, $A1, $E0, $71,
    $00, $00, $0F, $22, $D8, $A1, $E4, $71, $00, $00, $0F, $22, $E0, $A1, $DC, $71,
    $00, $00, $0F, $22, $C0, $EB, $00, $0F, $01, $15, $CC, $71, $00, $00, $0F, $01,
    $1D, $D2, $71, $00, $00, $EA, $7C, $71, $00, $00, $08, $00, $66, $B8, $10, $00,
    $8E, $D8, $8E, $C0, $8E, $E0, $8E, $E8, $8E, $D0, $8B, $25, $D8, $71, $00, $00,
    $9D, $61, $C3, $90, $90, $90, $90, $90, $00, $00, $00, $00, $00, $00, $00, $00,
    $FF, $FF, $00, $00, $00, $9A, $CF, $00, $FF, $FF, $00, $00, $00, $92, $CF, $00,
    $FF, $FF, $00, $00, $00, $9A, $00, $00, $FF, $FF, $00, $00, $00, $92, $00, $00,
    $27, $00, $98, $71, $00, $00, $FF, $03, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00);
  BiosAt = $7000;
  BiosParm = $7E00;
  VbeMax = 192;

Var
  BiosReady : Boolean;
  VbeScanned : Boolean;
  VbeVer, VbeMemKb, VbeCount : LongInt;
  VbeOem : String[79];
  VmNo, VmW, VmH, VmBpp, VmPitch, VmLfb, VmModel : Array[0..VbeMax - 1] Of LongInt;
  VmRPos, VmRSize, VmGPos, VmGSize, VmBPos, VmBSize : Array[0..VbeMax - 1] Of LongInt;

{ BIOSCALL.ASM reinitialise les 8259 avant et apres l'appel (le BIOS
  attend la base 08h) : une touche ou un mouvement de la souris arrive
  pendant l'appel perd son front (registre IRR remis a zero) ; le 8042
  garde l'octet et ne redemande plus d'interruption : clavier et souris
  bloques (ex. Alt+Echap vers une session DOS graphique, dont le mode est
  remis par le BIOS pendant que les touches sont relachees). Les octets
  restes dans le 8042 sont donc traites ici, interruptions masquees. }
Procedure BiosDrain8042;
Var K, St : LongInt;
Begin
  asm
    pushfd
    cli
  end;
  For K := 1 To 16 Do
  Begin
    St := Port[$64];
    If (St And 1) = 0 Then Break;
    If (St And $20) <> 0 Then MouByteIn(Port[$60])
    Else KbdScanIn(Port[$60]);
  End;
  asm
    popfd
  end;
End;

{ INT N du BIOS avec les registres du bloc 0000:7E00 }
Procedure BiosInt(N : LongInt);
Var I : LongInt;
Begin
  If Not BiosReady Then
  Begin
    For I := 0 To BiosCodeLen - 1 Do Mem[0:BiosAt + I] := BiosCode[I];
    BiosReady := True;
  End;
  Mem[0:BiosParm + $20] := N;
  asm
    mov eax,7000h
    call eax
  end;
  BiosDrain8042;
End;

Procedure BiosRegs(RAx, RBx, RCx, RDx, RSi, RDi, REs : LongInt);
Begin
  MemL[0:BiosParm] := RAx; MemL[0:BiosParm + 4] := RBx; MemL[0:BiosParm + 8] := RCx;
  MemL[0:BiosParm + 12] := RDx; MemL[0:BiosParm + 16] := RSi; MemL[0:BiosParm + 20] := RDi;
  MemW[0:BiosParm + $18] := REs; MemW[0:BiosParm + $1A] := 0;
End;

{ adresse lineaire d'un pointeur long (segment:deplacement) }
Function FarLin(P : LongInt) : LongInt;
Begin
  FarLin := ((P Shr 16) And $FFFF) * 16 + (P And $FFFF);
End;

{ Releve des modes VESA utilisables : graphiques, memoire lineaire,
  640 x 480 au moins, 8 bits (palette) ou 15/16/24/32 bits (couleurs
  directes) }
Procedure VbeScan;
Var I, N, M, A, Attr, Bpp, Model, L : LongInt; List : Array[0..255] Of LongInt; S : String;
Begin
  If VbeScanned Then Exit;
  VbeScanned := True;
  VbeVer := 0; VbeCount := 0; VbeMemKb := 0; VbeOem := '';
  For I := 0 To 511 Do Mem[0:$8000 + I] := 0;
  Mem[0:$8000] := Ord('V'); Mem[0:$8001] := Ord('B'); Mem[0:$8002] := Ord('E'); Mem[0:$8003] := Ord('2');
  BiosRegs($4F00, 0, 0, 0, 0, 0, $0800);
  BiosInt($10);
  If (MemL[0:BiosParm] And $FFFF) <> $004F Then Exit;
  If (Mem[0:$8000] <> Ord('V')) Or (Mem[0:$8001] <> Ord('E')) Or (Mem[0:$8002] <> Ord('S')) Or
     (Mem[0:$8003] <> Ord('A')) Then Exit;
  VbeVer := MemW[0:$8004];
  VbeMemKb := MemW[0:$8012] * 64;
  A := FarLin(MemL[0:$8006]);
  S := '';
  If (A > 0) And (A < $100000) Then
    While (Length(S) < 79) And (Mem[0:A + Length(S)] <> 0) Do S := S + Chr(Mem[0:A + Length(S)]);
  VbeOem := S;
  A := FarLin(MemL[0:$800E]);
  N := 0;
  If (A > 0) And (A < $100000) Then
    While (N < 256) And (MemW[0:A + N * 2] <> $FFFF) Do
    Begin
      List[N] := MemW[0:A + N * 2];
      Inc(N);
    End;
  For I := 0 To N - 1 Do
    If VbeCount < VbeMax Then
    Begin
      M := List[I];
      For L := 0 To 255 Do Mem[0:$8200 + L] := 0;
      BiosRegs($4F01, 0, M, 0, 0, 0, $0820);
      BiosInt($10);
      If (MemL[0:BiosParm] And $FFFF) = $004F Then
      Begin
        Attr := MemW[0:$8200];
        Bpp := Mem[0:$8219]; Model := Mem[0:$821B];
        If (Bpp = 16) And (Mem[0:$8221] = 5) Then Bpp := 15;
        If ((Attr And $91) = $91) And (MemL[0:$8228] <> 0) And (MemW[0:$8212] >= 640) And (MemW[0:$8214] >= 480) And
           (((Model = 4) And (Bpp = 8)) Or ((Model = 6) And ((Bpp = 15) Or (Bpp = 16) Or (Bpp = 24) Or (Bpp = 32)))) Then
        Begin
          L := VbeCount;
          VmNo[L] := M; VmW[L] := MemW[0:$8212]; VmH[L] := MemW[0:$8214]; VmBpp[L] := Bpp; VmModel[L] := Model;
          VmPitch[L] := MemW[0:$8210];
          If (VbeVer >= $0300) And (MemW[0:$8232] <> 0) Then VmPitch[L] := MemW[0:$8232];
          VmLfb[L] := MemL[0:$8228];
          VmRSize[L] := Mem[0:$821F]; VmRPos[L] := Mem[0:$8220];
          VmGSize[L] := Mem[0:$8221]; VmGPos[L] := Mem[0:$8222];
          VmBSize[L] := Mem[0:$8223]; VmBPos[L] := Mem[0:$8224];
          Inc(VbeCount);
        End;
      End;
    End;
End;

{ KrnVideo(op, p1, p2) : carte video (VIOCALLS.DLL)
    0 : version du VBE (0 : pas de VESA)    1 : nombre de modes utilisables
    2 : mode p1 -> 52 octets en p2 : numero, largeur, hauteur, bits par
        pel, octets par ligne, adresse de la memoire lineaire, modele,
        position et taille des champs rouge, vert, bleu
    3 : passer au mode VESA p1 (memoire lineaire) ; 0 si reussi
    4 : passer au mode p1 du BIOS (INT 10h, AH = 0 ; 03h : texte)
    5 : informations : version, memoire (Ko), constructeur (ASCIIZ) en p2
    6 : etat du VGA en mode texte avant l'ecran de demarrage graphique
        (5120 octets en p2 : DAC 768, registres 0-15 de l'attribut, 10h,
        11h, CRTC 14h, 09h, 0Ah, 0Bh, police 8 x 16 en 1024) ; 0 s'il n'y
        a pas eu d'ecran de demarrage }
Function KrnVideo(Op, P1, P2 : LongInt) : LongInt;
Begin
  KrnVideo := 0;
  Case Op Of
    0 : Begin
          VbeScan;
          KrnVideo := VbeVer;
        End;
    1 : Begin
          VbeScan;
          KrnVideo := VbeCount;
        End;
    2 : Begin
          VbeScan;
          If (P1 >= 0) And (P1 < VbeCount) And (P2 <> 0) Then
          Begin
            MemL[0:P2] := VmNo[P1]; MemL[0:P2 + 4] := VmW[P1]; MemL[0:P2 + 8] := VmH[P1];
            MemL[0:P2 + 12] := VmBpp[P1]; MemL[0:P2 + 16] := VmPitch[P1]; MemL[0:P2 + 20] := VmLfb[P1];
            MemL[0:P2 + 24] := VmModel[P1];
            MemL[0:P2 + 28] := VmRPos[P1]; MemL[0:P2 + 32] := VmRSize[P1];
            MemL[0:P2 + 36] := VmGPos[P1]; MemL[0:P2 + 40] := VmGSize[P1];
            MemL[0:P2 + 44] := VmBPos[P1]; MemL[0:P2 + 48] := VmBSize[P1];
            KrnVideo := 1;
          End;
        End;
    3 : Begin
          SplToText;
          VbeScan;
          BiosRegs($4F02, (P1 And $1FF) Or $4000, 0, 0, 0, 0, 0);
          BiosInt($10);
          If (MemL[0:BiosParm] And $FFFF) <> $004F Then KrnVideo := 1;
        End;
    4 : Begin
          SplToText;
          BiosRegs(P1 And $FF, 0, 0, 0, 0, 0, 0);
          BiosInt($10);
        End;
    5 : If P2 <> 0 Then
        Begin
          VbeScan;
          MemL[0:P2] := VbeVer; MemL[0:P2 + 4] := VbeMemKb;
          PutPStr(P2 + 8, VbeOem, 80);
          KrnVideo := VbeVer;
        End;
    6 : If (P2 <> 0) And (SplSnap <> 0) Then
        Begin
          { etat du VGA en mode texte releve avant l'ecran de demarrage
            (5120 octets) : la carte est alors en mode graphique }
          MoveMem(SplSnap, P2, 5120);
          KrnVideo := 1;
        End;
  End;
End;

{ KrnSesCtl(op, p1, p2) : sessions (SESMGR.DLL, PMWIN.DLL, VIOCALLS.DLL)
    0 session au premier plan     1 session de l'appelant
    2 compteur des bascules       3 mettre la session p1 au premier plan
    4 creer une session (p1 titre ASCIIZ, p2 mode 0 texte, 1 PM)
    5 l'appelant rejoint la session de Presentation Manager (creee au
      besoin et mise au premier plan) ; rend son numero
    6 crochet de bascule (VIOCALLS : remettre le mode texte)
    7 description de la session p1 dans p2 : utilisee, premier plan,
      mode, processus, titre (48 octets) ; rend 1 si elle existe
    8 mode de la session de l'appelant (p1)
    9 l'ecran est-il a l'appelant (session au premier plan) ?
   10 session de PM (-1 : aucune)  11 titre de la session p1 (p2)
   12 le prochain processus cree va dans la session p1
   13 session du processus de PID p1
   15 adresse de l'etat des sessions (SesFlags)
   16 pause a la fin de la session p1 (p2 = 1) : une touche avant le
      retour a la session d'origine
   17 supprimer la session p1 (sans processus, pas au premier plan)
   18 ecran de la session p1 dans p2 : tampon video, ligne et colonne du
      curseur, lignes, colonnes, processus (PMVIOP.DLL)
   19 touche p2 (caractere + code Shl 8, etat) pour la session p1
   20 terminer les processus de la session p1 (fenetre OS/2 fermee)
   21 souris de la fenetre DOS p1 : p2 = ligne, colonne, boutons
   22 historique de la session p1 : p2 lignes gardees (0 a 10000 ; 0 :
      aucun) ; les lignes qui sortent en haut de son ecran y vont
   23 lire l'historique de la session p1 : p2 = premiere ligne (0 : la
      plus ancienne gardee), nombre de lignes, adresse (160 octets par
      ligne) ; en retour p2+12 lignes poussees depuis le debut, p2+16
      lignes gardees ; rend le nombre de lignes gardees
   24 Ctrl+Alt+Suppr (comme Windows NT) : p1 = 1 l'appelant (le bureau)
      le recoit desormais au lieu du redemarrage ; 0 rend 1 s'il a ete
      presse depuis le dernier appel ; 2 l'appelant y renonce (retour au
      redemarrage) ; 3 ordinateur verrouille (p2 = 1) ou non (p2 = 0) :
      Alt+Echap et Ctrl+Echap ne changent plus de session
   25 pseudo-terminal (SSHSRV) : p1 = programme et parametres ASCIIZ (0 :
      CMD.EXE), p2 = titre ASCIIZ (0 : "Terminal distant") ; une session
      dont l'ecran est traduit pour un terminal (ANSI, UTF-8) ; rend son
      numero (0 a 3) ou -1
   26 lire la sortie du pseudo-terminal p1 : p2 = tampon, taille ; rend
      le nombre d'octets, -1 si le programme est termine (et tout lu)
   27 octets du terminal (touches, UTF-8, sequences d'echappement) pour
      le pseudo-terminal p1 : p2 = adresse, longueur ; rend le nombre pris
   28 fermer le pseudo-terminal p1 (fin de ses processus)
   29 etat du pseudo-terminal p1 : 1 programme en cours, 0 termine }
Function PtyCtl(Op, P1, P2 : LongInt) : LongInt; Forward;

Function KrnSesCtl(Op, P1, P2 : LongInt) : LongInt;
Var S, Old, KsSave : LongInt;
Begin
  KrnSesCtl := 0;
  Case Op Of
    0 : KrnSesCtl := FgSess;
    1 : KrnSesCtl := CurSess;
    2 : KrnSesCtl := Epoch;
    3 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] Then DoSwitch(P1) Else KrnSesCtl := -1;
    4 : Begin
          If P1 <> 0 Then S := NewSess(PStr(P1), P2) Else S := NewSess('Session', P2);
          If S >= 0 Then SNew[S] := True;
          KrnSesCtl := S;
        End;
    5 : If CurProc < 0 Then KrnSesCtl := -1
        Else
        Begin
          { Presentation Manager prend l'ecran (ecran de demarrage) }
          SplPmEnd;
          If PmSess < 0 Then
          Begin
            PmSess := NewSess('Presentation Manager', 1);
            SyncFlags;
          End;
          If PmSess >= 0 Then
          Begin
            Old := Procs[CurProc].Sess;
            If Old <> PmSess Then
            Begin
              If SUsed[PmSess] Then SRet[PmSess] := Old;
              Procs[CurProc].Sess := PmSess;
              asm
                cli
              end;
              SessSwap(PmSess);
              asm
                sti
              end;
            End;
            DoSwitch(PmSess);
          End;
          KrnSesCtl := PmSess;
        End;
    6 : SwHook := P1;
    7 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] And (P2 <> 0) Then
        Begin
          MemL[0:P2] := 1;
          If FgSess = P1 Then MemL[0:P2 + 4] := 1 Else MemL[0:P2 + 4] := 0;
          MemL[0:P2 + 8] := SMode[P1];
          MemL[0:P2 + 12] := SessProcs(P1);
          PutPStr(P2 + 16, STitle[P1], 48);
          KrnSesCtl := 1;
        End;
    8 : SMode[CurSess] := P1;
    9 : If (CurSess = FgSess) Or (Switching <> 0) Then KrnSesCtl := 1;
   10 : KrnSesCtl := PmSess;
   11 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] And (P2 <> 0) Then STitle[P1] := PStr(P2);
   12 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] Then NextSess := P1 Else NextSess := -1;
   13 : Begin
          S := ProcBySerial(P1);
          If S >= 0 Then KrnSesCtl := Procs[S].Sess Else KrnSesCtl := -1;
        End;
   15 : KrnSesCtl := LongInt(@SesFlags);
   16 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] Then SPause[P1] := P2 <> 0;
   17 : If (P1 > 0) And (P1 < MaxSess) And SUsed[P1] And (SessProcs(P1) = 0) And (P1 <> FgSess) Then
        Begin
          If NextSess = P1 Then NextSess := -1;
          FreeSess(P1);
        End;
   18 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] And (P2 <> 0) Then
        Begin
          { ecran d'une session (PMVIOP.DLL : fenetre OS/2) : tampon video
            (B8000h si elle est au premier plan), curseur, lignes, colonnes }
          If P1 = FgSess Then MemL[0:P2] := $B8000 Else MemL[0:P2] := SLvb[P1];
          If VmOn And (P1 = VmSess) Then VmWinSeen := True;
          If P1 = CurSess Then
          Begin
            MemL[0:P2 + 4] := CurRow; MemL[0:P2 + 8] := CurCol;
          End
          Else
          Begin
            MemL[0:P2 + 4] := SCurRow[P1]; MemL[0:P2 + 8] := SCurCol[P1];
          End;
          MemL[0:P2 + 12] := ScrRows; MemL[0:P2 + 16] := ScrCols;
          MemL[0:P2 + 20] := SessProcs(P1);
          KrnSesCtl := 1;
        End;
   19 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] And (P2 <> 0) Then
        Begin
          { touche (p2 : caractere + code Shl 8, etat des touches) dans la
            file du clavier de la session p1 (fenetre OS/2) }
          asm
            cli
          end;
          If VmOn And (P1 = VmSess) Then
          Begin
            { session DOS dans une fenetre : enfoncement puis relachement }
            S := VmRawScan((MemL[0:P2] Shr 8) And $FF);
            { touches de controle du message de PM (WM_CHAR) : la touche
              physique est souvent deja relachee }
            KsSave := KbdState;
            KbdState := (KbdState And Not $F) Or (MemL[0:P2 + 4] And $E);
            DosKeyIn(False, S, (MemL[0:P2 + 4] And $10000) <> 0, MemL[0:P2] And $FF);
            KbdState := KsSave;
            DosKeyIn(True, S, (MemL[0:P2 + 4] And $10000) <> 0, 0);
            KrnSesCtl := 1;
          End
          Else If P1 = CurSess Then
          Begin
            S := (KbdHead + 1) And 63;
            If S <> KbdTail Then
            Begin
              KbdBuf[KbdHead] := MemL[0:P2]; KbdXt[KbdHead] := MemL[0:P2 + 4]; KbdTm[KbdHead] := Ticks * 10;
              KbdHead := S;
              KrnSesCtl := 1;
            End;
          End
          Else
          Begin
            S := (SKbdHead[P1] + 1) And 63;
            If S <> SKbdTail[P1] Then
            Begin
              SKbdBuf[P1 * 64 + SKbdHead[P1]] := MemL[0:P2]; SKbdXt[P1 * 64 + SKbdHead[P1]] := MemL[0:P2 + 4];
              SKbdTm[P1 * 64 + SKbdHead[P1]] := Ticks * 10;
              SKbdHead[P1] := S;
              KrnSesCtl := 1;
            End;
          End;
          asm
            sti
          end;
        End;
   20 : If (P1 > 0) And (P1 < MaxSess) And SUsed[P1] And (P1 <> CurSess) Then
        Begin
          { fermeture d'une fenetre OS/2 : fin des processus de la session }
          Old := 0;
          For S := 0 To MaxProcs - 1 Do
            If Procs[S].Used And Procs[S].Running And (Procs[S].Sess = P1) Then
            Begin
              KillOther(S, 1);
              Inc(Old);
            End;
          KrnSesCtl := Old;
        End;
    21 : If VmOn And (P1 = VmSess) And (P2 <> 0) Then
         Begin
           { souris d'une fenetre DOS (PMVIOP.DLL) : ligne, colonne, boutons
             (1 gauche, 2 droit, 4 milieu) }
           DosMouAbs(MemL[0:P2], MemL[0:P2 + 4], MemL[0:P2 + 8]);
           KrnSesCtl := 1;
         End;
    22 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] Then
         Begin
           If P2 < 0 Then P2 := 0;
           If P2 > 10000 Then P2 := 10000;
           asm
             cli
           end;
           If SHist[P1] <> 0 Then PFree(SHist[P1]);
           SHist[P1] := 0; SHistCap[P1] := 0; SHistHead[P1] := 0; SHistCnt[P1] := 0; SHistTot[P1] := 0;
           If P2 > 0 Then
           Begin
             SHist[P1] := PAlloc(P2 * ScrCols * 2);
             If SHist[P1] <> 0 Then SHistCap[P1] := P2;
           End;
           asm
             sti
           end;
           KrnSesCtl := SHistCap[P1];
         End;
    23 : If (P1 >= 0) And (P1 < MaxSess) And SUsed[P1] And (P2 <> 0) Then
         Begin
           S := MemL[0:P2]; Old := MemL[0:P2 + 4];
           If S < 0 Then S := 0;
           While (Old > 0) And (S < SHistCnt[P1]) And (MemL[0:P2 + 8] <> 0) Do
           Begin
             { ligne S (depuis la plus ancienne gardee) }
             KsSave := (SHistHead[P1] - SHistCnt[P1] + S + SHistCap[P1]) Mod SHistCap[P1];
             MoveMem(SHist[P1] + KsSave * ScrCols * 2, MemL[0:P2 + 8], ScrCols * 2);
             MemL[0:P2 + 8] := MemL[0:P2 + 8] + ScrCols * 2;
             Inc(S); Dec(Old);
           End;
           MemL[0:P2 + 12] := SHistTot[P1];
           MemL[0:P2 + 16] := SHistCnt[P1];
           KrnSesCtl := SHistCnt[P1];
         End;
    25..29 : KrnSesCtl := PtyCtl(Op, P1, P2);
    24 : Case P1 Of
           0 : If SasPend Then
               Begin
                 SasPend := False;
                 KrnSesCtl := 1;
               End;
           1 : If CurProc >= 0 Then
               Begin
                 SasProc := CurProc; SasSer := Procs[CurProc].Serial;
                 SasPend := False;
                 KrnSesCtl := 1;
               End;
           2 : If (CurProc = SasProc) Or (SasProc < 0) Or (SasProc >= MaxProcs) Or
                  Not Procs[SasProc].Used Or (Procs[SasProc].Serial <> SasSer) Then
               Begin
                 SasSer := 0; SasPend := False; SasLock := False;
               End;
           3 : SasLock := P2 <> 0;
         End;
  End;
End;


{ --- Couche de base : modules, volume, memoire, processus --- }

Function ModuleHandleByName(Name : String) : LongInt;
Var M : LongInt;
Begin
  M := FindModule(Name);
  If M >= 0 Then ModuleHandleByName := Mods^[M].Base
  Else If UpStr(Name) = 'OS2KRNL' Then ModuleHandleByName := $00100000
  Else ModuleHandleByName := 0;
End;

Function LoadLibraryA(PName : LongInt) : LongInt;
Var M : LongInt;
Begin
  M := LoadModule(PStr(PName));
  If M >= 0 Then LoadLibraryA := Mods^[M].Base Else LoadLibraryA := 0;
End;

Function ModuleOfHandle(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  ModuleOfHandle := -1;
  For I := 0 To ModCap - 1 Do
    If Mods^[I].Used And (Mods^[I].Base = H) Then ModuleOfHandle := I;
End;

{ GetProcAddress(module, nom ou ordinal < 65536) }
Function GetProcAddress(H, PName : LongInt) : LongInt;
Var M, A : LongInt;
Begin
  GetProcAddress := 0;
  If (H = 0) Or (H = $00100000) Then
  Begin
    If (PName And $FFFF0000) <> 0 Then GetProcAddress := KernelExport(PStr(PName));
    Exit;
  End;
  M := ModuleOfHandle(H);
  If M < 0 Then
  Begin
    LastError := ErrInvalidHandle;
    Exit;
  End;
  If (PName And $FFFF0000) = 0 Then A := ModuleExport(M, '', PName)
  Else A := ModuleExport(M, PStr(PName), 0);
  If A = 0 Then LastError := 127;
  GetProcAddress := A;
End;

Function FreeLibrary(H : LongInt) : LongInt;
Begin
  { les DLL restent residentes (memoire partagee) }
  If ModuleOfHandle(H) >= 0 Then
  Begin
    FreeLibrary := 1;
    TraceEv(3, 2, 'liberation ' + HexStr(H, 8));
  End
  Else FreeLibrary := 0;
End;

Function GetModuleFileNameA(H, Buf, Size : LongInt) : LongInt;
Var S : String; M : LongInt;
Begin
  S := '';
  If (H = 0) Or (H = ProcWinBase) Or ((CurProc >= 0) And (H = Procs[CurProc].ImgBase)) Then
  Begin
    If CurProc >= 0 Then S := Procs[CurProc].Path Else S := 'C:\OS2KRNL';
  End
  Else If H = $00100000 Then S := 'C:\OS2KRNL'
  Else
  Begin
    M := ModuleOfHandle(H);
    If M >= 0 Then S := Mods^[M].Path;
  End;
  If S = '' Then
  Begin
    LastError := ErrInvalidHandle;
    GetModuleFileNameA := 0;
    Exit;
  End;
  PutPStr(Buf, S, Size);
  If Length(S) >= Size Then GetModuleFileNameA := Size Else GetModuleFileNameA := Length(S);
End;

Function KrnModuleFromAddr(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  KrnModuleFromAddr := 0;
  If (A >= ProcWinBase) And (A < ProcWinBase + ProcWinSize) And (CurProc >= 0) Then
    KrnModuleFromAddr := ProcWinBase
  Else If (CurProc >= 0) And (Procs[CurProc].ImgBase <> 0) And (A >= Procs[CurProc].ImgBase) And
          (A < Procs[CurProc].ImgBase + Procs[CurProc].ImageSize) Then
    KrnModuleFromAddr := Procs[CurProc].ImgBase
  Else If (A >= $00100000) And (A < HeapStart) Then
    KrnModuleFromAddr := $00100000
  Else
    For I := 0 To ModCap - 1 Do
      If Mods^[I].Used And (A >= Mods^[I].Base) And (A < Mods^[I].Base + Mods^[I].Size) Then
        KrnModuleFromAddr := Mods^[I].Base;
End;

{ Etiquette du volume (descripteur primaire ISO 9660), numero de serie, CDFS }
Function GetVolumeInformationA(PRoot, PVol, VolSize, PSerial, PMaxComp, PFlags, PFs, FsSize : LongInt) : LongInt;
Var A, I, Sum, D : LongInt; S : String;
Begin
  GetVolumeInformationA := 0;
  If PRoot <> 0 Then S := PStr(PRoot) Else S := CurDir;
  { unite de JOIN ou de FSACCESS : le volume du repertoire reel }
  If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(FullPath(Copy(S, 1, 2) + '\'), 1, 3);
  If FlpPath(UpStr(S)) Then
  Begin
    { disquette A: : etiquette et numero de serie du BPB, FAT }
    If Not FlpReady Then
    Begin
      LastError := ErrNotReady;
      Exit;
    End;
    If PVol <> 0 Then PutPStr(PVol, Trim(FlpLabel), VolSize);
    If PSerial <> 0 Then MemL[0:PSerial] := FlpSerial;
    If PMaxComp <> 0 Then MemL[0:PMaxComp] := 12;
    If PFlags <> 0 Then MemL[0:PFlags] := 0;
    If PFs <> 0 Then PutPStr(PFs, 'FAT', FsSize);
    GetVolumeInformationA := 1;
    Exit;
  End;
  D := IfsDrive(S);
  If D >= 0 Then
  Begin
    { volume IFS : nom et numero de serie du VPB, nom du systeme de fichiers }
    A := LongInt(@IfsVols[D].Vpfsi);
    If PVol <> 0 Then PutPStr(PVol, PStr(A + 24), VolSize);
    If PSerial <> 0 Then MemL[0:PSerial] := MemL[0:A];
    If PMaxComp <> 0 Then MemL[0:PMaxComp] := 254;
    If PFlags <> 0 Then MemL[0:PFlags] := 2;     { casse conservee }
    If PFs <> 0 Then PutPStr(PFs, Ifss[IfsVols[D].Ifs].Name, FsSize);
    GetVolumeInformationA := 1;
    Exit;
  End;
  A := 0;
  If CdEnsure Then A := CdSector(16);
  If A = 0 Then
  Begin
    LastError := ErrNotReady;
    Exit;
  End;
  S := '';
  For I := 0 To 31 Do S := S + Chr(Mem[0:A + 40 + I]);
  S := Trim(S);
  Sum := 0;
  For I := 813 To 829 Do Sum := Sum * 31 + Mem[0:A + I];
  If PVol <> 0 Then PutPStr(PVol, S, VolSize);
  If PSerial <> 0 Then MemL[0:PSerial] := Sum;
  If PMaxComp <> 0 Then MemL[0:PMaxComp] := 255;
  If PFlags <> 0 Then MemL[0:PFlags] := $00080000;   { lecture seule }
  If PFs <> 0 Then PutPStr(PFs, 'CDFS', FsSize);
  GetVolumeInformationA := 1;
End;

{ MEMORYSTATUS : longueur, charge, memoire physique totale et libre... }
Procedure GlobalMemoryStatus(P : LongInt);
Var Free : LongInt;
Begin
  Free := HeapFreeBytes + PhysFree;
  MemL[0:P] := 32;
  MemL[0:P + 4] := 100 - (Free Div 1024) * 100 Div MemUseKb;
  MemL[0:P + 8] := MemUseKb * 1024;
  MemL[0:P + 12] := Free;
  MemL[0:P + 16] := 0;
  MemL[0:P + 20] := 0;
  MemL[0:P + 24] := ProcWinSize;
  MemL[0:P + 28] := HeapFreeBytes;
End;

Function GetCurrentProcessId : LongInt;
Begin
  If CurProc >= 0 Then GetCurrentProcessId := Procs[CurProc].Serial
  Else GetCurrentProcessId := 1;           { le noyau }
End;

Function GetCurrentThreadId : LongInt;
Begin
  If CurTask > 0 Then GetCurrentThreadId := TkTid[CurTask] Else GetCurrentThreadId := 1;
End;

Function KrnGetParentPid : LongInt;
Begin
  KrnGetParentPid := 0;
  If CurProc >= 0 Then
  Begin
    If Procs[CurProc].Parent >= 0 Then KrnGetParentPid := Procs[Procs[CurProc].Parent].Serial
    Else KrnGetParentPid := 1;
  End;
End;

{ ==================================================================== }
{ Partie 14 - Demarrage du systeme                                     }
{ ==================================================================== }

{ Liste de pages de codes "850" ou "850,437" : deux au plus, connues
  d'OS/2 }
Function CpListOk(L : String) : Boolean;
Var P, N, Cnt : LongInt; W : String;
Begin
  CpListOk := False;
  Cnt := 0;
  While L <> '' Do
  Begin
    P := Pos(',', L);
    If P = 0 Then P := Length(L) + 1;
    W := Trim(Copy(L, 1, P - 1));
    L := Copy(L, P + 1, 255);
    N := 0;
    For P := 1 To Length(W) Do
      If W[P] In ['0'..'9'] Then N := N * 10 + Ord(W[P]) - 48 Else Exit;
    If Not ((N = 437) Or (N = 850) Or (N = 852) Or (N = 860) Or (N = 861) Or (N = 862) Or
            (N = 863) Or (N = 864) Or (N = 865) Or (N = 936) Or (N = 942) Or (N = 944) Or
            (N = 948)) Then Exit;
    Inc(Cnt);
  End;
  CpListOk := (Cnt >= 1) And (Cnt <= 2);
End;

{ MODE : valeurs de depart des ports (COM1 : console serie, 115200
  bauds, 8N1) et de la page de codes des sessions }
Procedure ModeInit;
Var K : LongInt;
Begin
  MaxWaitSec := 3; MaxWaitBoosts := 0;
  MemManFlags := 1 Or 8;          { SWAP,PROTECT (valeur d'OS/2 Warp) }
  { THREADS, TIMESLICE (30 ms fixes sans la ligne), TRACE, TRAPDUMP,
    SHARE (inactif ; valeurs de SHARE de DOS : /F:2048 /L:20) }
  ThreadsMax := MaxTasks;
  SliceMinMs := 30; SliceMaxMs := 30; SliceMinT := 3; SliceMaxT := 3;
  For K := 0 To MaxTasks - 1 Do TkSlice[K] := 3;
  TrcOn := False; TrcSusp := False; TrcPid := 0; TrcBuf := 0; TrcCap := 0;
  TrcHead := 0; TrcCount := 0; TrcTotal := 0; TrcUnits := 4;
  For K := 0 To 7 Do TrcMask[K] := 0;
  TrapDF := 0; TrapDrvSys := 'C'; TrapDrvExc := 'C'; TrapDrvLog := 'C'; TrapCfg := '';
  TrapLogN := 0;
  SvCount := 0;
  VsPendN := 0; VsDefaults;
  ShareOn := False; ShareSpace := 2048; ShareLocks := 20; LkUsed := 0;
  DelForce := False; KOpenShare := 3;
  For K := 0 To 3 Do
  Begin
    ComBaud[K] := 9600; ComData[K] := 8; ComStop[K] := 10;
    ComPar[K] := 'N'; ComRetry[K] := 'N';
  End;
  ComBaud[0] := 115200;
  For K := 0 To 2 Do
  Begin
    LptCols[K] := 80; LptLpi[K] := 6; LptRedir[K] := 0; LptRetry[K] := 'N';
  End;
  ModeCp := 0; ModePrepCnt := 0; ModePrep[0] := 0; ModePrep[1] := 0;
End;

{ TRAPDUMP=element [element...] (separes par des espaces ou des ;) :
    ON[,X:]  cliche de toute trappe (programme ou systeme) X:\TRAPDUMP.nnn
    OFF      aucun cliche
    R0[,X:]  cliche des trappes du code du systeme (noyau, DLL, pilotes)
    HF,X:    erreur grave du systeme : comme R0 ; pas de cliche lors d'un
             redemarrage manuel
    EF,X:    cliche des exceptions des programmes (violations d'acces...)
    LS,X:    alertes et erreurs internes (messages SYSnnnn du noyau)
             ajoutees a X:\TRAPLOG.TXT
  X: par defaut : C:. Rend False si un element n'est pas reconnu. }
Function TrapDumpCfg(A : String) : Boolean;
Var W, T, K : String; I, F : LongInt; D : Char; Bad : Boolean;
Begin
  TrapDumpCfg := False;
  A := UpStr(Trim(A));
  For I := 1 To Length(A) Do
    If A[I] = ';' Then A[I] := ' ';
  W := A + ' '; F := 0; Bad := False;
  While W <> '' Do
  Begin
    I := Pos(' ', W);
    T := Copy(W, 1, I - 1);
    W := Copy(W, I + 1, 255);
    If T = '' Then Continue;
    K := T; D := 'C';
    If Pos(',', T) > 0 Then
    Begin
      K := Copy(T, 1, Pos(',', T) - 1);
      T := Copy(T, Pos(',', T) + 1, 255);
      If (Length(T) >= 1) And (T[1] In ['A'..'Z']) And ((Length(T) = 1) Or ((Length(T) = 2) And (T[2] = ':'))) Then
        D := T[1]
      Else Bad := True;
    End;
    If K = 'ON' Then Begin F := F Or 1; TrapDrvSys := D; TrapDrvExc := D; End
    Else If K = 'OFF' Then F := 0
    Else If (K = 'R0') Or (K = 'HF') Then Begin F := F Or 2; TrapDrvSys := D; End
    Else If K = 'EF' Then Begin F := F Or 4; TrapDrvExc := D; End
    Else If K = 'LS' Then Begin F := F Or 8; TrapDrvLog := D; End
    Else Bad := True;
  End;
  If Bad Then Exit;
  TrapDF := F;
  TrapCfg := Copy(A, 1, 80);
  TrapDumpCfg := True;
End;

{ SETVER : table C:\SETVER.DAT (lignes NOM.EXT n.nn ; ; commentaire) }
Procedure SvLoad;
Var Buf, Size, I, P, V : LongInt; Line, N : String; C : Char;

  Procedure SvLine;
  Var K, Ma, Mi : LongInt; T : String;
  Begin
    Line := UpStr(Trim(Line));
    If (Line = '') Or (Line[1] = ';') Or (SvCount >= 64) Then Exit;
    K := Pos(' ', Line);
    If K = 0 Then Exit;
    N := Copy(Line, 1, K - 1);
    T := Trim(Copy(Line, K + 1, 255));
    K := Pos('.', T);
    If (K < 2) Or (Length(N) > 12) Then Exit;
    Ma := 0; Mi := 0;
    For P := 1 To K - 1 Do
      If T[P] In ['0'..'9'] Then Ma := Ma * 10 + Ord(T[P]) - 48 Else Exit;
    For P := K + 1 To Length(T) Do
      If T[P] In ['0'..'9'] Then Mi := Mi * 10 + Ord(T[P]) - 48 Else Exit;
    If (Ma < 2) Or (Ma > 9) Or (Mi > 99) Then Exit;
    SvName[SvCount] := N;
    SvVer[SvCount] := Ma + Mi * 256;
    Inc(SvCount);
  End;

Begin
  SvCount := 0;
  Buf := ReadWholeFile('C:\SETVER.DAT', Size);
  If Buf = 0 Then Exit;
  Line := '';
  For I := 0 To Size - 1 Do
  Begin
    C := Chr(Mem[0:Buf + I]);
    If (C = #13) Or (C = #10) Then
    Begin
      SvLine;
      Line := '';
    End
    Else If (C <> #26) And (Length(Line) < 250) Then Line := Line + C;
  End;
  SvLine;
  KFree(Buf);
  V := 0;
End;

{ tampon de tracage (TRACEBUF= : tranches de 4 Ko) }
Procedure TrcAlloc;
Begin
  TrcCap := TrcUnits * 64;
  TrcBuf := KAlloc(TrcCap * 64);
  If TrcBuf = 0 Then
  Begin
    TrcCap := 0;
    KLog('SYS1722: TRACEBUF : memoire insuffisante pour le tampon de tracage.');
  End;
  TrcHead := 0; TrcCount := 0;
End;

{ CONFIG.SYS : PROTSHELL=, LIBPATH=, IFS=, COUNTRY=, RUN=, CODEPAGE=,
  DUMPPROCESS=, MAXWAIT=, MEMMAN=, THREADS=, TIMESLICE=, TRACE=,
  TRACEBUF=, TRAPDUMP=, SET NOM=VALEUR ; les
  autres lignes (DEVICE=, BUFFERS=...) sont acceptees sans effet }
Procedure ReadConfigSys;
Var Buf, Size, I, P : LongInt; Line, U : String; C : Char;

  Procedure DoLine;
  Var V, K, Bad, J : LongInt; W, T : String;
  Begin
    Line := Trim(Line);
    U := UpStr(Line);
    If (U = '') Or (Copy(U, 1, 3) = 'REM') Then Exit;
    If Copy(U, 1, 10) = 'PROTSHELL=' Then
    Begin
      ShellPath := Trim(Copy(Line, 11, 255));
      P := Pos(' ', ShellPath);
      If P > 0 Then ShellPath := Copy(ShellPath, 1, P - 1);
    End
    Else If Copy(U, 1, 8) = 'LIBPATH=' Then
      LibPath := Trim(Copy(Line, 9, 255))
    Else If Copy(U, 1, 4) = 'RUN=' Then
    Begin
      { RUN=programme [arguments] : programme detache lance au demarrage
        (serveur Web : RUN=C:\WEBSRV.EXE /SERVICE) }
      If NRunLines < MaxRun Then
      Begin
        RunLines[NRunLines] := Trim(Copy(Line, 5, 255));
        Inc(NRunLines);
      End;
    End
    Else If Copy(U, 1, 4) = 'IFS=' Then
    Begin
      If NIfsLines < MaxIfs Then
      Begin
        IfsLines[NIfsLines] := Trim(Copy(Line, 5, 255));
        Inc(NIfsLines);
      End;
    End
    Else If Copy(U, 1, 8) = 'COUNTRY=' Then
    Begin
      { COUNTRY=033,C:\COUNTRY.SYS : variable COUNTRY (code du pays, lu
        par DOSCALLS.DLL et NLS.DLL) }
      Line := Trim(Copy(Line, 9, 255));
      P := Pos(',', Line);
      If P > 0 Then Line := Copy(Line, 1, P - 1);
      While (Length(Line) > 1) And (Line[1] = '0') Do Delete(Line, 1, 1);
      If Line <> '' Then EnvSet('COUNTRY', Line);
    End
    Else If Copy(U, 1, 9) = 'CODEPAGE=' Then
    Begin
      { CODEPAGE=xxx[,yyy] : pages de codes preparees (la premiere est la
        page par defaut) ; variable CODEPAGE lue par DOSCALLS.DLL
        (DosQueryCp, DosSetProcessCp) et la commande CHCP. Pages admises :
        437 850 852 860 861 862 863 864 865 936 942 944 948 }
      Line := Trim(Copy(U, 10, 255));
      If CpListOk(Line) Then EnvSet('CODEPAGE', Line)
      Else KLog('SYS1721: CODEPAGE=' + Line + ' : page de codes non valable (ligne ignoree).');
    End
    Else If Copy(U, 1, 12) = 'DUMPPROCESS=' Then
    Begin
      { DUMPPROCESS=unite : vidage des processus arretes par une exception
        (unite:\PDUMP.nnn) }
      Line := Trim(Copy(U, 13, 255));
      If (Length(Line) >= 1) And (Line[1] In ['A'..'Z']) And ((Length(Line) = 1) Or (Line[2] = ':')) Then
        EnvSet('DUMPPROCESS', Line[1])
      Else KLog('SYS1721: DUMPPROCESS=' + Line + ' : unite non valable (ligne ignoree).');
    End
    Else If Copy(U, 1, 8) = 'MAXWAIT=' Then
    Begin
      { MAXWAIT=x : 1 a 255 secondes avant qu'une tache prete qui attend
        passe devant les autres (3 par defaut) }
      W := Trim(Copy(U, 9, 255));
      V := 0; Bad := 0;
      If W = '' Then Bad := 1;
      For K := 1 To Length(W) Do
        If W[K] In ['0'..'9'] Then V := V * 10 + Ord(W[K]) - 48 Else Bad := 1;
      If (Bad = 0) And (V >= 1) And (V <= 255) Then MaxWaitSec := V
      Else KLog('SYS1721: MAXWAIT=' + W + ' : valeur non valable, 1 a 255 (ligne ignoree).');
    End
    Else If Copy(U, 1, 7) = 'MEMMAN=' Then
    Begin
      { MEMMAN=[SWAP|NOSWAP][,MOVE|NOMOVE][,COMMIT][,PROTECT] }
      W := Trim(Copy(U, 8, 255)) + ',';
      V := MemManFlags And $F; Bad := 0;
      While W <> '' Do
      Begin
        K := Pos(',', W);
        T := Trim(Copy(W, 1, K - 1));
        W := Copy(W, K + 1, 255);
        If T = 'SWAP' Then V := V Or 1
        Else If T = 'NOSWAP' Then V := V And Not 1
        Else If T = 'MOVE' Then V := V Or 2
        Else If T = 'NOMOVE' Then V := V And Not 2
        Else If T = 'COMMIT' Then V := V Or 4
        Else If T = 'PROTECT' Then V := V Or 8
        Else If T <> '' Then Bad := 1;
      End;
      If Bad = 0 Then MemManFlags := V Or $100
      Else KLog('SYS1721: ' + Line + ' : option non valable (ligne ignoree).');
    End
    Else If Copy(U, 1, 8) = 'THREADS=' Then
    Begin
      { THREADS=x : 64 a 4095 fils (limite a MaxTasks taches) }
      W := Trim(Copy(U, 9, 255));
      V := 0; Bad := 0;
      If W = '' Then Bad := 1;
      For K := 1 To Length(W) Do
        If W[K] In ['0'..'9'] Then V := V * 10 + Ord(W[K]) - 48 Else Bad := 1;
      If (Bad = 0) And (V >= 64) And (V <= 4095) Then
      Begin
        If V > MaxTasks Then
        Begin
          KSerLog('THREADS=' + W + ' : OS2-Zero gere au plus ' + IntStr(MaxTasks) + ' taches.');
          V := MaxTasks;
        End;
        ThreadsMax := V;
      End
      Else KLog('SYS1721: THREADS=' + W + ' : valeur non valable, 64 a 4095 (ligne ignoree).');
    End
    Else If Copy(U, 1, 10) = 'TIMESLICE=' Then
    Begin
      { TIMESLICE=x[,y] : x >= 32 ms, x <= y <= 65536 ms }
      W := Trim(Copy(U, 11, 255));
      If Pos(',', W) = 0 Then W := W + ',' + W;
      T := Trim(Copy(W, Pos(',', W) + 1, 255));
      W := Trim(Copy(W, 1, Pos(',', W) - 1));
      V := 0; K := 0; Bad := 0;
      If (W = '') Or (T = '') Then Bad := 1;
      For J := 1 To Length(W) Do
        If W[J] In ['0'..'9'] Then V := V * 10 + Ord(W[J]) - 48 Else Bad := 1;
      For J := 1 To Length(T) Do
        If T[J] In ['0'..'9'] Then K := K * 10 + Ord(T[J]) - 48 Else Bad := 1;
      If (Bad = 0) And (V >= 32) And (K >= V) And (K <= 65536) Then
      Begin
        SliceMinMs := V; SliceMaxMs := K;
        SliceMinT := (V + 5) Div 10; SliceMaxT := (K + 5) Div 10;
        If SliceMinT < 1 Then SliceMinT := 1;
        If SliceMaxT < SliceMinT Then SliceMaxT := SliceMinT;
        For J := 0 To MaxTasks - 1 Do TkSlice[J] := SliceMinT;
      End
      Else KLog('SYS1721: TIMESLICE=' + W + ',' + T + ' : valeurs non valables, x >= 32 et x <= y <= 65536 (ligne ignoree).');
    End
    Else If Copy(U, 1, 9) = 'TRACEBUF=' Then
    Begin
      { TRACEBUF=x : tampon de tracage de x tranches de 4 Ko (1 a 63) }
      W := Trim(Copy(U, 10, 255));
      V := 0; Bad := 0;
      If W = '' Then Bad := 1;
      For K := 1 To Length(W) Do
        If W[K] In ['0'..'9'] Then V := V * 10 + Ord(W[K]) - 48 Else Bad := 1;
      If (Bad = 0) And (V >= 1) And (V <= 63) Then TrcUnits := V
      Else KLog('SYS1721: TRACEBUF=' + W + ' : valeur non valable, 1 a 63 (ligne ignoree).');
    End
    Else If Copy(U, 1, 6) = 'TRACE=' Then
    Begin
      { TRACE=ON|OFF[,codes] : comme la commande TRACE }
      If TraceCmd(Trim(Copy(U, 7, 255))) <> 0 Then
        KLog('SYS1721: ' + Line + ' : parametre non valable (ligne ignoree).');
    End
    Else If Copy(U, 1, 9) = 'TRAPDUMP=' Then
    Begin
      If Not TrapDumpCfg(Trim(Copy(U, 10, 255))) Then
        KLog('SYS1721: ' + Line + ' : parametre non valable (ligne ignoree).');
    End
    Else If Copy(U, 1, 4) = 'SET ' Then
    Begin
      Line := Trim(Copy(Line, 5, 255));
      P := Pos('=', Line);
      If P > 1 Then EnvSet(Trim(Copy(Line, 1, P - 1)), Trim(Copy(Line, P + 1, 255)));
    End;
  End;

Begin
  Buf := ReadWholeFile('C:\CONFIG.SYS', Size);
  If Buf = 0 Then Exit;
  Line := '';
  For I := 0 To Size - 1 Do
  Begin
    C := Chr(Mem[0:Buf + I]);
    If (C = #13) Or (C = #10) Then
    Begin
      DoLine;
      Line := '';
    End
    Else If (C <> #26) And (Length(Line) < 250) Then Line := Line + C;
  End;
  DoLine;
  KFree(Buf);
End;

{ /RAMDISK:n : disque virtuel de n Ko (propre a OS/2-0) }
Procedure ParseRamDisk(Parm : String);
Var P, A : LongInt;
Begin
  P := Pos('/RAMDISK:', UpStr(Parm));
  If P > 0 Then
  Begin
    A := 0;
    P := P + 9;
    While (P <= Length(Parm)) And (Parm[P] >= '0') And (Parm[P] <= '9') Do
    Begin
      A := A * 10 + Ord(Parm[P]) - 48;
      Inc(P);
    End;
    RamDiskKb := A;
  End;
End;

{ Charger un pilote IFS (ligne IFS= : chemin et parametres) }
Procedure LoadIfs(Line : String);
Var P, M, I, A, R : LongInt; Path, Parm : String;
Begin
  P := Pos(' ', Line);
  If P > 0 Then
  Begin
    Path := Copy(Line, 1, P - 1);
    Parm := Trim(Copy(Line, P + 1, 255));
  End
  Else
  Begin
    Path := Line; Parm := '';
  End;
  If NIfs >= MaxIfs Then Exit;
  M := LoadModule(Path);
  If M < 0 Then
  Begin
    KLog('SYS1719: Le systeme de fichiers ' + Path + ' n''a pas pu etre charge (erreur ' +
         IntStr(LastError) + ').');
    Exit;
  End;
  { pilote deja charge (celui de C: au demarrage d'un disque dur) : seul
    /RAMDISK:n est pris en compte }
  For I := 0 To NIfs - 1 Do
    If Ifss[I].Module = M Then
    Begin
      ParseRamDisk(Parm);
      Exit;
    End;
  I := NIfs;
  Ifss[I].Used := True;
  Ifss[I].Module := M;
  Ifss[I].FInit := ModuleExport(M, 'FS_INIT', 0);
  Ifss[I].FMount := ModuleExport(M, 'FS_MOUNT', 0);
  Ifss[I].FOpen := ModuleExport(M, 'FS_OPENCREATE', 0);
  Ifss[I].FClose := ModuleExport(M, 'FS_CLOSE', 0);
  Ifss[I].FRead := ModuleExport(M, 'FS_READ', 0);
  Ifss[I].FWrite := ModuleExport(M, 'FS_WRITE', 0);
  Ifss[I].FSeek := ModuleExport(M, 'FS_CHGFILEPTR', 0);
  Ifss[I].FNewSize := ModuleExport(M, 'FS_NEWSIZE', 0);
  Ifss[I].FCommit := ModuleExport(M, 'FS_COMMIT', 0);
  Ifss[I].FFileInfo := ModuleExport(M, 'FS_FILEINFO', 0);
  Ifss[I].FPathInfo := ModuleExport(M, 'FS_PATHINFO', 0);
  Ifss[I].FFileAttr := ModuleExport(M, 'FS_FILEATTRIBUTE', 0);
  Ifss[I].FDelete := ModuleExport(M, 'FS_DELETE', 0);
  Ifss[I].FMkDir := ModuleExport(M, 'FS_MKDIR', 0);
  Ifss[I].FRmDir := ModuleExport(M, 'FS_RMDIR', 0);
  Ifss[I].FMove := ModuleExport(M, 'FS_MOVE', 0);
  Ifss[I].FChDir := ModuleExport(M, 'FS_CHDIR', 0);
  Ifss[I].FFindFirst := ModuleExport(M, 'FS_FINDFIRST', 0);
  Ifss[I].FFindNext := ModuleExport(M, 'FS_FINDNEXT', 0);
  Ifss[I].FFindClose := ModuleExport(M, 'FS_FINDCLOSE', 0);
  Ifss[I].FFsInfo := ModuleExport(M, 'FS_FSINFO', 0);
  Ifss[I].FFlush := ModuleExport(M, 'FS_FLUSHBUF', 0);
  Ifss[I].FFsCtl := ModuleExport(M, 'FS_FSCTL', 0);
  Ifss[I].FExit := ModuleExport(M, 'FS_EXIT', 0);
  Ifss[I].FShutdown := ModuleExport(M, 'FS_SHUTDOWN', 0);
  Ifss[I].FAttach := ModuleExport(M, 'FS_ATTACH', 0);
  A := ModuleExport(M, 'FS_NAME', 0);
  If A <> 0 Then Ifss[I].Name := PStr(A) Else Ifss[I].Name := Mods^[M].Name;
  If (Ifss[I].FMount = 0) Or (Ifss[I].FOpen = 0) Then
  Begin
    KLog('SYS1719: ' + Path + ' n''est pas un pilote IFS.');
    Exit;
  End;
  PutPStr(LongInt(@IfsName), Parm, 260);
  IfsArgs4(LongInt(@IfsName), 0, 0, 0);
  R := IfsCall(Ifss[I].FInit, 3);
  If R <> 0 Then
  Begin
    KLog('SYS1719: ' + Path + ' : FS_INIT a echoue (erreur ' + IntStr(R) + ').');
    Exit;
  End;
  Inc(NIfs);
  KLog(Mods^[M].Name + ' (' + Ifss[I].Name + ') charge en ' + HexStr(Mods^[M].Base, 8) + 'h.');
  ParseRamDisk(Parm);
End;

{ Presenter le peripherique bloc B aux pilotes IFS et, s'il est reconnu,
  lui donner la lettre D (2 = C:, 3 = D:...). Fmt : formater le volume
  (FS_MOUNT 3 puis FS_FSCTL 8000h, nom Lbl) ; un disque virtuel non
  reconnu est toujours formate par le premier pilote }
Function MountBlk(B, D : LongInt; Fmt : Boolean; Lbl : String) : Boolean;
Var I, R, V, A, FI : LongInt; Ok : Boolean; S1 : String;
Begin
  MountBlk := False;
  If (D < 2) Or (D > 25) Then Exit;
  IfsVols[D].Blk := B;
  IfsVols[D].Mounted := False;
  V := LongInt(@IfsVols[D].Vpfsi);
  FillMem(V, 44, 0);
  FillMem(LongInt(@IfsVols[D].Vpfsd), 64, 0);
  MemL[0:V + 4] := B;
  MemL[0:V + 8] := 512;
  MemL[0:V + 12] := Blks[B].Count;
  MemL[0:V + 16] := 63;
  MemL[0:V + 20] := 16;
  MemL[0:V + 36] := D;
  MemL[0:V + 40] := B;
  Ok := False;
  If (Not Fmt) And (BlkIO(B, 0, 0, 1, LongInt(@HdBuf)) = 0) Then
    For I := 0 To NIfs - 1 Do
      If Not Ok Then
      Begin
        IfsArgs4(0, V, LongInt(@IfsVols[D].Vpfsd), D);
        IfsArg[4] := LongInt(@HdBuf);
        If IfsCall(Ifss[I].FMount, 5) = 0 Then
        Begin
          Ok := True;
          IfsVols[D].Ifs := I;
        End;
      End;
  { pilote du formatage : celui demande (KrnDiskCtl 11), sinon HPFS.IFS
    (disque virtuel, KrnDiskCtl 5), sinon le premier }
  FI := 0;
  If (FmtIfs >= 0) And (FmtIfs < NIfs) Then FI := FmtIfs
  Else
    For I := NIfs - 1 DownTo 0 Do
      If UpStr(Ifss[I].Name) = 'HPFS' Then FI := I;
  If (Not Ok) And (Fmt Or (Blks[B].Kind = BlkRam)) And (NIfs > 0) And (Ifss[FI].FFsCtl <> 0) Then
  Begin
    IfsArgs4(3, V, LongInt(@IfsVols[D].Vpfsd), D);
    IfsArg[4] := LongInt(@HdBuf);
    IfsCall(Ifss[FI].FMount, 5);
    If Lbl = '' Then
    Begin
      If Blks[B].Kind = BlkRam Then Lbl := 'RAMDISK' Else Lbl := 'OS2';
    End;
    PutPStr(LongInt(@IfsName2), Lbl, 12);
    A := LongInt(@IfsInfo);
    MemL[0:A] := D;
    MemL[0:A + 4] := LongInt(@IfsName2);
    MemL[0:A + 8] := Blks[B].Start;           { debut de la partition (FAT32 : BPB) }
    IfsArgs4(0, 3, $8000, A);
    IfsArgs8(12, LongInt(@IfsCnt), 0, 0);
    IfsArg[8] := LongInt(@IfsCnt);
    R := IfsCall(Ifss[FI].FFsCtl, 9);
    If R = 0 Then
    Begin
      Ok := True;
      IfsVols[D].Ifs := FI;
    End
    Else
    Begin
      KLog('SYS1719: formatage de ' + Chr(65 + D) + ': impossible (erreur ' + IntStr(R) + ').');
      IfsArgs4(2, V, LongInt(@IfsVols[D].Vpfsd), D);
      IfsArg[4] := 0;
      IfsCall(Ifss[FI].FMount, 5);
    End;
  End;
  If Ok And (Ifss[IfsVols[D].Ifs].FFsCtl <> 0) And Not Fmt Then
  Begin
    { volume mal ferme et lettre citee par /AUTOCHECK : verification
      et correction (FS_FSCTL 8002h puis 8001h) }
    A := LongInt(@IfsInfo);
    MemL[0:A] := D;
    FillMem(A + 64, 40, 0);
    IfsArgs4(0, 3, $8002, A);
    IfsArgs8(4, 0, A + 64, 40);
    IfsArg[8] := LongInt(@IfsCnt);
    If (IfsCall(Ifss[IfsVols[D].Ifs].FFsCtl, 9) = 0) And (MemL[0:A + 96] <> 0) And
       (MemL[0:A + 100] <> 0) Then
    Begin
      MemL[0:A + 4] := 1;
      IfsArgs4(0, 3, $8001, A);
      IfsArgs8(8, 0, A + 64, 36);
      IfsArg[8] := LongInt(@IfsCnt);
      If IfsCall(Ifss[IfsVols[D].Ifs].FFsCtl, 9) = 0 Then
        KLog('Verification automatique de ' + Chr(65 + D) + ': (volume mal ferme) : ' +
             IntStr(MemL[0:A + 64]) + ' erreur(s), ' + IntStr(MemL[0:A + 68]) +
             ' secteur(s) perdu(s) recupere(s).');
    End;
  End;
  If Ok Then
  Begin
    IfsVols[D].Mounted := True;
    IfsVols[D].Remote := False;
    If Blks[B].Kind = BlkRam Then S1 := 'disque virtuel'
    Else If Blks[B].Base >= BiosTag Then S1 := 'disque du BIOS ' + HexStr(Blks[B].Base - BiosTag, 2) + 'h'
    Else If Blks[B].Base >= AhciTag Then S1 := 'disque SATA'
    Else S1 := 'disque IDE';
    KLog('Unite ' + Chr(65 + D) + ': ' + Ifss[IfsVols[D].Ifs].Name + ' (' + S1 + ', ' +
         IntStr(Blks[B].Count Div 2) + ' Ko) : ' + PStr(V + 24));
  End
  Else
    IfsVols[D].Blk := -1;
  MountBlk := Ok;
End;

{ premiere lettre libre a partir de D: }
Function FreeLetter : LongInt;
Var D : LongInt;
Begin
  D := 3;
  While (D <= 25) And (IfsVols[D].Mounted Or (D = CdLetter)) Do Inc(D);
  FreeLetter := D;
End;

{ Demarrage d'un disque dur : le CD-ROM (ISO 9660, lecture par l'ATAPI)
  recoit la premiere lettre libre, apres les partitions et le disque
  virtuel ; ses fichiers sont lus par le meme code que l'unite C: d'un
  demarrage du CD-ROM }
Procedure CdMount;
Var A : LongInt;
Begin
  CdLetter := -1;
  A := FreeLetter;
  If A > 25 Then Exit;
  CdLetter := A;
  { lecteur pret (UNIT ATTENTION consommees, disque qui tourne attendu
    jusqu'a 5 s), puis descripteur de volume ; sans disque, le lecteur
    garde sa lettre et le disque sera lu a son insertion (CdEnsure) }
  CdChkT := Ticks;
  If (CdUnitReady(5000) >= 0) And CdReadPvd Then
    KLog('Unite ' + Chr(65 + A) + ': CD-ROM (ISO 9660).')
  Else
    KLog('Unite ' + Chr(65 + A) + ': CD-ROM (lecteur vide ou disque illisible).');
End;

{ Presenter aux pilotes IFS les peripheriques bloc qui ne l'ont pas encore
  ete et donner une lettre d'unite (D: et suivantes) aux volumes reconnus ;
  au demarrage d'un disque dur, la partition d'amorcage devient C: }
Procedure MountIfsVolumes;
Var B, D : LongInt;
Begin
  For B := 0 To NBlk - 1 Do
    If (Blks[B].Kind <> 0) And Not Blks[B].Seen Then
    Begin
      Blks[B].Seen := True;
      If HdBoot And (Not IfsVols[2].Mounted) And (Blks[B].Kind = BlkAta) And (Blks[B].Start = BootPartLba) And
         ((BootDisk < 0) Or (Blks[B].Disk = BootDisk)) Then D := 2
      Else D := FreeLetter;
      If D <= 25 Then MountBlk(B, D, False, '');
    End;
End;

{ Lettre de la partition qui commence au secteur Start du disque Dk (-1) }
Function PartLetter(Dk, Start : LongInt) : LongInt;
Var D : LongInt;
Begin
  PartLetter := -1;
  For D := 2 To 25 Do
    If IfsVols[D].Mounted Then
      If (IfsVols[D].Blk >= 0) And Not IfsVols[D].Remote Then
        If (Blks[IfsVols[D].Blk].Kind = BlkAta) And (Blks[IfsVols[D].Blk].Disk = Dk) And
           (Blks[IfsVols[D].Blk].Start = Start) Then PartLetter := D;
End;

{ Peripherique bloc de la partition (cree au besoin) }
Function PartBlk(Dk, Start, Count : LongInt) : LongInt;
Var B, K : LongInt;
Begin
  PartBlk := -1;
  For B := 0 To NBlk - 1 Do
    If (Blks[B].Kind = BlkAta) And (Blks[B].Disk = Dk) And (Blks[B].Start = Start) Then
    Begin
      Blks[B].Count := Count;
      PartBlk := B;
      Exit;
    End;
  B := NewBlk;
  If B < 0 Then
  Begin
    { reprendre une entree liberee (partition demontee) }
    For K := NBlk - 1 DownTo 0 Do
      If Blks[K].Kind = 0 Then B := K;
    If B < 0 Then Exit;
  End;
  Blks[B].Used := True;
  Blks[B].Kind := BlkAta; Blks[B].Base := Disks[Dk].Base; Blks[B].Ctrl := Disks[Dk].Ctrl;
  Blks[B].Slave := Disks[Dk].Slave; Blks[B].Start := Start; Blks[B].Count := Count;
  Blks[B].PType := 7; Blks[B].Disk := Dk; Blks[B].Seen := True; Blks[B].Mem := 0;
  PartBlk := B;
End;

{ Demonter l'unite D (vidage des tampons du pilote) }
Procedure Unmount(D : LongInt);
Var V : LongInt;
Begin
  If Not IfsVols[D].Mounted Then Exit;
  IfsArg[0] := D; IfsArg[1] := 0;
  IfsCall(Ifss[IfsVols[D].Ifs].FFlush, 2);
  V := LongInt(@IfsVols[D].Vpfsi);
  IfsArgs4(2, V, LongInt(@IfsVols[D].Vpfsd), D);
  IfsArg[4] := 0;
  IfsCall(Ifss[IfsVols[D].Ifs].FMount, 5);
  IfsVols[D].Mounted := False;
End;

{ Vider les tampons de tous les volumes }
Procedure FlushAllVolumes;
Var D : LongInt;
Begin
  For D := 2 To 25 Do
    If IfsVols[D].Mounted Then
    Begin
      IfsArg[0] := D; IfsArg[1] := 0;
      IfsCall(Ifss[IfsVols[D].Ifs].FFlush, 2);
    End;
  { cache des disques ATA (vidage differe) }
  HdFlushAll;
End;

{ ---- unites distantes (DosFSAttach) : un FSD distant (SMB.IFS) les
  attache par FS_ATTACH ; le pilote est charge a la demande (C:\nom.IFS) ---- }

{ pilote IFS de nom Fsd (FS_NAME), charge au besoin ; -1 s'il n'y en a pas }
Function IfsByName(Fsd : String) : LongInt;
Var I : LongInt;
Begin
  IfsByName := -1;
  Fsd := UpStr(Fsd);
  For I := 0 To NIfs - 1 Do
    If UpStr(Ifss[I].Name) = Fsd Then
    Begin
      IfsByName := I;
      Exit;
    End;
  If (Fsd = '') Or (Length(Fsd) > 8) Then Exit;
  LoadIfs('C:\' + Fsd + '.IFS');
  For I := 0 To NIfs - 1 Do
    If UpStr(Ifss[I].Name) = Fsd Then IfsByName := I;
End;

{ attacher l'unite D (3 = D: ... 25 = Z:) au FSD : P = (nom du FSD ASCIIZ,
  donnees, taille des donnees) ; 0 ou code d'erreur d'OS/2 }
Function NetAttach(D, P : LongInt) : LongInt;
Var I, R, A, K, Len : LongInt; Dev : Array[0..3] Of Byte; S : String;
Begin
  NetAttach := 87;                              { ERROR_INVALID_PARAMETER }
  If (P = 0) Or (D < 3) Or (D > 25) Then Exit;
  NetAttach := 85;                              { ERROR_ALREADY_ASSIGNED }
  If IfsVols[D].Mounted Or (D = CdLetter) Then Exit;
  If (D = 2) Or (FdOk And (D = 0)) Then Exit;
  I := IfsByName(PStr(MemL[0:P]));
  NetAttach := 124;                             { ERROR_INVALID_LEVEL : pas de FSD }
  If (I < 0) Or (Ifss[I].FAttach = 0) Then Exit;
  Dev[0] := 65 + D; Dev[1] := Ord(':'); Dev[2] := 0;
  FillMem(LongInt(@IfsVols[D].Vpfsd), 64, 0);
  FillMem(LongInt(@IfsVols[D].Vpfsi), 44, 0);
  Len := MemL[0:P + 8];
  IfsArgs4(0, LongInt(@Dev), LongInt(@IfsVols[D].Vpfsd), 0);
  IfsArg[4] := MemL[0:P + 4]; IfsArg[5] := LongInt(@Len);
  R := IfsCall(Ifss[I].FAttach, 6);
  NetAttach := R;
  If R <> 0 Then Exit;
  IfsVols[D].Mounted := True;
  IfsVols[D].Remote := True;
  IfsVols[D].Blk := -1;
  IfsVols[D].Ifs := I;
  { nom du volume : le nom du partage (\\serveur\partage) }
  S := PStr(MemL[0:P + 4]);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  S := UpStr(Copy(S, K + 1, 11));
  A := LongInt(@IfsVols[D].Vpfsi);
  PutPStr(A + 24, S, 12);
  KLog('Unite ' + Chr(65 + D) + ': ' + PStr(MemL[0:P + 4]) + ' (' + Ifss[I].Name + ')');
End;

Function NetDetach(D : LongInt) : LongInt;
Var Dev : Array[0..3] Of Byte; Len : LongInt;
Begin
  NetDetach := 15;                              { ERROR_INVALID_DRIVE }
  If (D < 0) Or (D > 25) Then Exit;
  If Not (IfsVols[D].Mounted And IfsVols[D].Remote) Then Exit;
  Dev[0] := 65 + D; Dev[1] := Ord(':'); Dev[2] := 0;
  Len := 0;
  IfsArgs4(1, LongInt(@Dev), LongInt(@IfsVols[D].Vpfsd), 0);
  IfsArg[4] := 0; IfsArg[5] := LongInt(@Len);
  NetDetach := IfsCall(Ifss[IfsVols[D].Ifs].FAttach, 6);
  IfsVols[D].Mounted := False;
  IfsVols[D].Remote := False;
End;

{ unite D : P = (tampon, taille) <- nom du FSD ASCIIZ puis donnees de
  FS_ATTACH (unite distante) ; rend 0, 1 si l'unite est locale, ou le code
  d'erreur }
Function NetQuery(D, P : LongInt) : LongInt;
Var Dev : Array[0..3] Of Byte; Len, B, Cb, K : LongInt; N : String;
Begin
  NetQuery := 15;
  If (D < 0) Or (D > 25) Or (P = 0) Then Exit;
  If Not IfsVols[D].Mounted Then Exit;
  B := MemL[0:P]; Cb := MemL[0:P + 4];
  N := Ifss[IfsVols[D].Ifs].Name;
  NetQuery := 111;                              { ERROR_BUFFER_OVERFLOW }
  If Cb < Length(N) + 2 Then Exit;
  PutPStr(B, N, Cb);
  If Not IfsVols[D].Remote Then
  Begin
    Mem[0:B + Length(N) + 1] := 0;
    NetQuery := 1;
    Exit;
  End;
  K := Length(N) + 1;
  Len := Cb - K;
  Dev[0] := 65 + D; Dev[1] := Ord(':'); Dev[2] := 0;
  IfsArgs4(2, LongInt(@Dev), LongInt(@IfsVols[D].Vpfsd), 0);
  IfsArg[4] := B + K; IfsArg[5] := LongInt(@Len);
  NetQuery := IfsCall(Ifss[IfsVols[D].Ifs].FAttach, 6);
End;

{ ==================================================================== }
{ Mise hors tension par l'ACPI (etat S5)                                }
{ ==================================================================== }
{ Comme un PC qui s'eteint a la fin de l'arret : la table RSDP (zone
  EBDA ou E0000h-FFFFFh, "RSD PTR "), la RSDT (ou la XSDT), la FADT
  ("FACP" : registres PM1a_CNT et PM1b_CNT, SMI_CMD et ACPI_ENABLE, DSDT)
  puis l'objet \_S5_ de la DSDT (paquet : SLP_TYPa, SLP_TYPb). On ecrit
  SLP_TYP Shl 10 Or SLP_EN (2000h) dans PM1a_CNT (et PM1b_CNT) : VirtualBox,
  VMware, QEMU et les PC reels coupent alors l'alimentation. Les 4 Go sont
  projetes a l'identique : les tables se lisent directement. }

Function AcpiSum(A, N : LongInt) : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 0 To N - 1 Do S := S + Mem[0:A + I];
  AcpiSum := S And 255;
End;

Function AcpiSig(A : LongInt; S : String) : Boolean;
Var I : LongInt;
Begin
  AcpiSig := False;
  For I := 1 To Length(S) Do
    If Mem[0:A + I - 1] <> Ord(S[I]) Then Exit;
  AcpiSig := True;
End;

Function AcpiRsdp : LongInt;
Var A, E : LongInt;
Begin
  AcpiRsdp := 0;
  E := MemW[0:$40E] Shl 4;
  If (E >= $80000) And (E < $A0000) Then
  Begin
    A := E;
    While A < E + 1024 Do
    Begin
      If AcpiSig(A, 'RSD PTR ') And (AcpiSum(A, 20) = 0) Then
      Begin
        AcpiRsdp := A;
        Exit;
      End;
      A := A + 16;
    End;
  End;
  A := $E0000;
  While A < $100000 Do
  Begin
    If AcpiSig(A, 'RSD PTR ') And (AcpiSum(A, 20) = 0) Then
    Begin
      AcpiRsdp := A;
      Exit;
    End;
    A := A + 16;
  End;
End;

{ table de signature Sig dans la RSDT (entrees de 4 octets) ou la XSDT
  (entrees de 8 octets, partie basse seulement) }
Function AcpiTable(Sig : String) : LongInt;
Var R, T, N, I, Step, A : LongInt;
Begin
  AcpiTable := 0;
  R := AcpiRsdp;
  If R = 0 Then Exit;
  T := MemL[0:R + 16]; Step := 4;
  If (T = 0) And (Mem[0:R + 15] >= 2) Then
  Begin
    T := MemL[0:R + 24]; Step := 8;
  End;
  If (T = 0) Or (T >= $FFFF0000) Then Exit;
  If Not (AcpiSig(T, 'RSDT') Or AcpiSig(T, 'XSDT')) Then Exit;
  N := (MemL[0:T + 4] - 36) Div Step;
  If (N < 0) Or (N > 256) Then Exit;
  For I := 0 To N - 1 Do
  Begin
    A := MemL[0:T + 36 + I * Step];
    If (A <> 0) And (A < $FFFF0000) Then
      If AcpiSig(A, Sig) Then
      Begin
        AcpiTable := A;
        Exit;
      End;
  End;
End;

{ entier AML a l'adresse P (Zero, One, Ones, BytePrefix, WordPrefix,
  DWordPrefix) ; P avance }
Function AcpiAmlInt(Var P : LongInt) : LongInt;
Var B : LongInt;
Begin
  B := Mem[0:P];
  Case B Of
    $00 : Begin AcpiAmlInt := 0; Inc(P); End;
    $01 : Begin AcpiAmlInt := 1; Inc(P); End;
    $FF : Begin AcpiAmlInt := 255; Inc(P); End;
    $0A : Begin AcpiAmlInt := Mem[0:P + 1]; P := P + 2; End;
    $0B : Begin AcpiAmlInt := MemW[0:P + 1]; P := P + 3; End;
    $0C : Begin AcpiAmlInt := MemL[0:P + 1]; P := P + 5; End;
  Else
    Begin AcpiAmlInt := B; Inc(P); End;
  End;
End;

{ SLP_TYPa et SLP_TYPb de \_S5_ ; faux si la DSDT n'en a pas }
Function AcpiS5(Dsdt : LongInt; Var TypA, TypB : LongInt) : Boolean;
Var A, E, P, Lead : LongInt;
Begin
  AcpiS5 := False;
  If (Dsdt = 0) Or Not AcpiSig(Dsdt, 'DSDT') Then Exit;
  E := Dsdt + MemL[0:Dsdt + 4] - 8;
  A := Dsdt + 36;
  While A < E Do
  Begin
    If AcpiSig(A, '_S5_') And ((Mem[0:A - 1] = $08) Or ((Mem[0:A - 1] = $5C) And (Mem[0:A - 2] = $08))) And
       (Mem[0:A + 4] = $12) Then
    Begin
      P := A + 5;
      Lead := Mem[0:P];
      P := P + 1 + (Lead Shr 6);        { longueur du paquet (1 a 4 octets) }
      Inc(P);                            { nombre d'elements }
      TypA := AcpiAmlInt(P) And 7;
      TypB := AcpiAmlInt(P) And 7;
      AcpiS5 := True;
      Exit;
    End;
    Inc(A);
  End;
End;

Procedure AcpiWait(N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While K < N Do Inc(K);
End;

{ mettre l'ordinateur hors tension ; ne revient que si c'est impossible }
Procedure PowerOff;
Var Fadt, Dsdt, Pm1a, Pm1b, Smi, En, TypA, TypB, K : LongInt;
Begin
  FlushAllVolumes;
  SerialFlushSync;
  Fadt := AcpiTable('FACP');
  If Fadt <> 0 Then
  Begin
    Dsdt := MemL[0:Fadt + 40];
    Smi := MemL[0:Fadt + 48]; En := Mem[0:Fadt + 52];
    Pm1a := MemL[0:Fadt + 64]; Pm1b := MemL[0:Fadt + 68];
    If (Pm1a > 0) And (Pm1a < $10000) And AcpiS5(Dsdt, TypA, TypB) Then
    Begin
      asm
        cli
      end;
      { mode ACPI (SCI_EN) s'il n'est pas deja actif }
      If ((PortW[Pm1a] And 1) = 0) And (Smi > 0) And (Smi < $10000) And (En <> 0) Then
      Begin
        Port[Smi] := En;
        K := 0;
        While ((PortW[Pm1a] And 1) = 0) And (K < 300) Do
        Begin
          AcpiWait(100000);
          Inc(K);
        End;
      End;
      PortW[Pm1a] := (TypA Shl 10) Or $2000;
      If (Pm1b > 0) And (Pm1b < $10000) Then PortW[Pm1b] := (TypB Shl 10) Or $2000;
      AcpiWait(50000000);
    End;
  End;
  { machines connues, sans tables lisibles : QEMU, Bochs, VirtualBox }
  PortW[$604] := $2000;
  PortW[$B004] := $2000;
  PortW[$4004] := $3400;
  AcpiWait(10000000);
  asm
    sti
  end;
End;

{ KrnDiskCtl(op, p1, p2) : disques durs (INSTALL.EXE, DOSCALLS.DLL)
    0 nombre de disques durs IDE
    1 description du disque p1 dans p2 : secteurs, ports, esclave (0/1),
      modele ASCIIZ (41 octets en +12) ; rend 1 s'il existe
    2 lire, 3 ecrire des secteurs du disque p1 : p2 = LBA, nombre, adresse
      (rend 0, ou le code d'erreur)
    4 lettre (2 = C:) de la partition du disque p1 qui commence au
      secteur p2 (-1 : non montee)
    5 formater (HPFS) la partition du disque p1 : p2 = debut, nombre de
      secteurs, nom de volume ASCIIZ (ou 0), lettre en retour (+12) ; la
      partition est montee (rend 0, ou le code d'erreur)
   11 comme 5, avec en +16 le systeme de fichiers ASCIIZ ('HPFS', 'NTFS' :
      FS_NAME d'un pilote IFS charge ; 124 s'il n'y en a pas)
    6 demonter la partition du disque p1 qui commence au secteur p2
   12 lettre du CD-ROM (2 = C: au demarrage du CD-ROM ; -1 aucune)
   13 attacher l'unite p1 (3 = D:) a un FSD distant : p2 = (nom du FSD,
      donnees de FS_ATTACH, taille) (DosFSAttach)
   14 detacher l'unite distante p1
   15 nom du FSD et donnees de l'unite p1 : p2 = (tampon, taille) ; rend 1
      pour une unite locale (DosQueryFSAttach)
    7 monter la partition du disque p1 : p2 = debut, nombre, lettre en
      retour (+8) ; rend 0 si un pilote IFS la reconnait
    8 vider les tampons de tous les volumes
    9 redemarrer l'ordinateur (apres vidage)
   16 mettre l'ordinateur hors tension (apres vidage ; ACPI, etat S5) ;
      rend 1 si l'alimentation n'a pas pu etre coupee
   10 demarrage : rend 1 si le systeme a demarre d'un disque dur (p2 :
      debut de la partition d'amorcage)
   20 disquette A: (FORMAT, Formatage, Copie de disque) : p1 operation
      (0 type du lecteur d'apres le CMOS, 1 lire, 2 ecrire des secteurs,
      3 formater une piste, 4 relire la disquette au prochain acces) ;
      p2 = [secteur ou cylindre, nombre ou face, adresse ou octet de
      remplissage, secteurs par piste, faces, debit]
   21 monter la partition du disque p1 sur une lettre choisie : p2 =
      debut, nombre, lettre voulue (2 = C:...) puis lettre obtenue (+8) ;
      une autre lettre libre si elle est prise (Formatage, Copie de disque)
   22 formater l'unite montee p1 (3 = D:...) par un pilote IFS : p2 =
      systeme de fichiers ASCIIZ ('HPFS', 'FAT32', 'NTFS' ; 0 : celui de
      l'unite), nom de volume ASCIIZ (ou 0) ; l'unite reste montee sur la
      meme lettre (FORMAT, disque virtuel)
   23 lecteurs ATAPI (graveurs de CD/DVD) : p1 = -1 rend 4D4D4300h + leur
      nombre ; p1 = lecteur : p2 = [bus (1 IDE, 2 AHCI), port, esclave,
      1 si c'est le lecteur de CD-ROM du noyau] (Graveur CD/DVD)
   24 commande ATAPI (MMC) au lecteur p1 : p2 = [paquet de 12 octets, sens
      (0 aucun, 1 lecture, 2 ecriture), tampon, longueur (64 Ko au plus),
      sense (18 octets), delai en ms, octets transferes] ; rend 0, 1 (CHECK
      CONDITION), 2 (delai), 15 ou 87 }
Function KrnDiskCtl(Op, P1, P2 : LongInt) : LongInt;
Var R, B, D, N, Done, K : LongInt;
Begin
  KrnDiskCtl := 0;
  Case Op Of
    0 : KrnDiskCtl := NDisk;
    1 : If (P1 >= 0) And (P1 < NDisk) And (P2 <> 0) Then
        Begin
          MemL[0:P2] := Disks[P1].Sectors; MemL[0:P2 + 4] := Disks[P1].Base;
          MemL[0:P2 + 8] := Ord(Disks[P1].Slave);
          PutPStr(P2 + 12, Disks[P1].Model, 41);
          KrnDiskCtl := 1;
        End;
    2, 3 :
        If (P1 < 0) Or (P1 >= NDisk) Or (P2 = 0) Then KrnDiskCtl := 15
        Else
        Begin
          N := MemL[0:P2 + 4];
          If (MemL[0:P2] < 0) Or (N < 0) Or (MemL[0:P2] + N > Disks[P1].Sectors) Then KrnDiskCtl := 27
          Else
          Begin
            R := 0; Done := 0;
            While (R = 0) And (Done < N) Do
            Begin
              K := N - Done;
              If K > 128 Then K := 128;
              If Not HdIOx(Disks[P1].Base, Disks[P1].Ctrl, Disks[P1].Slave, MemL[0:P2] + Done, K,
                           MemL[0:P2 + 8] + Done * 512, Op = 3) Then
              Begin
                If Op = 3 Then R := 29 Else R := 30;
              End
              Else Done := Done + K;
            End;
            AtaSelect;
            KrnDiskCtl := R;
          End;
        End;
    4 : KrnDiskCtl := PartLetter(P1, P2);
    5, 11 : If (P1 < 0) Or (P1 >= NDisk) Or (P2 = 0) Or (NIfs = 0) Then KrnDiskCtl := 15
        Else
        Begin
          D := PartLetter(P1, MemL[0:P2]);
          If D = 2 Then KrnDiskCtl := 5
          Else
          Begin
            If D >= 0 Then Unmount(D) Else D := FreeLetter;
            B := PartBlk(P1, MemL[0:P2], MemL[0:P2 + 4]);
            FmtIfs := -1;
            If (Op = 11) And (MemL[0:P2 + 16] <> 0) Then
            Begin
              { systeme de fichiers demande : FS_NAME du pilote (HPFS, NTFS) }
              For K := NIfs - 1 DownTo 0 Do
                If UpStr(Ifss[K].Name) = UpStr(PStr(MemL[0:P2 + 16])) Then FmtIfs := K;
              If FmtIfs < 0 Then B := -2;
            End;
            If B = -2 Then KrnDiskCtl := 124
            Else If (B < 0) Or (D > 25) Then KrnDiskCtl := 8
            Else If MountBlk(B, D, True, PStr(MemL[0:P2 + 8])) Then MemL[0:P2 + 12] := D
            Else KrnDiskCtl := 31;
            FmtIfs := -1;
          End;
        End;
    6 : Begin
          D := PartLetter(P1, P2);
          If D = 2 Then KrnDiskCtl := 5
          Else If D > 2 Then
          Begin
            Unmount(D);
            B := IfsVols[D].Blk;
            If (B >= 0) And (B < NBlk) Then Blks[B].Kind := 0;
          End;
        End;
    7 : If (P1 < 0) Or (P1 >= NDisk) Or (P2 = 0) Or (NIfs = 0) Then KrnDiskCtl := 15
        Else
        Begin
          D := PartLetter(P1, MemL[0:P2]);
          If D < 0 Then
          Begin
            D := FreeLetter;
            B := PartBlk(P1, MemL[0:P2], MemL[0:P2 + 4]);
            If (B < 0) Or (D > 25) Then KrnDiskCtl := 8
            Else If Not MountBlk(B, D, False, '') Then KrnDiskCtl := 31;
          End;
          If PartLetter(P1, MemL[0:P2]) >= 0 Then MemL[0:P2 + 8] := PartLetter(P1, MemL[0:P2]);
        End;
    8 : FlushAllVolumes;
    9 : Begin
          FlushAllVolumes;
          SerialFlushSync;
          asm
            cli
          end;
          K := 0;
          While ((Port[$64] And 2) <> 0) And (K < 100000) Do Inc(K);
          Port[$64] := $FE;
          K := 0;
          While K < 10000000 Do Inc(K);
          { remise a zero par le processeur : IDT vide puis interruption }
          asm
            push 0
            push 0
            lidt [esp]
            int 3
          end;
        End;
   10 : Begin
          If P2 <> 0 Then MemL[0:P2] := BootPartLba;
          KrnDiskCtl := Ord(HdBoot);
        End;
   12 : If HdBoot Then KrnDiskCtl := CdLetter Else KrnDiskCtl := 2;   { lettre du CD-ROM }
   13 : KrnDiskCtl := NetAttach(P1, P2);
   14 : KrnDiskCtl := NetDetach(P1);
   15 : KrnDiskCtl := NetQuery(P1, P2);
   16 : Begin
          PowerOff;
          KrnDiskCtl := 1;
        End;
   { 17 a 19 : verification des volumes (CHKDSK, SCANDISK) par lettre d'unite
     P1 (0 = A:, 2 = C:...) ; seules les unites locales montees par un FSD
     (HPFS, NTFS, FAT32) sont acceptees, sinon erreur 15 (unite invalide).
     17 : description de l'unite dans P2^ (48 octets) : +0 genre du
          peripherique bloc (1 ATA, 2 disque virtuel), +4 premier secteur sur
          le disque, +8 nombre de secteurs, +12 lettre, +16 nom du FSD (ASCIIZ) }
   17 : If (P1 < 2) Or (P1 > 25) Or (P2 = 0) Or Not IfsVols[P1].Mounted Or IfsVols[P1].Remote Or
           (IfsVols[P1].Blk < 0) Or (IfsVols[P1].Blk >= NBlk) Then KrnDiskCtl := 15
        Else
        Begin
          B := IfsVols[P1].Blk;
          FillMem(P2, 48, 0);
          MemL[0:P2] := Blks[B].Kind;
          MemL[0:P2 + 4] := Blks[B].Start;
          MemL[0:P2 + 8] := Blks[B].Count;
          MemL[0:P2 + 12] := P1;
          PutPStr(P2 + 16, Ifss[IfsVols[P1].Ifs].Name, 16);
          MemL[0:P2 + 32] := Blks[B].Disk;            { disque (KrnDiskCtl 1 a 3), -1 : disque virtuel }
          MemL[0:P2 + 36] := Blks[B].PType;
        End;
   { 18 : lecture brute de secteurs du volume, P2 = [secteur relatif au
          volume, nombre, adresse] ; les tampons des FSD sont d'abord ecrits
          (operation 8) par l'appelant. Lecture seule : les corrections passent
          par le FSD (operation 19). }
   18 : If (P1 < 2) Or (P1 > 25) Or (P2 = 0) Or Not IfsVols[P1].Mounted Or IfsVols[P1].Remote Then
          KrnDiskCtl := 15
        Else If (MemL[0:P2 + 8] = 0) Or (MemL[0:P2 + 4] <= 0) Then KrnDiskCtl := 87
        Else KrnDiskCtl := BlkIO(IfsVols[P1].Blk, 0, MemL[0:P2], MemL[0:P2 + 4], MemL[0:P2 + 8]);
   { 19 : FS_FSCTL du FSD de l'unite (comme DosFSCtl, methode 2), P2 =
          [fonction, adresse des parametres, longueur, adresse des donnees,
          longueur, longueur rendue]. Fonctions 8001h (verifier, option bit 0 :
          corriger), 8002h (etat du volume), 8003h et 8004h (ecriture
          differee de HPFS : commande CACHE) : le premier double mot des
          parametres est la lettre de l'unite (0 = A:). Le formatage (8000h)
          reste reserve aux operations 5 et 11. }
   19 : If (P1 < 2) Or (P1 > 25) Or (P2 = 0) Or Not IfsVols[P1].Mounted Or IfsVols[P1].Remote Then
          KrnDiskCtl := 15
        Else If (MemL[0:P2] < $8001) Or (MemL[0:P2] > $8004) Or (MemL[0:P2 + 4] = 0) Or
                (MemL[0:P2 + 8] < 4) Then
          KrnDiskCtl := 1                                   { fonction invalide }
        Else If Ifss[IfsVols[P1].Ifs].FFsCtl = 0 Then KrnDiskCtl := 50  { non pris en charge }
        Else
        Begin
          MemL[0:MemL[0:P2 + 4]] := P1;
          IfsCnt := MemL[0:P2 + 16];
          IfsArgs4(0, 3, MemL[0:P2], MemL[0:P2 + 4]);
          IfsArgs8(MemL[0:P2 + 8], 0, MemL[0:P2 + 12], MemL[0:P2 + 16]);
          IfsArg[8] := LongInt(@IfsCnt);
          KrnDiskCtl := IfsCall(Ifss[IfsVols[P1].Ifs].FFsCtl, 9);
          MemL[0:P2 + 20] := IfsCnt;
        End;
   20 : KrnDiskCtl := FdDirect(P1, P2);
   23 : KrnDiskCtl := MmcInfo(P1, P2);
   24 : KrnDiskCtl := MmcPass(P1, P2);
   21 : If (P1 < 0) Or (P1 >= NDisk) Or (P2 = 0) Or (NIfs = 0) Then KrnDiskCtl := 15
        Else
        Begin
          D := PartLetter(P1, MemL[0:P2]);
          If D < 0 Then
          Begin
            D := MemL[0:P2 + 8];
            If (D < 3) Or (D > 25) Or IfsVols[D].Mounted Or (D = CdLetter) Then D := FreeLetter;
            B := PartBlk(P1, MemL[0:P2], MemL[0:P2 + 4]);
            If (B < 0) Or (D > 25) Then KrnDiskCtl := 8
            Else If Not MountBlk(B, D, False, '') Then KrnDiskCtl := 31;
          End;
          MemL[0:P2 + 8] := PartLetter(P1, MemL[0:P2]);
        End;
   22 : If (P1 < 3) Or (P1 > 25) Or Not IfsVols[P1].Mounted Or IfsVols[P1].Remote Or
           (IfsVols[P1].Blk < 0) Or (IfsVols[P1].Blk >= NBlk) Or (NIfs = 0) Then KrnDiskCtl := 15
        Else
        Begin
          B := IfsVols[P1].Blk;
          FmtIfs := IfsVols[P1].Ifs;
          If (P2 <> 0) And (MemL[0:P2] <> 0) Then
          Begin
            FmtIfs := -2;
            For K := NIfs - 1 DownTo 0 Do
              If UpStr(Ifss[K].Name) = UpStr(PStr(MemL[0:P2])) Then FmtIfs := K;
          End;
          If FmtIfs = -2 Then KrnDiskCtl := 124
          Else
          Begin
            Unmount(P1);
            If (P2 <> 0) And (MemL[0:P2 + 4] <> 0) Then R := Ord(MountBlk(B, P1, True, PStr(MemL[0:P2 + 4])))
            Else R := Ord(MountBlk(B, P1, True, ''));
            If R = 0 Then
            Begin
              KrnDiskCtl := 31;
              FmtIfs := -1;
              MountBlk(B, P1, False, '');
            End;
          End;
          FmtIfs := -1;
        End;
  End;
End;

{ SetEnvironmentVariableA(nom, valeur) : environnement du systeme (les
  programmes lances ensuite le recoivent) ; valeur 0 ou vide : supprimer }
Function SetEnvironmentVariableA(PName, PValue : LongInt) : LongInt;
Begin
  SetEnvironmentVariableA := 0;
  If PName = 0 Then Exit;
  If PValue = 0 Then EnvSet(PStr(PName), '') Else EnvSet(PStr(PName), PStr(PValue));
  SetEnvironmentVariableA := 1;
End;

{ VDM-DEBUT }
{ ==================================================================== }
{ Partie 13b - Machine virtuelle DOS (VDM, mode virtuel 8086)          }
{ ==================================================================== }
{ Comme OS/2 2.0, OS/2-0 execute les programmes MS-DOS (.COM, et .EXE
  sans en-tete PE ni NE) dans une machine virtuelle DOS : une tache du
  noyau execute leur code en mode virtuel 8086. Le moniteur, le BIOS, le
  DOS, la souris, XMS, EMS et le serveur DPMI viennent de la machine
  virtuelle de Pasdows 95 (projet gladir/Pasdows95, VMM32.PAS, partie
  17), adaptes au noyau d'OS/2-0 :

  - la machine occupe une session plein ecran (celle du programme qui la
    lance, ou une session "DOS plein ecran" du bureau) ; son premier
    megaoctet est projete par la table de pages de cette session
    (entree 0 du repertoire de pages, qui change avec la session) : 0 a
    9FFFFh, B0000h a B7FFFh et C0000h a FFFFFh sont la memoire de la
    machine, A0000h a AFFFFh et B8000h a BFFFFh l'ecran de la session
    (la carte VGA au premier plan, le tampon de la session sinon). Dans
    la tache de la machine, l'adresse lineaire 0 est donc l'adresse 0
    de la machine (VmRam = 0) ;
  - au premier plan, un programme en mode graphique utilise directement
    la carte VGA (modes et services graphiques du vrai BIOS, ports de la
    carte), comme les sessions DOS plein ecran d'OS/2 ; a l'arriere-plan
    il est suspendu, et son ecran (mode, plans, palette) est sauve puis
    rendu a son retour ;
  - le clavier (codes de balayage) et la souris PS/2 de la session au
    premier plan sont envoyes a la machine ;
  - les fichiers sont ceux du noyau (CD-ROM, disque virtuel, volumes
    HPFS) ;
  - les interruptions de la machine passent par la TSS (pile de l'anneau
    0 de sa tache) et la LDT (selecteurs des clients DPMI). }

Const
  LdtMax = 2048;
  INVALID_HANDLE = -1;
  VmMaxBlk = 256;

Var
  Ldt : Array[0..LdtMax * 2 - 1] Of LongInt;
  LdtUsed : Array[0..LdtMax - 1] Of Boolean;
  GOwner : Array[0..LdtMax - 1] Of LongInt;
  VmHeapOwn : LongInt;
  { blocs de la machine : adresse et genre (1 tas du noyau, 2 memoire
    physique) ; rendus a la fin de la machine }
  VmBlkA, VmBlkK : Array[0..VmMaxBlk - 1] Of LongInt;
  VmFontBuf : LongInt;        { police 8x16 de la carte VGA (4096 octets) }
  VmCwdBuf : Array[0..259] Of Byte;

{ ------------------------------------------------------------------ }
{ TSS et LDT                                                         }
{ ------------------------------------------------------------------ }

Procedure InitTss;
Var B, I : LongInt;
Begin
  { TSS : pile de l'anneau 0 (SS0 = 10h), pas de table d'E/S }
  FillMem(LongInt(@Tss), 128, 0);
  TssBase := LongInt(@Tss);
  Tss[2] := $10;
  Tss[25] := 104 Shl 16;
  B := TssBase;
  Gdt[10] := 103 Or ((B And $FFFF) Shl 16);
  Gdt[11] := ((B Shr 16) And $FF) Or $8900 Or (B And LongInt($FF000000));
  B := LongInt(@Ldt);
  Gdt[12] := ((LdtMax * 8 - 1) And $FFFF) Or ((B And $FFFF) Shl 16);
  Gdt[13] := ((B Shr 16) And $FF) Or $8200 Or (B And LongInt($FF000000));
  For I := 0 To LdtMax - 1 Do
  Begin
    LdtUsed[I] := False;
    Ldt[I * 2] := 0; Ldt[I * 2 + 1] := 0;
  End;
  LdtUsed[0] := True;
  asm
    mov ax,28h
    ltr ax
    mov ax,30h
    lldt ax
  end;
  For I := 0 To MaxTasks - 1 Do TkEsp0[I] := 0;
  VmOn := False; VmTask := -1; VmSess := -1; VmPid := -1;
  VmHeapOwn := 0;
  For I := 0 To VmMaxBlk - 1 Do VmBlkA[I] := 0;
End;

{ Acc : $FA code 16 bits, $F2 donnees 16 bits (anneau 3) }
Procedure DescSet(I, Base, Limit, Acc : LongInt);
Var G : LongInt;
Begin
  G := 0;
  If Limit > $FFFFF Then
  Begin
    Limit := Limit Shr 12;
    G := $800000;
  End;
  Ldt[I * 2] := (Limit And $FFFF) Or ((Base And $FFFF) Shl 16);
  Ldt[I * 2 + 1] := ((Base Shr 16) And $FF) Or (Acc Shl 8) Or
                    (Limit And $F0000) Or G Or (Base And LongInt($FF000000));
End;

Function SelBase(Sel : LongInt) : LongInt;
Var I : LongInt;
Begin
  SelBase := 0;
  If (Sel And $FFF8) = $40 Then SelBase := $400;
  If (Sel And 4) = 0 Then Exit;
  I := (Sel Shr 3) And $1FFF;
  If I >= LdtMax Then Exit;
  SelBase := ((Ldt[I * 2] Shr 16) And $FFFF) Or
             ((Ldt[I * 2 + 1] And $FF) Shl 16) Or
             (Ldt[I * 2 + 1] And LongInt($FF000000));
End;

Function SelLimit(Sel : LongInt) : LongInt;
Var I, L : LongInt;
Begin
  SelLimit := 0;
  If (Sel And 4) = 0 Then Exit;
  I := (Sel Shr 3) And $1FFF;
  If I >= LdtMax Then Exit;
  L := (Ldt[I * 2] And $FFFF) Or (Ldt[I * 2 + 1] And $F0000);
  If (Ldt[I * 2 + 1] And $800000) <> 0 Then L := (L Shl 12) Or $FFF;
  SelLimit := L;
End;

Function SelValid(Sel : LongInt) : Boolean;
Var I : LongInt;
Begin
  I := (Sel Shr 3) And $1FFF;
  SelValid := ((Sel And 4) <> 0) And (I > 0) And (I < LdtMax) And
              LdtUsed[I];
End;

{ N selecteurs consecutifs ; selecteur du premier ou 0 }
Function SelAlloc(N : LongInt) : LongInt;
Var I, K, Run : LongInt;
Begin
  SelAlloc := 0;
  Run := 0;
  For I := 1 To LdtMax - 1 Do
  Begin
    If LdtUsed[I] Then Run := 0 Else Inc(Run);
    If Run = N Then
    Begin
      For K := I - N + 1 To I Do
      Begin
        LdtUsed[K] := True;
        GOwner[K] := VmHeapOwn;
        Ldt[K * 2] := 0; Ldt[K * 2 + 1] := 0;
      End;
      SelAlloc := ((I - N + 1) Shl 3) Or 7;
      Exit;
    End;
  End;
  VmLog('DOS : LDT pleine');
End;

Procedure SelFree(Sel, N : LongInt);
Var I, K : LongInt;
Begin
  I := (Sel Shr 3) And $1FFF;
  For K := I To I + N - 1 Do
    If (K > 0) And (K < LdtMax) Then
    Begin
      LdtUsed[K] := False;
      Ldt[K * 2] := 0; Ldt[K * 2 + 1] := 0;
    End;
End;

{ ------------------------------------------------------------------ }
{ Liaisons avec le noyau d'OS/2-0                                    }
{ ------------------------------------------------------------------ }

{ journal de la machine : port serie seulement (l'ecran est celui du
  programme DOS) }
Procedure VmLog(S : String);
Var I : LongInt;
Begin
  If Not SerialOk Then Exit;
  For I := 1 To Length(S) Do SerialPut(S[I]);
  SerialPut(#13); SerialPut(#10);
End;

Function Min(A, B : LongInt) : LongInt;
Begin
  If A < B Then Min := A Else Min := B;
End;

Function Max(A, B : LongInt) : LongInt;
Begin
  If A > B Then Max := A Else Max := B;
End;

Function UpCh(C : LongInt) : LongInt;
Begin
  If (C >= 97) And (C <= 122) Then C := C - 32;
  UpCh := C;
End;

Function StrLenZ(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If A <> 0 Then
    While Mem[0:A + N] <> 0 Do Inc(N);
  StrLenZ := N;
End;

Function PStrN(A, N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  If N > 255 Then N := 255;
  For I := 0 To N - 1 Do S := S + Chr(Mem[0:A + I]);
  PStrN := S;
End;

Procedure PutB(Var A : LongInt; B : LongInt);
Begin
  Mem[0:A] := B And $FF;
  Inc(A);
End;

Procedure PutD(Var A : LongInt; D : LongInt);
Begin
  MemL[0:A] := D;
  A := A + 4;
End;

{ millisecondes ecoulees (minuterie a 100 Hz) }
Function VmMsNow : LongInt;
Begin
  VmMsNow := Ticks * 10;
End;

{ attendre Ms millisecondes (au moins un top) : les autres taches
  s'executent }
Procedure VmSleep(Ms : LongInt);
Var T : LongInt;
Begin
  T := Ticks + (Ms + 9) Div 10;
  If T <= Ticks Then T := Ticks + 1;
  While Ticks < T Do Idle;
End;

{ blocs de la machine (VmHeapOwn <> 0) : grands blocs en memoire
  physique, petits dans le tas du noyau ; rendus par VmFreeAll }
Function VmKAlloc(N : LongInt) : LongInt;
Var A, K, I : LongInt;
Begin
  If N >= 65536 Then
  Begin
    A := PAlloc(N);
    K := 2;
  End
  Else
  Begin
    A := KAlloc(N);
    K := 1;
  End;
  If (A <> 0) And ((VmHeapOwn <> 0) Or (K = 2)) Then
  Begin
    I := 0;
    While (I < VmMaxBlk) And (VmBlkA[I] <> 0) Do Inc(I);
    If I < VmMaxBlk Then
    Begin
      VmBlkA[I] := A; VmBlkK[I] := K;
    End;
  End;
  VmKAlloc := A;
End;

Procedure VmKFree(A : LongInt);
Var I : LongInt;
Begin
  If A = 0 Then Exit;
  For I := 0 To VmMaxBlk - 1 Do
    If VmBlkA[I] = A Then
    Begin
      If VmBlkK[I] = 2 Then PFree(A) Else KFree(A);
      VmBlkA[I] := 0;
      Exit;
    End;
  KFree(A);
End;

Procedure VmFreeAll;
Var I : LongInt;
Begin
  For I := 0 To VmMaxBlk - 1 Do
    If VmBlkA[I] <> 0 Then
    Begin
      If VmBlkK[I] = 2 Then PFree(VmBlkA[I]) Else KFree(VmBlkA[I]);
      VmBlkA[I] := 0;
    End;
End;

Function VmEnvFind(Name : String; Var Vs : LongInt) : Boolean;
Begin
  Vs := EnvFind(Name);
  VmEnvFind := Vs <> 0;
End;

{ langue (SET LANGUAGE=) : francais, anglais, allemand, italien, espagnol }
Function VmLang : LongInt;
Var A : LongInt; S : String;
Begin
  VmLang := 0;
  A := EnvFind('LANGUAGE');
  If A = 0 Then Exit;
  S := UpStr(Copy(PStr(A), 1, 2));
  If (S = 'EN') Or (S = 'US') Or (S = 'UK') Then VmLang := 1
  Else If (S = 'GR') Or (S = 'DE') Then VmLang := 2
  Else If S = 'IT' Then VmLang := 3
  Else If (S = 'SP') Or (S = 'ES') Then VmLang := 4;
End;

Function VmL(A, B, C, D, E : String) : String;
Begin
  Case VmLang Of
    1 : VmL := B;
    2 : VmL := C;
    3 : VmL := D;
    4 : VmL := E;
  Else
    VmL := A;
  End;
End;

{ repertoire courant du processus de la machine (C: -> C:\) }
Procedure VmSetCwd(S : String);
Begin
  If Length(S) = 2 Then S := S + '\';
  If CurProc >= 0 Then Procs[CurProc].CurDir := S Else KernelDir := S;
End;

{ ouvrir un fichier du noyau (Disp de CreateFile) ; INVALID_HANDLE }
Function KOpenFile(Name : String; Wr : Boolean; Disp : LongInt) : LongInt;
Var Acc, H : LongInt;
Begin
  PutPStr(LongInt(@VmCwdBuf), Name, 256);
  Acc := LongInt($80000000);
  If Wr Then Acc := Acc Or $40000000;
  H := CreateFileA(LongInt(@VmCwdBuf), Acc, KOpenShare, 0, Disp, $80, 0);
  If (H = 0) Or (H = -1) Then H := INVALID_HANDLE;
  KOpenFile := H;
End;

Function KReadFile(H, Buf, N : LongInt; Var Got : LongInt) : Boolean;
Var G : LongInt;
Begin
  G := 0;
  KReadFile := ReadFile(H, Buf, N, LongInt(@G), 0) <> 0;
  Got := G;
End;

Function KWriteFile(H, Buf, N : LongInt) : LongInt;
Var G : LongInt;
Begin
  G := 0;
  If WriteFile(H, Buf, N, LongInt(@G), 0) = 0 Then KWriteFile := -1
  Else KWriteFile := G;
End;

{ ==================================================================== }
{ DUMPPROCESS : vidage d'un processus arrete par une exception         }
{ ==================================================================== }
{ Comme DUMPPROCESS=unite d'OS/2 Warp : quand un processus provoque une
  exception (SYS3175), le noyau ecrit unite:\PDUMP.nnn (nnn = 001, 002...,
  le premier libre) avant de l'arreter. Ici le vidage est un rapport texte
  lisible (TYPE, Bloc-notes) : processus, exception, registres, octets du
  code autour de EIP, pile, chaine des appels (EBP) et image. La variable
  DUMPPROCESS de l'environnement (CONFIG.SYS, commande DUMPPROCESS de
  CMD.EXE) donne l'unite ; vide ou OFF : pas de vidage. Une seule ecriture a
  la fois (un processus qui faute pendant le vidage est arrete sans vidage).
  Les adresses lues sont limitees a l'image du processus et a sa memoire. }
Var
  DumpBusy : Boolean;
  DumpH    : LongInt;
  DumpTxt  : String;

Procedure DumpLn(S : String);
Begin
  DumpTxt := S + #13#10;
  KWriteFile(DumpH, LongInt(@DumpTxt[1]), Length(DumpTxt));
End;

{ adresse A..A+N-1 lisible dans le processus courant }
Function DumpAdrOk(A, N : LongInt) : Boolean;
Begin
  DumpAdrOk := ((A >= PhysProcBase) And (A + N <= MemUseKb * 1024)) Or
               ((CurProc >= 0) And (Procs[CurProc].ImgBase = 0) And (A >= ProcWinBase) And
                (A + N <= ProcWinBase + Procs[CurProc].ImageSize));
End;

Function DumpD2(V : LongInt) : String;
Begin
  DumpD2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Procedure ProcDump(Vec, Err, Eip, FaultAdr, F, Ebp0, Esp0 : LongInt; Nm : String);
Var D, Name, S : String; I, K, Bp, Ib : LongInt; T : Array[0..7] Of Word;
Begin
  If DumpBusy Or (CurProc < 0) Or (EnvFind('DUMPPROCESS') = 0) Then Exit;
  D := UpStr(Trim(PStr(EnvFind('DUMPPROCESS'))));
  If (D = '') Or (D = 'OFF') Or Not (D[1] In ['A'..'Z']) Then Exit;
  DumpBusy := True;
  DumpH := INVALID_HANDLE;
  I := 1;
  While (DumpH = INVALID_HANDLE) And (I <= 999) Do
  Begin
    Name := IntStr(I);
    While Length(Name) < 3 Do Name := '0' + Name;
    Name := D[1] + ':\PDUMP.' + Name;
    DumpH := KOpenFile(Name, True, 1);            { CREATE_NEW : le premier libre }
    Inc(I);
  End;
  If DumpH = INVALID_HANDLE Then
  Begin
    KLog('DUMPPROCESS : impossible de creer PDUMP.nnn sur ' + D[1] + ':');
    DumpBusy := False;
    Exit;
  End;
  GetLocalTime(LongInt(@T));
  DumpLn('OS2-Zero - vidage du processus (DUMPPROCESS=' + D[1] + ')');
  DumpLn('==================================================');
  DumpLn('Date       : ' + IntStr(T[0]) + '-' + DumpD2(T[1]) + '-' + DumpD2(T[3]) + ' ' +
         DumpD2(T[4]) + ':' + DumpD2(T[5]) + ':' + DumpD2(T[6]));
  DumpLn('Processus  : ' + Procs[CurProc].Name + '  (PID ' + IntStr(Procs[CurProc].Serial) + ')');
  DumpLn('Programme  : ' + Procs[CurProc].Path);
  Ib := ProcWinBase;
  If Procs[CurProc].ImgBase <> 0 Then Ib := Procs[CurProc].ImgBase;
  DumpLn('Image      : ' + HexStr(Ib, 8) + ' - ' + HexStr(Ib + Procs[CurProc].ImageSize - 1, 8) +
         '  (' + IntStr(Procs[CurProc].ImageSize) + ' octets)');
  DumpLn('');
  DumpLn('SYS3175 : TRAP ' + HexStr(Vec, 4) + ' (' + Nm + ')  ERRCD=' + HexStr(Err, 4));
  DumpLn('EIP=' + HexStr(Eip, 8) + '  CR2=' + HexStr(FaultAdr, 8) + '  CS:EIP dans le module ' +
         HexStr(KrnModuleFromAddr(Eip), 8));
  DumpLn('EAX=' + HexStr(MemL[0:F + 32], 8) + ' EBX=' + HexStr(MemL[0:F + 20], 8) +
         ' ECX=' + HexStr(MemL[0:F + 28], 8) + ' EDX=' + HexStr(MemL[0:F + 24], 8));
  DumpLn('ESI=' + HexStr(MemL[0:F + 8], 8) + ' EDI=' + HexStr(MemL[0:F + 4], 8) +
         ' EBP=' + HexStr(Ebp0, 8) + ' ESP=' + HexStr(Esp0, 8));
  DumpLn('');
  DumpLn('Code autour de EIP :');
  If DumpAdrOk(Eip - 16, 48) Then
    For K := 0 To 2 Do
    Begin
      S := HexStr(Eip - 16 + K * 16, 8) + ' ';
      For I := 0 To 15 Do S := S + ' ' + HexStr(Mem[0:Eip - 16 + K * 16 + I], 2);
      DumpLn(S);
    End
  Else DumpLn('  (EIP hors de l''image du processus)');
  DumpLn('');
  DumpLn('Pile (depuis ESP) :');
  For K := 0 To 15 Do
    If DumpAdrOk(Esp0 + K * 16, 16) Then
    Begin
      S := HexStr(Esp0 + K * 16, 8) + ' ';
      For I := 0 To 3 Do S := S + ' ' + HexStr(MemL[0:Esp0 + K * 16 + I * 4], 8);
      DumpLn(S);
    End;
  DumpLn('');
  DumpLn('Chaine des appels (EBP) :');
  Bp := Ebp0; K := 0;
  While (K < 16) And DumpAdrOk(Bp, 8) Do
  Begin
    DumpLn('  EBP=' + HexStr(Bp, 8) + '  retour ' + HexStr(MemL[0:Bp + 4], 8));
    If MemL[0:Bp] <= Bp Then Break;
    Bp := MemL[0:Bp];
    Inc(K);
  End;
  DumpLn('');
  DumpLn('Debut de l''image (512 octets) :');
  If DumpAdrOk(Ib, 512) Then
    For K := 0 To 31 Do
    Begin
      S := HexStr(Ib + K * 16, 8) + ' ';
      For I := 0 To 15 Do S := S + ' ' + HexStr(Mem[0:Ib + K * 16 + I], 2);
      DumpLn(S);
    End;
  CloseHandle(DumpH);
  KLog('DUMPPROCESS : ' + Procs[CurProc].Name + ' -> ' + Name);
  DumpBusy := False;
End;

{ ==================================================================== }
{ TRAPDUMP : cliche du systeme lors d'une trappe                        }
{ ==================================================================== }
{ TRAPDUMP=ON|R0|HF|EF|LS[,X:] (CONFIG.SYS, voir TrapDumpCfg) : lors d'une
  trappe, le noyau ecrit X:\TRAPDUMP.nnn (le premier libre) : la trappe,
  les registres, le code et la pile, puis l'etat du systeme (processus,
  taches, modules, memoire) et les 32 derniers evenements du tampon de
  TRACE (s'il est actif). Une trappe du code du systeme (noyau, DLL,
  pilotes : EIP hors de l'image d'un programme, ou sans processus) est
  prise par ON, R0 et HF ; l'exception d'un programme par ON et EF.
  LS : les alertes du noyau (messages SYSnnnn) sont ajoutees a
  X:\TRAPLOG.TXT au lancement du programme suivant ou a la trappe. }
Procedure TrapLogFlush;
Var H, I : LongInt; T : Array[0..7] Of Word;
Begin
  If (TrapLogN = 0) Or DumpBusy Or ((TrapDF And 8) = 0) Then Exit;
  DumpBusy := True;
  DumpH := KOpenFile(TrapDrvLog + ':\TRAPLOG.TXT', True, 4);     { OPEN_ALWAYS }
  If DumpH <> INVALID_HANDLE Then
  Begin
    SetFilePointer(DumpH, 0, 0, 2);
    GetLocalTime(LongInt(@T));
    For I := 0 To TrapLogN - 1 Do
      DumpLn(IntStr(T[0]) + '-' + DumpD2(T[1]) + '-' + DumpD2(T[3]) + ' ' + DumpD2(T[4]) + ':' +
             DumpD2(T[5]) + ':' + DumpD2(T[6]) + '  ' + TrapLogQ[I]);
    CloseHandle(DumpH);
  End;
  TrapLogN := 0;
  DumpBusy := False;
  H := 0;
End;

Procedure TrapDump(Vec, Err, Eip, FaultAdr, F, Ebp0, Esp0 : LongInt; Nm : String);
Var D : Char; Name, S, Mj : String; I, K, N, A, Sys : LongInt; T : Array[0..7] Of Word;
Begin
  If TrapDF = 0 Then Exit;
  { trappe du code du systeme ou d'un programme }
  Sys := 1;
  If (CurProc >= 0) And (((Eip >= ProcWinBase) And (Eip < ProcWinBase + Procs[CurProc].ImageSize)) Or
     ((Procs[CurProc].ImgBase <> 0) And (Eip >= Procs[CurProc].ImgBase) And
      (Eip < Procs[CurProc].ImgBase + Procs[CurProc].ImageSize))) Then Sys := 0;
  If (TrapDF And 8) <> 0 Then
  Begin
    If CurProc >= 0 Then S := Procs[CurProc].Name Else S := 'systeme';
    If TrapLogN < 16 Then
    Begin
      TrapLogQ[TrapLogN] := 'TRAP ' + HexStr(Vec, 4) + ' (' + Nm + ') dans ' + S + ' EIP=' + HexStr(Eip, 8) +
                            ' CR2=' + HexStr(FaultAdr, 8);
      Inc(TrapLogN);
    End;
    TrapLogFlush;
  End;
  If ((TrapDF And 1) <> 0) Or (((TrapDF And 2) <> 0) And (Sys = 1)) Then D := TrapDrvSys
  Else If ((TrapDF And 4) <> 0) And (Sys = 0) Then D := TrapDrvExc
  Else Exit;
  If ((TrapDF And 1) <> 0) And (Sys = 0) Then D := TrapDrvExc;
  If DumpBusy Then Exit;
  DumpBusy := True;
  DumpH := INVALID_HANDLE;
  I := 1;
  While (DumpH = INVALID_HANDLE) And (I <= 999) Do
  Begin
    Name := IntStr(I);
    While Length(Name) < 3 Do Name := '0' + Name;
    Name := D + ':\TRAPDUMP.' + Name;
    DumpH := KOpenFile(Name, True, 1);            { CREATE_NEW : le premier libre }
    Inc(I);
  End;
  If DumpH = INVALID_HANDLE Then
  Begin
    DumpBusy := False;
    KSerLog('TRAPDUMP : impossible de creer TRAPDUMP.nnn sur ' + D + ':');
    Exit;
  End;
  GetLocalTime(LongInt(@T));
  DumpLn('OS2-Zero - cliche de la trappe (TRAPDUMP=' + TrapCfg + ')');
  DumpLn('==================================================');
  DumpLn('Date       : ' + IntStr(T[0]) + '-' + DumpD2(T[1]) + '-' + DumpD2(T[3]) + ' ' +
         DumpD2(T[4]) + ':' + DumpD2(T[5]) + ':' + DumpD2(T[6]));
  If Sys = 1 Then DumpLn('Genre      : trappe du code du systeme (noyau, DLL ou pilote)')
  Else DumpLn('Genre      : exception d''un programme');
  If CurProc >= 0 Then
    DumpLn('Processus  : ' + Procs[CurProc].Name + '  (PID ' + IntStr(Procs[CurProc].Serial) + ', tache ' +
           IntStr(CurTask) + ', fil ' + IntStr(TkTid[CurTask]) + ')')
  Else DumpLn('Processus  : aucun (noyau)');
  DumpLn('TRAP ' + HexStr(Vec, 4) + ' (' + Nm + ')  ERRCD=' + HexStr(Err, 4));
  DumpLn('EIP=' + HexStr(Eip, 8) + '  CR2=' + HexStr(FaultAdr, 8) + '  module ' + HexStr(KrnModuleFromAddr(Eip), 8));
  DumpLn('EAX=' + HexStr(MemL[0:F + 32], 8) + ' EBX=' + HexStr(MemL[0:F + 20], 8) +
         ' ECX=' + HexStr(MemL[0:F + 28], 8) + ' EDX=' + HexStr(MemL[0:F + 24], 8));
  DumpLn('ESI=' + HexStr(MemL[0:F + 8], 8) + ' EDI=' + HexStr(MemL[0:F + 4], 8) +
         ' EBP=' + HexStr(Ebp0, 8) + ' ESP=' + HexStr(Esp0, 8));
  DumpLn('');
  DumpLn('Pile (depuis ESP) :');
  For K := 0 To 7 Do
    If DumpAdrOk(Esp0 + K * 16, 16) Or ((Esp0 + K * 16 >= $1000) And (Esp0 + K * 16 + 16 <= MemUseKb * 1024)) Then
    Begin
      S := HexStr(Esp0 + K * 16, 8) + ' ';
      For I := 0 To 3 Do S := S + ' ' + HexStr(MemL[0:Esp0 + K * 16 + I * 4], 8);
      DumpLn(S);
    End;
  DumpLn('');
  DumpLn('Processus :');
  For I := 0 To MaxProcs - 1 Do
    If Procs[I].Used Then
      DumpLn('  PID ' + IntStr(Procs[I].Serial) + '  ' + Procs[I].Name + '  session ' + IntStr(Procs[I].Sess) +
             '  ' + Procs[I].Path);
  N := 0;
  For I := 0 To MaxTasks - 1 Do
    If TkUsed[I] = 1 Then Inc(N);
  DumpLn('Taches     : ' + IntStr(N) + ' actives (THREADS=' + IntStr(ThreadsMax) + ', TIMESLICE=' +
         IntStr(SliceMinMs) + ',' + IntStr(SliceMaxMs) + ')');
  DumpLn('Memoire    : ' + IntStr(MemUseKb) + ' Ko geres');
  DumpLn('');
  If TrcCount > 0 Then
  Begin
    DumpLn('Derniers evenements de TRACE (du plus recent au plus ancien) :');
    N := TrcCount;
    If N > 32 Then N := 32;
    For K := 0 To N - 1 Do
    Begin
      A := TrcBuf + ((TrcHead - 1 - K + TrcCap * 2) Mod TrcCap) * 64;
      S := '';
      For I := 1 To Mem[0:A + 10] Do S := S + Chr(Mem[0:A + 19 + I]);
      If (Mem[0:A + 8] >= 1) And (Mem[0:A + 8] <= TrcMaxMaj) Then Mj := TrcNames[Mem[0:A + 8]]
      Else Mj := IntStr(Mem[0:A + 8]);
      DumpLn('  ' + IntStr(MemL[0:A]) + '  ' + Mj + '.' + IntStr(Mem[0:A + 9]) + '  PID ' +
             IntStr(MemL[0:A + 12]) + '  ' + S);
    End;
  End
  Else DumpLn('(tampon de TRACE vide ou tracage inactif)');
  CloseHandle(DumpH);
  DumpBusy := False;
  KSerLog('TRAPDUMP : cliche ecrit dans ' + Name);
End;

{ unites presentes : C:, volumes IFS (et A: avec une disquette) }
{ unites reelles (sans les unites virtuelles de JOIN) }
Function RealDrives : LongInt;
Var R, D : LongInt;
Begin
  R := 4;
  If FdOk Then R := R Or 1;
  For D := 0 To 25 Do
    If IfsVols[D].Mounted Then R := R Or (1 Shl D);
  If CdLetter >= 0 Then R := R Or (1 Shl CdLetter);
  RealDrives := R;
End;

Function GetLogicalDrives : LongInt;
Var R, D : LongInt;
Begin
  R := RealDrives;
  For D := 0 To 25 Do
    If JoinTgt[D] <> '' Then R := R Or (1 Shl D);
  GetLogicalDrives := R;
End;

Procedure FatFlush;
Begin
  FlushAllVolumes;
End;

Function VmIsFg : Boolean;
Begin
  VmIsFg := VmOn And (FgSess = VmSess);
End;

{ attendre le premier plan (programme en mode graphique) }
Procedure VmFgWait;
Begin
  While VmOn And (FgSess <> VmSess) Do Idle;
End;


{ memoire physique libre (XMS, EMS, DPMI) }
Function VmMemFree : LongInt;
Begin
  VmMemFree := PhysFree;
End;

{ Moniteur V86 (repris de Pasdows 95) : les instructions sensibles
  (INT, IRET, PUSHF, POPF, CLI, STI, HLT, IN, OUT) provoquent une faute
  de protection generale (0Dh) que le moniteur emule ; l'indicateur IF
  de la machine est virtuel. Le BIOS et le DOS sont ecrits ici en
  Pascal : chaque vecteur de la table des interruptions de la machine
  pointe sur un octet HLT en F000:0100h + n. Un INT n vers ce vecteur est
  servi directement ; un programme qui a detourne le vecteur et rappelle
  l'ancien gestionnaire (PUSHF + CALL FAR) arrive sur le HLT, qui sert
  l'interruption et revient (IRET). L'horloge (INT 08h et 1Ch, 18,2 Hz)
  et le clavier (INT 09h, port 60h) sont des interruptions virtuelles,
  delivrees quand IF le permet.

  Le DOS gere les blocs de memoire (MCB), les PSP, le chargement des
  .COM et .EXE (relocations ; EXEC 4B00h, 4B01h et 4B03h ; fin avec
  retour au programme parent par la pile sauvee dans son PSP, comme
  MS-DOS), les fichiers par une table de fichiers systeme (fichiers du
  noyau), la recherche des fichiers (noms courts 8.3) et un repertoire
  courant par lecteur. }

Const
  { cadre des registres du moniteur (apres PUSHAD) }
  fEdi = 0; fEsi = 4; fEbp = 8; fEbx = 16; fEdx = 20; fEcx = 24;
  fEax = 28; fEip = 32; fCs = 36; fFl = 40; fEsp = 44; fSs = 48;
  fEs = 52; fDs = 56; fFs = 60; fGs = 64;
  VmBios = $F000;
  VmStubO = $0100;          { F000:0100h + n : HLT de l'interruption n }
  VmExitO = $0200;          { fin du programme principal }
  VmCpmO = $0201;           { CALL 5 (CP/M) }
  VmMRetO = $0202;          { retour du gestionnaire de la souris }
  VmCfgO = $0210;           { configuration (INT 15h C0h) }
  VmFuncO = $0220;          { fonctions video (INT 10h 1Bh) }
  VmEgaO = $0240;           { palette EGA par defaut }
  VmFontO = $1000;          { police 8x16 }
  VmFont8O = $FA6E;         { police 8x8 (0-127, adresse de la ROM) }
  VmFont8H = $3000;         { police 8x8 (128-255, INT 1Fh) }
  VmFont14O = $3400;        { police 8x14 }
  VmDosSeg = $0060;         { donnees du DOS en 0600h }
  VmLolO = $0010;           { liste des listes (INT 21h 52h) }
  VmDbcsO = $0080;          { table DBCS vide }
  VmUpO = $0090;            { majuscules (128 caracteres) }
  VmFirstMcb = $0080;
  VmRootPsp = $0081;        { PSP racine (interpreteur fictif) }
  VmRootEnv = $0092;
  VmMaxSft = 255;           { entrees de la SFT (DOS_FILES en utilise au plus 255) }
  VmKqMax = 64;
  VmMaxFind = 16;
  ShSig = $48534450;        { 'PDSH' : interpreteur integre }

Var
  VmRam : LongInt;              { adresse de la machine dans sa tache (0) }
  VmPd, VmPt : LongInt;         { repertoire et table de pages (session) }
  VmF : LongInt;                { cadre des registres en cours }
  VmVec, VmErrCode : LongInt;   { vecteur et code d'erreur de la faute }
  VmKEsp, VmE0P : LongInt;      { pile du noyau a l'entree, ESP0 }
  VmEnterS, VmLeaveS : LongInt; { souches d'entree et de sortie }
  VmExitL : LongInt;            { sortie commune (iretd) des souches }
  VmCtx : Array[0..17] Of LongInt;  { registres du contexte courant }
  VmPM : Boolean;               { contexte en mode protege (DPMI) }
  VmPad : LongInt;              { bourrage du cadre a la sortie (0, 16) }
  VmStubsOk : Boolean;
  VmImg : Array[0..16] Of LongInt; { registres initiaux (cadre) }
  VmIF : Boolean;               { IF virtuel }
  VmFlHi : LongInt;             { bits 12-14 (IOPL, NT) virtuels }
  VmNoIret : Boolean;           { le service a change le flot }
  VmExitCode, VmRetCode : LongInt;
  VmProg, VmArgs : String;
  VmCurPsp, VmDta, VmTopPsp : LongInt;
  VmDtaPM : Boolean;            { DTA fixee en mode protege (VmDtaLin) }
  VmDtaLin : LongInt;
  Vm32 : Boolean;               { client DPMI 32 bits }
  VmPspSel : LongInt;           { selecteur du PSP du client DPMI }
  VmDrive : LongInt;
  VmDir : Array[0..25] Of String[66];
  VmStrat, VmBreak, VmVerify : LongInt;
  VmLastErr : LongInt;
  VmPendScan : LongInt;         { 2e octet d'une touche etendue (AH=07h) }
  { horloge et controleur d'interruptions virtuels }
  VmLastMs, VmPitAcc, VmPitDiv, VmTickDue : LongInt;
  VmPicMask, VmIsr : LongInt;
  VmPitMode, VmPitLatch, VmPitLo : LongInt;
  VmIdleN : LongInt;
  { clavier : file remplie par la tache 0 (bits 0-15 code BIOS, 16-23
    code de balayage, 24 prefixe E0h, 25 code BIOS present) }
  VmKq : Array[0..VmKqMax - 1] Of LongInt;
  VmKqHead, VmKqTail : LongInt;
  VmCurKey, VmPort60, VmPort61 : LongInt;
  { ecran }
  VmBlink : Boolean;
  VmCrtIdx, VmDacIdx, VmDacRd, VmDacK, VmAttrFF, VmRetr : LongInt;
  VmDac : Array[0..767] Of Byte;
  VmGfx : Boolean;
  { fichiers : table des fichiers systeme }
  SftH, SftRef, SftDev, SftMode : Array[0..VmMaxSft - 1] Of LongInt;
  VmFindH, VmFindSeq : Array[0..VmMaxFind - 1] Of LongInt;
  VmFindNext, VmFindCnt : LongInt;
  VmTmp : LongInt;              { tampon du noyau (1 Ko) }
  VmLine : String;              { reste d'une ligne lue sur CON }
  VmLineOk : Boolean;
  { souris (INT 33h) }
  VmMouOn : Boolean;
  VmMouX, VmMouY, VmMouBtn, VmMouShow : LongInt;
  VmMouMask, VmMouSeg, VmMouOfs, VmMouEv, VmMouBusy : LongInt;
  VmMouSave : Array[0..16] Of LongInt;
  VmMouMinX, VmMouMaxX, VmMouMinY, VmMouMaxY : LongInt;
  VmMouPress, VmMouRel : Array[0..2] Of LongInt;
  VmMouPX, VmMouPY, VmMouRX, VmMouRY : Array[0..2] Of LongInt;
  VmMouMkX, VmMouMkY : LongInt;
  VmMouCell : LongInt;          { cellule du pointeur affiche (-1) }
  VmTrace : Boolean;            { journal des appels (variable DOSTRACE) }
  { DOS_AUTOEXEC : lignes du fichier de commandes executees par
    l'interpreteur integre avant son invite (et, pour un objet programme,
    le programme puis EXIT) ; ECHO OFF ; bandeau omis (ShQuiet) }
  ShQ : Array[0..63] Of String[127];
  ShQN, ShQI : LongInt;
  ShEcho, ShQuiet : Boolean;
  VmRmTop : LongInt;            { fin de la memoire conventionnelle (DOS_RMSIZE) }

{ ------------------------------------------------------------------ }
{ Registres et memoire de la machine                                 }
{ ------------------------------------------------------------------ }

Function VR(Ofs : LongInt) : LongInt;
Begin
  VR := MemL[0:VmF + Ofs] And $FFFF;
End;

Procedure VS(Ofs, V : LongInt);
Begin
  MemL[0:VmF + Ofs] := (MemL[0:VmF + Ofs] And LongInt($FFFF0000)) Or
                       (V And $FFFF);
End;

Function VRL(Ofs : LongInt) : LongInt;
Begin
  VRL := MemL[0:VmF + Ofs] And $FF;
End;

Function VRH(Ofs : LongInt) : LongInt;
Begin
  VRH := (MemL[0:VmF + Ofs] Shr 8) And $FF;
End;

Procedure VSL(Ofs, V : LongInt);
Begin
  Mem[0:VmF + Ofs] := V And $FF;
End;

Procedure VSH(Ofs, V : LongInt);
Begin
  Mem[0:VmF + Ofs + 1] := V And $FF;
End;

Procedure VSeg(Ofs, V : LongInt);
Begin
  MemL[0:VmF + Ofs] := V And $FFFF;
End;

{ adresse lineaire (noyau) de Seg:Ofs dans la machine }
Function VmLin(Seg, Ofs : LongInt) : LongInt;
Begin
  VmLin := VmRam + ((((Seg And $FFFF) Shl 4) + (Ofs And $FFFF)) And
                    $FFFFF);
End;

Function VmPtr(SegR, OfsR : LongInt) : LongInt;
Var L, O : LongInt;
Begin
  If VmPM Then
  Begin
    { client DPMI : selecteur:decalage (extensions MS-DOS) }
    If Vm32 Then O := MemL[0:VmF + OfsR] Else O := VR(OfsR);
    L := SelBase(VR(SegR)) + O;
    If (L >= 0) And (L < $100000) Then L := VmRam + L;
    VmPtr := L;
  End
  Else VmPtr := VmLin(VR(SegR), VR(OfsR));
End;

Function VmGetW(Seg, Ofs : LongInt) : LongInt;
Begin
  VmGetW := Mem[0:VmLin(Seg, Ofs)] Or (Mem[0:VmLin(Seg, Ofs + 1)] Shl 8);
End;

Procedure VmPutW(Seg, Ofs, V : LongInt);
Begin
  Mem[0:VmLin(Seg, Ofs)] := V And $FF;
  Mem[0:VmLin(Seg, Ofs + 1)] := (V Shr 8) And $FF;
End;

Function VmBda(Ofs : LongInt) : LongInt;
Begin
  VmBda := VmRam + $400 + Ofs;
End;

Procedure VmSetCF(B : Boolean);
Begin
  If B Then MemL[0:VmF + fFl] := MemL[0:VmF + fFl] Or 1
  Else MemL[0:VmF + fFl] := MemL[0:VmF + fFl] And Not 1;
End;

Procedure VmSetZF(B : Boolean);
Begin
  If B Then MemL[0:VmF + fFl] := MemL[0:VmF + fFl] Or $40
  Else MemL[0:VmF + fFl] := MemL[0:VmF + fFl] And Not $40;
End;

Procedure VmPush(V : LongInt);
Var Sp : LongInt;
Begin
  Sp := (VR(fEsp) - 2) And $FFFF;
  VS(fEsp, Sp);
  VmPutW(VR(fSs), Sp, V);
End;

Function VmPop : LongInt;
Var Sp : LongInt;
Begin
  Sp := VR(fEsp);
  VmPop := VmGetW(VR(fSs), Sp);
  VS(fEsp, Sp + 2);
End;

Procedure VmGoto(Seg, Ofs : LongInt);
Begin
  VSeg(fCs, Seg);
  MemL[0:VmF + fEip] := Ofs And $FFFF;
End;

{ FLAGS vus par la machine (IF virtuel) }
Function VmVFlags : LongInt;
Begin
  VmVFlags := (MemL[0:VmF + fFl] And $0DD5) Or 2 Or (Ord(VmIF) * $200) Or
              VmFlHi;
End;

{ Charger FLAGS depuis la machine (POPF, IRET) }
Procedure VmLoadFlags(V : LongInt);
Begin
  VmIF := (V And $200) <> 0;
  VmFlHi := V And $7000;
  MemL[0:VmF + fFl] := (MemL[0:VmF + fFl] And LongInt($FFFFF000)) Or
                       (V And $0DD5) Or $202;
End;

Function VmRegStr : String;
Begin
  VmRegStr := 'AX=' + HexStr(VR(fEax), 4) + ' BX=' + HexStr(VR(fEbx), 4) +
    ' CX=' + HexStr(VR(fEcx), 4) + ' DX=' + HexStr(VR(fEdx), 4) +
    ' SI=' + HexStr(VR(fEsi), 4) + ' DI=' + HexStr(VR(fEdi), 4) +
    ' BP=' + HexStr(VR(fEbp), 4) + ' DS=' + HexStr(VR(fDs), 4) +
    ' ES=' + HexStr(VR(fEs), 4) + ' SS:SP=' + HexStr(VR(fSs), 4) + ':' +
    HexStr(VR(fEsp), 4) + ' PSP=' + HexStr(VmCurPsp, 4);
End;

{ ------------------------------------------------------------------ }

Procedure VmMouDraw; Forward;

{ Pagination et souches d'entree / de sortie / de faute               }
{ ------------------------------------------------------------------ }

Procedure SetCr3(V : LongInt);
Begin
  asm
    mov eax,V
    mov cr3,eax
  end;
End;

Function GetCr3 : LongInt;
Var V : LongInt;
Begin
  asm
    mov eax,cr3
    mov V,eax
  end;
  GetCr3 := V;
End;

Function GetCr2 : LongInt;
Var V : LongInt;
Begin
  asm
    mov eax,cr2
    mov V,eax
  end;
  GetCr2 := V;
End;

{ Pagination : celle du noyau (repertoire unique, entree 0 = table de
  pages de la session courante) }
Function PagingInit : Boolean;
Begin
  VmPd := PageDir;
  PagingInit := True;
End;

Procedure V86Trap(F : LongInt); Forward;

Procedure VmJmp(Var A : LongInt; Target : LongInt);
Begin
  PutB(A, $E9);
  PutD(A, Target - (A + 4));
End;

{ Saut court conditionnel a corriger (PutJcc puis FixJcc) }
Procedure PutJcc(Var A : LongInt; Op : LongInt; Var Fix : LongInt);
Begin
  PutB(A, Op);
  Fix := A;
  PutB(A, 0);
End;

Procedure FixJcc(Fix, Target : LongInt);
Begin
  Mem[0:Fix] := (Target - (Fix + 1)) And $FF;
End;

{ ss: cmp [CurTask], VmTask (EAX preserve) }
Procedure PutIsVmT(Var A : LongInt);
Begin
  PutB(A, $50);                                     { push eax }
  PutB(A, $36); PutB(A, $A1); PutD(A, LongInt(@CurTask));
  PutB(A, $36); PutB(A, $3B); PutB(A, $05); PutD(A, LongInt(@VmTask));
  PutB(A, $58);                                     { pop eax }
End;

{ Souches de faute et d'interruption. Un evenement du mode V86, ou du
  code en anneau 3 de la tache de la machine (client DPMI), va au
  moniteur ; les autres au gestionnaire d'origine. Le cadre fait
  toujours 88 octets sous ESP0 : CR3, PUSHAD, GS FS ES DS, puis le
  cadre du processeur (V86 : 9 mots ; anneau 3 : 16 octets de bourrage
  et 5 mots). La sortie le reconstruit selon le mode du contexte, ce
  qui permet de passer du mode V86 au mode protege et inversement. }
{ vecteurs d'exception detournes vers le moniteur }
Function VmVecOf(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : VmVecOf := 0;   1 : VmVecOf := 1;   2 : VmVecOf := 3;
    3 : VmVecOf := 4;   4 : VmVecOf := 5;   5 : VmVecOf := 6;
    6 : VmVecOf := 7;   7 : VmVecOf := 10;  8 : VmVecOf := 11;
    9 : VmVecOf := 12;  10 : VmVecOf := 13; 11 : VmVecOf := 14;
    12 : VmVecOf := 16;
  Else
    VmVecOf := 17;
  End;
End;

Procedure VmBuildStubs;
Var A, Base, Common, ExitL, I, V, Orig, K, J1, J2, J3, Err, VmLb, OrL : LongInt;
Begin
  If VmStubsOk Then Exit;
  Base := KAlloc(2048 + 16);
  Base := (Base + 15) And Not 15;
  { partie commune : segments, PUSHAD, segments du noyau, CR3 du noyau }
  A := Base;
  Common := A;
  PutB(A, $1E); PutB(A, $06);                       { push ds ; push es }
  PutB(A, $0F); PutB(A, $A0); PutB(A, $0F); PutB(A, $A8);   { fs ; gs }
  PutB(A, $60);
  PutB(A, $66); PutB(A, $B8); PutB(A, $10); PutB(A, 0);
  PutB(A, $8E); PutB(A, $D8); PutB(A, $8E); PutB(A, $C0);
  PutB(A, $8E); PutB(A, $E8);
  PutB(A, $66); PutB(A, $B8); PutB(A, $18); PutB(A, 0);
  PutB(A, $8E); PutB(A, $E0);
  { CR3 garde dans le cadre (le repertoire de pages est celui du noyau,
    dont l'entree 0 suit la session) }
  PutB(A, $0F); PutB(A, $20); PutB(A, $D8);         { mov eax,cr3 }
  PutB(A, $50);
  PutB(A, $FC);
  PutB(A, $89); PutB(A, $E0);                       { mov eax,esp }
  PutB(A, $83); PutB(A, $C0); PutB(A, 4);           { add eax,4 }
  PutB(A, $50);
  PutB(A, $B8); PutD(A, LongInt(@V86Trap));
  PutB(A, $FF); PutB(A, $D0);                       { call eax }
  PutB(A, $83); PutB(A, $C4); PutB(A, 4);           { add esp,4 }
  ExitL := A;
  VmExitL := A;
  PutB(A, $58);                                     { pop eax }
  PutB(A, $0F); PutB(A, $22); PutB(A, $D8);         { mov cr3,eax (TLB) }
  PutB(A, $61);                                     { popad }
  PutB(A, $0F); PutB(A, $A9); PutB(A, $0F); PutB(A, $A1);   { gs ; fs }
  PutB(A, $07); PutB(A, $1F);                       { pop es ; pop ds }
  PutB(A, $36); PutB(A, $03); PutB(A, $25);       { add esp,ss:[VmPad] }
  PutD(A, LongInt(@VmPad));
  PutB(A, $CF);                                     { iretd }
  { entree : EAX = VmImg (17 registres du cadre, mode V86) }
  VmEnterS := A;
  PutB(A, $55); PutB(A, $53); PutB(A, $56); PutB(A, $57);
  PutB(A, $89); PutB(A, $25); PutD(A, LongInt(@VmKEsp));
  PutB(A, $89); PutB(A, $25); PutD(A, TssBase + 4);
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VmE0P));
  PutB(A, $89); PutB(A, $22);                       { mov [edx],esp }
  PutB(A, $B9); PutD(A, 9);
  PutB(A, $8D); PutB(A, $70); PutB(A, 64);          { lea esi,[eax+64] }
  PutB(A, $FF); PutB(A, $36);                       { push [esi] }
  PutB(A, $83); PutB(A, $EE); PutB(A, 4);           { sub esi,4 }
  PutB(A, $E2); PutB(A, $F9);                       { loop }
  For K := 1 To 4 Do
  Begin
    PutB(A, $6A); PutB(A, 0);                       { push 0 }
  End;
  PutB(A, $B9); PutD(A, 8);
  PutB(A, $FF); PutB(A, $36);
  PutB(A, $83); PutB(A, $EE); PutB(A, 4);
  PutB(A, $E2); PutB(A, $F9);
  PutB(A, $FF); PutB(A, $35); PutD(A, LongInt(@VmPd));
  PutB(A, $C7); PutB(A, $05); PutD(A, LongInt(@VmPad)); PutD(A, 0);
  VmJmp(A, ExitL);
  { sortie : retour de l'appel d'entree }
  VmLeaveS := A;
  PutB(A, $FA);
  PutB(A, $8B); PutB(A, $25); PutD(A, LongInt(@VmKEsp));
  PutB(A, $5F); PutB(A, $5E); PutB(A, $5B); PutB(A, $5D);
  PutB(A, $C3);
  { une souche par vecteur d'exception }
  A := (A + 15) And Not 15;
  For I := 0 To 13 Do
  Begin
    V := VmVecOf(I);
    Err := Ord(V In [10..14, 17]);
    Orig := (LongInt(Idt[V].OfsHi) Shl 16) Or Idt[V].OfsLo;
    SetGate(V, A);
    PutB(A, $F6); PutB(A, $44); PutB(A, $24);
    PutB(A, 10 + 4 * Err); PutB(A, 2);              { test VM }
    PutJcc(A, $75, J1);                             { jnz vm }
    PutB(A, $F6); PutB(A, $44); PutB(A, $24);
    PutB(A, 4 + 4 * Err); PutB(A, 3);               { test RPL de CS }
    PutJcc(A, $74, J2);                             { jz orig }
    PutIsVmT(A);
    PutJcc(A, $75, J3);                             { jne orig }
    { anneau 3 de la machine : client DPMI }
    If Err <> 0 Then
    Begin
      PutB(A, $36); PutB(A, $8F); PutB(A, $05); PutD(A, LongInt(@VmErrCode));
    End;
    For K := 1 To 4 Do
    Begin
      PutB(A, $6A); PutB(A, 0);
    End;
    PutB(A, $36); PutB(A, $C7); PutB(A, $05);
    PutD(A, LongInt(@VmVec)); PutD(A, V);
    VmJmp(A, Common);
    VmLb := A;
    FixJcc(J1, VmLb);
    If Err <> 0 Then
    Begin
      PutB(A, $36); PutB(A, $8F); PutB(A, $05); PutD(A, LongInt(@VmErrCode));
    End;
    PutB(A, $36); PutB(A, $C7); PutB(A, $05);
    PutD(A, LongInt(@VmVec)); PutD(A, V);
    VmJmp(A, Common);
    OrL := A;
    FixJcc(J2, OrL); FixJcc(J3, OrL);
    VmJmp(A, Orig);
    A := (A + 15) And Not 15;
  End;
  { pas de portes de niveau 3 : un INT n d'un client DPMI provoque une
    faute de protection generale (portes de niveau 0), servie par le
    moniteur (les vecteurs 20h a 2Fh sont les IRQ du noyau) }
  VmStubsOk := True;
  VmLog('DOS : souches en ' + HexStr(Base, 8) + ', sortie ' +
       HexStr(ExitL, 8));
End;

{ Executer la machine jusqu'a sa fin (VmQuit) }
Procedure VmRun;
Var A, S : LongInt;
Begin
  VmE0P := LongInt(@TkEsp0[CurTask]);
  A := LongInt(@VmImg);
  S := VmEnterS;
  asm
    mov eax,A
    mov ecx,S
    call ecx
    sti
  end;
End;

Procedure VmQuit(Code : LongInt);
Var S : LongInt;
Begin
  VmExitCode := Code;
  S := VmLeaveS;
  asm
    mov eax,S
    jmp eax
  end;
End;

{ ------------------------------------------------------------------ }

{ Ecran texte de la machine                                          }
{ ------------------------------------------------------------------ }

Function VmPage : LongInt;
Begin
  VmPage := Mem[0:VmBda($62)] And 7;
End;

Function VmScrA(Pg : LongInt) : LongInt;
Begin
  If Mem[0:VmBda($49)] = 7 Then VmScrA := VmRam + $B0000
  Else VmScrA := VmRam + $B8000 + Pg * $1000;
End;

Procedure VmGetCur(Pg : LongInt; Var X, Y : LongInt);
Begin
  X := Mem[0:VmBda($50 + Pg * 2)];
  Y := Mem[0:VmBda($51 + Pg * 2)];
End;

Procedure VmSetCur(Pg, X, Y : LongInt);
Begin
  Mem[0:VmBda($50 + Pg * 2)] := X;
  Mem[0:VmBda($51 + Pg * 2)] := Y;
  If Pg <> (Mem[0:VmBda($62)] And 7) Then Exit;
  { curseur de la console de la session (fenetre OS/2 : PMVIOP.DLL) }
  If CurSess = VmSess Then
  Begin
    CurRow := Y; CurCol := X;
  End;
End;

{ Defiler la fenetre (R1,C1)-(R2,C2) de N lignes (0 : effacer) }
Procedure VmScroll(Pg, N, Attr, R1, C1, R2, C2 : LongInt; Up : Boolean);
Var A, R, C, H, Src : LongInt;
Begin
  If R2 > 24 Then R2 := 24;
  If C2 > 79 Then C2 := 79;
  If (R1 > R2) Or (C1 > C2) Then Exit;
  A := VmScrA(Pg);
  H := R2 - R1 + 1;
  If (N = 0) Or (N > H) Then N := H;
  For R := 0 To H - 1 Do
  Begin
    If Up Then
    Begin
      Src := R1 + R + N;
      For C := C1 To C2 Do
        If Src <= R2 Then
          MemW[0:A + ((R1 + R) * 80 + C) * 2] :=
            MemW[0:A + (Src * 80 + C) * 2]
        Else MemW[0:A + ((R1 + R) * 80 + C) * 2] := (Attr Shl 8) Or 32;
    End
    Else
    Begin
      Src := R2 - R - N;
      For C := C1 To C2 Do
        If Src >= R1 Then
          MemW[0:A + ((R2 - R) * 80 + C) * 2] :=
            MemW[0:A + (Src * 80 + C) * 2]
        Else MemW[0:A + ((R2 - R) * 80 + C) * 2] := (Attr Shl 8) Or 32;
    End;
  End;
End;

{ Ecriture teletype (INT 10h 0Eh) sur la page active }
Procedure VmTty(Ch : LongInt);
Var Pg, X, Y, A : LongInt;
Begin
  Pg := VmPage;
  VmGetCur(Pg, X, Y);
  A := VmScrA(Pg);
  Case Ch And 255 Of
    7 : ;
    8 : If X > 0 Then Dec(X);
    10 : Inc(Y);
    13 : X := 0;
  Else
    Mem[0:A + (Y * 80 + X) * 2] := Ch;
    Inc(X);
    If X >= 80 Then
    Begin
      X := 0;
      Inc(Y);
    End;
  End;
  If Y >= 25 Then
  Begin
    VmScroll(Pg, 1, Mem[0:A + (24 * 80 + X) * 2 + 1], 0, 0, 24, 79, True);
    Y := 24;
  End;
  VmSetCur(Pg, X, Y);
End;

{ Sortie de caractere du DOS (tabulations) }
Procedure VmConOut(Ch : LongInt);
Var X, Y : LongInt;
Begin
  If (Ch And 255) = 9 Then
  Begin
    Repeat
      VmTty(32);
      VmGetCur(VmPage, X, Y);
    Until (X Mod 8) = 0;
  End
  Else VmTty(Ch);
End;

Procedure VmConStr(Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do VmConOut(Ord(S[I]));
End;

Procedure VmClearScr;
Var I, A : LongInt;
Begin
  A := VmRam + $B8000;
  For I := 0 To 8 * 2048 - 1 Do MemW[0:A + I * 2] := $0720;
  For I := 0 To 7 Do VmSetCur(I, 0, 0);
End;

{ ------------------------------------------------------------------ }
{ Interruptions de la machine                                        }
{ ------------------------------------------------------------------ }

Procedure VmService(N : LongInt); Forward;

Function VmVecDefault(N : LongInt) : Boolean;
Begin
  VmVecDefault := MemL[0:VmRam + N * 4] = (LongInt(VmBios) Shl 16) +
                  VmStubO + N;
End;

{ INT N : FLAGS, CS et IP empiles, IF et TF effaces, puis le vecteur ;
  un vecteur du BIOS ou du DOS de Pasdows est servi aussitot }
Procedure VmInt(N : LongInt);
Var V : LongInt;
Begin
  If VmTrace And Not (N In [8, 9, $16, $21, $28, $33]) Then
    VmLog('INT ' + HexStr(N, 2) + 'h AX=' + HexStr(VR(fEax), 4) + ' de ' +
         HexStr(VR(fCs), 4) + ':' + HexStr(VR(fEip), 4));
  VmPush(VmVFlags);
  VmPush(VR(fCs));
  VmPush(VR(fEip));
  VmIF := False;
  MemL[0:VmF + fFl] := MemL[0:VmF + fFl] And Not $100;
  V := MemL[0:VmRam + N * 4];
  VmGoto(V Shr 16, V And $FFFF);
  If V = (LongInt(VmBios) Shl 16) + VmStubO + N Then VmService(N);
End;

{ Retour d'un service (IRET) : CF, ZF... du resultat, IF de l'appelant }
Procedure VmIretRet;
Var Ip, Cs, Fl, Cur : LongInt;
Begin
  Ip := VmPop; Cs := VmPop; Fl := VmPop;
  Cur := MemL[0:VmF + fFl];
  VmGoto(Cs, Ip);
  VmIF := (Fl And $200) <> 0;
  MemL[0:VmF + fFl] := (Cur And LongInt($FFFFF000) And Not $500) Or
                       (Cur And $8D5) Or (Fl And $500) Or $202;
End;

{ Temps ecoule : tops d'horloge (INT 08h) a delivrer }
Procedure VmTimeUpd;
Var Ms : LongInt;
Begin
  Ms := VmMsNow - VmLastMs;
  If Ms <= 0 Then Exit;
  VmLastMs := VmMsNow;
  If Ms > 1000 Then Ms := 1000;
  VmPitAcc := VmPitAcc + Ms * 1193;
  While VmPitAcc >= VmPitDiv Do
  Begin
    VmPitAcc := VmPitAcc - VmPitDiv;
    If VmTickDue < 8 Then Inc(VmTickDue);
  End;
End;

Function VmIrqPending : Boolean;
Begin
  VmTimeUpd;
  VmIrqPending := ((VmTickDue > 0) And ((VmPicMask And 1) = 0) And
                   ((VmIsr And 1) = 0)) Or
                  ((VmKqHead <> VmKqTail) And ((VmPicMask And 2) = 0) And
                   ((VmIsr And 3) = 0));
End;

{ Delivrer une interruption materielle virtuelle si IF le permet }
Procedure VmCheckIrq;
Begin
  If VmMouShow >= 0 Then VmMouDraw;
  If Not VmIF Then Exit;
  VmTimeUpd;
  If (VmTickDue > 0) And ((VmPicMask And 1) = 0) And
     ((VmIsr And 1) = 0) Then
  Begin
    Dec(VmTickDue);
    VmIsr := VmIsr Or 1;
    VmInt(8);
    Exit;
  End;
  If (VmKqHead <> VmKqTail) And ((VmPicMask And 2) = 0) And
     ((VmIsr And 3) = 0) Then
  Begin
    VmCurKey := VmKq[VmKqHead];
    VmKqHead := (VmKqHead + 1) Mod VmKqMax;
    VmPort60 := (VmCurKey Shr 16) And $FF;
    VmIsr := VmIsr Or 2;
    VmInt(9);
  End;
End;

{ Interruption d'horloge du noyau pendant le code 16 bits (cadre B) }
Procedure VmTickPM(B : LongInt); Forward;

Var VmDbgN : LongInt;

Procedure VmTick(B : LongInt);
Begin
  Inc(VmDbgN);
  If VmDbgN < 4 Then VmLog('TICK ' + HexStr(B, 8) + ' ' + HexStr(MemL[0:B + 32], 8) + ' ' + HexStr(MemL[0:B + 36], 8) + ' ' + HexStr(MemL[0:B + 40], 8) + ' esp0=' + HexStr(Tss[1], 8));
  { programme en mode graphique a l'arriere-plan : suspendu ; tout
    programme plein ecran avec DOS_BACKGROUND_EXECUTION=OFF (pas une
    session montree dans une fenetre de PM) }
  If (VmGfx Or (Not VsBgExec And Not VmWinSeen)) And (FgSess <> VmSess) Then VmFgWait;
  If (MemL[0:B + 40] And $20000) <> 0 Then
  Begin
    VmF := B;
    VmCheckIrq;
    If VmDbgN < 4 Then VmLog('TICK fin ' + HexStr(MemL[0:B + 32], 8) + ' ' + HexStr(MemL[0:B + 36], 8) + ' ' + HexStr(MemL[0:B + 40], 8));
  End
  Else VmTickPM(B);
End;

{ ------------------------------------------------------------------ }

{ Clavier                                                            }
{ ------------------------------------------------------------------ }

Function VmBufHas : Boolean;
Begin
  VmBufHas := MemW[0:VmBda($1A)] <> MemW[0:VmBda($1C)];
End;

Function VmBufPeek : LongInt;
Begin
  VmBufPeek := MemW[0:VmRam + $400 + MemW[0:VmBda($1A)]];
End;

Function VmBufPop : LongInt;
Var H : LongInt;
Begin
  H := MemW[0:VmBda($1A)];
  VmBufPop := MemW[0:VmRam + $400 + H];
  H := H + 2;
  If H >= MemW[0:VmBda($82)] Then H := MemW[0:VmBda($80)];
  MemW[0:VmBda($1A)] := H;
End;

Function VmBufPush(K : LongInt) : Boolean;
Var T, N : LongInt;
Begin
  T := MemW[0:VmBda($1C)];
  N := T + 2;
  If N >= MemW[0:VmBda($82)] Then N := MemW[0:VmBda($80)];
  VmBufPush := N <> MemW[0:VmBda($1A)];
  If N = MemW[0:VmBda($1A)] Then Exit;
  MemW[0:VmRam + $400 + T] := K;
  MemW[0:VmBda($1C)] := N;
End;

{ Etat des touches de controle (0417h, 0418h) : etat du clavier du noyau
  (KbdState : bits 0 a 7 comme 0417h ; 100h Ctrl gauche, 200h Alt
  gauche, 1000h a 4000h verrouillages enfonces, 8000h Syst) }
Procedure VmShiftUpd;
Var C : LongInt;
Begin
  Mem[0:VmBda($17)] := KbdState And $FF;
  C := (KbdState Shr 8) And 3;
  If (KbdState And $8000) <> 0 Then C := C Or 4;
  C := C Or ((KbdState Shr 8) And $70);
  Mem[0:VmBda($18)] := C;
End;

Var
  VmPadCh : String;     { '789-456+1230.' (VmSetup) }

Function VmAltNav(Sc : LongInt) : LongInt;
Begin
  Case Sc Of
    $47 : VmAltNav := $97; $48 : VmAltNav := $98; $49 : VmAltNav := $99;
    $4B : VmAltNav := $9B; $4D : VmAltNav := $9D; $4F : VmAltNav := $9F;
    $50 : VmAltNav := $A0; $51 : VmAltNav := $A1; $52 : VmAltNav := $A2;
    $53 : VmAltNav := $A3;
  Else
    VmAltNav := 0;
  End;
End;

Function VmCtlNav(Sc : LongInt) : LongInt;
Begin
  Case Sc Of
    $47 : VmCtlNav := $77; $48 : VmCtlNav := $8D; $49 : VmCtlNav := $84;
    $4B : VmCtlNav := $73; $4D : VmCtlNav := $74; $4F : VmCtlNav := $75;
    $50 : VmCtlNav := $91; $51 : VmCtlNav := $76; $52 : VmCtlNav := $92;
    $53 : VmCtlNav := $93;
  Else
    VmCtlNav := 0;
  End;
End;

{ Code du BIOS (balayage * 256 + ASCII) d'une touche ; 0 : aucun.
  Ch : caractere calcule par le pilote du clavier du noyau }
Function VmBiosKey(Sc : LongInt; Ext : Boolean; Ch : LongInt) : LongInt;
Var Sh, Ct, Al, Num : Boolean; A : LongInt;
Begin
  VmBiosKey := 0;
  Sh := (KbdState And 3) <> 0;
  Ct := (KbdState And 4) <> 0;
  Al := (KbdState And 8) <> 0;
  Num := (KbdState And $20) <> 0;
  Case Sc Of
    $1D, $2A, $36, $38, $3A, $45, $46, 0 : Exit;
  End;
  If Ext And (Sc = $1C) Then
  Begin
    If Ct Then VmBiosKey := $E00A Else VmBiosKey := $E00D;
    Exit;
  End;
  If Ext And (Sc = $35) Then
  Begin
    VmBiosKey := $E02F;
    Exit;
  End;
  If (Sc >= $3B) And (Sc <= $44) Then
  Begin
    If Al Then A := Sc + $2D Else If Ct Then A := Sc + $23
    Else If Sh Then A := Sc + $19 Else A := Sc;
    VmBiosKey := A Shl 8;
    Exit;
  End;
  If (Sc = $57) Or (Sc = $58) Then
  Begin
    A := Sc + $2E;
    If Al Then A := A + 6 Else If Ct Then A := A + 4
    Else If Sh Then A := A + 2;
    VmBiosKey := A Shl 8;
    Exit;
  End;
  If (Sc >= $47) And (Sc <= $53) Then
  Begin
    If (Sc = $4A) Or (Sc = $4E) Then
    Begin
      VmBiosKey := (Sc Shl 8) Or Ord(VmPadCh[Sc - $46]);
      Exit;
    End;
    If Al Then
    Begin
      If VmAltNav(Sc) <> 0 Then VmBiosKey := VmAltNav(Sc) Shl 8;
      Exit;
    End;
    If Ct Then
    Begin
      If VmCtlNav(Sc) <> 0 Then VmBiosKey := VmCtlNav(Sc) Shl 8;
      Exit;
    End;
    If Not Ext And (Num <> Sh) Then
      VmBiosKey := (Sc Shl 8) Or Ord(VmPadCh[Sc - $46])
    Else If Ext Then VmBiosKey := (Sc Shl 8) Or $E0
    Else VmBiosKey := Sc Shl 8;
    Exit;
  End;
  { Alt Gr d'une disposition de KEYB : le caractere du 3e plan (@, #...) }
  If ((KbdState And $0800) <> 0) And KbdLayOn And (Ch > 0) Then
  Begin
    VmBiosKey := (Sc Shl 8) Or (Ch And $FF);
    Exit;
  End;
  If Al Then
  Begin
    Case Sc Of
      $02..$0D : A := Sc + $76;
      $0F : A := $A5;
    Else
      A := Sc;
    End;
    If Sc = $39 Then VmBiosKey := $3920 Else VmBiosKey := A Shl 8;
    Exit;
  End;
  If Ct Then
  Begin
    Case Sc Of
      $01 : A := $011B; $03 : A := $0300; $07 : A := $071E;
      $0C : A := $0C1F; $0E : A := $0E7F; $0F : A := $9400;
      $1A : A := $1A1B; $1B : A := $1B1D; $1C : A := $1C0A;
      $2B : A := $2B1C; $39 : A := $3920; $37 : A := $9600;
    Else
      If (Ch >= 1) And (Ch <= 26) Then A := (Sc Shl 8) Or Ch
      Else A := 0;
    End;
    VmBiosKey := A;
    Exit;
  End;
  Case Sc Of
    $01 : A := $011B;
    $0E : A := $0E08;
    $0F : If Sh Then A := $0F00 Else A := $0F09;
    $1C : A := $1C0D;
    $39 : A := $3920;
  Else
    If Ch = 0 Then A := 0 Else A := (Sc Shl 8) Or (Ch And 255);
  End;
  VmBiosKey := A;
End;

{ Touche de la session de la machine au premier plan (interruption du
  clavier du noyau) : code de balayage (Up : relachement), prefixe E0h
  et caractere calcule par le noyau }
{ Code de touche traduit (KbdCharIn d'OS/2, WM_CHAR de PM : Ctrl+F9 =
  66h, Alt+1 = 78h...) vers le code materiel de la touche (fenetre DOS) }
Function VmRawScan(Sc : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := Sc;
  Case Sc Of
    $54..$5D : R := Sc - $19;           { Maj+F1..F10 }
    $5E..$67 : R := Sc - $23;           { Ctrl+F1..F10 }
    $68..$71 : R := Sc - $2D;           { Alt+F1..F10 }
    $85, $87, $89, $8B : R := $57;      { F11 }
    $86, $88, $8A, $8C : R := $58;      { F12 }
    $78..$83 : R := Sc - $76;           { Alt+1..Alt+= }
    $73, $9B : R := $4B;
    $74, $9D : R := $4D;
    $75, $9F : R := $4F;
    $76, $A1 : R := $51;
    $77, $97 : R := $47;
    $84, $99 : R := $49;
    $8D, $98 : R := $48;
    $91, $A0 : R := $50;
    $92, $A2 : R := $52;
    $93, $A3 : R := $53;
    $8E : R := $4A;
    $90 : R := $4E;
    $94, $A5 : R := $0F;
    $A6 : R := $1C;
  End;
  VmRawScan := R;
End;

Procedure DosKeyIn(Up : Boolean; Sc : LongInt; Ext : Boolean; Ch : LongInt);
Var K, N : LongInt;
Begin
  If Not VmOn Then Exit;
  Sc := Sc And $7F;
  K := (Sc Or (Ord(Up) * $80)) Shl 16;
  If Ext Then K := K Or $1000000;
  If Not Up Then
  Begin
    N := VmBiosKey(Sc, Ext, Ch);
    If N <> 0 Then K := K Or $2000000 Or (N And $FFFF);
  End;
  N := (VmKqTail + 1) Mod VmKqMax;
  If N <> VmKqHead Then
  Begin
    VmKq[VmKqTail] := K;
    VmKqTail := N;
  End;
End;

{ Tops et touches servis par le noyau (attente dans un service, sans
  passer par les gestionnaires de la machine) }
Procedure VmPumpNative;
Var K, T : LongInt;
Begin
  VmTimeUpd;
  While VmTickDue > 0 Do
  Begin
    Dec(VmTickDue);
    T := MemL[0:VmBda($6C)] + 1;
    If T >= $1800B0 Then
    Begin
      T := 0;
      Mem[0:VmBda($70)] := 1;
    End;
    MemL[0:VmBda($6C)] := T;
  End;
  While VmKqHead <> VmKqTail Do
  Begin
    K := VmKq[VmKqHead];
    VmKqHead := (VmKqHead + 1) Mod VmKqMax;
    If (K And $2000000) <> 0 Then VmBufPush(K And $FFFF);
  End;
End;

{ Le service courant reprendra apres une interruption detournee : rend
  True si une interruption a ete delivree (le HLT du service sera
  reexecute a son retour) }
Function VmIrqRestart : Boolean;
Var Hook : Boolean;
Begin
  VmIrqRestart := False;
  VmTimeUpd;
  Hook := ((VmTickDue > 0) And Not (VmVecDefault(8) And
           VmVecDefault($1C))) Or
          ((VmKqHead <> VmKqTail) And Not VmVecDefault(9));
  If Not Hook Then Exit;
  VmIF := True;
  VmCheckIrq;
  VmNoIret := True;
  VmIrqRestart := True;
End;

{ Attendre une touche (services du DOS) : code du BIOS }
Function VmWaitKey : LongInt;
Begin
  Repeat
    If VmBufHas Then
    Begin
      VmWaitKey := VmBufPop;
      Exit;
    End;
    VmPumpNative;
    If Not VmBufHas Then VmSleep(2);
  Until False;
End;

{ Programme inactif (INT 28h, INT 2Fh 1680h, scrutation du clavier) }
Procedure VmIdle;
Begin
  { IDLE_SENSITIVITY : 100 = jamais de repos ; sinon nombre de
    scrutations sans touche avant un repos (75 : 4, comme avant) ;
    IDLE_SECONDS : pas de repos pendant ce delai apres une touche }
  If VsIdleSens >= 100 Then Exit;
  If (VsIdleSec > 0) And (VmMsNow - VsIdleT < VsIdleSec * 1000) Then Exit;
  Inc(VmIdleN);
  If VmIdleN >= (VsIdleSens + 25) Div 25 Then
  Begin
    VmIdleN := 0;
    VmSleep(1);
  End;
End;

Procedure VmInt09;
Var K : LongInt;
Begin
  K := VmCurKey;
  VmCurKey := 0;
  If (K And $2000000) <> 0 Then
  Begin
    VmBufPush(K And $FFFF);
    VmIdleN := 0;
    VsIdleT := VmMsNow;
  End;
  VmIsr := VmIsr And Not 2;
End;

Procedure VmInt08;
Var T : LongInt;
Begin
  T := MemL[0:VmBda($6C)] + 1;
  If T >= $1800B0 Then
  Begin
    T := 0;
    Mem[0:VmBda($70)] := 1;
  End;
  MemL[0:VmBda($6C)] := T;
  VmIsr := VmIsr And Not 1;
  { INT 1Ch detourne : il recoit le cadre d'interruption (son IRET
    revient au code interrompu) }
  If Not VmVecDefault($1C) Then
  Begin
    T := MemL[0:VmRam + $1C * 4];
    VmGoto(T Shr 16, T And $FFFF);
    VmNoIret := True;
  End;
End;

Procedure VmInt16;
Var AH, K : LongInt;
Begin
  AH := VRH(fEax);
  VmShiftUpd;
  Case AH Of
    $00, $10 :
    Begin
      Repeat
        If VmBufHas Then
        Begin
          K := VmBufPop;
          If (AH = 0) And ((K And $FF) = $E0) And (K > $FF) Then
            K := K And $FF00;
          VS(fEax, K);
          VmIdleN := 0;
          Exit;
        End;
        If VmIrqRestart Then Exit;
        VmPumpNative;
        If Not VmBufHas Then VmSleep(2);
      Until False;
    End;
    $01, $11 :
    Begin
      If Not VmBufHas Then
      Begin
        If VmIrqRestart Then Exit;
        VmPumpNative;
      End;
      If VmBufHas Then
      Begin
        K := VmBufPeek;
        If (AH = 1) And ((K And $FF) = $E0) And (K > $FF) Then
          K := K And $FF00;
        VS(fEax, K);
        VmSetZF(False);
      End
      Else
      Begin
        VmSetZF(True);
        VmIdle;
      End;
    End;
    $02 : VSL(fEax, Mem[0:VmBda($17)]);
    $12 :
    Begin
      VSL(fEax, Mem[0:VmBda($17)]);
      VSH(fEax, Mem[0:VmBda($18)] And $73);
    End;
    $05 : VSL(fEax, Ord(Not VmBufPush(VR(fEcx))));
    $09 : VSL(fEax, $20);
    $0A : VS(fEbx, $41AB);
  End;
End;

{ ------------------------------------------------------------------ }

{ ------------------------------------------------------------------ }
{ Ecran : la carte VGA de la session plein ecran                     }
{ ------------------------------------------------------------------ }
{ Comme une session DOS plein ecran d'OS/2, la machine au premier plan
  utilise directement la carte : en mode texte, sa memoire B8000h est
  celle de la carte (le tampon de la session a l'arriere-plan) ; en
  mode graphique, le vrai BIOS change de mode et dessine (INT 10h
  appele en mode reel par BiosInt, avec la zone video de la BDA et les
  tampons de la machine recopies), et les ports de la carte (3B0h a
  3DFh) sont ceux du materiel. A l'arriere-plan, un programme en mode
  graphique est suspendu ; son ecran (plans, palette) est sauve quand on
  quitte la session et rendu a son retour. }

Const
  VmBounce = $60000;            { tampon physique des appels du BIOS }

Var
  VgMode, VgW, VgH : LongInt;
  VgAc : Array[0..20] Of LongInt;
  VgSeq : Array[0..7] Of LongInt;
  VgGc : Array[0..8] Of LongInt;
  VgSeqI, VgGcI, VgAcI, VgStart, VgDLo, VgDHi : LongInt;
  VgPalDirty, VgPlanar : Boolean;
  VgHwGfx : Boolean;            { la carte est dans un mode graphique de la machine }
  VgSave : LongInt;             { ecran sauve : 4 plans de 64 Ko + DAC (768) }
  VgSaved : Boolean;
  VgBdaV : Array[0..63] Of Byte;  { zone video de la BDA (49h-66h, 84h-8Ah) }
  VgBuf : LongInt;              { tampon du noyau (8 Ko) }

Procedure VgDims(M : LongInt);
Begin
  Case M And $7F Of
    4, 5, $0D, $13 : Begin VgW := 320; VgH := 200; End;
    6, $0E : Begin VgW := 640; VgH := 200; End;
    $0F, $10 : Begin VgW := 640; VgH := 350; End;
    $11, $12 : Begin VgW := 640; VgH := 480; End;
  Else
    Begin VgW := 640; VgH := 400; End;
  End;
End;

{ INT 10h du vrai BIOS avec les registres de la machine ; Kind : tampon
  de la machine (0 aucun, 1 ES:DX, 3 ES:DI) de Len octets (le bloc de
  BIOSCALL n'a pas BP : les services ES:BP sont emules) }
Procedure VmBiosVideo(Kind, Len : LongInt);
Var I, P, RDx, RDi, REs : LongInt;
Begin
  If VgBuf = 0 Then VgBuf := KAlloc(8192);
  If Len > 8192 Then Len := 8192;
  For I := 0 To 29 Do VgBdaV[I] := Mem[0:VmBda($49 + I)];
  For I := 0 To 6 Do VgBdaV[32 + I] := Mem[0:VmBda($84 + I)];
  P := 0;
  If Kind = 1 Then P := VmPtr(fEs, fEdx)
  Else If Kind = 3 Then P := VmPtr(fEs, fEdi);
  If (P <> 0) And (Len > 0) Then MoveMem(P, VgBuf, Len);
  RDx := VR(fEdx); RDi := VR(fEdi); REs := VR(fEs);
  If Kind = 1 Then RDx := 0;
  If Kind = 3 Then RDi := 0;
  If Kind <> 0 Then REs := VmBounce Shr 4;
  asm
    cli
  end;
  MemL[0:PageDir] := KernPT Or 7;
  FlushTlb;
  For I := 0 To 29 Do Mem[0:$449 + I] := VgBdaV[I];
  For I := 0 To 6 Do Mem[0:$484 + I] := VgBdaV[32 + I];
  If (P <> 0) And (Len > 0) Then MoveMem(VgBuf, VmBounce, Len);
  BiosRegs(VR(fEax), VR(fEbx), VR(fEcx), RDx, VR(fEsi), RDi, REs);
  BiosInt($10);
  For I := 0 To 29 Do VgBdaV[I] := Mem[0:$449 + I];
  For I := 0 To 6 Do VgBdaV[32 + I] := Mem[0:$484 + I];
  If (P <> 0) And (Len > 0) Then MoveMem(VmBounce, VgBuf, Len);
  RDx := MemL[0:BiosParm + 12];
  VS(fEax, MemL[0:BiosParm]); VS(fEbx, MemL[0:BiosParm + 4]);
  VS(fEcx, MemL[0:BiosParm + 8]);
  If Kind <> 1 Then VS(fEdx, RDx);
  MemL[0:PageDir] := CurPde;
  FlushTlb;
  asm
    sti
  end;
  For I := 0 To 29 Do Mem[0:VmBda($49 + I)] := VgBdaV[I];
  For I := 0 To 6 Do Mem[0:VmBda($84 + I)] := VgBdaV[32 + I];
  If (P <> 0) And (Len > 0) Then MoveMem(VgBuf, P, Len);
End;

{ curseur materiel (texte, premier plan) d'apres la BDA de la machine }
Procedure VmHwCursor;
Var P, Pg, Sh : LongInt;
Begin
  { curseur de la console de la session (fenetre OS/2 : PMVIOP.DLL) }
  If CurSess = VmSess Then
  Begin
    Pg := Mem[0:VmBda($62)] And 7;
    CurRow := Mem[0:VmBda($51 + Pg * 2)]; CurCol := Mem[0:VmBda($50 + Pg * 2)];
  End;
  If Not VmIsFg Or VmGfx Then Exit;
  Pg := Mem[0:VmBda($62)] And 7;
  P := Pg * 2048 + Mem[0:VmBda($51 + Pg * 2)] * 80 + Mem[0:VmBda($50 + Pg * 2)];
  Port[$3D4] := $0F; Port[$3D5] := P And $FF;
  Port[$3D4] := $0E; Port[$3D5] := (P Shr 8) And $FF;
  Sh := MemW[0:VmBda($60)];
  Port[$3D4] := $0A; Port[$3D5] := (Sh Shr 8) And $3F;
  Port[$3D4] := $0B; Port[$3D5] := Sh And $1F;
  { page affichee (adresse de debut) }
  P := Pg * 2048;
  Port[$3D4] := $0C; Port[$3D5] := (P Shr 8) And $FF;
  Port[$3D4] := $0D; Port[$3D5] := P And $FF;
End;

{ Mode video M (INT 10h AH=00h) : graphique (vrai BIOS, premier plan)
  ou texte }
Procedure VgSetMode(M : LongInt);
Var Ax : LongInt;
Begin
  VgMode := M And $7F;
  VgStart := 0;
  VgDims(M);
  VgPlanar := VgMode In [$0D, $0E, $0F, $10, $11, $12];
  If VmGfx Then
  Begin
    { session dans une fenetre (ou a l'arriere-plan) : plein ecran pour
      le mode graphique, comme une fenetre DOS d'OS/2 }
    If (FgSess <> VmSess) And VmWinSeen Then
    Begin
      PendSwitch := VmSess;
      VmAutoFs := True;
    End;
    VmFgWait;
    Ax := VR(fEax);
    VS(fEax, M And $FF);
    VmBiosVideo(0, 0);
    VS(fEax, Ax);
    VgHwGfx := True;
  End
  Else If VgHwGfx Or (VgMode <> 3) Then
  Begin
    { retour au texte (ou mode texte 40 colonnes, monochrome) }
    If VmIsFg Then
    Begin
      Ax := VR(fEax);
      VS(fEax, M And $FF);
      VmBiosVideo(0, 0);
      VS(fEax, Ax);
      VgHwGfx := False;
    End;
    { fin du mode graphique d'une fenetre DOS : retour a la fenetre }
    If VmAutoFs And Not VmGfx Then
    Begin
      VmAutoFs := False;
      If (FgSess = VmSess) And (PmSess >= 0) Then PendSwitch := PmSess;
    End;
  End;
End;

{ Quitter la session de la machine (DoSwitch, pages du noyau, carte au
  premier plan) : l'ecran graphique est sauve, la carte revient au
  texte }
Procedure VmSwitchOut;
Var P, I : LongInt;
Begin
  If Not VmOn Or Not VgHwGfx Then Exit;
  If VgSave = 0 Then VgSave := PAlloc(4 * 65536 + 4096);
  If VgSave <> 0 Then
  Begin
    If VgPlanar Then
      For P := 0 To 3 Do
      Begin
        Port[$3CE] := 4; Port[$3CF] := P;
        Port[$3CE] := 5; Port[$3CF] := 0;
        MoveMem($A0000, VgSave + P * 65536, 65536);
      End
    Else If VgMode = $13 Then MoveMem($A0000, VgSave, 65536)
    Else MoveMem($B8000, VgSave, 32768);
    Port[$3C7] := 0;
    For I := 0 To 767 Do Mem[0:VgSave + 4 * 65536 + I] := Port[$3C9];
    VgSaved := True;
  End;
  BiosRegs(3, 0, 0, 0, 0, 0, 0);
  BiosInt($10);
  VgHwGfx := False;
End;

{ Revenir a la session de la machine (DoSwitch, pages du noyau) : mode
  graphique, plans et palette rendus ; curseur en mode texte }
Procedure VmSwitchIn;
Var P, I, Pg : LongInt;
Begin
  If Not VmOn Then Exit;
  If VmGfx Then
  Begin
    BiosRegs(VgMode Or $80, 0, 0, 0, 0, 0, 0);
    BiosInt($10);
    VgHwGfx := True;
    If VgSaved And (VgSave <> 0) Then
    Begin
      If VgPlanar Then
      Begin
        Port[$3CE] := 5; Port[$3CF] := 0;
        Port[$3CE] := 3; Port[$3CF] := 0;
        Port[$3CE] := 1; Port[$3CF] := 0;
        Port[$3CE] := 8; Port[$3CF] := $FF;
        For P := 0 To 3 Do
        Begin
          Port[$3C4] := 2; Port[$3C5] := 1 Shl P;
          MoveMem(VgSave + P * 65536, $A0000, 65536);
        End;
        Port[$3C4] := 2; Port[$3C5] := $0F;
      End
      Else If VgMode = $13 Then MoveMem(VgSave, $A0000, 65536)
      Else MoveMem(VgSave, $B8000, 32768);
      Port[$3C8] := 0;
      For I := 0 To 767 Do Port[$3C9] := Mem[0:VgSave + 4 * 65536 + I];
    End;
  End
  Else
  Begin
    { curseur : BDA de la machine (memoire physique) }
    Pg := Mem[0:VmRamPhys + $462] And 7;
    P := Pg * 2048 + Mem[0:VmRamPhys + $451 + Pg * 2] * 80 + Mem[0:VmRamPhys + $450 + Pg * 2];
    Port[$3D4] := $0F; Port[$3D5] := P And $FF;
    Port[$3D4] := $0E; Port[$3D5] := (P Shr 8) And $FF;
    I := MemW[0:VmRamPhys + $460];
    Port[$3D4] := $0A; Port[$3D5] := (I Shr 8) And $3F;
    Port[$3D4] := $0B; Port[$3D5] := I And $1F;
  End;
End;

{ Texte du BIOS en mode graphique (INT 10h 09h, 0Ah, 0Eh, 0Ch, 0Dh,
  13h) : le vrai BIOS, au premier plan }
Procedure VgBiosGfx(Kind, Len : LongInt);
Begin
  VmFgWait;
  VmBiosVideo(Kind, Len);
End;

{ INT 10h AH=13h en mode graphique : caractere par caractere (AH=09h
  puis AH=02h) }
Procedure VgWriteStr(Mode, Attr, N, X, Y, P : LongInt);
Var I, C, A, Ax, Bx, Cx, Dx, Ox, Oy, Pg, W : LongInt;
Begin
  VmFgWait;
  Ax := VR(fEax); Bx := VR(fEbx); Cx := VR(fEcx); Dx := VR(fEdx);
  Pg := (Bx Shr 8) And 7;
  Ox := Mem[0:VmBda($50 + Pg * 2)]; Oy := Mem[0:VmBda($51 + Pg * 2)];
  W := MemW[0:VmBda($4A)];
  If W <= 0 Then W := 80;
  A := Attr;
  For I := 0 To N - 1 Do
  Begin
    If (Mode And 2) <> 0 Then
    Begin
      C := Mem[0:P + I * 2]; A := Mem[0:P + I * 2 + 1];
    End
    Else C := Mem[0:P + I];
    VS(fEax, $0200); VS(fEbx, Pg Shl 8); VS(fEdx, (Y Shl 8) Or X);
    VmBiosVideo(0, 0);
    VS(fEax, $0900 Or C); VS(fEbx, (Pg Shl 8) Or A); VS(fEcx, 1);
    VmBiosVideo(0, 0);
    Inc(X);
    If X >= W Then
    Begin
      X := 0; Inc(Y);
    End;
  End;
  If (Mode And 1) = 0 Then
  Begin
    X := Ox; Y := Oy;
  End;
  VS(fEax, $0200); VS(fEbx, Pg Shl 8); VS(fEdx, (Y Shl 8) Or X);
  VmBiosVideo(0, 0);
  VS(fEax, Ax); VS(fEbx, Bx); VS(fEcx, Cx); VS(fEdx, Dx);
End;

Procedure VgPalSync;
Begin
  VgPalDirty := False;
End;

{ pointeur de la souris en mode texte : attribut inverse de la cellule
  (memoire de l'ecran de la machine) }
Var
  VmMouCellA, VmMouCellV : LongInt;

Procedure VmMouHide;
Begin
  If VmMouCellA <> 0 Then
  Begin
    Mem[0:VmMouCellA] := VmMouCellV;
    VmMouCellA := 0;
  End;
End;

Procedure VmMouDraw;
Var A, Pg : LongInt;
Begin
  If (VmMouShow < 0) Or VmGfx Then
  Begin
    VmMouHide;
    Exit;
  End;
  Pg := Mem[0:VmBda($62)] And 7;
  A := VmRam + $B8000 + Pg * $1000 + ((VmMouY Div 8) * 80 + VmMouX Div 8) * 2 + 1;
  If A = VmMouCellA Then Exit;
  VmMouHide;
  VmMouCellA := A;
  VmMouCellV := Mem[0:A];
  Mem[0:A] := VmMouCellV Xor $77;
End;

{ BIOS : video (INT 10h)                                             }
{ ------------------------------------------------------------------ }

Procedure VmSetMode(M : LongInt);
Var I : LongInt;
Begin
  Mem[0:VmBda($49)] := M And $7F;
  VmGfx := Not ((M And $7F) In [0..3, 7]);
  If (M And $7F) In [0, 1] Then MemW[0:VmBda($4A)] := 40
  Else If (M And $7F) = $13 Then MemW[0:VmBda($4A)] := 40
  Else MemW[0:VmBda($4A)] := 80;
  MemW[0:VmBda($4C)] := $1000;
  MemW[0:VmBda($4E)] := 0;
  Mem[0:VmBda($62)] := 0;
  MemW[0:VmBda($60)] := $0607;
  Mem[0:VmBda($84)] := 24;
  MemW[0:VmBda($85)] := 16;
  If ((M And $80) = 0) And Not VmGfx Then VmClearScr;
  For I := 0 To 7 Do VmSetCur(I, 0, 0);
  VmBlink := True;
  VgSetMode(M);
  If VmGfx Then
  Begin
    { lignes et hauteur des caracteres du BIOS en mode graphique }
    If VgH <= 200 Then I := 8 Else If VgH = 350 Then I := 14 Else I := 16;
    Mem[0:VmBda($84)] := VgH Div I - 1;
    MemW[0:VmBda($85)] := I;
    MemW[0:VmBda($4A)] := VgW Div 8;
    { INT 43h : police de ce mode }
    If I = 8 Then I := VmFont8O Else If I = 14 Then I := VmFont14O
    Else I := VmFontO;
    MemL[0:VmRam + $43 * 4] := (LongInt(VmBios) Shl 16) + I;
    VmMouMaxY := VgH - 1;
  End
  Else MemL[0:VmRam + $43 * 4] := (LongInt(VmBios) Shl 16) + VmFontO;
  VmHwCursor;
End;

Procedure VmWriteStr(Pg, Mode, Attr, N, X, Y, P : LongInt);
Var I, C, A, Ox, Oy : LongInt;
Begin
  VmGetCur(Pg, Ox, Oy);
  VmSetCur(Pg, X, Y);
  A := Attr;
  For I := 0 To N - 1 Do
  Begin
    If (Mode And 2) <> 0 Then
    Begin
      C := Mem[0:P + I * 2]; A := Mem[0:P + I * 2 + 1];
    End
    Else C := Mem[0:P + I];
    If C In [7, 8, 10, 13] Then VmTty(C)
    Else
    Begin
      VmGetCur(Pg, X, Y);
      MemW[0:VmScrA(Pg) + (Y * 80 + X) * 2] := (A Shl 8) Or C;
      VmTty(C);
    End;
  End;
  If (Mode And 1) = 0 Then VmSetCur(Pg, Ox, Oy);
End;

Procedure VmInt10;
Var AH, AL, Pg, X, Y, A, I, N, P : LongInt;
Begin
  AH := VRH(fEax); AL := VRL(fEax);
  { mode graphique : texte et points par le vrai BIOS (premier plan) }
  If VmGfx And (AH In [$02, $03, $09, $0A, $0C, $0D, $0E]) Then
  Begin
    VgBiosGfx(0, 0);
    Exit;
  End;
  If VmGfx And (AH = $13) Then
  Begin
    VgWriteStr(AL, VRL(fEbx), VR(fEcx), VRL(fEdx), VRH(fEdx), VmPtr(fEs, fEbp));
    Exit;
  End;
  { palette au premier plan : la carte }
  If (AH = $10) And VmIsFg Then
  Begin
    Case AL Of
      $02, $09 : VmBiosVideo(1, 17);
      $12, $17 : VmBiosVideo(1, Min(256, VR(fEcx)) * 3);
    Else
      VmBiosVideo(0, 0);
    End;
    If AL = $03 Then VmBlink := VRL(fEbx) <> 0;
    Exit;
  End;
  Case AH Of
    $00 :
      { VIDEO_MODE_RESTRICTION : CGA (modes 0 a 6) ou MONO (mode 7)
        seulement ; un autre mode est refuse (le mode reste le meme) }
      If (VsVidRestr = 0) Or ((VsVidRestr = 1) And ((AL And $7F) <= 6)) Or
         ((VsVidRestr = 2) And ((AL And $7F) = 7)) Then VmSetMode(AL);
    $01 :
    Begin
      MemW[0:VmBda($60)] := VR(fEcx);
      VmHwCursor;
    End;
    $02 :
    Begin
      VmSetCur(VRH(fEbx) And 7, VRL(fEdx), VRH(fEdx));
      VmHwCursor;
    End;
    $03 :
    Begin
      VmGetCur(VRH(fEbx) And 7, X, Y);
      VS(fEdx, (Y Shl 8) Or X);
      VS(fEcx, MemW[0:VmBda($60)]);
      VS(fEax, 0);
    End;
    $05 :
    Begin
      Mem[0:VmBda($62)] := AL And 7;
      MemW[0:VmBda($4E)] := (AL And 7) * $1000;
      VmHwCursor;
    End;
    $06, $07 :
      VmScroll(VmPage, AL, VRH(fEbx), VRH(fEcx), VRL(fEcx), VRH(fEdx),
               VRL(fEdx), AH = 6);
    $08 :
    Begin
      Pg := VRH(fEbx) And 7;
      VmGetCur(Pg, X, Y);
      VS(fEax, MemW[0:VmScrA(Pg) + (Y * 80 + X) * 2]);
    End;
    $09, $0A :
    Begin
      Pg := VRH(fEbx) And 7;
      VmGetCur(Pg, X, Y);
      A := VmScrA(Pg) + (Y * 80 + X) * 2;
      N := VR(fEcx);
      If N > 2000 - (Y * 80 + X) Then N := 2000 - (Y * 80 + X);
      For I := 0 To N - 1 Do
      Begin
        Mem[0:A + I * 2] := AL;
        If AH = 9 Then Mem[0:A + I * 2 + 1] := VRL(fEbx);
      End;
    End;
    $0E :
    Begin
      VmTty(AL);
      VmHwCursor;
    End;
    $0F :
    Begin
      VSL(fEax, Mem[0:VmBda($49)]);
      VSH(fEax, MemW[0:VmBda($4A)]);
      VSH(fEbx, VmPage);
    End;
    $10 :
    Begin
      VgPalDirty := True;
      Case AL Of
        $00 : If VRL(fEbx) < 16 Then VgAc[VRL(fEbx)] := VRH(fEbx);
        $01 : VgAc[$11] := VRH(fEbx);
        $02 :
        Begin
          P := VmPtr(fEs, fEdx);
          For I := 0 To 15 Do VgAc[I] := Mem[0:P + I];
          VgAc[$11] := Mem[0:P + 16];
        End;
        $03 : VmBlink := VRL(fEbx) <> 0;
        $07 : VSH(fEbx, VgAc[VRL(fEbx) And 31]);
        $08 : VSH(fEbx, VgAc[$11]);
        $09 :
        Begin
          P := VmPtr(fEs, fEdx);
          For I := 0 To 15 Do Mem[0:P + I] := VgAc[I];
          Mem[0:P + 16] := VgAc[$11];
        End;
        $10 :
        Begin
          I := VR(fEbx) * 3;
          If I < 768 Then
          Begin
            VmDac[I] := VRH(fEdx) And 63; VmDac[I + 1] := VRH(fEcx) And 63;
            VmDac[I + 2] := VRL(fEcx) And 63;
          End;
        End;
        $12, $17 :
        Begin
          P := VmPtr(fEs, fEdx);
          For I := VR(fEbx) * 3 To Min(767, (VR(fEbx) + VR(fEcx)) * 3 - 1)
          Do
            If AL = $12 Then VmDac[I] := Mem[0:P + I - VR(fEbx) * 3]
            Else Mem[0:P + I - VR(fEbx) * 3] := VmDac[I];
        End;
        $15 :
        Begin
          I := VRL(fEbx) * 3;
          VSH(fEdx, VmDac[I]); VSH(fEcx, VmDac[I + 1]);
          VSL(fEcx, VmDac[I + 2]);
        End;
        $1A : VS(fEbx, 0);
      End;
    End;
    $11 :
      If AL = $30 Then
      Begin
        { polices : 0 INT 1Fh, 1 INT 43h, 2 8x14, 3 et 4 8x8, 6 8x16 }
        VSeg(fEs, VmBios);
        Case VRH(fEbx) Of
          0, 1 :
          Begin
            I := MemL[0:VmRam + ($1F + ($43 - $1F) * VRH(fEbx)) * 4];
            VSeg(fEs, I Shr 16); VS(fEbp, I);
          End;
          2 : VS(fEbp, VmFont14O);
          3 : VS(fEbp, VmFont8O);
          4 : VS(fEbp, VmFont8H);
          6 : VS(fEbp, VmFontO);
        Else
          VS(fEbp, VmFuncO + 15);
        End;
        VS(fEcx, MemW[0:VmBda($85)]);
        VSL(fEdx, Mem[0:VmBda($84)]);
      End;
    $12 :
      Case VRL(fEbx) Of
        $10 :
        Begin
          VS(fEbx, $0003);
          VS(fEcx, $0009);
        End;
        $30..$36 : VSL(fEax, $12);
      End;
    $13 :
      VmWriteStr(VRH(fEbx) And 7, AL, VRL(fEbx), VR(fEcx), VRL(fEdx),
                 VRH(fEdx), VmPtr(fEs, fEbp));
    $1A :
      If AL = 0 Then
      Begin
        VSL(fEax, $1A);
        VS(fEbx, $0008);
      End
      Else VSL(fEax, $1A);
    $1B :
    Begin
      P := VmPtr(fEs, fEdi);
      FillMem(P, 64, 0);
      MemW[0:P] := VmFuncO; MemW[0:P + 2] := VmBios;
      Mem[0:P + 4] := Mem[0:VmBda($49)];
      MemW[0:P + 5] := MemW[0:VmBda($4A)];
      MemW[0:P + 7] := MemW[0:VmBda($4C)];
      MemW[0:P + 9] := MemW[0:VmBda($4E)];
      MoveMem(VmBda($50), P + $0B, 16);
      Mem[0:P + $1B] := Mem[0:VmBda($60)];
      Mem[0:P + $1C] := Mem[0:VmBda($61)];
      Mem[0:P + $1D] := VmPage;
      MemW[0:P + $1E] := $3D4;
      Mem[0:P + $22] := 25;
      MemW[0:P + $23] := 16;
      Mem[0:P + $25] := 8;
      MemW[0:P + $27] := 16;
      Mem[0:P + $29] := 8;
      Mem[0:P + $2A] := 2;
      Mem[0:P + $2D] := $20 * Ord(Not VmBlink);
      Mem[0:P + $31] := 3;
      VSL(fEax, $1B);
    End;
  End;
End;

{ ------------------------------------------------------------------ }
{ BIOS : horloge, systeme, disques, imprimante                       }
{ ------------------------------------------------------------------ }

Function VmToBcd(V : LongInt) : LongInt;
Begin
  VmToBcd := ((V Div 10) Shl 4) Or (V Mod 10);
End;

Procedure VmInt1A;
Begin
  VmSetCF(False);
  Case VRH(fEax) Of
    $00 :
    Begin
      VmPumpNative;
      VS(fEcx, MemL[0:VmBda($6C)] Shr 16);
      VS(fEdx, MemL[0:VmBda($6C)]);
      VSL(fEax, Mem[0:VmBda($70)]);
      Mem[0:VmBda($70)] := 0;
    End;
    $01 : MemL[0:VmBda($6C)] := (VR(fEcx) Shl 16) Or VR(fEdx);
    $02 :
    Begin
      ReadRtc;
      VS(fEcx, (VmToBcd(RtcHour) Shl 8) Or VmToBcd(RtcMin));
      VS(fEdx, VmToBcd(RtcSec) Shl 8);
    End;
    $04 :
    Begin
      ReadRtc;
      VS(fEcx, (VmToBcd(RtcYear Div 100) Shl 8) Or VmToBcd(RtcYear Mod 100));
      VS(fEdx, (VmToBcd(RtcMonth) Shl 8) Or VmToBcd(RtcDay));
    End;
    $03, $05, $06, $07 : ;
  Else
    VmSetCF(True);
  End;
End;

Procedure VmInt15;
Var AH, Us : LongInt;
Begin
  AH := VRH(fEax);
  VmSetCF(False);
  Case AH Of
    $C0 :
    Begin
      VSeg(fEs, VmBios);
      VS(fEbx, VmCfgO);
      VSH(fEax, 0);
    End;
    $88 : VS(fEax, 0);
    $86 :
    Begin
      Us := (VR(fEcx) Shl 16) Or VR(fEdx);
      If Us >= 1000 Then VmSleep(Us Div 1000);
      VSH(fEax, 0);
    End;
    $4F : VmSetCF(True);
    $90, $91 : VSH(fEax, 0);
  Else
    VSH(fEax, $86);
    VmSetCF(True);
  End;
End;

{ ------------------------------------------------------------------ }
{ DOS_STARTUP_DRIVE : demarrer un vrai DOS (DOS a partir de A:)      }
{ ------------------------------------------------------------------ }

{ Comme le DOS_STARTUP_DRIVE d'OS/2 Warp : la machine ne fournit plus
  son DOS integre ; le secteur d'amorce de la disquette A: (ou d'un
  fichier image de disquette ou de disque dur) est charge en 0000:7C00
  et execute avec DL = unite d'amorce. Le BIOS de la machine reste celui
  des autres sessions (INT 10h, 11h, 12h, 15h, 16h, 17h, 1Ah, souris
  INT 33h, serveur DPMI) ; INT 13h sert alors l'unite d'amorce :
  - A: : la vraie unite, par le pilote de disquette du noyau (partie
    10b), en lecture et en ecriture ; apres une ecriture, le noyau
    relit la disquette (FdMounted) avant de la montrer a CMD ;
  - image : un fichier (ex. C:\DOS622.IMG) ouvert en ecriture si
    possible, sinon en lecture seule (INT 13h 03h rend alors AH = 03h,
    disque protege) ; jusqu'a 2,88 Mo, une disquette (unite 00h), au
    dela un disque dur (unite 80h, table des partitions lue dans le
    secteur 0).
  INT 21h n'est plus servi par le noyau : le vecteur est remplace par
  le DOS demarre. INT 19h (redemarrage) termine la session. La session
  est une machine virtuelle a elle seule, comme toutes les sessions DOS
  d'OS2-Zero (une seule machine DOS a la fois). }

Const
  VmDptO = $0380;               { table des parametres de disquette (INT 1Eh) }

Var
  VmBoot : LongInt;             { 0 : DOS integre ; 1 : A: ; 2 : fichier image }
  VmBootH : LongInt;            { fichier image ouvert }
  VmBootDrv : LongInt;          { unite du BIOS : 00h (disquette) ou 80h }
  VmBSpt, VmBHeads, VmBSecs, VmBCyls : LongInt;
  VmBootRo : Boolean;           { image en lecture seule }
  VmBootPath : String;          { valeur de DOS_STARTUP_DRIVE ; '' : DOS integre }
  VmBootBuf : Array[0..511] Of Byte;

{ geometrie d'une image d'apres la taille (et le BPB s'il est valable) }
Procedure VmBootGeo(Size : LongInt);
Var Spt, Hd : LongInt;
Begin
  VmBSecs := Size Div 512;
  VmBootDrv := 0;
  Spt := 0; Hd := 0;
  Case Size Of
    163840 : Begin Spt := 8; Hd := 1; End;
    184320 : Begin Spt := 9; Hd := 1; End;
    327680 : Begin Spt := 8; Hd := 2; End;
    368640 : Begin Spt := 9; Hd := 2; End;
    737280 : Begin Spt := 9; Hd := 2; End;
    1228800 : Begin Spt := 15; Hd := 2; End;
    1474560 : Begin Spt := 18; Hd := 2; End;
    1720320 : Begin Spt := 21; Hd := 2; End;
    2949120 : Begin Spt := 36; Hd := 2; End;
  End;
  If (Spt = 0) And (Size <= 2949120) And (MemW[0:LongInt(@VmBootBuf) + 11] = 512) And
     (MemW[0:LongInt(@VmBootBuf) + 24] >= 8) And (MemW[0:LongInt(@VmBootBuf) + 24] <= 36) And
     (MemW[0:LongInt(@VmBootBuf) + 26] >= 1) And (MemW[0:LongInt(@VmBootBuf) + 26] <= 2) Then
  Begin
    Spt := MemW[0:LongInt(@VmBootBuf) + 24];
    Hd := MemW[0:LongInt(@VmBootBuf) + 26];
  End;
  If Spt = 0 Then
  Begin
    { disque dur : geometrie de la premiere partition, sinon 16 x 63 }
    VmBootDrv := $80;
    Spt := 63; Hd := 16;
    If (VmBootBuf[510] = $55) And (VmBootBuf[511] = $AA) And (VmBootBuf[$1C2] <> 0) And
       ((VmBootBuf[$1C4] And $3F) <> 0) Then
    Begin
      Hd := VmBootBuf[$1C3] + 1;
      Spt := VmBootBuf[$1C4] And $3F;
    End;
  End;
  VmBSpt := Spt; VmBHeads := Hd;
  VmBCyls := VmBSecs Div (Spt * Hd);
  If VmBCyls < 1 Then VmBCyls := 1;
  If VmBCyls > 1024 Then VmBCyls := 1024;
End;

{ un secteur de l'unite d'amorce ; 0 ou code d'erreur du BIOS (AH) }
Function VmBootIo(Lba, Buf : LongInt; Wr : Boolean) : LongInt;
Var R, Got : LongInt;
Begin
  VmBootIo := 4;
  If (Lba < 0) Or (Lba >= VmBSecs) Then Exit;
  If VmBoot = 1 Then
  Begin
    Port[$3F2] := $1C;
    R := FdIo(Lba, Buf, Wr);
    If Wr Then
    Begin
      { le volume vu par le noyau (CMD, Explorateur) est relu }
      FdMounted := False;
      FlpSecLba := -1;
    End;
    If R = 0 Then VmBootIo := 0
    Else If R = 19 Then VmBootIo := 3
    Else VmBootIo := 4;
    Exit;
  End;
  If Wr And VmBootRo Then
  Begin
    VmBootIo := 3;
    Exit;
  End;
  If SetFilePointer(VmBootH, Lba * 512, 0, 0) <> Lba * 512 Then Exit;
  If Wr Then
  Begin
    MoveMem(Buf, LongInt(@VmBootBuf), 512);
    If KWriteFile(VmBootH, LongInt(@VmBootBuf), 512) = 512 Then VmBootIo := 0;
  End
  Else
  Begin
    Got := 0;
    If KReadFile(VmBootH, LongInt(@VmBootBuf), 512, Got) And (Got = 512) Then
    Begin
      MoveMem(LongInt(@VmBootBuf), Buf, 512);
      VmBootIo := 0;
    End;
  End;
End;

{ resultat d'INT 13h : AH, CF et l'octet d'etat du BIOS (0040:0041 ou 0074) }
Procedure VmI13Ret(Ah : LongInt);
Begin
  VSH(fEax, Ah);
  VmSetCF(Ah <> 0);
  If VmBootDrv = $80 Then Mem[0:VmBda($74)] := Ah Else Mem[0:VmBda($41)] := Ah;
End;

Procedure VmInt13;
Var Fn, C, H, S, N, I, R, Lba, A : LongInt;
Begin
  Fn := VRH(fEax);
  If VmBoot = 0 Then
  Begin
    { DOS integre : pas d'unite du BIOS }
    If (Fn = 0) Or (Fn = $15) Then
    Begin
      VmSetCF(False);
      VSH(fEax, 0);
    End
    Else
    Begin
      VmSetCF(True);
      VSH(fEax, 1);
    End;
    Exit;
  End;
  If VRL(fEdx) <> VmBootDrv Then
  Begin
    { autre unite : absente }
    If Fn = $15 Then
    Begin
      VSH(fEax, 0);
      VmSetCF(False);
    End
    Else
    Begin
      If Fn = 8 Then VS(fEdx, 0);
      VSH(fEax, 1);
      VmSetCF(True);
    End;
    Exit;
  End;
  Case Fn Of
    $00, $0D, $10, $11, $14 : VmI13Ret(0);
    $01 :
    Begin
      If VmBootDrv = $80 Then VSH(fEax, Mem[0:VmBda($74)])
      Else VSH(fEax, Mem[0:VmBda($41)]);
      VmSetCF(VRH(fEax) <> 0);
    End;
    $02, $03, $04 :
    Begin
      N := VRL(fEax);
      C := VRH(fEcx) Or ((VRL(fEcx) And $C0) Shl 2);
      S := VRL(fEcx) And $3F;
      H := VRH(fEdx);
      If (N = 0) Or (S < 1) Or (S > VmBSpt) Or (H >= VmBHeads) Then
      Begin
        VSL(fEax, 0);
        VmI13Ret(4);
        Exit;
      End;
      Lba := (C * VmBHeads + H) * VmBSpt + S - 1;
      A := VmLin(VR(fEs), 0) + VR(fEbx);
      R := 0;
      I := 0;
      While (I < N) And (R = 0) Do
      Begin
        If Fn = 4 Then
        Begin
          If Lba + I >= VmBSecs Then R := 4;
        End
        Else R := VmBootIo(Lba + I, A + I * 512, Fn = 3);
        If R = 0 Then Inc(I);
      End;
      VSL(fEax, I);
      VmI13Ret(R);
    End;
    $05 :
    Begin
      { formatage d'une piste : image (secteurs remplis de F6h) ; la
        vraie unite A: se formate par FORMAT de CMD.EXE }
      If (VmBoot = 2) And Not VmBootRo Then
      Begin
        Lba := (VRH(fEcx) * VmBHeads + VRH(fEdx)) * VmBSpt;
        FillMem(VmTmp, 512, $F6);
        R := 0;
        For I := 0 To VmBSpt - 1 Do
          If R = 0 Then R := VmBootIo(Lba + I, VmTmp, True);
        VmI13Ret(R);
      End
      Else If VmBootRo Then VmI13Ret(3)
      Else VmI13Ret(1);
    End;
    $08 :
    Begin
      C := VmBCyls - 1;
      VSH(fEcx, C And $FF);
      VSL(fEcx, VmBSpt Or ((C Shr 2) And $C0));
      VSH(fEdx, VmBHeads - 1);
      VSL(fEdx, 1);
      If VmBootDrv = 0 Then
      Begin
        Case VmBSecs Of
          720 : VSL(fEbx, 1);
          2400 : VSL(fEbx, 2);
          1440 : VSL(fEbx, 3);
          5760 : VSL(fEbx, 5);
        Else
          VSL(fEbx, 4);
        End;
        VSeg(fEs, VmBios);
        VS(fEdi, VmDptO);
      End;
      VSL(fEax, 0);
      VmI13Ret(0);
    End;
    $15 :
    Begin
      VmSetCF(False);
      If VmBootDrv = $80 Then
      Begin
        VSH(fEax, 3);
        VS(fEcx, VmBSecs Shr 16);
        VS(fEdx, VmBSecs And $FFFF);
      End
      Else VSH(fEax, 2);
    End;
    $16 :
    Begin
      { ligne de changement de disquette (port 3F7h) : la vraie unite }
      R := 0;
      If VmBoot = 1 Then
      Begin
        Port[$3F2] := $1C;
        If (Port[$3F7] And $80) <> 0 Then
        Begin
          R := 6;
          FdMounted := False;
          FlpSecLba := -1;
          FdSeek(1, 0);
          If FdProbe Then
          Begin
            VmBSpt := FdSpt; VmBHeads := FdHeads; VmBSecs := FdSecs;
            VmBCyls := FdSecs Div (FdSpt * FdHeads);
          End;
        End;
      End;
      VmI13Ret(R);
    End;
    $17, $0C : VmI13Ret(0);
    $18 :
    Begin
      VSeg(fEs, VmBios);
      VS(fEdi, VmDptO);
      VmI13Ret(0);
    End;
  Else
    VmI13Ret(1);
  End;
End;

{ ------------------------------------------------------------------ }

{ DOS : blocs de memoire (MCB)                                       }
{ ------------------------------------------------------------------ }
{ MCB : +0 'M' ou 'Z' (dernier), +1 proprietaire (PSP, 0 libre),
  +3 taille en paragraphes, +8 nom du programme }

Function McbA(Seg : LongInt) : LongInt;
Begin
  McbA := VmRam + Seg * 16;
End;

{ Reunir les blocs libres qui suivent le bloc M }
Procedure McbMerge(M : LongInt);
Var N : LongInt;
Begin
  While Mem[0:McbA(M)] = Ord('M') Do
  Begin
    N := M + 1 + MemW[0:McbA(M) + 3];
    If (N >= $A000) Or (MemW[0:McbA(N) + 1] <> 0) Then Exit;
    If Not (Mem[0:McbA(N)] In [Ord('M'), Ord('Z')]) Then Exit;
    Mem[0:McbA(M)] := Mem[0:McbA(N)];
    MemW[0:McbA(M) + 3] := MemW[0:McbA(M) + 3] + 1 + MemW[0:McbA(N) + 3];
  End;
End;

{ Couper le bloc M a Paras paragraphes (le reste devient libre) }
Procedure McbSplit(M, Paras : LongInt);
Var Sz, N : LongInt;
Begin
  Sz := MemW[0:McbA(M) + 3];
  If Sz <= Paras Then Exit;
  N := M + 1 + Paras;
  Mem[0:McbA(N)] := Mem[0:McbA(M)];
  MemW[0:McbA(N) + 1] := 0;
  MemW[0:McbA(N) + 3] := Sz - Paras - 1;
  FillMem(McbA(N) + 5, 11, 0);
  Mem[0:McbA(M)] := Ord('M');
  MemW[0:McbA(M) + 3] := Paras;
  McbMerge(N);
End;

{ Allouer Paras paragraphes ; segment du bloc (0 : echec, Max = plus
  grand bloc libre) }
Function McbAlloc(Paras, Owner : LongInt; Var Max : LongInt) : LongInt;
Var M, Sz, Best, BestSz : LongInt;
Begin
  McbAlloc := 0;
  Max := 0;
  M := VmFirstMcb;
  Best := 0; BestSz := 0;
  Repeat
    If Not (Mem[0:McbA(M)] In [Ord('M'), Ord('Z')]) Then Exit;
    If MemW[0:McbA(M) + 1] = 0 Then
    Begin
      McbMerge(M);
      Sz := MemW[0:McbA(M) + 3];
      If Sz > Max Then Max := Sz;
      If (Sz >= Paras) And ((Best = 0) Or ((VmStrat And 3) = 2) Or
         (((VmStrat And 3) = 1) And (Sz < BestSz))) Then
      Begin
        Best := M; BestSz := Sz;
      End;
    End;
    If Mem[0:McbA(M)] = Ord('Z') Then Break;
    M := M + 1 + MemW[0:McbA(M) + 3];
  Until M >= $A000;
  If Best = 0 Then Exit;
  If (VmStrat And 3) = 2 Then
  Begin
    { dernier bloc : la fin du bloc libre }
    If BestSz > Paras Then
    Begin
      McbSplit(Best, BestSz - Paras - 1);
      Best := Best + BestSz - Paras;
    End;
  End
  Else McbSplit(Best, Paras);
  MemW[0:McbA(Best) + 1] := Owner;
  McbAlloc := Best + 1;
End;

Function McbValid(Seg : LongInt) : Boolean;
Begin
  McbValid := (Seg > VmFirstMcb) And (Seg < $A000) And
              (Mem[0:McbA(Seg - 1)] In [Ord('M'), Ord('Z')]);
End;

Procedure McbFree(Seg : LongInt);
Begin
  If McbValid(Seg) Then MemW[0:McbA(Seg - 1) + 1] := 0;
End;

{ Redimensionner le bloc Seg ; False (Max = taille possible) }
Function McbResize(Seg, Paras : LongInt; Var Max : LongInt) : Boolean;
Var M, Own : LongInt;
Begin
  McbResize := False;
  Max := 0;
  If Not McbValid(Seg) Then Exit;
  M := Seg - 1;
  Own := MemW[0:McbA(M) + 1];
  MemW[0:McbA(M) + 1] := 0;
  McbMerge(M);
  MemW[0:McbA(M) + 1] := Own;
  Max := MemW[0:McbA(M) + 3];
  If Max < Paras Then Exit;
  McbSplit(M, Paras);
  McbResize := True;
End;

Procedure McbFreeOwner(Owner : LongInt);
Var M : LongInt;
Begin
  M := VmFirstMcb;
  Repeat
    If Not (Mem[0:McbA(M)] In [Ord('M'), Ord('Z')]) Then Exit;
    If MemW[0:McbA(M) + 1] = Owner Then MemW[0:McbA(M) + 1] := 0;
    If Mem[0:McbA(M)] = Ord('Z') Then Exit;
    M := M + 1 + MemW[0:McbA(M) + 3];
  Until M >= $A000;
End;

{ ------------------------------------------------------------------ }
{ DOS : chemins, fichiers et poignees                                }
{ ------------------------------------------------------------------ }

{ unite DOS valide : FSACCESS peut la cacher ou la faire voir sur une
  autre unite (ou un repertoire) d'OS/2 }
Function VmDriveOk(D : LongInt) : Boolean;
Begin
  VmDriveOk := False;
  If (D < 0) Or (D > 25) Then Exit;
  { DOS_LASTDRIVE : derniere unite de la machine }
  If D >= VsLastDrv Then Exit;
  If FsaTgt[D] = '!' Then Exit;
  If FsaTgt[D] <> '' Then D := Ord(FsaTgt[D][1]) - 65;
  VmDriveOk := (GetLogicalDrives And (1 Shl D)) <> 0;
End;

{ Chemin complet (X:\...) d'un nom DOS }
Function VmFullPath(S : String) : String;
Var D, P : LongInt; R, Part : String;
Begin
  S := UpStr(Trim(S));
  For P := 1 To Length(S) Do If S[P] = '/' Then S[P] := '\';
  D := VmDrive;
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    D := Ord(S[1]) - 65;
    S := Copy(S, 3, 255);
  End;
  If (D < 0) Or (D > 25) Then D := VmDrive;
  If (S = '') Or (S[1] <> '\') Then S := VmDir[D] + '\' + S;
  R := '';
  While S <> '' Do
  Begin
    While (Length(S) > 0) And (S[1] = '\') Do S := Copy(S, 2, 255);
    If S = '' Then Break;
    P := Pos('\', S);
    If P > 0 Then
    Begin
      Part := Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 255);
    End
    Else
    Begin
      Part := S;
      S := '';
    End;
    While (Length(Part) > 0) And (Part[Length(Part)] = ' ') Do
      Part := Copy(Part, 1, Length(Part) - 1);
    If (Part = '.') Or (Part = '') Then Continue;
    If Part = '..' Then
    Begin
      P := Length(R);
      While (P > 0) And (R[P] <> '\') Do Dec(P);
      R := Copy(R, 1, P - 1);
      If P = 0 Then R := '';
      Continue;
    End;
    R := R + '\' + Part;
  End;
  If R = '' Then R := '\';
  VmFullPath := Chr(65 + D) + ':' + R;
End;

{ Chaine ASCIIZ de la machine -> chemin complet ; ecrit aussi en
  ASCIIZ dans VmTmp + K }
Function VmPathAt(Lin, K : LongInt) : String;
Var S : String;
Begin
  S := VmFullPath(PStr(Lin));
  PutPStr(VmTmp + K, S, 256);
  VmPathAt := S;
End;

{ Nom de peripherique (CON, NUL...) : 0 aucun, 1 CON, 2 NUL et
  autres, 3 inconnu du systeme (EMMXXXX0...) }
Function VmDevName(Path : String) : LongInt;
Var B : String; P : LongInt;
Begin
  B := BaseName(Path);
  P := Pos('.', B);
  If P > 0 Then B := Copy(B, 1, P - 1);
  VmDevName := 0;
  If B = 'CON' Then VmDevName := 1
  Else If (B = 'NUL') Or (B = 'PRN') Or (B = 'AUX') Or (B = 'LPT1') Or
     (B = 'LPT2') Or (B = 'LPT3') Or (B = 'COM1') Or (B = 'COM2') Or
     (B = 'COM3') Or (B = 'COM4') Or (B = 'CLOCK$') Then VmDevName := 2
  Else If ((B = 'EMMXXXX0') Or (B = 'EMMQXXX0')) And (VsEmsKB > 0) Then VmDevName := 2
  Else If B = 'XMSXXXX0' Then
    VmDevName := 2
  Else If B = '$MMXXXX0' Then VmDevName := 3;
End;

Function SftNew(H, Dev, Mode : LongInt) : LongInt;
Var I : LongInt;
Begin
  SftNew := -1;
  { DOS_FILES : nombre d'entrees de la table des fichiers du systeme }
  For I := 0 To Min(VsFiles, VmMaxSft) - 1 Do
    If SftRef[I] = 0 Then
    Begin
      SftH[I] := H; SftDev[I] := Dev; SftMode[I] := Mode;
      SftRef[I] := 1;
      SftNew := I;
      Exit;
    End;
  If Dev = 0 Then CloseHandle(H);
End;

Procedure SftRelease(S : LongInt);
Begin
  If (S < 0) Or (S >= VmMaxSft) Or (SftRef[S] <= 0) Then Exit;
  Dec(SftRef[S]);
  If (SftRef[S] = 0) And (SftDev[S] = 0) Then CloseHandle(SftH[S]);
End;

{ Table des fichiers du processus (JFT) : adresse de l'entree H }
Function VmJft(H : LongInt) : LongInt;
Var P : LongInt;
Begin
  VmJft := 0;
  P := VmLin(VmCurPsp, 0);
  If (H < 0) Or (H >= MemW[0:P + $32]) Then Exit;
  VmJft := VmLin(MemW[0:P + $36], MemW[0:P + $34] + H);
End;

Function VmSftOf(H : LongInt) : LongInt;
Var J : LongInt;
Begin
  VmSftOf := -1;
  J := VmJft(H And $FFFF);
  If J = 0 Then Exit;
  If (Mem[0:J] = $FF) Or (Mem[0:J] >= VmMaxSft) Then Exit;
  If SftRef[Mem[0:J]] <= 0 Then Exit;
  VmSftOf := Mem[0:J];
End;

{ Nouvelle poignee du processus pour l'entree S ; -1 : plus de place }
Function VmHNew(S : LongInt) : LongInt;
Var I, P, N : LongInt;
Begin
  VmHNew := -1;
  P := VmLin(VmCurPsp, 0);
  N := MemW[0:P + $32];
  For I := 0 To N - 1 Do
    If Mem[0:VmJft(I)] = $FF Then
    Begin
      Mem[0:VmJft(I)] := S;
      VmHNew := I;
      Exit;
    End;
End;

Procedure VmHClose(H : LongInt);
Var J : LongInt;
Begin
  J := VmJft(H);
  If J = 0 Then Exit;
  If Mem[0:J] <> $FF Then SftRelease(Mem[0:J]);
  Mem[0:J] := $FF;
End;

{ Erreur Win32 du noyau -> code d'erreur du DOS }
Function VmErrOf(Def : LongInt) : LongInt;
Var E : LongInt;
Begin
  E := LastError;
  Case E Of
    2, 3, 4, 5, 6, 8, 15, 16, 17, 18, 32, 33, 36, 80 : ;
    183 : E := 80;
    145 : E := 5;
  Else
    E := Def;
  End;
  VmErrOf := E;
End;

Procedure VmFail(E : LongInt);
Begin
  VmLastErr := E;
  VS(fEax, E);
  VmSetCF(True);
End;

{ Ouvrir un fichier (Disp de CreateFile) ; entree de la table ou -1
  (VmLastErr) }
Function VmOpen(Path : String; Mode, Disp : LongInt) : LongInt;
Var D, H, S : LongInt; Wr : Boolean;
Begin
  VmOpen := -1;
  D := VmDevName(Path);
  If D = 3 Then
  Begin
    VmLastErr := 2;
    Exit;
  End;
  If D > 0 Then
  Begin
    S := SftNew(0, D, Mode);
    VmOpen := S;
    If S < 0 Then VmLastErr := 4;
    Exit;
  End;
  Wr := ((Mode And 3) <> 0) Or (Disp <> 3);
  H := KOpenFile(Path, Wr, Disp);
  If (H = INVALID_HANDLE) And ((Mode And 3) = 2) And (Disp = 3) Then
  Begin
    { lecture et ecriture refusees (CD-ROM...) : lecture seule }
    H := KOpenFile(Path, False, 3);
    If H <> INVALID_HANDLE Then Mode := Mode And Not 3;
  End;
  If H = INVALID_HANDLE Then
  Begin
    VmLastErr := VmErrOf(2);
    Exit;
  End;
  S := SftNew(H, 0, Mode);
  VmOpen := S;
  If S < 0 Then VmLastErr := 4;
End;

Procedure VmOpenH(Path : String; Mode, Disp : LongInt);
Var S, H : LongInt;
Begin
  S := VmOpen(Path, Mode, Disp);
  If S < 0 Then
  Begin
    VmFail(VmLastErr);
    Exit;
  End;
  If (Mode And $80) <> 0 Then SftMode[S] := SftMode[S] Or $80;
  H := VmHNew(S);
  If H < 0 Then
  Begin
    SftRelease(S);
    VmFail(4);
    Exit;
  End;
  VS(fEax, H);
End;

{ ------------------------------------------------------------------ }
{ DOS : console                                                      }
{ ------------------------------------------------------------------ }

{ Ligne frappee au clavier avec echo (au plus Max caracteres) }
Function VmReadLine(Max : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  Repeat
    K := VmWaitKey;
    C := K And $FF;
    If C = 13 Then Break;
    If C = 8 Then
    Begin
      If Length(S) > 0 Then
      Begin
        S := Copy(S, 1, Length(S) - 1);
        VmTty(8); VmTty(32); VmTty(8);
      End;
    End
    Else If C = 27 Then
    Begin
      While Length(S) > 0 Do
      Begin
        S := Copy(S, 1, Length(S) - 1);
        VmTty(8); VmTty(32); VmTty(8);
      End;
    End
    Else If (C <> 0) And (C <> $E0) And (Length(S) < Max) Then
    Begin
      S := S + Chr(C);
      VmConOut(C);
    End;
  Until False;
  VmTty(13);
  VmReadLine := S;
End;

{ Lecture de CON (mode ligne) : N octets au plus }
Function VmConRead(Buf, N : LongInt) : LongInt;
Var I : LongInt;
Begin
  If Not VmLineOk Then
  Begin
    VmLine := VmReadLine(126) + #13#10;
    VmTty(10);
    VmLineOk := True;
  End;
  I := 0;
  While (I < N) And (VmLine <> '') Do
  Begin
    Mem[0:Buf + I] := Ord(VmLine[1]);
    VmLine := Copy(VmLine, 2, 255);
    Inc(I);
  End;
  If VmLine = '' Then VmLineOk := False;
  VmConRead := I;
End;

{ Lecture d'un caractere (AH=01h, 07h, 08h) }
Function VmGetCh : LongInt;
Var K : LongInt;
Begin
  If VmPendScan >= 0 Then
  Begin
    VmGetCh := VmPendScan;
    VmPendScan := -1;
    Exit;
  End;
  K := VmWaitKey;
  If ((K And $FF) = 0) Or (((K And $FF) = $E0) And (K > $FF)) Then
  Begin
    VmPendScan := K Shr 8;
    VmGetCh := 0;
  End
  Else VmGetCh := K And $FF;
End;

{ ------------------------------------------------------------------ }
{ DOS : PSP, chargement et fin des programmes                        }
{ ------------------------------------------------------------------ }

{ FCB non ouvert depuis le debut de la chaine S (nom de fichier) }
Procedure VmFcbName(F : LongInt; Var S : String);
Var I, K : LongInt;
Begin
  FillMem(F + 1, 11, 32);
  Mem[0:F] := 0;
  While (S <> '') And (S[1] In [' ', #9, ',', ';', '=']) Do S := Copy(S, 2, 255);
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    Mem[0:F] := Ord(UpCase(S[1])) - 64;
    S := Copy(S, 3, 255);
  End;
  I := 0; K := 0;
  While (S <> '') And Not (S[1] In [' ', #9, ',', ';', '=', '/', '\',
        #13]) Do
  Begin
    If S[1] = '.' Then K := 8
    Else If S[1] = '*' Then
    Begin
      If K < 8 Then While K < 8 Do
      Begin
        Mem[0:F + 1 + K] := Ord('?'); Inc(K);
      End
      Else While K < 11 Do
      Begin
        Mem[0:F + 1 + K] := Ord('?'); Inc(K);
      End;
    End
    Else If ((K < 8) And (S[1] <> '.')) Or ((K >= 8) And (K < 11)) Then
    Begin
      Mem[0:F + 1 + K] := Ord(UpCase(S[1]));
      Inc(K);
    End;
    S := Copy(S, 2, 255);
    Inc(I);
  End;
End;

{ Construire le PSP de Seg (bloc de Size paragraphes) }
Procedure VmMakePsp(Seg, Size, Env, Parent : LongInt; Tail : String);
Var P, PP, I, S, N : LongInt; T : String;
Begin
  P := VmLin(Seg, 0);
  FillMem(P, 256, 0);
  MemW[0:P] := $20CD;
  MemW[0:P + 2] := Seg + Size;
  Mem[0:P + 5] := $9A;
  MemW[0:P + 6] := VmCpmO; MemW[0:P + 8] := VmBios;
  MemL[0:P + $0A] := MemL[0:VmRam + $22 * 4];
  MemL[0:P + $0E] := MemL[0:VmRam + $23 * 4];
  MemL[0:P + $12] := MemL[0:VmRam + $24 * 4];
  MemW[0:P + $16] := Parent;
  FillMem(P + $18, 20, $FF);
  { fichiers herites du parent }
  If Parent <> 0 Then
  Begin
    PP := VmLin(Parent, 0);
    N := Min(20, MemW[0:PP + $32]);
    For I := 0 To N - 1 Do
    Begin
      S := Mem[0:VmLin(MemW[0:PP + $36], MemW[0:PP + $34] + I)];
      If (S < VmMaxSft) And (SftRef[S] > 0) And
         ((SftMode[S] And $80) = 0) Then
      Begin
        Mem[0:P + $18 + I] := S;
        Inc(SftRef[S]);
      End;
    End;
  End;
  MemW[0:P + $2C] := Env;
  MemW[0:P + $32] := 20;
  MemW[0:P + $34] := $18; MemW[0:P + $36] := Seg;
  MemL[0:P + $38] := -1;
  MemW[0:P + $40] := $0007;
  Mem[0:P + $50] := $CD; Mem[0:P + $51] := $21; Mem[0:P + $52] := $CB;
  If Length(Tail) > 126 Then Tail := Copy(Tail, 1, 126);
  T := Tail;
  VmFcbName(P + $5C, T);
  VmFcbName(P + $6C, T);
  Mem[0:P + $80] := Length(Tail);
  For I := 1 To Length(Tail) Do Mem[0:P + $80 + I] := Ord(Tail[I]);
  Mem[0:P + $81 + Length(Tail)] := 13;
End;

{ Taille (octets) des variables d'un environnement }
Function VmEnvLen(Seg : LongInt) : LongInt;
Var A, N : LongInt;
Begin
  A := VmLin(Seg, 0);
  N := 0;
  While (N < 32000) And Not ((Mem[0:A + N] = 0) And
        ((N = 0) Or (Mem[0:A + N - 1] = 0))) Do Inc(N);
  If N = 0 Then N := 1 Else N := N + 1;
  VmEnvLen := N;
End;

{ Charger le programme Path (EXEC) ; 0 ou code d'erreur du DOS.
  Mode 3 (recouvrement) : LoadSeg et Reloc ; sinon un PSP est cree. }
Function VmLoad(Path, Tail : String; EnvSeg, Mode, LoadSeg, Reloc : LongInt;
                Var Psp, Cs, Ip, Ss, Sp : LongInt) : LongInt;
Var H, Got, I, N, Hdr, Img, MinA, MaxA, Need, Want, Max, Seg, Env,
    EnvN, Base, R, A, FSize : LongInt; Exe, Sh : Boolean; Nm : String;
Begin
  VmLoad := 2;
  Psp := 0;
  H := KOpenFile(Path, False, 3);
  { pas de COMMAND.COM : l'interpreteur integre }
  Sh := (H = INVALID_HANDLE) And (Mode <> 3) And
        (UpStr(BaseName(Path)) = 'COMMAND.COM');
  If (H = INVALID_HANDLE) And Not Sh Then
  Begin
    VmLoad := VmErrOf(2);
    Exit;
  End;
  FillMem(VmTmp, 64, 0);
  Got := 0;
  If Sh Then FSize := 16
  Else
  Begin
    FSize := GetFileSize(H, 0);
    KReadFile(H, VmTmp, 32, Got);
  End;
  Exe := (Got >= 28) And ((MemW[0:VmTmp] = $5A4D) Or
                          (MemW[0:VmTmp] = $4D5A));
  If Exe Then
  Begin
    Hdr := MemW[0:VmTmp + 8] * 16;
    Img := MemW[0:VmTmp + 4] * 512;
    If MemW[0:VmTmp + 2] <> 0 Then Img := Img - 512 + MemW[0:VmTmp + 2];
    Img := Img - Hdr;
    If Img > FSize - Hdr Then Img := FSize - Hdr;
    MinA := MemW[0:VmTmp + 10];
    MaxA := MemW[0:VmTmp + 12];
    If (MinA = 0) And (MaxA = 0) Then MaxA := $FFFF;
  End
  Else
  Begin
    Hdr := 0;
    Img := FSize;
    If Img > $FF00 Then
    Begin
      If Not Sh Then CloseHandle(H);
      VmLoad := 11;
      Exit;
    End;
    MinA := $1000 - ((Img + 15) Shr 4);
    MaxA := $FFFF;
    If Sh Then
    Begin
      MinA := $F0; MaxA := $F0;
    End;
  End;
  If Img < 0 Then
  Begin
    If Not Sh Then CloseHandle(H);
    VmLoad := 11;
    Exit;
  End;
  { recouvrement : chargement sans PSP }
  If Mode = 3 Then
  Begin
    Base := LoadSeg;
    R := Reloc;
  End
  Else
  Begin
    { environnement : variables, mot 1, nom complet du programme }
    If EnvSeg = 0 Then EnvSeg := MemW[0:VmLin(VmCurPsp, $2C)];
    EnvN := VmEnvLen(EnvSeg);
    Env := McbAlloc((EnvN + 3 + Length(Path) + 15) Shr 4, 1, Max);
    If Env = 0 Then
    Begin
      If Not Sh Then CloseHandle(H);
      VmLoad := 8;
      Exit;
    End;
    MoveMem(VmLin(EnvSeg, 0), VmLin(Env, 0), EnvN);
    MemW[0:VmLin(Env, EnvN)] := 1;
    PutPStr(VmLin(Env, EnvN + 2), Path, 128);
    { bloc du programme : le plus grand possible, au plus MaxAlloc }
    Need := ((Img + 15) Shr 4) + $10 + MinA;
    Want := ((Img + 15) Shr 4) + $10 + MaxA;
    If Want > $FFFF Then Want := $FFFF;
    McbAlloc($FFFF, 0, Max);
    If Max < Need Then
    Begin
      McbFree(Env);
      If Not Sh Then CloseHandle(H);
      VmLoad := 8;
      Exit;
    End;
    If Want > Max Then Want := Max;
    Seg := McbAlloc(Want, 1, Max);
    If Seg = 0 Then
    Begin
      McbFree(Env);
      If Not Sh Then CloseHandle(H);
      VmLoad := 8;
      Exit;
    End;
    MemW[0:McbA(Seg - 1) + 1] := Seg;
    MemW[0:McbA(Env - 1) + 1] := Seg;
    Nm := BaseName(Path);
    If Pos('.', Nm) > 0 Then Nm := Copy(Nm, 1, Pos('.', Nm) - 1);
    FillMem(McbA(Seg - 1) + 8, 8, 0);
    For I := 1 To Min(8, Length(Nm)) Do
      Mem[0:McbA(Seg - 1) + 7 + I] := Ord(Nm[I]);
    VmMakePsp(Seg, Want, Env, VmCurPsp, Tail);
    Psp := Seg;
    If Exe Then Base := Seg + $10 Else Base := Seg;
    R := Base;
  End;
  { image }
  If Exe Then
  Begin
    SetFilePointer(H, Hdr, 0, 0);
    KReadFile(H, VmLin(Base, 0), Img, Got);
    N := MemW[0:VmTmp + 6];
    If N > 0 Then
    Begin
      I := VmHeapOwn; VmHeapOwn := 0;
      A := VmKAlloc(N * 4);
      VmHeapOwn := I;
      If A <> 0 Then
      Begin
        SetFilePointer(H, MemW[0:VmTmp + $18], 0, 0);
        KReadFile(H, A, N * 4, Got);
        For I := 0 To N - 1 Do
          VmPutW(Base + MemW[0:A + I * 4 + 2], MemW[0:A + I * 4],
                 VmGetW(Base + MemW[0:A + I * 4 + 2], MemW[0:A + I * 4]) +
                 R);
        VmKFree(A);
      End;
    End;
    Cs := (Base + MemW[0:VmTmp + $16]) And $FFFF;
    Ip := MemW[0:VmTmp + $14];
    Ss := (Base + MemW[0:VmTmp + $0E]) And $FFFF;
    Sp := MemW[0:VmTmp + $10];
  End
  Else
  Begin
    If Sh Then
    Begin
      { HLT ; INT 21h ; JMP 100h ; signature ; mode (1 : /C) }
      A := VmLin(Base, $100);
      MemL[0:A] := $EB21CDF4; Mem[0:A + 4] := $FB;
      MemL[0:A + 5] := ShSig;
      Nm := UpStr(Trim(Tail));
      Mem[0:A + $10] := Ord(Copy(Nm, 1, 2) = '/C');
      Mem[0:A + $11] := 0;
    End
    Else
    Begin
      SetFilePointer(H, 0, 0, 0);
      If Mode = 3 Then KReadFile(H, VmLin(Base, 0), Img, Got)
      Else KReadFile(H, VmLin(Base, $100), Img, Got);
    End;
    Cs := Base; Ip := $100; Ss := Base;
    If Mode <> 3 Then
    Begin
      If MemW[0:VmLin(Psp, 2)] - Psp >= $1000 Then Sp := $FFFE
      Else Sp := (MemW[0:VmLin(Psp, 2)] - Psp) * 16 - 2;
      VmPutW(Ss, Sp, 0);
    End;
  End;
  If Not Sh Then CloseHandle(H);
  VmLoad := 0;
End;

{ Registres de l'appelant de l'INT 21h sauves sous sa pile ; le PSP
  courant garde SS:SP (comme MS-DOS, pour le retour d'un EXEC) }
Procedure VmDosSave;
Var Ss, Sp, P : LongInt;
Begin
  Ss := VR(fSs); Sp := (VR(fEsp) - 18) And $FFFF;
  VmPutW(Ss, Sp, VR(fEs));
  VmPutW(Ss, Sp + 2, VR(fDs));
  VmPutW(Ss, Sp + 4, VR(fEbp));
  VmPutW(Ss, Sp + 6, VR(fEdi));
  VmPutW(Ss, Sp + 8, VR(fEsi));
  VmPutW(Ss, Sp + 10, VR(fEdx));
  VmPutW(Ss, Sp + 12, VR(fEcx));
  VmPutW(Ss, Sp + 14, VR(fEbx));
  VmPutW(Ss, Sp + 16, VR(fEax));
  P := VmLin(VmCurPsp, 0);
  MemW[0:P + $2E] := Sp;
  MemW[0:P + $30] := Ss;
End;

{ Fin du programme courant (AH=4Ch, 31h, INT 20h, 27h) }
Procedure DpEnd; Forward;

Procedure VmTerminate(Code : LongInt; Tsr : Boolean; Keep : LongInt);
Var Child, Parent, P, I, Ss, Sp, Max : LongInt;
Begin
  { client DPMI : retour au mode reel }
  If VmDpmi And (VmCurPsp = VmDpmiPsp) And Not Tsr Then DpEnd;
  VmPM := False;
  VSeg(fFs, 0); VSeg(fGs, 0);
  Child := VmCurPsp;
  P := VmLin(Child, 0);
  Parent := MemW[0:P + $16];
  VmRetCode := Code And $FF;
  If Tsr Then VmRetCode := VmRetCode Or $300;
  MemL[0:VmRam + $22 * 4] := MemL[0:P + $0A];
  MemL[0:VmRam + $23 * 4] := MemL[0:P + $0E];
  MemL[0:VmRam + $24 * 4] := MemL[0:P + $12];
  If Tsr Then
  Begin
    If Keep < 6 Then Keep := 6;
    McbResize(Child, Keep, Max);
  End
  Else
  Begin
    For I := 0 To MemW[0:P + $32] - 1 Do VmHClose(I);
    McbFreeOwner(Child);
  End;
  If (Parent = VmRootPsp) Or (Parent = Child) Or (Parent = 0) Then
    VmQuit(Code And $FF);
  VmCurPsp := Parent;
  VmDta := (Parent Shl 16) Or $80; VmDtaPM := False;
  { pile du parent sauvee a son dernier appel du DOS }
  P := VmLin(Parent, 0);
  Ss := MemW[0:P + $30]; Sp := MemW[0:P + $2E];
  VSeg(fSs, Ss);
  VSeg(fEs, VmGetW(Ss, Sp));
  VSeg(fDs, VmGetW(Ss, Sp + 2));
  VS(fEbp, VmGetW(Ss, Sp + 4));
  VS(fEdi, VmGetW(Ss, Sp + 6));
  VS(fEsi, VmGetW(Ss, Sp + 8));
  VS(fEdx, VmGetW(Ss, Sp + 10));
  VS(fEcx, VmGetW(Ss, Sp + 12));
  VS(fEbx, VmGetW(Ss, Sp + 14));
  VS(fEax, VmGetW(Ss, Sp + 16));
  VS(fEsp, Sp + 18 + 6);
  VmLoadFlags(VmGetW(Ss, Sp + 22) Or $200);
  I := MemL[0:VmLin(Child, $0A)];
  VmGoto(I Shr 16, I And $FFFF);
  VmSetCF(False);
  VmNoIret := True;
End;

{ ------------------------------------------------------------------ }
{ APPEND : repertoires de donnees des programmes DOS                   }
{ ------------------------------------------------------------------ }
{ Comme la commande APPEND d'OS/2 (et de MS-DOS 3.3 a 6.22) : un
  programme DOS qui ouvre un fichier (INT 21h 3Dh) absent du repertoire
  courant le trouve aussi dans les repertoires de la liste. /X:ON etend la
  recherche a l'EXEC (4Bh) et a la recherche de fichiers (4Eh) ;
  /PATH:ON l'etend aux noms qui ont deja une unite ou un chemin. La liste
  est commune aux sessions DOS : la commande APPEND (APPEND.EXE dans une
  session OS/2, APPEND de COMMAND.COM dans une session DOS) la change par
  KrnTaskCtl 90/91 ; /E la copie aussi dans la variable APPEND de
  l'environnement. }
{ (variables VmAppDirs, VmAppX, VmAppPath : partie 6, avant KrnTaskCtl) }

{ I-eme repertoire (1, 2...) de la liste, termine par \ ; '' apres le
  dernier }
Function VmAppDir(I : LongInt) : String;
Var S : String; P : LongInt;
Begin
  S := VmAppDirs;
  While I > 1 Do
  Begin
    P := Pos(';', S);
    If P = 0 Then S := '' Else S := Copy(S, P + 1, 255);
    Dec(I);
  End;
  P := Pos(';', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  S := Trim(S);
  If (S <> '') And Not (S[Length(S)] In ['\', ':']) Then S := S + '\';
  VmAppDir := S;
End;

{ Le nom Raw (tel que le programme le donne) peut-il passer par APPEND ? }
Function VmAppOk(Const Raw : String) : Boolean;
Begin
  VmAppOk := (VmAppDirs <> '') And (Raw <> '') And
             (VmAppPath Or ((Pos('\', Raw) = 0) And (Pos(':', Raw) = 0) And (Pos('/', Raw) = 0)));
End;

{ Chemin complet du fichier a ouvrir : Full s'il existe, sinon le premier
  fichier du meme nom dans un repertoire d'APPEND, sinon Full }
Function VmAppOpen(Const Raw, Full : String) : String;
Var I, A : LongInt; D, F : String;
Begin
  VmAppOpen := Full;
  If Not VmAppOk(Raw) Then Exit;
  PutPStr(LongInt(@VmAppBuf), Full, 256);
  If GetFileAttributesA(LongInt(@VmAppBuf)) <> -1 Then Exit;
  For I := 1 To 32 Do
  Begin
    D := VmAppDir(I);
    If D = '' Then Exit;
    F := VmFullPath(D + BaseName(Raw));
    PutPStr(LongInt(@VmAppBuf), F, 256);
    A := GetFileAttributesA(LongInt(@VmAppBuf));
    If (A <> -1) And ((A And $10) = 0) Then
    Begin
      VmAppOpen := F;
      Exit;
    End;
  End;
End;

{ AH=4Bh : EXEC }
Procedure VmExec;
Var AL, Pb, Err, Psp, Cs, Ip, Ss, Sp, T, I : LongInt; Path, Tail : String;
Begin
  AL := VRL(fEax);
  Path := VmFullPath(PStr(VmPtr(fDs, fEdx)));
  { APPEND /X:ON : programme cherche aussi dans les repertoires d'APPEND }
  If VmAppX Then Path := VmAppOpen(PStr(VmPtr(fDs, fEdx)), Path);
  TraceEv(7, 2, 'execution ' + Path);
  Pb := VmPtr(fEs, fEbx);
  If AL = 3 Then
  Begin
    Err := VmLoad(Path, '', 0, 3, MemW[0:Pb], MemW[0:Pb + 2], Psp, Cs, Ip,
                  Ss, Sp);
    If Err <> 0 Then VmFail(Err) Else VmSetCF(False);
    Exit;
  End;
  If (AL <> 0) And (AL <> 1) Then
  Begin
    VmFail(1);
    Exit;
  End;
  T := MemL[0:Pb + 2];
  T := VmLin(T Shr 16, T And $FFFF);
  Tail := '';
  For I := 1 To Mem[0:T] Do
    If Mem[0:T + I] <> 13 Then Tail := Tail + Chr(Mem[0:T + I]);
  Err := VmLoad(Path, Tail, MemW[0:Pb], AL, 0, 0, Psp, Cs, Ip, Ss, Sp);
  If Err <> 0 Then
  Begin
    VmFail(Err);
    Exit;
  End;
  { FCB fournis par l'appelant }
  T := MemL[0:Pb + 6];
  If (T <> 0) And (T <> -1) Then
    MoveMem(VmLin(T Shr 16, T And $FFFF), VmLin(Psp, $5C), 16);
  T := MemL[0:Pb + 10];
  If (T <> 0) And (T <> -1) Then
    MoveMem(VmLin(T Shr 16, T And $FFFF), VmLin(Psp, $6C), 16);
  { retour au parent : l'instruction qui suit son INT 21h }
  I := (VmGetW(VR(fSs), VR(fEsp) + 2) Shl 16) Or VmGetW(VR(fSs), VR(fEsp));
  MemL[0:VmLin(Psp, $0A)] := I;
  MemL[0:VmRam + $22 * 4] := I;
  VmCurPsp := Psp;
  VmDta := (Psp Shl 16) Or $80; VmDtaPM := False;
  If AL = 1 Then
  Begin
    Sp := (Sp - 2) And $FFFF;
    VmPutW(Ss, Sp, 0);
    MemW[0:Pb + $0E] := Sp; MemW[0:Pb + $10] := Ss;
    MemW[0:Pb + $12] := Ip; MemW[0:Pb + $14] := Cs;
    VmSetCF(False);
    Exit;
  End;
  VSeg(fSs, Ss); VS(fEsp, Sp);
  VSeg(fDs, Psp); VSeg(fEs, Psp);
  VS(fEax, 0); VS(fEbx, 0); VS(fEcx, $FF); VS(fEdx, Psp);
  VS(fEsi, Ip); VS(fEdi, Sp); VS(fEbp, $091C);
  VmGoto(Cs, Ip);
  VmIF := True;
  VmSetCF(False);
  VmNoIret := True;
End;

{ ------------------------------------------------------------------ }
{ DOS : recherche des fichiers (AH=4Eh, 4Fh)                          }
{ ------------------------------------------------------------------ }
{ DTA : +0 'P', +1 recherche, +2 numero, +12 attributs demandes ;
  +15h attributs, +16h heure, +18h date, +1Ah taille, +1Eh nom }

Procedure VmFindStep(Dta : LongInt; First : Boolean);
Var H, K, Fd, Ok, A, Mask, D, T : LongInt; S : String;
Begin
  Fd := VmTmp + 512;
  If First Then
  Begin
    Mask := VR(fEcx) And $FF;
    If Mask = 8 Then
    Begin
      VmFail(18);
      Exit;
    End;
    S := VmPathAt(VmPtr(fDs, fEdx), 0);
    H := FindFirstFileA(VmTmp, Fd);
    { APPEND /X:ON : le modele est aussi cherche dans les repertoires
      d'APPEND }
    If (H = INVALID_HANDLE) And VmAppX And VmAppOk(PStr(VmPtr(fDs, fEdx))) Then
    Begin
      K := 1;
      While (H = INVALID_HANDLE) And (VmAppDir(K) <> '') And (K <= 32) Do
      Begin
        PutPStr(VmTmp, VmFullPath(VmAppDir(K) + BaseName(PStr(VmPtr(fDs, fEdx)))), 256);
        H := FindFirstFileA(VmTmp, Fd);
        If H <> INVALID_HANDLE Then S := PStr(VmTmp);
        Inc(K);
      End;
      If H = INVALID_HANDLE Then PutPStr(VmTmp, S, 256);
    End;
    If H = INVALID_HANDLE Then
    Begin
      { aucun fichier : 12h si le repertoire existe, sinon 03h }
      PutPStr(VmTmp + 256, ParentDir(S), 256);
      If (Length(ParentDir(S)) = 3) Or
         ((GetFileAttributesA(VmTmp + 256) <> -1) And
          ((GetFileAttributesA(VmTmp + 256) And $10) <> 0)) Then
        VmFail(18)
      Else VmFail(3);
      Exit;
    End;
    { une recherche par entree de la table ; la plus ancienne est
      fermee quand la table est pleine }
    K := VmFindNext;
    VmFindNext := (VmFindNext + 1) Mod VmMaxFind;
    If VmFindH[K] <> 0 Then FindClose(VmFindH[K]);
    Inc(VmFindCnt);
    VmFindH[K] := H; VmFindSeq[K] := VmFindCnt And $FFFF;
    Mem[0:Dta] := Ord('P'); Mem[0:Dta + 1] := K;
    MemW[0:Dta + 2] := VmFindSeq[K];
    Mem[0:Dta + 12] := Mask;
    Ok := 1;
  End
  Else
  Begin
    K := Mem[0:Dta + 1];
    If (Mem[0:Dta] <> Ord('P')) Or (K >= VmMaxFind) Or
       (VmFindH[K] = 0) Or (MemW[0:Dta + 2] <> VmFindSeq[K]) Then
    Begin
      VmFail(18);
      Exit;
    End;
    H := VmFindH[K];
    Mask := Mem[0:Dta + 12];
    Ok := FindNextFileA(H, Fd);
  End;
  While Ok <> 0 Do
  Begin
    A := MemL[0:Fd] And $3F;
    S := PStr(Fd + 304);
    If S = '' Then S := PStr(Fd + 44);
    S := UpStr(S);
    If ((A And $16 And Not Mask) = 0) And (Length(S) <= 12) Then
    Begin
      Mem[0:Dta + $15] := A;
      D := 0; T := 0;
      FileTimeToDosDateTime(Fd + 20, LongInt(@D), LongInt(@T));
      MemW[0:Dta + $16] := T; MemW[0:Dta + $18] := D;
      MemL[0:Dta + $1A] := MemL[0:Fd + 32];
      FillMem(Dta + $1E, 13, 0);
      PutPStr(Dta + $1E, S, 13);
      VmSetCF(False);
      Exit;
    End;
    Ok := FindNextFileA(H, Fd);
  End;
  FindClose(H);
  VmFindH[K] := 0;
  VmFail(18);
End;

{ ------------------------------------------------------------------ }
{ Interpreteur de commandes integre (COMMAND.COM)                     }
{ ------------------------------------------------------------------ }
{ COMSPEC designe C:\COMMAND.COM ; sans ce fichier (l'Invite MS-DOS de
  OS/2-0, CMD.EXE, est un programme 32 bits), EXEC charge un
  interpreteur integre :
  un .COM de 5 octets (HLT ; INT 21h ; JMP 100h) dont le HLT donne la
  main au moniteur. Les commandes internes sont executees ici ; pour
  un programme, le moniteur prepare un EXEC (AX=4B00h) que l'INT 21h
  suivant execute ; a la fin du programme, le JMP ramene au HLT, donc a
  l'invite. COMMAND /C commande execute une commande puis se termine
  (outils de l'EDI de Turbo Pascal, commande Fichier > DOS shell). }

Function VmIsShell(Cs, Ip : LongInt) : Boolean;
Begin
  VmIsShell := (Ip = $100) And (MemL[0:VmLin(Cs, $105)] = ShSig);
End;

Function ShCurDir : String;
Begin
  If VmDir[VmDrive] = '' Then ShCurDir := Chr(65 + VmDrive) + ':\'
  Else ShCurDir := Chr(65 + VmDrive) + ':' + VmDir[VmDrive];
End;

{ Premier mot de S (retire de S) }
Function ShWord(Var S : String) : String;
Var P : LongInt;
Begin
  S := Trim(S);
  P := 1;
  While (P <= Length(S)) And Not (S[P] In [' ', #9, '/', ',', ';', '=']) Do
    Inc(P);
  If (P = 1) And (P <= Length(S)) Then P := 2;
  ShWord := Copy(S, 1, P - 1);
  S := Trim(Copy(S, P, 255));
End;

{ Variable de l'environnement du processus courant }
Function ShEnv(Const Name : String) : String;
Var A, N : LongInt; T : String;
Begin
  ShEnv := '';
  A := VmLin(MemW[0:VmLin(VmCurPsp, $2C)], 0);
  N := 0;
  While (N < 32000) And (Mem[0:A + N] <> 0) Do
  Begin
    T := PStr(A + N);
    If UpStr(Copy(T, 1, Length(Name) + 1)) = Name + '=' Then
    Begin
      ShEnv := Copy(T, Length(Name) + 2, 255);
      Exit;
    End;
    While Mem[0:A + N] <> 0 Do Inc(N);
    Inc(N);
  End;
End;

Function ShExists(Const F : String; Var Attr : LongInt) : Boolean;
Begin
  PutPStr(VmTmp + 512, F, 256);
  Attr := GetFileAttributesA(VmTmp + 512);
  ShExists := Attr <> -1;
End;

{ Programme N : repertoire courant puis chemins de PATH }
Function ShExt(I : LongInt) : String;
Begin
  If I = 0 Then ShExt := '.COM' Else If I = 1 Then ShExt := '.EXE' Else ShExt := '.BAT';
End;

Function ShFindProg(N : String) : String;
Var Dirs, D, F : String; I, P, A : LongInt;
Begin
  ShFindProg := '';
  N := UpStr(N);
  Dirs := '';
  If (Pos('\', N) = 0) And (Pos(':', N) = 0) Then Dirs := ShEnv('PATH');
  D := '';
  Repeat
    If D = '' Then F := VmFullPath(N)
    Else
    Begin
      If D[Length(D)] <> '\' Then D := D + '\';
      F := VmFullPath(D + N);
    End;
    If Pos('.', BaseName(F)) > 0 Then
    Begin
      If ShExists(F, A) And ((A And $10) = 0) Then
      Begin
        ShFindProg := F;
        Exit;
      End;
    End
    Else
      For I := 0 To 2 Do
        If ShExists(F + ShExt(I), A) And ((A And $10) = 0) Then
        Begin
          ShFindProg := F + ShExt(I);
          Exit;
        End;
    If Dirs = '' Then Exit;
    P := Pos(';', Dirs);
    If P = 0 Then P := Length(Dirs) + 1;
    D := Trim(Copy(Dirs, 1, P - 1));
    Dirs := Copy(Dirs, P + 1, 255);
  Until D = '';
End;

Function ShPad(S : String; N : LongInt; Left : Boolean) : String;
Begin
  While Length(S) < N Do
    If Left Then S := ' ' + S Else S := S + ' ';
  ShPad := S;
End;

{ Nombre avec separateur des milliers }
Function ShNum(V : LongInt) : String;
Var S, R : String; I : LongInt;
Begin
  S := IntStr(V);
  R := '';
  For I := Length(S) DownTo 1 Do
  Begin
    R := S[I] + R;
    If ((Length(S) - I) Mod 3 = 2) And (I > 1) Then R := ' ' + R;
  End;
  ShNum := R;
End;

{ MEM de la session DOS : /C (/CLASSIFY) programmes et leur memoire,
  /D (/DEBUG) chaque bloc (MCB) avec son genre, /F (/FREE) blocs libres,
  /M nom (/MODULE) blocs d'un programme, /P (/PAGE) accepte (sortie
  continue dans la session) }
Procedure ShMem(Arg : String);
Var U, W, Nm, Md : String; Opt, M, I, Own, Sz, N, Tot : LongInt; C : Char;

  Function McbName(Seg : LongInt) : String;
  Var R : String; J : LongInt; B : Byte;
  Begin
    R := '';
    For J := 0 To 7 Do
    Begin
      B := Mem[0:McbA(Seg) + 8 + J];
      If (B < 33) Or (B > 126) Then Break;
      R := R + Chr(B);
    End;
    McbName := R;
  End;

  { nom du proprietaire : nom du MCB qui precede son PSP }
  Function OwnerName(Own : LongInt) : String;
  Begin
    If Own = 0 Then OwnerName := VmL('(libre)', '(free)', '(frei)', '(libero)', '(libre)')
    Else If Own = 8 Then OwnerName := 'IO/DOS'
    Else If Own = VmRootPsp Then OwnerName := 'COMMAND'
    Else If (Own > 1) And (Own < $A000) And (Mem[0:McbA(Own - 1)] In [Ord('M'), Ord('Z')]) And
            (McbName(Own - 1) <> '') Then OwnerName := McbName(Own - 1)
    Else OwnerName := HexStr(Own, 4);
  End;

Begin
  U := UpStr(Arg);
  For I := 1 To Length(U) Do
    If U[I] = ':' Then U[I] := ' ';
  Opt := 0; Md := '';
  While U <> '' Do
  Begin
    W := ShWord(U);
    If W = '/' Then
    Begin
      W := ShWord(U);
      If (W = 'C') Or (W = 'CLASSIFY') Then Opt := Opt Or 1
      Else If (W = 'D') Or (W = 'DEBUG') Then Opt := Opt Or 2
      Else If (W = 'F') Or (W = 'FREE') Then Opt := Opt Or 4
      Else If (W = 'M') Or (W = 'MODULE') Then
      Begin
        Opt := Opt Or 8;
        Md := ShWord(U);
      End
      Else If (W = 'P') Or (W = 'PAGE') Then Opt := Opt Or 16;
    End;
  End;
  If (Opt And 15) = 0 Then Exit;
  If (Opt And 8) <> 0 Then
    VmConStr(#13#10 + VmL('Module ', 'Module ', 'Modul ', 'Modulo ', 'Modulo ') + Md + ' :'#13#10)
  Else If (Opt And 4) <> 0 Then
    VmConStr(#13#10 + VmL('Memoire conventionnelle libre :', 'Free conventional memory:',
             'Freier konventioneller Speicher:', 'Memoria convenzionale libera:',
             'Memoria convencional libre:') + #13#10)
  Else If (Opt And 2) <> 0 Then
    VmConStr(#13#10 + VmL('Segment  Taille     Proprio  Genre', 'Segment  Size       Owner    Type',
             'Segment  Groesse    Besitzer Art', 'Segmento Dimensione Propr.   Tipo',
             'Segmento Tamano     Propiet. Tipo') + #13#10 +
             '-------  ---------  -------  -----------------'#13#10)
  Else
    VmConStr(#13#10 + VmL('Programme   Segment  Taille', 'Name        Segment  Size',
             'Name        Segment  Groesse', 'Nome        Segmento Dimensione',
             'Nombre      Segmento Tamano') + #13#10 +
             '----------  -------  ---------'#13#10);
  M := VmFirstMcb; N := 0; Tot := 0;
  Repeat
    C := Chr(Mem[0:McbA(M)]);
    If Not (C In ['M', 'Z']) Then Break;
    Own := MemW[0:McbA(M) + 1];
    Sz := MemW[0:McbA(M) + 3] * 16;
    Nm := OwnerName(Own);
    If (Opt And 8) <> 0 Then
    Begin
      If (Own <> 0) And (UpStr(Nm) = Md) Then
      Begin
        If Own = M + 1 Then W := VmL('programme', 'program', 'Programm', 'programma', 'programa')
        Else If (Own < $A000) And (MemW[0:McbA(Own - 1) + 16 + $2C] = M + 1) Then
          W := VmL('environnement', 'environment', 'Umgebung', 'ambiente', 'entorno')
        Else W := VmL('donnees', 'data', 'Daten', 'dati', 'datos');
        VmConStr('  ' + HexStr(M + 1, 4) + 'h  ' + ShPad(ShNum(Sz), 9, True) + '  ' + W + #13#10);
        Tot := Tot + Sz; Inc(N);
      End;
    End
    Else If (Opt And 4) <> 0 Then
    Begin
      If Own = 0 Then
      Begin
        VmConStr('  ' + HexStr(M + 1, 4) + 'h  ' + ShPad(ShNum(Sz), 9, True) + #13#10);
        Tot := Tot + Sz; Inc(N);
      End;
    End
    Else If (Opt And 2) <> 0 Then
    Begin
      If Own = 0 Then W := VmL('libre', 'free', 'frei', 'libero', 'libre')
      Else If Own = M + 1 Then W := VmL('programme ', 'program ', 'Programm ', 'programma ', 'programa ') + McbName(M)
      Else If (Own < $A000) And (Own > 1) And (MemW[0:McbA(Own - 1) + 16 + $2C] = M + 1) Then
        W := VmL('environnement de ', 'environment of ', 'Umgebung von ', 'ambiente di ', 'entorno de ') + Nm
      Else W := VmL('donnees de ', 'data of ', 'Daten von ', 'dati di ', 'datos de ') + Nm;
      VmConStr('  ' + HexStr(M + 1, 4) + 'h  ' + ShPad(ShNum(Sz), 9, True) + '  ' +
               HexStr(Own, 4) + 'h   ' + W + #13#10);
      Tot := Tot + Sz; Inc(N);
    End
    Else If Own <> 0 Then
    Begin
      VmConStr(ShPad(Nm, 10, False) + '  ' + HexStr(M + 1, 4) + 'h  ' + ShPad(ShNum(Sz), 9, True) + #13#10);
      Tot := Tot + Sz; Inc(N);
    End;
    If C = 'Z' Then Break;
    M := M + 1 + MemW[0:McbA(M) + 3];
  Until M >= $A000;
  VmConStr(VmL('Total : ', 'Total: ', 'Summe: ', 'Totale: ', 'Total: ') + ShNum(Tot) +
           VmL(' octets dans ', ' bytes in ', ' Bytes in ', ' byte in ', ' bytes en ') + ShNum(N) +
           VmL(' bloc(s)', ' block(s)', ' Block(en)', ' blocco/i', ' bloque(s)') + #13#10);
End;

Function Dig2(V : LongInt) : String;
Begin
  Dig2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Procedure ShDir(Arg : String);
Var H, Fd, Ok, N, Tot, A, D, T, P, Spc : LongInt; S, Nm, Ex : String;
Begin
  While (Arg <> '') And (Arg[1] = '/') Do ShWord(Arg);
  S := VmFullPath(Arg);
  { lettre cachee par FSACCESS (ou absente) }
  If Not VmDriveOk(Ord(S[1]) - 65) Then
  Begin
    VmConStr(VmL('Lecteur non valide', 'Invalid drive specification',
                 'Laufwerk ungueltig', 'Unita non valida',
                 'Unidad no valida') + #13#10);
    Exit;
  End;
  If (Arg = '') Or (ShExists(S, A) And ((A And $10) <> 0)) Then
  Begin
    If S[Length(S)] <> '\' Then S := S + '\';
    S := S + '*.*';
  End
  Else If Pos('.', BaseName(S)) = 0 Then S := S + '.*';
  VmConStr(VmL(' R'#130'pertoire de ', ' Directory of ', ' Verzeichnis von ',
             ' Directory di ', ' Directorio de ') + ParentDir(S) +
           #13#10#13#10);
  Fd := VmTmp + 512;
  PutPStr(VmTmp, S, 256);
  H := FindFirstFileA(VmTmp, Fd);
  N := 0; Tot := 0;
  Ok := Ord(H <> INVALID_HANDLE);
  While Ok <> 0 Do
  Begin
    Nm := UpStr(PStr(Fd + 304));
    If Nm = '' Then Nm := UpStr(PStr(Fd + 44));
    A := MemL[0:Fd];
    If (A And 6) = 0 Then
    Begin
      Ex := '';
      P := Pos('.', Nm);
      If (P > 1) Then
      Begin
        Ex := Copy(Nm, P + 1, 3);
        Nm := Copy(Nm, 1, P - 1);
      End;
      S := ShPad(Copy(Nm, 1, 8), 9, False) + ShPad(Ex, 4, False);
      If (A And $10) <> 0 Then S := S + '<REP>         '
      Else
      Begin
        S := S + ShPad(ShNum(MemL[0:Fd + 32]), 13, True) + ' ';
        Tot := Tot + MemL[0:Fd + 32];
      End;
      D := 0; T := 0;
      FileTimeToDosDateTime(Fd + 20, LongInt(@D), LongInt(@T));
      S := S + ' ' + Dig2(D And 31) + '/' + Dig2((D Shr 5) And 15) + '/' +
           Dig2(((D Shr 9) + 80) Mod 100) + '  ' +
           ShPad(IntStr(T Shr 11), 2, True) + ':' + Dig2((T Shr 5) And 63);
      VmConStr(S + #13#10);
      Inc(N);
    End;
    Ok := FindNextFileA(H, Fd);
  End;
  If H <> INVALID_HANDLE Then FindClose(H);
  VmConStr(ShPad(IntStr(N), 9, True) + VmL(' fichier(s) ', ' file(s) ',
           ' Datei(en) ', ' file ', ' archivo(s) ') +
           ShPad(ShNum(Tot), 14, True) + VmL(' octets', ' bytes', ' Bytes',
           ' byte', ' bytes') + #13#10);
  PutPStr(VmTmp, Chr(65 + VmDrive) + ':\', 8);
  If GetDiskFreeSpaceA(VmTmp, VmTmp + 16, VmTmp + 20, VmTmp + 24,
                       VmTmp + 28) <> 0 Then
  Begin
    Spc := MemL[0:VmTmp + 16] * MemL[0:VmTmp + 20];
    If MemL[0:VmTmp + 24] < $7FFFFFFF Div Max(Spc, 1) Then
      VmConStr(ShPad(ShNum(MemL[0:VmTmp + 24] * Spc), 39, True) +
               VmL(' octets libres', ' bytes free', ' Bytes frei',
                 ' byte liberi', ' bytes libres') + #13#10)
    Else
      VmConStr(ShPad(ShNum(MemL[0:VmTmp + 24] * (Spc Div 1024)), 39,
                     True) + VmL(' Ko libres', ' KB free', ' KB frei',
                     ' KB liberi', ' KB libres') + #13#10);
  End;
End;

Procedure ShType(Arg : String);
Var H, N, I, C : LongInt;
Begin
  H := KOpenFile(VmFullPath(ShWord(Arg)), False, 3);
  If H = INVALID_HANDLE Then
  Begin
    VmConStr(VmL('Fichier introuvable', 'File not found',
               'Datei nicht gefunden', 'File non trovato',
               'Archivo no encontrado') + #13#10);
    Exit;
  End;
  Repeat
    If Not KReadFile(H, VmTmp + 512, 256, N) Then N := 0;
    For I := 0 To N - 1 Do
    Begin
      C := Mem[0:VmTmp + 512 + I];
      If C = 26 Then
      Begin
        N := 0;
        Break;
      End;
      VmConOut(C);
    End;
  Until N < 256;
  CloseHandle(H);
End;

Procedure ShCopy(Arg : String);
Var Src, Dst : String; A, H1, H2, N, Tot : LongInt;
Begin
  Src := VmFullPath(ShWord(Arg));
  Dst := Trim(Arg);
  If Dst = '' Then Dst := ShCurDir;
  Dst := VmFullPath(Dst);
  If ShExists(Dst, A) And ((A And $10) <> 0) Then
  Begin
    If Dst[Length(Dst)] <> '\' Then Dst := Dst + '\';
    Dst := Dst + BaseName(Src);
  End;
  H1 := KOpenFile(Src, False, 3);
  If H1 = INVALID_HANDLE Then
  Begin
    VmConStr(VmL('Fichier introuvable', 'File not found',
               'Datei nicht gefunden', 'File non trovato',
               'Archivo no encontrado') + ' - ' + Src + #13#10);
    Exit;
  End;
  H2 := KOpenFile(Dst, True, 2);
  If H2 = INVALID_HANDLE Then
  Begin
    CloseHandle(H1);
    VmConStr(VmL('Impossible de creer ', 'Cannot create ',
               'Kann nicht erstellen: ', 'Impossibile creare ',
               'No se puede crear ') + Dst + #13#10);
    Exit;
  End;
  Tot := 0;
  Repeat
    If Not KReadFile(H1, VmTmp + 512, 512, N) Then N := 0;
    If N > 0 Then KWriteFile(H2, VmTmp + 512, N);
    Tot := Tot + N;
  Until N < 512;
  CloseHandle(H1);
  CloseHandle(H2);
  VmConStr(VmL('        1 fichier(s) copie(s)', '        1 file(s) copied',
             '        1 Datei(en) kopiert', '        1 file copiati',
             '        1 archivo(s) copiado(s)') + #13#10);
End;

Procedure ShDel(Arg : String);
Var S, Dir : String; H, Fd, Ok, A, N : LongInt;
Begin
  S := VmFullPath(ShWord(Arg));
  If ShExists(S, A) And ((A And $10) <> 0) Then
    S := S + '\*.*';
  Dir := ParentDir(S);
  If Dir[Length(Dir)] <> '\' Then Dir := Dir + '\';
  Fd := VmTmp + 512;
  PutPStr(VmTmp, S, 256);
  H := FindFirstFileA(VmTmp, Fd);
  N := 0;
  Ok := Ord(H <> INVALID_HANDLE);
  While Ok <> 0 Do
  Begin
    If (MemL[0:Fd] And $17) = 0 Then
    Begin
      PutPStr(VmTmp + 300, Dir + PStr(Fd + 44), 200);
      If DeleteFileA(VmTmp + 300) <> 0 Then Inc(N);
    End;
    Ok := FindNextFileA(H, Fd);
  End;
  If H <> INVALID_HANDLE Then FindClose(H);
  If N = 0 Then
    VmConStr(VmL('Fichier introuvable', 'File not found',
               'Datei nicht gefunden', 'File non trovato',
               'Archivo no encontrado') + #13#10);
End;

{ Changer de repertoire (INT 21h 3Bh et CD) ; False : introuvable }
Function VmChDir(Const Name : String) : Boolean;
Var Path : String; D, A : LongInt;
Begin
  VmChDir := False;
  Path := VmFullPath(Name);
  D := Ord(Path[1]) - 65;
  If Not VmDriveOk(D) Or (Length(Path) > 66) Then Exit;
  If Length(Path) > 3 Then
    If Not ShExists(Path, A) Or ((A And $10) = 0) Then Exit;
  VmDir[D] := Copy(Path, 3, 66);
  If VmDir[D] = '\' Then VmDir[D] := '';
  If D = VmDrive Then
  Begin
    VmSetCwd(Copy(Path, 1, 2) + VmDir[D]);
  End;
  VmChDir := True;
End;

{ APPEND [[unite:]chemin[;...]] [/X[:ON|:OFF]] [/PATH:ON|/PATH:OFF] [/E]
  et APPEND ; (vider la liste) : la meme liste que APPEND.EXE (KrnTaskCtl
  90/91) ; /E la copie dans la variable APPEND de l'environnement }
{ FSACCESS [!] lettre[:] | [!] lettre - lettre | lettre = unite[:\rep]
  (sessions DOS ; la meme table que FSACCESS.EXE, KrnTaskCtl 96/97) ;
  sans parametre : les unites vues par les sessions DOS }
Procedure ShFsAccess(Arg : String);
Var A, B, D, R, I : LongInt; Neg : Boolean; T, W : String;
Begin
  W := '';
  For I := 1 To Length(Arg) Do
    If Arg[I] <> ' ' Then W := W + UpCase(Arg[I]);
  If W = '' Then
  Begin
    For D := 0 To 25 Do
      If FsaTgt[D] = '!' Then
      Begin
        If (GetLogicalDrives And (1 Shl D)) <> 0 Then
          VmConStr(Chr(65 + D) + ': ' + VmL('non accessible', 'not accessible',
                   'nicht zugaenglich', 'non accessibile', 'no accesible') + #13#10);
      End
      Else If FsaTgt[D] <> '' Then
        VmConStr(Chr(65 + D) + ': = ' + FsaTgt[D] + #13#10)
      Else If (GetLogicalDrives And (1 Shl D)) <> 0 Then
        VmConStr(Chr(65 + D) + ': = ' + Chr(65 + D) + ':' + #13#10);
    Exit;
  End;
  Neg := W[1] = '!';
  If Neg Then W := Copy(W, 2, 255);
  R := 15;
  If (W <> '') And (W[1] In ['A'..'Z']) Then
  Begin
    A := Ord(W[1]) - 65;
    W := Copy(W, 2, 255);
    If (W <> '') And (W[1] = ':') Then W := Copy(W, 2, 255);
    If W = '' Then
    Begin
      If Neg Then R := FsaSet(A, '!') Else R := FsaSet(A, '');
    End
    Else If (W[1] = '-') And (Length(W) >= 2) And (W[2] In ['A'..'Z']) And
            ((Length(W) = 2) Or (Copy(W, 3, 255) = ':')) Then
    Begin
      B := Ord(W[2]) - 65;
      If B >= A Then
        For D := A To B Do
          If Neg Then R := FsaSet(D, '!') Else R := FsaSet(D, '');
    End
    Else If (W[1] = '=') And Not Neg Then
      R := FsaSet(A, Copy(W, 2, 255));
  End;
  If R = 3 Then
    VmConStr(VmL('Repertoire non valide', 'Invalid directory',
                 'Ungueltiges Verzeichnis', 'Directory non valida',
                 'Directorio no valido') + #13#10)
  Else If R <> 0 Then
    VmConStr(VmL('Parametre non valide', 'Invalid parameter',
                 'Ungueltiger Parameter', 'Parametro non valido',
                 'Parametro no valido') + ' - FSACCESS [!] x[:] | [!] x - y | x = y[:\rep]' + #13#10);
End;

Procedure ShAppend(Arg : String);
Var W, U, Dirs : String; E, SetDirs : Boolean;
Begin
  Arg := Trim(Arg);
  If Arg = '' Then
  Begin
    If VmAppDirs = '' Then
      VmConStr(VmL('Aucun chemin APPEND', 'No Append', 'Kein Append-Pfad',
                 'Nessun percorso APPEND', 'Ninguna ruta APPEND') + #13#10)
    Else VmConStr('APPEND=' + VmAppDirs + #13#10);
    Exit;
  End;
  E := False; SetDirs := False; Dirs := '';
  While Arg <> '' Do
  Begin
    W := '';
    While (Arg <> '') And (Arg[1] = ' ') Do Delete(Arg, 1, 1);
    While (Arg <> '') And (Arg[1] <> ' ') Do
    Begin
      W := W + Arg[1];
      Delete(Arg, 1, 1);
      If (Arg <> '') And (Arg[1] = '/') Then Break;
    End;
    U := UpStr(W);
    If U = '' Then
    Else If (U = '/X') Or (U = '/X:ON') Then VmAppX := True
    Else If U = '/X:OFF' Then VmAppX := False
    Else If U = '/PATH:ON' Then VmAppPath := True
    Else If U = '/PATH:OFF' Then VmAppPath := False
    Else If U = '/E' Then E := True
    Else If U[1] = '/' Then
    Begin
      VmConStr(VmL('Parametre non valide - ', 'Invalid parameter - ',
                 'Ungueltiger Parameter - ', 'Parametro non valido - ',
                 'Parametro no valido - ') + W + #13#10);
      Exit;
    End
    Else
    Begin
      SetDirs := True;
      If U = ';' Then Dirs := '' Else Dirs := U;
    End;
  End;
  If SetDirs Then VmAppDirs := Dirs;
  If E Then EnvSet('APPEND', VmAppDirs);
End;

Procedure ShExit;
Begin
  VS(fEax, $4C00 Or (VmRetCode And $FF));
  MemL[0:VmF + fEip] := $101;
End;

{ Executer une ligne ; True : la machine reprend (EXEC ou fin) }
Function ShExec(Line : String) : Boolean;
Var Cmd, Arg, F, T : String; P, A, I, Max : LongInt;
Begin
  ShExec := False;
  Arg := Trim(Line);
  If Arg = '' Then Exit;
  Cmd := UpStr(ShWord(Arg));
  { CD.. CD\ : commande collee a son argument }
  If (Copy(Cmd, 1, 2) = 'CD') And (Length(Cmd) > 2) And
     (Cmd[3] In ['.', '\']) Then
  Begin
    Arg := Copy(Cmd, 3, 255) + ' ' + Arg;
    Cmd := 'CD';
  End;
  If (Length(Cmd) = 2) And (Cmd[2] = ':') Then
  Begin
    If VmDriveOk(Ord(Cmd[1]) - 65) Then
    Begin
      VmDrive := Ord(Cmd[1]) - 65;
      VmSetCwd(Copy(Cmd, 1, 2) + VmDir[VmDrive]);
    End
    Else VmConStr(VmL('Lecteur non valide', 'Invalid drive specification',
                    'Laufwerk ungueltig', 'Unita non valida',
                    'Unidad no valida') + #13#10);
  End
  Else If (Cmd = 'CD') Or (Cmd = 'CHDIR') Then
  Begin
    If Arg = '' Then VmConStr(ShCurDir + #13#10)
    Else If Not VmChDir(Trim(Arg)) Then
      VmConStr(VmL('Repertoire non valide', 'Invalid directory',
                 'Ungueltiges Verzeichnis', 'Directory non valida',
                 'Directorio no valido') + #13#10);
  End
  Else If Cmd = 'DIR' Then ShDir(Arg)
  Else If Cmd = 'CLS' Then
  Begin
    VmScroll(VmPage, 0, 7, 0, 0, 24, 79, True);
    VmSetCur(VmPage, 0, 0);
  End
  Else If Cmd = 'ECHO' Then VmConStr(Arg + #13#10)
  Else If Cmd = 'VER' Then
    VmConStr(#13#10 + VmL('Systeme d''exploitation OS/2-0, version ',
               'The Operating System/2-0 Version is ', 'OS/2-0 Version ',
               'Sistema operativo OS/2-0, versione ',
               'Sistema operativo OS/2-0, version ') + '20.00' + #13#10 +
             VmL('Session DOS (DOS 5.00)', 'DOS session (DOS 5.00)',
               'DOS-Sitzung (DOS 5.00)', 'Sessione DOS (DOS 5.00)',
               'Sesion DOS (DOS 5.00)') + #13#10)
  Else If Cmd = 'TYPE' Then ShType(Arg)
  Else If (Cmd = 'DEL') Or (Cmd = 'ERASE') Then ShDel(Arg)
  Else If Cmd = 'COPY' Then ShCopy(Arg)
  Else If (Cmd = 'MD') Or (Cmd = 'MKDIR') Or (Cmd = 'RD') Or
          (Cmd = 'RMDIR') Then
  Begin
    PutPStr(VmTmp, VmFullPath(ShWord(Arg)), 256);
    If Cmd[1] = 'M' Then I := CreateDirectoryA(VmTmp, 0)
    Else I := RemoveDirectoryA(VmTmp);
    If I = 0 Then
      VmConStr(VmL('Impossible de creer ou supprimer le repertoire',
                 'Unable to create or remove directory',
                 'Verzeichnis nicht erstellt oder entfernt',
                 'Impossibile creare o rimuovere la directory',
                 'No se puede crear o quitar el directorio') + #13#10);
  End
  Else If (Cmd = 'REN') Or (Cmd = 'RENAME') Then
  Begin
    F := VmFullPath(ShWord(Arg));
    T := ParentDir(F);
    If T[Length(T)] <> '\' Then T := T + '\';
    PutPStr(VmTmp, F, 256);
    PutPStr(VmTmp + 256, T + UpStr(ShWord(Arg)), 256);
    If MoveFileA(VmTmp, VmTmp + 256) = 0 Then
      VmConStr(VmL('Nom de fichier en double ou fichier introuvable',
                 'Duplicate file name or file not found',
                 'Doppelter Dateiname oder Datei nicht gefunden',
                 'Nome duplicato o file non trovato',
                 'Nombre duplicado o archivo no encontrado') + #13#10);
  End
  Else If (Cmd = 'SET') And (Arg = '') Then
  Begin
    A := VmLin(MemW[0:VmLin(VmCurPsp, $2C)], 0);
    P := 0;
    While (P < 32000) And (Mem[0:A + P] <> 0) Do
    Begin
      VmConStr(PStr(A + P) + #13#10);
      While Mem[0:A + P] <> 0 Do Inc(P);
      Inc(P);
    End;
  End
  Else If (Cmd = 'PATH') And (Arg = '') Then
    VmConStr('PATH=' + ShEnv('PATH') + #13#10)
  Else If Cmd = 'MEM' Then
  Begin
    ShMem(Arg);
    McbAlloc($FFFF, 0, Max);
    VmConStr(#13#10 + ShPad(ShNum(VmRmTop * 16), 11, True) +
             VmL(' octets de memoire conventionnelle',
               ' bytes total conventional memory',
               ' Bytes konventioneller Speicher',
               ' byte di memoria convenzionale',
               ' bytes de memoria convencional') + #13#10 +
             ShPad(ShNum(Max * 16), 11, True) +
             VmL(' octets disponibles', ' bytes available to MS-DOS',
               ' Bytes verfuegbar', ' byte disponibili',
               ' bytes disponibles') + #13#10);
  End
  Else If (Cmd = 'HELP') Or (Cmd = '?') Then
    VmConStr('APPEND CD CLS COMMAND COPY DEL DIR ECHO EXIT EXIT_VDM FSACCESS LOADHIGH (LH) MD MEM [/C /D /F /M nom] PATH REN RD ' +
             'SET TYPE VER X:'#13#10)
  Else If Cmd = 'EXIT' Then
  Begin
    If ShLevel > 0 Then
      Dec(ShLevel)   { retour a l'interpreteur precedent }
    Else
    Begin
      ShExit;
      ShExec := True;
    End;
  End
  Else If ((Cmd = 'COMMAND') Or (Cmd = 'COMMAND.COM') Or
           (Cmd = 'C:\COMMAND.COM')) And (Pos('/C', UpStr(Arg)) = 0) Then
  Begin
    { COMMAND imbrique : un niveau de plus ; EXIT y revient,
      EXIT_VDM ferme toute la session }
    Inc(ShLevel);
    VmConStr(#13#10 + VmL('Interpreteur COMMAND.COM imbrique (niveau ',
             'Nested COMMAND.COM interpreter (level ',
             'Verschachtelter COMMAND.COM-Interpreter (Ebene ',
             'Interprete COMMAND.COM annidato (livello ',
             'Interprete COMMAND.COM anidado (nivel ') + ShNum(ShLevel + 1) +
             ').'#13#10 + VmL('EXIT y revient, EXIT_VDM ferme la session DOS.',
             'EXIT returns, EXIT_VDM closes the DOS session.',
             'EXIT kehrt zurueck, EXIT_VDM beendet die DOS-Sitzung.',
             'EXIT ritorna, EXIT_VDM chiude la sessione DOS.',
             'EXIT vuelve, EXIT_VDM cierra la sesion DOS.') + #13#10);
  End
  Else If Cmd = 'APPEND' Then ShAppend(Arg)
  Else If Cmd = 'FSACCESS' Then ShFsAccess(Arg)
  Else If (Cmd = 'LOADHIGH') Or (Cmd = 'LH') Then
  Begin
    { LOADHIGH [/L:region[,taille][;...]] [/S] programme : la memoire
      superieure n'est pas geree ; les options sont lues et le programme
      est lance en memoire conventionnelle }
    While (Length(Arg) > 1) And (Arg[1] = '/') Do
    Begin
      P := Pos(' ', Arg);
      If P = 0 Then Arg := '' Else Arg := Trim(Copy(Arg, P + 1, 255));
    End;
    If Arg = '' Then
      VmConStr(VmL('Syntaxe : LOADHIGH [/L:region[,taille][;...] [/S]] programme [parametres]',
                   'Syntax: LOADHIGH [/L:region[,size][;...] [/S]] program [parameters]',
                   'Syntax: LOADHIGH [/L:Region[,Groesse][;...] [/S]] Programm [Parameter]',
                   'Sintassi: LOADHIGH [/L:regione[,dim][;...] [/S]] programma [parametri]',
                   'Sintaxis: LOADHIGH [/L:region[,tam][;...] [/S]] programa [parametros]') + #13#10)
    Else ShExec := ShExec(Arg);
  End
  Else If Cmd = 'EXIT_VDM' Then
  Begin
    { EXIT_VDM : fermer la session DOS entiere, meme depuis un
      COMMAND.COM imbrique (EXIT ne ferme que l'interpreteur courant) }
    ShLevel := 0;
    VmQuit(0);
    ShExec := True;
  End
  Else
  Begin
    { programme : EXEC prepare dans le PSP de l'interpreteur }
    F := ShFindProg(Cmd);
    If F = '' Then
    Begin
      VmConStr(VmL('Commande ou nom de fichier incorrect',
                 'Bad command or file name', 'Befehl oder Dateiname ungueltig',
                 'Comando o nome di file non valido',
                 'Comando o nombre de archivo incorrecto') + #13#10);
      Exit;
    End;
    If (Copy(F, Length(F) - 3, 4) = '.BAT') Or Not IsDosFile(F) Then
    Begin
      VmConStr(VmL('Ce programme ne peut pas etre execute en mode MS-DOS.',
                 'This program cannot be run in MS-DOS mode.',
                 'Dieses Programm kann nicht im MS-DOS-Modus laufen.',
                 'Impossibile eseguire il programma in modalita MS-DOS.',
                 'Este programa no se puede ejecutar en modo MS-DOS.') +
               #13#10);
      Exit;
    End;
    P := VR(fCs);
    PutPStr(VmLin(P, $180), F, 128);
    If Arg <> '' Then Arg := ' ' + Arg;
    If Length(Arg) > 120 Then Arg := Copy(Arg, 1, 120);
    Mem[0:VmLin(P, $140)] := Length(Arg);
    For I := 1 To Length(Arg) Do Mem[0:VmLin(P, $140 + I)] := Ord(Arg[I]);
    Mem[0:VmLin(P, $141 + Length(Arg))] := 13;
    T := Arg;
    VmFcbName(VmLin(P, $5C), T);
    VmFcbName(VmLin(P, $6C), T);
    MemW[0:VmLin(P, $120)] := 0;
    MemL[0:VmLin(P, $122)] := (P Shl 16) Or $140;
    MemL[0:VmLin(P, $126)] := (P Shl 16) Or $5C;
    MemL[0:VmLin(P, $12A)] := (P Shl 16) Or $6C;
    VSeg(fDs, P); VS(fEdx, $180);
    VSeg(fEs, P); VS(fEbx, $120);
    VS(fEax, $4B00);
    MemL[0:VmF + fEip] := $101;
    ShExec := True;
  End;
End;

{ HLT de l'interpreteur : commandes jusqu'au prochain programme }
{ DOS_AUTOEXEC : lignes du fichier de commandes dans la file de
  l'interpreteur integre ; faux si le fichier est absent }
Function ShLoadBat(Path : String) : Boolean;
Var Buf, Size, I : LongInt; L : String; C : Char;
Begin
  ShLoadBat := False;
  Buf := ReadWholeFile(Path, Size);
  If Buf = 0 Then Exit;
  L := '';
  For I := 0 To Size Do
  Begin
    If I < Size Then C := Chr(Mem[0:Buf + I]) Else C := #13;
    If (C = #13) Or (C = #10) Or (C = #26) Then
    Begin
      If (Trim(L) <> '') And (ShQN < 62) Then
      Begin
        ShQ[ShQN] := Copy(L, 1, 127);
        Inc(ShQN);
      End;
      L := '';
      If C = #26 Then Break;
    End
    Else If Length(L) < 200 Then L := L + C;
  End;
  KFree(Buf);
  ShLoadBat := True;
End;

Procedure VmShell;
Var P, A : LongInt; Line, U : String; Ech : Boolean;
Begin
  P := VR(fCs);
  A := VmLin(P, $100);
  If Mem[0:A + $10] = 2 Then
  Begin
    ShExit;
    Exit;
  End;
  If Mem[0:A + $10] = 1 Then
  Begin
    { COMMAND /C commande }
    Mem[0:A + $10] := 2;
    Line := '';
    For P := 1 To Mem[0:A - $80] Do Line := Line + Chr(Mem[0:A - $80 + P]);
    Line := Trim(Line);
    Line := Trim(Copy(Line, 3, 255));
    If Not ShExec(Line) Then ShExit;
    Exit;
  End;
  If Mem[0:A + $11] = 0 Then
  Begin
    Mem[0:A + $11] := 1;
    If VmCurPsp = VmTopPsp Then ShLevel := 0;
    If ShQuiet And (VmCurPsp = VmTopPsp) Then
      { objet programme avec DOS_AUTOEXEC : pas de bandeau }
    Else If VmCurPsp = VmTopPsp Then
      { session DOS (DOS plein ecran du bureau, COMMAND de CMD.EXE) }
      VmConStr(#13#10 + VmL('Session DOS d''OS/2-0 (DOS 5.00). Tapez EXIT pour la fermer.',
               'OS/2-0 DOS session (DOS 5.00). Type EXIT to close it.',
               'DOS-Sitzung von OS/2-0 (DOS 5.00). EXIT beendet sie.',
               'Sessione DOS di OS/2-0 (DOS 5.00). Digitare EXIT per chiuderla.',
               'Sesion DOS de OS/2-0 (DOS 5.00). Escriba EXIT para cerrarla.') + #13#10)
    Else
      VmConStr(#13#10 + VmL('Tapez EXIT pour revenir au programme.',
             'Type EXIT to return to the program.',
             'Geben Sie EXIT ein, um zurueckzukehren.',
             'Digitare EXIT per tornare al programma.',
             'Escriba EXIT para volver al programa.') + #13#10);
  End;
  Repeat
    { DOS_AUTOEXEC : lignes du fichier de commandes (interpreteur de
      premier niveau) : @ (pas d'echo), ECHO OFF/ON, REM et :etiquette }
    If (ShQI < ShQN) And (VmCurPsp = VmTopPsp) Then
    Begin
      Line := Trim(ShQ[ShQI]);
      Inc(ShQI);
      Ech := ShEcho;
      If (Line <> '') And (Line[1] = '@') Then
      Begin
        Line := Trim(Copy(Line, 2, 255));
        Ech := False;
      End;
      U := UpStr(Line);
      If (U = '') Or (U = 'REM') Or (Copy(U, 1, 4) = 'REM ') Or (U[1] = ':') Then Continue;
      If U = 'ECHO OFF' Then
      Begin
        ShEcho := False;
        Continue;
      End;
      If U = 'ECHO ON' Then
      Begin
        ShEcho := True;
        Continue;
      End;
      If Ech Then VmConStr(#13#10 + ShCurDir + '>' + Line + #13#10);
      If ShExec(Line) Then Exit;
      Continue;
    End;
    VmConStr(#13#10 + ShCurDir + '>');
    Line := VmReadLine(126);
    VmTty(10);
    If ShExec(Line) Then Exit;
  Until False;
End;

{ ------------------------------------------------------------------ }
{ DOS : INT 21h                                                      }
{ ------------------------------------------------------------------ }

Procedure VmDiskFree(D : LongInt);
Var Spc, Bps, Fr, Tot : LongInt;
Begin
  If D = 0 Then D := VmDrive Else D := D - 1;
  If Not VmDriveOk(D) Then
  Begin
    VS(fEax, $FFFF);
    Exit;
  End;
  PutPStr(VmTmp + 400, Chr(65 + D) + ':\', 8);
  If GetDiskFreeSpaceA(VmTmp + 400, VmTmp, VmTmp + 4, VmTmp + 8,
                       VmTmp + 12) = 0 Then
  Begin
    VS(fEax, $FFFF);
    Exit;
  End;
  Spc := MemL[0:VmTmp]; Bps := MemL[0:VmTmp + 4];
  Fr := MemL[0:VmTmp + 8]; Tot := MemL[0:VmTmp + 12];
  { au plus FFFFh grappes (comme MS-DOS 7 sur un grand disque) }
  While ((Tot > $FFFF) Or (Fr > $FFFF)) And (Spc < 128) Do
  Begin
    Spc := Spc * 2; Tot := Tot Div 2; Fr := Fr Div 2;
  End;
  VS(fEax, Spc); VS(fEbx, Min(Fr, $FFFF));
  VS(fEcx, Bps); VS(fEdx, Min(Tot, $FFFF));
End;

Procedure VmIoctl;
Var AL, S, D : LongInt;
Begin
  AL := VRL(fEax);
  VmSetCF(False);
  Case AL Of
    $00, $01, $06, $07, $0A :
    Begin
      S := VmSftOf(VR(fEbx));
      If S < 0 Then
      Begin
        VmFail(6);
        Exit;
      End;
      Case AL Of
        $00 :
          If SftDev[S] = 1 Then VS(fEdx, $80D3)
          Else If SftDev[S] = 2 Then VS(fEdx, $8084)
          Else VS(fEdx, $40 Or (VmDrive And $1F));
        $01 : ;
        $06 :
          If SftDev[S] = 1 Then
          Begin
            VmPumpNative;
            VSL(fEax, $FF * Ord(VmBufHas Or VmLineOk));
          End
          Else If SftDev[S] = 2 Then VSL(fEax, 0)
          Else VSL(fEax, $FF * Ord(SetFilePointer(SftH[S], 0, 0, 1) <
                                   GetFileSize(SftH[S], 0)));
        $07 : VSL(fEax, $FF);
        $0A : VS(fEdx, 0);
      End;
    End;
    $08 :
    Begin
      D := VRL(fEbx);
      If D = 0 Then D := VmDrive Else D := D - 1;
      If Not VmDriveOk(D) Then VmFail(15)
      Else VS(fEax, Ord(D <> 3));
    End;
    $09 :
    Begin
      D := VRL(fEbx);
      If D = 0 Then D := VmDrive Else D := D - 1;
      If Not VmDriveOk(D) Then VmFail(15)
      Else If D = 3 Then VS(fEdx, $1000) Else VS(fEdx, 0);
    End;
    $0B : ;
    $0E, $0F : VSL(fEax, 0);
  Else
    VmFail(1);
  End;
End;

Procedure VmCountry;
Var P : LongInt;
Begin
  P := VmPtr(fDs, fEdx);
  FillMem(P, 34, 0);
  If VmLang = 1 Then MemW[0:P] := 0 Else MemW[0:P] := 1;
  Mem[0:P + 2] := Ord('$');
  Mem[0:P + 7] := Ord(' '); Mem[0:P + 9] := Ord(',');
  Mem[0:P + 11] := Ord('/'); Mem[0:P + 13] := Ord(':');
  Mem[0:P + 16] := 2;
  If VmLang = 1 Then Mem[0:P + 17] := 0 Else Mem[0:P + 17] := 1;
  If VmLang = 1 Then
  Begin
    Mem[0:P + 7] := Ord(','); Mem[0:P + 9] := Ord('.');
  End;
  MemW[0:P + 18] := VmCpmO + 2; MemW[0:P + 20] := VmBios;
  Mem[0:P + 22] := Ord(',');
  VS(fEbx, 1);
  VmSetCF(False);
End;

Procedure VmCountryX;
Var AL, P, I, N : LongInt;
Begin
  AL := VRL(fEax);
  VmSetCF(False);
  Case AL Of
    $01 :
    Begin
      P := VmPtr(fEs, fEdi);
      Mem[0:P] := 1; MemW[0:P + 1] := 38; MemW[0:P + 3] := 1;
      MemW[0:P + 5] := 437;
      MemW[0:VmTmp + 900] := VR(fEdx);
      VS(fEdx, P);
      FillMem(P + 7, 34, 0);
      VS(fEdx, MemW[0:VmTmp + 900]);
      VS(fEcx, 41);
    End;
    $02, $04, $06 :
    Begin
      P := VmPtr(fEs, fEdi);
      Mem[0:P] := AL;
      MemW[0:P + 1] := VmUpO; MemW[0:P + 3] := VmDosSeg;
      VS(fEcx, 5);
    End;
    $07 :
    Begin
      P := VmPtr(fEs, fEdi);
      Mem[0:P] := 7;
      MemW[0:P + 1] := VmDbcsO; MemW[0:P + 3] := VmDosSeg;
      VS(fEcx, 5);
    End;
    $20 : VSL(fEdx, UpCh(VRL(fEdx)));
    $21 :
    Begin
      P := VmPtr(fDs, fEdx);
      For I := 0 To VR(fEcx) - 1 Do Mem[0:P + I] := UpCh(Mem[0:P + I]);
    End;
    $22 :
    Begin
      P := VmPtr(fDs, fEdx);
      N := 0;
      While (N < 65535) And (Mem[0:P + N] <> 0) Do
      Begin
        Mem[0:P + N] := UpCh(Mem[0:P + N]);
        Inc(N);
      End;
    End;
  Else
    VmFail(1);
  End;
End;

{ AH=29h : analyser un nom de fichier vers un FCB }
Procedure VmParseFcb;
Var P, F, I, N, AL : LongInt; S : String;
Begin
  P := VmPtr(fDs, fEsi);
  F := VmPtr(fEs, fEdi);
  AL := VRL(fEax);
  S := '';
  For I := 0 To 127 Do
  Begin
    If Mem[0:P + I] In [0, 13] Then Break;
    S := S + Chr(Mem[0:P + I]);
  End;
  N := Length(S);
  If (AL And 1) <> 0 Then
    While (S <> '') And (S[1] In [' ', #9, ',', ';', '=', ':', '+']) Do
      S := Copy(S, 2, 255);
  VmFcbName(F, S);
  VS(fEsi, VR(fEsi) + N - Length(S));
  I := 0;
  For N := 1 To 11 Do If Mem[0:F + N] = Ord('?') Then I := 1;
  If (Mem[0:F] <> 0) And Not VmDriveOk(Mem[0:F] - 1) Then I := $FF;
  VSL(fEax, I);
End;

Function DpDos(AH, AL : LongInt) : Boolean; Forward;

Procedure VmInt21;
Var AH, AL, S, H, N, R, P, D, T, Max : LongInt; Path : String;
Begin
  AH := VRH(fEax); AL := VRL(fEax);
  If VmTrace Then
  Begin
    If AH In [$39..$3D, $41, $43, $4B, $4E, $56, $5A, $5B] Then
      Path := ' "' + Copy(PStr(VmPtr(fDs, fEdx)), 1, 60) + '"'
    Else Path := '';
    VmLog('INT 21h ' + VmRegStr + ' de ' +
         HexStr(VmGetW(VR(fSs), VR(fEsp) + 2), 4) + ':' +
         HexStr(VmGetW(VR(fSs), VR(fEsp)), 4) + Path);
  End;
  If Not (AH In [$33, $50, $51, $59, $62, $64]) And Not VmPM Then
    VmDosSave;
  { client DPMI : fonctions propres au mode protege }
  If VmPM And DpDos(AH, AL) Then Exit;
  VmSetCF(False);
  Case AH Of
    $00 : VmTerminate(0, False, 0);
    $01 :
    Begin
      N := VmGetCh;
      VSL(fEax, N);
      If N <> 0 Then VmConOut(N);
    End;
    $02 : VmConOut(VRL(fEdx));
    $03 : VSL(fEax, 0);
    $04, $05 : ;
    $06 :
      If VRL(fEdx) = $FF Then
      Begin
        VmPumpNative;
        If (VmPendScan >= 0) Or VmBufHas Then
        Begin
          VSL(fEax, VmGetCh);
          VmSetZF(False);
        End
        Else
        Begin
          VSL(fEax, 0);
          VmSetZF(True);
          VmIdle;
        End;
      End
      Else VmConOut(VRL(fEdx));
    $07, $08 : VSL(fEax, VmGetCh);
    $09 :
    Begin
      P := VmPtr(fDs, fEdx);
      N := 0;
      While (Mem[0:P + N] <> Ord('$')) And (N < 65535) Do
      Begin
        VmConOut(Mem[0:P + N]);
        Inc(N);
      End;
      VSL(fEax, Ord('$'));
    End;
    $0A :
    Begin
      P := VmPtr(fDs, fEdx);
      N := Mem[0:P] - 1;
      If N < 0 Then N := 0;
      Path := VmReadLine(N);
      Mem[0:P + 1] := Length(Path);
      For N := 1 To Length(Path) Do Mem[0:P + 1 + N] := Ord(Path[N]);
      Mem[0:P + 2 + Length(Path)] := 13;
    End;
    $0B :
    Begin
      VmPumpNative;
      VSL(fEax, $FF * Ord(VmBufHas Or (VmPendScan >= 0)));
      If Not VmBufHas Then VmIdle;
    End;
    $0C :
    Begin
      While VmBufHas Do VmBufPop;
      VmPendScan := -1;
      If AL In [1, 6, 7, 8, $0A] Then
      Begin
        VS(fEax, (AL Shl 8) Or VRL(fEdx));
        VmInt21;
        Exit;
      End;
    End;
    $0D : FatFlush;
    $0E :
    Begin
      If VmDriveOk(VRL(fEdx)) Then
      Begin
        VmDrive := VRL(fEdx);
        VmSetCwd(Chr(65 + VmDrive) + ':' + VmDir[VmDrive]);
        If Length(CurDir) = 3 Then VmSetCwd(Copy(CurDir, 1, 2));
      End;
      VSL(fEax, 26);
    End;
    $0F..$17, $21..$24, $27, $28 : VSL(fEax, $FF);
    $18, $1D, $1E, $20 : VSL(fEax, 0);
    $19 : VSL(fEax, VmDrive);
    $1A :
    Begin
      VmDta := (VR(fDs) Shl 16) Or VR(fEdx);
      VmDtaPM := VmPM;
      VmDtaLin := VmPtr(fDs, fEdx);
    End;
    $1B, $1C :
    Begin
      D := VRL(fEdx);
      If AH = $1B Then D := 0;
      VmDiskFree(D);
      If VR(fEax) <> $FFFF Then
      Begin
        VS(fEdx, VR(fEdx));
        Mem[0:VmLin(VmDosSeg, $1F0)] := $F8;
        VSeg(fDs, VmDosSeg); VS(fEbx, $1F0);
      End
      Else VSL(fEax, $FF);
    End;
    $1F, $32 : VSL(fEax, $FF);
    $25 : MemL[0:VmRam + AL * 4] := (VR(fDs) Shl 16) Or VR(fEdx);
    $26 :
    Begin
      D := VR(fEdx);
      MoveMem(VmLin(VmCurPsp, 0), VmLin(D, 0), 256);
      MemW[0:VmLin(D, 2)] := MemW[0:VmLin(VmCurPsp, 2)];
    End;
    $29 : VmParseFcb;
    $2A :
    Begin
      GetLocalTime(VmTmp);
      VS(fEcx, MemW[0:VmTmp]);
      VS(fEdx, (MemW[0:VmTmp + 2] Shl 8) Or MemW[0:VmTmp + 6]);
      VSL(fEax, MemW[0:VmTmp + 4]);
    End;
    $2B, $2D : VSL(fEax, 0);
    $2C :
    Begin
      GetLocalTime(VmTmp);
      VS(fEcx, (MemW[0:VmTmp + 8] Shl 8) Or MemW[0:VmTmp + 10]);
      VS(fEdx, (MemW[0:VmTmp + 12] Shl 8) Or ((VmMsNow Div 10) Mod 100));
    End;
    $2E : VmVerify := AL And 1;
    $2F :
    Begin
      VSeg(fEs, VmDta Shr 16);
      VS(fEbx, VmDta);
    End;
    $30 :
    Begin
      { DOS 5.00, comme les sessions DOS d'OS/2 (DOS_VERSION), ou la
        version de la table de SETVER pour ce programme (nom du MCB de
        son PSP) }
      N := 0;
      If ((SvCount > 0) Or (VsVerN > 0)) And (VmCurPsp > 0) Then
      Begin
        Path := '';
        For P := 0 To 7 Do
          If (Mem[0:McbA(VmCurPsp - 1) + 8 + P] > 32) And (Length(Path) = P) Then
            Path := Path + UpCase(Chr(Mem[0:McbA(VmCurPsp - 1) + 8 + P]));
        { DOS_VERSION de l'objet (NOM.EXT,majeure,mineure,fois) }
        For P := 0 To VsVerN - 1 Do
          If (N = 0) And (VsVerCnt[P] > 0) And ((VsVerName[P] = '*') Or (Path <> '') And
             ((VsVerName[P] = Path) Or (Copy(VsVerName[P], 1, Length(Path) + 1) = Path + '.'))) Then
          Begin
            N := VsVerVal[P];
            If VsVerCnt[P] < 255 Then Dec(VsVerCnt[P]);
          End;
        If N = 0 Then
          For P := 0 To SvCount - 1 Do
            If (Path <> '') And ((SvName[P] = Path) Or (Copy(SvName[P], 1, Length(Path) + 1) = Path + '.')) Then N := SvVer[P];
      End;
      If N = 0 Then N := $0005;
      VS(fEax, N);
      If AL = 1 Then VS(fEbx, $0000) Else VS(fEbx, $FF00);
      VS(fEcx, 0);
    End;
    $31 : VmTerminate(AL, True, VR(fEdx));
    $33 :
      Case AL Of
        0 : VSL(fEdx, VmBreak);
        1 : VmBreak := VRL(fEdx) And 1;
        2 :
        Begin
          N := VmBreak; VmBreak := VRL(fEdx) And 1; VSL(fEdx, N);
        End;
        5 : VSL(fEdx, 3);
        6 :
        Begin
          { DH bit 4 : DOS dans la HMA (DOS_HIGH) }
          VS(fEbx, $0005);
          If VsHigh Then VS(fEdx, $1000) Else VS(fEdx, 0);
        End;
      Else
        VSL(fEax, $FF);
      End;
    $34 :
    Begin
      VSeg(fEs, VmDosSeg);
      VS(fEbx, 0);
    End;
    $35 :
    Begin
      N := MemL[0:VmRam + AL * 4];
      VSeg(fEs, N Shr 16);
      VS(fEbx, N);
    End;
    $36 : VmDiskFree(VRL(fEdx));
    $37 :
      If AL = 0 Then
      Begin
        VSL(fEdx, Ord('/'));
        VSL(fEax, 0);
      End
      Else VSL(fEax, 0);
    $38 : If AL = 0 Then VmCountry Else VmSetCF(False);
    $39, $3A :
    Begin
      VmPathAt(VmPtr(fDs, fEdx), 0);
      If AH = $39 Then N := CreateDirectoryA(VmTmp, 0)
      Else N := RemoveDirectoryA(VmTmp);
      If N = 0 Then VmFail(VmErrOf(5));
    End;
    $3B : If Not VmChDir(PStr(VmPtr(fDs, fEdx))) Then VmFail(3);
    $3C : VmOpenH(VmPathAt(VmPtr(fDs, fEdx), 0), 2, 2);
    $5B : VmOpenH(VmPathAt(VmPtr(fDs, fEdx), 0), 2, 1);
    $3D :
    Begin
      Path := VmPathAt(VmPtr(fDs, fEdx), 0);
      { fichier absent : repertoires d'APPEND }
      If VmAppDirs <> '' Then
      Begin
        Path := VmAppOpen(PStr(VmPtr(fDs, fEdx)), Path);
        PutPStr(VmTmp, Path, 256);
      End;
      { bits 4-6 : partage (SHARE) ; compatibilite et "aucun refus" :
        tout permis, 1 refus total, 2 refus d'ecriture, 3 refus de lecture }
      Case (AL Shr 4) And 7 Of
        1 : KOpenShare := 0;
        2 : KOpenShare := 1;
        3 : KOpenShare := 2;
      End;
      VmOpenH(Path, AL, 3);
      KOpenShare := 3;
    End;
    $5A :
    Begin
      P := VmPtr(fDs, fEdx);
      Path := PStr(P);
      If (Path <> '') And Not (Path[Length(Path)] In ['\', ':']) Then
        Path := Path + '\';
      Repeat
        Inc(VmFindCnt);
        S := VmOpen(VmFullPath(Path + 'PD' + HexStr(VmMsNow + VmFindCnt, 6)),
                    2, 1);
      Until (S >= 0) Or (VmLastErr <> 80);
      If S < 0 Then VmFail(VmLastErr)
      Else
      Begin
        PutPStr(P, Path + 'PD' + HexStr(VmMsNow + VmFindCnt, 6), 128);
        H := VmHNew(S);
        If H < 0 Then
        Begin
          SftRelease(S);
          VmFail(4);
        End
        Else VS(fEax, H);
      End;
    End;
    $3E :
    Begin
      If VmSftOf(VR(fEbx)) < 0 Then VmFail(6) Else VmHClose(VR(fEbx));
    End;
    $3F :
    Begin
      S := VmSftOf(VR(fEbx));
      If S < 0 Then VmFail(6)
      Else If SftDev[S] = 1 Then VS(fEax, VmConRead(VmPtr(fDs, fEdx),
                                                     VR(fEcx)))
      Else If SftDev[S] = 2 Then VS(fEax, 0)
      Else If KReadFile(SftH[S], VmPtr(fDs, fEdx), VR(fEcx), N) Then
        VS(fEax, N)
      Else VmFail(5);
    End;
    $40 :
    Begin
      S := VmSftOf(VR(fEbx));
      N := VR(fEcx);
      If S < 0 Then VmFail(6)
      Else If SftDev[S] = 1 Then
      Begin
        P := VmPtr(fDs, fEdx);
        For R := 0 To N - 1 Do VmConOut(Mem[0:P + R]);
        VS(fEax, N);
      End
      Else If SftDev[S] = 2 Then VS(fEax, N)
      Else If (SftMode[S] And 3) = 0 Then VmFail(5)
      Else If N = 0 Then
      Begin
        SetEndOfFile(SftH[S]);
        VS(fEax, 0);
      End
      Else
      Begin
        R := KWriteFile(SftH[S], VmPtr(fDs, fEdx), N);
        If R < 0 Then VmFail(5) Else VS(fEax, R);
      End;
    End;
    $41 :
    Begin
      VmPathAt(VmPtr(fDs, fEdx), 0);
      If DeleteFileA(VmTmp) = 0 Then VmFail(VmErrOf(2));
    End;
    $42 :
    Begin
      S := VmSftOf(VR(fEbx));
      If S < 0 Then VmFail(6)
      Else If SftDev[S] <> 0 Then VS(fEax, 0)
      Else If AL > 2 Then VmFail(1)
      Else
      Begin
        R := SetFilePointer(SftH[S], (VR(fEcx) Shl 16) Or VR(fEdx), 0, AL);
        If R = -1 Then VmFail(25)
        Else
        Begin
          VS(fEax, R);
          VS(fEdx, R Shr 16);
        End;
      End;
    End;
    $43 :
    Begin
      VmPathAt(VmPtr(fDs, fEdx), 0);
      If AL = 0 Then
      Begin
        R := GetFileAttributesA(VmTmp);
        If R = -1 Then VmFail(VmErrOf(2))
        Else
        Begin
          If R = $80 Then R := 0;
          VS(fEcx, R And $3F);
          VS(fEax, R And $3F);
        End;
      End
      Else If AL = 1 Then
      Begin
        If GetFileAttributesA(VmTmp) = -1 Then VmFail(2)
        Else SetFileAttributesA(VmTmp, VR(fEcx));
      End
      Else VmFail(1);
    End;
    $44 : VmIoctl;
    $45 :
    Begin
      S := VmSftOf(VR(fEbx));
      If S < 0 Then VmFail(6)
      Else
      Begin
        H := VmHNew(S);
        If H < 0 Then VmFail(4)
        Else
        Begin
          Inc(SftRef[S]);
          VS(fEax, H);
        End;
      End;
    End;
    $46 :
    Begin
      S := VmSftOf(VR(fEbx));
      If (S < 0) Or (VmJft(VR(fEcx)) = 0) Then VmFail(6)
      Else
      Begin
        VmHClose(VR(fEcx));
        Mem[0:VmJft(VR(fEcx))] := S;
        Inc(SftRef[S]);
      End;
    End;
    $47 :
    Begin
      D := VRL(fEdx);
      If D = 0 Then D := VmDrive Else D := D - 1;
      If Not VmDriveOk(D) Then VmFail(15)
      Else
      Begin
        PutPStr(VmPtr(fDs, fEsi), Copy(VmDir[D], 2, 66), 64);
        VS(fEax, $0100);
      End;
    End;
    $48 :
    Begin
      N := McbAlloc(VR(fEbx), VmCurPsp, Max);
      If N = 0 Then
      Begin
        VmFail(8);
        VS(fEbx, Max);
      End
      Else VS(fEax, N);
    End;
    $49 : If McbValid(VR(fEs)) Then McbFree(VR(fEs)) Else VmFail(9);
    $4A :
      If Not McbValid(VR(fEs)) Then VmFail(9)
      Else If Not McbResize(VR(fEs), VR(fEbx), Max) Then
      Begin
        VmFail(8);
        VS(fEbx, Max);
      End
      Else If VR(fEs) = VmCurPsp Then
        MemW[0:VmLin(VmCurPsp, 2)] := VmCurPsp + VR(fEbx);
    $4B : VmExec;
    $4C : VmTerminate(AL, False, 0);
    $4D :
    Begin
      VS(fEax, VmRetCode);
      VmRetCode := 0;
    End;
    $4E, $4F :
    Begin
      If VmDtaPM Then P := VmDtaLin Else P := VmLin(VmDta Shr 16, VmDta);
      VmFindStep(P, AH = $4E);
    End;
    $50 : VmCurPsp := VR(fEbx);
    $51, $62 : VS(fEbx, VmCurPsp);
    $52 :
    Begin
      VSeg(fEs, VmDosSeg);
      VS(fEbx, VmLolO);
    End;
    $54 : VSL(fEax, VmVerify);
    $55 :
    Begin
      D := VR(fEdx);
      VmMakePsp(D, VR(fEsi) - D, MemW[0:VmLin(VmCurPsp, $2C)], VmCurPsp,
                '');
      MoveMem(VmLin(VmCurPsp, $80), VmLin(D, $80), 128);
      VmCurPsp := D;
    End;
    $56 :
    Begin
      VmPathAt(VmPtr(fDs, fEdx), 0);
      VmPathAt(VmPtr(fEs, fEdi), 256);
      If MoveFileA(VmTmp, VmTmp + 256) = 0 Then VmFail(VmErrOf(5));
    End;
    $57 :
    Begin
      S := VmSftOf(VR(fEbx));
      If (S < 0) Or (SftDev[S] <> 0) Then
      Begin
        If S < 0 Then VmFail(6);
      End
      Else If AL = 0 Then
      Begin
        D := 0; T := 0;
        If GetFileTime(SftH[S], 0, 0, VmTmp) <> 0 Then
          FileTimeToDosDateTime(VmTmp, LongInt(@D), LongInt(@T));
        VS(fEcx, T); VS(fEdx, D);
      End
      Else If AL = 1 Then
      Begin
        DosDateTimeToFileTime(VR(fEdx), VR(fEcx), VmTmp);
        SetFileTime(SftH[S], 0, 0, VmTmp);
      End
      Else VmFail(1);
    End;
    $58 :
      Case AL Of
        0 : VS(fEax, VmStrat);
        1 : VmStrat := VR(fEbx);
        2 : VSL(fEax, 0);
        3 : ;
      Else
        VmFail(1);
      End;
    $59 :
    Begin
      VS(fEax, VmLastErr);
      VS(fEbx, $0D01);
      VSH(fEcx, 1);
    End;
    { verrouiller (AL = 0) / deverrouiller (AL = 1) CX:DX, longueur SI:DI }
    $5C :
    Begin
      S := VmSftOf(VR(fEbx));
      If S < 0 Then VmFail(6)
      Else If (SftDev[S] = 0) And (AL <= 1) Then
      Begin
        N := LockRegion(SftH[S], (VR(fEcx) Shl 16) Or VR(fEdx),
                        (VR(fEsi) Shl 16) Or VR(fEdi), AL = 0);
        If N = 158 Then N := 33;
        If N <> 0 Then VmFail(N);
      End
      Else If AL > 1 Then VmFail(1);
    End;
    $60 :
    Begin
      Path := VmFullPath(PStr(VmPtr(fDs, fEsi)));
      PutPStr(VmPtr(fEs, fEdi), Path, 128);
    End;
    $63 :
    Begin
      VSeg(fDs, VmDosSeg);
      VS(fEsi, VmDbcsO);
      VSL(fEax, 0);
    End;
    $65 : VmCountryX;
    $66 :
    Begin
      { CHCP : AL = 1 lire (BX active, DX page du systeme), AL = 2 choisir
        BX parmi les pages preparees (MODE CODEPAGE PREPARE / CODEPAGE=) }
      If AL = 2 Then
      Begin
        N := VR(fEbx);
        If (N = ModeCpPrep(0)) Or (N = ModeCpPrep(1)) Then
        Begin
          ModeCp := N;
          VmSetCF(False);
        End
        Else
        Begin
          VS(fEax, 2);
          VmSetCF(True);
        End;
      End
      Else
      Begin
        VS(fEbx, ModeCpCur);
        VS(fEdx, ModeCpPrep(0));
      End;
    End;
    $67 :
    Begin
      N := VR(fEbx);
      P := VmLin(VmCurPsp, 0);
      If N <= MemW[0:P + $32] Then
      Begin
        If N < 20 Then N := 20;
      End
      Else
      Begin
        D := McbAlloc((N + 15) Shr 4, VmCurPsp, Max);
        If D = 0 Then VmFail(8)
        Else
        Begin
          FillMem(VmLin(D, 0), N, $FF);
          MoveMem(VmLin(MemW[0:P + $36], MemW[0:P + $34]), VmLin(D, 0),
                  MemW[0:P + $32]);
          MemW[0:P + $32] := N;
          MemW[0:P + $34] := 0; MemW[0:P + $36] := D;
        End;
      End;
    End;
    $68, $6A :
    Begin
      S := VmSftOf(VR(fEbx));
      If S < 0 Then VmFail(6)
      Else If SftDev[S] = 0 Then FlushFileBuffers(SftH[S]);
    End;
    $69 :
      If AL = 0 Then
      Begin
        P := VmPtr(fDs, fEdx);
        MemW[0:P] := 0; MemL[0:P + 2] := $1995095;
        PutPStr(VmTmp + 800, 'NO NAME    FAT16   ', 20);
        MoveMem(VmTmp + 800, P + 6, 19);
      End;
    $6C :
    Begin
      Path := VmPathAt(VmPtr(fDs, fEsi), 0);
      D := VR(fEdx);
      If GetFileAttributesA(VmTmp) <> -1 Then
      Begin
        Case D And 3 Of
          1 :
          Begin
            N := 3; R := 1;
          End;
          2 :
          Begin
            N := 2; R := 3;
          End;
        Else
          N := 0;
        End;
      End
      Else If (D And $10) <> 0 Then
      Begin
        N := 1; R := 2;
      End
      Else N := -1;
      If N = 0 Then VmFail(80)
      Else If N < 0 Then VmFail(2)
      Else
      Begin
        VmOpenH(Path, VRL(fEbx), N);
        If (MemL[0:VmF + fFl] And 1) = 0 Then VS(fEcx, R);
      End;
    End;
    $71 : VmFail($7100);
    $73 : VmFail($7300);
  Else
    VmFail(1);
  End;
End;

{ ------------------------------------------------------------------ }

{ Souris (INT 33h) : pointeur texte dans la console                  }
{ ------------------------------------------------------------------ }

Procedure VmMouReset;
Var I : LongInt;
Begin
  VmMouHide;
  VmMouShow := -1;
  VmMouMinX := 0; VmMouMaxX := 639; VmMouMinY := 0; VmMouMaxY := 199;
  { plage verticale du mode video (ecran graphique de 350 ou 480 lignes) }
  If VmGfx And (VgH > 200) Then VmMouMaxY := VgH - 1;
  VmMouX := 320; VmMouY := (VmMouMaxY + 1) Div 2;
  VmMouMask := 0; VmMouSeg := 0; VmMouOfs := 0; VmMouEv := 0;
  VmMouMkX := 0; VmMouMkY := 0;
  For I := 0 To 2 Do
  Begin
    VmMouPress[I] := 0; VmMouRel[I] := 0;
  End;
End;

Procedure VmMouClip;
Begin
  If VmMouX < VmMouMinX Then VmMouX := VmMouMinX;
  If VmMouX > VmMouMaxX Then VmMouX := VmMouMaxX;
  If VmMouY < VmMouMinY Then VmMouY := VmMouMinY;
  If VmMouY > VmMouMaxY Then VmMouY := VmMouMaxY;
End;

{ Paquet de la souris PS/2 (interruption du noyau, session de la
  machine au premier plan) : deplacement (mickeys, Y vers le bas) et
  boutons (1 gauche, 2 droit, 4 milieu) ; aucun acces a la memoire de la
  machine (une autre session peut etre projetee) }
Procedure DosMouIn(Dx, Dy, Btn : LongInt);
Var Ev, I, Ch : LongInt;
Begin
  If Not VmOn Then Exit;
  Ev := 0;
  If (Dx <> 0) Or (Dy <> 0) Then
  Begin
    VmMouMkX := VmMouMkX + Dx;
    VmMouMkY := VmMouMkY + Dy;
    VmMouX := VmMouX + Dx;
    VmMouY := VmMouY + Dy;
    VmMouClip;
    Ev := 1;
  End;
  Btn := Btn And 7;
  Ch := Btn Xor VmMouBtn;
  For I := 0 To 2 Do
    If (Ch And (1 Shl I)) <> 0 Then
    Begin
      If (Btn And (1 Shl I)) <> 0 Then
      Begin
        If I = 0 Then Ev := Ev Or 2 Else If I = 1 Then Ev := Ev Or 8 Else Ev := Ev Or $20;
        Inc(VmMouPress[I]);
        VmMouPX[I] := VmMouX; VmMouPY[I] := VmMouY;
      End
      Else
      Begin
        If I = 0 Then Ev := Ev Or 4 Else If I = 1 Then Ev := Ev Or $10 Else Ev := Ev Or $40;
        Inc(VmMouRel[I]);
        VmMouRX[I] := VmMouX; VmMouRY[I] := VmMouY;
      End;
    End;
  VmMouBtn := Btn;
  VmMouEv := VmMouEv Or Ev;
End;

{ Souris d'une fenetre DOS (PMVIOP.DLL, KrnSesCtl 21) : position
  absolue en cellules (8 x 8 points virtuels par cellule en mode texte)
  et boutons }
Procedure DosMouAbs(R, C, Btn : LongInt);
Begin
  If Not VmOn Then Exit;
  DosMouIn(C * 8 - VmMouX, R * 8 - VmMouY, Btn);
End;

{ Appeler le gestionnaire d'evenements du programme (fonction 0Ch) }
Function VmMouCall : Boolean;
Var Ev : LongInt;
Begin
  VmMouCall := False;
  Ev := VmMouEv And VmMouMask;
  If (Ev = 0) Or (VmMouBusy <> 0) Or ((VmMouSeg = 0) And (VmMouOfs = 0))
  Then
  Begin
    If VmMouBusy = 0 Then VmMouEv := 0;
    Exit;
  End;
  VmMouEv := 0;
  MoveMem(VmF, LongInt(@VmMouSave), 68);
  VmMouBusy := 1 + Ord(VmIF);
  VS(fEax, Ev); VS(fEbx, VmMouBtn); VS(fEcx, VmMouX); VS(fEdx, VmMouY);
  VS(fEsi, VmMouMkX); VS(fEdi, VmMouMkY);
  VmPush(VmBios); VmPush(VmMRetO);
  VmGoto(VmMouSeg, VmMouOfs);
  VmIF := False;
  VmMouCall := True;
End;

Procedure VmInt33;
Var AX, B : LongInt;
Begin
  AX := VR(fEax);
  Case AX Of
    $00, $21 :
    Begin
      VmMouReset;
      VS(fEax, $FFFF);
      VS(fEbx, 2);
    End;
    $01 :
    Begin
      If VmMouShow < 0 Then Inc(VmMouShow);
      VmMouDraw;
    End;
    $02 :
    Begin
      Dec(VmMouShow);
      VmMouDraw;
    End;
    $03 :
    Begin
      VS(fEbx, VmMouBtn); VS(fEcx, VmMouX); VS(fEdx, VmMouY);
      VmIdle;
    End;
    $04 :
    Begin
      VmMouX := VR(fEcx) And Not 7; VmMouY := VR(fEdx) And Not 7;
      VmMouClip;
      VmMouDraw;
    End;
    $05, $06 :
    Begin
      B := VR(fEbx);
      If B > 2 Then B := 0;
      VS(fEax, VmMouBtn);
      If AX = 5 Then
      Begin
        VS(fEbx, VmMouPress[B]); VS(fEcx, VmMouPX[B]);
        VS(fEdx, VmMouPY[B]);
        VmMouPress[B] := 0;
      End
      Else
      Begin
        VS(fEbx, VmMouRel[B]); VS(fEcx, VmMouRX[B]);
        VS(fEdx, VmMouRY[B]);
        VmMouRel[B] := 0;
      End;
    End;
    $07 :
    Begin
      VmMouMinX := Min(VR(fEcx), VR(fEdx));
      VmMouMaxX := Max(VR(fEcx), VR(fEdx));
      VmMouClip;
    End;
    $08 :
    Begin
      VmMouMinY := Min(VR(fEcx), VR(fEdx));
      VmMouMaxY := Max(VR(fEcx), VR(fEdx));
      VmMouClip;
    End;
    $0B :
    Begin
      VS(fEcx, VmMouMkX); VS(fEdx, VmMouMkY);
      VmMouMkX := 0; VmMouMkY := 0;
    End;
    $0C :
    Begin
      VmMouMask := VR(fEcx); VmMouSeg := VR(fEs); VmMouOfs := VR(fEdx);
    End;
    $14 :
    Begin
      B := VmMouMask; VmMouMask := VR(fEcx); VS(fEcx, B);
      B := VmMouSeg; VmMouSeg := VR(fEs); VSeg(fEs, B);
      B := VmMouOfs; VmMouOfs := VR(fEdx); VS(fEdx, B);
    End;
    $15 : VS(fEbx, 16);
    $1B :
    Begin
      VS(fEbx, 50); VS(fEcx, 50); VS(fEdx, 50);
    End;
    $1D, $1E : VS(fEbx, 0);
    $24 :
    Begin
      VS(fEbx, $0626); VS(fEcx, $0400);
    End;
    $26 :
    Begin
      VS(fEbx, 0); VS(fEcx, 639); VS(fEdx, 199);
    End;
  End;
End;

{ ------------------------------------------------------------------ }

{ Multiplexage (INT 2Fh) et ports d'E/S                              }
{ ------------------------------------------------------------------ }

Procedure VmInt2F;
Var AX : LongInt;
Begin
  AX := VR(fEax);
  Case AX Of
    $1600 : VSL(fEax, 0);
    $1680 :
    Begin
      VSL(fEax, 0);
      VmSleep(1);
    End;
    $1689 : VmSleep(1);
    { XMS_MEMORY_LIMIT=0 : pas de pilote XMS ; DPMI_MEMORY_LIMIT=0 : pas
      de serveur DPMI (AX reste 1687h) }
    $4300 : If VsXmsKB > 0 Then VSL(fEax, $80) Else VSL(fEax, 0);
    $4310 :
      If VsXmsKB > 0 Then
      Begin
        VSeg(fEs, VmBios); VS(fEbx, VmXmsO);
      End;
    $1687 :
    If VsDpmiMB > 0 Then
    Begin
      { serveur DPMI : 32 bits, processeur 486, version 0.90 }
      VS(fEax, 0); VS(fEbx, 1); VSL(fEcx, 4); VS(fEdx, $005A);
      VS(fEsi, $100); VSeg(fEs, VmBios); VS(fEdi, VmDpmiO);
    End;
    $4A01, $4A02 :
    Begin
      VS(fEbx, 0);
      VSeg(fEs, $FFFF); VS(fEdi, $FFFF);
    End;
    $1A00, $B700, $1100, $0800, $AD00, $1000 : VSL(fEax, 0);
  End;
End;

Function VmIn(Pt : LongInt) : LongInt;
Var V : LongInt;
Begin
  { carte VGA de la session au premier plan : le materiel }
  If (Pt >= $3B0) And (Pt <= $3DF) And VmIsFg Then
  Begin
    If (Pt = $3DA) Or (Pt = $3BA) Then VmAttrFF := 0;
    VmIn := Port[Pt];
    Exit;
  End;
  V := $FF;
  Case Pt Of
    $20 : V := 0;
    $21 : V := VmPicMask;
    $A0, $A1 : V := 0;
    $40 :
    Begin
      If VmPitMode = 0 Then
      Begin
        VmPitLatch := (VmPitDiv - ((VmMsNow * 1193 + VmPitAcc) Mod VmPitDiv))
                      And $FFFF;
        VmPitMode := 1;
        V := VmPitLatch And $FF;
      End
      Else
      Begin
        V := (VmPitLatch Shr 8) And $FF;
        VmPitMode := 0;
      End;
    End;
    $60 : V := VmPort60;
    $61 :
    Begin
      VmPort61 := VmPort61 Xor $10;
      V := VmPort61;
    End;
    $64 : V := $1C;
    $3C1 : V := VgAc[VgAcI And 31];
    $3C4 : V := VgSeqI;
    $3C5 : V := VgSeq[VgSeqI And 7];
    $3CE : V := VgGcI;
    $3CF : If VgGcI <= 8 Then V := VgGc[VgGcI];
    $3C9 :
    Begin
      V := VmDac[VmDacRd Mod 768];
      VmDacRd := (VmDacRd + 1) Mod 768;
    End;
    $3CC : V := $67;
    $3D5 :
      Case VmCrtIdx Of
        $0A : V := Mem[0:VmBda($61)];
        $0B : V := Mem[0:VmBda($60)];
        $0E, $0F :
        Begin
          V := Mem[0:VmBda($51)] * 80 + Mem[0:VmBda($50)];
          If VmCrtIdx = $0E Then V := V Shr 8 Else V := V And $FF;
        End;
      Else
        V := 0;
      End;
    $3D4 : V := VmCrtIdx;
    $3DA, $3BA :
    Begin
      VmRetr := VmRetr Xor 9;
      VmAttrFF := 0;
      V := VmRetr;
    End;
  End;
  VmIn := V;
End;

Procedure VmOut(Pt, V : LongInt);
Var P : LongInt;
Begin
  V := V And $FF;
  If VmIsFg Then
  Begin
    { carte VGA et haut-parleur (canal 2 de la minuterie, port 61h) }
    If (Pt >= $3B0) And (Pt <= $3DF) Then Port[Pt] := V
    Else If (Pt = $42) And Not VsNoSound Then Port[$42] := V
    Else If (Pt = $43) And ((V And $C0) = $80) Then
    Begin
      { HW_NOSOUND : le haut-parleur reste muet }
      If Not VsNoSound Then Port[$43] := V;
      Exit;
    End
    Else If (Pt = $61) And Not VsNoSound Then Port[$61] := (Port[$61] And $FC) Or (V And 3);
  End;
  Case Pt Of
    $20 :
      If V = $20 Then
      Begin
        If (VmIsr And 1) <> 0 Then VmIsr := VmIsr And Not 1
        Else VmIsr := VmIsr And Not 2;
      End
      Else If (V And $F8) = $60 Then VmIsr := VmIsr And Not (1 Shl (V And 7));
    $21 : VmPicMask := V;
    $43 :
      If (V And $C0) = 0 Then
      Begin
        If (V And $30) = 0 Then VmPitMode := 0
        Else VmPitMode := 2;
      End;
    $40 :
      If VmPitMode = 2 Then
      Begin
        VmPitLo := V;
        VmPitMode := 3;
      End
      Else If VmPitMode = 3 Then
      Begin
        VmPitDiv := VmPitLo Or (V Shl 8);
        If VmPitDiv = 0 Then VmPitDiv := 65536;
        If VmPitDiv < 1193 Then VmPitDiv := 1193;
        VmPitMode := 0;
      End;
    $61 : VmPort61 := V;
    $3D4 : VmCrtIdx := V;
    $3D5 :
      Case VmCrtIdx Of
        $0A : Mem[0:VmBda($61)] := V;
        $0B : Mem[0:VmBda($60)] := V;
        $0E, $0F :
        Begin
          P := Mem[0:VmBda($51)] * 80 + Mem[0:VmBda($50)];
          If VmCrtIdx = $0E Then P := (P And $FF) Or (V Shl 8)
          Else P := (P And $FF00) Or V;
          If P < 2000 Then VmSetCur(0, P Mod 80, P Div 80);
        End;
        $0C, $0D :
        Begin
          If VmCrtIdx = $0C Then VgStart := (VgStart And $FF) Or (V Shl 8)
          Else VgStart := (VgStart And $FF00) Or V;
          VgDLo := 0; VgDHi := VgH - 1;
        End;
      End;
    $3C7 :
    Begin
      VmDacRd := V * 3;
    End;
    $3C8 :
    Begin
      VmDacIdx := V * 3;
    End;
    $3C9 :
    Begin
      VmDac[VmDacIdx Mod 768] := V And $3F;
      VmDacIdx := (VmDacIdx + 1) Mod 768;
      VgPalDirty := True;
    End;
    $3C0 :
    Begin
      If VmAttrFF = 0 Then VgAcI := V And $1F
      Else If VgAcI <= 20 Then
      Begin
        VgAc[VgAcI] := V;
        VgPalDirty := True;
      End;
      VmAttrFF := VmAttrFF Xor 1;
    End;
    $3C4 : VgSeqI := V;
    $3C5 : VgSeq[VgSeqI And 7] := V;
    $3CE : VgGcI := V;
    $3CF : If VgGcI <= 8 Then VgGc[VgGcI] := V;
  End;
End;

{ ------------------------------------------------------------------ }
{ Moniteur : fautes du mode V86                                      }
{ ------------------------------------------------------------------ }

Procedure VmCrash(Const Why : String);
Var S, B : String; I : LongInt;
Begin
  S := HexStr(VR(fCs), 4) + ':' + HexStr(VR(fEip), 4);
  VmLog('DOS : ' + Why + ' en ' + S);
  B := '';
  For I := -8 To 7 Do
    B := B + HexStr(Mem[0:VmLin(VR(fCs), VR(fEip) + I)], 2) + ' ';
  VmLog('  ' + VmRegStr);
  VmLog('  code ' + B);
  VmConStr(#13#10 + 'OS/2-0 (session DOS) : ' + Why + ' en ' + S + #13#10);
  VmTerminate(255, False, 0);
End;

Function VmCode(Cs, Ip : LongInt) : LongInt;
Begin
  VmCode := Mem[0:VmLin(Cs, Ip)];
End;

{ ------------------------------------------------------------------ }

{ Instructions d'E/S : IN, OUT, INS, OUTS }
Procedure VmPortOp(Op, Cs, Ip, N : LongInt; O32, Rep : Boolean);
Var Port, Sz, Cnt, I, V, Di, Si, K : LongInt;
Begin
  If Op In [$E4..$E7] Then
  Begin
    Port := VmCode(Cs, Ip + N);
    Inc(N);
  End
  Else Port := VR(fEdx);
  If Op In [$E4, $E6, $EC, $EE, $6C, $6E] Then Sz := 1
  Else If O32 Then Sz := 4 Else Sz := 2;
  Case Op Of
    $E4, $E5, $EC, $ED :
    Begin
      V := 0;
      For K := 0 To Sz - 1 Do V := V Or (VmIn(Port + K) Shl (K * 8));
      If Sz = 1 Then VSL(fEax, V)
      Else If Sz = 2 Then VS(fEax, V)
      Else MemL[0:VmF + fEax] := V;
    End;
    $E6, $E7, $EE, $EF :
    Begin
      V := MemL[0:VmF + fEax];
      For K := 0 To Sz - 1 Do VmOut(Port + K, V Shr (K * 8));
    End;
    $6C, $6D, $6E, $6F :
    Begin
      If Rep Then Cnt := VR(fEcx) Else Cnt := 1;
      For I := 1 To Cnt Do
      Begin
        If Op In [$6C, $6D] Then
        Begin
          Di := VR(fEdi);
          For K := 0 To Sz - 1 Do
            Mem[0:VmLin(VR(fEs), Di + K)] := VmIn(Port + K);
          If (MemL[0:VmF + fFl] And $400) <> 0 Then VS(fEdi, Di - Sz)
          Else VS(fEdi, Di + Sz);
        End
        Else
        Begin
          Si := VR(fEsi);
          For K := 0 To Sz - 1 Do
            VmOut(Port + K, Mem[0:VmLin(VR(fDs), Si + K)]);
          If (MemL[0:VmF + fFl] And $400) <> 0 Then VS(fEsi, Si - Sz)
          Else VS(fEsi, Si + Sz);
        End;
      End;
      If Rep Then VS(fEcx, 0);
    End;
  End;
  MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
End;

Function VmHostRm(Ip : LongInt) : Boolean; Forward;

{ Faute de protection generale : instruction sensible a emuler }
Procedure VmGp;
Var Cs, Ip, N, Op, V : LongInt; O32, Rep : Boolean;
Begin
  Cs := VR(fCs); Ip := VR(fEip);
  N := 0; O32 := False; Rep := False;
  Repeat
    Op := VmCode(Cs, Ip + N);
    Inc(N);
    Case Op Of
      $66 : O32 := True;
      $F2, $F3 : Rep := True;
      $26, $2E, $36, $3E, $64, $65, $67, $F0 : ;
    Else
      Break;
    End;
  Until N > 14;
  Case Op Of
    $CD :
    Begin
      V := VmCode(Cs, Ip + N);
      MemL[0:VmF + fEip] := (Ip + N + 1) And $FFFF;
      VmInt(V);
    End;
    $CC :
    Begin
      MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
      VmInt(3);
    End;
    $CE :
    Begin
      MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
      If (MemL[0:VmF + fFl] And $800) <> 0 Then VmInt(4);
    End;
    $CF :
    Begin
      If O32 Then
      Begin
        V := VmPop; VmPop;
        VmGoto(VmPop, V); VmPop;
        V := VmPop; VmPop;
        VmLoadFlags(V);
      End
      Else
      Begin
        V := VmPop; VmGoto(VmPop, V);
        VmLoadFlags(VmPop);
      End;
    End;
    $9C :
    Begin
      MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
      If O32 Then VmPush(0);
      VmPush(VmVFlags);
    End;
    $9D :
    Begin
      MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
      V := VmPop;
      If O32 Then VmPop;
      VmLoadFlags(V);
    End;
    $FA :
    Begin
      MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
      VmIF := False;
    End;
    $FB :
    Begin
      MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
      VmIF := True;
    End;
    $F4 :
      If (Cs = VmBios) And (Ip >= VmStubO) And (Ip < VmStubO + 256) Then
        VmService(Ip - VmStubO)
      Else If (Cs = VmBios) And (Ip = VmExitO) Then VmQuit(VmRetCode)
      Else If (Cs = VmBios) And (Ip = VmMRetO) Then
      Begin
        MoveMem(LongInt(@VmMouSave), VmF, 68);
        VmIF := VmMouBusy = 2;
        VmMouBusy := 0;
      End
      Else If VmIsShell(Cs, Ip) Then VmShell
      Else If (Cs = VmBios) And VmHostRm(Ip) Then
      Else If (Cs = VmBios) And (Ip = VmCpmO) Then
      Begin
        { CALL 5 : fonction CL du DOS, puis retour a l'appelant }
        VmPop;
        V := VmPop;
        VmGoto(V, VmPop);
        VSH(fEax, VRL(fEcx));
        VmPush(VmVFlags); VmPush(VR(fCs)); VmPush(VR(fEip));
        VmService($21);
      End
      Else
      Begin
        MemL[0:VmF + fEip] := (Ip + N) And $FFFF;
        If VmIF Then
          While Not VmIrqPending And (VmMouEv And VmMouMask = 0) Do
            VmSleep(1);
      End;
    $E4..$E7, $EC..$EF, $6C..$6F : VmPortOp(Op, Cs, Ip, N, O32, Rep);
  Else
    VmCrash('instruction ' + HexStr(Op, 2) + 'h non geree');
  End;
End;

{ Unite Crt de Turbo Pascal 7 (et 6) : l'etalonnage de Delay divise
  par 55 le nombre de tours de boucle d'un top d'horloge (NOT AX, NOT
  DX, MOV CX,55, DIV CX) ; sur un processeur rapide le quotient depasse
  16 bits et le programme s'arretait sur l'erreur 200 (Division by
  zero). Le quotient est ici limite a FFFFh, comme le font les
  correctifs de l'unite Crt. }
Function VmCrtPat(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : VmCrtPat := $F7; 1 : VmCrtPat := $D0; 2 : VmCrtPat := $F7;
    3 : VmCrtPat := $D2; 4 : VmCrtPat := $B9; 5 : VmCrtPat := $37;
    6 : VmCrtPat := $00; 7 : VmCrtPat := $F7;
  Else
    VmCrtPat := $F1;
  End;
End;

Function VmCrtFix : Boolean;
Var Cs, Ip, I : LongInt;
Begin
  VmCrtFix := False;
  Cs := VR(fCs); Ip := VR(fEip);
  For I := 0 To 8 Do
    If VmCode(Cs, Ip - 7 + I) <> VmCrtPat(I) Then Exit;
  VS(fEax, $FFFF);
  VS(fEdx, 0);
  MemL[0:VmF + fEip] := (Ip + 2) And $FFFF;
  VmCrtFix := True;
End;

{ Selecteur de segment valide pour l'anneau 3 (sinon 0) }
Function VmSelOk(S : LongInt) : LongInt;
Begin
  S := S And $FFFF;
  If ((S And 7) = 7) And SelValid(S) Then VmSelOk := S
  Else If (S And $FFF8) = $40 Then VmSelOk := S
  Else VmSelOk := 0;
End;

{ Cadre des souches (EDI en F) -> contexte VmCtx }
Procedure VmLoadCtx(F : LongInt);
Begin
  MoveMem(F, LongInt(@VmCtx), 32);
  If (MemL[0:F + 56] And $20000) <> 0 Then
  Begin
    VmPM := False;
    MoveMem(F + 48, LongInt(@VmCtx) + 32, 36);
  End
  Else
  Begin
    VmPM := True;
    MoveMem(F + 64, LongInt(@VmCtx) + 32, 20);
    VmCtx[13] := MemL[0:F + 40] And $FFFF;
    VmCtx[14] := MemL[0:F + 44] And $FFFF;
    VmCtx[15] := MemL[0:F + 36] And $FFFF;
    VmCtx[16] := MemL[0:F + 32] And $FFFF;
  End;
End;

{ Contexte -> cadre de sortie, selon le mode (V86 ou anneau 3) }
Procedure VmStoreCtx(F : LongInt);
Var Fl : LongInt;
Begin
  MoveMem(LongInt(@VmCtx), F, 32);
  Fl := (VmCtx[10] And $FFFFF And Not $27000) Or $202;
  If VmPM Then
  Begin
    MemL[0:F + 32] := VmSelOk(VmCtx[16]);
    MemL[0:F + 36] := VmSelOk(VmCtx[15]);
    MemL[0:F + 40] := VmSelOk(VmCtx[13]);
    MemL[0:F + 44] := VmSelOk(VmCtx[14]);
    FillMem(F + 48, 16, 0);
    MemL[0:F + 64] := VmCtx[8];
    MemL[0:F + 68] := VmCtx[9] And $FFFF;
    MemL[0:F + 72] := Fl;
    MemL[0:F + 76] := VmCtx[11];
    MemL[0:F + 80] := VmCtx[12] And $FFFF;
    VmPad := 16;
    If VmTrace And False Then
      VmLog('PM : ' + HexStr(MemL[0:F + 64], 8) + ' ' +
           HexStr(MemL[0:F + 68], 8) + ' ' + HexStr(MemL[0:F + 72], 8) +
           ' ' + HexStr(MemL[0:F + 76], 8) + ' ' + HexStr(MemL[0:F + 80], 8) +
           ' ds ' + HexStr(MemL[0:F + 44], 4) + ' es ' +
           HexStr(MemL[0:F + 40], 4) + ' F=' + HexStr(F, 8));
  End
  Else
  Begin
    FillMem(F + 32, 16, 0);
    MemL[0:F + 48] := VmCtx[8] And $FFFF;
    MemL[0:F + 52] := VmCtx[9] And $FFFF;
    MemL[0:F + 56] := Fl Or $20000;
    MemL[0:F + 60] := VmCtx[11] And $FFFF;
    MemL[0:F + 64] := VmCtx[12] And $FFFF;
    MemL[0:F + 68] := VmCtx[13] And $FFFF;
    MemL[0:F + 72] := VmCtx[14] And $FFFF;
    MemL[0:F + 76] := VmCtx[15] And $FFFF;
    MemL[0:F + 80] := VmCtx[16] And $FFFF;
    VmPad := 0;
  End;
End;

Procedure VmPmTrap; Forward;
Procedure VmPostTrap; Forward;

{ Point d'entree des souches : faute ou trappe du mode V86, ou du
  client DPMI en anneau 3 }
Procedure V86xTrap(F : LongInt); Forward;

Procedure V86Trap(F : LongInt);
Begin
  { machine de VIRTUAL.EXE (partie 13e) }
  If VxV86On And (CurTask = VxTask) And ((MemL[0:F + 56] And $20000) <> 0) Then
  Begin
    V86xTrap(F);
    Exit;
  End;
  VmLoadCtx(F);
  VmF := LongInt(@VmCtx);
  asm
    sti
  end;
  { programme en mode graphique a l'arriere-plan : suspendu ; tout
    programme plein ecran avec DOS_BACKGROUND_EXECUTION=OFF (pas une
    session montree dans une fenetre de PM) }
  If (VmGfx Or (Not VsBgExec And Not VmWinSeen)) And (FgSess <> VmSess) Then VmFgWait;
  If VmPM Then VmPmTrap
  Else
    Case VmVec Of
      0 : If Not VmCrtFix Then VmInt(0);
      13 : VmGp;
      14 :
        VmCrash('acces a la memoire hors de la machine (' +
                HexStr(GetCr2, 8) + ')');
      6 : VmCrash('code d''operation invalide');
      7, 10, 11, 12, 16, 17 : VmCrash('exception ' + IntStr(VmVec));
    Else
      VmInt(VmVec);
    End;
  VmPostTrap;
  asm
    cli
  end;
  VmStoreCtx(F);
End;

{ ------------------------------------------------------------------ }

{ Memoire etendue XMS 3.0 (pilote HIMEM.SYS)                         }
{ ------------------------------------------------------------------ }
{ INT 2Fh AX=4300h annonce le pilote, AX=4310h donne son point d'entree
  (F000:VmXmsO, un HLT appele par CALL FAR). Les blocs (EMB) sont pris
  dans le tas du noyau ; leur adresse lineaire (verrouillage, fonction
  0Ch) est aussi leur adresse physique. Pas de HMA ni d'UMB : la zone
  haute de la machine est occupee par le noyau, et le DOS est en bas. }

Const
  XmsMax = 128;                  { poignees (XMS_HANDLES en utilise au plus 128) }

Var
  XmsLin, XmsKB, XmsLck : Array[0..XmsMax - 1] Of LongInt;  { KB -1 : libre }

Procedure XmsReset;
Var I : LongInt;
Begin
  For I := 0 To XmsMax - 1 Do
  Begin
    XmsKB[I] := -1; XmsLin[I] := 0; XmsLck[I] := 0;
  End;
End;

Function XmsUsedKB : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To XmsMax - 1 Do If XmsKB[I] > 0 Then N := N + XmsKB[I];
  XmsUsedKB := N;
End;

{ Memoire libre pour les blocs : le plafond, et ce que le tas peut
  donner en gardant 8 Mo au systeme }
Function XmsFreeKB : LongInt;
Var N : LongInt;
Begin
  { XMS_MEMORY_LIMIT (Ko) }
  N := VsXmsKB - XmsUsedKB;
  If N > VmMemFree Div 1024 - 8192 Then N := VmMemFree Div 1024 - 8192;
  If N < 0 Then N := 0;
  XmsFreeKB := N;
End;

Function XmsHandle(H : LongInt) : LongInt;
Begin
  H := (H And $FFFF) - 1;
  If (H >= 0) And (H < XmsMax) And (XmsKB[H] >= 0) Then XmsHandle := H
  Else XmsHandle := -1;
End;

Function XmsAlloc(KB : LongInt; Var H : LongInt) : LongInt;
Var I, A, Own : LongInt;
Begin
  XmsAlloc := $A1;
  H := -1;
  { XMS_HANDLES : nombre de poignees }
  For I := 0 To Min(VsXmsH, XmsMax) - 1 Do
    If XmsKB[I] < 0 Then
    Begin
      H := I;
      Break;
    End;
  If H < 0 Then Exit;
  XmsAlloc := $A0;
  If KB > XmsFreeKB Then Exit;
  A := 0;
  If KB > 0 Then
  Begin
    Own := VmHeapOwn; VmHeapOwn := 1;
    A := VmKAlloc(KB * 1024);
    VmHeapOwn := Own;
    If A = 0 Then Exit;
  End;
  XmsKB[H] := KB; XmsLin[H] := A; XmsLck[H] := 0;
  XmsAlloc := 0;
End;

{ Adresse (noyau) de l'octet Ofs d'un bloc (H = 0 : Seg:Ofs de la
  machine) ; 0 si hors du bloc }
Function XmsAddr(H, Ofs, Len : LongInt) : LongInt;
Var K : LongInt;
Begin
  XmsAddr := 0;
  If H = 0 Then
  Begin
    XmsAddr := VmLin(Ofs Shr 16, Ofs And $FFFF);
    Exit;
  End;
  K := XmsHandle(H);
  If K < 0 Then Exit;
  If (Ofs < 0) Or (Len < 0) Or (Ofs + Len > XmsKB[K] * 1024) Then Exit;
  XmsAddr := XmsLin[K] + Ofs;
End;

Procedure XOk;
Begin
  VS(fEax, 1);
End;

Procedure XFail(E : LongInt);
Begin
  VS(fEax, 0);
  VSL(fEbx, E);
End;

{ Appel du pilote : AH = fonction ; AX = 1 succes, 0 et BL = erreur }
Procedure VmXms;
Var AH, K, H, N, P, Len, Src, Dst, A, B : LongInt;
Begin
  AH := VRH(fEax);
  Case AH Of
    $00 :
    Begin
      VS(fEax, $0300); VS(fEbx, $0301); VS(fEdx, 0);
    End;
    { HMA : la zone haute reste au noyau d'OS2-Zero ; DOS_HIGH=ON : elle
      est dite occupee par le DOS ; XMS_MINIMUM_HMA : demande trop petite }
    $01 :
      If Not VsHigh And (VR(fEdx) <> $FFFF) And (VR(fEdx) < VsXmsHma * 1024) Then XFail($92)
      Else XFail($91);
    $02 : XFail($93);
    $03, $04, $05, $06 :
    Begin
      XOk; VSL(fEbx, 0);
    End;
    $07 :
    Begin
      XOk; VSL(fEbx, 0);
    End;
    $08, $88 :
    Begin
      N := XmsFreeKB;
      If AH = $08 Then
      Begin
        VS(fEax, Min(N, $FFFF)); VS(fEdx, Min(N, $FFFF));
      End
      Else
      Begin
        MemL[0:VmF + fEax] := N; MemL[0:VmF + fEdx] := N;
        MemL[0:VmF + fEcx] := PhysTop - 1;
      End;
      If N = 0 Then VSL(fEbx, $A0) Else VSL(fEbx, 0);
    End;
    $09, $89 :
    Begin
      If AH = $09 Then N := VR(fEdx) Else N := MemL[0:VmF + fEdx];
      K := XmsAlloc(N, H);
      If K <> 0 Then XFail(K)
      Else
      Begin
        XOk; VS(fEdx, H + 1);
      End;
    End;
    $0A :
    Begin
      K := XmsHandle(VR(fEdx));
      If K < 0 Then XFail($A2)
      Else If XmsLck[K] > 0 Then XFail($AB)
      Else
      Begin
        If XmsLin[K] <> 0 Then VmKFree(XmsLin[K]);
        XmsKB[K] := -1; XmsLin[K] := 0;
        XOk;
      End;
    End;
    $0B :
    Begin
      { DS:SI : longueur, poignee source, decalage, poignee but, decalage }
      P := VmPtr(fDs, fEsi);
      Len := MemL[0:P];
      Src := XmsAddr(MemW[0:P + 4], MemL[0:P + 6], Len);
      Dst := XmsAddr(MemW[0:P + 10], MemL[0:P + 12], Len);
      If (Len And 1) <> 0 Then XFail($A7)
      Else If (MemW[0:P + 4] <> 0) And (XmsHandle(MemW[0:P + 4]) < 0) Then
        XFail($A3)
      Else If (MemW[0:P + 10] <> 0) And (XmsHandle(MemW[0:P + 10]) < 0) Then
        XFail($A5)
      Else If Src = 0 Then XFail($A4)
      Else If Dst = 0 Then XFail($A6)
      Else
      Begin
        MoveMem(Src, Dst, Len);
        XOk;
      End;
    End;
    $0C :
    Begin
      K := XmsHandle(VR(fEdx));
      If K < 0 Then XFail($A2)
      Else
      Begin
        Inc(XmsLck[K]);
        XOk;
        VS(fEdx, XmsLin[K] Shr 16); VS(fEbx, XmsLin[K]);
      End;
    End;
    $0D :
    Begin
      K := XmsHandle(VR(fEdx));
      If K < 0 Then XFail($A2)
      Else If XmsLck[K] = 0 Then XFail($AA)
      Else
      Begin
        Dec(XmsLck[K]);
        XOk;
      End;
    End;
    $0E, $8E :
    Begin
      K := XmsHandle(VR(fEdx));
      If K < 0 Then XFail($A2)
      Else
      Begin
        N := 0;
        For H := 0 To Min(VsXmsH, XmsMax) - 1 Do If XmsKB[H] < 0 Then Inc(N);
        XOk;
        VSH(fEbx, XmsLck[K]);
        If AH = $0E Then
        Begin
          VSL(fEbx, N); VS(fEdx, XmsKB[K]);
        End
        Else
        Begin
          VS(fEcx, N); MemL[0:VmF + fEdx] := XmsKB[K];
        End;
      End;
    End;
    $0F, $8F :
    Begin
      K := XmsHandle(VR(fEdx));
      If AH = $0F Then N := VR(fEbx) Else N := MemL[0:VmF + fEbx];
      If K < 0 Then XFail($A2)
      Else If XmsLck[K] > 0 Then XFail($AB)
      Else If N - XmsKB[K] > XmsFreeKB Then XFail($A0)
      Else
      Begin
        A := 0;
        If N > 0 Then
        Begin
          B := VmHeapOwn; VmHeapOwn := 1;
          A := VmKAlloc(N * 1024);
          VmHeapOwn := B;
        End;
        If (N > 0) And (A = 0) Then XFail($A0)
        Else
        Begin
          If (A <> 0) And (XmsLin[K] <> 0) Then
            MoveMem(XmsLin[K], A, Min(N, XmsKB[K]) * 1024);
          If XmsLin[K] <> 0 Then VmKFree(XmsLin[K]);
          XmsLin[K] := A; XmsKB[K] := N;
          XOk;
        End;
      End;
    End;
    $10 :
    Begin
      XFail($B1); VS(fEdx, 0);
    End;
    $11, $12 : XFail($B2);
  Else
    XFail($80);
  End;
End;

{ ------------------------------------------------------------------ }
{ Memoire paginee EMS 4.0 (LIM, pilote EMM386)                       }
{ ------------------------------------------------------------------ }
{ Le cadre de pages de 64 Ko est en E000h (4 pages physiques de 16 Ko).
  Les pages logiques sont prises dans un bloc de 4 Mo du tas ; projeter
  une page (fonctions 44h, 50h, restauration des contextes) change
  simplement les 4 entrees de la table de pages de la machine : aucune
  copie, et le programme voit directement la page. Le nom du pilote
  (EMMXXXX0) est dans l'en-tete de peripherique en F000:000Ah, ou pointe
  le vecteur 67h, et s'ouvre comme fichier (peripherique). }

Const
  EmsPgCap = 2048;               { 32 Mo au plus (EMS_MEMORY_LIMIT) }
  EmsHMax = 64;

Var
  { pages logiques (EMS_MEMORY_LIMIT / 16 Ko) et segment du cadre
    (EMS_FRAME_LOCATION : E000h par defaut, 0 : pas de cadre) }
  EmsPages, EmsFrame : LongInt;
  EmsPool, EmsPoolBlk : LongInt;
  EmsPgH, EmsPgL : Array[0..EmsPgCap - 1] Of LongInt;   { H -1 : libre }
  EmsHUsed : Array[0..EmsHMax - 1] Of Boolean;
  EmsHName : Array[0..EmsHMax - 1] Of String[8];
  EmsHSaved : Array[0..EmsHMax - 1] Of Boolean;
  EmsSvH, EmsSvL : Array[0..EmsHMax * 4 - 1] Of LongInt;
  EmsMapH, EmsMapL : Array[0..3] Of LongInt;

Procedure EmsReset;
Var I : LongInt;
Begin
  EmsPool := 0; EmsPoolBlk := 0;
  EmsPages := Min(VsEmsKB Div 16, EmsPgCap);
  EmsFrame := VsEmsSeg;
  For I := 0 To EmsPgCap - 1 Do EmsPgH[I] := -1;
  For I := 0 To EmsHMax - 1 Do
  Begin
    EmsHUsed[I] := False; EmsHName[I] := ''; EmsHSaved[I] := False;
  End;
  EmsHUsed[0] := True;               { poignee du systeme }
  For I := 0 To 3 Do
  Begin
    EmsMapH[I] := -1; EmsMapL[I] := -1;
  End;
End;

{ Bloc des pages logiques, au premier besoin }
Function EmsPoolOk : Boolean;
Var Own : LongInt;
Begin
  If (EmsPool = 0) And (EmsPages > 0) Then
  Begin
    Own := VmHeapOwn; VmHeapOwn := 1;
    EmsPoolBlk := VmKAlloc(EmsPages * 16384 + 4096);
    VmHeapOwn := Own;
    If EmsPoolBlk <> 0 Then EmsPool := (EmsPoolBlk + 4095) And Not 4095;
  End;
  EmsPoolOk := EmsPool <> 0;
End;

Function EmsFree : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To EmsPages - 1 Do If EmsPgH[I] < 0 Then Inc(N);
  EmsFree := N;
End;

Function EmsCount(H : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To EmsPages - 1 Do If EmsPgH[I] = H Then Inc(N);
  EmsCount := N;
End;

{ Page du bloc qui porte la page logique L de la poignee H (-1) }
Function EmsFind(H, L : LongInt) : LongInt;
Var I : LongInt;
Begin
  EmsFind := -1;
  For I := 0 To EmsPages - 1 Do
    If (EmsPgH[I] = H) And (EmsPgL[I] = L) Then
    Begin
      EmsFind := I;
      Exit;
    End;
End;

Function EmsHOk(H : LongInt) : Boolean;
Begin
  EmsHOk := (H >= 0) And (H < EmsHMax) And EmsHUsed[H];
End;

{ Projeter la page physique P (0-3) : pages de la machine E0h + 4 P }
Procedure EmsSetMap(P, H, L : LongInt);
Var I, K, A : LongInt;
Begin
  K := -1;
  If H >= 0 Then K := EmsFind(H, L);
  If K < 0 Then
  Begin
    H := -1; L := -1;
  End;
  EmsMapH[P] := H; EmsMapL[P] := L;
  If EmsFrame = 0 Then Exit;
  For I := 0 To 3 Do
  Begin
    If K >= 0 Then A := EmsPool + K * 16384 + I * 4096
    Else A := VmRamPhys + EmsFrame * 16 + (P * 4 + I) * 4096;
    MemL[0:VmPt + ((EmsFrame Shr 8) + P * 4 + I) * 4] := A Or 7;
  End;
End;

Function EmsAllocP(H, N : LongInt) : Boolean;
Var I, L : LongInt;
Begin
  EmsAllocP := False;
  If (N > EmsFree) Or Not EmsPoolOk Then Exit;
  L := EmsCount(H);
  For I := 0 To EmsPages - 1 Do
    If (N > 0) And (EmsPgH[I] < 0) Then
    Begin
      EmsPgH[I] := H; EmsPgL[I] := L;
      FillMem(EmsPool + I * 16384, 16384, 0);
      Inc(L); Dec(N);
    End;
  EmsAllocP := True;
End;

{ Adresse (noyau) d'une region de la fonction 57h (Typ 0 : memoire
  conventionnelle Seg:Ofs ; 1 : poignee H, page L, decalage Ofs) }
Function EmsRegion(Typ, H, Ofs, Seg, Len : LongInt; Var Err : LongInt)
  : LongInt;
Var K : LongInt;
Begin
  EmsRegion := 0;
  If Typ = 0 Then
  Begin
    EmsRegion := VmLin(Seg, Ofs);
    Exit;
  End;
  If Not EmsHOk(H) Or (H = 0) Then
  Begin
    Err := $83;
    Exit;
  End;
  If Ofs >= 16384 Then
  Begin
    Err := $95;
    Exit;
  End;
  K := EmsFind(H, Seg);
  If (K < 0) Or (Seg * 16384 + Ofs + Len > EmsCount(H) * 16384) Then
  Begin
    Err := $93;
    Exit;
  End;
  EmsRegion := -1;
End;

{ Copier N octets entre memoire conventionnelle et pages logiques }
Procedure EmsCopy(STyp, SH, SOfs, SSeg, DTyp, DH, DOfs, DSeg, N : LongInt;
                  Xchg : Boolean);
Var A, B, K, C, T : LongInt;
Begin
  While N > 0 Do
  Begin
    C := N;
    If STyp = 1 Then
    Begin
      K := EmsFind(SH, SSeg);
      A := EmsPool + K * 16384 + SOfs;
      C := Min(C, 16384 - SOfs);
    End
    Else A := VmLin(SSeg, SOfs);
    If DTyp = 1 Then
    Begin
      K := EmsFind(DH, DSeg);
      B := EmsPool + K * 16384 + DOfs;
      C := Min(C, 16384 - DOfs);
    End
    Else B := VmLin(DSeg, DOfs);
    If STyp = 0 Then C := Min(C, $10000 - SOfs);
    If DTyp = 0 Then C := Min(C, $10000 - DOfs);
    If Xchg Then
      For K := 0 To C - 1 Do
      Begin
        T := Mem[0:A + K]; Mem[0:A + K] := Mem[0:B + K]; Mem[0:B + K] := T;
      End
    Else MoveMem(A, B, C);
    N := N - C;
    SOfs := SOfs + C; DOfs := DOfs + C;
    If STyp = 1 Then
      If SOfs >= 16384 Then
      Begin
        SOfs := SOfs - 16384; Inc(SSeg);
      End;
    If STyp = 0 Then
      If SOfs >= $10000 Then
      Begin
        SOfs := SOfs - 16; Inc(SSeg);
      End;
    If DTyp = 1 Then
      If DOfs >= 16384 Then
      Begin
        DOfs := DOfs - 16384; Inc(DSeg);
      End;
    If DTyp = 0 Then
      If DOfs >= $10000 Then
      Begin
        DOfs := DOfs - 16; Inc(DSeg);
      End;
  End;
End;

Procedure VmInt67;
Var AH, AL, H, L, P, I, N, K, E : LongInt;
Begin
  { EMS_MEMORY_LIMIT=0 : pas de pilote EMS (AH n'est pas change) }
  If VsEmsKB = 0 Then Exit;
  AH := VRH(fEax); AL := VRL(fEax);
  E := 0;
  Case AH Of
    $40 : ;
    $41 : If EmsFrame = 0 Then E := $80 Else VS(fEbx, EmsFrame);
    $42 :
    Begin
      VS(fEbx, EmsFree); VS(fEdx, EmsPages);
    End;
    $43, $5A :
    Begin
      N := VR(fEbx);
      If (AH = $43) And (N = 0) Then E := $89
      Else If N > EmsPages Then E := $87
      Else If N > EmsFree Then E := $88
      Else
      Begin
        H := -1;
        For I := 1 To EmsHMax - 1 Do
          If Not EmsHUsed[I] Then
          Begin
            H := I;
            Break;
          End;
        If H < 0 Then E := $85
        Else If Not EmsAllocP(H, N) Then E := $88
        Else
        Begin
          EmsHUsed[H] := True; EmsHName[H] := ''; EmsHSaved[H] := False;
          VS(fEdx, H);
        End;
      End;
    End;
    $44 :
    Begin
      H := VR(fEdx); L := VR(fEbx);
      If Not EmsHOk(H) Then E := $83
      Else If AL > 3 Then E := $8B
      Else If (L <> $FFFF) And (EmsFind(H, L) < 0) Then E := $8A
      Else If L = $FFFF Then EmsSetMap(AL, -1, -1)
      Else EmsSetMap(AL, H, L);
    End;
    $45 :
    Begin
      H := VR(fEdx);
      If Not EmsHOk(H) Then E := $83
      Else If EmsHSaved[H] Then E := $86
      Else
      Begin
        For I := 0 To 3 Do If EmsMapH[I] = H Then EmsSetMap(I, -1, -1);
        For I := 0 To EmsPages - 1 Do If EmsPgH[I] = H Then EmsPgH[I] := -1;
        If H <> 0 Then EmsHUsed[H] := False;
        EmsHName[H] := '';
      End;
    End;
    $46 : VSL(fEax, $40);
    $47, $48 :
    Begin
      H := VR(fEdx);
      If Not EmsHOk(H) Then E := $83
      Else If AH = $47 Then
      Begin
        If EmsHSaved[H] Then E := $8D
        Else
        Begin
          For I := 0 To 3 Do
          Begin
            EmsSvH[H * 4 + I] := EmsMapH[I]; EmsSvL[H * 4 + I] := EmsMapL[I];
          End;
          EmsHSaved[H] := True;
        End;
      End
      Else If Not EmsHSaved[H] Then E := $8E
      Else
      Begin
        For I := 0 To 3 Do EmsSetMap(I, EmsSvH[H * 4 + I], EmsSvL[H * 4 + I]);
        EmsHSaved[H] := False;
      End;
    End;
    $4B :
    Begin
      N := 0;
      For I := 0 To EmsHMax - 1 Do If EmsHUsed[I] Then Inc(N);
      VS(fEbx, N);
    End;
    $4C :
      If Not EmsHOk(VR(fEdx)) Then E := $83
      Else VS(fEbx, EmsCount(VR(fEdx)));
    $4D :
    Begin
      P := VmPtr(fEs, fEdi);
      N := 0;
      For I := 0 To EmsHMax - 1 Do
        If EmsHUsed[I] Then
        Begin
          MemW[0:P + N * 4] := I; MemW[0:P + N * 4 + 2] := EmsCount(I);
          Inc(N);
        End;
      VS(fEbx, N);
    End;
    $4E, $4F :
    Begin
      { contexte : 4 x (poignee, page) ; 4Fh : nombre de pages en tete }
      K := 16;
      If AH = $4F Then K := 18;
      Case AL Of
        0 :
        Begin
          If AH = $4E Then P := VmPtr(fEs, fEdi) Else P := VmPtr(fEs, fEdi);
          If AH = $4F Then
          Begin
            MemW[0:P] := 4; P := P + 2;
          End;
          For I := 0 To 3 Do
          Begin
            MemW[0:P + I * 4] := EmsMapH[I] And $FFFF;
            MemW[0:P + I * 4 + 2] := EmsMapL[I] And $FFFF;
          End;
        End;
        1 :
        Begin
          P := VmPtr(fDs, fEsi);
          If AH = $4F Then P := P + 2;
          For I := 0 To 3 Do
          Begin
            H := MemW[0:P + I * 4]; L := MemW[0:P + I * 4 + 2];
            If H = $FFFF Then H := -1;
            EmsSetMap(I, H, L);
          End;
        End;
        2 :
          If AH = $4E Then
          Begin
            P := VmPtr(fEs, fEdi);
            For I := 0 To 3 Do
            Begin
              MemW[0:P + I * 4] := EmsMapH[I] And $FFFF;
              MemW[0:P + I * 4 + 2] := EmsMapL[I] And $FFFF;
            End;
            P := VmPtr(fDs, fEsi);
            For I := 0 To 3 Do
            Begin
              H := MemW[0:P + I * 4]; L := MemW[0:P + I * 4 + 2];
              If H = $FFFF Then H := -1;
              EmsSetMap(I, H, L);
            End;
          End
          Else VSL(fEax, K);
        3 : VSL(fEax, K);
      Else
        E := $8F;
      End;
    End;
    $50 :
    Begin
      H := VR(fEdx);
      P := VmPtr(fDs, fEsi);
      If Not EmsHOk(H) Then E := $83
      Else If AL > 1 Then E := $8F
      Else
        For I := 0 To VR(fEcx) - 1 Do
        Begin
          L := MemW[0:P + I * 4]; K := MemW[0:P + I * 4 + 2];
          If AL = 1 Then K := (K - EmsFrame) Div $400;
          If (K < 0) Or (K > 3) Then E := $8B
          Else If L = $FFFF Then EmsSetMap(K, -1, -1)
          Else If EmsFind(H, L) < 0 Then E := $8A
          Else EmsSetMap(K, H, L);
        End;
    End;
    $51 :
    Begin
      H := VR(fEdx); N := VR(fEbx);
      If Not EmsHOk(H) Then E := $83
      Else
      Begin
        K := EmsCount(H);
        If N > K Then
        Begin
          If Not EmsAllocP(H, N - K) Then E := $88;
        End
        Else
        Begin
          For I := 0 To EmsPages - 1 Do
            If (EmsPgH[I] = H) And (EmsPgL[I] >= N) Then EmsPgH[I] := -1;
          For I := 0 To 3 Do
            If (EmsMapH[I] = H) And (EmsMapL[I] >= N) Then
              EmsSetMap(I, -1, -1);
        End;
        VS(fEbx, EmsCount(H));
      End;
    End;
    $52 :
      If Not EmsHOk(VR(fEdx)) Then E := $83
      Else If AL = 0 Then VSL(fEax, 0)
      Else If AL = 1 Then
      Begin
        If VRL(fEbx) <> 0 Then E := $91;
      End
      Else If AL = 2 Then VSL(fEax, 0)
      Else E := $8F;
    $53 :
    Begin
      H := VR(fEdx);
      If Not EmsHOk(H) Then E := $83
      Else If AL = 0 Then
      Begin
        P := VmPtr(fEs, fEdi);
        FillMem(P, 8, 0);
        For I := 1 To Length(EmsHName[H]) Do
          Mem[0:P + I - 1] := Ord(EmsHName[H][I]);
      End
      Else If AL = 1 Then
      Begin
        P := VmPtr(fDs, fEsi);
        EmsHName[H] := '';
        For I := 0 To 7 Do
          If Mem[0:P + I] <> 0 Then
            EmsHName[H] := EmsHName[H] + Chr(Mem[0:P + I]);
      End
      Else E := $8F;
    End;
    $54 :
      Case AL Of
        0 :
        Begin
          P := VmPtr(fEs, fEdi);
          N := 0;
          For I := 0 To EmsHMax - 1 Do
            If EmsHUsed[I] Then
            Begin
              MemW[0:P + N * 10] := I;
              FillMem(P + N * 10 + 2, 8, 0);
              For K := 1 To Length(EmsHName[I]) Do
                Mem[0:P + N * 10 + 1 + K] := Ord(EmsHName[I][K]);
              Inc(N);
            End;
          VSL(fEax, N);
        End;
        1 :
        Begin
          P := VmPtr(fDs, fEsi);
          E := $A0;
          For I := 1 To EmsHMax - 1 Do
            If EmsHUsed[I] And (EmsHName[I] <> '') And
               (EmsHName[I] = PStrN(P, 8)) Then
            Begin
              VS(fEdx, I);
              E := 0;
            End;
        End;
        2 : VS(fEbx, EmsHMax);
      Else
        E := $8F;
      End;
    $57 :
    Begin
      { DS:SI : longueur (dword), source (type, poignee, decalage,
        segment ou page), but (idem) }
      P := VmPtr(fDs, fEsi);
      N := MemL[0:P];
      If N > $100000 Then E := $96
      Else If (EmsRegion(Mem[0:P + 4], MemW[0:P + 5], MemW[0:P + 7],
                         MemW[0:P + 9], N, E) <> 0) And
              (EmsRegion(Mem[0:P + 11], MemW[0:P + 12], MemW[0:P + 14],
                         MemW[0:P + 16], N, E) <> 0) Then
      Begin
          EmsCopy(Mem[0:P + 4], MemW[0:P + 5], MemW[0:P + 7], MemW[0:P + 9],
                  Mem[0:P + 11], MemW[0:P + 12], MemW[0:P + 14],
                  MemW[0:P + 16], N, AL = 1);
      End;
    End;
    $58 :
    Begin
      If (AL = 0) And (EmsFrame <> 0) Then
      Begin
        P := VmPtr(fEs, fEdi);
        For I := 0 To 3 Do
        Begin
          MemW[0:P + I * 4] := EmsFrame + I * $400;
          MemW[0:P + I * 4 + 2] := I;
        End;
      End;
      If EmsFrame = 0 Then VS(fEcx, 0) Else VS(fEcx, 4);
    End;
    $59 :
      If AL = 1 Then
      Begin
        VS(fEbx, EmsFree); VS(fEdx, EmsPages);
      End
      Else E := $A4;
    $5B : If AL = 0 Then
          Begin
            VSL(fEbx, 0); VSeg(fEs, 0); VS(fEdi, 0);
          End
          Else E := $8F;
    $5C : ;
    $5D : E := $A4;
  Else
    E := $84;
  End;
  VSH(fEax, E);
End;

{ ------------------------------------------------------------------ }
{ Serveur DPMI 0.9 (mode protege des programmes DOS)                 }
{ ------------------------------------------------------------------ }
{ INT 2Fh AX=1687h annonce le serveur et donne son point d'entree
  (F000:VmDpmiO). Le client (16 ou 32 bits) passe en mode protege dans
  la meme tache : son code tourne en anneau 3 avec des selecteurs de la
  LDT du noyau (ceux de Win16), sous le repertoire de pages de la
  machine (le premier megaoctet est celui de la machine, la memoire
  allouee par 0501h est prise dans le tas). Le contexte de registres du
  moniteur passe d'un mode a l'autre : une interruption logicielle sans
  gestionnaire en mode protege est reflechie en mode reel (pile reelle
  du serveur, retour par F000:VmRmRetO), comme 0300h-0302h ; les
  rappels en mode reel (0303h), la commutation brute (0306h) et les
  gestionnaires d'exceptions (0202h/0203h) passent par de petites
  souches HLT du segment de code du serveur (anneau 3). Les
  interruptions materielles virtuelles (horloge, clavier) vont aux
  gestionnaires installes en mode protege, sinon au mode reel. }

Const
  VmXmsO = $0260;           { F000 : point d'entree XMS (HLT) }
  VmDpmiO = $0261;          { entree en mode protege (HLT) }
  VmRmRetO = $0262;         { fin d'une interruption reflechie (HLT) }
  VmRawPmO = $0263;         { commutation brute reel -> protege (HLT) }
  VmRetfO = $0264;          { RETF (sauvegarde d'etat, 0305h) }
  VmCbO = $0270;            { 16 rappels en mode reel (HLT) }
  VmPmDefO = $0400;         { gestionnaires par defaut (HLT) }
  VmExcRetO = $0500;        { fin d'un gestionnaire d'exception }
  VmCbRetO = $0501;         { fin d'un rappel (IRET du client) }
  VmRawRmO = $0502;         { commutation brute protege -> reel }
  VmIrqRetO = $0503;        { fin d'une interruption materielle }
  VmExcDefO = $0504;        { gestionnaire d'exception par defaut }
  VmPmRetfO = $0505;        { RETF en mode protege }
  VmVendorO = $0506;        { API du fournisseur 'MS-DOS' (CALL FAR) }
  DpOwner = $DD;            { proprietaire des selecteurs du client }
  VmSvMax = 16;
  VmSvW = 22;               { mots par contexte sauve }

Var
  VmDpmi : Boolean;
  VmDpmiPsp, VmDpmiEnv, VmHostCs : LongInt;
  VmPmVSel, VmPmVOfs : Array[0..255] Of LongInt;
  VmExcSel, VmExcOfs : Array[0..31] Of LongInt;
  VmRmStk, VmRmSp : LongInt;
  VmPmStkSel, VmPmStkLin, VmPmStkTop, VmCbStkSel : LongInt;
  VmSv : Array[0..VmSvMax * VmSvW - 1] Of LongInt;
  VmSvN : LongInt;
  VmMbLin, VmMbSize, VmMbBlk : Array[0..63] Of LongInt;
  VmCbUsed : Array[0..15] Of Boolean;
  VmCbPSel, VmCbPOfs, VmCbSSel, VmCbSOfs : Array[0..15] Of LongInt;
  VmSgSeg, VmSgSel : Array[0..63] Of LongInt;
  VmSgN : LongInt;
  VmIrqSv : Array[0..47] Of LongInt;
  VmIrqN : LongInt;
  VmLdtSel : LongInt;           { alias de la LDT (API 'MS-DOS' 0100h) }

{ ------------------------- descripteurs ---------------------------- }

Function VmDescI(Sel : LongInt) : LongInt;
Begin
  VmDescI := -1;
  If (Sel And 4) = 0 Then Exit;
  Sel := (Sel Shr 3) And $1FFF;
  If (Sel > 0) And (Sel < LdtMax) And LdtUsed[Sel] Then VmDescI := Sel;
End;

{ Acc : octet d'acces (bits 0-7) et drapeaux G, D/B, AVL (bits 12-15) }
Procedure VmDescSet(I, Base, Limit, Acc : LongInt);
Var G : LongInt;
Begin
  G := Acc And $8000;
  If (Limit < 0) Or (Limit > $FFFFF) Then
  Begin
    Limit := (Limit Shr 12) And $FFFFF;
    G := $8000;
  End
  Else If G <> 0 Then Limit := Limit Shr 12;
  Ldt[I * 2] := (Limit And $FFFF) Or ((Base And $FFFF) Shl 16);
  Ldt[I * 2 + 1] := ((Base Shr 16) And $FF) Or ((Acc And $FF) Shl 8) Or
                    (Limit And $F0000) Or ((Acc And $7000) Shl 8) Or
                    (G Shl 8) Or (Base And LongInt($FF000000));
End;

Function VmDescAcc(I : LongInt) : LongInt;
Begin
  VmDescAcc := ((Ldt[I * 2 + 1] Shr 8) And $FF) Or
               ((Ldt[I * 2 + 1] Shr 8) And $F000);
End;

{ Selecteurs du client (proprietaire DpOwner) }
Function VmSelNew(N, Base, Limit, Acc : LongInt) : LongInt;
Var S, I : LongInt;
Begin
  S := SelAlloc(N);
  VmSelNew := S;
  If S = 0 Then Exit;
  For I := 0 To N - 1 Do
  Begin
    GOwner[(S Shr 3) + I] := DpOwner;
    VmDescSet((S Shr 3) + I, Base + I * $10000, Limit, Acc);
  End;
End;

Function VmSelOwn(S : LongInt) : Boolean;
Var I : LongInt;
Begin
  I := VmDescI(S);
  VmSelOwn := (I > 0) And (GOwner[I] = DpOwner);
End;

{ Adresse (noyau) d'une adresse lineaire du client : le premier Mo est
  celui de la machine }
Function VmLK(L : LongInt) : LongInt;
Begin
  If (L >= 0) And (L < $100000) Then VmLK := VmRam + L Else VmLK := L;
End;

Function VmPmLin(Sel, Ofs : LongInt) : LongInt;
Begin
  VmPmLin := VmLK(SelBase(Sel And $FFFF) + Ofs);
End;

Function VmSelBig(Sel : LongInt) : Boolean;
Var I : LongInt;
Begin
  I := VmDescI(Sel);
  VmSelBig := (I > 0) And ((Ldt[I * 2 + 1] And $400000) <> 0);
End;

{ (E)DI, (E)SI, (E)DX selon la taille du client }
Function VmOfsR(R : LongInt) : LongInt;
Begin
  If Vm32 Then VmOfsR := MemL[0:VmF + R] Else VmOfsR := VR(R);
End;

Function VmPmPtr(SegR, OfsR : LongInt) : LongInt;
Begin
  VmPmPtr := VmPmLin(VR(SegR), VmOfsR(OfsR));
End;

{ ------------------------ pile du client --------------------------- }

Procedure VmPmPush(V, Sz : LongInt);
Var Sp : LongInt;
Begin
  If VmSelBig(VR(fSs)) Then Sp := MemL[0:VmF + fEsp] - Sz
  Else Sp := (VR(fEsp) - Sz) And $FFFF;
  If VmSelBig(VR(fSs)) Then MemL[0:VmF + fEsp] := Sp Else VS(fEsp, Sp);
  If Sz = 4 Then MemL[0:VmPmLin(VR(fSs), Sp)] := V
  Else MemW[0:VmPmLin(VR(fSs), Sp)] := V And $FFFF;
End;

Function VmPmPop(Sz : LongInt) : LongInt;
Var Sp : LongInt;
Begin
  If VmSelBig(VR(fSs)) Then Sp := MemL[0:VmF + fEsp]
  Else Sp := VR(fEsp);
  If Sz = 4 Then VmPmPop := MemL[0:VmPmLin(VR(fSs), Sp)]
  Else VmPmPop := MemW[0:VmPmLin(VR(fSs), Sp)];
  If VmSelBig(VR(fSs)) Then MemL[0:VmF + fEsp] := Sp + Sz
  Else VS(fEsp, Sp + Sz);
End;

Function VmPmSz : LongInt;
Begin
  If Vm32 Then VmPmSz := 4 Else VmPmSz := 2;
End;

Procedure VmPmGo(Sel, Ofs : LongInt);
Begin
  VSeg(fCs, Sel);
  If Vm32 Then MemL[0:VmF + fEip] := Ofs
  Else MemL[0:VmF + fEip] := Ofs And $FFFF;
End;

{ FLAGS du client (IF virtuel) }
Function VmPmFlags : LongInt;
Begin
  VmPmFlags := (MemL[0:VmF + fFl] And $0DD5) Or 2 Or (Ord(VmIF) * $200);
End;

{ --------------------- contextes sauves ---------------------------- }
{ mots 0-17 : registres ; 18 : sorte (1 interruption, 2 appel 0300h, 3
  rappel, 4 exception) ; 19 : auxiliaire ; 20 : IF virtuel ; 21 : mode }

Procedure VmSave(Kind, Aux : LongInt);
Var B : LongInt;
Begin
  If VmSvN >= VmSvMax Then
  Begin
    VmCrash('DPMI : trop de changements de mode imbriques');
    Exit;
  End;
  B := VmSvN * VmSvW;
  MoveMem(LongInt(@VmCtx), LongInt(@VmSv[B]), 72);
  VmSv[B + 18] := Kind; VmSv[B + 19] := Aux;
  VmSv[B + 20] := Ord(VmIF); VmSv[B + 21] := Ord(VmPM);
  Inc(VmSvN);
End;

{ Passer au mode reel sur la pile reelle du serveur (registres generaux
  gardes) }
Procedure VmToRm;
Begin
  VmPM := False;
  VSeg(fDs, 0); VSeg(fEs, 0); VSeg(fFs, 0); VSeg(fGs, 0);
  VSeg(fSs, VmRmStk);
  VmRmSp := VmRmSp - 256;
  MemL[0:VmF + fEsp] := VmRmSp + 256;
  MemL[0:VmF + fFl] := MemL[0:VmF + fFl] And Not $100;
End;

{ Interruption N reflechie en mode reel ; PopFr : un cadre IRET du
  client est a retirer au retour (gestionnaire par defaut atteint) }
Procedure VmReflect(N : LongInt; PopFr : Boolean);
Var V : LongInt;
Begin
  VmSave(1, Ord(PopFr));
  VmToRm;
  VmPush(VmVFlags); VmPush(VmBios); VmPush(VmRmRetO);
  VmIF := False;
  V := MemL[0:VmRam + N * 4];
  VmGoto(V Shr 16, V And $FFFF);
  If V = (LongInt(VmBios) Shl 16) + VmStubO + N Then VmService(N);
End;

{ Retour au mode protege (F000:VmRmRetO atteint en mode reel) }
Procedure VmRmReturn;
Var B, K, L, Fl, I : LongInt; R : Array[0..17] Of LongInt;
Begin
  Dec(VmSvN);
  B := VmSvN * VmSvW;
  K := VmSv[B + 18];
  MoveMem(LongInt(@VmCtx), LongInt(@R), 72);
  VmRmSp := VmRmSp + 256;
  MoveMem(LongInt(@VmSv[B]), LongInt(@VmCtx), 72);
  VmIF := VmSv[B + 20] <> 0;
  VmPM := VmSv[B + 21] <> 0;
  Fl := R[10];
  If K = 1 Then
  Begin
    { interruption : registres generaux et indicateurs du resultat }
    For I := 0 To 7 Do
      If I <> 3 Then VmCtx[I] := R[I];
    VmCtx[10] := (VmCtx[10] And Not $8D5) Or (Fl And $8D5);
    If VmSv[B + 19] <> 0 Then
    Begin
      { IRET du cadre empile par le client }
      L := VmPmPop(VmPmSz);
      I := VmPmPop(VmPmSz);
      VmPmGo(I, L);
      L := VmPmPop(VmPmSz);
      VmIF := (L And $200) <> 0;
      VmCtx[10] := (VmCtx[10] And $8D5) Or (L And $500) Or $202;
    End;
  End
  Else If K = 2 Then
  Begin
    { 0300h-0302h : registres reels ecrits dans la structure }
    L := VmSv[B + 19];
    MemL[0:L] := R[0]; MemL[0:L + 4] := R[1]; MemL[0:L + 8] := R[2];
    MemL[0:L + 16] := R[4]; MemL[0:L + 20] := R[5];
    MemL[0:L + 24] := R[6]; MemL[0:L + 28] := R[7];
    MemW[0:L + 32] := Fl And $FFFF;
    MemW[0:L + 34] := R[13]; MemW[0:L + 36] := R[14];
    MemW[0:L + 38] := R[15]; MemW[0:L + 40] := R[16];
    MemW[0:L + 42] := R[8]; MemW[0:L + 44] := R[9];
    MemW[0:L + 46] := R[11]; MemW[0:L + 48] := R[12];
    VmSetCF(False);
  End;
End;

{ ---------------------- entree en mode protege --------------------- }

Function DpSegSel(Seg : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To VmSgN - 1 Do
    If VmSgSeg[I] = Seg Then
    Begin
      DpSegSel := VmSgSel[I];
      Exit;
    End;
  I := VmSelNew(1, Seg * 16, $FFFF, $F2);
  If (I <> 0) And (VmSgN < 64) Then
  Begin
    VmSgSeg[VmSgN] := Seg; VmSgSel[VmSgN] := I;
    Inc(VmSgN);
  End;
  DpSegSel := I;
End;

{ CALL FAR F000:VmDpmiO : AX bit 0 = client 32 bits }
Procedure DpEnter;
Var Ip, Cs, Max, I, Own, CsS, DsS, SsS, Ps, En : LongInt;
Begin
  Ip := VmPop; Cs := VmPop;
  VmGoto(Cs, Ip);
  If VmDpmi Then
  Begin
    VmSetCF(True);
    VS(fEax, $8011);
    Exit;
  End;
  Vm32 := (VR(fEax) And 1) <> 0;
  VmSgN := 0; VmSvN := 0; VmIrqN := 0;
  For I := 0 To 63 Do VmMbBlk[I] := 0;
  For I := 0 To 15 Do VmCbUsed[I] := False;
  { pile reelle du serveur : les 4 Ko (SI = 100h paragraphes) donnes
    par le client dans ES ; pile protegee de 8 Ko }
  VmRmStk := VR(fEs);
  If VmRmStk = 0 Then VmRmStk := McbAlloc(256, VmCurPsp, Max);
  Own := VmHeapOwn; VmHeapOwn := 1;
  VmPmStkLin := VmKAlloc(8192);
  VmHeapOwn := Own;
  If (VmRmStk = 0) Or (VmPmStkLin = 0) Then
  Begin
    VmSetCF(True);
    VS(fEax, $8012);
    Exit;
  End;
  VmRmSp := 4096 - 16;
  VmPmStkTop := 8192 - 16;
  I := $40FA * Ord(Vm32) + $FA * Ord(Not Vm32);
  VmHostCs := VmSelNew(1, $F0000, $FFFF, I);
  VmPmStkSel := VmSelNew(1, VmPmStkLin, 8191, $F2 Or ($4000 * Ord(Vm32)));
  VmCbStkSel := VmSelNew(1, 0, $FFFF, $F2);
  CsS := VmSelNew(1, Cs * 16, $FFFF, $FA);
  DsS := DpSegSel(VR(fDs));
  If VR(fSs) = VR(fDs) Then SsS := DsS
  Else SsS := VmSelNew(1, VR(fSs) * 16, $FFFF, $F2);
  Ps := VmSelNew(1, VmCurPsp * 16, $FF, $F2);
  VmDpmiEnv := MemW[0:VmLin(VmCurPsp, $2C)];
  En := VmSelNew(1, VmDpmiEnv * 16, $FFFF, $F2);
  If (VmHostCs = 0) Or (CsS = 0) Or (SsS = 0) Or (Ps = 0) Then
  Begin
    VmSetCF(True);
    VS(fEax, $8011);
    Exit;
  End;
  MemW[0:VmLin(VmCurPsp, $2C)] := En;
  VmPspSel := Ps;
  { alias de la LDT : ses pages deviennent accessibles a l'anneau 3 }
  VmLdtSel := VmSelNew(1, LongInt(@Ldt), LdtMax * 8 - 1, $F2);
  For I := LongInt(@Ldt) Shr 12 To (LongInt(@Ldt) + LdtMax * 8 - 1) Shr 12 Do
    If I < 1024 Then MemL[0:VmPt + I * 4] := (I Shl 12) Or 7;
  For I := 0 To 255 Do
  Begin
    VmPmVSel[I] := VmHostCs; VmPmVOfs[I] := VmPmDefO + I;
  End;
  For I := 0 To 31 Do
  Begin
    VmExcSel[I] := 0; VmExcOfs[I] := 0;
  End;
  VmDpmiPsp := VmCurPsp;
  VmDpmi := True;
  VmPM := True;
  VSeg(fCs, CsS); MemL[0:VmF + fEip] := Ip;
  VSeg(fSs, SsS); MemL[0:VmF + fEsp] := VR(fEsp);
  VSeg(fDs, DsS); VSeg(fEs, Ps); VSeg(fFs, 0); VSeg(fGs, 0);
  VmSetCF(False);
  VmLog('DPMI : client ' + IntStr(16 + 16 * Ord(Vm32)) + ' bits, PSP ' +
       HexStr(VmDpmiPsp, 4) + ' CS=' + HexStr(CsS, 4) + ' DS=' +
       HexStr(DsS, 4) + ' SS=' + HexStr(SsS, 4) + ' ES=' + HexStr(Ps, 4) +
       ' ' + HexStr(Ldt[(CsS Shr 3) * 2], 8) + ' ' +
       HexStr(Ldt[(CsS Shr 3) * 2 + 1], 8));
End;

{ Fin du client : selecteurs, memoire, rappels }
Procedure DpEnd;
Var I : LongInt;
Begin
  If Not VmDpmi Then Exit;
  For I := 1 To LdtMax - 1 Do
    If LdtUsed[I] And (GOwner[I] = DpOwner) Then SelFree((I Shl 3) Or 7, 1);
  For I := 0 To 63 Do
    If VmMbBlk[I] <> 0 Then
    Begin
      VmKFree(VmMbBlk[I]);
      VmMbBlk[I] := 0;
    End;
  If VmPmStkLin <> 0 Then VmKFree(VmPmStkLin);
  VmPmStkLin := 0;
  If VmRam <> 0 Then
    For I := LongInt(@Ldt) Shr 12 To (LongInt(@Ldt) + LdtMax * 8 - 1) Shr 12
    Do
      If (I >= 272) And (I < 1024) Then MemL[0:VmPt + I * 4] := (I Shl 12) Or 7;
  If VmRam <> 0 Then MemW[0:VmLin(VmDpmiPsp, $2C)] := VmDpmiEnv;
  VmDpmi := False;
  VmSvN := 0; VmIrqN := 0;
  VmPM := False;
  VmLog('DPMI : fin du client');
End;

{ ----------------------- services INT 31h -------------------------- }

Procedure DpFail(E : LongInt);
Begin
  VS(fEax, E);
  VmSetCF(True);
End;

{ 0300h-0302h : appel en mode reel avec la structure ES:(E)DI }
Procedure DpRmCall(Fn : LongInt);
Var L, Sp, Ss, N, V, Src, IntN : LongInt;
Begin
  IntN := VRL(fEbx);
  L := VmPmPtr(fEs, fEdi);
  N := VR(fEcx);
  Src := VmPmLin(VR(fSs), VmOfsR(fEsp));
  If Not VmSelBig(VR(fSs)) Then Src := VmPmLin(VR(fSs), VR(fEsp));
  VmSetCF(False);
  VmSave(2, L);
  VmPM := False;
  MemL[0:VmF + fEdi] := MemL[0:L]; MemL[0:VmF + fEsi] := MemL[0:L + 4];
  MemL[0:VmF + fEbp] := MemL[0:L + 8];
  MemL[0:VmF + fEbx] := MemL[0:L + 16]; MemL[0:VmF + fEdx] := MemL[0:L + 20];
  MemL[0:VmF + fEcx] := MemL[0:L + 24]; MemL[0:VmF + fEax] := MemL[0:L + 28];
  VmLoadFlags(MemW[0:L + 32]);
  VSeg(fEs, MemW[0:L + 34]); VSeg(fDs, MemW[0:L + 36]);
  VSeg(fFs, MemW[0:L + 38]); VSeg(fGs, MemW[0:L + 40]);
  Sp := MemW[0:L + 46]; Ss := MemW[0:L + 48];
  VmRmSp := VmRmSp - 256;
  If (Sp = 0) And (Ss = 0) Then
  Begin
    Ss := VmRmStk; Sp := VmRmSp + 256;
  End;
  VSeg(fSs, Ss); MemL[0:VmF + fEsp] := Sp;
  { parametres copies de la pile protegee }
  If N > 0 Then
  Begin
    Sp := (Sp - N * 2) And $FFFF;
    VS(fEsp, Sp);
    MoveMem(Src, VmLin(Ss, Sp), N * 2);
  End;
  If Fn <> $0301 Then VmPush(VmVFlags);
  VmPush(VmBios); VmPush(VmRmRetO);
  If Fn = $0300 Then
  Begin
    VmIF := False;
    V := MemL[0:VmRam + IntN * 4];
    VmGoto(V Shr 16, V And $FFFF);
    If V = (LongInt(VmBios) Shl 16) + VmStubO + IntN Then VmService(IntN);
  End
  Else VmGoto(MemW[0:L + 44], MemW[0:L + 42]);
End;

{ memoire des blocs DPMI de la machine (DPMI_MEMORY_LIMIT) }
Function DpMemUsed : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To 63 Do If VmMbBlk[I] <> 0 Then N := N + VmMbSize[I];
  DpMemUsed := N;
End;

Procedure DpMemInfo;
Var P, F : LongInt;
Begin
  P := VmPmPtr(fEs, fEdi);
  FillMem(P, 48, $FF);
  F := VmMemFree - 8 * 1048576;
  If F > VsDpmiMB * 1048576 - DpMemUsed Then F := VsDpmiMB * 1048576 - DpMemUsed;
  If F < 0 Then F := 0;
  MemL[0:P] := F;
  MemL[0:P + 4] := F Div 4096; MemL[0:P + 8] := F Div 4096;
  MemL[0:P + $0C] := (PhysTop - PhysProcBase) Div 4096;
  MemL[0:P + $10] := F Div 4096; MemL[0:P + $14] := F Div 4096;
  MemL[0:P + $18] := (PhysTop - PhysProcBase) Div 4096;
  MemL[0:P + $1C] := F Div 4096;
  MemL[0:P + $20] := 0;
End;

Function DpMemNew(Size : LongInt; Var H : LongInt) : Boolean;
Var I, A, Own : LongInt;
Begin
  DpMemNew := False;
  H := -1;
  For I := 0 To 63 Do
    If VmMbBlk[I] = 0 Then
    Begin
      H := I;
      Break;
    End;
  If (H < 0) Or (Size <= 0) Or (Size > VmMemFree - 8 * 1048576) Or
     (Size > VsDpmiMB * 1048576 - DpMemUsed) Then
    Exit;
  Own := VmHeapOwn; VmHeapOwn := 1;
  A := VmKAlloc(Size + 4096);
  VmHeapOwn := Own;
  If A = 0 Then Exit;
  VmMbBlk[H] := A;
  VmMbLin[H] := (A + 4095) And Not 4095;
  VmMbSize[H] := Size;
  DpMemNew := True;
End;

Procedure DpCall;
Var AX, I, S, B, L, N, P, Max, H, K, Acc : LongInt;
Begin
  AX := VR(fEax);
  VmSetCF(False);
  Case AX Of
    $0000 :
    Begin
      N := VR(fEcx);
      If N = 0 Then N := 1;
      S := VmSelNew(N, 0, 0, $F2);
      If S = 0 Then DpFail($8011) Else VS(fEax, S);
    End;
    $0001 :
      If Not VmSelOwn(VR(fEbx)) Then DpFail($8022)
      Else SelFree(VR(fEbx), 1);
    $0002 :
    Begin
      S := DpSegSel(VR(fEbx));
      If S = 0 Then DpFail($8011) Else VS(fEax, S);
    End;
    $0003 : VS(fEax, 8);
    $0006 :
      If VmDescI(VR(fEbx)) < 0 Then DpFail($8022)
      Else
      Begin
        B := SelBase(VR(fEbx));
        VS(fEcx, B Shr 16); VS(fEdx, B);
      End;
    $0007, $0008, $0009 :
    Begin
      I := VmDescI(VR(fEbx));
      If (I < 0) Or Not VmSelOwn(VR(fEbx)) Then DpFail($8022)
      Else
      Begin
        B := SelBase(VR(fEbx)); L := SelLimit(VR(fEbx));
        Acc := VmDescAcc(I);
        If AX = $0007 Then B := (VR(fEcx) Shl 16) Or VR(fEdx)
        Else If AX = $0008 Then
        Begin
          L := (VR(fEcx) Shl 16) Or VR(fEdx);
          Acc := Acc And Not $8000;
          If (L < 0) Or (L > $FFFFF) Then
          Begin
            If (L And $FFF) <> $FFF Then
            Begin
              DpFail($8021);
              Exit;
            End;
            Acc := Acc Or $8000;
          End;
        End
        Else
        Begin
          K := VR(fEcx);
          If ((K And $60) <> $60) Or ((K And $10) = 0) Then
          Begin
            DpFail($8021);
            Exit;
          End;
          Acc := (K And $FF) Or (((K Shr 8) And $D0) Shl 8);
        End;
        If (Acc And $8000) <> 0 Then
          VmDescSet(I, B, (L And LongInt($FFFFF000)) Or $FFF, Acc)
        Else VmDescSet(I, B, L, Acc);
      End;
    End;
    $000A :
    Begin
      I := VmDescI(VR(fEbx));
      If I < 0 Then DpFail($8022)
      Else
      Begin
        S := VmSelNew(1, 0, 0, $F2);
        If S = 0 Then DpFail($8011)
        Else
        Begin
          Ldt[(S Shr 3) * 2] := Ldt[I * 2];
          Ldt[(S Shr 3) * 2 + 1] := (Ldt[I * 2 + 1] And Not $0F00) Or $0200;
          VS(fEax, S);
        End;
      End;
    End;
    $000B :
    Begin
      I := VmDescI(VR(fEbx));
      If I < 0 Then DpFail($8022)
      Else
      Begin
        P := VmPmPtr(fEs, fEdi);
        MemL[0:P] := Ldt[I * 2]; MemL[0:P + 4] := Ldt[I * 2 + 1];
      End;
    End;
    $000C :
    Begin
      I := VmDescI(VR(fEbx));
      P := VmPmPtr(fEs, fEdi);
      If (I < 0) Or Not VmSelOwn(VR(fEbx)) Then DpFail($8022)
      Else If ((MemL[0:P + 4] And $8000) <> 0) And
              (((MemL[0:P + 4] And $6000) <> $6000) Or
               ((MemL[0:P + 4] And $1000) = 0)) Then DpFail($8021)
      Else
      Begin
        Ldt[I * 2] := MemL[0:P]; Ldt[I * 2 + 1] := MemL[0:P + 4];
      End;
    End;
    $0100 :
    Begin
      N := VR(fEbx);
      S := McbAlloc(N, VmDpmiPsp, Max);
      If S = 0 Then
      Begin
        DpFail(8); VS(fEbx, Max);
      End
      Else
      Begin
        K := (N * 16 + $FFFF) Div $10000;
        If K = 0 Then K := 1;
        I := VmSelNew(K, S * 16, N * 16 - 1, $F2);
        If I = 0 Then
        Begin
          McbFree(S);
          DpFail($8011);
        End
        Else
        Begin
          For P := 0 To K - 1 Do
            VmDescSet((I Shr 3) + P, S * 16 + P * $10000,
                      Min(N * 16 - P * $10000 - 1, $FFFF), $F2);
          VS(fEax, S); VS(fEdx, I);
        End;
      End;
    End;
    $0101, $0102 :
    Begin
      I := VmDescI(VR(fEdx));
      If (I < 0) Or Not VmSelOwn(VR(fEdx)) Then DpFail($8022)
      Else
      Begin
        S := SelBase(VR(fEdx)) Div 16;
        K := (SelLimit(VR(fEdx)) + $10000) Div $10000;
        If AX = $0101 Then
        Begin
          McbFree(S);
          SelFree(VR(fEdx), K);
        End
        Else
        Begin
          N := VR(fEbx);
          If ((N * 16 + $FFFF) Div $10000 > K) Or
             Not McbResize(S, N, Max) Then
          Begin
            DpFail(8); VS(fEbx, Max);
          End
          Else
            VmDescSet(I, S * 16, Min(N * 16 - 1, $FFFF), $F2);
        End;
      End;
    End;
    $0200 :
    Begin
      L := MemL[0:VmRam + VRL(fEbx) * 4];
      VS(fEcx, L Shr 16); VS(fEdx, L);
    End;
    $0201 : MemL[0:VmRam + VRL(fEbx) * 4] := (VR(fEcx) Shl 16) Or VR(fEdx);
    $0202 :
    Begin
      I := VRL(fEbx) And 31;
      If VmExcSel[I] = 0 Then
      Begin
        VS(fEcx, VmHostCs); MemL[0:VmF + fEdx] := VmExcDefO;
      End
      Else
      Begin
        VS(fEcx, VmExcSel[I]); MemL[0:VmF + fEdx] := VmExcOfs[I];
      End;
    End;
    $0203 :
    Begin
      I := VRL(fEbx) And 31;
      If (VR(fEcx) = VmHostCs) And (VmOfsR(fEdx) = VmExcDefO) Then
        VmExcSel[I] := 0
      Else
      Begin
        VmExcSel[I] := VR(fEcx); VmExcOfs[I] := VmOfsR(fEdx);
      End;
    End;
    $0204 :
    Begin
      I := VRL(fEbx);
      VS(fEcx, VmPmVSel[I]);
      If Vm32 Then MemL[0:VmF + fEdx] := VmPmVOfs[I]
      Else VS(fEdx, VmPmVOfs[I]);
    End;
    $0205 :
    Begin
      I := VRL(fEbx);
      VmPmVSel[I] := VR(fEcx); VmPmVOfs[I] := VmOfsR(fEdx);
    End;
    $0300, $0301, $0302 : DpRmCall(AX);
    $0303 :
    Begin
      K := -1;
      For I := 0 To 15 Do
        If Not VmCbUsed[I] Then
        Begin
          K := I;
          Break;
        End;
      If K < 0 Then DpFail($8015)
      Else
      Begin
        VmCbUsed[K] := True;
        VmCbPSel[K] := VR(fDs); VmCbPOfs[K] := VmOfsR(fEsi);
        VmCbSSel[K] := VR(fEs); VmCbSOfs[K] := VmOfsR(fEdi);
        VS(fEcx, VmBios); VS(fEdx, VmCbO + K);
      End;
    End;
    $0304 :
    Begin
      K := VR(fEdx) - VmCbO;
      If (VR(fEcx) <> VmBios) Or (K < 0) Or (K > 15) Then DpFail($8024)
      Else VmCbUsed[K] := False;
    End;
    $0305 :
    Begin
      VS(fEax, 0);
      VS(fEbx, VmBios); VS(fEcx, VmRetfO);
      VS(fEsi, VmHostCs); MemL[0:VmF + fEdi] := VmPmRetfO;
    End;
    $0306 :
    Begin
      VS(fEbx, VmBios); VS(fEcx, VmRawPmO);
      VS(fEsi, VmHostCs); MemL[0:VmF + fEdi] := VmRawRmO;
    End;
    $0400 :
    Begin
      VS(fEax, $005A); VS(fEbx, 1); VS(fEcx, 4); VS(fEdx, $0870);
    End;
    $0500 : DpMemInfo;
    $0501 :
    Begin
      N := (VR(fEbx) Shl 16) Or VR(fEcx);
      If Not DpMemNew(N, H) Then DpFail($8012)
      Else
      Begin
        VS(fEbx, VmMbLin[H] Shr 16); VS(fEcx, VmMbLin[H]);
        VS(fEsi, 0); VS(fEdi, H + 1);
      End;
    End;
    $0502 :
    Begin
      H := ((VR(fEsi) Shl 16) Or VR(fEdi)) - 1;
      If (H < 0) Or (H > 63) Or (VmMbBlk[H] = 0) Then DpFail($8023)
      Else
      Begin
        VmKFree(VmMbBlk[H]);
        VmMbBlk[H] := 0;
      End;
    End;
    $0503 :
    Begin
      H := ((VR(fEsi) Shl 16) Or VR(fEdi)) - 1;
      N := (VR(fEbx) Shl 16) Or VR(fEcx);
      If (H < 0) Or (H > 63) Or (VmMbBlk[H] = 0) Then DpFail($8023)
      Else If Not DpMemNew(N, K) Then DpFail($8012)
      Else
      Begin
        MoveMem(VmMbLin[H], VmMbLin[K], Min(N, VmMbSize[H]));
        VmKFree(VmMbBlk[H]);
        VmMbBlk[H] := VmMbBlk[K]; VmMbLin[H] := VmMbLin[K];
        VmMbSize[H] := VmMbSize[K];
        VmMbBlk[K] := 0;
        VS(fEbx, VmMbLin[H] Shr 16); VS(fEcx, VmMbLin[H]);
      End;
    End;
    $0600, $0601, $0602, $0603, $0702, $0703, $0801 : ;
    $0604 :
    Begin
      VS(fEbx, 0); VS(fEcx, 4096);
    End;
    $0800 :
    Begin
      L := (VR(fEbx) Shl 16) Or VR(fEcx);
      If (L >= 0) And (L < $100000) Then DpFail($8021);
    End;
    $0900 :
    Begin
      VSL(fEax, Ord(VmIF)); VmIF := False;
    End;
    $0901 :
    Begin
      VSL(fEax, Ord(VmIF)); VmIF := True;
    End;
    $0902 : VSL(fEax, Ord(VmIF));
    $0A00 :
      If PStrN(VmPmPtr(fDs, fEsi), 7) = 'MS-DOS' Then
      Begin
        VSeg(fEs, VmHostCs); MemL[0:VmF + fEdi] := VmVendorO;
      End
      Else DpFail($8001);
  Else
    DpFail($8001);
  End;
End;

{ ----------------------- interruptions ----------------------------- }

Procedure VmPmDefault(N : LongInt; Frame : Boolean); Forward;
Procedure VmPmIret; Forward;

Function VmPmDef(N : LongInt) : Boolean;
Begin
  VmPmDef := (VmPmVSel[N] = VmHostCs) And (VmPmVOfs[N] = VmPmDefO + N);
End;

{ Interruption N vers le client : gestionnaire installe (cadre IRET ;
  materielle : retour par VmIrqRetO pour retablir IF), sinon reflexion
  en mode reel }
Procedure VmPmDeliver(N : LongInt; Hw : Boolean);
Var Sz : LongInt;
Begin
  If VmPmDef(N) Then
  Begin
    VmPmDefault(N, False);
    Exit;
  End;
  Sz := VmPmSz;
  If Hw Then
  Begin
    If VmIrqN >= 16 Then Exit;
    VmIrqSv[VmIrqN * 3] := VR(fCs);
    VmIrqSv[VmIrqN * 3 + 1] := MemL[0:VmF + fEip];
    VmIrqSv[VmIrqN * 3 + 2] := MemL[0:VmF + fFl];
    Inc(VmIrqN);
    VmPmPush(VmPmFlags, Sz); VmPmPush(VmHostCs, Sz); VmPmPush(VmIrqRetO, Sz);
    VmIF := False;
  End
  Else
  Begin
    VmPmPush(VmPmFlags, Sz); VmPmPush(VR(fCs), Sz);
    VmPmPush(MemL[0:VmF + fEip], Sz);
  End;
  MemL[0:VmF + fFl] := MemL[0:VmF + fFl] And Not $100;
  VmPmGo(VmPmVSel[N], VmPmVOfs[N]);
End;

{ Gestionnaire par defaut du serveur pour l'interruption N : INT 31h
  (services DPMI), INT 21h (DOS, pointeurs traduits), INT 2Fh 1686h et
  168Ah ; les autres sont reflechies en mode reel. Frame : un cadre IRET
  du client est sur sa pile (gestionnaire chaine). }
Procedure VmPmDefault(N : LongInt; Frame : Boolean);
Var T : String; Spec : Boolean;
Begin
  Spec := (N = $31) Or (N = $21) Or
          ((N = $2F) And ((VR(fEax) = $1686) Or (VR(fEax) = $168A)));
  If Not Spec Then
  Begin
    VmReflect(N, Frame);
    Exit;
  End;
  If Frame Then VmPmIret;
  If N = $21 Then VmInt21
  Else If N = $31 Then
  Begin
    If VmTrace Then T := 'INT 31h ' + VmRegStr;
    DpCall;
    If VmTrace Then
      VmLog(T + ' -> CF=' + IntStr(MemL[0:VmF + fFl] And 1) + ' AX=' +
           HexStr(VR(fEax), 4) + ' BX=' + HexStr(VR(fEbx), 4) + ' CX=' +
           HexStr(VR(fEcx), 4) + ' DX=' + HexStr(VR(fEdx), 4));
  End
  Else If VR(fEax) = $1686 Then VS(fEax, 0)
  Else If PStrN(VmPmPtr(fDs, fEsi), 7) = 'MS-DOS' Then
  Begin
    VSL(fEax, 0);
    VSeg(fEs, VmHostCs); MemL[0:VmF + fEdi] := VmVendorO;
  End;
End;

{ INT N execute par le client (EIP apres l'instruction) }
Procedure VmPmSoftInt(N : LongInt);
Begin
  VmPmDeliver(N, False);
End;

Function VmPmCode(Ofs : LongInt) : LongInt;
Begin
  VmPmCode := Mem[0:VmPmLin(VR(fCs), Ofs)];
End;

{ Exception du client : son gestionnaire (0203h) sur la pile du
  serveur, ou fin du programme }
Procedure VmPmExc(V : LongInt);
Var Sz, Sp, P : LongInt;
Begin
  If (V < 32) And (VmExcSel[V] <> 0) And (VmPmStkTop > 1024) Then
  Begin
    If VmTrace Then
      VmLog('PM exception ' + HexStr(V, 2) + ' code ' + HexStr(VmErrCode, 4) +
           ' en ' + HexStr(VR(fCs), 4) + ':' +
           HexStr(MemL[0:VmF + fEip], 8) + ' ' + VmRegStr + ' octets ' +
           HexStr(VmPmCode(MemL[0:VmF + fEip]), 2) + ' ' +
           HexStr(VmPmCode(MemL[0:VmF + fEip] + 1), 2) + ' ' +
           HexStr(VmPmCode(MemL[0:VmF + fEip] + 2), 2) + ' ' +
           HexStr(VmPmCode(MemL[0:VmF + fEip] + 3), 2));
    Sz := VmPmSz;
    Sp := VmPmStkTop - 8 * Sz;
    VmPmStkTop := VmPmStkTop - 1024;
    P := VmPmStkLin + Sp;
    If Sz = 4 Then
    Begin
      MemL[0:P] := VmExcRetO; MemL[0:P + 4] := VmHostCs;
      MemL[0:P + 8] := VmErrCode; MemL[0:P + 12] := MemL[0:VmF + fEip];
      MemL[0:P + 16] := VR(fCs); MemL[0:P + 20] := VmPmFlags;
      MemL[0:P + 24] := MemL[0:VmF + fEsp]; MemL[0:P + 28] := VR(fSs);
    End
    Else
    Begin
      MemW[0:P] := VmExcRetO; MemW[0:P + 2] := VmHostCs;
      MemW[0:P + 4] := VmErrCode; MemW[0:P + 6] := VR(fEip);
      MemW[0:P + 8] := VR(fCs); MemW[0:P + 10] := VmPmFlags;
      MemW[0:P + 12] := VR(fEsp); MemW[0:P + 14] := VR(fSs);
    End;
    VSeg(fSs, VmPmStkSel); MemL[0:VmF + fEsp] := Sp;
    VmPmGo(VmExcSel[V], VmExcOfs[V]);
    Exit;
  End;
  If V In [0, 1, 3, 4, 5, 7] Then
  Begin
    VmPmDeliver(V, False);
    Exit;
  End;
  VmLog('DPMI : exception ' + HexStr(V, 2) + 'h code ' +
       HexStr(VmErrCode, 4) + ' en ' + HexStr(VR(fCs), 4) + ':' +
       HexStr(MemL[0:VmF + fEip], 8) + ' ' + VmRegStr);
  Sz := MemL[0:VmF + fEip];
  For P := 0 To 9 Do
    VmConStr(HexStr(VmPmCode(Sz + P), 2) + ' ');
  VmConStr(#13#10'DPMI : exception ' + HexStr(V, 2) + 'h en ' +
           HexStr(VR(fCs), 4) + ':' + HexStr(MemL[0:VmF + fEip], 8) +
           #13#10);
  VmPM := False;
  VmTerminate(255, False, 0);
End;

{ Rappel en mode reel (CALL FAR F000:VmCbO + K) : procedure protegee
  du client avec DS:(E)SI = pile reelle, ES:(E)DI = structure }
Procedure DpCallback(K : LongInt);
Var L, Sz : LongInt;
Begin
  If Not VmCbUsed[K] Or (VmPmStkTop <= 1024) Then
  Begin
    VmCrash('DPMI : rappel ' + IntStr(K) + ' invalide');
    Exit;
  End;
  L := VmPmLin(VmCbSSel[K], VmCbSOfs[K]);
  MemL[0:L] := MemL[0:VmF + fEdi]; MemL[0:L + 4] := MemL[0:VmF + fEsi];
  MemL[0:L + 8] := MemL[0:VmF + fEbp]; MemL[0:L + 12] := 0;
  MemL[0:L + 16] := MemL[0:VmF + fEbx]; MemL[0:L + 20] := MemL[0:VmF + fEdx];
  MemL[0:L + 24] := MemL[0:VmF + fEcx]; MemL[0:L + 28] := MemL[0:VmF + fEax];
  MemW[0:L + 32] := VmVFlags;
  MemW[0:L + 34] := VR(fEs); MemW[0:L + 36] := VR(fDs);
  MemW[0:L + 38] := VR(fFs); MemW[0:L + 40] := VR(fGs);
  MemW[0:L + 42] := VR(fEip); MemW[0:L + 44] := VR(fCs);
  MemW[0:L + 46] := VR(fEsp); MemW[0:L + 48] := VR(fSs);
  VmSave(3, K);
  VmDescSet(VmCbStkSel Shr 3, VR(fSs) * 16, $FFFF, $F2);
  VmPM := True;
  VSeg(fDs, VmCbStkSel); MemL[0:VmF + fEsi] := VR(fEsp);
  VSeg(fEs, VmCbSSel[K]); MemL[0:VmF + fEdi] := VmCbSOfs[K];
  VSeg(fFs, 0); VSeg(fGs, 0);
  VSeg(fSs, VmPmStkSel); MemL[0:VmF + fEsp] := VmPmStkTop;
  VmPmStkTop := VmPmStkTop - 1024;
  Sz := VmPmSz;
  VmPmPush(VmPmFlags, Sz); VmPmPush(VmHostCs, Sz); VmPmPush(VmCbRetO, Sz);
  VmIF := False;
  VmPmGo(VmCbPSel[K], VmCbPOfs[K]);
End;

{ HLT d'une souche du serveur en mode reel (F000:Ip) ; False si ce
  n'en est pas une }
Function VmHostRm(Ip : LongInt) : Boolean;
Var V : LongInt;
Begin
  If VmTrace And (Ip <> VmRmRetO) Then
    VmLog('RM souche ' + HexStr(Ip, 4) + ' ' + VmRegStr);
  VmHostRm := True;
  If Ip = VmXmsO Then
  Begin
    VmXms;
    V := VmPop; VmGoto(VmPop, V);
  End
  Else If Ip = VmDpmiO Then DpEnter
  Else If (Ip = VmRmRetO) And (VmSvN > 0) Then VmRmReturn
  Else If (Ip >= VmCbO) And (Ip < VmCbO + 16) And VmDpmi Then
    DpCallback(Ip - VmCbO)
  Else If (Ip = VmRawPmO) And VmDpmi Then
  Begin
    VmPM := True;
    VSeg(fDs, VR(fEax)); VSeg(fEs, VR(fEcx)); VSeg(fSs, VR(fEdx));
    If Vm32 Then MemL[0:VmF + fEsp] := MemL[0:VmF + fEbx]
    Else MemL[0:VmF + fEsp] := VR(fEbx);
    VSeg(fFs, 0); VSeg(fGs, 0);
    VmPmGo(VR(fEsi), VmOfsR(fEdi));
  End
  Else VmHostRm := False;
End;

{ IRET d'un cadre empile par le client (indicateurs du resultat
  gardes) }
Procedure VmPmIret;
Var Ip, Cs, Fl, Sz : LongInt;
Begin
  Sz := VmPmSz;
  Ip := VmPmPop(Sz); Cs := VmPmPop(Sz); Fl := VmPmPop(Sz);
  VmPmGo(Cs, Ip);
  VmIF := (Fl And $200) <> 0;
  MemL[0:VmF + fFl] := (MemL[0:VmF + fFl] And $8D5) Or (Fl And $500) Or $202;
End;

{ Memoire DOS en selecteurs (0100h et INT 21h 48h) : Sel ou 0 }
Function DpDosAlloc(N : LongInt; Var Seg, Max : LongInt) : LongInt;
Var K, I, P : LongInt;
Begin
  DpDosAlloc := 0;
  Seg := McbAlloc(N, VmDpmiPsp, Max);
  If Seg = 0 Then Exit;
  K := (N * 16 + $FFFF) Div $10000;
  If K = 0 Then K := 1;
  I := VmSelNew(K, Seg * 16, N * 16 - 1, $F2);
  If I = 0 Then
  Begin
    McbFree(Seg);
    Exit;
  End;
  For P := 0 To K - 1 Do
    VmDescSet((I Shr 3) + P, Seg * 16 + P * $10000,
              Min(N * 16 - P * $10000 - 1, $FFFF), $F2);
  DpDosAlloc := I;
End;

{ EXEC demande en mode protege : chemin, bloc de parametres, ligne de
  commande et FCB recopies dans la pile reelle du serveur, puis INT 21h
  en mode reel (le retour du programme revient en mode protege) }
Procedure DpExec;
Var Pb, B, T, V, I : LongInt; Path : String;
Begin
  Path := PStr(VmPtr(fDs, fEdx));
  Pb := VmPtr(fEs, fEbx);
  B := VmLin(VmRmStk, 0);
  PutPStr(B, Path, 128);
  V := MemW[0:Pb];
  If (V And 4) <> 0 Then V := SelBase(V) Shr 4;
  MemW[0:B + 128] := V;
  MemL[0:B + 130] := (VmRmStk Shl 16) Or 144;
  MemL[0:B + 134] := (VmRmStk Shl 16) Or 272;
  MemL[0:B + 138] := (VmRmStk Shl 16) Or 288;
  FillMem(B + 144, 160, 0);
  Mem[0:B + 145] := 13;
  T := MemL[0:Pb + 2];
  If T <> 0 Then MoveMem(VmPmLin(T Shr 16, T And $FFFF), B + 144, 128);
  For I := 0 To 1 Do
  Begin
    T := MemL[0:Pb + 6 + I * 4];
    If (T <> 0) And (T <> -1) Then
      MoveMem(VmPmLin(T Shr 16, T And $FFFF), B + 272 + I * 16, 16);
  End;
  VmSave(1, 0);
  VmToRm;
  VSeg(fDs, VmRmStk); VS(fEdx, 0);
  VSeg(fEs, VmRmStk); VS(fEbx, 128);
  VS(fEax, $4B00);
  VmPush(VmVFlags); VmPush(VmBios); VmPush(VmRmRetO);
  VmIF := False;
  V := MemL[0:VmRam + $21 * 4];
  VmGoto(V Shr 16, V And $FFFF);
  If V = (LongInt(VmBios) Shl 16) + VmStubO + $21 Then VmService($21);
End;

{ INT 21h en mode protege : fonctions propres aux extensions MS-DOS
  (vecteurs, memoire et PSP en selecteurs, EXEC) ; False : la fonction
  ordinaire (pointeurs traduits par VmPtr) }
Function DpDos(AH, AL : LongInt) : Boolean;
Var S, Max, Seg, K : LongInt;
Begin
  DpDos := True;
  VmSetCF(False);
  Case AH Of
    $25 :
    Begin
      VmPmVSel[AL] := VR(fDs); VmPmVOfs[AL] := VmOfsR(fEdx);
    End;
    $35 :
    Begin
      VSeg(fEs, VmPmVSel[AL]);
      If Vm32 Then MemL[0:VmF + fEbx] := VmPmVOfs[AL]
      Else VS(fEbx, VmPmVOfs[AL]);
    End;
    $2F :
    Begin
      If VmDtaPM Then VSeg(fEs, VmDta Shr 16)
      Else VSeg(fEs, DpSegSel(VmDta Shr 16));
      If Vm32 Then MemL[0:VmF + fEbx] := VmDta And $FFFF
      Else VS(fEbx, VmDta);
    End;
    $34, $52 :
    Begin
      VSeg(fEs, DpSegSel(VmDosSeg));
      If AH = $34 Then VS(fEbx, 0) Else VS(fEbx, VmLolO);
    End;
    $63 :
    Begin
      VSeg(fDs, DpSegSel(VmDosSeg)); VS(fEsi, VmDbcsO); VSL(fEax, 0);
    End;
    $48 :
    Begin
      S := DpDosAlloc(VR(fEbx), Seg, Max);
      If S = 0 Then
      Begin
        VmFail(8); VS(fEbx, Max);
      End
      Else VS(fEax, S);
    End;
    $49, $4A :
      If Not VmSelOwn(VR(fEs)) Then VmFail(9)
      Else
      Begin
        Seg := SelBase(VR(fEs)) Div 16;
        K := (SelLimit(VR(fEs)) + $10000) Div $10000;
        If AH = $49 Then
        Begin
          McbFree(Seg);
          SelFree(VR(fEs), K);
          VSeg(fEs, 0);
        End
        Else If ((VR(fEbx) * 16 + $FFFF) Div $10000 > K) Or
                Not McbResize(Seg, VR(fEbx), Max) Then
        Begin
          VmFail(8); VS(fEbx, Max);
        End
        Else
          VmDescSet(VR(fEs) Shr 3, Seg * 16, Min(VR(fEbx) * 16 - 1, $FFFF),
                    $F2);
      End;
    $4B : If AL = 0 Then DpExec Else VmFail(1);
    $50 : If (VR(fEbx) And 4) <> 0 Then
            VmCurPsp := SelBase(VR(fEbx)) Shr 4
          Else VmCurPsp := VR(fEbx);
    $51, $62 :
      If VmCurPsp = VmDpmiPsp Then VS(fEbx, VmPspSel)
      Else VS(fEbx, DpSegSel(VmCurPsp));
  Else
    DpDos := False;
  End;
End;

{ HLT d'une souche du serveur en mode protege }
Procedure VmHostPm(Ip : LongInt);
Var Sz, P, B, L : LongInt;
Begin
  If VmTrace And (Ip <> VmPmDefO + $21) And (Ip <> VmPmDefO + $31) Then
    VmLog('PM souche ' + HexStr(Ip, 4) + ' ' + VmRegStr);
  Sz := VmPmSz;
  If (Ip >= VmPmDefO) And (Ip < VmPmDefO + 256) Then
    VmPmDefault(Ip - VmPmDefO, True)
  Else If Ip = VmVendorO Then
  Begin
    { API 'MS-DOS' : 0100h = alias de la LDT ; puis RETF }
    If VR(fEax) = $0100 Then
    Begin
      VS(fEax, VmLdtSel); VmSetCF(False);
    End
    Else VmSetCF(True);
    P := VmPmPop(Sz); B := VmPmPop(Sz);
    VmPmGo(B, P);
  End
  Else If Ip = VmIrqRetO Then
  Begin
    If VmIrqN > 0 Then
    Begin
      Dec(VmIrqN);
      VSeg(fCs, VmIrqSv[VmIrqN * 3]);
      MemL[0:VmF + fEip] := VmIrqSv[VmIrqN * 3 + 1];
      MemL[0:VmF + fFl] := VmIrqSv[VmIrqN * 3 + 2];
    End;
    VmIF := True;
  End
  Else If Ip = VmExcRetO Then
  Begin
    { RETF du gestionnaire : SS:ESP sur le code d'erreur }
    P := VmPmLin(VR(fSs), MemL[0:VmF + fEsp]);
    If Not VmSelBig(VR(fSs)) Then P := VmPmLin(VR(fSs), VR(fEsp));
    VmPmStkTop := VmPmStkTop + 1024;
    If Sz = 4 Then
    Begin
      VSeg(fCs, MemL[0:P + 8]); MemL[0:VmF + fEip] := MemL[0:P + 4];
      L := MemL[0:P + 12];
      MemL[0:VmF + fEsp] := MemL[0:P + 16]; VSeg(fSs, MemL[0:P + 20]);
    End
    Else
    Begin
      VSeg(fCs, MemW[0:P + 4]); MemL[0:VmF + fEip] := MemW[0:P + 2];
      L := MemW[0:P + 6];
      MemL[0:VmF + fEsp] := MemW[0:P + 8]; VSeg(fSs, MemW[0:P + 10]);
    End;
    VmIF := (L And $200) <> 0;
    MemL[0:VmF + fFl] := (L And $DD5) Or $202;
  End
  Else If Ip = VmCbRetO Then
  Begin
    { IRET du rappel : ES:(E)DI = structure des registres reels }
    P := VmPmPtr(fEs, fEdi);
    Dec(VmSvN);
    VmPmStkTop := VmPmStkTop + 1024;
    VmPM := False;
    MemL[0:VmF + fEdi] := MemL[0:P]; MemL[0:VmF + fEsi] := MemL[0:P + 4];
    MemL[0:VmF + fEbp] := MemL[0:P + 8];
    MemL[0:VmF + fEbx] := MemL[0:P + 16]; MemL[0:VmF + fEdx] := MemL[0:P + 20];
    MemL[0:VmF + fEcx] := MemL[0:P + 24]; MemL[0:VmF + fEax] := MemL[0:P + 28];
    VmLoadFlags(MemW[0:P + 32]);
    VSeg(fEs, MemW[0:P + 34]); VSeg(fDs, MemW[0:P + 36]);
    VSeg(fFs, MemW[0:P + 38]); VSeg(fGs, MemW[0:P + 40]);
    VmGoto(MemW[0:P + 44], MemW[0:P + 42]);
    VSeg(fSs, MemW[0:P + 48]); MemL[0:VmF + fEsp] := MemW[0:P + 46];
  End
  Else If Ip = VmRawRmO Then
  Begin
    VmPM := False;
    B := VR(fEsi); L := VR(fEdi);
    VSeg(fDs, VR(fEax)); VSeg(fEs, VR(fEcx)); VSeg(fSs, VR(fEdx));
    MemL[0:VmF + fEsp] := VR(fEbx);
    VSeg(fFs, 0); VSeg(fGs, 0);
    VmGoto(B, L);
  End
  Else If Ip = VmExcDefO Then
  Begin
    { un gestionnaire d'exception a rappele celui du serveur }
    VmPmStkTop := VmPmStkTop + 1024;
    VmPmExc(13);
  End
  Else VmPmExc(13);
End;

{ Faute de protection generale du client : INT n, CLI, STI, HLT, IN,
  OUT ; sinon exception }
Procedure VmGpPM;
Var Ip, N, Op, V, K, Sz, Port : LongInt; O32, Big : Boolean;
Begin
  Ip := MemL[0:VmF + fEip];
  Big := VmSelBig(VR(fCs));
  If Not Big Then Ip := Ip And $FFFF;
  N := 0; O32 := Big;
  Repeat
    Op := VmPmCode(Ip + N);
    Inc(N);
    Case Op Of
      $66 : O32 := Not Big;
      $26, $2E, $36, $3E, $64, $65, $67, $F0, $F2, $F3 : ;
    Else
      Break;
    End;
  Until N > 14;
  Case Op Of
    $CD :
    Begin
      V := VmPmCode(Ip + N);
      MemL[0:VmF + fEip] := Ip + N + 1;
      VmPmSoftInt(V);
    End;
    $CC, $CE :
    Begin
      MemL[0:VmF + fEip] := Ip + N;
      If Op = $CC Then VmPmSoftInt(3)
      Else If (MemL[0:VmF + fFl] And $800) <> 0 Then VmPmSoftInt(4);
    End;
    $FA, $FB :
    Begin
      MemL[0:VmF + fEip] := Ip + N;
      VmIF := Op = $FB;
    End;
    $F4 :
      If VR(fCs) = VmHostCs Then VmHostPm(Ip)
      Else
      Begin
        MemL[0:VmF + fEip] := Ip + N;
        If VmIF Then
          While Not VmIrqPending Do VmSleep(1);
      End;
    $E4..$E7, $EC..$EF :
    Begin
      If Op In [$E4..$E7] Then
      Begin
        Port := VmPmCode(Ip + N);
        Inc(N);
      End
      Else Port := VR(fEdx);
      If Op In [$E4, $E6, $EC, $EE] Then Sz := 1
      Else If O32 Then Sz := 4 Else Sz := 2;
      If Op In [$E4, $E5, $EC, $ED] Then
      Begin
        V := 0;
        For K := 0 To Sz - 1 Do V := V Or (VmIn(Port + K) Shl (K * 8));
        If Sz = 1 Then VSL(fEax, V)
        Else If Sz = 2 Then VS(fEax, V)
        Else MemL[0:VmF + fEax] := V;
      End
      Else
        For K := 0 To Sz - 1 Do
          VmOut(Port + K, MemL[0:VmF + fEax] Shr (K * 8));
      MemL[0:VmF + fEip] := Ip + N;
    End;
  Else
    VmPmExc(13);
  End;
End;

{ Faute ou trappe du client en mode protege }
Procedure VmPmTrap;
Begin
  If VmTrace And (VmVec <> $131) And (VmVec <> 13) Then
    VmLog('PM trappe ' + HexStr(VmVec, 3) + ' en ' + HexStr(VR(fCs), 4) +
         ':' + HexStr(MemL[0:VmF + fEip], 8) + ' err ' +
         HexStr(VmErrCode, 4) + ' ' + VmRegStr);
  If VmVec >= $100 Then VmPmSoftInt(VmVec - $100)
  Else If VmVec = 13 Then VmGpPM
  Else VmPmExc(VmVec);
End;

{ Interruptions virtuelles vers le client en mode protege }
Procedure VmCheckIrqPM;
Begin
  If Not VmIF Then Exit;
  VmTimeUpd;
  If (VmTickDue > 0) And ((VmPicMask And 1) = 0) And
     ((VmIsr And 1) = 0) Then
  Begin
    Dec(VmTickDue);
    VmIsr := VmIsr Or 1;
    VmPmDeliver(8, True);
    Exit;
  End;
  If (VmKqHead <> VmKqTail) And ((VmPicMask And 2) = 0) And
     ((VmIsr And 3) = 0) Then
  Begin
    VmCurKey := VmKq[VmKqHead];
    VmKqHead := (VmKqHead + 1) Mod VmKqMax;
    VmPort60 := (VmCurKey Shr 16) And $FF;
    VmIsr := VmIsr Or 2;
    VmPmDeliver(9, True);
  End;
End;

{ Interruption d'horloge du noyau pendant le code du client (cadre B de
  l'interruption, sans changement de mode) }
Procedure VmTickPM(B : LongInt);
Var T : LongInt;
Begin
  VmF := B;
  If Not VmIF Then Exit;
  VmTimeUpd;
  If (VmTickDue > 0) And ((VmPicMask And 1) = 0) And
     ((VmIsr And 1) = 0) Then
  Begin
    If Not VmPmDef(8) Then
    Begin
      Dec(VmTickDue);
      VmIsr := VmIsr Or 1;
      VmPmDeliver(8, True);
      Exit;
    End
    Else If VmVecDefault(8) And VmVecDefault($1C) Then
    Begin
      Dec(VmTickDue);
      T := MemL[0:VmBda($6C)] + 1;
      If T >= $1800B0 Then
      Begin
        T := 0;
        Mem[0:VmBda($70)] := 1;
      End;
      MemL[0:VmBda($6C)] := T;
    End;
  End;
  If (VmKqHead <> VmKqTail) And ((VmPicMask And 2) = 0) And
     ((VmIsr And 3) = 0) Then
  Begin
    If Not VmPmDef(9) Then
    Begin
      VmCurKey := VmKq[VmKqHead];
      VmKqHead := (VmKqHead + 1) Mod VmKqMax;
      VmPort60 := (VmCurKey Shr 16) And $FF;
      VmIsr := VmIsr Or 2;
      VmPmDeliver(9, True);
    End
    Else If VmVecDefault(9) Then
    Begin
      VmCurKey := VmKq[VmKqHead];
      VmKqHead := (VmKqHead + 1) Mod VmKqMax;
      If (VmCurKey And $2000000) <> 0 Then VmBufPush(VmCurKey And $FFFF);
      VmCurKey := 0;
    End;
  End;
End;

{ Apres chaque faute : retours en mode protege, interruptions }
Procedure VmPostTrap;
Var K : LongInt;
Begin
  For K := 1 To 2 Do
  Begin
    While (Not VmPM) And (VmSvN > 0) And (VR(fCs) = VmBios) And
          (VR(fEip) = VmRmRetO) Do VmRmReturn;
    If K = 2 Then Exit;
    If VmPM Then
    Begin
      If VmIF And (VmMouEv And VmMouMask <> 0) And (VmMouBusy = 0) And
         ((VmMouSeg <> 0) Or (VmMouOfs <> 0)) Then
      Begin
        { gestionnaire de la souris (mode reel) appele depuis le mode
          protege : passage par le mode reel }
        VmSave(1, 0);
        VmToRm;
        VmGoto(VmBios, VmRmRetO);
        VmMouCall;
      End
      Else VmCheckIrqPM;
    End
    Else If VmIF And (VmMouEv <> 0) Then
    Begin
      If Not VmMouCall Then VmCheckIrq;
    End
    Else VmCheckIrq;
  End;
End;

{ Services du BIOS et du DOS de la machine (IRET a la fin) }
Procedure VmService(N : LongInt);
Var V : LongInt;
Begin
  VmNoIret := False;
  Case N Of
    $00 :
    Begin
      VmConStr(#13#10'Divide overflow'#13#10);
      VmTerminate(255, False, 0);
    End;
    $06 : VmCrash('code d''operation invalide');
    $08 : VmInt08;
    $09 : VmInt09;
    $10 : VmInt10;
    $11 : VS(fEax, MemW[0:VmBda($10)]);
    $12 : VS(fEax, MemW[0:VmBda($13)]);
    $13 : VmInt13;
    $19 : If VmBoot <> 0 Then VmQuit(0);
    $14 : VSH(fEax, $80);
    $15 : VmInt15;
    $16 : VmInt16;
    $17 : VSH(fEax, $90);
    $1A : VmInt1A;
    $20 : VmTerminate(0, False, 0);
    $21 : VmInt21;
    $24 : VSL(fEax, 3);
    $25, $26 :
    Begin
      { lecture et ecriture absolues : erreur ; le mot des indicateurs
        reste sur la pile (RETF) }
      VS(fEax, $0208);
      VmSetCF(True);
      V := VmPop; VmGoto(VmPop, V);
      VmPush(VmVFlags);
      VmNoIret := True;
    End;
    $27 : VmTerminate(0, True, (VR(fEdx) + 15) Shr 4);
    $28 : VmIdle;
    $29 : VmTty(VRL(fEax));
    $2A : VSH(fEax, 0);
    $2F : VmInt2F;
    $33 : VmInt33;
    $67 : VmInt67;
    $0A..$0F, $70..$77 : ;
  End;
  If Not VmNoIret Then VmIretRet;
End;

{ ------------------------------------------------------------------ }

{ ------------------------------------------------------------------ }
{ Creation de la machine, tache, fin et lancement                    }
{ ------------------------------------------------------------------ }

{ police 8x16 de la carte VGA, lue au demarrage en mode texte dans le
  plan 2 (generateur de caracteres : 32 octets par caractere) }
Procedure VmGrabFont;
Var C, R : LongInt;
Begin
  If VmFontBuf <> 0 Then Exit;
  VmFontBuf := KAlloc(4096);
  If VmFontBuf = 0 Then Exit;
  asm
    cli
  end;
  Port[$3C4] := 2; Port[$3C5] := 4;
  Port[$3C4] := 4; Port[$3C5] := 7;
  Port[$3CE] := 4; Port[$3CF] := 2;
  Port[$3CE] := 5; Port[$3CF] := 0;
  Port[$3CE] := 6; Port[$3CF] := 0;
  For C := 0 To 255 Do
    For R := 0 To 15 Do
      Mem[0:VmFontBuf + C * 16 + R] := Mem[0:$A0000 + C * 32 + R];
  Port[$3C4] := 2; Port[$3C5] := 3;
  Port[$3C4] := 4; Port[$3C5] := 3;
  Port[$3CE] := 4; Port[$3CF] := 0;
  Port[$3CE] := 5; Port[$3CF] := $10;
  Port[$3CE] := 6; Port[$3CF] := $0E;
  asm
    sti
  end;
End;

Function VmSetup : Boolean;
Var I, A, D, EnvP, S, Z : LongInt; E : String;
Begin
  VmSetup := False;
  If Not PagingInit Then Exit;
  VmBuildStubs;
  If VmTmp = 0 Then VmTmp := KAlloc(1024);
  VmPadCh := '789-456+1230.';
  VmHeapOwn := 1;
  VmRamPhys := PAlloc($100000);
  If (VmRamPhys = 0) Or (VmTmp = 0) Then Exit;
  VmRam := 0;
  VmPt := SPT[VmSess];
  { pages de la session : le premier Mo est la memoire de la machine,
    sauf l'ecran (A0000h-AFFFFh et B8000h-BFFFFh : la carte ou le tampon
    de la session) ; la zone haute (HMA) au noyau seulement ; le reste
    des 4 premiers Mo (tas du noyau) accessible a l'anneau 3 (DPMI) }
  For I := 0 To 255 Do
    If Not (((I >= $A0) And (I <= $AF)) Or ((I >= $B8) And (I <= $BF))) Then
      MemL[0:VmPt + I * 4] := (VmRamPhys + I * 4096) Or 7;
  For I := 256 To 271 Do MemL[0:VmPt + I * 4] := (I * 4096) Or 3;
  For I := 272 To 1023 Do MemL[0:VmPt + I * 4] := (I * 4096) Or 7;
  SessMap(VmSess, FgSess = VmSess);
  FlushTlb;
  FillMem(VmRamPhys, $A0000, 0);
  FillMem(VmRamPhys + $B0000, $8000, 0);
  FillMem(VmRamPhys + $C0000, $40000, 0);
  { table des interruptions : un HLT par vecteur }
  For I := 0 To 255 Do
    MemL[0:VmRam + I * 4] := (LongInt(VmBios) Shl 16) + VmStubO + I;
  MemL[0:VmRam + $1F * 4] := (LongInt(VmBios) Shl 16) + VmFont8H;
  MemL[0:VmRam + $43 * 4] := (LongInt(VmBios) Shl 16) + VmFontO;
  MemL[0:VmRam + $1D * 4] := (LongInt(VmBios) Shl 16) + $0300;
  MemL[0:VmRam + $1E * 4] := (LongInt(VmBios) Shl 16) + $0300;
  MemL[0:VmRam + $41 * 4] := (LongInt(VmBios) Shl 16) + $0300;
  MemL[0:VmRam + $46 * 4] := (LongInt(VmBios) Shl 16) + $0300;
  { BIOS : souches, tables, police }
  A := VmRam + $F0000;
  FillMem(A + VmStubO, 256, $F4);
  Mem[0:A + VmExitO] := $F4; Mem[0:A + VmCpmO] := $F4;
  Mem[0:A + VmMRetO] := $F4; Mem[0:A + VmCpmO + 2] := $CB;
  MemW[0:A + VmCfgO] := 8; Mem[0:A + VmCfgO + 2] := $FC;
  Mem[0:A + VmCfgO + 3] := 1; Mem[0:A + VmCfgO + 5] := $70;
  Mem[0:A + VmFuncO] := $FF; Mem[0:A + VmFuncO + 1] := $E0;
  Mem[0:A + VmFuncO + 2] := $0F; Mem[0:A + VmFuncO + 7] := 7;
  Mem[0:A + VmFuncO + 8] := 2; Mem[0:A + VmFuncO + 9] := 8;
  For I := 0 To 7 Do
  Begin
    Mem[0:A + VmEgaO + I] := I;
    Mem[0:A + VmEgaO + 8 + I] := $38 + I;
  End;
  Mem[0:A + VmEgaO + 6] := $14;
  If VmFontBuf <> 0 Then
  Begin
    MoveMem(VmFontBuf, A + VmFontO, 4096);
    { polices 8x8 et 8x14 tirees de la 8x16 (lignes reunies deux a deux,
      ou sans la premiere et la derniere) }
    For I := 0 To 255 Do
    Begin
      For S := 0 To 7 Do
      Begin
        D := Mem[0:VmFontBuf + I * 16 + S * 2] Or
             Mem[0:VmFontBuf + I * 16 + S * 2 + 1];
        If I < 128 Then Mem[0:A + VmFont8O + I * 8 + S] := D
        Else Mem[0:A + VmFont8H + (I - 128) * 8 + S] := D;
      End;
      For S := 0 To 13 Do
        Mem[0:A + VmFont14O + I * 14 + S] := Mem[0:VmFontBuf + I * 16 + S + 1];
    End;
  End;
  Mem[0:A + $FFF0] := $EA; MemW[0:A + $FFF1] := $E05B;
  MemW[0:A + $FFF3] := VmBios;
  PutPStr(A + $FFF5, '11/14/26', 9);
  Mem[0:A + $FFFE] := $FC;
  { zone de donnees du BIOS }
  MemW[0:VmBda($10)] := $0026;
  { DOS_RMSIZE : memoire conventionnelle (Ko) ; un cadre EMS sous
    A000h (EMS_FRAME_LOCATION 8000h a 9C00h) la raccourcit }
  VmRmTop := VsRmKB * 64;
  If (VsEmsKB > 0) And (VsEmsSeg >= $8000) And (VsEmsSeg < VmRmTop) Then VmRmTop := VsEmsSeg;
  MemW[0:VmBda($13)] := VmRmTop Div 64;
  MemW[0:VmBda($1A)] := $1E; MemW[0:VmBda($1C)] := $1E;
  MemW[0:VmBda($80)] := $1E; MemW[0:VmBda($82)] := $3E;
  VgMode := 3; VgStart := 0; VgHwGfx := False; VgSaved := False;
  VmWinSeen := False; VmAutoFs := False;
  VmGfx := False;
  { XMS, EMS, DPMI : souches HLT du serveur, nom du pilote EMS }
  VmDpmi := False; VmPM := False; VmSvN := 0;
  XmsReset; EmsReset;
  FillMem(A + VmXmsO, $20, $F4);
  FillMem(A + VmPmDefO, $106, $F4);
  Mem[0:A + VmRetfO] := $CB; Mem[0:A + VmPmRetfO] := $CB;
  { EMS_MEMORY_LIMIT=0 : pas de nom de pilote (les programmes cherchent
    EMMXXXX0 a l'adresse du vecteur 67h) }
  If VsEmsKB > 0 Then PutPStr(A + $0A, 'EMMXXXX0', 9);
  VmSetMode($83);
  MemW[0:VmBda($63)] := $3D4;
  Mem[0:VmBda($65)] := $29; Mem[0:VmBda($66)] := $30;
  Mem[0:VmBda($75)] := 1;
  Mem[0:VmBda($87)] := $60; Mem[0:VmBda($88)] := $09;
  Mem[0:VmBda($89)] := $11; Mem[0:VmBda($8A)] := $0B;
  Mem[0:VmBda($96)] := $10;
  ReadRtc;
  S := RtcHour * 3600 + RtcMin * 60 + RtcSec;
  MemL[0:VmBda($6C)] := S * 18 + (S * 2065) Div 10000;
  { donnees du DOS : liste des listes, peripherique NUL, tables }
  D := VmLin(VmDosSeg, 0);
  MemW[0:D + VmLolO - 2] := VmFirstMcb;
  MemL[0:D + VmLolO] := -1; MemL[0:D + VmLolO + 4] := -1;
  MemW[0:D + VmLolO + $10] := 512;
  Mem[0:D + VmLolO + $20] := 2; Mem[0:D + VmLolO + $21] := VsLastDrv;
  MemL[0:D + VmLolO + $22] := -1;
  MemW[0:D + VmLolO + $26] := $8004;
  PutPStr(D + VmLolO + $2C, 'NUL     ', 9);
  MemW[0:D + VmUpO] := 128;
  For I := 0 To 127 Do Mem[0:D + VmUpO + 2 + I] := 128 + I;
  { premier bloc : PSP racine, puis son environnement }
  E := 'COMSPEC=C:\COMMAND.COM';
  EnvP := (EnvSize + Length(E) + 24 + 15) Shr 4;
  Z := VmRootEnv + EnvP;
  Mem[0:McbA(VmFirstMcb)] := Ord('M');
  MemW[0:McbA(VmFirstMcb) + 1] := VmRootPsp;
  MemW[0:McbA(VmFirstMcb) + 3] := $10;
  PutPStr(McbA(VmFirstMcb) + 8, 'COMMAND', 8);
  Mem[0:McbA(VmRootEnv - 1)] := Ord('M');
  MemW[0:McbA(VmRootEnv - 1) + 1] := VmRootPsp;
  MemW[0:McbA(VmRootEnv - 1) + 3] := EnvP;
  Mem[0:McbA(Z)] := Ord('Z');
  MemW[0:McbA(Z) + 1] := 0;
  MemW[0:McbA(Z) + 3] := VmRmTop - 1 - Z;
  { variables du systeme ; COMSPEC : l'interpreteur de la machine }
  A := VmLin(VmRootEnv, 0);
  I := 0; S := 0;
  While (S < EnvSize) And (EnvBlock[S] <> 0) Do
  Begin
    E := PStr(LongInt(@EnvBlock) + S);
    If UpStr(Copy(E, 1, 8)) <> 'COMSPEC=' Then
    Begin
      PutPStr(A + I, E, 256);
      I := I + Length(E) + 1;
    End;
    S := S + StrLenZ(LongInt(@EnvBlock) + S) + 1;
  End;
  E := 'COMSPEC=C:\COMMAND.COM';
  PutPStr(A + I, E, 64);
  I := I + Length(E) + 1;
  Mem[0:A + I] := 0;
  MemW[0:A + I + 1] := 1;
  PutPStr(A + I + 3, 'C:\COMMAND.COM', 16);
  { fichiers : CON (0-2), AUX et PRN (NUL) }
  For I := 0 To VmMaxSft - 1 Do SftRef[I] := 0;
  SftDev[0] := 1; SftRef[0] := 3; SftMode[0] := 2;
  SftDev[1] := 2; SftRef[1] := 1; SftMode[1] := 2;
  SftDev[2] := 2; SftRef[2] := 1; SftMode[2] := 2;
  VmMakePsp(VmRootPsp, $10, VmRootEnv, 0, '');
  A := VmLin(VmRootPsp, 0);
  MemW[0:A + $16] := VmRootPsp;
  Mem[0:A + $18] := 0; Mem[0:A + $19] := 0; Mem[0:A + $1A] := 0;
  Mem[0:A + $1B] := 1; Mem[0:A + $1C] := 2;
  MemL[0:A + $0A] := (LongInt(VmBios) Shl 16) + VmExitO;
  MemL[0:VmRam + $22 * 4] := MemL[0:A + $0A];
  VmCurPsp := VmRootPsp;
  VmDta := (VmRootPsp Shl 16) Or $80; VmDtaPM := False;
  For I := 0 To VmMaxFind - 1 Do VmFindH[I] := 0;
  { lecteurs : repertoire courant du lecteur courant }
  For I := 0 To 25 Do VmDir[I] := '';
  E := CurDir;
  VmDrive := Ord(UpCase(E[1])) - 65;
  If (VmDrive < 0) Or (VmDrive > 25) Then VmDrive := 2;
  E := Copy(E, 3, 66);
  If E = '\' Then E := '';
  VmDir[VmDrive] := E;
  { horloge, clavier, souris }
  VmPitDiv := 65536; VmPitAcc := 0; VmTickDue := 0; VmPitMode := 0;
  VmLastMs := VmMsNow;
  VmPicMask := 0; VmIsr := 0;
  VmKqHead := 0; VmKqTail := 0; VmCurKey := 0; VmPort60 := 0;
  VmPort61 := 0; VmRetr := 0;
  VmMouCellA := 0;
  VmMouReset; VmMouBusy := 0; VmMouBtn := 0;
  VmStrat := 0; VmBreak := Ord(VsBreak); VmVerify := 0; VmLastErr := 0;
  VsIdleT := VmMsNow;
  VmPendScan := -1; VmLineOk := False; VmLine := ''; VmRetCode := 0;
  VmIdleN := 0; VmFlHi := 0;
  VmTrace := EnvFind('DOSTRACE') <> 0;
  { ecran : celui de la session (curseur de sa console) }
  VmSetCur(0, CurCol, CurRow);
  VmHwCursor;
  VmSetup := True;
End;

{ Fin de la machine : fichiers fermes, memoire rendue, pages de la
  session remises en identite, ecran texte }
Procedure DosStop;
Var I, Fg : LongInt;
Begin
  If Not VmOn Then Exit;
  TraceEv(7, 3, 'fin de la session DOS');
  For I := 0 To VmMaxSft - 1 Do
  Begin
    If (SftRef[I] > 0) And (SftDev[I] = 0) Then CloseHandle(SftH[I]);
    SftRef[I] := 0;
  End;
  For I := 0 To VmMaxFind - 1 Do
    If VmFindH[I] <> 0 Then
    Begin
      FindClose(VmFindH[I]);
      VmFindH[I] := 0;
    End;
  If VmBoot = 2 Then CloseHandle(VmBootH);
  VmBoot := 0;
  VmRam := -1;      { DpEnd : ne plus toucher a la memoire de la machine }
  DpEnd;
  VmRam := 0;
  asm
    cli
  end;
  Fg := Ord(FgSess = VmSess);
  MemL[0:PageDir] := KernPT Or 7;
  FlushTlb;
  { curseur de la console de la session : celui de la machine }
  If (VmRamPhys <> 0) And (CurSess = VmSess) Then
  Begin
    CurCol := Mem[0:VmRamPhys + $450];
    CurRow := Mem[0:VmRamPhys + $451];
    If CurRow > ScrRows - 1 Then CurRow := ScrRows - 1;
  End
  Else If (VmRamPhys <> 0) And (VmSess >= 0) And (VmSess < MaxSess) Then
  Begin
    { session en arriere-plan (fenetre OS/2) : son curseur memorise }
    SCurCol[VmSess] := Mem[0:VmRamPhys + $450];
    SCurRow[VmSess] := Mem[0:VmRamPhys + $451];
    If SCurRow[VmSess] > ScrRows - 1 Then SCurRow[VmSess] := ScrRows - 1;
  End;
  { mode graphique au premier plan : retour au texte }
  If VgHwGfx And (Fg <> 0) Then
  Begin
    BiosRegs(3, 0, 0, 0, 0, 0, 0);
    BiosInt($10);
  End;
  VgHwGfx := False;
  If (VmSess >= 0) And SUsed[VmSess] Then
  Begin
    For I := 0 To 1023 Do MemL[0:SPT[VmSess] + I * 4] := (I Shl 12) Or 3;
    SessMap(VmSess, Fg <> 0);
  End;
  MemL[0:PageDir] := CurPde;
  FlushTlb;
  asm
    sti
  end;
  If VmRamPhys <> 0 Then PFree(VmRamPhys);
  VmRamPhys := 0;
  If VgSave <> 0 Then PFree(VgSave);
  VgSave := 0;
  VmFreeAll;
  VmHeapOwn := 0;
  VmGfx := False;
  If VmTask >= 0 Then TkEsp0[VmTask] := 0;
  VmOn := False;
  VmTask := -1;
  VmPid := -1;
  VmSess := -1;
  VmLog('DOS : fin de la machine virtuelle');
End;

{ DOS_STARTUP_DRIVE : ouvrir l'unite d'amorce, charger son secteur 0 en
  0000:7C00 et l'executer (la machine est deja creee par VmSetup) ;
  sans disquette ou sans secteur d'amorce, un message dans la session
  plutot qu'un arret de la machine }
Procedure VmBootRun;
Var Msg, P : String; H, Got, Sz, I, Err : LongInt;
Begin
  Msg := '';
  VmBoot := 0;
  VmBootRo := False;
  P := UpStr(Trim(VmBootPath));
  If (P = 'A') Or (P = 'A:') Or (P = 'A:\') Then
  Begin
    If Not FdOk Then
      Msg := VmL('Aucune unit'#130' de disquette A: sur cet ordinateur.',
                 'There is no diskette drive A: on this computer.',
                 'Kein Diskettenlaufwerk A: vorhanden.',
                 'Nessuna unit'#133' disco A: su questo computer.',
                 'No hay unidad de disquete A: en este ordenador.')
    Else
    Begin
      Port[$3F2] := $1C;
      FdMounted := False;
      FlpSecLba := -1;
      If Not FdProbe Then
        Msg := VmL('Ins'#130'rez une disquette de d'#130'marrage DOS dans l''unit'#130' A:',
                   'Insert a DOS startup diskette in drive A:',
                   'Legen Sie eine DOS-Startdiskette in Laufwerk A: ein.',
                   'Inserire un disco di avvio DOS nell''unit'#133' A:',
                   'Inserte un disquete de arranque DOS en la unidad A:')
      Else
      Begin
        VmBoot := 1;
        VmBootDrv := 0;
        VmBSpt := FdSpt; VmBHeads := FdHeads; VmBSecs := FdSecs;
        If VmBSecs <= 0 Then VmBSecs := FdSpt * FdHeads * 80;
        VmBCyls := VmBSecs Div (FdSpt * FdHeads);
        MoveMem(FlpSec, LongInt(@VmBootBuf), 512);
      End;
    End;
  End
  Else If (Length(P) <= 3) And (Length(P) >= 2) And (P[2] = ':') Then
    Msg := VmL('DOS_STARTUP_DRIVE : seule l''unit'#130' A: ou un fichier image (ex. C:\DOS.IMG) est accept'#130'.',
               'DOS_STARTUP_DRIVE: only drive A: or an image file (e.g. C:\DOS.IMG) is supported.',
               'DOS_STARTUP_DRIVE: nur Laufwerk A: oder eine Imagedatei (z.B. C:\DOS.IMG).',
               'DOS_STARTUP_DRIVE: solo l''unit'#133' A: o un file immagine (es. C:\DOS.IMG).',
               'DOS_STARTUP_DRIVE: solo la unidad A: o un archivo de imagen (ej. C:\DOS.IMG).')
  Else
  Begin
    H := KOpenFile(VmBootPath, True, 3);
    If H = INVALID_HANDLE Then
    Begin
      H := KOpenFile(VmBootPath, False, 3);
      VmBootRo := True;
    End;
    If H = INVALID_HANDLE Then
      Msg := VmL('Fichier image introuvable : ', 'Image file not found: ',
                 'Imagedatei nicht gefunden: ', 'File immagine non trovato: ',
                 'Archivo de imagen no encontrado: ') + VmBootPath
    Else
    Begin
      Sz := GetFileSize(H, 0);
      Got := 0;
      If (Sz < 512) Or Not KReadFile(H, LongInt(@VmBootBuf), 512, Got) Or (Got <> 512) Then
      Begin
        Msg := VmL('Fichier image illisible : ', 'Cannot read image file: ',
                   'Imagedatei nicht lesbar: ', 'File immagine illeggibile: ',
                   'No se puede leer la imagen: ') + VmBootPath;
        CloseHandle(H);
      End
      Else
      Begin
        VmBootH := H;
        VmBoot := 2;
        VmBootGeo(Sz);
        If VmBootRo Then VmLog('DOS : ' + VmBootPath + ' en lecture seule');
      End;
    End;
  End;
  If (Msg = '') And ((VmBootBuf[510] <> $55) Or (VmBootBuf[511] <> $AA)) Then
    Msg := VmL('Ce disque n''est pas un disque de d'#130'marrage DOS (pas de secteur d''amorce).',
               'This is not a DOS startup disk (no boot sector).',
               'Kein DOS-Startdatentraeger (kein Bootsektor).',
               'Questo non '#138' un disco di avvio DOS (nessun settore di avvio).',
               'No es un disco de arranque DOS (sin sector de arranque).');
  If Msg <> '' Then
  Begin
    If VmBoot = 2 Then CloseHandle(VmBootH);
    VmBoot := 0;
    VmLog('DOS : demarrage de ' + VmBootPath + ' impossible');
    VmConStr(#13#10'DOS_STARTUP_DRIVE=' + VmBootPath + #13#10#13#10 + Msg + #13#10#13#10 +
             VmL('Appuyez sur une touche pour fermer la session.',
                 'Press any key to close the session.',
                 'Eine Taste druecken, um die Sitzung zu schliessen.',
                 'Premere un tasto per chiudere la sessione.',
                 'Pulse una tecla para cerrar la sesion.') + #13#10);
    VmWaitKey;
    DosStop;
    KillCurrentProcess(1);
  End;
  { zone de donnees du BIOS : une disquette (bit 0 du mot d'equipement)
    ou un disque dur ; table des parametres de disquette (INT 1Eh) }
  If VmBootDrv = 0 Then
  Begin
    MemW[0:VmBda($10)] := MemW[0:VmBda($10)] Or 1;
    Mem[0:VmBda($75)] := 0;
  End
  Else Mem[0:VmBda($75)] := 1;
  Mem[0:VmBda($41)] := 0; Mem[0:VmBda($74)] := 0;
  For I := 0 To 10 Do
    Mem[0:VmRam + $F0000 + VmDptO + I] :=
      Ord(Copy(#$DF#$02#$25#$02#$12#$1B#$FF#$6C#$F6#$0F#$08, I + 1, 1)[1]);
  If VmBootDrv = 0 Then Mem[0:VmRam + $F0000 + VmDptO + 4] := VmBSpt;
  MemL[0:VmRam + $1E * 4] := (LongInt(VmBios) Shl 16) + VmDptO;
  { secteur d'amorce en 0000:7C00, DL = unite, pile sous le secteur }
  VmClearScr;
  MoveMem(LongInt(@VmBootBuf), VmLin(0, $7C00), 512);
  FillMem(LongInt(@VmImg), SizeOf(VmImg), 0);
  VmImg[fEip Div 4] := $7C00; VmImg[fCs Div 4] := 0;
  VmImg[fFl Div 4] := $20202;
  VmImg[fEsp Div 4] := $7C00; VmImg[fSs Div 4] := 0;
  VmImg[fEs Div 4] := 0; VmImg[fDs Div 4] := 0;
  VmImg[fEdx Div 4] := VmBootDrv;
  VmIF := True;
  VmLastMs := VmMsNow;
  VmLog('DOS : demarrage de ' + VmBootPath + ' (unite ' + HexStr(VmBootDrv, 2) + 'h, ' +
        IntStr(VmBCyls) + '/' + IntStr(VmBHeads) + '/' + IntStr(VmBSpt) + ', ' +
        IntStr(VmBSecs) + ' secteurs)');
  VmRun;
  Err := VmExitCode;
  VmLog('DOS : fin du DOS demarre de ' + VmBootPath + ' (code ' + IntStr(Err) + ')');
  DosStop;
  KillCurrentProcess(Err);
End;

{ Tache de la machine (fil 1 du processus) : creer la machine, charger
  le programme puis l'executer }
Procedure DosMain;
Var Err, Psp, Cs, Ip, Ss, Sp, R0, C0 : LongInt;
Begin
  VmTask := CurTask;
  { curseur de depart : celui de la session (CMD.EXE d'une fenetre OS/2 ou
    d'un plein ecran), releve avant VmSetup, dont VmSetMode($83) le remet
    a 0,0 ; sans cela, un programme DOS lance a l'invite ecrivait sur les
    premieres lignes de l'ecran, par-dessus CMD.EXE }
  R0 := 0; C0 := 0;
  If (VmSess >= 0) And (VmSess < MaxSess) Then
  Begin
    If CurSess = VmSess Then
    Begin
      C0 := CurCol; R0 := CurRow;
    End
    Else
    Begin
      C0 := SCurCol[VmSess]; R0 := SCurRow[VmSess];
    End;
    If R0 > 24 Then R0 := 24;
    If R0 < 0 Then R0 := 0;
    If (C0 < 0) Or (C0 > 79) Then C0 := 0;
  End;
  If Not VmSetup Then
  Begin
    ConPutLn('SYS0008: Memoire insuffisante pour la session DOS.');
    DosStop;
    KillCurrentProcess(8);
  End;
  VmSetCur(0, C0, R0);
  If VmBootPath <> '' Then
  Begin
    VmBootRun;
    Exit;
  End;
  Err := VmLoad(VmProg, VmArgs, 0, 0, 0, 0, Psp, Cs, Ip, Ss, Sp);
  If Err <> 0 Then
  Begin
    VmConStr(VmL('Impossible de lancer ', 'Cannot run ', 'Kann nicht ',
               'Impossibile eseguire ', 'No se puede ejecutar ') +
             VmProg + ' (' + IntStr(Err) + ')'#13#10);
    VmLog('DOS : chargement de ' + VmProg + ' impossible (' + IntStr(Err) + ')');
    DosStop;
    KillCurrentProcess(Err);
  End;
  MemL[0:VmLin(Psp, $0A)] := (LongInt(VmBios) Shl 16) + VmExitO;
  VmTopPsp := Psp;
  VmCurPsp := Psp;
  VmDta := (Psp Shl 16) Or $80; VmDtaPM := False;
  FillMem(LongInt(@VmImg), SizeOf(VmImg), 0);
  VmImg[fEip Div 4] := Ip; VmImg[fCs Div 4] := Cs;
  VmImg[fFl Div 4] := $20202;
  VmImg[fEsp Div 4] := Sp; VmImg[fSs Div 4] := Ss;
  VmImg[fEs Div 4] := Psp; VmImg[fDs Div 4] := Psp;
  VmImg[fEcx Div 4] := $FF; VmImg[fEdx Div 4] := Psp;
  VmImg[fEsi Div 4] := Ip; VmImg[fEdi Div 4] := Sp;
  VmImg[fEbp Div 4] := $091C;
  VmIF := True;
  VmLastMs := VmMsNow;
  VmLog('DOS : execution de ' + VmProg + ' en ' + HexStr(Cs, 4) + ':' +
       HexStr(Ip, 4) + ', PSP ' + HexStr(Psp, 4));
  VmRun;
  Err := VmExitCode;
  VmLog('DOS : ' + VmProg + ' termine (code ' + IntStr(Err) + ')');
  DosStop;
  KillCurrentProcess(Err);
End;

{ Programme MS-DOS : .COM, ou MZ sans en-tete PE ni NE (un NE pour OS/2
  1.x des programmes DPMI de Borland se lance par son talon MS-DOS) ;
  C:\COMMAND.COM absent : l'interpreteur integre de la machine }
Function IsDosFile(Path : String) : Boolean;
Var H, Got, L, Buf : LongInt; B : Array[0..63] Of Byte; Ext : String;
Begin
  IsDosFile := False;
  If UpStr(BaseName(Path)) = 'COMMAND.COM' Then
  Begin
    IsDosFile := True;
    Exit;
  End;
  Ext := UpStr(Copy(Path, Length(Path) - 3, 4));
  If (Ext <> '.EXE') And (Ext <> '.COM') Then Exit;
  H := KOpenFile(Path, False, 3);
  If H = INVALID_HANDLE Then Exit;
  FillMem(LongInt(@B), 64, 0);
  Got := 0;
  If Not KReadFile(H, LongInt(@B), 64, Got) Then Got := 0;
  If (Got >= 2) And (((B[0] = $4D) And (B[1] = $5A)) Or
                     ((B[0] = $5A) And (B[1] = $4D))) Then
  Begin
    IsDosFile := True;
    L := MemL[0:LongInt(@B) + $3C];
    If (Got = 64) And (L >= 64) And (L < GetFileSize(H, 0) - 4) Then
    Begin
      SetFilePointer(H, L, 0, 0);
      FillMem(LongInt(@B), 64, 0);
      If Not KReadFile(H, LongInt(@B), 64, Got) Then Got := 0;
      If (Got >= 4) And (B[1] = $45) And ((B[0] = $50) Or
         ((B[0] = $4E) And (B[$36] <> 1))) Then
        IsDosFile := False;
      { NE d'OS/2 1.x : programme OS/2 sauf s'il vient de Borland Pascal (RTM) }
      If (Got >= 4) And (B[0] = $4E) And (B[1] = $45) And (B[$36] = 1) Then
      Begin
        CloseHandle(H);
        H := INVALID_HANDLE;
        Buf := ReadWholeFile(Path, L);
        If Buf <> 0 Then
        Begin
          If NeIsOs2(Buf, L) <> 0 Then IsDosFile := False;
          KFree(Buf);
        End;
      End;
      { programmes d'OS/2 2.x au format LX (et LE) }
      If (Got >= 4) And (B[0] = $4C) And ((B[1] = $58) Or (B[1] = $45)) Then
        IsDosFile := False;
    End;
  End
  Else If Ext = '.COM' Then IsDosFile := True
  Else
    { .EXE sans en-tete MZ : comme MS-DOS, une image .COM renommee (jeux
      des annees 1980, ex. un PCMAN.EXE de 1982) ; un module OS/2 nu (LX,
      LE, NE, PE sans talon) n'en est pas un }
    IsDosFile := (Got >= 2) And Not
      (((B[0] = $4C) And ((B[1] = $58) Or (B[1] = $45))) Or
       ((B[1] = $45) And ((B[0] = $4E) Or (B[0] = $50))));
  If H <> INVALID_HANDLE Then CloseHandle(H);
End;

{ Charger un programme MS-DOS : processus (une seule machine a la fois)
  dont le fil 1 est DosMain ; rend le numero de processus ou -1 }
Function LoadDosProgram(Path, CmdLine : String) : LongInt;
Var Pid, I, Phys, PhysSize, P : LongInt; A, Vs, Sh : String;
Begin
  LoadDosProgram := -1;
  If VmOn Then
  Begin
    ConPutLn('SYS1804: Une session DOS est deja ouverte (une seule a la fois).');
    LastError := 164;
    Exit;
  End;
  Pid := -1;
  For I := MaxProcs - 1 DownTo 0 Do
    If Not Procs[I].Used Then Pid := I;
  If Pid < 0 Then
  Begin
    LastError := 164;
    Exit;
  End;
  PhysSize := $20000;
  Phys := PAlloc(PhysSize);
  If Phys = 0 Then
  Begin
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  FillMem(Phys, PhysSize, 0);
  Procs[Pid].Used := True;
  Procs[Pid].Running := False;
  Procs[Pid].Parent := CurProc;
  Procs[Pid].PhysBase := Phys;
  Procs[Pid].PhysSize := PhysSize;
  Procs[Pid].ImageSize := 0;
  Procs[Pid].ImgBase := 0;
  Procs[Pid].PtAlloc := PtNew;
  Procs[Pid].PageTable := BuildPageTableAt(Procs[Pid].PtAlloc, Phys, PhysSize);
  If Procs[Pid].PageTable = 0 Then
  Begin
    ConPutLn('SYS0008: memoire insuffisante pour la table des pages de ' + Path + '.');
    Procs[Pid].Used := False;
    PFree(Phys);
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  Procs[Pid].ExitCode := 259;
  Procs[Pid].Filter := 0;
  Procs[Pid].CmdLine := CmdLine;
  Procs[Pid].CmdBuf := KAlloc(Length(CmdLine) + 1);
  If Procs[Pid].CmdBuf <> 0 Then PutPStr(Procs[Pid].CmdBuf, CmdLine, 256);
  Procs[Pid].Name := BaseName(Path);
  Procs[Pid].Path := Path;
  If NextSerial < 2 Then NextSerial := 2;
  Procs[Pid].Serial := NextSerial;
  Inc(NextSerial);
  Procs[Pid].StdOutH := 0;
  Procs[Pid].StdInH := 0;
  Procs[Pid].CurDir := CurDir;
  Procs[Pid].MemLive := True;
  Procs[Pid].HandleOpen := False;
  Procs[Pid].NoPreempt := False;
  Procs[Pid].PrioCls := 2;
  Procs[Pid].NextTid := 2;
  Procs[Pid].Sess := 0;
  If CurProc >= 0 Then Procs[Pid].Sess := Procs[CurProc].Sess;
  If (NextSess >= 0) And SUsed[NextSess] Then
  Begin
    Procs[Pid].Sess := NextSess;
    SNew[NextSess] := False;
    NextSess := -1;
  End;
  Procs[Pid].ConSess := Procs[Pid].Sess;
  Procs[Pid].IsLx := False; Procs[Pid].LxFs := 0; Procs[Pid].LxTib := 0;
  ProcEntry[Pid] := LongInt(@DosMain);
  ProcStack[Pid] := Phys + PhysSize - 16;
  { arguments : la ligne de commande sans le nom du programme }
  A := Trim(CmdLine);
  If (Length(A) > 0) And (A[1] = '"') Then
  Begin
    A := Copy(A, 2, 255);
    P := Pos('"', A);
    If P > 0 Then A := Copy(A, P + 1, 255) Else A := '';
  End
  Else
  Begin
    P := Pos(' ', A);
    If P > 0 Then A := Copy(A, P, 255) Else A := '';
  End;
  A := Trim(A);
  If A <> '' Then VmArgs := ' ' + A Else VmArgs := '';
  { parametres DOS de la machine : defauts de Warp, SET DOS_... du systeme,
    parametres de l'objet programme (bloc d'environnement, CreateProcessA) }
  Vs := VsLoad;
  If Vs <> '' Then VmLog('DOS : parametres' + Vs);
  { DOS_STARTUP_DRIVE : un vrai DOS demarre de A: ou d'une image ; ni
    DOS_SHELL ni DOS_AUTOEXEC (c'est son CONFIG.SYS et son AUTOEXEC.BAT) }
  VmBootPath := VsStartup;
  If VmBootPath <> '' Then
  Begin
    VsShell := '';
    VsAutoexec := '';
  End;
  { DOS_SHELL : un autre interpreteur que COMMAND.COM (le premier mot ;
    la suite : ses parametres) }
  If (VsShell <> '') And (UpStr(BaseName(Path)) = 'COMMAND.COM') Then
  Begin
    Sh := VsShell;
    P := Pos(' ', Sh);
    If P > 0 Then
    Begin
      A := Trim(Copy(Sh, P + 1, 255));
      Sh := Copy(Sh, 1, P - 1);
    End
    Else A := '';
    If (UpStr(BaseName(Sh)) <> 'COMMAND.COM') And FileExists(Sh) And IsDosFile(Sh) Then
    Begin
      Path := Sh;
      If A <> '' Then VmArgs := ' ' + A + VmArgs;
    End;
  End;
  { DOS_AUTOEXEC : l'interpreteur integre execute le fichier de commandes
    avant son invite ; un autre programme est lance par l'interpreteur
    integre apres le fichier, puis la session se ferme (EXIT) }
  ShQN := 0; ShQI := 0; ShEcho := True; ShQuiet := False;
  If VsAutoexec <> '' Then
  Begin
    If UpStr(BaseName(Path)) = 'COMMAND.COM' Then
    Begin
      If Not ShLoadBat(VsAutoexec) Then VmLog('DOS : DOS_AUTOEXEC ' + VsAutoexec + ' introuvable');
    End
    Else If FileExists('C:\COMMAND.COM') Then
      VmLog('DOS : DOS_AUTOEXEC ignore (C:\COMMAND.COM n''est pas l''interpreteur integre)')
    Else If ShLoadBat(VsAutoexec) Then
    Begin
      ShQ[ShQN] := Copy(Path + VmArgs, 1, 127);
      ShQ[ShQN + 1] := 'EXIT';
      ShQN := ShQN + 2;
      ShQuiet := True;
      Path := 'C:\COMMAND.COM';
      VmArgs := '';
    End
    Else VmLog('DOS : DOS_AUTOEXEC ' + VsAutoexec + ' introuvable');
  End;
  VmProg := Path;
  TraceEv(7, 1, 'session DOS : ' + Path);
  VmOn := True;
  VmPid := Pid;
  VmSess := Procs[Pid].Sess;
  VmTask := -1;
  VmLog('Lancement de ' + Path + ' (session DOS ' + IntStr(VmSess) + ')');
  LastError := 0;
  LoadDosProgram := Pid;
End;

{ processus de la machine arrete de l'exterieur (KillOther) }
Procedure DosKilled(Pid : LongInt);
Begin
  If VmOn And (Pid = VmPid) Then DosStop;
End;

Var VmDbgK : LongInt;
Procedure VmLogDbg(N : LongInt);
Var E : LongInt;
Begin
  Inc(VmDbgK);
  If VmDbgK > 8 Then Exit;
  asm
    mov E,esp
  end;
  VmLog('DBG ' + IntStr(N) + ' tache ' + IntStr(CurTask) + ' esp ' + HexStr(E, 8) + ' NextTask ' + IntStr(NextTask) + ' TkEsp ' + HexStr(TkEsp[NextTask], 8));
End;

{ VDM-FIN }

{ LX-DEBUT }
{ ==================================================================== }
{ Partie 13c - Chargeur LX : programmes et DLL d'OS/2 2.x, 3 et 4      }
{ ==================================================================== }
{ Les vrais programmes d'OS/2 32 bits sont au format LX (Linear
  eXecutable). Le chargeur place les objets (code, donnees) dans la
  fenetre du processus (programme) ou dans la region des DLL, decompresse
  les pages iterees (EXEPACK 1 et 2), applique les corrections (fixups)
  internes et les importations (par ordinal ou par nom) vers les DLL
  d'OS/2-0, dont les fonctions suivent la convention _System, et appelle
  l'initialisation des DLL (_DLL_InitTerm). Le module recoit un en-tete
  PE synthetique (MZ, PE, table d'exportation et repertoire des
  ressources) : son handle (HMODULE) est utilisable par DosGetResource,
  DosQueryProcAddr, WinLoadDlg... comme celui d'un module d'OS/2-0. Le
  programme demarre comme sous OS/2 : [ESP] adresse de retour, puis
  handle du module, 0, environnement et ligne de commande ; FS designe
  son bloc d'information de tache (TIB, chaine des gestionnaires
  d'exceptions en FS:[0]). }

Const
  LxMaxObj = 64;
  LxMaxRes = 2048;

Var
  LxB, LxH, LxNObj : LongInt;          { image lue, en-tete LX, objets }
  LxObjAdr, LxObjLin, LxObjSize, LxObjFl : Array[0..LxMaxObj - 1] Of LongInt;
  LxModHdl : Array[0..255] Of LongInt; { modules importes (indice Mods, -1) }
  LxEntAdr : LongInt;                  { adresses des ordinaux (tableau) }
  LxNEnt : LongInt;
  LxPath : String;
  LxErr : String;

Function LxL(O : LongInt) : LongInt;
Begin
  LxL := MemL[0:LxB + O];
End;

Function LxW(O : LongInt) : LongInt;
Begin
  LxW := MemW[0:LxB + O];
End;

Function LxBy(O : LongInt) : LongInt;
Begin
  LxBy := Mem[0:LxB + O];
End;

{ en-tete LX de l'image Buf (0 : pas un module LX) }
Function LxHeader(Buf, Size : LongInt) : LongInt;
Var H : LongInt;
Begin
  LxHeader := 0;
  If Size < 64 Then Exit;
  H := 0;
  If MemW[0:Buf] = $5A4D Then H := MemL[0:Buf + $3C];
  If (H < 0) Or (H + $B0 > Size) Then Exit;
  If (Mem[0:Buf + H] = Ord('L')) And (Mem[0:Buf + H + 1] = Ord('X')) Then LxHeader := H;
End;

{ page iteree (EXEPACK 1) : enregistrements (repetitions, longueur,
  donnees) }
Procedure LxIter1(Src, N, Dst, Max : LongInt);
Var P, Q, Cnt, L, K : LongInt;
Begin
  P := 0; Q := 0;
  While P + 4 <= N Do
  Begin
    Cnt := MemW[0:Src + P]; L := MemW[0:Src + P + 2];
    P := P + 4;
    If (Cnt = 0) Or (L = 0) Then Break;
    For K := 1 To Cnt Do
    Begin
      If Q + L > Max Then Exit;
      MoveMem(Src + P, Dst + Q, L);
      Q := Q + L;
    End;
    P := P + L;
  End;
End;

{ page compressee (EXEPACK 2) : suites de commandes (litteraux, copies
  d'une partie deja decompressee) }
Procedure LxIter2(Src, N, Dst, Max : LongInt);
Var P, Q, C, L, D, K, B2 : LongInt;
Begin
  P := 0; Q := 0;
  While (P < N) And (Q < Max) Do
  Begin
    C := Mem[0:Src + P];
    Case C And 3 Of
      0 :
        If C = 0 Then
        Begin
          { repetition d'un octet : 00 n b }
          If P + 2 >= N Then Exit;
          L := Mem[0:Src + P + 1];
          If L = 0 Then Exit;
          B2 := Mem[0:Src + P + 2];
          For K := 0 To L - 1 Do If Q < Max Then
          Begin
            Mem[0:Dst + Q] := B2; Inc(Q);
          End;
          P := P + 3;
        End
        Else
        Begin
          { litteraux : C shr 2 octets }
          L := C Shr 2;
          For K := 0 To L - 1 Do If Q < Max Then
          Begin
            Mem[0:Dst + Q] := Mem[0:Src + P + 1 + K]; Inc(Q);
          End;
          P := P + 1 + L;
        End;
      1 :
        Begin
          { 0-3 litteraux puis copie courte }
          C := C Or (Mem[0:Src + P + 1] Shl 8);
          L := (C Shr 2) And 3;
          For K := 0 To L - 1 Do If Q < Max Then
          Begin
            Mem[0:Dst + Q] := Mem[0:Src + P + 2 + K]; Inc(Q);
          End;
          P := P + 2 + L;
          L := ((C Shr 4) And 7) + 3;
          D := (C Shr 7) And $1FF;
          For K := 0 To L - 1 Do If (Q < Max) And (Q - D >= 0) Then
          Begin
            Mem[0:Dst + Q] := Mem[0:Dst + Q - D]; Inc(Q);
          End;
        End;
      2 :
        Begin
          { copie courte sans litteraux }
          C := C Or (Mem[0:Src + P + 1] Shl 8);
          P := P + 2;
          L := ((C Shr 2) And 3) + 3;
          D := (C Shr 4) And $FFF;
          For K := 0 To L - 1 Do If (Q < Max) And (Q - D >= 0) Then
          Begin
            Mem[0:Dst + Q] := Mem[0:Dst + Q - D]; Inc(Q);
          End;
        End;
      3 :
        Begin
          { 0-15 litteraux puis copie longue }
          C := C Or (Mem[0:Src + P + 1] Shl 8) Or (Mem[0:Src + P + 2] Shl 16);
          L := (C Shr 2) And $F;
          For K := 0 To L - 1 Do If Q < Max Then
          Begin
            Mem[0:Dst + Q] := Mem[0:Src + P + 3 + K]; Inc(Q);
          End;
          P := P + 3 + L;
          L := (C Shr 6) And $3F;
          D := (C Shr 12) And $FFF;
          For K := 0 To L - 1 Do If (Q < Max) And (Q - D >= 0) Then
          Begin
            Mem[0:Dst + Q] := Mem[0:Dst + Q - D]; Inc(Q);
          End;
        End;
    End;
  End;
End;

{ etat du chargeur (modules charges recursivement) }
Function LxSave : LongInt;
Var A, I : LongInt;
Begin
  A := KAlloc(LxMaxObj * 16 + 256 * 4 + 64);
  If A = 0 Then
  Begin
    LxSave := 0;
    Exit;
  End;
  For I := 0 To LxMaxObj - 1 Do
  Begin
    MemL[0:A + I * 16] := LxObjAdr[I]; MemL[0:A + I * 16 + 4] := LxObjLin[I];
    MemL[0:A + I * 16 + 8] := LxObjSize[I]; MemL[0:A + I * 16 + 12] := LxObjFl[I];
  End;
  For I := 0 To 255 Do MemL[0:A + LxMaxObj * 16 + I * 4] := LxModHdl[I];
  I := A + LxMaxObj * 16 + 1024;
  MemL[0:I] := LxB; MemL[0:I + 4] := LxH; MemL[0:I + 8] := LxNObj;
  MemL[0:I + 12] := LxEntAdr; MemL[0:I + 16] := LxNEnt;
  LxSave := A;
End;

Procedure LxRestore(A : LongInt);
Var I : LongInt;
Begin
  If A = 0 Then Exit;
  For I := 0 To LxMaxObj - 1 Do
  Begin
    LxObjAdr[I] := MemL[0:A + I * 16]; LxObjLin[I] := MemL[0:A + I * 16 + 4];
    LxObjSize[I] := MemL[0:A + I * 16 + 8]; LxObjFl[I] := MemL[0:A + I * 16 + 12];
  End;
  For I := 0 To 255 Do LxModHdl[I] := MemL[0:A + LxMaxObj * 16 + I * 4];
  I := A + LxMaxObj * 16 + 1024;
  LxB := MemL[0:I]; LxH := MemL[0:I + 4]; LxNObj := MemL[0:I + 8];
  LxEntAdr := MemL[0:I + 12]; LxNEnt := MemL[0:I + 16];
  KFree(A);
End;

{ module importe numero K (1..n) : indice dans Mods (charge au besoin) }
Function LxImpMod(K : LongInt) : LongInt;
Var P, I, L, Sv, M : LongInt; S : String;
Begin
  LxImpMod := -1;
  If (K < 1) Or (K > 255) Then Exit;
  If LxModHdl[K] <> -2 Then
  Begin
    LxImpMod := LxModHdl[K];
    Exit;
  End;
  P := LxH + LxL(LxH + $70);
  For I := 1 To K - 1 Do P := P + LxBy(P) + 1;
  L := LxBy(P);
  S := '';
  For I := 1 To L Do S := S + Chr(LxBy(P + I));
  S := UpStr(S);
  If Pos('.', S) = 0 Then S := S + '.DLL';
  { chargement d'une dependance (peut-etre un autre module LX) : etat du
    chargeur sauve }
  Sv := LxSave;
  M := LoadModule(S);
  LxRestore(Sv);
  LxModHdl[K] := M;
  If LxModHdl[K] < 0 Then LxErr := 'module ' + S + ' introuvable';
  LxImpMod := LxModHdl[K];
End;

{ nom de procedure importee a l'offset O de la table des noms }
Function LxImpName(O : LongInt) : String;
Var P, I, L : LongInt; S : String;
Begin
  P := LxH + LxL(LxH + $78) + O;
  L := LxBy(P);
  S := '';
  For I := 1 To L Do S := S + Chr(LxBy(P + I));
  LxImpName := S;
End;

{ importations absentes : une souche par importation (PUSH n ; JMP
  LxMissing) qui journalise le module et l'ordinal (ou le nom) et rend
  ERROR_INVALID_FUNCTION (1) ; le programme continue }
Var
  LxMissN : LongInt;
  LxMissName : Array[0..511] Of String[47];
  LxMissBlk : LongInt;

Procedure LxMissing;
Var N, R : LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov N,eax
  end;
  If (N >= 0) And (N < LxMissN) Then KLog('LX : fonction absente appelee : ' + LxMissName[N]);
End;

Function LxStub(Nm : String) : LongInt;
Var A, T : LongInt;
Begin
  LxStub := 0;
  If LxMissN >= 512 Then Exit;
  If LxMissBlk = 0 Then LxMissBlk := KAlloc(512 * 32 + 64);
  If LxMissBlk = 0 Then Exit;
  A := ((LxMissBlk + 15) And Not 15) + LxMissN * 32;
  LxMissName[LxMissN] := Nm;
  T := LongInt(@LxMissing);
  { pushad ; push n ; call LxMissing ; add esp,4 ; popad ; mov eax,1 ; ret }
  Mem[0:A] := $60;
  Mem[0:A + 1] := $68; MemL[0:A + 2] := LxMissN;
  Mem[0:A + 6] := $E8; MemL[0:A + 7] := T - (A + 11);
  Mem[0:A + 11] := $83; Mem[0:A + 12] := $C4; Mem[0:A + 13] := 4;
  Mem[0:A + 14] := $61;
  Mem[0:A + 15] := $B8; MemL[0:A + 16] := 1;
  Mem[0:A + 20] := $C3;
  LxStub := A;
  Inc(LxMissN);
End;

Function LxStubFor(Nm : String) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To LxMissN - 1 Do
    If LxMissName[I] = Nm Then
    Begin
      LxStubFor := ((LxMissBlk + 15) And Not 15) + I * 32;
      Exit;
    End;
  KLog('LX : importation absente : ' + Nm);
  LxStubFor := LxStub(Nm);
End;

{ adresse de l'ordinal Ord du module en cours de chargement (0 : aucun) }
Function LxSelfOrd(Ord : LongInt) : LongInt;
Begin
  LxSelfOrd := 0;
  If (Ord >= 1) And (Ord <= LxNEnt) And (LxEntAdr <> 0) Then
    LxSelfOrd := MemL[0:LxEntAdr + (Ord - 1) * 4];
End;

{ table des points d'entree : adresse de chaque ordinal ; les renvois
  (forwarders) sont resolus vers le module cible }
Procedure LxEntries;
Var P, Cnt, Typ, Obj, K, Ord, A, Fl, MI, V, M : LongInt;
Begin
  { premier passage : nombre d'ordinaux }
  P := LxH + LxL(LxH + $5C);
  Ord := 0;
  Repeat
    Cnt := LxBy(P);
    If Cnt = 0 Then Break;
    Typ := LxBy(P + 1);
    If Typ = 0 Then
    Begin
      Ord := Ord + Cnt;
      P := P + 2;
    End
    Else
    Begin
      Ord := Ord + Cnt;
      Case Typ Of
        1 : P := P + 4 + Cnt * 3;
        2 : P := P + 4 + Cnt * 5;
        3 : P := P + 4 + Cnt * 5;
        4 : P := P + 4 + Cnt * 7;
      Else
        Break;
      End;
    End;
  Until False;
  LxNEnt := Ord;
  LxEntAdr := 0;
  If Ord = 0 Then Exit;
  LxEntAdr := KAlloc(Ord * 4 + 4);
  FillMem(LxEntAdr, Ord * 4 + 4, 0);
  P := LxH + LxL(LxH + $5C);
  Ord := 0;
  Repeat
    Cnt := LxBy(P);
    If Cnt = 0 Then Break;
    Typ := LxBy(P + 1);
    If Typ = 0 Then
    Begin
      Ord := Ord + Cnt;
      P := P + 2;
      Continue;
    End;
    Obj := LxW(P + 2);
    P := P + 4;
    For K := 1 To Cnt Do
    Begin
      Inc(Ord);
      A := 0;
      Case Typ Of
        1 :
          Begin
            If (Obj >= 1) And (Obj <= LxNObj) Then A := LxObjLin[Obj - 1] + LxW(P + 1);
            P := P + 3;
          End;
        2 :
          Begin
            If (Obj >= 1) And (Obj <= LxNObj) Then A := LxObjLin[Obj - 1] + LxW(P + 1);
            P := P + 5;
          End;
        3 :
          Begin
            If (Obj >= 1) And (Obj <= LxNObj) Then A := LxObjLin[Obj - 1] + LxL(P + 1);
            P := P + 5;
          End;
        4 :
          Begin
            Fl := LxBy(P);
            MI := LxW(P + 1);
            V := LxL(P + 3);
            M := LxImpMod(MI);
            If M >= 0 Then
            Begin
              If (Fl And 1) <> 0 Then A := ModuleExport(M, '', V)
              Else A := ModuleExport(M, LxImpName(V), 0);
            End;
            P := P + 7;
          End;
      End;
      MemL[0:LxEntAdr + (Ord - 1) * 4] := A;
    End;
  Until False;
End;

{ corrections d'une page (indice logique Pg, 0..) chargee a l'adresse
  (noyau) PgAdr, vue par le programme en PgLin ; False : importation
  introuvable }
Function LxFixPage(Pg, PgAdr, PgLin : LongInt) : Boolean;
Var Q, E, Src, Tf, Cnt, SrcOff, Typ, Obj, Ofs, M, Ord, T, Add, K, Lst, Sel, A : LongInt;
    Nm : String;
Begin
  LxFixPage := True;
  Q := LxH + LxL(LxH + $6C) + LxL(LxH + LxL(LxH + $68) + Pg * 4);
  E := LxH + LxL(LxH + $6C) + LxL(LxH + LxL(LxH + $68) + Pg * 4 + 4);
  While Q < E Do
  Begin
    Src := LxBy(Q); Tf := LxBy(Q + 1);
    Q := Q + 2;
    Cnt := 0; SrcOff := 0; Lst := 0;
    If (Src And $20) <> 0 Then
    Begin
      Cnt := LxBy(Q);
      Q := Q + 1;
    End
    Else
    Begin
      SrcOff := LxW(Q);
      If SrcOff >= $8000 Then SrcOff := SrcOff - $10000;
      Q := Q + 2;
    End;
    T := 0; Sel := $10;
    Typ := Tf And 3;
    If Typ = 0 Then
    Begin
      If (Tf And $40) <> 0 Then
      Begin
        Obj := LxW(Q); Q := Q + 2;
      End
      Else
      Begin
        Obj := LxBy(Q); Q := Q + 1;
      End;
      Ofs := 0;
      If (Src And $F) <> 2 Then
      Begin
        If (Tf And $10) <> 0 Then
        Begin
          Ofs := LxL(Q); Q := Q + 4;
        End
        Else
        Begin
          Ofs := LxW(Q); Q := Q + 2;
        End;
      End;
      If (Obj >= 1) And (Obj <= LxNObj) Then
      Begin
        T := LxObjLin[Obj - 1] + Ofs;
        If (LxObjFl[Obj - 1] And 4) <> 0 Then Sel := $08;
      End;
    End
    Else If Typ = 3 Then
    Begin
      If (Tf And $40) <> 0 Then
      Begin
        Ord := LxW(Q); Q := Q + 2;
      End
      Else
      Begin
        Ord := LxBy(Q); Q := Q + 1;
      End;
      T := LxSelfOrd(Ord);
    End
    Else
    Begin
      If (Tf And $40) <> 0 Then
      Begin
        M := LxW(Q); Q := Q + 2;
      End
      Else
      Begin
        M := LxBy(Q); Q := Q + 1;
      End;
      If Typ = 1 Then
      Begin
        If (Tf And $80) <> 0 Then
        Begin
          Ord := LxBy(Q); Q := Q + 1;
        End
        Else If (Tf And $10) <> 0 Then
        Begin
          Ord := LxL(Q); Q := Q + 4;
        End
        Else
        Begin
          Ord := LxW(Q); Q := Q + 2;
        End;
        K := LxImpMod(M);
        If K >= 0 Then T := ModuleExport(K, '', Ord);
        If T = 0 Then
        Begin
          If K >= 0 Then Nm := Mods^[K].Name Else Nm := 'module ' + IntStr(M);
          Nm := Nm + '.' + IntStr(Ord);
          T := LxStubFor(Nm);
          If T = 0 Then LxFixPage := False;
        End;
        Sel := $08;
      End
      Else
      Begin
        If (Tf And $10) <> 0 Then
        Begin
          Ofs := LxL(Q); Q := Q + 4;
        End
        Else
        Begin
          Ofs := LxW(Q); Q := Q + 2;
        End;
        Nm := LxImpName(Ofs);
        K := LxImpMod(M);
        If K >= 0 Then T := ModuleExport(K, Nm, 0);
        If T = 0 Then T := KernelExport(Nm);
        If T = 0 Then
        Begin
          T := LxStubFor(Nm);
          If T = 0 Then LxFixPage := False;
        End;
        Sel := $08;
      End;
    End;
    Add := 0;
    If (Tf And 4) <> 0 Then
    Begin
      If (Tf And $20) <> 0 Then
      Begin
        Add := LxL(Q); Q := Q + 4;
      End
      Else
      Begin
        Add := LxW(Q); Q := Q + 2;
      End;
    End;
    T := T + Add;
    If (Src And $20) <> 0 Then
    Begin
      Lst := Q;
      Q := Q + Cnt * 2;
    End
    Else Cnt := 1;
    For K := 0 To Cnt - 1 Do
    Begin
      If Lst <> 0 Then
      Begin
        SrcOff := LxW(Lst + K * 2);
        If SrcOff >= $8000 Then SrcOff := SrcOff - $10000;
      End;
      A := PgAdr + SrcOff;
      Case Src And $F Of
        0 : Mem[0:A] := T And $FF;
        2 : MemW[0:A] := Sel;
        3 :
          Begin
            MemW[0:A] := T And $FFFF;
            MemW[0:A + 2] := Sel;
          End;
        5 : MemW[0:A] := T And $FFFF;
        6 :
          Begin
            MemL[0:A] := T;
            MemW[0:A + 4] := Sel;
          End;
        7 : MemL[0:A] := T;
        8 : MemL[0:A] := T - (PgLin + SrcOff + 4);
      End;
    End;
  End;
End;

{ charger les objets de l'image (LxB) : Mem (noyau) et Lin (programme)
  sont l'adresse de la zone ; Hdr octets reserves devant (en-tete PE
  synthetique) ; rend False et LxErr en cas d'echec }
Function LxLoadObjects(Mem0, Lin0, Hdr : LongInt) : Boolean;
Var I, O, Vs, Fl, Pmi, Pmn, Pg, PO, PSz, PFl, A, Off, DataPg, Shift : LongInt;
Begin
  LxLoadObjects := False;
  Off := Hdr;
  For I := 0 To LxNObj - 1 Do
  Begin
    LxObjAdr[I] := Mem0 + Off;
    LxObjLin[I] := Lin0 + Off;
    Off := Off + ((LxObjSize[I] + 4095) And Not 4095);
  End;
  DataPg := LxL(LxH + $80);
  Shift := LxL(LxH + $2C);
  For I := 0 To LxNObj - 1 Do
  Begin
    O := LxH + LxL(LxH + $40) + I * 24;
    Vs := LxL(O); Fl := LxL(O + 8); Pmi := LxL(O + 12); Pmn := LxL(O + 16);
    FillMem(LxObjAdr[I], (Vs + 4095) And Not 4095, 0);
    For Pg := 0 To Pmn - 1 Do
    Begin
      A := LxH + LxL(LxH + $48) + (Pmi - 1 + Pg) * 8;
      PO := MemL[0:LxB + A]; PSz := MemW[0:LxB + A + 4]; PFl := MemW[0:LxB + A + 6];
      If Pg * 4096 >= ((Vs + 4095) And Not 4095) Then Break;
      Case PFl Of
        0 : MoveMem(LxB + DataPg + (PO Shl Shift), LxObjAdr[I] + Pg * 4096, Min(PSz, 4096));
        1 : LxIter1(LxB + DataPg + (PO Shl Shift), PSz, LxObjAdr[I] + Pg * 4096, 4096);
        5 : LxIter2(LxB + DataPg + (PO Shl Shift), PSz, LxObjAdr[I] + Pg * 4096, 4096);
      End;
    End;
  End;
  LxEntries;
  { corrections, page par page }
  For I := 0 To LxNObj - 1 Do
  Begin
    O := LxH + LxL(LxH + $40) + I * 24;
    Vs := LxL(O); Pmi := LxL(O + 12); Pmn := LxL(O + 16);
    For Pg := 0 To Pmn - 1 Do
      If Not LxFixPage(Pmi - 1 + Pg, LxObjAdr[I] + Pg * 4096, LxObjLin[I] + Pg * 4096) Then
      Begin
        LxLoadObjects := False;
        Exit;
      End;
  End;
  LxLoadObjects := True;
End;

{ nombre d'ordinaux de la table des points d'entree }
Function LxCountEnt : LongInt;
Var P, Cnt, Typ, Ord : LongInt;
Begin
  P := LxH + LxL(LxH + $5C);
  Ord := 0;
  Repeat
    Cnt := LxBy(P);
    If Cnt = 0 Then Break;
    Typ := LxBy(P + 1);
    Ord := Ord + Cnt;
    Case Typ Of
      0 : P := P + 2;
      1 : P := P + 4 + Cnt * 3;
      2, 3 : P := P + 4 + Cnt * 5;
      4 : P := P + 4 + Cnt * 7;
    Else
      Break;
    End;
  Until False;
  LxCountEnt := Ord;
End;

{ taille de l'en-tete PE synthetique : exportations et ressources }
Function LxHdrSize : LongInt;
Var N, P : LongInt;
Begin
  N := 4096;
  P := LxH + LxL(LxH + $58);
  While LxBy(P) <> 0 Do
  Begin
    N := N + LxBy(P) + 12;
    P := P + LxBy(P) + 3;
  End;
  N := N + LxL(LxH + $8C) * 2;
  N := N + LxCountEnt * 4;
  N := N + LxL(LxH + $54) * 64;
  LxHdrSize := (N + 4095) And Not 4095;
End;

Var
  LxNmAdr, LxNmOrd : Array[0..4095] Of LongInt;   { noms exportes : adresse, ordinal }
  LxNmN : LongInt;

{ ajouter les noms d'une table de noms (residents ou non residents) ;
  Q : ecriture des chaines (adresse noyau), QL : leur adresse lineaire }
Procedure LxAddNames(P, Stop : LongInt; Var Q, QL : LongInt);
Var L, I, O : LongInt; First : Boolean;
Begin
  First := True;
  While (P < Stop) And (LxBy(P) <> 0) Do
  Begin
    L := LxBy(P);
    O := LxW(P + 1 + L);
    If Not First And (O <> 0) And (LxNmN < 4096) Then
    Begin
      For I := 0 To L - 1 Do Mem[0:Q + I] := UpCh(LxBy(P + 1 + I));
      Mem[0:Q + L] := 0;
      LxNmAdr[LxNmN] := QL; LxNmOrd[LxNmN] := O;
      Inc(LxNmN);
      Q := Q + L + 1; QL := QL + L + 1;
    End;
    First := False;
    P := P + L + 3;
  End;
End;

{ en-tete PE synthetique en Mem0 (vu en Lin0, le handle du module) :
  MZ, PE, exportations (ordinaux et noms) et repertoire des ressources
  (type, nom, langue unique) }
Procedure LxBuildHdr(Mem0, Lin0, Size, Entry : LongInt);
Var Pe, Opt, Ex, Q, QL, I, J, K, NRes, R, Typ, Nm, Obj, Ofs, Sz, Root, NT, D, E, T0 : LongInt;
    Types : Array[0..63] Of LongInt;
Begin
  FillMem(Mem0, 1024, 0);
  MemW[0:Mem0] := $5A4D;
  MemL[0:Mem0 + $3C] := $40;
  Pe := Mem0 + $40;
  MemL[0:Pe] := $00004550;
  MemW[0:Pe + 4] := $014C;
  MemW[0:Pe + 20] := 224;
  Opt := Pe + 24;
  MemW[0:Opt] := $10B;
  If Entry <> 0 Then MemL[0:Opt + 16] := Entry - Lin0;
  MemL[0:Opt + 28] := Lin0;
  MemL[0:Opt + 56] := Size;
  MemL[0:Opt + 60] := 1024;
  { exportations }
  LxNmN := 0;
  Q := Mem0 + 1024; QL := Lin0 + 1024;
  LxAddNames(LxH + LxL(LxH + $58), LxH + LxL(LxH + $5C), Q, QL);
  If LxL(LxH + $88) <> 0 Then
    LxAddNames(LxL(LxH + $88), LxL(LxH + $88) + LxL(LxH + $8C), Q, QL);
  Q := (Q + 3) And Not 3; QL := (QL + 3) And Not 3;
  Ex := Q;
  MemL[0:Opt + 96] := QL - Lin0;
  MemL[0:Opt + 100] := 40;
  FillMem(Ex, 40, 0);
  MemL[0:Ex + 16] := 1;
  MemL[0:Ex + 20] := LxNEnt;
  MemL[0:Ex + 24] := LxNmN;
  Q := Q + 40; QL := QL + 40;
  MemL[0:Ex + 28] := QL - Lin0;
  For I := 0 To LxNEnt - 1 Do
  Begin
    If MemL[0:LxEntAdr + I * 4] <> 0 Then MemL[0:Q + I * 4] := MemL[0:LxEntAdr + I * 4] - Lin0
    Else MemL[0:Q + I * 4] := 0;
  End;
  Q := Q + LxNEnt * 4; QL := QL + LxNEnt * 4;
  MemL[0:Ex + 32] := QL - Lin0;
  For I := 0 To LxNmN - 1 Do MemL[0:Q + I * 4] := LxNmAdr[I] - Lin0;
  Q := Q + LxNmN * 4; QL := QL + LxNmN * 4;
  MemL[0:Ex + 36] := QL - Lin0;
  For I := 0 To LxNmN - 1 Do MemW[0:Q + I * 2] := LxNmOrd[I] - 1;
  Q := Q + LxNmN * 2 + 4; QL := QL + LxNmN * 2 + 4;
  Q := (Q + 3) And Not 3; QL := (QL + 3) And Not 3;
  { ressources : table LX (type, nom, taille, objet, deplacement) }
  NRes := LxL(LxH + $54);
  If NRes > 0 Then
  Begin
    R := LxH + LxL(LxH + $50);
    NT := 0;
    For I := 0 To NRes - 1 Do
    Begin
      Typ := LxW(R + I * 14);
      K := 0;
      For J := 0 To NT - 1 Do If Types[J] = Typ Then K := 1;
      If (K = 0) And (NT < 64) Then
      Begin
        Types[NT] := Typ; Inc(NT);
      End;
    End;
    Root := Q;
    MemL[0:Opt + 112] := QL - Lin0;
    MemL[0:Opt + 116] := 16;
    FillMem(Root, 16 + NT * 8, 0);
    MemW[0:Root + 14] := NT;
    Q := Q + 16 + NT * 8;
    For J := 0 To NT - 1 Do
    Begin
      { sous-repertoire des noms du type Types[J] }
      D := Q;
      K := 0;
      For I := 0 To NRes - 1 Do If LxW(R + I * 14) = Types[J] Then Inc(K);
      FillMem(D, 16 + K * 8, 0);
      MemW[0:D + 14] := K;
      MemL[0:Root + 16 + J * 8] := Types[J];
      MemL[0:Root + 16 + J * 8 + 4] := (D - Root) Or LongInt($80000000);
      Q := Q + 16 + K * 8;
      K := 0;
      For I := 0 To NRes - 1 Do
        If LxW(R + I * 14) = Types[J] Then
        Begin
          Nm := LxW(R + I * 14 + 2); Sz := LxL(R + I * 14 + 4);
          Obj := LxW(R + I * 14 + 8); Ofs := LxL(R + I * 14 + 10);
          { langue : un repertoire d'une entree, puis la donnee }
          E := Q;
          FillMem(E, 16 + 8 + 16, 0);
          MemW[0:E + 14] := 1;
          MemL[0:E + 16] := 0;
          MemL[0:E + 20] := E + 24 - Root;
          T0 := 0;
          If (Obj >= 1) And (Obj <= LxNObj) Then T0 := LxObjLin[Obj - 1] + Ofs;
          MemL[0:E + 24] := T0 - Lin0;
          MemL[0:E + 28] := Sz;
          MemL[0:D + 16 + K * 8] := Nm;
          MemL[0:D + 16 + K * 8 + 4] := (E - Root) Or LongInt($80000000);
          Q := Q + 40;
          Inc(K);
        End;
    End;
  End;
End;

{ lire l'en-tete LX et la table des objets de l'image Buf ; taille
  totale des objets (alignes a 4 Ko) }
Function LxPrepare(Buf, Size : LongInt) : LongInt;
Var I, O, T : LongInt;
Begin
  LxPrepare := -1;
  LxB := Buf;
  LxH := LxHeader(Buf, Size);
  If LxH = 0 Then Exit;
  LxNObj := LxL(LxH + $44);
  If (LxNObj <= 0) Or (LxNObj > LxMaxObj) Then Exit;
  T := 0;
  For I := 0 To LxNObj - 1 Do
  Begin
    O := LxH + LxL(LxH + $40) + I * 24;
    LxObjSize[I] := LxL(O);
    LxObjFl[I] := LxL(O + 8);
    T := T + ((LxObjSize[I] + 4095) And Not 4095);
  End;
  For I := 0 To 255 Do LxModHdl[I] := -2;
  LxErr := '';
  LxEntAdr := 0; LxNEnt := 0;
  LxPrepare := T;
End;

{ point d'entree (objet:deplacement de l'en-tete) ; 0 : aucun }
Function LxEip : LongInt;
Var O : LongInt;
Begin
  LxEip := 0;
  O := LxL(LxH + $18);
  If (O >= 1) And (O <= LxNObj) Then LxEip := LxObjLin[O - 1] + LxL(LxH + $1C);
End;

{ DLL LX : objets dans la region des DLL ; module M (table des modules)
  rempli ; False et LxErr en cas d'echec. L'initialisation
  (_DLL_InitTerm(hmod, 0), convention _System) est appelee. }
Function LxLoadDll(Path : String; Buf, Size, M : LongInt) : Boolean;
Var T, Hdr, Base, E, R, H : LongInt;
Begin
  LxLoadDll := False;
  T := LxPrepare(Buf, Size);
  If T < 0 Then Exit;
  Hdr := LxHdrSize;
  Base := DllFindSpace(T + Hdr);
  If Base = 0 Then
  Begin
    LxErr := 'plus de place dans la region des DLL';
    Exit;
  End;
  { le module est inscrit avant les importations (dependances
    circulaires) }
  Mods^[M].Used := True;
  Mods^[M].Name := UpStr(BaseName(Path));
  Mods^[M].Path := Path;
  Mods^[M].Base := Base;
  Mods^[M].Size := T + Hdr;
  Mods^[M].NExp := 0; Mods^[M].OrdBase := 1; Mods^[M].NFunc := 0;
  FillMem(Base, Hdr, 0);
  If Not LxLoadObjects(Base, Base, Hdr) Then
  Begin
    Mods^[M].Used := False;
    Exit;
  End;
  E := LxEip;
  LxBuildHdr(Base, Base, T + Hdr, E);
  H := Base + MemL[0:Base + $40 + 24 + 96];
  Mods^[M].NExp := MemL[0:H + 24];
  Mods^[M].OrdBase := MemL[0:H + 16];
  Mods^[M].NFunc := MemL[0:H + 20];
  Mods^[M].Funcs := Base + MemL[0:H + 28];
  Mods^[M].Names := Base + MemL[0:H + 32];
  Mods^[M].Ords := Base + MemL[0:H + 36];
  If LxEntAdr <> 0 Then KFree(LxEntAdr);
  LxEntAdr := 0;
  KLog(Mods^[M].Name + ' (module LX) charge en ' + HexStr(Base, 8) + 'h.');
  If E <> 0 Then
  Begin
    R := 0;
    asm
      push ebx
      push esi
      push edi
      push 0
      mov eax,Base
      push eax
      mov eax,E
      call eax
      add esp,8
      mov R,eax
      pop edi
      pop esi
      pop ebx
    end;
    If R = 0 Then KLog(Mods^[M].Name + ' : _DLL_InitTerm a refuse le chargement.');
  End;
  LxLoadDll := True;
End;

{ fil 1 d'un programme LX : bloc d'information de tache (TIB, FS),
  environnement et ligne de commande au format d'OS/2, puis le point
  d'entree : EAX = main(hmod, 0, env, cmd) ; fin du processus au retour }
Procedure LxStart;
Var P, E, H, En, Cm, R, Tib, Sel, I, K : LongInt; Args : String;
Begin
  P := CurProc;
  E := Procs[P].LxEip;
  H := ProcWinBase;
  If Procs[P].ImgBase <> 0 Then H := Procs[P].ImgBase;
  Tib := (Procs[P].PhysBase + Procs[P].ImageSize + 4095) And Not 4095;
  FillMem(Tib, 4096, 0);
  MemL[0:Tib] := -1;                                  { fin de la chaine d'exceptions }
  MemL[0:Tib + 4] := Tib + 4096;                      { bas de la pile }
  MemL[0:Tib + 8] := Procs[P].PhysBase + Procs[P].PhysSize;
  MemL[0:Tib + 12] := Tib + 24;                       { TIB2 }
  MemL[0:Tib + 16] := 20;
  MemL[0:Tib + 20] := 1;
  MemL[0:Tib + 24] := 1;                              { identificateur du fil }
  MemL[0:Tib + 28] := $200;
  MemL[0:Tib + 32] := 20;
  Procs[P].LxTib := Tib;
  Sel := SelAlloc(1);
  If Sel <> 0 Then
  Begin
    DescSet((Sel Shr 3) And $1FFF, Tib, $FFF, $92);
    Sel := (Sel And $FFF8) Or 4;                      { LDT, anneau 0 }
    Procs[P].LxFs := Sel;
    TkFs[CurTask] := Sel;
    asm
      mov eax,Sel
      mov fs,ax
    end;
  End;
  { environnement : NOM=VALEUR#0...#0 }
  En := Tib + 1024;
  K := EnvSize;
  If K > 2048 Then K := 2048;
  MoveMem(LongInt(@EnvBlock), En, K);
  Mem[0:En + K] := 0; Mem[0:En + K + 1] := 0;
  { ligne de commande : programme#0 arguments#0#0 }
  Cm := En + K + 4;
  PutPStr(Cm, Procs[P].Path, 256);
  I := Length(Procs[P].Path) + 1;
  Args := Trim(Procs[P].CmdLine);
  If (Length(Args) > 0) And (Args[1] = '"') Then
  Begin
    Args := Copy(Args, 2, 255);
    K := Pos('"', Args);
    If K > 0 Then Args := Copy(Args, K + 1, 255) Else Args := '';
  End
  Else
  Begin
    K := Pos(' ', Args);
    If K > 0 Then Args := Copy(Args, K, 255) Else Args := '';
  End;
  Args := Trim(Args);
  PutPStr(Cm + I, Args, 256);
  Mem[0:Cm + I + Length(Args) + 1] := 0;
  KSerLog('LX : demarrage de ' + Procs[P].Path + ' en ' + HexStr(E, 8) + 'h');
  R := 0;
  asm
    mov eax,Cm
    push eax
    mov eax,En
    push eax
    push 0
    mov eax,H
    push eax
    mov eax,E
    call eax
    add esp,16
    mov R,eax
  end;
  KillCurrentProcess(R);
End;

{ programme LX : processus dont la fenetre (00400000h) contient
  l'en-tete synthetique (le HMODULE du programme) puis les objets ; son
  fil 1 commence par LxStart ; -1 en cas d'echec }
Function LxLoadExe(Path, CmdLine : String; Buf, Size : LongInt) : LongInt;
Var T, Hdr, Pid, I, Phys, PhysSize, Total, E, ImgB, Lin, O : LongInt;
Begin
  LxLoadExe := -1;
  LastError := ErrBadFormat;
  T := LxPrepare(Buf, Size);
  If T < 0 Then Exit;
  Hdr := LxHdrSize;
  Total := Hdr + T;
  { plus de 4 Mo (PYTHON3.EXE d'OS2PC -COS2LX) : pas de fenetre, l'image
    est chargee a son adresse physique (les corrections internes du LX
    la relogent) ; au plus 64 Mo }
  ImgB := 0;
  If Total > $04000000 Then
  Begin
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  Pid := -1;
  For I := MaxProcs - 1 DownTo 0 Do
    If Not Procs[I].Used Then Pid := I;
  If Pid < 0 Then
  Begin
    LastError := 164;
    Exit;
  End;
  PhysSize := Total + ProcStackSize;
  Phys := PAlloc(PhysSize);
  If Phys = 0 Then
  Begin
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  FillMem(Phys, PhysSize, 0);
  { les importations peuvent charger des DLL : le processus est reserve }
  Procs[Pid].Used := True;
  Procs[Pid].Running := False;
  Procs[Pid].MemLive := True;
  Lin := ProcWinBase;
  If Total > ProcWinSize Then
  Begin
    ImgB := Phys;
    Lin := Phys;
  End;
  If Not LxLoadObjects(Phys, Lin, Hdr) Then
  Begin
    ConPutLn('SYS0191: ' + Path + ' : ' + LxErr + '.');
    KLog('LX : ' + Path + ' : ' + LxErr);
    Procs[Pid].Used := False;
    PFree(Phys);
    If LxEntAdr <> 0 Then KFree(LxEntAdr);
    LastError := 127;
    Exit;
  End;
  E := LxEip;
  LxBuildHdr(Phys, Lin, Total, E);
  If LxEntAdr <> 0 Then KFree(LxEntAdr);
  LxEntAdr := 0;
  Procs[Pid].Parent := CurProc;
  Procs[Pid].PhysBase := Phys;
  Procs[Pid].PhysSize := PhysSize;
  Procs[Pid].ImageSize := Total;
  Procs[Pid].ImgBase := ImgB;
  If ImgB = 0 Then
  Begin
    Procs[Pid].PtAlloc := PtNew;
    Procs[Pid].PageTable := BuildPageTableAt(Procs[Pid].PtAlloc, Phys, Total);
    If Procs[Pid].PageTable = 0 Then
    Begin
      ConPutLn('SYS0008: memoire insuffisante pour la table des pages de ' + Path + '.');
      Procs[Pid].Used := False;
      PFree(Phys);
      LastError := ErrNotEnoughMem;
      Exit;
    End;
  End
  Else
  Begin
    Procs[Pid].PtAlloc := 0;
    Procs[Pid].PageTable := 0;
  End;
  Procs[Pid].ExitCode := 259;
  Procs[Pid].Filter := 0;
  Procs[Pid].CmdLine := CmdLine;
  Procs[Pid].CmdBuf := KAlloc(Length(CmdLine) + 1);
  If Procs[Pid].CmdBuf <> 0 Then PutPStr(Procs[Pid].CmdBuf, CmdLine, 256);
  Procs[Pid].Name := BaseName(Path);
  Procs[Pid].Path := Path;
  If NextSerial < 2 Then NextSerial := 2;
  Procs[Pid].Serial := NextSerial;
  Inc(NextSerial);
  Procs[Pid].StdOutH := 0;
  Procs[Pid].StdInH := 0;
  If CurProc >= 0 Then Procs[Pid].StdOutH := Procs[CurProc].StdOutH;
  If CurProc >= 0 Then Procs[Pid].StdInH := Procs[CurProc].StdInH;
  Procs[Pid].CurDir := CurDir;
  Procs[Pid].HandleOpen := False;
  Procs[Pid].NoPreempt := False;
  Procs[Pid].PrioCls := 2;
  Procs[Pid].NextTid := 2;
  Procs[Pid].Sess := 0;
  If CurProc >= 0 Then Procs[Pid].Sess := Procs[CurProc].Sess;
  If (NextSess >= 0) And SUsed[NextSess] Then
  Begin
    Procs[Pid].Sess := NextSess;
    SNew[NextSess] := False;
    NextSess := -1;
  End;
  Procs[Pid].ConSess := Procs[Pid].Sess;
  Procs[Pid].IsLx := True;
  Procs[Pid].LxEip := E;
  ProcEntry[Pid] := LongInt(@LxStart);
  { pile : le haut du bloc physique (vue par son adresse physique, comme
    les programmes d'OS/2-0), ou l'objet pile du LX (ESP : objet et
    deplacement de l'en-tete) quand il en a un d'au moins 64 Ko }
  ProcStack[Pid] := Phys + PhysSize - 16;
  O := LxL(LxH + $20);
  If (O >= 1) And (O <= LxNObj) And (LxL(LxH + $24) >= 65536) And
     (LxL(LxH + $24) <= ((LxObjSize[O - 1] + 4095) And Not 4095)) Then
    ProcStack[Pid] := LxObjAdr[O - 1] + LxL(LxH + $24) - 16;
  KSerLog('LX : ' + Path + ' charge (' + IntStr(LxNObj) + ' objets, point d''entree ' + HexStr(E, 8) + 'h).');
  LastError := 0;
  LxLoadExe := Pid;
End;

Function LxLastErr : String;
Begin
  LxLastErr := LxErr;
End;
{ LX-FIN }
{ NE-DEBUT }
{ ==================================================================== }
{ Partie 13d - Programmes OS/2 16 bits (format NE, OS/2 1.x)           }
{ ==================================================================== }

{ Comme OS/2 2.x, OS/2-0 execute les programmes 16 bits d'OS/2 1.x (en-tete
  NE, systeme cible 1) : leurs segments sont places dans la fenetre du
  processus (00400000h) et decrits par des selecteurs de la LDT (anneau
  3, 16 bits). Le programme s'execute a l'anneau 3 ; ses appels aux
  bibliotheques du systeme (DOSCALLS, VIOCALLS, KBDCALLS, MOUCALLS, NLS,
  MSG, SESMGR, QUECALLS : appels FAR, convention Pascal) passent par une
  petite souche 16 bits par fonction (mov ax,n ; call far porte:0 ;
  retf taille des arguments) et une porte d'appel de la LDT vers
  NeDispatch (anneau 0), qui appelle la fonction de API16.DLL (traduction
  des pointeurs 16:16 et des structures, puis appel des fonctions 32 bits
  d'OS/2-0). La gestion des segments (DosAllocSeg, DosReallocSeg,
  DosFreeSeg), les fils (DosCreateThread) et DosExit sont faits ici. }

Const
  NeMaxImp = 512;
  NeMaxTh  = 32;

Var
  NeImpMod  : Array[0..NeMaxImp - 1] Of LongInt;   { numero du module (API16) }
  NeImpOrd  : Array[0..NeMaxImp - 1] Of LongInt;
  NeImpFn   : Array[0..NeMaxImp - 1] Of LongInt;   { fonction de API16.DLL }
  NeImpArgs : Array[0..NeMaxImp - 1] Of LongInt;   { octets d'arguments }
  NeImpN    : LongInt;
  NeApi     : LongInt;                             { module API16 (-2 : pas charge) }
  NeArgsFn  : LongInt;                             { API16ARGS }
  NeSelPid  : Array[0..2047] Of LongInt;           { processus + 1 proprietaire }
  NeGateSel, NeGateCode, NeEnterCode : LongInt;
  NeFrame   : Array[0..11] Of LongInt;             { entree a l'anneau 3 }
  { par processus }
  NeIs      : Array[0..MaxProcs - 1] Of Boolean;
  NeCs, NeIp, NeSs, NeSp, NeDs, NeEnv, NeCmd, NeDsz : Array[0..MaxProcs - 1] Of LongInt;
  NeHeap, NeHeapEnd : Array[0..MaxProcs - 1] Of LongInt;   { deplacements dans la fenetre }
  { fils 16 bits en attente de demarrage }
  NeThCs, NeThIp, NeThSs, NeThSp, NeThDs, NeThStk : Array[0..NeMaxTh - 1] Of LongInt;
  NeThUsed : Array[0..NeMaxTh - 1] Of Boolean;
  NeThEs : Array[0..NeMaxTh - 1] Of LongInt;
  NeCurF : LongInt;                     { trame de l'appel en cours }
  NeErr : String;
  { chargement en cours }
  NeB, NeH, NeAlign, NeNSeg, NeNMod : LongInt;
  NeSegSel, NeSegLin, NeSegSize : Array[0..254] Of LongInt;
  NeModName : Array[0..63] Of String[12];

Function NeHdrW(O : LongInt) : LongInt;
Begin
  NeHdrW := MemW[0:NeB + NeH + O];
End;

{ numero du module (meme liste que API16.DLL) }
Function NeModCode(Nm : String) : LongInt;
Var U : String;
Begin
  U := UpStr(Nm);
  If U = 'DOSCALLS' Then NeModCode := 1
  Else If U = 'KBDCALLS' Then NeModCode := 2
  Else If U = 'VIOCALLS' Then NeModCode := 3
  Else If U = 'NLS' Then NeModCode := 4
  Else If U = 'MSG' Then NeModCode := 5
  Else If U = 'MOUCALLS' Then NeModCode := 6
  Else If U = 'SESMGR' Then NeModCode := 7
  Else If U = 'QUECALLS' Then NeModCode := 8
  Else NeModCode := 0;
End;

{ ------------------------------------------------------------------ }
{ Code genere : porte d'appel, entree a l'anneau 3                    }
{ ------------------------------------------------------------------ }

Procedure NeDispatch; Forward;

{ au demarrage du noyau }
Procedure NeBoot;
Var I : LongInt;
Begin
  NeGateCode := 0; NeGateSel := 0; NeEnterCode := 0; NeImpN := 0; NeApi := -2;
  For I := 0 To MaxProcs - 1 Do NeIs[I] := False;
End;

Procedure NeInit;
Var A, I, T : LongInt;
Begin
  If NeGateCode <> 0 Then Exit;
  NeApi := -2;
  NeImpN := 0;
  For I := 0 To 2047 Do NeSelPid[I] := 0;
  For I := 0 To NeMaxTh - 1 Do NeThUsed[I] := False;
  A := KAlloc(128);
  If A = 0 Then Exit;
  A := (A + 15) And Not 15;
  NeGateCode := A;
  { push ds ; push es ; pushad ; mov ax,10h ; mov ds,ax ; mov es,ax ;
    push esp ; call NeDispatch ; add esp,4 ; popad ; pop es ; pop ds ;
    retf }
  Mem[0:A] := $1E; Mem[0:A + 1] := $06; Mem[0:A + 2] := $60;
  Mem[0:A + 3] := $66; Mem[0:A + 4] := $B8; MemW[0:A + 5] := SelData;
  Mem[0:A + 7] := $8E; Mem[0:A + 8] := $D8;
  Mem[0:A + 9] := $8E; Mem[0:A + 10] := $C0;
  Mem[0:A + 11] := $54;
  T := LongInt(@NeDispatch);
  Mem[0:A + 12] := $E8; MemL[0:A + 13] := T - (A + 17);
  Mem[0:A + 17] := $83; Mem[0:A + 18] := $C4; Mem[0:A + 19] := 4;
  Mem[0:A + 20] := $61; Mem[0:A + 21] := $07; Mem[0:A + 22] := $1F;
  Mem[0:A + 23] := $CB;
  { entree a l'anneau 3 (NeFrame : eip, cs, eflags, esp, ss, ax, bx, cx,
    ds, es) : mov esi,NeFrame ; push [esi+16] ; push [esi+12] ;
    push [esi+8] ; push [esi+4] ; push [esi] ; mov ebx,[esi+24] ;
    mov ecx,[esi+28] ; mov edx,[esi+20] ; mov edi,[esi+36] ;
    mov eax,[esi+32] ; xor esi,esi ; xor ebp,ebp ; mov ds,ax ; mov es,di ;
    xor eax,eax ; mov fs,ax ; mov gs,ax ; mov eax,edx ; xor edx,edx ;
    xor edi,edi ; iretd }
  A := A + 32;
  NeEnterCode := A;
  Mem[0:A] := $BE; MemL[0:A + 1] := LongInt(@NeFrame);
  Mem[0:A + 5] := $FF; Mem[0:A + 6] := $76; Mem[0:A + 7] := 16;
  Mem[0:A + 8] := $FF; Mem[0:A + 9] := $76; Mem[0:A + 10] := 12;
  Mem[0:A + 11] := $FF; Mem[0:A + 12] := $76; Mem[0:A + 13] := 8;
  Mem[0:A + 14] := $FF; Mem[0:A + 15] := $76; Mem[0:A + 16] := 4;
  Mem[0:A + 17] := $FF; Mem[0:A + 18] := $36;
  Mem[0:A + 19] := $8B; Mem[0:A + 20] := $5E; Mem[0:A + 21] := 24;
  Mem[0:A + 22] := $8B; Mem[0:A + 23] := $4E; Mem[0:A + 24] := 28;
  Mem[0:A + 25] := $8B; Mem[0:A + 26] := $56; Mem[0:A + 27] := 20;
  Mem[0:A + 28] := $8B; Mem[0:A + 29] := $7E; Mem[0:A + 30] := 36;
  Mem[0:A + 31] := $8B; Mem[0:A + 32] := $46; Mem[0:A + 33] := 32;
  Mem[0:A + 34] := $31; Mem[0:A + 35] := $F6;
  Mem[0:A + 36] := $31; Mem[0:A + 37] := $ED;
  Mem[0:A + 38] := $8E; Mem[0:A + 39] := $D8;
  Mem[0:A + 40] := $8E; Mem[0:A + 41] := $C7;
  Mem[0:A + 42] := $31; Mem[0:A + 43] := $C0;
  Mem[0:A + 44] := $8E; Mem[0:A + 45] := $E0;
  Mem[0:A + 46] := $8E; Mem[0:A + 47] := $E8;
  Mem[0:A + 48] := $89; Mem[0:A + 49] := $D0;
  Mem[0:A + 50] := $31; Mem[0:A + 51] := $D2;
  Mem[0:A + 52] := $31; Mem[0:A + 53] := $FF;
  Mem[0:A + 54] := $CF;
  { porte d'appel 32 bits (anneau 3 -> anneau 0) dans la LDT }
  NeGateSel := SelAlloc(1);
  If NeGateSel <> 0 Then
  Begin
    I := (NeGateSel Shr 3) And $1FFF;
    Ldt[I * 2] := (NeGateCode And $FFFF) Or (SelCode Shl 16);
    Ldt[I * 2 + 1] := (NeGateCode And LongInt($FFFF0000)) Or $EC00;
  End;
End;

{ selecteur de la LDT pour Lin (deplacement dans la fenetre), anneau 3 }
Function NeSel(Pid, Lin, Size, Acc : LongInt) : LongInt;
Var S : LongInt;
Begin
  NeSel := 0;
  S := SelAlloc(1);
  If S = 0 Then Exit;
  If Size <= 0 Then Size := 1;
  DescSet((S Shr 3) And $1FFF, ProcWinBase + Lin, Size - 1, Acc);
  NeSelPid[(S Shr 3) And $1FFF] := Pid + 1;
  NeSel := S;
End;

{ bloc de la fenetre du processus (aligne sur 16 octets) ; -1 si plein }
Function NeAlloc(Pid, Size : LongInt) : LongInt;
Var A : LongInt;
Begin
  NeAlloc := -1;
  A := (NeHeap[Pid] + 15) And Not 15;
  If A + Size > NeHeapEnd[Pid] Then Exit;
  NeHeap[Pid] := A + Size;
  FillMem(Procs[Pid].PhysBase + A, Size, 0);
  NeAlloc := A;
End;

{ selecteur 16:16 -> adresse lineaire (0 pour un pointeur nul) }
Function NeFlat(Sel, Ofs : LongInt) : LongInt;
Begin
  NeFlat := 0;
  If (Sel And $FFF8) = 0 Then Exit;
  NeFlat := SelBase(Sel) + (Ofs And $FFFF);
End;

{ Fin d'un processus 16 bits : ses selecteurs sont rendus }
Procedure NeKill(Pid : LongInt);
Var I : LongInt;
Begin
  W16Kill(Pid);
  If NeGateCode = 0 Then Exit;
  If (Pid < 0) Or (Pid >= MaxProcs) Or Not NeIs[Pid] Then Exit;
  NeIs[Pid] := False;
  For I := 1 To 2047 Do
    If NeSelPid[I] = Pid + 1 Then
    Begin
      NeSelPid[I] := 0;
      SelFree((I Shl 3) Or 7, 1);
    End;
End;

{ API16.DLL : fonction d'un module (code) et d'un ordinal }
Function NeApiFn(Code, Ord : LongInt; Var Args : LongInt) : LongInt;
Var F, R : LongInt; Nm : String;
Begin
  NeApiFn := 0;
  Args := -1;
  If NeApi = -2 Then
  Begin
    NeApi := LoadModule('API16');
    NeArgsFn := 0;
    If NeApi >= 0 Then NeArgsFn := ModuleExport(NeApi, 'API16ARGS', 0);
  End;
  If (NeApi < 0) Or (NeArgsFn = 0) Then Exit;
  F := NeArgsFn;
  R := -1;
  asm
    mov eax,Ord
    push eax
    mov eax,Code
    push eax
    mov eax,F
    call eax
    add esp,8
    mov R,eax
  end;
  Args := R;
  If R < 0 Then Exit;
  Nm := 'F' + IntStr(Code) + '_' + IntStr(Ord);
  NeApiFn := ModuleExport(NeApi, Nm, 0);
End;

{ indice de la souche d'une importation (module, ordinal) }
Function NeImport(Mn : String; Ord : LongInt) : LongInt;
Var I, C, A, F : LongInt;
Begin
  C := NeModCode(Mn);
  For I := 0 To NeImpN - 1 Do
    If (NeImpMod[I] = C) And (NeImpOrd[I] = Ord) Then
    Begin
      NeImport := I;
      Exit;
    End;
  NeImport := -1;
  If NeImpN >= NeMaxImp Then Exit;
  I := NeImpN;
  Inc(NeImpN);
  NeImpMod[I] := C; NeImpOrd[I] := Ord;
  F := 0; A := -1;
  { faites par le noyau : DosExit, segments, fils }
  If (C = 1) And (Ord = 5) Then A := 4
  Else If (C = 1) And (Ord = 34) Then A := 8
  Else If (C = 1) And (Ord = 38) Then A := 4
  Else If (C = 1) And (Ord = 39) Then A := 2
  Else If (C = 1) And (Ord = 145) Then A := 12
  Else If C <> 0 Then F := NeApiFn(C, Ord, A);
  If A < 0 Then
  Begin
    KLog('NE : fonction absente ' + Mn + '.' + IntStr(Ord));
    A := 0;
  End;
  NeImpFn[I] := F;
  NeImpArgs[I] := A;
  NeImport := I;
End;

{ ------------------------------------------------------------------ }
{ Appels des programmes 16 bits                                       }
{ ------------------------------------------------------------------ }

Procedure NeThreadStart; Forward;

{ DosCreateThread(pfn, ptid, pstack) }
Function NeCreateThread(A : LongInt) : LongInt;
Var I, Stk, T, P, Tid : LongInt;
Begin
  NeCreateThread := 8;
  P := CurProc;
  I := 0;
  While (I < NeMaxTh) And NeThUsed[I] Do Inc(I);
  If I >= NeMaxTh Then Exit;
  Stk := PAlloc(8192);
  If Stk = 0 Then Exit;
  NeThUsed[I] := True;
  NeThIp[I] := MemW[0:A + 8]; NeThCs[I] := MemW[0:A + 10];
  NeThSp[I] := MemW[0:A]; NeThSs[I] := MemW[0:A + 2];
  { DS et ES du fil createur (comme OS/2 1.x) }
  NeThDs[I] := MemL[0:NeCurF + 36] And $FFFF;
  NeThEs[I] := MemL[0:NeCurF + 32] And $FFFF;
  NeThStk[I] := Stk;
  Tid := Procs[P].NextTid;
  Inc(Procs[P].NextTid);
  T := NewTask(P, LongInt(@NeThreadStart), I, Stk + 8192 - 16, Stk, Tid);
  If T < 0 Then
  Begin
    NeThUsed[I] := False;
    PFree(Stk);
    Exit;
  End;
  If NeFlat(MemW[0:A + 6], MemW[0:A + 4]) <> 0 Then
    MemW[0:NeFlat(MemW[0:A + 6], MemW[0:A + 4])] := Tid;
  NeCreateThread := 0;
End;

{ DosAllocSeg(cb, psel, flags) }
Function NeAllocSeg(A : LongInt) : LongInt;
Var Sz, L, S, P : LongInt;
Begin
  NeAllocSeg := 8;
  P := CurProc;
  Sz := MemW[0:A + 6];
  If Sz = 0 Then Sz := 65536;
  L := NeAlloc(P, Sz);
  If L < 0 Then Exit;
  S := NeSel(P, L, Sz, $F2);
  If S = 0 Then Exit;
  If NeFlat(MemW[0:A + 4], MemW[0:A + 2]) <> 0 Then
    MemW[0:NeFlat(MemW[0:A + 4], MemW[0:A + 2])] := S;
  NeAllocSeg := 0;
End;

{ DosReallocSeg(cb, sel) : nouveau bloc si le segment grandit }
Function NeReallocSeg(A : LongInt) : LongInt;
Var Sz, Sel, Old, OldSz, L, I : LongInt;
Begin
  NeReallocSeg := 0;
  Sz := MemW[0:A + 2];
  If Sz = 0 Then Sz := 65536;
  Sel := MemW[0:A];
  If Not SelValid(Sel) Then
  Begin
    NeReallocSeg := 5;
    Exit;
  End;
  I := (Sel Shr 3) And $1FFF;
  Old := SelBase(Sel);
  OldSz := SelLimit(Sel) + 1;
  If Sz > OldSz Then
  Begin
    L := NeAlloc(CurProc, Sz);
    If L < 0 Then
    Begin
      NeReallocSeg := 8;
      Exit;
    End;
    MoveMem(Old, ProcWinBase + L, OldSz);
    DescSet(I, ProcWinBase + L, Sz - 1, (Ldt[I * 2 + 1] Shr 8) And $FF);
  End
  Else
    DescSet(I, Old, Sz - 1, (Ldt[I * 2 + 1] Shr 8) And $FF);
End;

Function NeFreeSeg(A : LongInt) : LongInt;
Var Sel, I : LongInt;
Begin
  NeFreeSeg := 0;
  Sel := MemW[0:A];
  I := (Sel Shr 3) And $1FFF;
  If (I > 0) And (I < 2048) And (NeSelPid[I] = CurProc + 1) Then
  Begin
    NeSelPid[I] := 0;
    SelFree(Sel, 1);
  End
  Else NeFreeSeg := 5;
End;

{ Appel d'une fonction du systeme par un programme 16 bits : trame
  (pushad, es, ds, eip, cs, esp, ss de l'anneau 3) a [ebp+8] }
Procedure NeDispatch;
Var F, Idx, Args, Fn, R, Code : LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov F,eax
  end;
  Idx := MemL[0:F + 28] And $FFFF;
  NeCurF := F;
  { arguments : pile de l'anneau 3, apres l'adresse de retour FAR }
  Args := SelBase(MemL[0:F + 52]) + (MemL[0:F + 48] And $FFFF) + 4;
  R := 1;
  If (Idx >= 0) And (Idx < NeImpN) Then
  Begin
    Code := NeImpMod[Idx] * 1000 + NeImpOrd[Idx];
    If Code = 1005 Then
    Begin
      { DosExit(action, code) }
      If MemW[0:Args + 2] = 1 Then KillCurrentProcess(MemW[0:Args])
      Else EndThread(MemW[0:Args]);
    End
    Else If Code = 1034 Then R := NeAllocSeg(Args)
    Else If Code = 1038 Then R := NeReallocSeg(Args)
    Else If Code = 1039 Then R := NeFreeSeg(Args)
    Else If Code = 1145 Then R := NeCreateThread(Args)
    Else
    Begin
      Fn := NeImpFn[Idx];
      If Fn <> 0 Then
      Begin
        asm
          mov eax,Args
          push eax
          mov eax,Fn
          call eax
          add esp,4
          mov R,eax
        end;
      End
      Else KLog('NE : appel d''une fonction absente (module ' + IntStr(NeImpMod[Idx]) +
                ', ordinal ' + IntStr(NeImpOrd[Idx]) + ')');
    End;
  End;
  MemL[0:F + 28] := (MemL[0:F + 28] And LongInt($FFFF0000)) Or (R And $FFFF);
End;

{ Entree a l'anneau 3 (sans retour) }
Procedure NeEnter(Cs, Ip, Ss, Sp, Ds, Es, Ax, Bx, Cx, Esp0 : LongInt);
Var S : LongInt;
Begin
  { trame globale : pas de changement de tache jusqu'a IRETD }
  asm
    cli
  end;
  TkEsp0[CurTask] := Esp0;
  Tss[1] := Esp0;
  NeFrame[0] := Ip; NeFrame[1] := Cs; NeFrame[2] := $202;
  NeFrame[3] := Sp; NeFrame[4] := Ss;
  NeFrame[5] := Ax; NeFrame[6] := Bx; NeFrame[7] := Cx;
  NeFrame[8] := Ds; NeFrame[9] := Es;
  S := NeEnterCode;
  asm
    cli
    mov eax,S
    jmp eax
  end;
End;

Procedure NeThreadStart;
Var I, P, Cs, Ip, Ss, Sp, Ds, Es, Stk : LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov I,eax
  end;
  P := I;
  asm
    cli
  end;
  Cs := NeThCs[P]; Ip := NeThIp[P]; Ss := NeThSs[P]; Sp := NeThSp[P];
  Ds := NeThDs[P]; Es := NeThEs[P]; Stk := NeThStk[P];
  NeThUsed[P] := False;
  NeEnter(Cs, Ip, Ss, Sp, Ds, Es, 0, 0, 0, Stk + 8192 - 16);
End;

Procedure NeStart;
Var P : LongInt;
Begin
  P := CurProc;
  KLog('NE : demarrage de ' + Procs[P].Path + ' en ' + HexStr(NeCs[P], 4) + ':' + HexStr(NeIp[P], 4));
  NeEnter(NeCs[P], NeIp[P], NeSs[P], NeSp[P], NeDs[P], 0, NeEnv[P], NeCmd[P], NeDsz[P],
          ProcStack[P] + 12);
End;

{ ------------------------------------------------------------------ }
{ Chargement                                                         }
{ ------------------------------------------------------------------ }

Function NeStrAt(A : LongInt) : String;
Var S : String; I, N : LongInt;
Begin
  S := '';
  N := Mem[0:A];
  For I := 1 To N Do S := S + Chr(Mem[0:A + I]);
  NeStrAt := S;
End;

Function NeIsOs2(Buf, Size : LongInt) : LongInt;
Var H, N, I : LongInt; M : String;
Begin
  NeIsOs2 := 0;
  If (Size < 64) Or (MemW[0:Buf] <> $5A4D) Then Exit;
  H := MemL[0:Buf + $3C];
  If (H < 64) Or (H + 64 > Size) Then Exit;
  If (Mem[0:Buf + H] = Ord('N')) And (Mem[0:Buf + H + 1] = Ord('E')) And
     (Mem[0:Buf + H + $36] = 1) Then
  Begin
    { les programmes en mode protege de Borland Pascal (RTM, DPMI 16 bits)
      sont marques OS/2 mais importent RTM ou KERNEL : programmes DOS }
    N := MemW[0:Buf + H + $1E];
    For I := 0 To N - 1 Do
    Begin
      M := NeStrAt(Buf + H + MemW[0:Buf + H + $2A] + MemW[0:Buf + H + MemW[0:Buf + H + $28] + I * 2]);
      If (UpStr(M) = 'RTM') Or (UpStr(M) = 'KERNEL') Then Exit;
    End;
    NeIsOs2 := H;
  End;
End;

{ deplacement d'un point d'entree (ordinal) : segment et deplacement }
Function NeEntry(Ord : LongInt; Var Seg, Ofs : LongInt) : Boolean;
Var P, N, T, K, E : LongInt;
Begin
  NeEntry := False;
  P := NeB + NeH + NeHdrW($04);
  E := 1;
  While True Do
  Begin
    N := Mem[0:P];
    If N = 0 Then Exit;
    T := Mem[0:P + 1];
    P := P + 2;
    If T = 0 Then E := E + N
    Else
    Begin
      For K := 0 To N - 1 Do
      Begin
        If E = Ord Then
        Begin
          If T = $FF Then
          Begin
            Seg := Mem[0:P + 3]; Ofs := MemW[0:P + 4];
          End
          Else
          Begin
            Seg := T; Ofs := MemW[0:P + 1];
          End;
          NeEntry := True;
          Exit;
        End;
        Inc(E);
        If T = $FF Then P := P + 6 Else P := P + 3;
      End;
    End;
  End;
End;


{ Corrections d'un segment (I = 0..) ; Thunk : deplacement de la zone des
  souches dans la fenetre, Pid }
Function NeFixSeg(I, Pid, ThunkLin, ThunkSel : LongInt) : Boolean;
Var Fo, Fl, Lng, R, N, K, St, Ft, So, A1, A2, Sel, Ofs, Idx, Dst, Nx, Guard : LongInt;
    Mn : String; Abs16, Skip : Boolean;
Begin
  NeFixSeg := True;
  Fo := MemW[0:NeB + NeH + NeHdrW($22) + I * 8];
  Lng := MemW[0:NeB + NeH + NeHdrW($22) + I * 8 + 2];
  Fl := MemW[0:NeB + NeH + NeHdrW($22) + I * 8 + 4];
  If ((Fl And $100) = 0) Or (Fo = 0) Then Exit;
  If Lng = 0 Then Lng := 65536;
  R := NeB + (Fo Shl NeAlign) + Lng;
  N := MemW[0:R];
  Dst := Procs[Pid].PhysBase + NeSegLin[I];
  For K := 0 To N - 1 Do
  Begin
    St := Mem[0:R + 2 + K * 8];
    Ft := Mem[0:R + 3 + K * 8];
    So := MemW[0:R + 4 + K * 8];
    A1 := MemW[0:R + 6 + K * 8];
    A2 := MemW[0:R + 8 + K * 8];
    Sel := 0; Ofs := 0; Abs16 := False; Skip := False;
    Case Ft And 3 Of
      0 : Begin
            If A1 = $FF Then
            Begin
              If Not NeEntry(A2, A1, Ofs) Then A1 := 0;
            End
            Else Ofs := A2;
            If (A1 >= 1) And (A1 <= NeNSeg) Then Sel := NeSegSel[A1 - 1];
          End;
      1, 2 :
          Begin
            If (A1 >= 1) And (A1 <= NeNMod) Then Mn := NeModName[A1 - 1] Else Mn := '?';
            If (Ft And 3) = 2 Then
            Begin
              { importation par nom : seuls les ordinaux sont connus }
              KLog('NE : importation par nom ' + Mn + '.' + NeStrAt(NeB + NeH + NeHdrW($2A) + A2));
              Idx := NeImport(Mn, 0);
            End
            Else If (UpStr(Mn) = 'DOSCALLS') And ((A2 = 135) Or (A2 = 136)) Then
            Begin
              { DOSHUGESHIFT, DOSHUGEINCR : constantes }
              Abs16 := True;
              If A2 = 135 Then Ofs := 3 Else Ofs := 8;
              Idx := -1;
            End
            Else Idx := NeImport(Mn, A2);
            If Idx >= 0 Then
            Begin
              Sel := ThunkSel; Ofs := Idx * 12;
            End;
          End;
      3 : Skip := True;    { corrections du coprocesseur }
    End;
    If Abs16 Then Sel := Ofs;
    { chaine des corrections (non additives) }
    Guard := 0;
    If Skip Then Guard := 4096;
    While (So < 65536) And (Guard < 4096) Do
    Begin
      Inc(Guard);
      Nx := MemW[0:Dst + So];
      Case St Of
        0 : If (Ft And 4) <> 0 Then Mem[0:Dst + So] := (Mem[0:Dst + So] + Ofs) And $FF
            Else Mem[0:Dst + So] := Ofs And $FF;
        2 : If (Ft And 4) <> 0 Then MemW[0:Dst + So] := (MemW[0:Dst + So] + Sel) And $FFFF
            Else MemW[0:Dst + So] := Sel;
        3 : If (Ft And 4) <> 0 Then
            Begin
              MemW[0:Dst + So] := (MemW[0:Dst + So] + Ofs) And $FFFF;
              MemW[0:Dst + So + 2] := Sel;
            End
            Else
            Begin
              MemW[0:Dst + So] := Ofs;
              MemW[0:Dst + So + 2] := Sel;
            End;
        5 : If Abs16 Then MemW[0:Dst + So] := Sel
            Else If (Ft And 4) <> 0 Then MemW[0:Dst + So] := (MemW[0:Dst + So] + Ofs) And $FFFF
            Else MemW[0:Dst + So] := Ofs;
        11 : Begin
               MemL[0:Dst + So] := Ofs;
               MemW[0:Dst + So + 4] := Sel;
             End;
        13 : MemL[0:Dst + So] := Ofs;
      Else
        NeErr := 'correction de type ' + IntStr(St) + ' non prise en charge';
        NeFixSeg := False;
        Exit;
      End;
      If ((Ft And 4) <> 0) Or (Nx = $FFFF) Or (St = 11) Or (St = 13) Then Break;
      So := Nx;
    End;
  End;
End;

{ segment itere : enregistrements (repetitions, longueur, donnees) }
Procedure NeIter(Src, N, Dst, Max : LongInt);
Var P, Q, Cnt, Ln, K : LongInt;
Begin
  P := 0; Q := 0;
  While P + 4 <= N Do
  Begin
    Cnt := MemW[0:Src + P];
    Ln := MemW[0:Src + P + 2];
    P := P + 4;
    If P + Ln > N Then Exit;
    For K := 1 To Cnt Do
    Begin
      If Q + Ln > Max Then Exit;
      MoveMem(Src + P, Dst + Q, Ln);
      Q := Q + Ln;
    End;
    P := P + Ln;
  End;
End;

Function NeLoadExe(Path, CmdLine : String; Buf, Size : LongInt) : LongInt;
Var Pid, I, K, Phys, Fo, Lng, Fl, Ma, Sz, Lin, Ds, Auto, Heap, Stk, E, Cm,
    ThLin, ThSel, Ss, Sp, J, Ac : LongInt; Args : String;
Begin
  NeLoadExe := -1;
  LastError := ErrBadFormat;
  NeInit;
  If NeGateSel = 0 Then Exit;
  NeB := Buf;
  NeH := NeIsOs2(Buf, Size);
  If NeH = 0 Then Exit;
  If (NeHdrW($0C) And $8000) <> 0 Then Exit;       { DLL }
  NeAlign := NeHdrW($32);
  If NeAlign = 0 Then NeAlign := 9;
  NeNSeg := NeHdrW($1C);
  NeNMod := NeHdrW($1E);
  If (NeNSeg <= 0) Or (NeNSeg > 254) Or (NeNMod > 63) Then Exit;
  For I := 0 To NeNMod - 1 Do
    NeModName[I] := NeStrAt(NeB + NeH + NeHdrW($2A) + MemW[0:NeB + NeH + NeHdrW($28) + I * 2]);
  Pid := -1;
  For I := MaxProcs - 1 DownTo 0 Do
    If Not Procs[I].Used Then Pid := I;
  If Pid < 0 Then
  Begin
    LastError := 164;
    Exit;
  End;
  Phys := PAlloc(ProcWinSize);
  If Phys = 0 Then
  Begin
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  FillMem(Phys, ProcWinSize, 0);
  Procs[Pid].Used := True;
  Procs[Pid].Running := False;
  Procs[Pid].MemLive := True;
  Procs[Pid].PhysBase := Phys;
  Procs[Pid].PhysSize := ProcWinSize;
  NeIs[Pid] := True;
  NeHeap[Pid] := 4096;                     { page 0 : environnement }
  NeHeapEnd[Pid] := ProcWinSize - 65536;   { haut : pile de l'anneau 0 }
  Auto := NeHdrW($0E);
  Heap := NeHdrW($10);
  Stk := NeHdrW($12);
  { segments }
  For I := 0 To NeNSeg - 1 Do
  Begin
    Fo := MemW[0:NeB + NeH + NeHdrW($22) + I * 8];
    Lng := MemW[0:NeB + NeH + NeHdrW($22) + I * 8 + 2];
    Fl := MemW[0:NeB + NeH + NeHdrW($22) + I * 8 + 4];
    Ma := MemW[0:NeB + NeH + NeHdrW($22) + I * 8 + 6];
    If (Lng = 0) And (Fo <> 0) Then Lng := 65536;
    If Ma = 0 Then Ma := 65536;
    If Ma < Lng Then Ma := Lng;
    Sz := Ma;
    If I + 1 = Auto Then
    Begin
      Sz := Ma + Heap + Stk;
      If Sz > 65536 Then Sz := 65536;
    End;
    Lin := NeAlloc(Pid, Sz);
    If Lin < 0 Then
    Begin
      NeErr := 'memoire insuffisante';
      NeKill(Pid);
      Procs[Pid].Used := False;
      PFree(Phys);
      LastError := ErrNotEnoughMem;
      Exit;
    End;
    If (Fo <> 0) And ((Fo Shl NeAlign) + Lng <= Size) Then
    Begin
      If (Fl And 8) <> 0 Then NeIter(NeB + (Fo Shl NeAlign), Lng, Phys + Lin, Sz)
      Else MoveMem(NeB + (Fo Shl NeAlign), Phys + Lin, Lng);
    End;
    If (Fl And 1) = 0 Then Ac := $FA Else Ac := $F2;
    NeSegLin[I] := Lin;
    NeSegSize[I] := Sz;
    NeSegSel[I] := NeSel(Pid, Lin, Sz, Ac);
  End;
  { souches des importations : 12 octets par fonction connue du systeme
    (toutes les importations, pour des indices globaux) }
  ThLin := NeAlloc(Pid, NeMaxImp * 12);
  ThSel := NeSel(Pid, ThLin, NeMaxImp * 12, $FA);
  NeErr := '';
  For I := 0 To NeNSeg - 1 Do
    If Not NeFixSeg(I, Pid, ThLin, ThSel) Then
    Begin
      ConPutLn('SYS0191: ' + Path + ' : ' + NeErr + '.');
      NeKill(Pid);
      Procs[Pid].Used := False;
      PFree(Phys);
      Exit;
    End;
  For J := 0 To NeImpN - 1 Do
  Begin
    E := Phys + ThLin + J * 12;
    Mem[0:E] := $B8; MemW[0:E + 1] := J;
    Mem[0:E + 3] := $9A; MemW[0:E + 4] := 0; MemW[0:E + 6] := NeGateSel;
    Mem[0:E + 8] := $CA; MemW[0:E + 9] := NeImpArgs[J];
  End;
  { environnement (page 0) : NOM=VALEUR#0...#0, programme#0 arguments#0#0 }
  K := EnvSize;
  If K > 2048 Then K := 2048;
  MoveMem(LongInt(@EnvBlock), Phys, K);
  Mem[0:Phys + K] := 0; Mem[0:Phys + K + 1] := 0;
  Cm := K + 2;
  PutPStr(Phys + Cm, Path, 256);
  I := Cm + Length(Path) + 1;
  Args := Trim(CmdLine);
  If (Length(Args) > 0) And (Args[1] = '"') Then
  Begin
    Args := Copy(Args, 2, 255);
    K := Pos('"', Args);
    If K > 0 Then Args := Copy(Args, K + 1, 255) Else Args := '';
  End
  Else
  Begin
    K := Pos(' ', Args);
    If K > 0 Then Args := Copy(Args, K, 255) Else Args := '';
  End;
  Args := Trim(Args);
  PutPStr(Phys + I, Args, 256);
  Mem[0:Phys + I + Length(Args) + 1] := 0;
  NeEnv[Pid] := NeSel(Pid, 0, 4096, $F2);
  NeCmd[Pid] := Cm;
  { registres de depart }
  I := NeHdrW($16);
  If (I >= 1) And (I <= NeNSeg) Then NeCs[Pid] := NeSegSel[I - 1] Else NeCs[Pid] := 0;
  NeIp[Pid] := NeHdrW($14);
  I := NeHdrW($1A);
  Sp := NeHdrW($18);
  If (I >= 1) And (I <= NeNSeg) Then
  Begin
    Ss := NeSegSel[I - 1];
    If Sp = 0 Then Sp := NeSegSize[I - 1] And $FFFE;
    If Sp = 0 Then Sp := $FFFE;
  End
  Else Ss := 0;
  NeSs[Pid] := Ss; NeSp[Pid] := Sp;
  If (Auto >= 1) And (Auto <= NeNSeg) Then
  Begin
    NeDs[Pid] := NeSegSel[Auto - 1];
    NeDsz[Pid] := NeSegSize[Auto - 1];
  End
  Else
  Begin
    NeDs[Pid] := 0; NeDsz[Pid] := 0;
  End;
  If (NeCs[Pid] = 0) Or (Ss = 0) Then
  Begin
    ConPutLn('SYS0191: ' + Path + ' : point d''entree ou pile absents.');
    NeKill(Pid);
    Procs[Pid].Used := False;
    PFree(Phys);
    Exit;
  End;
  { processus }
  Procs[Pid].Parent := CurProc;
  Procs[Pid].ImageSize := NeHeap[Pid];
  Procs[Pid].ImgBase := 0;
  Procs[Pid].PtAlloc := PtNew;
  Procs[Pid].PageTable := BuildPageTableAt(Procs[Pid].PtAlloc, Phys, ProcWinSize);
  If Procs[Pid].PageTable = 0 Then
  Begin
    ConPutLn('SYS0008: memoire insuffisante pour la table des pages de ' + Path + '.');
    NeKill(Pid);
    Procs[Pid].Used := False;
    PFree(Phys);
    LastError := ErrNotEnoughMem;
    Exit;
  End;
  For I := 0 To 1023 Do
    MemL[0:Procs[Pid].PageTable + I * 4] := MemL[0:Procs[Pid].PageTable + I * 4] Or 4;
  Procs[Pid].ExitCode := 259;
  Procs[Pid].Filter := 0;
  Procs[Pid].CmdLine := CmdLine;
  Procs[Pid].CmdBuf := KAlloc(Length(CmdLine) + 1);
  If Procs[Pid].CmdBuf <> 0 Then PutPStr(Procs[Pid].CmdBuf, CmdLine, 256);
  Procs[Pid].Name := BaseName(Path);
  Procs[Pid].Path := Path;
  If NextSerial < 2 Then NextSerial := 2;
  Procs[Pid].Serial := NextSerial;
  Inc(NextSerial);
  Procs[Pid].StdOutH := 0;
  Procs[Pid].StdInH := 0;
  If CurProc >= 0 Then Procs[Pid].StdOutH := Procs[CurProc].StdOutH;
  If CurProc >= 0 Then Procs[Pid].StdInH := Procs[CurProc].StdInH;
  Procs[Pid].CurDir := CurDir;
  Procs[Pid].HandleOpen := False;
  Procs[Pid].NoPreempt := False;
  Procs[Pid].PrioCls := 2;
  Procs[Pid].NextTid := 2;
  Procs[Pid].Sess := 0;
  If CurProc >= 0 Then Procs[Pid].Sess := Procs[CurProc].Sess;
  If (NextSess >= 0) And SUsed[NextSess] Then
  Begin
    Procs[Pid].Sess := NextSess;
    SNew[NextSess] := False;
    NextSess := -1;
  End;
  Procs[Pid].ConSess := Procs[Pid].Sess;
  Procs[Pid].IsLx := False;
  ProcEntry[Pid] := LongInt(@NeStart);
  { pile de l'anneau 0 : le haut de la fenetre (adresse physique) }
  ProcStack[Pid] := Phys + ProcWinSize - 16;
  KLog('NE : ' + Path + ' charge (' + IntStr(NeNSeg) + ' segments, ' + IntStr(NeImpN) + ' fonctions du systeme connues).');
  LastError := 0;
  NeLoadExe := Pid;
End;
{ NE-FIN }

{ ==================================================================== }
{ Partie 13g - Hotes 16 bits (WIN-OS/2) : selecteurs, appels, fautes   }
{ ==================================================================== }

{ WIN-OS/2 (WINOS2.EXE) execute les programmes de Windows 3.x (NE,
  systeme cible 2) dans son propre processus : une session WIN-OS/2 est
  un processus, avec sa fenetre de memoire (00400000h-007FFFFFh) et ses
  selecteurs ; un programme Windows qui plante ne fait tomber que sa
  session. Le noyau ne fournit que le mecanisme (KrnTaskCtl 220 a 229) :

    220 : le processus devient un hote 16 bits ; P1 = fonction des
          appels d'API (Function(F) : LongInt, F = cadre de la porte),
          P2 = fonction des fautes (Function(T) : LongInt, T = adresse de
          trois mots : cadre, vecteur, code d'erreur ; 1 si la faute est
          traitee et l'execution reprend). Les pages de la fenetre du
          processus deviennent accessibles a l'anneau 3. Rend le
          selecteur de la porte des API (mot bas) et celui de la porte de
          retour des rappels (mot haut).
    221 : P1 selecteurs consecutifs de la LDT, au processus (0 : plus de
          selecteur) ; ils sont rendus a la fin du processus.
    222 : rendre P2 selecteurs a partir de P1.
    223 : descripteur du selecteur P1 : base P2 (adresse lineaire dans la
          fenetre du processus), limite et acces en P3 (acces Shl 24 Or
          limite ; acces d'un segment de l'anneau 3 : FAh code 16 bits,
          F2h donnees 16 bits, 92h/9Ah : non present (bit 7 a 0)).
    224 : appel de code 16 bits a l'anneau 3 : P1 = bloc (CS, IP, SS, SP,
          DS, ES, AX, BX, CX, DX, SI, DI, BP en mots de 32 bits, puis 6
          mots pour le noyau) ; le code revient par la porte de retour
          (souche CALL FAR porte:0 placee par l'hote comme adresse de
          retour) : les registres du bloc recoivent ceux du code 16 bits
          et la fonction rend DX:AX. Les appels s'imbriquent (rappels
          pendant un appel d'API).
    225 : P1 <> 0 : le fil courant execute du code 16 bits (ses fautes a
          l'anneau 3 vont a l'hote ; il est preemptible meme dans un
          programme de PM) ; 0 : plus de code 16 bits.
    226 : abandon : retour immediat de l'appel 224 du bloc P1 (un appel
          du fil courant), qui rend P2 ; les appels plus profonds sont
          oublies (fin d'une tache Windows, programme qui plante).
    227 : session commune : P1 = 1 le processus s'inscrit comme session
          commune ; 2 deposer la commande P2 (ASCIIZ, 255 car.) pour la
          session commune (1 : deposee, 0 : pas de session commune ou
          boite pleine) ; 3 l'hote retire la commande en attente dans P2
          (1 s'il y en avait une).

  Une porte d'appel de la LDT mene du code 16 bits a W16ApiC : la souche
  de chaque fonction importee (PUSH DWORD n ; CALL FAR porte:0 ; RETF
  taille) laisse son numero sur la pile 16 bits ; la porte le copie
  (un mot double) dans le cadre (apres CS) et le retire au retour (RETF
  4). Au retour, le bit 0 du mot ESP du cadre (non repris par POPAD)
  devient la retenue (CF), pour DOS3Call : aucune instruction de la
  souche ne la modifie ensuite. Les fautes du code 16 bits d'un fil marque (INT 21h,
  INT 2Fh, INT 31h, CLI... sont des fautes de protection a l'anneau 3)
  passent par des souches placees devant celles du noyau et de la
  machine DOS. }

Var
  W16Host    : Array[0..MaxProcs - 1] Of Boolean;
  W16Disp    : Array[0..MaxProcs - 1] Of LongInt;
  W16TrapFn  : Array[0..MaxProcs - 1] Of LongInt;
  W16Cur     : Array[0..MaxTasks - 1] Of LongInt;
  W16ApiGate, W16RetGate : LongInt;
  W16ApiCode, W16RetCode, W16EnterCode, W16LeaveCode : LongInt;
  W16TrapVec, W16TrapErr : LongInt;
  W16StubsOk : Boolean;
  W16ComSer  : LongInt;                     { session commune (numero de serie) }
  W16ComCmd  : String;
  W16ComPend : Boolean;

Procedure W16Put(Var A : LongInt; B : LongInt);
Begin
  Mem[0:A] := B And $FF;
  Inc(A);
End;

Procedure W16PutD(Var A : LongInt; D : LongInt);
Begin
  MemL[0:A] := D;
  A := A + 4;
End;

{ appel d'une fonction de l'hote (un argument) }
Function W16CallHost(Fn, Arg : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov eax,Arg
    push eax
    mov eax,Fn
    call eax
    add esp,4
    mov R,eax
  end;
  W16CallHost := R;
End;

{ appel d'API d'un programme 16 bits : cadre (pushad, es, ds, eip, cs,
  numero, esp, ss de l'anneau 3) }
Procedure W16ApiC;
Var F, P, R : LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov F,eax
  end;
  asm
    sti
  end;
  P := CurProc;
  R := 0;
  If (P >= 0) And W16Host[P] And (W16Disp[P] <> 0) Then R := W16CallHost(W16Disp[P], F)
  Else KillCurrentProcess(-1);
End;

{ retour d'un rappel 16 bits par la porte de retour }
Procedure W16RetC;
Var F, B, E, L : LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov F,eax
  end;
  B := W16Cur[CurTask];
  If B = 0 Then
  Begin
    KLog('WIN-OS/2 : retour de rappel sans appel en cours');
    KillCurrentProcess(-1);
  End;
  MemL[0:B + 24] := MemL[0:F + 28] And $FFFF;     { AX }
  MemL[0:B + 28] := MemL[0:F + 16] And $FFFF;     { BX }
  MemL[0:B + 32] := MemL[0:F + 24] And $FFFF;     { CX }
  MemL[0:B + 36] := MemL[0:F + 20] And $FFFF;     { DX }
  MemL[0:B + 40] := MemL[0:F + 4] And $FFFF;      { SI }
  MemL[0:B + 44] := MemL[0:F] And $FFFF;          { DI }
  MemL[0:B + 48] := MemL[0:F + 8] And $FFFF;      { BP }
  MemL[0:B + 16] := MemL[0:F + 36] And $FFFF;     { DS }
  MemL[0:B + 20] := MemL[0:F + 32] And $FFFF;     { ES }
  MemL[0:B + 12] := MemL[0:F + 48] And $FFFF;     { SP }
  MemL[0:B + 8] := MemL[0:F + 52] And $FFFF;      { SS }
  MemL[0:B + 68] := (MemL[0:B + 24] And $FFFF) Or ((MemL[0:B + 36] And $FFFF) Shl 16);
  asm
    cli
  end;
  W16Cur[CurTask] := MemL[0:B + 64];
  E := MemL[0:B + 60];
  TkEsp0[CurTask] := E;
  If E <> 0 Then Tss[1] := E;
  L := W16LeaveCode;
  asm
    mov eax,B
    mov ecx,L
    jmp ecx
  end;
End;

{ faute a l'anneau 3 d'un fil marque : cadre (pushad, es, ds, eip, cs,
  eflags, esp, ss) }
Procedure W16TrapC;
Var F, V, E, P, R, K : LongInt; T : Array[0..2] Of LongInt;
Begin
  asm
    mov eax,[ebp+8]
    mov F,eax
  end;
  V := W16TrapVec; E := W16TrapErr;
  asm
    sti
  end;
  P := CurProc;
  R := 0;
  If (P >= 0) And W16Host[P] And (W16TrapFn[P] <> 0) Then
  Begin
    T[0] := F; T[1] := V; T[2] := E;
    R := W16CallHost(W16TrapFn[P], LongInt(@T));
  End;
  If R = 0 Then
  Begin
    If P >= 0 Then
    Begin
      Inc(TrapSeq);
      TrapProc := P;
      If V <= 19 Then K := V Else K := 19;
      TrapMsg := 'SYS3175 : ' + Procs[P].Name + ' (WIN-OS/2) a provoque une exception et a ete arrete. TRAP ' +
                 HexStr(V, 4) + ' (' + ExcNames[K] + ')  CS:IP=' + HexStr(MemL[0:F + 44], 4) + ':' +
                 HexStr(MemL[0:F + 40], 4);
      KLog(TrapMsg);
    End;
    KillCurrentProcess(-1);
  End;
  asm
    cli
  end;
End;

{ Souches : entree a l'anneau 3, retour, portes, fautes }
Const
  W16StubMax = 4096;

Procedure W16BuildStubs;
Var A, B, I, V, Err, Orig, Common, J1, J2, J3, J4, OrigL : LongInt;
Begin
  If W16StubsOk Then Exit;
  { 4 Ko : les souches font environ 1100 octets (entree, retour, porte des
    API et 12 souches de fautes) ; un bloc de 1 Ko debordait sur l'en-tete
    du bloc suivant du tas du noyau, et le tas etait perdu (erreur 8 au
    chargement des programmes suivants) }
  B := KAlloc(W16StubMax + 16);
  If B = 0 Then Exit;
  B := (B + 15) And Not 15;
  { entree : [esp+4] = bloc }
  A := B;
  W16EnterCode := A;
  W16Put(A, $55); W16Put(A, $53); W16Put(A, $56); W16Put(A, $57);
  W16Put(A, $8B); W16Put(A, $74); W16Put(A, $24); W16Put(A, $14);   { mov esi,[esp+20] }
  W16Put(A, $FA);                                                   { cli }
  W16Put(A, $89); W16Put(A, $66); W16Put(A, 56);                    { mov [esi+56],esp }
  W16Put(A, $8D); W16Put(A, $44); W16Put(A, $24); W16Put(A, $F0);   { lea eax,[esp-16] }
  W16Put(A, $8B); W16Put(A, $15); W16PutD(A, LongInt(@CurTask));     { mov edx,[CurTask] }
  W16Put(A, $89); W16Put(A, $04); W16Put(A, $95); W16PutD(A, LongInt(@TkEsp0));  { mov [TkEsp0+edx*4],eax }
  W16Put(A, $A3); W16PutD(A, TssBase + 4);                          { mov [esp0],eax }
  W16Put(A, $31); W16Put(A, $C0);                                   { xor eax,eax }
  W16Put(A, $8E); W16Put(A, $E0); W16Put(A, $8E); W16Put(A, $E8);   { mov fs,ax ; mov gs,ax }
  W16Put(A, $FF); W16Put(A, $76); W16Put(A, 8);                     { push [esi+8] SS }
  W16Put(A, $FF); W16Put(A, $76); W16Put(A, 12);                    { push [esi+12] SP }
  W16Put(A, $68); W16PutD(A, $202);                                 { push 202h }
  W16Put(A, $FF); W16Put(A, $36);                                   { push [esi] CS }
  W16Put(A, $FF); W16Put(A, $76); W16Put(A, 4);                     { push [esi+4] IP }
  W16Put(A, $8B); W16Put(A, $46); W16Put(A, 20);                    { mov eax,[esi+20] }
  W16Put(A, $8E); W16Put(A, $C0);                                   { mov es,ax }
  W16Put(A, $8B); W16Put(A, $5E); W16Put(A, 28);                    { mov ebx,[esi+28] }
  W16Put(A, $8B); W16Put(A, $4E); W16Put(A, 32);                    { mov ecx,[esi+32] }
  W16Put(A, $8B); W16Put(A, $56); W16Put(A, 36);                    { mov edx,[esi+36] }
  W16Put(A, $8B); W16Put(A, $7E); W16Put(A, 44);                    { mov edi,[esi+44] }
  W16Put(A, $8B); W16Put(A, $6E); W16Put(A, 48);                    { mov ebp,[esi+48] }
  W16Put(A, $FF); W16Put(A, $76); W16Put(A, 16);                    { push [esi+16] DS }
  W16Put(A, $FF); W16Put(A, $76); W16Put(A, 24);                    { push [esi+24] AX }
  W16Put(A, $8B); W16Put(A, $76); W16Put(A, 40);                    { mov esi,[esi+40] }
  W16Put(A, $58); W16Put(A, $1F);                                   { pop eax ; pop ds }
  W16Put(A, $CF);                                                   { iretd }
  { sortie : EAX = bloc }
  A := B + 128;
  W16LeaveCode := A;
  W16Put(A, $8B); W16Put(A, $60); W16Put(A, 56);                    { mov esp,[eax+56] }
  W16Put(A, $5F); W16Put(A, $5E); W16Put(A, $5B); W16Put(A, $5D);
  W16Put(A, $8B); W16Put(A, $40); W16Put(A, 68);                    { mov eax,[eax+68] }
  W16Put(A, $FB); W16Put(A, $C3);                                   { sti ; ret }
  { porte des API }
  A := B + 160;
  W16ApiCode := A;
  W16Put(A, $1E); W16Put(A, $06); W16Put(A, $60);
  W16Put(A, $66); W16Put(A, $B8); W16Put(A, SelData); W16Put(A, 0);
  W16Put(A, $8E); W16Put(A, $D8); W16Put(A, $8E); W16Put(A, $C0);
  W16Put(A, $FC); W16Put(A, $54);
  W16Put(A, $E8); W16PutD(A, LongInt(@W16ApiC) - (A + 4));
  W16Put(A, $83); W16Put(A, $C4); W16Put(A, 4);
  W16Put(A, $0F); W16Put(A, $BA); W16Put(A, $64); W16Put(A, $24); W16Put(A, 12); W16Put(A, 0);  { bt [esp+12],0 }
  W16Put(A, $61); W16Put(A, $07); W16Put(A, $1F);
  W16Put(A, $CA); W16Put(A, 4); W16Put(A, 0);                        { retf 4 (le numero) }
  { porte de retour des rappels }
  A := B + 224;
  W16RetCode := A;
  W16Put(A, $1E); W16Put(A, $06); W16Put(A, $60);
  W16Put(A, $66); W16Put(A, $B8); W16Put(A, SelData); W16Put(A, 0);
  W16Put(A, $8E); W16Put(A, $D8); W16Put(A, $8E); W16Put(A, $C0);
  W16Put(A, $FC); W16Put(A, $54);
  W16Put(A, $E8); W16PutD(A, LongInt(@W16RetC) - (A + 4));
  W16Put(A, $F4);                                                   { hlt (jamais atteint) }
  { partie commune des fautes }
  A := B + 288;
  Common := A;
  W16Put(A, $1E); W16Put(A, $06); W16Put(A, $60);
  W16Put(A, $66); W16Put(A, $B8); W16Put(A, SelData); W16Put(A, 0);
  W16Put(A, $8E); W16Put(A, $D8); W16Put(A, $8E); W16Put(A, $C0);
  W16Put(A, $FC); W16Put(A, $54);
  W16Put(A, $E8); W16PutD(A, LongInt(@W16TrapC) - (A + 4));
  W16Put(A, $83); W16Put(A, $C4); W16Put(A, 4);
  W16Put(A, $61); W16Put(A, $07); W16Put(A, $1F);
  W16Put(A, $CF);
  { une souche par vecteur, placee devant le gestionnaire en place }
  A := B + 352;
  For I := 0 To 11 Do
  Begin
    Case I Of
      0 : V := 0;  1 : V := 4;  2 : V := 5;  3 : V := 6;  4 : V := 7;
      5 : V := 10; 6 : V := 11; 7 : V := 12; 8 : V := 13; 9 : V := 14;
      10 : V := 16;
    Else
      V := 17;
    End;
    Err := Ord(V In [10..14, 17]);
    Orig := (LongInt(Idt[V].OfsHi) Shl 16) Or Idt[V].OfsLo;
    SetGate(V, A);
    W16Put(A, $F6); W16Put(A, $44); W16Put(A, $24); W16Put(A, 4 + 4 * Err); W16Put(A, 3);   { test cs,3 }
    W16Put(A, $74); J1 := A; W16Put(A, 0);                                                 { jz orig }
    W16Put(A, $F6); W16Put(A, $44); W16Put(A, $24); W16Put(A, 10 + 4 * Err); W16Put(A, 2);  { test VM }
    W16Put(A, $75); J2 := A; W16Put(A, 0);                                                 { jnz orig }
    W16Put(A, $50);                                                                         { push eax }
    W16Put(A, $36); W16Put(A, $A1); W16PutD(A, LongInt(@CurTask));                          { mov eax,ss:[CurTask] }
    W16Put(A, $36); W16Put(A, $80); W16Put(A, $B8); W16PutD(A, LongInt(@W16Tk)); W16Put(A, 0);  { cmp byte [W16Tk+eax],0 }
    W16Put(A, $58);                                                                         { pop eax }
    W16Put(A, $74); J3 := A; W16Put(A, 0);                                                 { je orig }
    If Err <> 0 Then
    Begin
      W16Put(A, $36); W16Put(A, $8F); W16Put(A, $05); W16PutD(A, LongInt(@W16TrapErr));
    End
    Else
    Begin
      W16Put(A, $36); W16Put(A, $C7); W16Put(A, $05); W16PutD(A, LongInt(@W16TrapErr)); W16PutD(A, 0);
    End;
    W16Put(A, $36); W16Put(A, $C7); W16Put(A, $05); W16PutD(A, LongInt(@W16TrapVec)); W16PutD(A, V);
    W16Put(A, $E9); W16PutD(A, Common - (A + 4));
    OrigL := A;
    Mem[0:J1] := (OrigL - (J1 + 1)) And $FF;
    Mem[0:J2] := (OrigL - (J2 + 1)) And $FF;
    Mem[0:J3] := (OrigL - (J3 + 1)) And $FF;
    W16Put(A, $E9); W16PutD(A, Orig - (A + 4));
    J4 := 0;
  End;
  If A - B > W16StubMax Then KLog('WIN-OS/2 : souches trop grandes (' + IntStr(A - B) + ' octets)');
  { portes d'appel 32 bits de l'anneau 3 dans la LDT }
  NeInit;
  W16ApiGate := SelAlloc(1);
  W16RetGate := SelAlloc(1);
  If (W16ApiGate = 0) Or (W16RetGate = 0) Then Exit;
  I := (W16ApiGate Shr 3) And $1FFF;
  Ldt[I * 2] := (W16ApiCode And $FFFF) Or (SelCode Shl 16);
  Ldt[I * 2 + 1] := (W16ApiCode And LongInt($FFFF0000)) Or $EC01;   { un mot double copie : le numero }
  I := (W16RetGate Shr 3) And $1FFF;
  Ldt[I * 2] := (W16RetCode And $FFFF) Or (SelCode Shl 16);
  Ldt[I * 2 + 1] := (W16RetCode And LongInt($FFFF0000)) Or $EC00;
  W16StubsOk := True;
  KLog('WIN-OS/2 : portes ' + HexStr(W16ApiGate, 4) + ' et ' + HexStr(W16RetGate, 4));
End;

{ appel de code 16 bits (bloc B) }
Function W16Call(B : LongInt) : LongInt;
Var C, R : LongInt;
Begin
  W16Call := 0;
  If Not W16StubsOk Then Exit;
  MemL[0:B + 64] := W16Cur[CurTask];
  MemL[0:B + 60] := TkEsp0[CurTask];
  MemL[0:B + 68] := 0;
  W16Cur[CurTask] := B;
  C := W16EnterCode;
  R := 0;
  asm
    mov eax,B
    push eax
    mov eax,C
    call eax
    add esp,4
    mov R,eax
  end;
  W16Call := R;
End;

{ abandon jusqu'au bloc B (sans retour) }
Procedure W16Unwind(B, Res : LongInt);
Var X, E, L : LongInt;
Begin
  X := W16Cur[CurTask];
  While (X <> 0) And (X <> B) Do X := MemL[0:X + 64];
  If X = 0 Then Exit;
  asm
    cli
  end;
  MemL[0:B + 68] := Res;
  W16Cur[CurTask] := MemL[0:B + 64];
  E := MemL[0:B + 60];
  TkEsp0[CurTask] := E;
  If E <> 0 Then Tss[1] := E;
  L := W16LeaveCode;
  asm
    mov eax,B
    mov ecx,L
    jmp ecx
  end;
End;

{ selecteur du processus courant }
Function W16Mine(S : LongInt) : Boolean;
Var I : LongInt;
Begin
  I := (S Shr 3) And $1FFF;
  W16Mine := ((S And 4) <> 0) And (I > 0) And (I < LdtMax) And LdtUsed[I] And
             (CurProc >= 0) And (NeSelPid[I] = CurProc + 1);
End;

{ fin d'un processus hote : ses selecteurs, ses fils }
Procedure W16Kill(Pid : LongInt);
Var I : LongInt;
Begin
  If (Pid < 0) Or (Pid >= MaxProcs) Or Not W16Host[Pid] Then Exit;
  W16Host[Pid] := False;
  W16Disp[Pid] := 0; W16TrapFn[Pid] := 0;
  If (W16ComSer <> 0) And (W16ComSer = Procs[Pid].Serial) Then
  Begin
    W16ComSer := 0; W16ComPend := False;
  End;
  For I := 1 To MaxTasks - 1 Do
    If TkProc[I] = Pid Then
    Begin
      W16Tk[I] := 0; W16Cur[I] := 0;
    End;
  For I := 1 To 2047 Do
    If NeSelPid[I] = Pid + 1 Then
    Begin
      NeSelPid[I] := 0;
      SelFree((I Shl 3) Or 7, 1);
    End;
End;

Function W16Ctl(Op, P1, P2, P3 : LongInt) : LongInt;
Var P, I, S, L, Acc : LongInt;
Begin
  W16Ctl := 0;
  P := CurProc;
  If P < 0 Then Exit;
  Case Op Of
    220 : Begin
            If Procs[P].PageTable = 0 Then Exit;
            W16BuildStubs;
            If Not W16StubsOk Then Exit;
            If Not W16Host[P] Then
              For I := 1 To 2047 Do
                If NeSelPid[I] = P + 1 Then NeSelPid[I] := 0;
            W16Host[P] := True;
            W16Disp[P] := P1; W16TrapFn[P] := P2;
            For I := 0 To 1023 Do
              MemL[0:Procs[P].PageTable + I * 4] := MemL[0:Procs[P].PageTable + I * 4] Or 4;
            FlushTlb;
            W16Ctl := (W16ApiGate And $FFFF) Or ((W16RetGate And $FFFF) Shl 16);
          End;
    221 : If W16Host[P] And (P1 >= 1) And (P1 <= 64) Then
          Begin
            S := SelAlloc(P1);
            If S <> 0 Then
            Begin
              For I := 0 To P1 - 1 Do NeSelPid[((S Shr 3) And $1FFF) + I] := P + 1;
              W16Ctl := S;
            End;
          End;
    222 : If W16Host[P] Then
            For I := 0 To P2 - 1 Do
              If W16Mine(P1 + I * 8) Then
              Begin
                NeSelPid[((P1 Shr 3) And $1FFF) + I] := 0;
                SelFree(P1 + I * 8, 1);
              End;
    223 : If W16Host[P] And W16Mine(P1) Then
          Begin
            Acc := (P3 Shr 24) And $FF;
            L := P3 And $FFFFFF;
            If ((Acc And $70) <> $70) Or (P2 < ProcWinBase) Or (P2 + L >= ProcWinBase + ProcWinSize) Then Exit;
            I := (P1 Shr 3) And $1FFF;
            DescSet(I, P2, L, Acc);
            W16Ctl := 1;
          End;
    224 : If W16Host[P] Then W16Ctl := W16Call(P1);
    225 : If W16Host[P] Then
          Begin
            If P1 <> 0 Then W16Tk[CurTask] := 1 Else W16Tk[CurTask] := 0;
            TkPreOk[CurTask] := P1 <> 0;
            W16Ctl := 1;
          End;
    226 : If W16Host[P] Then W16Unwind(P1, P2);
    227 : If W16Host[P] Or (P1 = 2) Then
            Case P1 Of
              1 : Begin
                    W16ComSer := Procs[P].Serial; W16ComPend := False;
                    W16Ctl := 1;
                  End;
              2 : If (W16ComSer <> 0) And (ProcBySerial(W16ComSer) >= 0) And Not W16ComPend And (P2 <> 0) Then
                  Begin
                    W16ComCmd := PStr(P2);
                    W16ComPend := True;
                    W16Ctl := 1;
                  End;
              3 : If W16ComPend And (W16ComSer = Procs[P].Serial) And (P2 <> 0) Then
                  Begin
                    PutPStr(P2, W16ComCmd, 256);
                    W16ComPend := False;
                    W16Ctl := 1;
                  End;
            End;
  End;
End;

{ programme de Windows 3.x (NE, systeme cible 2, ou cible inconnue qui
  importe KERNEL et USER) }
Function W16IsWin(Buf, Size : LongInt) : Boolean;
Var H, N, I, T : LongInt; M : String; K, U : Boolean;
Begin
  W16IsWin := False;
  If (Size < 64) Or (MemW[0:Buf] <> $5A4D) Then Exit;
  H := MemL[0:Buf + $3C];
  If (H < 64) Or (H + 64 > Size) Then Exit;
  If (Mem[0:Buf + H] <> Ord('N')) Or (Mem[0:Buf + H + 1] <> Ord('E')) Then Exit;
  T := Mem[0:Buf + H + $36];
  If T = 2 Then
  Begin
    W16IsWin := True;
    Exit;
  End;
  If T <> 0 Then Exit;
  N := MemW[0:Buf + H + $1E];
  K := False; U := False;
  For I := 0 To N - 1 Do
  Begin
    M := UpStr(NeStrAt(Buf + H + MemW[0:Buf + H + $2A] + MemW[0:Buf + H + MemW[0:Buf + H + $28] + I * 2]));
    If M = 'KERNEL' Then K := True;
    If M = 'USER' Then U := True;
  End;
  W16IsWin := K And U;
End;

{ lancement d'un programme Windows : WINOS2.EXE (session commune ou
  nouvelle session) }
Function W16Launch(Path, CmdLine : String) : LongInt;
Var W, Args : String; K : LongInt;
Begin
  W16Launch := -1;
  W := FindProgram('WINOS2.EXE');
  If W = '' Then
  Begin
    ConPutLn('SYS1804: ' + Path + ' est un programme Windows : WINOS2.EXE est introuvable.');
    LastError := ErrFileNotFound;
    Exit;
  End;
  Args := Trim(CmdLine);
  If (Length(Args) > 0) And (Args[1] = '"') Then
  Begin
    Args := Copy(Args, 2, 255);
    K := Pos('"', Args);
    If K > 0 Then Args := Copy(Args, K + 1, 255) Else Args := '';
  End
  Else
  Begin
    K := Pos(' ', Args);
    If K > 0 Then Args := Copy(Args, K, 255) Else Args := '';
  End;
  Args := Trim(Args);
  If Pos(' ', Path) > 0 Then Path := '"' + Path + '"';
  W16Launch := LoadProgram(W, W + ' ' + Path + ' ' + Args);
End;

{ ==================================================================== }
{ Partie 13e - Virtualisation materielle (KrnVirt, VIRTUAL.EXE)        }
{ ==================================================================== }
{ Une machine virtuelle de VIRTUAL.EXE s'execute directement sur le
  processeur (virtualisation, et non emulation) par l'une de ces
  methodes, choisie dans cet ordre :

  - AMD-V (SVM) avec tables de pages imbriquees (NPT) : le bloc de
    controle de la machine (VMCB, 4 Ko) decrit les evenements a
    intercepter et l'etat de l'invite ; VMRUN execute l'invite jusqu'a
    l'evenement suivant (#VMEXIT). L'invite demarre en mode reel ; les
    tables NPT projettent son adresse physique 0 sur la memoire qui lui
    est reservee (bloc contigu au-dela de 16 Mo, vu par VIRTUAL.EXE a la
    meme adresse). L'invite peut passer en mode protege, paginer, entrer
    en mode V86 (EMM386, Windows 3.1) sans aide du noyau.
  - Intel VT-x (VMX) avec EPT et invite sans restriction (unrestricted
    guest) : region VMXON, structure VMCS (VMREAD / VMWRITE), tables EPT
    a 4 niveaux sur la meme memoire.
  - mode virtuel 8086 du 80386 (plan B, comme les sessions DOS d'OS/2 2.x) :
    l'invite s'execute en mode V86 a l'anneau 3 ; les instructions
    sensibles (IN, OUT, INT, IRET, PUSHF, POPF, CLI, STI, HLT) provoquent
    une faute de protection generale que ce moniteur traite ; IF est
    virtuel. Pas de mode protege dans l'invite.

  Le noyau ne fait que le processeur : les peripheriques (BIOS, PIC, PIT,
  clavier, VGA, CMOS, disques VHD/VDI) sont dans VIRTUAL.EXE, a la facon
  de KVM. KrnVirt(2, cadre) execute l'invite et rend la raison de la
  sortie (E/S, HLT, interruption de l'hote, arret...) ; les registres
  passent par un cadre de 160 octets (constantes x* ci-dessous). Les
  sorties CPUID, RDMSR/WRMSR et les instructions de virtualisation de
  l'invite sont traitees ici sans revenir a l'application.

  KrnVirt(op, p1, p2) :
    0 : information (p1 = tampon de 512 octets) ; rend la meilleure
        methode (1 SVM, 2 VMX, 3 V86)
    1 : creer la machine (p1 = taille de la memoire en octets, p2 =
        methode, 0 = la meilleure) ; rend l'adresse de la memoire ou 0
    2 : executer (p1 = cadre) ; rend le code de sortie VXE_*
    3 : detruire la machine
    4 : police 8x16 de la carte VGA (p1 = tampon de 4096 octets)
    5 : effacer les compteurs de sorties
    6 : ligne A20 de l'invite (p1 = 0 fermee, 1 ouverte)
    7 : fenetre VGA A0000h-AFFFFh absente (p1 = 1, acces emules par
        l'application dans les modes planaires) ou presente (p1 = 0)
   20 : Xen (invite HVM d'AWS EC2, types t2...) : feuilles CPUID
        40000000h+k*100h "XenVMMXenVMM", page d'hypercalls installee par
        le MSR donne par la feuille +2 ; rend la version (majeure shl 16
        + mineure) ou 0 hors de Xen ; p1 <> 0 : 4 LongInt (base CPUID,
        MSR, adresse de la page, nombre de pages)
   21 : hypercall Xen (anneau 0, convention 32 bits : EBX, ECX, EDX,
        ESI, EDI) ; p1 = 6 LongInt (numero, 5 arguments) ; rend EAX
        (XENNET.DLL : memoire, table d'autorisations, canaux d'evenements,
        parametres HVM) }

Const
  VXM_NONE = 0; VXM_SVM = 1; VXM_VMX = 2; VXM_V86 = 3;
  VXE_IO = 1; VXE_HLT = 2; VXE_INTR = 3; VXE_SHUT = 4; VXE_NPF = 5;
  VXE_FAIL = 6; VXE_EXC = 7; VXE_OTHER = 8;
  { cadre des registres partage avec VIRTUAL.EXE }
  xEax = 0; xEbx = 4; xEcx = 8; xEdx = 12; xEsi = 16; xEdi = 20; xEbp = 24;
  xEsp = 28; xEip = 32; xFl = 36; xCs = 40; xDs = 44; xEs = 48; xSs = 52;
  xFs = 56; xGs = 60; xCsB = 64; xDsB = 68; xEsB = 72; xSsB = 76; xFsB = 80;
  xGsB = 84; xCr0 = 88; xCr3 = 92; xCr4 = 96; xSet = 100; xIrq = 104;
  xExit = 108; xInfo1 = 112; xInfo2 = 116; xNext = 120; xRaw = 124;
  xCpl = 128; xEfer = 132; xCsA = 136;   { xCsA : bit 0 = segment de code 32 bits (D) }

Var
  VxStub, VxIdS, VxCpuidS, VxRdMsrS, VxWrMsrS, VxSvmS : LongInt;
  VxA, VxB, VxC, VxD : LongInt;          { registres d'echange des souches }
  VxG : Array[0..5] Of LongInt;          { EBX ECX EDX ESI EDI EBP de l'invite }
  VxProbed, VxHasId : Boolean;
  VxBest, VxMethod, VxFlags : LongInt;
  VxSvmRev, VxAsids, VxStd1A, VxStd1C, VxStd1D, VxExtC, VxExtD : LongInt;
  VxVmxLo, VxVmxHi, VxProc2Hi, VxEptCap : LongInt;
  VxVendor, VxBrand, VxWhy : String;
  VxOwner, VxMem, VxSize : LongInt;
  VxVmcb, VxHsave, VxHVmcb, VxIopm, VxMsrpm, VxNpd, VxNpts, VxDPt, VxDPg : LongInt;
  VxFpuH, VxFpuG : Array[0..27] Of LongInt;
  VxFpuInit : Boolean;
  VxCnt : Array[0..15] Of LongInt;
  VxTotal : LongInt;

Procedure VxCall(S : LongInt);
Begin
  asm
    mov ecx,S
    call ecx
  end;
End;

{ souches : instructions que l'assembleur integre ne connait pas }
Procedure VxBuild;
Var A : LongInt;
Begin
  If VxStub <> 0 Then Exit;
  VxStub := KAlloc(512);
  A := VxStub;
  { EFLAGS.ID modifiable : CPUID existe (486 recent et suivants) }
  VxIdS := A;
  PutB(A, $9C); PutB(A, $58);                       { pushfd ; pop eax }
  PutB(A, $89); PutB(A, $C1);                       { mov ecx,eax }
  PutB(A, $35); PutD(A, $00200000);                 { xor eax,200000h }
  PutB(A, $50); PutB(A, $9D);                       { push eax ; popfd }
  PutB(A, $9C); PutB(A, $58);                       { pushfd ; pop eax }
  PutB(A, $51); PutB(A, $9D);                       { push ecx ; popfd }
  PutB(A, $31); PutB(A, $C8);                       { xor eax,ecx }
  PutB(A, $A3); PutD(A, LongInt(@VxA));
  PutB(A, $C3);
  { CPUID : VxA (feuille), VxC (sous-feuille) -> VxA..VxD }
  VxCpuidS := A;
  PutB(A, $53); PutB(A, $56); PutB(A, $57); PutB(A, $55);
  PutB(A, $A1); PutD(A, LongInt(@VxA));
  PutB(A, $8B); PutB(A, $0D); PutD(A, LongInt(@VxC));
  PutB(A, $0F); PutB(A, $A2);
  PutB(A, $A3); PutD(A, LongInt(@VxA));
  PutB(A, $89); PutB(A, $1D); PutD(A, LongInt(@VxB));
  PutB(A, $89); PutB(A, $0D); PutD(A, LongInt(@VxC));
  PutB(A, $89); PutB(A, $15); PutD(A, LongInt(@VxD));
  PutB(A, $5D); PutB(A, $5F); PutB(A, $5E); PutB(A, $5B);
  PutB(A, $C3);
  { RDMSR : VxC -> VxD:VxA }
  VxRdMsrS := A;
  PutB(A, $8B); PutB(A, $0D); PutD(A, LongInt(@VxC));
  PutB(A, $0F); PutB(A, $32);
  PutB(A, $A3); PutD(A, LongInt(@VxA));
  PutB(A, $89); PutB(A, $15); PutD(A, LongInt(@VxD));
  PutB(A, $C3);
  { WRMSR : VxD:VxA -> VxC }
  VxWrMsrS := A;
  PutB(A, $8B); PutB(A, $0D); PutD(A, LongInt(@VxC));
  PutB(A, $A1); PutD(A, LongInt(@VxA));
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VxD));
  PutB(A, $0F); PutB(A, $30);
  PutB(A, $C3);
  { VMRUN : etat cache de l'hote (FS, GS, TR, LDTR) garde par VMSAVE,
    celui de l'invite charge par VMLOAD ; GIF = 0 pendant les echanges,
    puis l'interruption de l'hote en attente est servie apres STGI }
  VxSvmS := A;
  PutB(A, $53); PutB(A, $56); PutB(A, $57); PutB(A, $55);
  PutB(A, $FA);                                     { cli }
  PutB(A, $0F); PutB(A, $01); PutB(A, $DD);         { clgi }
  PutB(A, $A1); PutD(A, LongInt(@VxHVmcb));
  PutB(A, $0F); PutB(A, $01); PutB(A, $DB);         { vmsave (hote) }
  PutB(A, $A1); PutD(A, LongInt(@VxVmcb));
  PutB(A, $0F); PutB(A, $01); PutB(A, $DA);         { vmload (invite) }
  PutB(A, $FB);                                     { sti (GIF = 0) }
  PutB(A, $8B); PutB(A, $1D); PutD(A, LongInt(@VxG[0]));
  PutB(A, $8B); PutB(A, $0D); PutD(A, LongInt(@VxG[1]));
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VxG[2]));
  PutB(A, $8B); PutB(A, $35); PutD(A, LongInt(@VxG[3]));
  PutB(A, $8B); PutB(A, $3D); PutD(A, LongInt(@VxG[4]));
  PutB(A, $8B); PutB(A, $2D); PutD(A, LongInt(@VxG[5]));
  PutB(A, $A1); PutD(A, LongInt(@VxVmcb));
  PutB(A, $0F); PutB(A, $01); PutB(A, $D8);         { vmrun }
  PutB(A, $89); PutB(A, $1D); PutD(A, LongInt(@VxG[0]));
  PutB(A, $89); PutB(A, $0D); PutD(A, LongInt(@VxG[1]));
  PutB(A, $89); PutB(A, $15); PutD(A, LongInt(@VxG[2]));
  PutB(A, $89); PutB(A, $35); PutD(A, LongInt(@VxG[3]));
  PutB(A, $89); PutB(A, $3D); PutD(A, LongInt(@VxG[4]));
  PutB(A, $89); PutB(A, $2D); PutD(A, LongInt(@VxG[5]));
  PutB(A, $A1); PutD(A, LongInt(@VxVmcb));
  PutB(A, $0F); PutB(A, $01); PutB(A, $DB);         { vmsave (invite) }
  PutB(A, $A1); PutD(A, LongInt(@VxHVmcb));
  PutB(A, $0F); PutB(A, $01); PutB(A, $DA);         { vmload (hote) }
  PutB(A, $0F); PutB(A, $01); PutB(A, $DC);         { stgi }
  PutB(A, $FB);                                     { sti }
  PutB(A, $5D); PutB(A, $5F); PutB(A, $5E); PutB(A, $5B);
  PutB(A, $C3);
End;

Procedure VxCpuid(L, Sub : LongInt);
Begin
  VxA := L; VxC := Sub; VxB := 0; VxD := 0;
  VxCall(VxCpuidS);
End;

Procedure VxRdMsr(Msr : LongInt);
Begin
  VxC := Msr; VxA := 0; VxD := 0;
  VxCall(VxRdMsrS);
End;

Procedure VxWrMsr(Msr, Lo, Hi : LongInt);
Begin
  VxC := Msr; VxA := Lo; VxD := Hi;
  VxCall(VxWrMsrS);
End;

Function VxRegStr(R : LongInt) : String;
Var S : String; I, C : LongInt;
Begin
  S := '';
  For I := 0 To 3 Do
  Begin
    C := (R Shr (I * 8)) And $FF;
    If C <> 0 Then S := S + Chr(C);
  End;
  VxRegStr := S;
End;

{ Detection : CPUID (fabricant, nom, SVM, VMX), MSR de controle }
Procedure VxProbe;
Var MaxStd, MaxExt, I : LongInt; S : String;
Begin
  If VxProbed Then Exit;
  VxProbed := True;
  VxBuild;
  VxBest := VXM_V86; VxFlags := 0; VxVendor := ''; VxBrand := ''; VxWhy := '';
  VxA := 0;
  VxCall(VxIdS);
  VxHasId := VxA <> 0;
  If Not VxHasId Then
  Begin
    VxVendor := '80386/80486'; VxWhy := 'CPUID absent';
    Exit;
  End;
  VxCpuid(0, 0);
  MaxStd := VxA;
  VxVendor := VxRegStr(VxB) + VxRegStr(VxD) + VxRegStr(VxC);
  If MaxStd >= 1 Then
  Begin
    VxCpuid(1, 0);
    VxStd1A := VxA; VxStd1C := VxC; VxStd1D := VxD;
  End;
  VxCpuid(LongInt($80000000), 0);
  MaxExt := VxA;
  If (MaxExt < LongInt($80000000)) Or (MaxExt > LongInt($800000FF)) Then MaxExt := 0;
  If MaxExt >= LongInt($80000004) Then
  Begin
    S := '';
    For I := 2 To 4 Do
    Begin
      VxCpuid(LongInt($80000000) + I, 0);
      S := S + VxRegStr(VxA) + VxRegStr(VxB) + VxRegStr(VxC) + VxRegStr(VxD);
    End;
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    VxBrand := S;
  End;
  If MaxExt >= LongInt($80000001) Then
  Begin
    VxCpuid(LongInt($80000001), 0);
    VxExtC := VxC; VxExtD := VxD;
  End;
  { AMD-V }
  If (VxExtC And 4) <> 0 Then
  Begin
    VxFlags := VxFlags Or 1;
    If MaxExt >= LongInt($8000000A) Then
    Begin
      VxCpuid(LongInt($8000000A), 0);
      VxSvmRev := VxA And $FF; VxAsids := VxB;
      If (VxD And 1) <> 0 Then VxFlags := VxFlags Or 4;
      If (VxD And 8) <> 0 Then VxFlags := VxFlags Or 8;
      If (VxD And 4) <> 0 Then VxFlags := VxFlags Or 512;
    End;
    VxRdMsr(LongInt($C0010114));                    { VM_CR }
    If (VxA And $10) <> 0 Then VxFlags := VxFlags Or 2;
  End;
  { Intel VT-x }
  If (VxStd1C And $20) <> 0 Then
  Begin
    VxFlags := VxFlags Or 16;
    VxRdMsr($3A);                                   { IA32_FEATURE_CONTROL }
    If ((VxA And 1) <> 0) And ((VxA And 4) = 0) Then VxFlags := VxFlags Or 32;
    VxRdMsr($480);                                  { IA32_VMX_BASIC }
    VxVmxLo := VxA; VxVmxHi := VxD;
    VxRdMsr($482);                                  { controles du processeur }
    If (VxD And LongInt($80000000)) <> 0 Then
    Begin
      VxRdMsr($48B);                                { controles secondaires }
      VxProc2Hi := VxD;
      If (VxD And 2) <> 0 Then VxFlags := VxFlags Or 64;
      If (VxD And $80) <> 0 Then VxFlags := VxFlags Or 128;
      If (VxD And $20) <> 0 Then VxFlags := VxFlags Or 256;
      If (VxFlags And 64) <> 0 Then
      Begin
        VxRdMsr($48C);
        VxEptCap := VxA;
      End;
    End;
  End;
  If (VxFlags And 1) <> 0 Then
  Begin
    If (VxFlags And 2) <> 0 Then VxWhy := 'AMD-V desactive par le BIOS (VM_CR.SVMDIS)'
    Else If (VxFlags And 4) = 0 Then VxWhy := 'AMD-V sans tables de pages imbriquees (NPT)'
    Else VxBest := VXM_SVM;
  End;
  If (VxBest = VXM_V86) And ((VxFlags And 16) <> 0) Then
  Begin
    If (VxFlags And 32) <> 0 Then VxWhy := 'VT-x desactive par le BIOS (IA32_FEATURE_CONTROL)'
    Else If (VxFlags And 64) = 0 Then VxWhy := 'VT-x sans EPT'
    Else If (VxFlags And 128) = 0 Then VxWhy := 'VT-x sans invite sans restriction (unrestricted guest)'
    Else VxBest := VXM_VMX;
  End;
  If (VxBest = VXM_V86) And (VxWhy = '') Then VxWhy := 'ni AMD-V ni Intel VT-x';
End;

Procedure VxPutStr(A : LongInt; S : String; Max : LongInt);
Var I : LongInt;
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max);
  Mem[0:A] := Length(S);
  For I := 1 To Length(S) Do Mem[0:A + I] := Ord(S[I]);
End;

Procedure VxInfo(P : LongInt);
Var I : LongInt;
Begin
  FillMem(P, 512, 0);
  MemL[0:P] := VxBest;
  MemL[0:P + 4] := Ord(VxHasId);
  MemL[0:P + 8] := VxFlags;
  MemL[0:P + 12] := VxSvmRev;
  MemL[0:P + 16] := VxAsids;
  MemL[0:P + 20] := VxVmxLo;
  MemL[0:P + 24] := VxVmxHi;
  MemL[0:P + 28] := VxStd1A;
  MemL[0:P + 32] := VxStd1C;
  MemL[0:P + 36] := VxStd1D;
  MemL[0:P + 40] := VxExtC;
  MemL[0:P + 44] := VxExtD;
  MemL[0:P + 48] := VxMethod;
  MemL[0:P + 52] := VxMem;
  MemL[0:P + 56] := VxSize;
  MemL[0:P + 60] := VxVmcb;
  MemL[0:P + 64] := VxNpd;
  MemL[0:P + 68] := VxTotal;
  For I := 0 To 15 Do MemL[0:P + 72 + I * 4] := VxCnt[I];
  MemL[0:P + 136] := VxIopm;
  MemL[0:P + 140] := VxMsrpm;
  MemL[0:P + 144] := VxHsave;
  MemL[0:P + 148] := VxProc2Hi;
  MemL[0:P + 152] := VxEptCap;
  MemL[0:P + 156] := VxOwner;
  VxPutStr(P + 160, VxVendor, 31);
  VxPutStr(P + 192, VxBrand, 63);
  VxPutStr(P + 256, VxWhy, 127);
End;

{ --- AMD-V ---------------------------------------------------------- }

Procedure SvmSeg(Off, Sel, Attr, Limit, Base : LongInt);
Begin
  MemW[0:VxVmcb + Off] := Sel;
  MemW[0:VxVmcb + Off + 2] := Attr;
  MemL[0:VxVmcb + Off + 4] := Limit;
  MemL[0:VxVmcb + Off + 8] := Base;
  MemL[0:VxVmcb + Off + 12] := 0;
End;

{ etat de l'invite a la mise sous tension (mode reel, F000:FFF0) }
Procedure SvmReset;
Var V : LongInt;
Begin
  V := VxVmcb;
  FillMem(V + $400, $C00, 0);
  SvmSeg($400, 0, $93, $FFFF, 0);
  SvmSeg($410, $F000, $9B, $FFFF, $F0000);
  SvmSeg($420, 0, $93, $FFFF, 0);
  SvmSeg($430, 0, $93, $FFFF, 0);
  SvmSeg($440, 0, $93, $FFFF, 0);
  SvmSeg($450, 0, $93, $FFFF, 0);
  SvmSeg($460, 0, 0, $FFFF, 0);
  SvmSeg($470, 0, $82, $FFFF, 0);
  SvmSeg($480, 0, 0, $3FF, 0);
  SvmSeg($490, 0, $8B, $FFFF, 0);
  Mem[0:V + $4CB] := 0;
  MemL[0:V + $4D0] := $1000;                        { EFER.SVME }
  MemL[0:V + $548] := 0;
  MemL[0:V + $550] := 0;
  MemL[0:V + $558] := $10;
  MemL[0:V + $560] := $400;
  MemL[0:V + $568] := LongInt($FFFF0FF0);
  MemL[0:V + $570] := 2;
  MemL[0:V + $578] := $FFF0;
  MemL[0:V + $668] := $00070406;
  MemL[0:V + $66C] := $00070406;
End;

{ tables imbriquees (format de l'hote : 2 niveaux, pages de 4 Ko,
  acces utilisateur) : 0 .. taille-1 -> memoire de l'invite, le reste
  des 4 Go sur une page sans effet }
Procedure VxBuildPt;
Var N, I : LongInt;
Begin
  N := (VxSize + $3FFFFF) Shr 22;
  VxNpd := PAlloc(4096);
  VxNpts := PAlloc(N * 4096);
  VxDPt := PAlloc(4096);
  VxDPg := PAlloc(4096);
  FillMem(VxDPg, 4096, 0);
  For I := 0 To 1023 Do MemL[0:VxDPt + I * 4] := VxDPg Or 7;
  For I := 0 To 1023 Do
    If I < N Then MemL[0:VxNpd + I * 4] := (VxNpts + I * 4096) Or 7
    Else MemL[0:VxNpd + I * 4] := VxDPt Or 7;
  For I := 0 To N * 1024 - 1 Do
    If I * 4096 < VxSize Then MemL[0:VxNpts + I * 4] := (VxMem + I * 4096) Or 7
    Else MemL[0:VxNpts + I * 4] := VxDPg Or 7;
End;

Function SvmCreate : Boolean;
Var V : LongInt;
Begin
  SvmCreate := False;
  VxVmcb := PAlloc(4096); VxHsave := PAlloc(4096); VxHVmcb := PAlloc(4096);
  VxIopm := PAlloc(12288); VxMsrpm := PAlloc(8192);
  If (VxVmcb = 0) Or (VxHsave = 0) Or (VxHVmcb = 0) Or (VxIopm = 0) Or (VxMsrpm = 0) Then Exit;
  FillMem(VxVmcb, 4096, 0); FillMem(VxHsave, 4096, 0); FillMem(VxHVmcb, 4096, 0);
  FillMem(VxIopm, 12288, $FF); FillMem(VxMsrpm, 8192, $FF);
  VxBuildPt;
  If (VxNpd = 0) Or (VxNpts = 0) Or (VxDPt = 0) Or (VxDPg = 0) Then Exit;
  { EFER.SVME de l'hote, zone de sauvegarde de l'hote }
  VxRdMsr(LongInt($C0000080));
  VxWrMsr(LongInt($C0000080), VxA Or $1000, VxD);
  VxWrMsr(LongInt($C0010117), VxHsave, 0);
  V := VxVmcb;
  { INTR, NMI, CPUID, INVD, HLT, IOIO, MSR, arret (triple faute) }
  MemL[0:V + $0C] := 1 Or 2 Or (1 Shl 18) Or (1 Shl 22) Or (1 Shl 24) Or
    (1 Shl 27) Or (1 Shl 28) Or LongInt($80000000);
  { VMRUN, VMMCALL, VMLOAD, VMSAVE, STGI, CLGI, SKINIT }
  MemL[0:V + $10] := $7F;
  MemL[0:V + $40] := VxIopm;
  MemL[0:V + $48] := VxMsrpm;
  MemL[0:V + $58] := 1;                             { ASID }
  Mem[0:V + $5C] := 1;                              { vider le TLB }
  MemL[0:V + $60] := 1 Shl 24;                      { V_INTR_MASKING }
  MemL[0:V + $90] := 1;                             { NP_ENABLE }
  MemL[0:V + $B0] := VxNpd;
  SvmReset;
  SvmCreate := True;
End;

Procedure SvmSegIn(F, Off, X, XB : LongInt; Real : Boolean);
Begin
  If Real Then
  Begin
    MemW[0:VxVmcb + Off] := MemL[0:F + X] And $FFFF;
    MemL[0:VxVmcb + Off + 8] := (MemL[0:F + X] And $FFFF) Shl 4;
  End;
End;

Procedure SvmSegOut(F, Off, X, XB : LongInt);
Begin
  MemL[0:F + X] := MemW[0:VxVmcb + Off];
  MemL[0:F + XB] := MemL[0:VxVmcb + Off + 8];
End;

Function SvmRun(F : LongInt) : LongInt;
Var V, Code, R, Irq, Loops, L, Sub : LongInt; Real, Done, Injected : Boolean;
Begin
  V := VxVmcb;
  If (MemL[0:F + xSet] And 4) <> 0 Then
  Begin
    SvmReset;
    MemL[0:V + $A8] := 0;
    MemL[0:F + xSet] := MemL[0:F + xSet] And Not 4;
  End;
  MemL[0:V + $5F8] := MemL[0:F + xEax]; MemL[0:V + $5FC] := 0;
  MemL[0:V + $5D8] := MemL[0:F + xEsp]; MemL[0:V + $5DC] := 0;
  MemL[0:V + $578] := MemL[0:F + xEip]; MemL[0:V + $57C] := 0;
  MemL[0:V + $570] := MemL[0:F + xFl] Or 2; MemL[0:V + $574] := 0;
  VxG[0] := MemL[0:F + xEbx]; VxG[1] := MemL[0:F + xEcx];
  VxG[2] := MemL[0:F + xEdx]; VxG[3] := MemL[0:F + xEsi];
  VxG[4] := MemL[0:F + xEdi]; VxG[5] := MemL[0:F + xEbp];
  If (MemL[0:F + xSet] And 4) <> 0 Then
  Begin
    SvmReset;
    MemL[0:V + $A8] := 0;
  End;
  If (MemL[0:F + xSet] And 1) <> 0 Then
  Begin
    Real := ((MemL[0:V + $558] And 1) = 0) Or ((MemL[0:F + xFl] And $20000) <> 0);
    SvmSegIn(F, $400, xEs, xEsB, Real);
    SvmSegIn(F, $410, xCs, xCsB, Real);
    SvmSegIn(F, $420, xSs, xSsB, Real);
    SvmSegIn(F, $430, xDs, xDsB, Real);
    SvmSegIn(F, $440, xFs, xFsB, Real);
    SvmSegIn(F, $450, xGs, xGsB, Real);
  End;
  MemL[0:F + xSet] := 0;
  Irq := MemL[0:F + xIrq];
  Injected := False;
  MemL[0:V + $60] := 1 Shl 24;                      { V_INTR_MASKING }
  Loops := 0;
  Repeat
    Done := True;
    { interruption demandee : injectee (EVENTINJ) si l'invite l'accepte
      (IF = 1, pas d'ombre STI/MOV SS, aucun evenement en attente), sinon
      sortie VINTR a l'ouverture de la fenetre (V_IRQ factice) }
    If (Irq >= 0) And Not Injected Then
    Begin
      If ((MemL[0:V + $570] And $200) <> 0) And ((MemL[0:V + $68] And 1) = 0) And
         (MemL[0:V + $A8] >= 0) Then
      Begin
        MemL[0:V + $A8] := (Irq And $FF) Or LongInt($80000000);
        MemL[0:V + $AC] := 0;
        Injected := True;
        MemL[0:V + $60] := 1 Shl 24;
        MemL[0:V + $0C] := MemL[0:V + $0C] And Not $10;
      End
      Else
      Begin
        MemL[0:V + $60] := (1 Shl 24) Or (1 Shl 20) Or ($F Shl 16) Or (1 Shl 8);
        MemL[0:V + $64] := 0;
        MemL[0:V + $0C] := MemL[0:V + $0C] Or $10;
      End;
    End;
    MemL[0:V + $C0] := 0;                           { aucun champ propre }
    asm
      fnsave VxFpuH
      frstor VxFpuG
    end;
    VxCall(VxSvmS);
    asm
      fnsave VxFpuG
      frstor VxFpuH
    end;
    Mem[0:V + $5C] := 0;
    Code := MemL[0:V + $70];
    Inc(VxTotal);
    { evenement interrompu par la sortie : a reprendre }
    If MemL[0:V + $88] < 0 Then
    Begin
      MemL[0:V + $A8] := MemL[0:V + $88];
      MemL[0:V + $AC] := MemL[0:V + $8C];
    End;
    Inc(Loops);
    Case Code Of
      $64 :                                         { VINTR : fenetre ouverte }
        Begin
          MemL[0:V + $60] := 1 Shl 24;
          MemL[0:V + $0C] := MemL[0:V + $0C] And Not $10;
          Done := False;
        End;
      $72 :                                         { CPUID }
        Begin
          Inc(VxCnt[9]);
          L := MemL[0:V + $5F8]; Sub := VxG[1];
          VxCpuid(L, Sub);
          If L = 1 Then VxC := VxC And Not $20;     { pas de VMX dans l'invite }
          If L = LongInt($80000001) Then VxC := VxC And Not 4;
          If L = LongInt($8000000A) Then Begin VxA := 0; VxB := 0; VxC := 0; VxD := 0; End;
          MemL[0:V + $5F8] := VxA; VxG[0] := VxB; VxG[1] := VxC; VxG[2] := VxD;
          MemL[0:V + $578] := MemL[0:V + $578] + 2;
          Done := False;
        End;
      $7C :                                         { RDMSR / WRMSR }
        Begin
          Inc(VxCnt[10]);
          If MemL[0:V + $78] = 0 Then
          Begin
            MemL[0:V + $5F8] := 0; VxG[2] := 0;
          End;
          MemL[0:V + $578] := MemL[0:V + $578] + 2;
          Done := False;
        End;
      $76, $80, $81, $82, $83, $84, $85, $86, $87 : { INVD, VMRUN... : #UD }
        Begin
          Inc(VxCnt[11]);
          If Code = $76 Then MemL[0:V + $578] := MemL[0:V + $578] + 2
          Else
          Begin
            MemL[0:V + $A8] := 6 Or (3 Shl 8) Or LongInt($80000000);
            MemL[0:V + $AC] := 0;
          End;
          Done := False;
        End;
    End;
    If Loops > 200 Then Done := True;
  Until Done;
  { registres de l'invite -> cadre }
  MemL[0:F + xEax] := MemL[0:V + $5F8];
  MemL[0:F + xEsp] := MemL[0:V + $5D8];
  MemL[0:F + xEip] := MemL[0:V + $578];
  MemL[0:F + xFl] := MemL[0:V + $570];
  MemL[0:F + xEbx] := VxG[0]; MemL[0:F + xEcx] := VxG[1];
  MemL[0:F + xEdx] := VxG[2]; MemL[0:F + xEsi] := VxG[3];
  MemL[0:F + xEdi] := VxG[4]; MemL[0:F + xEbp] := VxG[5];
  SvmSegOut(F, $400, xEs, xEsB);
  SvmSegOut(F, $410, xCs, xCsB);
  SvmSegOut(F, $420, xSs, xSsB);
  SvmSegOut(F, $430, xDs, xDsB);
  SvmSegOut(F, $440, xFs, xFsB);
  SvmSegOut(F, $450, xGs, xGsB);
  MemL[0:F + xCr0] := MemL[0:V + $558];
  MemL[0:F + xCr3] := MemL[0:V + $550];
  MemL[0:F + xCr4] := MemL[0:V + $548];
  MemL[0:F + xEfer] := MemL[0:V + $4D0];
  MemL[0:F + xCpl] := Mem[0:V + $4CB];
  MemL[0:F + xCsA] := (MemW[0:V + $412] Shr 10) And 1;
  If Injected Then MemL[0:F + xIrq] := -1;
  MemL[0:V + $60] := 1 Shl 24;
  MemL[0:V + $0C] := MemL[0:V + $0C] And Not $10;
  MemL[0:F + xRaw] := Code;
  MemL[0:F + xInfo1] := MemL[0:V + $78];
  MemL[0:F + xInfo2] := MemL[0:V + $80];
  MemL[0:F + xNext] := MemL[0:V + $578];
  Case Code Of
    $60, $61 : R := VXE_INTR;
    $7B : Begin R := VXE_IO; MemL[0:F + xNext] := MemL[0:V + $80]; End;
    $78 : Begin R := VXE_HLT; MemL[0:F + xNext] := MemL[0:V + $578] + 1; End;
    $7F : R := VXE_SHUT;
    $400 : R := VXE_NPF;
    $64, $72, $7C, $76, $80..$87 : R := VXE_INTR;
    -1 : R := VXE_FAIL;
  Else
    If (Code >= $40) And (Code <= $5F) Then R := VXE_EXC Else R := VXE_OTHER;
  End;
  Inc(VxCnt[R]);
  MemL[0:F + xExit] := R;
  SvmRun := R;
End;

Procedure SvmDestroy;
Begin
  VxRdMsr(LongInt($C0000080));
  VxWrMsr(LongInt($C0000080), VxA And Not $1000, VxD);
End;

{ --- Intel VT-x ------------------------------------------------------ }

Var
  VxXonS, VxClearS, VxPtrldS, VxXoffS, VxVwS, VxVrS, VxSegS, VxVmxS : LongInt;
  VxXon, VxVmcs, VxEpml4 : LongInt;    { region VMXON, VMCS, racine EPT }
  VxPa : Array[0..1] Of LongInt;       { operande de 64 bits (adresse) }
  VxGa : LongInt;                      { EAX de l'invite }
  VxLaunched, VxFailed, VxVmxOn : LongInt;
  VxGdtr, VxIdtr : Array[0..1] Of LongInt;
  VxHSel : Array[0..3] Of LongInt;     { TR, FS, GS, SS de l'hote }
  VxCr0Fix0, VxCr0Fix1, VxCr4Fix0, VxCr4Fix1 : LongInt;
  VxProcCtl : LongInt;
  VxOldCr0, VxOldCr4, VxVmxExitA : LongInt;
  VxInvS, VxInvType : LongInt;
  VxInvDesc : Array[0..3] Of LongInt;    { descripteur d'INVEPT (EPTP, 0) }

Procedure VmxFlags(Var A : LongInt);
Begin
  PutB(A, $9C); PutB(A, $58);                       { pushfd ; pop eax }
  PutB(A, $A3); PutD(A, LongInt(@VxB));
End;

Procedure VmxBuild;
Var A, J1, ExitA : LongInt;
Begin
  If VxXonS <> 0 Then Exit;
  A := KAlloc(768);
  { VMXON [VxPa] }
  VxXonS := A;
  PutB(A, $F3); PutB(A, $0F); PutB(A, $C7); PutB(A, $35); PutD(A, LongInt(@VxPa));
  VmxFlags(A); PutB(A, $C3);
  { VMCLEAR [VxPa] }
  VxClearS := A;
  PutB(A, $66); PutB(A, $0F); PutB(A, $C7); PutB(A, $35); PutD(A, LongInt(@VxPa));
  VmxFlags(A); PutB(A, $C3);
  { VMPTRLD [VxPa] }
  VxPtrldS := A;
  PutB(A, $0F); PutB(A, $C7); PutB(A, $35); PutD(A, LongInt(@VxPa));
  VmxFlags(A); PutB(A, $C3);
  { VMXOFF }
  VxXoffS := A;
  PutB(A, $0F); PutB(A, $01); PutB(A, $C4);
  VmxFlags(A); PutB(A, $C3);
  { VMWRITE champ VxC <- VxA }
  VxVwS := A;
  PutB(A, $A1); PutD(A, LongInt(@VxA));
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VxC));
  PutB(A, $0F); PutB(A, $79); PutB(A, $D0);         { vmwrite edx,eax }
  VmxFlags(A); PutB(A, $C3);
  { VMREAD VxA <- champ VxC }
  VxVrS := A;
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VxC));
  PutB(A, $0F); PutB(A, $78); PutB(A, $D0);         { vmread eax,edx }
  PutB(A, $A3); PutD(A, LongInt(@VxA));
  PutB(A, $C3);
  { INVEPT type, [VxInvDesc] (tables EPT changees : ligne A20) }
  VxInvS := A;
  PutB(A, $A1); PutD(A, LongInt(@VxInvType));
  PutB(A, $66); PutB(A, $0F); PutB(A, $38); PutB(A, $80); PutB(A, $05); PutD(A, LongInt(@VxInvDesc));
  VmxFlags(A); PutB(A, $C3);
  { GDTR, IDTR, TR, FS, GS, SS de l'hote }
  VxSegS := A;
  PutB(A, $0F); PutB(A, $01); PutB(A, $05); PutD(A, LongInt(@VxGdtr));  { sgdt }
  PutB(A, $0F); PutB(A, $01); PutB(A, $0D); PutD(A, LongInt(@VxIdtr));  { sidt }
  PutB(A, $31); PutB(A, $C0);                       { xor eax,eax }
  PutB(A, $0F); PutB(A, $00); PutB(A, $C8);         { str ax }
  PutB(A, $A3); PutD(A, LongInt(@VxHSel[0]));
  PutB(A, $8C); PutB(A, $E0);                       { mov eax,fs }
  PutB(A, $A3); PutD(A, LongInt(@VxHSel[1]));
  PutB(A, $8C); PutB(A, $E8);                       { mov eax,gs }
  PutB(A, $A3); PutD(A, LongInt(@VxHSel[2]));
  PutB(A, $8C); PutB(A, $D0);                       { mov eax,ss }
  PutB(A, $A3); PutD(A, LongInt(@VxHSel[3]));
  PutB(A, $C3);
  { VMLAUNCH / VMRESUME : HOST_RSP ecrit juste avant l'entree, HOST_RIP
    (fixe) designe la sortie ; FS, GS et LDTR de l'hote gardes sur la
    pile (la sortie charge FS = GS = 10h et un LDTR nul) }
  VxVmxS := A;
  PutB(A, $53); PutB(A, $56); PutB(A, $57); PutB(A, $55);
  PutB(A, $0F); PutB(A, $A0); PutB(A, $0F); PutB(A, $A8);   { push fs ; push gs }
  PutB(A, $66); PutB(A, $0F); PutB(A, $00); PutB(A, $C0);   { sldt ax }
  PutB(A, $50);                                     { push eax }
  PutB(A, $FA);                                     { cli }
  PutB(A, $66); PutB(A, $B8); PutB(A, $10); PutB(A, 0);     { mov ax,10h }
  PutB(A, $8E); PutB(A, $E0); PutB(A, $8E); PutB(A, $E8);   { fs, gs }
  PutB(A, $BA); PutD(A, $6C14);                     { mov edx,HOST_RSP }
  PutB(A, $89); PutB(A, $E0);                       { mov eax,esp }
  PutB(A, $0F); PutB(A, $79); PutB(A, $D0);         { vmwrite edx,eax }
  PutB(A, $8B); PutB(A, $1D); PutD(A, LongInt(@VxG[0]));
  PutB(A, $8B); PutB(A, $0D); PutD(A, LongInt(@VxG[1]));
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VxG[2]));
  PutB(A, $8B); PutB(A, $35); PutD(A, LongInt(@VxG[3]));
  PutB(A, $8B); PutB(A, $3D); PutD(A, LongInt(@VxG[4]));
  PutB(A, $8B); PutB(A, $2D); PutD(A, LongInt(@VxG[5]));
  PutB(A, $80); PutB(A, $3D); PutD(A, LongInt(@VxLaunched)); PutB(A, 0);  { cmp byte [..],0 }
  PutB(A, $A1); PutD(A, LongInt(@VxGa));            { mov eax,[VxGa] (sans effet sur ZF) }
  PutJcc(A, $75, J1);                               { jne -> vmresume }
  PutB(A, $0F); PutB(A, $01); PutB(A, $C2);         { vmlaunch }
  PutB(A, $EB); PutB(A, 3);                         { jmp echec }
  FixJcc(J1, A);
  PutB(A, $0F); PutB(A, $01); PutB(A, $C3);         { vmresume }
  { echec de l'entree : CF ou ZF }
  VmxFlags(A);
  PutB(A, $C7); PutB(A, $05); PutD(A, LongInt(@VxFailed)); PutD(A, 1);
  PutB(A, $EB); PutB(A, 0);
  J1 := A - 1;
  { (le saut court ci-dessus est corrige vers la fin commune) }
  ExitA := A;
  { sortie de l'invite (HOST_RIP) }
  PutB(A, $A3); PutD(A, LongInt(@VxGa));
  PutB(A, $89); PutB(A, $1D); PutD(A, LongInt(@VxG[0]));
  PutB(A, $89); PutB(A, $0D); PutD(A, LongInt(@VxG[1]));
  PutB(A, $89); PutB(A, $15); PutD(A, LongInt(@VxG[2]));
  PutB(A, $89); PutB(A, $35); PutD(A, LongInt(@VxG[3]));
  PutB(A, $89); PutB(A, $3D); PutD(A, LongInt(@VxG[4]));
  PutB(A, $89); PutB(A, $2D); PutD(A, LongInt(@VxG[5]));
  PutB(A, $C7); PutB(A, $05); PutD(A, LongInt(@VxFailed)); PutD(A, 0);
  FixJcc(J1, A);
  PutB(A, $58);                                     { pop eax }
  PutB(A, $0F); PutB(A, $00); PutB(A, $D0);         { lldt ax }
  PutB(A, $0F); PutB(A, $A9); PutB(A, $0F); PutB(A, $A1);   { pop gs ; pop fs }
  PutB(A, $FB);                                     { sti }
  PutB(A, $5D); PutB(A, $5F); PutB(A, $5E); PutB(A, $5B);
  PutB(A, $C3);
  VxVmxExitA := ExitA;
End;

Function VxW(Enc, V : LongInt) : Boolean;
Begin
  VxC := Enc; VxA := V;
  VxCall(VxVwS);
  VxW := (VxB And $41) = 0;
End;

Function VxR(Enc : LongInt) : LongInt;
Begin
  VxC := Enc; VxA := 0;
  VxCall(VxVrS);
  VxR := VxA;
End;

{ champ de 64 bits : moitie basse puis haute (encodage + 1) }
Procedure VxW64(Enc, Lo, Hi : LongInt);
Begin
  VxW(Enc, Lo);
  VxW(Enc + 1, Hi);
End;

{ controle ajuste aux bits permis : MSR (bas = obligatoires a 1,
  haut = permis a 1) }
Function VmxAdj(Msr, Want : LongInt) : LongInt;
Begin
  VxRdMsr(Msr);
  VmxAdj := (Want Or VxA) And VxD;
End;

Function VmxCtlMsr(Normal, True_ : LongInt) : LongInt;
Begin
  If (VxVmxHi And $00800000) <> 0 Then VmxCtlMsr := True_ Else VmxCtlMsr := Normal;
End;

Function GdtBase(Sel : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := VxGdtr[0] Shr 16 Or (VxGdtr[1] Shl 16);
  D := D + (Sel And $FFF8);
  GdtBase := (MemL[0:D] Shr 16) And $FFFF Or ((MemL[0:D + 4] And $FF) Shl 16) Or
             (MemL[0:D + 4] And LongInt($FF000000));
End;

Function GetCr0 : LongInt;
Var V : LongInt;
Begin
  asm
    mov eax,cr0
    mov V,eax
  end;
  GetCr0 := V;
End;

Function GetCr4 : LongInt;
Var V : LongInt;
Begin
  asm
    mov eax,cr4
    mov V,eax
  end;
  GetCr4 := V;
End;

Procedure SetCr0(V : LongInt);
Begin
  asm
    mov eax,V
    mov cr0,eax
  end;
End;

Procedure SetCr4(V : LongInt);
Begin
  asm
    mov eax,V
    mov cr4,eax
  end;
End;

Procedure VmxSeg(Enc, Sel, Base, Limit, Ar : LongInt);
Begin
  { encodages : selecteur 0800h + 2i, limite 4800h + 2i, droits
    4814h + 2i, base 6806h + 2i }
  VxW($0800 + Enc * 2, Sel);
  VxW($4800 + Enc * 2, Limit);
  VxW($4814 + Enc * 2, Ar);
  VxW($6806 + Enc * 2, Base);
End;

{ etat de l'invite a la mise sous tension (mode reel) }
Procedure VmxReset;
Begin
  VmxSeg(0, 0, 0, $FFFF, $93);                      { ES }
  VmxSeg(1, $F000, $F0000, $FFFF, $9B);             { CS }
  VmxSeg(2, 0, 0, $FFFF, $93);                      { SS }
  VmxSeg(3, 0, 0, $FFFF, $93);                      { DS }
  VmxSeg(4, 0, 0, $FFFF, $93);                      { FS }
  VmxSeg(5, 0, 0, $FFFF, $93);                      { GS }
  VmxSeg(6, 0, 0, $FFFF, $10082);                   { LDTR (inutilisable) }
  VmxSeg(7, 0, 0, $FFFF, $8B);                      { TR }
  VxW($4810, $FFFF); VxW($6816, 0);                 { GDTR }
  VxW($4812, $3FF); VxW($6818, 0);                  { IDTR }
  { CR0 : bits obligatoires sauf PE et PG (invite sans restriction) }
  VxW($6800, ($10 Or VxCr0Fix0) And Not LongInt($80000001));
  VxW($6004, $10);                                  { ombre de CR0 }
  VxW($6000, VxCr0Fix0 And Not LongInt($80000001)); { bits de CR0 a l'hote }
  VxW($6802, 0);
  VxW($6804, VxCr4Fix0);                            { CR4 (VMXE) }
  VxW($6006, 0);
  VxW($6002, VxCr4Fix0);
  VxW($681A, $400);                                 { DR7 }
  VxW($681C, 0); VxW($681E, $FFF0); VxW($6820, 2);
  VxW($6822, 0);
  VxW($4824, 0); VxW($4826, 0);
  VxW($482A, 0); VxW($6824, 0); VxW($6826, 0);
  VxW64($2800, -1, -1);                             { lien VMCS }
  VxW64($2802, 0, 0);                               { IA32_DEBUGCTL }
  VxW($4016, 0);
End;

{ tables EPT : 4 niveaux, entrees de 64 bits, pages de 4 Ko en
  ecriture differee (type 6) }
Procedure VmxBuildEpt;
Var NPt, I, Pdpt, Pd : LongInt;
Begin
  NPt := (VxSize + $1FFFFF) Shr 21;
  VxEpml4 := PAlloc(4096);
  Pdpt := PAlloc(4096);
  Pd := PAlloc(4 * 4096);
  VxNpts := PAlloc(NPt * 4096);
  VxDPt := PAlloc(4096);
  VxDPg := PAlloc(4096);
  VxNpd := Pdpt;
  VxHVmcb := Pd;                                    { (rendu par VxFreeAll) }
  If (VxEpml4 = 0) Or (Pdpt = 0) Or (Pd = 0) Or (VxNpts = 0) Or (VxDPt = 0) Or (VxDPg = 0) Then Exit;
  FillMem(VxEpml4, 4096, 0); FillMem(Pdpt, 4096, 0); FillMem(VxDPg, 4096, 0);
  MemL[0:VxEpml4] := Pdpt Or 7;
  For I := 0 To 3 Do MemL[0:Pdpt + I * 8] := (Pd + I * 4096) Or 7;
  For I := 0 To 511 Do
  Begin
    MemL[0:VxDPt + I * 8] := VxDPg Or $37; MemL[0:VxDPt + I * 8 + 4] := 0;
  End;
  For I := 0 To 2047 Do
  Begin
    If I < NPt Then MemL[0:Pd + I * 8] := (VxNpts + I * 4096) Or 7
    Else MemL[0:Pd + I * 8] := VxDPt Or 7;
    MemL[0:Pd + I * 8 + 4] := 0;
  End;
  For I := 0 To NPt * 512 - 1 Do
  Begin
    If I * 4096 < VxSize Then MemL[0:VxNpts + I * 8] := (VxMem + I * 4096) Or $37
    Else MemL[0:VxNpts + I * 8] := VxDPg Or $37;
    MemL[0:VxNpts + I * 8 + 4] := 0;
  End;
End;

Function VmxCreate : Boolean;
Var Rev, Ctl, Fx : LongInt;
Begin
  VmxCreate := False;
  VmxBuild;
  VxXon := PAlloc(4096); VxVmcs := PAlloc(4096);
  VxVmcb := VxVmcs; VxHsave := VxXon;               { (rendus par VxFreeAll) }
  If (VxXon = 0) Or (VxVmcs = 0) Then Exit;
  FillMem(VxXon, 4096, 0); FillMem(VxVmcs, 4096, 0);
  Rev := VxVmxLo And $7FFFFFFF;
  MemL[0:VxXon] := Rev; MemL[0:VxVmcs] := Rev;
  VmxBuildEpt;
  If VxEpml4 = 0 Then Exit;
  { activation par IA32_FEATURE_CONTROL si le BIOS ne l'a pas verrouille }
  VxRdMsr($3A);
  If (VxA And 1) = 0 Then VxWrMsr($3A, VxA Or 5, VxD);
  VxRdMsr($486); VxCr0Fix0 := VxA;
  VxRdMsr($487); VxCr0Fix1 := VxA;
  VxRdMsr($488); VxCr4Fix0 := VxA;
  VxRdMsr($489); VxCr4Fix1 := VxA;
  VxOldCr0 := GetCr0; VxOldCr4 := GetCr4;
  SetCr0((VxOldCr0 Or VxCr0Fix0) And VxCr0Fix1);
  SetCr4((VxOldCr4 Or VxCr4Fix0 Or $2000) And (VxCr4Fix1 Or $2000));
  VxPa[0] := VxXon; VxPa[1] := 0;
  VxCall(VxXonS);
  If (VxB And $41) <> 0 Then
  Begin
    VxWhy := 'VMXON refuse';
    SetCr4(VxOldCr4); SetCr0(VxOldCr0);
    Exit;
  End;
  VxVmxOn := 1;
  VxPa[0] := VxVmcs;
  VxCall(VxClearS);
  VxCall(VxPtrldS);
  If (VxB And $41) <> 0 Then
  Begin
    VxWhy := 'VMPTRLD refuse';
    Exit;
  End;
  VxLaunched := 0;
  { controles : interruptions externes et NMI ; HLT, E/S, MSR (sans
    table : tous interceptes), controles secondaires (EPT, invite sans
    restriction) }
  VxW($4000, VmxAdj(VmxCtlMsr($481, $48D), 1 Or 8));
  VxProcCtl := VmxAdj(VmxCtlMsr($482, $48E), (1 Shl 7) Or (1 Shl 24) Or LongInt($80000000));
  VxW($4002, VxProcCtl);
  VxW($401E, VmxAdj($48B, 2 Or $80));
  VxW($400C, VmxAdj(VmxCtlMsr($483, $48F), 0));
  VxW($4012, VmxAdj(VmxCtlMsr($484, $490), 0));
  VxW($4004, 0);                                    { exceptions }
  VxW($4006, 0); VxW($4008, 0);
  VxW($400A, 0);                                    { cibles de CR3 }
  VxW($400E, 0); VxW($4010, 0); VxW($4014, 0);
  Fx := 0;
  If (VxEptCap And $4000) <> 0 Then Fx := 6;
  VxW64($201A, VxEpml4 Or Fx Or (3 Shl 3), 0);      { pointeur EPT }
  { etat de l'hote }
  VxCall(VxSegS);
  VxW($0C00, $10); VxW($0C02, $08); VxW($0C04, VxHSel[3] And $FFF8);
  VxW($0C06, $10); VxW($0C08, $10); VxW($0C0A, $10);
  VxW($0C0C, VxHSel[0] And $FFF8);
  VxW($6C06, GdtBase($10)); VxW($6C08, GdtBase($10));
  VxW($6C0A, GdtBase(VxHSel[0]));
  VxW($6C0C, (VxGdtr[0] Shr 16) Or (VxGdtr[1] Shl 16));
  VxW($6C0E, (VxIdtr[0] Shr 16) Or (VxIdtr[1] Shl 16));
  VxW($4C00, 0); VxW($6C10, 0); VxW($6C12, 0);
  VxW($6C16, VxVmxExitA);
  VmxReset;
  VmxCreate := True;
End;

Procedure VmxDestroy;
Begin
  If VxVmxOn <> 0 Then
  Begin
    VxPa[0] := VxVmcs; VxPa[1] := 0;
    VxCall(VxClearS);
    VxCall(VxXoffS);
    SetCr4(VxOldCr4);
    SetCr0(VxOldCr0);
  End;
  VxVmxOn := 0;
  If VxEpml4 <> 0 Then PFree(VxEpml4);
  VxEpml4 := 0;
End;

{ registre general n (codage x86) de l'invite }
Function VmxGpr(N : LongInt) : LongInt;
Begin
  Case N Of
    0 : VmxGpr := VxGa;
    1 : VmxGpr := VxG[1];
    2 : VmxGpr := VxG[2];
    3 : VmxGpr := VxG[0];
    4 : VmxGpr := VxR($681C);
    5 : VmxGpr := VxG[5];
    6 : VmxGpr := VxG[3];
  Else
    VmxGpr := VxG[4];
  End;
End;

Procedure VmxSetGpr(N, V : LongInt);
Begin
  Case N Of
    0 : VxGa := V;
    1 : VxG[1] := V;
    2 : VxG[2] := V;
    3 : VxG[0] := V;
    4 : VxW($681C, V);
    5 : VxG[5] := V;
    6 : VxG[3] := V;
  Else
    VxG[4] := V;
  End;
End;

Procedure VmxSkip;
Begin
  VxW($681E, VxR($681E) + VxR($440C));
End;

Function VmxRun(F : LongInt) : LongInt;
Var R, Reason, Q, Irq, Loops, L, Sub, V, Info, N : LongInt;
    Real, Done, Injected : Boolean;
Begin
  VxGa := MemL[0:F + xEax];
  VxG[0] := MemL[0:F + xEbx]; VxG[1] := MemL[0:F + xEcx];
  VxG[2] := MemL[0:F + xEdx]; VxG[3] := MemL[0:F + xEsi];
  VxG[4] := MemL[0:F + xEdi]; VxG[5] := MemL[0:F + xEbp];
  If (MemL[0:F + xSet] And 4) <> 0 Then VmxReset;
  VxW($681C, MemL[0:F + xEsp]);
  VxW($681E, MemL[0:F + xEip]);
  VxW($6820, MemL[0:F + xFl] Or 2);
  If (MemL[0:F + xSet] And 1) <> 0 Then
  Begin
    Real := ((VxR($6800) And 1) = 0) Or ((MemL[0:F + xFl] And $20000) <> 0);
    If Real Then
    Begin
      VxW($0800, MemL[0:F + xEs] And $FFFF); VxW($6806, (MemL[0:F + xEs] And $FFFF) Shl 4);
      VxW($0802, MemL[0:F + xCs] And $FFFF); VxW($6808, (MemL[0:F + xCs] And $FFFF) Shl 4);
      VxW($0804, MemL[0:F + xSs] And $FFFF); VxW($680A, (MemL[0:F + xSs] And $FFFF) Shl 4);
      VxW($0806, MemL[0:F + xDs] And $FFFF); VxW($680C, (MemL[0:F + xDs] And $FFFF) Shl 4);
      VxW($0808, MemL[0:F + xFs] And $FFFF); VxW($680E, (MemL[0:F + xFs] And $FFFF) Shl 4);
      VxW($080A, MemL[0:F + xGs] And $FFFF); VxW($6810, (MemL[0:F + xGs] And $FFFF) Shl 4);
    End;
  End;
  MemL[0:F + xSet] := 0;
  VxW($6C00, GetCr0); VxW($6C02, GetCr3); VxW($6C04, GetCr4);
  Irq := MemL[0:F + xIrq];
  Injected := False;
  Loops := 0;
  R := VXE_INTR; Reason := 0;
  Repeat
    Done := True;
    { interruption demandee : injectee si l'invite l'accepte, sinon
      sortie a l'ouverture de la fenetre d'interruption }
    If (Irq >= 0) And Not Injected Then
    Begin
      If ((VxR($6820) And $200) <> 0) And ((VxR($4824) And 3) = 0) And
         (VxR($4016) >= 0) Then
      Begin
        VxW($4016, (Irq And $FF) Or LongInt($80000000));
        Injected := True;
        VxW($4002, VxProcCtl);
      End
      Else VxW($4002, VxProcCtl Or 4);
    End;
    asm
      fnsave VxFpuH
      frstor VxFpuG
    end;
    VxCall(VxVmxS);
    asm
      fnsave VxFpuG
      frstor VxFpuH
    end;
    Inc(VxTotal);
    Inc(Loops);
    If VxFailed <> 0 Then
    Begin
      R := VXE_FAIL; Reason := VxR($4400) Or $10000;
      VxWhy := 'VMLAUNCH/VMRESUME refuse (erreur ' + IntStr(VxR($4400)) + ')';
    End
    Else
    Begin
      VxLaunched := 1;
      Reason := VxR($4402);
      VxW($4016, 0);
      { evenement interrompu par la sortie : a reprendre }
      Info := VxR($4408);
      If Info < 0 Then
      Begin
        VxW($4016, Info And Not $1000);
        If (Info And $800) <> 0 Then VxW($4018, VxR($440A));
        N := (Info Shr 8) And 7;
        If (N = 4) Or (N = 5) Or (N = 6) Then VxW($401A, VxR($440C));
      End;
      If Reason < 0 Then R := VXE_FAIL
      Else
        Case Reason And $FFFF Of
          1 : R := VXE_INTR;
          0 : If ((VxR($4404) Shr 8) And 7) = 2 Then R := VXE_INTR Else R := VXE_EXC;
          2 : R := VXE_SHUT;
          7 : Begin                                 { fenetre d'interruption }
                VxW($4002, VxProcCtl);
                Done := False;
              End;
          10 : Begin                                { CPUID }
                 Inc(VxCnt[9]);
                 L := VxGa; Sub := VxG[1];
                 VxCpuid(L, Sub);
                 If L = 1 Then VxC := VxC And Not $20;
                 If L = LongInt($80000001) Then VxC := VxC And Not 4;
                 VxGa := VxA; VxG[0] := VxB; VxG[1] := VxC; VxG[2] := VxD;
                 VmxSkip;
                 Done := False;
               End;
          12 : R := VXE_HLT;
          13, 54 : Begin VmxSkip; Done := False; End;     { INVD, WBINVD }
          16 : Begin VxGa := Ticks; VxG[2] := 0; VmxSkip; Done := False; End;  { RDTSC }
          18..27, 50, 53 :                          { VMCALL, VMX : #UD }
               Begin
                 Inc(VxCnt[11]);
                 VxW($4016, 6 Or (3 Shl 8) Or LongInt($80000000));
                 Done := False;
               End;
          28 : Begin                                { MOV CR }
                 Q := VxR($6400);
                 N := (Q Shr 8) And 15;
                 Case (Q Shr 4) And 3 Of
                   0 : Begin
                         V := VmxGpr(N);
                         Case Q And 15 Of
                           0 : Begin
                                 VxW($6800, (V Or (VxCr0Fix0 And Not LongInt($80000001))) And VxCr0Fix1);
                                 VxW($6004, V);
                               End;
                           3 : VxW($6802, V);
                           4 : Begin
                                 VxW($6804, (V Or VxCr4Fix0) And VxCr4Fix1);
                                 VxW($6006, V);
                               End;
                         End;
                       End;
                   1 : Case Q And 15 Of
                         3 : VmxSetGpr(N, VxR($6802));
                       End;
                   2 : Begin
                         VxW($6800, VxR($6800) And Not 8);
                         VxW($6004, VxR($6004) And Not 8);
                       End;
                   3 : Begin
                         V := (Q Shr 16) And $F;
                         VxW($6800, (VxR($6800) And Not $E) Or (V And $E) Or (VxR($6800) And 1) Or (V And 1));
                         VxW($6004, (VxR($6004) And Not $F) Or V);
                       End;
                 End;
                 VmxSkip;
                 Done := False;
               End;
          30 : R := VXE_IO;
          31 : Begin                                { RDMSR }
                 Inc(VxCnt[10]);
                 VxGa := 0; VxG[2] := 0;
                 VmxSkip;
                 Done := False;
               End;
          32 : Begin Inc(VxCnt[10]); VmxSkip; Done := False; End;
          48 : R := VXE_NPF;
        Else
          R := VXE_OTHER;
        End;
    End;
    If Loops > 200 Then Done := True;
  Until Done;
  MemL[0:F + xEax] := VxGa;
  MemL[0:F + xEbx] := VxG[0]; MemL[0:F + xEcx] := VxG[1];
  MemL[0:F + xEdx] := VxG[2]; MemL[0:F + xEsi] := VxG[3];
  MemL[0:F + xEdi] := VxG[4]; MemL[0:F + xEbp] := VxG[5];
  MemL[0:F + xEsp] := VxR($681C);
  MemL[0:F + xEip] := VxR($681E);
  MemL[0:F + xFl] := VxR($6820);
  MemL[0:F + xEs] := VxR($0800); MemL[0:F + xEsB] := VxR($6806);
  MemL[0:F + xCs] := VxR($0802); MemL[0:F + xCsB] := VxR($6808);
  MemL[0:F + xSs] := VxR($0804); MemL[0:F + xSsB] := VxR($680A);
  MemL[0:F + xDs] := VxR($0806); MemL[0:F + xDsB] := VxR($680C);
  MemL[0:F + xFs] := VxR($0808); MemL[0:F + xFsB] := VxR($680E);
  MemL[0:F + xGs] := VxR($080A); MemL[0:F + xGsB] := VxR($6810);
  MemL[0:F + xCr0] := (VxR($6800) And Not VxR($6000)) Or (VxR($6004) And VxR($6000));
  MemL[0:F + xCr3] := VxR($6802);
  MemL[0:F + xCr4] := (VxR($6804) And Not VxR($6002)) Or (VxR($6006) And VxR($6002));
  MemL[0:F + xEfer] := 0;
  MemL[0:F + xCpl] := (VxR($4818) Shr 5) And 3;
  MemL[0:F + xCsA] := (VxR($4816) Shr 14) And 1;
  { une interruption injectee est livree a l'entree ; si la sortie l'a
    interrompue, elle est reprise (champ d'injection) a l'entree suivante }
  If Injected Then MemL[0:F + xIrq] := -1;
  MemL[0:F + xRaw] := Reason;
  MemL[0:F + xNext] := MemL[0:F + xEip];
  MemL[0:F + xInfo1] := 0;
  MemL[0:F + xInfo2] := 0;
  Case R Of
    VXE_IO :
      Begin
        Q := VxR($6400);
        { meme forme que EXITINFO1 de SVM : bit 0 lecture, 2 chaine,
          3 REP, 4/5/6 taille 8/16/32, 16-31 port }
        V := (Q And $FFFF0000);
        If (Q And 8) <> 0 Then V := V Or 1;
        If (Q And 16) <> 0 Then V := V Or 4;
        If (Q And 32) <> 0 Then V := V Or 8;
        Case Q And 7 Of
          0 : V := V Or 16;
          1 : V := V Or 32;
        Else
          V := V Or 64;
        End;
        { INS/OUTS : taille d'adresse (bit 7 A16, bit 8 A32 comme SVM),
          celle du segment de code (bit D des droits d'acces de CS) }
        If (Q And 16) <> 0 Then
        Begin
          If (VxR($4816) And $4000) <> 0 Then V := V Or $100 Else V := V Or $80;
        End;
        MemL[0:F + xInfo1] := V;
        MemL[0:F + xNext] := MemL[0:F + xEip] + VxR($440C);
      End;
    VXE_HLT : MemL[0:F + xNext] := MemL[0:F + xEip] + VxR($440C);
    VXE_NPF :
      Begin
        MemL[0:F + xInfo1] := VxR($6400);
        MemL[0:F + xInfo2] := VxR($2400);
      End;
    VXE_EXC : MemL[0:F + xInfo1] := VxR($4404);
  End;
  Inc(VxCnt[R]);
  MemL[0:F + xExit] := R;
  VmxRun := R;
End;

{ --- mode virtuel 8086 (plan B) ------------------------------------- }
{ L'invite s'execute en mode V86 dans la tache de l'appelant : l'entree
  0 du repertoire de pages designe une table dont les 256 premieres pages
  sont la memoire de l'invite (le reste des 4 Mo, noyau compris, reste a
  l'identique et inaccessible a l'anneau 3 : pas de zone haute HMA). Les
  fautes du mode V86 de cette tache arrivent a V86xTrap (souches de la
  partie 13b) ; la minuterie de l'hote detourne l'invite vers un HLT en
  F000:FF00 pour rendre la main a l'application a chaque top. }

Const
  VxTrampCs = $F000;
  VxTrampIp = $FF00;

Var
  VxPt86, VxEnterS, VxLeaveS, VxKEsp, VxE0P, VxAppF, VxExitR, VxOldE0 : LongInt;
  VxImg : Array[0..16] Of LongInt;
  VxVIF, VxDeliv : Boolean;
  VxPend : LongInt;

Procedure V86xBuild;
Var A, K : LongInt;
Begin
  If VxEnterS <> 0 Then Exit;
  If VmPd = 0 Then VmPd := PageDir;
  VmBuildStubs;
  A := KAlloc(256);
  { entree : EAX = VxImg (meme forme que VmEnterS, pile et ESP0 propres) }
  VxEnterS := A;
  PutB(A, $55); PutB(A, $53); PutB(A, $56); PutB(A, $57);
  PutB(A, $89); PutB(A, $25); PutD(A, LongInt(@VxKEsp));
  PutB(A, $89); PutB(A, $25); PutD(A, TssBase + 4);
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@VxE0P));
  PutB(A, $89); PutB(A, $22);                       { mov [edx],esp }
  PutB(A, $B9); PutD(A, 9);
  PutB(A, $8D); PutB(A, $70); PutB(A, 64);          { lea esi,[eax+64] }
  PutB(A, $FF); PutB(A, $36);                       { push [esi] }
  PutB(A, $83); PutB(A, $EE); PutB(A, 4);           { sub esi,4 }
  PutB(A, $E2); PutB(A, $F9);                       { loop }
  For K := 1 To 4 Do
  Begin
    PutB(A, $6A); PutB(A, 0);                       { push 0 }
  End;
  PutB(A, $B9); PutD(A, 8);
  PutB(A, $FF); PutB(A, $36);
  PutB(A, $83); PutB(A, $EE); PutB(A, 4);
  PutB(A, $E2); PutB(A, $F9);
  PutB(A, $FF); PutB(A, $35); PutD(A, LongInt(@VmPd));
  PutB(A, $C7); PutB(A, $05); PutD(A, LongInt(@VmPad)); PutD(A, 0);
  VmJmp(A, VmExitL);
  { sortie : retour de l'appel d'entree }
  VxLeaveS := A;
  PutB(A, $FA);
  PutB(A, $8B); PutB(A, $25); PutD(A, LongInt(@VxKEsp));
  PutB(A, $5F); PutB(A, $5E); PutB(A, $5B); PutB(A, $5D);
  PutB(A, $C3);
End;

Function V86xCreate : Boolean;
Var I : LongInt;
Begin
  V86xCreate := False;
  V86xBuild;
  VxPt86 := PAlloc(4096);
  If VxPt86 = 0 Then Exit;
  VxNpd := VxPt86;                                  { (rendu par VxFreeAll) }
  For I := 0 To 1023 Do
    If I < 256 Then MemL[0:VxPt86 + I * 4] := (VxMem + I * 4096) Or 7
    Else MemL[0:VxPt86 + I * 4] := (I Shl 12) Or 3;
  VxVIF := False; VxPend := -1;
  V86xCreate := True;
End;

Procedure V86xDestroy;
Begin
  VxPt86 := 0;
End;

{ pile de l'invite (16 bits) }
Procedure V86Push(F, V : LongInt);
Var Sp : LongInt;
Begin
  Sp := (MemL[0:F + 60] - 2) And $FFFF;
  MemL[0:F + 60] := (MemL[0:F + 60] And LongInt($FFFF0000)) Or Sp;
  MemW[0:VxMem + ((MemL[0:F + 64] And $FFFF) Shl 4) + Sp] := V And $FFFF;
End;

Function V86Pop(F : LongInt) : LongInt;
Var Sp : LongInt;
Begin
  Sp := MemL[0:F + 60] And $FFFF;
  V86Pop := MemW[0:VxMem + ((MemL[0:F + 64] And $FFFF) Shl 4) + Sp];
  MemL[0:F + 60] := (MemL[0:F + 60] And LongInt($FFFF0000)) Or ((Sp + 2) And $FFFF);
End;

Function V86Flags(F : LongInt) : LongInt;
Var Fl : LongInt;
Begin
  Fl := MemL[0:F + 56] And Not ($3200);
  If VxVIF Then Fl := Fl Or $200;
  V86Flags := Fl;
End;

Procedure V86SetFl(F, V, Mask : LongInt);
Begin
  VxVIF := (V And $200) <> 0;
  V := V And Not $7200;
  MemL[0:F + 56] := (MemL[0:F + 56] And Not Mask) Or (V And Mask) Or $20202;
End;

{ interruption n reflechie par la table des vecteurs de l'invite }
Procedure V86Reflect(F, N, RetIp : LongInt);
Begin
  V86Push(F, V86Flags(F));
  V86Push(F, MemL[0:F + 52]);
  V86Push(F, RetIp);
  VxVIF := False;
  MemL[0:F + 56] := MemL[0:F + 56] And Not $100;    { TF }
  MemL[0:F + 48] := MemW[0:VxMem + N * 4];
  MemL[0:F + 52] := MemW[0:VxMem + N * 4 + 2];
End;

Procedure V86Deliver(F : LongInt);
Begin
  If (VxPend >= 0) And VxVIF Then
  Begin
    V86Reflect(F, VxPend, MemL[0:F + 48] And $FFFF);
    VxPend := -1;
    VxDeliv := True;
  End;
End;

{ fin de l'execution : etat de l'invite -> cadre de l'application }
Procedure V86xLeave(F, R : LongInt);
Var A, S : LongInt;
Begin
  A := VxAppF;
  MemL[0:A + xEdi] := MemL[0:F]; MemL[0:A + xEsi] := MemL[0:F + 4];
  MemL[0:A + xEbp] := MemL[0:F + 8]; MemL[0:A + xEbx] := MemL[0:F + 16];
  MemL[0:A + xEdx] := MemL[0:F + 20]; MemL[0:A + xEcx] := MemL[0:F + 24];
  MemL[0:A + xEax] := MemL[0:F + 28];
  MemL[0:A + xEip] := MemL[0:F + 48] And $FFFF;
  MemL[0:A + xCs] := MemL[0:F + 52] And $FFFF;
  MemL[0:A + xFl] := V86Flags(F) And Not $20000;
  MemL[0:A + xEsp] := MemL[0:F + 60] And $FFFF;
  MemL[0:A + xSs] := MemL[0:F + 64] And $FFFF;
  MemL[0:A + xEs] := MemL[0:F + 68] And $FFFF;
  MemL[0:A + xDs] := MemL[0:F + 72] And $FFFF;
  MemL[0:A + xFs] := MemL[0:F + 76] And $FFFF;
  MemL[0:A + xGs] := MemL[0:F + 80] And $FFFF;
  MemL[0:A + xCsB] := MemL[0:A + xCs] Shl 4; MemL[0:A + xDsB] := MemL[0:A + xDs] Shl 4;
  MemL[0:A + xEsB] := MemL[0:A + xEs] Shl 4; MemL[0:A + xSsB] := MemL[0:A + xSs] Shl 4;
  MemL[0:A + xFsB] := MemL[0:A + xFs] Shl 4; MemL[0:A + xGsB] := MemL[0:A + xGs] Shl 4;
  MemL[0:A + xCr0] := $10; MemL[0:A + xCr3] := 0; MemL[0:A + xCr4] := 0;
  MemL[0:A + xCpl] := 0; MemL[0:A + xEfer] := 0; MemL[0:A + xCsA] := 0;
  MemL[0:A + xExit] := R;
  If VxDeliv Then MemL[0:A + xIrq] := -1;
  VxExitR := R;
  Inc(VxCnt[R]);
  Inc(VxTotal);
  S := VxLeaveS;
  asm
    mov eax,S
    jmp eax
  end;
End;

{ E/S : forme de EXITINFO1 de SVM }
Procedure V86Io(F, Port_, In_, Size, Len : LongInt);
Var A : LongInt;
Begin
  A := VxAppF;
  MemL[0:A + xInfo1] := (Port_ Shl 16) Or In_ Or (8 Shl Size);
  MemL[0:A + xNext] := (MemL[0:F + 48] + Len) And $FFFF;
  MemL[0:A + xRaw] := $7B;
  V86xLeave(F, VXE_IO);
End;

{ faute du mode V86 de la machine de VIRTUAL.EXE (interruptions masquees) }
Procedure V86xTrap(F : LongInt);
Var Lin, Op, Len, Ip, O32, V, P : LongInt; Pre : Boolean;
Begin
  VmPad := 0;
  Ip := MemL[0:F + 48] And $FFFF;
  MemL[0:VxAppF + xRaw] := VmVec;
  MemL[0:VxAppF + xInfo1] := VmErrCode;
  MemL[0:VxAppF + xInfo2] := 0;
  Case VmVec Of
    13 : ;
    14 : Begin
           MemL[0:VxAppF + xInfo1] := 14;
           MemL[0:VxAppF + xInfo2] := GetCr2;
           V86xLeave(F, VXE_EXC);
         End;
    0, 1, 3, 4, 5, 6, 7, 12, 17 :
      Begin
        V86Reflect(F, VmVec, Ip);
        Exit;
      End;
  Else
    MemL[0:VxAppF + xInfo1] := VmVec;
    V86xLeave(F, VXE_EXC);
  End;
  Lin := ((MemL[0:F + 52] And $FFFF) Shl 4) + Ip;
  Len := 0; O32 := 0;
  Repeat
    Op := Mem[0:VxMem + Lin + Len];
    Pre := Op In [$26, $2E, $36, $3E, $64, $65, $66, $67, $F0, $F2, $F3];
    If Op = $66 Then O32 := 1;
    If Pre Then Inc(Len);
  Until Not Pre Or (Len > 6);
  Inc(Len);
  Case Op Of
    $FA : Begin VxVIF := False; MemL[0:F + 48] := (Ip + Len) And $FFFF; End;
    $FB : Begin VxVIF := True; MemL[0:F + 48] := (Ip + Len) And $FFFF; End;
    $9C : Begin
            MemL[0:F + 48] := (Ip + Len) And $FFFF;
            V := V86Flags(F);
            If O32 <> 0 Then
            Begin
              V86Push(F, V Shr 16);
            End;
            V86Push(F, V);
          End;
    $9D : Begin
            MemL[0:F + 48] := (Ip + Len) And $FFFF;
            V := V86Pop(F);
            If O32 <> 0 Then
            Begin
              P := V86Pop(F);
              V := V Or ((P And $24) Shl 16);
              V86SetFl(F, V, $244FD5);
            End
            Else V86SetFl(F, V, $4FD5);
          End;
    $CD : Begin
            V := Mem[0:VxMem + Lin + Len];
            V86Reflect(F, V, (Ip + Len + 1) And $FFFF);
          End;
    $CC : V86Reflect(F, 3, (Ip + Len) And $FFFF);
    $CE : If (MemL[0:F + 56] And $800) <> 0 Then V86Reflect(F, 4, (Ip + Len) And $FFFF)
          Else MemL[0:F + 48] := (Ip + Len) And $FFFF;
    $CF : Begin
            If O32 <> 0 Then
            Begin
              V := V86Pop(F); V86Pop(F);
              MemL[0:F + 48] := V;
              MemL[0:F + 52] := V86Pop(F); V86Pop(F);
              V := V86Pop(F); P := V86Pop(F);
              V86SetFl(F, V Or ((P And $24) Shl 16), $244FD5);
            End
            Else
            Begin
              MemL[0:F + 48] := V86Pop(F);
              MemL[0:F + 52] := V86Pop(F);
              V86SetFl(F, V86Pop(F), $4FD5);
            End;
          End;
    $F4 : Begin
            If VxTramp And ((MemL[0:F + 52] And $FFFF) = VxTrampCs) And (Ip = VxTrampIp) Then
            Begin
              VxTramp := False;
              MemL[0:F + 48] := VxSavIp;
              MemL[0:F + 52] := VxSavCs;
              MemL[0:VxAppF + xRaw] := $60;
              V86xLeave(F, VXE_INTR);
            End;
            MemL[0:VxAppF + xNext] := (Ip + Len) And $FFFF;
            MemL[0:VxAppF + xRaw] := $78;
            V86xLeave(F, VXE_HLT);
          End;
    $E4 : V86Io(F, Mem[0:VxMem + Lin + Len], 1, 0, Len + 1);
    $E5 : V86Io(F, Mem[0:VxMem + Lin + Len], 1, 1 + O32, Len + 1);
    $E6 : V86Io(F, Mem[0:VxMem + Lin + Len], 0, 0, Len + 1);
    $E7 : V86Io(F, Mem[0:VxMem + Lin + Len], 0, 1 + O32, Len + 1);
    $EC : V86Io(F, MemL[0:F + 20] And $FFFF, 1, 0, Len);
    $ED : V86Io(F, MemL[0:F + 20] And $FFFF, 1, 1 + O32, Len);
    $EE : V86Io(F, MemL[0:F + 20] And $FFFF, 0, 0, Len);
    $EF : V86Io(F, MemL[0:F + 20] And $FFFF, 0, 1 + O32, Len);
  Else
    { autre faute de protection : interruption 0Dh du mode reel }
    MemL[0:VxAppF + xInfo1] := 13;
    MemL[0:VxAppF + xInfo2] := Op;
    V86xLeave(F, VXE_EXC);
  End;
  V86Deliver(F);
End;

Function V86xRun(F : LongInt) : LongInt;
Var Irq, S, A, Fl : LongInt;
Begin
  VxAppF := F;
  If (MemL[0:F + xSet] And 4) <> 0 Then
  Begin
    VxVIF := False; VxPend := -1;
  End;
  MemL[0:F + xSet] := 0;
  Fl := MemL[0:F + xFl];
  VxVIF := (Fl And $200) <> 0;
  VxImg[0] := MemL[0:F + xEdi]; VxImg[1] := MemL[0:F + xEsi];
  VxImg[2] := MemL[0:F + xEbp]; VxImg[3] := 0;
  VxImg[4] := MemL[0:F + xEbx]; VxImg[5] := MemL[0:F + xEdx];
  VxImg[6] := MemL[0:F + xEcx]; VxImg[7] := MemL[0:F + xEax];
  VxImg[8] := MemL[0:F + xEip] And $FFFF;
  VxImg[9] := MemL[0:F + xCs] And $FFFF;
  VxImg[10] := (Fl And Not $7200) Or $20202;
  VxImg[11] := MemL[0:F + xEsp] And $FFFF;
  VxImg[12] := MemL[0:F + xSs] And $FFFF;
  VxImg[13] := MemL[0:F + xEs] And $FFFF;
  VxImg[14] := MemL[0:F + xDs] And $FFFF;
  VxImg[15] := MemL[0:F + xFs] And $FFFF;
  VxImg[16] := MemL[0:F + xGs] And $FFFF;
  MemL[0:F + xInfo1] := 0; MemL[0:F + xInfo2] := 0; MemL[0:F + xNext] := 0;
  Mem[0:VxMem + VxTrampCs * 16 + VxTrampIp] := $F4;
  VxDeliv := False;
  Irq := MemL[0:F + xIrq];
  VxPend := Irq;
  If (Irq >= 0) And VxVIF Then
  Begin
    { livree tout de suite : cadre fictif sur la pile de l'invite }
    S := (VxImg[11] - 6) And $FFFF;
    A := VxMem + (VxImg[12] Shl 4);
    MemW[0:A + ((S + 4) And $FFFF)] := (VxImg[10] And Not $33000) Or $200 And $FFFF;
    MemW[0:A + ((S + 2) And $FFFF)] := VxImg[9];
    MemW[0:A + S] := VxImg[8];
    VxImg[11] := S;
    VxImg[8] := MemW[0:VxMem + Irq * 4];
    VxImg[9] := MemW[0:VxMem + Irq * 4 + 2];
    VxImg[10] := VxImg[10] And Not $100;
    VxVIF := False; VxPend := -1; VxDeliv := True;
  End;
  VxOldE0 := TkEsp0[CurTask];
  VxE0P := LongInt(@TkEsp0[CurTask]);
  VxTask := CurTask;
  VxTramp := False;
  asm
    cli
  end;
  MemL[0:PageDir] := VxPt86 Or 7;
  FlushTlb;
  VxV86On := True;
  A := LongInt(@VxImg);
  S := VxEnterS;
  asm
    mov eax,A
    mov ecx,S
    call ecx
  end;
  VxV86On := False;
  VxTramp := False;
  MemL[0:PageDir] := CurPde;
  FlushTlb;
  TkEsp0[CurTask] := VxOldE0;
  asm
    sti
  end;
  V86xRun := VxExitR;
End;

{ --- commun ---------------------------------------------------------- }

Procedure VxFreeAll;
Begin
  If VxMethod = VXM_SVM Then SvmDestroy;
  If VxMethod = VXM_VMX Then VmxDestroy;
  If VxMethod = VXM_V86 Then V86xDestroy;
  If VxVmcb <> 0 Then PFree(VxVmcb);
  If VxHsave <> 0 Then PFree(VxHsave);
  If VxHVmcb <> 0 Then PFree(VxHVmcb);
  If VxIopm <> 0 Then PFree(VxIopm);
  If VxMsrpm <> 0 Then PFree(VxMsrpm);
  If VxNpd <> 0 Then PFree(VxNpd);
  If VxNpts <> 0 Then PFree(VxNpts);
  If VxDPt <> 0 Then PFree(VxDPt);
  If VxDPg <> 0 Then PFree(VxDPg);
  If VxMem <> 0 Then PFree(VxMem);
  VxVmcb := 0; VxHsave := 0; VxHVmcb := 0; VxIopm := 0; VxMsrpm := 0;
  VxNpd := 0; VxNpts := 0; VxDPt := 0; VxDPg := 0; VxMem := 0; VxSize := 0;
  VxMethod := VXM_NONE; VxOwner := -1;
End;

Function VxCreate(Size, Method : LongInt) : LongInt;
Var Ok : Boolean;
Begin
  VxCreate := 0;
  VxProbe;
  If VxMethod <> VXM_NONE Then
  Begin
    If (VxOwner >= 0) And (VxOwner < MaxProcs) And (VxOwner <> CurProc) And Procs[VxOwner].Used Then Exit;
    VxFreeAll;
  End;
  If Method = 0 Then Method := VxBest;
  If (Method = VXM_SVM) And (VxBest <> VXM_SVM) Then Exit;
  If (Method = VXM_VMX) And (VxBest <> VXM_VMX) Then Exit;
  If (Method < VXM_SVM) Or (Method > VXM_V86) Then Exit;
  Size := (Size + 4095) And Not 4095;
  If Size < $110000 Then Size := $110000;
  If Size > $10000000 Then Exit;
  VxMem := PAlloc(Size);
  If VxMem = 0 Then Exit;
  VxSize := Size;
  FillMem(VxMem, Size, 0);
  MoveMem(LongInt(@FpuInit), LongInt(@VxFpuG), 108);
  VxMethod := Method;
  Case Method Of
    VXM_SVM : Ok := SvmCreate;
    VXM_VMX : Ok := VmxCreate;
  Else
    Ok := V86xCreate;
  End;
  If Not Ok Then
  Begin
    VxFreeAll;
    Exit;
  End;
  VxOwner := CurProc;
  VxCreate := VxMem;
End;

{ ligne A20 de l'invite (8042, port 92h, INT 15h 24xxh) : fermee, les
  adresses 100000h-10FFFFh retombent sur 0-FFFFh comme sur un PC ; les
  entrees des tables imbriquees (NPT) ou EPT de ces 16 pages changent, le
  TLB de l'invite est vide a l'entree suivante }
Function VxA20(On : LongInt) : LongInt;
Var I, Pg, T : LongInt;
Begin
  VxA20 := 0;
  If (VxMem = 0) Or (VxNpts = 0) Or (VxSize < $110000) Then Exit;
  For I := 256 To 271 Do
  Begin
    If On <> 0 Then Pg := VxMem + I * 4096 Else Pg := VxMem + (I - 256) * 4096;
    If VxMethod = VXM_SVM Then MemL[0:VxNpts + I * 4] := Pg Or 7
    Else If VxMethod = VXM_VMX Then
    Begin
      MemL[0:VxNpts + I * 8] := Pg Or $37;
      MemL[0:VxNpts + I * 8 + 4] := 0;
    End;
  End;
  If VxMethod = VXM_SVM Then Mem[0:VxVmcb + $5C] := 1;
  If VxMethod = VXM_VMX Then
  Begin
    VxInvDesc[0] := VxEpml4 Or 6 Or (3 Shl 3);
    If (VxEptCap And $4000) = 0 Then VxInvDesc[0] := VxEpml4 Or (3 Shl 3);
    VxInvDesc[1] := 0; VxInvDesc[2] := 0; VxInvDesc[3] := 0;
    T := 1;
    If (VxEptCap And $02000000) = 0 Then T := 2;
    VxInvType := T;
    VxCall(VxInvS);
  End;
  VxA20 := 1;
End;

{ fenetre VGA A0000h-AFFFFh de l'invite (KrnVirt 7) : absente (On <> 0)
  tant que l'invite est dans un mode planaire 16 couleurs, pour que chaque
  acces sorte vers l'application (defaut de page en V86, sortie NPF des
  tables imbriquees ou EPT) qui emule l'instruction ; presente sinon }
Function VxVgaTrap(On : LongInt) : LongInt;
Var I, Pg, T : LongInt;
Begin
  VxVgaTrap := 0;
  If VxMem = 0 Then Exit;
  For I := $A0 To $AF Do
  Begin
    Pg := VxMem + I * 4096;
    If VxMethod = VXM_SVM Then
    Begin
      If VxNpts = 0 Then Exit;
      If On <> 0 Then MemL[0:VxNpts + I * 4] := 0 Else MemL[0:VxNpts + I * 4] := Pg Or 7;
    End
    Else If VxMethod = VXM_VMX Then
    Begin
      If VxNpts = 0 Then Exit;
      If On <> 0 Then MemL[0:VxNpts + I * 8] := 0 Else MemL[0:VxNpts + I * 8] := Pg Or $37;
      MemL[0:VxNpts + I * 8 + 4] := 0;
    End
    Else If VxPt86 <> 0 Then
    Begin
      { V86 : le TLB est vide a chaque entree (V86xRun) }
      If On <> 0 Then MemL[0:VxPt86 + I * 4] := Pg Or 6 Else MemL[0:VxPt86 + I * 4] := Pg Or 7;
    End;
  End;
  If VxMethod = VXM_SVM Then Mem[0:VxVmcb + $5C] := 1;
  If VxMethod = VXM_VMX Then
  Begin
    VxInvDesc[0] := VxEpml4 Or 6 Or (3 Shl 3);
    If (VxEptCap And $4000) = 0 Then VxInvDesc[0] := VxEpml4 Or (3 Shl 3);
    VxInvDesc[1] := 0; VxInvDesc[2] := 0; VxInvDesc[3] := 0;
    T := 1;
    If (VxEptCap And $02000000) = 0 Then T := 2;
    VxInvType := T;
    VxCall(VxInvS);
  End;
  VxVgaTrap := 1;
End;

{ --- Xen : page d'hypercalls et appel (KrnVirt 20 et 21) --- }
Var
  XenPage, XenBase, XenMsr, XenPages, XenVer, XenCallS, XenTarget, XenRes : LongInt;
  XenArg : Array[0..4] Of LongInt;

Function XenProbe : LongInt;
Var K, A : LongInt;
Begin
  XenProbe := XenVer;
  If XenPage <> 0 Then Exit;
  VxBuild;
  VxCall(VxIdS);
  If VxA = 0 Then Exit;                              { CPUID absent }
  { hyperviseur annonce (CPUID 1, ECX bit 31) }
  VxCpuid(1, 0);
  If (VxC And $80000000) = 0 Then Exit;
  XenBase := 0;
  K := 0;
  While (K < 256) And (XenBase = 0) Do
  Begin
    VxCpuid($40000000 + K * $100, 0);
    If (VxB = $566E6558) And (VxC = $65584D4D) And (VxD = $4D4D566E) And (VxA - ($40000000 + K * $100) >= 2) Then
      XenBase := $40000000 + K * $100;
    Inc(K);
  End;
  If XenBase = 0 Then Exit;
  VxCpuid(XenBase + 1, 0);
  XenVer := VxA;
  VxCpuid(XenBase + 2, 0);
  XenPages := VxA; XenMsr := VxB;
  If (XenPages < 1) Or (XenPages > 4) Then XenPages := 1;
  A := KAlloc(XenPages * 4096 + 4096);
  If A = 0 Then
  Begin
    XenVer := 0;
    Exit;
  End;
  XenPage := (A + 4095) And Not 4095;
  For K := 0 To XenPages - 1 Do VxWrMsr(XenMsr, XenPage + K * 4096, 0);
  { souche : arguments, appel de l'entree du numero, resultat }
  A := KAlloc(64);
  XenCallS := A;
  PutB(A, $53); PutB(A, $56); PutB(A, $57); PutB(A, $55);
  PutB(A, $8B); PutB(A, $1D); PutD(A, LongInt(@XenArg[0]));
  PutB(A, $8B); PutB(A, $0D); PutD(A, LongInt(@XenArg[1]));
  PutB(A, $8B); PutB(A, $15); PutD(A, LongInt(@XenArg[2]));
  PutB(A, $8B); PutB(A, $35); PutD(A, LongInt(@XenArg[3]));
  PutB(A, $8B); PutB(A, $3D); PutD(A, LongInt(@XenArg[4]));
  PutB(A, $FF); PutB(A, $15); PutD(A, LongInt(@XenTarget));      { call [XenTarget] }
  PutB(A, $A3); PutD(A, LongInt(@XenRes));
  PutB(A, $5D); PutB(A, $5F); PutB(A, $5E); PutB(A, $5B);
  PutB(A, $C3);
  KLog('Xen ' + IntStr(XenVer Shr 16) + '.' + IntStr(XenVer And $FFFF) + ' : page d''hypercalls en ' +
       HexStr(XenPage, 8) + 'h (MSR ' + HexStr(XenMsr, 8) + 'h).');
  XenProbe := XenVer;
End;

Function XenCall(P : LongInt) : LongInt;
Var K : LongInt;
Begin
  XenCall := -38;                                    { -ENOSYS }
  If (XenPage = 0) Or (P = 0) Then Exit;
  If (MemL[0:P] < 0) Or (MemL[0:P] >= 128) Then Exit;
  XenTarget := XenPage + MemL[0:P] * 32;
  For K := 0 To 4 Do XenArg[K] := MemL[0:P + 4 + K * 4];
  VxCall(XenCallS);
  XenCall := XenRes;
End;

Function KrnVirt(Op, P1, P2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  KrnVirt := 0;
  Case Op Of
    0 : Begin
          VxProbe;
          If P1 <> 0 Then VxInfo(P1);
          KrnVirt := VxBest;
        End;
    1 : KrnVirt := VxCreate(P1, P2);
    2 : If (VxMethod <> VXM_NONE) And (P1 <> 0) Then
        Begin
          Case VxMethod Of
            VXM_SVM : I := SvmRun(P1);
            VXM_VMX : I := VmxRun(P1);
          Else
            I := V86xRun(P1);
          End;
          KrnVirt := I;
          { un programme de PM n'est pas preempte : la tache de la machine
            cede le processeur a la fin de sa tranche (30 ms) }
          If (I = VXE_INTR) And (NTasks > 1) And (Ticks - SliceStart >= 3) Then Yield;
        End
        Else KrnVirt := VXE_FAIL;
    3 : Begin
          If VxMethod <> VXM_NONE Then VxFreeAll;
          KrnVirt := 1;
        End;
    4 : If (VmFontBuf <> 0) And (P1 <> 0) Then
        Begin
          MoveMem(VmFontBuf, P1, 4096);
          KrnVirt := 1;
        End;
    5 : Begin
          For I := 0 To 15 Do VxCnt[I] := 0;
          VxTotal := 0;
        End;
    6 : KrnVirt := VxA20(P1);
    7 : KrnVirt := VxVgaTrap(P1);
   20 : Begin
          KrnVirt := XenProbe;
          If (P1 <> 0) And (XenPage <> 0) Then
          Begin
            MemL[0:P1] := XenBase; MemL[0:P1 + 4] := XenMsr; MemL[0:P1 + 8] := XenPage;
            MemL[0:P1 + 12] := XenPages;
          End;
        End;
   21 : KrnVirt := XenCall(P1);
  End;
End;

{ ==================================================================== }
{ Partie 25 - Ecran de demarrage graphique                             }
{ ==================================================================== }
{ Demarrage du disque dur : au lieu des messages de la console, une    }
{ boite de dialogue en 640 x 480 x 16 couleurs (mode 12h du BIOS) avec }
{ le logo d'OS/2-0, la liste des etapes (case cochee en vert une fois  }
{ terminee, fleche devant l'etape en cours) et une progression faite   }
{ de cercles qui se remplissent. Les messages continuent d'aller au   }
{ port serie et dans l'ecran texte de la session 0 (pages B8000h       }
{ redirigees vers son tampon) : Echap, une erreur du noyau (SYS...,    }
{ OS2KRNL:), une exception ou un programme en mode texte qui lit le    }
{ clavier ramenent la console texte avec tout le journal. L'ecran      }
{ reste jusqu'a ce que Presentation Manager prenne la main (KrnSesCtl  }
{ 5). SET BOOTSCREEN=TEXTE dans CONFIG.SYS : console seulement. Le     }
{ dessin se fait dans un tampon d'un octet par point, recopie par      }
{ plans dans la memoire de la carte VGA (zones modifiees seulement).   }
{ ==================================================================== }

{ --- Logo : debut (bloc ecrit par TOOLS/MKLOGO.PY, ne pas modifier a la main) --- }
{ Logo de l'ecran de demarrage (fabrique par TOOLS/MKLOGO.PY depuis
  IMAGE/LOGO_OS2ZERO.png) : 128 x 172 points, 4 bits par point (deux
  points par octet, le premier dans les bits forts), palette de 16
  couleurs (rouge, vert, bleu sur 8 bits). }

Const
  SplLogoW = 128;
  SplLogoH = 172;
  SplPal : Array[0..47] Of Byte = (
    0, 0, 0, 0, 0, 128, 0, 128, 0, 192, 192, 192,
    128, 128, 128, 255, 255, 255, 20, 28, 36, 36, 48, 60,
    10, 18, 28, 64, 80, 93, 38, 83, 120, 49, 116, 166,
    102, 152, 170, 68, 170, 203, 112, 212, 229, 179, 239, 246);
  SplLogo : Array[0..11007] Of Byte = (
    $99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,
    $99,$99,$99,$99,$99,$99,$99,$49,$99,$99,$99,$99,$99,$4A,$99,$94,$99,$99,$49,$99,
    $99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,
    $99,$97,$99,$79,$97,$97,$97,$99,$79,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,
    $49,$99,$94,$94,$99,$4A,$49,$B9,$49,$4A,$4A,$9B,$94,$A4,$B4,$B4,$A4,$A9,$4A,$4A,
    $94,$A9,$A9,$4A,$94,$A9,$49,$99,$4A,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,
    $99,$79,$97,$97,$97,$99,$79,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,
    $99,$99,$94,$A9,$99,$4A,$99,$A9,$B9,$99,$99,$49,$9B,$99,$A4,$94,$A9,$B9,$99,$9A,
    $4A,$94,$A9,$B4,$9A,$49,$4A,$99,$4A,$99,$A9,$9A,$99,$99,$94,$A9,$99,$99,$99,$99,
    $99,$99,$99,$99,$79,$99,$99,$99,$99,$97,$97,$99,$97,$99,$97,$99,$79,$99,$99,$99,
    $99,$99,$99,$99,$94,$9A,$99,$94,$A9,$94,$94,$94,$99,$49,$B9,$9B,$94,$9B,$9B,$9A,
    $9B,$99,$B9,$B9,$A9,$B9,$A4,$9A,$9B,$9B,$99,$4A,$99,$94,$99,$49,$94,$99,$B9,$94,
    $99,$99,$99,$99,$99,$99,$99,$99,$99,$97,$99,$79,$79,$99,$79,$79,$99,$97,$99,$99,
    $99,$99,$99,$99,$99,$99,$99,$99,$9A,$99,$49,$99,$94,$A9,$A9,$99,$94,$A9,$94,$99,
    $4A,$9B,$99,$B9,$B9,$A9,$A9,$AA,$AA,$9A,$AA,$AA,$A9,$A9,$B9,$A9,$B9,$B9,$9A,$99,
    $B9,$99,$94,$99,$A9,$99,$99,$99,$99,$99,$99,$79,$97,$99,$99,$99,$97,$97,$99,$79,
    $97,$99,$97,$97,$99,$79,$99,$99,$99,$99,$49,$99,$99,$99,$99,$99,$99,$99,$49,$B9,
    $99,$49,$9A,$9B,$9A,$A9,$AA,$9A,$9A,$AB,$4B,$C4,$CC,$B4,$AA,$9A,$AA,$AA,$A9,$B9,
    $99,$94,$A4,$99,$99,$99,$99,$99,$99,$4A,$99,$99,$99,$99,$99,$99,$99,$97,$97,$97,
    $99,$99,$79,$97,$99,$79,$99,$99,$99,$99,$97,$99,$99,$99,$99,$99,$49,$99,$9B,$94,
    $A9,$49,$99,$49,$4A,$9B,$9B,$9A,$A9,$AA,$BC,$CC,$EF,$FF,$FF,$FF,$FF,$FF,$FF,$FE,
    $3C,$CB,$9A,$9A,$AB,$9A,$9A,$A4,$94,$99,$4A,$99,$99,$99,$99,$99,$99,$99,$99,$99,
    $79,$99,$99,$99,$79,$79,$79,$79,$97,$99,$79,$97,$99,$79,$99,$99,$99,$99,$99,$99,
    $99,$9B,$99,$99,$99,$9A,$94,$A9,$A9,$A9,$A9,$AA,$BC,$E3,$FF,$FF,$FF,$FE,$FE,$FE,
    $FE,$FF,$FF,$FF,$FF,$FF,$FE,$CA,$9A,$9A,$A9,$A9,$B9,$A9,$99,$99,$4A,$99,$99,$99,
    $99,$99,$99,$79,$99,$79,$79,$79,$97,$99,$97,$99,$99,$97,$99,$99,$99,$99,$99,$99,
    $99,$99,$99,$B9,$99,$99,$49,$99,$4A,$94,$A9,$A9,$B9,$AA,$AC,$CF,$FF,$FF,$FE,$FE,
    $EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EF,$EF,$FF,$FF,$FC,$CA,$9A,$9A,$99,$94,$A9,$99,
    $99,$99,$99,$B9,$99,$99,$99,$99,$99,$99,$99,$97,$99,$97,$99,$79,$97,$99,$97,$97,
    $99,$79,$99,$99,$99,$99,$99,$99,$49,$99,$99,$49,$99,$99,$B9,$A9,$AA,$BC,$FF,$FF,
    $FE,$FE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EF,$FF,$FF,$CB,$9A,
    $AA,$AA,$99,$4A,$99,$99,$A4,$99,$99,$99,$99,$99,$79,$79,$79,$79,$97,$97,$97,$99,
    $99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$94,$99,$9A,$94,$A9,$9A,$9A,
    $B3,$FF,$FF,$EE,$EE,$EE,$EE,$EE,$EE,$FE,$EF,$EF,$EF,$EE,$EE,$EE,$EE,$EE,$EE,$EE,
    $EF,$EF,$FF,$E4,$A9,$A9,$AA,$99,$9B,$99,$99,$99,$99,$99,$99,$79,$99,$99,$99,$97,
    $99,$79,$97,$99,$79,$79,$97,$97,$97,$97,$99,$99,$99,$99,$99,$99,$99,$9A,$99,$94,
    $AA,$9A,$AA,$B3,$FF,$EE,$EE,$EE,$EE,$EE,$EF,$EF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FE,$FE,$EE,$EE,$EE,$EE,$EF,$FF,$EC,$AA,$9A,$9A,$49,$94,$99,$99,$99,$99,$99,$99,
    $99,$79,$97,$99,$97,$97,$99,$79,$99,$97,$99,$99,$99,$99,$99,$79,$99,$99,$99,$99,
    $94,$99,$94,$AA,$9A,$A9,$B3,$FF,$EE,$EE,$EE,$EE,$EF,$FF,$FF,$FF,$EE,$EC,$DC,$BC,
    $BC,$BC,$DC,$EE,$FF,$FF,$FF,$EE,$EE,$EE,$EE,$EE,$FF,$EC,$9A,$A9,$A9,$99,$99,$99,
    $99,$99,$99,$99,$79,$99,$79,$99,$79,$99,$79,$97,$79,$79,$99,$97,$99,$79,$99,$99,
    $99,$99,$94,$99,$9A,$94,$A9,$A9,$A9,$AE,$FF,$EE,$EE,$EE,$EE,$EF,$FF,$FE,$EC,$BA,
    $A9,$AA,$7A,$AA,$AA,$AA,$9A,$9A,$AB,$CD,$EF,$FF,$FE,$EE,$EE,$EE,$EE,$FF,$E9,$9A,
    $9A,$9A,$99,$99,$99,$99,$99,$99,$99,$79,$99,$97,$99,$79,$97,$97,$99,$97,$97,$99,
    $99,$99,$79,$99,$99,$99,$99,$99,$99,$9A,$99,$AA,$AC,$FF,$FE,$EE,$EE,$EE,$EF,$FE,
    $EB,$AA,$9A,$9A,$AA,$9A,$AA,$A9,$AA,$9A,$AA,$AA,$AA,$A9,$AA,$CD,$EF,$FF,$EE,$EE,
    $EE,$EF,$FF,$E9,$AA,$99,$99,$9A,$99,$99,$99,$79,$97,$99,$99,$79,$99,$97,$99,$79,
    $79,$79,$99,$97,$99,$79,$99,$79,$99,$99,$99,$99,$99,$A9,$9A,$7A,$EF,$FE,$EE,$EE,
    $EE,$FF,$FE,$BA,$A9,$AA,$AA,$AA,$9A,$AA,$A9,$AA,$AA,$AA,$AA,$AB,$9A,$AA,$9A,$AA,
    $AC,$DF,$FF,$EE,$EE,$EE,$EF,$FE,$C7,$AA,$A9,$99,$99,$99,$99,$99,$99,$99,$97,$99,
    $79,$79,$79,$79,$97,$99,$79,$79,$99,$99,$99,$99,$99,$99,$99,$99,$4A,$9A,$7A,$CF,
    $FE,$EE,$EE,$EE,$FF,$FD,$AA,$9A,$9A,$A9,$A9,$AA,$AA,$9A,$AA,$B9,$AA,$9A,$A9,$A9,
    $A9,$A9,$AA,$9A,$A9,$AA,$DE,$FF,$EE,$EE,$EE,$EF,$FD,$A7,$A9,$A9,$99,$99,$99,$99,
    $97,$99,$99,$79,$97,$99,$79,$79,$79,$79,$97,$99,$99,$97,$99,$99,$99,$99,$99,$99,
    $A9,$A7,$AE,$FF,$EE,$EE,$EE,$EF,$EC,$AA,$9A,$AA,$AA,$AA,$AA,$A9,$CC,$CE,$FE,$FE,
    $FE,$FE,$EE,$CC,$B9,$AA,$AA,$A9,$AA,$A9,$AA,$CE,$FF,$EE,$EE,$EE,$EF,$EB,$7A,$9A,
    $99,$99,$99,$99,$99,$97,$99,$97,$99,$79,$79,$77,$99,$97,$99,$97,$97,$99,$99,$79,
    $99,$99,$99,$99,$A7,$AB,$FF,$EE,$EE,$EE,$EF,$FC,$AA,$AA,$A9,$A9,$A9,$AA,$CE,$EF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FE,$EC,$B9,$AA,$A9,$AA,$A9,$AA,$BE,$FE,$EE,$EE,
    $EE,$FF,$C7,$A7,$A9,$99,$99,$97,$99,$99,$79,$99,$97,$97,$97,$97,$77,$99,$79,$99,
    $99,$99,$99,$99,$99,$79,$99,$9A,$A7,$CF,$FE,$EE,$EE,$EE,$FD,$AA,$A9,$A9,$AA,$AA,
    $CC,$EF,$FF,$FF,$EF,$EF,$EF,$FE,$FF,$EF,$FE,$FE,$FF,$FF,$FE,$E4,$AA,$A9,$AA,$A9,
    $AA,$CF,$EE,$EE,$EE,$EE,$FD,$AA,$9A,$99,$99,$99,$99,$79,$99,$79,$79,$79,$79,$79,
    $99,$79,$97,$97,$97,$99,$99,$97,$99,$99,$99,$7A,$7D,$FE,$EE,$EE,$EE,$EE,$B7,$AA,
    $7A,$AA,$AA,$CE,$FF,$FF,$FE,$FE,$FE,$FF,$FE,$FF,$EF,$FE,$FF,$EF,$FE,$FE,$FF,$FF,
    $EC,$B9,$AA,$9A,$9A,$7B,$EF,$EE,$EE,$EE,$EF,$E7,$A7,$A9,$99,$99,$99,$99,$79,$99,
    $97,$97,$97,$97,$79,$97,$97,$99,$99,$79,$79,$99,$99,$99,$97,$A7,$DF,$EE,$EE,$EE,
    $EF,$D9,$AA,$A7,$AA,$7A,$EF,$FF,$FF,$EF,$EF,$FE,$FF,$EF,$EF,$EF,$EF,$EF,$EF,$FE,
    $FF,$EF,$FE,$FF,$FF,$FE,$9A,$2A,$AA,$A7,$AB,$FE,$EE,$EE,$EE,$FE,$A7,$A7,$A9,$99,
    $97,$99,$99,$97,$97,$99,$79,$97,$97,$97,$99,$79,$79,$99,$99,$99,$99,$97,$A7,$7E,
    $FE,$EE,$EE,$EE,$EB,$7A,$A7,$AA,$AA,$EF,$FE,$FE,$FE,$FF,$FE,$FF,$EF,$FF,$FF,$FF,
    $FF,$FF,$FF,$EF,$EF,$FE,$FF,$EF,$EF,$FF,$FE,$BA,$7A,$AA,$AA,$AE,$FE,$EE,$EE,$EE,
    $EA,$7A,$79,$99,$99,$99,$97,$97,$99,$79,$97,$97,$99,$99,$79,$99,$97,$99,$79,$99,
    $99,$97,$7A,$DF,$EE,$EE,$EE,$EE,$AA,$A9,$AA,$7A,$CF,$FE,$FE,$FF,$EF,$EF,$EF,$FF,
    $FF,$EE,$EE,$ED,$ED,$EE,$EF,$FF,$FF,$FE,$FE,$FE,$FE,$EE,$FF,$EE,$A7,$AA,$2A,$AA,
    $DF,$EE,$EE,$EE,$FE,$A7,$AA,$99,$99,$97,$99,$99,$79,$99,$79,$79,$79,$79,$97,$97,
    $99,$97,$99,$97,$99,$7A,$7E,$FE,$EE,$EE,$EE,$D9,$A9,$A7,$AA,$CE,$FE,$FE,$FE,$FE,
    $FF,$FF,$FF,$ED,$CB,$B9,$AA,$99,$A9,$9A,$AA,$BC,$CE,$FF,$FF,$FE,$FF,$FE,$FE,$FF,
    $FD,$9A,$AA,$9A,$7D,$FE,$EE,$EE,$EE,$EA,$77,$A7,$99,$99,$79,$79,$97,$99,$79,$77,
    $97,$99,$79,$99,$97,$99,$97,$99,$97,$77,$DF,$EE,$ED,$DE,$ED,$7A,$7A,$AA,$AE,$FF,
    $EF,$EF,$EF,$EF,$FE,$FD,$CA,$A9,$A9,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AB,$DE,$FF,
    $EE,$FE,$FE,$FE,$FF,$EA,$7A,$AA,$A7,$BE,$EE,$ED,$EE,$FE,$AA,$79,$97,$99,$99,$99,
    $79,$97,$97,$97,$79,$79,$99,$97,$99,$97,$99,$99,$77,$7D,$FE,$EE,$DE,$EE,$B7,$AA,
    $A7,$AA,$FF,$EF,$EF,$FE,$FF,$FE,$EC,$AA,$7A,$AA,$AA,$A9,$AA,$A9,$AA,$AA,$9A,$AA,
    $AA,$9A,$9A,$BE,$FF,$FE,$FE,$FF,$EF,$FF,$BA,$7A,$9A,$7B,$EE,$EE,$EE,$EE,$E7,$A7,
    $A9,$79,$79,$79,$99,$79,$99,$79,$97,$99,$79,$99,$97,$99,$99,$77,$97,$BF,$EE,$ED,
    $EE,$EB,$A7,$A7,$A7,$DF,$EF,$EF,$EF,$EF,$FE,$DB,$7A,$AA,$AA,$A9,$A9,$AA,$AA,$AA,
    $AA,$AA,$A9,$A9,$AA,$AA,$A9,$A9,$AD,$FF,$FE,$FE,$FE,$EF,$FD,$7A,$A7,$A7,$BE,$EE,
    $EE,$EE,$FD,$7A,$79,$99,$99,$99,$99,$97,$97,$97,$99,$79,$79,$79,$99,$99,$79,$77,
    $7A,$EE,$EE,$DE,$EE,$B7,$AA,$7A,$7D,$FE,$FE,$EF,$EF,$FF,$DB,$99,$AA,$AA,$9A,$9A,
    $AA,$BB,$CC,$DC,$DC,$BC,$BB,$AA,$AA,$9A,$AA,$AA,$AA,$AD,$FF,$FE,$FF,$EF,$EF,$E7,
    $AA,$AA,$7B,$EE,$EE,$EE,$EE,$B7,$7A,$79,$99,$79,$79,$79,$79,$77,$79,$79,$99,$99,
    $79,$79,$99,$77,$AE,$FE,$ED,$EE,$ED,$7A,$7A,$7A,$EF,$EF,$EF,$EF,$FF,$EA,$A9,$AA,
    $AA,$9A,$AA,$BC,$DE,$EE,$EE,$EE,$EE,$EE,$EE,$ED,$DB,$AA,$9A,$9A,$A9,$AA,$AE,$FF,
    $EF,$EF,$EF,$FE,$A7,$A7,$A7,$BF,$EE,$ED,$EE,$EA,$7A,$79,$99,$99,$79,$97,$97,$97,
    $97,$97,$97,$97,$99,$99,$77,$97,$DF,$ED,$ED,$EE,$D7,$AA,$A7,$AE,$FE,$EE,$EE,$FE,
    $EC,$AA,$AA,$AA,$9A,$AB,$DD,$EE,$EE,$ED,$EE,$DE,$DE,$EE,$EE,$EE,$EE,$ED,$BA,$AA,
    $AA,$AA,$9A,$BF,$FE,$EF,$EE,$EF,$EA,$AA,$AA,$7B,$EE,$EE,$EE,$EE,$A7,$7A,$79,$79,
    $97,$97,$97,$97,$99,$79,$99,$79,$97,$99,$77,$7B,$FE,$DE,$DE,$ED,$7A,$77,$AA,$EF,
    $EF,$EF,$EF,$FE,$AA,$A7,$AA,$A7,$AD,$DE,$EE,$ED,$EE,$EE,$EE,$EE,$EE,$DE,$DE,$DE,
    $EE,$EE,$EE,$DA,$A9,$AA,$AA,$7A,$DF,$EE,$FE,$FE,$FF,$A7,$A7,$A7,$BE,$ED,$DE,$EE,
    $D7,$A7,$99,$97,$97,$97,$97,$97,$79,$97,$79,$99,$99,$79,$77,$AE,$EE,$ED,$EE,$D7,
    $A7,$A7,$AE,$FE,$EF,$EE,$FE,$DA,$7A,$AA,$A7,$AD,$EE,$EE,$ED,$EE,$ED,$ED,$ED,$ED,
    $EE,$EE,$EE,$EE,$DE,$DE,$DE,$EE,$DA,$A2,$AA,$A7,$AE,$FE,$FE,$EF,$EF,$EA,$AA,$7A,
    $7D,$EE,$ED,$EE,$FB,$77,$79,$79,$99,$99,$79,$79,$97,$99,$97,$97,$97,$97,$77,$EF,
    $ED,$ED,$EE,$A7,$A7,$A7,$DF,$EE,$FE,$EF,$EC,$7A,$A7,$A7,$AB,$EE,$ED,$EE,$EE,$EE,
    $DE,$EE,$EE,$EE,$DE,$DD,$DE,$DE,$ED,$EE,$ED,$ED,$ED,$AA,$A7,$BE,$EF,$EF,$EF,$EE,
    $FE,$FE,$A7,$A7,$A7,$EE,$ED,$EE,$EE,$A7,$7A,$79,$79,$79,$99,$77,$79,$79,$99,$99,
    $79,$77,$7A,$FE,$DE,$DE,$EB,$A7,$A7,$7D,$FE,$EF,$EE,$FE,$C7,$A7,$AA,$AA,$DE,$ED,
    $EE,$ED,$ED,$ED,$EE,$ED,$ED,$ED,$ED,$EE,$EE,$DE,$DE,$DE,$DE,$DE,$EB,$A7,$AE,$FF,
    $FF,$EF,$EF,$EF,$EE,$EF,$E7,$A7,$A7,$AE,$EE,$DE,$EE,$D7,$77,$97,$99,$79,$77,$97,
    $97,$97,$97,$79,$97,$97,$7E,$EE,$DD,$EE,$D7,$A7,$A7,$BF,$EE,$EE,$EF,$EB,$7A,$AA,
    $A7,$BE,$ED,$EE,$DE,$DE,$EE,$EE,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DE,$EE,$DE,$DE,$DE,
    $BA,$AA,$FF,$EF,$EC,$BE,$FE,$FE,$EF,$EE,$FD,$7A,$7A,$7B,$EE,$ED,$EE,$EA,$7A,$79,
    $79,$97,$99,$79,$79,$79,$79,$97,$97,$77,$CE,$EE,$DD,$EE,$A7,$A7,$7B,$EE,$EF,$EF,
    $EF,$B7,$AA,$7A,$AD,$EE,$DE,$DE,$ED,$EE,$DE,$DD,$DD,$DB,$BB,$BB,$BB,$BB,$BB,$DD,
    $DD,$ED,$ED,$ED,$A7,$AE,$FF,$FE,$A7,$B3,$EC,$EF,$EE,$EE,$EF,$B7,$A7,$A7,$EE,$ED,
    $EE,$EE,$77,$79,$79,$79,$79,$77,$97,$97,$97,$97,$97,$7A,$EE,$ED,$DE,$EB,$77,$A7,
    $AE,$FE,$EE,$EE,$FB,$7A,$A7,$AA,$DE,$DE,$ED,$ED,$EE,$ED,$DD,$BD,$BB,$BD,$BD,$BD,
    $BB,$DB,$BD,$BB,$BB,$DD,$DE,$DA,$7A,$EF,$FF,$CA,$7A,$E3,$3A,$AE,$EF,$EE,$EE,$FA,
    $A7,$A7,$AE,$ED,$DE,$EE,$B7,$77,$99,$79,$97,$97,$79,$97,$97,$97,$77,$7C,$EE,$DE,
    $DE,$D7,$A7,$A7,$DE,$EE,$FE,$EF,$B7,$A7,$AA,$AD,$ED,$ED,$ED,$EE,$DD,$DD,$BB,$BB,
    $BD,$BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB,$DB,$AA,$AE,$FF,$FD,$A7,$AC,$3E,$CA,$7B,
    $FE,$EF,$EE,$FE,$7A,$7A,$7B,$EE,$DD,$EE,$E7,$A7,$79,$97,$97,$97,$79,$79,$79,$79,
    $77,$AE,$EE,$DD,$EE,$A7,$A7,$7B,$FE,$EE,$EE,$FD,$7A,$7A,$7A,$DE,$EE,$DE,$DE,$DE,
    $DD,$BB,$BD,$BD,$BB,$BB,$BB,$AB,$AB,$AB,$BB,$BB,$DB,$BB,$BA,$AA,$EF,$FF,$E7,$A7,
    $AE,$3E,$97,$A7,$DF,$EE,$EF,$EF,$B7,$A7,$7A,$EE,$ED,$DE,$EB,$67,$A7,$79,$79,$77,
    $97,$97,$97,$97,$76,$CE,$ED,$DE,$ED,$7A,$7A,$7E,$EE,$FE,$EF,$E7,$A7,$A7,$AD,$EE,
    $DE,$DE,$DE,$DD,$BB,$BB,$BB,$BB,$BB,$AA,$AA,$AA,$AA,$AA,$AA,$AB,$BB,$BB,$AA,$7E,
    $FF,$FE,$9A,$7A,$E3,$EC,$7A,$A7,$AD,$FE,$EE,$EE,$FA,$7A,$77,$BE,$ED,$EE,$ED,$77,
    $77,$97,$97,$97,$79,$99,$99,$77,$77,$EE,$DE,$DE,$EA,$77,$A6,$BF,$EE,$EE,$EE,$A7,
    $A7,$AA,$DE,$DE,$DE,$DE,$ED,$DB,$BB,$BB,$BB,$BA,$AA,$AA,$AB,$CC,$CC,$BA,$AA,$AA,
    $AB,$BA,$A7,$DF,$FF,$F9,$7A,$AE,$3E,$3D,$AA,$7A,$7A,$EF,$EE,$EE,$FD,$7A,$7A,$7E,
    $ED,$DD,$EE,$B6,$7A,$79,$97,$97,$97,$97,$79,$77,$6B,$EE,$DD,$DE,$D7,$A7,$7A,$EE,
    $EE,$EE,$FC,$7A,$7A,$7D,$ED,$ED,$DE,$DE,$DB,$BB,$BB,$BB,$BB,$AA,$A7,$BE,$FF,$FF,
    $F5,$FF,$FC,$AA,$AA,$7A,$7D,$FF,$FE,$9A,$A7,$E3,$E3,$CE,$DA,$AA,$A7,$BF,$EF,$EE,
    $EF,$A7,$77,$7B,$EE,$DD,$EE,$D7,$77,$79,$79,$79,$79,$79,$79,$77,$7E,$ED,$DD,$EE,
    $A7,$7A,$7B,$FE,$EE,$EF,$E7,$A7,$A7,$BE,$DD,$ED,$ED,$ED,$BB,$BB,$BB,$BB,$BA,$A7,
    $BF,$FF,$FF,$FF,$FF,$FF,$FF,$FC,$A7,$A7,$BF,$FF,$FA,$A7,$AC,$FC,$3C,$AD,$EB,$A7,
    $AA,$7D,$FE,$EE,$EE,$E7,$AA,$7A,$DE,$ED,$DE,$EA,$77,$79,$79,$77,$79,$79,$77,$76,
    $AE,$EE,$DD,$ED,$77,$77,$AE,$EE,$EE,$EE,$A7,$A7,$7A,$DE,$DE,$DD,$ED,$DB,$BB,$BB,
    $BB,$BB,$AA,$AE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FA,$AB,$FF,$FF,$B7,$A7,$CF,$C3,
    $E9,$AD,$EE,$AA,$7A,$7A,$EE,$EE,$EE,$FA,$77,$A6,$BE,$ED,$DE,$EB,$77,$77,$97,$97,
    $79,$77,$97,$77,$BE,$ED,$DE,$EA,$7A,$77,$BF,$EE,$EE,$FD,$7A,$7A,$AD,$ED,$DD,$ED,
    $ED,$BB,$BB,$BB,$BB,$BA,$7A,$EF,$FF,$FF,$EC,$BA,$BB,$CC,$FF,$FE,$FF,$CF,$FF,$FB,
    $7A,$7C,$E3,$E3,$A7,$AD,$DE,$DA,$A7,$A7,$DF,$EE,$EE,$ED,$A7,$7A,$7E,$ED,$DD,$ED,
    $77,$77,$79,$77,$77,$97,$77,$67,$EE,$ED,$DE,$DA,$67,$7A,$EE,$EE,$EE,$EA,$77,$A7,
    $BD,$DE,$DE,$DE,$DB,$BB,$AB,$BB,$BA,$AA,$AE,$FF,$FF,$CA,$7A,$9A,$99,$A7,$AD,$FF,
    $FF,$FF,$EF,$CA,$A7,$BF,$C3,$E9,$7A,$AE,$DD,$EB,$A7,$A7,$AE,$EE,$EE,$FE,$A7,$A7,
    $7D,$ED,$DD,$EE,$A7,$7A,$77,$97,$97,$79,$77,$6A,$EE,$DD,$DE,$B7,$7A,$6B,$EE,$EE,
    $EF,$D7,$A7,$AA,$DE,$DD,$DD,$ED,$BB,$AB,$BB,$BB,$AA,$A7,$EF,$FF,$FB,$9A,$A7,$A7,
    $A7,$AA,$A7,$AE,$FE,$FE,$FE,$7A,$7B,$3E,$C3,$A7,$AA,$DE,$DE,$DD,$A7,$A7,$7B,$FE,
    $EE,$EF,$D6,$77,$7A,$EE,$DD,$EE,$D6,$77,$79,$79,$79,$77,$77,$6D,$ED,$ED,$EE,$A7,
    $77,$7D,$FE,$EE,$EE,$A7,$7A,$6B,$DD,$DE,$DE,$DB,$BB,$BB,$BB,$AB,$AA,$7B,$FF,$FF,
    $97,$A7,$AC,$DE,$EC,$CA,$7A,$AA,$EF,$EF,$E9,$7A,$AE,$3C,$3B,$7A,$AD,$DD,$ED,$DE,
    $D7,$A7,$AA,$EE,$EE,$EE,$EA,$77,$7A,$DE,$DD,$DE,$D7,$77,$77,$77,$79,$79,$77,$7D,
    $ED,$DD,$ED,$A7,$A7,$AE,$EE,$EE,$EE,$77,$A7,$AD,$DD,$DD,$DE,$DB,$BA,$BA,$BB,$BB,
    $A7,$AE,$FF,$FA,$7A,$AC,$FF,$FF,$FF,$FF,$DA,$7A,$7E,$F3,$7A,$7A,$3E,$CF,$B7,$A7,
    $AB,$ED,$DD,$DD,$DA,$A7,$A6,$DE,$EE,$EE,$EB,$6A,$76,$DE,$ED,$DE,$EA,$67,$77,$97,
    $77,$97,$76,$AE,$ED,$DD,$ED,$67,$77,$BF,$EE,$EE,$EB,$77,$77,$BE,$DD,$ED,$DD,$BB,
    $AB,$BB,$AB,$AA,$A7,$CF,$EF,$B7,$A7,$DF,$FF,$FF,$FE,$FF,$FE,$A7,$A9,$C7,$A7,$AE,
    $3C,$3C,$99,$AA,$AA,$DD,$ED,$DE,$DD,$7A,$77,$AF,$EE,$EE,$ED,$77,$17,$AE,$ED,$DE,
    $EA,$67,$77,$97,$79,$77,$76,$AE,$DD,$DD,$EA,$77,$77,$DE,$ED,$EE,$EA,$7A,$7A,$DD,
    $DD,$DD,$EB,$BA,$BB,$AB,$BB,$BA,$1A,$EF,$FE,$9A,$7D,$FF,$EF,$FE,$FF,$FE,$FF,$E9,
    $7A,$7A,$7B,$E3,$CF,$C7,$A7,$AA,$BB,$BD,$DD,$DD,$DD,$A7,$A7,$AD,$EE,$EE,$EE,$77,
    $77,$7E,$ED,$DD,$ED,$67,$77,$79,$77,$97,$67,$BE,$ED,$DE,$DA,$77,$17,$EE,$EE,$EE,
    $D6,$77,$7A,$DD,$DD,$DD,$DB,$BA,$BA,$BA,$B1,$BA,$7B,$FF,$FC,$77,$AF,$EF,$FE,$AA,
    $AA,$CF,$FC,$AA,$7A,$7A,$B3,$CC,$3C,$97,$AA,$AA,$BA,$BD,$DD,$ED,$DE,$B7,$A7,$7D,
    $EE,$EE,$EE,$A7,$7A,$7D,$ED,$DD,$ED,$77,$7A,$77,$77,$77,$67,$DE,$DD,$DE,$D6,$77,
    $7A,$EE,$EE,$DE,$B7,$A7,$1B,$DD,$DD,$DE,$BB,$AB,$AB,$AB,$AB,$AA,$7B,$FE,$FA,$A7,
    $EF,$EF,$C7,$A7,$A7,$AA,$A7,$A7,$AA,$CC,$EC,$3E,$C7,$A7,$AA,$AB,$BB,$AB,$DD,$DD,
    $DD,$D7,$1A,$6A,$EE,$EE,$EE,$C7,$77,$6B,$ED,$DD,$EE,$77,$77,$77,$79,$77,$71,$EE,
    $DD,$DE,$B7,$77,$7B,$EE,$DE,$EE,$A6,$7A,$7D,$DD,$DD,$DD,$BA,$BA,$BA,$BA,$BB,$AA,
    $7D,$FF,$EA,$7A,$EF,$FE,$7A,$7A,$7A,$A7,$A7,$AB,$C3,$EC,$3C,$CC,$7A,$7A,$AA,$BA,
    $BA,$BB,$DD,$DD,$DD,$DA,$7A,$7A,$EE,$EE,$EE,$D7,$77,$7A,$EE,$DD,$DE,$A6,$77,$77,
    $77,$77,$8A,$ED,$DD,$DE,$A7,$77,$7D,$EE,$EE,$ED,$7A,$77,$AD,$DD,$DD,$DD,$BA,$BA,
    $B1,$BB,$1B,$A1,$AC,$FE,$E9,$AA,$FE,$FC,$7A,$A7,$A7,$A7,$AB,$E3,$CC,$C3,$CC,$47,
    $A7,$AA,$AB,$AB,$AB,$BA,$BE,$DD,$DD,$DB,$77,$77,$CE,$EE,$EE,$E7,$17,$7A,$DE,$DD,
    $DE,$B6,$77,$77,$79,$76,$6A,$ED,$DD,$DE,$A6,$77,$7D,$EE,$DE,$ED,$87,$71,$BD,$DD,
    $DD,$DB,$AB,$1B,$AB,$AB,$AB,$A7,$AE,$EF,$E7,$7B,$FE,$FB,$7A,$AA,$7A,$7A,$C3,$CC,
    $C3,$CC,$4A,$7A,$7A,$AA,$AB,$AB,$BA,$BA,$BD,$DD,$DD,$DD,$7A,$77,$BE,$EE,$DE,$EA,
    $77,$77,$DE,$DD,$DE,$B6,$77,$77,$77,$77,$6B,$ED,$DD,$ED,$77,$77,$AE,$ED,$ED,$EB,
    $6A,$77,$BD,$DD,$DD,$DB,$AB,$AB,$AB,$AA,$BA,$AA,$7E,$EF,$DA,$7A,$FE,$FB,$7A,$7A,
    $7A,$AC,$CC,$C3,$CC,$9A,$77,$A7,$A7,$AA,$BA,$BA,$B1,$BB,$BD,$DD,$DD,$DD,$77,$A7,
    $BE,$EE,$EE,$EB,$67,$77,$DE,$DD,$DE,$D6,$77,$77,$77,$76,$6B,$ED,$DD,$ED,$A7,$77,
    $AE,$DE,$EE,$EA,$67,$7A,$DD,$DD,$DD,$DA,$AA,$B1,$BA,$BA,$AA,$A1,$7E,$EF,$E7,$7B,
    $EE,$FB,$7A,$7A,$7A,$CC,$C3,$CC,$C9,$77,$AA,$B7,$AA,$AB,$AB,$AB,$AB,$AA,$1D,$DD,
    $DD,$DD,$A1,$77,$AE,$ED,$ED,$EC,$67,$77,$BE,$DD,$DE,$D7,$67,$77,$77,$77,$6D,$ED,
    $DD,$ED,$67,$71,$BE,$ED,$DE,$EA,$71,$7A,$DD,$DD,$DD,$BB,$AB,$AB,$AA,$B1,$BA,$AA,
    $7E,$EE,$DA,$7A,$EE,$EB,$7A,$7A,$7B,$3C,$CC,$CE,$97,$AA,$CE,$E7,$7A,$AB,$AA,$B1,
    $BA,$BA,$BB,$DD,$DD,$DD,$A7,$77,$7E,$EE,$DE,$ED,$61,$76,$BE,$DD,$DD,$E7,$77,$77,
    $79,$76,$1D,$DD,$DD,$ED,$67,$76,$BE,$DE,$ED,$E7,$77,$7A,$DD,$DD,$DD,$B1,$B1,$BA,
    $AB,$1B,$AB,$17,$7D,$EE,$E7,$AA,$FE,$E9,$7A,$77,$BC,$CC,$3C,$C3,$A7,$7B,$EE,$CA,
    $7A,$AA,$BA,$BB,$AA,$B1,$BB,$DD,$DD,$DD,$B7,$A7,$7D,$ED,$ED,$ED,$77,$77,$AE,$DD,
    $DD,$EA,$67,$77,$77,$67,$6D,$ED,$DD,$EB,$67,$77,$DE,$DE,$DE,$D7,$7A,$7A,$DB,$DB,
    $DD,$BA,$BA,$AA,$AB,$AB,$AA,$AA,$7E,$EE,$CA,$7A,$EE,$FB,$77,$AA,$CC,$3B,$B3,$CE,
    $97,$7D,$EE,$C7,$AA,$AB,$1B,$AA,$B1,$BA,$AB,$DD,$DD,$DD,$B6,$17,$7D,$EE,$ED,$ED,
    $77,$76,$AE,$DD,$DD,$EA,$86,$77,$77,$76,$7D,$ED,$DD,$EB,$67,$77,$BE,$DD,$EE,$D7,
    $17,$7A,$DD,$DB,$DD,$B1,$BA,$B1,$B1,$BA,$AA,$A1,$7D,$EE,$E7,$7B,$ED,$E9,$A7,$7C,
    $CC,$C7,$9E,$CC,$A7,$7C,$EC,$E7,$7A,$AB,$AB,$AA,$BA,$BA,$A1,$DD,$DB,$DD,$B7,$7A,
    $6C,$ED,$ED,$EE,$77,$77,$AE,$DD,$DD,$EA,$67,$77,$77,$76,$7D,$DD,$DD,$EA,$77,$71,
    $DE,$DE,$DE,$D6,$77,$7B,$DB,$DD,$BD,$1B,$A1,$BA,$BA,$AA,$B1,$A7,$AD,$ED,$D7,$7A,
    $EC,$FA,$7A,$BC,$CC,$97,$BC,$CE,$A7,$AB,$EE,$C7,$1A,$AA,$B1,$B1,$BA,$1B,$AB,$DD,
    $DD,$DD,$B1,$77,$6B,$EE,$DE,$ED,$77,$16,$7E,$DD,$DD,$EA,$67,$77,$77,$76,$AD,$ED,
    $DD,$EA,$77,$76,$DE,$DD,$DE,$D6,$71,$7A,$DD,$BD,$DD,$B1,$AB,$AA,$AA,$B1,$BA,$A7,
    $7D,$EE,$D7,$AA,$DC,$EA,$7A,$CC,$C4,$77,$AE,$CE,$97,$7D,$CE,$D7,$7A,$AA,$BA,$BA,
    $AB,$AA,$AA,$BD,$BD,$BD,$B7,$77,$7B,$ED,$ED,$EE,$77,$67,$AD,$ED,$DD,$EA,$67,$77,
    $77,$78,$7D,$DD,$DD,$EB,$67,$77,$DD,$ED,$ED,$D6,$77,$7B,$DB,$DB,$BB,$BA,$AA,$A1,
    $B1,$BA,$AA,$1A,$7D,$DE,$D7,$7A,$CD,$E9,$AC,$CC,$C7,$A7,$AE,$CC,$B7,$7D,$DC,$D7,
    $AA,$AA,$AA,$AB,$1A,$AA,$AA,$DD,$BD,$DD,$B7,$71,$7B,$EE,$DD,$ED,$A8,$76,$7E,$DD,
    $DD,$EA,$66,$77,$77,$76,$7D,$ED,$DD,$EA,$67,$76,$DE,$DD,$DE,$D6,$17,$7B,$DB,$BD,
    $DB,$B1,$AA,$AB,$AA,$AA,$1B,$A7,$7D,$DE,$CA,$7A,$CC,$CA,$CC,$CC,$97,$7A,$AE,$CE,
    $A7,$1C,$DE,$D7,$71,$AB,$1B,$1B,$AA,$B1,$B1,$DD,$BD,$BD,$B1,$77,$7B,$ED,$ED,$ED,
    $71,$67,$AD,$ED,$DD,$EA,$67,$77,$77,$76,$1D,$DD,$DD,$EB,$67,$16,$BE,$DD,$ED,$D6,
    $7A,$6A,$DB,$DB,$BD,$1B,$A1,$B1,$AA,$AB,$AA,$17,$7D,$EC,$A7,$1A,$CC,$CC,$C4,$C9,
    $71,$77,$AE,$CC,$A7,$7B,$DD,$C1,$7A,$AA,$AB,$AA,$AA,$AA,$AA,$DB,$DB,$DD,$B6,$77,
    $7B,$ED,$ED,$DE,$76,$76,$AD,$DD,$DD,$EA,$67,$67,$77,$66,$7D,$DD,$DD,$EB,$67,$77,
    $BE,$DD,$DE,$D7,$77,$1A,$DB,$BB,$DD,$B1,$AA,$AA,$AA,$1A,$AA,$A7,$7B,$A7,$17,$7B,
    $C4,$C4,$BC,$A7,$77,$A7,$AD,$DD,$A7,$7D,$DE,$C7,$7A,$AA,$A1,$BA,$1B,$1B,$AA,$BD,
    $BD,$BD,$A1,$77,$7B,$ED,$DE,$DD,$77,$76,$AE,$DD,$DD,$EA,$67,$77,$77,$76,$7D,$DD,
    $DD,$EB,$67,$76,$BE,$DD,$DE,$D7,$17,$7A,$BD,$BB,$BD,$1B,$A1,$B1,$AB,$AA,$1A,$A7,
    $17,$77,$7A,$AC,$9B,$B4,$CB,$77,$A7,$77,$AE,$CD,$A7,$7B,$DD,$D7,$7A,$1A,$AA,$AA,
    $AA,$AA,$1B,$DB,$DB,$BD,$A7,$77,$7D,$ED,$ED,$ED,$67,$18,$AE,$DD,$DD,$EA,$86,$77,
    $77,$66,$6D,$DD,$DD,$DD,$67,$77,$BD,$DD,$DE,$DA,$67,$6A,$BB,$BD,$BD,$B1,$AA,$AA,
    $A1,$AA,$AA,$17,$77,$AA,$AB,$CA,$44,$BC,$97,$77,$77,$A6,$AD,$DD,$A7,$1D,$DC,$D6,
    $1A,$AA,$AA,$1B,$1A,$AA,$AA,$DB,$BD,$BD,$17,$77,$7D,$ED,$DD,$ED,$67,$66,$BE,$DD,
    $DD,$DA,$86,$77,$77,$76,$8B,$ED,$DD,$DD,$77,$76,$AD,$DE,$DD,$EA,$67,$71,$BD,$BB,
    $BB,$BA,$A1,$AA,$1B,$A1,$B1,$77,$77,$BB,$CC,$9C,$BC,$9A,$77,$A7,$17,$77,$BD,$BD,
    $A6,$7D,$DD,$B7,$7A,$AA,$1B,$AA,$AA,$A1,$AB,$BD,$BB,$BD,$A7,$71,$7D,$DD,$DD,$EB,
    $67,$76,$BD,$DD,$DD,$D7,$67,$77,$77,$76,$6B,$DD,$DD,$DD,$76,$71,$AD,$DD,$DD,$EA,
    $61,$77,$BB,$BB,$BD,$B1,$BA,$AA,$AA,$AA,$A7,$77,$AB,$CB,$9C,$B4,$A9,$77,$77,$77,
    $77,$A7,$BD,$DC,$77,$7D,$BD,$B7,$71,$AA,$AA,$1A,$A1,$AA,$AB,$BB,$BD,$BB,$17,$76,
    $AE,$DD,$ED,$EB,$81,$66,$DE,$DD,$DD,$D7,$66,$77,$77,$76,$6A,$DD,$DD,$DE,$77,$66,
    $7D,$ED,$DD,$EB,$67,$77,$AB,$BB,$BB,$D1,$A1,$A1,$A1,$A1,$A7,$7A,$BB,$AC,$B4,$A7,
    $77,$77,$77,$17,$77,$6A,$DB,$DB,$16,$AD,$BD,$B6,$7A,$A1,$AA,$AA,$AA,$A1,$AB,$DB,
    $BB,$DB,$17,$77,$AD,$DD,$DD,$DA,$67,$76,$DD,$DD,$DD,$D6,$67,$77,$77,$66,$6A,$DD,
    $DD,$DD,$A6,$77,$7D,$DD,$DD,$DB,$77,$71,$AB,$BB,$BB,$BB,$1A,$AA,$AA,$AA,$66,$1C,
    $BB,$4B,$97,$67,$7A,$AB,$BA,$67,$77,$AB,$DB,$DA,$76,$AD,$BD,$A6,$17,$AA,$A1,$A1,
    $A1,$AA,$AB,$BB,$BB,$BB,$67,$76,$BE,$DD,$DD,$E7,$76,$77,$DD,$DD,$DD,$B8,$67,$67,
    $77,$76,$17,$DD,$DD,$DD,$B6,$77,$8B,$DD,$DD,$DD,$A8,$76,$1B,$DB,$BB,$BB,$AA,$1A,
    $1A,$16,$77,$BB,$B4,$B7,$76,$71,$7B,$BB,$BB,$BA,$BB,$BD,$BD,$B7,$71,$BD,$BD,$77,
    $7A,$1A,$AA,$AA,$AA,$A1,$BD,$BB,$BB,$D1,$77,$16,$DD,$DD,$DE,$D1,$67,$81,$ED,$DD,
    $DE,$A6,$67,$76,$77,$76,$87,$DD,$DD,$DD,$B6,$77,$6A,$ED,$DD,$DD,$A6,$17,$7B,$BB,
    $BB,$BB,$1A,$AA,$AA,$67,$7B,$BB,$CB,$77,$77,$A6,$7A,$BD,$BB,$BD,$BB,$BB,$BD,$17,
    $7A,$DB,$DB,$61,$7A,$A1,$A1,$A1,$A1,$AA,$BB,$BB,$BB,$B1,$77,$6A,$DD,$DD,$DD,$B6,
    $67,$8A,$DD,$DD,$DD,$76,$67,$77,$77,$76,$66,$BD,$DD,$DD,$D7,$67,$17,$DD,$DD,$DD,
    $B6,$76,$71,$BB,$BB,$BB,$B1,$A1,$A6,$76,$BB,$BB,$47,$77,$1B,$B7,$77,$AB,$BB,$BB,
    $BB,$DB,$B7,$67,$7B,$BB,$DA,$86,$1A,$A7,$AA,$AA,$AA,$1A,$BB,$BB,$BB,$B1,$67,$6A,
    $DD,$DD,$DE,$A6,$76,$6B,$DD,$DD,$DD,$76,$76,$76,$77,$76,$66,$BD,$DD,$DD,$D7,$67,
    $67,$DD,$BD,$DD,$D7,$77,$71,$BB,$BB,$BB,$B1,$AA,$16,$1A,$BB,$BB,$77,$77,$BD,$BB,
    $71,$87,$AB,$BB,$DB,$BA,$17,$67,$AD,$BB,$B1,$77,$7A,$1A,$1A,$17,$1A,$AB,$BB,$BB,
    $BB,$17,$77,$6B,$ED,$DD,$DD,$76,$16,$7D,$DD,$DB,$DD,$66,$67,$77,$77,$76,$78,$AD,
    $DB,$DD,$DA,$67,$78,$BD,$DD,$DD,$DA,$81,$67,$AB,$B1,$BB,$BB,$17,$76,$AD,$BB,$B9,
    $67,$1B,$BB,$BD,$A7,$67,$61,$7A,$71,$77,$66,$7A,$BB,$BB,$A8,$61,$A7,$AA,$7A,$AA,
    $A7,$AB,$BB,$BB,$BB,$16,$76,$AD,$DD,$DD,$DC,$67,$67,$7D,$DB,$DD,$DA,$66,$77,$67,
    $77,$67,$68,$7D,$DD,$DB,$DD,$67,$76,$AD,$DB,$DB,$DB,$66,$76,$1B,$BB,$B1,$BB,$17,
    $6A,$BB,$BB,$A6,$76,$AD,$BB,$BB,$BB,$A1,$67,$66,$76,$76,$1A,$BB,$BB,$BA,$67,$77,
    $A1,$A1,$A1,$71,$A1,$BB,$BB,$B1,$B1,$77,$76,$AD,$DB,$DD,$DB,$87,$78,$AD,$DD,$DD,
    $DA,$86,$67,$77,$77,$77,$66,$6B,$DD,$BD,$DD,$66,$76,$6B,$DD,$BD,$DD,$16,$77,$7A,
    $BB,$BB,$BB,$B6,$1B,$BB,$BB,$61,$6A,$BB,$BB,$BB,$BB,$BB,$A7,$17,$77,$1A,$AB,$BB,
    $BB,$A1,$66,$1A,$7A,$7A,$7A,$A7,$AA,$BB,$B1,$BB,$B1,$77,$71,$DD,$DD,$BD,$D7,$61,
    $67,$BE,$DB,$DD,$D6,$66,$76,$77,$76,$76,$76,$6A,$DD,$DD,$DD,$A6,$61,$6B,$DD,$DB,
    $DD,$A6,$76,$71,$BB,$1B,$1B,$B1,$BB,$BB,$B6,$76,$AB,$BB,$BA,$AB,$BB,$BB,$BB,$BB,
    $AB,$BB,$BB,$BB,$BA,$76,$77,$71,$A1,$A1,$A1,$A1,$AB,$B1,$BB,$BB,$17,$71,$6A,$DD,
    $BD,$DD,$B6,$66,$67,$DD,$DB,$DD,$B6,$66,$76,$77,$77,$77,$66,$67,$DD,$BB,$DD,$B6,
    $76,$67,$DB,$DB,$DD,$D7,$16,$77,$1B,$BB,$BB,$BB,$BA,$BA,$16,$6A,$BB,$BB,$A1,$81,
    $AB,$BB,$BB,$AB,$BA,$BA,$BB,$BB,$17,$61,$61,$A7,$A7,$A7,$A7,$A1,$BB,$BB,$BB,$B1,
    $A7,$76,$7B,$DD,$BD,$BD,$A6,$77,$6B,$DD,$BD,$DD,$A6,$66,$76,$77,$77,$76,$76,$76,
    $BD,$DB,$DD,$D7,$67,$76,$BD,$BD,$BB,$DA,$67,$16,$1B,$B1,$B1,$B1,$BB,$B7,$67,$1B,
    $BB,$BB,$16,$66,$71,$AB,$AB,$BA,$BB,$BB,$AB,$16,$66,$67,$7A,$1A,$17,$1A,$17,$1A,
    $B1,$B1,$B1,$B1,$76,$76,$AD,$DB,$DB,$DC,$76,$18,$6D,$DB,$DB,$DD,$76,$67,$67,$77,
    $77,$76,$76,$68,$AD,$BD,$BB,$DA,$67,$66,$1D,$DB,$DB,$DD,$16,$67,$61,$BB,$B1,$BB,
    $BB,$16,$76,$BB,$AB,$B6,$67,$77,$67,$61,$A1,$AA,$AA,$1A,$16,$66,$77,$17,$17,$A7,
    $A7,$A7,$A7,$AB,$BA,$BB,$BB,$1A,$61,$67,$BD,$BD,$BD,$DA,$66,$66,$AD,$DB,$DB,$DB,
    $66,$67,$67,$76,$76,$77,$67,$86,$6D,$DB,$DB,$DD,$67,$16,$6B,$DB,$BD,$BD,$B6,$76,
    $76,$A1,$BB,$1B,$1A,$66,$7A,$BA,$BB,$16,$71,$71,$77,$66,$86,$61,$61,$66,$66,$77,
    $17,$71,$A7,$17,$1A,$17,$1A,$B1,$B1,$B1,$BB,$16,$67,$8A,$DD,$BD,$BD,$D1,$67,$66,
    $BD,$BB,$DD,$DA,$86,$67,$76,$77,$77,$76,$76,$66,$8A,$DB,$DB,$DD,$A8,$67,$67,$DB,
    $BB,$BD,$BA,$67,$67,$1B,$1B,$BB,$17,$16,$AB,$BB,$B1,$86,$77,$17,$71,$77,$76,$76,
    $66,$76,$77,$17,$71,$7A,$71,$AA,$71,$A1,$AA,$BA,$BA,$BB,$11,$67,$66,$1D,$BB,$DB,
    $DD,$A8,$67,$67,$DB,$DB,$BD,$B8,$66,$76,$77,$77,$77,$77,$67,$66,$61,$DD,$BB,$BD,
    $B7,$67,$66,$BD,$BD,$BB,$DB,$76,$16,$67,$B1,$B1,$76,$6A,$BB,$1B,$16,$67,$17,$A7,
    $A7,$17,$17,$17,$77,$17,$17,$71,$7A,$71,$A7,$17,$A7,$AA,$AB,$1A,$1B,$1B,$17,$76,
    $76,$BD,$BD,$BB,$DB,$86,$16,$6B,$DB,$BD,$BD,$A8,$67,$67,$77,$77,$76,$77,$67,$66,
    $66,$BD,$BD,$BD,$DA,$67,$61,$6B,$DB,$BB,$BD,$B6,$67,$67,$1B,$17,$76,$1B,$B1,$BA,
    $67,$71,$7A,$17,$17,$A7,$17,$71,$71,$77,$71,$7A,$71,$7A,$17,$A7,$17,$1A,$A1,$BA,
    $B1,$B1,$76,$67,$6A,$DB,$BB,$BB,$D7,$86,$66,$1D,$BB,$DB,$DB,$66,$66,$76,$76,$77,
    $77,$67,$66,$76,$68,$AD,$BB,$BB,$DB,$76,$66,$6A,$BB,$BB,$BB,$DA,$67,$66,$67,$77,
    $61,$BA,$AB,$11,$67,$77,$17,$A7,$A1,$71,$7A,$71,$77,$1A,$7A,$17,$1A,$71,$7A,$17,
    $AA,$B1,$BA,$1A,$1B,$A6,$67,$66,$1D,$BD,$BB,$DD,$A6,$16,$76,$BD,$BD,$BB,$DA,$66,
    $67,$67,$77,$67,$77,$76,$76,$76,$66,$8B,$DB,$DB,$BD,$A6,$76,$66,$BD,$BB,$DB,$BD,
    $16,$76,$76,$16,$1B,$AB,$1B,$76,$67,$17,$A7,$17,$17,$A7,$A1,$7A,$1A,$71,$71,$7A,
    $77,$17,$A1,$AA,$1A,$AA,$1A,$AB,$B1,$67,$67,$61,$BD,$BB,$BB,$BB,$16,$66,$6A,$DD,
    $BB,$BD,$B7,$86,$66,$76,$77,$77,$77,$77,$77,$67,$66,$87,$DB,$BB,$BD,$D7,$61,$66,
    $1B,$DB,$BB,$BB,$BA,$81,$66,$67,$AA,$A1,$A1,$66,$76,$67,$71,$7A,$71,$71,$77,$17,
    $77,$17,$A7,$17,$17,$A7,$7A,$1A,$A1,$A1,$AA,$1A,$16,$67,$61,$6B,$DB,$BB,$BD,$DA,
    $86,$66,$7B,$DB,$BB,$BD,$A8,$66,$67,$67,$67,$67,$76,$76,$76,$76,$66,$66,$BD,$BB,
    $BB,$DB,$66,$76,$6A,$BB,$BB,$BB,$BB,$78,$76,$76,$71,$67,$76,$76,$76,$76,$76,$77,
    $77,$77,$77,$77,$17,$A7,$17,$A7,$77,$61,$67,$77,$1A,$A7,$67,$77,$66,$76,$66,$BD,
    $BB,$BB,$BB,$A8,$66,$78,$AD,$BB,$BB,$DB,$66,$66,$76,$76,$77,$76,$77,$77,$77,$67,
    $66,$68,$7B,$BB,$BB,$BD,$A8,$76,$66,$AB,$BB,$BB,$BB,$BA,$86,$16,$68,$86,$66,$76,
    $76,$16,$76,$66,$76,$68,$88,$86,$67,$77,$77,$77,$76,$76,$68,$66,$76,$66,$18,$88,
    $66,$66,$1B,$DB,$BB,$BB,$DB,$66,$76,$61,$DB,$BB,$BB,$DA,$86,$67,$66,$77,$76,$77,
    $76,$76,$76,$76,$67,$81,$8A,$DB,$BB,$BB,$D7,$67,$66,$1A,$BB,$BB,$BB,$BB,$67,$68,
    $6A,$9A,$97,$66,$16,$67,$67,$71,$88,$7A,$9A,$71,$86,$66,$16,$66,$76,$6A,$99,$76,
    $76,$67,$99,$9A,$76,$16,$7C,$BB,$BB,$BB,$B6,$66,$61,$6B,$DB,$BB,$BD,$A6,$66,$66,
    $76,$76,$77,$76,$77,$77,$67,$67,$66,$68,$86,$BD,$BB,$BB,$DB,$76,$66,$67,$BB,$BB,
    $BB,$BA,$86,$6B,$3F,$F5,$FF,$E9,$87,$67,$67,$68,$9E,$FF,$5F,$F3,$A6,$76,$66,$77,
    $61,$7C,$CC,$98,$66,$B3,$FF,$5F,$FC,$66,$6A,$BB,$BB,$BB,$76,$61,$68,$BD,$BB,$BB,
    $BB,$78,$66,$67,$67,$67,$67,$67,$76,$77,$77,$76,$76,$66,$68,$7B,$BB,$BB,$BD,$A6,
    $76,$66,$7B,$BB,$BB,$18,$68,$CF,$FF,$FF,$FF,$FF,$96,$76,$76,$8B,$FF,$FF,$FF,$FF,
    $FB,$86,$76,$76,$78,$9C,$44,$66,$8B,$FF,$FF,$FF,$F5,$E6,$86,$AB,$BB,$BA,$66,$66,
    $6A,$DB,$BA,$BB,$DA,$66,$66,$76,$76,$77,$77,$77,$77,$77,$77,$67,$67,$66,$66,$6A,
    $DB,$BB,$BB,$DA,$86,$16,$87,$BB,$BA,$76,$8C,$FF,$FF,$FF,$FF,$3F,$FA,$87,$66,$A5,
    $FF,$FF,$3F,$FF,$FF,$98,$76,$16,$78,$4C,$34,$86,$AF,$FF,$FF,$FF,$F3,$FC,$86,$AB,
    $BB,$78,$67,$66,$AB,$BB,$BB,$BB,$B8,$68,$66,$67,$67,$76,$76,$77,$76,$76,$76,$76,
    $76,$76,$66,$66,$BB,$BB,$BB,$BB,$A6,$66,$66,$1A,$BA,$18,$9F,$FE,$F4,$77,$9E,$FF,
    $FF,$78,$18,$3F,$FF,$C9,$7A,$CF,$EF,$E8,$67,$66,$66,$C4,$C9,$86,$C5,$3F,$37,$74,
    $FF,$FF,$78,$1B,$B6,$86,$61,$67,$BD,$BB,$BB,$BB,$76,$66,$67,$67,$76,$77,$77,$67,
    $77,$77,$77,$77,$67,$66,$66,$66,$7B,$BB,$AB,$BB,$DA,$86,$16,$66,$B1,$68,$CF,$EF,
    $48,$88,$86,$3E,$EF,$B8,$87,$FE,$F3,$78,$88,$7E,$FF,$3A,$86,$67,$87,$C4,$47,$67,
    $FE,$FE,$78,$88,$EF,$EF,$98,$6A,$78,$66,$68,$7B,$DB,$AB,$BB,$D7,$66,$66,$67,$67,
    $77,$76,$77,$67,$67,$67,$67,$67,$76,$76,$76,$66,$8A,$BB,$BB,$BB,$BB,$A8,$86,$66,
    $66,$66,$EF,$E3,$18,$61,$68,$AF,$EF,$C6,$8A,$F3,$FC,$86,$16,$8C,$FF,$FA,$87,$66,
    $6A,$3C,$48,$8A,$FF,$FC,$66,$68,$CF,$3F,$A8,$76,$67,$61,$87,$BB,$BB,$BB,$BB,$A8,
    $66,$66,$67,$67,$67,$67,$76,$77,$77,$77,$77,$76,$77,$66,$67,$66,$88,$AB,$BA,$BA,
    $BB,$B7,$66,$66,$66,$6A,$FE,$EC,$66,$66,$66,$7E,$EE,$31,$87,$FE,$EE,$86,$66,$6A,
    $9A,$97,$86,$16,$64,$4C,$98,$8A,$3C,$F4,$81,$68,$CE,$EF,$A8,$66,$16,$66,$7B,$BB,
    $BA,$BA,$BA,$66,$66,$67,$67,$77,$77,$77,$77,$66,$77,$77,$77,$77,$77,$77,$66,$66,
    $66,$8A,$BB,$BB,$BB,$BB,$A8,$61,$66,$8A,$EE,$EC,$86,$76,$71,$8C,$FE,$E7,$67,$DF,
    $EE,$B6,$66,$78,$66,$86,$16,$66,$7C,$4C,$76,$68,$76,$71,$66,$61,$CF,$E3,$78,$66,
    $66,$61,$BB,$BB,$BA,$BB,$B6,$66,$66,$67,$66,$76,$67,$66,$76,$76,$66,$76,$67,$67,
    $66,$67,$67,$66,$18,$66,$AB,$BA,$AB,$AB,$BA,$68,$67,$8A,$3D,$E4,$81,$66,$66,$6C,
    $EE,$3A,$88,$BE,$EE,$FC,$A1,$88,$16,$66,$66,$76,$A4,$C4,$66,$66,$61,$86,$67,$89,
    $FD,$EC,$18,$66,$66,$AB,$BB,$BA,$BB,$BB,$68,$66,$67,$67,$76,$76,$76,$76,$76,$77,
    $76,$77,$76,$77,$67,$76,$67,$66,$66,$86,$6B,$BB,$AB,$BB,$BB,$A1,$66,$8B,$ED,$EA,
    $86,$67,$76,$1C,$ED,$E7,$86,$6C,$EE,$CE,$FE,$A7,$86,$67,$67,$66,$4C,$49,$87,$66,
    $66,$66,$66,$7D,$EE,$EB,$86,$66,$6A,$BB,$BB,$AB,$AB,$B7,$86,$66,$66,$76,$76,$76,
    $76,$76,$76,$67,$77,$67,$67,$67,$76,$77,$76,$66,$66,$66,$88,$AB,$BA,$AA,$BB,$BB,
    $66,$8A,$ED,$EA,$87,$67,$67,$8C,$DD,$E1,$66,$61,$CE,$EE,$CE,$EE,$B6,$67,$66,$67,
    $B4,$47,$66,$61,$66,$66,$78,$BE,$CE,$C6,$68,$81,$AB,$BA,$AB,$AB,$BB,$18,$66,$66,
    $76,$76,$77,$67,$67,$67,$67,$66,$67,$76,$77,$76,$77,$67,$67,$76,$66,$66,$68,$6A,
    $BB,$B1,$BA,$BB,$A6,$8A,$EB,$DA,$66,$16,$76,$6B,$ED,$CA,$86,$66,$8A,$CE,$ED,$DC,
    $EC,$18,$76,$67,$49,$46,$67,$66,$67,$67,$8A,$ED,$DE,$96,$61,$7A,$BA,$AB,$AA,$BB,
    $B6,$86,$86,$66,$67,$67,$67,$77,$67,$76,$76,$76,$66,$76,$76,$76,$76,$67,$66,$67,
    $66,$66,$66,$18,$AB,$BB,$1B,$1A,$A1,$8A,$DC,$DB,$66,$66,$61,$8C,$DD,$D7,$81,$66,
    $66,$61,$4D,$ED,$DE,$B8,$61,$8A,$49,$A6,$66,$76,$76,$68,$7D,$DC,$EA,$61,$87,$BB,
    $AA,$AA,$BB,$B1,$18,$66,$66,$76,$76,$76,$76,$67,$76,$67,$66,$67,$76,$76,$67,$67,
    $67,$76,$77,$66,$76,$66,$68,$88,$81,$BB,$BA,$AA,$16,$8A,$DB,$DB,$66,$76,$76,$6B,
    $DB,$D1,$66,$86,$18,$66,$81,$CC,$DB,$C7,$66,$79,$94,$76,$67,$66,$76,$71,$BD,$CD,
    $B6,$66,$66,$AA,$AB,$AA,$BB,$17,$66,$86,$67,$66,$67,$67,$77,$76,$77,$66,$76,$76,
    $67,$67,$67,$67,$67,$67,$67,$76,$66,$66,$66,$66,$66,$1A,$BA,$AA,$A6,$8A,$CD,$DB,
    $66,$18,$66,$1C,$BD,$C7,$67,$AA,$A6,$66,$68,$6B,$DD,$DA,$86,$74,$A9,$76,$66,$16,
    $66,$8B,$CD,$BB,$16,$86,$66,$1A,$A1,$BB,$B1,$66,$66,$66,$76,$67,$76,$76,$76,$67,
    $67,$76,$67,$66,$76,$67,$67,$67,$67,$66,$76,$67,$76,$76,$66,$66,$68,$67,$AB,$1A,
    $A1,$87,$DB,$BB,$16,$66,$78,$7D,$BB,$B1,$8B,$DB,$DA,$86,$66,$8B,$BB,$DA,$66,$A9,
    $99,$66,$66,$66,$78,$AD,$BD,$C1,$66,$86,$66,$6A,$AB,$BA,$18,$66,$66,$67,$67,$67,
    $67,$67,$67,$67,$66,$76,$76,$66,$67,$67,$67,$67,$67,$67,$67,$76,$76,$67,$66,$66,
    $66,$88,$81,$BB,$17,$86,$BB,$BB,$98,$66,$66,$BD,$BD,$B8,$8A,$DB,$BA,$81,$66,$1A,
    $CB,$C1,$67,$A9,$47,$66,$66,$66,$6A,$DB,$BD,$16,$66,$86,$66,$61,$BB,$11,$66,$86,
    $66,$66,$67,$67,$67,$67,$67,$66,$76,$76,$76,$67,$66,$76,$77,$67,$67,$67,$76,$76,
    $67,$66,$76,$66,$66,$66,$66,$1A,$AA,$88,$AB,$BB,$B1,$86,$61,$BB,$BB,$16,$61,$BB,
    $BD,$A8,$88,$7B,$BB,$BA,$67,$99,$97,$66,$76,$66,$1B,$BB,$DB,$76,$68,$61,$86,$7A,
    $A1,$66,$66,$66,$66,$77,$67,$67,$76,$76,$76,$76,$76,$76,$76,$66,$76,$77,$66,$76,
    $76,$76,$67,$67,$76,$76,$76,$66,$66,$86,$66,$86,$71,$68,$1B,$BB,$BB,$BA,$BB,$BB,
    $BB,$66,$66,$BB,$BB,$BB,$AB,$BB,$BB,$B6,$87,$99,$96,$66,$66,$66,$BB,$BB,$BB,$BB,
    $BB,$BB,$A8,$61,$68,$66,$68,$66,$76,$67,$67,$67,$67,$67,$67,$67,$67,$66,$67,$76,
    $67,$66,$76,$66,$76,$67,$76,$76,$76,$76,$76,$76,$66,$68,$68,$66,$66,$78,$87,$BB,
    $BB,$BB,$BB,$BB,$B1,$66,$68,$7B,$BB,$BB,$BB,$BB,$BB,$16,$6A,$79,$76,$67,$61,$87,
    $BB,$AB,$1B,$BB,$B1,$BB,$B8,$68,$68,$68,$66,$66,$67,$67,$76,$76,$77,$67,$67,$67,
    $66,$76,$76,$66,$67,$67,$67,$67,$67,$67,$67,$67,$67,$67,$67,$67,$66,$66,$66,$66,
    $66,$88,$68,$1B,$BB,$1B,$BB,$B1,$78,$66,$66,$81,$BB,$BB,$BB,$BB,$B1,$66,$67,$79,
    $76,$66,$66,$66,$BB,$BB,$BB,$B1,$BB,$BB,$B8,$68,$66,$66,$66,$67,$67,$67,$67,$67,
    $67,$67,$67,$66,$76,$76,$66,$76,$66,$76,$66,$76,$76,$76,$67,$66,$76,$76,$76,$66,
    $76,$66,$66,$68,$66,$66,$86,$86,$1A,$BA,$A1,$76,$66,$86,$18,$68,$61,$9A,$A1,$A1,
    $76,$66,$77,$77,$66,$61,$66,$66,$A1,$A1,$A1,$BA,$AA,$1A,$16,$66,$86,$66,$66,$76,
    $76,$76,$76,$76,$76,$76,$66,$76,$67,$67,$76,$66,$76,$67,$66,$76,$67,$67,$66,$76,
    $76,$76,$77,$76,$66,$67,$86,$66,$86,$86,$86,$86,$66,$66,$66,$66,$86,$18,$86,$86,
    $68,$61,$67,$66,$66,$68,$77,$77,$66,$66,$66,$78,$86,$66,$76,$66,$76,$66,$66,$86,
    $68,$66,$67,$67,$67,$76,$76,$76,$67,$67,$76,$67,$67,$66,$67,$66,$66,$76,$67,$67,
    $66,$76,$76,$76,$67,$67,$66,$67,$67,$66,$66,$66,$66,$66,$66,$18,$88,$86,$86,$86,
    $18,$86,$68,$66,$86,$68,$66,$66,$66,$86,$86,$86,$61,$66,$66,$66,$68,$66,$86,$66,
    $86,$66,$66,$68,$66,$67,$66,$76,$76,$77,$67,$67,$67,$66,$77,$66,$76,$67,$66,$66,
    $66,$67,$66,$76,$76,$67,$67,$67,$67,$76,$77,$67,$67,$67,$67,$66,$66,$66,$68,$88,
    $66,$86,$18,$88,$86,$68,$66,$66,$66,$86,$86,$66,$66,$66,$66,$66,$68,$66,$66,$61,
    $86,$81,$86,$86,$66,$66,$66,$18,$66,$66,$76,$76,$76,$67,$76,$67,$66,$76,$67,$67,
    $67,$67,$67,$66,$67,$66,$77,$67,$67,$67,$66,$76,$76,$67,$67,$67,$67,$67,$66,$67,
    $66,$66,$86,$68,$68,$68,$86,$86,$66,$86,$66,$66,$66,$66,$66,$61,$86,$18,$86,$18,
    $66,$66,$66,$68,$66,$88,$68,$68,$18,$88,$68,$66,$67,$67,$67,$67,$67,$76,$67,$76,
    $76,$76,$67,$67,$66,$76,$66,$76,$66,$76,$76,$67,$67,$67,$67,$67,$67,$76,$76,$76,
    $67,$67,$67,$66,$67,$66,$66,$66,$66,$68,$68,$66,$66,$66,$66,$61,$86,$61,$86,$86,
    $86,$86,$66,$66,$66,$76,$66,$66,$66,$66,$86,$86,$86,$66,$66,$66,$67,$66,$76,$76,
    $76,$67,$76,$76,$67,$67,$66,$66,$76,$66,$66,$76,$67,$66,$76,$76,$76,$76,$76,$77,
    $66,$76,$76,$76,$76,$76,$67,$67,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$61,$88,
    $66,$68,$66,$66,$66,$66,$66,$66,$66,$66,$61,$86,$66,$68,$66,$66,$66,$66,$76,$76,
    $76,$76,$76,$67,$67,$67,$67,$67,$66,$66,$76,$76,$76,$76,$76,$66,$66,$67,$67,$67,
    $67,$66,$77,$66,$76,$76,$67,$67,$67,$67,$66,$78,$76,$76,$66,$66,$66,$66,$66,$66,
    $18,$66,$88,$66,$66,$86,$66,$66,$66,$66,$66,$66,$66,$18,$68,$66,$61,$86,$66,$66,
    $66,$66,$66,$67,$66,$76,$67,$67,$67,$66,$76,$66,$77,$66,$76,$66,$67,$66,$66,$66,
    $67,$66,$76,$76,$66,$76,$76,$76,$76,$67,$66,$76,$67,$66,$76,$76,$76,$67,$67,$66,
    $66,$66,$66,$18,$86,$86,$66,$66,$66,$66,$66,$66,$66,$66,$66,$61,$86,$86,$66,$66,
    $66,$66,$66,$66,$66,$76,$76,$76,$76,$76,$76,$76,$76,$77,$67,$67,$67,$67,$66,$76,
    $66,$77,$66,$76,$66,$76,$67,$66,$76,$67,$67,$67,$67,$67,$67,$67,$67,$67,$67,$66,
    $76,$76,$66,$76,$16,$66,$66,$86,$66,$66,$66,$68,$66,$86,$68,$61,$88,$61,$88,$68,
    $68,$68,$66,$66,$66,$66,$67,$66,$76,$67,$67,$66,$76,$67,$67,$67,$67,$66,$66,$76,
    $66,$76,$67,$66,$76,$66,$76,$66,$66,$76,$66,$76,$67,$76,$76,$67,$66,$76,$76,$67,
    $67,$67,$66,$76,$76,$67,$67,$66,$66,$76,$66,$66,$66,$66,$66,$66,$66,$66,$86,$88,
    $66,$86,$86,$66,$66,$66,$66,$66,$66,$66,$66,$76,$67,$66,$76,$76,$76,$76,$76,$67,
    $67,$67,$67,$67,$67,$67,$66,$76,$66,$76,$67,$66,$76,$66,$76,$67,$67,$66,$76,$67,
    $67,$67,$67,$67,$67,$67,$67,$67,$67,$66,$76,$66,$76,$66,$66,$66,$66,$66,$66,$66,
    $66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$76,$67,$67,$67,$67,$67,$67,$66,
    $76,$76,$67,$67,$67,$67,$66,$66,$76,$67,$76,$66,$76,$66,$76,$66,$66,$76,$67,$66,
    $76,$76,$67,$66,$76,$76,$76,$76,$76,$76,$76,$66,$76,$76,$66,$76,$67,$67,$67,$66,
    $66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$76,$66,$76,$66,$66,
    $76,$66,$76,$76,$67,$67,$67,$67,$66,$76,$76,$76,$67,$66,$67,$66,$66,$67,$66,$76,
    $66,$67,$66,$76,$76,$67,$66,$76,$76,$76,$67,$67,$67,$67,$67,$67,$67,$67,$67,$67,
    $66,$66,$76,$67,$67,$66,$76,$66,$67,$66,$76,$66,$66,$66,$76,$67,$66,$76,$76,$67,
    $67,$66,$76,$76,$67,$67,$67,$67,$67,$67,$66,$67,$66,$66,$67,$67,$66,$76,$66,$77,
    $67,$66,$66,$66,$67,$66,$66,$76,$67,$66,$76,$66,$66,$66,$66,$66,$66,$66,$66,$66,
    $66,$66,$66,$76,$76,$76,$66,$66,$66,$66,$66,$67,$66,$66,$66,$66,$66,$76,$66,$66,
    $66,$66,$67,$66,$66,$66,$67,$67,$67,$66,$76,$76,$66,$66,$66,$66,$66,$76,$66,$67,
    $66,$67,$67,$66,$66,$67,$66,$76,$66,$66,$67,$67,$66,$76,$66,$68,$08,$88,$88,$88,
    $68,$88,$88,$88,$88,$88,$66,$66,$76,$66,$66,$66,$88,$88,$88,$88,$88,$88,$66,$18,
    $68,$88,$88,$88,$88,$88,$88,$88,$66,$67,$66,$66,$76,$76,$76,$66,$88,$88,$88,$88,
    $88,$88,$66,$66,$76,$76,$66,$67,$76,$76,$66,$66,$66,$67,$67,$66,$67,$66,$66,$07,
    $97,$77,$97,$77,$97,$97,$79,$77,$77,$78,$66,$76,$66,$68,$88,$77,$99,$99,$97,$97,
    $97,$97,$18,$86,$87,$A7,$97,$97,$97,$97,$97,$97,$18,$88,$66,$76,$66,$67,$86,$88,
    $87,$99,$99,$99,$99,$76,$88,$86,$66,$66,$76,$66,$67,$66,$67,$66,$66,$67,$66,$67,
    $66,$66,$60,$45,$55,$55,$55,$55,$55,$55,$55,$55,$55,$59,$86,$66,$88,$89,$C3,$55,
    $5F,$55,$55,$55,$55,$F5,$48,$68,$95,$5F,$55,$55,$F5,$55,$55,$F5,$33,$C9,$88,$86,
    $76,$68,$68,$74,$35,$55,$55,$55,$55,$5F,$39,$88,$86,$66,$67,$67,$66,$76,$66,$66,
    $67,$66,$67,$66,$66,$76,$68,$35,$5F,$55,$F5,$F5,$F5,$F5,$F5,$F5,$FF,$53,$88,$68,
    $86,$C5,$55,$F5,$F5,$F5,$FF,$5F,$F5,$F5,$38,$68,$A5,$55,$F5,$F5,$5F,$5F,$5F,$55,
    $55,$55,$48,$66,$66,$86,$84,$F5,$5F,$5F,$5F,$5F,$5F,$55,$55,$37,$88,$67,$66,$66,
    $76,$66,$66,$76,$66,$67,$66,$76,$76,$66,$80,$3F,$5F,$35,$F5,$35,$3F,$53,$5F,$5F,
    $5F,$54,$88,$68,$6F,$5F,$5F,$5F,$53,$5F,$53,$5F,$53,$55,$38,$68,$95,$F3,$5F,$53,
    $F5,$35,$F5,$3F,$F5,$FF,$5C,$88,$66,$88,$C5,$5F,$5F,$5F,$5F,$53,$5F,$5F,$FF,$5F,
    $78,$86,$67,$66,$66,$76,$66,$66,$66,$66,$76,$66,$66,$66,$60,$45,$55,$5F,$55,$5F,
    $55,$5F,$F5,$FF,$5F,$54,$88,$88,$35,$FF,$F5,$F5,$55,$55,$55,$55,$55,$F5,$C8,$88,
    $95,$55,$55,$F5,$55,$55,$55,$55,$5F,$5F,$5F,$78,$66,$84,$5F,$F5,$F5,$55,$55,$5F,
    $55,$F5,$35,$F5,$36,$86,$66,$67,$66,$66,$76,$66,$66,$67,$66,$67,$66,$66,$86,$79,
    $94,$94,$99,$49,$49,$93,$FF,$F5,$3F,$F7,$86,$8C,$5F,$F5,$F5,$44,$49,$94,$99,$49,
    $94,$94,$68,$88,$89,$49,$49,$49,$49,$94,$99,$44,$3F,$FF,$F5,$C8,$68,$7F,$F5,$FF,
    $53,$C4,$99,$99,$94,$3F,$5F,$FF,$54,$88,$66,$66,$66,$76,$66,$66,$66,$66,$67,$66,
    $67,$66,$88,$80,$80,$00,$88,$08,$00,$4F,$FF,$FF,$FF,$78,$86,$6F,$FF,$FF,$39,$88,
    $88,$88,$88,$88,$88,$80,$88,$68,$68,$88,$88,$88,$08,$80,$88,$88,$6F,$FF,$FF,$38,
    $68,$45,$FF,$F5,$46,$80,$88,$08,$00,$09,$FF,$5F,$FF,$88,$86,$66,$66,$66,$66,$76,
    $66,$67,$66,$66,$76,$66,$68,$86,$88,$66,$68,$68,$6E,$FF,$FF,$FF,$36,$86,$68,$9F,
    $FF,$3F,$90,$80,$88,$88,$88,$88,$80,$86,$68,$86,$88,$88,$88,$86,$68,$66,$68,$86,
    $84,$FF,$FF,$37,$88,$FF,$FF,$F3,$08,$88,$88,$66,$66,$80,$95,$FF,$FF,$90,$66,$66,
    $66,$76,$66,$66,$66,$66,$67,$66,$66,$66,$68,$88,$88,$88,$86,$87,$FF,$FF,$EF,$F4,
    $08,$88,$68,$4F,$FF,$FF,$99,$99,$99,$99,$99,$99,$99,$66,$86,$68,$74,$C4,$C9,$68,
    $66,$66,$66,$66,$8C,$FF,$EF,$36,$86,$FF,$FF,$F9,$88,$88,$88,$88,$88,$86,$63,$FF,
    $EF,$40,$86,$66,$66,$66,$66,$66,$66,$67,$66,$67,$66,$76,$66,$68,$88,$88,$88,$9F,
    $FE,$FE,$FF,$98,$88,$68,$88,$CF,$EE,$EF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$C8,$68,$68,
    $AF,$FF,$FF,$88,$88,$88,$88,$88,$6E,$FE,$FF,$C6,$87,$FE,$EE,$F7,$08,$86,$66,$86,
    $86,$88,$8C,$FE,$FF,$C0,$66,$66,$66,$76,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,
    $68,$68,$8C,$FE,$EF,$EF,$E9,$06,$88,$68,$88,$CF,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,
    $EF,$C0,$66,$68,$9F,$EE,$EE,$CC,$CC,$CC,$CC,$CC,$3E,$EE,$EF,$48,$87,$FE,$EF,$E6,
    $88,$68,$68,$66,$68,$68,$0C,$FE,$EE,$C0,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,
    $66,$66,$66,$66,$86,$88,$CF,$EE,$EE,$E3,$68,$88,$68,$66,$88,$CE,$EE,$EE,$EE,$EE,
    $EE,$EE,$EE,$EE,$EE,$C0,$68,$68,$AF,$EE,$EE,$EF,$EF,$EF,$EF,$EE,$EE,$EE,$EE,$68,
    $07,$FE,$EE,$E6,$86,$66,$66,$66,$66,$68,$8C,$EE,$EF,$C0,$66,$66,$66,$66,$66,$66,
    $66,$66,$76,$67,$66,$66,$66,$66,$68,$7E,$FD,$EE,$EF,$C0,$88,$86,$68,$68,$88,$CE,
    $EE,$EE,$EE,$FE,$FE,$FE,$EE,$EE,$EE,$98,$86,$88,$AE,$EE,$EE,$ED,$ED,$ED,$EE,$EE,
    $EE,$EE,$F9,$06,$87,$EE,$EE,$E7,$88,$66,$66,$66,$66,$88,$8C,$EE,$EE,$C0,$68,$66,
    $66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$68,$8A,$EE,$EE,$EE,$E9,$08,$68,$86,
    $86,$68,$88,$CE,$DE,$EE,$76,$66,$66,$66,$76,$76,$76,$68,$86,$88,$AE,$EE,$DE,$EE,
    $ED,$EE,$DE,$DE,$DE,$EE,$98,$88,$86,$EE,$DE,$E9,$86,$66,$66,$66,$66,$68,$7E,$EE,
    $DE,$98,$86,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$88,$AF,$ED,$ED,$EE,
    $78,$68,$88,$68,$68,$68,$88,$9E,$DD,$DE,$90,$68,$68,$88,$68,$68,$66,$86,$86,$88,
    $9E,$DE,$DE,$CD,$CE,$CD,$EE,$DE,$ED,$E7,$08,$88,$88,$CE,$ED,$EE,$68,$88,$66,$66,
    $68,$88,$BE,$DE,$DE,$78,$88,$66,$66,$66,$66,$66,$66,$66,$66,$76,$67,$66,$68,$8B,
    $ED,$DD,$DE,$C6,$08,$88,$88,$88,$88,$88,$88,$6E,$DE,$DD,$E9,$88,$88,$88,$80,$88,
    $88,$88,$88,$88,$AE,$DD,$ED,$66,$66,$66,$8C,$ED,$DD,$EC,$88,$88,$88,$CE,$DD,$DE,
    $C6,$88,$88,$88,$88,$8A,$ED,$DD,$EE,$08,$86,$86,$66,$66,$66,$66,$66,$67,$66,$66,
    $66,$66,$80,$BE,$DD,$DD,$EE,$BC,$CB,$CB,$CB,$4B,$CB,$CA,$88,$8B,$ED,$DD,$DE,$DC,
    $BC,$BC,$BC,$BC,$BC,$BC,$A8,$88,$AE,$DD,$DC,$86,$88,$88,$88,$CD,$DD,$DD,$C8,$86,
    $68,$7E,$DD,$DD,$DE,$BB,$9B,$AB,$9B,$CE,$DD,$DD,$E9,$88,$86,$66,$66,$66,$66,$66,
    $66,$66,$66,$66,$66,$68,$86,$CD,$CD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$EB,$88,$86,
    $CD,$DD,$DB,$DD,$DD,$DD,$DD,$DD,$DD,$DE,$C8,$88,$9D,$DD,$DD,$88,$68,$88,$88,$6E,
    $DD,$DD,$EA,$86,$88,$8A,$ED,$DD,$DD,$DE,$DE,$DE,$DD,$DD,$BD,$DD,$C6,$88,$86,$66,
    $66,$66,$66,$66,$66,$66,$66,$67,$66,$66,$86,$ED,$DB,$DB,$BD,$BD,$DC,$DC,$DB,$DD,
    $BD,$D4,$88,$68,$7D,$DB,$DD,$DB,$DD,$CD,$CD,$CD,$CD,$DD,$B8,$88,$AD,$DC,$DC,$86,
    $88,$68,$88,$07,$EB,$DD,$DE,$78,$88,$88,$BD,$DB,$DB,$DB,$DB,$DB,$DD,$BD,$BD,$DC,
    $28,$88,$86,$68,$66,$86,$66,$66,$66,$66,$66,$66,$66,$68,$86,$DD,$BD,$DD,$DB,$DB,
    $DB,$DB,$DD,$BD,$BD,$DA,$88,$88,$06,$BD,$DD,$DD,$BD,$BD,$BD,$BD,$BD,$BD,$B8,$80,
    $9D,$DB,$DD,$86,$86,$86,$86,$68,$AE,$BD,$BD,$D6,$88,$88,$09,$DD,$DD,$DB,$DB,$DB,
    $DB,$DD,$DD,$96,$88,$88,$68,$66,$66,$66,$86,$68,$66,$66,$66,$66,$66,$68,$88,$BC,
    $CD,$CB,$CC,$DC,$BD,$CD,$BC,$DC,$DB,$C7,$88,$88,$88,$82,$9C,$BC,$DC,$DD,$DD,$CD,
    $DC,$DC,$98,$88,$7C,$DC,$D9,$86,$86,$66,$86,$86,$6B,$CC,$BC,$C7,$88,$88,$88,$69,
    $CC,$DC,$DD,$DD,$DC,$CB,$29,$88,$88,$88,$66,$66,$68,$68,$68,$66,$66,$86,$66,$66,
    $66,$68,$88,$86,$88,$86,$68,$88,$68,$88,$66,$88,$66,$68,$88,$88,$88,$88,$80,$86,
    $62,$88,$68,$66,$66,$66,$88,$88,$86,$66,$28,$88,$66,$66,$66,$88,$88,$28,$86,$88,
    $88,$88,$88,$88,$88,$62,$72,$72,$62,$86,$88,$88,$88,$86,$86,$68,$68,$66,$68,$66,
    $68,$66,$66,$66,$66,$68,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,
    $88,$88,$88,$88,$80,$88,$88,$88,$88,$88,$88,$68,$88,$88,$88,$88,$66,$66,$66,$66,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$80,$88,$08,$88,$88,$88,$88,$88,$86,$66,$68,
    $66,$66,$68,$68,$66,$86,$66,$66,$66,$88,$88,$80,$88,$88,$88,$88,$88,$88,$88,$88,
    $88,$88,$86,$88,$88,$88,$88,$80,$86,$88,$88,$88,$88,$88,$88,$88,$86,$88,$88,$88,
    $66,$66,$66,$68,$80,$80,$88,$00,$88,$66,$88,$88,$80,$88,$88,$88,$88,$88,$88,$08,
    $86,$86,$68,$66,$68,$68,$66,$66,$86,$66,$66,$66,$66,$68,$68,$88,$88,$08,$80,$88,
    $88,$08,$88,$88,$88,$88,$86,$68,$C3,$68,$08,$77,$68,$88,$66,$88,$88,$88,$86,$77,
    $70,$88,$87,$88,$66,$67,$76,$67,$67,$67,$66,$3C,$88,$66,$88,$88,$88,$88,$88,$88,
    $08,$80,$88,$86,$86,$86,$66,$66,$66,$66,$86,$68,$68,$66,$86,$66,$68,$66,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$66,$89,$54,$88,$93,$5F,$F4,$77,$F3,$88,
    $86,$88,$43,$5F,$F4,$68,$83,$F7,$88,$9F,$30,$9F,$F5,$F5,$F8,$45,$98,$86,$66,$88,
    $88,$88,$88,$88,$88,$88,$88,$86,$66,$66,$86,$68,$68,$66,$68,$68,$86,$86,$68,$68,
    $66,$68,$68,$68,$88,$88,$86,$86,$88,$88,$88,$88,$88,$86,$66,$03,$F7,$09,$FF,$C4,
    $3F,$96,$F3,$68,$66,$84,$FF,$44,$3F,$C8,$6F,$53,$78,$9F,$30,$95,$34,$44,$46,$95,
    $C8,$66,$66,$66,$68,$88,$88,$88,$88,$88,$88,$86,$86,$86,$66,$66,$66,$68,$66,$68,
    $68,$66,$66,$66,$66,$66,$66,$66,$88,$68,$66,$86,$86,$86,$66,$66,$86,$68,$68,$6F,
    $38,$6F,$F9,$00,$89,$87,$F3,$68,$68,$7F,$37,$08,$63,$F9,$63,$FF,$C8,$7F,$C0,$9F,
    $C0,$08,$06,$83,$F8,$86,$66,$66,$66,$68,$88,$88,$88,$88,$66,$86,$66,$68,$68,$66,
    $88,$66,$88,$68,$86,$86,$86,$86,$66,$86,$86,$68,$66,$66,$66,$66,$68,$68,$68,$66,
    $66,$66,$60,$7E,$C8,$9E,$C8,$66,$88,$86,$3E,$68,$68,$9F,$C0,$68,$8B,$FC,$8E,$3E,
    $F4,$7F,$30,$9F,$EC,$CC,$A6,$8C,$E7,$06,$88,$68,$86,$66,$68,$68,$68,$68,$68,$66,
    $68,$68,$66,$68,$66,$68,$68,$68,$86,$66,$68,$68,$66,$66,$68,$68,$68,$68,$68,$68,
    $66,$66,$66,$68,$68,$68,$68,$9E,$C8,$7F,$C8,$66,$68,$87,$EC,$78,$68,$4E,$B8,$86,
    $89,$FC,$8E,$C9,$EE,$CE,$C8,$9F,$E3,$E3,$B8,$8C,$E7,$86,$66,$86,$68,$68,$68,$68,
    $66,$86,$86,$86,$86,$68,$68,$66,$88,$66,$86,$68,$86,$86,$86,$86,$68,$86,$86,$66,
    $86,$68,$66,$68,$68,$68,$86,$66,$66,$68,$60,$9E,$C8,$7D,$D6,$88,$87,$87,$EC,$88,
    $80,$AE,$C8,$88,$8C,$D9,$8C,$C7,$9E,$CD,$C8,$AE,$B0,$86,$68,$6C,$E7,$88,$68,$68,
    $66,$86,$66,$66,$86,$86,$86,$86,$68,$66,$86,$68,$66,$86,$88,$68,$86,$86,$68,$66,
    $66,$86,$86,$68,$66,$66,$86,$86,$86,$86,$68,$86,$86,$86,$68,$7D,$C8,$8A,$DC,$77,
    $BB,$77,$CD,$97,$A7,$7C,$DC,$7A,$AD,$C7,$6C,$D7,$0B,$DD,$B8,$7D,$47,$7A,$76,$8B,
    $D7,$88,$68,$66,$86,$66,$66,$88,$68,$68,$68,$66,$68,$68,$68,$66,$88,$68,$68,$68,
    $86,$68,$68,$68,$68,$68,$66,$68,$66,$86,$86,$86,$86,$68,$66,$66,$68,$68,$88,$7C,
    $D8,$86,$BC,$DD,$DC,$A6,$DD,$DD,$DD,$77,$BD,$DD,$CC,$A8,$6C,$D7,$86,$4D,$B0,$9D,
    $DD,$DD,$D7,$6B,$C8,$88,$66,$68,$68,$68,$86,$66,$86,$86,$86,$86,$66,$86,$86,$88,
    $68,$68,$68,$68,$88,$66,$86,$86,$68,$68,$86,$68,$66,$86,$86,$86,$86,$86,$68,$68,
    $66,$66,$68,$8B,$B7,$88,$87,$A9,$96,$88,$A9,$A9,$9A,$68,$69,$9A,$96,$88,$8A,$96,
    $88,$87,$78,$6A,$AA,$9A,$A6,$7D,$B8,$88,$68,$66,$86,$86,$68,$66,$86,$86,$86,$86,
    $86,$68,$68,$68,$68,$68,$86,$68,$68,$86,$86,$86,$68,$68,$68,$68,$66,$88,$68,$66,
    $86,$68,$66,$66,$66,$86,$86,$87,$DB,$88,$88,$80,$88,$88,$88,$88,$88,$86,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$80,$88,$AD,$78,$88,$68,$86,$66,$86,$86,$86,
    $68,$88,$68,$68,$68,$66,$86,$68,$86,$86,$88,$88,$88,$68,$68,$88,$68,$86,$86,$68,
    $68,$66,$86,$86,$68,$68,$86,$86,$86,$68,$88,$86,$99,$68,$88,$88,$88,$88,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$88,$86,$88,$88,$88,$88,$88,$86,$AA,$88,$86,$86,$86,
    $86,$86,$86,$86,$86,$86,$86,$86,$88,$68,$68,$86,$86,$86,$86,$68,$88,$86,$88,$68,
    $68,$68,$66,$68,$86,$68,$66,$68,$68,$66,$68,$68,$66,$86,$68,$88,$88,$88,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$68,$86,$86,$66,$88,$68,$86,$88,$68,$88,$88,$88,$88,
    $88,$68,$66,$68,$66,$86,$68,$68,$66,$88,$86,$86,$68,$68,$68,$68,$68,$66,$88,$68,
    $86,$86,$68,$68,$68,$86,$86,$86,$66,$86,$86,$86,$86,$86,$66,$86,$68,$66,$86,$88,
    $88,$88,$88,$68,$86,$88,$88,$68,$88,$68,$68,$86,$68,$66,$88,$68,$68,$68,$68,$68,
    $68,$68,$88,$88,$88,$86,$68,$66,$86,$68,$66,$68,$88,$66,$88,$88,$68,$68,$86,$88,
    $68,$68,$68,$68,$86,$88,$68,$88,$66,$86,$86,$68,$86,$86,$68,$66,$86,$68,$68,$68,
    $66,$86,$68,$88,$88,$88,$86,$88,$66,$66,$86,$86,$88,$86,$86,$68,$68,$66,$86,$86,
    $86,$86,$86,$86,$86,$86,$88,$88,$86,$86,$86,$86,$86,$86,$88,$86,$88,$86,$86,$66,
    $88,$66,$86,$86,$88,$68,$68,$86);
{ --- Logo : fin --- }

Const
  SplN = 8;                  { etapes }
  SplW = 500;                { boite }
  SplH = 300;
  SplDots = 16;              { cercles de la progression }
  SplSubMax = 16;            { sous-etapes (modules charges) par etape }

Var
  SplBuf, SplCur, SplSub, SplX, SplY : LongInt;

{ registre du DAC du mode 12h pour la couleur I (palette de l'attribut
  par defaut : 0-5, 14h, 7, 38h-3Fh) }
Function SplDac(I : LongInt) : LongInt;
Begin
  If I = 6 Then SplDac := $14
  Else If I < 8 Then SplDac := I
  Else SplDac := $38 + I - 8;
End;

Procedure SPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < 640) And (Y >= 0) And (Y < 480) Then Mem[0:SplBuf + Y * 640 + X] := C;
End;

Procedure SBar(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, A : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > 639 Then X2 := 639;
  If Y2 > 479 Then Y2 := 479;
  For Y := Y1 To Y2 Do
  Begin
    A := SplBuf + Y * 640;
    For X := X1 To X2 Do Mem[0:A + X] := C;
  End;
End;

{ cadre d'un point : haut et gauche Lt, bas et droite Dk }
Procedure SEdge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  SBar(X1, Y1, X2, Y1, Lt); SBar(X1, Y1, X1, Y2, Lt);
  SBar(X1, Y2, X2, Y2, Dk); SBar(X2, Y1, X2, Y2, Dk);
End;

{ texte (police 8 x 16 de la carte VGA) ; Bold : deux fois decale }
Procedure SText(X, Y : LongInt; S : String; C : LongInt; Bold : Boolean);
Var I, R, K, B : LongInt;
Begin
  If VmFontBuf = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To 15 Do
    Begin
      B := Mem[0:VmFontBuf + Ord(S[I]) * 16 + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            SPix(X + (I - 1) * 8 + K, Y + R, C);
            If Bold Then SPix(X + (I - 1) * 8 + K + 1, Y + R, C);
          End;
    End;
End;

{ disque plein (rayon R) et cercle (contour) }
Procedure SDisc(CX, CY, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R Do Inc(W);
    SBar(CX - W, CY + Dy, CX + W, CY + Dy, C);
  End;
End;

Procedure SRing(CX, CY, R, C : LongInt);
Var A, X, Y, Px, Py : LongInt;
Begin
  { huit octants (algorithme du point milieu) }
  X := R; Y := 0; A := 1 - R;
  While X >= Y Do
  Begin
    For Px := -1 To 1 Do
      If Px <> 0 Then
        For Py := -1 To 1 Do
          If Py <> 0 Then
          Begin
            SPix(CX + Px * X, CY + Py * Y, C); SPix(CX + Px * Y, CY + Py * X, C);
          End;
    Inc(Y);
    If A < 0 Then A := A + 2 * Y + 1
    Else
    Begin
      Dec(X);
      A := A + 2 * (Y - X) + 1;
    End;
  End;
End;

{ recopie de la zone (X1, Y1)-(X2, Y2) dans les quatre plans de la VGA.
  En mode 12h, chaque octet ecrit dans la memoire de la carte est lent
  (une machine virtuelle doit l'emuler) : on n'ecrit que les octets qui
  changent. SplPl garde ce que contient la carte (quatre plans de 38400
  octets, a zero apres le changement de mode), SplNw les plans calcules.
  Les couleurs sont renumerotees (C xor 6, voir SplStart) pour que le
  fond (couleur 6) soit 0 dans les quatre plans : rien a ecrire pour lui. }
Procedure SFlush(X1, Y1, X2, Y2 : LongInt);
Var P, Y, BX, B1, B2, K, A, C, Bit, B0, Bb1, Bb2, Bb3, Pl, Nw, O : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > 639 Then X2 := 639;
  If Y2 > 479 Then Y2 := 479;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Pl := SplBuf + 307200; Nw := Pl + 153600;
  B1 := X1 Div 8; B2 := X2 Div 8;
  For Y := Y1 To Y2 Do
    For BX := B1 To B2 Do
    Begin
      A := SplBuf + Y * 640 + BX * 8;
      B0 := 0; Bb1 := 0; Bb2 := 0; Bb3 := 0;
      For K := 0 To 7 Do
      Begin
        C := Mem[0:A + K] Xor 6;
        If C <> 0 Then
        Begin
          Bit := $80 Shr K;
          If (C And 1) <> 0 Then B0 := B0 Or Bit;
          If (C And 2) <> 0 Then Bb1 := Bb1 Or Bit;
          If (C And 4) <> 0 Then Bb2 := Bb2 Or Bit;
          If (C And 8) <> 0 Then Bb3 := Bb3 Or Bit;
        End;
      End;
      A := Nw + Y * 80 + BX;
      Mem[0:A] := B0; Mem[0:A + 38400] := Bb1; Mem[0:A + 76800] := Bb2; Mem[0:A + 115200] := Bb3;
    End;
  For P := 0 To 3 Do
  Begin
    Port[$3C4] := 2; Port[$3C5] := 1 Shl P;
    For Y := Y1 To Y2 Do
    Begin
      O := P * 38400 + Y * 80;
      For BX := B1 To B2 Do
      Begin
        C := Mem[0:Nw + O + BX];
        If C <> Mem[0:Pl + O + BX] Then
        Begin
          Mem[0:Pl + O + BX] := C;
          Mem[0:$A0000 + Y * 80 + BX] := C;
        End;
      End;
    End;
  End;
  Port[$3C4] := 2; Port[$3C5] := $0F;
End;

Function SplTitle : String;
Begin
  SplTitle := 'D'#130'marrage d''OS/2-0';
End;

Function SplLabel(I : LongInt) : String;
Begin
  Case I Of
    0 : SplLabel := 'M'#130'moire, processeur et vid'#130'o';
    1 : SplLabel := 'Disques durs et lecteur de CD-ROM';
    2 : SplLabel := 'Partition d''amor'#135'age (' + Copy(BootIfsName, 1, Pos('.', BootIfsName) - 1) + ')';
    3 : SplLabel := 'Configuration (CONFIG.SYS)';
    4 : SplLabel := 'Biblioth'#138'ques du syst'#138'me';
    5 : SplLabel := 'Syst'#138'mes de fichiers install'#130's';
    6 : SplLabel := 'Presentation Manager';
  Else
    SplLabel := 'Bureau (Workplace Shell)';
  End;
End;

{ cercles de la progression : etapes finies, plus les modules charges
  pendant l'etape en cours }
Procedure SplDotsPaint;
Var I, N, CX, CY, Sub : LongInt;
Begin
  Sub := SplSub;
  If Sub > SplSubMax - 1 Then Sub := SplSubMax - 1;
  N := ((SplCur * SplSubMax + Sub) * SplDots) Div (SplN * SplSubMax);
  CY := SplY + SplH - 30;
  SBar(SplX + 8, CY - 11, SplX + SplW - 9, CY + 11, 3);
  For I := 0 To SplDots - 1 Do
  Begin
    CX := SplX + 26 + ((SplW - 52) * I) Div (SplDots - 1);
    If I < N Then
    Begin
      SDisc(CX, CY, 8, 13);
      SRing(CX, CY, 8, 10);
      SDisc(CX - 2, CY - 2, 2, 14);
    End
    Else If I = N Then
    Begin
      SDisc(CX, CY, 8, 15);
      SRing(CX, CY, 8, 11);
      SRing(CX, CY, 9, 13);
    End
    Else
    Begin
      SDisc(CX, CY, 8, 5);
      SRing(CX, CY, 8, 4);
    End;
  End;
End;

{ coche verte dans la case (X, Y) de 12 x 12 points }
Procedure SplCheck(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    SPix(X + 2, Y + 5 + K, 2); SPix(X + 3, Y + 6 + K, 2); SPix(X + 4, Y + 7 + K, 2);
    SPix(X + 5, Y + 6 + K, 2); SPix(X + 6, Y + 5 + K, 2); SPix(X + 7, Y + 4 + K, 2);
    SPix(X + 8, Y + 3 + K, 2); SPix(X + 9, Y + 2 + K, 2);
  End;
End;

Procedure SplList;
Var I, Y, TX, C, K : LongInt;
Begin
  TX := SplX + 164;
  For I := 0 To SplN - 1 Do
  Begin
    Y := SplY + 80 + I * 18;
    SBar(TX - 12, Y, SplX + SplW - 8, Y + 16, 3);
    SBar(TX, Y + 2, TX + 11, Y + 13, 5);
    SEdge(TX, Y + 2, TX + 11, Y + 13, 4, 5);
    SEdge(TX + 1, Y + 3, TX + 10, Y + 12, 0, 3);
    If I < SplCur Then SplCheck(TX + 1, Y + 2);
    If I = SplCur Then
    Begin
      For K := 0 To 3 Do SBar(TX - 10 + K, Y + 4 + K, TX - 10 + K, Y + 10 - K, 0);
      SText(TX + 18, Y, SplLabel(I), 0, True);
    End
    Else
    Begin
      If I < SplCur Then C := 0 Else C := 4;
      SText(TX + 18, Y, SplLabel(I), C, False);
    End;
  End;
End;

Procedure SplPaint(Full : Boolean);
Var X, Y, X1, Y1, X2, Y2, B : LongInt;
Begin
  X1 := SplX; Y1 := SplY; X2 := SplX + SplW - 1; Y2 := SplY + SplH - 1;
  If Full Then
  Begin
    SBar(0, 0, 639, 479, 6);
    { boite de dialogue : cadre, barre de titre }
    SBar(X1, Y1, X2, Y2, 3);
    SEdge(X1, Y1, X2, Y2, 3, 0);
    SEdge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, 5, 4);
    SBar(X1 + 3, Y1 + 3, X2 - 3, Y1 + 22, 1);
    SText(X1 + (SplW - Length(SplTitle) * 8) Div 2, Y1 + 5, SplTitle, 5, True);
    { logo sur son fond sombre, dans un cadre en creux }
    SBar(X1 + 10, Y1 + 32, X1 + 149, Y1 + 219, 6);
    SEdge(X1 + 9, Y1 + 31, X1 + 150, Y1 + 220, 4, 5);
    For Y := 0 To SplLogoH - 1 Do
      For X := 0 To SplLogoW - 1 Do
      Begin
        B := SplLogo[Y * (SplLogoW Div 2) + X Div 2];
        If (X And 1) = 0 Then B := B Shr 4 Else B := B And 15;
        SPix(X1 + 16 + X, Y1 + 40 + Y, B);
      End;
    SText(X1 + 164, Y1 + 38, 'Veuillez patienter pendant la', 0, False);
    SText(X1 + 164, Y1 + 54, 'pr'#130'paration d''OS/2-0.', 0, False);
  End;
  SplList;
  SplDotsPaint;
  If Full Then SFlush(0, 0, 639, 479)
  Else
  Begin
    SFlush(X1 + 150, Y1 + 78, X2 - 8, Y1 + 80 + SplN * 18);
    SFlush(X1 + 8, Y2 - 42, X2 - 8, Y2 - 18);
  End;
End;

Procedure SplStart;
Var I : LongInt;
Begin
  If SplOn Or (VmFontBuf = 0) Or Not SUsed[0] Then Exit;
  { image d'un octet par point, puis le contenu de la carte et les plans
    calcules (SFlush) }
  SplBuf := PAlloc(307200 + 2 * 153600);
  If SplBuf = 0 Then Exit;
  For I := 0 To 153600 Div 4 - 1 Do MemL[0:SplBuf + 307200 + I * 4] := 0;
  { etat du VGA en mode texte, pour VIOCALLS.DLL (KrnVideo 6) : il est
    charge pendant que la carte est en mode graphique }
  SplSnap := KAlloc(5120);
  If SplSnap <> 0 Then
  Begin
    For I := 0 To 255 Do
    Begin
      Port[$3C7] := I;
      Mem[0:SplSnap + I * 3] := Port[$3C9]; Mem[0:SplSnap + I * 3 + 1] := Port[$3C9];
      Mem[0:SplSnap + I * 3 + 2] := Port[$3C9];
    End;
    For I := 0 To 17 Do
    Begin
      If Port[$3DA] = 0 Then ;
      Port[$3C0] := I;
      If I < 16 Then Mem[0:SplSnap + 768 + I] := Port[$3C1]
      Else Mem[0:SplSnap + 768 + I] := Port[$3C1];
      If Port[$3DA] = 0 Then ;
      Port[$3C0] := $20;
    End;
    Port[$3D4] := $14; Mem[0:SplSnap + 786] := Port[$3D5];
    Port[$3D4] := $09; Mem[0:SplSnap + 787] := Port[$3D5];
    Port[$3D4] := $0A; Mem[0:SplSnap + 788] := Port[$3D5];
    Port[$3D4] := $0B; Mem[0:SplSnap + 789] := Port[$3D5];
    MoveMem(VmFontBuf, SplSnap + 1024, 4096);
  End;
  { l'ecran texte (messages d'OS2LDR et du noyau) passe dans le tampon
    de la session 0, ou la console continue d'ecrire }
  MoveMem($B8000, SLvb[0], ScrCols * ScrRows * 2);
  For I := 0 To 7 Do MemL[0:SPT[0] + ($B8 + I) * 4] := (SLvb[0] + I * 4096) Or 7;
  FlushTlb;
  SplRedir := True;
  BiosRegs($0012, 0, 0, 0, 0, 0, 0);
  BiosInt($10);
  For I := 0 To 15 Do
  Begin
    Port[$3C8] := SplDac(I Xor 6);
    Port[$3C9] := SplPal[I * 3] Shr 2; Port[$3C9] := SplPal[I * 3 + 1] Shr 2; Port[$3C9] := SplPal[I * 3 + 2] Shr 2;
  End;
  SplX := (640 - SplW) Div 2; SplY := (480 - SplH) Div 2;
  SplCur := 0; SplSub := 0; SplWantText := False;
  SplOn := True;
  { ecran eteint (registre 1 du sequenceur, bit 5) pendant le premier
    dessin : la boite apparait d'un coup, sans que l'on voie les plans de
    couleur se remplir l'un apres l'autre }
  Port[$3C4] := 1; I := Port[$3C5];
  Port[$3C5] := I Or $20;
  SplPaint(True);
  Port[$3C4] := 1; Port[$3C5] := I And Not $20;
End;

{ retour a la console texte : mode 03h, journal de la session 0 }
Procedure SplToText;
Var P : LongInt;
Begin
  If Not SplOn Then Exit;
  SplOn := False;
  BiosRegs($0003, 0, 0, 0, 0, 0, 0);
  BiosInt($10);
  If SplRedir Then
  Begin
    SplRedir := False;
    If FgSess = 0 Then
    Begin
      asm
        cli
      end;
      MemL[0:PageDir] := KernPT Or 7;
      FlushTlb;
      SessMap(0, True);
      MoveMem(SLvb[0], $B8000, ScrCols * ScrRows * 2);
      MemL[0:PageDir] := CurPde;
      FlushTlb;
      asm
        sti
      end;
      P := CurRow * ScrCols + CurCol;
      If CurSess <> 0 Then P := SCurRow[0] * ScrCols + SCurCol[0];
      Port[$3D4] := $0F; Port[$3D5] := P And $FF;
      Port[$3D4] := $0E; Port[$3D5] := (P Shr 8) And $FF;
    End;
  End;
  If SplBuf <> 0 Then PFree(SplBuf);
  SplBuf := 0;
End;

{ Presentation Manager prend l'ecran : la boite reste affichee jusqu'a
  son changement de mode ; la session 0 garde son tampon (SplRedir :
  DoSwitch ne le remplace pas par la memoire de la carte) }
Procedure SplPmEnd;
Begin
  If Not SplOn Then Exit;
  SplCur := SplN;
  SplPaint(False);
  SplOn := False;
  If SplBuf <> 0 Then PFree(SplBuf);
  SplBuf := 0;
End;

{ Echap : pendant le demarrage, les interruptions sont souvent masquees ;
  le controleur du clavier est donc aussi lu ici (octets de la souris
  laisses a leur place) }
Procedure SplPoll;
Var N, Sc : LongInt;
Begin
  N := 0;
  While (N < 16) And ((Port[$64] And $21) = 1) Do
  Begin
    Sc := Port[$60];
    If Sc = 1 Then SplWantText := True;
    Inc(N);
  End;
End;

{ etape K en cours (les precedentes sont cochees) }
Procedure SplStep(K : LongInt);
Begin
  If Not SplOn Then Exit;
  SplPoll;
  If SplWantText Then
  Begin
    SplToText;
    Exit;
  End;
  SplCur := K; SplSub := 0;
  SplPaint(False);
End;

{ un module (DLL, IFS) de plus : un pas de la progression }
Procedure SplTick;
Begin
  If Not SplOn Then Exit;
  SplPoll;
  If SplWantText Then
  Begin
    SplToText;
    Exit;
  End;
  Inc(SplSub);
  SplDotsPaint;
  SFlush(SplX + 8, SplY + SplH - 42, SplX + SplW - 9, SplY + SplH - 18);
End;

{ ==================================================================== }
{ Console serie (COM1) : console d'AWS EC2, terminal VT100/xterm        }
{ ==================================================================== }

Var
  SerPid, SerPidSer, SerChkT, SerWdHead, SerWdT : LongInt;

{ interruptions du port serie (IRQ 4) : emission par tampon, reception }
Procedure SerialIrqInit;
Var B : LongInt;
Begin
  If Not SerialOk Then Exit;
  SerIer := 1;
  asm
    pushfd
    cli
  end;
  SetGate($24, LongInt(@IrqSerial));
  Port[Com1 + 2] := $C7;
  B := Port[Com1 + 5]; B := Port[Com1]; B := Port[Com1 + 2]; B := Port[Com1 + 6];
  Port[Com1 + 4] := $0B;          { DTR, RTS, OUT2 (ligne d'interruption) }
  SerTxBusy := SerTxHead <> SerTxTail;
  If SerTxBusy Then Port[Com1 + 1] := SerIer Or $02 Else Port[Com1 + 1] := SerIer;
  SerIrqOn := True;
  SerWdT := Ticks; SerWdHead := SerTxHead; SerChkT := 0;
  Port[$21] := Port[$21] And Not $10;
  asm
    popfd
  end;
End;

{ SET SERIALCONSOLE=NON (CONFIG.SYS) : le port ne sert qu'au journal }
Procedure SerialConfig;
Var V : String;
Begin
  If EnvFind('SERIALCONSOLE') = 0 Then Exit;
  V := UpStr(Copy(PStr(EnvFind('SERIALCONSOLE')), 1, 3));
  If (V = 'NON') Or (V = 'OFF') Or (V = 'NO') Or (V = '0') Then
  Begin
    SerConAllowed := False;
    SerIer := 0;
    If SerIrqOn And Not SerTxBusy Then Port[Com1 + 1] := 0;
  End;
End;

{ place libre dans la file du clavier de la session de la console }
Function SerQFree : LongInt;
Var H, T, Ks : LongInt;
Begin
  If SerKeySess >= 0 Then Ks := SerKeySess Else Ks := SerSess;
  If Ks = CurSess Then
  Begin
    H := KbdHead; T := KbdTail;
  End
  Else
  Begin
    H := SKbdHead[Ks]; T := SKbdTail[Ks];
  End;
  SerQFree := 63 - ((H - T) And 63);
End;

{ une touche (caractere + code Shl 8, etat des touches) pour la session }
Procedure SerKey(V, Xt : LongInt);
Var N, Ks : LongInt;
Begin
  If SerKeySess >= 0 Then Ks := SerKeySess Else Ks := SerSess;
  If (Ks < 0) Or Not SUsed[Ks] Then Exit;
  asm
    pushfd
    cli
  end;
  If Ks = CurSess Then
  Begin
    N := (KbdHead + 1) And 63;
    If N <> KbdTail Then
    Begin
      KbdBuf[KbdHead] := V; KbdXt[KbdHead] := Xt; KbdTm[KbdHead] := Ticks * 10;
      KbdHead := N;
    End;
  End
  Else
  Begin
    N := (SKbdHead[Ks] + 1) And 63;
    If N <> SKbdTail[Ks] Then
    Begin
      SKbdBuf[Ks * 64 + SKbdHead[Ks]] := V; SKbdXt[Ks * 64 + SKbdHead[Ks]] := Xt;
      SKbdTm[Ks * 64 + SKbdHead[Ks]] := Ticks * 10;
      SKbdHead[Ks] := N;
    End;
  End;
  asm
    popfd
  end;
End;

{ caractere (CP850) : code de la touche d'apres les tables du clavier }
Procedure SerKeyChar(C : LongInt);
Var I : LongInt;
Begin
  If (C <= 0) Or (C > 255) Then Exit;
  If C >= 128 Then
  Begin
    SerKey(C, 0);
    Exit;
  End;
  If (C >= Ord('A')) And (C <= Ord('Z')) Then
  Begin
    I := Pos(Chr(C), KeyHighV);
    If I > 0 Then SerKey(((I - 1) Shl 8) Or C, $0002) Else SerKey(C, 0);
    Exit;
  End;
  I := Pos(Chr(C), KeyLowV);
  If I > 0 Then
  Begin
    SerKey(((I - 1) Shl 8) Or C, 0);
    Exit;
  End;
  I := Pos(Chr(C), KeyHighV);
  If I > 0 Then SerKey(((I - 1) Shl 8) Or C, $0002) Else SerKey(C, 0);
End;

{ Unicode -> CP850 (caractere recu en UTF-8) }
Function SerUniToCp(U : LongInt) : LongInt;
Var I : LongInt;
Begin
  SerUniToCp := Ord('?');
  If U < 128 Then
  Begin
    SerUniToCp := U;
    Exit;
  End;
  For I := 0 To 127 Do
    If Cp850Uni[I] = U Then
    Begin
      SerUniToCp := 128 + I;
      Exit;
    End;
End;

{ fin d'une sequence d'echappement : ESC [ n ~, ESC [ A..D/H/F, ESC O x }
Procedure SerEscFinal(F, N : LongInt);
Const Gray = $10000;
Begin
  Case Chr(F) Of
    'A' : SerKey($4800, Gray);
    'B' : SerKey($5000, Gray);
    'C' : SerKey($4D00, Gray);
    'D' : SerKey($4B00, Gray);
    'H' : SerKey($4700, Gray);
    'F' : SerKey($4F00, Gray);
    'P' : SerKey($3B00, 0);
    'Q' : SerKey($3C00, 0);
    'R' : SerKey($3D00, 0);
    'S' : SerKey($3E00, 0);
    'Z' : SerKey($0F00, $0002);
    '~' :
      Case N Of
        1, 7 : SerKey($4700, Gray);
        2    : SerKey($5200, Gray);
        3    : SerKey($5300, Gray);
        4, 8 : SerKey($4F00, Gray);
        5    : SerKey($4900, Gray);
        6    : SerKey($5100, Gray);
        11..15 : SerKey(($3B + N - 11) Shl 8, 0);
        17..21 : SerKey(($40 + N - 17) Shl 8, 0);
        23   : SerKey($8500, 0);
        24   : SerKey($8600, 0);
      End;
  End;
End;

{ un octet recu du terminal }
Procedure SerRxByte(B : LongInt);
Var I : LongInt;
Begin
  If SerUtfNeed > 0 Then
  Begin
    If (B And $C0) = $80 Then
    Begin
      SerUtfCp := (SerUtfCp Shl 6) Or (B And 63);
      Dec(SerUtfNeed);
      If SerUtfNeed = 0 Then SerKeyChar(SerUniToCp(SerUtfCp));
      Exit;
    End;
    SerUtfNeed := 0;
  End;
  If SerEsc = 1 Then
  Begin
    If B = Ord('[') Then
    Begin
      SerEsc := 2; SerEscNum := 0;
      Exit;
    End;
    If B = Ord('O') Then
    Begin
      SerEsc := 3;
      Exit;
    End;
    SerEsc := 0;
    SerKey($011B, 0);
  End
  Else If (SerEsc = 2) Or (SerEsc = 4) Then
  Begin
    { parametres : le premier nombre compte (les modificateurs ";n" non) }
    If (B >= Ord('0')) And (B <= Ord('9')) Then
    Begin
      If SerEsc = 2 Then SerEscNum := SerEscNum * 10 + B - Ord('0');
      Exit;
    End;
    If B = Ord(';') Then
    Begin
      SerEsc := 4;
      Exit;
    End;
    SerEsc := 0;
    SerEscFinal(B, SerEscNum);
    Exit;
  End
  Else If SerEsc = 3 Then
  Begin
    SerEsc := 0;
    SerEscFinal(B, 0);
    Exit;
  End;
  If (B <> 10) Then
    If B <> 13 Then SerLastCr := False;
  Case B Of
    27 :
      Begin
        SerEsc := 1;
        SerEscT := Ticks;
      End;
    13 :
      Begin
        SerLastCr := True;
        SerKey($1C0D, 0);
      End;
    10 :
      If SerLastCr Then SerLastCr := False
      Else SerKey($1C0D, 0);
    8, 127 : SerKey($0E08, 0);
    9 : SerKey($0F09, 0);
    1..7, 11, 12, 14..26 :
      Begin
        I := Pos(Chr(B + 96), KeyLowV);
        If I > 0 Then SerKey(((I - 1) Shl 8) Or B, $0004) Else SerKey(B, $0004);
      End;
    32..126 : SerKeyChar(B);
    $C0..$DF :
      Begin
        SerUtfNeed := 1; SerUtfCp := B And $1F;
      End;
    $E0..$EF :
      Begin
        SerUtfNeed := 2; SerUtfCp := B And $0F;
      End;
    $F0..$F7 :
      Begin
        SerUtfNeed := 3; SerUtfCp := B And $07;
      End;
  End;
End;

{ premiere touche recue : une session CMD.EXE pour le terminal }
Procedure SerConStart;
Var P : String; S, Pid : LongInt;
Begin
  If NextSess >= 0 Then Exit;
  P := FindProgram('CMD.EXE');
  If (P = '') And (EnvFind('COMSPEC') <> 0) Then P := FindProgram(PStr(EnvFind('COMSPEC')));
  If P = '' Then
  Begin
    SerOut(#13#10'OS2-Zero : CMD.EXE introuvable, pas de console serie.'#13#10);
    Exit;
  End;
  S := NewSess('Console serie (COM1)', 0);
  If S < 0 Then
  Begin
    SerOut(#13#10'OS2-Zero : plus de session libre pour la console serie.'#13#10);
    Exit;
  End;
  SNew[S] := True;
  NextSess := S;
  Pid := LoadProgram(P, '"' + P + '"');
  If Pid < 0 Then
  Begin
    If NextSess = S Then NextSess := -1;
    SNew[S] := False;
    SerOut(#13#10'OS2-Zero : impossible de charger ' + P + '.'#13#10);
    Exit;
  End;
  Procs[Pid].Parent := -1;
  SerSess := S; SerPid := Pid; SerPidSer := Procs[Pid].Serial;
  SerEsc := 0; SerUtfNeed := 0; SerLastCr := False;
  SerChkT := Ticks;
  KLog('Console serie ouverte (session ' + IntStr(S) + ', PID ' + IntStr(SerPidSer) + ').');
  SerConOn := True;
  SerOut(#13#10'OS2-Zero ' + KVersion + ' - console serie (COM1, 115200 bauds, UTF-8).'#13#10 +
         'Tapez EXIT pour fermer la console.'#13#10#13#10);
  If Not StartProcess(Pid) Then
  Begin
    SerConOn := False;
    SerSess := -1;
    SerOut('OS2-Zero : impossible de demarrer ' + P + '.'#13#10);
  End;
End;

Procedure SerConEnd;
Begin
  SerConOn := False;
  SerSess := -1;
  SerEsc := 0; SerUtfNeed := 0;
  SerRxHead := SerRxTail;
  SerOut(#13#10'Console serie fermee. Appuyez sur une touche pour en ouvrir une autre.'#13#10);
End;

{ --- pseudo-terminaux (KrnSesCtl 25 a 29) --- }

Function PtyAlive(K : LongInt) : Boolean;
Var P : LongInt;
Begin
  P := PtyPid[K];
  PtyAlive := PtyUsed[K] And (PtySess[K] >= 0) And (P >= 0) And (P < MaxProcs) And Procs[P].Used And
              Procs[P].Running And (Procs[P].Serial = PtyPidSer[K]);
End;

Procedure PtyKill(K : LongInt);
Var S : LongInt;
Begin
  If PtySess[K] > 0 Then
    For S := 0 To MaxProcs - 1 Do
      If Procs[S].Used And Procs[S].Running And (Procs[S].Sess = PtySess[K]) And (S <> CurProc) Then KillOther(S, 1);
  PtyUsed[K] := False;
  PtySess[K] := -1;
End;

{ les octets du terminal passent par le decodeur de la console serie,
  avec l'etat du pseudo-terminal, vers le clavier de sa session }
Function PtyFeed(K, A, N : LongInt) : LongInt;
Var I, SEsc, SNum, ST, SNeed, SCp : LongInt; SCr : Boolean;
Begin
  SEsc := SerEsc; SNum := SerEscNum; ST := SerEscT; SNeed := SerUtfNeed; SCp := SerUtfCp; SCr := SerLastCr;
  SerEsc := PtyEsc[K]; SerEscNum := PtyEscNum[K]; SerEscT := PtyEscT[K]; SerUtfNeed := PtyUtfNeed[K];
  SerUtfCp := PtyUtfCp[K]; SerLastCr := PtyLastCr[K];
  SerKeySess := PtySess[K];
  I := 0;
  If N < 0 Then
  Begin
    { Echap seule depuis un moment : la touche Echap }
    If (SerEsc = 1) And (Ticks - SerEscT > 5) Then
    Begin
      SerEsc := 0;
      SerKey($011B, 0);
    End;
  End
  Else
    While (I < N) And (SerQFree > 4) Do
    Begin
      SerRxByte(Mem[0:A + I]);
      Inc(I);
    End;
  SerKeySess := -1;
  PtyEsc[K] := SerEsc; PtyEscNum[K] := SerEscNum; PtyEscT[K] := SerEscT; PtyUtfNeed[K] := SerUtfNeed;
  PtyUtfCp[K] := SerUtfCp; PtyLastCr[K] := SerLastCr;
  SerEsc := SEsc; SerEscNum := SNum; SerEscT := ST; SerUtfNeed := SNeed; SerUtfCp := SCp; SerLastCr := SCr;
  PtyFeed := I;
End;

Function PtyCtl(Op, P1, P2 : LongInt) : LongInt;
Var K, S, Pid, N, M, Dm : LongInt; P, Cmd, T : String;
Begin
  PtyCtl := -1;
  If Op = 25 Then
  Begin
    { pseudo-terminaux dont le programme proprietaire n'existe plus }
    For K := 0 To MaxPty - 1 Do
      If PtyUsed[K] And ((PtyOwner[K] < 0) Or (PtyOwner[K] >= MaxProcs) Or Not Procs[PtyOwner[K]].Used) Then PtyKill(K);
    K := -1;
    For S := MaxPty - 1 DownTo 0 Do If Not PtyUsed[S] Then K := S;
    If (K < 0) Or (NextSess >= 0) Then Exit;
    If P1 <> 0 Then Cmd := PStr(P1) Else Cmd := '';
    If P2 <> 0 Then T := PStr(P2) Else T := 'Terminal distant';
    { programme : premier mot de la ligne (CMD.EXE par defaut) }
    N := Pos(' ', Cmd);
    If N > 0 Then P := Copy(Cmd, 1, N - 1) Else P := Cmd;
    If P = '' Then P := 'CMD.EXE';
    P := FindProgram(P);
    If (P = '') And (Cmd = '') And (EnvFind('COMSPEC') <> 0) Then P := FindProgram(PStr(EnvFind('COMSPEC')));
    If P = '' Then Exit;
    If PtyBuf[K] = 0 Then PtyBuf[K] := KAlloc(PtySize);
    If PtyBuf[K] = 0 Then Exit;
    S := NewSess(Copy(T, 1, 40), 0);
    If S < 0 Then Exit;
    SNew[S] := True;
    NextSess := S;
    If N > 0 Then Cmd := '"' + P + '" ' + Copy(Cmd, N + 1, 255) Else Cmd := '"' + P + '"';
    Pid := LoadProgram(P, Cmd);
    If Pid < 0 Then
    Begin
      If NextSess = S Then NextSess := -1;
      SNew[S] := False;
      Exit;
    End;
    Procs[Pid].Parent := -1;
    PtyHead[K] := 0; PtyTail[K] := 0;
    PtyEsc[K] := 0; PtyEscNum[K] := 0; PtyEscT[K] := 0; PtyUtfNeed[K] := 0; PtyUtfCp[K] := 0; PtyLastCr[K] := False;
    PtySess[K] := S; PtyPid[K] := Pid; PtyPidSer[K] := Procs[Pid].Serial; PtyOwner[K] := CurProc;
    PtyUsed[K] := True;
    If Not StartProcess(Pid) Then
    Begin
      PtyKill(K);
      Exit;
    End;
    KLog('Pseudo-terminal ' + IntStr(K) + ' : ' + P + ' (session ' + IntStr(S) + ', PID ' + IntStr(PtyPidSer[K]) + ').');
    PtyCtl := K;
    Exit;
  End;
  If (P1 < 0) Or (P1 >= MaxPty) Or Not PtyUsed[P1] Then Exit;
  K := P1;
  Case Op Of
    26 :
      If P2 <> 0 Then
      Begin
        Dm := PtyFeed(K, 0, -1);
        M := MemL[0:P2 + 4];
        N := 0;
        While (N < M) And (PtyHead[K] <> PtyTail[K]) Do
        Begin
          Mem[0:MemL[0:P2] + N] := Mem[0:PtyBuf[K] + PtyHead[K]];
          PtyHead[K] := (PtyHead[K] + 1) And (PtySize - 1);
          Inc(N);
        End;
        If (N = 0) And Not PtyAlive(K) Then PtyCtl := -1 Else PtyCtl := N;
      End;
    27 :
      If (P2 <> 0) And (PtySess[K] >= 0) And SUsed[PtySess[K]] Then PtyCtl := PtyFeed(K, MemL[0:P2], MemL[0:P2 + 4])
      Else PtyCtl := 0;
    28 :
      Begin
        PtyKill(K);
        PtyCtl := 1;
      End;
    29 : PtyCtl := Ord(PtyAlive(K));
  End;
End;

{ tache du noyau : rien a faire tant que le port ne recoit rien (un test
  de deux variables) ; la reception passe a la session de la console }
{ reception par scrutation : les octets que l'interruption n'a pas pris
  (plate-forme ou l'IRQ 4 du port n'arrive pas, AWS EC2 Nitro par
  exemple) ; a 100 Hz, la FIFO de 16 octets suffit pour la frappe }
Procedure SerPollRx;
Var B, N : LongInt;
Begin
  asm
    pushfd
    cli
  end;
  N := 0;
  While ((Port[Com1 + 5] And 1) <> 0) And (N < 64) Do
  Begin
    B := Port[Com1];
    Inc(SerRxTotal);
    If ((SerRxTail + 1) And (SerRxSize - 1)) <> SerRxHead Then
    Begin
      SerRx[SerRxTail] := B;
      SerRxTail := (SerRxTail + 1) And (SerRxSize - 1);
    End
    Else Inc(SerRxLost);
    Inc(N);
  End;
  asm
    popfd
  end;
End;

Procedure SerPoll;
Var B, N : LongInt;
Begin
  If Not SerialOk Then Exit;
  SerPollRx;
  { interruption d'emission qui ne vient pas (port sans IRQ 4) : retour
    a l'ecriture directe (la reception continue par scrutation) }
  If SerIrqOn And SerTxBusy Then
  Begin
    If (SerTxHead <> SerWdHead) Or ((Port[Com1 + 5] And $20) = 0) Then
    Begin
      { le port avance, ou il est occupe (terminal lent) : pas une panne
        de l'interruption }
      SerWdHead := SerTxHead; SerWdT := Ticks;
    End
    Else If Ticks - SerWdT > 100 Then
    Begin
      SerialFlushSync;
      SerIrqOn := False;
      Port[Com1 + 1] := 0;
      KLog('Port serie COM1 sans interruption (IRQ 4) : emission directe, reception par scrutation.');
    End;
  End
  Else SerWdT := Ticks;
  If SerConOn Then
  Begin
    If Ticks - SerChkT >= 25 Then
    Begin
      SerChkT := Ticks;
      If Not Procs[SerPid].Used Or Not Procs[SerPid].Running Or (Procs[SerPid].Serial <> SerPidSer) Then
      Begin
        SerConEnd;
        Exit;
      End;
    End;
    { Echap seule (pas suivie d'une sequence) }
    If (SerEsc = 1) And (SerRxHead = SerRxTail) And (Ticks - SerEscT > 5) Then
    Begin
      SerEsc := 0;
      SerKey($011B, 0);
    End;
  End;
  If SerRxHead = SerRxTail Then Exit;
  If Not SerConOn Then
  Begin
    If Not SerConAllowed Then
    Begin
      SerRxHead := SerRxTail;
      Exit;
    End;
    SerConStart;
    { la touche qui a ouvert la console ne va pas a CMD }
    SerRxHead := SerRxTail;
    Exit;
  End;
  N := 0;
  While (SerRxHead <> SerRxTail) And (N < 64) And (SerQFree > 4) Do
  Begin
    B := SerRx[SerRxHead];
    SerRxHead := (SerRxHead + 1) And (SerRxSize - 1);
    SerRxByte(B);
    Inc(N);
  End;
End;

Procedure Banner;
Begin
  TextAttr := $1F;
  ConPutLn(' OS/2-0 version ' + KVersion + ' - noyau 32 bits OS2KRNL (Pascal, OS2PC)               ');
  TextAttr := $07;
  ConPutLn('Memoire : ' + IntStr(MemTotalKb) + ' Ko, tas du noyau : ' +
           IntStr((HeapEnd - HeapStart) Div 1024) + ' Ko, pagination active.');
  If MouOk And (MouPkLen = 4) Then ConPutLn('Souris PS/2 a molette (IntelliMouse).');
  { carte video : modes VESA releves par le BIOS (INT 10h, 4F00h/4F01h) }
  If KrnVideo(0, 0, 0) <> 0 Then
    ConPutLn('Video : VESA (VBE ' + IntStr(VbeVer Shr 8) + '.' + IntStr(VbeVer And 255) + ', ' + IntStr(VbeMemKb) +
             ' Ko, ' + IntStr(VbeCount) + ' modes graphiques utilisables) ' + VbeOem + '.')
  Else ConPutLn('Video : VGA (pas de BIOS VESA).');
End;

Var
  KBase, KSize, Pid, Code, Runs : LongInt;
  ShellCmd, P2 : String;
  I : LongInt;

BEGIN
  TextAttr := $07;
  AnsiSt := 0; AnsiSR := 0; AnsiSC := 0; AnsiPar := '';
  ConRows := ScrRows;
  ConRowsOwner := -2;
  CurRow := Mem[0:BootInfo + $28];
  CurCol := 0;
  CurProc := -1;
  KernelDir := 'C:\';
  SerialInit;
  InitGdt;
  InitIdt;
  InitTss;
  For I := 0 To 15 Do FBufs[I] := 0;
  NeBoot;
  InitPic;
  InitTimer;
  InitKeyboard;
  SerialIrqInit;
  asm
    sti
  end;
  InitMouse;
  { memoire : tas du noyau entre la fin de l'image et 4 Mo }
  KBase := MemL[0:BootInfo + $1C];
  KSize := MemL[0:BootInfo + $20];
  MemTotalKb := MemL[0:BootInfo + $14] + 1024;
  MemUseKb := MemTotalKb;
  If MemUseKb > MaxPhysKb Then MemUseKb := MaxPhysKb;
  PhysTop := MemUseKb * 1024;
  PCount := 0;
  { tache 0 : le noyau }
  For I := 0 To MaxTasks - 1 Do TkUsed[I] := 0;
  TkUsed[0] := 1; TkProc[0] := -1; TkTid[0] := 1; TkStack[0] := 0;
  CurTask := 0; NTasks := 1; IdleStreak := 0; SliceStart := 0;
  asm
    fninit
    fnsave FpuInit
    fninit
  end;
  HeapInit(KBase + KSize + 65536, ProcWinBase);
  { demarrage d'un disque dur (bloc d'amorcage +34h = 'HD') : partition
    d'amorcage (+38h) et pilote HPFS.IFS charge par OS2LDR (+40h adresse,
    +44h taille), recopie avant la pagination }
  NDisk := 0;
  HdNDirty := 0; HdLastWr := 0; AhciDirty := 0; AhciLastWr := 0;
  BootDisk := -1;
  HdBoot := MemW[0:BootInfo + $34] = $4448;
  CdLetter := -1; CdMedia := False; CdChkT := 0;
  BootPartLba := 0; BootIfsBuf := 0; BootIfsSize := 0; FmtIfs := -1;
  TrapSeq := 0; TrapMsg := ''; TrapProc := -1;
  VmAppDirs := ''; VmAppX := False; VmAppPath := True;  { /PATH:ON par defaut, comme DOS }
  For I := 0 To 25 Do
  Begin
    JoinTgt[I] := '';
    FsaTgt[I] := '';
  End;
  BootIfsName := 'HPFS.IFS';
  If HdBoot Then
  Begin
    BootPartLba := MemL[0:BootInfo + $38];
    BootIfsSize := MemL[0:BootInfo + $44];
    { +48h = 'N' : la partition d'amorcage est en NTFS (NTFS.IFS) }
    If Mem[0:BootInfo + $48] = Ord('N') Then BootIfsName := 'NTFS.IFS';
    If Mem[0:BootInfo + $48] = Ord('F') Then BootIfsName := 'FAT32.IFS';
    If BootIfsSize > 0 Then
    Begin
      BootIfsBuf := KAlloc(BootIfsSize);
      If BootIfsBuf <> 0 Then MoveMem(MemL[0:BootInfo + $40], BootIfsBuf, BootIfsSize)
      Else BootIfsSize := 0;
    End;
  End;
  Mods := Nil;
  ModCap := 0;
  InitPaging;
  InitSessions;
  VmGrabFont;
  FdInit;
  InitExports;
  RootLba := MemL[0:BootInfo + 4];
  RootSize := MemL[0:BootInfo + 8];
  For I := 0 To CacheSlots - 1 Do
  Begin
    CacheLba[I] := -1;
    CacheData[I] := 0;
  End;
  CdRaBuf := 0; CdRaLba := 0; CdRaCnt := 0;
  { ecran de demarrage graphique (disque dur) : etapes cochees }
  SplOn := False; SplRedir := False; SplWantText := False; SplBuf := 0; SplSnap := 0;
  If HdBoot Then SplStart;
  Banner;
  SplStep(1);
  If PhysTop < PhysProcBase + $00400000 Then
    KLog('OS2KRNL: au moins 20 Mo de memoire sont necessaires.');
  AtaInit;
  If (Not AtaFound) And (Not HdBoot) Then
  Begin
    KLog('OS2KRNL: lecteur de CD-ROM ATAPI introuvable.');
    ExitProcess(1);
  End;
  { environnement par defaut, puis CONFIG.SYS }
  EnvSize := 1;
  EnvBlock[0] := 0;
  ShellPath := 'C:\CMD.EXE';
  EnvSet('PATH', 'C:\');
  EnvSet('PROMPT', '$i[$p]');
  EnvSet('OS2_SHELL', 'C:\CMD.EXE');
  NRunLines := 0;
  If HdBoot Then
  Begin
    { C: : partition HPFS du disque dur, montee avant la lecture de
      CONFIG.SYS par le pilote charge en memoire par OS2LDR }
    SplStep(2);
    LoadIfs('C:\' + BootIfsName + ' /CACHE:64 /AUTOCHECK:C');
    HdInit;
    MountIfsVolumes;
    If Not IfsVols[2].Mounted Then
    Begin
      KLog('OS2KRNL: la partition d''amorcage (secteur ' + IntStr(BootPartLba) + ') ne peut pas etre montee en C:.');
      ExitProcess(1);
    End;
  End;
  SplStep(3);
  ModeInit;
  ReadConfigSys;
  TrcAlloc;
  SvLoad;
  SerialConfig;
  { SET BOOTSCREEN=TEXTE : la console plutot que l'ecran de demarrage }
  If SplOn And (EnvFind('BOOTSCREEN') <> 0) Then
    If (UpStr(Copy(PStr(EnvFind('BOOTSCREEN')), 1, 4)) = 'TEXT') Or
       (UpStr(Copy(PStr(EnvFind('BOOTSCREEN')), 1, 3)) = 'NON') Or
       (UpStr(Copy(PStr(EnvFind('BOOTSCREEN')), 1, 3)) = 'OFF') Then SplToText;
  SplStep(4);
  { COMSPEC : celui de CONFIG.SYS (SET COMSPEC=), sinon le PROTSHELL }
  If EnvFind('COMSPEC') = 0 Then EnvSet('COMSPEC', ShellPath);
  { bibliotheque DOSCALLS.DLL (API Dos* d'OS/2), si elle est presente }
  If FindLibrary('DOSCALLS.DLL') <> '' Then
  Begin
    I := LoadModule('DOSCALLS.DLL');
    If I >= 0 Then
      KLog('DOSCALLS.DLL chargee en ' + HexStr(Mods^[I].Base, 8) + 'h (' +
           IntStr(Mods^[I].NExp) + ' fonctions).');
  End;
  { systemes de fichiers installables (IFS=) et leurs volumes }
  SplStep(5);
  For I := 0 To NIfsLines - 1 Do LoadIfs(IfsLines[I]);
  If NIfs > 0 Then
  Begin
    { partitions des disques durs, CD-ROM (demarrage d'un disque dur), puis
      disque virtuel }
    HdInit;
    MountIfsVolumes;
    If HdBoot And AtaFound Then CdMount;
    If RamDiskKb > 0 Then
      If RamDiskNew(RamDiskKb) < 0 Then
        KLog('SYS1719: disque virtuel de ' + IntStr(RamDiskKb) + ' Ko impossible.');
    MountIfsVolumes;
  End;
  If HdBoot And AtaFound And (CdLetter < 0) Then CdMount;
  PutPStr(LongInt(@KCmdLine), 'OS2KRNL', 256);
  { RUN= : programmes detaches, lances avant le processeur de commandes
    et jamais attendus }
  For I := 0 To NRunLines - 1 Do
  Begin
    P2 := RunLines[I];
    ShellCmd := '';
    If Pos(' ', P2) > 0 Then
    Begin
      ShellCmd := Trim(Copy(P2, Pos(' ', P2) + 1, 255));
      P2 := Copy(P2, 1, Pos(' ', P2) - 1);
    End;
    P2 := FindProgram(P2);
    If P2 = '' Then KLog('SYS1041: RUN=' + RunLines[I] + ' : programme introuvable.')
    Else
    Begin
      Pid := LoadProgram(P2, '"' + P2 + '" ' + ShellCmd);
      If Pid < 0 Then KLog('SYS1041: Impossible de charger ' + P2 + ' (erreur ' + IntStr(LastError) + ').')
      Else
      Begin
        Procs[Pid].Parent := -1;
        If StartProcess(Pid) Then KLog('RUN=' + RunLines[I] + ' : lance (PID ' + IntStr(Procs[Pid].Serial) + ').')
        Else KLog('SYS1041: Impossible de demarrer ' + P2 + '.');
      End;
    End;
  End;
  { processeur de commandes (PROTSHELL) : relance a sa fin }
  Runs := 0;
  Repeat
    P2 := FindProgram(ShellPath);
    If P2 = '' Then
    Begin
      KLog('SYS1041: Le processeur de commandes ' + ShellPath + ' est introuvable.');
      ExitProcess(1);
    End;
    ShellCmd := '"' + P2 + '"';
    SplStep(6);
    Pid := LoadProgram(P2, ShellCmd);
    If Pid < 0 Then
    Begin
      KLog('SYS1041: Impossible de charger ' + P2 + ' (erreur ' + IntStr(LastError) + ').');
      ExitProcess(1);
    End;
    Procs[Pid].HandleOpen := True;
    Procs[Pid].Parent := -1;
    SplStep(7);
    If Not StartProcess(Pid) Then
    Begin
      KLog('SYS1041: Impossible de demarrer ' + P2 + '.');
      ExitProcess(1);
    End;
    { console serie (AWS EC2 : on s'y connecte apres le demarrage, l'ecran
      reste noir tant qu'aucune touche n'est envoyee) }
    If SerialOk And SerConAllowed And Not SerHintDone Then
    Begin
      SerHintDone := True;
      SerOut(#13#10'OS2-Zero : console serie (COM1) prete : appuyez sur Entree pour ouvrir CMD.EXE.'#13#10);
    End;
    While Procs[Pid].Running Do
    Begin
      Idle;
      SerPoll;
    End;
    { termine avant que PM ait pris l'ecran : la console revient }
    SplToText;
    Code := Procs[Pid].ExitCode;
    Procs[Pid].HandleOpen := False;
    Yield;
    Inc(Runs);
    KLog('');
    KLog('Le processeur de commandes s''est termine (code ' + IntStr(Code) + ') ; relance...');
  Until False;
END.
