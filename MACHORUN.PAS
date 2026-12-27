{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MACHORUN - couche macOS d'OS2-Zero : execute un programme
  macOS en mode console (Mach-O 64 bits x86-64 et arm64, demande 240),
  et les programmes ELF aarch64 statiques de Linux et d'Android
  (demande 262).
}

{ MACHORUN fait pour les programmes macOS ce que ELFRUN fait pour les
  programmes Linux : il charge un fichier Mach-O, interprete son code
  x86-64 (le meme processeur en Pascal qu'ELFRUN, repris tel quel :
  registres, indicateurs a la demande, SSE, x87, table des pages de
  l'invite ; SSE3, SSSE3 et SSE4.1 ajoutes, car tout Mac Intel les a) ou
  son code arm64 (Apple Silicon : un second processeur en Pascal,
  AArch64 / ARMv8-A en mode utilisateur, sur la meme memoire) et traduit vers OS2-Zero ce que le programme demande au
  systeme. Le chargeur du noyau (LoadProgram, partie 13h) reconnait la
  signature CFFAEDFEh (Mach-O 64 bits) ou CAFEBABEh / CAFEBABFh (fichier
  universel, moins de 20 tranches : sinon c'est une classe Java) et lance
  MACHORUN.EXE a sa place : CMD.EXE, Bash, North Commander, l'Explorateur
  et le bureau executent donc un programme macOS sans rien en savoir.

  Formats
  -------
  En-tete MH_MAGIC_64 (FEEDFACFh), type MH_EXECUTE, processeur x86_64
  (01000007h) ou arm64 (0100000Ch). Fichier universel : la tranche
  x86_64 est preferee (x86_64h aussi acceptee) car l'interprete x86-64
  est environ deux fois plus rapide ; sans tranche x86_64, la tranche
  arm64 est prise ; /ARCH:ARM64 ou /ARCH:X86_64 force le choix. Refuses
  avec un message clair : pointeurs chaines arm64e (authentification des
  pointeurs), Mach-O 32 bits (i386, PowerPC, armv7), bibliotheque
  (.dylib), objet, module.

  Chargement
  ----------
  Commandes de chargement lues : LC_SEGMENT_64 (__PAGEZERO, __TEXT,
  __DATA_CONST, __DATA, __LINKEDIT ; sections zerofill), LC_MAIN (main
  appele comme le fait dyld : main(argc, argv, envp, apple), puis exit
  avec sa valeur), LC_UNIXTHREAD (programme statique : RIP du fil
  x86_THREAD_STATE64 ou PC du fil ARM_THREAD_STATE64, argc au sommet de
  la pile comme XNU), LC_DYLD_INFO et LC_DYLD_INFO_ONLY
  (relogements REBASE_OPCODE_* et liaisons BIND_OPCODE_*, la table
  paresseuse etant traitee d'un coup au chargement), LC_DYLD_CHAINED_FIXUPS
  (pointeurs chaines DYLD_CHAINED_PTR_64 et DYLD_CHAINED_PTR_64_OFFSET,
  importations aux formats 1, 2 et 3), LC_LOAD_DYLIB et LC_LOAD_DYLINKER
  (notes seulement : MACHORUN tient lieu de dyld et de libSystem).
  Tout doit tenir sous 1 Go : un programme PIE (MH_PIE) lie a 100000000h,
  comme le fait l'editeur de liens de macOS, est decale a 400000h et
  reloge ; un programme non relogeable doit deja etre sous 1 Go (petit
  __PAGEZERO, comme les programmes de CPPC /T:MACOS64 et d'OS2PC
  -CMACOS64). Constructeurs (__mod_init_func, __init_offsets) appeles
  avant main, destructeurs (__mod_term_func) a la sortie. Variables de
  fil (__thread_vars, __thread_data, __thread_bss) : un seul fil, le
  modele sert directement de zone.

  Memoire de l'invite
  -------------------
  Programme : 400000h et plus ; variables de la libSystem (FILE,
  __stdoutp, _DefaultRuneLocale, errno...) : 3FF00000h ; tas de malloc :
  40000000h a 68000000h (pages prises a la demande) ; mmap : au-dessus ;
  pile de 8 Mo sous 7FFF0000h ; cases des fonctions de la libSystem :
  7FFF0000h (8192 cases de 8 octets).

  Appels systeme
  --------------
  SYSCALL avec RAX = 2000000h + n (classe BSD de XNU) ; erreur : CF = 1
  et RAX = errno positif (valeurs de macOS : EAGAIN 35, ENOSYS 78...).
  exit 1, read 3, write 4, open 5, close 6, wait4 7 (ECHILD), link 9
  (EPERM), unlink 10, chdir 12, fchdir 13, getpid 20, getuid 24,
  geteuid 25, access 33, kill 37 (vers soi-meme), getppid 39, dup 41,
  getegid 43, getgid 47, ioctl 54 (TIOCGETA 40487413h, TIOCSETA
  80487414h, TIOCSETAW, TIOCSETAF, FIONREAD 4004667Fh, TIOCGWINSZ
  40087468h, FIOCLEX), readlink 58 (EINVAL), execve 59, umask 60,
  munmap 73, dup2 90, fcntl 92 (F_DUPFD, F_GETFD, F_SETFD, F_GETFL,
  F_SETFL, F_GETPATH 50, F_DUPFD_CLOEXEC 67), gettimeofday 116,
  getrusage 117, readv 120, writev 121, rename 128, mkdir 136, rmdir 137,
  pread 153, pwrite 154, csops 169, getrlimit 194, setrlimit 195,
  mmap 197 (anonyme ou fichier, sous 2 Go), lseek 199, truncate 200,
  ftruncate 201, sysctl 202, sysctlbyname 274, issetugid 327, stat64 338,
  fstat64 339, lstat64 340, getdirentries64 344, thread_selfid 372,
  openat 463, renameat 465, faccessat 466, fstatat64 469, unlinkat 472,
  mkdirat 475, getentropy 500, abort_with_payload 521, et les versions
  _nocancel (396 a 400, 406, 411, 412, 414, 415, 464). Sans effet
  (rendent 0) : chmod 15, chown 16, setuid 23, chflags 34, sigaction 46,
  sigprocmask 48, sigaltstack 53, msync 65, mprotect 74, madvise 75,
  fsync 95, fchown 123, fchmod 124, setreuid 126, setregid 127, flock 131,
  utimes 138, setgid 181, setegid 182, fdatasync 187, __pthread_sigmask
  329, __disable_threadsignal 331, bsdthread_register 366. Refuses
  (ENOSYS) : fork 2, vfork 66, posix_spawn 381, pipe 42, les sockets et
  tout autre numero. Classe 3 (machdep) n = 3 :
  thread_fast_set_cthread_self (base de GS) ; appels Mach (classe 1) :
  KERN_FAILURE.
  arm64 : SVC #80h avec le numero dans X16 (positif : classe BSD, memes
  appels ; negatif : piege Mach, refuse avec KERN_FAILURE ; 80000000h :
  thread_set_tsd_base), arguments X0 a X5, erreur : C = 1 et X0 = errno
  positif.
  Structures de macOS : stat64 (144 octets), dirent64, termios de BSD
  (72 octets), timeval, winsize, rlimit. Mode caractere : TIOCSETA sans
  ICANON fait lire chaque touche (ReadConsoleInputA sous OS2-Zero, comme
  ELFRUN depuis la demande 238 ; vrai terminal sous Linux).

  libSystem integree
  ------------------
  MACHORUN n'a pas de dyld ni de libSystem.B.dylib : chaque symbole
  importe (liaison classique ou pointeur chaine) recoit l'adresse d'une
  case de la zone 7FFF0000h qui contient l'octet 0Fh 04h (code libre du
  x86-64). Quand le processeur interprete y arrive, la fonction est faite
  en Pascal (arguments selon l'ABI System V de macOS : RDI RSI RDX RCX R8
  R9, XMM0-XMM7, listes va_list) puis RET. En arm64, l'interprete AArch64
  reconnait un saut dans cette zone : arguments X0-X7 et V0-V7,
  arguments variables tous sur la pile (8 octets chacun, convention
  d'Apple), va_list = simple pointeur, long double = double ; retour par
  X30. Fonctions fournies : stdio
  (printf et toute la famille, puts, fopen, fgets, getline, scanf,
  fread, fseek, __srget, __swbuf...), chaines et memoire (strlen ...
  strtok_r, memcpy, les variantes __*_chk), stdlib (malloc, calloc,
  realloc, free, qsort, bsearch, strtol, strtod, getenv, setenv, atexit,
  exit, system, realpath, rand, random, arc4random...), ctype
  (__maskrune, _DefaultRuneLocale), math (sin ... pow, fmod, frexp,
  __sincos_stret et les variantes float), temps (time, gmtime, localtime,
  mktime, strftime, clock_gettime, mach_absolute_time ; fuseau UTC),
  unistd, dirent (opendir, readdir$INODE64...), setjmp / longjmp,
  getopt, err / warn, signal, ___error, _NSGetEnviron, _NSGetArgv,
  __stack_chk_fail, __assert_rtn, _tlv_bootstrap, pthread (un seul fil),
  et le minimum du C++ (operator new et delete, __cxa_atexit, gardes
  des variables statiques, typeinfo ; une exception C++ termine le
  programme avec un message). Variables : ___stdinp, ___stdoutp,
  ___stderrp, ___stack_chk_guard, _environ, _NXArgc, _NXArgv,
  ___progname, __DefaultRuneLocale, optarg, optind... Un symbole absent
  est lie a une case qui, a l'appel seulement, affiche son nom
  ("dyld: Symbol not found: _xxx") et termine le programme (code 134).

  Processeur arm64 : entiers (toutes les formes de chargement et
  d'enregistrement, paires, pre et post-index, exclusifs LDXR / STXR /
  LDAXR / STLXR, CAS et operations atomiques LSE), branchements,
  UBFM / SBFM / BFM / EXTR, multiplications et divisions, CSEL / CSINC /
  CCMP..., virgule flottante scalaire (FADD ... FSQRT, FMADD, FCVT*,
  SCVTF / UCVTF, FCMP, FCSEL, FRINT*, FMOV, demi-precision), SIMD / NEON
  utilises par clang -O2 (LD1-LD4 / ST1-ST4, MOVI, DUP, INS, UMOV, EXT,
  TBL, ZIP / UZP / TRN, operations entieres et flottantes par element,
  reductions ADDV / UMAXV..., decalages, SHA3 EOR3 / BCAX), registres
  systeme TPIDRRO_EL0 / TPIDR_EL0, CNTVCT_EL0 (24 MHz), FPCR / FPSR,
  DCZID_EL0. Une instruction inconnue affiche son code et son adresse
  ("Illegal instruction: 4").

  Fautes : "Segmentation fault: 11" (code 139), "Illegal instruction: 4"
  (132), "Floating point exception: 8" (136), "Trace/BPT trap: 5" (133),
  "Abort trap: 6" (134), comme le shell de macOS.

  Programmes Android et Linux arm64 (demande 262)
  -----------------------------------------------
  MACHORUN execute aussi un executable ELF 64 bits aarch64 (EM_AARCH64)
  statique : ET_EXEC, ou PIE ET_DYN sans interpreteur comme ceux de
  CPPC /T:ANDROID64 (place a 400000h, relogements R_AARCH64_RELATIVE de
  PT_DYNAMIC appliques). Un programme dynamique (PT_INTERP, bionic ou
  glibc) est refuse avec un message. Le processeur arm64 est le meme ;
  la pile initiale est celle de Linux (argc, argv, envp, auxv avec
  AT_PHDR, AT_PAGESZ, AT_ENTRY, AT_RANDOM...) et les appels systeme sont
  ceux de Linux aarch64 (SVC #0, numero dans X8, -errno dans X0) :
  read 63, write 64, openat 56, close 57, lseek 62, exit 93,
  exit_group 94, unlinkat 35, faccessat 48, renameat 38, renameat2 276,
  mkdirat 34, chdir 49, dup 23, dup3 24, fcntl 25, readv 65, writev 66,
  pread64 67, pwrite64 68, truncate 45, ftruncate 46, newfstatat 79 et
  fstat 80 (struct stat de Linux, 128 octets), getdents64 61, ioctl 29
  (TCGETS, TCSETS, TIOCGWINSZ, FIONREAD), gettimeofday 169,
  clock_gettime 113, nanosleep 101, clock_nanosleep 115, brk 214,
  mmap 222, munmap 215, uname 160 (aarch64), getcwd 17, getrandom 278,
  execve 221, getpid, getuid... (2000 : l'utilisateur shell d'Android) ;
  les autres rendent -ENOSYS. Le chargeur du noyau confie un ELF a
  ELFRUN (Linux x86) : un programme Android se lance par MACHORUN
  programme arguments (Zero Turbo C++ le fait pour Ctrl+F9).

  Le meme source se compile avec Free Pascal sous Linux (essais : les
  fonctions de fichiers sont alors faites par l'unite BaseUnix), ce qui
  permet de verifier MACHORUN avec de vrais programmes macOS sans
  OS2-Zero. }

Program MachoRun;

{$R-,S-,I-,Q-}

{$IFDEF FPC}
{$MODE TP}
{$H-}
{$ASMMODE INTEL}
{$IFNDEF OS2PC}
{$DEFINE HOSTFPC}
{$ENDIF}
{$ENDIF}
{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR}
{$ENDIF}

{$IFDEF HOSTFPC}
Uses BaseUnix, Unix, TermIO, Dos;
{$ELSE}
Uses Dos;
{$ENDIF}

Const
  MACHORUN_VER = '1.0';

  { indicateurs de RFLAGS }
  F_CF = $0001; F_PF = $0004; F_AF = $0010; F_ZF = $0040; F_SF = $0080;
  F_TF = $0100; F_IF = $0200; F_DF = $0400; F_OF = $0800;
  F_ARITH = $08D5;

  { operations dont les indicateurs sont calcules a la demande }
  FL_NONE = 0; FL_ADD = 1; FL_SUB = 2; FL_LOG = 3; FL_ADC = 4;
  FL_SBB = 5; FL_INC = 6; FL_DEC = 7;

  { zones de l'invite }
  MMAP_BASE  = $40000000;
  STACK_TOP  = $7FFF0000;
  STACK_SIZE = $00800000;
  MaxReg = 512;
  CHUNK = 262144;

  { descripteurs de fichiers de l'invite }
  MaxFd = 64;
  FK_FREE = 0; FK_FILE = 1; FK_DIR = 2; FK_STDIN = 3; FK_STDOUT = 4;
  FK_STDERR = 5; FK_NULL = 6; FK_MEM = 7;   { FK_MEM : /proc/self/cmdline }

  { erreurs de macOS (les numeros 1 a 34 sont ceux de Linux) }
  EPERM = 1; ENOENT = 2; ESRCH = 3; EIO = 5; EBADF = 9; ECHILD = 10;
  ENOMEM = 12; EACCES = 13; EFAULT = 14; EEXIST = 17; EXDEV = 18;
  ENOTDIR = 20; EISDIR = 21; EINVAL = 22; EMFILE = 24; ENOTTY = 25;
  ENOSPC = 28; ESPIPE = 29; EROFS = 30; ERANGE = 34; EAGAIN = 35;
  ENAMETOOLONG = 63; ENOTEMPTY = 66; ENOSYS = 78;

Type
  PB = ^Byte; PW = ^Word; PD = ^LongWord; PQ = ^Int64; PLng = ^LongInt;
  PDbl = ^Double; PSgl = ^Single; PExt = ^Extended;
  {$IFDEF HOSTFPC}
  TAdr = PtrUInt;
  {$ELSE}
  TAdr = LongWord;
  {$ENDIF}
  TPgTab = Array[0..1023] Of TAdr;
  PPgTab = ^TPgTab;
  TRegs = Record
    Case Integer Of
      0 : (Q : Array[0..16] Of Int64);
      1 : (D : Array[0..33] Of LongWord);
      2 : (W : Array[0..67] Of Word);
      3 : (B : Array[0..135] Of Byte);
  End;
  TXmm = Record
    Case Integer Of
      0 : (Q : Array[0..1] Of Int64);
      1 : (D : Array[0..3] Of LongWord);
      2 : (W : Array[0..7] Of Word);
      3 : (B : Array[0..15] Of Byte);
      4 : (F : Array[0..1] Of Double);
      5 : (S : Array[0..3] Of Single);
  End;
  TOpProc = Procedure;
  TFdTab = Array[0..63] Of Record
    Kind, H, Flags : LongInt; Path : String; Pos : LongInt; End;
  TFd = Record
    Kind : LongInt;
    H : LongInt;            { poignee du noyau (ou de Linux pour les essais) }
    Flags : LongInt;        { O_APPEND... }
    Path : String;          { repertoire (getdents64) }
    Pos : LongInt;          { entree suivante d'un repertoire }
  End;

Var
  { registres : 0 RAX 1 RCX 2 RDX 3 RBX 4 RSP 5 RBP 6 RSI 7 RDI 8-15 R8-R15 ;
    16 : registre fictif (destination des resultats ignores) }
  C : TRegs;
  Rip : LongWord;
  RFl : LongInt;                       { indicateurs calcules }
  FOp : LongInt;                       { operation des indicateurs a la demande }
  FRes, FA, FB : Int64;                { operandes etendus selon le signe }
  FCin : Boolean;                      { retenue d'entree (ADC/SBB), CF garde (INC/DEC) }
  FsBase, GsBase : LongWord;
  Mode64 : Boolean;
  Xmm : Array[0..15] Of TXmm;
  Mxcsr : LongInt;
  { x87 }
  FSt : Array[0..7] Of Extended;
  FTop, FCw, FSw : LongInt;
  FTag : Array[0..7] Of Byte;          { 0 vide, 1 occupe }
  { decodage }
  IP, IP0 : TAdr;                      { octets de l'instruction (hote) }
  IBuf : Array[0..31] Of Byte;
  Rex, RexR, RexX, RexB : LongInt;
  RexW : Boolean;
  OSz : LongInt;                       { taille des operandes : 2, 4 ou 8 }
  Pfx66 : Boolean;
  PfxRep : LongInt;                    { 0, $F2 ou $F3 }
  SegB : LongWord;
  ModB, RegF, RmF : LongInt;
  EIsReg : Boolean;
  EReg : LongInt;
  EAddr : LongWord;
  ByteOfs : Array[0..16] Of LongInt;   { registre de 8 bits -> octet de C.B }
  CodeVA : LongWord; CodeHP : TAdr;    { page du code courant }
  Halted : Boolean;
  ExitCode : LongInt;
  OpTab, OpTab2 : Array[0..255] Of TOpProc;
  Par : Array[0..255] Of Byte;         { parite (1 si nombre pair de bits a 1) }
  { memoire de l'invite }
  PgDir : Array[0..1023] Of PPgTab;
  RegLo, RegHi : Array[0..MaxReg - 1] Of LongWord;
  NReg : LongInt;
  ChunkP : TAdr; ChunkLeft : LongInt;
  FreePg : Array[0..4095] Of TAdr;
  NFreePg : LongInt;
  MemPages : LongInt;
  BrkBase, BrkCur : LongWord;
  MmapNext : LongWord;
  { fichiers }
  Fds : TFdTab;
  ConOut, ConIn : Boolean;             { sortie / entree standard vers la console }
  InCr : Boolean;                      { un CR lu au clavier attend son LF }
  ExePath, ExeLinux : String;
  CwdDrive : String;
  { essais }
  TestMode, Trace, InfoOnly : Boolean;
  ICount : Int64;
  SysCnt : LongInt;
  { tampons }
  TmpS : String;
  HostBuf : Array[0..8191] Of Byte;
  FA80, FB80 : Extended;               { echanges avec l'assembleur x87 }
  FQ80 : Int64;
  FCW80, FSW80 : LongInt;

{ ==================================================================== }
{ Couche hote : fonctions du noyau d'OS2-Zero (DOSCALLS) ou, pour les  }
{ essais sous Linux, unite BaseUnix                                     }
{ ==================================================================== }

{$IFNDEF HOSTFPC}
Function KCreateFile(PName, Access, Share, Sec, Disp, Flags, Templ : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateFileA';
Function KReadFile(H, Buf, N, PRead, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'ReadFile';
Function KWriteFile(H, Buf, N, PWritten, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'WriteFile';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KSetFilePointer(H, Dist, PHigh, Method : LongInt) : LongInt; External 'DOSCALLS' Name 'SetFilePointer';
Function KGetFileSize(H, PHigh : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileSize';
Function KSetEndOfFile(H : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEndOfFile';
Function KFlushFileBuffers(H : LongInt) : LongInt; External 'DOSCALLS' Name 'FlushFileBuffers';
Function KGetFileTime(H, PCreate, PAccess, PWrite : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileTime';
Function KGetFileAttributes(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileAttributesA';
Function KDeleteFile(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'DeleteFileA';
Function KMoveFile(PSrc, PDst : LongInt) : LongInt; External 'DOSCALLS' Name 'MoveFileA';
Function KCreateDirectory(PName, Sec : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateDirectoryA';
Function KRemoveDirectory(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'RemoveDirectoryA';
Function KSetCurrentDirectory(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'SetCurrentDirectoryA';
Function KGetCurrentDirectory(N, Buf : LongInt) : LongInt; External 'DOSCALLS' Name 'GetCurrentDirectoryA';
Function KGetFullPathName(PName, N, Buf, PFile : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFullPathNameA';
Function KFindFirstFile(PName, P : LongInt) : LongInt; External 'DOSCALLS' Name 'FindFirstFileA';
Function KFindNextFile(H, P : LongInt) : LongInt; External 'DOSCALLS' Name 'FindNextFileA';
Function KFindClose(H : LongInt) : LongInt; External 'DOSCALLS' Name 'FindClose';
Function KGetLastError : LongInt; External 'DOSCALLS' Name 'GetLastError';
Procedure KGetLocalTime(P : LongInt); External 'DOSCALLS' Name 'GetLocalTime';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Procedure KSleep(Ms : LongInt); External 'DOSCALLS' Name 'Sleep';
Procedure KExitProcess(Code : LongInt); External 'DOSCALLS' Name 'ExitProcess';
Function KGetCommandLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
Function KGetEnvironmentStrings : LongInt; External 'DOSCALLS' Name 'GetEnvironmentStringsA';
Function KGetStdHandle(N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetStdHandle';
Function KGetCurrentProcessId : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{ clavier touche par touche (mode caractere du terminal, demande 238) }
Function KPeekConsoleInput(H, P, N, PRead : LongInt) : LongInt; External 'DOSCALLS' Name 'PeekConsoleInputA';
Function KReadConsoleInput(H, P, N, PRead : LongInt) : LongInt; External 'DOSCALLS' Name 'ReadConsoleInputA';
{$ENDIF}

Const
  HOST_BAD = -1;

Var
  HStdIn, HStdOut, HStdErr : LongInt;
  HLastErr : LongInt;                   { errno de la derniere operation hote }
  PathZ : Array[0..299] Of Char;        { chemin ASCIIZ pour le noyau }
  PathZ2 : Array[0..299] Of Char;
  FindBuf : Array[0..319] Of Byte;      { WIN32_FIND_DATAA }

{$IFDEF HOSTFPC}
{ errno de Linux (essais sous Linux) -> errno de macOS }
Function LxErr(E : LongInt) : LongInt;
Begin
  Case E Of
    11 : LxErr := EAGAIN;
    36 : LxErr := ENAMETOOLONG;
    38 : LxErr := ENOSYS;
    39 : LxErr := ENOTEMPTY;
  Else
    LxErr := E;
  End;
End;
{$ENDIF}

Procedure SetZ(Var Z : Array Of Char; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do Z[K - 1] := S[K];
  Z[Length(S)] := #0;
End;

{$IFNDEF HOSTFPC}
{ code d'erreur d'OS/2 -> errno de Linux }
Function OsErrno(E : LongInt) : LongInt;
Begin
  Case E Of
    2, 3, 15, 18 : OsErrno := ENOENT;
    4 : OsErrno := EMFILE;
    5, 19, 32, 33 : OsErrno := EACCES;
    6 : OsErrno := EBADF;
    8 : OsErrno := ENOMEM;
    16 : OsErrno := EACCES;
    17 : OsErrno := EXDEV;
    39, 112 : OsErrno := ENOSPC;
    80, 183 : OsErrno := EEXIST;
    87 : OsErrno := EINVAL;
    145 : OsErrno := ENOTEMPTY;
    206 : OsErrno := ENAMETOOLONG;
  Else
    OsErrno := EIO;
  End;
End;
{$ENDIF}

Procedure HostInit;
Begin
  {$IFDEF HOSTFPC}
  HStdIn := 0; HStdOut := 1; HStdErr := 2;
  {$ELSE}
  HStdIn := KGetStdHandle(-10);
  HStdOut := KGetStdHandle(-11);
  HStdErr := KGetStdHandle(-12);
  {$ENDIF}
End;

{ ecrire N octets de l'adresse hote P ; rend le nombre ecrit ou -1 }
Function HWrite(H : LongInt; P : TAdr; N : LongInt) : LongInt;
Var W : LongInt;
Begin
  {$IFDEF HOSTFPC}
  W := fpWrite(H, Pointer(P)^, N);
  If W < 0 Then HLastErr := LxErr(fpGetErrno);
  HWrite := W;
  {$ELSE}
  W := 0;
  If KWriteFile(H, P, N, LongInt(@W), 0) = 0 Then
  Begin
    HLastErr := OsErrno(KGetLastError);
    HWrite := -1;
  End
  Else HWrite := W;
  {$ENDIF}
End;

Function HRead(H : LongInt; P : TAdr; N : LongInt) : LongInt;
Var W : LongInt;
Begin
  {$IFDEF HOSTFPC}
  W := fpRead(H, Pointer(P)^, N);
  If W < 0 Then HLastErr := LxErr(fpGetErrno);
  HRead := W;
  {$ELSE}
  W := 0;
  If KReadFile(H, P, N, LongInt(@W), 0) = 0 Then
  Begin
    HLastErr := OsErrno(KGetLastError);
    { fin d'un tube : 0 octet, comme Linux }
    If KGetLastError = 109 Then HRead := 0 Else HRead := -1;
  End
  Else HRead := W;
  {$ENDIF}
End;

{ ouvrir : Mode 0 lecture, 1 ecriture, 2 les deux ; Disp comme
  CreateFileA (1 nouveau, 2 toujours cree, 3 existant, 4 ouvrir ou creer,
  5 tronquer l'existant) }
Function HOpen(Path : String; Mode, Disp : LongInt) : LongInt;
Var Acc, H : LongInt;
  {$IFDEF HOSTFPC} Fl : LongInt; {$ENDIF}
Begin
  {$IFDEF HOSTFPC}
  Case Mode Of
    0 : Fl := O_RDONLY;
    1 : Fl := O_WRONLY;
  Else
    Fl := O_RDWR;
  End;
  Case Disp Of
    1 : Fl := Fl Or O_CREAT Or O_EXCL;
    2 : Fl := Fl Or O_CREAT Or O_TRUNC;
    4 : Fl := Fl Or O_CREAT;
    5 : Fl := Fl Or O_TRUNC;
  End;
  H := fpOpen(Path, Fl, 438);
  If H < 0 Then HLastErr := LxErr(fpGetErrno);
  HOpen := H;
  {$ELSE}
  Case Mode Of
    0 : Acc := LongInt($80000000);
    1 : Acc := $40000000;
  Else
    Acc := LongInt($C0000000);
  End;
  SetZ(PathZ, Path);
  H := KCreateFile(LongInt(@PathZ), Acc, 3, 0, Disp, $80, 0);
  If H = -1 Then HLastErr := OsErrno(KGetLastError);
  HOpen := H;
  {$ENDIF}
End;

Procedure HClose(H : LongInt);
Begin
  {$IFDEF HOSTFPC}
  fpClose(H);
  {$ELSE}
  KCloseHandle(H);
  {$ENDIF}
End;

{ deplacer : Whence 0 debut, 1 courant, 2 fin ; rend la position ou -1 }
Function HSeek(H : LongInt; Ofs : Int64; Whence : LongInt) : Int64;
Var R : Int64;
  {$IFNDEF HOSTFPC} Hi, Lo : LongInt; {$ENDIF}
Begin
  {$IFDEF HOSTFPC}
  R := fpLSeek(H, Ofs, Whence);
  If R < 0 Then HLastErr := LxErr(fpGetErrno);
  HSeek := R;
  {$ELSE}
  Hi := LongInt(Ofs Shr 32);
  Lo := KSetFilePointer(H, LongInt(Ofs), LongInt(@Hi), Whence);
  If (Lo = -1) And (KGetLastError <> 0) Then
  Begin
    HLastErr := OsErrno(KGetLastError);
    If HLastErr = EBADF Then HLastErr := ESPIPE;
    HSeek := -1;
  End
  Else
  Begin
    R := LongWord(Lo);
    HSeek := R;
  End;
  {$ENDIF}
End;

Function HFileSize(H : LongInt) : Int64;
{$IFDEF HOSTFPC} Var St : Stat; {$ENDIF}
Begin
  {$IFDEF HOSTFPC}
  If fpFStat(H, St) = 0 Then HFileSize := St.st_size Else HFileSize := 0;
  {$ELSE}
  HFileSize := LongWord(KGetFileSize(H, 0));
  {$ENDIF}
End;

Function HTruncate(H : LongInt; Len : Int64) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HTruncate := fpFTruncate(H, Len) = 0;
  If fpGetErrno <> 0 Then HLastErr := LxErr(fpGetErrno);
  {$ELSE}
  HTruncate := False;
  If HSeek(H, Len, 0) < 0 Then Exit;
  HTruncate := KSetEndOfFile(H) <> 0;
  {$ENDIF}
End;

{ attributs : -1 si absent ; bit 4 (10h) repertoire, bit 0 lecture seule }
Function HAttr(Path : String) : LongInt;
Var A : LongInt; {$IFDEF HOSTFPC} St : Stat; {$ENDIF}
Begin
  {$IFDEF HOSTFPC}
  If fpStat(Path, St) <> 0 Then
  Begin
    HLastErr := LxErr(fpGetErrno);
    HAttr := -1;
  End
  Else
  Begin
    A := $20;
    If fpS_ISDIR(St.st_mode) Then A := $10;
    HAttr := A;
  End;
  {$ELSE}
  SetZ(PathZ, Path);
  A := KGetFileAttributes(LongInt(@PathZ));
  If A = -1 Then HLastErr := OsErrno(KGetLastError);
  HAttr := A;
  {$ENDIF}
End;

{ taille et date (secondes depuis 1970) d'un fichier ; False si absent }
Function HStatPath(Path : String; Var Size : Int64; Var MTime : Int64; Var IsDir : Boolean) : Boolean;
{$IFDEF HOSTFPC}
Var St : Stat;
Begin
  HStatPath := False;
  If fpStat(Path, St) <> 0 Then
  Begin
    HLastErr := LxErr(fpGetErrno);
    Exit;
  End;
  Size := St.st_size; MTime := St.st_mtime; IsDir := fpS_ISDIR(St.st_mode);
  HStatPath := True;
End;
{$ELSE}
Var A, H : LongInt; Ft : Int64;
Begin
  HStatPath := False;
  Size := 0; MTime := 0; IsDir := False;
  A := HAttr(Path);
  If A = -1 Then Exit;
  IsDir := (A And $10) <> 0;
  SetZ(PathZ, Path);
  H := KFindFirstFile(LongInt(@PathZ), LongInt(@FindBuf));
  If H <> -1 Then
  Begin
    Size := LongWord(PLng(LongInt(@FindBuf) + 32)^);
    Ft := PQ(LongInt(@FindBuf) + 20)^;
    If Ft > 116444736000000000 Then MTime := (Ft - 116444736000000000) Div 10000000;
    KFindClose(H);
  End;
  HStatPath := True;
End;
{$ENDIF}

Function HFStat(H : LongInt; Var Size : Int64; Var MTime : Int64) : Boolean;
{$IFDEF HOSTFPC}
Var St : Stat;
Begin
  HFStat := fpFStat(H, St) = 0;
  Size := St.st_size; MTime := St.st_mtime;
End;
{$ELSE}
Var Ft : Int64;
Begin
  Size := LongWord(KGetFileSize(H, 0));
  Ft := 0; MTime := 0;
  If KGetFileTime(H, 0, 0, LongInt(@Ft)) <> 0 Then
    If Ft > 116444736000000000 Then MTime := (Ft - 116444736000000000) Div 10000000;
  HFStat := True;
End;
{$ENDIF}

Function HDelete(Path : String) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HDelete := fpUnlink(Path) = 0;
  HLastErr := LxErr(fpGetErrno);
  {$ELSE}
  SetZ(PathZ, Path);
  HDelete := KDeleteFile(LongInt(@PathZ)) <> 0;
  HLastErr := OsErrno(KGetLastError);
  {$ENDIF}
End;

Function HRename(Src, Dst : String) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HRename := fpRename(Src, Dst) = 0;
  HLastErr := LxErr(fpGetErrno);
  {$ELSE}
  SetZ(PathZ, Src); SetZ(PathZ2, Dst);
  { rename de Linux remplace la destination }
  If KMoveFile(LongInt(@PathZ), LongInt(@PathZ2)) <> 0 Then HRename := True
  Else
  Begin
    KDeleteFile(LongInt(@PathZ2));
    HRename := KMoveFile(LongInt(@PathZ), LongInt(@PathZ2)) <> 0;
    HLastErr := OsErrno(KGetLastError);
  End;
  {$ENDIF}
End;

Function HMkDir(Path : String) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HMkDir := fpMkDir(Path, 493) = 0;
  HLastErr := LxErr(fpGetErrno);
  {$ELSE}
  SetZ(PathZ, Path);
  HMkDir := KCreateDirectory(LongInt(@PathZ), 0) <> 0;
  HLastErr := OsErrno(KGetLastError);
  {$ENDIF}
End;

Function HRmDir(Path : String) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HRmDir := fpRmDir(Path) = 0;
  HLastErr := LxErr(fpGetErrno);
  {$ELSE}
  SetZ(PathZ, Path);
  HRmDir := KRemoveDirectory(LongInt(@PathZ)) <> 0;
  HLastErr := OsErrno(KGetLastError);
  {$ENDIF}
End;

Function HChDir(Path : String) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HChDir := fpChDir(Path) = 0;
  HLastErr := LxErr(fpGetErrno);
  {$ELSE}
  SetZ(PathZ, Path);
  HChDir := KSetCurrentDirectory(LongInt(@PathZ)) <> 0;
  HLastErr := OsErrno(KGetLastError);
  {$ENDIF}
End;

Function HGetCwd : String;
Var S : String; K : LongInt;
Begin
  {$IFDEF HOSTFPC}
  GetDir(0, S);
  {$ELSE}
  K := KGetCurrentDirectory(260, LongInt(@PathZ));
  S := '';
  K := 0;
  While (K < 255) And (PathZ[K] <> #0) Do
  Begin
    S := S + PathZ[K];
    Inc(K);
  End;
  {$ENDIF}
  HGetCwd := S;
End;

{ entree N (0 = premiere) du repertoire Dir ; False a la fin }
Function HDirEntry(Dir : String; N : LongInt; Var Name : String; Var IsDir : Boolean) : Boolean;
{$IFDEF HOSTFPC}
Var D : PDir; E : PDirent; K : LongInt;
Begin
  HDirEntry := False;
  D := fpOpenDir(Dir);
  If D = Nil Then Exit;
  K := 0;
  Repeat
    E := fpReadDir(D^);
    If E <> Nil Then
    Begin
      Name := StrPas(@E^.d_name);
      If (Name <> '.') And (Name <> '..') Then
      Begin
        If K = N Then
        Begin
          IsDir := E^.d_type = 4;
          HDirEntry := True;
          fpCloseDir(D^);
          Exit;
        End;
        Inc(K);
      End;
    End;
  Until E = Nil;
  fpCloseDir(D^);
End;
{$ELSE}
Var H, K, J : LongInt;
Begin
  HDirEntry := False;
  If (Dir <> '') And (Dir[Length(Dir)] <> '\') Then Dir := Dir + '\';
  SetZ(PathZ, Dir + '*.*');
  H := KFindFirstFile(LongInt(@PathZ), LongInt(@FindBuf));
  If H = -1 Then Exit;
  K := 0;
  Repeat
    Name := '';
    J := 44;
    While (J < 300) And (FindBuf[J] <> 0) Do
    Begin
      Name := Name + Chr(FindBuf[J]);
      Inc(J);
    End;
    If (Name <> '.') And (Name <> '..') And (Name <> '') Then
    Begin
      If K = N Then
      Begin
        IsDir := (FindBuf[0] And $10) <> 0;
        HDirEntry := True;
        KFindClose(H);
        Exit;
      End;
      Inc(K);
    End;
  Until KFindNextFile(H, LongInt(@FindBuf)) = 0;
  KFindClose(H);
End;
{$ENDIF}

{ heure : secondes depuis le 1er janvier 1970 et microsecondes }
Procedure HTime(Var Sec : Int64; Var USec : LongInt);
{$IFDEF HOSTFPC}
Var Tv : TimeVal;
Begin
  fpGetTimeOfDay(@Tv, Nil);
  Sec := Tv.tv_sec; USec := Tv.tv_usec;
End;
{$ELSE}
Var T : Array[0..7] Of Word; Y, M, D, Days : LongInt;
Begin
  KGetLocalTime(LongInt(@T));
  Y := T[0]; M := T[1]; D := T[3];
  { jours depuis 1970 (calendrier gregorien) }
  If M <= 2 Then
  Begin
    Y := Y - 1; M := M + 12;
  End;
  Days := 365 * Y + Y Div 4 - Y Div 100 + Y Div 400 + (153 * (M - 3) + 2) Div 5 + D - 719469;
  Sec := Int64(Days) * 86400 + LongInt(T[4]) * 3600 + LongInt(T[5]) * 60 + T[6];
  USec := LongInt(T[7]) * 1000;
End;
{$ENDIF}

Function HTicks : LongInt;   { millisecondes }
{$IFDEF HOSTFPC}
Var S : Int64; U : LongInt;
Begin
  HTime(S, U);
  HTicks := LongInt((S * 1000 + U Div 1000) And $7FFFFFFF);
End;
{$ELSE}
Begin
  HTicks := KGetTickCount;
End;
{$ENDIF}

Procedure HSleep(Ms : LongInt);
Begin
  {$IFDEF HOSTFPC}
  fpSleep(Ms Div 1000);
  If Ms Mod 1000 > 0 Then fpSleep(0);
  {$ELSE}
  KSleep(Ms);
  {$ENDIF}
End;

Procedure HExit(Code : LongInt);
Begin
  {$IFDEF HOSTFPC}
  Halt(Code);
  {$ELSE}
  KExitProcess(Code);
  Halt(Code);
  {$ENDIF}
End;

{ la sortie (N = 1) ou l'entree (N = 0) standard est-elle l'ecran ? }
Function HIsConsole(N : LongInt) : Boolean;
Begin
  {$IFDEF HOSTFPC}
  HIsConsole := IsATTY(N) = 1;
  {$ELSE}
  { KrnTaskCtl 133 : bit 0 entree redirigee, bit 1 sortie redirigee }
  If N = 0 Then HIsConsole := (KrnTaskCtl(133, 0, 0, 0) And 1) = 0
  Else If N = 1 Then HIsConsole := (KrnTaskCtl(133, 0, 0, 0) And 2) = 0
  Else HIsConsole := True;
  {$ENDIF}
End;

Function HPid : LongInt;
Begin
  {$IFDEF HOSTFPC}
  HPid := fpGetPid;
  {$ELSE}
  HPid := KGetCurrentProcessId;
  {$ENDIF}
End;

{ ligne de commande complete du processus }
Function HCmdLine : String;
Var S : String; P : TAdr; K : LongInt;
Begin
  {$IFDEF HOSTFPC}
  S := '';
  For K := 0 To ParamCount Do
  Begin
    If K > 0 Then S := S + ' ';
    If (Pos(' ', ParamStr(K)) > 0) Or (ParamStr(K) = '') Then S := S + '"' + ParamStr(K) + '"'
    Else S := S + ParamStr(K);
  End;
  {$ELSE}
  P := KGetCommandLine;
  S := '';
  K := 0;
  While (K < 255) And (PB(P + K)^ <> 0) Do
  Begin
    S := S + Chr(PB(P + K)^);
    Inc(K);
  End;
  {$ENDIF}
  HCmdLine := S;
End;

{ ecrire un message (chaine Pascal) sur l'erreur standard }
Procedure ErrS(S : String);
Begin
  HWrite(HStdErr, TAdr(@S[1]), Length(S));
End;

Procedure ErrLn(S : String);
Begin
  {$IFDEF HOSTFPC}
  S := S + #10;
  {$ELSE}
  S := S + #13#10;
  {$ENDIF}
  HWrite(HStdErr, TAdr(@S[1]), Length(S));
End;

Function IStr(V : Int64) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function HexN(V : Int64; N : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt; W : LongWord;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do
  Begin
    If K >= 8 Then W := LongWord(V Shr 32) Else W := LongWord(V);
    S := S + Hx[((W Shr ((K And 7) * 4)) And 15) + 1];
  End;
  HexN := S;
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

{ ==================================================================== }
{ Memoire de l'invite                                                   }
{ ==================================================================== }

Procedure Fault(A : LongWord; Why : String); Forward;
Var DummyPg : Array[0..8191] Of Byte;

{ nouvelle page de 4 Ko remplie de zeros (adresse hote) }
Function NewPage : TAdr;
Var P : Pointer; A : TAdr;
Begin
  If NFreePg > 0 Then
  Begin
    Dec(NFreePg);
    A := FreePg[NFreePg];
    FillChar(Pointer(A)^, 4096, 0);
    NewPage := A;
    Inc(MemPages);
    Exit;
  End;
  If ChunkLeft <= 0 Then
  Begin
    GetMem(P, CHUNK + 4096);
    If P = Nil Then
    Begin
      ErrLn('MACHORUN : m'#130'moire insuffisante pour le programme macOS (' + IStr(MemPages Div 256) + ' Mo pris).');
      HExit(203);
    End;
    FillChar(P^, CHUNK + 4096, 0);
    { pages alignees sur 4 Ko (acces de 8 octets jamais coupes par une
      frontiere de page de l'hote) }
    ChunkP := (TAdr(P) + 4095) And Not TAdr(4095);
    ChunkLeft := CHUNK Div 4096;
  End;
  NewPage := ChunkP;
  ChunkP := ChunkP + 4096;
  Dec(ChunkLeft);
  Inc(MemPages);
End;

{ ajouter la zone [Lo, Hi) ; les pages sont prises a la demande }
Procedure AddRegion(Lo, Hi : LongWord);
Var K : LongInt;
Begin
  Lo := Lo And $FFFFF000;
  Hi := (Hi + 4095) And $FFFFF000;
  If Hi <= Lo Then Exit;
  { fusion avec une zone contigue }
  For K := 0 To NReg - 1 Do
    If (RegHi[K] = Lo) Then
    Begin
      RegHi[K] := Hi;
      Exit;
    End
    Else If (RegLo[K] = Hi) Then
    Begin
      RegLo[K] := Lo;
      Exit;
    End
    Else If (Lo >= RegLo[K]) And (Hi <= RegHi[K]) Then Exit;
  If NReg >= MaxReg Then Exit;
  RegLo[NReg] := Lo; RegHi[NReg] := Hi;
  Inc(NReg);
End;

Function InRegion(A : LongWord) : Boolean;
Var K : LongInt;
Begin
  InRegion := True;
  For K := 0 To NReg - 1 Do
    If (A >= RegLo[K]) And (A < RegHi[K]) Then Exit;
  InRegion := False;
End;

{ page de A (existante ou nouvelle) ; adresse hote du debut de la page }
Function MapPage(A : LongWord) : TAdr;
Var T : PPgTab; P : TAdr;
Begin
  T := PgDir[A Shr 22];
  If T = Nil Then
  Begin
    New(T);
    FillChar(T^, SizeOf(TPgTab), 0);
    PgDir[A Shr 22] := T;
  End;
  P := T^[(A Shr 12) And 1023];
  If P = 0 Then
  Begin
    P := NewPage;
    T^[(A Shr 12) And 1023] := P;
  End;
  MapPage := P;
End;

{ page absente : prise si A est dans une zone, sinon faute }
Function PageMiss(A : LongWord) : TAdr;
Begin
  If Not InRegion(A) Then
  Begin
    Fault(A, 'acc'#138's m'#130'moire hors des zones du programme');
    { signal en attente : page factice }
    PageMiss := (TAdr(@DummyPg[0]) + 4095) And Not TAdr(4095);
    Exit;
  End;
  PageMiss := MapPage(A);
End;

{ rendre les pages de [Lo, Hi) et retirer la zone }
Procedure UnmapRange(Lo, Hi : LongWord);
Var A : LongWord; T : PPgTab; K, J : LongInt;
Begin
  Lo := Lo And $FFFFF000;
  Hi := (Hi + 4095) And $FFFFF000;
  A := Lo;
  While A < Hi Do
  Begin
    T := PgDir[A Shr 22];
    If T <> Nil Then
      If T^[(A Shr 12) And 1023] <> 0 Then
      Begin
        If NFreePg <= High(FreePg) Then
        Begin
          FreePg[NFreePg] := T^[(A Shr 12) And 1023];
          Inc(NFreePg);
        End;
        T^[(A Shr 12) And 1023] := 0;
        Dec(MemPages);
      End;
    A := A + 4096;
  End;
  { zones : couper ou retirer }
  K := 0;
  While K < NReg Do
  Begin
    If (Lo <= RegLo[K]) And (Hi >= RegHi[K]) Then
    Begin
      For J := K To NReg - 2 Do
      Begin
        RegLo[J] := RegLo[J + 1]; RegHi[J] := RegHi[J + 1];
      End;
      Dec(NReg);
    End
    Else
    Begin
      If (Lo > RegLo[K]) And (Hi < RegHi[K]) Then
      Begin
        { trou au milieu : deux zones }
        If NReg < MaxReg Then
        Begin
          RegLo[NReg] := Hi; RegHi[NReg] := RegHi[K];
          Inc(NReg);
        End;
        RegHi[K] := Lo;
      End
      Else If (Lo <= RegLo[K]) And (Hi > RegLo[K]) Then RegLo[K] := Hi
      Else If (Lo < RegHi[K]) And (Hi >= RegHi[K]) Then RegHi[K] := Lo;
      Inc(K);
    End;
  End;
End;

{ adresse hote de l'octet A de l'invite }
Function HA(A : LongWord) : TAdr;
Var T : PPgTab; P : TAdr;
Begin
  T := PgDir[A Shr 22];
  If T <> Nil Then
  Begin
    P := T^[(A Shr 12) And 1023];
    If P <> 0 Then
    Begin
      HA := P + (A And 4095);
      Exit;
    End;
  End;
  HA := PageMiss(A) + (A And 4095);
End;

Function RdB(A : LongWord) : LongInt;
Var T : PPgTab; P : TAdr;
Begin
  T := PgDir[A Shr 22];
  If T <> Nil Then
  Begin
    P := T^[(A Shr 12) And 1023];
    If P <> 0 Then
    Begin
      RdB := PB(P + (A And 4095))^;
      Exit;
    End;
  End;
  RdB := PB(PageMiss(A) + (A And 4095))^;
End;

Function RdW(A : LongWord) : LongInt;
Begin
  If (A And 4095) <= 4094 Then RdW := PW(HA(A))^
  Else RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdD(A : LongWord) : LongWord;
Begin
  If (A And 4095) <= 4092 Then RdD := PD(HA(A))^
  Else RdD := LongWord(RdW(A)) Or (LongWord(RdW(A + 2)) Shl 16);
End;

Function RdQ(A : LongWord) : Int64;
Var Q : Int64;
Begin
  If (A And 4095) <= 4088 Then RdQ := PQ(HA(A))^
  Else
  Begin
    Q := RdD(A + 4);
    Q := (Q Shl 32) Or RdD(A);
    RdQ := Q;
  End;
End;

Procedure WrB(A : LongWord; V : LongInt);
Var T : PPgTab; P : TAdr;
Begin
  T := PgDir[A Shr 22];
  If T <> Nil Then
  Begin
    P := T^[(A Shr 12) And 1023];
    If P <> 0 Then
    Begin
      PB(P + (A And 4095))^ := Byte(V);
      Exit;
    End;
  End;
  PB(PageMiss(A) + (A And 4095))^ := Byte(V);
End;

Procedure WrW(A : LongWord; V : LongInt);
Begin
  If (A And 4095) <= 4094 Then PW(HA(A))^ := Word(V)
  Else
  Begin
    WrB(A, V); WrB(A + 1, V Shr 8);
  End;
End;

Procedure WrD(A : LongWord; V : LongWord);
Begin
  If (A And 4095) <= 4092 Then PD(HA(A))^ := V
  Else
  Begin
    WrW(A, LongInt(V And $FFFF)); WrW(A + 2, LongInt(V Shr 16));
  End;
End;

Procedure WrQ(A : LongWord; V : Int64);
Begin
  If (A And 4095) <= 4088 Then PQ(HA(A))^ := V
  Else
  Begin
    WrD(A, LongWord(V)); WrD(A + 4, LongWord(V Shr 32));
  End;
End;

{ lecture et ecriture de 1, 2, 4 ou 8 octets (valeur sans signe) }
Function RdN(A : LongWord; S : LongInt) : Int64;
Begin
  Case S Of
    4 : RdN := RdD(A);
    8 : RdN := RdQ(A);
    1 : RdN := RdB(A);
  Else
    RdN := RdW(A);
  End;
End;

Procedure WrN(A : LongWord; S : LongInt; V : Int64);
Begin
  Case S Of
    4 : WrD(A, LongWord(V));
    8 : WrQ(A, V);
    1 : WrB(A, LongInt(V) And 255);
  Else
    WrW(A, LongInt(V) And $FFFF);
  End;
End;

{ copies entre l'invite et l'hote }
Procedure CopyIn(Dst : TAdr; Src : LongWord; N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := 4096 - LongInt(Src And 4095);
    If K > N Then K := N;
    Move(Pointer(HA(Src))^, Pointer(Dst)^, K);
    Dst := Dst + LongWord(K); Src := Src + LongWord(K); N := N - K;
  End;
End;

Procedure CopyOut(Dst : LongWord; Src : TAdr; N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := 4096 - LongInt(Dst And 4095);
    If K > N Then K := N;
    Move(Pointer(Src)^, Pointer(HA(Dst))^, K);
    Dst := Dst + LongWord(K); Src := Src + LongWord(K); N := N - K;
  End;
End;

Procedure FillGuest(Dst : LongWord; V : LongInt; N : LongInt);
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := 4096 - LongInt(Dst And 4095);
    If K > N Then K := N;
    FillChar(Pointer(HA(Dst))^, K, Byte(V));
    Dst := Dst + LongWord(K); N := N - K;
  End;
End;

{ chaine ASCIIZ de l'invite (255 caracteres au plus) }
Function GStr(A : LongWord) : String;
Var S : String; B : LongInt;
Begin
  S := '';
  Repeat
    B := RdB(A);
    If B <> 0 Then S := S + Chr(B);
    A := A + 1;
  Until (B = 0) Or (Length(S) >= 255);
  GStr := S;
End;

Procedure PutGStr(A : LongWord; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + LongWord(K - 1), Ord(S[K]));
  WrB(A + LongWord(Length(S)), 0);
End;

{ zone libre pour mmap ; 0 si aucune }
Function FindFree(Len : LongWord) : LongWord;
Var A : LongWord; K : LongInt; Ok : Boolean;
Begin
  A := MMAP_BASE;
  Repeat
    Ok := True;
    For K := 0 To NReg - 1 Do
      If (A < RegHi[K]) And (A + Len > RegLo[K]) Then
      Begin
        A := RegHi[K];
        Ok := False;
      End;
  Until Ok Or (A >= STACK_TOP - STACK_SIZE - Len);
  If Ok And (A + Len <= STACK_TOP - STACK_SIZE) Then FindFree := A Else FindFree := 0;
End;

{ ==================================================================== }
{ Processeur : registres, indicateurs, decodage                         }
{ ==================================================================== }

{ signaux de Linux : gestionnaires installes par rt_sigaction ; une faute
  (division par zero, acces memoire) est rendue au programme comme sous
  Linux (le runtime de Free Pascal en fait une exception ou un
  "Runtime error" avec la pile d'appels) }
Var
  SigH, SigF, SigR : Array[0..64] Of Int64;
  SigBusy : Array[0..64] Of Boolean;
  PendSig, PendCode : LongInt;
  PendAddr : LongWord;
  PendAfter : Boolean;
  RunCnt : LongInt;          { instructions depuis la derniere mise a jour d'ICount }

Function RaiseSig(Sig, Code : LongInt; Addr : LongWord) : Boolean;
Begin
  RaiseSig := False;
  If Not Mode64 Or (SigH[Sig] = 0) Or (SigH[Sig] = 1) Or SigBusy[Sig] Then Exit;
  If PendSig = 0 Then
  Begin
    PendSig := Sig; PendCode := Code; PendAddr := Addr;
  End;
  RaiseSig := True;
End;

Procedure Fault(A : LongWord; Why : String);
Begin
  If Trace Then ErrLn('[MACHORUN : ' + Why + ' (adresse ' + HexN(A, 8) + 'h, instruction ' + HexN(Rip, 8) + 'h)]');
  If RaiseSig(11, 1, A) Then Exit;
  ErrLn('');
  ErrLn('MACHORUN : ' + Why + ' (adresse ' + HexN(A, 8) + 'h, instruction ' + HexN(Rip, 8) + 'h).');
  ErrLn('Segmentation fault: 11');
  HExit(139);
End;

Procedure BadOp;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To 11 Do
    If IP0 + LongWord(K) < IP + 8 Then S := S + ' ' + HexN(PB(IP0 + LongWord(K))^, 2);
  ErrLn('');
  ErrLn('MACHORUN : instruction non prise en charge en ' + HexN(Rip, 8) + 'h :' + S);
  ErrLn('Illegal instruction: 4');
  HExit(132);
End;

{ valeur etendue selon le signe a la taille S }
Function SX(V : Int64; S : LongInt) : Int64;
Begin
  Case S Of
    4 : SX := LongInt(V);
    1 : SX := ShortInt(V);
    2 : SX := SmallInt(V);
  Else
    SX := V;
  End;
End;

{ valeur tronquee a la taille S (sans signe) }
Function ZX(V : Int64; S : LongInt) : Int64;
Begin
  Case S Of
    4 : ZX := LongWord(V);
    1 : ZX := Byte(V);
    2 : ZX := Word(V);
  Else
    ZX := V;
  End;
End;

{ A < B sans signe sur 64 bits }
Function ULt(A, B : Int64) : Boolean;
Begin
  If (A Xor B) < 0 Then ULt := B < 0 Else ULt := A < B;
End;

{ --- registres --- }

Function GetR(I, S : LongInt) : Int64;
Begin
  Case S Of
    8 : GetR := C.Q[I];
    4 : GetR := C.D[I * 2];
    1 : GetR := C.B[ByteOfs[I]];
  Else
    GetR := C.W[I * 4];
  End;
End;

Procedure SetR(I, S : LongInt; V : Int64);
Begin
  Case S Of
    8 : C.Q[I] := V;
    4 : Begin
          C.D[I * 2] := LongWord(V);
          C.D[I * 2 + 1] := 0;
        End;
    1 : C.B[ByteOfs[I]] := Byte(V);
  Else
    C.W[I * 4] := Word(V);
  End;
End;

{ correspondance des registres de 8 bits : sans REX, 4 a 7 sont AH, CH,
  DH, BH ; avec REX, SPL, BPL, SIL, DIL }
Procedure SetByteMap;
Var K : LongInt;
Begin
  For K := 0 To 16 Do ByteOfs[K] := K * 8;
  If Rex = 0 Then
    For K := 4 To 7 Do ByteOfs[K] := (K - 4) * 8 + 1;
End;

{ --- indicateurs --- }

Function GetCF : Boolean;
Begin
  Case FOp Of
    FL_NONE : GetCF := (RFl And F_CF) <> 0;
    FL_ADD : GetCF := ULt(FRes, FA);
    FL_SUB : GetCF := ULt(FA, FB);
    FL_LOG : GetCF := False;
    FL_ADC : GetCF := ULt(FRes, FA) Or (FCin And (FRes = FA));
    FL_SBB : GetCF := ULt(FA, FB) Or (FCin And (FA = FB));
  Else
    GetCF := FCin;
  End;
End;

Function GetOF : Boolean;
Begin
  Case FOp Of
    FL_NONE : GetOF := (RFl And F_OF) <> 0;
    FL_ADD, FL_ADC, FL_INC : GetOF := ((FA Xor FRes) And (FB Xor FRes)) < 0;
    FL_SUB, FL_SBB, FL_DEC : GetOF := ((FA Xor FB) And (FA Xor FRes)) < 0;
  Else
    GetOF := False;
  End;
End;

Function GetZF : Boolean;
Begin
  If FOp = FL_NONE Then GetZF := (RFl And F_ZF) <> 0 Else GetZF := FRes = 0;
End;

Function GetSF : Boolean;
Begin
  If FOp = FL_NONE Then GetSF := (RFl And F_SF) <> 0 Else GetSF := FRes < 0;
End;

Function GetPF : Boolean;
Begin
  If FOp = FL_NONE Then GetPF := (RFl And F_PF) <> 0 Else GetPF := Par[LongInt(FRes) And 255] <> 0;
End;

Function GetAF : Boolean;
Begin
  If FOp = FL_NONE Then GetAF := (RFl And F_AF) <> 0
  Else If FOp = FL_LOG Then GetAF := False
  Else GetAF := ((FA Xor FB Xor FRes) And $10) <> 0;
End;

{ ranger tous les indicateurs dans RFl }
Procedure MatFlags;
Var F : LongInt;
Begin
  If FOp = FL_NONE Then Exit;
  F := RFl And Not F_ARITH;
  If GetCF Then F := F Or F_CF;
  If GetOF Then F := F Or F_OF;
  If FRes = 0 Then F := F Or F_ZF;
  If FRes < 0 Then F := F Or F_SF;
  If Par[LongInt(FRes) And 255] <> 0 Then F := F Or F_PF;
  If GetAF Then F := F Or F_AF;
  RFl := F;
  FOp := FL_NONE;
End;

{ indicateurs donnes directement (decalages, multiplications...) }
Procedure SetFlagsLogic(R : Int64; S : LongInt);
Begin
  FRes := SX(R, S);
  FOp := FL_LOG;
End;

Procedure PutFlag(F : LongInt; B : Boolean);
Begin
  MatFlags;
  If B Then RFl := RFl Or F Else RFl := RFl And Not F;
End;

{ condition cc (0 O, 1 NO, 2 B, 3 AE, 4 E, 5 NE, 6 BE, 7 A, 8 S, 9 NS,
  10 P, 11 NP, 12 L, 13 GE, 14 LE, 15 G) }
Function Cond(CC : LongInt) : Boolean;
Var R : Boolean;
Begin
  Case CC Shr 1 Of
    2 : If FOp = FL_NONE Then R := (RFl And F_ZF) <> 0 Else R := FRes = 0;
    6 : If FOp = FL_SUB Then R := FA < FB
        Else If FOp = FL_LOG Then R := FRes < 0
        Else R := GetSF <> GetOF;
    7 : If FOp = FL_SUB Then R := FA <= FB
        Else If FOp = FL_LOG Then R := FRes <= 0
        Else R := GetZF Or (GetSF <> GetOF);
    1 : If FOp = FL_SUB Then R := ULt(FA, FB) Else R := GetCF;
    3 : If FOp = FL_SUB Then R := Not ULt(FB, FA)
        Else If FOp = FL_LOG Then R := FRes = 0
        Else R := GetCF Or GetZF;
    4 : R := GetSF;
    0 : R := GetOF;
  Else
    R := GetPF;
  End;
  If Odd(CC) Then R := Not R;
  Cond := R;
End;

{ RFLAGS complet (PUSHF, LAHF) }
Function GetFlags : LongInt;
Begin
  MatFlags;
  GetFlags := (RFl And $00000FD5) Or 2 Or F_IF;
End;

Procedure SetFlags(F : LongInt);
Begin
  RFl := F And $00000FD5;
  FOp := FL_NONE;
End;

{ operation arithmetique ou logique K (0 ADD, 1 OR, 2 ADC, 3 SBB, 4 AND,
  5 SUB, 6 XOR, 7 CMP) sur des operandes de S octets }
Function Alu(K : LongInt; A, B : Int64; S : LongInt) : Int64;
Var R : Int64; Ci : Boolean;
Begin
  Case K Of
    0, 5, 7 :
        Begin
          If K = 0 Then
          Begin
            R := A + B; FOp := FL_ADD;
          End
          Else
          Begin
            R := A - B; FOp := FL_SUB;
          End;
          If S = 8 Then
          Begin
            FA := A; FB := B; FRes := R;
          End
          Else If S = 4 Then
          Begin
            FA := LongInt(A); FB := LongInt(B); FRes := LongInt(R);
          End
          Else
          Begin
            FA := SX(A, S); FB := SX(B, S); FRes := SX(R, S);
          End;
        End;
    4, 1, 6 :
        Begin
          If K = 4 Then R := A And B
          Else If K = 1 Then R := A Or B
          Else R := A Xor B;
          If S = 8 Then FRes := R Else If S = 4 Then FRes := LongInt(R) Else FRes := SX(R, S);
          FOp := FL_LOG;
        End;
    2 : Begin
          Ci := GetCF;
          R := A + B;
          If Ci Then R := R + 1;
          FA := SX(A, S); FB := SX(B, S); FRes := SX(R, S); FCin := Ci; FOp := FL_ADC;
        End;
  Else
    Begin
      Ci := GetCF;
      R := A - B;
      If Ci Then R := R - 1;
      FA := SX(A, S); FB := SX(B, S); FRes := SX(R, S); FCin := Ci; FOp := FL_SBB;
    End;
  End;
  Alu := R;
End;

{ --- decodage --- }

{ octets de l'instruction a Rip : pointeur hote IP (16 octets lisibles) }
Procedure FetchStart;
Var T : PPgTab; P : TAdr; K : LongInt; A : LongWord;
Begin
  If (Rip And $FFFFF000) = CodeVA Then
  Begin
    If (Rip And 4095) <= 4080 Then
    Begin
      IP := CodeHP + (Rip And 4095);
      IP0 := IP;
      Exit;
    End;
  End
  Else
  Begin
    T := PgDir[Rip Shr 22];
    P := 0;
    If T <> Nil Then P := T^[(Rip Shr 12) And 1023];
    If P = 0 Then
    Begin
      If Not InRegion(Rip) Then
      Begin
        Fault(Rip, 'saut hors du code du programme');
        { signal en attente : un NOP, puis le gestionnaire }
        For K := 0 To 15 Do IBuf[K] := $90;
        IP := TAdr(@IBuf[0]);
        IP0 := IP;
        Exit;
      End;
      P := MapPage(Rip);
    End;
    CodeVA := Rip And $FFFFF000;
    CodeHP := P;
    If (Rip And 4095) <= 4080 Then
    Begin
      IP := CodeHP + (Rip And 4095);
      IP0 := IP;
      Exit;
    End;
  End;
  { instruction a cheval sur deux pages : copie }
  A := Rip;
  For K := 0 To 15 Do
  Begin
    If ((A And 4095) = 0) And (K > 0) And Not InRegion(A) Then IBuf[K] := $90
    Else IBuf[K] := RdB(A);
    A := A + 1;
  End;
  IP := TAdr(@IBuf[0]);
  IP0 := IP;
End;

Function FB8 : LongInt;
Begin
  FB8 := PB(IP)^;
  IP := IP + 1;
End;

Function FS8 : LongInt;
Begin
  FS8 := ShortInt(PB(IP)^);
  IP := IP + 1;
End;

Function FW16 : LongInt;
Begin
  FW16 := PW(IP)^;
  IP := IP + 2;
End;

Function FD32 : LongInt;
Begin
  FD32 := PLng(IP)^;
  IP := IP + 4;
End;

Function FQ64 : Int64;
Begin
  FQ64 := PQ(IP)^;
  IP := IP + 8;
End;

{ immediat de taille S (8 : 32 bits etendus selon le signe) }
Function FImm(S : LongInt) : Int64;
Begin
  Case S Of
    1 : FImm := FB8;
    2 : FImm := FW16;
  Else
    FImm := FD32;
  End;
End;

{ adresse de l'instruction suivante }
Function NextRip : LongWord;
Begin
  NextRip := Rip + LongWord(IP - IP0);
End;

{ octet ModRM (et SIB, deplacement) ; ImmSz : octets d'immediat qui
  suivent (adresse relative a RIP) }
Procedure DecodeM(ImmSz : LongInt);
Var M, S, Base, Idx : LongInt; A : LongWord;
Begin
  M := PB(IP)^;
  IP := IP + 1;
  ModB := M Shr 6;
  RegF := ((M Shr 3) And 7) Or RexR;
  RmF := M And 7;
  If ModB = 3 Then
  Begin
    EIsReg := True;
    EReg := RmF Or RexB;
    Exit;
  End;
  EIsReg := False;
  If RmF = 4 Then
  Begin
    S := PB(IP)^;
    IP := IP + 1;
    Base := S And 7;
    Idx := ((S Shr 3) And 7) Or RexX;
    If (Base = 5) And (ModB = 0) Then
    Begin
      A := LongWord(PLng(IP)^);
      IP := IP + 4;
    End
    Else A := C.D[(Base Or RexB) * 2];
    If Idx <> 4 Then A := A + (C.D[Idx * 2] Shl (S Shr 6));
  End
  Else If (RmF = 5) And (ModB = 0) Then
  Begin
    A := LongWord(PLng(IP)^);
    IP := IP + 4;
    If Mode64 Then A := A + Rip + LongWord(IP - IP0) + LongWord(ImmSz);
  End
  Else A := C.D[(RmF Or RexB) * 2];
  If ModB = 1 Then
  Begin
    A := A + LongWord(LongInt(ShortInt(PB(IP)^)));
    IP := IP + 1;
  End
  Else If ModB = 2 Then
  Begin
    A := A + LongWord(PLng(IP)^);
    IP := IP + 4;
  End;
  EAddr := A + SegB;
End;

{ operande E de S octets }
Function GetE(S : LongInt) : Int64;
Begin
  If EIsReg Then GetE := GetR(EReg, S) Else GetE := RdN(EAddr, S);
End;

Procedure SetE(S : LongInt; V : Int64);
Begin
  If EIsReg Then SetR(EReg, S, V) Else WrN(EAddr, S, V);
End;

{ --- pile --- }

Procedure Push64(V : Int64);
Var A : LongWord;
Begin
  If Mode64 Then
  Begin
    A := C.D[8] - 8;
    C.D[8] := A;
    WrQ(A, V);
  End
  Else
  Begin
    A := C.D[8] - 4;
    C.D[8] := A;
    WrD(A, LongWord(V));
  End;
End;

Function Pop64 : Int64;
Var A : LongWord;
Begin
  A := C.D[8];
  If Mode64 Then
  Begin
    Pop64 := RdQ(A);
    C.D[8] := A + 8;
  End
  Else
  Begin
    Pop64 := RdD(A);
    C.D[8] := A + 4;
  End;
End;

Procedure PushN(V : Int64; S : LongInt);
Var A : LongWord;
Begin
  A := C.D[8] - LongWord(S);
  C.D[8] := A;
  WrN(A, S, V);
End;

Function PopN(S : LongInt) : Int64;
Var A : LongWord;
Begin
  A := C.D[8];
  PopN := RdN(A, S);
  C.D[8] := A + LongWord(S);
End;

{ ==================================================================== }
{ Processeur : instructions entieres                                    }
{ ==================================================================== }

Var
  CurOp : LongInt;                     { code d'operation en cours }
  Op2 : LongInt;                       { second octet apres 0Fh }
  Branch : Boolean;                    { saut : Rip := BrTarget }
  BrTarget : LongWord;

Procedure DoSyscall; Forward;
Procedure X87Op; Forward;
Procedure GuestExit(Code : LongInt); Forward;

Procedure Jump(T : LongWord);
Begin
  Branch := True;
  BrTarget := T;
End;

Procedure FpeError(Code : LongInt);   { 3 FPE_FLTDIV, 7 FPE_FLTINV }
Begin
  If RaiseSig(8, Code, Rip) Then Exit;
  ErrLn('');
  ErrLn('MACHORUN : exception du calcul en virgule flottante en ' + HexN(Rip, 8) + 'h.');
  ErrLn('Floating point exception: 8');
  HExit(136);
End;

Procedure DivError;
Begin
  If RaiseSig(8, 1, Rip) Then Exit;     { FPE_INTDIV }
  ErrLn('');
  ErrLn('MACHORUN : division enti'#138're par z'#130'ro en ' + HexN(Rip, 8) + 'h.');
  ErrLn('Floating point exception: 8');
  HExit(136);
End;

Function Lo32(V : Int64) : Int64;
Begin
  Lo32 := LongWord(V);
End;

Function Hi32(V : Int64) : Int64;
Begin
  Hi32 := LongWord(V Shr 32);
End;

{ produit de 128 bits sans signe de A et B }
Procedure UMul128(A, B : Int64; Var Hi, Lo : Int64);
Var A0, A1, B0, B1, P00, P01, P10, P11, Mid : Int64;
Begin
  A0 := Lo32(A); A1 := Hi32(A); B0 := Lo32(B); B1 := Hi32(B);
  P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0; P11 := A1 * B1;
  Mid := Hi32(P00) + Lo32(P01) + Lo32(P10);
  Lo := Lo32(P00) Or (Mid Shl 32);
  Hi := P11 + Hi32(P01) + Hi32(P10) + Hi32(Mid);
End;

Procedure SMul128(A, B : Int64; Var Hi, Lo : Int64);
Begin
  UMul128(A, B, Hi, Lo);
  If A < 0 Then Hi := Hi - B;
  If B < 0 Then Hi := Hi - A;
End;

{ division sans signe de Hi:Lo (128 bits) par D ; False si le quotient
  ne tient pas sur 64 bits ou si D = 0 }
Function UDiv128(Hi, Lo, D : Int64; Var Q, R : Int64) : Boolean;
Var K : LongInt; Top : Boolean;
Begin
  UDiv128 := False;
  If D = 0 Then Exit;
  If Hi = 0 Then
  Begin
    If (Lo >= 0) And (D > 0) Then
    Begin
      Q := Lo Div D; R := Lo Mod D;
      UDiv128 := True;
      Exit;
    End;
  End;
  If Not ULt(Hi, D) Then Exit;
  { division binaire : Hi est le reste partiel }
  Q := 0;
  For K := 0 To 63 Do
  Begin
    Top := Hi < 0;
    Hi := (Hi Shl 1) Or ((Lo Shr 63) And 1);
    Lo := Lo Shl 1;
    Q := Q Shl 1;
    If Top Or Not ULt(Hi, D) Then
    Begin
      Hi := Hi - D;
      Q := Q Or 1;
    End;
  End;
  R := Hi;
  UDiv128 := True;
End;

Function SDiv128(Hi, Lo, D : Int64; Var Q, R : Int64) : Boolean;
Var Neg, NegR : Boolean; UQ, UR : Int64;
Begin
  SDiv128 := False;
  If D = 0 Then Exit;
  { cas courant : Hi est l'extension du signe de Lo (CQO) }
  If ((Hi = 0) And (Lo >= 0)) Or ((Hi = -1) And (Lo < 0)) Then
  Begin
    If (D = -1) And (Lo < 0) And (Lo - 1 > 0) Then Exit;  { -2^63 / -1 }
    Q := Lo Div D; R := Lo Mod D;
    SDiv128 := True;
    Exit;
  End;
  NegR := Hi < 0;
  Neg := NegR Xor (D < 0);
  If Hi < 0 Then
  Begin
    { negation sur 128 bits }
    Lo := Not Lo; Hi := Not Hi;
    Lo := Lo + 1;
    If Lo = 0 Then Hi := Hi + 1;
  End;
  If D < 0 Then D := -D;
  If Not UDiv128(Hi, Lo, D, UQ, UR) Then Exit;
  If Neg Then
  Begin
    If ULt(Int64(1) Shl 63, UQ) Then Exit;
    Q := -UQ;
  End
  Else
  Begin
    If UQ < 0 Then Exit;
    Q := UQ;
  End;
  If NegR Then R := -UR Else R := UR;
  SDiv128 := True;
End;

{ --- 00h-3Fh : ADD OR ADC SBB AND SUB XOR CMP --- }
Procedure OpAlu;
Var K, S : LongInt; A, B, R : Int64;
Begin
  K := (CurOp Shr 3) And 7;
  Case CurOp And 7 Of
    0, 1 :
      Begin
        If (CurOp And 1) = 0 Then S := 1 Else S := OSz;
        DecodeM(0);
        A := GetE(S); B := GetR(RegF, S);
        R := Alu(K, A, B, S);
        If K <> 7 Then SetE(S, R);
      End;
    2, 3 :
      Begin
        If (CurOp And 1) = 0 Then S := 1 Else S := OSz;
        DecodeM(0);
        A := GetR(RegF, S); B := GetE(S);
        R := Alu(K, A, B, S);
        If K <> 7 Then SetR(RegF, S, R);
      End;
    4 : Begin
          A := C.B[0]; B := FB8;
          R := Alu(K, A, B, 1);
          If K <> 7 Then C.B[0] := Byte(R);
        End;
  Else
    Begin
      S := OSz;
      A := GetR(0, S); B := FImm(S);
      R := Alu(K, A, B, S);
      If K <> 7 Then SetR(0, S, R);
    End;
  End;
End;

{ --- MOV --- }
Procedure OpMov88;      { MOV Eb, Gb }
Begin
  DecodeM(0);
  SetE(1, GetR(RegF, 1));
End;

Procedure OpMov89;      { MOV Ev, Gv }
Begin
  DecodeM(0);
  If EIsReg Then SetR(EReg, OSz, GetR(RegF, OSz))
  Else If OSz = 8 Then WrQ(EAddr, C.Q[RegF])
  Else If OSz = 4 Then WrD(EAddr, C.D[RegF * 2])
  Else WrW(EAddr, C.W[RegF * 4]);
End;

Procedure OpMov8A;      { MOV Gb, Eb }
Begin
  DecodeM(0);
  SetR(RegF, 1, GetE(1));
End;

Procedure OpMov8B;      { MOV Gv, Ev }
Begin
  DecodeM(0);
  If EIsReg Then SetR(RegF, OSz, GetR(EReg, OSz))
  Else If OSz = 8 Then C.Q[RegF] := RdQ(EAddr)
  Else If OSz = 4 Then
  Begin
    C.D[RegF * 2] := RdD(EAddr);
    C.D[RegF * 2 + 1] := 0;
  End
  Else C.W[RegF * 4] := RdW(EAddr);
End;

Procedure OpMovC6;      { MOV Eb, Ib }
Begin
  DecodeM(1);
  SetE(1, FB8);
End;

Procedure OpMovC7;      { MOV Ev, Iz }
Var S : LongInt;
Begin
  S := OSz;
  If S = 8 Then DecodeM(4) Else DecodeM(S);
  SetE(S, FImm(S));
End;

Procedure OpMovB0;      { MOV r8, Ib }
Begin
  SetR((CurOp And 7) Or RexB, 1, FB8);
End;

Procedure OpMovB8;      { MOV r, Iv (64 bits avec REX.W) }
Var R : LongInt;
Begin
  R := (CurOp And 7) Or RexB;
  If OSz = 8 Then C.Q[R] := FQ64
  Else If OSz = 4 Then
  Begin
    C.D[R * 2] := LongWord(FD32);
    C.D[R * 2 + 1] := 0;
  End
  Else C.W[R * 4] := FW16;
End;

Procedure OpLea;        { LEA Gv, M }
Var M, S, Base, Idx : LongInt; A : Int64;
Begin
  If OSz <> 8 Then
  Begin
    DecodeM(0);
    SetR(RegF, OSz, EAddr - SegB);
    Exit;
  End;
  { adresse de 64 bits : LEA sert aussi au calcul (LEA RAX,[RCX-1]) }
  M := FB8;
  ModB := M Shr 6;
  RegF := ((M Shr 3) And 7) Or RexR;
  RmF := M And 7;
  If RmF = 4 Then
  Begin
    S := FB8;
    Base := S And 7;
    Idx := ((S Shr 3) And 7) Or RexX;
    If (Base = 5) And (ModB = 0) Then A := FD32
    Else A := C.Q[Base Or RexB];
    If Idx <> 4 Then A := A + (C.Q[Idx] Shl (S Shr 6));
  End
  Else If (RmF = 5) And (ModB = 0) Then
  Begin
    A := FD32;
    A := A + Rip + LongWord(IP - IP0);
  End
  Else A := C.Q[RmF Or RexB];
  If ModB = 1 Then A := A + FS8
  Else If ModB = 2 Then A := A + FD32;
  C.Q[RegF] := A;
End;

Procedure OpMovsxd;     { 63 : MOVSXD Gv, Ed }
Begin
  DecodeM(0);
  If OSz = 8 Then C.Q[RegF] := SX(GetE(4), 4)
  Else SetR(RegF, OSz, GetE(OSz));
End;

{ --- pile --- }
Procedure OpPushR;
Var R : LongInt;
Begin
  R := (CurOp And 7) Or RexB;
  If Pfx66 Then PushN(C.W[R * 4], 2)
  Else If Mode64 Then Push64(C.Q[R])
  Else Push64(C.D[R * 2]);
End;

Procedure OpPopR;
Var R : LongInt; V : Int64;
Begin
  R := (CurOp And 7) Or RexB;
  If Pfx66 Then C.W[R * 4] := PopN(2)
  Else If Mode64 Then
  Begin
    V := Pop64;
    C.Q[R] := V;
  End
  Else SetR(R, 4, Pop64);
End;

Procedure OpPushI;      { 68 / 6A }
Begin
  If CurOp = $6A Then Push64(FS8)
  Else If Pfx66 Then PushN(FW16, 2)
  Else Push64(FD32);
End;

Procedure OpPop8F;
Var V : Int64; S : LongInt;
Begin
  If Mode64 Then S := 8 Else S := 4;
  If Pfx66 Then S := 2;
  V := PopN(S);
  DecodeM(0);
  SetE(S, V);
End;

Procedure OpPushF;
Begin
  Push64(GetFlags);
End;

Procedure OpPopF;
Begin
  SetFlags(LongInt(Pop64));
End;

{ 60 PUSHAD / 61 POPAD : mode 32 bits seulement (programmes -CLINUX32
  d'OS2PC, demande 238) }
Procedure OpPushA;
Var R : LongInt; Sp : LongWord;
Begin
  Sp := C.D[8];
  For R := 0 To 7 Do
    If R = 4 Then Push64(Sp) Else Push64(C.D[R * 2]);
End;

Procedure OpPopA;
Var R : LongInt; V : Int64;
Begin
  For R := 7 DownTo 0 Do
  Begin
    V := Pop64;
    If R <> 4 Then SetR(R, 4, V);
  End;
End;

Procedure OpLeave;
Begin
  If Mode64 Then
  Begin
    C.Q[4] := C.Q[5];
    C.Q[5] := Pop64;
  End
  Else
  Begin
    C.D[8] := C.D[10];
    SetR(5, 4, Pop64);
  End;
End;

Procedure OpEnter;
Var Sz, Lv : LongInt; Fp : Int64;
Begin
  Sz := FW16; Lv := FB8 And 31;
  If Mode64 Then Push64(C.Q[5]) Else Push64(C.D[10]);
  Fp := C.Q[4];
  If Lv > 0 Then BadOp;
  C.Q[5] := Fp;
  C.D[8] := C.D[8] - LongWord(Sz);
End;

{ --- sauts et appels --- }
Procedure OpJcc8;
Var D : LongInt;
Begin
  D := FS8;
  If Cond(CurOp And 15) Then Jump(NextRip + LongWord(D));
End;

Procedure OpJmp8;
Var D : LongInt;
Begin
  D := FS8;
  Jump(NextRip + LongWord(D));
End;

Procedure OpJmp32;
Var D : LongInt;
Begin
  D := FD32;
  Jump(NextRip + LongWord(D));
End;

Procedure OpCall32;
Var D : LongInt; N : LongWord;
Begin
  D := FD32;
  N := NextRip;
  Push64(N);
  Jump(N + LongWord(D));
End;

Procedure OpRet;
Var T : LongWord;
Begin
  T := LongWord(Pop64);
  If CurOp = $C2 Then C.D[8] := C.D[8] + LongWord(FW16);
  Jump(T);
End;

Procedure OpLoop;       { E0 LOOPNE, E1 LOOPE, E2 LOOP, E3 JRCXZ }
Var D : LongInt; Take : Boolean; Cx : Int64;
Begin
  D := FS8;
  If CurOp = $E3 Then
  Begin
    If Mode64 Then Take := C.Q[1] = 0 Else Take := C.D[2] = 0;
  End
  Else
  Begin
    If Mode64 Then
    Begin
      Cx := C.Q[1] - 1;
      C.Q[1] := Cx;
    End
    Else
    Begin
      C.D[2] := C.D[2] - 1;
      Cx := C.D[2];
    End;
    Take := Cx <> 0;
    If CurOp = $E0 Then Take := Take And Not GetZF
    Else If CurOp = $E1 Then Take := Take And GetZF;
  End;
  If Take Then Jump(NextRip + LongWord(D));
End;

{ --- TEST, XCHG --- }
Procedure OpTest;       { 84 / 85 }
Var S : LongInt;
Begin
  If CurOp = $84 Then S := 1 Else S := OSz;
  DecodeM(0);
  SetFlagsLogic(GetE(S) And GetR(RegF, S), S);
End;

Procedure OpTestA;      { A8 / A9 }
Var S : LongInt;
Begin
  If CurOp = $A8 Then S := 1 Else S := OSz;
  SetFlagsLogic(GetR(0, S) And FImm(S), S);
End;

Procedure OpXchg;       { 86 / 87 }
Var S : LongInt; A : Int64;
Begin
  If CurOp = $86 Then S := 1 Else S := OSz;
  DecodeM(0);
  A := GetE(S);
  SetE(S, GetR(RegF, S));
  SetR(RegF, S, A);
End;

Procedure OpXchgA;      { 90-97 }
Var R : LongInt; A : Int64;
Begin
  R := (CurOp And 7) Or RexB;
  If R = 0 Then Exit;   { NOP, PAUSE }
  A := GetR(0, OSz);
  SetR(0, OSz, GetR(R, OSz));
  SetR(R, OSz, A);
End;

Procedure OpCbw;        { 98 : CBW, CWDE, CDQE }
Begin
  Case OSz Of
    8 : C.Q[0] := SX(C.D[0], 4);
    4 : SetR(0, 4, SX(C.W[0], 2));
  Else
    C.W[0] := Word(SmallInt(ShortInt(C.B[0])));
  End;
End;

Procedure OpCwd;        { 99 : CWD, CDQ, CQO }
Begin
  Case OSz Of
    8 : If C.Q[0] < 0 Then C.Q[2] := -1 Else C.Q[2] := 0;
    4 : If LongInt(C.D[0]) < 0 Then SetR(2, 4, -1) Else SetR(2, 4, 0);
  Else
    If SmallInt(C.W[0]) < 0 Then C.W[8] := $FFFF Else C.W[8] := 0;
  End;
End;

Procedure OpSahf;
Begin
  MatFlags;
  RFl := (RFl And Not $D5) Or (C.B[1] And $D5);
End;

Procedure OpLahf;
Begin
  C.B[1] := Byte(GetFlags);
End;

Procedure OpMovMoffs;   { A0-A3 }
Var A : LongWord; S : LongInt;
Begin
  If Mode64 Then
  Begin
    A := LongWord(FQ64);
  End
  Else A := LongWord(FD32);
  A := A + SegB;
  If (CurOp And 1) = 0 Then S := 1 Else S := OSz;
  If CurOp < $A2 Then SetR(0, S, RdN(A, S)) Else WrN(A, S, GetR(0, S));
End;

Procedure OpFlagOp;     { F5 CMC, F8 CLC, F9 STC, FA, FB, FC CLD, FD STD }
Begin
  Case CurOp Of
    $F5 : PutFlag(F_CF, Not GetCF);
    $F8 : PutFlag(F_CF, False);
    $F9 : PutFlag(F_CF, True);
    $FC : RFl := RFl And Not F_DF;
    $FD : RFl := RFl Or F_DF;
  End;
End;

Procedure OpNop;
Begin
End;

Procedure OpXlat;
Begin
  C.B[0] := RdB(C.D[6] + LongWord(C.B[0]) + SegB);
End;

{ --- decalages et rotations --- }
Procedure Shift(K, S : LongInt; Cnt : LongInt);
Var V, R, Sv : Int64; Bits, N, J : LongInt; Cf, Of_ : Boolean;
Begin
  If S = 8 Then Cnt := Cnt And 63 Else Cnt := Cnt And 31;
  If Cnt = 0 Then Exit;
  Bits := S * 8;
  V := ZX(GetE(S), S);
  Case K Of
    4, 6 : Begin    { SHL }
             If Cnt > Bits Then
             Begin
               R := 0; Cf := False;
             End
             Else
             Begin
               R := ZX(V Shl Cnt, S);
               Cf := ((V Shr (Bits - Cnt)) And 1) <> 0;
             End;
             Of_ := (SX(R, S) < 0) Xor Cf;
             SetE(S, R);
             FRes := SX(R, S); FOp := FL_LOG;
             MatFlags;
             If Cf Then RFl := RFl Or F_CF;
             If Of_ Then RFl := RFl Or F_OF;
           End;
    5 : Begin       { SHR }
          If Cnt > Bits Then
          Begin
            R := 0; Cf := False;
          End
          Else
          Begin
            R := V Shr Cnt;
            Cf := ((V Shr (Cnt - 1)) And 1) <> 0;
          End;
          Of_ := SX(V, S) < 0;
          SetE(S, R);
          FRes := SX(R, S); FOp := FL_LOG;
          MatFlags;
          If Cf Then RFl := RFl Or F_CF;
          If Of_ Then RFl := RFl Or F_OF;
        End;
    7 : Begin       { SAR }
          Sv := SX(V, S);
          If Cnt >= Bits Then N := Bits - 1 Else N := Cnt;
          If Sv < 0 Then
          Begin
            R := Not ((Not Sv) Shr N);
            Cf := (((Not Sv) Shr (N - 1)) And 1) = 0;
            If Cnt >= Bits Then Cf := True;
          End
          Else
          Begin
            R := Sv Shr N;
            Cf := ((Sv Shr (N - 1)) And 1) <> 0;
            If Cnt >= Bits Then Cf := False;
          End;
          SetE(S, R);
          FRes := SX(R, S); FOp := FL_LOG;
          MatFlags;
          If Cf Then RFl := RFl Or F_CF;
        End;
    0 : Begin       { ROL }
          N := Cnt Mod Bits;
          If N = 0 Then R := V
          Else R := ZX((V Shl N) Or (V Shr (Bits - N)), S);
          SetE(S, R);
          MatFlags;
          Cf := (R And 1) <> 0;
          RFl := RFl And Not (F_CF Or F_OF);
          If Cf Then RFl := RFl Or F_CF;
          If (SX(R, S) < 0) Xor Cf Then RFl := RFl Or F_OF;
        End;
    1 : Begin       { ROR }
          N := Cnt Mod Bits;
          If N = 0 Then R := V
          Else R := ZX((V Shr N) Or (V Shl (Bits - N)), S);
          SetE(S, R);
          MatFlags;
          RFl := RFl And Not (F_CF Or F_OF);
          If SX(R, S) < 0 Then RFl := RFl Or F_CF;
          If ((R Shr (Bits - 1)) Xor (R Shr (Bits - 2))) And 1 <> 0 Then RFl := RFl Or F_OF;
        End;
  Else
    Begin           { RCL (2), RCR (3) : bit par bit }
      Cf := GetCF;
      MatFlags;
      If S = 8 Then N := Cnt Else If S = 4 Then N := Cnt Else N := Cnt Mod (Bits + 1);
      R := V;
      For J := 1 To N Do
        If K = 2 Then
        Begin
          Of_ := ((R Shr (Bits - 1)) And 1) <> 0;
          R := ZX(R Shl 1, S);
          If Cf Then R := R Or 1;
          Cf := Of_;
        End
        Else
        Begin
          Of_ := (R And 1) <> 0;
          R := R Shr 1;
          If Cf Then R := R Or (Int64(1) Shl (Bits - 1));
          Cf := Of_;
        End;
      SetE(S, R);
      RFl := RFl And Not (F_CF Or F_OF);
      If Cf Then RFl := RFl Or F_CF;
      If K = 2 Then
      Begin
        If (SX(R, S) < 0) Xor Cf Then RFl := RFl Or F_OF;
      End
      Else If ((R Shr (Bits - 1)) Xor (R Shr (Bits - 2))) And 1 <> 0 Then RFl := RFl Or F_OF;
    End;
  End;
End;

Procedure OpShift;      { C0 C1 D0 D1 D2 D3 }
Var S, N : LongInt;
Begin
  If (CurOp And 1) = 0 Then S := 1 Else S := OSz;
  If CurOp <= $C1 Then
  Begin
    DecodeM(1);
    N := FB8;
  End
  Else
  Begin
    DecodeM(0);
    If CurOp <= $D1 Then N := 1 Else N := C.B[8];
  End;
  Shift(RegF And 7, S, N);
End;

{ SHLD (0F A4/A5), SHRD (0F AC/AD) }
Procedure OpShd;
Var S, N, Bits : LongInt; V, Src, R : Int64; Cf : Boolean;
Begin
  S := OSz; Bits := S * 8;
  If (Op2 And 1) = 0 Then DecodeM(1) Else DecodeM(0);
  If (Op2 And 1) = 0 Then N := FB8 Else N := C.B[8];
  If S = 8 Then N := N And 63 Else N := N And 31;
  If N = 0 Then Exit;
  V := ZX(GetE(S), S); Src := ZX(GetR(RegF, S), S);
  If N > Bits Then Exit;   { non defini }
  If Op2 <= $A5 Then
  Begin
    R := ZX((V Shl N) Or (Src Shr (Bits - N)), S);
    Cf := ((V Shr (Bits - N)) And 1) <> 0;
  End
  Else
  Begin
    R := ZX((V Shr N) Or (Src Shl (Bits - N)), S);
    Cf := ((V Shr (N - 1)) And 1) <> 0;
  End;
  SetE(S, R);
  FRes := SX(R, S); FOp := FL_LOG;
  MatFlags;
  If Cf Then RFl := RFl Or F_CF;
  If (SX(R, S) < 0) <> (SX(V, S) < 0) Then RFl := RFl Or F_OF;
End;

{ --- groupes 80h, 81h, 83h --- }
Procedure OpGrp1;
Var S, K : LongInt; A, B, R : Int64;
Begin
  If CurOp = $80 Then S := 1 Else S := OSz;
  If CurOp = $81 Then
  Begin
    If S = 2 Then DecodeM(2) Else DecodeM(4);
    B := FImm(S);
  End
  Else
  Begin
    DecodeM(1);
    B := FS8;
  End;
  K := RegF And 7;
  A := GetE(S);
  R := Alu(K, A, B, S);
  If K <> 7 Then SetE(S, R);
End;

{ --- groupe 3 : TEST NOT NEG MUL IMUL DIV IDIV --- }
Procedure OpGrp3;
Var S, K : LongInt; V, A, Hi, Lo, Q, R : Int64; Ok : Boolean;
Begin
  If CurOp = $F6 Then S := 1 Else S := OSz;
  DecodeM(0);
  K := RegF And 7;
  If K <= 1 Then
  Begin
    If S = 2 Then V := FW16 Else If S = 1 Then V := FB8 Else V := FD32;
    { le deplacement relatif a RIP doit compter l'immediat : refait }
    SetFlagsLogic(GetE(S) And V, S);
    Exit;
  End;
  V := GetE(S);
  Case K Of
    2 : SetE(S, Not V);
    3 : Begin
          R := Alu(5, 0, V, S);
          SetE(S, R);
        End;
    4, 5 :
      Begin
        Case S Of
          1 : Begin
                If K = 4 Then R := Int64(C.B[0]) * ZX(V, 1)
                Else R := Int64(ShortInt(C.B[0])) * SX(V, 1);
                C.W[0] := Word(R);
                If K = 4 Then Ok := (R Shr 8) <> 0 Else Ok := R <> SX(R, 1);
              End;
          2 : Begin
                If K = 4 Then R := Int64(C.W[0]) * ZX(V, 2)
                Else R := Int64(SmallInt(C.W[0])) * SX(V, 2);
                C.W[0] := Word(R); C.W[8] := Word(R Shr 16);
                If K = 4 Then Ok := (R Shr 16) <> 0 Else Ok := R <> SX(R, 2);
              End;
          4 : Begin
                If K = 4 Then R := Int64(C.D[0]) * ZX(V, 4)
                Else R := Int64(LongInt(C.D[0])) * SX(V, 4);
                SetR(0, 4, R); SetR(2, 4, R Shr 32);
                If K = 4 Then Ok := (R Shr 32) <> 0 Else Ok := R <> SX(R, 4);
              End;
        Else
          Begin
            If K = 4 Then UMul128(C.Q[0], V, Hi, Lo) Else SMul128(C.Q[0], V, Hi, Lo);
            C.Q[0] := Lo; C.Q[2] := Hi;
            If K = 4 Then Ok := Hi <> 0
            Else Ok := Not (((Hi = 0) And (Lo >= 0)) Or ((Hi = -1) And (Lo < 0)));
          End;
        End;
        FRes := SX(C.Q[0], S); FOp := FL_LOG;
        MatFlags;
        If Ok Then RFl := RFl Or F_CF Or F_OF;
      End;
    6 : Begin   { DIV }
          V := ZX(V, S);
          If V = 0 Then Begin DivError; Exit; End;
          Case S Of
            1 : Begin
                  A := C.W[0];
                  Q := A Div V; R := A Mod V;
                  If Q > 255 Then Begin DivError; Exit; End;
                  C.B[0] := Byte(Q); C.B[1] := Byte(R);
                End;
            2 : Begin
                  A := (Int64(C.W[8]) Shl 16) Or C.W[0];
                  Q := A Div V; R := A Mod V;
                  If Q > $FFFF Then Begin DivError; Exit; End;
                  C.W[0] := Word(Q); C.W[8] := Word(R);
                End;
            4 : Begin
                  A := (Int64(C.D[4]) Shl 32) Or C.D[0];
                  If Not UDiv128(0, A, V, Q, R) Then Begin DivError; Exit; End;
                  If Hi32(Q) <> 0 Then Begin DivError; Exit; End;
                  SetR(0, 4, Q); SetR(2, 4, R);
                End;
          Else
            Begin
              If Not UDiv128(C.Q[2], C.Q[0], V, Q, R) Then Begin DivError; Exit; End;
              C.Q[0] := Q; C.Q[2] := R;
            End;
          End;
        End;
  Else
    Begin       { IDIV }
      V := SX(V, S);
      If V = 0 Then Begin DivError; Exit; End;
      Case S Of
        1 : Begin
              A := SmallInt(C.W[0]);
              Q := A Div V; R := A Mod V;
              If Q <> SX(Q, 1) Then Begin DivError; Exit; End;
              C.B[0] := Byte(Q); C.B[1] := Byte(R);
            End;
        2 : Begin
              A := LongInt((LongWord(C.W[8]) Shl 16) Or C.W[0]);
              Q := A Div V; R := A Mod V;
              If Q <> SX(Q, 2) Then Begin DivError; Exit; End;
              C.W[0] := Word(Q); C.W[8] := Word(R);
            End;
        4 : Begin
              A := (Int64(C.D[4]) Shl 32) Or C.D[0];
              If (A = Int64(1) Shl 63) And (V = -1) Then Begin DivError; Exit; End;
              Q := A Div V; R := A Mod V;
              If Q <> SX(Q, 4) Then Begin DivError; Exit; End;
              SetR(0, 4, Q); SetR(2, 4, R);
            End;
      Else
        Begin
          If Not SDiv128(C.Q[2], C.Q[0], V, Q, R) Then Begin DivError; Exit; End;
          C.Q[0] := Q; C.Q[2] := R;
        End;
      End;
    End;
  End;
End;

{ TEST Ev, Iz avec adresse relative a RIP : l'immediat suit le ModRM }
Procedure OpGrp3Pre;
Var M, S : LongInt;
Begin
  M := PB(IP)^;
  If ((M Shr 3) And 7) <= 1 Then
  Begin
    If CurOp = $F6 Then S := 1 Else S := OSz;
    If S = 8 Then S := 4;
    DecodeM(S);
    If CurOp = $F6 Then S := 1 Else S := OSz;
    SetFlagsLogic(GetE(S) And FImm(S), S);
    Exit;
  End;
  OpGrp3;
End;

{ --- groupe 4/5 : INC DEC CALL JMP PUSH --- }
Procedure IncDec(S : LongInt; Dec_ : Boolean);
Var V, R : Int64;
Begin
  FCin := GetCF;
  V := GetE(S);
  If Dec_ Then
  Begin
    R := V - 1;
    FOp := FL_DEC;
  End
  Else
  Begin
    R := V + 1;
    FOp := FL_INC;
  End;
  FA := SX(V, S); FB := 1; FRes := SX(R, S);
  SetE(S, R);
End;

Procedure OpGrp45;
Var K : LongInt; T : Int64; N : LongWord;
Begin
  DecodeM(0);
  K := RegF And 7;
  If CurOp = $FE Then
  Begin
    If K <= 1 Then IncDec(1, K = 1) Else BadOp;
    Exit;
  End;
  Case K Of
    0, 1 : IncDec(OSz, K = 1);
    2 : Begin
          If Mode64 Then T := GetE(8) Else T := GetE(4);
          N := NextRip;
          Push64(N);
          Jump(LongWord(T));
        End;
    4 : Begin
          If Mode64 Then T := GetE(8) Else T := GetE(4);
          Jump(LongWord(T));
        End;
    6 : Begin
          If Pfx66 Then PushN(GetE(2), 2)
          Else If Mode64 Then Push64(GetE(8))
          Else Push64(GetE(4));
        End;
  Else
    BadOp;
  End;
End;

{ INC / DEC r (40h-4Fh en mode 32 bits) }
Procedure OpIncDec32;
Begin
  EIsReg := True;
  EReg := CurOp And 7;
  IncDec(OSz, CurOp >= $48);
End;

{ --- IMUL --- }
Function IMulS(A, B : Int64; S : LongInt; Var Ovf : Boolean) : Int64;
Var Hi, Lo : Int64;
Begin
  A := SX(A, S); B := SX(B, S);
  If S = 8 Then
  Begin
    SMul128(A, B, Hi, Lo);
    Ovf := Not (((Hi = 0) And (Lo >= 0)) Or ((Hi = -1) And (Lo < 0)));
    IMulS := Lo;
  End
  Else
  Begin
    Lo := A * B;
    Ovf := Lo <> SX(Lo, S);
    IMulS := Lo;
  End;
End;

Procedure SetMulFlags(R : Int64; S : LongInt; Ovf : Boolean);
Begin
  FRes := SX(R, S); FOp := FL_LOG;
  MatFlags;
  If Ovf Then RFl := RFl Or F_CF Or F_OF;
End;

Procedure OpImul3;      { 69 / 6B }
Var S : LongInt; B, R : Int64; Ovf : Boolean;
Begin
  S := OSz;
  If CurOp = $6B Then
  Begin
    DecodeM(1);
    B := FS8;
  End
  Else
  Begin
    If S = 2 Then DecodeM(2) Else DecodeM(4);
    B := FImm(S);
  End;
  R := IMulS(GetE(S), B, S, Ovf);
  SetR(RegF, S, R);
  SetMulFlags(R, S, Ovf);
End;

Procedure OpImul2;      { 0F AF }
Var S : LongInt; R : Int64; Ovf : Boolean;
Begin
  S := OSz;
  DecodeM(0);
  R := IMulS(GetR(RegF, S), GetE(S), S, Ovf);
  SetR(RegF, S, R);
  SetMulFlags(R, S, Ovf);
End;

{ --- chaines --- }
Function StrStep(S : LongInt) : LongWord;
Begin
  If (RFl And F_DF) <> 0 Then StrStep := LongWord(-S) Else StrStep := LongWord(S);
End;

Function GetCnt : Int64;
Begin
  If Mode64 Then GetCnt := C.Q[1] Else GetCnt := C.D[2];
End;

Procedure SetCnt(V : Int64);
Begin
  If Mode64 Then C.Q[1] := V Else C.D[2] := LongWord(V);
End;

Procedure OpMovs;       { A4 / A5 }
Var S, K : LongInt; N : Int64; Si, Di, St : LongWord; Ns, Nd : LongInt;
Begin
  If CurOp = $A4 Then S := 1 Else S := OSz;
  St := StrStep(S);
  Si := C.D[12] + SegB; Di := C.D[14];
  If PfxRep = 0 Then
  Begin
    WrN(Di, S, RdN(Si, S));
    C.D[12] := C.D[12] + St; C.D[14] := Di + St;
    Exit;
  End;
  N := GetCnt;
  { copie rapide vers l'avant, sans recouvrement genant }
  If ((RFl And F_DF) = 0) And Not ((Di > Si) And (Di - Si < LongWord(N * S))) Then
    While N > 0 Do
    Begin
      Ns := (4096 - LongInt(Si And 4095)) Div S;
      Nd := (4096 - LongInt(Di And 4095)) Div S;
      If Nd < Ns Then Ns := Nd;
      If Ns = 0 Then
      Begin
        WrN(Di, S, RdN(Si, S));
        Ns := 1;
      End
      Else
      Begin
        If N < Ns Then Ns := LongInt(N);
        Move(Pointer(HA(Si))^, Pointer(HA(Di))^, Ns * S);
      End;
      Si := Si + LongWord(Ns * S); Di := Di + LongWord(Ns * S);
      N := N - Ns;
    End
  Else
    While N > 0 Do
    Begin
      WrN(Di, S, RdN(Si, S));
      Si := Si + St; Di := Di + St;
      N := N - 1;
    End;
  SetCnt(0);
  C.D[12] := Si - SegB; C.D[14] := Di;
  If Mode64 Then
  Begin
    C.D[13] := 0; C.D[15] := 0;
  End;
  K := 0;
End;

Procedure OpStos;       { AA / AB }
Var S, Ns : LongInt; N, V : Int64; Di, St : LongWord; P : TAdr; J : LongInt;
Begin
  If CurOp = $AA Then S := 1 Else S := OSz;
  St := StrStep(S);
  Di := C.D[14];
  V := GetR(0, S);
  If PfxRep = 0 Then
  Begin
    WrN(Di, S, V);
    C.D[14] := Di + St;
    Exit;
  End;
  N := GetCnt;
  If (RFl And F_DF) = 0 Then
    While N > 0 Do
    Begin
      Ns := (4096 - LongInt(Di And 4095)) Div S;
      If Ns = 0 Then
      Begin
        WrN(Di, S, V);
        Ns := 1;
      End
      Else
      Begin
        If N < Ns Then Ns := LongInt(N);
        P := HA(Di);
        If (S = 1) Or (V = 0) Then FillChar(Pointer(P)^, Ns * S, Byte(V))
        Else
          For J := 0 To Ns - 1 Do
            Case S Of
              2 : PW(P + LongWord(J * 2))^ := Word(V);
              4 : PD(P + LongWord(J * 4))^ := LongWord(V);
            Else
              PQ(P + LongWord(J * 8))^ := V;
            End;
      End;
      Di := Di + LongWord(Ns * S);
      N := N - Ns;
    End
  Else
    While N > 0 Do
    Begin
      WrN(Di, S, V);
      Di := Di + St;
      N := N - 1;
    End;
  SetCnt(0);
  C.D[14] := Di;
End;

Procedure OpLods;       { AC / AD }
Var S : LongInt; N : Int64; St : LongWord;
Begin
  If CurOp = $AC Then S := 1 Else S := OSz;
  St := StrStep(S);
  If PfxRep = 0 Then N := 1 Else N := GetCnt;
  While N > 0 Do
  Begin
    SetR(0, S, RdN(C.D[12] + SegB, S));
    C.D[12] := C.D[12] + St;
    N := N - 1;
  End;
  If PfxRep <> 0 Then SetCnt(0);
End;

Procedure OpScas;       { AE / AF ; A6 / A7 CMPS }
Var S : LongInt; N : Int64; St : LongWord; A, B : Int64; Cmps : Boolean;
Begin
  Cmps := CurOp <= $A7;
  If (CurOp And 1) = 0 Then S := 1 Else S := OSz;
  St := StrStep(S);
  If PfxRep = 0 Then
  Begin
    If Cmps Then
    Begin
      A := RdN(C.D[12] + SegB, S); C.D[12] := C.D[12] + St;
    End
    Else A := GetR(0, S);
    B := RdN(C.D[14], S); C.D[14] := C.D[14] + St;
    Alu(7, A, B, S);
    Exit;
  End;
  N := GetCnt;
  While N > 0 Do
  Begin
    If Cmps Then
    Begin
      A := RdN(C.D[12] + SegB, S); C.D[12] := C.D[12] + St;
    End
    Else A := GetR(0, S);
    B := RdN(C.D[14], S); C.D[14] := C.D[14] + St;
    Alu(7, A, B, S);
    N := N - 1;
    If (PfxRep = $F3) And (FRes <> 0) Then Break;
    If (PfxRep = $F2) And (FRes = 0) Then Break;
  End;
  SetCnt(N);
End;

{ --- INT, HLT, divers --- }
Procedure OpInt;
Var N : LongInt;
Begin
  If CurOp = $CC Then
  Begin
    ErrLn('MACHORUN : point d''arr'#136't (INT 3) en ' + HexN(Rip, 8) + 'h.');
    ErrLn('Trace/BPT trap: 5');
    HExit(133);
  End;
  N := FB8;
  BadOp;
End;

Procedure OpHlt;
Begin
  Fault(Rip, 'instruction privil'#130'gi'#130'e');
End;

Procedure OpBad;
Begin
  BadOp;
End;

{ ==================================================================== }
{ Processeur : instructions de deux octets (0Fh), entieres              }
{ ==================================================================== }

Procedure OpJcc32;      { 0F 80-8F }
Var D : LongInt;
Begin
  D := FD32;
  If Cond(Op2 And 15) Then Jump(NextRip + LongWord(D));
End;

Procedure OpSetcc;      { 0F 90-9F }
Begin
  DecodeM(0);
  If Cond(Op2 And 15) Then SetE(1, 1) Else SetE(1, 0);
End;

Procedure OpCmov;       { 0F 40-4F }
Var V : Int64;
Begin
  DecodeM(0);
  V := GetE(OSz);
  If Cond(Op2 And 15) Then SetR(RegF, OSz, V)
  Else If OSz = 4 Then C.D[RegF * 2 + 1] := 0;   { CMOV 32 bits efface le haut }
End;

Procedure OpMovzx;      { 0F B6 / B7 }
Var V : Int64;
Begin
  DecodeM(0);
  If Op2 = $B6 Then V := GetE(1) Else V := GetE(2);
  SetR(RegF, OSz, V);
End;

Procedure OpMovsx;      { 0F BE / BF }
Var V : Int64;
Begin
  DecodeM(0);
  If Op2 = $BE Then V := SX(GetE(1), 1) Else V := SX(GetE(2), 2);
  SetR(RegF, OSz, V);
End;

Procedure OpNopM;       { 0F 1F, 0F 18 (PREFETCH), 0F 0D, 0F 1E (ENDBR) }
Begin
  DecodeM(0);
End;

Procedure OpSyscall;    { 0F 05 }
Begin
  DoSyscall;
End;

Procedure OpCpuid;      { 0F A2 }
Var L : LongWord;
Begin
  L := C.D[0];
  C.Q[0] := 0; C.Q[1] := 0; C.Q[2] := 0; C.Q[3] := 0;
  Case L Of
    0 : Begin
          C.D[0] := 1;
          C.D[6] := $756E6547; C.D[4] := $49656E69; C.D[2] := $6C65746E;  { GenuineIntel }
        End;
    1 : Begin
          C.D[0] := $000006F6;            { famille 6 }
          C.D[6] := $00010800;
          C.D[2] := $00880201;             { SSE3, SSSE3, SSE4.1, POPCNT (ni AVX) }
          C.D[4] := $078BFBFF Xor $00000000;
        End;
    $80000000 : C.D[0] := $80000001;
    $80000001 : Begin
                  C.D[2] := 1;             { LAHF en mode 64 bits }
                  C.D[4] := $20100800;     { LM, NX, SYSCALL }
                End;
  End;
End;

Procedure OpRdtsc;      { 0F 31 }
Var T : Int64;
Begin
  T := (ICount + RunCnt) * 3;
  C.Q[0] := Lo32(T); C.Q[2] := Hi32(T);
End;

Procedure OpBswap;      { 0F C8-CF }
Var R : LongInt; V : LongWord; Q : Int64;
Begin
  R := (Op2 And 7) Or RexB;
  If OSz = 8 Then
  Begin
    Q := C.Q[R];
    V := LongWord(Q);
    C.D[R * 2] := (C.D[R * 2 + 1] Shr 24) Or ((C.D[R * 2 + 1] Shr 8) And $FF00) Or
                  ((C.D[R * 2 + 1] Shl 8) And $FF0000) Or (C.D[R * 2 + 1] Shl 24);
    C.D[R * 2 + 1] := (V Shr 24) Or ((V Shr 8) And $FF00) Or ((V Shl 8) And $FF0000) Or (V Shl 24);
  End
  Else
  Begin
    V := C.D[R * 2];
    SetR(R, 4, (V Shr 24) Or ((V Shr 8) And $FF00) Or ((V Shl 8) And $FF0000) Or (V Shl 24));
  End;
End;

{ BT BTS BTR BTC : K 0 BT, 1 BTS, 2 BTR, 3 BTC }
Procedure BitOp(K, S : LongInt; Bit : Int64; Imm : Boolean);
Var V, M : Int64; Cf : Boolean;
Begin
  If (Not EIsReg) And Not Imm Then
  Begin
    { chaine de bits en memoire : l'adresse suit le numero du bit }
    Bit := SX(Bit, S);
    If Bit >= 0 Then EAddr := EAddr + LongWord((Bit Shr 3) And Not Int64(S - 1))
    Else EAddr := EAddr - LongWord((((-Bit) + S * 8 - 1) Div (S * 8)) * S);
  End;
  Bit := Bit And (S * 8 - 1);
  V := GetE(S);
  M := Int64(1) Shl Bit;
  Cf := (V And M) <> 0;
  Case K Of
    1 : SetE(S, V Or M);
    2 : SetE(S, V And Not M);
    3 : SetE(S, V Xor M);
  End;
  PutFlag(F_CF, Cf);
End;

Procedure OpBt;         { 0F A3 BT, AB BTS, B3 BTR, BB BTC }
Var K : LongInt;
Begin
  DecodeM(0);
  Case Op2 Of
    $A3 : K := 0;
    $AB : K := 1;
    $B3 : K := 2;
  Else
    K := 3;
  End;
  BitOp(K, OSz, GetR(RegF, OSz), False);
End;

Procedure OpBtImm;      { 0F BA /4-7 }
Var K : LongInt;
Begin
  DecodeM(1);
  K := RegF And 7;
  If K < 4 Then BadOp;
  BitOp(K - 4, OSz, FB8, True);
End;

Procedure OpBsf;        { 0F BC BSF / TZCNT, 0F BD BSR }
Var V : Int64; N, S : LongInt;
Begin
  S := OSz;
  DecodeM(0);
  V := ZX(GetE(S), S);
  MatFlags;
  If V = 0 Then
  Begin
    RFl := RFl Or F_ZF;
    If (PfxRep = $F3) And (Op2 = $BC) Then
    Begin
      SetR(RegF, S, S * 8);
      RFl := (RFl Or F_CF) And Not F_ZF;
    End;
    Exit;
  End;
  RFl := RFl And Not (F_ZF Or F_CF);
  If Op2 = $BC Then
  Begin
    N := 0;
    While (V And 1) = 0 Do
    Begin
      V := V Shr 1;
      Inc(N);
    End;
  End
  Else
  Begin
    N := S * 8 - 1;
    While ((V Shr N) And 1) = 0 Do Dec(N);
  End;
  SetR(RegF, S, N);
End;

Procedure OpXadd;       { 0F C0 / C1 }
Var S : LongInt; A, B, R : Int64;
Begin
  If Op2 = $C0 Then S := 1 Else S := OSz;
  DecodeM(0);
  A := GetE(S); B := GetR(RegF, S);
  R := Alu(0, A, B, S);
  SetR(RegF, S, A);
  SetE(S, R);
End;

Procedure OpCmpxchg;    { 0F B0 / B1 }
Var S : LongInt; A, D : Int64;
Begin
  If Op2 = $B0 Then S := 1 Else S := OSz;
  DecodeM(0);
  D := GetE(S);
  A := GetR(0, S);
  Alu(7, A, D, S);
  If ZX(A, S) = ZX(D, S) Then SetE(S, GetR(RegF, S))
  Else
  Begin
    SetR(0, S, D);
    If Not EIsReg Then SetE(S, D);
  End;
End;

Procedure OpCmpxchg8;   { 0F C7 /1 : CMPXCHG8B / CMPXCHG16B }
Var Lo, Hi : Int64;
Begin
  DecodeM(0);
  If (RegF And 7) <> 1 Then BadOp;
  If RexW Then
  Begin
    Lo := RdQ(EAddr); Hi := RdQ(EAddr + 8);
    If (Lo = C.Q[0]) And (Hi = C.Q[2]) Then
    Begin
      WrQ(EAddr, C.Q[3]); WrQ(EAddr + 8, C.Q[1]);
      PutFlag(F_ZF, True);
    End
    Else
    Begin
      C.Q[0] := Lo; C.Q[2] := Hi;
      PutFlag(F_ZF, False);
    End;
  End
  Else
  Begin
    Lo := RdD(EAddr); Hi := RdD(EAddr + 4);
    If (Lo = C.D[0]) And (Hi = C.D[4]) Then
    Begin
      WrD(EAddr, C.D[6]); WrD(EAddr + 4, C.D[2]);
      PutFlag(F_ZF, True);
    End
    Else
    Begin
      SetR(0, 4, Lo); SetR(2, 4, Hi);
      PutFlag(F_ZF, False);
    End;
  End;
End;

Procedure OpMovnti;     { 0F C3 }
Begin
  DecodeM(0);
  SetE(OSz, GetR(RegF, OSz));
End;

{ ==================================================================== }
{ Processeur : SSE et SSE2                                              }
{ ==================================================================== }

Var
  XT, XT2 : TXmm;              { operande source lu en memoire }

{ x87 de l'hote : operations dont le resultat doit etre celui d'un vrai
  processeur ; operandes dans FA80 (ST0), FB80 (ST1), FQ80 (entier) et
  FCW80 (mot de controle a utiliser) }
Procedure HostX87(K : LongInt);
Begin
  { indicateur de precision (PE) du x87 de l'invite, comme le processeur }
  If (K <= 14) Or (K = 17) Then FSw := FSw Or $20;
{$IFDEF OS2PC}
  Case K Of
    1 : asm
          fld tbyte ptr [_TPV_FA80]
          f2xm1
          fstp tbyte ptr [_TPV_FA80]
        end;
    2 : asm
          fld tbyte ptr [_TPV_FB80]
          fld tbyte ptr [_TPV_FA80]
          fyl2x
          fstp tbyte ptr [_TPV_FA80]
        end;
    3 : asm
          fld tbyte ptr [_TPV_FB80]
          fld tbyte ptr [_TPV_FA80]
          db 0D9h,0F9h
          fstp tbyte ptr [_TPV_FA80]
        end;
    4 : asm
          fld tbyte ptr [_TPV_FA80]
          fptan
          fstp tbyte ptr [_TPV_FB80]
          fstp tbyte ptr [_TPV_FA80]
        end;
    5 : asm
          fld tbyte ptr [_TPV_FB80]
          fld tbyte ptr [_TPV_FA80]
          fpatan
          fstp tbyte ptr [_TPV_FA80]
        end;
    6 : asm
          fld tbyte ptr [_TPV_FA80]
          fxtract
          fstp tbyte ptr [_TPV_FB80]
          fstp tbyte ptr [_TPV_FA80]
        end;
    7 : asm
          fld tbyte ptr [_TPV_FB80]
          fld tbyte ptr [_TPV_FA80]
          fprem
          fnstsw ax
          mov dword ptr [_TPV_FSW80],eax
          fstp tbyte ptr [_TPV_FA80]
          fstp st(0)
        end;
    8 : asm
          fld tbyte ptr [_TPV_FB80]
          fld tbyte ptr [_TPV_FA80]
          db 0D9h,0F5h
          fnstsw ax
          mov dword ptr [_TPV_FSW80],eax
          fstp tbyte ptr [_TPV_FA80]
          fstp st(0)
        end;
    9 : asm
          fld tbyte ptr [_TPV_FA80]
          fsqrt
          fstp tbyte ptr [_TPV_FA80]
        end;
    10 : asm
           fld tbyte ptr [_TPV_FA80]
           fsincos
           fstp tbyte ptr [_TPV_FB80]
           fstp tbyte ptr [_TPV_FA80]
         end;
    11 : asm
           fnstcw word ptr [_TPV_FSW80]
           fldcw word ptr [_TPV_FCW80]
           fld tbyte ptr [_TPV_FA80]
           frndint
           fstp tbyte ptr [_TPV_FA80]
           fldcw word ptr [_TPV_FSW80]
         end;
    12 : asm
           fld tbyte ptr [_TPV_FB80]
           fld tbyte ptr [_TPV_FA80]
           fscale
           fstp tbyte ptr [_TPV_FA80]
           fstp st(0)
         end;
    13 : asm
           fld tbyte ptr [_TPV_FA80]
           fsin
           fstp tbyte ptr [_TPV_FA80]
         end;
    14 : asm
           fld tbyte ptr [_TPV_FA80]
           fcos
           fstp tbyte ptr [_TPV_FA80]
         end;
    15 : asm
           fnstcw word ptr [_TPV_FSW80]
           fldcw word ptr [_TPV_FCW80]
           fld tbyte ptr [_TPV_FA80]
           fistp qword ptr [_TPV_FQ80]
           fldcw word ptr [_TPV_FSW80]
         end;
    16 : asm
           fild qword ptr [_TPV_FQ80]
           fstp tbyte ptr [_TPV_FA80]
         end;
    17 : asm
           fnstcw word ptr [_TPV_FSW80]
           fldcw word ptr [_TPV_FCW80]
           fld tbyte ptr [_TPV_FA80]
           fld tbyte ptr [_TPV_FB80]
           fdivp st(1),st
           fstp tbyte ptr [_TPV_FA80]
           fldcw word ptr [_TPV_FSW80]
         end;
    18 : asm
           fldcw word ptr [_TPV_FCW80]
         end;
    19 : asm
           db 0DBh,0E2h
         end;
    20 : asm
           db 0D9h,0E9h
           fstp tbyte ptr [_TPV_FA80]
         end;
    21 : asm
           db 0D9h,0EAh
           fstp tbyte ptr [_TPV_FA80]
         end;
    22 : asm
           db 0D9h,0ECh
           fstp tbyte ptr [_TPV_FA80]
         end;
    23 : asm
           db 0D9h,0EDh
           fstp tbyte ptr [_TPV_FA80]
         end;
    24 : asm
           db 0D9h,0EBh
           fstp tbyte ptr [_TPV_FA80]
         end;
  End;
{$ELSE}
  Case K Of
    1 : asm
          fld tbyte ptr [FA80]
          f2xm1
          fstp tbyte ptr [FA80]
        end;
    2 : asm
          fld tbyte ptr [FB80]
          fld tbyte ptr [FA80]
          fyl2x
          fstp tbyte ptr [FA80]
        end;
    3 : asm
          fld tbyte ptr [FB80]
          fld tbyte ptr [FA80]
          fyl2xp1
          fstp tbyte ptr [FA80]
        end;
    4 : asm
          fld tbyte ptr [FA80]
          fptan
          fstp tbyte ptr [FB80]
          fstp tbyte ptr [FA80]
        end;
    5 : asm
          fld tbyte ptr [FB80]
          fld tbyte ptr [FA80]
          fpatan
          fstp tbyte ptr [FA80]
        end;
    6 : asm
          fld tbyte ptr [FA80]
          fxtract
          fstp tbyte ptr [FB80]
          fstp tbyte ptr [FA80]
        end;
    7 : asm
          fld tbyte ptr [FB80]
          fld tbyte ptr [FA80]
          fprem
          fnstsw ax
          mov dword ptr [FSW80],eax
          fstp tbyte ptr [FA80]
          fstp st(0)
        end;
    8 : asm
          fld tbyte ptr [FB80]
          fld tbyte ptr [FA80]
          fprem1
          fnstsw ax
          mov dword ptr [FSW80],eax
          fstp tbyte ptr [FA80]
          fstp st(0)
        end;
    9 : asm
          fld tbyte ptr [FA80]
          fsqrt
          fstp tbyte ptr [FA80]
        end;
    10 : asm
           fld tbyte ptr [FA80]
           fsincos
           fstp tbyte ptr [FB80]
           fstp tbyte ptr [FA80]
         end;
    11 : asm
           fnstcw word ptr [FSW80]
           fldcw word ptr [FCW80]
           fld tbyte ptr [FA80]
           frndint
           fstp tbyte ptr [FA80]
           fldcw word ptr [FSW80]
         end;
    12 : asm
           fld tbyte ptr [FB80]
           fld tbyte ptr [FA80]
           fscale
           fstp tbyte ptr [FA80]
           fstp st(0)
         end;
    13 : asm
           fld tbyte ptr [FA80]
           fsin
           fstp tbyte ptr [FA80]
         end;
    14 : asm
           fld tbyte ptr [FA80]
           fcos
           fstp tbyte ptr [FA80]
         end;
    15 : asm
           fnstcw word ptr [FSW80]
           fldcw word ptr [FCW80]
           fld tbyte ptr [FA80]
           fistp qword ptr [FQ80]
           fldcw word ptr [FSW80]
         end;
    16 : asm
           fild qword ptr [FQ80]
           fstp tbyte ptr [FA80]
         end;
    17 : asm
           fnstcw word ptr [FSW80]
           fldcw word ptr [FCW80]
           fld tbyte ptr [FA80]
           fld tbyte ptr [FB80]
           fdivp st(1),st
           fstp tbyte ptr [FA80]
           fldcw word ptr [FSW80]
         end;
    18 : asm
           fldcw word ptr [FCW80]
         end;
    19 : asm
           fnclex
         end;
    20 : asm
           fldl2t
           fstp tbyte ptr [FA80]
         end;
    21 : asm
           fldl2e
           fstp tbyte ptr [FA80]
         end;
    22 : asm
           fldlg2
           fstp tbyte ptr [FA80]
         end;
    23 : asm
           fldln2
           fstp tbyte ptr [FA80]
         end;
    24 : asm
           fldpi
           fstp tbyte ptr [FA80]
         end;
  End;
{$ENDIF}
End;

{ entier le plus proche (FCW80 donne l'arrondi) d'un Extended ; valeur
  hors des 64 bits : 8000000000000000h, comme le processeur }
Function ExtToI64(E : Extended; Cw : LongInt) : Int64;
Begin
  FA80 := E; FCW80 := Cw Or $3F;
  HostX87(15);
  ExtToI64 := FQ80;
End;

Function I64ToExt(Q : Int64) : Extended;
Begin
  FQ80 := Q;
  HostX87(16);
  I64ToExt := FA80;
End;

{ double NaN ? }
Function DblNaN(Var D : Double) : Boolean;
Var Q : Int64;
Begin
  Q := PQ(TAdr(@D))^;
  DblNaN := ((Q And $7FF0000000000000) = $7FF0000000000000) And ((Q And $000FFFFFFFFFFFFF) <> 0);
End;

Function SglNaN(Var S : Single) : Boolean;
Var L : LongWord;
Begin
  L := PD(TAdr(@S))^;
  SglNaN := ((L And $7F800000) = $7F800000) And ((L And $007FFFFF) <> 0);
End;

{ conversion d'un reel en entier de S octets (4 ou 8) ; Trunc_ : vers
  zero (CVTT...), sinon arrondi au plus proche (MXCSR) }
Function FltToInt(E : Extended; S : LongInt; Trunc_ : Boolean) : Int64;
Var Q : Int64; Cw : LongInt;
Begin
  If Trunc_ Then Cw := $0F3F Else Cw := $033F Or (((Mxcsr Shr 13) And 3) Shl 10);
  Q := ExtToI64(E, Cw);
  If (S = 4) And (Q <> SX(Q, 4)) Then Q := LongInt($80000000);
  FltToInt := Q;
End;

{ operande E de 16 octets (registre XMM ou memoire) }
Procedure LoadXE(N : LongInt);
Begin
  If EIsReg Then XT := Xmm[EReg]
  Else
  Begin
    XT.Q[0] := 0; XT.Q[1] := 0;
    CopyIn(TAdr(@XT), EAddr, N);
  End;
End;

{ 0F 10 / 11 : MOVUPS MOVUPD MOVSS MOVSD }
Procedure OpMovUps;
Begin
  DecodeM(0);
  If Op2 = $10 Then
  Begin
    If PfxRep = $F2 Then
    Begin
      If EIsReg Then Xmm[RegF].Q[0] := Xmm[EReg].Q[0]
      Else
      Begin
        Xmm[RegF].Q[0] := RdQ(EAddr); Xmm[RegF].Q[1] := 0;
      End;
    End
    Else If PfxRep = $F3 Then
    Begin
      If EIsReg Then Xmm[RegF].D[0] := Xmm[EReg].D[0]
      Else
      Begin
        Xmm[RegF].Q[0] := RdD(EAddr); Xmm[RegF].Q[1] := 0;
      End;
    End
    Else
    Begin
      LoadXE(16);
      Xmm[RegF] := XT;
    End;
  End
  Else
  Begin
    If PfxRep = $F2 Then
    Begin
      If EIsReg Then Xmm[EReg].Q[0] := Xmm[RegF].Q[0] Else WrQ(EAddr, Xmm[RegF].Q[0]);
    End
    Else If PfxRep = $F3 Then
    Begin
      If EIsReg Then Xmm[EReg].D[0] := Xmm[RegF].D[0] Else WrD(EAddr, Xmm[RegF].D[0]);
    End
    Else If EIsReg Then Xmm[EReg] := Xmm[RegF]
    Else CopyOut(EAddr, TAdr(@Xmm[RegF]), 16);
  End;
End;

{ 0F 12 13 16 17 : MOVLPS/PD, MOVHPS/PD, MOVHLPS, MOVLHPS ; 0F 28 29 MOVAPS }
Procedure OpMovLH;
Begin
  DecodeM(0);
  Case Op2 Of
    $12 : If EIsReg Then
          Begin
            If PfxRep = $F2 Then Xmm[RegF].Q[1] := Xmm[EReg].Q[0];   { MOVDDUP }
            If PfxRep = $F2 Then Xmm[RegF].Q[0] := Xmm[EReg].Q[0]
            Else Xmm[RegF].Q[0] := Xmm[EReg].Q[1];                    { MOVHLPS }
          End
          Else
          Begin
            Xmm[RegF].Q[0] := RdQ(EAddr);
            If PfxRep = $F2 Then Xmm[RegF].Q[1] := Xmm[RegF].Q[0];
          End;
    $13 : If Not EIsReg Then WrQ(EAddr, Xmm[RegF].Q[0]);
    $16 : If EIsReg Then Xmm[RegF].Q[1] := Xmm[EReg].Q[0]             { MOVLHPS }
          Else Xmm[RegF].Q[1] := RdQ(EAddr);
    $17 : If Not EIsReg Then WrQ(EAddr, Xmm[RegF].Q[1]);
    $28 : Begin
            LoadXE(16);
            Xmm[RegF] := XT;
          End;
    $29 : If EIsReg Then Xmm[EReg] := Xmm[RegF]
          Else CopyOut(EAddr, TAdr(@Xmm[RegF]), 16);
  End;
End;

{ 0F 14 / 15 : UNPCKLPS/PD, UNPCKHPS/PD }
Procedure OpUnpck;
Var D : TXmm;
Begin
  DecodeM(0);
  LoadXE(16);
  D := Xmm[RegF];
  If Pfx66 Then
  Begin
    If Op2 = $14 Then
    Begin
      Xmm[RegF].Q[1] := XT.Q[0];
    End
    Else
    Begin
      Xmm[RegF].Q[0] := D.Q[1]; Xmm[RegF].Q[1] := XT.Q[1];
    End;
  End
  Else If Op2 = $14 Then
  Begin
    Xmm[RegF].D[0] := D.D[0]; Xmm[RegF].D[1] := XT.D[0];
    Xmm[RegF].D[2] := D.D[1]; Xmm[RegF].D[3] := XT.D[1];
  End
  Else
  Begin
    Xmm[RegF].D[0] := D.D[2]; Xmm[RegF].D[1] := XT.D[2];
    Xmm[RegF].D[2] := D.D[3]; Xmm[RegF].D[3] := XT.D[3];
  End;
End;

{ 0F 2A : CVTSI2SS / CVTSI2SD }
Procedure OpCvtsi2;
Var V : Int64; E : Extended;
Begin
  DecodeM(0);
  If RexW Then V := GetE(8) Else V := SX(GetE(4), 4);
  E := I64ToExt(V);
  If PfxRep = $F2 Then Xmm[RegF].F[0] := E
  Else If PfxRep = $F3 Then Xmm[RegF].S[0] := E
  Else BadOp;
End;

{ 0F 2C / 2D : CVTTSS2SI CVTTSD2SI CVTSS2SI CVTSD2SI }
Procedure OpCvt2si;
Var E : Extended; S : LongInt; V : Int64;
Begin
  DecodeM(0);
  If RexW Then S := 8 Else S := 4;
  If PfxRep = $F2 Then
  Begin
    If EIsReg Then XT.Q[0] := Xmm[EReg].Q[0] Else XT.Q[0] := RdQ(EAddr);
    If DblNaN(XT.F[0]) Then V := Int64(1) Shl 63
    Else
    Begin
      E := XT.F[0];
      V := FltToInt(E, S, Op2 = $2C);
    End;
  End
  Else If PfxRep = $F3 Then
  Begin
    If EIsReg Then XT.D[0] := Xmm[EReg].D[0] Else XT.D[0] := RdD(EAddr);
    If SglNaN(XT.S[0]) Then V := Int64(1) Shl 63
    Else
    Begin
      E := XT.S[0];
      V := FltToInt(E, S, Op2 = $2C);
    End;
  End
  Else
  Begin
    BadOp;
    V := 0;
  End;
  If (S = 4) And (V = Int64(1) Shl 63) Then V := LongInt($80000000);
  SetR(RegF, S, V);
End;

{ 0F 2E / 2F : UCOMISS UCOMISD COMISS COMISD }
Procedure OpComis;
Var A, B : Double; Un : Boolean; F : LongInt;
Begin
  DecodeM(0);
  If Pfx66 Then
  Begin
    If EIsReg Then XT.Q[0] := Xmm[EReg].Q[0] Else XT.Q[0] := RdQ(EAddr);
    A := Xmm[RegF].F[0]; B := XT.F[0];
    Un := DblNaN(Xmm[RegF].F[0]) Or DblNaN(XT.F[0]);
  End
  Else
  Begin
    If EIsReg Then XT.D[0] := Xmm[EReg].D[0] Else XT.D[0] := RdD(EAddr);
    A := Xmm[RegF].S[0]; B := XT.S[0];
    Un := SglNaN(Xmm[RegF].S[0]) Or SglNaN(XT.S[0]);
  End;
  MatFlags;
  F := RFl And Not F_ARITH;
  If Un Then F := F Or F_ZF Or F_PF Or F_CF
  Else If A < B Then F := F Or F_CF
  Else If A = B Then F := F Or F_ZF;
  RFl := F;
End;

{ 0F 50 : MOVMSKPS / MOVMSKPD }
Procedure OpMovmsk;
Var R : LongInt;
Begin
  DecodeM(0);
  If Pfx66 Then
    R := LongInt((Xmm[EReg].D[1] Shr 31) Or ((Xmm[EReg].D[3] Shr 31) Shl 1))
  Else
    R := LongInt((Xmm[EReg].D[0] Shr 31) Or ((Xmm[EReg].D[1] Shr 31) Shl 1) Or
         ((Xmm[EReg].D[2] Shr 31) Shl 2) Or ((Xmm[EReg].D[3] Shr 31) Shl 3));
  SetR(RegF, 4, R);
End;

{ calcul sur deux doubles }
Function DOp(K : LongInt; A, B : Double) : Double;
Var R : Double;
Begin
  Case K Of
    $58 : R := A + B;
    $59 : R := A * B;
    $5C : R := A - B;
    $5E : Begin
            If (B = 0) And Not DblNaN(A) And Not DblNaN(B) Then
              If (Mxcsr And $200) = 0 Then
              Begin
                If A = 0 Then Mxcsr := Mxcsr Or 1 Else Mxcsr := Mxcsr Or 4;
                If A = 0 Then FpeError(7) Else FpeError(3);
                DOp := 0;
                Exit;
              End;
            R := A / B;
          End;
    $5D : If DblNaN(A) Or DblNaN(B) Then R := B Else If A < B Then R := A Else R := B;
    $5F : If DblNaN(A) Or DblNaN(B) Then R := B Else If A > B Then R := A Else R := B;
    $51 : Begin
            FA80 := B; HostX87(9); R := FA80;
          End;
  Else
    R := 0;
  End;
  DOp := R;
End;

Function SOp(K : LongInt; A, B : Single) : Single;
Var R : Single;
Begin
  Case K Of
    $58 : R := A + B;
    $59 : R := A * B;
    $5C : R := A - B;
    $5E : Begin
            If (B = 0) And ((Mxcsr And $200) = 0) And Not SglNaN(A) Then
            Begin
              If A = 0 Then Mxcsr := Mxcsr Or 1 Else Mxcsr := Mxcsr Or 4;
                If A = 0 Then FpeError(7) Else FpeError(3);
              SOp := 0;
              Exit;
            End;
            R := A / B;
          End;
    $5D : If SglNaN(A) Or SglNaN(B) Then R := B Else If A < B Then R := A Else R := B;
    $5F : If SglNaN(A) Or SglNaN(B) Then R := B Else If A > B Then R := A Else R := B;
    $51 : Begin
            FA80 := B; HostX87(9); R := FA80;
          End;
  Else
    R := 0;
  End;
  SOp := R;
End;

{ 0F 51 58 59 5C 5D 5E 5F : SQRT ADD MUL SUB MIN DIV MAX }
Procedure OpFArith;
Var K : LongInt;
Begin
  DecodeM(0);
  If PfxRep = $F2 Then
  Begin
    If EIsReg Then XT.Q[0] := Xmm[EReg].Q[0] Else XT.Q[0] := RdQ(EAddr);
    Xmm[RegF].F[0] := DOp(Op2, Xmm[RegF].F[0], XT.F[0]);
  End
  Else If PfxRep = $F3 Then
  Begin
    If EIsReg Then XT.D[0] := Xmm[EReg].D[0] Else XT.D[0] := RdD(EAddr);
    Xmm[RegF].S[0] := SOp(Op2, Xmm[RegF].S[0], XT.S[0]);
  End
  Else If Pfx66 Then
  Begin
    LoadXE(16);
    For K := 0 To 1 Do Xmm[RegF].F[K] := DOp(Op2, Xmm[RegF].F[K], XT.F[K]);
  End
  Else
  Begin
    LoadXE(16);
    For K := 0 To 3 Do Xmm[RegF].S[K] := SOp(Op2, Xmm[RegF].S[K], XT.S[K]);
  End;
End;

{ 0F 54-57 : ANDPS ANDNPS ORPS XORPS (et PD) }
Procedure OpFLogic;
Begin
  DecodeM(0);
  LoadXE(16);
  Case Op2 Of
    $54 : Begin
            Xmm[RegF].Q[0] := Xmm[RegF].Q[0] And XT.Q[0];
            Xmm[RegF].Q[1] := Xmm[RegF].Q[1] And XT.Q[1];
          End;
    $55 : Begin
            Xmm[RegF].Q[0] := (Not Xmm[RegF].Q[0]) And XT.Q[0];
            Xmm[RegF].Q[1] := (Not Xmm[RegF].Q[1]) And XT.Q[1];
          End;
    $56 : Begin
            Xmm[RegF].Q[0] := Xmm[RegF].Q[0] Or XT.Q[0];
            Xmm[RegF].Q[1] := Xmm[RegF].Q[1] Or XT.Q[1];
          End;
  Else
    Begin
      Xmm[RegF].Q[0] := Xmm[RegF].Q[0] Xor XT.Q[0];
      Xmm[RegF].Q[1] := Xmm[RegF].Q[1] Xor XT.Q[1];
    End;
  End;
End;

{ 0F 5A : CVTSS2SD CVTSD2SS CVTPS2PD CVTPD2PS ; 0F 5B : CVTDQ2PS CVTPS2DQ CVTTPS2DQ }
Procedure OpCvtF;
Var K : LongInt; D : Double; S : Single;
Begin
  DecodeM(0);
  If Op2 = $5A Then
  Begin
    If PfxRep = $F3 Then
    Begin
      If EIsReg Then XT.D[0] := Xmm[EReg].D[0] Else XT.D[0] := RdD(EAddr);
      D := XT.S[0];
      Xmm[RegF].F[0] := D;
    End
    Else If PfxRep = $F2 Then
    Begin
      If EIsReg Then XT.Q[0] := Xmm[EReg].Q[0] Else XT.Q[0] := RdQ(EAddr);
      S := XT.F[0];
      Xmm[RegF].S[0] := S;
    End
    Else If Pfx66 Then
    Begin
      LoadXE(16);
      Xmm[RegF].S[0] := XT.F[0]; Xmm[RegF].S[1] := XT.F[1];
      Xmm[RegF].Q[1] := 0;
    End
    Else
    Begin
      LoadXE(8);
      Xmm[RegF].F[0] := XT.S[0]; Xmm[RegF].F[1] := XT.S[1];
    End;
  End
  Else
  Begin
    LoadXE(16);
    If (PfxRep = 0) And Not Pfx66 Then
      For K := 0 To 3 Do Xmm[RegF].S[K] := LongInt(XT.D[K])
    Else
      For K := 0 To 3 Do
        Xmm[RegF].D[K] := LongWord(FltToInt(XT.S[K], 4, PfxRep = $F3));
  End;
End;

{ 0F E6 : CVTDQ2PD (F3), CVTTPD2DQ (66), CVTPD2DQ (F2) }
Procedure OpCvtE6;
Begin
  DecodeM(0);
  LoadXE(16);
  If PfxRep = $F3 Then
  Begin
    Xmm[RegF].F[0] := LongInt(XT.D[0]); Xmm[RegF].F[1] := LongInt(XT.D[1]);
  End
  Else
  Begin
    Xmm[RegF].D[0] := LongWord(FltToInt(XT.F[0], 4, Pfx66));
    Xmm[RegF].D[1] := LongWord(FltToInt(XT.F[1], 4, Pfx66));
    Xmm[RegF].Q[1] := 0;
  End;
End;

{ 0F C2 : CMPPS CMPPD CMPSS CMPSD }
Function FCmp(P : LongInt; A, B : Double; Un : Boolean) : Boolean;
Begin
  Case P And 7 Of
    0 : FCmp := (Not Un) And (A = B);
    1 : FCmp := (Not Un) And (A < B);
    2 : FCmp := (Not Un) And (A <= B);
    3 : FCmp := Un;
    4 : FCmp := Un Or (A <> B);
    5 : FCmp := Un Or Not (A < B);
    6 : FCmp := Un Or Not (A <= B);
  Else
    FCmp := Not Un;
  End;
End;

Procedure OpCmpF;
Var P, K : LongInt;
Begin
  DecodeM(1);
  If EIsReg Or (PfxRep = 0) Then LoadXE(16);
  P := FB8;
  If PfxRep = $F2 Then
  Begin
    If Not EIsReg Then XT.Q[0] := RdQ(EAddr);
    If FCmp(P, Xmm[RegF].F[0], XT.F[0], DblNaN(Xmm[RegF].F[0]) Or DblNaN(XT.F[0])) Then
      Xmm[RegF].Q[0] := -1 Else Xmm[RegF].Q[0] := 0;
  End
  Else If PfxRep = $F3 Then
  Begin
    If Not EIsReg Then XT.D[0] := RdD(EAddr);
    If FCmp(P, Xmm[RegF].S[0], XT.S[0], SglNaN(Xmm[RegF].S[0]) Or SglNaN(XT.S[0])) Then
      Xmm[RegF].D[0] := $FFFFFFFF Else Xmm[RegF].D[0] := 0;
  End
  Else If Pfx66 Then
  Begin
    For K := 0 To 1 Do
      If FCmp(P, Xmm[RegF].F[K], XT.F[K], DblNaN(Xmm[RegF].F[K]) Or DblNaN(XT.F[K])) Then
        Xmm[RegF].Q[K] := -1 Else Xmm[RegF].Q[K] := 0;
  End
  Else
    For K := 0 To 3 Do
      If FCmp(P, Xmm[RegF].S[K], XT.S[K], SglNaN(Xmm[RegF].S[K]) Or SglNaN(XT.S[K])) Then
        Xmm[RegF].D[K] := $FFFFFFFF Else Xmm[RegF].D[K] := 0;
End;

{ 0F C6 : SHUFPS / SHUFPD }
Procedure OpShufF;
Var P : LongInt; D : TXmm;
Begin
  DecodeM(1);
  LoadXE(16);
  P := FB8;
  D := Xmm[RegF];
  If Pfx66 Then
  Begin
    Xmm[RegF].Q[0] := D.Q[P And 1];
    Xmm[RegF].Q[1] := XT.Q[(P Shr 1) And 1];
  End
  Else
  Begin
    Xmm[RegF].D[0] := D.D[P And 3];
    Xmm[RegF].D[1] := D.D[(P Shr 2) And 3];
    Xmm[RegF].D[2] := XT.D[(P Shr 4) And 3];
    Xmm[RegF].D[3] := XT.D[(P Shr 6) And 3];
  End;
End;

{ 0F 6E / 7E : MOVD / MOVQ ; F3 0F 7E MOVQ ; 66 0F D6 MOVQ }
Procedure OpMovd;
Begin
  DecodeM(0);
  If Not Pfx66 And (PfxRep = 0) Then BadOp;
  If Op2 = $6E Then
  Begin
    If RexW Then Xmm[RegF].Q[0] := GetE(8) Else Xmm[RegF].Q[0] := GetE(4);
    Xmm[RegF].Q[1] := 0;
  End
  Else If (Op2 = $7E) And (PfxRep = $F3) Then
  Begin
    If EIsReg Then Xmm[RegF].Q[0] := Xmm[EReg].Q[0] Else Xmm[RegF].Q[0] := RdQ(EAddr);
    Xmm[RegF].Q[1] := 0;
  End
  Else If Op2 = $7E Then
  Begin
    If RexW Then SetE(8, Xmm[RegF].Q[0]) Else SetE(4, Xmm[RegF].D[0]);
  End
  Else
  Begin  { D6 }
    If EIsReg Then
    Begin
      Xmm[EReg].Q[0] := Xmm[RegF].Q[0]; Xmm[EReg].Q[1] := 0;
    End
    Else WrQ(EAddr, Xmm[RegF].Q[0]);
  End;
End;

{ 0F 6F / 7F : MOVDQA MOVDQU ; 0F E7 MOVNTDQ ; 0F 2B MOVNTPS }
Procedure OpMovdq;
Begin
  DecodeM(0);
  If (Op2 = $6F) Then
  Begin
    If Not Pfx66 And (PfxRep <> $F3) Then BadOp;
    LoadXE(16);
    Xmm[RegF] := XT;
  End
  Else If EIsReg Then Xmm[EReg] := Xmm[RegF]
  Else CopyOut(EAddr, TAdr(@Xmm[RegF]), 16);
End;

{ 0F 70 : PSHUFD (66), PSHUFLW (F2), PSHUFHW (F3) }
Procedure OpPshuf;
Var P : LongInt;
Begin
  DecodeM(1);
  LoadXE(16);
  P := FB8;
  If PfxRep = $F2 Then
  Begin
    Xmm[RegF] := XT;
    Xmm[RegF].W[0] := XT.W[P And 3]; Xmm[RegF].W[1] := XT.W[(P Shr 2) And 3];
    Xmm[RegF].W[2] := XT.W[(P Shr 4) And 3]; Xmm[RegF].W[3] := XT.W[(P Shr 6) And 3];
  End
  Else If PfxRep = $F3 Then
  Begin
    Xmm[RegF] := XT;
    Xmm[RegF].W[4] := XT.W[4 + (P And 3)]; Xmm[RegF].W[5] := XT.W[4 + ((P Shr 2) And 3)];
    Xmm[RegF].W[6] := XT.W[4 + ((P Shr 4) And 3)]; Xmm[RegF].W[7] := XT.W[4 + ((P Shr 6) And 3)];
  End
  Else
  Begin
    If Not Pfx66 Then BadOp;
    Xmm[RegF].D[0] := XT.D[P And 3]; Xmm[RegF].D[1] := XT.D[(P Shr 2) And 3];
    Xmm[RegF].D[2] := XT.D[(P Shr 4) And 3]; Xmm[RegF].D[3] := XT.D[(P Shr 6) And 3];
  End;
End;

{ decalage d'un registre XMM : Sz 2, 4, 8 (elements) ou 16 (octets,
  PSRLDQ/PSLLDQ) ; K 0 logique a droite, 1 arithmetique, 2 a gauche }
Procedure XShift(R, K, Sz : LongInt; N : Int64);
Var J, V : LongInt; T : TXmm;
Begin
  Case Sz Of
    2 : For J := 0 To 7 Do
          If (K <> 1) And ((N > 15) Or (N < 0)) Then Xmm[R].W[J] := 0
          Else If K = 0 Then Xmm[R].W[J] := Xmm[R].W[J] Shr N
          Else If K = 2 Then Xmm[R].W[J] := Word(Xmm[R].W[J] Shl N)
          Else
          Begin
            If (N > 15) Or (N < 0) Then N := 15;
            V := SmallInt(Xmm[R].W[J]);
            If V < 0 Then V := Not ((Not V) Shr N) Else V := V Shr N;
            Xmm[R].W[J] := Word(V);
          End;
    4 : For J := 0 To 3 Do
          If (K <> 1) And ((N > 31) Or (N < 0)) Then Xmm[R].D[J] := 0
          Else If K = 0 Then Xmm[R].D[J] := Xmm[R].D[J] Shr N
          Else If K = 2 Then Xmm[R].D[J] := Xmm[R].D[J] Shl N
          Else
          Begin
            If (N > 31) Or (N < 0) Then N := 31;
            If LongInt(Xmm[R].D[J]) < 0 Then Xmm[R].D[J] := Not ((Not Xmm[R].D[J]) Shr N)
            Else Xmm[R].D[J] := Xmm[R].D[J] Shr N;
          End;
    8 : For J := 0 To 1 Do
          If (N > 63) Or (N < 0) Then Xmm[R].Q[J] := 0
          Else If K = 0 Then Xmm[R].Q[J] := Xmm[R].Q[J] Shr N
          Else Xmm[R].Q[J] := Xmm[R].Q[J] Shl N;
  Else
    Begin
      T := Xmm[R];
      If N > 16 Then N := 16;
      For J := 0 To 15 Do
        If K = 0 Then
        Begin
          If J + N <= 15 Then Xmm[R].B[J] := T.B[J + N] Else Xmm[R].B[J] := 0;
        End
        Else
        Begin
          If J - N >= 0 Then Xmm[R].B[J] := T.B[J - N] Else Xmm[R].B[J] := 0;
        End;
    End;
  End;
End;

{ 0F 71 72 73 : decalages par un immediat }
Procedure OpPshiftI;
Var K, N : LongInt;
Begin
  DecodeM(1);
  N := FB8;
  If Not Pfx66 Then BadOp;
  K := RegF And 7;
  Case Op2 Of
    $71 : Case K Of
            2 : XShift(EReg, 0, 2, N);
            4 : XShift(EReg, 1, 2, N);
            6 : XShift(EReg, 2, 2, N);
          Else BadOp; End;
    $72 : Case K Of
            2 : XShift(EReg, 0, 4, N);
            4 : XShift(EReg, 1, 4, N);
            6 : XShift(EReg, 2, 4, N);
          Else BadOp; End;
  Else
    Case K Of
      2 : XShift(EReg, 0, 8, N);
      3 : XShift(EReg, 0, 16, N);
      6 : XShift(EReg, 2, 8, N);
      7 : XShift(EReg, 2, 16, N);
    Else BadOp; End;
  End;
End;

{ 0F D7 : PMOVMSKB }
Procedure OpPmovmskb;
Var J, R : LongInt;
Begin
  DecodeM(0);
  R := 0;
  For J := 15 DownTo 0 Do R := (R Shl 1) Or (Xmm[EReg].B[J] Shr 7);
  SetR(RegF, 4, R);
End;

Function SatB(V : LongInt; Signed : Boolean) : LongInt;
Begin
  If Signed Then
  Begin
    If V > 127 Then V := 127 Else If V < -128 Then V := -128;
  End
  Else If V > 255 Then V := 255 Else If V < 0 Then V := 0;
  SatB := V And 255;
End;

Function SatW(V : LongInt; Signed : Boolean) : LongInt;
Begin
  If Signed Then
  Begin
    If V > 32767 Then V := 32767 Else If V < -32768 Then V := -32768;
  End
  Else If V > 65535 Then V := 65535 Else If V < 0 Then V := 0;
  SatW := V And $FFFF;
End;

{ operations entieres sur XMM (66 0F 60-6D, 74-76, D1-FE) }
Procedure OpPInt;
Var J : LongInt; D : TXmm; Hi, Lo : Int64;
Begin
  DecodeM(0);
  If Not Pfx66 Then BadOp;
  LoadXE(16);
  D := Xmm[RegF];
  Case Op2 Of
    $60 : For J := 0 To 7 Do
          Begin
            Xmm[RegF].B[J * 2] := D.B[J]; Xmm[RegF].B[J * 2 + 1] := XT.B[J];
          End;
    $61 : For J := 0 To 3 Do
          Begin
            Xmm[RegF].W[J * 2] := D.W[J]; Xmm[RegF].W[J * 2 + 1] := XT.W[J];
          End;
    $62 : Begin
            Xmm[RegF].D[0] := D.D[0]; Xmm[RegF].D[1] := XT.D[0];
            Xmm[RegF].D[2] := D.D[1]; Xmm[RegF].D[3] := XT.D[1];
          End;
    $63 : For J := 0 To 7 Do
          Begin
            Xmm[RegF].B[J] := SatB(SmallInt(D.W[J]), True);
            Xmm[RegF].B[J + 8] := SatB(SmallInt(XT.W[J]), True);
          End;
    $64 : For J := 0 To 15 Do
            If ShortInt(D.B[J]) > ShortInt(XT.B[J]) Then Xmm[RegF].B[J] := 255 Else Xmm[RegF].B[J] := 0;
    $65 : For J := 0 To 7 Do
            If SmallInt(D.W[J]) > SmallInt(XT.W[J]) Then Xmm[RegF].W[J] := $FFFF Else Xmm[RegF].W[J] := 0;
    $66 : For J := 0 To 3 Do
            If LongInt(D.D[J]) > LongInt(XT.D[J]) Then Xmm[RegF].D[J] := $FFFFFFFF Else Xmm[RegF].D[J] := 0;
    $67 : For J := 0 To 7 Do
          Begin
            Xmm[RegF].B[J] := SatB(SmallInt(D.W[J]), False);
            Xmm[RegF].B[J + 8] := SatB(SmallInt(XT.W[J]), False);
          End;
    $68 : For J := 0 To 7 Do
          Begin
            Xmm[RegF].B[J * 2] := D.B[J + 8]; Xmm[RegF].B[J * 2 + 1] := XT.B[J + 8];
          End;
    $69 : For J := 0 To 3 Do
          Begin
            Xmm[RegF].W[J * 2] := D.W[J + 4]; Xmm[RegF].W[J * 2 + 1] := XT.W[J + 4];
          End;
    $6A : Begin
            Xmm[RegF].D[0] := D.D[2]; Xmm[RegF].D[1] := XT.D[2];
            Xmm[RegF].D[2] := D.D[3]; Xmm[RegF].D[3] := XT.D[3];
          End;
    $6B : For J := 0 To 3 Do
          Begin
            Xmm[RegF].W[J] := SatW(LongInt(D.D[J]), True);
            Xmm[RegF].W[J + 4] := SatW(LongInt(XT.D[J]), True);
          End;
    $6C : Xmm[RegF].Q[1] := XT.Q[0];
    $6D : Begin
            Xmm[RegF].Q[0] := D.Q[1]; Xmm[RegF].Q[1] := XT.Q[1];
          End;
    $74 : For J := 0 To 15 Do
            If D.B[J] = XT.B[J] Then Xmm[RegF].B[J] := 255 Else Xmm[RegF].B[J] := 0;
    $75 : For J := 0 To 7 Do
            If D.W[J] = XT.W[J] Then Xmm[RegF].W[J] := $FFFF Else Xmm[RegF].W[J] := 0;
    $76 : For J := 0 To 3 Do
            If D.D[J] = XT.D[J] Then Xmm[RegF].D[J] := $FFFFFFFF Else Xmm[RegF].D[J] := 0;
    $D1 : XShift(RegF, 0, 2, XT.Q[0]);
    $D2 : XShift(RegF, 0, 4, XT.Q[0]);
    $D3 : XShift(RegF, 0, 8, XT.Q[0]);
    $D4 : For J := 0 To 1 Do Xmm[RegF].Q[J] := D.Q[J] + XT.Q[J];
    $D5 : For J := 0 To 7 Do Xmm[RegF].W[J] := Word(LongInt(SmallInt(D.W[J])) * SmallInt(XT.W[J]));
    $D8 : For J := 0 To 15 Do Xmm[RegF].B[J] := SatB(LongInt(D.B[J]) - XT.B[J], False);
    $D9 : For J := 0 To 7 Do Xmm[RegF].W[J] := SatW(LongInt(D.W[J]) - XT.W[J], False);
    $DA : For J := 0 To 15 Do If XT.B[J] < D.B[J] Then Xmm[RegF].B[J] := XT.B[J];
    $DB : For J := 0 To 1 Do Xmm[RegF].Q[J] := D.Q[J] And XT.Q[J];
    $DC : For J := 0 To 15 Do Xmm[RegF].B[J] := SatB(LongInt(D.B[J]) + XT.B[J], False);
    $DD : For J := 0 To 7 Do Xmm[RegF].W[J] := SatW(LongInt(D.W[J]) + XT.W[J], False);
    $DE : For J := 0 To 15 Do If XT.B[J] > D.B[J] Then Xmm[RegF].B[J] := XT.B[J];
    $DF : For J := 0 To 1 Do Xmm[RegF].Q[J] := (Not D.Q[J]) And XT.Q[J];
    $E0 : For J := 0 To 15 Do Xmm[RegF].B[J] := (LongInt(D.B[J]) + XT.B[J] + 1) Shr 1;
    $E1 : XShift(RegF, 1, 2, XT.Q[0]);
    $E2 : XShift(RegF, 1, 4, XT.Q[0]);
    $E3 : For J := 0 To 7 Do Xmm[RegF].W[J] := (LongInt(D.W[J]) + XT.W[J] + 1) Shr 1;
    $E4 : For J := 0 To 7 Do Xmm[RegF].W[J] := Word((LongInt(D.W[J]) * XT.W[J]) Shr 16);
    $E5 : For J := 0 To 7 Do Xmm[RegF].W[J] := Word((LongInt(SmallInt(D.W[J])) * SmallInt(XT.W[J])) Shr 16);
    $E8 : For J := 0 To 15 Do Xmm[RegF].B[J] := SatB(LongInt(ShortInt(D.B[J])) - ShortInt(XT.B[J]), True);
    $E9 : For J := 0 To 7 Do Xmm[RegF].W[J] := SatW(LongInt(SmallInt(D.W[J])) - SmallInt(XT.W[J]), True);
    $EA : For J := 0 To 7 Do If SmallInt(XT.W[J]) < SmallInt(D.W[J]) Then Xmm[RegF].W[J] := XT.W[J];
    $EB : For J := 0 To 1 Do Xmm[RegF].Q[J] := D.Q[J] Or XT.Q[J];
    $EC : For J := 0 To 15 Do Xmm[RegF].B[J] := SatB(LongInt(ShortInt(D.B[J])) + ShortInt(XT.B[J]), True);
    $ED : For J := 0 To 7 Do Xmm[RegF].W[J] := SatW(LongInt(SmallInt(D.W[J])) + SmallInt(XT.W[J]), True);
    $EE : For J := 0 To 7 Do If SmallInt(XT.W[J]) > SmallInt(D.W[J]) Then Xmm[RegF].W[J] := XT.W[J];
    $EF : For J := 0 To 1 Do Xmm[RegF].Q[J] := D.Q[J] Xor XT.Q[J];
    $F1 : XShift(RegF, 2, 2, XT.Q[0]);
    $F2 : XShift(RegF, 2, 4, XT.Q[0]);
    $F3 : XShift(RegF, 2, 8, XT.Q[0]);
    $F4 : For J := 0 To 1 Do
          Begin
            UMul128(D.D[J * 2], XT.D[J * 2], Hi, Lo);
            Xmm[RegF].Q[J] := Lo;
          End;
    $F5 : For J := 0 To 3 Do
            Xmm[RegF].D[J] := LongWord(LongInt(SmallInt(D.W[J * 2])) * SmallInt(XT.W[J * 2]) +
                                       LongInt(SmallInt(D.W[J * 2 + 1])) * SmallInt(XT.W[J * 2 + 1]));
    $F6 : Begin
            Lo := 0; Hi := 0;
            For J := 0 To 7 Do Lo := Lo + Abs(LongInt(D.B[J]) - XT.B[J]);
            For J := 8 To 15 Do Hi := Hi + Abs(LongInt(D.B[J]) - XT.B[J]);
            Xmm[RegF].Q[0] := Lo; Xmm[RegF].Q[1] := Hi;
          End;
    $F8 : For J := 0 To 15 Do Xmm[RegF].B[J] := Byte(D.B[J] - XT.B[J]);
    $F9 : For J := 0 To 7 Do Xmm[RegF].W[J] := Word(D.W[J] - XT.W[J]);
    $FA : For J := 0 To 3 Do Xmm[RegF].D[J] := D.D[J] - XT.D[J];
    $FB : For J := 0 To 1 Do Xmm[RegF].Q[J] := D.Q[J] - XT.Q[J];
    $FC : For J := 0 To 15 Do Xmm[RegF].B[J] := Byte(D.B[J] + XT.B[J]);
    $FD : For J := 0 To 7 Do Xmm[RegF].W[J] := Word(D.W[J] + XT.W[J]);
    $FE : For J := 0 To 3 Do Xmm[RegF].D[J] := D.D[J] + XT.D[J];
  Else
    BadOp;
  End;
End;

{ 0F AE : FXSAVE FXRSTOR LDMXCSR STMXCSR LFENCE MFENCE SFENCE }
Procedure FxSave(A : LongWord); Forward;
Procedure FxRstor(A : LongWord); Forward;

Procedure OpGrp15;
Begin
  DecodeM(0);
  If EIsReg Then Exit;   { barrieres }
  Case RegF And 7 Of
    0 : FxSave(EAddr);
    1 : FxRstor(EAddr);
    2 : Mxcsr := RdD(EAddr) And $FFFF;
    3 : WrD(EAddr, Mxcsr);
    7 : ;                { CLFLUSH }
  Else
    BadOp;
  End;
End;

{ ==================================================================== }
{ Processeur : FPU x87                                                  }
{ ==================================================================== }

Function ExtNaN(Var E : Extended) : Boolean;
Var P : TAdr;
Begin
  P := TAdr(@E);
  ExtNaN := ((PW(P + 8)^ And $7FFF) = $7FFF) And ((PQ(P)^ Shl 1) <> 0);
End;

Function ExtNeg(Var E : Extended) : Boolean;
Begin
  ExtNeg := (PW(TAdr(@E) + 8)^ And $8000) <> 0;
End;

Function StI(I : LongInt) : LongInt;
Begin
  StI := (FTop + I) And 7;
End;

Procedure FPush(E : Extended);
Begin
  FTop := (FTop - 1) And 7;
  If FTag[FTop] <> 0 Then FSw := FSw Or $0241;   { debordement de pile : C1, SF, IE }
  FSt[FTop] := E;
  FTag[FTop] := 1;
End;

Procedure FPop;
Begin
  FTag[FTop] := 0;
  FTop := (FTop + 1) And 7;
End;

Function GetFSw : LongInt;
Begin
  GetFSw := (FSw And $C7FF) Or (FTop Shl 11);
End;

Procedure SetCC(C0, C2, C3 : Boolean);
Begin
  FSw := FSw And Not $4500;
  If C0 Then FSw := FSw Or $0100;
  If C2 Then FSw := FSw Or $0400;
  If C3 Then FSw := FSw Or $4000;
End;

{ mot de controle de l'invite -> x87 de l'hote (arrondi et precision ;
  exceptions toujours masquees) }
Procedure ApplyFCw;
Begin
  FCW80 := (FCw And $0F00) Or $3F;
  HostX87(18);
End;

{ comparaison de ST0 et E ; Mode 0 : C0 C2 C3, 1 : ZF PF CF }
Procedure FCompare(A, B : Extended; Mode : LongInt);
Var Un, Lt, Eq : Boolean; F : LongInt;
Begin
  Un := ExtNaN(A) Or ExtNaN(B);
  Lt := False; Eq := False;
  If Not Un Then
  Begin
    Lt := A < B;
    Eq := A = B;
  End;
  If Mode = 0 Then SetCC(Un Or Lt, Un, Un Or Eq)
  Else
  Begin
    MatFlags;
    F := RFl And Not F_ARITH;
    If Un Then F := F Or F_ZF Or F_PF Or F_CF
    Else If Lt Then F := F Or F_CF
    Else If Eq Then F := F Or F_ZF;
    RFl := F;
  End;
End;

{ operation K (0 ADD, 1 MUL, 4 SUB, 5 SUBR, 6 DIV, 7 DIVR) : A op B }
Function FArith(K : LongInt; A, B : Extended) : Extended;
Var R : Extended;
Begin
  Case K Of
    0 : R := A + B;
    1 : R := A * B;
    4 : R := A - B;
    5 : R := B - A;
    6, 7 :
      Begin
        If K = 7 Then
        Begin
          R := A; A := B; B := R;
        End;
        If (B = 0) And Not ExtNaN(A) And Not ExtNaN(B) Then
        Begin
          If (FCw And 4) = 0 Then
          Begin
            If A = 0 Then FSw := FSw Or $81 Else FSw := FSw Or $84;
            If A = 0 Then FpeError(7) Else FpeError(3);
            FArith := A;
            Exit;
          End;
          FSw := FSw Or 4;
        End;
        FA80 := A; FB80 := B; FCW80 := (FCw And $0F00) Or $3F;
        HostX87(17);
        R := FA80;
      End;
  Else
    R := A;
  End;
  FArith := R;
End;

{ classement de FXAM }
Procedure FExam;
Var E : Extended; Ex : LongInt; M : Int64; Neg : Boolean;
Begin
  E := FSt[FTop];
  Ex := PW(TAdr(@E) + 8)^ And $7FFF;
  M := PQ(TAdr(@E))^;
  Neg := ExtNeg(E);
  FSw := FSw And Not $4700;
  If Neg Then FSw := FSw Or $0200;
  If FTag[FTop] = 0 Then FSw := FSw Or $4100           { vide }
  Else If Ex = $7FFF Then
  Begin
    If (M Shl 1) = 0 Then FSw := FSw Or $0500           { infini }
    Else FSw := FSw Or $0100;                           { NaN }
  End
  Else If (Ex = 0) And (M = 0) Then FSw := FSw Or $4000  { zero }
  Else If Ex = 0 Then FSw := FSw Or $4400               { denormal }
  Else FSw := FSw Or $0400;                             { normal }
End;

Procedure FLoadEnv(A : LongWord; Is64 : Boolean);
Var K, T : LongInt;
Begin
  FCw := RdW(A); FSw := RdW(A + 4);
  FTop := (FSw Shr 11) And 7;
  T := RdW(A + 8);
  For K := 0 To 7 Do
    If ((T Shr (K * 2)) And 3) = 3 Then FTag[K] := 0 Else FTag[K] := 1;
  ApplyFCw;
End;

Procedure FStoreEnv(A : LongWord);
Var K, T : LongInt;
Begin
  T := 0;
  For K := 7 DownTo 0 Do
  Begin
    T := T Shl 2;
    If FTag[K] = 0 Then T := T Or 3;
  End;
  FillGuest(A, 0, 28);
  WrW(A, FCw); WrW(A + 4, GetFSw); WrW(A + 8, T);
End;

Procedure FInit;
Var K : LongInt;
Begin
  FCw := $037F; FSw := 0; FTop := 0;
  For K := 0 To 7 Do FTag[K] := 0;
  ApplyFCw;
End;

{ FXSAVE / FXRSTOR (512 octets) }
Procedure FxSave(A : LongWord);
Var K, T : LongInt;
Begin
  FillGuest(A, 0, 512);
  T := 0;
  For K := 0 To 7 Do If FTag[K] <> 0 Then T := T Or (1 Shl K);
  WrW(A, FCw); WrW(A + 2, GetFSw); WrB(A + 4, T);
  WrD(A + 24, Mxcsr); WrD(A + 28, $FFFF);
  For K := 0 To 7 Do CopyOut(A + 32 + LongWord(K * 16), TAdr(@FSt[StI(K)]), 10);
  For K := 0 To 15 Do CopyOut(A + 160 + LongWord(K * 16), TAdr(@Xmm[K]), 16);
End;

Procedure FxRstor(A : LongWord);
Var K, T : LongInt;
Begin
  FCw := RdW(A); FSw := RdW(A + 2); FTop := (FSw Shr 11) And 7;
  T := RdB(A + 4);
  For K := 0 To 7 Do If ((T Shr K) And 1) <> 0 Then FTag[K] := 1 Else FTag[K] := 0;
  Mxcsr := RdD(A + 24);
  For K := 0 To 7 Do CopyIn(TAdr(@FSt[StI(K)]), A + 32 + LongWord(K * 16), 10);
  For K := 0 To 15 Do CopyIn(TAdr(@Xmm[K]), A + 160 + LongWord(K * 16), 16);
  ApplyFCw;
End;

{ BCD compacte de 18 chiffres }
Function BcdLoad(A : LongWord) : Extended;
Var K : LongInt; V : Int64; B : LongInt; E : Extended;
Begin
  V := 0;
  For K := 8 DownTo 0 Do
  Begin
    B := RdB(A + LongWord(K));
    V := V * 100 + (B Shr 4) * 10 + (B And 15);
  End;
  E := I64ToExt(V);
  If (RdB(A + 9) And $80) <> 0 Then E := -E;
  BcdLoad := E;
End;

Procedure BcdStore(A : LongWord; E : Extended);
Var K : LongInt; V : Int64; Neg : Boolean;
Begin
  Neg := ExtNeg(E);
  V := ExtToI64(E, FCw);
  If V < 0 Then V := -V;
  For K := 0 To 8 Do
  Begin
    WrB(A + LongWord(K), ((V Mod 100) Div 10) Shl 4 Or (V Mod 10));
    V := V Div 100;
  End;
  If Neg Then WrB(A + 9, $80) Else WrB(A + 9, 0);
End;

Function FConst(K : LongInt) : Extended;
Begin
  { constantes du x87 de l'hote (FLDL2T, FLDL2E, FLDPI, FLDLG2, FLDLN2) }
  Case K Of
    1 : HostX87(20);
    2 : HostX87(21);
    3 : HostX87(24);
    4 : HostX87(22);
    5 : HostX87(23);
  End;
  FConst := FA80;
End;

Procedure X87Op;
Var M, Rg, I, K : LongInt; E, E2 : Extended; Sg : Single; Db : Double; Q : Int64;
    Cnd : Boolean;
Begin
  DecodeM(0);
  Rg := RegF And 7;
  I := RmF;
  If Not EIsReg Then
  Begin
    Case CurOp Of
      $D8, $DA, $DC, $DE :
        Begin
          Case CurOp Of
            $D8 : Begin PD(TAdr(@Sg))^ := RdD(EAddr); E := Sg; End;
            $DC : Begin PQ(TAdr(@Db))^ := RdQ(EAddr); E := Db; End;
            $DA : E := LongInt(RdD(EAddr));
          Else
            E := SmallInt(RdW(EAddr));
          End;
          If (Rg = 2) Or (Rg = 3) Then
          Begin
            FCompare(FSt[FTop], E, 0);
            If Rg = 3 Then FPop;
          End
          Else FSt[FTop] := FArith(Rg, FSt[FTop], E);
        End;
      $D9 : Case Rg Of
              0 : Begin PD(TAdr(@Sg))^ := RdD(EAddr); FPush(Sg); End;
              2, 3 : Begin
                       Sg := FSt[FTop]; WrD(EAddr, PD(TAdr(@Sg))^);
                       If Rg = 3 Then FPop;
                     End;
              4 : FLoadEnv(EAddr, Mode64);
              5 : Begin FCw := RdW(EAddr); ApplyFCw; End;
              6 : FStoreEnv(EAddr);
              7 : WrW(EAddr, FCw);
            Else BadOp; End;
      $DB : Case Rg Of
              0 : FPush(LongInt(RdD(EAddr)));
              1, 2, 3 :
                Begin
                  If Rg = 1 Then Q := ExtToI64(FSt[FTop], $0F3F) Else Q := ExtToI64(FSt[FTop], FCw);
                  If ExtNaN(FSt[FTop]) Or (Q <> SX(Q, 4)) Then Q := LongInt($80000000);
                  WrD(EAddr, LongWord(Q));
                  If Rg <> 2 Then FPop;
                End;
              5 : Begin CopyIn(TAdr(@E), EAddr, 10); FPush(E); End;
              7 : Begin E := FSt[FTop]; CopyOut(EAddr, TAdr(@E), 10); FPop; End;
            Else BadOp; End;
      $DD : Case Rg Of
              0 : Begin PQ(TAdr(@Db))^ := RdQ(EAddr); FPush(Db); End;
              1 : Begin
                    Q := ExtToI64(FSt[FTop], $0F3F);
                    WrQ(EAddr, Q); FPop;
                  End;
              2, 3 : Begin
                       Db := FSt[FTop]; WrQ(EAddr, PQ(TAdr(@Db))^);
                       If Rg = 3 Then FPop;
                     End;
              4 : Begin   { FRSTOR }
                    FLoadEnv(EAddr, Mode64);
                    For K := 0 To 7 Do CopyIn(TAdr(@FSt[StI(K)]), EAddr + 28 + LongWord(K * 10), 10);
                  End;
              6 : Begin   { FNSAVE }
                    FStoreEnv(EAddr);
                    For K := 0 To 7 Do CopyOut(EAddr + 28 + LongWord(K * 10), TAdr(@FSt[StI(K)]), 10);
                    FInit;
                  End;
              7 : WrW(EAddr, GetFSw);
            Else BadOp; End;
      $DF : Case Rg Of
              0 : FPush(SmallInt(RdW(EAddr)));
              1, 2, 3 :
                Begin
                  If Rg = 1 Then Q := ExtToI64(FSt[FTop], $0F3F) Else Q := ExtToI64(FSt[FTop], FCw);
                  If ExtNaN(FSt[FTop]) Or (Q <> SX(Q, 2)) Then Q := -32768;
                  WrW(EAddr, LongInt(Q) And $FFFF);
                  If Rg <> 2 Then FPop;
                End;
              4 : FPush(BcdLoad(EAddr));
              5 : FPush(I64ToExt(RdQ(EAddr)));
              6 : Begin BcdStore(EAddr, FSt[FTop]); FPop; End;
              7 : Begin WrQ(EAddr, ExtToI64(FSt[FTop], FCw)); FPop; End;
            End;
    End;
    Exit;
  End;
  { operandes registres }
  M := (CurOp Shl 8) Or (Rg Shl 3) Or I;
  Case CurOp Of
    $D8 : If (Rg = 2) Or (Rg = 3) Then
          Begin
            FCompare(FSt[FTop], FSt[StI(I)], 0);
            If Rg = 3 Then FPop;
          End
          Else FSt[FTop] := FArith(Rg, FSt[FTop], FSt[StI(I)]);
    $DC : If (Rg = 2) Or (Rg = 3) Then
          Begin
            FCompare(FSt[FTop], FSt[StI(I)], 0);
            If Rg = 3 Then FPop;
          End
          Else
          Begin
            { ST(i) <- ST(i) op ST0 ; DC E0 FSUBR, E8 FSUB, F0 FDIVR, F8 FDIV }
            K := Rg;
            Case Rg Of
              4 : K := 5;
              5 : K := 4;
              6 : K := 7;
              7 : K := 6;
            End;
            FSt[StI(I)] := FArith(K, FSt[StI(I)], FSt[FTop]);
          End;
    $DE : Begin
            If Rg = 3 Then
            Begin
              If I <> 1 Then BadOp;
              FCompare(FSt[FTop], FSt[StI(1)], 0);
              FPop; FPop;
            End
            Else If Rg = 2 Then
            Begin
              FCompare(FSt[FTop], FSt[StI(I)], 0);
              FPop;
            End
            Else
            Begin
              K := Rg;
              Case Rg Of
                4 : K := 5;
                5 : K := 4;
                6 : K := 7;
                7 : K := 6;
              End;
              FSt[StI(I)] := FArith(K, FSt[StI(I)], FSt[FTop]);
              FPop;
            End;
          End;
    $D9 : Case Rg Of
            0 : FPush(FSt[StI(I)]);
            1 : Begin
                  E := FSt[FTop]; FSt[FTop] := FSt[StI(I)]; FSt[StI(I)] := E;
                  K := FTag[FTop]; FTag[FTop] := FTag[StI(I)]; FTag[StI(I)] := K;
                End;
            2 : ;   { FNOP }
            3 : Begin FSt[StI(I)] := FSt[FTop]; FPop; End;
            4 : Case I Of
                  0 : FSt[FTop] := -FSt[FTop];
                  1 : If ExtNeg(FSt[FTop]) Then FSt[FTop] := -FSt[FTop];
                  4 : FCompare(FSt[FTop], 0.0, 0);
                  5 : FExam;
                Else BadOp; End;
            5 : Case I Of
                  0 : FPush(1.0);
                  1 : FPush(FConst(1));
                  2 : FPush(FConst(2));
                  3 : FPush(FConst(3));
                  4 : FPush(FConst(4));
                  5 : FPush(FConst(5));
                  6 : FPush(0.0);
                Else BadOp; End;
            6 : Case I Of
                  0 : Begin FA80 := FSt[FTop]; HostX87(1); FSt[FTop] := FA80; End;
                  1 : Begin
                        FA80 := FSt[FTop]; FB80 := FSt[StI(1)]; HostX87(2);
                        FPop; FSt[FTop] := FA80;
                      End;
                  2 : Begin
                        FA80 := FSt[FTop]; HostX87(4);
                        FSt[FTop] := FA80; FPush(FB80);
                        FSw := FSw And Not $0400;
                      End;
                  3 : Begin
                        FA80 := FSt[FTop]; FB80 := FSt[StI(1)]; HostX87(5);
                        FPop; FSt[FTop] := FA80;
                      End;
                  4 : Begin
                        FA80 := FSt[FTop]; HostX87(6);
                        FSt[FTop] := FA80; FPush(FB80);
                      End;
                  5 : Begin
                        FA80 := FSt[FTop]; FB80 := FSt[StI(1)]; HostX87(8);
                        FSt[FTop] := FA80;
                        FSw := (FSw And Not $4700) Or (FSW80 And $4700);
                      End;
                  6 : FTop := (FTop - 1) And 7;
                  7 : FTop := (FTop + 1) And 7;
                End;
            7 : Case I Of
                  0 : Begin
                        FA80 := FSt[FTop]; FB80 := FSt[StI(1)]; HostX87(7);
                        FSt[FTop] := FA80;
                        FSw := (FSw And Not $4700) Or (FSW80 And $4700);
                      End;
                  1 : Begin
                        FA80 := FSt[FTop]; FB80 := FSt[StI(1)]; HostX87(3);
                        FPop; FSt[FTop] := FA80;
                      End;
                  2 : Begin FA80 := FSt[FTop]; HostX87(9); FSt[FTop] := FA80; End;
                  3 : Begin
                        FA80 := FSt[FTop]; HostX87(10);
                        FSt[FTop] := FA80; FPush(FB80);
                        FSw := FSw And Not $0400;
                      End;
                  4 : Begin
                        FA80 := FSt[FTop]; FCW80 := (FCw And $0F00) Or $3F; HostX87(11);
                        FSt[FTop] := FA80;
                      End;
                  5 : Begin
                        FA80 := FSt[FTop]; FB80 := FSt[StI(1)]; HostX87(12);
                        FSt[FTop] := FA80;
                      End;
                  6 : Begin
                        FA80 := FSt[FTop]; HostX87(13); FSt[FTop] := FA80;
                        FSw := FSw And Not $0400;
                      End;
                  7 : Begin
                        FA80 := FSt[FTop]; HostX87(14); FSt[FTop] := FA80;
                        FSw := FSw And Not $0400;
                      End;
                End;
          End;
    $DA, $DB :
          Begin
            If (CurOp = $DA) And (Rg <= 3) Then
            Begin
              Case Rg Of
                0 : Cnd := GetCF;
                1 : Cnd := GetZF;
                2 : Cnd := GetCF Or GetZF;
              Else
                Cnd := GetPF;
              End;
              If Cnd Then FSt[FTop] := FSt[StI(I)];
            End
            Else If (CurOp = $DB) And (Rg <= 3) Then
            Begin
              Case Rg Of
                0 : Cnd := Not GetCF;
                1 : Cnd := Not GetZF;
                2 : Cnd := Not (GetCF Or GetZF);
              Else
                Cnd := Not GetPF;
              End;
              If Cnd Then FSt[FTop] := FSt[StI(I)];
            End
            Else If (CurOp = $DA) And (Rg = 5) And (I = 1) Then
            Begin
              FCompare(FSt[FTop], FSt[StI(1)], 0);
              FPop; FPop;
            End
            Else If (CurOp = $DB) And (Rg = 4) Then
            Begin
              If I = 2 Then FSw := FSw And $7F00       { FNCLEX }
              Else If I = 3 Then FInit                  { FNINIT }
              Else If I <> 4 Then BadOp;
            End
            Else If (CurOp = $DB) And ((Rg = 5) Or (Rg = 6)) Then
              FCompare(FSt[FTop], FSt[StI(I)], 1)
            Else BadOp;
          End;
    $DD : Case Rg Of
            0 : FTag[StI(I)] := 0;
            2 : FSt[StI(I)] := FSt[FTop];
            3 : Begin FSt[StI(I)] := FSt[FTop]; FPop; End;
            4 : FCompare(FSt[FTop], FSt[StI(I)], 0);
            5 : Begin FCompare(FSt[FTop], FSt[StI(I)], 0); FPop; End;
          Else BadOp; End;
    $DF : If (Rg = 4) And (I = 0) Then C.W[0] := GetFSw
          Else If (Rg = 5) Or (Rg = 6) Then
          Begin
            FCompare(FSt[FTop], FSt[StI(I)], 1);
            FPop;
          End
          Else BadOp;
  End;
  If M = 0 Then ;
  E2 := 0; If E2 = 0 Then ;
End;

{ ==================================================================== }
{ Appels systeme de Linux                                               }
{ ==================================================================== }

Var
  RndState : Int64;
  MemBuf : Array[0..4095] Of Byte;      { contenu de /proc/self/cmdline }
  MemLen : LongInt;
  StartTicks : LongInt;
  { fork/execve : un seul niveau de "vfork" emule (voir SysFork) }
  InChild : Boolean;
  ChildSaveC : TRegs;
  ChildSaveRip : LongWord;
  ChildSaveFds : TFdTab;
  ChildStatus, ChildPid : LongInt;
  ChildDone : Boolean;

Function Rnd64 : Int64;
Begin
  RndState := RndState Xor (RndState Shl 13);
  RndState := RndState Xor (RndState Shr 7);
  RndState := RndState Xor (RndState Shl 17);
  Rnd64 := RndState;
End;

{ chemin de Linux -> chemin d'OS2-Zero }
Function OsPath(S : String) : String;
Var K : LongInt;
Begin
  {$IFDEF HOSTFPC}
  OsPath := S;
  {$ELSE}
  If S = '/dev/null' Then
  Begin
    OsPath := 'NUL';
    Exit;
  End;
  If (S = '/dev/tty') Or (S = '/dev/console') Then
  Begin
    OsPath := 'CON';
    Exit;
  End;
  For K := 1 To Length(S) Do
    If S[K] = '/' Then S[K] := '\';
  { /C:/x/y (forme donnee par /proc/self/exe pour une autre unite) : C:\x\y }
  If (Length(S) >= 3) And (S[1] = '\') And (S[3] = ':') And (UpCase(S[2]) In ['A'..'Z']) Then
    Delete(S, 1, 1);
  { /x/y : unite courante ; //serveur : garde }
  If (Length(S) >= 1) And (S[1] = '\') And Not ((Length(S) >= 2) And (S[2] = '\')) Then
    S := CwdDrive + S;
  { C:\x\.\y et doubles barres }
  K := Pos('\.\', S);
  While K > 0 Do
  Begin
    Delete(S, K, 2);
    K := Pos('\.\', S);
  End;
  K := Pos('\\', Copy(S, 3, 255));
  While K > 0 Do
  Begin
    Delete(S, K + 2, 1);
    K := Pos('\\', Copy(S, 3, 255));
  End;
  If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = '\.') Then Delete(S, Length(S) - 1, 2);
  If S = '' Then S := '.';
  OsPath := S;
  {$ENDIF}
End;

{ chemin d'OS2-Zero -> forme de Linux (C:/x/y) }
Function LxPath(S : String) : String;
Var K : LongInt;
Begin
  {$IFNDEF HOSTFPC}
  For K := 1 To Length(S) Do
    If S[K] = '\' Then S[K] := '/';
  {$ENDIF}
  LxPath := S;
End;

Function NewFd(MinFd : LongInt) : LongInt;
Var K : LongInt;
Begin
  NewFd := -EMFILE;
  For K := MinFd To MaxFd - 1 Do
    If Fds[K].Kind = FK_FREE Then
    Begin
      NewFd := K;
      Exit;
    End;
End;

Function FdOk(F : Int64) : Boolean;
Var Ok : Boolean;
Begin
  Ok := (F >= 0) And (F < MaxFd);
  If Ok Then Ok := Fds[F].Kind <> FK_FREE;
  FdOk := Ok;
End;

{ la poignee H est-elle partagee par un autre descripteur ? }
Function HShared(F : LongInt) : Boolean;
Var K : LongInt;
Begin
  HShared := False;
  For K := 0 To MaxFd - 1 Do
    If (K <> F) And (Fds[K].Kind = Fds[F].Kind) And (Fds[K].H = Fds[F].H) Then
    Begin
      HShared := True;
      Exit;
    End;
End;

Function FdIsCon(F : LongInt) : Boolean;
Begin
  Case Fds[F].Kind Of
    FK_STDIN : FdIsCon := ConIn;
    FK_STDOUT : FdIsCon := ConOut;
    FK_STDERR : FdIsCon := True;
  Else
    FdIsCon := False;
  End;
End;

{ ecrire vers l'ecran : LF -> CR LF }
{ ecran : les programmes Linux ecrivent en UTF-8, la console d'OS2-Zero
  est en page de code 850 ; une suite UTF-8 valide devient le caractere
  850 qui lui correspond (ou ? s'il n'y en a pas) ; un octet qui ne
  commence pas une suite valide passe tel quel. Une suite coupee entre
  deux write est gardee (Utf8Acc, Utf8Need). }
Const
  Cp850Uni : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB,
    $00E8, $00EF, $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4,
    $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8,
    $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA,
    $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592,
    $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557,
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C,
    $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518,
    $250C, $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF, $00D4, $00D2,
    $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD,
    $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0
  );

Var
  Utf8Acc, Utf8Need, Utf8Len : LongInt;
  Utf8Raw : Array[0..3] Of Byte;

Function UniTo850(U : LongInt) : Byte;
Var K : LongInt;
Begin
  UniTo850 := Ord('?');
  If U < 128 Then
  Begin
    UniTo850 := U;
    Exit;
  End;
  For K := 128 To 255 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := K;
      Exit;
    End;
  { quelques equivalents courants }
  If (U = $2018) Or (U = $2019) Then UniTo850 := 39
  Else If (U = $201C) Or (U = $201D) Then UniTo850 := 34
  Else If (U = $2013) Or (U = $2014) Then UniTo850 := Ord('-')
  Else If U = $2026 Then UniTo850 := Ord('.')
  Else If U = $20AC Then UniTo850 := Ord('E');
End;

Var
  CwJ : LongInt;

Procedure CwPut(X : LongInt);
Begin
  HostBuf[CwJ] := X; Inc(CwJ);
End;

Function ConWrite(H : LongInt; A : LongWord; N : LongInt) : LongInt;
Var K, B, I : LongInt;
Begin
  K := 0; CwJ := 0;
  While K < N Do
  Begin
    B := RdB(A + LongWord(K));
    Inc(K);
    {$IFNDEF HOSTFPC}
    If Utf8Need > 0 Then
    Begin
      If (B And $C0) = $80 Then
      Begin
        Utf8Acc := (Utf8Acc Shl 6) Or (B And $3F);
        Utf8Raw[Utf8Len] := B; Inc(Utf8Len);
        Dec(Utf8Need);
        If Utf8Need = 0 Then CwPut(UniTo850(Utf8Acc));
        B := -1;
      End
      Else
      Begin
        { suite interrompue : ses octets passent tels quels }
        For I := 0 To Utf8Len - 1 Do CwPut(Utf8Raw[I]);
        Utf8Need := 0;
      End;
    End;
    If (B >= $C2) And (B <= $F4) Then
    Begin
      If B < $E0 Then
      Begin
        Utf8Need := 1; Utf8Acc := B And $1F;
      End
      Else If B < $F0 Then
      Begin
        Utf8Need := 2; Utf8Acc := B And $0F;
      End
      Else
      Begin
        Utf8Need := 3; Utf8Acc := B And $07;
      End;
      Utf8Raw[0] := B; Utf8Len := 1;
      B := -1;
    End;
    If B = 10 Then CwPut(13);
    {$ENDIF}
    If B >= 0 Then CwPut(B);
    If CwJ >= SizeOf(HostBuf) - 8 Then
    Begin
      HWrite(H, TAdr(@HostBuf), CwJ);
      CwJ := 0;
    End;
  End;
  If CwJ > 0 Then HWrite(H, TAdr(@HostBuf), CwJ);
  ConWrite := N;
End;

Function SysWrite(F : Int64; A : LongWord; N : Int64) : Int64;
Var K, W, Done : LongInt; P : TAdr;
Begin
  If Not FdOk(F) Then
  Begin
    SysWrite := -EBADF;
    Exit;
  End;
  If N <= 0 Then
  Begin
    SysWrite := 0;
    Exit;
  End;
  Case Fds[F].Kind Of
    FK_DIR : SysWrite := -EISDIR;
    FK_NULL : SysWrite := N;
    FK_MEM : SysWrite := -EBADF;
    FK_STDOUT, FK_STDERR, FK_STDIN :
      If FdIsCon(F) Then
      Begin
        If Fds[F].Kind = FK_STDOUT Then SysWrite := ConWrite(HStdOut, A, N)
        Else SysWrite := ConWrite(HStdErr, A, N);
      End
      Else
      Begin
        Done := 0;
        While Done < N Do
        Begin
          K := 4096 - LongInt((A + LongWord(Done)) And 4095);
          If K > N - Done Then K := N - Done;
          P := HA(A + LongWord(Done));
          If Fds[F].Kind = FK_STDOUT Then W := HWrite(HStdOut, P, K) Else W := HWrite(HStdErr, P, K);
          If W <= 0 Then Break;
          Done := Done + W;
        End;
        SysWrite := Done;
      End;
  Else
    Begin
      If (Fds[F].Flags And $400) <> 0 Then HSeek(Fds[F].H, 0, 2);
      Done := 0;
      While Done < N Do
      Begin
        K := 4096 - LongInt((A + LongWord(Done)) And 4095);
        If K > N - Done Then K := N - Done;
        P := HA(A + LongWord(Done));
        W := HWrite(Fds[F].H, P, K);
        If W < 0 Then
        Begin
          If Done = 0 Then Done := -HLastErr;
          Break;
        End;
        Done := Done + W;
        If W < K Then
        Begin
          If Done = 0 Then Done := -ENOSPC;
          Break;
        End;
      End;
      SysWrite := Done;
    End;
  End;
End;

{ mode caractere du terminal (TCSETS sans ICANON, demande 238 : ReadKey
  et KeyPressed de l'unite Crt des programmes -CLINUX32 / -CLINUX64
  d'OS2PC, et tout programme Linux qui lit le clavier touche par
  touche) : dans OS2-Zero, chaque touche est lue par ReadConsoleInputA
  et une touche speciale devient la sequence d'echappement d'un terminal
  de Linux (fleches ESC [ A..D, F1-F4 ESC O P..S, Pg.suiv. ESC [ 6 ~...) ;
  sous Linux (essais), TCGETS et TCSETS vont au vrai terminal }
Const
  ConRaw : Boolean = False;
  KeyQ : String[16] = '';

{$IFNDEF HOSTFPC}
Procedure KeyQueue;
Var Rec : Array[0..4] Of LongInt; R, Ch, Sc : LongInt; Q : String[8];
Begin
  R := 0;
  KReadConsoleInput(KGetStdHandle(-10), LongInt(@Rec), 1, LongInt(@R));
  If R <> 1 Then Exit;
  Ch := (Rec[3] Shr 16) And 255;
  Sc := Rec[3] And $FFFF;
  If (Ch <> 0) And (Ch <> $E0) Then
  Begin
    If Ch = 8 Then Ch := 127;
    KeyQ := KeyQ + Chr(Ch);
    Exit;
  End;
  Case Sc Of
    $48 : Q := '[A'; $50 : Q := '[B'; $4D : Q := '[C'; $4B : Q := '[D';
    $47 : Q := '[H'; $4F : Q := '[F'; $49 : Q := '[5~'; $51 : Q := '[6~';
    $52 : Q := '[2~'; $53 : Q := '[3~';
    $3B : Q := 'OP'; $3C : Q := 'OQ'; $3D : Q := 'OR'; $3E : Q := 'OS';
    $3F : Q := '[15~'; $40 : Q := '[17~'; $41 : Q := '[18~'; $42 : Q := '[19~';
    $43 : Q := '[20~'; $44 : Q := '[21~'; $85 : Q := '[23~'; $86 : Q := '[24~';
  Else
    Q := '';
  End;
  If Q <> '' Then KeyQ := KeyQ + #27 + Q;
End;

Function KeyWaiting : LongInt;
Var Rec : Array[0..4] Of LongInt; R : LongInt;
Begin
  R := 0;
  If KeyQ = '' Then KPeekConsoleInput(KGetStdHandle(-10), LongInt(@Rec), 1, LongInt(@R));
  KeyWaiting := Length(KeyQ) + R;
End;

{ lecture du clavier en mode caractere : au moins un octet }
Function RawConRead(A : LongWord; N : Int64) : Int64;
Var J : LongInt;
Begin
  While KeyQ = '' Do KeyQueue;
  J := 0;
  While (J < N) And (KeyQ <> '') Do
  Begin
    WrB(A + LongWord(J), Ord(KeyQ[1]));
    Delete(KeyQ, 1, 1);
    Inc(J);
  End;
  RawConRead := J;
End;
{$ELSE}
Function ConHostFd(F : LongInt) : LongInt;
Begin
  Case Fds[F].Kind Of
    FK_STDIN : ConHostFd := 0;
    FK_STDOUT : ConHostFd := 1;
  Else
    ConHostFd := 2;
  End;
End;
{$ENDIF}

Function SysRead(F : Int64; A : LongWord; N : Int64) : Int64;
Var K, R, Done, J, M : LongInt; P : TAdr; H : LongInt;
Begin
  If Not FdOk(F) Then
  Begin
    SysRead := -EBADF;
    Exit;
  End;
  If N <= 0 Then
  Begin
    SysRead := 0;
    Exit;
  End;
  Case Fds[F].Kind Of
    FK_DIR : SysRead := -EISDIR;
    FK_NULL : SysRead := 0;
    FK_MEM : Begin
               J := MemLen - Fds[F].Pos;
               If J > N Then J := N;
               If J < 0 Then J := 0;
               For K := 0 To J - 1 Do WrB(A + LongWord(K), MemBuf[Fds[F].Pos + K]);
               Fds[F].Pos := Fds[F].Pos + J;
               SysRead := J;
             End;
  Else
    Begin
      If Fds[F].Kind = FK_STDIN Then H := HStdIn
      Else If Fds[F].Kind = FK_STDOUT Then H := HStdOut
      Else If Fds[F].Kind = FK_STDERR Then H := HStdErr
      Else H := Fds[F].H;
      {$IFNDEF HOSTFPC}
      If ConRaw And (Fds[F].Kind = FK_STDIN) And FdIsCon(F) Then
      Begin
        SysRead := RawConRead(A, N);
        Exit;
      End;
      {$ENDIF}
      If FdIsCon(F) Then
      Begin
        { clavier : une ligne ; CR LF -> LF }
        If N > 4096 Then M := 4096 Else M := N;
        R := HRead(H, TAdr(@HostBuf), M);
        If R < 0 Then
        Begin
          SysRead := -HLastErr;
          Exit;
        End;
        J := 0;
        For K := 0 To R - 1 Do
        Begin
          If HostBuf[K] = 13 Then
          Begin
            WrB(A + LongWord(J), 10); Inc(J);
            InCr := True;
          End
          Else If (HostBuf[K] = 10) And InCr Then InCr := False
          Else
          Begin
            InCr := False;
            WrB(A + LongWord(J), HostBuf[K]); Inc(J);
          End;
        End;
        { CR et LF lus separement : relire }
        If (J = 0) And (R > 0) Then
        Begin
          SysRead := SysRead(F, A, N);
          Exit;
        End;
        SysRead := J;
        Exit;
      End;
      Done := 0;
      While Done < N Do
      Begin
        K := 4096 - LongInt((A + LongWord(Done)) And 4095);
        If K > N - Done Then K := N - Done;
        P := HA(A + LongWord(Done));
        R := HRead(H, P, K);
        If R < 0 Then
        Begin
          If Done = 0 Then Done := -HLastErr;
          Break;
        End;
        Done := Done + R;
        If R < K Then Break;
      End;
      SysRead := Done;
    End;
  End;
End;

{ ouvrir Path (deja traduit) ; Fl : drapeaux O_* de Linux }
Function SysOpen(Path : String; Fl : Int64) : Int64;
Var F, Mode, Disp, H, A : LongInt;
Begin
  F := NewFd(0);
  If F < 0 Then
  Begin
    SysOpen := F;
    Exit;
  End;
  If (Path = '/proc/self/cmdline') Or (Path = '\proc\self\cmdline') Or (UpS(Copy(Path, 3, 255)) = '\PROC\SELF\CMDLINE') Then
  Begin
    Fds[F].Kind := FK_MEM; Fds[F].H := -1; Fds[F].Flags := Fl; Fds[F].Pos := 0;
    SysOpen := F;
    Exit;
  End;
  {$IFNDEF HOSTFPC}
  If UpS(Path) = 'NUL' Then
  Begin
    Fds[F].Kind := FK_NULL; Fds[F].H := -1; Fds[F].Flags := Fl;
    SysOpen := F;
    Exit;
  End;
  If UpS(Path) = 'CON' Then
  Begin
    Fds[F].Kind := FK_STDERR; Fds[F].H := HStdErr; Fds[F].Flags := Fl;
    If (Fl And 3) = 0 Then Fds[F].Kind := FK_STDIN;
    SysOpen := F;
    Exit;
  End;
  {$ENDIF}
  A := HAttr(Path);
  If (A <> -1) And ((A And $10) <> 0) Then
  Begin
    If (Fl And 3) <> 0 Then
    Begin
      SysOpen := -EISDIR;
      Exit;
    End;
    Fds[F].Kind := FK_DIR; Fds[F].H := -1; Fds[F].Flags := Fl;
    Fds[F].Path := Path; Fds[F].Pos := 0;
    SysOpen := F;
    Exit;
  End;
  If (Fl And $10000) <> 0 Then
  Begin
    If A = -1 Then SysOpen := -ENOENT Else SysOpen := -ENOTDIR;
    Exit;
  End;
  Mode := Fl And 3;
  If Mode = 3 Then Mode := 2;
  If (Fl And $40) <> 0 Then
  Begin
    If (Fl And $80) <> 0 Then Disp := 1
    Else If (Fl And $200) <> 0 Then Disp := 2
    Else Disp := 4;
  End
  Else If ((Fl And $200) <> 0) And (Mode <> 0) Then Disp := 5
  Else Disp := 3;
  If (Disp = 5) And (A = -1) Then
  Begin
    SysOpen := -ENOENT;
    Exit;
  End;
  If (Disp = 1) And (A <> -1) Then
  Begin
    SysOpen := -EEXIST;
    Exit;
  End;
  H := HOpen(Path, Mode, Disp);
  If H = HOST_BAD Then
  Begin
    If (A = -1) And (Disp = 3) Then SysOpen := -ENOENT Else SysOpen := -HLastErr;
    Exit;
  End;
  If Disp = 5 Then HTruncate(H, 0);
  Fds[F].Kind := FK_FILE; Fds[F].H := H; Fds[F].Flags := Fl;
  Fds[F].Path := Path;
  SysOpen := F;
End;

Function SysClose(F : Int64) : Int64;
Begin
  If Not FdOk(F) Then
  Begin
    SysClose := -EBADF;
    Exit;
  End;
  If (Fds[F].Kind = FK_FILE) And Not HShared(F) Then HClose(Fds[F].H);
  Fds[F].Kind := FK_FREE;
  SysClose := 0;
End;

Function SysLseek(F, Ofs : Int64; Wh : LongInt) : Int64;
Var R : Int64;
Begin
  If Not FdOk(F) Then
  Begin
    SysLseek := -EBADF;
    Exit;
  End;
  If (Fds[F].Kind = FK_DIR) Or (Fds[F].Kind = FK_MEM) Then
  Begin
    If (Wh = 0) Then Fds[F].Pos := Ofs;
    SysLseek := Fds[F].Pos;
    Exit;
  End;
  If Fds[F].Kind <> FK_FILE Then
  Begin
    If Fds[F].Kind = FK_NULL Then SysLseek := 0 Else SysLseek := -ESPIPE;
    Exit;
  End;
  If (Wh = 1) And (Ofs <> 0) Then
  Begin
    R := HSeek(Fds[F].H, 0, 1);
    If R >= 0 Then R := HSeek(Fds[F].H, R + Ofs, 0);
  End
  Else If (Wh = 2) And (Ofs <> 0) Then
  Begin
    R := HFileSize(Fds[F].H) + Ofs;
    If R < 0 Then
    Begin
      SysLseek := -EINVAL;
      Exit;
    End;
    R := HSeek(Fds[F].H, R, 0);
  End
  Else If Wh > 2 Then
  Begin
    SysLseek := -EINVAL;
    Exit;
  End
  Else
  Begin
    If (Wh = 0) And (Ofs < 0) Then
    Begin
      SysLseek := -EINVAL;
      Exit;
    End;
    R := HSeek(Fds[F].H, Ofs, Wh);
  End;
  If R < 0 Then SysLseek := -HLastErr Else SysLseek := R;
End;

Function AtPath(DirFd : Int64; P : LongWord) : String;
Var S : String;
Begin
  S := GStr(P);
  If (LongInt(DirFd) <> -2) And (S <> '') And (S[1] <> '/') And Not ((Length(S) > 1) And (S[2] = ':')) Then
    If FdOk(DirFd) And (Fds[DirFd].Kind = FK_DIR) Then
    Begin
      AtPath := Fds[DirFd].Path + '/' + S;
      {$IFNDEF HOSTFPC}
      AtPath := Fds[DirFd].Path + '\' + OsPath(S);
      Exit;
      {$ENDIF}
      Exit;
    End;
  AtPath := OsPath(S);
End;

Function SysMmap(Adr, Len : Int64; Prot, Flags : LongInt; Fd, Ofs : Int64) : Int64;
Var A, L : LongWord; P : Int64; N, K : LongInt;
Begin
  If (Len <= 0) Or (Len > $40000000) Then
  Begin
    SysMmap := -EINVAL;
    Exit;
  End;
  L := (LongWord(Len) + 4095) And $FFFFF000;
  If (Flags And $10) <> 0 Then
  Begin
    { MAP_FIXED }
    A := LongWord(Adr) And $FFFFF000;
    UnmapRange(A, A + L);
  End
  Else
  Begin
    A := 0;
    If (Adr <> 0) And (Hi32(Adr) = 0) Then
    Begin
      A := LongWord(Adr) And $FFFFF000;
      For K := 0 To NReg - 1 Do
        If (A < RegHi[K]) And (A + L > RegLo[K]) Then A := 0;
    End;
    If A = 0 Then A := FindFree(L);
    If A = 0 Then
    Begin
      SysMmap := -ENOMEM;
      Exit;
    End;
  End;
  AddRegion(A, A + L);
  If ((Flags And $20) = 0) And (Fd >= 0) Then
  Begin
    { fichier : copie privee }
    If Not FdOk(Fd) Or (Fds[Fd].Kind <> FK_FILE) Then
    Begin
      UnmapRange(A, A + L);
      SysMmap := -EBADF;
      Exit;
    End;
    P := HSeek(Fds[Fd].H, 0, 1);
    HSeek(Fds[Fd].H, Ofs, 0);
    N := 0;
    While N < LongInt(L) Do
    Begin
      K := HRead(Fds[Fd].H, MapPage(A + LongWord(N)), 4096);
      If K <= 0 Then Break;
      N := N + 4096;
    End;
    HSeek(Fds[Fd].H, P, 0);
  End;
  SysMmap := A;
End;

{ ==================================================================== }
{ Structures de macOS : stat, direntry, termios                         }
{ ==================================================================== }

Var
  IsArm : Boolean;           { programme arm64 (Apple Silicon) }

Function MachName : String;
Begin
  If IsArm Then MachName := 'arm64' Else MachName := 'x86_64';
End;

Const
  { drapeaux d'ouverture de macOS (fcntl.h de Darwin) }
  MO_ACCMODE = 3; MO_NONBLOCK = $4; MO_APPEND = $8; MO_CREAT = $200;
  MO_TRUNC = $400; MO_EXCL = $800; MO_DIRECTORY = $100000;
  { mmap de macOS }
  MMAP_FIXED = $10; MMAP_ANON = $1000;
  { repertoire courant pour les appels ...at de macOS }
  M_AT_FDCWD = -2;

{ drapeaux O_* de macOS -> drapeaux de Linux (SysOpen) }
Function MacOFlags(Fl : Int64) : Int64;
Var R : Int64;
Begin
  R := Fl And MO_ACCMODE;
  If (Fl And MO_APPEND) <> 0 Then R := R Or $400;
  If (Fl And MO_CREAT) <> 0 Then R := R Or $40;
  If (Fl And MO_TRUNC) <> 0 Then R := R Or $200;
  If (Fl And MO_EXCL) <> 0 Then R := R Or $80;
  If (Fl And MO_DIRECTORY) <> 0 Then R := R Or $10000;
  MacOFlags := R;
End;

Function PathIno(S : String) : Int64;
Var K : LongInt; H : Int64;
Begin
  H := 5381;
  For K := 1 To Length(S) Do H := H * 33 + Ord(UpCase(S[K]));
  PathIno := (H And $7FFFFFFF) + 2;
End;

{ struct stat de macOS x86-64 (inodes de 64 bits, stat$INODE64 et
  stat64) : 144 octets }
Procedure PutStat(A : LongWord; Mode : LongInt; Size, MTime : Int64; Ino : Int64);
Begin
  FillGuest(A, 0, 144);
  WrD(A, 16777220);                 { st_dev }
  WrW(A + 4, Mode);                 { st_mode }
  WrW(A + 6, 1);                    { st_nlink }
  WrQ(A + 8, Ino);                  { st_ino }
  WrD(A + 16, 501); WrD(A + 20, 20);  { st_uid, st_gid (staff) }
  WrQ(A + 32, MTime); WrQ(A + 48, MTime); WrQ(A + 64, MTime); WrQ(A + 80, MTime);
  WrQ(A + 96, Size);                { st_size }
  WrQ(A + 104, (Size + 511) Div 512);
  WrD(A + 112, 4096);               { st_blksize }
End;

Function SysStat(Path : String; A : LongWord) : Int64;
Var Size, MT : Int64; IsDir : Boolean; Mode : LongInt;
Begin
  {$IFNDEF HOSTFPC}
  If (UpS(Path) = 'NUL') Or (UpS(Path) = 'CON') Then
  Begin
    PutStat(A, $2190, 0, 0, 3);
    SysStat := 0;
    Exit;
  End;
  {$ENDIF}
  If Not HStatPath(Path, Size, MT, IsDir) Then
  Begin
    SysStat := -ENOENT;
    Exit;
  End;
  If IsDir Then Mode := $41ED Else Mode := $81A4;
  PutStat(A, Mode, Size, MT, PathIno(Path));
  SysStat := 0;
End;

Function SysFStat(F : Int64; A : LongWord) : Int64;
Var Size, MT : Int64; Sec : Int64; U : LongInt;
Begin
  If Not FdOk(F) Then
  Begin
    SysFStat := -EBADF;
    Exit;
  End;
  SysFStat := 0;
  Case Fds[F].Kind Of
    FK_FILE : Begin
                HFStat(Fds[F].H, Size, MT);
                PutStat(A, $81A4, Size, MT, F + 100);
              End;
    FK_DIR : SysFStat := SysStat(Fds[F].Path, A);
  Else
    Begin
      HTime(Sec, U);
      If FdIsCon(F) Or (Fds[F].Kind = FK_NULL) Then PutStat(A, $2190, 0, Sec, F + 3)
      Else PutStat(A, $1180, 0, Sec, F + 3);   { tube ou fichier redirige }
    End;
  End;
End;

{ entree suivante du repertoire F (., .., puis le contenu) ; False a la fin }
Function DirNext(F : LongInt; Var Nm : String; Var IsDir : Boolean) : Boolean;
Var Ok : Boolean;
Begin
  If Fds[F].Pos = 0 Then
  Begin
    Nm := '.'; IsDir := True; Ok := True;
  End
  Else If Fds[F].Pos = 1 Then
  Begin
    Nm := '..'; IsDir := True; Ok := True;
  End
  Else Ok := HDirEntry(Fds[F].Path, Fds[F].Pos - 2, Nm, IsDir);
  If Ok Then Fds[F].Pos := Fds[F].Pos + 1;
  DirNext := Ok;
End;

{ getdirentries64 : struct direntry de macOS (d_ino 8, d_seekoff 8,
  d_reclen 2, d_namlen 2, d_type 1, d_name), longueur arrondie a 8 }
Function SysGetdirentries(F : Int64; A : LongWord; Cnt : LongInt; PBase : LongWord) : Int64;
Var Used, RecLen, L, Ty, Save : LongInt; Nm : String; IsDir : Boolean;
Begin
  If Not FdOk(F) Then
  Begin
    SysGetdirentries := -EBADF;
    Exit;
  End;
  If Fds[F].Kind <> FK_DIR Then
  Begin
    SysGetdirentries := -ENOTDIR;
    Exit;
  End;
  If PBase <> 0 Then WrQ(PBase, Fds[F].Pos);
  Used := 0;
  Repeat
    Save := Fds[F].Pos;
    If Not DirNext(F, Nm, IsDir) Then Break;
    L := Length(Nm);
    If IsDir Then Ty := 4 Else Ty := 8;
    RecLen := (21 + L + 1 + 7) And Not 7;
    If Used + RecLen > Cnt Then
    Begin
      Fds[F].Pos := Save;
      If Used = 0 Then Used := -EINVAL;
      Break;
    End;
    FillGuest(A + LongWord(Used), 0, RecLen);
    WrQ(A + LongWord(Used), PathIno(Fds[F].Path + '/' + Nm));
    WrQ(A + LongWord(Used + 8), Fds[F].Pos);
    WrW(A + LongWord(Used + 16), RecLen);
    WrW(A + LongWord(Used + 18), L);
    WrB(A + LongWord(Used + 20), Ty);
    PutGStr(A + LongWord(Used + 21), Nm);
    Used := Used + RecLen;
  Until False;
  SysGetdirentries := Used;
End;

{ ---------------------------------------------------------------- }
{ termios de macOS (72 octets : c_iflag, c_oflag, c_cflag, c_lflag   }
{ de 8 octets, c_cc[20], c_ispeed, c_ospeed). Mode caractere : TIOCSETA }
{ sans ICANON (100h) ; dans OS2-Zero chaque touche est lue par          }
{ ReadConsoleInputA (comme ELFRUN, demande 238), sous Linux (essais)    }
{ le vrai terminal passe en mode non canonique.                         }
{ ---------------------------------------------------------------- }
Const
  M_ICANON = $100; M_ECHO = $8;
Var
  MacTio : Array[0..71] Of Byte;
  MacTioSet : Boolean;

Procedure MacTioDefault;
Var K : LongInt;
Begin
  For K := 0 To 71 Do MacTio[K] := 0;
  MacTio[0] := $00; MacTio[1] := $2B;           { c_iflag : ICRNL IXON IXANY IMAXBEL }
  MacTio[8] := 3;                               { c_oflag : OPOST ONLCR }
  MacTio[16] := $00; MacTio[17] := $4B;         { c_cflag : CS8 CREAD HUPCL }
  MacTio[24] := $CB; MacTio[25] := $05;         { c_lflag : ECHOKE ECHOE ECHO ECHOCTL ISIG ICANON IEXTEN }
  MacTio[32] := 4; MacTio[33] := 255; MacTio[34] := 255; MacTio[35] := 127;
  MacTio[36] := 23; MacTio[37] := 21; MacTio[38] := 18; MacTio[40] := 3;
  MacTio[41] := 28; MacTio[42] := 26; MacTio[43] := 25; MacTio[44] := 17;
  MacTio[45] := 19; MacTio[46] := 22; MacTio[47] := 15; MacTio[48] := 1;
  MacTio[49] := 0; MacTio[50] := 20;
  MacTio[56] := $00; MacTio[57] := $96;         { 38400 bauds }
  MacTio[64] := $00; MacTio[65] := $96;
  MacTioSet := True;
End;

{$IFDEF HOSTFPC}
{ appliquer ICANON / ECHO / VMIN / VTIME au vrai terminal de Linux }
Procedure HostTio(F : LongInt);
Var T : Termios; L : LongWord;
Begin
  If TCGetAttr(ConHostFd(F), T) <> 0 Then Exit;
  L := MacTio[24] Or (LongWord(MacTio[25]) Shl 8);
  If (L And M_ICANON) <> 0 Then T.c_lflag := T.c_lflag Or ICANON Else T.c_lflag := T.c_lflag And Not ICANON;
  If (L And M_ECHO) <> 0 Then T.c_lflag := T.c_lflag Or ECHO Else T.c_lflag := T.c_lflag And Not ECHO;
  T.c_cc[VMIN] := MacTio[48];
  T.c_cc[VTIME] := MacTio[49];
  TCSetAttr(ConHostFd(F), TCSANOW, T);
End;
{$ENDIF}

Function SysIoctl(F, Req : Int64; Arg : LongWord) : Int64;
Var K : LongInt; {$IFDEF HOSTFPC} N : LongInt; {$ENDIF}
Begin
  If Not FdOk(F) Then
  Begin
    SysIoctl := -EBADF;
    Exit;
  End;
  If Not MacTioSet Then MacTioDefault;
  SysIoctl := 0;
  Case LongWord(Req) Of
    $40487413 :   { TIOCGETA }
      If FdIsCon(F) Then
        For K := 0 To 71 Do WrB(Arg + LongWord(K), MacTio[K])
      Else SysIoctl := -ENOTTY;
    $80487414, $80487415, $80487416 :   { TIOCSETA, TIOCSETAW, TIOCSETAF }
      If FdIsCon(F) Then
      Begin
        For K := 0 To 71 Do MacTio[K] := RdB(Arg + LongWord(K));
        ConRaw := (MacTio[25] And 1) = 0;     { ICANON = 100h }
        {$IFDEF HOSTFPC}
        HostTio(F);
        {$ENDIF}
      End
      Else SysIoctl := -ENOTTY;
    $40087468 :   { TIOCGWINSZ }
      If FdIsCon(F) Then
      Begin
        WrW(Arg, 25); WrW(Arg + 2, 80); WrW(Arg + 4, 640); WrW(Arg + 6, 400);
      End
      Else SysIoctl := -ENOTTY;
    $4004667F :   { FIONREAD }
      Begin
        WrD(Arg, 0);
        {$IFDEF HOSTFPC}
        If FdIsCon(F) And (fpIoctl(ConHostFd(F), $541B, @N) = 0) Then WrD(Arg, N);
        {$ELSE}
        If ConRaw And (Fds[F].Kind = FK_STDIN) And FdIsCon(F) Then WrD(Arg, KeyWaiting);
        {$ENDIF}
      End;
    $20006601, $20006602, $8004667E, $8004667D : ;   { FIOCLEX, FIONCLEX, FIONBIO, FIOASYNC }
  Else
    SysIoctl := -ENOTTY;
  End;
End;

{ ---------------------------------------------------------------- }
{ sysctl : ce que demandent les bibliotheques et les programmes      }
{ ---------------------------------------------------------------- }
Const
  OS_RELEASE = '20.6.0';           { Darwin 20 = macOS 11 Big Sur }
  OS_PRODVER = '11.7';

{ ranger une valeur : chaine (Kind 0), entier 32 bits (1) ou 64 bits (2) }
Function CtlPut(POld, PLen : LongWord; Kind : LongInt; S : String; V : Int64) : Int64;
Var N, Have : Int64;
Begin
  CtlPut := 0;
  Case Kind Of
    0 : N := Length(S) + 1;
    1 : N := 4;
  Else
    N := 8;
  End;
  If PLen = 0 Then Exit;
  Have := RdQ(PLen);
  WrQ(PLen, N);
  If POld = 0 Then Exit;
  If Have < N Then
  Begin
    CtlPut := -ENOMEM;
    Exit;
  End;
  Case Kind Of
    0 : PutGStr(POld, S);
    1 : WrD(POld, LongWord(V));
  Else
    WrQ(POld, V);
  End;
End;

Function SysCtlName(Nm : String; POld, PLen : LongWord) : Int64;
Begin
  If Nm = 'kern.osrelease' Then SysCtlName := CtlPut(POld, PLen, 0, OS_RELEASE, 0)
  Else If Nm = 'kern.ostype' Then SysCtlName := CtlPut(POld, PLen, 0, 'Darwin', 0)
  Else If Nm = 'kern.osproductversion' Then SysCtlName := CtlPut(POld, PLen, 0, OS_PRODVER, 0)
  Else If Nm = 'kern.version' Then
    SysCtlName := CtlPut(POld, PLen, 0, 'Darwin Kernel Version ' + OS_RELEASE + ' (OS2-Zero MACHORUN ' + MACHORUN_VER + ')', 0)
  Else If Nm = 'kern.hostname' Then SysCtlName := CtlPut(POld, PLen, 0, 'os2zero', 0)
  Else If Nm = 'kern.osversion' Then SysCtlName := CtlPut(POld, PLen, 0, '20G1427', 0)
  Else If Nm = 'kern.argmax' Then SysCtlName := CtlPut(POld, PLen, 1, '', 262144)
  Else If Nm = 'kern.maxfilesperproc' Then SysCtlName := CtlPut(POld, PLen, 1, '', MaxFd)
  Else If (Nm = 'hw.ncpu') Or (Nm = 'hw.activecpu') Or (Nm = 'hw.logicalcpu') Or (Nm = 'hw.physicalcpu') Or
          (Nm = 'hw.logicalcpu_max') Or (Nm = 'hw.physicalcpu_max') Then SysCtlName := CtlPut(POld, PLen, 1, '', 1)
  Else If Nm = 'hw.pagesize' Then SysCtlName := CtlPut(POld, PLen, 2, '', 4096)
  Else If (Nm = 'hw.memsize') Or (Nm = 'hw.physmem') Then SysCtlName := CtlPut(POld, PLen, 2, '', 268435456)
  Else If Nm = 'hw.machine' Then SysCtlName := CtlPut(POld, PLen, 0, MachName, 0)
  Else If Nm = 'hw.model' Then SysCtlName := CtlPut(POld, PLen, 0, 'OS2Zero1,1', 0)
  Else If Nm = 'hw.cpufrequency' Then SysCtlName := CtlPut(POld, PLen, 2, '', 1000000000)
  Else If Nm = 'hw.cachelinesize' Then SysCtlName := CtlPut(POld, PLen, 2, '', 64)
  Else If Nm = 'hw.byteorder' Then SysCtlName := CtlPut(POld, PLen, 1, '', 1234)
  Else If (Nm = 'machdep.cpu.brand_string') And IsArm Then SysCtlName := CtlPut(POld, PLen, 0, 'MACHORUN arm64 (interprete)', 0)
  Else If Nm = 'machdep.cpu.brand_string' Then SysCtlName := CtlPut(POld, PLen, 0, 'MACHORUN x86-64 (interprete)', 0)
  Else If (Nm = 'hw.optional.arm64') Or (Nm = 'hw.optional.neon') Or (Nm = 'hw.optional.floatingpoint') Then SysCtlName := CtlPut(POld, PLen, 1, '', Ord(IsArm))
  Else If (Nm = 'hw.optional.sse4_1') Or (Nm = 'hw.optional.ssse3') Or (Nm = 'hw.optional.sse3') Or (Nm = 'hw.optional.sse2') Then SysCtlName := CtlPut(POld, PLen, 1, '', Ord(Not IsArm))
  Else If Nm = 'sysctl.proc_translated' Then SysCtlName := CtlPut(POld, PLen, 1, '', 0)
  Else SysCtlName := -ENOENT;
End;

{ sysctl(name[], namelen, old, oldlenp, new, newlen) : noms numeriques
  CTL_KERN (1) et CTL_HW (6) }
Function SysCtl(PName : LongWord; NLen : LongInt; POld, PLen : LongWord) : Int64;
Var A, B : LongInt;
Begin
  SysCtl := -ENOENT;
  If NLen < 2 Then Exit;
  A := RdD(PName); B := RdD(PName + 4);
  If A = 1 Then
    Case B Of
      1 : SysCtl := SysCtlName('kern.ostype', POld, PLen);
      2 : SysCtl := SysCtlName('kern.osrelease', POld, PLen);
      4 : SysCtl := SysCtlName('kern.version', POld, PLen);
      8 : SysCtl := SysCtlName('kern.argmax', POld, PLen);
      10 : SysCtl := SysCtlName('kern.hostname', POld, PLen);
      65 : SysCtl := SysCtlName('kern.osversion', POld, PLen);
    End
  Else If A = 6 Then
    Case B Of
      1 : SysCtl := SysCtlName('hw.machine', POld, PLen);
      2 : SysCtl := SysCtlName('hw.model', POld, PLen);
      3, 25 : SysCtl := SysCtlName('hw.ncpu', POld, PLen);
      4 : SysCtl := SysCtlName('hw.byteorder', POld, PLen);
      7 : SysCtl := SysCtlName('hw.pagesize', POld, PLen);
      24 : SysCtl := SysCtlName('hw.memsize', POld, PLen);
    End;
End;

{ temps : secondes et microsecondes depuis 1970 }
Procedure NowTime(Var Sec : Int64; Var USec : LongInt);
Begin
  HTime(Sec, USec);
End;

Procedure GuestExit(Code : LongInt);
Begin
  If Trace Then ErrLn('[MACHORUN : fin, code ' + IStr(Code) + ', ' + IStr(ICount + RunCnt) + ' instructions, ' +
    IStr(SysCnt) + ' appels, ' + IStr(MemPages * 4) + ' Ko]');
  HExit(Code And 255);
End;

{ lancer un autre programme et attendre sa fin (execve, system) }
Function RunProgram(Path : String; Args : String) : LongInt; Forward;

{ arguments d'un execve : argv[1..] en une ligne }
Function ArgvLine(PArgv : LongWord) : String;
Var Args, A : String; P : LongWord; K : LongInt; Ptr : Int64;
Begin
  Args := '';
  P := PArgv;
  K := 0;
  If P <> 0 Then
  Repeat
    Ptr := RdQ(P);
    If Ptr <> 0 Then
    Begin
      If K > 0 Then
      Begin
        A := GStr(LongWord(Ptr));
        If (Pos(' ', A) > 0) Or (A = '') Then A := '"' + A + '"';
        If Length(Args) + Length(A) < 250 Then Args := Args + ' ' + A;
      End;
      Inc(K);
    End;
    P := P + 8;
  Until (Ptr = 0) Or (K > 200);
  ArgvLine := Args;
End;

{ ==================================================================== }
{ Appels systeme BSD de macOS x86-64 : SYSCALL avec RAX = 2000000h + n, }
{ arguments RDI RSI RDX R10 R8 R9 ; resultat dans RAX (et RDX) ; une    }
{ erreur met CF a 1 et RAX = errno (positif), comme le noyau XNU.       }
{ ==================================================================== }

Procedure SetCarry(B : Boolean);
Begin
  MatFlags;
  FOp := FL_NONE;
  If B Then RFl := RFl Or F_CF Else RFl := RFl And Not F_CF;
End;

Procedure DoSyscall;
Var N, Cls : LongInt; A1, A2, A3, A4, A5, A6, R, Sec : Int64; U, K : LongInt; S : String;
    P : LongWord; Nm : String; IsDir : Boolean;
Begin
  Inc(SysCnt);
  N := LongInt(C.Q[0] And $FFFFFF);
  Cls := LongInt((C.Q[0] Shr 24) And $FF);
  A1 := C.Q[7]; A2 := C.Q[6]; A3 := C.Q[2]; A4 := C.Q[10]; A5 := C.Q[8]; A6 := C.Q[9];
  R := 0;
  If Cls = 3 Then
  Begin
    { appels propres a la machine : 3 thread_fast_set_cthread_self (base
      de GS pour les variables des fils) }
    If N = 3 Then GsBase := LongWord(A1) Else R := -ENOSYS;
  End
  Else If Cls <> 2 Then
  Begin
    { pieges de Mach (classe 1) : non fournis }
    C.Q[0] := 5;                     { KERN_FAILURE }
    SetCarry(False);
    If Trace Then ErrLn('[MACHORUN : piege de Mach ' + IStr(N) + ' refuse]');
    Exit;
  End
  Else
  Case N Of
    1 : Begin                                    { exit }
          GuestExit(LongInt(A1));
          Exit;
        End;
    2, 66, 381 : R := -ENOSYS;                   { fork, vfork, posix_spawn : refuses }
    3, 396 : R := SysRead(A1, LongWord(A2), A3);              { read }
    4, 397 : R := SysWrite(A1, LongWord(A2), A3);             { write }
    5, 398 : R := SysOpen(OsPath(GStr(LongWord(A1))), MacOFlags(A2));   { open }
    6, 399 : R := SysClose(A1);                  { close }
    7, 400 : R := -ECHILD;                       { wait4 }
    9 : R := -EPERM;                             { link }
    10 : If HDelete(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -ENOENT;   { unlink }
    12 : If HChDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -ENOENT;    { chdir }
    13 : If FdOk(A1) And (Fds[A1].Kind = FK_DIR) Then              { fchdir }
         Begin
           If HChDir(Fds[A1].Path) Then R := 0 Else R := -ENOENT;
         End
         Else R := -ENOTDIR;
    15, 16, 34, 123, 124, 182, 23, 181, 126, 127, 138, 204, 205 : R := 0;  { chmod, chown, chflags, fchown, fchmod, setgid... utimes : sans effet }
    20 : R := HPid;                              { getpid }
    24, 25 : R := 501;                           { getuid, geteuid }
    39 : R := 1;                                 { getppid }
    43, 47 : R := 20;                            { getegid, getgid }
    33, 466 : Begin                              { access, faccessat }
                If N = 466 Then S := GStr(LongWord(A2)) Else S := GStr(LongWord(A1));
                If HAttr(OsPath(S)) = -1 Then R := -ENOENT;
              End;
    37 : If (A1 = HPid) Or (A1 = 0) Then         { kill vers soi-meme }
         Begin
           If A2 <> 0 Then
           Begin
             ErrLn('MACHORUN : programme arr'#136't'#130' par le signal ' + IStr(A2) + '.');
             HExit(128 + LongInt(A2));
           End;
         End
         Else R := -ESRCH;
    41 : Begin                                   { dup }
           If Not FdOk(A1) Then R := -EBADF
           Else
           Begin
             K := NewFd(0);
             If K >= 0 Then Fds[K] := Fds[A1];
             R := K;
           End;
         End;
    90 : Begin                                   { dup2 }
           If Not FdOk(A1) Or (A2 < 0) Or (A2 >= MaxFd) Then R := -EBADF
           Else
           Begin
             If A2 <> A1 Then
             Begin
               If Fds[A2].Kind <> FK_FREE Then SysClose(A2);
               Fds[A2] := Fds[A1];
             End;
             R := A2;
           End;
         End;
    42 : R := -ENOSYS;                           { pipe }
    46, 48, 53, 329, 331, 366, 65, 75, 74, 131, 95, 187 : R := 0;
      { sigaction, sigprocmask, sigaltstack, __pthread_sigmask,
        __disable_threadsignal, bsdthread_register, msync, madvise,
        mprotect, flock, fsync, fdatasync : sans effet }
    54 : R := SysIoctl(A1, A2, LongWord(A3));    { ioctl }
    58 : R := -EINVAL;                           { readlink : pas de liens }
    59 : Begin                                   { execve : lance le programme puis se termine }
           S := OsPath(GStr(LongWord(A1)));
           If HAttr(S) = -1 Then R := -ENOENT
           Else
           Begin
             K := RunProgram(S, ArgvLine(LongWord(A2)));
             GuestExit(K);
             Exit;
           End;
         End;
    60 : R := 18;                                { umask : 022 }
    73 : Begin                                   { munmap }
           UnmapRange(LongWord(A1), LongWord(A1 + A2));
           R := 0;
         End;
    92, 406 : Begin                              { fcntl }
           If Not FdOk(A1) Then R := -EBADF
           Else
             Case LongInt(A2) Of
               0, 67 : Begin                     { F_DUPFD, F_DUPFD_CLOEXEC }
                         K := NewFd(LongInt(A3));
                         If K >= 0 Then Fds[K] := Fds[A1];
                         R := K;
                       End;
               1, 2 : R := 0;                    { F_GETFD, F_SETFD }
               3 : R := Fds[A1].Flags And 3;     { F_GETFL }
               4 : R := 0;                       { F_SETFL }
               50 : Begin                        { F_GETPATH }
                      If Fds[A1].Kind = FK_DIR Then S := LxPath(Fds[A1].Path)
                      Else If Fds[A1].Kind = FK_FILE Then S := LxPath(Fds[A1].Path)
                      Else S := '/dev/tty';
                      {$IFNDEF HOSTFPC}
                      If (Length(S) > 2) And (S[2] = ':') Then Delete(S, 1, 2);
                      {$ENDIF}
                      PutGStr(LongWord(A3), S);
                    End;
             Else
               R := -EINVAL;
             End;
         End;
    116 : Begin                                  { gettimeofday }
            NowTime(Sec, U);
            If A1 <> 0 Then
            Begin
              WrQ(LongWord(A1), Sec); WrQ(LongWord(A1) + 8, U);
            End;
            If A2 <> 0 Then FillGuest(LongWord(A2), 0, 8);
            C.Q[2] := U;
            R := 0;
          End;
    117 : Begin                                  { getrusage }
            FillGuest(LongWord(A2), 0, 144);
            K := HTicks - StartTicks;
            WrQ(LongWord(A2), K Div 1000); WrQ(LongWord(A2) + 8, (K Mod 1000) * 1000);
          End;
    120, 121, 411, 412 : Begin                   { readv, writev }
             R := 0;
             For K := 0 To LongInt(A3) - 1 Do
             Begin
               P := LongWord(A2) + LongWord(K * 16);
               If (N = 121) Or (N = 412) Then Sec := SysWrite(A1, LongWord(RdQ(P)), RdQ(P + 8))
               Else Sec := SysRead(A1, LongWord(RdQ(P)), RdQ(P + 8));
               If Sec < 0 Then
               Begin
                 If R = 0 Then R := Sec;
                 Break;
               End;
               R := R + Sec;
               If Sec < RdQ(P + 8) Then Break;
             End;
           End;
    128 : If HRename(OsPath(GStr(LongWord(A1))), OsPath(GStr(LongWord(A2)))) Then R := 0 Else R := -HLastErr;  { rename }
    465 : If HRename(AtPath(A1, LongWord(A2)), AtPath(A3, LongWord(A4))) Then R := 0 Else R := -HLastErr;     { renameat }
    136, 475 : Begin                             { mkdir, mkdirat }
                 If N = 475 Then S := AtPath(A1, LongWord(A2)) Else S := OsPath(GStr(LongWord(A1)));
                 If HAttr(S) <> -1 Then R := -EEXIST
                 Else If HMkDir(S) Then R := 0 Else R := -HLastErr;
               End;
    137 : If HRmDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -HLastErr;   { rmdir }
    153, 154, 414, 415 : Begin                   { pread, pwrite }
            If Not FdOk(A1) Or (Fds[A1].Kind <> FK_FILE) Then R := -ESPIPE
            Else
            Begin
              Sec := HSeek(Fds[A1].H, 0, 1);
              HSeek(Fds[A1].H, A4, 0);
              If (N = 154) Or (N = 415) Then R := SysWrite(A1, LongWord(A2), A3) Else R := SysRead(A1, LongWord(A2), A3);
              HSeek(Fds[A1].H, Sec, 0);
            End;
          End;
    169 : Begin                                  { csops : pas de signature }
            If A4 > 0 Then FillGuest(LongWord(A3), 0, LongInt(A4));
            R := 0;
          End;
    194 : Begin                                  { getrlimit }
            If A1 = 3 Then
            Begin
              WrQ(LongWord(A2), STACK_SIZE); WrQ(LongWord(A2) + 8, STACK_SIZE);
            End
            Else If A1 = 8 Then
            Begin
              WrQ(LongWord(A2), MaxFd); WrQ(LongWord(A2) + 8, MaxFd);
            End
            Else
            Begin
              WrQ(LongWord(A2), $7FFFFFFFFFFFFFFF); WrQ(LongWord(A2) + 8, $7FFFFFFFFFFFFFFF);
            End;
          End;
    195 : R := 0;                                { setrlimit }
    197 : Begin                                  { mmap : toujours sous 2 Go }
            If (A4 And MMAP_ANON) <> 0 Then K := $20 Else K := 0;
            If (A4 And MMAP_FIXED) <> 0 Then K := K Or $10;
            If (A4 And MMAP_ANON) <> 0 Then A5 := -1;
            R := SysMmap(A1, A2, LongInt(A3), K, A5, A6);
          End;
    199 : R := SysLseek(A1, A2, LongInt(A3));    { lseek }
    200 : Begin                                  { truncate }
            K := HOpen(OsPath(GStr(LongWord(A1))), 1, 3);
            If K = HOST_BAD Then R := -ENOENT
            Else
            Begin
              HTruncate(K, A2);
              HClose(K);
            End;
          End;
    201 : If FdOk(A1) And (Fds[A1].Kind = FK_FILE) Then HTruncate(Fds[A1].H, A2) Else R := -EINVAL;  { ftruncate }
    202 : R := SysCtl(LongWord(A1), LongInt(A2), LongWord(A3), LongWord(A4));   { sysctl }
    274 : R := SysCtlName(GStr(LongWord(A1)), LongWord(A3), LongWord(A4));        { sysctlbyname }
    294, 220, 360, 97, 133, 98, 104, 27, 28, 29, 30, 31, 32 : R := -ENOSYS;
      { shared_region, getattrlist, bsdthread_create, socket et reseau }
    327 : R := 0;                                { issetugid }
    372 : R := 1;                                { thread_selfid }
    338, 340 : R := SysStat(OsPath(GStr(LongWord(A1))), LongWord(A2));   { stat64, lstat64 }
    339 : R := SysFStat(A1, LongWord(A2));        { fstat64 }
    469 : Begin                                  { fstatat64 }
            S := GStr(LongWord(A2));
            If (S = '') And ((A4 And $400) <> 0) Then R := SysFStat(A1, LongWord(A3))
            Else R := SysStat(AtPath(A1, LongWord(A2)), LongWord(A3));
          End;
    344 : R := SysGetdirentries(A1, LongWord(A2), LongInt(A3), LongWord(A4));   { getdirentries64 }
    463, 464 : R := SysOpen(AtPath(A1, LongWord(A2)), MacOFlags(A3));            { openat }
    472 : Begin                                  { unlinkat }
            S := AtPath(A1, LongWord(A2));
            If (A3 And $80) <> 0 Then
            Begin
              If HRmDir(S) Then R := 0 Else R := -HLastErr;
            End
            Else If HDelete(S) Then R := 0 Else R := -ENOENT;
          End;
    500 : Begin                                  { getentropy }
            If A2 > 256 Then R := -EIO
            Else
              For K := 0 To LongInt(A2) - 1 Do WrB(LongWord(A1) + LongWord(K), LongInt(Rnd64 Shr 24) And 255);
          End;
    521 : Begin                                  { abort_with_payload }
            ErrLn('Abort trap: 6');
            HExit(134);
          End;
  Else
    Begin
      If Trace Then ErrLn('[MACHORUN : appel systeme BSD ' + IStr(N) + ' non pris en charge]');
      R := -ENOSYS;
    End;
  End;
  If Trace Then ErrLn('[MACHORUN : appel ' + IStr(N) + '(' + HexN(A1, 8) + ', ' + HexN(A2, 8) + ', ' + HexN(A3, 8) + ') = ' + IStr(R) + ']');
  If (R < 0) And (R >= -4095) Then
  Begin
    C.Q[0] := -R;
    SetCarry(True);
  End
  Else
  Begin
    C.Q[0] := R;
    SetCarry(False);
  End;
End;

Const
  { fonctions de la libSystem integree (numeros des cases de LibCall) }
  L_PRINTF = 1; L_FPRINTF = 2; L_SPRINTF = 3; L_SNPRINTF = 4; L_VPRINTF = 5;
  L_VFPRINTF = 6; L_VSPRINTF = 7; L_VSNPRINTF = 8; L_DPRINTF = 9;
  L_VDPRINTF = 10; L_ASPRINTF = 11; L_VASPRINTF = 12; L___SPRINTF_CHK = 13;
  L___SNPRINTF_CHK = 14; L___VSPRINTF_CHK = 15; L___VSNPRINTF_CHK = 16;
  L_PUTS = 17; L_FPUTS = 18; L_PUTCHAR = 19; L_FPUTC = 20; L_GETCHAR = 21;
  L_FGETC = 22; L_UNGETC = 23; L_FGETS = 24; L_GETS = 25; L_FOPEN = 26;
  L_FDOPEN = 27; L_FREOPEN = 28; L_FCLOSE = 29; L_FFLUSH = 30; L_FREAD = 31;
  L_FWRITE = 32; L_FSEEK = 33; L_FSEEKO = 34; L_FTELL = 35; L_FTELLO = 36;
  L_REWIND = 37; L_FEOF = 38; L_FERROR = 39; L_CLEARERR = 40; L_FILENO = 41;
  L_SETVBUF = 42; L_SETBUF = 43; L_SETLINEBUF = 44; L_PERROR = 45;
  L_REMOVE = 46; L_RENAME = 47; L_TMPFILE = 48; L_GETLINE = 49;
  L_GETDELIM = 50; L_SCANF = 51; L_FSCANF = 52; L_SSCANF = 53; L_VSCANF = 54;
  L_VFSCANF = 55; L_VSSCANF = 56; L___SRGET = 57; L___SWBUF = 58;
  L_FGETPOS = 59; L_FSETPOS = 60; L_FLOCKFILE = 61; L_FTRYLOCKFILE = 62;
  L_POPEN = 63; L_PCLOSE = 64; L_MKSTEMP = 65; L_MKTEMP = 66; L_TMPNAM = 67;
  L_STRLEN = 68; L_STRNLEN = 69; L_STRCPY = 70; L_STRNCPY = 71;
  L_STPCPY = 72; L_STPNCPY = 73; L_STRCAT = 74; L_STRNCAT = 75;
  L_STRCMP = 76; L_STRNCMP = 77; L_STRCASECMP = 78; L_STRNCASECMP = 79;
  L_STRCHR = 80; L_STRRCHR = 81; L_STRSTR = 82; L_STRCASESTR = 83;
  L_STRDUP = 84; L_STRNDUP = 85; L_STRTOK = 86; L_STRTOK_R = 87;
  L_STRSEP = 88; L_STRSPN = 89; L_STRCSPN = 90; L_STRPBRK = 91;
  L_STRERROR = 92; L_STRERROR_R = 93; L_STRSIGNAL = 94; L_STRLCPY = 95;
  L_STRLCAT = 96; L_STRXFRM = 97; L_MEMCPY = 98; L_MEMMOVE = 99;
  L_MEMSET = 100; L_MEMCMP = 101; L_MEMCHR = 102; L_MEMRCHR = 103;
  L_MEMCCPY = 104; L_BZERO = 105; L_BCOPY = 106; L_MEMSET_PATTERN4 = 107;
  L_MEMSET_PATTERN8 = 108; L_MEMSET_PATTERN16 = 109; L___MEMCPY_CHK = 110;
  L___MEMMOVE_CHK = 111; L___MEMSET_CHK = 112; L___STRCPY_CHK = 113;
  L___STRNCPY_CHK = 114; L___STRCAT_CHK = 115; L___STRNCAT_CHK = 116;
  L___STPCPY_CHK = 117; L___STRLCPY_CHK = 118; L___STRLCAT_CHK = 119;
  L_FFS = 120; L_MALLOC = 121; L_CALLOC = 122; L_REALLOC = 123;
  L_REALLOCF = 124; L_FREE = 125; L_POSIX_MEMALIGN = 126;
  L_ALIGNED_ALLOC = 127; L_VALLOC = 128; L_MALLOC_SIZE = 129; L_EXIT = 130;
  L__EXIT = 131; L_ABORT = 132; L_ATEXIT = 133; L___CXA_ATEXIT = 134;
  L___CXA_FINALIZE = 135; L_ATOI = 136; L_ATOL = 137; L_ATOF = 138;
  L_STRTOL = 139; L_STRTOUL = 140; L_STRTOD = 141; L_STRTOF = 142;
  L_ABS = 143; L_LABS = 144; L_DIV = 145; L_LDIV = 146; L_QSORT = 147;
  L_QSORT_R = 148; L_BSEARCH = 149; L_RAND = 150; L_SRAND = 151;
  L_RANDOM = 152; L_SRANDOM = 153; L_RAND_R = 154; L_ARC4RANDOM = 155;
  L_ARC4RANDOM_UNIFORM = 156; L_ARC4RANDOM_BUF = 157; L_GETENV = 158;
  L_SETENV = 159; L_UNSETENV = 160; L_PUTENV = 161; L_SYSTEM = 162;
  L_REALPATH = 163; L_GETPROGNAME = 164; L_SETPROGNAME = 165;
  L_ISALNUM = 166; L_ISALPHA = 167; L_ISBLANK = 168; L_ISCNTRL = 169;
  L_ISDIGIT = 170; L_ISGRAPH = 171; L_ISLOWER = 172; L_ISPRINT = 173;
  L_ISPUNCT = 174; L_ISSPACE = 175; L_ISUPPER = 176; L_ISXDIGIT = 177;
  L_ISASCII = 178; L_TOLOWER = 179; L_TOUPPER = 180; L___MASKRUNE = 181;
  L_DIGITTOINT = 182; L_SIN = 183; L_COS = 184; L_TAN = 185; L_ASIN = 186;
  L_ACOS = 187; L_ATAN = 188; L_ATAN2 = 189; L_SINH = 190; L_COSH = 191;
  L_TANH = 192; L_ASINH = 193; L_ACOSH = 194; L_ATANH = 195; L_EXP = 196;
  L_EXP2 = 197; L___EXP10 = 198; L_EXPM1 = 199; L_LOG = 200; L_LOG2 = 201;
  L_LOG10 = 202; L_LOG1P = 203; L_POW = 204; L_SQRT = 205; L_CBRT = 206;
  L_HYPOT = 207; L_FLOOR = 208; L_CEIL = 209; L_ROUND = 210; L_TRUNC = 211;
  L_RINT = 212; L_LROUND = 213; L_LRINT = 214; L_FABS = 215; L_FMOD = 216;
  L_REMAINDER = 217; L_FMIN = 218; L_FMAX = 219; L_FDIM = 220; L_LDEXP = 221;
  L_FREXP = 222; L_MODF = 223; L_COPYSIGN = 224; L_NAN = 225;
  L___SINCOS_STRET = 226; L_SINF = 227; L_COSF = 228; L_TANF = 229;
  L_SQRTF = 230; L_POWF = 231; L_EXPF = 232; L_LOGF = 233; L_FLOORF = 234;
  L_CEILF = 235; L_FABSF = 236; L_FMODF = 237; L_ROUNDF = 238;
  L_ATAN2F = 239; L_TIME = 240; L_CLOCK = 241; L_GETTIMEOFDAY = 242;
  L_LOCALTIME = 243; L_LOCALTIME_R = 244; L_MKTIME = 245; L_STRFTIME = 246;
  L_CTIME = 247; L_CTIME_R = 248; L_ASCTIME = 249; L_ASCTIME_R = 250;
  L_DIFFTIME = 251; L_NANOSLEEP = 252; L_SLEEP = 253; L_USLEEP = 254;
  L_CLOCK_GETTIME = 255; L_CLOCK_GETRES = 256; L_MACH_ABSOLUTE_TIME = 257;
  L_MACH_TIMEBASE_INFO = 258; L_TZSET = 259; L_READ = 260; L_WRITE = 261;
  L_OPEN = 262; L_CLOSE = 263; L_LSEEK = 264; L_UNLINK = 265; L_ACCESS = 266;
  L_GETCWD = 267; L_CHDIR = 268; L_MKDIR = 269; L_RMDIR = 270;
  L_GETPID = 271; L_GETPPID = 272; L_GETUID = 273; L_GETGID = 274;
  L_ISATTY = 275; L_SYSCONF = 276; L_DUP = 277; L_DUP2 = 278; L_STAT = 279;
  L_FSTAT = 280; L_FCNTL = 281; L_IOCTL = 282; L_PIPE = 283; L_FORK = 284;
  L_EXECV = 285; L_EXECL = 286; L_EXECLP = 287; L_WAITPID = 288;
  L_GETPAGESIZE = 289; L_GETHOSTNAME = 290; L_UNAME = 291; L_SYSCTL = 292;
  L_SYSCTLBYNAME = 293; L_TCGETATTR = 294; L_TCSETATTR = 295;
  L_CFMAKERAW = 296; L_CFGETOSPEED = 297; L_CFSETOSPEED = 298;
  L_FTRUNCATE = 299; L_TRUNCATE = 300; L_FSYNC = 301; L_CHMOD = 302;
  L_UMASK = 303; L_LINK = 304; L_READLINK = 305; L_GETLOGIN = 306;
  L_GETRLIMIT = 307; L_SETRLIMIT = 308; L_GETRUSAGE = 309; L_KILL = 310;
  L_RAISE = 311; L_SIGNAL = 312; L_SIGACTION = 313; L_SIGEMPTYSET = 314;
  L_SIGFILLSET = 315; L_SIGADDSET = 316; L_SIGDELSET = 317;
  L_SIGISMEMBER = 318; L_SIGPROCMASK = 319; L_ALARM = 320;
  L_GETENTROPY = 321; L_OPENDIR = 322; L_FDOPENDIR = 323; L_READDIR = 324;
  L_READDIR_R = 325; L_CLOSEDIR = 326; L_REWINDDIR = 327; L_TELLDIR = 328;
  L_SEEKDIR = 329; L_DIRFD = 330; L___ERROR = 331; L_SETJMP = 332;
  L_LONGJMP = 333; L_SIGSETJMP = 334; L_SIGLONGJMP = 335;
  L__NSGETENVIRON = 336; L__NSGETARGC = 337; L__NSGETARGV = 338;
  L__NSGETPROGNAME = 339; L__NSGETEXECUTABLEPATH = 340;
  L__NSGETMACHEXECUTEHEADER = 341; L___STACK_CHK_FAIL = 342;
  L___ASSERT_RTN = 343; L___CHKSTK_DARWIN = 344; L_DYLD_STUB_BINDER = 345;
  L__TLV_BOOTSTRAP = 346; L_GETOPT = 347; L_ERR = 348; L_ERRX = 349;
  L_WARN = 350; L_WARNX = 351; L_SETLOCALE = 352; L_LOCALECONV = 353;
  L___MB_CUR_MAX = 354; L_MBTOWC = 355; L_WCTOMB = 356; L_MBLEN = 357;
  L_PTHREAD_MUTEX_LOCK = 358; L_PTHREAD_ONCE = 359; L_PTHREAD_SELF = 360;
  L_PTHREAD_KEY_CREATE = 361; L_PTHREAD_GETSPECIFIC = 362;
  L_PTHREAD_SETSPECIFIC = 363; L_PTHREAD_CREATE = 364; L_PTHREAD_JOIN = 365;
  L_PTHREAD_EQUAL = 366; L_SCHED_YIELD = 367; L__ZNWM = 368; L__ZDLPV = 369;
  L___CXA_PURE_VIRTUAL = 370; L___CXA_GUARD_ACQUIRE = 371;
  L___CXA_GUARD_RELEASE = 372; L___CXA_GUARD_ABORT = 373;
  L__UNWIND_RESUME = 374; L___CXA_ALLOCATE_EXCEPTION = 375;
  L___CXA_THROW = 376; L___CXA_BEGIN_CATCH = 377; L___CXA_END_CATCH = 378;
  L___CXA_FREE_EXCEPTION = 379; L___GXX_PERSONALITY_V0 = 380;
  L___MB_CUR_MAX_L = 381; L_SNPRINTF_L = 382; L_ASPRINTF_L = 383;
  L_VSNPRINTF_L = 384; L_SSCANF_L = 385; L_STRTOD_L = 386; L_STRTOF_L = 387;
  L_STRTOLD = 388; L_STRTOL_L = 389; L_STRTOUL_L = 390; L_STRFTIME_L = 391;
  L_MBTOWC_L = 392; L_MBRTOWC = 393; L_WCRTOMB = 394; L_MBRLEN = 395;
  L_MBSRTOWCS = 396; L_MBSNRTOWCS = 397; L_WCSNRTOMBS = 398;
  L_WCSTOMBS = 399; L_MBSTOWCS = 400; L_BTOWC = 401; L_WCTOB = 402;
  L_NEWLOCALE = 403; L_FREELOCALE = 404; L_USELOCALE = 405; L_CATOPEN = 406;
  L_CATGETS = 407; L_CATCLOSE = 408; L_FPUTWC = 409; L_FGETWC = 410;
  L_UNGETWC = 411; L_WCSLEN = 412; L_WMEMCHR = 413; L_WMEMCPY = 414;
  L_WMEMSET = 415; L_WCSCMP = 416; L_DLOPEN = 417; L_DLSYM = 418;
  L_DLERROR = 419; L_DLCLOSE = 420; L__UNWIND_RAISEEXCEPTION = 421;
  NLIBF = 421;
  D___STDINP = 1001; D___STDOUTP = 1002; D___STDERRP = 1003; D___SF = 1004;
  D___STACK_CHK_GUARD = 1005; D_ENVIRON = 1006; D_NXARGC = 1007;
  D_NXARGV = 1008; D___PROGNAME = 1009; D__DEFAULTRUNELOCALE = 1010;
  D_OPTARG = 1011; D_OPTIND = 1012; D_OPTERR = 1013; D_OPTOPT = 1014;
  D_OPTRESET = 1015; D_TIMEZONE = 1016; D_DAYLIGHT = 1017; D_TZNAME = 1018;
  D__ZTVN10__CXXABIV117__CLASS_TYPE_INFOE = 1019;
  D__ZTVN10__CXXABIV120__SI_CLASS_TYPE_INFOE = 1020;
  D__ZTVN10__CXXABIV121__VMI_CLASS_TYPE_INFOE = 1021;
  D__ZTIST9EXCEPTION = 1022;
  NLIBD = 22;
  NLIBN = 564;
  { noms (sans le _ de tete du C ni le suffixe $INODE64...) }
  LibNm : Array[1..NLIBN] Of String[41] = (
    'printf', 'fprintf', 'sprintf', 'snprintf', 'vprintf', 'vfprintf',
    'vsprintf', 'vsnprintf', 'dprintf', 'vdprintf', 'asprintf', 'vasprintf',
    '__sprintf_chk', '__snprintf_chk', '__vsprintf_chk', '__vsnprintf_chk',
    'puts', 'fputs', 'fputs_unlocked', 'putchar', 'putchar_unlocked',
    'fputc', 'putc', 'putc_unlocked', 'getchar', 'getchar_unlocked', 'fgetc',
    'getc', 'getc_unlocked', 'ungetc', 'fgets', 'gets', 'fopen', 'fdopen',
    'freopen', 'fclose', 'fflush', 'fflush_unlocked', 'fread',
    'fread_unlocked', 'fwrite', 'fwrite_unlocked', 'fseek', 'fseeko',
    'ftell', 'ftello', 'rewind', 'feof', 'feof_unlocked', 'ferror',
    'ferror_unlocked', 'clearerr', 'clearerr_unlocked', 'fileno',
    'fileno_unlocked', 'setvbuf', 'setbuf', 'setlinebuf', 'perror', 'remove',
    'rename', 'tmpfile', 'getline', 'getdelim', 'scanf', 'fscanf', 'sscanf',
    'vscanf', 'vfscanf', 'vsscanf', '__srget', '__swbuf', 'fgetpos',
    'fsetpos', 'flockfile', 'funlockfile', 'ftrylockfile', 'popen', 'pclose',
    'mkstemp', 'mktemp', 'tmpnam', 'strlen', 'strnlen', 'strcpy', 'strncpy',
    'stpcpy', 'stpncpy', 'strcat', 'strncat', 'strcmp', 'strcoll', 'strncmp',
    'strcasecmp', 'strncasecmp', 'strchr', 'index', 'strrchr', 'rindex',
    'strstr', 'strcasestr', 'strdup', 'strndup', 'strtok', 'strtok_r',
    'strsep', 'strspn', 'strcspn', 'strpbrk', 'strerror', 'strerror_r',
    'strsignal', 'strlcpy', 'strlcat', 'strxfrm', 'memcpy', 'memmove',
    'memset', 'memcmp', 'bcmp', 'memchr', 'memrchr', 'memccpy', 'bzero',
    '__bzero', 'bcopy', 'memset_pattern4', 'memset_pattern8',
    'memset_pattern16', '__memcpy_chk', '__memmove_chk', '__memset_chk',
    '__strcpy_chk', '__strncpy_chk', '__strcat_chk', '__strncat_chk',
    '__stpcpy_chk', '__strlcpy_chk', '__strlcat_chk', 'ffs', 'malloc',
    'calloc', 'realloc', 'reallocf', 'free', 'posix_memalign',
    'aligned_alloc', 'valloc', 'malloc_size', 'malloc_good_size', 'exit',
    '_exit', '_Exit', 'abort', 'atexit', '__cxa_atexit', '__cxa_finalize',
    'atoi', 'atol', 'atoll', 'atof', 'strtol', 'strtoll', 'strtoq',
    'strtoimax', 'strtoul', 'strtoull', 'strtouq', 'strtoumax', 'strtod',
    'strtold', 'strtof', 'abs', 'labs', 'llabs', 'imaxabs', 'div', 'ldiv',
    'lldiv', 'qsort', 'qsort_r', 'bsearch', 'rand', 'srand', 'random',
    'srandom', 'rand_r', 'arc4random', 'arc4random_uniform',
    'arc4random_buf', 'getenv', 'setenv', 'unsetenv', 'putenv', 'system',
    'realpath', 'getprogname', 'setprogname', 'isalnum', 'isalpha',
    'isblank', 'iscntrl', 'isdigit', 'isgraph', 'islower', 'isprint',
    'ispunct', 'isspace', 'isupper', 'isxdigit', 'isascii', 'tolower',
    '__tolower', 'toupper', '__toupper', '__maskrune', '__istype',
    'digittoint', 'sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'atan2',
    'sinh', 'cosh', 'tanh', 'asinh', 'acosh', 'atanh', 'exp', 'exp2',
    '__exp10', 'exp10', 'expm1', 'log', 'log2', 'log10', 'log1p', 'pow',
    'sqrt', 'cbrt', 'hypot', 'floor', 'ceil', 'round', 'trunc', 'rint',
    'nearbyint', 'lround', 'llround', 'lrint', 'llrint', 'fabs', 'fmod',
    'remainder', 'fmin', 'fmax', 'fdim', 'ldexp', 'scalbn', 'frexp', 'modf',
    'copysign', 'nan', '__sincos_stret', 'sinf', 'cosf', 'tanf', 'sqrtf',
    'powf', 'expf', 'logf', 'floorf', 'ceilf', 'fabsf', 'fmodf', 'roundf',
    'atan2f', 'time', 'clock', 'gettimeofday', 'localtime', 'gmtime',
    'localtime_r', 'gmtime_r', 'mktime', 'timegm', 'timelocal', 'strftime',
    'ctime', 'ctime_r', 'asctime', 'asctime_r', 'difftime', 'nanosleep',
    'sleep', 'usleep', 'clock_gettime', 'clock_getres', 'mach_absolute_time',
    'mach_timebase_info', 'tzset', 'read', 'read$NOCANCEL', 'write',
    'write$NOCANCEL', 'open', 'open$NOCANCEL', 'close', 'close$NOCANCEL',
    'lseek', 'unlink', 'access', 'getcwd', 'chdir', 'mkdir', 'rmdir',
    'getpid', 'getppid', 'getuid', 'geteuid', 'getgid', 'getegid', 'isatty',
    'sysconf', 'dup', 'dup2', 'stat', 'stat64', 'lstat', 'lstat64', 'fstat',
    'fstat64', 'fcntl', 'ioctl', 'pipe', 'fork', 'vfork', 'execv', 'execve',
    'execvp', 'execl', 'execlp', 'waitpid', 'wait', 'getpagesize',
    'gethostname', 'uname', 'sysctl', 'sysctlbyname', 'tcgetattr',
    'tcsetattr', 'cfmakeraw', 'cfgetospeed', 'cfgetispeed', 'cfsetospeed',
    'cfsetispeed', 'cfsetspeed', 'ftruncate', 'truncate', 'fsync', 'chmod',
    'fchmod', 'lchmod', 'umask', 'link', 'symlink', 'readlink', 'getlogin',
    'getrlimit', 'setrlimit', 'getrusage', 'kill', 'raise', 'signal',
    'sigaction', 'sigemptyset', 'sigfillset', 'sigaddset', 'sigdelset',
    'sigismember', 'sigprocmask', 'pthread_sigmask', 'alarm', 'getentropy',
    'opendir', 'fdopendir', 'readdir', 'readdir_r', 'closedir', 'rewinddir',
    'telldir', 'seekdir', 'dirfd', '__error', 'setjmp', '_setjmp', 'longjmp',
    '_longjmp', 'sigsetjmp', 'siglongjmp', '_NSGetEnviron', '_NSGetArgc',
    '_NSGetArgv', '_NSGetProgname', '_NSGetExecutablePath',
    '_NSGetMachExecuteHeader', '__stack_chk_fail', '__assert_rtn',
    '__chkstk_darwin', 'dyld_stub_binder', '_tlv_bootstrap', 'getopt', 'err',
    'errx', 'warn', 'warnx', 'setlocale', 'localeconv', '__mb_cur_max',
    '___mb_cur_max', 'mbtowc', 'wctomb', 'mblen', 'pthread_mutex_lock',
    'pthread_mutex_unlock', 'pthread_mutex_init', 'pthread_mutex_destroy',
    'pthread_mutex_trylock', 'pthread_mutexattr_init',
    'pthread_mutexattr_destroy', 'pthread_mutexattr_settype',
    'pthread_cond_init', 'pthread_cond_destroy', 'pthread_cond_signal',
    'pthread_cond_broadcast', 'pthread_cond_wait', 'pthread_attr_init',
    'pthread_attr_destroy', 'pthread_detach', 'pthread_rwlock_rdlock',
    'pthread_rwlock_wrlock', 'pthread_rwlock_unlock', 'pthread_rwlock_init',
    'pthread_rwlock_destroy', 'pthread_once', 'pthread_self',
    'pthread_mach_thread_np', 'pthread_key_create', 'pthread_getspecific',
    'pthread_setspecific', 'pthread_create', 'pthread_join', 'pthread_equal',
    'sched_yield', '_Znwm', '_Znam', '_ZnwmRKSt9nothrow_t',
    '_ZnamRKSt9nothrow_t', '_ZdlPv', '_ZdaPv', '_ZdlPvm', '_ZdaPvm',
    '_ZdlPvRKSt9nothrow_t', '_ZdaPvRKSt9nothrow_t', '__cxa_pure_virtual',
    '__cxa_deleted_virtual', '__cxa_guard_acquire', '__cxa_guard_release',
    '__cxa_guard_abort', '_Unwind_Resume', '__cxa_allocate_exception',
    '__cxa_throw', '__cxa_rethrow', '_ZSt9terminatev', '__cxa_begin_catch',
    '__cxa_end_catch', '__cxa_free_exception', '__gxx_personality_v0',
    '__mb_cur_max_l', 'snprintf_l', 'asprintf_l', 'vsnprintf_l', 'sscanf_l',
    'strtod_l', 'strtof_l', 'strtold', 'strtold_l', 'strtol_l', 'strtoll_l',
    'strtoul_l', 'strtoull_l', 'strftime_l', 'mbtowc_l', 'mbrtowc',
    'mbrtowc_l', 'wcrtomb', 'wcrtomb_l', 'mbrlen', 'mbrlen_l', 'mbsrtowcs',
    'mbsrtowcs_l', 'mbsnrtowcs', 'mbsnrtowcs_l', 'wcsnrtombs',
    'wcsnrtombs_l', 'wcstombs', 'mbstowcs', 'btowc', 'wctob', 'newlocale',
    'duplocale', 'freelocale', 'uselocale', 'querylocale', 'catopen',
    'catgets', 'catclose', 'fputwc', 'putwc', 'fgetwc', 'getwc', 'ungetwc',
    'wcslen', 'wmemchr', 'wmemcpy', 'wmemmove', 'wmemset', 'wcscmp',
    'dlopen', 'dlsym', 'dlerror', 'dlclose', '_Unwind_RaiseException',
    '_Unwind_DeleteException', '_Unwind_GetIP',
    '_Unwind_GetLanguageSpecificData', '_Unwind_GetRegionStart',
    '_Unwind_SetGR', '_Unwind_SetIP', '__stdinp', '__stdoutp', '__stderrp',
    '__sF', '__stack_chk_guard', 'environ', 'NXArgc', 'NXArgv', '__progname',
    '_DefaultRuneLocale', 'optarg', 'optind', 'opterr', 'optopt', 'optreset',
    'timezone', 'daylight', 'tzname',
    '_ZTVN10__cxxabiv117__class_type_infoE',
    '_ZTVN10__cxxabiv120__si_class_type_infoE',
    '_ZTVN10__cxxabiv121__vmi_class_type_infoE', '_ZTISt9exception');
  LibId : Array[1..NLIBN] Of Word = (
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 18, 19,
    19, 20, 20, 20, 21, 21, 22, 22, 22, 23, 24, 25, 26, 27, 28, 29, 30, 30,
    31, 31, 32, 32, 33, 34, 35, 36, 37, 38, 38, 39, 39, 40, 40, 41, 41, 42,
    43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60,
    61, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 76,
    77, 78, 79, 80, 80, 81, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92,
    93, 94, 95, 96, 97, 98, 99, 100, 101, 101, 102, 103, 104, 105, 105, 106,
    107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120,
    121, 122, 123, 124, 125, 126, 127, 128, 129, 129, 130, 131, 131, 132,
    133, 134, 135, 136, 137, 137, 138, 139, 139, 139, 139, 140, 140, 140,
    140, 141, 141, 142, 143, 144, 144, 144, 145, 146, 146, 147, 148, 149,
    150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163,
    164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177,
    178, 179, 179, 180, 180, 181, 181, 182, 183, 184, 185, 186, 187, 188,
    189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 198, 199, 200, 201,
    202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 212, 213, 213,
    214, 214, 215, 216, 217, 218, 219, 220, 221, 221, 222, 223, 224, 225,
    226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239,
    240, 241, 242, 243, 243, 244, 244, 245, 245, 245, 246, 247, 248, 249,
    250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 260, 261, 261,
    262, 262, 263, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273,
    273, 274, 274, 275, 276, 277, 278, 279, 279, 279, 279, 280, 280, 281,
    282, 283, 284, 284, 285, 285, 285, 286, 287, 288, 288, 289, 290, 291,
    292, 293, 294, 295, 296, 297, 297, 298, 298, 298, 299, 300, 301, 302,
    302, 302, 303, 304, 304, 305, 306, 307, 308, 309, 310, 311, 312, 313,
    314, 315, 316, 317, 318, 319, 319, 320, 321, 322, 323, 324, 325, 326,
    327, 328, 329, 330, 331, 332, 332, 333, 333, 334, 335, 336, 337, 338,
    339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352,
    353, 354, 354, 355, 356, 357, 358, 358, 358, 358, 358, 358, 358, 358,
    358, 358, 358, 358, 358, 358, 358, 358, 358, 358, 358, 358, 358, 359,
    360, 360, 361, 362, 363, 364, 365, 366, 367, 368, 368, 368, 368, 369,
    369, 369, 369, 369, 369, 370, 370, 371, 372, 373, 374, 375, 376, 376,
    376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 387, 388, 388,
    389, 389, 390, 390, 391, 392, 393, 393, 394, 394, 395, 395, 396, 396,
    397, 397, 398, 398, 399, 400, 401, 402, 403, 403, 404, 405, 405, 406,
    407, 408, 409, 409, 410, 410, 411, 412, 413, 414, 414, 415, 416, 417,
    418, 419, 420, 421, 421, 421, 421, 421, 421, 421, 1001, 1002, 1003, 1004,
    1005, 1006, 1007, 1008, 1009, 1010, 1011, 1012, 1013, 1014, 1015, 1016,
    1017, 1018, 1019, 1020, 1021, 1022);
  { taille des donnees D_* (octets) }
  LibDSz : Array[1..NLIBD] Of Word = (
    8, 8, 8, 456, 8, 8, 8, 8, 8, 4096, 8, 4, 4, 4, 4, 8, 4, 16, 64, 64, 64,
    32);

{ ==================================================================== }
{ libSystem integree : memoire de la bibliotheque, tas, arguments       }
{ ==================================================================== }
{ Un programme macOS appelle les fonctions de /usr/lib/libSystem.B.dylib
  par des pointeurs que dyld remplit. MACHORUN n'a pas de dyld ni de
  libSystem : chaque symbole importe recoit l'adresse d'une "case" de la
  zone LIB_BASE (8 octets : 0Fh 04h, code d'operation libre du x86-64,
  puis le numero de la case). Quand le processeur interprete arrive sur
  une case, LibCall fait le travail de la fonction en Pascal (arguments
  dans RDI RSI RDX RCX R8 R9 et XMM0-XMM7, resultat dans RAX ou XMM0,
  comme l'ABI System V de macOS) puis revient a l'appelant (RET). Les
  variables de la bibliotheque (__stdoutp, __stack_chk_guard,
  _DefaultRuneLocale...) sont rangees dans la zone LIBDATA. }

Const
  LIB_BASE = $7FFF0000;      { cases des fonctions (64 Ko, 8192 cases) }
  LIB_SLOTS = 8192;
  LS_CBRET = 0;              { case de retour d'un rappel (qsort, atexit...) }
  LIBDATA = $3FF00000;       { variables de la bibliotheque (1 Mo) }
  LIBDATA_SIZE = $00100000;
  HEAP_LO = $40000000;       { tas de malloc (640 Mo, pages prises a la demande) }
  HEAP_HI = $68000000;
  MaxUnk = 1024;             { symboles inconnus (nommes a l'appel) }

Var
  LdNext : LongWord;         { prochaine adresse libre de LIBDATA }
  DataAdr : Array[1001..1000 + NLIBD] Of LongWord;
  UnkName : Array[1..MaxUnk] Of String[63];
  NUnk : LongInt;
  NoRet : Boolean;           { la fonction a deja place RIP (longjmp) }
  StopReq : Boolean;         { fin d'un rappel : Run rend la main }
  LibDepth : LongInt;
  ErrnoA : LongWord;         { errno (___error) }
  ImgBase : LongWord;        { en-tete Mach-O en memoire (__mh_execute_header) }
  TlvStart : LongWord;       { debut des variables de fil (__thread_data) }
  GArgc : LongInt;
  GArgv, GEnvp, GApple : LongWord;
  ProgVars : LongWord;

Function LdAlloc(N : LongInt) : LongWord;
Begin
  LdAlloc := LdNext;
  LdNext := (LdNext + LongWord(N) + 15) And $FFFFFFF0;
  If LdNext > LIBDATA + LIBDATA_SIZE Then
  Begin
    ErrLn('MACHORUN : zone des variables de la biblioth'#138'que pleine.');
    HExit(134);
  End;
End;

Procedure SetErrno(E : LongInt);
Begin
  WrD(ErrnoA, E);
End;

{ copie de N octets dans la memoire de l'invite (zones qui se
  recouvrent permises, comme memmove) }
Procedure MoveG(Dst, Src : LongWord; N : Int64);
Var K, A, B : LongInt;
Begin
  If (N <= 0) Or (Dst = Src) Then Exit;
  If (Dst < Src) Or (Dst >= Src + LongWord(N)) Then
  Begin
    While N > 0 Do
    Begin
      K := 4096 - LongInt(Src And 4095);
      A := 4096 - LongInt(Dst And 4095);
      If A < K Then K := A;
      If K > N Then K := LongInt(N);
      Move(Pointer(HA(Src))^, Pointer(HA(Dst))^, K);
      Src := Src + LongWord(K); Dst := Dst + LongWord(K); N := N - K;
    End;
  End
  Else
  Begin
    { vers le haut : de la fin vers le debut }
    Src := Src + LongWord(N); Dst := Dst + LongWord(N);
    While N > 0 Do
    Begin
      A := LongInt((Src - 1) And 4095) + 1;
      B := LongInt((Dst - 1) And 4095) + 1;
      K := A;
      If B < K Then K := B;
      If K > N Then K := LongInt(N);
      Src := Src - LongWord(K); Dst := Dst - LongWord(K);
      Move(Pointer(HA(Src))^, Pointer(HA(Dst))^, K);
      N := N - K;
    End;
  End;
End;

Function GLen(A : LongWord) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While RdB(A + LongWord(N)) <> 0 Do Inc(N);
  GLen := N;
End;

{ rendre les pages de [Lo, Hi) sans retirer la zone (elles reviendront
  remplies de zeros) }
Procedure ReleasePages(Lo, Hi : LongWord);
Var A : LongWord; T : PPgTab;
Begin
  Lo := (Lo + 4095) And $FFFFF000;
  Hi := Hi And $FFFFF000;
  A := Lo;
  While A < Hi Do
  Begin
    T := PgDir[A Shr 22];
    If T <> Nil Then
      If T^[(A Shr 12) And 1023] <> 0 Then
      Begin
        If NFreePg <= High(FreePg) Then
        Begin
          FreePg[NFreePg] := T^[(A Shr 12) And 1023];
          Inc(NFreePg);
        End;
        T^[(A Shr 12) And 1023] := 0;
        Dec(MemPages);
      End;
    A := A + 4096;
  End;
End;

{ ---------------------------------------------------------------- }
{ Tas : en-tete de 16 octets (capacite, marque) devant chaque bloc ;  }
{ listes de blocs libres par classe de taille ; un gros bloc (plus de }
{ 1 Mo) libere rend ses pages.                                        }
{ ---------------------------------------------------------------- }
Const
  HEAP_TAG = $4D48454150;    { 'MHEAP' }
  NCLASS = 140;
Var
  HeapTop : LongWord;
  FreeHd : Array[0..NCLASS] Of LongWord;
  BigFree : LongWord;        { gros blocs libres (liste) }
  HFresh : Boolean;          { le dernier bloc vient du haut du tas (zeros) }

Procedure SizeClass(Size : Int64; Var Cls : LongInt; Var Cap : Int64);
Var P : Int64; L : LongInt;
Begin
  If Size < 16 Then Size := 16;
  If Size <= 2048 Then
  Begin
    Cap := (Size + 15) And Not Int64(15);
    Cls := LongInt(Cap Div 16);
  End
  Else If Size <= 1048576 Then
  Begin
    P := 4096; L := 0;
    While P < Size Do
    Begin
      P := P * 2; Inc(L);
    End;
    Cap := P;
    Cls := 129 + L;
  End
  Else
  Begin
    Cap := (Size + 65535) And Not Int64(65535);
    Cls := 0;                { gros bloc }
  End;
End;

Function GMalloc(Size : Int64) : LongWord;
Var Cls : LongInt; Cap : Int64; P, Prev, Q : LongWord;
Begin
  GMalloc := 0;
  HFresh := False;
  If (Size < 0) Or (Size > HEAP_HI - HEAP_LO) Then Exit;
  SizeClass(Size, Cls, Cap);
  If Cls > 0 Then
  Begin
    P := FreeHd[Cls];
    If P <> 0 Then
    Begin
      FreeHd[Cls] := LongWord(RdQ(P));
      WrQ(P - 8, HEAP_TAG Or 1);
      GMalloc := P;
      Exit;
    End;
  End
  Else
  Begin
    { gros bloc : premier bloc libre assez grand (et pas trop) }
    Prev := 0; Q := BigFree;
    While Q <> 0 Do
    Begin
      If (RdQ(Q - 16) >= Cap) And (RdQ(Q - 16) <= 2 * Cap) Then
      Begin
        If Prev = 0 Then BigFree := LongWord(RdQ(Q)) Else WrQ(Prev, RdQ(Q));
        WrQ(Q - 8, HEAP_TAG Or 1);
        GMalloc := Q;
        Exit;
      End;
      Prev := Q;
      Q := LongWord(RdQ(Q));
    End;
  End;
  If Int64(HeapTop) + 16 + Cap > HEAP_HI Then Exit;
  P := HeapTop + 16;
  WrQ(HeapTop, Cap);
  WrQ(HeapTop + 8, HEAP_TAG Or 1);
  HeapTop := HeapTop + 16 + LongWord(Cap);
  HFresh := True;
  GMalloc := P;
End;

{ bloc aligne sur Al (posix_memalign, aligned_alloc) }
Function GMallocAl(Size, Al : Int64) : LongWord;
Var Cls : LongInt; Cap : Int64; P : LongWord;
Begin
  If Al <= 16 Then
  Begin
    GMallocAl := GMalloc(Size);
    Exit;
  End;
  GMallocAl := 0;
  SizeClass(Size, Cls, Cap);
  P := LongWord(((Int64(HeapTop) + 16 + Al - 1) Div Al) * Al);
  If Int64(P) + Cap > HEAP_HI Then Exit;
  WrQ(P - 16, Cap);
  WrQ(P - 8, HEAP_TAG Or 1);
  HeapTop := P + LongWord(Cap);
  GMallocAl := P;
End;

Function GOurs(P : LongWord) : Boolean;
Begin
  GOurs := (P >= HEAP_LO + 16) And (P < HeapTop) And ((RdQ(P - 8) And Not Int64(1)) = HEAP_TAG);
End;

Function GCap(P : LongWord) : Int64;
Begin
  If GOurs(P) Then GCap := RdQ(P - 16) Else GCap := 0;
End;

Procedure GFree(P : LongWord);
Var Cls : LongInt; Cap : Int64;
Begin
  If P = 0 Then Exit;
  If Not GOurs(P) Or ((RdQ(P - 8) And 1) = 0) Then Exit;   { pas a nous, ou deja libre }
  Cap := RdQ(P - 16);
  WrQ(P - 8, HEAP_TAG);
  SizeClass(Cap, Cls, Cap);
  If Cls > 0 Then
  Begin
    WrQ(P, FreeHd[Cls]);
    FreeHd[Cls] := P;
  End
  Else
  Begin
    ReleasePages(P + 16, P + LongWord(RdQ(P - 16)));
    WrQ(P, BigFree);
    BigFree := P;
  End;
End;

Function GRealloc(P : LongWord; Size : Int64) : LongWord;
Var N : LongWord; Cap, NewCap : Int64; Cls : LongInt;
Begin
  If P = 0 Then
  Begin
    GRealloc := GMalloc(Size);
    Exit;
  End;
  If Not GOurs(P) Then
  Begin
    GRealloc := 0;
    Exit;
  End;
  Cap := RdQ(P - 16);
  If Size <= Cap Then
  Begin
    GRealloc := P;
    Exit;
  End;
  { gros bloc en haut du tas : agrandi sur place }
  SizeClass(Size, Cls, NewCap);
  If (Cls = 0) And (Cap >= 1048576) And (P + LongWord(Cap) = HeapTop) And (Int64(P) + NewCap <= HEAP_HI) Then
  Begin
    WrQ(P - 16, NewCap);
    HeapTop := P + LongWord(NewCap);
    GRealloc := P;
    Exit;
  End;
  N := GMalloc(Size);
  If N <> 0 Then
  Begin
    MoveG(N, P, Cap);
    GFree(P);
  End;
  GRealloc := N;
End;

{ chaine de l'invite -> nouveau bloc du tas }
Function GDupStr(S : String) : LongWord;
Var P : LongWord;
Begin
  P := GMalloc(Length(S) + 1);
  If P <> 0 Then PutGStr(P, S);
  GDupStr := P;
End;

{ ---------------------------------------------------------------- }
{ Arguments d'une fonction : entiers dans RDI RSI RDX RCX R8 R9 puis  }
{ sur la pile, reels dans XMM0-XMM7                                   }
{ ---------------------------------------------------------------- }
Const
  GpReg : Array[0..5] Of Byte = (7, 6, 2, 1, 8, 9);

Type
  TDQ = Record
    Case Integer Of
      0 : (D : Double);
      1 : (Q : Int64);
      2 : (S : Single; S2 : LongWord);
  End;

{ processeur AArch64 (programmes arm64) : registres X0-X30, SP (XR[31]),
  V0-V31, PC, indicateurs NZCV }
Var
  XR : Array[0..31] Of Int64;
  VR : Array[0..31] Of TXmm;
  APC : LongWord;
  FlN, FlZ, FlC, FlV : Boolean;

Procedure ArmRun; Forward;

Function AI(N : LongInt) : Int64;
Begin
  If IsArm Then
  Begin
    If N < 8 Then AI := XR[N]
    Else AI := RdQ(LongWord(XR[31]) + LongWord((N - 8) * 8));
  End
  Else If N < 6 Then AI := C.Q[GpReg[N]]
  Else AI := RdQ(LongWord(C.Q[4]) + 8 + LongWord((N - 6) * 8));
End;

Function AP(N : LongInt) : LongWord;
Begin
  AP := LongWord(AI(N));
End;

{ argument variable I d'une fonction a NFix arguments fixes (ioctl,
  fcntl...) : registre sous x86-64, pile sous arm64 (ABI d'Apple) }
Function VArgP(NFix, I : LongInt) : LongWord;
Begin
  If IsArm Then VArgP := LongWord(RdQ(LongWord(XR[31]) + LongWord((I - NFix) * 8)))
  Else VArgP := LongWord(AI(I));
End;

Function AD(N : LongInt) : LongInt;       { argument int (32 bits signe) }
Begin
  AD := LongInt(AI(N));
End;

Function AF(N : LongInt) : Double;
Begin
  If IsArm Then AF := VR[N].F[0] Else AF := Xmm[N].F[0];
End;

Function AFs(N : LongInt) : Single;
Begin
  If IsArm Then AFs := VR[N].S[0] Else AFs := Xmm[N].S[0];
End;

Procedure RetI(V : Int64);
Begin
  If IsArm Then XR[0] := V Else C.Q[0] := V;
End;

{ second resultat entier (RDX / X1 : ldiv) }
Procedure RetI2(V : Int64);
Begin
  If IsArm Then XR[1] := V Else C.Q[2] := V;
End;

Procedure RetFN(N : LongInt; D : Double);
Begin
  If IsArm Then
  Begin
    VR[N].F[0] := D; VR[N].Q[1] := 0;
  End
  Else
  Begin
    Xmm[N].F[0] := D; Xmm[N].Q[1] := 0;
  End;
End;

Procedure RetF(D : Double);
Begin
  RetFN(0, D);
End;

Procedure RetFs(S : Single);
Begin
  If IsArm Then
  Begin
    VR[0].Q[0] := 0; VR[0].Q[1] := 0;
    VR[0].S[0] := S;
  End
  Else
  Begin
    Xmm[0].Q[0] := 0; Xmm[0].Q[1] := 0;
    Xmm[0].S[0] := S;
  End;
End;

{ long double : x87 (ST0) sous x86-64, double sous arm64 }
Procedure RetLD(X : Extended);
Begin
  If IsArm Then RetF(X) Else FPush(X);
End;

Function QToD(Q : Int64) : Double;
Var T : TDQ;
Begin
  T.Q := Q;
  QToD := T.D;
End;

Function DToQ(D : Double) : Int64;
Var T : TDQ;
Begin
  T.D := D;
  DToQ := T.Q;
End;

{ lire un long double (80 bits) de l'invite }
Function RdExt(A : LongWord) : Extended;
Var E : Extended; K : LongInt; P : PB;
Begin
  E := 0;
  P := PB(TAdr(@E));
  For K := 0 To 9 Do
  Begin
    P^ := RdB(A + LongWord(K));
    P := PB(TAdr(P) + 1);
  End;
  RdExt := E;
End;

Procedure WrExt(A : LongWord; E : Extended);
Var K : LongInt; P : PB;
Begin
  P := PB(TAdr(@E));
  For K := 0 To 9 Do
  Begin
    WrB(A + LongWord(K), P^);
    P := PB(TAdr(P) + 1);
  End;
End;

{ ---------------------------------------------------------------- }
{ Arguments variables (printf...) : appel direct (registres puis      }
{ pile) ou va_list de l'ABI x86-64 (gp_offset, fp_offset,             }
{ overflow_arg_area, reg_save_area)                                   }
{ ---------------------------------------------------------------- }
Type
  TVa = Record
    Gp, Fp : LongInt;
    Ovf, Save : LongWord;
    IsList : Boolean;
  End;

Procedure VaStart(Var V : TVa; NGp, NFp : LongInt);
Begin
  If IsArm Then
  Begin
    { ABI arm64 d'Apple : les arguments variables sont tous sur la pile,
      8 octets chacun }
    V.Gp := 6; V.Fp := 8; V.Ovf := LongWord(XR[31]); V.Save := 0;
    V.IsList := False;
    Exit;
  End;
  V.Gp := NGp; V.Fp := NFp;
  V.Ovf := LongWord(C.Q[4]) + 8;
  If NGp > 6 Then V.Ovf := V.Ovf + LongWord((NGp - 6) * 8);
  V.Save := 0;
  V.IsList := False;
End;

Procedure VaList(Var V : TVa; P : LongWord);
Begin
  If IsArm Then
  Begin
    { va_list d'Apple arm64 : simple pointeur sur les arguments }
    V.Gp := 6; V.Fp := 8; V.Ovf := P; V.Save := 0;
    V.IsList := False;
    Exit;
  End;
  V.Gp := RdD(P); V.Fp := RdD(P + 4);
  V.Ovf := LongWord(RdQ(P + 8)); V.Save := LongWord(RdQ(P + 16));
  V.IsList := True;
End;

Function VaI(Var V : TVa) : Int64;
Begin
  If V.IsList Then
  Begin
    If V.Gp < 48 Then
    Begin
      VaI := RdQ(V.Save + LongWord(V.Gp));
      V.Gp := V.Gp + 8;
      Exit;
    End;
  End
  Else If V.Gp < 6 Then
  Begin
    VaI := C.Q[GpReg[V.Gp]];
    Inc(V.Gp);
    Exit;
  End;
  VaI := RdQ(V.Ovf);
  V.Ovf := V.Ovf + 8;
End;

Function VaF(Var V : TVa) : Double;
Begin
  If V.IsList Then
  Begin
    If V.Fp < 176 Then
    Begin
      VaF := QToD(RdQ(V.Save + LongWord(V.Fp)));
      V.Fp := V.Fp + 16;
      Exit;
    End;
  End
  Else If V.Fp < 8 Then
  Begin
    VaF := Xmm[V.Fp].F[0];
    Inc(V.Fp);
    Exit;
  End;
  VaF := QToD(RdQ(V.Ovf));
  V.Ovf := V.Ovf + 8;
End;

Function VaLD(Var V : TVa) : Extended;
Begin
  If IsArm Then
  Begin
    VaLD := QToD(RdQ(V.Ovf));
    V.Ovf := V.Ovf + 8;
    Exit;
  End;
  V.Ovf := (V.Ovf + 15) And $FFFFFFF0;
  VaLD := RdExt(V.Ovf);
  V.Ovf := V.Ovf + 16;
End;

{ ---------------------------------------------------------------- }
{ Rappel d'une fonction de l'invite (comparaison de qsort, atexit,    }
{ constructeurs C++, main) : l'adresse de retour est la case          }
{ LS_CBRET ; Run s'arrete quand elle est atteinte.                    }
{ ---------------------------------------------------------------- }
Procedure Run; Forward;

Function CallG(Fn : Int64; NA : LongInt; A1, A2, A3, A4, A5 : Int64) : Int64;
Var SaveSp : Int64; SaveRip : LongWord; Sp : LongWord;
    SaveBr : Boolean; SaveBt : LongWord; SaveIP, SaveIP0 : TAdr; SaveLr : Int64;
Begin
  If IsArm Then
  Begin
    SaveSp := XR[31]; SaveRip := APC; SaveLr := XR[30];
    XR[31] := (SaveSp - 256) And Not Int64(15);
    XR[0] := A1; XR[1] := A2; XR[2] := A3; XR[3] := A4; XR[4] := A5;
    XR[30] := LIB_BASE + LS_CBRET * 8;
    APC := LongWord(Fn);
    Inc(LibDepth);
    ArmRun;
    Dec(LibDepth);
    CallG := XR[0];
    XR[31] := SaveSp; APC := SaveRip; XR[30] := SaveLr;
    Exit;
  End;
  SaveSp := C.Q[4]; SaveRip := Rip;
  SaveBr := Branch; SaveBt := BrTarget; SaveIP := IP; SaveIP0 := IP0;
  Sp := ((LongWord(SaveSp) - 256) And $FFFFFFF0) - 8;
  WrQ(Sp, LIB_BASE + LS_CBRET * 8);
  C.Q[4] := Sp;
  C.Q[7] := A1; C.Q[6] := A2; C.Q[2] := A3; C.Q[1] := A4; C.Q[8] := A5;
  C.Q[0] := 0;
  Rip := LongWord(Fn);
  Inc(LibDepth);
  Run;
  Dec(LibDepth);
  CallG := C.Q[0];
  C.Q[4] := SaveSp; Rip := SaveRip;
  Branch := SaveBr; BrTarget := SaveBt; IP := SaveIP; IP0 := SaveIP0;
End;

{ ==================================================================== }
{ Flux de stdio (FILE)                                                  }
{ ==================================================================== }
{ Un FILE de macOS fait 152 octets ; ceux de MACHORUN sont dans LIBDATA
  (_p, _r et _w a zero : les macros getc_unlocked / putc_unlocked de
  stdio.h appellent alors __srget et __swbuf ; _file contient le
  descripteur). Le tampon de chaque flux (4 Ko) est aussi dans LIBDATA. }
Const
  MaxStrm = 32;
  FILESZ = 152;
  SBUFSZ = 4096;

Type
  TStrm = Record
    Used, CanR, CanW, Eof, Err : Boolean;
    Fd, Pos, Len, Mode, BufMode, Ung : LongInt;   { Mode 0 libre, 1 lecture, 2 ecriture }
    Buf : LongWord;
    Tmp : String[79];
  End;

Var
  Strm : Array[0..MaxStrm - 1] Of TStrm;
  LdFile : LongWord;

Function FileAdr(S : LongInt) : LongWord;
Begin
  FileAdr := LdFile + LongWord(S * FILESZ);
End;

Function StrmOf(A : LongWord) : LongInt;
Var K : LongInt;
Begin
  StrmOf := -1;
  If (A < LdFile) Or (A >= LdFile + MaxStrm * FILESZ) Then Exit;
  K := LongInt(A - LdFile);
  If K Mod FILESZ <> 0 Then Exit;
  K := K Div FILESZ;
  If Strm[K].Used Then StrmOf := K;
End;

Procedure SetupFile(S, Fd : LongInt; R, W : Boolean);
Var A : LongWord;
Begin
  Strm[S].Used := True; Strm[S].Fd := Fd;
  Strm[S].CanR := R; Strm[S].CanW := W;
  Strm[S].Eof := False; Strm[S].Err := False;
  Strm[S].Pos := 0; Strm[S].Len := 0; Strm[S].Mode := 0;
  Strm[S].Ung := -1; Strm[S].Tmp := '';
  Strm[S].BufMode := 0;
  If FdOk(Fd) And FdIsCon(Fd) Then Strm[S].BufMode := 1;
  If Fd = 2 Then Strm[S].BufMode := 2;
  A := FileAdr(S);
  FillGuest(A, 0, FILESZ);
  WrW(A + 16, 4);                 { _flags }
  WrW(A + 18, Fd);                { _file }
  WrQ(A + 48, A);                 { _cookie }
End;

Function SFlush(S : LongInt) : LongInt;
Var W, Done : Int64;
Begin
  SFlush := 0;
  If Strm[S].Mode = 2 Then
  Begin
    Done := 0;
    While Done < Strm[S].Len Do
    Begin
      W := SysWrite(Strm[S].Fd, Strm[S].Buf + LongWord(Done), Strm[S].Len - Done);
      If W <= 0 Then
      Begin
        Strm[S].Err := True;
        If W < 0 Then SetErrno(LongInt(-W));
        SFlush := -1;
        Break;
      End;
      Done := Done + W;
    End;
    Strm[S].Len := 0; Strm[S].Pos := 0; Strm[S].Mode := 0;
  End
  Else If Strm[S].Mode = 1 Then
  Begin
    { lecture : les octets lus d'avance sont rendus au fichier }
    If (Strm[S].Len > Strm[S].Pos) And FdOk(Strm[S].Fd) And (Fds[Strm[S].Fd].Kind = FK_FILE) Then
      SysLseek(Strm[S].Fd, -(Strm[S].Len - Strm[S].Pos), 1);
    Strm[S].Len := 0; Strm[S].Pos := 0; Strm[S].Mode := 0;
  End;
End;

Procedure FlushAll;
Var K : LongInt;
Begin
  For K := 0 To MaxStrm - 1 Do
    If Strm[K].Used And (Strm[K].Mode = 2) Then SFlush(K);
End;

{ avant une lecture au clavier : vider les sorties vers l'ecran }
Procedure FlushCon;
Var K : LongInt;
Begin
  For K := 0 To MaxStrm - 1 Do
    If Strm[K].Used And (Strm[K].Mode = 2) And (Strm[K].BufMode > 0) Then SFlush(K);
End;

Function SPutc(S, B : LongInt) : LongInt;
Begin
  If Not Strm[S].CanW Then
  Begin
    Strm[S].Err := True;
    SetErrno(EBADF);
    SPutc := -1;
    Exit;
  End;
  If Strm[S].Mode = 1 Then SFlush(S);
  Strm[S].Mode := 2;
  WrB(Strm[S].Buf + LongWord(Strm[S].Len), B);
  Inc(Strm[S].Len);
  SPutc := B And 255;
  If (Strm[S].Len >= SBUFSZ) Or (Strm[S].BufMode = 2) Or ((Strm[S].BufMode = 1) And ((B And 255) = 10)) Then
    If SFlush(S) < 0 Then SPutc := -1;
End;

{ ecrire N octets de l'invite (A) dans le flux ; rend le nombre ecrit }
Function SWrite(S : LongInt; A : LongWord; N : Int64) : Int64;
Var K : Int64; W : Int64;
Begin
  SWrite := 0;
  If N <= 0 Then Exit;
  If Not Strm[S].CanW Then
  Begin
    Strm[S].Err := True;
    SetErrno(EBADF);
    Exit;
  End;
  If (N >= SBUFSZ) And (Strm[S].BufMode <> 1) Then
  Begin
    If SFlush(S) < 0 Then Exit;
    If Strm[S].Mode = 1 Then SFlush(S);
    K := 0;
    While K < N Do
    Begin
      W := SysWrite(Strm[S].Fd, A + LongWord(K), N - K);
      If W <= 0 Then
      Begin
        Strm[S].Err := True;
        Break;
      End;
      K := K + W;
    End;
    SWrite := K;
    Exit;
  End;
  K := 0;
  While K < N Do
  Begin
    If SPutc(S, RdB(A + LongWord(K))) < 0 Then Break;
    Inc(K);
  End;
  SWrite := K;
End;

Function SGetc(S : LongInt) : LongInt;
Var R : Int64;
Begin
  If Strm[S].Ung >= 0 Then
  Begin
    SGetc := Strm[S].Ung;
    Strm[S].Ung := -1;
    Exit;
  End;
  SGetc := -1;
  If Not Strm[S].CanR Then
  Begin
    Strm[S].Err := True;
    SetErrno(EBADF);
    Exit;
  End;
  If Strm[S].Mode = 2 Then SFlush(S);
  Strm[S].Mode := 1;
  If Strm[S].Pos >= Strm[S].Len Then
  Begin
    If FdOk(Strm[S].Fd) And FdIsCon(Strm[S].Fd) Then FlushCon;
    R := SysRead(Strm[S].Fd, Strm[S].Buf, SBUFSZ);
    Strm[S].Pos := 0; Strm[S].Len := 0;
    If R <= 0 Then
    Begin
      If R = 0 Then Strm[S].Eof := True
      Else
      Begin
        Strm[S].Err := True;
        SetErrno(LongInt(-R));
      End;
      Exit;
    End;
    Strm[S].Len := LongInt(R);
  End;
  SGetc := RdB(Strm[S].Buf + LongWord(Strm[S].Pos));
  Inc(Strm[S].Pos);
End;

Function SUngetc(S, Ch : LongInt) : LongInt;
Begin
  If Ch < 0 Then
  Begin
    SUngetc := -1;
    Exit;
  End;
  Strm[S].Ung := Ch And 255;
  Strm[S].Eof := False;
  SUngetc := Ch And 255;
End;

{ lire N octets dans l'invite (A) ; rend le nombre lu }
Function SRead(S : LongInt; A : LongWord; N : Int64) : Int64;
Var K, J : Int64; Ch : LongInt; R : Int64;
Begin
  K := 0;
  While K < N Do
  Begin
    { gros bloc et tampon vide : lu directement }
    If (Strm[S].Ung < 0) And (Strm[S].Pos >= Strm[S].Len) And (N - K >= SBUFSZ) And Strm[S].CanR And
       Not (FdOk(Strm[S].Fd) And FdIsCon(Strm[S].Fd)) Then
    Begin
      If Strm[S].Mode = 2 Then SFlush(S);
      Strm[S].Mode := 1;
      R := SysRead(Strm[S].Fd, A + LongWord(K), N - K);
      If R <= 0 Then
      Begin
        If R = 0 Then Strm[S].Eof := True Else Strm[S].Err := True;
        Break;
      End;
      K := K + R;
      Continue;
    End;
    If (Strm[S].Ung < 0) And (Strm[S].Pos < Strm[S].Len) Then
    Begin
      J := Strm[S].Len - Strm[S].Pos;
      If J > N - K Then J := N - K;
      MoveG(A + LongWord(K), Strm[S].Buf + LongWord(Strm[S].Pos), J);
      Strm[S].Pos := Strm[S].Pos + LongInt(J);
      K := K + J;
      Continue;
    End;
    Ch := SGetc(S);
    If Ch < 0 Then Break;
    WrB(A + LongWord(K), Ch);
    Inc(K);
  End;
  SRead := K;
End;

Function SSeek(S : LongInt; Ofs : Int64; Wh : LongInt) : LongInt;
Var R : Int64;
Begin
  If Strm[S].Mode = 1 Then
  Begin
    If Wh = 1 Then
    Begin
      Ofs := Ofs - (Strm[S].Len - Strm[S].Pos);
      If Strm[S].Ung >= 0 Then Ofs := Ofs - 1;
    End;
    Strm[S].Pos := 0; Strm[S].Len := 0; Strm[S].Mode := 0;
  End
  Else If SFlush(S) < 0 Then
  Begin
    SSeek := -1;
    Exit;
  End;
  Strm[S].Ung := -1;
  Strm[S].Eof := False;
  R := SysLseek(Strm[S].Fd, Ofs, Wh);
  If R < 0 Then
  Begin
    SetErrno(LongInt(-R));
    SSeek := -1;
  End
  Else SSeek := 0;
End;

Function STell(S : LongInt) : Int64;
Var R : Int64;
Begin
  R := SysLseek(Strm[S].Fd, 0, 1);
  If R < 0 Then
  Begin
    SetErrno(LongInt(-R));
    STell := -1;
    Exit;
  End;
  If Strm[S].Mode = 1 Then
  Begin
    R := R - (Strm[S].Len - Strm[S].Pos);
    If Strm[S].Ung >= 0 Then R := R - 1;
  End
  Else If Strm[S].Mode = 2 Then R := R + Strm[S].Len;
  STell := R;
End;

{ ouvrir un flux : Md = mode de fopen ; rend l'adresse du FILE ou 0 }
Function SOpen(Path, Md : String; Reuse : LongInt) : LongWord;
Var S, Fl, F : LongInt; R, W : Boolean; Res : Int64;
Begin
  SOpen := 0;
  S := Reuse;
  If S < 0 Then
  Begin
    S := 3;
    While (S < MaxStrm) And Strm[S].Used Do Inc(S);
    If S >= MaxStrm Then
    Begin
      SetErrno(EMFILE);
      Exit;
    End;
  End;
  If Md = '' Then Md := 'r';
  R := False; W := False;
  Case Md[1] Of
    'r' : Begin Fl := 0; R := True; End;
    'w' : Begin Fl := 1 Or $40 Or $200; W := True; End;
    'a' : Begin Fl := 1 Or $40 Or $400; W := True; End;
  Else
    Begin
      SetErrno(EINVAL);
      Exit;
    End;
  End;
  If Pos('+', Md) > 0 Then
  Begin
    Fl := (Fl And Not 3) Or 2;
    R := True; W := True;
  End;
  If Pos('x', Md) > 0 Then Fl := Fl Or $80;
  Res := SysOpen(OsPath(Path), Fl);
  If Res < 0 Then
  Begin
    SetErrno(LongInt(-Res));
    Exit;
  End;
  F := LongInt(Res);
  If Fds[F].Kind = FK_DIR Then
  Begin
    SysClose(F);
    SetErrno(EISDIR);
    Exit;
  End;
  SetupFile(S, F, R, W);
  SOpen := FileAdr(S);
End;

Function SClose(S : LongInt) : LongInt;
Begin
  SClose := SFlush(S);
  If Strm[S].Fd >= 0 Then SysClose(Strm[S].Fd);
  If Strm[S].Tmp <> '' Then HDelete(Strm[S].Tmp);
  Strm[S].Used := False;
End;

{ ==================================================================== }
{ printf : moteur de mise en forme                                      }
{ ==================================================================== }

Const
  SK_STREAM = 0; SK_MEM = 1; SK_COUNT = 2;

Var
  SinkK, SinkS : LongInt;
  SinkA : LongWord;
  SinkMax, SinkN : Int64;
  FmB : Array[0..1279] Of Char;           { nombre en cours de mise en forme }
  FBLen : LongInt;

Procedure OutB(B : LongInt);
Begin
  Case SinkK Of
    SK_STREAM : SPutc(SinkS, B);
    SK_MEM : If SinkN < SinkMax - 1 Then WrB(SinkA + LongWord(SinkN), B);
  End;
  Inc(SinkN);
End;

Procedure OutS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do OutB(Ord(S[K]));
End;

Procedure OutPad(N : LongInt; Ch : Char);
Begin
  While N > 0 Do
  Begin
    OutB(Ord(Ch));
    Dec(N);
  End;
End;

Procedure FBAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If FBLen < High(FmB) Then
    Begin
      FmB[FBLen] := S[K];
      Inc(FBLen);
    End;
End;

Procedure FBCh(Ch : Char);
Begin
  If FBLen < High(FmB) Then
  Begin
    FmB[FBLen] := Ch;
    Inc(FBLen);
  End;
End;

Procedure FBZeros(N : LongInt);
Begin
  While N > 0 Do
  Begin
    FBCh('0');
    Dec(N);
  End;
End;

{ entier sans signe en base B }
Function UStr(V : Int64; B : LongInt; Up : Boolean) : String;
Const Dl : String[16] = '0123456789abcdef'; Du : String[16] = '0123456789ABCDEF';
Var S : String; Q, R : Int64;
Begin
  S := '';
  Repeat
    UDiv128(0, V, B, Q, R);
    If Up Then S := Du[R + 1] + S Else S := Dl[R + 1] + S;
    V := Q;
  Until V = 0;
  UStr := S;
End;

{ 10^N en precision etendue (exacte jusqu'a 10^27) }
Function Pow10X(N : LongInt) : Extended;
Var R, B : Extended; Neg : Boolean;
Begin
  Neg := N < 0;
  If Neg Then N := -N;
  R := 1.0; B := 10.0;
  While N > 0 Do
  Begin
    If Odd(N) Then R := R * B;
    B := B * B;
    N := N Shr 1;
  End;
  If Neg Then Pow10X := 1.0 / R Else Pow10X := R;
End;

Function Pow10I(N : LongInt) : Int64;
Var R : Int64;
Begin
  R := 1;
  While N > 0 Do
  Begin
    R := R * 10;
    Dec(N);
  End;
  Pow10I := R;
End;

{ V * 10^K avec un seul arrondi }
Function Scale10(V : Extended; K : LongInt) : Extended;
Begin
  If K >= 0 Then Scale10 := V * Pow10X(K) Else Scale10 := V / Pow10X(-K);
End;

Function FloorLog10(V : Extended) : LongInt;
Begin
  FloorLog10 := LongInt(ExtToI64(Ln(V) * 0.43429448190325182765, $077F));
End;

{ NSig chiffres significatifs arrondis de V > 0 et exposant decimal du
  premier chiffre }
Procedure FDig(V : Extended; NSig : LongInt; Var D : String; Var E : LongInt);
Var R : Int64; K : LongInt;
Begin
  If NSig > 18 Then NSig := 18;
  If NSig < 1 Then NSig := 1;
  E := FloorLog10(V);
  For K := 1 To 4 Do
  Begin
    R := ExtToI64(Scale10(V, NSig - 1 - E), $037F);
    If R >= Pow10I(NSig) Then Inc(E)
    Else If R < Pow10I(NSig - 1) Then Dec(E)
    Else Break;
  End;
  If R >= Pow10I(NSig) Then R := Pow10I(NSig - 1);
  D := IStr(R);
End;

Procedure FmtE(V : Extended; Prec : LongInt; Up, Alt : Boolean);
Var D : String; E, K : LongInt;
Begin
  If V = 0 Then
  Begin
    D := '0'; E := 0;
  End
  Else FDig(V, Prec + 1, D, E);
  FBCh(D[1]);
  If (Prec > 0) Or Alt Then FBCh('.');
  For K := 2 To Prec + 1 Do
    If K <= Length(D) Then FBCh(D[K]) Else FBCh('0');
  If Up Then FBCh('E') Else FBCh('e');
  If E < 0 Then
  Begin
    FBCh('-'); E := -E;
  End
  Else FBCh('+');
  If E < 10 Then FBCh('0');
  FBAdd(IStr(E));
End;

Procedure FmtF(V : Extended; Prec : LongInt; Alt : Boolean);
Var D : String; E, NS, K, L : LongInt; R : Int64;
Begin
  If V = 0 Then
  Begin
    FBCh('0');
    If (Prec > 0) Or Alt Then FBCh('.');
    FBZeros(Prec);
    Exit;
  End;
  E := FloorLog10(V);
  NS := E + 1 + Prec;
  If NS <= 18 Then
  Begin
    R := ExtToI64(Scale10(V, Prec), $037F);
    D := IStr(R);
    While Length(D) <= Prec Do D := '0' + D;
    L := Length(D) - Prec;
    For K := 1 To L Do FBCh(D[K]);
    If (Prec > 0) Or Alt Then FBCh('.');
    For K := L + 1 To Length(D) Do FBCh(D[K]);
  End
  Else
  Begin
    FDig(V, 18, D, E);
    If E >= 0 Then
    Begin
      For K := 1 To E + 1 Do
        If K <= 18 Then FBCh(D[K]) Else FBCh('0');
      If (Prec > 0) Or Alt Then FBCh('.');
      For K := E + 2 To E + 1 + Prec Do
        If K <= 18 Then FBCh(D[K]) Else FBCh('0');
    End
    Else
    Begin
      FBCh('0');
      If (Prec > 0) Or Alt Then FBCh('.');
      L := 0;
      For K := 1 To -E - 1 Do
        If L < Prec Then
        Begin
          FBCh('0'); Inc(L);
        End;
      For K := 1 To 18 Do
        If L < Prec Then
        Begin
          FBCh(D[K]); Inc(L);
        End;
      FBZeros(Prec - L);
    End;
  End;
End;

Procedure FmtG(V : Extended; Prec : LongInt; Up, Alt : Boolean);
Var D : String; X, K, Start : LongInt;
Begin
  If Prec = 0 Then Prec := 1;
  If V = 0 Then X := 0 Else FDig(V, Prec, D, X);
  Start := FBLen;
  If (X < Prec) And (X >= -4) Then FmtF(V, Prec - 1 - X, Alt)
  Else FmtE(V, Prec - 1, Up, Alt);
  If Not Alt Then
  Begin
    { retirer les zeros de fin de la partie decimale }
    K := Start;
    While (K < FBLen) And (FmB[K] <> '.') Do Inc(K);
    If K < FBLen Then
    Begin
      X := K;
      While (X < FBLen) And (FmB[X] <> 'e') And (FmB[X] <> 'E') Do Inc(X);
      { [K, X) : partie decimale avec le point }
      Start := X;
      While (Start > K + 1) And (FmB[Start - 1] = '0') Do Dec(Start);
      If Start = K + 1 Then Start := K;
      { decaler l'exposant }
      For K := X To FBLen - 1 Do
      Begin
        FmB[Start] := FmB[K]; Inc(Start);
      End;
      FBLen := Start;
    End;
  End;
End;

{ %a : reel en hexadecimal (0x1.8p+1) }
Procedure FmtA(Q : Int64; Prec : LongInt; Up : Boolean);
Var E : LongInt; M : Int64; S : String; K : LongInt;
Begin
  E := LongInt((Q Shr 52) And $7FF);
  M := Q And $FFFFFFFFFFFFF;
  If (E = 0) And (M = 0) Then
  Begin
    S := '0x0';
    If Prec > 0 Then
    Begin
      S := S + '.';
      For K := 1 To Prec Do S := S + '0';
    End;
    S := S + 'p+0';
  End
  Else
  Begin
    If E = 0 Then E := -1022 Else E := E - 1023;
    S := UStr(M, 16, Up);
    While Length(S) < 13 Do S := '0' + S;
    If Prec < 0 Then
    Begin
      While (Length(S) > 0) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
    End
    Else If Prec < 13 Then S := Copy(S, 1, Prec)
    Else While Length(S) < Prec Do S := S + '0';
    If (Q Shr 52) And $7FF = 0 Then S := '0x0.' + S Else
    If S <> '' Then S := '0x1.' + S Else S := '0x1';
    If E >= 0 Then S := S + 'p+' + IStr(E) Else S := S + 'p' + IStr(E);
  End;
  If Up Then
    For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  FBAdd(S);
End;

{ sortie d'un champ : prefixe (signe, 0x), zeros, corps (FB), largeur }
Procedure OutField(Pfx : String; Zeros, Width : LongInt; Left, ZPad : Boolean);
Var Total, K : LongInt;
Begin
  Total := Length(Pfx) + Zeros + FBLen;
  If ZPad And Not Left And (Width > Total) Then
  Begin
    Zeros := Zeros + Width - Total;
    Total := Width;
  End;
  If Not Left Then OutPad(Width - Total, ' ');
  OutS(Pfx);
  OutPad(Zeros, '0');
  For K := 0 To FBLen - 1 Do OutB(Ord(FmB[K]));
  If Left Then OutPad(Width - Total, ' ');
End;

{ UTF-8 d'un caractere large }
Procedure OutWc(W : LongInt);
Begin
  If W < $80 Then OutB(W)
  Else If W < $800 Then
  Begin
    OutB($C0 Or (W Shr 6)); OutB($80 Or (W And $3F));
  End
  Else If W < $10000 Then
  Begin
    OutB($E0 Or (W Shr 12)); OutB($80 Or ((W Shr 6) And $3F)); OutB($80 Or (W And $3F));
  End
  Else
  Begin
    OutB($F0 Or (W Shr 18)); OutB($80 Or ((W Shr 12) And $3F));
    OutB($80 Or ((W Shr 6) And $3F)); OutB($80 Or (W And $3F));
  End;
End;

Procedure DoFormat(Fmt : LongWord; Var V : TVa);
Var Ch, Width, Prec, Lm, K, N : LongInt; Left, Plus, Space, Alt, ZPad : Boolean;
    Iv : Int64; Neg : Boolean; Pfx, Body : String; A : LongWord; X : Extended;
    T : TDQ; Up : Boolean; Ex : LongInt;
Begin
  Repeat
    Ch := RdB(Fmt); Inc(Fmt);
    If Ch = 0 Then Break;
    If Ch <> Ord('%') Then
    Begin
      OutB(Ch);
      Continue;
    End;
    Left := False; Plus := False; Space := False; Alt := False; ZPad := False;
    Repeat
      Ch := RdB(Fmt);
      Case Chr(Ch) Of
        '-' : Left := True;
        '+' : Plus := True;
        ' ' : Space := True;
        '#' : Alt := True;
        '0' : ZPad := True;
        '''' : ;
      Else
        Break;
      End;
      Inc(Fmt);
    Until False;
    Width := 0;
    If Ch = Ord('*') Then
    Begin
      Width := LongInt(VaI(V)); Inc(Fmt);
      If Width < 0 Then
      Begin
        Left := True; Width := -Width;
      End;
    End
    Else
      While (RdB(Fmt) >= 48) And (RdB(Fmt) <= 57) Do
      Begin
        Width := Width * 10 + RdB(Fmt) - 48; Inc(Fmt);
      End;
    Prec := -1;
    If RdB(Fmt) = Ord('.') Then
    Begin
      Inc(Fmt);
      Prec := 0;
      If RdB(Fmt) = Ord('*') Then
      Begin
        Prec := LongInt(VaI(V)); Inc(Fmt);
        If Prec < 0 Then Prec := -1;
      End
      Else
        While (RdB(Fmt) >= 48) And (RdB(Fmt) <= 57) Do
        Begin
          Prec := Prec * 10 + RdB(Fmt) - 48; Inc(Fmt);
        End;
    End;
    { longueur : 1 hh, 2 h, 4 rien, 8 l ll q j z t, 10 L }
    Lm := 4;
    Repeat
      Ch := RdB(Fmt);
      Case Chr(Ch) Of
        'h' : If Lm = 2 Then Lm := 1 Else Lm := 2;
        'l', 'q', 'j', 'z', 't' : Lm := 8;
        'L' : Lm := 10;
      Else
        Break;
      End;
      Inc(Fmt);
    Until False;
    Inc(Fmt);
    FBLen := 0;
    Up := (Ch >= 65) And (Ch <= 90);
    Case Chr(Ch) Of
      'd', 'i', 'D' :
        Begin
          If Ch = Ord('D') Then Lm := 8;
          Iv := VaI(V);
          If Lm < 8 Then Iv := SX(Iv, Lm);
          Neg := Iv < 0;
          If Neg Then
          Begin
            If Iv = Int64($8000000000000000) Then Body := '9223372036854775808'
            Else Body := IStr(-Iv);
          End
          Else Body := IStr(Iv);
          If (Prec = 0) And (Iv = 0) Then Body := '';
          If Neg Then Pfx := '-' Else If Plus Then Pfx := '+' Else If Space Then Pfx := ' ' Else Pfx := '';
          FBAdd(Body);
          N := 0;
          If Prec > Length(Body) Then N := Prec - Length(Body);
          OutField(Pfx, N, Width, Left, ZPad And (Prec < 0));
        End;
      'u', 'o', 'x', 'X', 'U', 'O' :
        Begin
          If (Ch = Ord('U')) Or (Ch = Ord('O')) Then Lm := 8;
          Iv := VaI(V);
          If Lm < 8 Then Iv := ZX(Iv, Lm);
          Case Chr(Ch) Of
            'o', 'O' : Body := UStr(Iv, 8, False);
            'x' : Body := UStr(Iv, 16, False);
            'X' : Body := UStr(Iv, 16, True);
          Else
            Body := UStr(Iv, 10, False);
          End;
          If (Prec = 0) And (Iv = 0) Then Body := '';
          Pfx := '';
          N := 0;
          If Prec > Length(Body) Then N := Prec - Length(Body);
          If Alt And (Iv <> 0) Then
          Begin
            If Ch = Ord('x') Then Pfx := '0x' Else If Ch = Ord('X') Then Pfx := '0X';
          End;
          If Alt And ((Ch = Ord('o')) Or (Ch = Ord('O'))) And (N = 0) And ((Body = '') Or (Body[1] <> '0')) Then N := 1;
          FBAdd(Body);
          OutField(Pfx, N, Width, Left, ZPad And (Prec < 0));
        End;
      'p' :
        Begin
          Iv := VaI(V);
          FBAdd(UStr(Iv, 16, False));
          OutField('0x', 0, Width, Left, False);
        End;
      'c', 'C' :
        Begin
          Iv := VaI(V);
          If (Lm = 8) Or (Ch = Ord('C')) Then
          Begin
            If Not Left Then OutPad(Width - 1, ' ');
            OutWc(LongInt(Iv));
            If Left Then OutPad(Width - 1, ' ');
          End
          Else
          Begin
            FBCh(Chr(Iv And 255));
            OutField('', 0, Width, Left, False);
          End;
        End;
      's', 'S' :
        Begin
          A := LongWord(VaI(V));
          If (Lm = 8) Or (Ch = Ord('S')) Then
          Begin
            { chaine large (wchar_t de 4 octets) : sortie en UTF-8 }
            N := 0;
            If A <> 0 Then
              While (RdD(A + LongWord(N * 4)) <> 0) And ((Prec < 0) Or (N < Prec)) Do Inc(N);
            If Not Left Then OutPad(Width - N, ' ');
            For K := 0 To N - 1 Do OutWc(LongInt(RdD(A + LongWord(K * 4))));
            If Left Then OutPad(Width - N, ' ');
          End
          Else If A = 0 Then
          Begin
            FBAdd('(null)');
            If (Prec >= 0) And (Prec < FBLen) Then FBLen := Prec;
            OutField('', 0, Width, Left, False);
          End
          Else
          Begin
            N := 0;
            While ((Prec < 0) Or (N < Prec)) And (RdB(A + LongWord(N)) <> 0) Do Inc(N);
            If Not Left Then OutPad(Width - N, ' ');
            For K := 0 To N - 1 Do OutB(RdB(A + LongWord(K)));
            If Left Then OutPad(Width - N, ' ');
          End;
        End;
      'f', 'F', 'e', 'E', 'g', 'G', 'a', 'A' :
        Begin
          If Lm = 10 Then
          Begin
            X := VaLD(V);
            T.D := X;
          End
          Else
          Begin
            T.D := VaF(V);
            X := T.D;
          End;
          Neg := T.Q < 0;
          Ex := LongInt((T.Q Shr 52) And $7FF);
          If Neg Then Pfx := '-' Else If Plus Then Pfx := '+' Else If Space Then Pfx := ' ' Else Pfx := '';
          If Ex = $7FF Then
          Begin
            If (T.Q And $FFFFFFFFFFFFF) <> 0 Then
            Begin
              If Up Then FBAdd('NAN') Else FBAdd('nan');
            End
            Else If Up Then FBAdd('INF') Else FBAdd('inf');
            OutField(Pfx, 0, Width, Left, False);
          End
          Else
          Begin
            If X < 0 Then X := -X;
            Case Chr(Ch) Of
              'f', 'F' : Begin If Prec < 0 Then Prec := 6; FmtF(X, Prec, Alt); End;
              'e', 'E' : Begin If Prec < 0 Then Prec := 6; FmtE(X, Prec, Up, Alt); End;
              'g', 'G' : Begin If Prec < 0 Then Prec := 6; FmtG(X, Prec, Up, Alt); End;
            Else
              FmtA(T.Q And $7FFFFFFFFFFFFFFF, Prec, Up);
            End;
            OutField(Pfx, 0, Width, Left, ZPad);
          End;
        End;
      'n' :
        Begin
          A := LongWord(VaI(V));
          Case Lm Of
            1 : WrB(A, LongInt(SinkN));
            2 : WrW(A, LongInt(SinkN));
            8 : WrQ(A, SinkN);
          Else
            WrD(A, LongWord(SinkN));
          End;
        End;
      '%' : OutB(Ord('%'));
    Else
      Begin
        { conversion inconnue : recopiee }
        OutB(Ord('%'));
        If Ch <> 0 Then OutB(Ch) Else Dec(Fmt);
      End;
    End;
  Until False;
End;

{ printf vers un flux ; rend le nombre d'octets }
Function VFmtStream(S : LongInt; Fmt : LongWord; Var V : TVa) : Int64;
Var Sk, Ss : LongInt; Sn : Int64;
Begin
  Sk := SinkK; Ss := SinkS; Sn := SinkN;
  SinkK := SK_STREAM; SinkS := S; SinkN := 0;
  DoFormat(Fmt, V);
  If Strm[S].Err Then VFmtStream := -1 Else VFmtStream := SinkN;
  SinkK := Sk; SinkS := Ss; SinkN := Sn;
End;

{ printf vers la memoire (Max octets avec le zero final ; -1 : sans limite) }
Function VFmtMem(A : LongWord; Max : Int64; Fmt : LongWord; Var V : TVa) : Int64;
Begin
  SinkK := SK_MEM; SinkA := A; SinkN := 0;
  If Max < 0 Then SinkMax := $7FFFFFFF Else SinkMax := Max;
  DoFormat(Fmt, V);
  If SinkMax > 0 Then
  Begin
    If SinkN < SinkMax Then WrB(A + LongWord(SinkN), 0) Else WrB(A + LongWord(SinkMax - 1), 0);
  End;
  VFmtMem := SinkN;
End;

{ printf dans un nouveau bloc du tas (asprintf) : longueur d'abord }
Function VFmtAlloc(Fmt : LongWord; Var V : TVa; Var N : Int64) : LongWord;
Var V2 : TVa; P : LongWord;
Begin
  V2 := V;
  SinkK := SK_COUNT; SinkN := 0;
  DoFormat(Fmt, V2);
  N := SinkN;
  P := GMalloc(N + 1);
  If P <> 0 Then VFmtMem(P, N + 1, Fmt, V);
  VFmtAlloc := P;
End;

{ ==================================================================== }
{ libSystem integree : conversions de nombres, scanf, ctype, temps      }
{ ==================================================================== }

Function IsSp(C : LongInt) : Boolean;
Begin
  IsSp := (C = 32) Or ((C >= 9) And (C <= 13));
End;

Function DigVal(C : LongInt) : LongInt;
Begin
  If (C >= 48) And (C <= 57) Then DigVal := C - 48
  Else If (C >= 97) And (C <= 122) Then DigVal := C - 87
  Else If (C >= 65) And (C <= 90) Then DigVal := C - 55
  Else DigVal := 99;
End;

{ strtol / strtoul (Uns) : rend la valeur, Endp = premier octet non lu ;
  debordement : ERANGE et valeur limite }
Function GStrToI(S : LongWord; Base : LongInt; Uns : Boolean; Var Endp : LongWord) : Int64;
Var P : LongWord; Neg, Any, Ovf : Boolean; V, Hi, Lo : Int64; D : LongInt;
Begin
  P := S;
  While IsSp(RdB(P)) Do Inc(P);
  Neg := False;
  If RdB(P) = Ord('-') Then
  Begin
    Neg := True; Inc(P);
  End
  Else If RdB(P) = Ord('+') Then Inc(P);
  If ((Base = 0) Or (Base = 16)) And (RdB(P) = Ord('0')) And ((RdB(P + 1) Or 32) = Ord('x')) And (DigVal(RdB(P + 2)) < 16) Then
  Begin
    P := P + 2; Base := 16;
  End
  Else If (Base = 0) And (RdB(P) = Ord('0')) Then Base := 8
  Else If Base = 0 Then Base := 10;
  V := 0; Any := False; Ovf := False;
  Repeat
    D := DigVal(RdB(P));
    If D >= Base Then Break;
    Any := True;
    UMul128(V, Base, Hi, Lo);
    If Hi <> 0 Then Ovf := True;
    V := Lo + D;
    If ULt(V, Lo) Then Ovf := True;
    Inc(P);
  Until False;
  If Not Any Then
  Begin
    Endp := S;
    GStrToI := 0;
    Exit;
  End;
  Endp := P;
  If Uns Then
  Begin
    If Ovf Then
    Begin
      SetErrno(ERANGE);
      GStrToI := -1;
      Exit;
    End;
    If Neg Then V := -V;
    GStrToI := V;
  End
  Else
  Begin
    If Neg Then
    Begin
      If Ovf Or ULt(Int64($8000000000000000), V) Then
      Begin
        SetErrno(ERANGE);
        GStrToI := Int64($8000000000000000);
        Exit;
      End;
      GStrToI := -V;
    End
    Else
    Begin
      If Ovf Or (V < 0) Then
      Begin
        SetErrno(ERANGE);
        GStrToI := $7FFFFFFFFFFFFFFF;
        Exit;
      End;
      GStrToI := V;
    End;
  End;
End;

Function MakeInf(Neg : Boolean) : Double;
Begin
  If Neg Then MakeInf := QToD(Int64($FFF0000000000000)) Else MakeInf := QToD($7FF0000000000000);
End;

Function MakeNaN : Double;
Begin
  MakeNaN := QToD($7FF8000000000000);
End;

Function LowAt(P : LongWord; S : String) : Boolean;
Var K : LongInt;
Begin
  LowAt := False;
  For K := 1 To Length(S) Do
    If (RdB(P + LongWord(K - 1)) Or 32) <> Ord(S[K]) Then Exit;
  LowAt := True;
End;

{ strtod : decimal (19 chiffres significatifs gardes), hexadecimal,
  inf, nan }
Function GStrToD(S : LongWord; Var Endp : LongWord) : Extended;
Var P, Q : LongWord; Neg, Any, ENeg : Boolean; M : Int64; Nd, Ex, E2, D : LongInt; R : Extended;
Begin
  P := S;
  While IsSp(RdB(P)) Do Inc(P);
  Neg := False;
  If RdB(P) = Ord('-') Then
  Begin
    Neg := True; Inc(P);
  End
  Else If RdB(P) = Ord('+') Then Inc(P);
  If LowAt(P, 'inf') Then
  Begin
    If LowAt(P, 'infinity') Then Endp := P + 8 Else Endp := P + 3;
    GStrToD := MakeInf(Neg);
    Exit;
  End;
  If LowAt(P, 'nan') Then
  Begin
    Endp := P + 3;
    GStrToD := MakeNaN;
    Exit;
  End;
  M := 0; Nd := 0; Ex := 0; Any := False;
  If (RdB(P) = Ord('0')) And ((RdB(P + 1) Or 32) = Ord('x')) And
     ((DigVal(RdB(P + 2)) < 16) Or ((RdB(P + 2) = Ord('.')) And (DigVal(RdB(P + 3)) < 16))) Then
  Begin
    { hexadecimal : 0x1.8p3 }
    P := P + 2;
    While DigVal(RdB(P)) < 16 Do
    Begin
      If M < $0800000000000000 Then M := M * 16 + DigVal(RdB(P)) Else Ex := Ex + 4;
      Any := True; Inc(P);
    End;
    If RdB(P) = Ord('.') Then
    Begin
      Inc(P);
      While DigVal(RdB(P)) < 16 Do
      Begin
        If M < $0800000000000000 Then
        Begin
          M := M * 16 + DigVal(RdB(P)); Ex := Ex - 4;
        End;
        Any := True; Inc(P);
      End;
    End;
    If (RdB(P) Or 32) = Ord('p') Then
    Begin
      Q := P + 1; ENeg := False; E2 := 0;
      If RdB(Q) = Ord('-') Then Begin ENeg := True; Inc(Q); End Else If RdB(Q) = Ord('+') Then Inc(Q);
      If DigVal(RdB(Q)) < 10 Then
      Begin
        While DigVal(RdB(Q)) < 10 Do
        Begin
          If E2 < 100000 Then E2 := E2 * 10 + DigVal(RdB(Q));
          Inc(Q);
        End;
        If ENeg Then E2 := -E2;
        Ex := Ex + E2;
        P := Q;
      End;
    End;
    Endp := P;
    R := I64ToExt(M);
    FA80 := R; FB80 := Ex; HostX87(12); R := FA80;
    If Neg Then R := -R;
    GStrToD := R;
    Exit;
  End;
  While (RdB(P) >= 48) And (RdB(P) <= 57) Do
  Begin
    If Nd < 19 Then
    Begin
      M := M * 10 + RdB(P) - 48;
      If M <> 0 Then Inc(Nd);
    End
    Else Inc(Ex);
    Any := True; Inc(P);
  End;
  If RdB(P) = Ord('.') Then
  Begin
    Inc(P);
    While (RdB(P) >= 48) And (RdB(P) <= 57) Do
    Begin
      If Nd < 19 Then
      Begin
        M := M * 10 + RdB(P) - 48;
        If M <> 0 Then Inc(Nd);
        Dec(Ex);
      End;
      Any := True; Inc(P);
    End;
  End;
  If Not Any Then
  Begin
    Endp := S;
    GStrToD := 0;
    Exit;
  End;
  If (RdB(P) Or 32) = Ord('e') Then
  Begin
    Q := P + 1; ENeg := False; E2 := 0;
    If RdB(Q) = Ord('-') Then Begin ENeg := True; Inc(Q); End Else If RdB(Q) = Ord('+') Then Inc(Q);
    If (RdB(Q) >= 48) And (RdB(Q) <= 57) Then
    Begin
      While (RdB(Q) >= 48) And (RdB(Q) <= 57) Do
      Begin
        If E2 < 100000 Then E2 := E2 * 10 + RdB(Q) - 48;
        Inc(Q);
      End;
      If ENeg Then E2 := -E2;
      Ex := Ex + E2;
      P := Q;
    End;
  End;
  Endp := P;
  R := I64ToExt(M);
  If M <> 0 Then
  Begin
    D := Ex;
    If D > 4900 Then D := 4900;
    If D < -4900 Then D := -4900;
    R := Scale10(R, D);
    If (R > 1.7976931348623157E308) Then SetErrno(ERANGE);
  End;
  If Neg Then R := -R;
  GStrToD := R;
End;

{ ---------------------------------------------------------------- }
{ scanf : source chaine (sscanf) ou flux (scanf, fscanf)              }
{ ---------------------------------------------------------------- }
Var
  ScStr : LongWord;           { chaine (0 : flux ScS) }
  ScS : LongInt;
  ScCnt : LongInt;            { octets consommes (%n) }
  ScTmp : Array[0..511] Of Byte;

Function ScPeek : LongInt;
Var Ch : LongInt;
Begin
  If ScStr <> 0 Then
  Begin
    Ch := RdB(ScStr);
    If Ch = 0 Then ScPeek := -1 Else ScPeek := Ch;
  End
  Else
  Begin
    Ch := SGetc(ScS);
    If Ch >= 0 Then SUngetc(ScS, Ch);
    ScPeek := Ch;
  End;
End;

Procedure ScNext;
Begin
  If ScStr <> 0 Then Inc(ScStr) Else SGetc(ScS);
  Inc(ScCnt);
End;

Procedure ScSkipWs;
Begin
  While (ScPeek >= 0) And IsSp(ScPeek) Do ScNext;
End;

Function DoScan(Fmt : LongWord; Var V : TVa) : LongInt;
Var Ch, Width, Lm, N, Assigned, K, B, Base, Dv : LongInt; Supp, Neg, Inv, Ok, Any : Boolean;
    A, E : LongWord; Iv : Int64; Set_ : Array[0..255] Of Boolean; R : Extended; Prev : LongInt;
    T : TDQ;
Begin
  Assigned := 0;
  DoScan := 0;
  Repeat
    Ch := RdB(Fmt); Inc(Fmt);
    If Ch = 0 Then Break;
    If IsSp(Ch) Then
    Begin
      ScSkipWs;
      Continue;
    End;
    If Ch <> Ord('%') Then
    Begin
      If ScPeek = Ch Then ScNext
      Else
      Begin
        If (ScPeek < 0) And (Assigned = 0) Then DoScan := -1 Else DoScan := Assigned;
        Exit;
      End;
      Continue;
    End;
    Supp := False;
    If RdB(Fmt) = Ord('*') Then
    Begin
      Supp := True; Inc(Fmt);
    End;
    Width := 0;
    While (RdB(Fmt) >= 48) And (RdB(Fmt) <= 57) Do
    Begin
      Width := Width * 10 + RdB(Fmt) - 48; Inc(Fmt);
    End;
    Lm := 4;
    Repeat
      Ch := RdB(Fmt);
      Case Chr(Ch) Of
        'h' : If Lm = 2 Then Lm := 1 Else Lm := 2;
        'l' : If Lm = 8 Then Lm := 8 Else Lm := 8;
        'q', 'j', 'z', 't' : Lm := 8;
        'L' : Lm := 10;
      Else
        Break;
      End;
      Inc(Fmt);
    Until False;
    Inc(Fmt);
    If Ch = 0 Then Break;
    { %l avant f, e, g : double ; sans : float }
    Case Chr(Ch) Of
      '%' :
        Begin
          ScSkipWs;
          If ScPeek = Ord('%') Then ScNext Else Break;
        End;
      'n' :
        If Not Supp Then
        Begin
          A := LongWord(VaI(V));
          Case Lm Of
            1 : WrB(A, ScCnt);
            2 : WrW(A, ScCnt);
            8 : WrQ(A, ScCnt);
          Else
            WrD(A, ScCnt);
          End;
        End;
      'd', 'i', 'u', 'o', 'x', 'X', 'p', 'D', 'U', 'O' :
        Begin
          ScSkipWs;
          If ScPeek < 0 Then
          Begin
            If Assigned = 0 Then DoScan := -1 Else DoScan := Assigned;
            Exit;
          End;
          Case Chr(Ch) Of
            'd', 'u', 'D', 'U' : Base := 10;
            'i' : Base := 0;
            'o', 'O' : Base := 8;
          Else
            Base := 16;
          End;
          If Width = 0 Then Width := 400;
          N := 0;
          { recopier les caracteres du nombre dans ScTmp }
          K := ScPeek;
          If ((K = Ord('-')) Or (K = Ord('+'))) And (N < Width) Then
          Begin
            ScTmp[N] := K; Inc(N); ScNext;
          End;
          If (ScPeek = Ord('0')) And (N < Width) And ((Base = 0) Or (Base = 16)) Then
          Begin
            ScTmp[N] := Ord('0'); Inc(N); ScNext;
            If ((ScPeek Or 32) = Ord('x')) And (N < Width) Then
            Begin
              ScTmp[N] := ScPeek; Inc(N); ScNext;
              Base := 16;
            End
            Else If Base = 0 Then Base := 8;
          End;
          If Base = 0 Then Base := 10;
          Any := (N > 0) And (ScTmp[N - 1] = Ord('0'));
          While (N < Width) And (N < 500) And (ScPeek >= 0) And (DigVal(ScPeek) < Base) Do
          Begin
            ScTmp[N] := ScPeek; Inc(N); ScNext;
            Any := True;
          End;
          If Not Any Then
          Begin
            DoScan := Assigned;
            Exit;
          End;
          { conversion (strtoull sur une copie dans la zone de la pile) }
          Iv := 0; Neg := False;
          For K := 0 To N - 1 Do
          Begin
            B := ScTmp[K];
            If B = Ord('-') Then Neg := True
            Else If (B = Ord('x')) Or (B = Ord('X')) Then Iv := 0
            Else
            Begin
              Dv := DigVal(B);
              If (Dv < Base) Then Iv := Iv * Base + Dv;
            End;
          End;
          If Neg Then Iv := -Iv;
          If Not Supp Then
          Begin
            A := LongWord(VaI(V));
            If Ch = Ord('p') Then Lm := 8;
            Case Lm Of
              1 : WrB(A, LongInt(Iv));
              2 : WrW(A, LongInt(Iv));
              8, 10 : WrQ(A, Iv);
            Else
              WrD(A, LongWord(Iv));
            End;
            Inc(Assigned);
          End;
        End;
      'f', 'e', 'g', 'E', 'G', 'a', 'A', 'F' :
        Begin
          ScSkipWs;
          If ScPeek < 0 Then
          Begin
            If Assigned = 0 Then DoScan := -1 Else DoScan := Assigned;
            Exit;
          End;
          If Width = 0 Then Width := 400;
          N := 0; Prev := 0;
          While (N < Width) And (N < 500) And (ScPeek >= 0) Do
          Begin
            K := ScPeek;
            Ok := ((K >= 48) And (K <= 57)) Or (K = Ord('.')) Or
                  (((K = Ord('-')) Or (K = Ord('+'))) And ((N = 0) Or ((Prev Or 32) = Ord('e')) Or ((Prev Or 32) = Ord('p')))) Or
                  ((K Or 32) = Ord('e')) Or ((K Or 32) = Ord('x')) Or ((K Or 32) = Ord('p')) Or
                  (((K Or 32) >= Ord('a')) And ((K Or 32) <= Ord('f')) And (N >= 2) And ((ScTmp[1] Or 32) = Ord('x'))) Or
                  (((K Or 32) = Ord('i')) Or ((K Or 32) = Ord('n')) Or ((K Or 32) = Ord('f')) Or ((K Or 32) = Ord('a')) Or
                   ((K Or 32) = Ord('t')) Or ((K Or 32) = Ord('y')));
            If Not Ok Then Break;
            ScTmp[N] := K; Inc(N); ScNext;
            Prev := K;
          End;
          ScTmp[N] := 0;
          If N = 0 Then
          Begin
            DoScan := Assigned;
            Exit;
          End;
          { la chaine est copiee dans la zone de travail de LIBDATA }
          For K := 0 To N Do WrB(ProgVars + 64 + LongWord(K), ScTmp[K]);
          R := GStrToD(ProgVars + 64, E);
          If E = ProgVars + 64 Then
          Begin
            DoScan := Assigned;
            Exit;
          End;
          If Not Supp Then
          Begin
            A := LongWord(VaI(V));
            If Lm = 10 Then WrExt(A, R)
            Else If Lm = 8 Then
            Begin
              T.D := R; WrQ(A, T.Q);
            End
            Else
            Begin
              T.S := R; WrD(A, PD(TAdr(@T.S))^);
            End;
            Inc(Assigned);
          End;
        End;
      's', 'S' :
        Begin
          ScSkipWs;
          If ScPeek < 0 Then
          Begin
            If Assigned = 0 Then DoScan := -1 Else DoScan := Assigned;
            Exit;
          End;
          If Supp Then A := 0 Else A := LongWord(VaI(V));
          N := 0;
          While ((Width = 0) Or (N < Width)) And (ScPeek >= 0) And Not IsSp(ScPeek) Do
          Begin
            If A <> 0 Then WrB(A + LongWord(N), ScPeek);
            Inc(N); ScNext;
          End;
          If A <> 0 Then
          Begin
            WrB(A + LongWord(N), 0);
            Inc(Assigned);
          End;
        End;
      'c', 'C' :
        Begin
          If Width = 0 Then Width := 1;
          If ScPeek < 0 Then
          Begin
            If Assigned = 0 Then DoScan := -1 Else DoScan := Assigned;
            Exit;
          End;
          If Supp Then A := 0 Else A := LongWord(VaI(V));
          N := 0;
          While (N < Width) And (ScPeek >= 0) Do
          Begin
            If A <> 0 Then WrB(A + LongWord(N), ScPeek);
            Inc(N); ScNext;
          End;
          If A <> 0 Then Inc(Assigned);
        End;
      '[' :
        Begin
          Inv := False;
          If RdB(Fmt) = Ord('^') Then
          Begin
            Inv := True; Inc(Fmt);
          End;
          For K := 0 To 255 Do Set_[K] := False;
          If RdB(Fmt) = Ord(']') Then
          Begin
            Set_[Ord(']')] := True; Inc(Fmt);
          End;
          While (RdB(Fmt) <> 0) And (RdB(Fmt) <> Ord(']')) Do
          Begin
            If (RdB(Fmt + 1) = Ord('-')) And (RdB(Fmt + 2) <> Ord(']')) And (RdB(Fmt + 2) <> 0) Then
            Begin
              For K := RdB(Fmt) To RdB(Fmt + 2) Do Set_[K] := True;
              Fmt := Fmt + 3;
            End
            Else
            Begin
              Set_[RdB(Fmt)] := True; Inc(Fmt);
            End;
          End;
          If RdB(Fmt) = Ord(']') Then Inc(Fmt);
          If ScPeek < 0 Then
          Begin
            If Assigned = 0 Then DoScan := -1 Else DoScan := Assigned;
            Exit;
          End;
          If Supp Then A := 0 Else A := LongWord(VaI(V));
          N := 0;
          While ((Width = 0) Or (N < Width)) And (ScPeek >= 0) And (Set_[ScPeek] <> Inv) Do
          Begin
            If A <> 0 Then WrB(A + LongWord(N), ScPeek);
            Inc(N); ScNext;
          End;
          If N = 0 Then
          Begin
            DoScan := Assigned;
            Exit;
          End;
          If A <> 0 Then
          Begin
            WrB(A + LongWord(N), 0);
            Inc(Assigned);
          End;
        End;
    Else
      Break;
    End;
  Until False;
  DoScan := Assigned;
End;

{ ---------------------------------------------------------------- }
{ ctype : table _DefaultRuneLocale de macOS (__runetype a l'octet 60, }
{ __maplower a 1084, __mapupper a 2108)                              }
{ ---------------------------------------------------------------- }
Const
  CT_A = $100; CT_C = $200; CT_D = $400; CT_G = $800; CT_L = $1000; CT_P = $2000;
  CT_S = $4000; CT_U = $8000; CT_X = $10000; CT_B = $20000; CT_R = $40000; CT_I = $80000;
  CT_T = $100000; CT_Q = $200000;

Function RuneType(C : LongInt) : LongWord;
Var F : LongWord;
Begin
  F := 0;
  If (C < 0) Or (C > 127) Then
  Begin
    RuneType := 0;
    Exit;
  End;
  If (C < 32) Or (C = 127) Then F := F Or CT_C;
  If IsSp(C) Then F := F Or CT_S;
  If (C = 32) Or (C = 9) Then F := F Or CT_B;
  If (C >= 32) And (C < 127) Then F := F Or CT_R;
  If (C > 32) And (C < 127) Then F := F Or CT_G;
  If (C >= 48) And (C <= 57) Then F := F Or CT_D Or CT_X Or LongWord(C - 48);
  If (C >= 65) And (C <= 90) Then F := F Or CT_U Or CT_A;
  If (C >= 97) And (C <= 122) Then F := F Or CT_L Or CT_A;
  If ((C >= 65) And (C <= 70)) Or ((C >= 97) And (C <= 102)) Then F := F Or CT_X Or LongWord(10 + ((C Or 32) - 97));
  If (F And CT_G <> 0) And (F And (CT_A Or CT_D) = 0) Then F := F Or CT_P;
  RuneType := F;
End;

Procedure InitRune(A : LongWord);
Var K : LongInt;
Begin
  PutGStr(A, 'RuneMagA');
  PutGStr(A + 8, 'NONE');
  WrD(A + 56, $FFFD);
  For K := 0 To 255 Do
  Begin
    WrD(A + 60 + LongWord(K * 4), RuneType(K));
    If (K >= 65) And (K <= 90) Then WrD(A + 1084 + LongWord(K * 4), K + 32) Else WrD(A + 1084 + LongWord(K * 4), K);
    If (K >= 97) And (K <= 122) Then WrD(A + 2108 + LongWord(K * 4), K - 32) Else WrD(A + 2108 + LongWord(K * 4), K);
  End;
End;

Function CTest(C : LongInt; F : LongWord) : Boolean;
Begin
  CTest := (RuneType(C) And F) <> 0;
End;

{ ---------------------------------------------------------------- }
{ Temps : struct tm de macOS (9 int, tm_gmtoff a 40, tm_zone a 48) ;  }
{ le fuseau est UTC                                                   }
{ ---------------------------------------------------------------- }
Const
  DayNm : Array[0..6] Of String[9] = ('Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday');
  MonNm : Array[0..11] Of String[9] = ('January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December');

Var
  TmBuf, AscBuf, ZoneStr : LongWord;

Function DivF(A, B : Int64) : Int64;
Begin
  If A >= 0 Then DivF := A Div B Else DivF := -((-A + B - 1) Div B);
End;

Procedure PutTm(T : Int64; A : LongWord);
Var Days, Secs, Y, Era, Doe, Yoe, Doy, Mp, D, M : Int64;
Begin
  Days := DivF(T, 86400);
  Secs := T - Days * 86400;
  WrD(A, LongWord(Secs Mod 60)); WrD(A + 4, LongWord((Secs Div 60) Mod 60)); WrD(A + 8, LongWord(Secs Div 3600));
  WrD(A + 24, LongWord(((Days Mod 7) + 11) Mod 7));    { 1er janvier 1970 : jeudi }
  { jours -> date (algorithme de H. Hinnant) }
  Days := Days + 719468;
  Era := DivF(Days, 146097);
  Doe := Days - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  WrD(A + 12, LongWord(D)); WrD(A + 16, LongWord(M - 1)); WrD(A + 20, LongWord(Y - 1900));
  { jour de l'annee }
  Doy := D - 1;
  Mp := 1;
  While Mp < M Do
  Begin
    Case Mp Of
      1, 3, 5, 7, 8, 10, 12 : Doy := Doy + 31;
      4, 6, 9, 11 : Doy := Doy + 30;
    Else
      If ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0) Then Doy := Doy + 29 Else Doy := Doy + 28;
    End;
    Inc(Mp);
  End;
  WrD(A + 28, LongWord(Doy));
  WrD(A + 32, 0);
  WrQ(A + 40, 0);
  WrQ(A + 48, ZoneStr);
End;

{ struct tm -> secondes depuis 1970 (normalise les champs) }
Function TmToTime(A : LongWord) : Int64;
Var Y, M, D, Days : Int64;
Begin
  Y := LongInt(RdD(A + 20)) + 1900;
  M := LongInt(RdD(A + 16));
  Y := Y + DivF(M, 12);
  M := M - DivF(M, 12) * 12 + 1;
  D := LongInt(RdD(A + 12));
  If M <= 2 Then Dec(Y);
  Days := 365 * Y + DivF(Y, 4) - DivF(Y, 100) + DivF(Y, 400);
  If M > 2 Then Days := Days + (153 * (M - 3) + 2) Div 5 Else Days := Days + (153 * (M + 9) + 2) Div 5;
  Days := Days + D - 719469;
  TmToTime := Days * 86400 + Int64(LongInt(RdD(A + 8))) * 3600 + Int64(LongInt(RdD(A + 4))) * 60 + LongInt(RdD(A));
End;

Function Two(V : LongInt) : String;
Begin
  If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
End;

{ strftime ; rend le nombre d'octets (0 si Max est trop petit) }
Function GStrftime(Dst : LongWord; Max : Int64; Fmt, Tm : LongWord) : Int64;
Var N : Int64; Ch : LongInt; S : String; K, Sec, Mn, Hr, Dy, Mo, Yr, Wd, Yd : LongInt;
    Ok : Boolean;

  Procedure Put(T : String);
  Var J : LongInt;
  Begin
    For J := 1 To Length(T) Do
    Begin
      If N < Max - 1 Then WrB(Dst + LongWord(N), Ord(T[J])) Else Ok := False;
      Inc(N);
    End;
  End;

Begin
  Sec := LongInt(RdD(Tm)); Mn := LongInt(RdD(Tm + 4)); Hr := LongInt(RdD(Tm + 8));
  Dy := LongInt(RdD(Tm + 12)); Mo := LongInt(RdD(Tm + 16)); Yr := LongInt(RdD(Tm + 20)) + 1900;
  Wd := LongInt(RdD(Tm + 24)); Yd := LongInt(RdD(Tm + 28));
  If (Mo < 0) Or (Mo > 11) Then Mo := 0;
  If (Wd < 0) Or (Wd > 6) Then Wd := 0;
  N := 0; Ok := True;
  Repeat
    Ch := RdB(Fmt); Inc(Fmt);
    If Ch = 0 Then Break;
    If Ch <> Ord('%') Then
    Begin
      Put(Chr(Ch));
      Continue;
    End;
    Ch := RdB(Fmt); Inc(Fmt);
    If (Ch = Ord('E')) Or (Ch = Ord('O')) Then
    Begin
      Ch := RdB(Fmt); Inc(Fmt);
    End;
    Case Chr(Ch) Of
      'Y' : Put(IStr(Yr));
      'C' : Put(Two(Yr Div 100));
      'y' : Put(Two(Yr Mod 100));
      'm' : Put(Two(Mo + 1));
      'd' : Put(Two(Dy));
      'e' : If Dy < 10 Then Put(' ' + IStr(Dy)) Else Put(IStr(Dy));
      'H' : Put(Two(Hr));
      'I' : If Hr Mod 12 = 0 Then Put('12') Else Put(Two(Hr Mod 12));
      'M' : Put(Two(Mn));
      'S' : Put(Two(Sec));
      'p' : If Hr < 12 Then Put('AM') Else Put('PM');
      'a' : Put(Copy(DayNm[Wd], 1, 3));
      'A' : Put(DayNm[Wd]);
      'b', 'h' : Put(Copy(MonNm[Mo], 1, 3));
      'B' : Put(MonNm[Mo]);
      'j' : Begin S := IStr(Yd + 1); While Length(S) < 3 Do S := '0' + S; Put(S); End;
      'u' : If Wd = 0 Then Put('7') Else Put(IStr(Wd));
      'w' : Put(IStr(Wd));
      'D', 'x' : Put(Two(Mo + 1) + '/' + Two(Dy) + '/' + Two(Yr Mod 100));
      'F' : Put(IStr(Yr) + '-' + Two(Mo + 1) + '-' + Two(Dy));
      'T', 'X' : Put(Two(Hr) + ':' + Two(Mn) + ':' + Two(Sec));
      'R' : Put(Two(Hr) + ':' + Two(Mn));
      'r' : Begin If Hr Mod 12 = 0 Then K := 12 Else K := Hr Mod 12; S := 'AM'; If Hr >= 12 Then S := 'PM';
                  Put(Two(K) + ':' + Two(Mn) + ':' + Two(Sec) + ' ' + S); End;
      'c' : Begin If Dy < 10 Then S := ' ' + IStr(Dy) Else S := IStr(Dy);
                  Put(Copy(DayNm[Wd], 1, 3) + ' ' + Copy(MonNm[Mo], 1, 3) + ' ' + S + ' ' +
                      Two(Hr) + ':' + Two(Mn) + ':' + Two(Sec) + ' ' + IStr(Yr)); End;
      'Z' : Put('UTC');
      'z' : Put('+0000');
      's' : Put(IStr(TmToTime(Tm)));
      'n' : Put(#10);
      't' : Put(#9);
      '%' : Put('%');
    Else
      Put('%' + Chr(Ch));
    End;
  Until False;
  If Max > 0 Then
  Begin
    If Ok Then WrB(Dst + LongWord(N), 0) Else WrB(Dst + LongWord(Max - 1), 0);
  End;
  If Ok Then GStrftime := N Else GStrftime := 0;
End;

{ asctime : "Thu Jan  1 00:00:00 1970\n" }
Function AscTime(Tm, Dst : LongWord) : LongWord;
Var S : String; Dy, Mo, Wd : LongInt;
Begin
  Dy := LongInt(RdD(Tm + 12)); Mo := LongInt(RdD(Tm + 16)); Wd := LongInt(RdD(Tm + 24));
  If (Mo < 0) Or (Mo > 11) Then Mo := 0;
  If (Wd < 0) Or (Wd > 6) Then Wd := 0;
  If Dy < 10 Then S := ' ' + IStr(Dy) Else S := IStr(Dy);
  S := Copy(DayNm[Wd], 1, 3) + ' ' + Copy(MonNm[Mo], 1, 3) + ' ' + S + ' ' + Two(LongInt(RdD(Tm + 8))) + ':' +
       Two(LongInt(RdD(Tm + 4))) + ':' + Two(LongInt(RdD(Tm))) + ' ' + IStr(LongInt(RdD(Tm + 20)) + 1900) + #10;
  PutGStr(Dst, S);
  AscTime := Dst;
End;

{ ---------------------------------------------------------------- }
{ Environnement : tableau de pointeurs (environ) refait a chaque      }
{ changement (setenv, unsetenv, putenv)                               }
{ ---------------------------------------------------------------- }
Const
  MaxEnv = 256;
Var
  EnvP : Array[0..MaxEnv - 1] Of LongWord;
  NEnvP : LongInt;
  EnvArr : LongWord;

Procedure EnvPublish;
Var K : LongInt;
Begin
  For K := 0 To NEnvP - 1 Do WrQ(EnvArr + LongWord(K * 8), EnvP[K]);
  WrQ(EnvArr + LongWord(NEnvP * 8), 0);
  WrQ(DataAdr[D_ENVIRON], EnvArr);
End;

{ index de NAME= dans l'environnement ; -1 si absent }
Function EnvFind(Name : LongWord; NLen : LongInt) : LongInt;
Var K, J : LongInt; Ok : Boolean;
Begin
  EnvFind := -1;
  For K := 0 To NEnvP - 1 Do
  Begin
    Ok := True;
    For J := 0 To NLen - 1 Do
      If RdB(EnvP[K] + LongWord(J)) <> RdB(Name + LongWord(J)) Then
      Begin
        Ok := False;
        Break;
      End;
    If Ok And (RdB(EnvP[K] + LongWord(NLen)) = Ord('=')) Then
    Begin
      EnvFind := K;
      Exit;
    End;
  End;
End;

Function NameLen(Name : LongWord) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (RdB(Name + LongWord(N)) <> 0) And (RdB(Name + LongWord(N)) <> Ord('=')) Do Inc(N);
  NameLen := N;
End;

Function GGetEnv(Name : LongWord) : LongWord;
Var K, L : LongInt;
Begin
  L := NameLen(Name);
  K := EnvFind(Name, L);
  If K < 0 Then GGetEnv := 0 Else GGetEnv := EnvP[K] + LongWord(L) + 1;
End;

Function GSetEnv(Name, Value : LongWord; Over : Boolean) : LongInt;
Var K, L, VL : LongInt; P : LongWord;
Begin
  GSetEnv := 0;
  L := NameLen(Name);
  If (L = 0) Or (RdB(Name + LongWord(L)) = Ord('=')) Then
  Begin
    SetErrno(EINVAL);
    GSetEnv := -1;
    Exit;
  End;
  K := EnvFind(Name, L);
  If (K >= 0) And Not Over Then Exit;
  VL := GLen(Value);
  P := GMalloc(L + VL + 2);
  MoveG(P, Name, L);
  WrB(P + LongWord(L), Ord('='));
  MoveG(P + LongWord(L) + 1, Value, VL);
  WrB(P + LongWord(L + VL + 1), 0);
  If K < 0 Then
  Begin
    If NEnvP >= MaxEnv - 1 Then
    Begin
      SetErrno(ENOMEM);
      GSetEnv := -1;
      Exit;
    End;
    K := NEnvP;
    Inc(NEnvP);
  End;
  EnvP[K] := P;
  EnvPublish;
End;

Procedure GUnsetEnv(Name : LongWord);
Var K, J : LongInt;
Begin
  K := EnvFind(Name, NameLen(Name));
  If K < 0 Then Exit;
  For J := K To NEnvP - 2 Do EnvP[J] := EnvP[J + 1];
  Dec(NEnvP);
  EnvPublish;
End;

{ ---------------------------------------------------------------- }
{ Messages d'erreur (strerror) de macOS                              }
{ ---------------------------------------------------------------- }
Function ErrText(E : LongInt) : String;
Begin
  Case E Of
    0 : ErrText := 'Undefined error: 0';
    1 : ErrText := 'Operation not permitted';
    2 : ErrText := 'No such file or directory';
    3 : ErrText := 'No such process';
    4 : ErrText := 'Interrupted system call';
    5 : ErrText := 'Input/output error';
    6 : ErrText := 'Device not configured';
    7 : ErrText := 'Argument list too long';
    8 : ErrText := 'Exec format error';
    9 : ErrText := 'Bad file descriptor';
    10 : ErrText := 'No child processes';
    11 : ErrText := 'Resource deadlock avoided';
    12 : ErrText := 'Cannot allocate memory';
    13 : ErrText := 'Permission denied';
    14 : ErrText := 'Bad address';
    16 : ErrText := 'Resource busy';
    17 : ErrText := 'File exists';
    18 : ErrText := 'Cross-device link';
    19 : ErrText := 'Operation not supported by device';
    20 : ErrText := 'Not a directory';
    21 : ErrText := 'Is a directory';
    22 : ErrText := 'Invalid argument';
    23 : ErrText := 'Too many open files in system';
    24 : ErrText := 'Too many open files';
    25 : ErrText := 'Inappropriate ioctl for device';
    27 : ErrText := 'File too large';
    28 : ErrText := 'No space left on device';
    29 : ErrText := 'Illegal seek';
    30 : ErrText := 'Read-only file system';
    32 : ErrText := 'Broken pipe';
    33 : ErrText := 'Numerical argument out of domain';
    34 : ErrText := 'Result too large';
    35 : ErrText := 'Resource temporarily unavailable';
    45 : ErrText := 'Operation not supported';
    62 : ErrText := 'Too many levels of symbolic links';
    63 : ErrText := 'File name too long';
    66 : ErrText := 'Directory not empty';
    78 : ErrText := 'Function not implemented';
  Else
    ErrText := 'Unknown error: ' + IStr(E);
  End;
End;

Function SigText(S : LongInt) : String;
Begin
  Case S Of
    1 : SigText := 'Hangup';
    2 : SigText := 'Interrupt';
    3 : SigText := 'Quit';
    4 : SigText := 'Illegal instruction';
    5 : SigText := 'Trace/BPT trap';
    6 : SigText := 'Abort trap';
    8 : SigText := 'Floating point exception';
    9 : SigText := 'Killed';
    10 : SigText := 'Bus error';
    11 : SigText := 'Segmentation fault';
    13 : SigText := 'Broken pipe';
    14 : SigText := 'Alarm clock';
    15 : SigText := 'Terminated';
  Else
    SigText := 'Unknown signal: ' + IStr(S);
  End;
End;

{ ---------------------------------------------------------------- }
{ Fonctions mathematiques (precision etendue du x87 de l'hote)        }
{ ---------------------------------------------------------------- }
Function IsNaND(D : Double) : Boolean;
Var Q : Int64;
Begin
  Q := DToQ(D);
  IsNaND := (((Q Shr 52) And $7FF) = $7FF) And ((Q And $FFFFFFFFFFFFF) <> 0);
End;

Function IsInfD(D : Double) : Boolean;
Begin
  IsInfD := (DToQ(D) And $7FFFFFFFFFFFFFFF) = $7FF0000000000000;
End;

Function XLog2(X : Extended) : Extended;
Begin
  FA80 := X; FB80 := 1.0; HostX87(2);
  XLog2 := FA80;
End;

Function XExp2(X : Extended) : Extended;
Var I : Int64; F : Extended;
Begin
  If X > 16400 Then
  Begin
    XExp2 := MakeInf(False);
    Exit;
  End;
  If X < -16400 Then
  Begin
    XExp2 := 0;
    Exit;
  End;
  I := ExtToI64(X, $037F);
  F := X - I;
  FA80 := F; HostX87(1);
  FA80 := FA80 + 1.0; FB80 := I; HostX87(12);
  XExp2 := FA80;
End;

Function XLn(X : Extended) : Extended;
Begin
  XLn := XLog2(X) * 0.69314718055994530942;
End;

Function XExp(X : Extended) : Extended;
Begin
  XExp := XExp2(X * 1.44269504088896340736);
End;

Function XAtan2(Y, X : Extended) : Extended;
Begin
  FA80 := X; FB80 := Y; HostX87(5);
  XAtan2 := FA80;
End;

Function XSin(X : Extended) : Extended;
Begin
  FA80 := X; HostX87(13);
  XSin := FA80;
End;

Function XCos(X : Extended) : Extended;
Begin
  FA80 := X; HostX87(14);
  XCos := FA80;
End;

Function XTan(X : Extended) : Extended;
Begin
  FA80 := X; HostX87(4);
  XTan := FA80;
End;

Function XSqrt(X : Extended) : Extended;
Begin
  FA80 := X; HostX87(9);
  XSqrt := FA80;
End;

{ arrondi : $037F au plus pres (pair), $077F vers le bas, $0B7F vers le
  haut, $0F7F vers zero }
Function XRound(X : Extended; Cw : LongInt) : Extended;
Begin
  If (X > 4.0E18) Or (X < -4.0E18) Or (X <> X) Then
  Begin
    XRound := X;
    Exit;
  End;
  XRound := I64ToExt(ExtToI64(X, Cw));
End;

Function XPow(X, Y : Extended) : Extended;
Var Yi : Extended; R : Extended;
Begin
  If Y = 0 Then
  Begin
    XPow := 1;
    Exit;
  End;
  If X = 1 Then
  Begin
    XPow := 1;
    Exit;
  End;
  If X = 0 Then
  Begin
    If Y > 0 Then XPow := 0 Else XPow := MakeInf(False);
    Exit;
  End;
  If X < 0 Then
  Begin
    Yi := XRound(Y, $0F7F);
    If Yi <> Y Then
    Begin
      XPow := MakeNaN;
      Exit;
    End;
    R := XExp2(Y * XLog2(-X));
    If XRound(Yi / 2, $0F7F) * 2 <> Yi Then R := -R;
    XPow := R;
    Exit;
  End;
  XPow := XExp2(Y * XLog2(X));
End;

Function DoubleOf(X : Extended) : Double;
Begin
  If X <> X Then DoubleOf := MakeNaN
  Else If X > 1.7976931348623157E308 Then DoubleOf := MakeInf(False)
  Else If X < -1.7976931348623157E308 Then DoubleOf := MakeInf(True)
  Else DoubleOf := X;
End;

Function MathFn(K : LongInt; X, Y : Extended) : Extended;
Var R : Extended;
Begin
  R := 0;
  Case K Of
    L_SIN : R := XSin(X);
    L_COS : R := XCos(X);
    L_TAN : R := XTan(X);
    L_ASIN : If (X > 1) Or (X < -1) Then R := MakeNaN Else R := XAtan2(X, XSqrt(1 - X * X));
    L_ACOS : If (X > 1) Or (X < -1) Then R := MakeNaN Else R := XAtan2(XSqrt(1 - X * X), X);
    L_ATAN : R := XAtan2(X, 1.0);
    L_ATAN2 : R := XAtan2(X, Y);
    L_SINH : R := (XExp(X) - XExp(-X)) / 2;
    L_COSH : R := (XExp(X) + XExp(-X)) / 2;
    L_TANH : If X > 20 Then R := 1 Else If X < -20 Then R := -1
             Else R := (XExp(2 * X) - 1) / (XExp(2 * X) + 1);
    L_ASINH : If X < 0 Then R := -XLn(-X + XSqrt(X * X + 1)) Else R := XLn(X + XSqrt(X * X + 1));
    L_ACOSH : If X < 1 Then R := MakeNaN Else R := XLn(X + XSqrt(X * X - 1));
    L_ATANH : If (X >= 1) Or (X <= -1) Then
              Begin
                If X = 1 Then R := MakeInf(False) Else If X = -1 Then R := MakeInf(True) Else R := MakeNaN;
              End
              Else R := 0.5 * XLn((1 + X) / (1 - X));
    L_EXP : R := XExp(X);
    L_EXP2 : R := XExp2(X);
    L___EXP10 : R := XExp2(X * 3.32192809488736234787);
    L_EXPM1 : If (X < 1.0E-5) And (X > -1.0E-5) Then R := X + X * X / 2 + X * X * X / 6 Else R := XExp(X) - 1;
    L_LOG, L_LOG2, L_LOG10, L_LOG1P :
      Begin
        If K = L_LOG1P Then
        Begin
          If (X < 1.0E-5) And (X > -1.0E-5) Then
          Begin
            MathFn := X - X * X / 2 + X * X * X / 3;
            Exit;
          End;
          X := X + 1;
        End;
        If X <> X Then R := X
        Else If X < 0 Then R := MakeNaN
        Else If X = 0 Then R := MakeInf(True)
        Else If X > 1.7976931348623157E308 Then R := X
        Else
        Begin
          R := XLog2(X);
          If (K = L_LOG) Or (K = L_LOG1P) Then R := R * 0.69314718055994530942
          Else If K = L_LOG10 Then R := R * 0.30102999566398119521;
        End;
      End;
    L_POW : R := XPow(X, Y);
    L_SQRT : If X < 0 Then R := MakeNaN Else R := XSqrt(X);
    L_CBRT : If X = 0 Then R := 0 Else If X < 0 Then R := -XExp2(XLog2(-X) / 3) Else R := XExp2(XLog2(X) / 3);
    L_HYPOT : R := XSqrt(X * X + Y * Y);
    L_FLOOR : R := XRound(X, $077F);
    L_CEIL : R := XRound(X, $0B7F);
    L_TRUNC : R := XRound(X, $0F7F);
    L_ROUND : If X >= 0 Then R := XRound(X + 0.5, $077F) Else R := -XRound(-X + 0.5, $077F);
    L_RINT : R := XRound(X, $037F);
    L_FABS : If X < 0 Then R := -X Else R := X;
    L_FMOD : If (Y = 0) Or (X <> X) Or (Y <> Y) Then R := MakeNaN
             Else
             Begin
               FA80 := X;
               Repeat
                 FB80 := Y; HostX87(7);
               Until (FSW80 And $400) = 0;
               R := FA80;
             End;
    L_REMAINDER : If Y = 0 Then R := MakeNaN
             Else
             Begin
               FA80 := X;
               Repeat
                 FB80 := Y; HostX87(8);
               Until (FSW80 And $400) = 0;
               R := FA80;
             End;
    L_FMIN : If (X <> X) Or (Y < X) Then R := Y Else R := X;
    L_FMAX : If (X <> X) Or (Y > X) Then R := Y Else R := X;
    L_FDIM : If X > Y Then R := X - Y Else R := 0;
    L_COPYSIGN : Begin
                   If X < 0 Then X := -X;
                   If DToQ(Y) < 0 Then R := -X Else R := X;
                 End;
  End;
  MathFn := R;
End;

{ ==================================================================== }
{ libSystem integree : fonctions (LibCall)                              }
{ ==================================================================== }

Const
  MaxAtExit = 64;
Var
  AtFn, AtArg : Array[0..MaxAtExit - 1] Of Int64;
  AtKind : Array[0..MaxAtExit - 1] Of Byte;     { 0 atexit, 1 __cxa_atexit }
  NAtExit : LongInt;
  InExit : Boolean;
  StrTokSave : LongWord;
  RandNext : Int64;
  RndTab : Array[0..30] Of LongWord;
  RndF, RndR : LongInt;
  OptNext : LongInt;            { position dans l'argument courant de getopt }
  PKeys : Array[0..63] Of Int64;
  NPKeys : LongInt;
  StrErrBuf, LocaleC, LconvA, UtsBuf, ProgNm, ExePathA, TmpNmBuf : LongWord;
  TmpCnt : LongInt;
  MSigH : Array[0..64] Of Int64;   { signal() / sigaction() du programme }

Function LibName(Id : LongInt) : String;
Var K : LongInt;
Begin
  LibName := '?';
  For K := 1 To NLIBN Do
    If LibId[K] = Id Then
    Begin
      LibName := LibNm[K];
      Exit;
    End;
End;

Procedure LibAbort(Msg : String);
Begin
  FlushAll;
  If Msg <> '' Then ErrLn('MACHORUN : ' + Msg);
  ErrLn('Abort trap: 6');
  HExit(134);
End;

{ fin du programme : fonctions d'atexit et de __cxa_atexit (ordre
  inverse), flux vides, puis fin }
Procedure DoExit(Code : LongInt);
Var K : LongInt;
Begin
  If Not InExit Then
  Begin
    InExit := True;
    While NAtExit > 0 Do
    Begin
      Dec(NAtExit);
      K := NAtExit;
      If AtKind[K] = 0 Then CallG(AtFn[K], 0, 0, 0, 0, 0, 0)
      Else CallG(AtFn[K], 1, AtArg[K], 0, 0, 0, 0);
    End;
  End;
  FlushAll;
  GuestExit(Code);
End;

{ srandom / random de la bibliotheque C de macOS (generateur additif
  de BSD, 31 mots) }
Function GoodRand(X : Int64) : Int64;
Var Hi, Lo : Int64;
Begin
  If X = 0 Then X := 123459876;
  Hi := X Div 127773;
  Lo := X Mod 127773;
  X := 16807 * Lo - 2836 * Hi;
  If X < 0 Then X := X + $7FFFFFFF;
  GoodRand := X;
End;

Function BsdRandom : LongInt;
Var I : LongWord;
Begin
  RndTab[RndF] := RndTab[RndF] + RndTab[RndR];
  I := (RndTab[RndF] Shr 1) And $7FFFFFFF;
  Inc(RndF);
  If RndF >= 31 Then
  Begin
    RndF := 0; Inc(RndR);
  End
  Else
  Begin
    Inc(RndR);
    If RndR >= 31 Then RndR := 0;
  End;
  BsdRandom := LongInt(I);
End;

Procedure BsdSrandom(X : LongWord);
Var K : LongInt;
Begin
  RndTab[0] := X;
  For K := 1 To 30 Do RndTab[K] := LongWord(GoodRand(LongInt(RndTab[K - 1])));
  RndF := 3; RndR := 0;
  For K := 1 To 310 Do BsdRandom;
End;

{ qsort : tri par fusion d'un tableau d'indices (la fonction de
  comparaison de l'invite recoit les adresses des elements), puis
  permutation des elements par un tampon du tas }
Procedure QSortG(Base : LongWord; N, Sz : Int64; Cmp : Int64; Thunk : Int64; WithThunk : Boolean);
Type TIdx = Array[0..0] Of LongInt; PIdx = ^TIdx;
Var Ix, Tx : PIdx; W, Lo, Mid, Hi, I, J, K : LongInt; R : Int64; Tmp : LongWord;

  Function Cmp2(A, B : LongInt) : Int64;
  Begin
    If WithThunk Then
      Cmp2 := LongInt(CallG(Cmp, 3, Thunk, Base + LongWord(A) * LongWord(Sz), Base + LongWord(B) * LongWord(Sz), 0, 0))
    Else
      Cmp2 := LongInt(CallG(Cmp, 2, Base + LongWord(A) * LongWord(Sz), Base + LongWord(B) * LongWord(Sz), 0, 0, 0));
  End;

Begin
  If (N < 2) Or (Sz <= 0) Then Exit;
  GetMem(Ix, N * 4);
  GetMem(Tx, N * 4);
  For K := 0 To N - 1 Do Ix^[K] := K;
  W := 1;
  While W < N Do
  Begin
    Lo := 0;
    While Lo < N Do
    Begin
      Mid := Lo + W;
      If Mid > N Then Mid := N;
      Hi := Lo + 2 * W;
      If Hi > N Then Hi := N;
      I := Lo; J := Mid; K := Lo;
      While (I < Mid) And (J < Hi) Do
      Begin
        R := Cmp2(Ix^[I], Ix^[J]);
        If R <= 0 Then
        Begin
          Tx^[K] := Ix^[I]; Inc(I);
        End
        Else
        Begin
          Tx^[K] := Ix^[J]; Inc(J);
        End;
        Inc(K);
      End;
      While I < Mid Do Begin Tx^[K] := Ix^[I]; Inc(I); Inc(K); End;
      While J < Hi Do Begin Tx^[K] := Ix^[J]; Inc(J); Inc(K); End;
      Lo := Lo + 2 * W;
    End;
    For K := 0 To N - 1 Do Ix^[K] := Tx^[K];
    W := W * 2;
  End;
  Tmp := GMalloc(N * Sz);
  If Tmp <> 0 Then
  Begin
    For K := 0 To N - 1 Do MoveG(Tmp + LongWord(K) * LongWord(Sz), Base + LongWord(Ix^[K]) * LongWord(Sz), Sz);
    MoveG(Base, Tmp, N * Sz);
    GFree(Tmp);
  End;
  FreeMem(Ix, N * 4);
  FreeMem(Tx, N * 4);
End;

{ getopt de POSIX : optarg, optind, opterr, optopt dans LIBDATA }
Function GGetopt(Argc : LongInt; Argv, Opts : LongWord) : LongInt;
Var Ind, Ch, K : LongInt; A : LongWord; Found : Boolean; Colon : Boolean;
Begin
  GGetopt := -1;
  Ind := LongInt(RdD(DataAdr[D_OPTIND]));
  If RdD(DataAdr[D_OPTRESET]) <> 0 Then
  Begin
    OptNext := 0;
    WrD(DataAdr[D_OPTRESET], 0);
  End;
  WrQ(DataAdr[D_OPTARG], 0);
  If Ind >= Argc Then Exit;
  A := LongWord(RdQ(Argv + LongWord(Ind * 8)));
  If OptNext = 0 Then
  Begin
    If (RdB(A) <> Ord('-')) Or (RdB(A + 1) = 0) Then Exit;
    If (RdB(A + 1) = Ord('-')) And (RdB(A + 2) = 0) Then
    Begin
      WrD(DataAdr[D_OPTIND], Ind + 1);
      Exit;
    End;
    OptNext := 1;
  End;
  Ch := RdB(A + LongWord(OptNext));
  Inc(OptNext);
  Colon := RdB(Opts) = Ord(':');
  Found := False; K := 0;
  While RdB(Opts + LongWord(K)) <> 0 Do
  Begin
    If (RdB(Opts + LongWord(K)) = Ch) And (Ch <> Ord(':')) Then
    Begin
      Found := True;
      Break;
    End;
    Inc(K);
  End;
  If Not Found Then
  Begin
    WrD(DataAdr[D_OPTOPT], Ch);
    If (RdD(DataAdr[D_OPTERR]) <> 0) And Not Colon Then
    Begin
      FlushAll;
      ErrLn(GStr(LongWord(RdQ(Argv))) + ': illegal option -- ' + Chr(Ch));
    End;
    If RdB(A + LongWord(OptNext)) = 0 Then
    Begin
      Inc(Ind); OptNext := 0;
    End;
    WrD(DataAdr[D_OPTIND], Ind);
    GGetopt := Ord('?');
    Exit;
  End;
  If RdB(Opts + LongWord(K + 1)) = Ord(':') Then
  Begin
    If RdB(A + LongWord(OptNext)) <> 0 Then
      WrQ(DataAdr[D_OPTARG], A + LongWord(OptNext))
    Else
    Begin
      Inc(Ind);
      If Ind >= Argc Then
      Begin
        WrD(DataAdr[D_OPTOPT], Ch);
        OptNext := 0;
        WrD(DataAdr[D_OPTIND], Ind);
        If Colon Then GGetopt := Ord(':')
        Else
        Begin
          If RdD(DataAdr[D_OPTERR]) <> 0 Then
          Begin
            FlushAll;
            ErrLn(GStr(LongWord(RdQ(Argv))) + ': option requires an argument -- ' + Chr(Ch));
          End;
          GGetopt := Ord('?');
        End;
        Exit;
      End;
      WrQ(DataAdr[D_OPTARG], RdQ(Argv + LongWord(Ind * 8)));
    End;
    Inc(Ind); OptNext := 0;
  End
  Else If RdB(A + LongWord(OptNext)) = 0 Then
  Begin
    Inc(Ind); OptNext := 0;
  End;
  WrD(DataAdr[D_OPTIND], Ind);
  GGetopt := Ch;
End;

{ repertoire courant a la maniere de macOS : /x/y (unite courante) }
Function MacCwd : String;
Var S : String;
Begin
  S := LxPath(HGetCwd);
  {$IFNDEF HOSTFPC}
  If (Length(S) >= 2) And (S[2] = ':') Then Delete(S, 1, 2);
  If S = '' Then S := '/';
  {$ENDIF}
  MacCwd := S;
End;

{ readdir : struct dirent de macOS (d_ino, d_seekoff, d_reclen,
  d_namlen, d_type, d_name[1024]) dans le DIR (octet 16) }
Function GReadDir(D : LongWord) : LongWord;
Var F : LongInt; Nm : String; IsDir : Boolean; E : LongWord;
Begin
  GReadDir := 0;
  F := LongInt(RdD(D));
  If Not FdOk(F) Or (Fds[F].Kind <> FK_DIR) Then
  Begin
    SetErrno(EBADF);
    Exit;
  End;
  If Not DirNext(F, Nm, IsDir) Then Exit;
  E := D + 16;
  FillGuest(E, 0, 32);
  WrQ(E, PathIno(Fds[F].Path + '/' + Nm));
  WrQ(E + 8, Fds[F].Pos);
  WrW(E + 16, 1048);
  WrW(E + 18, Length(Nm));
  If IsDir Then WrB(E + 20, 4) Else WrB(E + 20, 8);
  PutGStr(E + 21, Nm);
  GReadDir := E;
End;

{ message de err / warn : "programme: texte: erreur" }
Procedure ErrWarn(Fmt : LongWord; Var V : TVa; WithErr : Boolean);
Var E : LongInt;
Begin
  E := LongInt(RdD(ErrnoA));
  FlushAll;
  SinkK := SK_STREAM; SinkS := 2; SinkN := 0;
  OutS(GStr(LongWord(RdQ(DataAdr[D___PROGNAME]))) + ': ');
  If Fmt <> 0 Then
  Begin
    DoFormat(Fmt, V);
    If WithErr Then OutS(': ');
  End;
  If WithErr Then OutS(ErrText(E));
  OutB(10);
  SFlush(2);
End;

Procedure ChkOvf(N, Max : Int64);
Begin
  If (Max >= 0) And (N > Max) Then LibAbort('d'#130'bordement de tampon d'#130'tect'#130' (fonction _chk).');
End;

{ chemin complet (realpath) a la maniere de macOS }
Function FullMac(S : String) : String;
Var R : String; K : LongInt;
Begin
  {$IFDEF HOSTFPC}
  R := FExpand(S);
  {$ELSE}
  SetZ(PathZ2, OsPath(S));
  FillChar(PathZ, SizeOf(PathZ), 0);
  KGetFullPathName(TAdr(@PathZ2), 260, TAdr(@PathZ), 0);
  R := '';
  K := 0;
  While (K < 255) And (PathZ[K] <> #0) Do
  Begin
    R := R + PathZ[K]; Inc(K);
  End;
  R := LxPath(R);
  If (Length(R) >= 2) And (R[2] = ':') And (UpCase(R[1]) = UpCase(CwdDrive[1])) Then Delete(R, 1, 2);
  {$ENDIF}
  FullMac := R;
End;

{ execv : lancer le programme puis se terminer avec son code }
Procedure DoExecv(Path : String; Argv : LongWord);
Var K : LongInt;
Begin
  FlushAll;
  If HAttr(OsPath(Path)) = -1 Then
  Begin
    SetErrno(ENOENT);
    RetI(-1);
    Exit;
  End;
  K := RunProgram(OsPath(Path), ArgvLine(Argv));
  GuestExit(K);
End;

Function SStr(S : LongInt) : Boolean;     { flux valide ? (sinon EBADF) }
Begin
  If S < 0 Then SetErrno(EBADF);
  SStr := S >= 0;
End;

Procedure LibCall(Id : LongInt);
Var V : TVa; S, K, J, L, M : LongInt; A, B, P, Q : LongWord; R, N, N2 : Int64; Ch : LongInt;
    X : Extended; D : Double; T : TDQ; Str, Str2 : String; Ok : Boolean; Fn : Int64;
Begin
  If Trace Then ErrLn('[MACHORUN : ' + LibName(Id) + '(' + HexN(AI(0), 8) + ', ' + HexN(AI(1), 8) + ', ' + HexN(AI(2), 8) + ')]');
  Case Id Of
    { --- stdio : printf --- }
    L_PRINTF : Begin VaStart(V, 1, 0); RetI(VFmtStream(1, AP(0), V)); End;
    L_FPRINTF : Begin
                  S := StrmOf(AP(0));
                  If SStr(S) Then Begin VaStart(V, 2, 0); RetI(VFmtStream(S, AP(1), V)); End Else RetI(-1);
                End;
    L_SPRINTF : Begin VaStart(V, 2, 0); RetI(VFmtMem(AP(0), -1, AP(1), V)); End;
    L_SNPRINTF : Begin VaStart(V, 3, 0); RetI(VFmtMem(AP(0), AI(1), AP(2), V)); End;
    L_VPRINTF : Begin VaList(V, AP(1)); RetI(VFmtStream(1, AP(0), V)); End;
    L_VFPRINTF : Begin
                   S := StrmOf(AP(0));
                   If SStr(S) Then Begin VaList(V, AP(2)); RetI(VFmtStream(S, AP(1), V)); End Else RetI(-1);
                 End;
    L_VSPRINTF : Begin VaList(V, AP(2)); RetI(VFmtMem(AP(0), -1, AP(1), V)); End;
    L_VSNPRINTF : Begin VaList(V, AP(3)); RetI(VFmtMem(AP(0), AI(1), AP(2), V)); End;
    L_DPRINTF, L_VDPRINTF :
      Begin
        If Id = L_DPRINTF Then VaStart(V, 2, 0) Else VaList(V, AP(2));
        P := VFmtAlloc(AP(1), V, N);
        If P <> 0 Then
        Begin
          FlushAll;
          SysWrite(AI(0), P, N);
          GFree(P);
        End;
        RetI(N);
      End;
    L_ASPRINTF, L_VASPRINTF :
      Begin
        If Id = L_ASPRINTF Then VaStart(V, 2, 0) Else VaList(V, AP(2));
        P := VFmtAlloc(AP(1), V, N);
        WrQ(AP(0), P);
        If P = 0 Then RetI(-1) Else RetI(N);
      End;
    L___SPRINTF_CHK : Begin VaStart(V, 4, 0); RetI(VFmtMem(AP(0), -1, AP(3), V)); End;
    L___SNPRINTF_CHK : Begin VaStart(V, 5, 0); RetI(VFmtMem(AP(0), AI(1), AP(4), V)); End;
    L___VSPRINTF_CHK : Begin VaList(V, AP(4)); RetI(VFmtMem(AP(0), -1, AP(3), V)); End;
    L___VSNPRINTF_CHK : Begin VaList(V, AP(5)); RetI(VFmtMem(AP(0), AI(1), AP(4), V)); End;
    { --- stdio : caracteres et lignes --- }
    L_PUTS : Begin
               N := GLen(AP(0));
               If (SWrite(1, AP(0), N) < N) Or (SPutc(1, 10) < 0) Then RetI(-1) Else RetI(N + 1);
             End;
    L_FPUTS : Begin
                S := StrmOf(AP(1));
                If SStr(S) Then
                Begin
                  N := GLen(AP(0));
                  If SWrite(S, AP(0), N) < N Then RetI(-1) Else RetI(0);
                End
                Else RetI(-1);
              End;
    L_PUTCHAR : RetI(SPutc(1, AD(0)));
    L_FPUTC : Begin S := StrmOf(AP(1)); If SStr(S) Then RetI(SPutc(S, AD(0))) Else RetI(-1); End;
    L_GETCHAR : RetI(SGetc(0));
    L_FGETC : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SGetc(S)) Else RetI(-1); End;
    L_UNGETC : Begin S := StrmOf(AP(1)); If SStr(S) Then RetI(SUngetc(S, AD(0))) Else RetI(-1); End;
    L___SRGET : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SGetc(S)) Else RetI(-1); End;
    L___SWBUF : Begin S := StrmOf(AP(1)); If SStr(S) Then RetI(SPutc(S, AD(0))) Else RetI(-1); End;
    L_FGETS, L_GETS :
      Begin
        If Id = L_GETS Then
        Begin
          S := 0; N := $7FFFFFFF;
        End
        Else
        Begin
          S := StrmOf(AP(2)); N := AI(1);
        End;
        A := AP(0);
        If Not SStr(S) Or (N <= 0) Then RetI(0)
        Else
        Begin
          K := 0;
          While K < N - 1 Do
          Begin
            Ch := SGetc(S);
            If Ch < 0 Then Break;
            If (Id = L_GETS) And (Ch = 10) Then Break;
            WrB(A + LongWord(K), Ch);
            Inc(K);
            If Ch = 10 Then Break;
          End;
          If (K = 0) And (Ch < 0) Then RetI(0)
          Else
          Begin
            WrB(A + LongWord(K), 0);
            RetI(A);
          End;
        End;
      End;
    L_GETLINE, L_GETDELIM :
      Begin
        If Id = L_GETLINE Then
        Begin
          J := 10; S := StrmOf(AP(2));
        End
        Else
        Begin
          J := AD(2) And 255; S := StrmOf(AP(3));
        End;
        If Not SStr(S) Then RetI(-1)
        Else
        Begin
          P := LongWord(RdQ(AP(0))); N := RdQ(AP(1));
          If P = 0 Then N := 0;
          K := 0;
          Repeat
            Ch := SGetc(S);
            If Ch < 0 Then Break;
            If K + 2 > N Then
            Begin
              If N < 120 Then N := 120 Else N := N * 2;
              P := GRealloc(P, N);
            End;
            WrB(P + LongWord(K), Ch);
            Inc(K);
          Until Ch = J;
          If (P = 0) And (Ch < 0) Then
          Begin
            N := 120; P := GMalloc(N);
          End;
          If P <> 0 Then WrB(P + LongWord(K), 0);
          WrQ(AP(0), P); WrQ(AP(1), N);
          If K = 0 Then RetI(-1) Else RetI(K);
        End;
      End;
    { --- stdio : fichiers --- }
    L_FOPEN : RetI(SOpen(GStr(AP(0)), GStr(AP(1)), -1));
    L_FDOPEN : Begin
                 S := 3;
                 While (S < MaxStrm) And Strm[S].Used Do Inc(S);
                 If (S >= MaxStrm) Or Not FdOk(AI(0)) Then
                 Begin
                   SetErrno(EBADF); RetI(0);
                 End
                 Else
                 Begin
                   Str := GStr(AP(1));
                   SetupFile(S, AD(0), (Str <> '') And ((Str[1] = 'r') Or (Pos('+', Str) > 0)), (Str <> '') And ((Str[1] <> 'r') Or (Pos('+', Str) > 0)));
                   RetI(FileAdr(S));
                 End;
               End;
    L_FREOPEN : Begin
                  S := StrmOf(AP(2));
                  If Not SStr(S) Then RetI(0)
                  Else If AP(0) = 0 Then RetI(AP(2))
                  Else
                  Begin
                    SClose(S);
                    RetI(SOpen(GStr(AP(0)), GStr(AP(1)), S));
                  End;
                End;
    L_FCLOSE : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SClose(S)) Else RetI(-1); End;
    L_FFLUSH : If AP(0) = 0 Then Begin FlushAll; RetI(0); End
               Else Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SFlush(S)) Else RetI(-1); End;
    L_FREAD : Begin
                S := StrmOf(AP(3)); N := AI(1) * AI(2);
                If Not SStr(S) Or (AI(1) <= 0) Or (N <= 0) Then RetI(0)
                Else RetI(SRead(S, AP(0), N) Div AI(1));
              End;
    L_FWRITE : Begin
                 S := StrmOf(AP(3)); N := AI(1) * AI(2);
                 If Not SStr(S) Or (AI(1) <= 0) Or (N <= 0) Then RetI(0)
                 Else RetI(SWrite(S, AP(0), N) Div AI(1));
               End;
    L_FSEEK, L_FSEEKO : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SSeek(S, AI(1), AD(2))) Else RetI(-1); End;
    L_FTELL, L_FTELLO : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(STell(S)) Else RetI(-1); End;
    L_REWIND : Begin S := StrmOf(AP(0)); If S >= 0 Then Begin SSeek(S, 0, 0); Strm[S].Err := False; End; End;
    L_FEOF : Begin S := StrmOf(AP(0)); If S >= 0 Then RetI(Ord(Strm[S].Eof)) Else RetI(0); End;
    L_FERROR : Begin S := StrmOf(AP(0)); If S >= 0 Then RetI(Ord(Strm[S].Err)) Else RetI(0); End;
    L_CLEARERR : Begin S := StrmOf(AP(0)); If S >= 0 Then Begin Strm[S].Eof := False; Strm[S].Err := False; End; End;
    L_FILENO : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(Strm[S].Fd) Else RetI(-1); End;
    L_SETVBUF : Begin
                  S := StrmOf(AP(0));
                  If S >= 0 Then Begin SFlush(S); Strm[S].BufMode := AD(2) And 3; If Strm[S].BufMode = 3 Then Strm[S].BufMode := 2; End;
                  RetI(0);
                End;
    L_SETBUF : Begin S := StrmOf(AP(0)); If S >= 0 Then Begin SFlush(S); If AP(1) = 0 Then Strm[S].BufMode := 2 Else Strm[S].BufMode := 0; End; End;
    L_SETLINEBUF : Begin S := StrmOf(AP(0)); If S >= 0 Then Strm[S].BufMode := 1; RetI(0); End;
    L_PERROR : Begin
                 K := LongInt(RdD(ErrnoA));
                 SFlush(1);
                 SinkK := SK_STREAM; SinkS := 2; SinkN := 0;
                 If (AP(0) <> 0) And (RdB(AP(0)) <> 0) Then
                 Begin
                   SWrite(2, AP(0), GLen(AP(0))); OutS(': ');
                 End;
                 OutS(ErrText(K)); OutB(10);
                 SFlush(2);
               End;
    L_REMOVE : Begin
                 Str := OsPath(GStr(AP(0)));
                 K := HAttr(Str);
                 If K = -1 Then Begin SetErrno(ENOENT); RetI(-1); End
                 Else If (K And $10) <> 0 Then Begin If HRmDir(Str) Then RetI(0) Else Begin SetErrno(HLastErr); RetI(-1); End; End
                 Else If HDelete(Str) Then RetI(0) Else Begin SetErrno(HLastErr); RetI(-1); End;
               End;
    L_RENAME : If HRename(OsPath(GStr(AP(0))), OsPath(GStr(AP(1)))) Then RetI(0) Else Begin SetErrno(HLastErr); RetI(-1); End;
    L_TMPFILE : Begin
                  Repeat
                    Inc(TmpCnt);
                    Str := 'MACT' + Copy(IStr(10000 + (HPid + TmpCnt) Mod 10000), 2, 4) + '.TMP';
                  Until HAttr(Str) = -1;
                  P := SOpen(Str, 'w+', -1);
                  If P <> 0 Then Strm[StrmOf(P)].Tmp := Str;
                  RetI(P);
                End;
    L_MKSTEMP, L_MKTEMP, L_TMPNAM :
      Begin
        If Id = L_TMPNAM Then
        Begin
          A := AP(0);
          If A = 0 Then A := TmpNmBuf;
          PutGStr(A, 'MACTXXXXXX');
        End
        Else A := AP(0);
        L := GLen(A);
        Repeat
          Inc(TmpCnt);
          Str := IStr(100000 + (HPid * 7 + TmpCnt) Mod 900000);
          K := L - 1; J := Length(Str);
          While (K >= 0) And (RdB(A + LongWord(K)) = Ord('X')) And (J >= 1) Do Dec(K);
          K := L - 1; J := Length(Str);
          While (K >= 0) And (J >= 1) And ((RdB(A + LongWord(K)) = Ord('X')) Or ((RdB(A + LongWord(K)) >= 48) And (RdB(A + LongWord(K)) <= 57) And (L - K <= 6))) Do
          Begin
            WrB(A + LongWord(K), Ord(Str[J])); Dec(K); Dec(J);
          End;
        Until HAttr(OsPath(GStr(A))) = -1;
        If Id = L_MKSTEMP Then
        Begin
          R := SysOpen(OsPath(GStr(A)), 2 Or $40 Or $80);
          If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(R);
        End
        Else RetI(A);
      End;
    L_SCANF : Begin ScStr := 0; ScS := 0; ScCnt := 0; VaStart(V, 1, 0); RetI(DoScan(AP(0), V)); End;
    L_FSCANF : Begin
                 S := StrmOf(AP(0));
                 If SStr(S) Then Begin ScStr := 0; ScS := S; ScCnt := 0; VaStart(V, 2, 0); RetI(DoScan(AP(1), V)); End Else RetI(-1);
               End;
    L_SSCANF : Begin ScStr := AP(0); ScCnt := 0; VaStart(V, 2, 0); RetI(DoScan(AP(1), V)); End;
    L_VSCANF : Begin ScStr := 0; ScS := 0; ScCnt := 0; VaList(V, AP(1)); RetI(DoScan(AP(0), V)); End;
    L_VFSCANF : Begin
                  S := StrmOf(AP(0));
                  If SStr(S) Then Begin ScStr := 0; ScS := S; ScCnt := 0; VaList(V, AP(2)); RetI(DoScan(AP(1), V)); End Else RetI(-1);
                End;
    L_VSSCANF : Begin ScStr := AP(0); ScCnt := 0; VaList(V, AP(2)); RetI(DoScan(AP(1), V)); End;
    L_FGETPOS : Begin S := StrmOf(AP(0)); If SStr(S) Then Begin WrQ(AP(1), STell(S)); RetI(0); End Else RetI(-1); End;
    L_FSETPOS : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SSeek(S, RdQ(AP(1)), 0)) Else RetI(-1); End;
    L_FLOCKFILE : ;
    L_FTRYLOCKFILE : RetI(0);
    L_POPEN : Begin SetErrno(ENOSYS); RetI(0); End;
    L_PCLOSE : Begin SetErrno(ECHILD); RetI(-1); End;
    { --- chaines --- }
    L_STRLEN : RetI(GLen(AP(0)));
    L_STRNLEN : Begin N := 0; While (N < AI(1)) And (RdB(AP(0) + LongWord(N)) <> 0) Do Inc(N); RetI(N); End;
    L_STRCPY, L_STPCPY, L___STRCPY_CHK, L___STPCPY_CHK :
      Begin
        N := GLen(AP(1));
        If (Id = L___STRCPY_CHK) Or (Id = L___STPCPY_CHK) Then ChkOvf(N + 1, AI(2));
        MoveG(AP(0), AP(1), N + 1);
        If (Id = L_STPCPY) Or (Id = L___STPCPY_CHK) Then RetI(AP(0) + LongWord(N)) Else RetI(AP(0));
      End;
    L_STRNCPY, L_STPNCPY, L___STRNCPY_CHK :
      Begin
        If Id = L___STRNCPY_CHK Then ChkOvf(AI(2), AI(3));
        N := 0;
        While (N < AI(2)) And (RdB(AP(1) + LongWord(N)) <> 0) Do Inc(N);
        MoveG(AP(0), AP(1), N);
        If N < AI(2) Then FillGuest(AP(0) + LongWord(N), 0, AI(2) - N);
        If Id = L_STPNCPY Then RetI(AP(0) + LongWord(N)) Else RetI(AP(0));
      End;
    L_STRCAT, L___STRCAT_CHK :
      Begin
        N := GLen(AP(0)); N2 := GLen(AP(1));
        If Id = L___STRCAT_CHK Then ChkOvf(N + N2 + 1, AI(2));
        MoveG(AP(0) + LongWord(N), AP(1), N2 + 1);
        RetI(AP(0));
      End;
    L_STRNCAT, L___STRNCAT_CHK :
      Begin
        N := GLen(AP(0)); N2 := 0;
        While (N2 < AI(2)) And (RdB(AP(1) + LongWord(N2)) <> 0) Do Inc(N2);
        If Id = L___STRNCAT_CHK Then ChkOvf(N + N2 + 1, AI(3));
        MoveG(AP(0) + LongWord(N), AP(1), N2);
        WrB(AP(0) + LongWord(N + N2), 0);
        RetI(AP(0));
      End;
    L_STRCMP, L_STRNCMP, L_STRCASECMP, L_STRNCASECMP :
      Begin
        A := AP(0); B := AP(1);
        If (Id = L_STRNCMP) Or (Id = L_STRNCASECMP) Then N := AI(2) Else N := $7FFFFFFFFFFF;
        R := 0;
        While N > 0 Do
        Begin
          K := RdB(A); J := RdB(B);
          If (Id = L_STRCASECMP) Or (Id = L_STRNCASECMP) Then
          Begin
            If (K >= 65) And (K <= 90) Then K := K + 32;
            If (J >= 65) And (J <= 90) Then J := J + 32;
          End;
          If (K <> J) Or (K = 0) Then
          Begin
            R := K - J;
            Break;
          End;
          Inc(A); Inc(B); Dec(N);
        End;
        RetI(R);
      End;
    L_STRCHR, L_STRRCHR :
      Begin
        A := AP(0); Ch := AD(1) And 255; Q := 0;
        Repeat
          K := RdB(A);
          If K = Ch Then
          Begin
            Q := A;
            If Id = L_STRCHR Then Break;
          End;
          Inc(A);
        Until K = 0;
        RetI(Q);
      End;
    L_STRSTR, L_STRCASESTR :
      Begin
        A := AP(0); B := AP(1); L := GLen(B); Q := 0;
        If L = 0 Then Q := A
        Else
          While RdB(A) <> 0 Do
          Begin
            Ok := True;
            For K := 0 To L - 1 Do
            Begin
              J := RdB(A + LongWord(K)); M := RdB(B + LongWord(K));
              If Id = L_STRCASESTR Then
              Begin
                If (J >= 65) And (J <= 90) Then J := J + 32;
                If (M >= 65) And (M <= 90) Then M := M + 32;
              End;
              If J <> M Then
              Begin
                Ok := False;
                Break;
              End;
            End;
            If Ok Then
            Begin
              Q := A;
              Break;
            End;
            Inc(A);
          End;
        RetI(Q);
      End;
    L_STRDUP, L_STRNDUP :
      Begin
        N := GLen(AP(0));
        If (Id = L_STRNDUP) And (N > AI(1)) Then N := AI(1);
        P := GMalloc(N + 1);
        If P <> 0 Then
        Begin
          MoveG(P, AP(0), N);
          WrB(P + LongWord(N), 0);
        End
        Else SetErrno(ENOMEM);
        RetI(P);
      End;
    L_STRTOK, L_STRTOK_R :
      Begin
        A := AP(0);
        If A = 0 Then
        Begin
          If Id = L_STRTOK Then A := StrTokSave Else A := LongWord(RdQ(AP(2)));
        End;
        Q := 0;
        If A <> 0 Then
        Begin
          { sauter les separateurs }
          While (RdB(A) <> 0) And (GLen(AP(1)) > 0) Do
          Begin
            Ok := False;
            K := 0;
            While RdB(AP(1) + LongWord(K)) <> 0 Do
            Begin
              If RdB(AP(1) + LongWord(K)) = RdB(A) Then Ok := True;
              Inc(K);
            End;
            If Not Ok Then Break;
            Inc(A);
          End;
          If RdB(A) <> 0 Then
          Begin
            Q := A;
            While RdB(A) <> 0 Do
            Begin
              Ok := False;
              K := 0;
              While RdB(AP(1) + LongWord(K)) <> 0 Do
              Begin
                If RdB(AP(1) + LongWord(K)) = RdB(A) Then Ok := True;
                Inc(K);
              End;
              If Ok Then Break;
              Inc(A);
            End;
            If RdB(A) <> 0 Then
            Begin
              WrB(A, 0); Inc(A);
            End;
          End
          Else A := 0;
        End;
        If Id = L_STRTOK Then StrTokSave := A Else WrQ(AP(2), A);
        RetI(Q);
      End;
    L_STRSEP :
      Begin
        A := LongWord(RdQ(AP(0)));
        RetI(A);
        If A <> 0 Then
        Begin
          While RdB(A) <> 0 Do
          Begin
            Ok := False;
            K := 0;
            While RdB(AP(1) + LongWord(K)) <> 0 Do
            Begin
              If RdB(AP(1) + LongWord(K)) = RdB(A) Then Ok := True;
              Inc(K);
            End;
            If Ok Then Break;
            Inc(A);
          End;
          If RdB(A) <> 0 Then
          Begin
            WrB(A, 0);
            WrQ(AP(0), A + 1);
          End
          Else WrQ(AP(0), 0);
        End;
      End;
    L_STRSPN, L_STRCSPN, L_STRPBRK :
      Begin
        A := AP(0); N := 0;
        While RdB(A + LongWord(N)) <> 0 Do
        Begin
          Ok := False;
          K := 0;
          While RdB(AP(1) + LongWord(K)) <> 0 Do
          Begin
            If RdB(AP(1) + LongWord(K)) = RdB(A + LongWord(N)) Then Ok := True;
            Inc(K);
          End;
          If (Id = L_STRSPN) And Not Ok Then Break;
          If (Id <> L_STRSPN) And Ok Then Break;
          Inc(N);
        End;
        If Id = L_STRPBRK Then
        Begin
          If RdB(A + LongWord(N)) = 0 Then RetI(0) Else RetI(A + LongWord(N));
        End
        Else RetI(N);
      End;
    L_STRERROR : Begin PutGStr(StrErrBuf, ErrText(AD(0))); RetI(StrErrBuf); End;
    L_STRERROR_R : Begin
                     Str := ErrText(AD(0));
                     If AI(2) > 0 Then
                     Begin
                       If Length(Str) >= AI(2) Then Str := Copy(Str, 1, AI(2) - 1);
                       PutGStr(AP(1), Str);
                     End;
                     RetI(0);
                   End;
    L_STRSIGNAL : Begin PutGStr(StrErrBuf, SigText(AD(0))); RetI(StrErrBuf); End;
    L_STRLCPY, L_STRXFRM, L___STRLCPY_CHK :
      Begin
        N := GLen(AP(1));
        If Id = L___STRLCPY_CHK Then ChkOvf(AI(2), AI(3));
        If AI(2) > 0 Then
        Begin
          N2 := N;
          If N2 > AI(2) - 1 Then N2 := AI(2) - 1;
          MoveG(AP(0), AP(1), N2);
          WrB(AP(0) + LongWord(N2), 0);
        End;
        RetI(N);
      End;
    L_STRLCAT, L___STRLCAT_CHK :
      Begin
        If Id = L___STRLCAT_CHK Then ChkOvf(AI(2), AI(3));
        N := 0;
        While (N < AI(2)) And (RdB(AP(0) + LongWord(N)) <> 0) Do Inc(N);
        N2 := GLen(AP(1));
        If N < AI(2) Then
        Begin
          R := N2;
          If R > AI(2) - N - 1 Then R := AI(2) - N - 1;
          MoveG(AP(0) + LongWord(N), AP(1), R);
          WrB(AP(0) + LongWord(N + R), 0);
        End;
        RetI(N + N2);
      End;
    { --- memoire --- }
    L_MEMCPY, L_MEMMOVE, L___MEMCPY_CHK, L___MEMMOVE_CHK :
      Begin
        If (Id = L___MEMCPY_CHK) Or (Id = L___MEMMOVE_CHK) Then ChkOvf(AI(2), AI(3));
        MoveG(AP(0), AP(1), AI(2));
        RetI(AP(0));
      End;
    L_BCOPY : MoveG(AP(1), AP(0), AI(2));
    L_MEMSET, L___MEMSET_CHK :
      Begin
        If Id = L___MEMSET_CHK Then ChkOvf(AI(2), AI(3));
        FillGuest(AP(0), AD(1) And 255, AI(2));
        RetI(AP(0));
      End;
    L_BZERO : FillGuest(AP(0), 0, AI(1));
    L_MEMSET_PATTERN4, L_MEMSET_PATTERN8, L_MEMSET_PATTERN16 :
      Begin
        If Id = L_MEMSET_PATTERN4 Then L := 4 Else If Id = L_MEMSET_PATTERN8 Then L := 8 Else L := 16;
        For N := 0 To AI(2) - 1 Do WrB(AP(0) + LongWord(N), RdB(AP(1) + LongWord(N Mod L)));
      End;
    L_MEMCMP :
      Begin
        R := 0;
        For N := 0 To AI(2) - 1 Do
        Begin
          K := RdB(AP(0) + LongWord(N)); J := RdB(AP(1) + LongWord(N));
          If K <> J Then
          Begin
            R := K - J;
            Break;
          End;
        End;
        RetI(R);
      End;
    L_MEMCHR, L_MEMRCHR :
      Begin
        Q := 0;
        If Id = L_MEMCHR Then
        Begin
          For N := 0 To AI(2) - 1 Do
            If RdB(AP(0) + LongWord(N)) = (AD(1) And 255) Then
            Begin
              Q := AP(0) + LongWord(N);
              Break;
            End;
        End
        Else
          For N := AI(2) - 1 DownTo 0 Do
            If RdB(AP(0) + LongWord(N)) = (AD(1) And 255) Then
            Begin
              Q := AP(0) + LongWord(N);
              Break;
            End;
        RetI(Q);
      End;
    L_MEMCCPY :
      Begin
        Q := 0;
        For N := 0 To AI(3) - 1 Do
        Begin
          K := RdB(AP(1) + LongWord(N));
          WrB(AP(0) + LongWord(N), K);
          If K = (AD(2) And 255) Then
          Begin
            Q := AP(0) + LongWord(N) + 1;
            Break;
          End;
        End;
        RetI(Q);
      End;
    L_FFS : Begin K := AD(0); J := 0; If K <> 0 Then Begin J := 1; While (K And 1) = 0 Do Begin K := K Shr 1; Inc(J); End; End; RetI(J); End;
    { --- tas --- }
    L_MALLOC : Begin P := GMalloc(AI(0)); If P = 0 Then SetErrno(ENOMEM); RetI(P); End;
    L_CALLOC : Begin
                 N := AI(0) * AI(1);
                 P := GMalloc(N);
                 If P = 0 Then SetErrno(ENOMEM)
                 Else If Not HFresh Then FillGuest(P, 0, N);
                 RetI(P);
               End;
    L_REALLOC, L_REALLOCF :
      Begin
        P := GRealloc(AP(0), AI(1));
        If P = 0 Then
        Begin
          SetErrno(ENOMEM);
          If Id = L_REALLOCF Then GFree(AP(0));
        End;
        RetI(P);
      End;
    L_FREE : GFree(AP(0));
    L_POSIX_MEMALIGN : Begin
                         P := GMallocAl(AI(2), AI(1));
                         If P = 0 Then RetI(ENOMEM) Else Begin WrQ(AP(0), P); RetI(0); End;
                       End;
    L_ALIGNED_ALLOC : RetI(GMallocAl(AI(1), AI(0)));
    L_VALLOC : RetI(GMallocAl(AI(0), 4096));
    L_MALLOC_SIZE : RetI(GCap(AP(0)));
    { --- fin du programme --- }
    L_EXIT : Begin DoExit(AD(0)); NoRet := True; End;
    L__EXIT : Begin FlushAll; GuestExit(AD(0)); NoRet := True; End;
    L_ABORT : LibAbort('');
    L_ATEXIT, L___CXA_ATEXIT :
      Begin
        If NAtExit < MaxAtExit Then
        Begin
          AtFn[NAtExit] := AI(0);
          If Id = L_ATEXIT Then AtKind[NAtExit] := 0 Else AtKind[NAtExit] := 1;
          AtArg[NAtExit] := AI(1);
          Inc(NAtExit);
          RetI(0);
        End
        Else RetI(-1);
      End;
    L___CXA_FINALIZE : ;
    { --- conversions --- }
    L_ATOI : RetI(LongInt(GStrToI(AP(0), 10, False, A)));
    L_ATOL : RetI(GStrToI(AP(0), 10, False, A));
    L_ATOF : RetF(DoubleOf(GStrToD(AP(0), A)));
    L_STRTOL, L_STRTOUL :
      Begin
        R := GStrToI(AP(0), AD(2), Id = L_STRTOUL, A);
        If AP(1) <> 0 Then WrQ(AP(1), A);
        RetI(R);
      End;
    L_STRTOD, L_STRTOF :
      Begin
        X := GStrToD(AP(0), A);
        If AP(1) <> 0 Then WrQ(AP(1), A);
        If Id = L_STRTOF Then RetFs(DoubleOf(X)) Else RetF(DoubleOf(X));
      End;
    L_ABS : Begin K := AD(0); If K < 0 Then K := -K; RetI(LongWord(K)); End;
    L_LABS : Begin R := AI(0); If R < 0 Then R := -R; RetI(R); End;
    L_DIV : Begin
              K := AD(0); J := AD(1);
              If J = 0 Then DivError
              Else RetI(Int64(LongWord(K Div J)) Or (Int64(LongWord(K Mod J)) Shl 32));
            End;
    L_LDIV : Begin
               If AI(1) = 0 Then DivError
               Else
               Begin
                 R := AI(0) Div AI(1); N := AI(0) Mod AI(1);
                 RetI(R); RetI2(N);
               End;
             End;
    L_QSORT : QSortG(AP(0), AI(1), AI(2), AI(3), 0, False);
    L_QSORT_R : QSortG(AP(0), AI(1), AI(2), AI(4), AI(3), True);
    L_BSEARCH :
      Begin
        A := AP(1); N := AI(2); N2 := AI(3); P := AP(0); Fn := AI(4);
        Q := 0; L := 0; M := LongInt(N) - 1;
        While L <= M Do
        Begin
          K := (L + M) Div 2;
          R := LongInt(CallG(Fn, 2, P, A + LongWord(K) * LongWord(N2), 0, 0, 0));
          If R = 0 Then
          Begin
            Q := A + LongWord(K) * LongWord(N2);
            Break;
          End;
          If R < 0 Then M := K - 1 Else L := K + 1;
        End;
        RetI(Q);
      End;
    { --- nombres pseudo-aleatoires (memes suites que macOS) --- }
    L_RAND : Begin RandNext := GoodRand(RandNext); RetI(RandNext Mod $80000000); End;
    L_SRAND : RandNext := LongWord(AD(0));
    L_RAND_R : Begin
                 R := GoodRand(RdD(AP(0)));
                 WrD(AP(0), LongWord(R));
                 RetI(R Mod $80000000);
               End;
    L_RANDOM : RetI(BsdRandom);
    L_SRANDOM : BsdSrandom(LongWord(AD(0)));
    L_ARC4RANDOM : RetI(LongWord(Rnd64 Shr 16));
    L_ARC4RANDOM_UNIFORM : If LongWord(AD(0)) < 2 Then RetI(0) Else RetI(LongWord(Rnd64 Shr 16) Mod LongWord(AD(0)));
    L_ARC4RANDOM_BUF, L_GETENTROPY :
      Begin
        For N := 0 To AI(1) - 1 Do WrB(AP(0) + LongWord(N), LongInt(Rnd64 Shr 24) And 255);
        RetI(0);
      End;
    { --- environnement --- }
    L_GETENV : RetI(GGetEnv(AP(0)));
    L_SETENV : RetI(GSetEnv(AP(0), AP(1), AD(2) <> 0));
    L_UNSETENV : Begin GUnsetEnv(AP(0)); RetI(0); End;
    L_PUTENV : Begin
                 A := AP(0); L := NameLen(A);
                 K := EnvFind(A, L);
                 If K < 0 Then
                 Begin
                   If NEnvP < MaxEnv - 1 Then
                   Begin
                     EnvP[NEnvP] := A; Inc(NEnvP);
                   End;
                 End
                 Else EnvP[K] := A;
                 EnvPublish;
                 RetI(0);
               End;
    L_SYSTEM : Begin
                 If AP(0) = 0 Then RetI(1)
                 Else
                 Begin
                   FlushAll;
                   {$IFDEF HOSTFPC}
                   RetI(fpSystem(GStr(AP(0))));
                   {$ELSE}
                   Str := GetEnv('COMSPEC');
                   If Str = '' Then Str := 'C:\CMD.EXE';
                   RetI(Int64(RunProgram(Str, '/C ' + GStr(AP(0)))) Shl 8);
                   {$ENDIF}
                 End;
               End;
    L_REALPATH : Begin
                   Str := GStr(AP(0));
                   If HAttr(OsPath(Str)) = -1 Then
                   Begin
                     SetErrno(ENOENT); RetI(0);
                   End
                   Else
                   Begin
                     Str := FullMac(Str);
                     A := AP(1);
                     If A = 0 Then A := GMalloc(1024);
                     PutGStr(A, Str);
                     RetI(A);
                   End;
                 End;
    L_GETPROGNAME : RetI(RdQ(DataAdr[D___PROGNAME]));
    L_SETPROGNAME : WrQ(DataAdr[D___PROGNAME], AI(0));
    { --- ctype --- }
    L_ISALNUM : RetI(Ord(CTest(AD(0), CT_A Or CT_D)));
    L_ISALPHA : RetI(Ord(CTest(AD(0), CT_A)));
    L_ISBLANK : RetI(Ord(CTest(AD(0), CT_B)));
    L_ISCNTRL : RetI(Ord(CTest(AD(0), CT_C)));
    L_ISDIGIT : RetI(Ord(CTest(AD(0), CT_D)));
    L_ISGRAPH : RetI(Ord(CTest(AD(0), CT_G)));
    L_ISLOWER : RetI(Ord(CTest(AD(0), CT_L)));
    L_ISPRINT : RetI(Ord(CTest(AD(0), CT_R)));
    L_ISPUNCT : RetI(Ord(CTest(AD(0), CT_P)));
    L_ISSPACE : RetI(Ord(CTest(AD(0), CT_S)));
    L_ISUPPER : RetI(Ord(CTest(AD(0), CT_U)));
    L_ISXDIGIT : RetI(Ord(CTest(AD(0), CT_X)));
    L_ISASCII : RetI(Ord((AD(0) >= 0) And (AD(0) < 128)));
    L_TOLOWER : Begin K := AD(0); If (K >= 65) And (K <= 90) Then K := K + 32; RetI(K); End;
    L_TOUPPER : Begin K := AD(0); If (K >= 97) And (K <= 122) Then K := K - 32; RetI(K); End;
    L___MASKRUNE : RetI(RuneType(AD(0)) And LongWord(AI(1)));
    L_DIGITTOINT : Begin K := DigVal(AD(0)); If K > 15 Then K := 0; RetI(K); End;
    { --- mathematiques --- }
    L_SIN, L_COS, L_TAN, L_ASIN, L_ACOS, L_ATAN, L_ATAN2, L_SINH, L_COSH, L_TANH, L_ASINH, L_ACOSH,
    L_ATANH, L_EXP, L_EXP2, L___EXP10, L_EXPM1, L_LOG, L_LOG2, L_LOG10, L_LOG1P, L_POW, L_SQRT, L_CBRT,
    L_HYPOT, L_FLOOR, L_CEIL, L_ROUND, L_TRUNC, L_RINT, L_FABS, L_FMOD, L_REMAINDER, L_FMIN, L_FMAX,
    L_FDIM, L_COPYSIGN :
      Begin
        D := AF(0);
        If IsNaND(D) And (Id <> L_POW) And (Id <> L_FMIN) And (Id <> L_FMAX) Then RetF(D)
        Else If IsInfD(D) And ((Id = L_FLOOR) Or (Id = L_CEIL) Or (Id = L_ROUND) Or (Id = L_TRUNC) Or (Id = L_RINT) Or (Id = L_SQRT) And (D > 0)) Then RetF(D)
        Else RetF(DoubleOf(MathFn(Id, D, AF(1))));
      End;
    L_SINF, L_COSF, L_TANF, L_SQRTF, L_POWF, L_EXPF, L_LOGF, L_FLOORF, L_CEILF, L_FABSF, L_FMODF,
    L_ROUNDF, L_ATAN2F :
      Begin
        Case Id Of
          L_SINF : K := L_SIN; L_COSF : K := L_COS; L_TANF : K := L_TAN; L_SQRTF : K := L_SQRT;
          L_POWF : K := L_POW; L_EXPF : K := L_EXP; L_LOGF : K := L_LOG; L_FLOORF : K := L_FLOOR;
          L_CEILF : K := L_CEIL; L_FABSF : K := L_FABS; L_FMODF : K := L_FMOD; L_ROUNDF : K := L_ROUND;
        Else
          K := L_ATAN2;
        End;
        RetFs(DoubleOf(MathFn(K, AFs(0), AFs(1))));
      End;
    L_LROUND : Begin X := MathFn(L_ROUND, AF(0), 0); RetI(ExtToI64(X, $037F)); End;
    L_LRINT : RetI(ExtToI64(AF(0), $037F));
    L_LDEXP : Begin FA80 := AF(0); FB80 := AD(0); HostX87(12); RetF(DoubleOf(FA80)); End;
    L_FREXP : Begin
                T.D := AF(0);
                K := LongInt((T.Q Shr 52) And $7FF);
                If (T.D = 0) Or (K = $7FF) Then
                Begin
                  WrD(AP(0), 0); RetF(T.D);
                End
                Else
                Begin
                  J := 0;
                  If K = 0 Then
                  Begin
                    T.D := T.D * 18014398509481984.0; J := -54;
                    K := LongInt((T.Q Shr 52) And $7FF);
                  End;
                  WrD(AP(0), LongWord(K - 1022 + J));
                  T.Q := (T.Q And Int64($800FFFFFFFFFFFFF)) Or (Int64(1022) Shl 52);
                  RetF(T.D);
                End;
              End;
    L_MODF : Begin
               D := AF(0);
               If IsInfD(D) Then Begin WrQ(AP(0), DToQ(D)); RetF(0); End
               Else
               Begin
                 X := XRound(D, $0F7F);
                 WrQ(AP(0), DToQ(X));
                 RetF(D - X);
               End;
             End;
    L_NAN : RetF(MakeNaN);
    L___SINCOS_STRET : Begin
                         D := AF(0);
                         RetFN(1, DoubleOf(XCos(D)));
                         RetF(DoubleOf(XSin(D)));
                       End;
    { --- temps --- }
    L_TIME : Begin
               HTime(R, K);
               If AP(0) <> 0 Then WrQ(AP(0), R);
               RetI(R);
             End;
    L_CLOCK : RetI(Int64(HTicks - StartTicks) * 1000);
    L_GETTIMEOFDAY : Begin
                       HTime(R, K);
                       If AP(0) <> 0 Then Begin WrQ(AP(0), R); WrQ(AP(0) + 8, K); End;
                       If AP(1) <> 0 Then FillGuest(AP(1), 0, 8);
                       RetI(0);
                     End;
    L_LOCALTIME : Begin PutTm(RdQ(AP(0)), TmBuf); RetI(TmBuf); End;
    L_LOCALTIME_R : Begin PutTm(RdQ(AP(0)), AP(1)); RetI(AP(1)); End;
    L_MKTIME : Begin R := TmToTime(AP(0)); PutTm(R, AP(0)); RetI(R); End;
    L_STRFTIME : RetI(GStrftime(AP(0), AI(1), AP(2), AP(3)));
    L_CTIME : Begin PutTm(RdQ(AP(0)), TmBuf); RetI(AscTime(TmBuf, AscBuf)); End;
    L_CTIME_R : Begin PutTm(RdQ(AP(0)), TmBuf); RetI(AscTime(TmBuf, AP(1))); End;
    L_ASCTIME : RetI(AscTime(AP(0), AscBuf));
    L_ASCTIME_R : RetI(AscTime(AP(0), AP(1)));
    L_DIFFTIME : RetF(AI(0) - AI(1));
    L_NANOSLEEP : Begin
                    FlushAll;
                    HSleep(LongInt(RdQ(AP(0)) * 1000 + RdQ(AP(0) + 8) Div 1000000));
                    If AP(1) <> 0 Then FillGuest(AP(1), 0, 16);
                    RetI(0);
                  End;
    L_SLEEP : Begin FlushAll; HSleep(AD(0) * 1000); RetI(0); End;
    L_USLEEP : Begin FlushAll; HSleep(AD(0) Div 1000); RetI(0); End;
    L_CLOCK_GETTIME : Begin
                        If AD(0) = 0 Then
                        Begin
                          HTime(R, K);
                          WrQ(AP(1), R); WrQ(AP(1) + 8, Int64(K) * 1000);
                        End
                        Else
                        Begin
                          K := HTicks - StartTicks;
                          WrQ(AP(1), K Div 1000); WrQ(AP(1) + 8, Int64(K Mod 1000) * 1000000);
                        End;
                        RetI(0);
                      End;
    L_CLOCK_GETRES : Begin If AP(1) <> 0 Then Begin WrQ(AP(1), 0); WrQ(AP(1) + 8, 1000000); End; RetI(0); End;
    L_MACH_ABSOLUTE_TIME : RetI(Int64(HTicks - StartTicks) * 1000000);
    L_MACH_TIMEBASE_INFO : Begin WrD(AP(0), 1); WrD(AP(0) + 4, 1); RetI(0); End;
    L_TZSET : ;
    { --- unistd --- }
    L_READ, L_WRITE, L_OPEN, L_CLOSE, L_LSEEK, L_DUP, L_DUP2, L_FTRUNCATE, L_IOCTL :
      Begin
        Case Id Of
          L_READ : Begin
                     S := 0;
                     If (AI(0) = 0) Then FlushCon;
                     R := SysRead(AI(0), AP(1), AI(2));
                   End;
          L_WRITE : Begin
                      If (AI(0) = 1) Or (AI(0) = 2) Then FlushAll;
                      R := SysWrite(AI(0), AP(1), AI(2));
                    End;
          L_OPEN : R := SysOpen(OsPath(GStr(AP(0))), MacOFlags(AI(1)));
          L_CLOSE : R := SysClose(AI(0));
          L_LSEEK : R := SysLseek(AI(0), AI(1), AD(2));
          L_DUP : Begin
                    If Not FdOk(AI(0)) Then R := -EBADF
                    Else Begin K := NewFd(0); If K >= 0 Then Fds[K] := Fds[AI(0)]; R := K; End;
                  End;
          L_DUP2 : Begin
                     If Not FdOk(AI(0)) Or (AI(1) < 0) Or (AI(1) >= MaxFd) Then R := -EBADF
                     Else
                     Begin
                       If AI(1) <> AI(0) Then
                       Begin
                         If Fds[AI(1)].Kind <> FK_FREE Then SysClose(AI(1));
                         Fds[AI(1)] := Fds[AI(0)];
                       End;
                       R := AI(1);
                     End;
                   End;
          L_FTRUNCATE : If FdOk(AI(0)) And (Fds[AI(0)].Kind = FK_FILE) Then
                        Begin If HTruncate(Fds[AI(0)].H, AI(1)) Then R := 0 Else R := -EIO; End
                        Else R := -EINVAL;
        Else
          R := SysIoctl(AI(0), LongWord(AI(1)), VArgP(2, 2));
        End;
        If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(R);
      End;
    L_UNLINK : If HDelete(OsPath(GStr(AP(0)))) Then RetI(0) Else Begin SetErrno(ENOENT); RetI(-1); End;
    L_ACCESS : If HAttr(OsPath(GStr(AP(0)))) = -1 Then Begin SetErrno(ENOENT); RetI(-1); End Else RetI(0);
    L_GETCWD : Begin
                 Str := MacCwd;
                 A := AP(0);
                 If A = 0 Then
                 Begin
                   N := AI(1); If N < Length(Str) + 1 Then N := 1024;
                   A := GMalloc(N);
                 End
                 Else If AI(1) < Length(Str) + 1 Then
                 Begin
                   SetErrno(ERANGE); A := 0;
                 End;
                 If A <> 0 Then PutGStr(A, Str);
                 RetI(A);
               End;
    L_CHDIR : If HChDir(OsPath(GStr(AP(0)))) Then RetI(0) Else Begin SetErrno(ENOENT); RetI(-1); End;
    L_MKDIR : Begin
                Str := OsPath(GStr(AP(0)));
                If HAttr(Str) <> -1 Then Begin SetErrno(EEXIST); RetI(-1); End
                Else If HMkDir(Str) Then RetI(0) Else Begin SetErrno(HLastErr); RetI(-1); End;
              End;
    L_RMDIR : If HRmDir(OsPath(GStr(AP(0)))) Then RetI(0) Else Begin SetErrno(HLastErr); RetI(-1); End;
    L_GETPID : RetI(HPid);
    L_GETPPID : RetI(1);
    L_GETUID : RetI(501);
    L_GETGID : RetI(20);
    L_ISATTY : If FdOk(AI(0)) And FdIsCon(AI(0)) Then RetI(1) Else Begin SetErrno(ENOTTY); RetI(0); End;
    L_SYSCONF : Case AD(0) Of
                  29, 47 : RetI(4096);           { _SC_PAGESIZE }
                  57, 58 : RetI(1);              { _SC_NPROCESSORS_CONF / ONLN }
                  3 : RetI(100);                 { _SC_CLK_TCK }
                  5 : RetI(MaxFd);               { _SC_OPEN_MAX }
                  1 : RetI(262144);              { _SC_ARG_MAX }
                  200 : RetI(65536);             { _SC_PHYS_PAGES }
                Else
                  Begin SetErrno(EINVAL); RetI(-1); End;
                End;
    L_STAT, L_FSTAT :
      Begin
        If Id = L_STAT Then R := SysStat(OsPath(GStr(AP(0))), AP(1)) Else R := SysFStat(AI(0), AP(1));
        If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(0);
      End;
    L_FCNTL : Begin
                If Not FdOk(AI(0)) Then Begin SetErrno(EBADF); RetI(-1); End
                Else Case AD(1) Of
                  0, 67 : Begin K := NewFd(LongInt(VArgP(2, 2))); If K >= 0 Then Fds[K] := Fds[AI(0)]; RetI(K); End;
                  3 : RetI(Fds[AI(0)].Flags And 3);
                  50 : Begin PutGStr(VArgP(2, 2), FullMac(LxPath(Fds[AI(0)].Path))); RetI(0); End;
                Else
                  RetI(0);
                End;
              End;
    L_PIPE, L_FORK, L_WAITPID : Begin If Id = L_WAITPID Then SetErrno(ECHILD) Else SetErrno(ENOSYS); RetI(-1); End;
    L_EXECL, L_EXECLP :
      Begin
        { execl(chemin, arg0, arg1, ..., NULL) : argv construit sur le tas }
        VaStart(V, 1, 0);
        A := GMalloc(8 * 260);
        K := 0;
        Repeat
          N := VaI(V);
          WrQ(A + LongWord(K * 8), N);
          Inc(K);
        Until (N = 0) Or (K >= 259);
        WrQ(A + LongWord(K * 8), 0);
        Str := GStr(AP(0));
        {$IFNDEF HOSTFPC}
        If (Id = L_EXECLP) And (Pos('/', Str) = 0) And (Pos('\', Str) = 0) Then
        Begin
          Str2 := FSearch(Str, GetEnv('PATH'));
          If Str2 = '' Then Str2 := FSearch(Str + '.EXE', GetEnv('PATH'));
          If Str2 <> '' Then Str := Str2;
        End;
        {$ENDIF}
        DoExecv(Str, A);
      End;
    L_EXECV :
      Begin
        Str := GStr(AP(0));
        If (Pos('/', Str) = 0) And (Pos('\', Str) = 0) Then
        Begin
          {$IFNDEF HOSTFPC}
          Str2 := FSearch(Str, GetEnv('PATH'));
          If Str2 = '' Then Str2 := FSearch(Str + '.EXE', GetEnv('PATH'));
          If Str2 <> '' Then Str := Str2;
          {$ENDIF}
        End;
        DoExecv(Str, AP(1));
      End;
    L_GETPAGESIZE : RetI(4096);
    L_GETHOSTNAME : Begin PutGStr(AP(0), 'os2zero'); RetI(0); End;
    L_UNAME : Begin
                FillGuest(AP(0), 0, 1280);
                PutGStr(AP(0), 'Darwin'); PutGStr(AP(0) + 256, 'os2zero');
                PutGStr(AP(0) + 512, OS_RELEASE);
                PutGStr(AP(0) + 768, 'Darwin Kernel Version ' + OS_RELEASE + ' (OS2-Zero MACHORUN)');
                PutGStr(AP(0) + 1024, MachName);
                RetI(0);
              End;
    L_SYSCTL : Begin R := SysCtl(AP(0), AD(1), AP(2), AP(3)); If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(0); End;
    L_SYSCTLBYNAME : Begin R := SysCtlName(GStr(AP(0)), AP(1), AP(2)); If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(0); End;
    L_TCGETATTR : Begin R := SysIoctl(AI(0), $40487413, AP(1)); If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(0); End;
    L_TCSETATTR : Begin R := SysIoctl(AI(0), $80487414, AP(2)); If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(-1); End Else RetI(0); End;
    L_CFMAKERAW : Begin
                    A := AP(0);
                    WrQ(A, RdQ(A) And Not Int64($2B00 Or $1C0 Or $20 Or $2));   { ICRNL IXON INLCR IGNCR ISTRIP BRKINT... }
                    WrQ(A + 8, RdQ(A + 8) And Not Int64(1));                   { OPOST }
                    WrQ(A + 24, RdQ(A + 24) And Not Int64($100 Or $8 Or $2 Or $4 Or $10 Or $80 Or $400));
                    WrB(A + 48, 1); WrB(A + 49, 0);
                  End;
    L_CFGETOSPEED : RetI(38400);
    L_CFSETOSPEED : RetI(0);
    L_TRUNCATE : Begin
                   K := HOpen(OsPath(GStr(AP(0))), 1, 3);
                   If K = HOST_BAD Then Begin SetErrno(ENOENT); RetI(-1); End
                   Else Begin HTruncate(K, AI(1)); HClose(K); RetI(0); End;
                 End;
    L_FSYNC, L_CHMOD : RetI(0);
    L_UMASK : RetI(18);
    L_LINK : Begin SetErrno(EPERM); RetI(-1); End;
    L_READLINK : Begin SetErrno(EINVAL); RetI(-1); End;
    L_GETLOGIN : Begin PutGStr(StrErrBuf, 'user'); RetI(StrErrBuf); End;
    L_GETRLIMIT : Begin
                    If AD(0) = 3 Then Begin WrQ(AP(1), STACK_SIZE); WrQ(AP(1) + 8, STACK_SIZE); End
                    Else If AD(0) = 8 Then Begin WrQ(AP(1), MaxFd); WrQ(AP(1) + 8, MaxFd); End
                    Else Begin WrQ(AP(1), $7FFFFFFFFFFFFFFF); WrQ(AP(1) + 8, $7FFFFFFFFFFFFFFF); End;
                    RetI(0);
                  End;
    L_SETRLIMIT : RetI(0);
    L_GETRUSAGE : Begin
                    FillGuest(AP(1), 0, 144);
                    K := HTicks - StartTicks;
                    WrQ(AP(1), K Div 1000); WrQ(AP(1) + 8, (K Mod 1000) * 1000);
                    RetI(0);
                  End;
    L_KILL, L_RAISE :
      Begin
        If Id = L_KILL Then
        Begin
          K := AD(1);
          If (AI(0) <> HPid) And (AI(0) <> 0) Then
          Begin
            SetErrno(ESRCH); RetI(-1); Exit;
          End;
        End
        Else K := AD(0);
        RetI(0);
        If (K > 0) And (K <= 64) Then
        Begin
          If MSigH[K] = 1 Then Exit;
          If MSigH[K] <> 0 Then CallG(MSigH[K], 1, K, 0, 0, 0, 0)
          Else If (K <> 20) And (K <> 23) And (K <> 28) And (K <> 18) Then
          Begin
            FlushAll;
            If K = 6 Then LibAbort('');
            If K <> 2 Then ErrLn(SigText(K) + ': ' + IStr(K));
            HExit(128 + K);
          End;
        End;
      End;
    L_SIGNAL : Begin
                 K := AD(0);
                 If (K > 0) And (K <= 64) Then
                 Begin
                   RetI(MSigH[K]); MSigH[K] := AI(1);
                 End
                 Else Begin SetErrno(EINVAL); RetI(-1); End;
               End;
    L_SIGACTION : Begin
                    K := AD(0);
                    If (K > 0) And (K <= 64) Then
                    Begin
                      If AP(2) <> 0 Then Begin FillGuest(AP(2), 0, 16); WrQ(AP(2), MSigH[K]); End;
                      If AP(1) <> 0 Then MSigH[K] := RdQ(AP(1));
                      RetI(0);
                    End
                    Else Begin SetErrno(EINVAL); RetI(-1); End;
                  End;
    L_SIGEMPTYSET : Begin WrD(AP(0), 0); RetI(0); End;
    L_SIGFILLSET : Begin WrD(AP(0), $FFFFFFFF); RetI(0); End;
    L_SIGADDSET : Begin WrD(AP(0), RdD(AP(0)) Or (LongWord(1) Shl ((AD(1) - 1) And 31))); RetI(0); End;
    L_SIGDELSET : Begin WrD(AP(0), RdD(AP(0)) And Not (LongWord(1) Shl ((AD(1) - 1) And 31))); RetI(0); End;
    L_SIGISMEMBER : RetI(Ord((RdD(AP(0)) And (LongWord(1) Shl ((AD(1) - 1) And 31))) <> 0));
    L_SIGPROCMASK : Begin If AP(2) <> 0 Then WrD(AP(2), 0); RetI(0); End;
    L_ALARM : RetI(0);
    { --- repertoires --- }
    L_OPENDIR, L_FDOPENDIR :
      Begin
        If Id = L_OPENDIR Then R := SysOpen(OsPath(GStr(AP(0))), $10000) Else
        If FdOk(AI(0)) And (Fds[AI(0)].Kind = FK_DIR) Then R := AI(0) Else R := -ENOTDIR;
        If R < 0 Then Begin SetErrno(LongInt(-R)); RetI(0); End
        Else
        Begin
          P := GMalloc(16 + 1048);
          WrD(P, LongWord(R)); WrD(P + 4, 0);
          RetI(P);
        End;
      End;
    L_READDIR : RetI(GReadDir(AP(0)));
    L_READDIR_R : Begin
                    A := GReadDir(AP(0));
                    If A <> 0 Then Begin MoveG(AP(1), A, 1048); WrQ(AP(2), AP(1)); End Else WrQ(AP(2), 0);
                    RetI(0);
                  End;
    L_CLOSEDIR : Begin SysClose(RdD(AP(0))); GFree(AP(0)); RetI(0); End;
    L_REWINDDIR : Begin K := LongInt(RdD(AP(0))); If FdOk(K) Then Fds[K].Pos := 0; End;
    L_TELLDIR : Begin K := LongInt(RdD(AP(0))); If FdOk(K) Then RetI(Fds[K].Pos) Else RetI(-1); End;
    L_SEEKDIR : Begin K := LongInt(RdD(AP(0))); If FdOk(K) Then Fds[K].Pos := AD(1); End;
    L_DIRFD : RetI(LongInt(RdD(AP(0))));
    L___ERROR : RetI(ErrnoA);
    { --- sauts non locaux --- }
    L_SETJMP, L_SIGSETJMP :
      If IsArm Then
      Begin
        { jmp_buf arm64 : x19-x30, sp, d8-d15 }
        A := AP(0);
        For K := 0 To 11 Do WrQ(A + LongWord(K * 8), XR[19 + K]);
        WrQ(A + 96, XR[31]);
        For K := 0 To 7 Do WrQ(A + 104 + LongWord(K * 8), VR[8 + K].Q[0]);
        RetI(0);
      End
      Else
      Begin
        A := AP(0);
        WrQ(A, C.Q[3]); WrQ(A + 8, C.Q[5]); WrQ(A + 16, C.Q[4] + 8);
        WrQ(A + 24, C.Q[12]); WrQ(A + 32, C.Q[13]); WrQ(A + 40, C.Q[14]); WrQ(A + 48, C.Q[15]);
        WrQ(A + 56, RdQ(LongWord(C.Q[4])));
        WrD(A + 64, Mxcsr); WrD(A + 68, FCw);
        RetI(0);
      End;
    L_LONGJMP, L_SIGLONGJMP :
      If IsArm Then
      Begin
        A := AP(0);
        K := AD(1);
        If K = 0 Then K := 1;
        For J := 0 To 11 Do XR[19 + J] := RdQ(A + LongWord(J * 8));
        XR[31] := RdQ(A + 96);
        For J := 0 To 7 Do Begin VR[8 + J].Q[0] := RdQ(A + 104 + LongWord(J * 8)); VR[8 + J].Q[1] := 0; End;
        XR[0] := K;
        APC := LongWord(XR[30]);
        NoRet := True;
      End
      Else
      Begin
        A := AP(0);
        C.Q[3] := RdQ(A); C.Q[5] := RdQ(A + 8); C.Q[4] := RdQ(A + 16);
        C.Q[12] := RdQ(A + 24); C.Q[13] := RdQ(A + 32); C.Q[14] := RdQ(A + 40); C.Q[15] := RdQ(A + 48);
        K := AD(1);
        If K = 0 Then K := 1;
        RetI(K);
        NoRet := True;
        Jump(LongWord(RdQ(A + 56)));
      End;
    { --- dyld et divers --- }
    L__NSGETENVIRON : RetI(DataAdr[D_ENVIRON]);
    L__NSGETARGC : RetI(DataAdr[D_NXARGC]);
    L__NSGETARGV : RetI(DataAdr[D_NXARGV]);
    L__NSGETPROGNAME : RetI(DataAdr[D___PROGNAME]);
    L__NSGETEXECUTABLEPATH : Begin
                               Str := GStr(ExePathA);
                               If RdD(AP(1)) < LongWord(Length(Str) + 1) Then
                               Begin
                                 WrD(AP(1), Length(Str) + 1); RetI(-1);
                               End
                               Else Begin PutGStr(AP(0), Str); RetI(0); End;
                             End;
    L__NSGETMACHEXECUTEHEADER : RetI(ImgBase);
    L___STACK_CHK_FAIL : LibAbort('pile du programme '#130'cras'#130'e (__stack_chk_fail).');
    L___ASSERT_RTN : Begin
                       FlushAll;
                       ErrLn('Assertion failed: (' + GStr(AP(3)) + '), function ' + GStr(AP(0)) + ', file ' +
                             GStr(AP(1)) + ', line ' + IStr(AD(2)) + '.');
                       LibAbort('');
                     End;
    L___CHKSTK_DARWIN : ;     { sondage de la pile : rien a faire (RAX garde) }
    L_DYLD_STUB_BINDER : LibAbort('liaison paresseuse inattendue (dyld_stub_binder).');
    L__TLV_BOOTSTRAP : RetI(TlvStart + LongWord(RdQ(AP(0) + 16)));
    L_GETOPT : RetI(GGetopt(AD(0), AP(1), AP(2)));
    L_ERR, L_ERRX : Begin
                      VaStart(V, 2, 0);
                      ErrWarn(AP(1), V, Id = L_ERR);
                      DoExit(AD(0));
                      NoRet := True;
                    End;
    L_WARN, L_WARNX : Begin VaStart(V, 1, 0); ErrWarn(AP(0), V, Id = L_WARN); End;
    L_SETLOCALE : RetI(LocaleC);
    L_LOCALECONV : RetI(LconvA);
    L___MB_CUR_MAX : RetI(1);
    L_MBTOWC, L_MBTOWC_L : Begin
                 If AP(1) = 0 Then RetI(0)
                 Else
                 Begin
                   K := RdB(AP(1));
                   If AP(0) <> 0 Then WrD(AP(0), K);
                   If K = 0 Then RetI(0) Else RetI(1);
                 End;
               End;
    L_WCTOMB : Begin If AP(0) <> 0 Then WrB(AP(0), AD(1) And 255); RetI(1); End;
    L_MBLEN : If (AP(0) = 0) Or (RdB(AP(0)) = 0) Then RetI(0) Else RetI(1);
    { --- locale C et caracteres larges --- }
    L___MB_CUR_MAX_L : RetI(1);
    L_SNPRINTF_L : Begin VaStart(V, 4, 0); RetI(VFmtMem(AP(0), AI(1), AP(3), V)); End;
    L_VSNPRINTF_L : Begin VaList(V, AP(4)); RetI(VFmtMem(AP(0), AI(1), AP(3), V)); End;
    L_ASPRINTF_L : Begin
                     VaStart(V, 3, 0);
                     P := VFmtAlloc(AP(2), V, N);
                     WrQ(AP(0), P);
                     If P = 0 Then RetI(-1) Else RetI(N);
                   End;
    L_SSCANF_L : Begin ScStr := AP(0); ScCnt := 0; VaStart(V, 3, 0); RetI(DoScan(AP(2), V)); End;
    L_STRTOD_L, L_STRTOF_L, L_STRTOLD :
      Begin
        X := GStrToD(AP(0), A);
        If AP(1) <> 0 Then WrQ(AP(1), A);
        If Id = L_STRTOF_L Then RetFs(DoubleOf(X))
        Else If Id = L_STRTOLD Then RetLD(X)
        Else RetF(DoubleOf(X));
      End;
    L_STRTOL_L, L_STRTOUL_L :
      Begin
        R := GStrToI(AP(0), AD(2), Id = L_STRTOUL_L, A);
        If AP(1) <> 0 Then WrQ(AP(1), A);
        RetI(R);
      End;
    L_STRFTIME_L : RetI(GStrftime(AP(0), AI(1), AP(2), AP(3)));
    L_MBRTOWC, L_MBRLEN :
      Begin
        If Id = L_MBRLEN Then Begin A := AP(0); N := AI(1); Q := 0; End
        Else Begin A := AP(1); N := AI(2); Q := AP(0); End;
        If A = 0 Then RetI(0)
        Else If N = 0 Then RetI(-2)
        Else
        Begin
          K := RdB(A);
          If Q <> 0 Then WrD(Q, K);
          RetI(Ord(K <> 0));
        End;
      End;
    L_WCRTOMB : Begin
                  If AP(0) <> 0 Then
                  Begin
                    K := AD(1);
                    If (K < 0) Or (K > 255) Then K := Ord('?');
                    WrB(AP(0), K);
                  End;
                  RetI(1);
                End;
    L_MBSRTOWCS, L_MBSNRTOWCS, L_MBSTOWCS :
      Begin
        { (dst, &src, [nms,] len) ; mbstowcs (dst, src, len) }
        If Id = L_MBSTOWCS Then Begin B := AP(1); N := AI(2); N2 := $7FFFFFFF; End
        Else
        Begin
          B := LongWord(RdQ(AP(1)));
          If Id = L_MBSNRTOWCS Then Begin N2 := AI(2); N := AI(3); End
          Else Begin N2 := $7FFFFFFF; N := AI(2); End;
        End;
        A := AP(0); R := 0;
        If A = 0 Then N := $7FFFFFFF;
        While (R < N) And (R < N2) Do
        Begin
          K := RdB(B + LongWord(R));
          If A <> 0 Then WrD(A + LongWord(R * 4), K);
          If K = 0 Then
          Begin
            If (A <> 0) And (Id <> L_MBSTOWCS) Then WrQ(AP(1), 0);
            B := 0;
            Break;
          End;
          Inc(R);
        End;
        If (A <> 0) And (B <> 0) And (Id <> L_MBSTOWCS) Then WrQ(AP(1), B + LongWord(R));
        RetI(R);
      End;
    L_WCSNRTOMBS, L_WCSTOMBS :
      Begin
        If Id = L_WCSTOMBS Then Begin B := AP(1); N := AI(2); N2 := $7FFFFFFF; End
        Else Begin B := LongWord(RdQ(AP(1))); N2 := AI(2); N := AI(3); End;
        A := AP(0); R := 0;
        If A = 0 Then N := $7FFFFFFF;
        While (R < N) And (R < N2) Do
        Begin
          K := LongInt(RdD(B + LongWord(R * 4)));
          If (K < 0) Or (K > 255) Then K := Ord('?');
          If A <> 0 Then WrB(A + LongWord(R), K);
          If K = 0 Then
          Begin
            If (A <> 0) And (Id <> L_WCSTOMBS) Then WrQ(AP(1), 0);
            B := 0;
            Break;
          End;
          Inc(R);
        End;
        If (A <> 0) And (B <> 0) And (Id <> L_WCSTOMBS) Then WrQ(AP(1), B + LongWord(R * 4));
        RetI(R);
      End;
    L_BTOWC : If (AD(0) < 0) Or (AD(0) > 255) Then RetI(-1) Else RetI(AD(0));
    L_WCTOB : If (AD(0) < 0) Or (AD(0) > 255) Then RetI(-1) Else RetI(AD(0));
    L_NEWLOCALE, L_USELOCALE : RetI(LocaleC);
    L_FREELOCALE : RetI(0);
    L_CATOPEN : RetI(-1);
    L_CATGETS : RetI(AP(3));
    L_CATCLOSE : RetI(0);
    L_FPUTWC : Begin
                 S := StrmOf(AP(1));
                 K := AD(0); If (K < 0) Or (K > 255) Then K := Ord('?');
                 If SStr(S) And (SPutc(S, K) >= 0) Then RetI(AD(0)) Else RetI(-1);
               End;
    L_FGETWC : Begin S := StrmOf(AP(0)); If SStr(S) Then RetI(SGetc(S)) Else RetI(-1); End;
    L_UNGETWC : Begin S := StrmOf(AP(1)); If SStr(S) Then RetI(SUngetc(S, AD(0))) Else RetI(-1); End;
    L_WCSLEN : Begin N := 0; While RdD(AP(0) + LongWord(N * 4)) <> 0 Do Inc(N); RetI(N); End;
    L_WMEMCHR : Begin
                  Q := 0;
                  For N := 0 To AI(2) - 1 Do
                    If RdD(AP(0) + LongWord(N * 4)) = LongWord(AD(1)) Then
                    Begin
                      Q := AP(0) + LongWord(N * 4);
                      Break;
                    End;
                  RetI(Q);
                End;
    L_WMEMCPY : Begin MoveG(AP(0), AP(1), AI(2) * 4); RetI(AP(0)); End;
    L_WMEMSET : Begin For N := 0 To AI(2) - 1 Do WrD(AP(0) + LongWord(N * 4), LongWord(AD(1))); RetI(AP(0)); End;
    L_WCSCMP : Begin
                 N := 0; R := 0;
                 Repeat
                   K := LongInt(RdD(AP(0) + LongWord(N * 4))); J := LongInt(RdD(AP(1) + LongWord(N * 4)));
                   If K <> J Then Begin If K < J Then R := -1 Else R := 1; Break; End;
                   Inc(N);
                 Until K = 0;
                 RetI(R);
               End;
    L_DLOPEN, L_DLSYM : RetI(0);
    L_DLERROR : Begin PutGStr(StrErrBuf, 'dlopen : non pris en charge par MACHORUN'); RetI(StrErrBuf); End;
    L_DLCLOSE : RetI(0);
    { --- fils d'execution (un seul fil) --- }
    L_PTHREAD_MUTEX_LOCK : RetI(0);
    L_PTHREAD_ONCE : Begin
                       If RdB(AP(0) + 8) = 0 Then
                       Begin
                         WrB(AP(0) + 8, 1);
                         CallG(AI(1), 0, 0, 0, 0, 0, 0);
                       End;
                       RetI(0);
                     End;
    L_PTHREAD_SELF : RetI(ProgVars + 600);
    L_PTHREAD_KEY_CREATE : Begin
                             If NPKeys < 64 Then
                             Begin
                               WrQ(AP(0), NPKeys); PKeys[NPKeys] := 0; Inc(NPKeys); RetI(0);
                             End
                             Else RetI(EAGAIN);
                           End;
    L_PTHREAD_GETSPECIFIC : If (AI(0) >= 0) And (AI(0) < NPKeys) Then RetI(PKeys[AI(0)]) Else RetI(0);
    L_PTHREAD_SETSPECIFIC : If (AI(0) >= 0) And (AI(0) < NPKeys) Then Begin PKeys[AI(0)] := AI(1); RetI(0); End Else RetI(EINVAL);
    L_PTHREAD_CREATE : RetI(EAGAIN);
    L_PTHREAD_JOIN : RetI(ESRCH);
    L_PTHREAD_EQUAL : RetI(Ord(AI(0) = AI(1)));
    L_SCHED_YIELD : RetI(0);
    { --- C++ (libc++abi) --- }
    L__ZNWM : Begin
                P := GMalloc(AI(0));
                If P = 0 Then LibAbort('m'#130'moire insuffisante (std::bad_alloc).');
                RetI(P);
              End;
    L__ZDLPV : GFree(AP(0));
    L___CXA_PURE_VIRTUAL : LibAbort('appel d''une fonction virtuelle pure (__cxa_pure_virtual).');
    L___CXA_GUARD_ACQUIRE : If RdB(AP(0)) <> 0 Then RetI(0) Else RetI(1);
    L___CXA_GUARD_RELEASE : WrB(AP(0), 1);
    L___CXA_GUARD_ABORT : ;
    L__UNWIND_RESUME, L___CXA_THROW, L__UNWIND_RAISEEXCEPTION : LibAbort('exception C++ lanc'#130'e : non prise en charge par MACHORUN (std::terminate).');
    L___CXA_ALLOCATE_EXCEPTION : RetI(GMalloc(AI(0) + 128));
    L___CXA_BEGIN_CATCH : RetI(AI(0));
    L___CXA_END_CATCH : ;
    L___CXA_FREE_EXCEPTION : GFree(AP(0));
    L___GXX_PERSONALITY_V0 : RetI(3);
  End;
End;

{ fonction importee qui n'est pas dans la libSystem integree }
Procedure LibUnknown(K : LongInt);
Begin
  FlushAll;
  ErrLn('MACHORUN : fonction ' + UnkName[K] + ' de la biblioth'#138'que macOS non fournie par MACHORUN.');
  ErrLn('dyld: Symbol not found: ' + UnkName[K]);
  ErrLn('Abort trap: 6');
  HExit(134);
End;

{ case de la zone LIB_BASE atteinte (0Fh 04h) }
Procedure OpTrap;
Var Slot : LongInt; Ret : LongWord;
Begin
  If (Rip < LIB_BASE) Or (((Rip - LIB_BASE) And 7) <> 0) Then
  Begin
    BadOp;
    Exit;
  End;
  Slot := LongInt((Rip - LIB_BASE) Shr 3);
  If Slot = LS_CBRET Then
  Begin
    StopReq := True;
    Exit;
  End;
  NoRet := False;
  If Slot <= NLIBF Then LibCall(Slot)
  Else If Slot - NLIBF <= NUnk Then LibUnknown(Slot - NLIBF)
  Else BadOp;
  If Not NoRet Then
  Begin
    Ret := LongWord(Pop64);
    Jump(Ret);
  End;
End;

{ ---------------------------------------------------------------- }
{ Liaison : nom d'un symbole importe -> adresse                      }
{ ---------------------------------------------------------------- }
Function CanonName(S : String) : String;
Var K : LongInt;
Begin
  If (Length(S) > 0) And (S[1] = '_') Then Delete(S, 1, 1);
  K := Pos('$', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  CanonName := S;
End;

Var
  NBound, NBoundUnk : LongInt;

Function LookupSym(Name : String; Weak : Boolean) : Int64;
Var Cn : String; K, Id : LongInt;
Begin
  Inc(NBound);
  Cn := CanonName(Name);
  If Cn = '_mh_execute_header' Then
  Begin
    LookupSym := ImgBase;
    Exit;
  End;
  For K := 1 To NLIBN Do
    If LibNm[K] = Cn Then
    Begin
      Id := LibId[K];
      If Id = D___SF Then LookupSym := LdFile
      Else If Id > 1000 Then LookupSym := DataAdr[Id]
      Else LookupSym := LIB_BASE + LongWord(Id * 8);
      Exit;
    End;
  If Weak Then
  Begin
    LookupSym := 0;
    Exit;
  End;
  For K := 1 To NUnk Do
    If UnkName[K] = Name Then
    Begin
      LookupSym := LIB_BASE + LongWord((NLIBF + K) * 8);
      Exit;
    End;
  Inc(NBoundUnk);
  If (NUnk < MaxUnk) And (NLIBF + NUnk + 1 < LIB_SLOTS) Then
  Begin
    Inc(NUnk);
    UnkName[NUnk] := Name;
    If Trace Then ErrLn('[MACHORUN : symbole ' + Name + ' non fourni (message a l''appel)]');
    LookupSym := LIB_BASE + LongWord((NLIBF + NUnk) * 8);
  End
  Else LookupSym := 0;
End;

{ preparation de la bibliotheque : cases, variables, flux }
Procedure InitLib;
Var K : LongInt; A : LongWord;
Begin
  AddRegion(LIB_BASE, LIB_BASE + LIB_SLOTS * 8);
  For K := 0 To LIB_SLOTS - 1 Do
  Begin
    A := LIB_BASE + LongWord(K * 8);
    WrB(A, $0F); WrB(A + 1, $04); WrD(A + 2, K); WrB(A + 6, $90); WrB(A + 7, $90);
  End;
  AddRegion(LIBDATA, LIBDATA + LIBDATA_SIZE);
  LdNext := LIBDATA;
  AddRegion(HEAP_LO, HEAP_HI);
  HeapTop := HEAP_LO;
  For K := 1 To NLIBD Do DataAdr[1000 + K] := LdAlloc(LibDSz[K]);
  ErrnoA := LdAlloc(16);
  LdFile := LdAlloc(MaxStrm * FILESZ);
  For K := 0 To MaxStrm - 1 Do
  Begin
    Strm[K].Used := False;
    Strm[K].Buf := LdAlloc(SBUFSZ);
  End;
  SetupFile(0, 0, True, False);
  SetupFile(1, 1, False, True);
  SetupFile(2, 2, False, True);
  WrQ(DataAdr[D___STDINP], FileAdr(0));
  WrQ(DataAdr[D___STDOUTP], FileAdr(1));
  WrQ(DataAdr[D___STDERRP], FileAdr(2));
  WrQ(DataAdr[D___STACK_CHK_GUARD], (Rnd64 And $FFFFFFFFFFFF00) Or $5A);
  InitRune(DataAdr[D__DEFAULTRUNELOCALE]);
  WrD(DataAdr[D_OPTIND], 1); WrD(DataAdr[D_OPTERR], 1);
  TmBuf := LdAlloc(64); AscBuf := LdAlloc(64);
  ZoneStr := LdAlloc(8); PutGStr(ZoneStr, 'UTC');
  WrQ(DataAdr[D_TZNAME], ZoneStr); WrQ(DataAdr[D_TZNAME] + 8, ZoneStr);
  StrErrBuf := LdAlloc(256);
  TmpNmBuf := LdAlloc(64);
  ProgVars := LdAlloc(1024);
  LocaleC := LdAlloc(8); PutGStr(LocaleC, 'C');
  LconvA := LdAlloc(160);
  A := LdAlloc(8); PutGStr(A, '.');
  WrQ(LconvA, A);
  A := LdAlloc(8);
  For K := 1 To 9 Do WrQ(LconvA + LongWord(K * 8), A);
  For K := 80 To 95 Do WrB(LconvA + LongWord(K), 127);
  EnvArr := LdAlloc(MaxEnv * 8 + 8);
  ExePathA := LdAlloc(264);
  RandNext := 1;
  BsdSrandom(1);
End;


{ ==================================================================== }
{ Lancement d'un autre programme (execve)                               }
{ ==================================================================== }

{$IFNDEF HOSTFPC}
Function KSetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS' Name 'SetStdHandle';
{$ENDIF}

Function RunProgram(Path : String; Args : String) : LongInt;
{$IFNDEF HOSTFPC}
Var RedOut, RedIn : Boolean;
{$ENDIF}
Begin
  {$IFNDEF HOSTFPC}
  { redirections faites par le fils (dup2) avant execve }
  RedOut := (Fds[1].Kind = FK_FILE);
  RedIn := (Fds[0].Kind = FK_FILE);
  If RedOut Then KSetStdHandle(-11, Fds[1].H);
  If RedIn Then KSetStdHandle(-10, Fds[0].H);
  {$ENDIF}
  Exec(Path, Args);
  {$IFNDEF HOSTFPC}
  If RedOut Then KSetStdHandle(-11, HStdOut);
  If RedIn Then KSetStdHandle(-10, HStdIn);
  {$ENDIF}
  If DosError <> 0 Then RunProgram := 127 Else RunProgram := DosExitCode;
End;

{ ==================================================================== }
{ Table des codes d'operation et boucle d'execution                     }
{ ==================================================================== }

Var
  PfxK, PfxK32 : Array[0..255] Of Byte;

Procedure Op0F;
Begin
  Op2 := PB(IP)^;
  IP := IP + 1;
  OpTab2[Op2]();
End;

Procedure InitTables;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    OpTab[K] := OpBad;
    OpTab2[K] := OpBad;
    PfxK[K] := 0;
  End;
  For K := 0 To $3F Do
    If (K And 7) <= 5 Then OpTab[K] := OpAlu;
  OpTab[$0F] := Op0F;
  For K := $50 To $57 Do OpTab[K] := OpPushR;
  For K := $58 To $5F Do OpTab[K] := OpPopR;
  OpTab[$63] := OpMovsxd;
  OpTab[$68] := OpPushI; OpTab[$6A] := OpPushI;
  OpTab[$69] := OpImul3; OpTab[$6B] := OpImul3;
  For K := $70 To $7F Do OpTab[K] := OpJcc8;
  OpTab[$80] := OpGrp1; OpTab[$81] := OpGrp1; OpTab[$83] := OpGrp1;
  OpTab[$84] := OpTest; OpTab[$85] := OpTest;
  OpTab[$86] := OpXchg; OpTab[$87] := OpXchg;
  OpTab[$88] := OpMov88; OpTab[$89] := OpMov89; OpTab[$8A] := OpMov8A; OpTab[$8B] := OpMov8B;
  OpTab[$8D] := OpLea;
  OpTab[$8F] := OpPop8F;
  For K := $90 To $97 Do OpTab[K] := OpXchgA;
  OpTab[$98] := OpCbw; OpTab[$99] := OpCwd;
  OpTab[$9B] := OpNop;
  OpTab[$9C] := OpPushF; OpTab[$9D] := OpPopF;
  OpTab[$9E] := OpSahf; OpTab[$9F] := OpLahf;
  For K := $A0 To $A3 Do OpTab[K] := OpMovMoffs;
  OpTab[$A4] := OpMovs; OpTab[$A5] := OpMovs;
  OpTab[$A6] := OpScas; OpTab[$A7] := OpScas;
  OpTab[$A8] := OpTestA; OpTab[$A9] := OpTestA;
  OpTab[$AA] := OpStos; OpTab[$AB] := OpStos;
  OpTab[$AC] := OpLods; OpTab[$AD] := OpLods;
  OpTab[$AE] := OpScas; OpTab[$AF] := OpScas;
  For K := $B0 To $B7 Do OpTab[K] := OpMovB0;
  For K := $B8 To $BF Do OpTab[K] := OpMovB8;
  OpTab[$C0] := OpShift; OpTab[$C1] := OpShift;
  OpTab[$C2] := OpRet; OpTab[$C3] := OpRet;
  OpTab[$C6] := OpMovC6; OpTab[$C7] := OpMovC7;
  OpTab[$C8] := OpEnter; OpTab[$C9] := OpLeave;
  OpTab[$CC] := OpInt; OpTab[$CD] := OpInt;
  For K := $D0 To $D3 Do OpTab[K] := OpShift;
  OpTab[$D7] := OpXlat;
  For K := $D8 To $DF Do OpTab[K] := X87Op;
  For K := $E0 To $E3 Do OpTab[K] := OpLoop;
  OpTab[$E8] := OpCall32; OpTab[$E9] := OpJmp32; OpTab[$EB] := OpJmp8;
  OpTab[$F4] := OpHlt;
  OpTab[$F5] := OpFlagOp;
  OpTab[$F6] := OpGrp3Pre; OpTab[$F7] := OpGrp3Pre;
  For K := $F8 To $FD Do OpTab[K] := OpFlagOp;
  OpTab[$FE] := OpGrp45; OpTab[$FF] := OpGrp45;
  { deux octets }
  OpTab2[$05] := OpSyscall;
  OpTab2[$0D] := OpNopM;
  OpTab2[$10] := OpMovUps; OpTab2[$11] := OpMovUps;
  OpTab2[$12] := OpMovLH; OpTab2[$13] := OpMovLH; OpTab2[$16] := OpMovLH; OpTab2[$17] := OpMovLH;
  OpTab2[$14] := OpUnpck; OpTab2[$15] := OpUnpck;
  For K := $18 To $1F Do OpTab2[K] := OpNopM;
  OpTab2[$28] := OpMovLH; OpTab2[$29] := OpMovLH;
  OpTab2[$2A] := OpCvtsi2;
  OpTab2[$2B] := OpMovdq;
  OpTab2[$2C] := OpCvt2si; OpTab2[$2D] := OpCvt2si;
  OpTab2[$2E] := OpComis; OpTab2[$2F] := OpComis;
  OpTab2[$31] := OpRdtsc;
  For K := $40 To $4F Do OpTab2[K] := OpCmov;
  OpTab2[$50] := OpMovmsk;
  OpTab2[$51] := OpFArith;
  For K := $54 To $57 Do OpTab2[K] := OpFLogic;
  OpTab2[$58] := OpFArith; OpTab2[$59] := OpFArith;
  OpTab2[$5A] := OpCvtF; OpTab2[$5B] := OpCvtF;
  For K := $5C To $5F Do OpTab2[K] := OpFArith;
  For K := $60 To $6D Do OpTab2[K] := OpPInt;
  OpTab2[$6E] := OpMovd; OpTab2[$7E] := OpMovd; OpTab2[$D6] := OpMovd;
  OpTab2[$6F] := OpMovdq; OpTab2[$7F] := OpMovdq; OpTab2[$E7] := OpMovdq;
  OpTab2[$70] := OpPshuf;
  OpTab2[$71] := OpPshiftI; OpTab2[$72] := OpPshiftI; OpTab2[$73] := OpPshiftI;
  For K := $74 To $76 Do OpTab2[K] := OpPInt;
  For K := $80 To $8F Do OpTab2[K] := OpJcc32;
  For K := $90 To $9F Do OpTab2[K] := OpSetcc;
  OpTab2[$A2] := OpCpuid;
  OpTab2[$A3] := OpBt; OpTab2[$AB] := OpBt; OpTab2[$B3] := OpBt; OpTab2[$BB] := OpBt;
  OpTab2[$A4] := OpShd; OpTab2[$A5] := OpShd; OpTab2[$AC] := OpShd; OpTab2[$AD] := OpShd;
  OpTab2[$AE] := OpGrp15;
  OpTab2[$AF] := OpImul2;
  OpTab2[$B0] := OpCmpxchg; OpTab2[$B1] := OpCmpxchg;
  OpTab2[$B6] := OpMovzx; OpTab2[$B7] := OpMovzx;
  OpTab2[$BA] := OpBtImm;
  OpTab2[$BC] := OpBsf; OpTab2[$BD] := OpBsf;
  OpTab2[$BE] := OpMovsx; OpTab2[$BF] := OpMovsx;
  OpTab2[$C0] := OpXadd; OpTab2[$C1] := OpXadd;
  OpTab2[$C2] := OpCmpF;
  OpTab2[$C3] := OpMovnti;
  OpTab2[$C6] := OpShufF;
  OpTab2[$C7] := OpCmpxchg8;
  For K := $C8 To $CF Do OpTab2[K] := OpBswap;
  OpTab2[$D7] := OpPmovmskb;
  OpTab2[$E6] := OpCvtE6;
  For K := $D1 To $FE Do
    If (K <> $D6) And (K <> $D7) And (K <> $E6) And (K <> $E7) And (K <> $F0) And (K <> $F7) And (K <> $FF) Then
      OpTab2[K] := OpPInt;
  { prefixes : 1 66h, 2 67h, 3 F2h, 4 F3h, 5 sans effet, 6 FS, 7 GS, 8 REX }
  PfxK[$66] := 1; PfxK[$67] := 2; PfxK[$F2] := 3; PfxK[$F3] := 4;
  PfxK[$26] := 5; PfxK[$2E] := 5; PfxK[$36] := 5; PfxK[$3E] := 5; PfxK[$F0] := 5;
  PfxK[$64] := 6; PfxK[$65] := 7;
  For K := 0 To 255 Do PfxK32[K] := PfxK[K];
  For K := $40 To $4F Do PfxK[K] := 8;
  For K := 0 To 255 Do
  Begin
    Par[K] := 1;
    If Odd(K Xor (K Shr 1) Xor (K Shr 2) Xor (K Shr 3) Xor (K Shr 4) Xor (K Shr 5) Xor (K Shr 6) Xor (K Shr 7)) Then
      Par[K] := 0;
  End;
  For K := 0 To 16 Do ByteOfs[K] := K * 8;
End;

{ mode 32 bits : 40h-47h INC, 48h-4Fh DEC }
Var StepOn : Boolean; StepMax : LongInt; PfxSeen : Boolean;   { /STEP:n : trace des n premieres instructions }
{$IFDEF HOSTFPC}
Var StepF : Text; StepFile : Boolean;
{$ENDIF}

Procedure Run;
Var Op, K : LongInt; Tb : PB;
Begin
  If Mode64 Then Tb := PB(TAdr(@PfxK)) Else Tb := PB(TAdr(@PfxK32));
  RunCnt := 0;
  {$IFDEF HOSTFPC}
  If (GetEnv('MACHORUN_STEPLOG') <> '') And Not StepFile Then
  Begin
    Assign(StepF, GetEnv('MACHORUN_STEPLOG'));
    Rewrite(StepF);
    StepOn := True; StepFile := True;
    StepMax := 3000000;
  End;
  {$ENDIF}
  PfxSeen := True;
  StopReq := False;
  While True Do
  Begin
    { debut de l'instruction (chemin rapide de FetchStart) }
    If ((Rip And $FFFFF000) = CodeVA) And ((Rip And 4095) <= 4080) Then
    Begin
      IP := CodeHP + (Rip And 4095);
      IP0 := IP;
    End
    Else FetchStart;
    Op := PB(IP)^;
    IP := IP + 1;
    K := PB(TAdr(Tb) + LongWord(Op))^;
    If K = 0 Then
    Begin
      { sans prefixe : l'etat n'est remis a zero qu'apres une instruction
        qui en avait }
      If PfxSeen Then
      Begin
        Rex := 0; RexR := 0; RexX := 0; RexB := 0; RexW := False;
        Pfx66 := False; PfxRep := 0; SegB := 0;
        ByteOfs[4] := 1; ByteOfs[5] := 9; ByteOfs[6] := 17; ByteOfs[7] := 25;
        OSz := 4;
        PfxSeen := False;
      End;
    End
    Else
    Begin
      Rex := 0; RexR := 0; RexX := 0; RexB := 0; RexW := False;
      Pfx66 := False; PfxRep := 0; SegB := 0;
      While K <> 0 Do
      Begin
        If K = 8 Then
        Begin
          Rex := Op;
          RexW := (Op And 8) <> 0;
          RexR := (Op And 4) Shl 1;
          RexX := (Op And 2) Shl 2;
          RexB := (Op And 1) Shl 3;
        End
        Else
        Case K Of
          1 : Begin Pfx66 := True; Rex := 0; RexR := 0; RexX := 0; RexB := 0; RexW := False; End;
          3, 4 : Begin
                   If K = 3 Then PfxRep := $F2 Else PfxRep := $F3;
                   Rex := 0; RexR := 0; RexX := 0; RexB := 0; RexW := False;
                 End;
          6 : SegB := FsBase;
          7 : SegB := GsBase;
        End;
        Op := PB(IP)^;
        IP := IP + 1;
        K := PB(TAdr(Tb) + LongWord(Op))^;
      End;
      If RexW Then OSz := 8 Else If Pfx66 Then OSz := 2 Else OSz := 4;
      If Rex <> 0 Then
      Begin
        ByteOfs[4] := 32; ByteOfs[5] := 40; ByteOfs[6] := 48; ByteOfs[7] := 56;
      End
      Else
      Begin
        ByteOfs[4] := 1; ByteOfs[5] := 9; ByteOfs[6] := 17; ByteOfs[7] := 25;
      End;
      PfxSeen := True;
    End;
    CurOp := Op;
    If StepOn Then
    Begin
      {$IFDEF HOSTFPC}
      If StepFile Then WriteLn(StepF, HexN(Rip, 8), ' ', HexN(C.Q[0], 16), ' ', HexN(C.Q[1], 16), ' ', HexN(C.Q[2], 16), ' ', HexN(C.Q[6], 16), ' ', HexN(C.Q[7], 16));
      {$ENDIF}
      {$IFDEF HOSTFPC} If Not StepFile Then {$ENDIF}
      ErrLn(HexN(Rip, 8) + ' ' + HexN(C.Q[0], 16) + ' ' + HexN(C.Q[1], 16) + ' ' + HexN(C.Q[2], 16) + ' ' + HexN(C.Q[4], 16) + ' ' + HexN(C.Q[6], 16) + ' ' + HexN(C.Q[10], 16));
      Dec(StepMax);
      If StepMax <= 0 Then
      Begin
        {$IFDEF HOSTFPC}
        If StepFile Then Close(StepF);
        {$ENDIF}
        StepOn := False;
      End;
    End;
    OpTab[Op]();
    If StopReq Then
    Begin
      { fin d'un rappel (case LS_CBRET) : retour a CallG }
      StopReq := False;
      Branch := False;
      Exit;
    End
    Else If PendSig <> 0 Then
    Begin
      Branch := False;
      PendSig := 0;      { pas de signaux de Linux sous MACHORUN }
    End
    Else If Branch Then
    Begin
      Rip := BrTarget;
      Branch := False;
    End
    Else Rip := Rip + LongWord(IP - IP0);
    Inc(RunCnt);
    If RunCnt >= 262144 Then
    Begin
      ICount := ICount + RunCnt;
      RunCnt := 0;
      {$IFNDEF HOSTFPC}
      KrnTaskCtl(0, 0, 0, 0);
      {$ENDIF}
    End;
  End;
End;

{ ==================================================================== }
{ SSE3, SSSE3 et SSE4.1 (processeur de base des programmes macOS)       }
{ ==================================================================== }
{ Les programmes x86-64 de macOS sont compiles pour un Core 2 "Penryn"
  au moins : SSE3, SSSE3 et SSE4.1 y sont permis sans test de CPUID
  (clang -O2 s'en sert : PSHUFB, PMOVSX, ROUNDSD, PINSRD...). Ces
  instructions (codes 0F 38 xx et 0F 3A xx, prefixe 66) s'ajoutent ici au
  processeur d'ELFRUN. }

Var
  SaveOp12, SaveOp16 : TOpProc;

Function SatSW(V : LongInt) : LongInt;
Begin
  If V > 32767 Then SatSW := 32767 Else If V < -32768 Then SatSW := -32768 Else SatSW := V;
End;

Function SatUW(V : Int64) : LongInt;
Begin
  If V > 65535 Then SatUW := 65535 Else If V < 0 Then SatUW := 0 Else SatUW := LongInt(V);
End;

Function SatSB(V : LongInt) : LongInt;
Begin
  If V > 127 Then SatSB := 127 Else If V < -128 Then SatSB := -128 Else SatSB := V;
End;

{ element signe de T (octets ES) }
Function XS_(Var T : TXmm; I, ES : LongInt) : Int64;
Begin
  Case ES Of
    1 : XS_ := ShortInt(T.B[I]);
    2 : XS_ := SmallInt(T.W[I]);
    4 : XS_ := LongInt(T.D[I]);
  Else
    XS_ := T.Q[I];
  End;
End;

Function XU_(Var T : TXmm; I, ES : LongInt) : Int64;
Begin
  Case ES Of
    1 : XU_ := T.B[I];
    2 : XU_ := T.W[I];
    4 : XU_ := T.D[I];
  Else
    XU_ := T.Q[I];
  End;
End;

Procedure XPut(Var T : TXmm; I, ES : LongInt; V : Int64);
Begin
  Case ES Of
    1 : T.B[I] := Byte(V);
    2 : T.W[I] := Word(V);
    4 : T.D[I] := LongWord(V);
  Else
    T.Q[I] := V;
  End;
End;

Procedure Op0F38;
Var Op, J, K, ES, Src : LongInt; D, R : TXmm; A, B : Int64; Neg : Boolean;
Begin
  Op := FB8;
  If Not Pfx66 Then BadOp;
  DecodeM(0);
  { PMOVSX / PMOVZX : source plus petite }
  If ((Op >= $20) And (Op <= $25)) Or ((Op >= $30) And (Op <= $35)) Then
  Begin
    Case Op And 15 Of
      0 : Begin ES := 1; K := 2; End;      { BW }
      1 : Begin ES := 1; K := 4; End;      { BD }
      2 : Begin ES := 1; K := 8; End;      { BQ }
      3 : Begin ES := 2; K := 4; End;      { WD }
      4 : Begin ES := 2; K := 8; End;      { WQ }
    Else
      Begin ES := 4; K := 8; End;          { DQ }
    End;
    LoadXE(16 Div (K Div ES));
    For J := 0 To (16 Div K) - 1 Do
      If Op < $30 Then XPut(R, J, K, XS_(XT, J, ES)) Else XPut(R, J, K, XU_(XT, J, ES));
    Xmm[RegF] := R;
    Exit;
  End;
  LoadXE(16);
  D := Xmm[RegF];
  R := D;
  Case Op Of
    $00 : For J := 0 To 15 Do                                   { PSHUFB }
            If (XT.B[J] And $80) <> 0 Then R.B[J] := 0 Else R.B[J] := D.B[XT.B[J] And 15];
    $01, $02, $03, $05, $06, $07 :                              { PHADD / PHSUB }
      Begin
        If (Op = $02) Or (Op = $06) Then ES := 4 Else ES := 2;
        K := 16 Div ES;
        For J := 0 To K - 1 Do
        Begin
          If J < K Div 2 Then
          Begin
            A := XS_(D, 2 * J, ES); B := XS_(D, 2 * J + 1, ES);
          End
          Else
          Begin
            A := XS_(XT, 2 * (J - K Div 2), ES); B := XS_(XT, 2 * (J - K Div 2) + 1, ES);
          End;
          If Op >= $05 Then A := A - B Else A := A + B;
          If (Op = $03) Or (Op = $07) Then A := SatSW(LongInt(A));
          XPut(R, J, ES, A);
        End;
      End;
    $04 : For J := 0 To 7 Do                                    { PMADDUBSW }
            R.W[J] := Word(SatSW(D.B[2 * J] * ShortInt(XT.B[2 * J]) + D.B[2 * J + 1] * ShortInt(XT.B[2 * J + 1])));
    $08, $09, $0A :                                             { PSIGNB / W / D }
      Begin
        ES := 1 Shl (Op - 8);
        For J := 0 To (16 Div ES) - 1 Do
        Begin
          B := XS_(XT, J, ES);
          If B < 0 Then XPut(R, J, ES, -XS_(D, J, ES))
          Else If B = 0 Then XPut(R, J, ES, 0);
        End;
      End;
    $0B : For J := 0 To 7 Do                                    { PMULHRSW }
            R.W[J] := Word(((LongInt(SmallInt(D.W[J])) * SmallInt(XT.W[J])) Shr 14 + 1) Shr 1);
    $10, $14, $15 :                                             { PBLENDVB / BLENDVPS / BLENDVPD (XMM0) }
      Begin
        If Op = $10 Then ES := 1 Else If Op = $14 Then ES := 4 Else ES := 8;
        For J := 0 To (16 Div ES) - 1 Do
          If XS_(Xmm[0], J, ES) < 0 Then XPut(R, J, ES, XU_(XT, J, ES));
      End;
    $17 : Begin                                                 { PTEST }
            MatFlags; FOp := FL_NONE;
            RFl := RFl And Not F_ARITH;
            If ((D.Q[0] And XT.Q[0]) = 0) And ((D.Q[1] And XT.Q[1]) = 0) Then RFl := RFl Or F_ZF;
            If ((XT.Q[0] And Not D.Q[0]) = 0) And ((XT.Q[1] And Not D.Q[1]) = 0) Then RFl := RFl Or F_CF;
            Exit;
          End;
    $1C, $1D, $1E :                                             { PABSB / W / D }
      Begin
        ES := 1 Shl (Op - $1C);
        For J := 0 To (16 Div ES) - 1 Do XPut(R, J, ES, Abs(XS_(XT, J, ES)));
      End;
    $28 : Begin                                                 { PMULDQ }
            R.Q[0] := Int64(LongInt(D.D[0])) * LongInt(XT.D[0]);
            R.Q[1] := Int64(LongInt(D.D[2])) * LongInt(XT.D[2]);
          End;
    $29 : For J := 0 To 1 Do If D.Q[J] = XT.Q[J] Then R.Q[J] := -1 Else R.Q[J] := 0;   { PCMPEQQ }
    $37 : For J := 0 To 1 Do If D.Q[J] > XT.Q[J] Then R.Q[J] := -1 Else R.Q[J] := 0;   { PCMPGTQ }
    $2A : R := XT;                                              { MOVNTDQA }
    $2B : Begin                                                 { PACKUSDW }
            For J := 0 To 3 Do R.W[J] := Word(SatUW(LongInt(D.D[J])));
            For J := 0 To 3 Do R.W[J + 4] := Word(SatUW(LongInt(XT.D[J])));
          End;
    $38 : For J := 0 To 15 Do If ShortInt(XT.B[J]) < ShortInt(D.B[J]) Then R.B[J] := XT.B[J];   { PMINSB }
    $39 : For J := 0 To 3 Do If LongInt(XT.D[J]) < LongInt(D.D[J]) Then R.D[J] := XT.D[J];       { PMINSD }
    $3A : For J := 0 To 7 Do If XT.W[J] < D.W[J] Then R.W[J] := XT.W[J];                         { PMINUW }
    $3B : For J := 0 To 3 Do If XT.D[J] < D.D[J] Then R.D[J] := XT.D[J];                         { PMINUD }
    $3C : For J := 0 To 15 Do If ShortInt(XT.B[J]) > ShortInt(D.B[J]) Then R.B[J] := XT.B[J];   { PMAXSB }
    $3D : For J := 0 To 3 Do If LongInt(XT.D[J]) > LongInt(D.D[J]) Then R.D[J] := XT.D[J];       { PMAXSD }
    $3E : For J := 0 To 7 Do If XT.W[J] > D.W[J] Then R.W[J] := XT.W[J];                         { PMAXUW }
    $3F : For J := 0 To 3 Do If XT.D[J] > D.D[J] Then R.D[J] := XT.D[J];                         { PMAXUD }
    $40 : For J := 0 To 3 Do R.D[J] := LongWord(Int64(LongInt(D.D[J])) * LongInt(XT.D[J]));    { PMULLD }
    $41 : Begin                                                 { PHMINPOSUW }
            K := 0;
            For J := 1 To 7 Do If XT.W[J] < XT.W[K] Then K := J;
            R.Q[0] := 0; R.Q[1] := 0;
            R.W[0] := XT.W[K]; R.W[1] := K;
          End;
  Else
    BadOp;
  End;
  Xmm[RegF] := R;
End;

{ arrondi SSE4.1 (ROUNDSS / ROUNDSD...) : Imm bits 1-0 mode, bit 2 MXCSR }
Function SseRound(X : Extended; Imm : LongInt) : Extended;
Var M : LongInt;
Begin
  If (Imm And 4) <> 0 Then M := (Mxcsr Shr 13) And 3 Else M := Imm And 3;
  If IsNaND(X) Or (X > 1.0E300) Or (X < -1.0E300) Then
  Begin
    SseRound := X;
    Exit;
  End;
  Case M Of
    0 : SseRound := XRound(X, $037F);
    1 : SseRound := XRound(X, $077F);
    2 : SseRound := XRound(X, $0B7F);
  Else
    SseRound := XRound(X, $0F7F);
  End;
End;

Procedure Op0F3A;
Var Op, Imm, J, K, ES : LongInt; D, R : TXmm; V : Int64; X : Extended; S1 : Single;
Begin
  Op := FB8;
  If Not Pfx66 Then BadOp;
  DecodeM(1);
  Case Op Of
    $14, $15, $16, $17 :                                        { PEXTRB / W / D / Q, EXTRACTPS }
      Begin
        Imm := FB8;
        Case Op Of
          $14 : Begin ES := 1; V := Xmm[RegF].B[Imm And 15]; End;
          $15 : Begin ES := 2; V := Xmm[RegF].W[Imm And 7]; End;
          $16 : If RexW Then Begin ES := 8; V := Xmm[RegF].Q[Imm And 1]; End
                Else Begin ES := 4; V := Xmm[RegF].D[Imm And 3]; End;
        Else
          Begin ES := 4; V := Xmm[RegF].D[Imm And 3]; End;
        End;
        If EIsReg Then
        Begin
          If ES = 8 Then C.Q[EReg] := V Else C.Q[EReg] := V And $FFFFFFFF;
        End
        Else
          Case ES Of
            1 : WrB(EAddr, V); 2 : WrW(EAddr, V); 4 : WrD(EAddr, LongWord(V));
          Else
            WrQ(EAddr, V);
          End;
        Exit;
      End;
    $20, $22 :                                                  { PINSRB / PINSRD / PINSRQ }
      Begin
        If Op = $20 Then ES := 1 Else If RexW Then ES := 8 Else ES := 4;
        If EIsReg Then V := C.Q[EReg]
        Else
          Case ES Of
            1 : V := RdB(EAddr); 4 : V := RdD(EAddr);
          Else
            V := RdQ(EAddr);
          End;
        Imm := FB8;
        XPut(Xmm[RegF], Imm And ((16 Div ES) - 1), ES, V);
        Exit;
      End;
    $21 : Begin                                                 { INSERTPS }
            If EIsReg Then LoadXE(16) Else Begin XT.Q[0] := RdD(EAddr); XT.Q[1] := 0; End;
            Imm := FB8;
            If EIsReg Then V := XT.D[(Imm Shr 6) And 3] Else V := XT.D[0];
            R := Xmm[RegF];
            R.D[(Imm Shr 4) And 3] := LongWord(V);
            For J := 0 To 3 Do If ((Imm Shr J) And 1) <> 0 Then R.D[J] := 0;
            Xmm[RegF] := R;
            Exit;
          End;
    $0A : Begin                                                 { ROUNDSS }
            If EIsReg Then LoadXE(16) Else XT.D[0] := RdD(EAddr);
            Imm := FB8;
            S1 := SseRound(XT.S[0], Imm);
            Xmm[RegF].S[0] := S1;
            Exit;
          End;
    $0B : Begin                                                 { ROUNDSD }
            If EIsReg Then LoadXE(16) Else XT.Q[0] := RdQ(EAddr);
            Imm := FB8;
            Xmm[RegF].F[0] := DoubleOf(SseRound(XT.F[0], Imm));
            Exit;
          End;
  End;
  LoadXE(16);
  Imm := FB8;
  D := Xmm[RegF];
  R := D;
  Case Op Of
    $08 : For J := 0 To 3 Do Begin S1 := SseRound(XT.S[J], Imm); R.S[J] := S1; End;   { ROUNDPS }
    $09 : For J := 0 To 1 Do R.F[J] := DoubleOf(SseRound(XT.F[J], Imm));             { ROUNDPD }
    $0C : For J := 0 To 3 Do If ((Imm Shr J) And 1) <> 0 Then R.D[J] := XT.D[J];        { BLENDPS }
    $0D : For J := 0 To 1 Do If ((Imm Shr J) And 1) <> 0 Then R.Q[J] := XT.Q[J];        { BLENDPD }
    $0E : For J := 0 To 7 Do If ((Imm Shr J) And 1) <> 0 Then R.W[J] := XT.W[J];        { PBLENDW }
    $0F : For J := 0 To 15 Do                                                           { PALIGNR }
          Begin
            K := J + Imm;
            If K < 16 Then R.B[J] := XT.B[K]
            Else If K < 32 Then R.B[J] := D.B[K - 16]
            Else R.B[J] := 0;
          End;
    $40 : Begin                                                 { DPPS }
            X := 0;
            For J := 0 To 3 Do If ((Imm Shr (4 + J)) And 1) <> 0 Then X := X + D.S[J] * XT.S[J];
            For J := 0 To 3 Do If ((Imm Shr J) And 1) <> 0 Then R.S[J] := X Else R.D[J] := 0;
          End;
    $41 : Begin                                                 { DPPD }
            X := 0;
            For J := 0 To 1 Do If ((Imm Shr (4 + J)) And 1) <> 0 Then X := X + D.F[J] * XT.F[J];
            For J := 0 To 1 Do If ((Imm Shr J) And 1) <> 0 Then R.F[J] := DoubleOf(X) Else R.Q[J] := 0;
          End;
  Else
    BadOp;
  End;
  Xmm[RegF] := R;
End;

{ SSE3 : MOVDDUP (F2 0F 12), MOVSLDUP (F3 0F 12), MOVSHDUP (F3 0F 16) }
Procedure OpSse3_12;
Begin
  If PfxRep = $F2 Then
  Begin
    DecodeM(0);
    If EIsReg Then XT := Xmm[EReg] Else XT.Q[0] := RdQ(EAddr);
    Xmm[RegF].Q[0] := XT.Q[0]; Xmm[RegF].Q[1] := XT.Q[0];
  End
  Else If PfxRep = $F3 Then
  Begin
    DecodeM(0);
    LoadXE(16);
    Xmm[RegF].D[0] := XT.D[0]; Xmm[RegF].D[1] := XT.D[0];
    Xmm[RegF].D[2] := XT.D[2]; Xmm[RegF].D[3] := XT.D[2];
  End
  Else SaveOp12();
End;

Procedure OpSse3_16;
Begin
  If PfxRep = $F3 Then
  Begin
    DecodeM(0);
    LoadXE(16);
    Xmm[RegF].D[0] := XT.D[1]; Xmm[RegF].D[1] := XT.D[1];
    Xmm[RegF].D[2] := XT.D[3]; Xmm[RegF].D[3] := XT.D[3];
  End
  Else SaveOp16();
End;

{ HADDPS / HADDPD (0F 7C), HSUBPS / HSUBPD (0F 7D), ADDSUBPS / PD (0F D0),
  LDDQU (F2 0F F0), POPCNT (F3 0F B8) }
Procedure OpSse3H;
Var D, R : TXmm; Sub : Boolean; J : LongInt; V, N : Int64;
Begin
  If (Op2 = $B8) And (PfxRep = $F3) Then
  Begin
    DecodeM(0);
    If EIsReg Then V := C.Q[EReg]
    Else If OSz = 8 Then V := RdQ(EAddr) Else If OSz = 2 Then V := RdW(EAddr) Else V := RdD(EAddr);
    If OSz = 4 Then V := V And $FFFFFFFF Else If OSz = 2 Then V := V And $FFFF;
    N := 0;
    While V <> 0 Do Begin N := N + (V And 1); V := V Shr 1; End;
    If OSz = 2 Then C.W[RegF * 4] := Word(N) Else C.Q[RegF] := N;
    MatFlags; FOp := FL_NONE;
    RFl := RFl And Not F_ARITH;
    If N = 0 Then RFl := RFl Or F_ZF;
    Exit;
  End;
  If (Op2 = $F0) And (PfxRep = $F2) Then
  Begin
    DecodeM(0);
    LoadXE(16);
    Xmm[RegF] := XT;
    Exit;
  End;
  If Not (Pfx66 Or (PfxRep = $F2)) Then BadOp;
  DecodeM(0);
  LoadXE(16);
  D := Xmm[RegF];
  R := D;
  Sub := Op2 = $7D;
  If Op2 = $D0 Then
  Begin
    If Pfx66 Then
    Begin
      R.F[0] := D.F[0] - XT.F[0]; R.F[1] := D.F[1] + XT.F[1];
    End
    Else
    Begin
      R.S[0] := D.S[0] - XT.S[0]; R.S[1] := D.S[1] + XT.S[1];
      R.S[2] := D.S[2] - XT.S[2]; R.S[3] := D.S[3] + XT.S[3];
    End;
  End
  Else If Pfx66 Then
  Begin
    If Sub Then Begin R.F[0] := D.F[0] - D.F[1]; R.F[1] := XT.F[0] - XT.F[1]; End
    Else Begin R.F[0] := D.F[0] + D.F[1]; R.F[1] := XT.F[0] + XT.F[1]; End;
  End
  Else
  Begin
    For J := 0 To 1 Do
      If Sub Then
      Begin
        R.S[J] := D.S[2 * J] - D.S[2 * J + 1]; R.S[J + 2] := XT.S[2 * J] - XT.S[2 * J + 1];
      End
      Else
      Begin
        R.S[J] := D.S[2 * J] + D.S[2 * J + 1]; R.S[J + 2] := XT.S[2 * J] + XT.S[2 * J + 1];
      End;
  End;
  Xmm[RegF] := R;
End;

Procedure InitX86Ext;
Begin
  OpTab2[$38] := Op0F38;
  OpTab2[$3A] := Op0F3A;
  SaveOp12 := OpTab2[$12]; OpTab2[$12] := OpSse3_12;
  SaveOp16 := OpTab2[$16]; OpTab2[$16] := OpSse3_16;
  OpTab2[$7C] := OpSse3H; OpTab2[$7D] := OpSse3H;
  OpTab2[$D0] := OpSse3H; OpTab2[$F0] := OpSse3H; OpTab2[$B8] := OpSse3H;
End;

{ ==================================================================== }
{ Processeur AArch64 (programmes macOS arm64, Apple Silicon)            }
{ ==================================================================== }
{ Interpretation de l'ARMv8-A en mode utilisateur : entiers, chargements
  et rangements (toutes les formes d'adressage, paires, exclusifs, CAS,
  operations atomiques), branchements, champs de bits, multiplications et
  divisions, instructions conditionnelles, virgule flottante scalaire
  (simple et double precision) et la partie de SIMD/NEON que produit
  clang (LD1/ST1, MOVI, DUP, INS, UMOV, operations entieres et reelles
  par element, reductions ADDV/UMAXV...). Registres X0-X30, SP (XR[31]),
  V0-V31 (VR, 128 bits), PC (APC), indicateurs NZCV. Les adresses de
  l'invite tiennent sur 32 bits (programme decale sous 1 Go comme pour
  x86-64). Appels systeme : SVC #80h, numero dans X16 (classe Unix si
  positif, piege de Mach si negatif), arguments X0-X5, erreur : C = 1 et
  X0 = errno. Fonctions de la libSystem : un saut (BL / BLR / BR) dans la
  zone LIB_BASE appelle LibCall, puis retour a X30 (LR). }

Var
  AInsn : LongWord;                    { instruction en cours }
  ANext : LongWord;                    { adresse de la suivante }
  ACodeVA : LongWord; ACodeHP : TAdr;  { page du code courant }
  ArmTpidr, ArmTpidrro, ArmFpcr, ArmFpsr : Int64;
  ArmExAdr : LongWord; ArmExOn : Boolean;   { moniteur exclusif (LDXR/STXR) }
  ArmCnt : LongInt;

Procedure ArmBad;
Begin
  ErrLn('');
  ErrLn('MACHORUN : instruction arm64 non prise en charge en ' + HexN(APC, 8) + 'h : ' + HexN(AInsn, 8) + 'h.');
  ErrLn('Illegal instruction: 4');
  HExit(132);
End;

Function Fld(Lo, Len : LongInt) : LongInt;
Begin
  Fld := LongInt((AInsn Shr Lo) And ((LongWord(1) Shl Len) - 1));
End;

Function Bit(N : LongInt) : Boolean;
Begin
  Bit := ((AInsn Shr N) And 1) <> 0;
End;

Function SExt(V : Int64; Bits : LongInt) : Int64;
Begin
  V := V And ((Int64(1) Shl Bits) - 1);
  If ((V Shr (Bits - 1)) And 1) <> 0 Then V := V Or (Int64(-1) Shl Bits);
  SExt := V;
End;

Function XZ(N : LongInt) : Int64;       { 31 : registre zero }
Begin
  If N = 31 Then XZ := 0 Else XZ := XR[N];
End;

Function XS(N : LongInt) : Int64;       { 31 : SP }
Begin
  XS := XR[N];
End;

Procedure WZ(N : LongInt; V : Int64; Sf : Boolean);
Begin
  If N = 31 Then Exit;
  If Sf Then XR[N] := V Else XR[N] := V And $FFFFFFFF;
End;

Procedure WS(N : LongInt; V : Int64; Sf : Boolean);
Begin
  If Sf Then XR[N] := V Else XR[N] := V And $FFFFFFFF;
End;

Function W32(V : Int64) : Int64;
Begin
  W32 := V And $FFFFFFFF;
End;

Function SarQ(V : Int64; N : LongInt) : Int64;
Begin
  If N <= 0 Then SarQ := V
  Else If N >= 64 Then Begin If V < 0 Then SarQ := -1 Else SarQ := 0; End
  Else If V < 0 Then SarQ := Not ((Not V) Shr N)
  Else SarQ := V Shr N;
End;

{ adresse de l'invite (les pointeurs tiennent sur 32 bits) }
Function GA(V : Int64) : LongWord;
Begin
  If (V Shr 32) <> 0 Then Fault(LongWord(V), 'adresse au-del'#133' de 4 Go (' + HexN(V, 16) + 'h)');
  GA := LongWord(V);
End;

Function ACond(Cd : LongInt) : Boolean;
Var R : Boolean;
Begin
  Case Cd Shr 1 Of
    0 : R := FlZ;
    1 : R := FlC;
    2 : R := FlN;
    3 : R := FlV;
    4 : R := FlC And Not FlZ;
    5 : R := FlN = FlV;
    6 : R := (FlN = FlV) And Not FlZ;
  Else
    R := True;
  End;
  If ((Cd And 1) = 1) And (Cd <> 15) Then R := Not R;
  ACond := R;
End;

Procedure SetNZCV(V : LongInt);
Begin
  FlN := (V And 8) <> 0; FlZ := (V And 4) <> 0;
  FlC := (V And 2) <> 0; FlV := (V And 1) <> 0;
End;

Function GetNZCV : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If FlN Then V := V Or 8;
  If FlZ Then V := V Or 4;
  If FlC Then V := V Or 2;
  If FlV Then V := V Or 1;
  GetNZCV := V;
End;

{ A + B + Cin, indicateurs si SetF }
Function AAdd(A, B : Int64; Cin : LongInt; Sf, SetF : Boolean) : Int64;
Var R, Ua, Ub : Int64;
Begin
  If Sf Then
  Begin
    R := A + B + Cin;
    If SetF Then
    Begin
      FlN := R < 0; FlZ := R = 0;
      If Cin = 0 Then FlC := ULt(R, A) Else FlC := Not ULt(A, R);
      FlV := ((A Xor R) And (B Xor R)) < 0;
    End;
  End
  Else
  Begin
    Ua := A And $FFFFFFFF; Ub := B And $FFFFFFFF;
    R := Ua + Ub + Cin;
    If SetF Then
    Begin
      FlC := (R Shr 32) <> 0;
      FlV := ((Ua Xor R) And (Ub Xor R) And $80000000) <> 0;
    End;
    R := R And $FFFFFFFF;
    If SetF Then
    Begin
      FlN := (R And $80000000) <> 0; FlZ := R = 0;
    End;
  End;
  AAdd := R;
End;

Function AShift(V : Int64; Typ, Amt : LongInt; Sf : Boolean) : Int64;
Begin
  If Sf Then
  Begin
    Amt := Amt And 63;
    Case Typ Of
      0 : V := V Shl Amt;
      1 : V := V Shr Amt;
      2 : V := SarQ(V, Amt);
    Else
      If Amt <> 0 Then V := (V Shr Amt) Or (V Shl (64 - Amt));
    End;
  End
  Else
  Begin
    Amt := Amt And 31;
    V := V And $FFFFFFFF;
    Case Typ Of
      0 : V := (V Shl Amt) And $FFFFFFFF;
      1 : V := V Shr Amt;
      2 : V := SarQ(SExt(V, 32), Amt) And $FFFFFFFF;
    Else
      If Amt <> 0 Then V := ((V Shr Amt) Or (V Shl (32 - Amt))) And $FFFFFFFF;
    End;
  End;
  AShift := V;
End;

Function AExtend(V : Int64; Opt, Sh : LongInt) : Int64;
Begin
  Case Opt Of
    0 : V := V And $FF;
    1 : V := V And $FFFF;
    2 : V := V And $FFFFFFFF;
    4 : V := SExt(V, 8);
    5 : V := SExt(V, 16);
    6 : V := SExt(V, 32);
  End;
  AExtend := V Shl Sh;
End;

Function Ones(N : LongInt) : Int64;
Begin
  If N >= 64 Then Ones := -1 Else Ones := (Int64(1) Shl N) - 1;
End;

Function RorE(V : Int64; R, E : LongInt) : Int64;   { rotation dans E bits }
Begin
  V := V And Ones(E);
  If R = 0 Then RorE := V
  Else RorE := ((V Shr R) Or (V Shl (E - R))) And Ones(E);
End;

Function Repl(V : Int64; E : LongInt) : Int64;
Var R : Int64; K : LongInt;
Begin
  R := 0; K := 0;
  While K < 64 Do
  Begin
    R := R Or (V Shl K);
    K := K + E;
  End;
  Repl := R;
End;

{ DecodeBitMasks de l'ARM ARM ; rend False si le codage est reserve }
Function BitMasks(N, ImmS, ImmR : LongInt; Imm : Boolean; Var WMask, TMask : Int64) : Boolean;
Var Len, Levels, S, R, D, E : LongInt; X : LongInt;
Begin
  BitMasks := False;
  X := (N Shl 6) Or ((Not ImmS) And 63);
  Len := -1;
  For E := 6 DownTo 0 Do
    If ((X Shr E) And 1) <> 0 Then
    Begin
      Len := E;
      Break;
    End;
  If Len < 1 Then Exit;
  Levels := (1 Shl Len) - 1;
  If Imm And ((ImmS And Levels) = Levels) Then Exit;
  S := ImmS And Levels; R := ImmR And Levels;
  D := (S - R) And Levels;
  E := 1 Shl Len;
  WMask := Repl(RorE(Ones(S + 1), R, E), E);
  TMask := Repl(Ones(D + 1), E);
  BitMasks := True;
End;

{ ---------------------------------------------------------------- }
{ Elements des registres vectoriels                                  }
{ ---------------------------------------------------------------- }
Function VEl(N, Idx, ES : LongInt) : Int64;     { ES : octets par element }
Begin
  Case ES Of
    1 : VEl := VR[N].B[Idx];
    2 : VEl := VR[N].W[Idx];
    4 : VEl := VR[N].D[Idx];
  Else
    VEl := VR[N].Q[Idx];
  End;
End;

Procedure VSet(Var T : TXmm; Idx, ES : LongInt; V : Int64);
Begin
  Case ES Of
    1 : T.B[Idx] := Byte(V);
    2 : T.W[Idx] := Word(V);
    4 : T.D[Idx] := LongWord(V);
  Else
    T.Q[Idx] := V;
  End;
End;

Function TEl(Var T : TXmm; Idx, ES : LongInt) : Int64;
Begin
  Case ES Of
    1 : TEl := T.B[Idx];
    2 : TEl := T.W[Idx];
    4 : TEl := T.D[Idx];
  Else
    TEl := T.Q[Idx];
  End;
End;

Function SEl(V : Int64; ES : LongInt) : Int64;   { element etendu selon le signe }
Begin
  If ES = 8 Then SEl := V Else SEl := SExt(V, ES * 8);
End;

Procedure VZero(N : LongInt);
Begin
  VR[N].Q[0] := 0; VR[N].Q[1] := 0;
End;

Procedure SetVD(N : LongInt; D : Double);
Begin
  VR[N].Q[1] := 0; VR[N].F[0] := D;
End;

Procedure SetVS(N : LongInt; S : Single);
Begin
  VR[N].Q[0] := 0; VR[N].Q[1] := 0; VR[N].S[0] := S;
End;

Function U64ToExt(V : Int64) : Extended;
Begin
  If V < 0 Then U64ToExt := I64ToExt(V And $7FFFFFFFFFFFFFFF) + 9223372036854775808.0
  Else U64ToExt := I64ToExt(V);
End;

Function IsNaNX(X : Extended) : Boolean;
Var D : Double;
Begin
  D := X;
  IsNaNX := IsNaND(D);
End;

{ arrondi : 0 au plus proche (pair), 1 vers +inf, 2 vers -inf, 3 vers
  zero, 4 au plus proche (loin de zero) }
Function ARound(X : Extended; Md : LongInt) : Extended;
Var F : Extended;
Begin
  If IsNaNX(X) Or (X > 1.0E300) Or (X < -1.0E300) Then
  Begin
    ARound := X;
    Exit;
  End;
  Case Md Of
    0 : ARound := XRound(X, $037F);
    1 : ARound := XRound(X, $0B7F);
    2 : ARound := XRound(X, $077F);
    3 : ARound := XRound(X, $0F7F);
  Else
    Begin
      F := XRound(X, $0F7F);
      If Abs(X - F) >= 0.5 Then
      Begin
        If X > 0 Then F := F + 1 Else F := F - 1;
      End;
      ARound := F;
    End;
  End;
End;

{ reel -> entier (saturation de l'ARM, NaN -> 0) }
Function F2I(X : Extended; Md : LongInt; Signed : Boolean; Bits : LongInt) : Int64;
Var R : Extended;
Begin
  If IsNaNX(X) Then
  Begin
    F2I := 0;
    Exit;
  End;
  R := ARound(X, Md);
  If Signed Then
  Begin
    If Bits = 64 Then
    Begin
      If R >= 9223372036854775807.0 Then F2I := $7FFFFFFFFFFFFFFF
      Else If R <= -9223372036854775808.0 Then F2I := Int64($8000000000000000)
      Else F2I := ExtToI64(R, $0F7F);
    End
    Else
    Begin
      If R >= 2147483647.0 Then F2I := $7FFFFFFF
      Else If R <= -2147483648.0 Then F2I := -2147483648
      Else F2I := ExtToI64(R, $0F7F);
    End;
  End
  Else
  Begin
    If R <= 0 Then F2I := 0
    Else If Bits = 64 Then
    Begin
      If R >= 18446744073709551615.0 Then F2I := -1
      Else If R >= 9223372036854775808.0 Then F2I := ExtToI64(R - 9223372036854775808.0, $0F7F) Or Int64($8000000000000000)
      Else F2I := ExtToI64(R, $0F7F);
    End
    Else
    Begin
      If R >= 4294967295.0 Then F2I := $FFFFFFFF
      Else F2I := ExtToI64(R, $0F7F);
    End;
  End;
End;

{ demi-precision (16 bits) <-> reel }
Function HalfToX(H : LongInt) : Extended;
Var E, M : LongInt; R : Extended;
Begin
  E := (H Shr 10) And 31; M := H And 1023;
  If E = 31 Then
  Begin
    If M <> 0 Then R := MakeNaN Else R := MakeInf(False);
  End
  Else If E = 0 Then R := M / 16777216.0
  Else
  Begin
    FA80 := 1.0 + M / 1024.0; FB80 := E - 15; HostX87(12); R := FA80;
  End;
  If (H And $8000) <> 0 Then R := -R;
  HalfToX := R;
End;

Function XToHalf(X : Extended) : LongInt;
Var S, E : LongInt; M : Extended; Mi : LongInt;
Begin
  S := 0;
  If IsNaNX(X) Then Begin XToHalf := $7E00; Exit; End;
  If X < 0 Then Begin S := $8000; X := -X; End;
  If X >= 65520.0 Then Begin XToHalf := S Or $7C00; Exit; End;
  If X < 6.103515625E-5 Then
  Begin
    Mi := LongInt(ExtToI64(X * 16777216.0, $037F));
    XToHalf := S Or Mi;
    Exit;
  End;
  E := 0;
  M := X;
  While M >= 2.0 Do Begin M := M / 2; Inc(E); End;
  While M < 1.0 Do Begin M := M * 2; Dec(E); End;
  Mi := LongInt(ExtToI64((M - 1.0) * 1024.0, $037F));
  If Mi >= 1024 Then Begin Mi := 0; Inc(E); End;
  XToHalf := S Or ((E + 15) Shl 10) Or Mi;
End;

{ valeur d'un registre reel scalaire (Pt : 0 simple, 1 double, 3 demi) }
Function FGet(N, Pt : LongInt) : Extended;
Begin
  Case Pt Of
    0 : FGet := VR[N].S[0];
    1 : FGet := VR[N].F[0];
  Else
    FGet := HalfToX(VR[N].W[0]);
  End;
End;

Procedure FPut(N, Pt : LongInt; X : Extended);
Var D : Double; S : Single;
Begin
  VZero(N);
  Case Pt Of
    0 : Begin
          If IsNaNX(X) Then VR[N].D[0] := $7FC00000
          Else If (X > 3.5E38) Or (X < -3.5E38) Then
          Begin
            If X > 0 Then VR[N].D[0] := $7F800000 Else VR[N].D[0] := $FF800000;
          End
          Else
          Begin
            S := X; VR[N].S[0] := S;
          End;
        End;
    1 : Begin
          If IsNaNX(X) Then VR[N].Q[0] := $7FF8000000000000
          Else Begin D := DoubleOf(X); VR[N].F[0] := D; End;
        End;
  Else
    VR[N].W[0] := XToHalf(X);
  End;
End;

{ element reel d'un vecteur (ES 4 ou 8) }
Function FEl(Var T : TXmm; Idx, ES : LongInt) : Extended;
Begin
  If ES = 4 Then FEl := T.S[Idx] Else FEl := T.F[Idx];
End;

Procedure FSetEl(Var T : TXmm; Idx, ES : LongInt; X : Extended);
Var S : Single; D : Double;
Begin
  If ES = 4 Then
  Begin
    If IsNaNX(X) Then T.D[Idx] := $7FC00000
    Else If (X > 3.5E38) Or (X < -3.5E38) Then
    Begin
      If X > 0 Then T.D[Idx] := $7F800000 Else T.D[Idx] := $FF800000;
    End
    Else Begin S := X; T.S[Idx] := S; End;
  End
  Else
  Begin
    If IsNaNX(X) Then T.Q[Idx] := $7FF8000000000000
    Else Begin D := DoubleOf(X); T.F[Idx] := D; End;
  End;
End;

{ operation reelle a deux operandes (codes de FP data-processing 2) }
Function FOp2(Op : LongInt; A, B : Extended) : Extended;
Var R : Extended;
Begin
  If (IsNaNX(A) Or IsNaNX(B)) And Not ((Op = 6) Or (Op = 7)) Then
  Begin
    FOp2 := MakeNaN;
    Exit;
  End;
  Case Op Of
    0 : R := A * B;
    1 : If B = 0 Then
        Begin
          If A = 0 Then R := MakeNaN
          Else R := MakeInf((A < 0) <> (DToQ(DoubleOf(B)) < 0));
        End
        Else R := A / B;
    2 : R := A + B;
    3 : R := A - B;
    4, 6 : Begin
             If IsNaNX(A) Then R := B Else If IsNaNX(B) Then R := A
             Else If A > B Then R := A Else R := B;
           End;
    5, 7 : Begin
             If IsNaNX(A) Then R := B Else If IsNaNX(B) Then R := A
             Else If A < B Then R := A Else R := B;
           End;
    8 : R := -(A * B);
  Else
    R := 0;
  End;
  FOp2 := R;
End;

Procedure ArmFCmp(A, B : Extended);
Begin
  If IsNaNX(A) Or IsNaNX(B) Then SetNZCV(3)
  Else If A = B Then SetNZCV(6)
  Else If A < B Then SetNZCV(8)
  Else SetNZCV(2);
End;

Function FSqrtX(X : Extended) : Extended;
Begin
  If X < 0 Then FSqrtX := MakeNaN Else FSqrtX := XSqrt(X);
End;

{ VFPExpandImm }
Function FImm8(Imm, Pt : LongInt) : Extended;
Var T : TDQ; Q : Int64; B6 : LongInt;
Begin
  B6 := (Imm Shr 6) And 1;
  If Pt = 1 Then
  Begin
    Q := Int64((Imm Shr 7) And 1) Shl 63;
    If B6 = 0 Then Q := Q Or (Int64($400) Shl 52) Else Q := Q Or (Int64($0FF) Shl 54);
    Q := Q Or (Int64((Imm Shr 4) And 3) Shl 52) Or (Int64(Imm And 15) Shl 48);
    T.Q := Q;
    FImm8 := T.D;
  End
  Else
  Begin
    { simple precision : meme valeur, calculee en double }
    Q := Int64((Imm Shr 7) And 1) Shl 63;
    If B6 = 0 Then Q := Q Or (Int64($400) Shl 52) Else Q := Q Or (Int64($0FF) Shl 54);
    Q := Q Or (Int64((Imm Shr 4) And 3) Shl 52) Or (Int64(Imm And 15) Shl 48);
    T.Q := Q;
    FImm8 := T.D;
  End;
End;

{ ---------------------------------------------------------------- }
{ Appels systeme (SVC #80h)                                          }
{ ---------------------------------------------------------------- }
{ ---------------------------------------------------------------- }
{ Programmes ELF aarch64 de Linux et d'Android (demande 262) : SVC #0 }
{ avec le numero de Linux aarch64 dans X8 (table generique),         }
{ arguments X0 a X5, resultat ou -errno (numeros de Linux) dans X0.  }
{ Les appels qui ont un equivalent BSD passent par DoSyscall          }
{ (numeros, AT_FDCWD -100 -> -2, drapeaux de open et de unlinkat     }
{ convertis) ; stat, getdents64, termios, horloges, brk, uname...    }
{ sont faits ici avec les structures de Linux aarch64.                }
{ ---------------------------------------------------------------- }

Var
  LinuxAbi : Boolean;          { programme ELF aarch64 (Linux, Android) }
  LxBrkBase, LxBrkCur, LxScratch : LongWord;

{ errno de macOS (celui de MACHORUN) -> errno de Linux }
Function LxErrno(E : Int64) : Int64;
Begin
  Case E Of
    35 : LxErrno := 11;          { EAGAIN }
    36 : LxErrno := 115;         { EINPROGRESS }
    62 : LxErrno := 40;          { ELOOP }
    63 : LxErrno := 36;          { ENAMETOOLONG }
    66 : LxErrno := 39;          { ENOTEMPTY }
    78 : LxErrno := 38;          { ENOSYS }
  Else
    LxErrno := E;
  End;
End;

{ resultat interne (negatif : -errno de macOS) -> resultat de Linux }
Function LxRes(R : Int64) : Int64;
Begin
  If (R < 0) And (R >= -4095) Then LxRes := -LxErrno(-R) Else LxRes := R;
End;

{ appel BSD de DoSyscall ; rend le resultat a la facon de Linux }
Function LxBsd(N : LongInt; A1, A2, A3, A4, A5, A6 : Int64) : Int64;
Begin
  C.Q[0] := $2000000 + N;
  C.Q[7] := A1; C.Q[6] := A2; C.Q[2] := A3; C.Q[10] := A4; C.Q[8] := A5; C.Q[9] := A6;
  RFl := 0; FOp := FL_NONE;
  DoSyscall;
  MatFlags;
  If (RFl And F_CF) <> 0 Then LxBsd := -LxErrno(C.Q[0]) Else LxBsd := C.Q[0];
End;

{ repertoire des appels ...at : AT_FDCWD de Linux (-100) -> celui de macOS (-2) }
Function LxDir(D : Int64) : Int64;
Begin
  If LongInt(D) = -100 Then LxDir := -2 Else LxDir := D;
End;

{ struct stat de macOS (144 octets, dans LxScratch) -> struct stat de
  Linux aarch64 (128 octets) }
Procedure LxStatOut(A : LongWord);
Var S : LongWord;
Begin
  S := LxScratch;
  FillGuest(A, 0, 128);
  WrQ(A, RdD(S));                          { st_dev }
  WrQ(A + 8, RdQ(S + 8));                  { st_ino }
  WrD(A + 16, RdW(S + 4));                 { st_mode }
  WrD(A + 20, RdW(S + 6));                 { st_nlink }
  WrD(A + 24, RdD(S + 16)); WrD(A + 28, RdD(S + 20));   { st_uid, st_gid }
  WrQ(A + 32, RdD(S + 24));                { st_rdev }
  WrQ(A + 48, RdQ(S + 96));                { st_size }
  WrD(A + 56, 4096);                       { st_blksize }
  WrQ(A + 64, (RdQ(S + 96) + 511) Div 512);   { st_blocks }
  WrQ(A + 72, RdQ(S + 32)); WrQ(A + 80, RdQ(S + 40));   { st_atim }
  WrQ(A + 88, RdQ(S + 48)); WrQ(A + 96, RdQ(S + 56));   { st_mtim }
  WrQ(A + 104, RdQ(S + 64)); WrQ(A + 112, RdQ(S + 72)); { st_ctim }
End;

{ getdents64 : entrees de macOS (LxScratch) -> struct linux_dirent64
  (d_ino 8, d_off 8, d_reclen 2, d_type 1, d_name) }
Function LxGetdents(F : Int64; A : LongWord; Cnt : LongInt) : Int64;
Var Used, L, RecLen, Save : LongInt; Nm : String; IsDir : Boolean;
Begin
  If Not FdOk(F) Then Begin LxGetdents := -9; Exit; End;
  If Fds[F].Kind <> FK_DIR Then Begin LxGetdents := -20; Exit; End;
  Used := 0;
  Repeat
    Save := Fds[F].Pos;
    If Not DirNext(F, Nm, IsDir) Then Break;
    L := Length(Nm);
    RecLen := (19 + L + 1 + 7) And Not 7;
    If Used + RecLen > Cnt Then
    Begin
      Fds[F].Pos := Save;
      If Used = 0 Then Used := -22;
      Break;
    End;
    FillGuest(A + LongWord(Used), 0, RecLen);
    WrQ(A + LongWord(Used), PathIno(Fds[F].Path + '/' + Nm));
    WrQ(A + LongWord(Used + 8), Fds[F].Pos);
    WrW(A + LongWord(Used + 16), RecLen);
    If IsDir Then WrB(A + LongWord(Used + 18), 4) Else WrB(A + LongWord(Used + 18), 8);
    PutGStr(A + LongWord(Used + 19), Nm);
    Used := Used + RecLen;
  Until False;
  LxGetdents := Used;
End;

{ drapeaux O_* de Linux aarch64 -> macOS (pour openat de DoSyscall) }
Function LxMacOFlags(Fl : Int64) : Int64;
Var R : Int64;
Begin
  R := Fl And 3;
  If (Fl And $40) <> 0 Then R := R Or MO_CREAT;
  If (Fl And $80) <> 0 Then R := R Or MO_EXCL;
  If (Fl And $200) <> 0 Then R := R Or MO_TRUNC;
  If (Fl And $400) <> 0 Then R := R Or MO_APPEND;
  If (Fl And $800) <> 0 Then R := R Or MO_NONBLOCK;
  If (Fl And $4000) <> 0 Then R := R Or MO_DIRECTORY;
  LxMacOFlags := R;
End;

Procedure LxPutField(A : LongWord; S : String);
Begin
  FillGuest(A, 0, 65);
  PutGStr(A, S);
End;

Procedure ArmLinuxSyscall;
Var N, K : LongInt; A1, A2, A3, A4, A5, A6, R, Sec : Int64; U : LongInt; S : String; A, Lo, Hi : LongWord;
Begin
  N := LongInt(XR[8]);
  A1 := XR[0]; A2 := XR[1]; A3 := XR[2]; A4 := XR[3]; A5 := XR[4]; A6 := XR[5];
  R := 0;
  Inc(SysCnt);
  Case N Of
    93, 94 : GuestExit(LongInt(A1));                         { exit, exit_group }
    63 : R := LxRes(SysRead(A1, LongWord(A2), A3));          { read }
    64 : R := LxRes(SysWrite(A1, LongWord(A2), A3));         { write }
    57 : R := LxRes(SysClose(A1));                           { close }
    62 : R := LxRes(SysLseek(A1, A2, LongInt(A3)));          { lseek }
    56 : R := LxBsd(463, LxDir(A1), A2, LxMacOFlags(A3), A4, 0, 0);   { openat }
    35 : Begin                                               { unlinkat }
           If (A3 And $200) <> 0 Then K := $80 Else K := 0;
           R := LxBsd(472, LxDir(A1), A2, K, 0, 0, 0);
         End;
    48, 439 : R := LxBsd(466, LxDir(A1), A2, A3, 0, 0, 0);   { faccessat, faccessat2 }
    38 : R := LxBsd(465, LxDir(A1), A2, LxDir(A3), A4, 0, 0);    { renameat }
    276 : If A5 <> 0 Then R := -22                           { renameat2 }
          Else R := LxBsd(465, LxDir(A1), A2, LxDir(A3), A4, 0, 0);
    34 : R := LxBsd(475, LxDir(A1), A2, A3, 0, 0, 0);        { mkdirat }
    49 : R := LxBsd(12, A1, 0, 0, 0, 0, 0);                  { chdir }
    50 : R := LxBsd(13, A1, 0, 0, 0, 0, 0);                  { fchdir }
    23 : R := LxBsd(41, A1, 0, 0, 0, 0, 0);                  { dup }
    24 : R := LxBsd(90, A1, A2, 0, 0, 0, 0);                 { dup3 }
    25 : Begin                                               { fcntl }
           If A2 = 1030 Then A2 := 67;                       { F_DUPFD_CLOEXEC }
           R := LxBsd(92, A1, A2, A3, 0, 0, 0);
         End;
    65 : R := LxBsd(120, A1, A2, A3, 0, 0, 0);               { readv }
    66 : R := LxBsd(121, A1, A2, A3, 0, 0, 0);               { writev }
    67 : R := LxBsd(153, A1, A2, A3, A4, 0, 0);              { pread64 }
    68 : R := LxBsd(154, A1, A2, A3, A4, 0, 0);              { pwrite64 }
    45 : R := LxBsd(200, A1, A2, 0, 0, 0, 0);                { truncate }
    46 : R := LxBsd(201, A1, A2, 0, 0, 0, 0);                { ftruncate }
    221 : R := LxBsd(59, A1, A2, A3, 0, 0, 0);               { execve }
    129 : R := LxBsd(37, A1, A2, 0, 0, 0, 0);                { kill }
    172 : R := HPid;                                         { getpid }
    173 : R := 1;                                            { getppid }
    174, 175 : R := 2000;                                    { getuid, geteuid (shell d'Android) }
    176, 177 : R := 2000;                                    { getgid, getegid }
    178, 96 : R := HPid;                                     { gettid, set_tid_address }
    82, 83, 52, 53, 54, 55, 88, 134, 135, 132, 226, 233, 99, 124, 98, 167 : R := 0;
      { fsync, fdatasync, fchmod, fchmodat, fchownat, fchown, utimensat,
        rt_sigaction, rt_sigprocmask, sigaltstack, mprotect, madvise,
        set_robust_list, sched_yield, futex, prctl : sans effet }
    79, 80 : Begin                                           { newfstatat, fstat }
               If N = 80 Then R := SysFStat(A1, LxScratch)
               Else
               Begin
                 S := GStr(LongWord(A2));
                 If (S = '') And ((A4 And $1000) <> 0) Then R := SysFStat(A1, LxScratch)
                 Else R := SysStat(AtPath(LxDir(A1), LongWord(A2)), LxScratch);
               End;
               If R = 0 Then
                 If N = 80 Then LxStatOut(LongWord(A2)) Else LxStatOut(LongWord(A3));
               R := LxRes(R);
             End;
    61 : R := LxRes(LxGetdents(A1, LongWord(A2), LongInt(A3)));   { getdents64 }
    29 : Begin                                               { ioctl }
           If Not FdOk(A1) Then R := -9
           Else
             Case LongWord(A2) Of
               $5401 : If FdIsCon(A1) Then                   { TCGETS }
                       Begin
                         FillGuest(LongWord(A3), 0, 36);
                         WrD(LongWord(A3), $500);            { ICRNL IXON }
                         WrD(LongWord(A3) + 4, 5);           { OPOST ONLCR }
                         WrD(LongWord(A3) + 8, $BF);         { CS8 CREAD B38400 }
                         If ConRaw Then WrD(LongWord(A3) + 12, 0)
                         Else WrD(LongWord(A3) + 12, $8A3B); { ISIG ICANON ECHO ECHOE ECHOK IEXTEN... }
                         WrB(LongWord(A3) + 17 + 6, 1);      { VMIN }
                       End
                       Else R := -25;
               $5402, $5403, $5404 : If FdIsCon(A1) Then     { TCSETS, TCSETSW, TCSETSF }
                       Begin
                         ConRaw := (RdD(LongWord(A3) + 12) And 2) = 0;
                       End
                       Else R := -25;
               $5413 : R := LxRes(SysIoctl(A1, $40087468, LongWord(A3)));   { TIOCGWINSZ }
               $541B : R := LxRes(SysIoctl(A1, $4004667F, LongWord(A3)));   { FIONREAD }
               $5451, $5450 : R := 0;                        { FIOCLEX, FIONCLEX }
             Else
               R := -25;
             End;
         End;
    169 : Begin                                              { gettimeofday }
            NowTime(Sec, U);
            If A1 <> 0 Then Begin WrQ(LongWord(A1), Sec); WrQ(LongWord(A1) + 8, U); End;
            If A2 <> 0 Then FillGuest(LongWord(A2), 0, 8);
          End;
    113, 114 : Begin                                         { clock_gettime, clock_getres }
                 If N = 114 Then
                 Begin
                   If A2 <> 0 Then Begin WrQ(LongWord(A2), 0); WrQ(LongWord(A2) + 8, 1000000); End;
                 End
                 Else If (A1 = 0) Or (A1 = 5) Or (A1 = 8) Then  { REALTIME, REALTIME_COARSE, ... }
                 Begin
                   NowTime(Sec, U);
                   WrQ(LongWord(A2), Sec); WrQ(LongWord(A2) + 8, Int64(U) * 1000);
                 End
                 Else
                 Begin
                   K := HTicks - StartTicks;                 { MONOTONIC, BOOTTIME, CPUTIME... }
                   WrQ(LongWord(A2), K Div 1000); WrQ(LongWord(A2) + 8, Int64(K Mod 1000) * 1000000);
                 End;
               End;
    101, 115 : Begin                                         { nanosleep, clock_nanosleep }
                 If N = 115 Then A1 := A3;
                 If A1 <> 0 Then
                 Begin
                   Sec := RdQ(LongWord(A1)) * 1000 + RdQ(LongWord(A1) + 8) Div 1000000;
                   If (Sec > 0) And (Sec < 100000000) Then HSleep(LongInt(Sec));
                 End;
               End;
    214 : Begin                                              { brk }
            A := LongWord(A1);
            If (A1 > LxBrkBase) And (A1 < Int64(LxBrkBase) + $10000000) And (A1 < MMAP_BASE) Then
            Begin
              Lo := (LxBrkCur + 4095) And $FFFFF000;
              Hi := (A + 4095) And $FFFFF000;
              If Hi > Lo Then AddRegion(Lo, Hi);
              LxBrkCur := A;
            End;
            R := LxBrkCur;
          End;
    222 : R := LxRes(SysMmap(A1, A2, LongInt(A3), LongInt(A4), A5, A6));   { mmap (drapeaux de Linux) }
    215 : Begin                                              { munmap }
            UnmapRange(LongWord(A1), LongWord(A1 + A2));
          End;
    160 : Begin                                              { uname }
            LxPutField(LongWord(A1), 'Linux');
            LxPutField(LongWord(A1) + 65, 'localhost');
            LxPutField(LongWord(A1) + 130, '4.14.0-os2zero');
            LxPutField(LongWord(A1) + 195, '#1 SMP (MACHORUN, OS2-Zero)');
            LxPutField(LongWord(A1) + 260, 'aarch64');
            LxPutField(LongWord(A1) + 325, '(none)');
          End;
    17 : Begin                                               { getcwd }
           S := MacCwd;
           If Length(S) + 1 > A2 Then R := -34
           Else
           Begin
             PutGStr(LongWord(A1), S);
             R := Length(S) + 1;
           End;
         End;
    78 : R := -22;                                           { readlinkat : pas de liens }
    278 : Begin                                              { getrandom }
            For K := 0 To LongInt(A2) - 1 Do WrB(LongWord(A1) + LongWord(K), LongInt(Rnd64 Shr 24) And 255);
            R := A2;
          End;
    261, 163, 164 : Begin                                    { prlimit64, getrlimit, setrlimit }
                      If N = 261 Then A := LongWord(A4) Else If N = 163 Then A := LongWord(A2) Else A := 0;
                      If N = 261 Then K := LongInt(A2) Else K := LongInt(A1);
                      If A <> 0 Then
                      Begin
                        If K = 3 Then Begin WrQ(A, STACK_SIZE); WrQ(A + 8, STACK_SIZE); End
                        Else If K = 7 Then Begin WrQ(A, MaxFd); WrQ(A + 8, MaxFd); End
                        Else Begin WrQ(A, -1); WrQ(A + 8, -1); End;
                      End;
                    End;
  Else
    Begin
      If Trace Then ErrLn('[MACHORUN : appel systeme de Linux aarch64 ' + IStr(N) + ' non pris en charge]');
      R := -38;                                              { ENOSYS }
    End;
  End;
  If Trace Then ErrLn('[MACHORUN : linux ' + IStr(N) + '(' + HexN(A1, 8) + ', ' + HexN(A2, 8) + ', ' + HexN(A3, 8) + ') = ' + IStr(R) + ']');
  XR[0] := R;
End;

Procedure ArmSyscall;
Var N : Int64;
Begin
  If LinuxAbi Then
  Begin
    ArmLinuxSyscall;
    Exit;
  End;
  N := XR[16];
  If N < 0 Then
  Begin
    { piege de Mach : refuse proprement (KERN_FAILURE) }
    If Trace Then ErrLn('[MACHORUN : piege de Mach ' + IStr(-N) + ' refuse]');
    XR[0] := 5;
    FlC := False;
    Exit;
  End;
  If N = $80000000 Then
  Begin
    { classe machdep : thread_set_tsd_base }
    ArmTpidrro := XR[0];
    XR[0] := 0; FlC := False;
    Exit;
  End;
  C.Q[0] := $2000000 + (N And $FFFFFF);
  C.Q[7] := XR[0]; C.Q[6] := XR[1]; C.Q[2] := XR[2]; C.Q[10] := XR[3];
  C.Q[8] := XR[4]; C.Q[9] := XR[5];
  RFl := 0; FOp := FL_NONE;
  DoSyscall;
  XR[0] := C.Q[0];
  If (N = 116) Or (N = 2) Then XR[1] := C.Q[2];
  MatFlags;
  FlC := (RFl And F_CF) <> 0;
End;

{ ---------------------------------------------------------------- }
{ Traitement de donnees : valeurs immediates                         }
{ ---------------------------------------------------------------- }
Procedure ArmDPImm;
Var Sf, SetF : Boolean; Op1, Rd, Rn, Opc, Sh, Hw, ImmR, ImmS, N : LongInt; Imm, A, R, WM, TM, Dst, Src, Bot, Top : Int64;
Begin
  Sf := Bit(31);
  Rd := Fld(0, 5); Rn := Fld(5, 5);
  Op1 := Fld(23, 3);
  Case Op1 Of
    0, 1 : Begin                                      { ADR / ADRP }
             Imm := SExt((Int64(Fld(5, 19)) Shl 2) Or Fld(29, 2), 21);
             If Bit(31) Then R := Int64(APC And $FFFFF000) + (Imm Shl 12)
             Else R := Int64(APC) + Imm;
             WZ(Rd, R, True);
           End;
    2 : Begin                                         { ADD / SUB (valeur) }
          SetF := Bit(29);
          Imm := Fld(10, 12);
          If Bit(22) Then Imm := Imm Shl 12;
          A := XS(Rn);
          If Bit(30) Then R := AAdd(A, Not Imm, 1, Sf, SetF)
          Else R := AAdd(A, Imm, 0, Sf, SetF);
          If SetF Then WZ(Rd, R, Sf) Else WS(Rd, R, Sf);
        End;
    4 : Begin                                         { AND / ORR / EOR / ANDS (valeur) }
          N := Fld(22, 1);
          If (Not Sf) And (N = 1) Then ArmBad;
          If Not BitMasks(N, Fld(10, 6), Fld(16, 6), True, WM, TM) Then ArmBad;
          If Not Sf Then WM := WM And $FFFFFFFF;
          A := XZ(Rn);
          Opc := Fld(29, 2);
          Case Opc Of
            0, 3 : R := A And WM;
            1 : R := A Or WM;
          Else
            R := A Xor WM;
          End;
          If Not Sf Then R := R And $FFFFFFFF;
          If Opc = 3 Then
          Begin
            If Sf Then FlN := R < 0 Else FlN := (R And $80000000) <> 0;
            FlZ := R = 0; FlC := False; FlV := False;
            WZ(Rd, R, Sf);
          End
          Else WS(Rd, R, Sf);
        End;
    5 : Begin                                         { MOVN / MOVZ / MOVK }
          Opc := Fld(29, 2);
          Hw := Fld(21, 2);
          If (Not Sf) And (Hw > 1) Then ArmBad;
          Imm := Int64(Fld(5, 16)) Shl (Hw * 16);
          Case Opc Of
            0 : WZ(Rd, Not Imm, Sf);
            2 : WZ(Rd, Imm, Sf);
            3 : WZ(Rd, (XZ(Rd) And Not (Int64($FFFF) Shl (Hw * 16))) Or Imm, Sf);
          Else
            ArmBad;
          End;
        End;
    6 : Begin                                         { SBFM / BFM / UBFM }
          Opc := Fld(29, 2);
          N := Fld(22, 1);
          ImmR := Fld(16, 6); ImmS := Fld(10, 6);
          If Not BitMasks(N, ImmS, ImmR, False, WM, TM) Then ArmBad;
          If Sf Then Sh := 64 Else Sh := 32;
          Src := XZ(Rn);
          If Not Sf Then Src := Src And $FFFFFFFF;
          If Opc = 1 Then Dst := XZ(Rd) Else Dst := 0;
          Bot := (Dst And Not WM) Or (RorE(Src, ImmR, Sh) And WM);
          If Opc = 0 Then
          Begin
            If ((Src Shr ImmS) And 1) <> 0 Then Top := -1 Else Top := 0;
          End
          Else Top := Dst;
          R := (Top And Not TM) Or (Bot And TM);
          WZ(Rd, R, Sf);
        End;
    7 : Begin                                         { EXTR }
          ImmS := Fld(10, 6);
          A := XZ(Fld(16, 5));
          R := XZ(Rn);
          If Sf Then
          Begin
            If ImmS <> 0 Then A := (A Shr ImmS) Or (R Shl (64 - ImmS));
          End
          Else
          Begin
            A := A And $FFFFFFFF; R := R And $FFFFFFFF;
            If ImmS <> 0 Then A := ((A Shr ImmS) Or (R Shl (32 - ImmS))) And $FFFFFFFF;
          End;
          WZ(Rd, A, Sf);
        End;
  Else
    ArmBad;
  End;
End;

{ ---------------------------------------------------------------- }
{ Branchements, exceptions, systeme                                  }
{ ---------------------------------------------------------------- }
Procedure ArmBranch;
Var Rt, Op0, Op1, CRn, CRm, Op2, K : LongInt; V : Int64; A : LongWord; Sec : Int64; U : LongInt;
Begin
  If Fld(26, 5) = 5 Then                              { B / BL }
  Begin
    If Bit(31) Then XR[30] := APC + 4;
    ANext := LongWord(Int64(APC) + SExt(Int64(Fld(0, 26)) Shl 2, 28));
  End
  Else If Fld(25, 6) = $1A Then                       { CBZ / CBNZ }
  Begin
    V := XZ(Fld(0, 5));
    If Not Bit(31) Then V := V And $FFFFFFFF;
    If (V = 0) <> Bit(24) Then ANext := LongWord(Int64(APC) + SExt(Int64(Fld(5, 19)) Shl 2, 21));
  End
  Else If Fld(25, 6) = $1B Then                       { TBZ / TBNZ }
  Begin
    K := (Fld(31, 1) Shl 5) Or Fld(19, 5);
    V := (XZ(Fld(0, 5)) Shr K) And 1;
    If (V = 0) <> Bit(24) Then ANext := LongWord(Int64(APC) + SExt(Int64(Fld(5, 14)) Shl 2, 16));
  End
  Else If Fld(24, 8) = $54 Then                       { B.cond }
  Begin
    If ACond(Fld(0, 4)) Then ANext := LongWord(Int64(APC) + SExt(Int64(Fld(5, 19)) Shl 2, 21));
  End
  Else If Fld(24, 8) = $D4 Then                       { SVC / BRK }
  Begin
    If (Fld(21, 3) = 0) And (Fld(0, 2) = 1) Then ArmSyscall
    Else If Fld(21, 3) = 1 Then
    Begin
      FlushAll;
      ErrLn('');
      ErrLn('MACHORUN : point d''arr'#136't (BRK #' + IStr(Fld(5, 16)) + ') en ' + HexN(APC, 8) + 'h.');
      ErrLn('Trace/BPT trap: 5');
      HExit(133);
    End
    Else ArmBad;
  End
  Else If Fld(22, 10) = $354 Then                     { systeme }
  Begin
    Rt := Fld(0, 5);
    Op0 := Fld(19, 2); Op1 := Fld(16, 3); CRn := Fld(12, 4); CRm := Fld(8, 4); Op2 := Fld(5, 3);
    If Op0 = 0 Then
    Begin
      { HINT (NOP, YIELD, BTI, PAC...), barrieres, CLREX, MSR immediat }
      If (CRn = 3) And (Op2 = 2) Then ArmExOn := False;
    End
    Else If Op0 = 1 Then
    Begin
      { SYS : DC ZVA (mise a zero de 64 octets) ; les autres : sans effet }
      If (Op1 = 3) And (CRn = 7) And (CRm = 4) And (Op2 = 1) Then
      Begin
        A := GA(XZ(Rt)) And $FFFFFFC0;
        For K := 0 To 7 Do WrQ(A + LongWord(K * 8), 0);
      End;
    End
    Else
    Begin
      K := (Op0 Shl 14) Or (Op1 Shl 11) Or (CRn Shl 7) Or (CRm Shl 3) Or Op2;
      If Bit(21) Then
      Begin
        { MRS }
        Case K Of
          $DE82 : V := ArmTpidr;                      { TPIDR_EL0 }
          $DE83 : V := ArmTpidrro;                    { TPIDRRO_EL0 }
          $DF02, $DF01 : Begin                        { CNTVCT_EL0, CNTPCT_EL0 : 24 MHz }
                           HTime(Sec, U);
                           V := Sec * 24000000 + Int64(U) * 24;
                         End;
          $DF00 : V := 24000000;                      { CNTFRQ_EL0 }
          $DA20 : V := ArmFpcr;                       { FPCR }
          $DA21 : V := ArmFpsr;                       { FPSR }
          $DA10 : V := Int64(GetNZCV) Shl 28;         { NZCV }
          $D807 : V := 4;                             { DCZID_EL0 : blocs de 64 octets }
          $C000 : V := $610F0000;                     { MIDR_EL1 (lu par emulation sous macOS) }
        Else
          V := 0;
        End;
        WZ(Rt, V, True);
      End
      Else
      Begin
        V := XZ(Rt);
        Case K Of
          $DE82 : ArmTpidr := V;
          $DA20 : ArmFpcr := V;
          $DA21 : ArmFpsr := V;
          $DA10 : SetNZCV(LongInt((V Shr 28) And 15));
        End;
      End;
    End;
  End
  Else If Fld(25, 7) = $6B Then                       { BR / BLR / RET (et variantes PAC) }
  Begin
    V := XZ(Fld(5, 5));
    Case Fld(21, 4) Of
      0, 8 : ANext := GA(V);                          { BR, BRAA }
      1, 9 : Begin XR[30] := APC + 4; ANext := GA(V); End;   { BLR, BLRAA }
      2 : Begin                                        { RET, RETAA }
            If Fld(10, 6) <> 0 Then V := XR[30];
            ANext := GA(V);
          End;
    Else
      ArmBad;
    End;
  End
  Else ArmBad;
End;

{ ---------------------------------------------------------------- }
{ Chargements et rangements                                          }
{ ---------------------------------------------------------------- }
Procedure LdInt(Rt : LongInt; A : LongWord; Size, Opc : LongInt);
Var V : Int64;
Begin
  If (Opc = 0) Or ((Opc = 2) And (Size = 3)) Then V := 0
  Else
    Case Size Of
      0 : V := RdB(A);
      1 : V := RdW(A);
      2 : V := RdD(A);
    Else
      V := RdQ(A);
    End;
  Case Opc Of
    0 : Case Size Of
          0 : WrB(A, XZ(Rt));
          1 : WrW(A, XZ(Rt));
          2 : WrD(A, LongWord(XZ(Rt)));
        Else
          WrQ(A, XZ(Rt));
        End;
    1 : WZ(Rt, V, True);
    2 : If Size < 3 Then WZ(Rt, SExt(V, 8 Shl Size), True);   { LDRS* X ; PRFM si taille 3 }
  Else
    WZ(Rt, SExt(V, 8 Shl Size) And $FFFFFFFF, True);           { LDRS* W }
  End;
End;

{ registre vectoriel : taille en octets 1, 2, 4, 8 ou 16 }
Procedure LdVec(Rt : LongInt; A : LongWord; Bytes : LongInt; Load : Boolean);
Begin
  If Load Then
  Begin
    VZero(Rt);
    Case Bytes Of
      1 : VR[Rt].B[0] := RdB(A);
      2 : VR[Rt].W[0] := RdW(A);
      4 : VR[Rt].D[0] := RdD(A);
      8 : VR[Rt].Q[0] := RdQ(A);
    Else
      Begin
        VR[Rt].Q[0] := RdQ(A); VR[Rt].Q[1] := RdQ(A + 8);
      End;
    End;
  End
  Else
    Case Bytes Of
      1 : WrB(A, VR[Rt].B[0]);
      2 : WrW(A, VR[Rt].W[0]);
      4 : WrD(A, VR[Rt].D[0]);
      8 : WrQ(A, VR[Rt].Q[0]);
    Else
      Begin
        WrQ(A, VR[Rt].Q[0]); WrQ(A + 8, VR[Rt].Q[1]);
      End;
    End;
End;

{ LD1/ST1/LD2.../ST4 (structures multiples et une seule) }
Procedure ArmLdStSimd;
Var Q, L, Post : Boolean; Rm, Opc, Size, Rn, Rt, Rpt, Selem, ES, NE, R, E, S, T, Total, Idx, Sc : LongInt; A : LongWord; V : Int64;
Begin
  Q := Bit(30); L := Bit(22); Post := Bit(23);
  Rm := Fld(16, 5); Opc := Fld(12, 4); Size := Fld(10, 2); Rn := Fld(5, 5); Rt := Fld(0, 5);
  A := GA(XS(Rn));
  Total := 0;
  If Not Bit(24) Then
  Begin
    { structures multiples }
    Case Opc Of
      0 : Begin Rpt := 1; Selem := 4; End;
      2 : Begin Rpt := 4; Selem := 1; End;
      4 : Begin Rpt := 1; Selem := 3; End;
      6 : Begin Rpt := 3; Selem := 1; End;
      7 : Begin Rpt := 1; Selem := 1; End;
      8 : Begin Rpt := 1; Selem := 2; End;
      10 : Begin Rpt := 2; Selem := 1; End;
    Else
      Begin Rpt := 0; Selem := 0; ArmBad; End;
    End;
    ES := 1 Shl Size;
    If Q Then NE := 16 Div ES Else NE := 8 Div ES;
    If L Then
      For R := 0 To Rpt * Selem - 1 Do
        If Not Q Then VR[(Rt + R) And 31].Q[1] := 0;
    For R := 0 To Rpt - 1 Do
      For E := 0 To NE - 1 Do
        For S := 0 To Selem - 1 Do
        Begin
          T := (Rt + R + S) And 31;
          If L Then
          Begin
            Case ES Of
              1 : V := RdB(A); 2 : V := RdW(A); 4 : V := RdD(A);
            Else
              V := RdQ(A);
            End;
            VSet(VR[T], E, ES, V);
          End
          Else
            Case ES Of
              1 : WrB(A, VR[T].B[E]); 2 : WrW(A, VR[T].W[E]); 4 : WrD(A, VR[T].D[E]);
            Else
              WrQ(A, VR[T].Q[E]);
            End;
          A := A + LongWord(ES);
          Total := Total + ES;
        End;
  End
  Else
  Begin
    { une seule structure : LD1 (un element), LD1R... }
    Selem := (((Opc Shr 1) And 1) Shl 1 Or Fld(21, 1)) + 1;
    Sc := Opc Shr 2;
    Case Sc Of
      0 : Begin ES := 1; Idx := (Fld(30, 1) Shl 3) Or (Fld(12, 1) Shl 2) Or Size; End;
      1 : Begin ES := 2; Idx := (Fld(30, 1) Shl 2) Or (Fld(12, 1) Shl 1) Or (Size Shr 1); End;
      2 : If (Size And 1) = 0 Then
          Begin ES := 4; Idx := (Fld(30, 1) Shl 1) Or Fld(12, 1); End
          Else Begin ES := 8; Idx := Fld(30, 1); End;
    Else
      Begin ES := 1 Shl Size; Idx := -1; End;                 { LDnR }
    End;
    For S := 0 To Selem - 1 Do
    Begin
      T := (Rt + S) And 31;
      If Idx < 0 Then
      Begin
        Case ES Of
          1 : V := RdB(A); 2 : V := RdW(A); 4 : V := RdD(A);
        Else
          V := RdQ(A);
        End;
        If Q Then NE := 16 Div ES Else NE := 8 Div ES;
        VZero(T);
        For E := 0 To NE - 1 Do VSet(VR[T], E, ES, V);
      End
      Else If L Then
      Begin
        Case ES Of
          1 : V := RdB(A); 2 : V := RdW(A); 4 : V := RdD(A);
        Else
          V := RdQ(A);
        End;
        VSet(VR[T], Idx, ES, V);
      End
      Else
        Case ES Of
          1 : WrB(A, VR[T].B[Idx]); 2 : WrW(A, VR[T].W[Idx]); 4 : WrD(A, VR[T].D[Idx]);
        Else
          WrQ(A, VR[T].Q[Idx]);
        End;
      A := A + LongWord(ES);
      Total := Total + ES;
    End;
  End;
  If Post Then
  Begin
    If Rm = 31 Then XR[Rn] := XS(Rn) + Total Else XR[Rn] := XS(Rn) + XZ(Rm);
  End;
End;

Procedure ArmLdSt;
Var Size, Opc, Rt, Rn, Rt2, Rs, Rm, K, Bytes, Opt, Scale : LongInt; V, Imm, Old, Nw, Off : Int64; A : LongWord;
    VBit, L, Wb, Post : Boolean;
Begin
  Rt := Fld(0, 5); Rn := Fld(5, 5);
  VBit := Bit(26);
  If (Fld(24, 6) = 8) And Not VBit Then
  Begin
    { exclusifs, acquisition / liberation, CAS }
    Size := Fld(30, 2); L := Bit(22); Rs := Fld(16, 5); Rt2 := Fld(10, 5);
    A := GA(XS(Rn));
    If Bit(23) And Bit(21) Then
    Begin
      { CAS / CASA / CASL / CASAL (CASP non pris en charge) }
      If Rt2 <> 31 Then ArmBad;
      Case Size Of
        0 : Old := RdB(A); 1 : Old := RdW(A); 2 : Old := RdD(A);
      Else
        Old := RdQ(A);
      End;
      V := XZ(Rs);
      If Size < 3 Then V := V And ((Int64(1) Shl (8 Shl Size)) - 1);
      If Old = V Then
        Case Size Of
          0 : WrB(A, XZ(Rt)); 1 : WrW(A, XZ(Rt)); 2 : WrD(A, LongWord(XZ(Rt)));
        Else
          WrQ(A, XZ(Rt));
        End;
      WZ(Rs, Old, True);
      Exit;
    End;
    If Bit(21) Then
    Begin
      { LDXP / STXP (paires) }
      If L Then
      Begin
        If Size = 3 Then Begin WZ(Rt, RdQ(A), True); WZ(Rt2, RdQ(A + 8), True); End
        Else Begin WZ(Rt, RdD(A), True); WZ(Rt2, RdD(A + 4), True); End;
        ArmExOn := True; ArmExAdr := A;
      End
      Else
      Begin
        If Size = 3 Then Begin WrQ(A, XZ(Rt)); WrQ(A + 8, XZ(Rt2)); End
        Else Begin WrD(A, LongWord(XZ(Rt))); WrD(A + 4, LongWord(XZ(Rt2))); End;
        WZ(Rs, 0, False);
        ArmExOn := False;
      End;
      Exit;
    End;
    If L Then
    Begin
      LdInt(Rt, A, Size, 1);
      If Not Bit(23) Then Begin ArmExOn := True; ArmExAdr := A; End;
    End
    Else
    Begin
      LdInt(Rt, A, Size, 0);
      If Not Bit(23) Then
      Begin
        { STXR : toujours reussi (un seul fil) }
        WZ(Rs, 0, False);
        ArmExOn := False;
      End;
    End;
    Exit;
  End;
  If Fld(27, 3) = 3 Then
  Begin
    If Fld(24, 2) <> 0 Then ArmBad;
    { chargement relatif au PC (LDR litteral) }
    A := LongWord(Int64(APC) + SExt(Int64(Fld(5, 19)) Shl 2, 21));
    Opc := Fld(30, 2);
    If VBit Then
    Begin
      Case Opc Of
        0 : LdVec(Rt, A, 4, True);
        1 : LdVec(Rt, A, 8, True);
        2 : LdVec(Rt, A, 16, True);
      Else
        ArmBad;
      End;
    End
    Else
      Case Opc Of
        0 : WZ(Rt, RdD(A), True);
        1 : WZ(Rt, RdQ(A), True);
        2 : WZ(Rt, SExt(RdD(A), 32), True);
      End;                                           { 3 : PRFM }
    Exit;
  End;
  If Fld(27, 3) = 5 Then
  Begin
    { paires LDP / STP / LDPSW / LDNP / STNP }
    Opc := Fld(30, 2); L := Bit(22); Rt2 := Fld(10, 5);
    K := Fld(23, 2);
    If VBit Then Scale := 2 + Opc
    Else If Opc = 2 Then Scale := 3 Else Scale := 2;
    Imm := SExt(Fld(15, 7), 7) Shl Scale;
    Off := XS(Rn);
    If K <> 1 Then Off := Off + Imm;
    A := GA(Off);
    Bytes := 1 Shl Scale;
    If VBit Then
    Begin
      LdVec(Rt, A, Bytes, L);
      LdVec(Rt2, A + LongWord(Bytes), Bytes, L);
    End
    Else If L Then
    Begin
      If Bytes = 8 Then
      Begin
        V := RdQ(A); Imm := RdQ(A + 8);
      End
      Else If Opc = 1 Then
      Begin
        V := SExt(RdD(A), 32); Imm := SExt(RdD(A + 4), 32);
      End
      Else
      Begin
        V := RdD(A); Imm := RdD(A + 4);
      End;
      WZ(Rt, V, True); WZ(Rt2, Imm, True);
    End
    Else
    Begin
      If Bytes = 8 Then
      Begin
        WrQ(A, XZ(Rt)); WrQ(A + 8, XZ(Rt2));
      End
      Else
      Begin
        WrD(A, LongWord(XZ(Rt))); WrD(A + 4, LongWord(XZ(Rt2)));
      End;
    End;
    If K = 1 Then XR[Rn] := XS(Rn) + (SExt(Fld(15, 7), 7) Shl Scale)
    Else If K = 3 Then XR[Rn] := Off;
    Exit;
  End;
  If Fld(27, 3) = 7 Then
  Begin
    Size := Fld(30, 2); Opc := Fld(22, 2);
    If VBit Then
    Begin
      If Size = 0 Then
      Begin
        If Opc >= 2 Then Bytes := 16 Else Bytes := 1;
      End
      Else Bytes := 1 Shl Size;
      L := (Opc And 1) = 1;
      If Bytes = 16 Then Scale := 4 Else Scale := Size;
    End
    Else Scale := Size;
    Wb := False; Post := False;
    If Fld(24, 2) = 1 Then
      Off := XS(Rn) + (Int64(Fld(10, 12)) Shl Scale)
    Else If Bit(21) Then
    Begin
      If Fld(10, 2) = 2 Then
      Begin
        { decalage par registre }
        Rm := Fld(16, 5); Opt := Fld(13, 3);
        If Bit(12) Then K := Scale Else K := 0;
        Off := XS(Rn) + AExtend(XZ(Rm), Opt, K);
      End
      Else If (Fld(10, 2) = 0) And Not VBit Then
      Begin
        { operations atomiques (LDADD, LDCLR, LDEOR, LDSET, SWP...) }
        Rs := Fld(16, 5);
        A := GA(XS(Rn));
        Case Size Of
          0 : Old := RdB(A); 1 : Old := RdW(A); 2 : Old := RdD(A);
        Else
          Old := RdQ(A);
        End;
        V := XZ(Rs);
        If Bit(15) And (Fld(12, 3) = 4) Then
        Begin
          WZ(Rt, Old, True);                          { LDAPR }
          Exit;
        End;
        If Bit(15) Then Nw := V                       { SWP }
        Else
          Case Fld(12, 3) Of
            0 : Nw := Old + V;                        { LDADD }
            1 : Nw := Old And Not V;                  { LDCLR }
            2 : Nw := Old Xor V;                      { LDEOR }
            3 : Nw := Old Or V;                       { LDSET }
            4 : If SEl(Old, 1 Shl Size) > SEl(V, 1 Shl Size) Then Nw := Old Else Nw := V;   { LDSMAX }
            5 : If SEl(Old, 1 Shl Size) < SEl(V, 1 Shl Size) Then Nw := Old Else Nw := V;   { LDSMIN }
            6 : If ULt(V And Ones(8 Shl Size), Old) Then Nw := Old Else Nw := V;            { LDUMAX }
          Else
            If ULt(Old, V And Ones(8 Shl Size)) Then Nw := Old Else Nw := V;                { LDUMIN }
          End;
        Case Size Of
          0 : WrB(A, Nw); 1 : WrW(A, Nw); 2 : WrD(A, LongWord(Nw));
        Else
          WrQ(A, Nw);
        End;
        WZ(Rt, Old, True);
        Exit;
      End
      Else
      Begin
        ArmBad;
        Off := 0;
      End;
    End
    Else
    Begin
      Imm := SExt(Fld(12, 9), 9);
      Case Fld(10, 2) Of
        0, 2 : Off := XS(Rn) + Imm;                   { LDUR, LDTR }
        1 : Begin Off := XS(Rn); Post := True; End;   { post-indexe }
      Else
        Begin Off := XS(Rn) + Imm; Wb := True; End;   { pre-indexe }
      End;
    End;
    A := GA(Off);
    If VBit Then LdVec(Rt, A, Bytes, L)
    Else LdInt(Rt, A, Size, Opc);
    If Post Then XR[Rn] := XS(Rn) + SExt(Fld(12, 9), 9)
    Else If Wb Then XR[Rn] := Off;
    Exit;
  End;
  If (Fld(31, 1) = 0) And (Fld(25, 5) = 6) And VBit Then
  Begin
    ArmLdStSimd;
    Exit;
  End;
  ArmBad;
End;

{ ---------------------------------------------------------------- }
{ Traitement de donnees : registres                                  }
{ ---------------------------------------------------------------- }
Procedure ArmDPReg;
Var Sf, SetF : Boolean; Rd, Rn, Rm, Ra, Opc, K, Cd : LongInt; A, B, R, Hi, Lo, Q, Rm_ : Int64; Neg : Boolean;
Begin
  Sf := Bit(31);
  Rd := Fld(0, 5); Rn := Fld(5, 5); Rm := Fld(16, 5);
  If Not Bit(28) Then
  Begin
    If Not Bit(24) Then
    Begin
      { logique, registre decale }
      B := AShift(XZ(Rm), Fld(22, 2), Fld(10, 6), Sf);
      If Bit(21) Then B := Not B;
      A := XZ(Rn);
      Opc := Fld(29, 2);
      Case Opc Of
        0, 3 : R := A And B;
        1 : R := A Or B;
      Else
        R := A Xor B;
      End;
      If Not Sf Then R := R And $FFFFFFFF;
      If Opc = 3 Then
      Begin
        If Sf Then FlN := R < 0 Else FlN := (R And $80000000) <> 0;
        FlZ := R = 0; FlC := False; FlV := False;
      End;
      WZ(Rd, R, Sf);
    End
    Else If Not Bit(21) Then
    Begin
      { ADD / SUB, registre decale }
      SetF := Bit(29);
      B := AShift(XZ(Rm), Fld(22, 2), Fld(10, 6), Sf);
      If Bit(30) Then R := AAdd(XZ(Rn), Not B, 1, Sf, SetF)
      Else R := AAdd(XZ(Rn), B, 0, Sf, SetF);
      WZ(Rd, R, Sf);
    End
    Else
    Begin
      { ADD / SUB, registre etendu }
      SetF := Bit(29);
      B := AExtend(XZ(Rm), Fld(13, 3), Fld(10, 3));
      If Bit(30) Then R := AAdd(XS(Rn), Not B, 1, Sf, SetF)
      Else R := AAdd(XS(Rn), B, 0, Sf, SetF);
      If SetF Then WZ(Rd, R, Sf) Else WS(Rd, R, Sf);
    End;
    Exit;
  End;
  Case Fld(21, 4) Of
    0 : Begin                                         { ADC / ADCS / SBC / SBCS }
          SetF := Bit(29);
          B := XZ(Rm);
          If Bit(30) Then B := Not B;
          R := AAdd(XZ(Rn), B, Ord(FlC), Sf, SetF);
          WZ(Rd, R, Sf);
        End;
    2 : Begin                                         { CCMN / CCMP }
          Cd := Fld(12, 4);
          If ACond(Cd) Then
          Begin
            If Bit(11) Then B := Rm Else B := XZ(Rm);
            If Bit(30) Then AAdd(XZ(Rn), Not B, 1, Sf, True)
            Else AAdd(XZ(Rn), B, 0, Sf, True);
          End
          Else SetNZCV(Fld(0, 4));
        End;
    4 : Begin                                         { CSEL / CSINC / CSINV / CSNEG }
          If ACond(Fld(12, 4)) Then R := XZ(Rn)
          Else
          Begin
            R := XZ(Rm);
            K := (Fld(30, 1) Shl 1) Or Fld(10, 1);
            Case K Of
              1 : R := R + 1;
              2 : R := Not R;
              3 : R := -R;
            End;
          End;
          WZ(Rd, R, Sf);
        End;
    6 : If Not Bit(30) Then
        Begin
          { deux sources }
          A := XZ(Rn); B := XZ(Rm);
          If Not Sf Then Begin A := A And $FFFFFFFF; B := B And $FFFFFFFF; End;
          Case Fld(10, 6) Of
            2 : Begin                                 { UDIV }
                  If B = 0 Then R := 0
                  Else If Sf Then Begin UDiv128(0, A, B, Q, Hi); R := Q; End
                  Else R := A Div B;
                End;
            3 : Begin                                 { SDIV }
                  If Not Sf Then Begin A := SExt(A, 32); B := SExt(B, 32); End;
                  If B = 0 Then R := 0
                  Else If (B = -1) Then R := -A
                  Else R := A Div B;
                End;
            8 : R := AShift(A, 0, LongInt(B), Sf);    { LSLV }
            9 : R := AShift(A, 1, LongInt(B), Sf);    { LSRV }
            10 : R := AShift(A, 2, LongInt(B), Sf);   { ASRV }
            11 : R := AShift(A, 3, LongInt(B), Sf);   { RORV }
          Else
            Begin ArmBad; R := 0; End;
          End;
          WZ(Rd, R, Sf);
        End
        Else
        Begin
          { une source }
          A := XZ(Rn);
          If Not Sf Then A := A And $FFFFFFFF;
          Case Fld(10, 6) Of
            0 : Begin                                 { RBIT }
                  R := 0;
                  If Sf Then K := 64 Else K := 32;
                  For Cd := 0 To K - 1 Do
                    If ((A Shr Cd) And 1) <> 0 Then R := R Or (Int64(1) Shl (K - 1 - Cd));
                End;
            1 : Begin                                 { REV16 }
                  R := 0;
                  For Cd := 0 To 3 Do
                    R := R Or (((A Shr (Cd * 16)) And $FF) Shl (Cd * 16 + 8)) Or (((A Shr (Cd * 16 + 8)) And $FF) Shl (Cd * 16));
                End;
            2, 3 : Begin                              { REV32 / REV }
                     If (Fld(10, 6) = 3) Or Not Sf Then
                     Begin
                       If Sf Then K := 8 Else K := 4;
                       R := 0;
                       For Cd := 0 To K - 1 Do R := R Or (((A Shr (Cd * 8)) And $FF) Shl ((K - 1 - Cd) * 8));
                     End
                     Else
                     Begin
                       R := 0;
                       For Cd := 0 To 3 Do
                       Begin
                         R := R Or (((A Shr (Cd * 8)) And $FF) Shl ((3 - Cd) * 8));
                         R := R Or (((A Shr (32 + Cd * 8)) And $FF) Shl (32 + (3 - Cd) * 8));
                       End;
                     End;
                   End;
            4, 5 : Begin                              { CLZ / CLS }
                     If Sf Then K := 64 Else K := 32;
                     If Fld(10, 6) = 5 Then
                     Begin
                       { CLS : bits egaux au bit de signe (sans lui) }
                       A := (A Xor (A Shl 1)) And Ones(K);
                     End;
                     R := 0;
                     While (R < K) And (((A Shr (K - 1 - R)) And 1) = 0) Do Inc(R);
                     If (Fld(10, 6) = 5) And (R > K - 1) Then R := K - 1;
                   End;
          Else
            Begin ArmBad; R := 0; End;
          End;
          WZ(Rd, R, Sf);
        End;
  Else
    If Fld(24, 1) = 1 Then
    Begin
      { trois sources }
      Ra := Fld(10, 5);
      A := XZ(Rn); B := XZ(Rm);
      Case Fld(21, 3) Of
        0 : Begin                                     { MADD / MSUB }
              If Bit(15) Then R := XZ(Ra) - A * B Else R := XZ(Ra) + A * B;
              WZ(Rd, R, Sf);
            End;
        1 : Begin                                     { SMADDL / SMSUBL }
              R := SExt(A, 32) * SExt(B, 32);
              If Bit(15) Then R := XZ(Ra) - R Else R := XZ(Ra) + R;
              WZ(Rd, R, True);
            End;
        2 : Begin SMul128(A, B, Hi, Lo); WZ(Rd, Hi, True); End;   { SMULH }
        5 : Begin                                     { UMADDL / UMSUBL }
              R := (A And $FFFFFFFF) * (B And $FFFFFFFF);
              If Bit(15) Then R := XZ(Ra) - R Else R := XZ(Ra) + R;
              WZ(Rd, R, True);
            End;
        6 : Begin UMul128(A, B, Hi, Lo); WZ(Rd, Hi, True); End;   { UMULH }
      Else
        ArmBad;
      End;
    End
    Else ArmBad;
  End;
End;

{ ---------------------------------------------------------------- }
{ Virgule flottante scalaire                                         }
{ ---------------------------------------------------------------- }
Procedure ArmFPScalar;
Var Pt, Rd, Rn, Rm, Ra, Op, Rmode, Opc, K : LongInt; Sf : Boolean; A, B, R : Extended; V : Int64;
Begin
  Pt := Fld(22, 2); Rd := Fld(0, 5); Rn := Fld(5, 5); Rm := Fld(16, 5);
  If Pt = 2 Then
  Begin
    { FMOV Xd, Vn.D[1] / FMOV Vd.D[1], Xn }
    If (Fld(10, 6) = 0) And (Fld(19, 2) = 1) And Bit(31) Then
    Begin
      If Fld(16, 3) = 6 Then WZ(Rd, VR[Rn].Q[1], True)
      Else If Fld(16, 3) = 7 Then VR[Rd].Q[1] := XZ(Rn)
      Else ArmBad;
      Exit;
    End;
    ArmBad;
  End;
  If Fld(24, 5) = $1F Then
  Begin
    { FMADD / FMSUB / FNMADD / FNMSUB }
    Ra := Fld(10, 5);
    A := FGet(Rn, Pt); B := FGet(Rm, Pt); R := FGet(Ra, Pt);
    K := (Fld(21, 1) Shl 1) Or Fld(15, 1);
    Case K Of
      0 : R := R + A * B;
      1 : R := R - A * B;
      2 : R := -R - A * B;
    Else
      R := -R + A * B;
    End;
    FPut(Rd, Pt, R);
    Exit;
  End;
  If Not Bit(21) Then
  Begin
    { conversions en virgule fixe (SCVTF / FCVTZS avec fbits) }
    Sf := Bit(31);
    K := 64 - Fld(10, 6);
    Opc := Fld(16, 3); Rmode := Fld(19, 2);
    FA80 := 1.0; FB80 := K; HostX87(12);
    If (Rmode = 0) And (Opc = 2) Then
    Begin
      V := XZ(Rn); If Not Sf Then V := SExt(V, 32);
      FPut(Rd, Pt, I64ToExt(V) / FA80);
    End
    Else If (Rmode = 0) And (Opc = 3) Then
    Begin
      V := XZ(Rn); If Not Sf Then V := V And $FFFFFFFF;
      FPut(Rd, Pt, U64ToExt(V) / FA80);
    End
    Else If (Rmode = 3) And (Opc <= 1) Then
    Begin
      If Sf Then K := 64 Else K := 32;
      WZ(Rd, F2I(FGet(Rn, Pt) * FA80, 3, Opc = 0, K), Sf);
    End
    Else ArmBad;
    Exit;
  End;
  If Fld(10, 6) = 0 Then
  Begin
    { conversions reel <-> entier, FMOV general }
    Sf := Bit(31);
    Rmode := Fld(19, 2); Opc := Fld(16, 3);
    If Sf Then K := 64 Else K := 32;
    Case Opc Of
      0, 1 : Begin                                    { FCVTNS ... FCVTZU }
               Case Rmode Of
                 0 : Op := 0; 1 : Op := 1; 2 : Op := 2;
               Else
                 Op := 3;
               End;
               WZ(Rd, F2I(FGet(Rn, Pt), Op, Opc = 0, K), Sf);
             End;
      2 : Begin                                       { SCVTF }
            V := XZ(Rn); If Not Sf Then V := SExt(V, 32);
            FPut(Rd, Pt, I64ToExt(V));
          End;
      3 : Begin                                       { UCVTF }
            V := XZ(Rn); If Not Sf Then V := V And $FFFFFFFF;
            FPut(Rd, Pt, U64ToExt(V));
          End;
      4, 5 : WZ(Rd, F2I(FGet(Rn, Pt), 4, Opc = 4, K), Sf);   { FCVTAS / FCVTAU }
      6 : Begin                                       { FMOV vers registre general }
            If Pt = 0 Then WZ(Rd, VR[Rn].D[0], Sf)
            Else If Pt = 1 Then WZ(Rd, VR[Rn].Q[0], Sf)
            Else WZ(Rd, VR[Rn].W[0], Sf);
          End;
    Else
      Begin                                           { FMOV depuis registre general }
        V := XZ(Rn);
        VZero(Rd);
        If Pt = 0 Then VR[Rd].D[0] := LongWord(V)
        Else If Pt = 1 Then VR[Rd].Q[0] := V
        Else VR[Rd].W[0] := Word(V);
      End;
    End;
    Exit;
  End;
  If Fld(10, 5) = $10 Then
  Begin
    { une source }
    Op := Fld(15, 6);
    A := FGet(Rn, Pt);
    Case Op Of
      0 : Begin                                       { FMOV }
            V := VR[Rn].Q[0];
            VZero(Rd);
            If Pt = 0 Then VR[Rd].D[0] := LongWord(V)
            Else If Pt = 1 Then VR[Rd].Q[0] := V
            Else VR[Rd].W[0] := Word(V);
          End;
      1 : Begin                                       { FABS : bit de signe }
            V := VR[Rn].Q[0]; VZero(Rd);
            If Pt = 0 Then VR[Rd].D[0] := LongWord(V) And $7FFFFFFF
            Else If Pt = 1 Then VR[Rd].Q[0] := V And $7FFFFFFFFFFFFFFF
            Else VR[Rd].W[0] := Word(V) And $7FFF;
          End;
      2 : Begin                                       { FNEG }
            V := VR[Rn].Q[0]; VZero(Rd);
            If Pt = 0 Then VR[Rd].D[0] := LongWord(V) Xor $80000000
            Else If Pt = 1 Then VR[Rd].Q[0] := V Xor Int64($8000000000000000)
            Else VR[Rd].W[0] := Word(V) Xor $8000;
          End;
      3 : FPut(Rd, Pt, FSqrtX(A));                    { FSQRT }
      4, 5, 7 : Begin                                 { FCVT (vers simple, double, demi) }
                  Case Op Of
                    4 : K := 0; 5 : K := 1;
                  Else
                    K := 3;
                  End;
                  FPut(Rd, K, A);
                End;
      8 : FPut(Rd, Pt, ARound(A, 0));                 { FRINTN }
      9 : FPut(Rd, Pt, ARound(A, 1));                 { FRINTP }
      10 : FPut(Rd, Pt, ARound(A, 2));                { FRINTM }
      11 : FPut(Rd, Pt, ARound(A, 3));                { FRINTZ }
      12 : FPut(Rd, Pt, ARound(A, 4));                { FRINTA }
      14, 15 : FPut(Rd, Pt, ARound(A, 0));            { FRINTX / FRINTI }
    Else
      ArmBad;
    End;
    Exit;
  End;
  If Fld(10, 4) = 8 Then
  Begin
    { FCMP / FCMPE (avec zero si opcode2 & 8) }
    A := FGet(Rn, Pt);
    If (Fld(3, 1) = 1) Then B := 0 Else B := FGet(Rm, Pt);
    ArmFCmp(A, B);
    Exit;
  End;
  If Fld(10, 3) = 4 Then
  Begin
    FPut(Rd, Pt, FImm8(Fld(13, 8), Pt));              { FMOV (valeur) }
    Exit;
  End;
  Case Fld(10, 2) Of
    1 : Begin                                         { FCCMP / FCCMPE }
          If ACond(Fld(12, 4)) Then ArmFCmp(FGet(Rn, Pt), FGet(Rm, Pt))
          Else SetNZCV(Fld(0, 4));
        End;
    2 : FPut(Rd, Pt, FOp2(Fld(12, 4), FGet(Rn, Pt), FGet(Rm, Pt)));   { deux sources }
    3 : Begin                                         { FCSEL }
          If ACond(Fld(12, 4)) Then K := Rn Else K := Rm;
          V := VR[K].Q[0];
          VZero(Rd);
          If Pt = 0 Then VR[Rd].D[0] := LongWord(V)
          Else If Pt = 1 Then VR[Rd].Q[0] := V
          Else VR[Rd].W[0] := Word(V);
        End;
  Else
    ArmBad;
  End;
End;

{ ---------------------------------------------------------------- }
{ SIMD (NEON)                                                        }
{ ---------------------------------------------------------------- }

{ operations entieres a trois registres identiques (U, opcode) sur un
  element ; Ok := False si non prise en charge }
Function VInt3(U : Boolean; Op, ES : LongInt; A, B, D : Int64; Var Ok : Boolean) : Int64;
Var R, Sa, Sb, M : Int64;
Begin
  Ok := True;
  M := Ones(ES * 8);
  A := A And M; B := B And M;
  Sa := SEl(A, ES); Sb := SEl(B, ES);
  R := 0;
  Case Op Of
    $00 : If U Then R := (A + B) Shr 1 Else R := SarQ(Sa + Sb, 1);    { UHADD / SHADD }
    $06 : If U Then R := -Ord(ULt(B, A)) Else R := -Ord(Sa > Sb);      { CMHI / CMGT }
    $07 : If U Then R := -Ord(Not ULt(A, B)) Else R := -Ord(Sa >= Sb); { CMHS / CMGE }
    $08 : Begin                                                         { USHL / SSHL }
            Sb := SExt(B And 255, 8);
            If Sb >= 0 Then
            Begin
              If Sb >= ES * 8 Then R := 0 Else R := A Shl Sb;
            End
            Else If U Then
            Begin
              If -Sb >= ES * 8 Then R := 0 Else R := A Shr (-Sb);
            End
            Else R := SarQ(Sa, -Sb);
          End;
    $0C : If U Then Begin If ULt(B, A) Then R := A Else R := B; End
          Else Begin If Sa > Sb Then R := A Else R := B; End;           { UMAX / SMAX }
    $0D : If U Then Begin If ULt(A, B) Then R := A Else R := B; End
          Else Begin If Sa < Sb Then R := A Else R := B; End;           { UMIN / SMIN }
    $0E : If U Then Begin If ULt(A, B) Then R := B - A Else R := A - B; End
          Else R := Abs(Sa - Sb);                                       { UABD / SABD }
    $10 : If U Then R := A - B Else R := A + B;                        { SUB / ADD }
    $11 : If U Then R := -Ord(A = B) Else R := -Ord((A And B) <> 0);   { CMEQ / CMTST }
    $12 : If U Then R := D - A * B Else R := D + A * B;                { MLS / MLA }
    $13 : If Not U Then R := A * B Else Ok := False;                   { MUL }
  Else
    Ok := False;
  End;
  VInt3 := R And M;
End;

Procedure ArmSimd3Same(Scalar : Boolean);
Var Q, U : Boolean; Size, Rm, Rn, Rd, Op, ES, NE, K, Sz : LongInt; T, A, B : TXmm; Ok : Boolean; X, Y : Extended; R : Int64;
Begin
  Q := Bit(30) Or Scalar; U := Bit(29);
  Size := Fld(22, 2); Rm := Fld(16, 5); Op := Fld(11, 5); Rn := Fld(5, 5); Rd := Fld(0, 5);
  A := VR[Rn]; B := VR[Rm]; T := VR[Rd];
  If Op = 3 Then
  Begin
    { logique : AND BIC ORR ORN / EOR BSL BIT BIF }
    For K := 0 To 1 Do
    Begin
      If U Then
        Case Size Of
          0 : T.Q[K] := A.Q[K] Xor B.Q[K];
          1 : T.Q[K] := (T.Q[K] And A.Q[K]) Or (Not T.Q[K] And B.Q[K]);
          2 : T.Q[K] := (T.Q[K] And Not B.Q[K]) Or (A.Q[K] And B.Q[K]);
        Else
          T.Q[K] := (T.Q[K] And B.Q[K]) Or (A.Q[K] And Not B.Q[K]);
        End
      Else
        Case Size Of
          0 : T.Q[K] := A.Q[K] And B.Q[K];
          1 : T.Q[K] := A.Q[K] And Not B.Q[K];
          2 : T.Q[K] := A.Q[K] Or B.Q[K];
        Else
          T.Q[K] := A.Q[K] Or Not B.Q[K];
        End;
    End;
    If Not Bit(30) Then T.Q[1] := 0;
    VR[Rd] := T;
    Exit;
  End;
  If Op >= $18 Then
  Begin
    { reels : taille selon le bit 22 }
    Sz := Fld(22, 1);
    If Sz = 1 Then ES := 8 Else ES := 4;
    If Scalar Then NE := 1 Else If Bit(30) Then NE := 16 Div ES Else NE := 8 Div ES;
    If (ES = 8) And Not Bit(30) And Not Scalar Then ArmBad;
    If Scalar Then FillChar(T, SizeOf(T), 0);
    K := (Ord(U) Shl 6) Or (Fld(23, 1) Shl 5) Or Op;
    For Size := 0 To NE - 1 Do
    Begin
      X := FEl(A, Size, ES); Y := FEl(B, Size, ES);
      Case K Of
        $1A : FSetEl(T, Size, ES, X + Y);                         { FADD }
        $3A : FSetEl(T, Size, ES, X - Y);                         { FSUB }
        $5B : FSetEl(T, Size, ES, X * Y);                         { FMUL }
        $5F : FSetEl(T, Size, ES, FOp2(1, X, Y));                 { FDIV }
        $1E : FSetEl(T, Size, ES, FOp2(4, X, Y));                 { FMAX }
        $3E : FSetEl(T, Size, ES, FOp2(5, X, Y));                 { FMIN }
        $18 : FSetEl(T, Size, ES, FOp2(6, X, Y));                 { FMAXNM }
        $38 : FSetEl(T, Size, ES, FOp2(7, X, Y));                 { FMINNM }
        $19 : FSetEl(T, Size, ES, FEl(T, Size, ES) + X * Y);      { FMLA }
        $39 : FSetEl(T, Size, ES, FEl(T, Size, ES) - X * Y);      { FMLS }
        $7A : FSetEl(T, Size, ES, Abs(X - Y));                    { FABD }
        $1C, $5C, $7C, $5D, $7D :
          Begin
            Case K Of
              $1C : Ok := (Not IsNaNX(X)) And (Not IsNaNX(Y)) And (X = Y);   { FCMEQ }
              $5C : Ok := (Not IsNaNX(X)) And (Not IsNaNX(Y)) And (X >= Y);  { FCMGE }
              $7C : Ok := (Not IsNaNX(X)) And (Not IsNaNX(Y)) And (X > Y);   { FCMGT }
              $5D : Ok := (Not IsNaNX(X)) And (Not IsNaNX(Y)) And (Abs(X) >= Abs(Y));   { FACGE }
            Else
              Ok := (Not IsNaNX(X)) And (Not IsNaNX(Y)) And (Abs(X) > Abs(Y));          { FACGT }
            End;
            If Ok Then VSet(T, Size, ES, -1) Else VSet(T, Size, ES, 0);
          End;
        $5A : Begin                                               { FADDP }
                If Size < NE Div 2 Then FSetEl(T, Size, ES, FEl(A, 2 * Size, ES) + FEl(A, 2 * Size + 1, ES))
                Else FSetEl(T, Size, ES, FEl(B, 2 * (Size - NE Div 2), ES) + FEl(B, 2 * (Size - NE Div 2) + 1, ES));
              End;
      Else
        ArmBad;
      End;
    End;
    If Not Bit(30) And Not Scalar Then T.Q[1] := 0;
    If Scalar And (ES = 4) Then Begin T.D[1] := 0; T.Q[1] := 0; End;
    VR[Rd] := T;
    Exit;
  End;
  ES := 1 Shl Size;
  If Scalar Then NE := 1 Else If Q Then NE := 16 Div ES Else NE := 8 Div ES;
  If Scalar Then FillChar(T, SizeOf(T), 0);
  If (Op = $14) Or (Op = $15) Or (Op = $17) Then
  Begin
    { operations par paires : SMAXP UMAXP SMINP UMINP ADDP }
    For K := 0 To NE - 1 Do
    Begin
      If K < NE Div 2 Then
      Begin
        R := TEl(A, 2 * K, ES);
        If Op = $17 Then R := R + TEl(A, 2 * K + 1, ES)
        Else R := VInt3(U, Op - 8, ES, R, TEl(A, 2 * K + 1, ES), 0, Ok);
      End
      Else
      Begin
        R := TEl(B, 2 * (K - NE Div 2), ES);
        If Op = $17 Then R := R + TEl(B, 2 * (K - NE Div 2) + 1, ES)
        Else R := VInt3(U, Op - 8, ES, R, TEl(B, 2 * (K - NE Div 2) + 1, ES), 0, Ok);
      End;
      VSet(T, K, ES, R);
    End;
  End
  Else
    For K := 0 To NE - 1 Do
    Begin
      R := VInt3(U, Op, ES, TEl(A, K, ES), TEl(B, K, ES), TEl(T, K, ES), Ok);
      If Not Ok Then ArmBad;
      VSet(T, K, ES, R);
    End;
  If Not Q Then T.Q[1] := 0;
  VR[Rd] := T;
End;

Procedure ArmSimd2Misc(Scalar : Boolean);
Var Q, U : Boolean; Size, Rn, Rd, Op, ES, NE, K, J, Sz : LongInt; T, A : TXmm; R, V : Int64; X : Extended;
Begin
  Q := Bit(30); U := Bit(29);
  Size := Fld(22, 2); Op := Fld(12, 5); Rn := Fld(5, 5); Rd := Fld(0, 5);
  A := VR[Rn];
  FillChar(T, SizeOf(T), 0);
  ES := 1 Shl Size;
  If Scalar Then NE := 1 Else If Q Then NE := 16 Div ES Else NE := 8 Div ES;
  { reels }
  If (Op >= $18) Or (Op = $16) Or (Op = $17) Or ((Op >= $0C) And (Op <= $0F) And Bit(23)) Then
  Begin
    Sz := Fld(22, 1);
    If Sz = 1 Then ES := 8 Else ES := 4;
    If Scalar Then NE := 1 Else If Q Then NE := 16 Div ES Else NE := 8 Div ES;
    K := (Ord(U) Shl 6) Or (Fld(23, 1) Shl 5) Or Op;
    If (K = $16) Or (K = $17) Then
    Begin
      { FCVTN (double -> simple, moitie basse ou haute) / FCVTL }
      If K = $16 Then
      Begin
        T := VR[Rd];
        If Not Q Then T.Q[1] := 0;
        If Sz = 1 Then
          For J := 0 To 1 Do FSetEl(T, J + 2 * Ord(Q), 4, A.F[J])
        Else ArmBad;
        If Not Q Then T.Q[1] := 0;
      End
      Else
      Begin
        If Sz = 1 Then
          For J := 0 To 1 Do FSetEl(T, J, 8, A.S[J + 2 * Ord(Q)])
        Else ArmBad;
      End;
      VR[Rd] := T;
      Exit;
    End;
    For J := 0 To NE - 1 Do
    Begin
      X := FEl(A, J, ES);
      Case K Of
        $2F : FSetEl(T, J, ES, Abs(X));                           { FABS }
        $6F : FSetEl(T, J, ES, -X);                               { FNEG }
        $7F : FSetEl(T, J, ES, FSqrtX(X));                        { FSQRT }
        $1D : FSetEl(T, J, ES, I64ToExt(SEl(TEl(A, J, ES), ES))); { SCVTF }
        $5D : If ES = 8 Then FSetEl(T, J, ES, U64ToExt(TEl(A, J, ES)))
              Else FSetEl(T, J, ES, U64ToExt(TEl(A, J, ES) And $FFFFFFFF));   { UCVTF }
        $3B : VSet(T, J, ES, F2I(X, 3, True, ES * 8));            { FCVTZS }
        $7B : VSet(T, J, ES, F2I(X, 3, False, ES * 8));           { FCVTZU }
        $1A : VSet(T, J, ES, F2I(X, 0, True, ES * 8));            { FCVTNS }
        $1B : VSet(T, J, ES, F2I(X, 2, True, ES * 8));            { FCVTMS }
        $3A : VSet(T, J, ES, F2I(X, 1, True, ES * 8));            { FCVTPS }
        $1C : VSet(T, J, ES, F2I(X, 4, True, ES * 8));            { FCVTAS }
        $18 : FSetEl(T, J, ES, ARound(X, 0));                     { FRINTN }
        $38 : FSetEl(T, J, ES, ARound(X, 1));                     { FRINTP }
        $19 : FSetEl(T, J, ES, ARound(X, 2));                     { FRINTM }
        $39 : FSetEl(T, J, ES, ARound(X, 3));                     { FRINTZ }
        $58 : FSetEl(T, J, ES, ARound(X, 4));                     { FRINTA }
        $2C : If X > 0 Then VSet(T, J, ES, -1);                   { FCMGT #0 }
        $6C : If X >= 0 Then VSet(T, J, ES, -1);                  { FCMGE #0 }
        $2D : If X = 0 Then VSet(T, J, ES, -1);                   { FCMEQ #0 }
        $6D : If X <= 0 Then VSet(T, J, ES, -1);                  { FCMLE #0 }
        $2E : If X < 0 Then VSet(T, J, ES, -1);                   { FCMLT #0 }
      Else
        ArmBad;
      End;
    End;
    If Not Q Or Scalar Then T.Q[1] := 0;
    If Scalar And (ES = 4) Then T.D[1] := 0;
    VR[Rd] := T;
    Exit;
  End;
  Case (Ord(U) Shl 5) Or Op Of
    $00 : Begin                                                   { REV64 }
            For J := 0 To NE - 1 Do
              VSet(T, J, ES, TEl(A, (J Div (8 Div ES)) * (8 Div ES) + (8 Div ES) - 1 - (J Mod (8 Div ES)), ES));
          End;
    $20 : Begin                                                   { REV32 }
            For J := 0 To NE - 1 Do
              VSet(T, J, ES, TEl(A, (J Div (4 Div ES)) * (4 Div ES) + (4 Div ES) - 1 - (J Mod (4 Div ES)), ES));
          End;
    $01 : For J := 0 To NE - 1 Do VSet(T, J, ES, TEl(A, J Xor 1, ES));   { REV16 (octets) }
    $05 : For J := 0 To NE - 1 Do                                 { CNT }
          Begin
            V := A.B[J]; R := 0;
            While V <> 0 Do Begin R := R + (V And 1); V := V Shr 1; End;
            T.B[J] := R;
          End;
    $25 : If Size = 0 Then Begin T.Q[0] := Not A.Q[0]; T.Q[1] := Not A.Q[1]; End   { NOT }
          Else For J := 0 To NE - 1 Do                            { RBIT }
          Begin
            V := A.B[J]; R := 0;
            For K := 0 To 7 Do If ((V Shr K) And 1) <> 0 Then R := R Or (1 Shl (7 - K));
            T.B[J] := R;
          End;
    $24 : For J := 0 To NE - 1 Do                                 { CLZ }
          Begin
            V := TEl(A, J, ES); R := 0;
            While (R < ES * 8) And (((V Shr (ES * 8 - 1 - R)) And 1) = 0) Do Inc(R);
            VSet(T, J, ES, R);
          End;
    $08 : For J := 0 To NE - 1 Do If SEl(TEl(A, J, ES), ES) > 0 Then VSet(T, J, ES, -1);   { CMGT #0 }
    $28 : For J := 0 To NE - 1 Do If SEl(TEl(A, J, ES), ES) >= 0 Then VSet(T, J, ES, -1);  { CMGE #0 }
    $09 : For J := 0 To NE - 1 Do If TEl(A, J, ES) = 0 Then VSet(T, J, ES, -1);            { CMEQ #0 }
    $29 : For J := 0 To NE - 1 Do If SEl(TEl(A, J, ES), ES) <= 0 Then VSet(T, J, ES, -1);  { CMLE #0 }
    $0A : For J := 0 To NE - 1 Do If SEl(TEl(A, J, ES), ES) < 0 Then VSet(T, J, ES, -1);   { CMLT #0 }
    $0B : For J := 0 To NE - 1 Do VSet(T, J, ES, Abs(SEl(TEl(A, J, ES), ES)));             { ABS }
    $2B : For J := 0 To NE - 1 Do VSet(T, J, ES, -TEl(A, J, ES));                          { NEG }
    $12 : Begin                                                   { XTN / XTN2 }
            T := VR[Rd];
            If Not Q Then T.Q[1] := 0;
            For J := 0 To (8 Div ES) - 1 Do
              VSet(T, J + Ord(Q) * (8 Div ES), ES, TEl(A, J, ES * 2));
            VR[Rd] := T;
            Exit;
          End;
    $02 : Begin                                                   { SADDLP }
            For J := 0 To (NE Div 2) - 1 Do
              VSet(T, J, ES * 2, SEl(TEl(A, 2 * J, ES), ES) + SEl(TEl(A, 2 * J + 1, ES), ES));
          End;
    $22 : Begin                                                   { UADDLP }
            For J := 0 To (NE Div 2) - 1 Do
              VSet(T, J, ES * 2, TEl(A, 2 * J, ES) + TEl(A, 2 * J + 1, ES));
          End;
  Else
    ArmBad;
  End;
  If Not Q Or Scalar Then T.Q[1] := 0;
  VR[Rd] := T;
End;

Procedure ArmSimdAcross;
Var Q, U : Boolean; Size, Rn, Rd, Op, ES, NE, J : LongInt; A : TXmm; R, V : Int64; X : Extended;
Begin
  Q := Bit(30); U := Bit(29);
  Size := Fld(22, 2); Op := Fld(12, 5); Rn := Fld(5, 5); Rd := Fld(0, 5);
  A := VR[Rn];
  ES := 1 Shl Size;
  If Q Then NE := 16 Div ES Else NE := 8 Div ES;
  If Op = $0C Then
  Begin
    { FMAXNMV / FMINNMV / FMAXV / FMINV (simple precision, 4 elements) }
    X := FEl(A, 0, 4);
    For J := 1 To 3 Do
      If Bit(23) Then X := FOp2(5, X, FEl(A, J, 4)) Else X := FOp2(4, X, FEl(A, J, 4));
    FPut(Rd, 0, X);
    Exit;
  End;
  R := TEl(A, 0, ES);
  If Not U And (Op <> $1B) Then R := SEl(R, ES);
  For J := 1 To NE - 1 Do
  Begin
    V := TEl(A, J, ES);
    Case Op Of
      $1B : R := R + V;                                            { ADDV }
      $03 : If U Then R := R + V Else R := R + SEl(V, ES);        { UADDLV / SADDLV }
      $0A : If U Then Begin If ULt(R, V) Then R := V; End
            Else Begin If SEl(V, ES) > R Then R := SEl(V, ES); End;   { UMAXV / SMAXV }
      $1A : If U Then Begin If ULt(V, R) Then R := V; End
            Else Begin If SEl(V, ES) < R Then R := SEl(V, ES); End;   { UMINV / SMINV }
    Else
      ArmBad;
    End;
  End;
  VZero(Rd);
  If Op = $03 Then VSet(VR[Rd], 0, ES * 2, R)
  Else VSet(VR[Rd], 0, ES, R);
End;

Procedure ArmSimdCopy(Scalar : Boolean);
Var Q, Op : Boolean; Imm5, Imm4, Rn, Rd, ES, NE, Idx, J, S : LongInt; V : Int64; T : TXmm;
Begin
  Q := Bit(30); Op := Bit(29);
  Imm5 := Fld(16, 5); Imm4 := Fld(11, 4); Rn := Fld(5, 5); Rd := Fld(0, 5);
  S := 0;
  While (S < 4) And (((Imm5 Shr S) And 1) = 0) Do Inc(S);
  If S > 3 Then ArmBad;
  ES := 1 Shl S;
  Idx := Imm5 Shr (S + 1);
  If Q Then NE := 16 Div ES Else NE := 8 Div ES;
  If Scalar Then
  Begin
    { DUP (scalaire) : MOV Sd, Vn.S[i] }
    V := VEl(Rn, Idx, ES);
    VZero(Rd); VSet(VR[Rd], 0, ES, V);
    Exit;
  End;
  If Op Then
  Begin
    { INS (element) }
    V := VEl(Rn, Imm4 Shr S, ES);
    VSet(VR[Rd], Idx, ES, V);
    Exit;
  End;
  Case Imm4 Of
    0 : Begin                                         { DUP (element) }
          V := VEl(Rn, Idx, ES);
          FillChar(T, SizeOf(T), 0);
          For J := 0 To NE - 1 Do VSet(T, J, ES, V);
          VR[Rd] := T;
        End;
    1 : Begin                                         { DUP (general) }
          V := XZ(Rn);
          FillChar(T, SizeOf(T), 0);
          For J := 0 To NE - 1 Do VSet(T, J, ES, V);
          VR[Rd] := T;
        End;
    3 : VSet(VR[Rd], Idx, ES, XZ(Rn));                { INS (general) }
    5 : Begin                                         { SMOV }
          V := SEl(VEl(Rn, Idx, ES), ES);
          If Q Then WZ(Rd, V, True) Else WZ(Rd, V, False);
        End;
    7 : WZ(Rd, VEl(Rn, Idx, ES), True);               { UMOV }
  Else
    ArmBad;
  End;
End;

Procedure ArmSimdModImm;
Var Q, Op : Boolean; Cmode, Rd, K, J : LongInt; Imm8, Imm, M : Int64; T : TXmm; X : Extended;
Begin
  Q := Bit(30); Op := Bit(29);
  Cmode := Fld(12, 4); Rd := Fld(0, 5);
  Imm8 := (Fld(16, 3) Shl 5) Or Fld(5, 5);
  T := VR[Rd];
  Case Cmode Shr 1 Of
    0, 1, 2, 3 : Begin                                { 32 bits decale }
                   Imm := Imm8 Shl ((Cmode Shr 1) * 8);
                   Imm := Imm Or (Imm Shl 32);
                 End;
    4, 5 : Begin                                      { 16 bits decale }
             Imm := Imm8 Shl ((Cmode Shr 1 - 4) * 8);
             Imm := Imm Or (Imm Shl 16) Or (Imm Shl 32) Or (Imm Shl 48);
           End;
    6 : Begin                                         { 32 bits, uns a droite }
          If (Cmode And 1) = 0 Then Imm := (Imm8 Shl 8) Or $FF Else Imm := (Imm8 Shl 16) Or $FFFF;
          Imm := Imm Or (Imm Shl 32);
        End;
  Else
    If (Cmode = 14) And Not Op Then
    Begin
      Imm := Imm8; Imm := Repl(Imm, 8);               { octets }
    End
    Else If (Cmode = 14) And Op Then
    Begin
      Imm := 0;                                       { 64 bits : chaque bit -> un octet }
      For K := 0 To 7 Do If ((Imm8 Shr K) And 1) <> 0 Then Imm := Imm Or (Int64($FF) Shl (K * 8));
    End
    Else
    Begin
      { FMOV (vecteur, valeur) }
      If Op Then
      Begin
        X := FImm8(LongInt(Imm8), 1);
        FillChar(T, SizeOf(T), 0);
        T.F[0] := X; If Q Then T.F[1] := X;
      End
      Else
      Begin
        X := FImm8(LongInt(Imm8), 0);
        FillChar(T, SizeOf(T), 0);
        For J := 0 To 3 Do If Q Or (J < 2) Then T.S[J] := X;
      End;
      VR[Rd] := T;
      Exit;
    End;
  End;
  M := Imm;
  K := Cmode;
  If ((K < 8) And Odd(K)) Or ((K >= 8) And (K < 12) And Odd(K)) Then
  Begin
    { ORR / BIC (vecteur, valeur) }
    If Op Then
    Begin
      T.Q[0] := T.Q[0] And Not M; T.Q[1] := T.Q[1] And Not M;
    End
    Else
    Begin
      T.Q[0] := T.Q[0] Or M; T.Q[1] := T.Q[1] Or M;
    End;
  End
  Else
  Begin
    { MOVI / MVNI }
    If Op And (Cmode <> 14) Then M := Not M;
    T.Q[0] := M; T.Q[1] := M;
  End;
  If Not Q Then T.Q[1] := 0;
  VR[Rd] := T;
End;

Procedure ArmSimdShiftImm(Scalar : Boolean);
Var Q, U : Boolean; Immh, Immb, Op, Rn, Rd, ES, NE, Sh, J, S : LongInt; A, T : TXmm; V : Int64; X : Extended;
Begin
  Q := Bit(30) Or Scalar; U := Bit(29);
  Immh := Fld(19, 4); Immb := Fld(16, 3); Op := Fld(11, 5); Rn := Fld(5, 5); Rd := Fld(0, 5);
  If Immh = 0 Then ArmBad;
  S := 3;
  While ((Immh Shr S) And 1) = 0 Do Dec(S);
  ES := 1 Shl S;
  If Scalar Then NE := 1 Else If Q Then NE := 16 Div ES Else NE := 8 Div ES;
  A := VR[Rn];
  FillChar(T, SizeOf(T), 0);
  Case Op Of
    $00, $02 : Begin                                  { SSHR / USHR / SSRA / USRA }
                 Sh := 2 * ES * 8 - ((Immh Shl 3) Or Immb);
                 If Op = $02 Then T := VR[Rd];
                 For J := 0 To NE - 1 Do
                 Begin
                   If U Then
                   Begin
                     If Sh >= ES * 8 Then V := 0 Else V := TEl(A, J, ES) Shr Sh;
                   End
                   Else V := SarQ(SEl(TEl(A, J, ES), ES), Sh);
                   If Op = $02 Then V := V + TEl(T, J, ES);
                   VSet(T, J, ES, V);
                 End;
               End;
    $0A : Begin                                       { SHL / SLI }
            Sh := ((Immh Shl 3) Or Immb) - ES * 8;
            If U Then T := VR[Rd];
            For J := 0 To NE - 1 Do
            Begin
              V := TEl(A, J, ES) Shl Sh;
              If U Then V := V Or (TEl(T, J, ES) And Ones(Sh));
              VSet(T, J, ES, V);
            End;
          End;
    $14 : Begin                                       { SSHLL / USHLL (SXTL, UXTL) }
            Sh := ((Immh Shl 3) Or Immb) - ES * 8;
            For J := 0 To (8 Div ES) - 1 Do
            Begin
              V := TEl(A, J + Ord(Bit(30)) * (8 Div ES), ES);
              If Not U Then V := SEl(V, ES);
              VSet(T, J, ES * 2, V Shl Sh);
            End;
            VR[Rd] := T;
            Exit;
          End;
    $10 : Begin                                       { SHRN / SHRN2 }
            If ES = 8 Then ArmBad;
            Sh := (16 * ES) - ((Immh Shl 3) Or Immb);
            T := VR[Rd];
            If Not Bit(30) Then T.Q[1] := 0;
            For J := 0 To (8 Div ES) - 1 Do
              VSet(T, J + Ord(Bit(30)) * (8 Div ES), ES, TEl(A, J, ES * 2) Shr Sh);
            VR[Rd] := T;
            Exit;
          End;
    $1C, $1F : Begin                                  { SCVTF / UCVTF / FCVTZS / FCVTZU (virgule fixe) }
                 Sh := 2 * ES * 8 - ((Immh Shl 3) Or Immb);
                 FA80 := 1.0; FB80 := Sh; HostX87(12); X := FA80;
                 For J := 0 To NE - 1 Do
                   If Op = $1C Then
                   Begin
                     V := TEl(A, J, ES);
                     If U Then FSetEl(T, J, ES, U64ToExt(V) / X)
                     Else FSetEl(T, J, ES, I64ToExt(SEl(V, ES)) / X);
                   End
                   Else VSet(T, J, ES, F2I(FEl(A, J, ES) * X, 3, Not U, ES * 8));
               End;
  Else
    ArmBad;
  End;
  If Not Q Then T.Q[1] := 0;
  If Scalar Then T.Q[1] := 0;
  VR[Rd] := T;
End;

Procedure ArmSimd3Diff;
Var U : Boolean; Size, Rm, Rn, Rd, Op, ES, NE, J, Hi : LongInt; A, B, T : TXmm; X, Y, R : Int64;
Begin
  U := Bit(29);
  Size := Fld(22, 2); Rm := Fld(16, 5); Op := Fld(12, 4); Rn := Fld(5, 5); Rd := Fld(0, 5);
  ES := 1 Shl Size;
  If ES = 8 Then ArmBad;
  NE := 8 Div ES;
  Hi := Ord(Bit(30)) * NE;
  A := VR[Rn]; B := VR[Rm]; T := VR[Rd];
  For J := 0 To NE - 1 Do
  Begin
    X := TEl(A, J + Hi, ES); Y := TEl(B, J + Hi, ES);
    If Not U Then Begin X := SEl(X, ES); Y := SEl(Y, ES); End;
    If (Op = 1) Or (Op = 3) Then
    Begin
      { SADDW / UADDW / SSUBW / USUBW : premier operande large }
      X := TEl(A, J, ES * 2);
      If Op = 1 Then VSet(T, J, ES * 2, X + Y) Else VSet(T, J, ES * 2, X - Y);
      Continue;
    End;
    Case Op Of
      0 : R := X + Y;                                 { SADDL / UADDL }
      2 : R := X - Y;                                 { SSUBL / USUBL }
      8 : R := TEl(T, J, ES * 2) + X * Y;             { SMLAL / UMLAL }
      10 : R := TEl(T, J, ES * 2) - X * Y;            { SMLSL / UMLSL }
      12 : R := X * Y;                                { SMULL / UMULL }
    Else
      Begin ArmBad; R := 0; End;
    End;
    VSet(T, J, ES * 2, R);
  End;
  VR[Rd] := T;
End;

Procedure ArmSimdPermute;
Var Q : Boolean; Size, Rm, Rn, Rd, Op, ES, NE, J, H : LongInt; A, B, T : TXmm;
Begin
  Q := Bit(30);
  Size := Fld(22, 2); Rm := Fld(16, 5); Op := Fld(12, 3); Rn := Fld(5, 5); Rd := Fld(0, 5);
  ES := 1 Shl Size;
  If Q Then NE := 16 Div ES Else NE := 8 Div ES;
  A := VR[Rn]; B := VR[Rm];
  FillChar(T, SizeOf(T), 0);
  H := NE Div 2;
  For J := 0 To H - 1 Do
    Case Op Of
      1, 5 : Begin                                    { UZP1 / UZP2 }
               VSet(T, J, ES, TEl(A, 2 * J + Ord(Op = 5), ES));
               VSet(T, J + H, ES, TEl(B, 2 * J + Ord(Op = 5), ES));
             End;
      2, 6 : Begin                                    { TRN1 / TRN2 }
               VSet(T, 2 * J, ES, TEl(A, 2 * J + Ord(Op = 6), ES));
               VSet(T, 2 * J + 1, ES, TEl(B, 2 * J + Ord(Op = 6), ES));
             End;
      3, 7 : Begin                                    { ZIP1 / ZIP2 }
               VSet(T, 2 * J, ES, TEl(A, J + Ord(Op = 7) * H, ES));
               VSet(T, 2 * J + 1, ES, TEl(B, J + Ord(Op = 7) * H, ES));
             End;
    Else
      ArmBad;
    End;
  If Not Q Then T.Q[1] := 0;
  VR[Rd] := T;
End;

Procedure ArmSimdExt;
Var Q : Boolean; Rm, Rn, Rd, Imm4, NB, J, K : LongInt; A, B, T : TXmm;
Begin
  Q := Bit(30); Rm := Fld(16, 5); Imm4 := Fld(11, 4); Rn := Fld(5, 5); Rd := Fld(0, 5);
  If Q Then NB := 16 Else NB := 8;
  A := VR[Rn]; B := VR[Rm];
  FillChar(T, SizeOf(T), 0);
  For J := 0 To NB - 1 Do
  Begin
    K := J + Imm4;
    If K < NB Then T.B[J] := A.B[K] Else T.B[J] := B.B[K - NB];
  End;
  VR[Rd] := T;
End;

Procedure ArmSimdTbl;
Var Q : Boolean; Rm, Rn, Rd, Len, NB, J, K : LongInt; T, Ix : TXmm; Tbx : Boolean;
Begin
  Q := Bit(30); Rm := Fld(16, 5); Len := Fld(13, 2) + 1; Tbx := Bit(12); Rn := Fld(5, 5); Rd := Fld(0, 5);
  If Q Then NB := 16 Else NB := 8;
  Ix := VR[Rm];
  If Tbx Then T := VR[Rd] Else FillChar(T, SizeOf(T), 0);
  For J := 0 To NB - 1 Do
  Begin
    K := Ix.B[J];
    If K < 16 * Len Then T.B[J] := VR[(Rn + K Div 16) And 31].B[K Mod 16];
  End;
  If Not Q Then T.Q[1] := 0;
  VR[Rd] := T;
End;

{ SHA3 (ARMv8.2, Apple M1) : EOR3, BCAX, RAX1, XAR }
Procedure ArmSha3;
Var Rd, Rn, Rm, Ra, K : LongInt; R : TXmm; Sh : LongInt;
Begin
  Rd := Fld(0, 5); Rn := Fld(5, 5); Rm := Fld(16, 5); Ra := Fld(10, 5);
  Case Fld(21, 3) Of
    0 : For K := 0 To 1 Do R.Q[K] := VR[Rn].Q[K] Xor VR[Rm].Q[K] Xor VR[Ra].Q[K];          { EOR3 }
    1 : For K := 0 To 1 Do R.Q[K] := VR[Rn].Q[K] Xor (VR[Rm].Q[K] And Not VR[Ra].Q[K]);   { BCAX }
    3 : If Fld(10, 6) = $23 Then                                                          { RAX1 }
          For K := 0 To 1 Do R.Q[K] := VR[Rn].Q[K] Xor ((VR[Rm].Q[K] Shl 1) Or (VR[Rm].Q[K] Shr 63))
        Else ArmBad;
    4 : Begin                                                                              { XAR }
          Sh := Fld(10, 6);
          For K := 0 To 1 Do
          Begin
            R.Q[K] := VR[Rn].Q[K] Xor VR[Rm].Q[K];
            If Sh <> 0 Then R.Q[K] := (R.Q[K] Shr Sh) Or (R.Q[K] Shl (64 - Sh));
          End;
        End;
  Else
    ArmBad;
  End;
  VR[Rd] := R;
End;

Procedure ArmSimd;
Begin
  If Fld(24, 8) = $CE Then
  Begin
    ArmSha3;
    Exit;
  End;
  If Bit(28) And Not Bit(30) Then
  Begin
    ArmFPScalar;
    Exit;
  End;
  If Bit(31) Then ArmBad;
  If Not Bit(28) Then
  Begin
    { vecteurs }
    If (Fld(24, 5) = $0E) And Bit(21) And Bit(10) Then ArmSimd3Same(False)
    Else If (Fld(24, 5) = $0E) And (Fld(17, 5) = $10) And (Fld(10, 2) = 2) Then ArmSimd2Misc(False)
    Else If (Fld(24, 5) = $0E) And (Fld(17, 5) = $18) And (Fld(10, 2) = 2) Then ArmSimdAcross
    Else If (Fld(24, 5) = $0E) And Bit(21) And (Fld(10, 2) = 0) Then ArmSimd3Diff
    Else If (Fld(21, 8) = $70) And Not Bit(15) And Bit(10) Then ArmSimdCopy(False)
    Else If (Fld(19, 10) = $1E0) And Bit(10) Then ArmSimdModImm
    Else If (Fld(23, 6) = $1E) And Bit(10) Then ArmSimdShiftImm(False)
    Else If (Fld(24, 6) = $0E) And Not Bit(21) And Not Bit(15) And (Fld(10, 2) = 2) Then ArmSimdPermute
    Else If (Fld(21, 9) = $170) And Not Bit(15) And Not Bit(10) Then ArmSimdExt
    Else If (Fld(21, 9) = $070) And Not Bit(15) And (Fld(10, 2) = 0) Then ArmSimdTbl
    Else ArmBad;
  End
  Else
  Begin
    { scalaires SIMD (01 U 11110...) }
    If (Fld(24, 5) = $1E) And Bit(21) And Bit(10) Then ArmSimd3Same(True)
    Else If (Fld(24, 5) = $1E) And (Fld(17, 5) = $10) And (Fld(10, 2) = 2) Then ArmSimd2Misc(True)
    Else If (Fld(21, 8) = $F0) And Not Bit(15) And Bit(10) Then ArmSimdCopy(True)
    Else If (Fld(23, 6) = $3E) And Bit(10) Then ArmSimdShiftImm(True)
    Else If (Fld(24, 5) = $1E) And (Fld(17, 5) = $18) And (Fld(10, 2) = 2) Then
    Begin
      { ADDP (scalaire) / FADDP (scalaire) / FMAXP... }
      If (Fld(12, 5) = $1B) And Not Bit(29) Then
      Begin
        VR[Fld(0, 5)].Q[0] := VR[Fld(5, 5)].Q[0] + VR[Fld(5, 5)].Q[1];
        VR[Fld(0, 5)].Q[1] := 0;
      End
      Else If (Fld(12, 5) = $0D) And Bit(29) Then
      Begin
        If Bit(22) Then FPut(Fld(0, 5), 1, VR[Fld(5, 5)].F[0] + VR[Fld(5, 5)].F[1])
        Else FPut(Fld(0, 5), 0, VR[Fld(5, 5)].S[0] + VR[Fld(5, 5)].S[1]);
      End
      Else ArmBad;
    End
    Else ArmBad;
  End;
End;

{ ---------------------------------------------------------------- }
{ Boucle d'execution                                                 }
{ ---------------------------------------------------------------- }
Procedure ArmRun;
Var Slot : LongInt; Op0 : LongInt;
Begin
  While True Do
  Begin
    If APC >= LIB_BASE Then
    Begin
      { case de la libSystem integree }
      If (APC And 7) <> 0 Then Fault(APC, 'saut au milieu d''une case de la biblioth'#138'que');
      Slot := LongInt((APC - LIB_BASE) Shr 3);
      If Slot = LS_CBRET Then Exit;
      NoRet := False;
      Rip := APC;
      If Slot <= NLIBF Then LibCall(Slot)
      Else If Slot - NLIBF <= NUnk Then LibUnknown(Slot - NLIBF)
      Else Fault(APC, 'case de la biblioth'#138'que inconnue');
      If Not NoRet Then APC := LongWord(XR[30]);
      Continue;
    End;
    If (APC And $FFFFF000) <> ACodeVA Then
    Begin
      If (APC And 3) <> 0 Then Fault(APC, 'adresse de code non align'#130'e');
      ACodeHP := HA(APC And $FFFFF000);
      ACodeVA := APC And $FFFFF000;
    End;
    AInsn := PD(ACodeHP + (APC And $FFF))^;
    ANext := APC + 4;
    Rip := APC;
    If StepOn Then
    Begin
      ErrLn(HexN(APC, 8) + ' ' + HexN(AInsn, 8) + ' x0=' + HexN(XR[0], 16) + ' x1=' + HexN(XR[1], 16) + ' sp=' + HexN(XR[31], 8) + ' lr=' + HexN(XR[30], 8));
      Dec(StepMax);
      If StepMax <= 0 Then StepOn := False;
    End;
    Op0 := LongInt((AInsn Shr 25) And 15);
    Case Op0 Of
      8, 9 : ArmDPImm;
      10, 11 : ArmBranch;
      4, 6, 12, 14 : ArmLdSt;
      5, 13 : ArmDPReg;
      7, 15 : ArmSimd;
    Else
      Begin
        Rip := APC;
        If AInsn = 0 Then Fault(APC, 'instruction nulle (udf #0)');
        ArmBad;
      End;
    End;
    APC := ANext;
    Inc(ArmCnt);
    If ArmCnt >= 262144 Then
    Begin
      ICount := ICount + ArmCnt;
      ArmCnt := 0;
      {$IFNDEF HOSTFPC}
      KrnTaskCtl(0, 0, 0, 0);
      {$ENDIF}
    End;
  End;
End;

{ ==================================================================== }
{ Chargeur Mach-O                                                       }
{ ==================================================================== }

Const
  MAXSEG = 32;
  MAXINIT = 4;
  LCMAX = 131072;
  CPU_X86_64 = $01000007;
  CPU_ARM64 = $0100000C;
  CPU_I386 = 7;
  CPU_PPC = 18;
  CPU_PPC64 = $01000012;
  CPU_ARM = 12;
  MH_PIE = $00200000;

Var
  LcBuf : Array[0..LCMAX - 1] Of Byte;
  HdBuf : Array[0..4095] Of Byte;
  FatBase : Int64;
  MhCpu, MhSub, MhType, MhNCmds, MhSizeCmds : LongInt;
  MhFlags : LongWord;
  NSeg : LongInt;
  SegName : Array[0..MAXSEG - 1] Of String[16];
  SegVA, SegVS, SegFO, SegFS : Array[0..MAXSEG - 1] Of Int64;
  SegProt : Array[0..MAXSEG - 1] Of LongInt;
  HasMain, HasThread, HasDyldInfo, HasChained : Boolean;
  EntryOff, ThreadRip, StackSz : Int64;
  DiRebOff, DiRebSz, DiBindOff, DiBindSz, DiWeakOff, DiWeakSz, DiLazyOff, DiLazySz : Int64;
  CfOff, CfSz : Int64;
  Slide : Int64;
  NDylib : LongInt;
  Dylib : Array[0..15] Of String[79];
  Dylinker : String[79];
  { initialisateurs : (adresse, taille, genre 9 pointeurs / 16h decalages) }
  NInit : LongInt;
  InitA, InitN : Array[0..MAXINIT * 4 - 1] Of Int64;
  InitK : Array[0..MAXINIT * 4 - 1] Of Byte;
  NTerm : LongInt;
  TermA, TermN : Array[0..MAXINIT - 1] Of Int64;
  TlvLo : Int64;
  NFix, NRebase : LongInt;
  { /INFO : symboles importes }
  InfoNames : Array[0..511] Of String[63];
  NInfoNames : LongInt;
  GArgs : Array[0..63] Of String;
  NArgs : LongInt;
  MacExe : String;
  ForceArch : LongInt;       { /ARCH: 0 au choix, 1 x86_64, 2 arm64 }

Procedure Log(S : String);
{$IFNDEF HOSTFPC}
Var K, Ch : LongInt;
{$ENDIF}
Begin
  {$IFDEF HOSTFPC}
  S := S + #10;
  {$ELSE}
  S := S + #13#10;
  If TestMode And Not ConOut Then
    For K := 1 To Length(S) Do
    Begin
      Ch := Ord(S[K]);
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
        mov eax,Ch
        out dx,al
      end;
    End;
  {$ENDIF}
  HWrite(HStdOut, TAdr(@S[1]), Length(S));
End;

Function U16(Var B : Array Of Byte; O : LongInt) : LongInt;
Begin
  U16 := B[O] Or (B[O + 1] Shl 8);
End;

Function U32(Var B : Array Of Byte; O : LongInt) : LongWord;
Begin
  U32 := LongWord(B[O]) Or (LongWord(B[O + 1]) Shl 8) Or (LongWord(B[O + 2]) Shl 16) Or (LongWord(B[O + 3]) Shl 24);
End;

Function U64(Var B : Array Of Byte; O : LongInt) : Int64;
Begin
  U64 := Int64(U32(B, O)) Or (Int64(U32(B, O + 4)) Shl 32);
End;

Function BE32(Var B : Array Of Byte; O : LongInt) : LongWord;
Begin
  BE32 := (LongWord(B[O]) Shl 24) Or (LongWord(B[O + 1]) Shl 16) Or (LongWord(B[O + 2]) Shl 8) Or LongWord(B[O + 3]);
End;

Function BE64(Var B : Array Of Byte; O : LongInt) : Int64;
Begin
  BE64 := (Int64(BE32(B, O)) Shl 32) Or Int64(BE32(B, O + 4));
End;

Function CStr(Var B : Array Of Byte; O, Max : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (O < Max) And (B[O] <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(B[O]); Inc(O);
  End;
  CStr := S;
End;

{ lire N octets a la position Ofs du fichier H dans la memoire de
  l'invite a l'adresse A }
Function LoadBytes(H : LongInt; Ofs : Int64; A : LongWord; N : Int64) : Boolean;
Var K, R : LongInt;
Begin
  LoadBytes := False;
  If HSeek(H, Ofs, 0) < 0 Then Exit;
  While N > 0 Do
  Begin
    K := 4096 - LongInt(A And 4095);
    If K > N Then K := LongInt(N);
    R := HRead(H, MapPage(A) + (A And 4095), K);
    If R <> K Then Exit;
    A := A + LongWord(K); N := N - K;
  End;
  LoadBytes := True;
End;

Procedure Refuse(Msg : String; Code : LongInt);
Begin
  ErrLn('MACHORUN : ' + Msg);
  HExit(Code);
End;

Function CpuName(Cpu, Sub : LongInt) : String;
Begin
  Case Cpu Of
    CPU_X86_64 : If (Sub And $FF) = 8 Then CpuName := 'x86_64h (Haswell)' Else CpuName := 'x86_64 (Intel 64 bits)';
    CPU_ARM64 : If (Sub And $FF) = 2 Then CpuName := 'arm64e (Apple Silicon)' Else CpuName := 'arm64 (Apple Silicon)';
    CPU_I386 : CpuName := 'i386 (Intel 32 bits)';
    CPU_PPC : CpuName := 'ppc (PowerPC 32 bits)';
    CPU_PPC64 : CpuName := 'ppc64 (PowerPC 64 bits)';
    CPU_ARM : CpuName := 'arm (32 bits)';
  Else
    CpuName := HexN(Cpu, 8) + 'h';
  End;
End;

Function TypeName(T : LongInt) : String;
Begin
  Case T Of
    1 : TypeName := 'objet (.o)';
    2 : TypeName := 'ex'#130'cutable (MH_EXECUTE)';
    3 : TypeName := 'biblioth'#138'que fixe';
    4 : TypeName := 'image m'#130'moire (core)';
    5 : TypeName := 'pr'#130'charg'#130;
    6 : TypeName := 'biblioth'#138'que dynamique (.dylib)';
    7 : TypeName := 'dyld';
    8 : TypeName := 'module (bundle)';
    9 : TypeName := 'biblioth'#138'que d''amorce (stub)';
    10 : TypeName := 'symboles de mise au point (dSYM)';
    11 : TypeName := 'extension du noyau (kext)';
  Else
    TypeName := IStr(T);
  End;
End;

{ choix de la tranche x86-64 d'un fichier universel (fat) ; FatBase et
  HdBuf sont mis a jour. Rend False (message deja ecrit) si aucune }
Function PickSlice(H : LongInt; Path : String; Quiet : Boolean) : Boolean;
Var NFat, K, Cpu, Sub, Sz, Pick : LongInt; Is64Fat : Boolean; Off : Int64; S : String; HasArm : Boolean;
Begin
  PickSlice := False;
  Is64Fat := HdBuf[3] = $BF;
  NFat := LongInt(BE32(HdBuf, 4));
  Pick := -1; HasArm := False; S := '';
  If Is64Fat Then Sz := 32 Else Sz := 20;
  If (NFat < 1) Or (NFat >= 20) Or (8 + NFat * Sz > 4096) Then
    Refuse(Path + ' n''est pas un programme macOS (CAFEBABEh : classe Java ?).', 126);
  For K := 0 To NFat - 1 Do
  Begin
    Cpu := LongInt(BE32(HdBuf, 8 + K * Sz));
    Sub := LongInt(BE32(HdBuf, 12 + K * Sz));
    If S <> '' Then S := S + ', ';
    S := S + CpuName(Cpu, Sub);
    If Cpu = CPU_ARM64 Then HasArm := True;
    If (Cpu = CPU_X86_64) And (ForceArch <> 2) And ((Pick < 0) Or ((Sub And $FF) <> 8)) Then Pick := K;
  End;
  { tranche arm64 : si elle est demandee (/ARCH:ARM64) ou s'il n'y a pas
    de tranche x86_64 ; arm64e seulement a defaut d'arm64 }
  If (ForceArch = 2) Or ((Pick < 0) And (ForceArch = 0)) Then
  Begin
    For K := NFat - 1 DownTo 0 Do
    Begin
      Cpu := LongInt(BE32(HdBuf, 8 + K * Sz));
      Sub := LongInt(BE32(HdBuf, 12 + K * Sz));
      If (Cpu = CPU_ARM64) And ((Pick < 0) Or ((Sub And $FF) <> 2)) Then
      Begin
        If (Pick < 0) Or (LongInt(BE32(HdBuf, 8 + Pick * Sz)) <> CPU_ARM64) Or ((Sub And $FF) <> 2) Then Pick := K;
      End;
    End;
    If (Pick >= 0) And (LongInt(BE32(HdBuf, 8 + Pick * Sz)) <> CPU_ARM64) Then Pick := -1;
  End;
  If Not Quiet Then Log('Universel    : ' + IStr(NFat) + ' tranche(s) : ' + S);
  If Pick < 0 Then
  Begin
    If Quiet Then
    Begin
      If ForceArch = 1 Then S := 'x86_64 demand'#130'e, tranches : ' + S
      Else If ForceArch = 2 Then S := 'arm64 demand'#130'e, tranches : ' + S;
      Refuse(Path + ' : programme macOS universel sans tranche x86_64 ni arm64 utilisable (' + S + ').', 126);
    End;
    Exit;
  End;
  If Is64Fat Then Off := BE64(HdBuf, 16 + Pick * Sz) Else Off := BE32(HdBuf, 16 + Pick * Sz);
  FatBase := Off;
  FillChar(HdBuf, SizeOf(HdBuf), 0);
  HSeek(H, Off, 0);
  HRead(H, TAdr(@HdBuf), 4096);
  PickSlice := True;
End;

{ lire l'en-tete et les commandes de chargement (fat accepte) }
Procedure ReadHeader(H : LongInt; Path : String; Quiet : Boolean);
Var N : LongInt;
Begin
  FatBase := 0;
  FillChar(HdBuf, SizeOf(HdBuf), 0);
  N := HRead(H, TAdr(@HdBuf), 4096);
  If (N >= 8) And (HdBuf[0] = $CA) And (HdBuf[1] = $FE) And (HdBuf[2] = $BA) And ((HdBuf[3] = $BE) Or (HdBuf[3] = $BF)) Then
  Begin
    If Not PickSlice(H, Path, Quiet) Then Exit;
  End
  Else If N < 32 Then Refuse(Path + ' n''est pas un programme macOS (format Mach-O).', 126);
  If (HdBuf[0] = $CE) And (HdBuf[1] = $FA) And (HdBuf[2] = $ED) And (HdBuf[3] = $FE) Then
    Refuse(Path + ' : programme macOS 32 bits (Mach-O ' + CpuName(LongInt(U32(HdBuf, 4)), 0) + ') : non pris en charge (macOS ne les ex'#130'cute plus depuis 10.15).', 126);
  If (HdBuf[0] = $FE) And (HdBuf[1] = $ED) And (HdBuf[2] = $FA) Then
    Refuse(Path + ' : Mach-O gros-boutiste (PowerPC) : non pris en charge.', 126);
  If Not ((HdBuf[0] = $CF) And (HdBuf[1] = $FA) And (HdBuf[2] = $ED) And (HdBuf[3] = $FE)) Then
    Refuse(Path + ' n''est pas un programme macOS (format Mach-O).', 126);
  MhCpu := LongInt(U32(HdBuf, 4));
  MhSub := LongInt(U32(HdBuf, 8));
  MhType := LongInt(U32(HdBuf, 12));
  MhNCmds := LongInt(U32(HdBuf, 16));
  MhSizeCmds := LongInt(U32(HdBuf, 20));
  MhFlags := U32(HdBuf, 24);
  If (MhSizeCmds < 0) Or (MhSizeCmds > LCMAX) Then Refuse(Path + ' : commandes de chargement Mach-O trop grandes.', 126);
  FillChar(LcBuf, SizeOf(LcBuf), 0);
  HSeek(H, FatBase + 32, 0);
  If HRead(H, TAdr(@LcBuf), MhSizeCmds) <> MhSizeCmds Then Refuse(Path + ' : fichier Mach-O tronqu'#130'.', 126);
End;

{ parcourir les commandes de chargement }
Procedure ParseCmds(Path : String);
Var K, J, P, Cmd, Sz, NSect, SP, Ty : LongInt; A, L : Int64;
Begin
  NSeg := 0; HasMain := False; HasThread := False; HasDyldInfo := False; HasChained := False;
  NDylib := 0; Dylinker := ''; NInit := 0; NTerm := 0; TlvLo := -1; StackSz := 0;
  P := 0;
  For K := 0 To MhNCmds - 1 Do
  Begin
    If P + 8 > MhSizeCmds Then Refuse(Path + ' : commande de chargement Mach-O invalide.', 126);
    Cmd := LongInt(U32(LcBuf, P));
    Sz := LongInt(U32(LcBuf, P + 4));
    If (Sz < 8) Or (P + Sz > MhSizeCmds) Then Refuse(Path + ' : commande de chargement Mach-O invalide.', 126);
    Case LongWord(Cmd) Of
      $19 : If NSeg < MAXSEG Then                                  { LC_SEGMENT_64 }
            Begin
              SegName[NSeg] := CStr(LcBuf, P + 8, P + 24);
              SegVA[NSeg] := U64(LcBuf, P + 24); SegVS[NSeg] := U64(LcBuf, P + 32);
              SegFO[NSeg] := U64(LcBuf, P + 40); SegFS[NSeg] := U64(LcBuf, P + 48);
              SegProt[NSeg] := LongInt(U32(LcBuf, P + 60));
              NSect := LongInt(U32(LcBuf, P + 64));
              For J := 0 To NSect - 1 Do
              Begin
                SP := P + 72 + J * 80;
                If SP + 80 > P + Sz Then Break;
                A := U64(LcBuf, SP + 32); L := U64(LcBuf, SP + 40);
                Ty := LongInt(U32(LcBuf, SP + 64) And $FF);
                If ((Ty = 9) Or (Ty = $16)) And (NInit < MAXINIT * 4) Then
                Begin
                  InitA[NInit] := A; InitN[NInit] := L; InitK[NInit] := Ty; Inc(NInit);
                End;
                If (Ty = 10) And (NTerm < MAXINIT) Then
                Begin
                  TermA[NTerm] := A; TermN[NTerm] := L; Inc(NTerm);
                End;
                If (Ty = $11) Or (Ty = $12) Then
                  If (TlvLo < 0) Or (A < TlvLo) Then TlvLo := A;
              End;
              Inc(NSeg);
            End;
      $80000028 : Begin                                             { LC_MAIN }
                    HasMain := True;
                    EntryOff := U64(LcBuf, P + 8);
                    StackSz := U64(LcBuf, P + 16);
                  End;
      $5 : If (U32(LcBuf, P + 8) = 4) And (MhCpu = CPU_X86_64) Then  { LC_UNIXTHREAD x86_THREAD_STATE64 }
           Begin
             HasThread := True;
             ThreadRip := U64(LcBuf, P + 16 + 16 * 8);
           End
           Else If (U32(LcBuf, P + 8) = 6) And (MhCpu = CPU_ARM64) Then   { ARM_THREAD_STATE64 }
           Begin
             HasThread := True;
             ThreadRip := U64(LcBuf, P + 16 + 32 * 8);
           End
           Else Refuse(Path + ' : LC_UNIXTHREAD pour un autre processeur.', 126);
      $22, $80000022 : Begin                                        { LC_DYLD_INFO(_ONLY) }
                         HasDyldInfo := True;
                         DiRebOff := U32(LcBuf, P + 8); DiRebSz := U32(LcBuf, P + 12);
                         DiBindOff := U32(LcBuf, P + 16); DiBindSz := U32(LcBuf, P + 20);
                         DiWeakOff := U32(LcBuf, P + 24); DiWeakSz := U32(LcBuf, P + 28);
                         DiLazyOff := U32(LcBuf, P + 32); DiLazySz := U32(LcBuf, P + 36);
                       End;
      $80000034 : Begin                                             { LC_DYLD_CHAINED_FIXUPS }
                    HasChained := True;
                    CfOff := U32(LcBuf, P + 8); CfSz := U32(LcBuf, P + 12);
                  End;
      $C, $80000018, $8000001F, $23 :                                { LC_LOAD_DYLIB, WEAK, REEXPORT, LAZY }
        If NDylib <= High(Dylib) Then
        Begin
          Dylib[NDylib] := CStr(LcBuf, P + LongInt(U32(LcBuf, P + 8)), P + Sz);
          Inc(NDylib);
        End;
      $E : Dylinker := CStr(LcBuf, P + LongInt(U32(LcBuf, P + 8)), P + Sz);   { LC_LOAD_DYLINKER }
    End;
    P := P + Sz;
  End;
End;

{ adresse (decalee) d'une position du fichier (donnees de __LINKEDIT) }
Function FileVA(Off : Int64) : LongWord;
Var K : LongInt;
Begin
  FileVA := 0;
  For K := 0 To NSeg - 1 Do
    If (SegFS[K] > 0) And (Off >= SegFO[K]) And (Off < SegFO[K] + SegFS[K]) Then
    Begin
      FileVA := LongWord(SegVA[K] + Slide + (Off - SegFO[K]));
      Exit;
    End;
End;

Function ULeb(Var P : LongWord) : Int64;
Var R : Int64; Sh, B : LongInt;
Begin
  R := 0; Sh := 0;
  Repeat
    B := RdB(P); Inc(P);
    If Sh < 64 Then R := R Or (Int64(B And $7F) Shl Sh);
    Sh := Sh + 7;
  Until (B And $80) = 0;
  ULeb := R;
End;

Function SLeb(Var P : LongWord) : Int64;
Var R : Int64; Sh, B : LongInt;
Begin
  R := 0; Sh := 0;
  Repeat
    B := RdB(P); Inc(P);
    If Sh < 64 Then R := R Or (Int64(B And $7F) Shl Sh);
    Sh := Sh + 7;
  Until (B And $80) = 0;
  If (Sh < 64) And ((B And $40) <> 0) Then R := R Or (Int64(-1) Shl Sh);
  SLeb := R;
End;

Procedure InfoAdd(Name : String; Weak : Boolean);
Var K : LongInt;
Begin
  For K := 0 To NInfoNames - 1 Do
    If InfoNames[K] = Name Then Exit;
  If NInfoNames <= High(InfoNames) Then
  Begin
    InfoNames[NInfoNames] := Name;
    Inc(NInfoNames);
  End;
End;

Function SegOk(Seg : LongInt; Off : Int64) : Boolean;
Begin
  SegOk := (Seg >= 0) And (Seg < NSeg) And (Off >= 0) And (Off + 8 <= SegVS[Seg]);
End;

Procedure DoBind(Seg : LongInt; Off : Int64; Name : String; Weak : Boolean; Addend : Int64; Ty : LongInt);
Var A : LongWord;
Begin
  If InfoOnly Then
  Begin
    InfoAdd(Name, Weak);
    Exit;
  End;
  If Not SegOk(Seg, Off) Then Refuse('liaison hors des segments (' + Name + ').', 126);
  A := LongWord(SegVA[Seg] + Slide + Off);
  If Ty = 1 Then WrQ(A, LookupSym(Name, Weak) + Addend);
  Inc(NFix);
End;

Procedure DoRebase(Seg : LongInt; Off : Int64; Ty : LongInt);
Var A : LongWord;
Begin
  If InfoOnly Then Begin Inc(NRebase); Exit; End;
  If Not SegOk(Seg, Off) Then Refuse('relogement hors des segments.', 126);
  A := LongWord(SegVA[Seg] + Slide + Off);
  If (Ty = 1) And (Slide <> 0) Then WrQ(A, RdQ(A) + Slide);
  Inc(NRebase);
End;

{ relogements de LC_DYLD_INFO (codes REBASE_OPCODE_*) }
Procedure RunRebase(Off, Sz : Int64);
Var P, E : LongWord; Op, Imm, Seg, Ty : LongInt; A, Cnt, Skip, K : Int64;
Begin
  If Sz <= 0 Then Exit;
  P := FileVA(Off); E := P + LongWord(Sz);
  Seg := 0; A := 0; Ty := 1;
  While P < E Do
  Begin
    Op := RdB(P) And $F0; Imm := RdB(P) And $0F; Inc(P);
    Case Op Of
      $00 : Exit;
      $10 : Ty := Imm;
      $20 : Begin Seg := Imm; A := ULeb(P); End;
      $30 : A := A + ULeb(P);
      $40 : A := A + Imm * 8;
      $50 : For K := 1 To Imm Do Begin DoRebase(Seg, A, Ty); A := A + 8; End;
      $60 : Begin Cnt := ULeb(P); For K := 1 To Cnt Do Begin DoRebase(Seg, A, Ty); A := A + 8; End; End;
      $70 : Begin DoRebase(Seg, A, Ty); A := A + ULeb(P) + 8; End;
      $80 : Begin
              Cnt := ULeb(P); Skip := ULeb(P);
              For K := 1 To Cnt Do Begin DoRebase(Seg, A, Ty); A := A + Skip + 8; End;
            End;
    Else
      Refuse('code de relogement Mach-O inconnu (' + HexN(Op, 2) + 'h).', 126);
    End;
  End;
End;

{ liaisons de LC_DYLD_INFO (codes BIND_OPCODE_*) ; Lazy : la table de
  liaison paresseuse (traitee d'un coup, au chargement) }
Procedure RunBind(Off, Sz : Int64; Lazy : Boolean);
Var P, E : LongWord; Op, Imm, Seg, Ty, Fl : LongInt; A, Cnt, Skip, K, Add : Int64; Name : String;
Begin
  If Sz <= 0 Then Exit;
  P := FileVA(Off); E := P + LongWord(Sz);
  Seg := 0; A := 0; Ty := 1; Fl := 0; Add := 0; Name := '';
  While P < E Do
  Begin
    Op := RdB(P) And $F0; Imm := RdB(P) And $0F; Inc(P);
    Case Op Of
      $00 : If Not Lazy Then Exit;
      $10, $30 : ;
      $20 : ULeb(P);
      $40 : Begin
              Fl := Imm; Name := '';
              While RdB(P) <> 0 Do
              Begin
                If Length(Name) < 255 Then Name := Name + Chr(RdB(P));
                Inc(P);
              End;
              Inc(P);
            End;
      $50 : Ty := Imm;
      $60 : Add := SLeb(P);
      $70 : Begin Seg := Imm; A := ULeb(P); End;
      $80 : A := A + ULeb(P);
      $90 : Begin DoBind(Seg, A, Name, (Fl And 1) <> 0, Add, Ty); A := A + 8; End;
      $A0 : Begin DoBind(Seg, A, Name, (Fl And 1) <> 0, Add, Ty); A := A + ULeb(P) + 8; End;
      $B0 : Begin DoBind(Seg, A, Name, (Fl And 1) <> 0, Add, Ty); A := A + Imm * 8 + 8; End;
      $C0 : Begin
              Cnt := ULeb(P); Skip := ULeb(P);
              For K := 1 To Cnt Do Begin DoBind(Seg, A, Name, (Fl And 1) <> 0, Add, Ty); A := A + Skip + 8; End;
            End;
    Else
      Refuse('code de liaison Mach-O non pris en charge (' + HexN(Op, 2) + 'h).', 126);
    End;
  End;
End;

{ LC_DYLD_CHAINED_FIXUPS : chaines de pointeurs dans les pages des
  segments (DYLD_CHAINED_PTR_64 et DYLD_CHAINED_PTR_64_OFFSET) }
Procedure RunChained;
Var H, SI, SS, A, PA, ImpA, SymA : LongWord; ImpCnt, ImpFmt, SegCnt, K, J, Pg, PgCnt, PgSz, Fmt, Ord_ : LongInt;
    SegOff, V, Next, Tgt, Add : Int64; Name : String; Weak : Boolean; NOff : LongWord; Q : LongWord;
Begin
  If CfSz <= 0 Then Exit;
  H := FileVA(CfOff);
  If H = 0 Then Refuse('LC_DYLD_CHAINED_FIXUPS hors des segments.', 126);
  If RdD(H) <> 0 Then Refuse('version de LC_DYLD_CHAINED_FIXUPS inconnue.', 126);
  SI := H + RdD(H + 4);
  ImpA := H + RdD(H + 8);
  SymA := H + RdD(H + 12);
  ImpCnt := LongInt(RdD(H + 16));
  ImpFmt := LongInt(RdD(H + 20));
  If RdD(H + 24) <> 0 Then Refuse('symboles compress'#130's dans LC_DYLD_CHAINED_FIXUPS : non pris en charge.', 126);
  If InfoOnly Then
  Begin
    For K := 0 To ImpCnt - 1 Do
    Begin
      Case ImpFmt Of
        1 : NOff := RdD(ImpA + LongWord(K * 4)) Shr 9;
        2 : NOff := RdD(ImpA + LongWord(K * 8)) Shr 9;
      Else
        NOff := RdD(ImpA + LongWord(K * 16) + 4);
      End;
      InfoAdd(GStr(SymA + NOff), False);
    End;
  End;
  SegCnt := LongInt(RdD(SI));
  For K := 0 To SegCnt - 1 Do
  Begin
    If RdD(SI + 4 + LongWord(K * 4)) = 0 Then Continue;
    SS := SI + RdD(SI + 4 + LongWord(K * 4));
    PgSz := RdW(SS + 4);
    Fmt := RdW(SS + 6);
    SegOff := RdQ(SS + 8);
    PgCnt := RdW(SS + 20);
    If (Fmt = 1) Or (Fmt = 9) Or (Fmt = 12) Then
      Refuse('pointeurs cha'#148'n'#130's arm64e (authentification des pointeurs) : non pris en charge, il faut une version arm64 ou x86_64.', 126);
    If (Fmt <> 2) And (Fmt <> 6) Then
      Refuse('format de pointeurs cha'#148'n'#130's ' + IStr(Fmt) + ' non pris en charge (seulement DYLD_CHAINED_PTR_64 et _64_OFFSET).', 126);
    For Pg := 0 To PgCnt - 1 Do
    Begin
      J := RdW(SS + 22 + LongWord(Pg * 2));
      If J = $FFFF Then Continue;
      If (J And $8000) <> 0 Then Refuse('cha'#148'nes multiples par page : non prises en charge.', 126);
      PA := LongWord(ImgBase + SegOff + Int64(Pg) * PgSz + J);
      Repeat
        V := RdQ(PA);
        Next := (V Shr 51) And $FFF;
        If InfoOnly Then
        Begin
          If V < 0 Then Inc(NFix) Else Inc(NRebase);
        End
        Else If V < 0 Then
        Begin
          { liaison : numero d'importation (24 bits), ajout (8 bits) }
          Ord_ := LongInt(V And $FFFFFF);
          Add := (V Shr 24) And $FF;
          If Ord_ >= ImpCnt Then Refuse('num'#130'ro d''importation invalide dans les pointeurs cha'#148'n'#130's.', 126);
          Case ImpFmt Of
            1 : Begin Q := RdD(ImpA + LongWord(Ord_ * 4)); NOff := Q Shr 9; End;
            2 : Begin
                  Q := RdD(ImpA + LongWord(Ord_ * 8)); NOff := Q Shr 9;
                  Add := Add + LongInt(RdD(ImpA + LongWord(Ord_ * 8) + 4));
                End;
          Else
            Q := RdD(ImpA + LongWord(Ord_ * 16)); NOff := RdD(ImpA + LongWord(Ord_ * 16) + 4);
            Add := Add + RdQ(ImpA + LongWord(Ord_ * 16) + 8);
            Q := (Q Shr 16) Shl 8;
          End;
          Weak := (Q And $100) <> 0;
          Name := GStr(SymA + NOff);
          WrQ(PA, LookupSym(Name, Weak) + Add);
          Inc(NFix);
        End
        Else
        Begin
          Tgt := V And $FFFFFFFFF;
          If Fmt = 2 Then WrQ(PA, Tgt + Slide)
          Else WrQ(PA, ImgBase + Tgt);
          Inc(NRebase);
        End;
        PA := PA + LongWord(Next * 4);
      Until Next = 0;
    End;
  End;
End;

{ charger le programme Mach-O Path dans la memoire de l'invite }
Procedure LoadMacho(Path : String; Quiet : Boolean);
Var H, K, Lo, Hi : Int64; Fh : LongInt; IsZero : Boolean;
Begin
  Fh := HOpen(Path, 0, 3);
  If Fh = HOST_BAD Then Refuse(Path + ' : fichier introuvable.', 127);
  ReadHeader(Fh, Path, Quiet);
  IsArm := MhCpu = CPU_ARM64;
  If (ForceArch = 1) And IsArm Then Refuse(Path + ' : programme arm64 (Apple Silicon), /ARCH:X86_64 demand'#130'.', 126);
  If (ForceArch = 2) And (MhCpu = CPU_X86_64) Then Refuse(Path + ' : programme x86_64, /ARCH:ARM64 demand'#130'.', 126);
  If (MhCpu <> CPU_X86_64) And Not IsArm Then
  Begin
    If Not Quiet Then Exit;
    Refuse(Path + ' : programme macOS pour un autre processeur que x86-64 (' + CpuName(MhCpu, MhSub) + ').', 126);
  End;
  If MhType <> 2 Then
  Begin
    If Not Quiet Then Exit;
    Refuse(Path + ' : fichier Mach-O qui n''est pas un ex'#130'cutable (' + TypeName(MhType) + ').', 126);
  End;
  ParseCmds(Path);
  If Not HasMain And Not HasThread Then Refuse(Path + ' : ni LC_MAIN ni LC_UNIXTHREAD (point d''entr'#130'e absent).', 126);
  { placement : tout sous LIBDATA (1 Go) ; un programme PIE place haut
    (macOS : 100000000h) est decale a 400000h }
  Lo := -1; Hi := 0;
  For K := 0 To NSeg - 1 Do
  Begin
    IsZero := (SegProt[K] = 0) And (SegFS[K] = 0);
    If IsZero Or (SegVS[K] = 0) Then Continue;
    If (Lo < 0) Or (SegVA[K] < Lo) Then Lo := SegVA[K];
    If SegVA[K] + SegVS[K] > Hi Then Hi := SegVA[K] + SegVS[K];
  End;
  If Lo < 0 Then Refuse(Path + ' : aucun segment a charger.', 126);
  Slide := 0;
  If (Lo < $1000) Or (Hi > LIBDATA) Then
  Begin
    If (MhFlags And MH_PIE) = 0 Then
      Refuse(Path + ' : programme non relogeable (sans MH_PIE) plac'#130' en ' + HexN(Lo, 9) + 'h, au-del'#133' de 1 Go : non pris en charge.', 126);
    If Hi - Lo > LIBDATA - $00400000 Then Refuse(Path + ' : programme trop grand (plus de 1 Go).', 126);
    Slide := $00400000 - Lo;
  End;
  ImgBase := 0;
  For K := 0 To NSeg - 1 Do
  Begin
    IsZero := (SegProt[K] = 0) And (SegFS[K] = 0);
    If IsZero Or (SegVS[K] = 0) Then Continue;
    AddRegion(LongWord(SegVA[K] + Slide), LongWord(SegVA[K] + Slide + SegVS[K]));
    H := SegFS[K];
    If H > SegVS[K] Then H := SegVS[K];
    If H > 0 Then
      If Not LoadBytes(Fh, FatBase + SegFO[K], LongWord(SegVA[K] + Slide), H) Then
        Refuse(Path + ' : lecture du fichier impossible (segment ' + SegName[K] + ').', 126);
    If (SegFO[K] = 0) And (SegFS[K] > 0) Then ImgBase := LongWord(SegVA[K] + Slide);
  End;
  HClose(Fh);
  If TlvLo >= 0 Then TlvStart := LongWord(TlvLo + Slide);
  { relogements et liaisons }
  NFix := 0; NRebase := 0; NInfoNames := 0;
  If HasDyldInfo Then
  Begin
    RunRebase(DiRebOff, DiRebSz);
    RunBind(DiBindOff, DiBindSz, False);
    RunBind(DiLazyOff, DiLazySz, True);
  End;
  If HasChained Then RunChained;
End;

{ pile initiale : chaines, puis argv, envp et apple (tableaux termines
  par NULL) ; LC_UNIXTHREAD : argc au sommet de la pile, comme XNU }
Procedure SetupStack;
Var Sp, PExe : LongWord; ArgP : Array[0..63] Of LongWord;
    EnvS : Array[0..63] Of String; EnvA : Array[0..63] Of LongWord;
    NEnv, K, Words : LongInt; P : TAdr; S : String; HasHome : Boolean;
    PArgv, PEnv, PApple : LongWord;
    {$IFDEF HOSTFPC} Pe : PPChar; {$ENDIF}

  Function PushS(S : String) : LongWord;
  Begin
    Sp := Sp - LongWord(Length(S) + 1);
    PutGStr(Sp, S);
    PushS := Sp;
  End;

  Procedure PutW(V : Int64);
  Begin
    WrQ(Sp, V); Sp := Sp + 8;
  End;

Begin
  AddRegion(STACK_TOP - STACK_SIZE, STACK_TOP);
  Sp := STACK_TOP - 16;
  NEnv := 0; HasHome := False;
  {$IFDEF HOSTFPC}
  Pe := System.envp;
  While (Pe <> Nil) And (Pe^ <> Nil) And (NEnv < 60) Do
  Begin
    EnvS[NEnv] := StrPas(Pe^);
    Inc(NEnv);
    Inc(Pe);
  End;
  {$ELSE}
  P := KGetEnvironmentStrings;
  If P <> 0 Then
    While (PB(P)^ <> 0) And (NEnv < 60) Do
    Begin
      S := '';
      While PB(P)^ <> 0 Do
      Begin
        If Length(S) < 255 Then S := S + Chr(PB(P)^);
        P := P + 1;
      End;
      P := P + 1;
      EnvS[NEnv] := S;
      Inc(NEnv);
    End;
  {$ENDIF}
  For K := 0 To NEnv - 1 Do
    If Copy(UpS(EnvS[K]), 1, 5) = 'HOME=' Then HasHome := True;
  If Not HasHome And (NEnv < 63) Then
  Begin
    EnvS[NEnv] := 'HOME=/'; Inc(NEnv);
  End;
  PExe := PushS('executable_path=' + MacExe);
  For K := NEnv - 1 DownTo 0 Do EnvA[K] := PushS(EnvS[K]);
  For K := NArgs - 1 DownTo 0 Do ArgP[K] := PushS(GArgs[K]);
  Words := 1 + NArgs + 1 + NEnv + 1 + 2 + 1;
  Sp := (Sp - LongWord(Words * 8) - 64) And $FFFFFFF0;
  C.Q[4] := Sp;
  PutW(NArgs);
  PArgv := Sp;
  For K := 0 To NArgs - 1 Do PutW(ArgP[K]);
  PutW(0);
  PEnv := Sp;
  For K := 0 To NEnv - 1 Do PutW(EnvA[K]);
  PutW(0);
  PApple := Sp;
  PutW(PExe);
  PutW(0);
  GArgc := NArgs; GArgv := PArgv; GEnvp := PEnv; GApple := PApple;
  { environ (copie que setenv modifie) }
  NEnvP := 0;
  For K := 0 To NEnv - 1 Do
  Begin
    EnvP[NEnvP] := EnvA[K];
    Inc(NEnvP);
  End;
  EnvPublish;
  WrQ(DataAdr[D_NXARGC], NArgs);
  WrQ(DataAdr[D_NXARGV], PArgv);
  S := GArgs[0];
  K := Length(S);
  While (K > 0) And (S[K] <> '/') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  WrQ(DataAdr[D___PROGNAME], ArgP[0] + LongWord(K));
  PutGStr(ExePathA, MacExe);
  WrQ(ProgVars, ImgBase);
  WrQ(ProgVars + 8, DataAdr[D_NXARGC]);
  WrQ(ProgVars + 16, DataAdr[D_NXARGV]);
  WrQ(ProgVars + 24, DataAdr[D_ENVIRON]);
  WrQ(ProgVars + 32, DataAdr[D___PROGNAME]);
End;

{ ==================================================================== }
{ Programmes ELF 64 bits aarch64 de Linux et d'Android (demande 262) :  }
{ executables statiques (ET_EXEC ou PIE ET_DYN sans interpreteur, comme }
{ ceux de CPPC /T:ANDROID64) ; un PIE est place a 400000h (relogements  }
{ R_AARCH64_RELATIVE de PT_DYNAMIC appliques). Le processeur arm64 est  }
{ celui des programmes macOS ; les appels systeme sont ceux de Linux    }
{ aarch64 (ArmLinuxSyscall). Pile initiale de Linux : argc, argv[], 0,  }
{ envp[], 0, auxv (AT_PHDR, AT_PHENT, AT_PHNUM, AT_PAGESZ, AT_ENTRY,    }
{ AT_RANDOM...), SP aligne sur 16.                                      }
{ ==================================================================== }

Var
  ElfEntry, ElfPhdr : LongWord;
  ElfPhNum : LongInt;

Function IsElfFile(Path : String) : Boolean;
Var Fh : LongInt;
Begin
  IsElfFile := False;
  Fh := HOpen(Path, 0, 3);
  If Fh = HOST_BAD Then Exit;
  FillChar(HdBuf, 64, 0);
  HRead(Fh, TAdr(@HdBuf[0]), 64);
  HClose(Fh);
  IsElfFile := (HdBuf[0] = $7F) And (HdBuf[1] = Ord('E')) And (HdBuf[2] = Ord('L')) And (HdBuf[3] = Ord('F'));
End;

Procedure LoadElfA64(Path : String);
Var Fh, K, Ty, PhOff, PhEnt, Mach : LongInt; Lo, Hi, VA, FO, FS, MS, DynVA, DynSz, RelaVA, RelaSz, Off, Add : Int64;
    Ph : Array[0..63] Of Record T : LongInt; O, V, F, M : Int64; End;
    J : LongInt; Tag, Val : Int64;
Begin
  Fh := HOpen(Path, 0, 3);
  If Fh = HOST_BAD Then Refuse(Path + ' : fichier introuvable.', 127);
  FillChar(HdBuf, SizeOf(HdBuf), 0);
  HRead(Fh, TAdr(@HdBuf[0]), 4096);
  Mach := U16(HdBuf, 18);
  If (HdBuf[4] <> 2) Or (HdBuf[5] <> 1) Or (Mach <> 183) Then
    Refuse(Path + ' : programme ELF qui n''est pas un ex'#130'cutable aarch64 64 bits (machine ' + IStr(Mach) +
      ') : les programmes Linux x86 passent par ELFRUN.', 126);
  Ty := U16(HdBuf, 16);
  If (Ty <> 2) And (Ty <> 3) Then Refuse(Path + ' : fichier ELF qui n''est pas un ex'#130'cutable (type ' + IStr(Ty) + ').', 126);
  PhOff := LongInt(U64(HdBuf, 32));
  PhEnt := U16(HdBuf, 54);
  ElfPhNum := U16(HdBuf, 56);
  If (PhEnt <> 56) Or (ElfPhNum < 1) Or (ElfPhNum > 64) Or (PhOff + ElfPhNum * 56 > 4096) Then
    Refuse(Path + ' : en-t'#136'tes de programme ELF illisibles.', 126);
  Lo := -1; Hi := 0; DynVA := 0; DynSz := 0; ElfPhdr := 0;
  For K := 0 To ElfPhNum - 1 Do
  Begin
    Ph[K].T := LongInt(U32(HdBuf, PhOff + K * 56));
    Ph[K].O := U64(HdBuf, PhOff + K * 56 + 8);
    Ph[K].V := U64(HdBuf, PhOff + K * 56 + 16);
    Ph[K].F := U64(HdBuf, PhOff + K * 56 + 32);
    Ph[K].M := U64(HdBuf, PhOff + K * 56 + 40);
    If Ph[K].T = 3 Then
      Refuse(Path + ' : programme dynamique (PT_INTERP, ' + CStr(HdBuf, LongInt(Ph[K].O), 4096) +
        ') : seuls les programmes statiques (CPPC /T:ANDROID64...) sont pris en charge.', 126);
    If Ph[K].T = 2 Then Begin DynVA := Ph[K].V; DynSz := Ph[K].M; End;
    If (Ph[K].T = 1) And (Ph[K].M > 0) Then
    Begin
      If (Lo < 0) Or (Ph[K].V < Lo) Then Lo := Ph[K].V;
      If Ph[K].V + Ph[K].M > Hi Then Hi := Ph[K].V + Ph[K].M;
    End;
  End;
  If Lo < 0 Then Refuse(Path + ' : aucun segment a charger.', 126);
  Slide := 0;
  If Ty = 3 Then Slide := $00400000 - (Lo And Not Int64($FFF));
  If (Lo + Slide < $1000) Or (Hi + Slide > LIBDATA) Then
    Refuse(Path + ' : programme plac'#130' en ' + HexN(Lo, 9) + 'h - ' + HexN(Hi, 9) + 'h, hors du premier Go : non pris en charge.', 126);
  For K := 0 To ElfPhNum - 1 Do
    If (Ph[K].T = 1) And (Ph[K].M > 0) Then
    Begin
      VA := Ph[K].V + Slide; FO := Ph[K].O; FS := Ph[K].F; MS := Ph[K].M;
      AddRegion(LongWord(VA), LongWord(VA + MS));
      If FS > MS Then FS := MS;
      If FS > 0 Then
        If Not LoadBytes(Fh, FO, LongWord(VA), FS) Then
          Refuse(Path + ' : lecture du fichier impossible (segment ' + IStr(K) + ').', 126);
      If FO = 0 Then ElfPhdr := LongWord(VA + PhOff);
    End;
  HClose(Fh);
  ImgBase := LongWord(Lo + Slide);
  ElfEntry := LongWord(U64(HdBuf, 24) + Slide);
  { relogements R_AARCH64_RELATIVE (PIE statique de l'editeur de liens) }
  RelaVA := 0; RelaSz := 0;
  If (DynVA <> 0) And (Ty = 3) Then
  Begin
    J := 0;
    Repeat
      Tag := RdQ(LongWord(DynVA + Slide + J * 16));
      Val := RdQ(LongWord(DynVA + Slide + J * 16 + 8));
      If Tag = 7 Then RelaVA := Val Else If Tag = 8 Then RelaSz := Val;
      Inc(J);
    Until (Tag = 0) Or (J * 16 >= DynSz);
    J := 0;
    While (RelaVA <> 0) And (J * 24 < RelaSz) Do
    Begin
      Off := RdQ(LongWord(RelaVA + Slide + J * 24));
      Add := RdQ(LongWord(RelaVA + Slide + J * 24 + 16));
      If (RdQ(LongWord(RelaVA + Slide + J * 24 + 8)) And $FFFFFFFF) = 1027 Then
        WrQ(LongWord(Off + Slide), Add + Slide);
      Inc(J);
    End;
  End;
  { tas de brk apres le programme ; zone de travail des conversions }
  LxBrkBase := (LongWord(Hi + Slide) + $FFFF) And $FFFF0000;
  LxBrkCur := LxBrkBase;
  LxScratch := LongWord(SysMmap(0, 65536, 3, $22, -1, 0));
  IsArm := True;
  LinuxAbi := True;
End;

Procedure SetupStackLx;
Var Sp, PRand, PExe : LongWord; ArgP : Array[0..63] Of LongWord;
    EnvS : Array[0..63] Of String; EnvA : Array[0..63] Of LongWord;
    NEnv, K, Words : LongInt; P : TAdr; S : String; HasHome : Boolean;
    {$IFDEF HOSTFPC} Pe : PPChar; {$ENDIF}

  Function PushS(S : String) : LongWord;
  Begin
    Sp := Sp - LongWord(Length(S) + 1);
    PutGStr(Sp, S);
    PushS := Sp;
  End;

  Procedure PutW(V : Int64);
  Begin
    WrQ(Sp, V); Sp := Sp + 8;
  End;

Begin
  AddRegion(STACK_TOP - STACK_SIZE, STACK_TOP);
  Sp := STACK_TOP - 16;
  NEnv := 0;
  {$IFDEF HOSTFPC}
  Pe := System.envp;
  While (Pe <> Nil) And (Pe^ <> Nil) And (NEnv < 60) Do
  Begin
    EnvS[NEnv] := StrPas(Pe^);
    Inc(NEnv);
    Inc(Pe);
  End;
  {$ELSE}
  P := KGetEnvironmentStrings;
  If P <> 0 Then
    While (PB(P)^ <> 0) And (NEnv < 60) Do
    Begin
      S := '';
      While PB(P)^ <> 0 Do
      Begin
        If Length(S) < 255 Then S := S + Chr(PB(P)^);
        P := P + 1;
      End;
      P := P + 1;
      EnvS[NEnv] := S;
      Inc(NEnv);
    End;
  {$ENDIF}
  HasHome := False;
  For K := 0 To NEnv - 1 Do
    If Copy(UpS(EnvS[K]), 1, 5) = 'HOME=' Then HasHome := True;
  If Not HasHome And (NEnv < 63) Then
  Begin
    EnvS[NEnv] := 'HOME=/'; Inc(NEnv);
  End;
  PExe := PushS(MacExe);
  For K := NEnv - 1 DownTo 0 Do EnvA[K] := PushS(EnvS[K]);
  For K := NArgs - 1 DownTo 0 Do ArgP[K] := PushS(GArgs[K]);
  Sp := (Sp - 16) And $FFFFFFF0;
  PRand := Sp;
  For K := 0 To 15 Do WrB(PRand + LongWord(K), LongInt(Rnd64 Shr 24) And 255);
  Words := 1 + NArgs + 1 + NEnv + 1 + 2 * 14;
  Sp := (Sp - LongWord(Words * 8) - 64) And $FFFFFFF0;
  C.Q[4] := Sp;
  PutW(NArgs);
  For K := 0 To NArgs - 1 Do PutW(ArgP[K]);
  PutW(0);
  For K := 0 To NEnv - 1 Do PutW(EnvA[K]);
  PutW(0);
  PutW(3); PutW(ElfPhdr);                  { AT_PHDR }
  PutW(4); PutW(56);                       { AT_PHENT }
  PutW(5); PutW(ElfPhNum);                 { AT_PHNUM }
  PutW(6); PutW(4096);                     { AT_PAGESZ }
  PutW(7); PutW(0);                        { AT_BASE : sans interpreteur }
  PutW(9); PutW(ElfEntry);                 { AT_ENTRY }
  PutW(11); PutW(2000); PutW(12); PutW(2000);   { AT_UID, AT_EUID }
  PutW(13); PutW(2000); PutW(14); PutW(2000);   { AT_GID, AT_EGID }
  PutW(16); PutW(0);                       { AT_HWCAP }
  PutW(17); PutW(100);                     { AT_CLKTCK }
  PutW(25); PutW(PRand);                   { AT_RANDOM }
  PutW(31); PutW(PExe);                    { AT_EXECFN }
  PutW(0); PutW(0);                        { AT_NULL }
End;

Procedure StartElfA64;
Var K_ : LongInt;
Begin
  CodeVA := 1;
  FOp := FL_NONE; RFl := 0;
  For K_ := 0 To 30 Do XR[K_] := 0;
  XR[31] := C.Q[4];
  APC := ElfEntry;
  ArmRun;
  GuestExit(0);
End;

Procedure InfoElf(Path : String);
Var K, Ty : LongInt;
Begin
  Log('Fichier      : ' + Path);
  InitLib;
  LoadElfA64(Path);
  Ty := U16(HdBuf, 16);
  Log('Format       : ELF 64 bits, petit-boutiste (Linux, Android)');
  Log('Processeur   : arm64 (AArch64, EM_AARCH64)');
  If Ty = 3 Then Log('Type         : ET_DYN (PIE), statique') Else Log('Type         : ET_EXEC, statique');
  Log('Segments     : type       fichier    adresse    fichier    m'#130'moire');
  For K := 0 To ElfPhNum - 1 Do
    Log('               ' + HexN(U32(HdBuf, LongInt(U64(HdBuf, 32)) + K * 56), 8) + '   ' +
      HexN(U64(HdBuf, LongInt(U64(HdBuf, 32)) + K * 56 + 8), 8) + '   ' +
      HexN(U64(HdBuf, LongInt(U64(HdBuf, 32)) + K * 56 + 16), 8) + '   ' +
      HexN(U64(HdBuf, LongInt(U64(HdBuf, 32)) + K * 56 + 32), 8) + '   ' +
      HexN(U64(HdBuf, LongInt(U64(HdBuf, 32)) + K * 56 + 40), 8));
  If Slide <> 0 Then Log('Placement    : PIE d'#130'cal'#130' en ' + HexN(ImgBase, 8) + 'h')
  Else Log('Placement    : image en ' + HexN(ImgBase, 8) + 'h');
  Log('Entr'#130'e       : ' + HexN(ElfEntry, 8) + 'h');
  Log('Appels       : Linux aarch64 (SVC #0, num'#130'ro dans X8)');
End;

{ constructeurs (__mod_init_func, __init_offsets), main, exit }
Procedure StartProgram;
Var K : LongInt; N, J, Fn, R : Int64;
Begin
  CodeVA := 1;
  FOp := FL_NONE; RFl := 0;
  If IsArm Then XR[31] := C.Q[4];
  If HasThread And Not HasMain Then
  Begin
    { programme statique (LC_UNIXTHREAD) : argc au sommet de la pile }
    If IsArm Then
    Begin
      APC := LongWord(ThreadRip + Slide);
      ArmRun;
    End
    Else
    Begin
      Rip := LongWord(ThreadRip + Slide);
      Run;
    End;
    GuestExit(0);
  End;
  { destructeurs (__mod_term_func) : a la sortie, comme atexit }
  For K := 0 To NTerm - 1 Do
  Begin
    J := 0;
    While J + 8 <= TermN[K] Do
    Begin
      If NAtExit < MaxAtExit Then
      Begin
        AtFn[NAtExit] := RdQ(LongWord(TermA[K] + Slide + J)); AtKind[NAtExit] := 0;
        Inc(NAtExit);
      End;
      J := J + 8;
    End;
  End;
  For K := 0 To NInit - 1 Do
  Begin
    J := 0;
    If InitK[K] = 9 Then N := 8 Else N := 4;
    While J + N <= InitN[K] Do
    Begin
      If N = 8 Then Fn := RdQ(LongWord(InitA[K] + Slide + J))
      Else Fn := ImgBase + RdD(LongWord(InitA[K] + Slide + J));
      If Trace Then ErrLn('[MACHORUN : initialisateur ' + HexN(Fn, 8) + ']');
      CallG(Fn, 5, GArgc, GArgv, GEnvp, GApple, ProgVars);
      J := J + N;
    End;
  End;
  R := CallG(ImgBase + EntryOff, 4, GArgc, GArgv, GEnvp, GApple, 0);
  DoExit(LongInt(R));
End;

{ ==================================================================== }
{ Description (/INFO), essais (/TEST), aide, programme principal        }
{ ==================================================================== }

Procedure Help;
Begin
  Log('MACHORUN ' + MACHORUN_VER + ' - couche macOS d''OS2-Zero : ex'#130'cute un programme macOS (Mach-O).');
  Log('');
  Log('MACHORUN programme [arguments...]   ex'#130'cute le programme macOS en mode console');
  Log('MACHORUN /INFO programme            d'#130'crit le fichier Mach-O sans l''ex'#130'cuter');
  Log('MACHORUN /TRACE programme [...]     trace les appels (erreur standard)');
  Log('MACHORUN /TEST                      essais du processeur et de la biblioth'#138'que');
  Log('MACHORUN /ARCH:ARM64 programme      fichier universel : prendre la tranche arm64');
  Log('MACHORUN /ARCH:X86_64 programme     fichier universel : prendre la tranche x86_64');
  Log('');
  Log('Formats : Mach-O 64 bits x86-64 (Intel) et arm64 (Apple Silicon), MH_EXECUTE');
  Log('avec LC_MAIN ou LC_UNIXTHREAD, et fichiers universels (fat ; x86_64 choisi si');
  Log('les deux sont l'#133'). Le code est interpr'#130't'#130' (processeurs x86-64 et AArch64 en');
  Log('Pascal) ; les appels syst'#138'me BSD de XNU (SYSCALL 2000000h+n, SVC #80h avec');
  Log('X16) et les fonctions de libSystem (printf, malloc, fopen...,');
  Log('fournies par MACHORUN lui-m'#136'me) sont traduits vers OS2-Zero.');
  Log('Le chargeur du syst'#138'me lance MACHORUN tout seul pour un fichier Mach-O : il');
  Log('suffit de taper le nom du programme dans CMD, Bash, North Commander ou');
  Log('l''Explorateur OS2-Zero.');
  Log('Aussi : programmes ELF 64 bits aarch64 statiques de Linux et d''Android (CPPC');
  Log('/T:ANDROID64), avec les appels syst'#138'me de Linux aarch64 (SVC #0, X8).');
  Log('Code de sortie : celui du programme ; 126 fichier non ex'#130'cutable, 127 fichier');
  Log('introuvable, 132 instruction inconnue, 134 abort, 139 acc'#138's m'#130'moire.');
End;

Procedure Info(Path : String);
Var Fh, K : LongInt; S : String;
Begin
  Fh := HOpen(Path, 0, 3);
  If Fh = HOST_BAD Then Refuse(Path + ' : fichier introuvable.', 127);
  Log('Fichier      : ' + Path);
  ReadHeader(Fh, Path, False);
  HClose(Fh);
  If FatBase <> 0 Then
  Begin
    If MhCpu = CPU_ARM64 Then Log('Tranche      : arm64 au d'#130'calage ' + HexN(FatBase, 8) + 'h')
    Else Log('Tranche      : x86_64 au d'#130'calage ' + HexN(FatBase, 8) + 'h');
  End;
  Log('Format       : Mach-O 64 bits, petit-boutiste');
  Log('Processeur   : ' + CpuName(MhCpu, MhSub));
  Log('Type         : ' + TypeName(MhType));
  S := '';
  If (MhFlags And 1) <> 0 Then S := S + 'NOUNDEFS ';
  If (MhFlags And 4) <> 0 Then S := S + 'DYLDLINK ';
  If (MhFlags And $80) <> 0 Then S := S + 'TWOLEVEL ';
  If (MhFlags And MH_PIE) <> 0 Then S := S + 'PIE ';
  Log('Drapeaux     : ' + HexN(MhFlags, 8) + 'h ' + S);
  Log('Commandes    : ' + IStr(MhNCmds) + ' (' + IStr(MhSizeCmds) + ' octets)');
  If ((MhCpu <> CPU_X86_64) And (MhCpu <> CPU_ARM64)) Or (MhType <> 2) Then
  Begin
    Log('Ex'#130'cution    : impossible (processeur ou type de fichier non pris en charge)');
    Exit;
  End;
  InitLib;
  LoadMacho(Path, True);
  Log('Segments     : nom              adresse            fichier    m'#130'moire');
  For K := 0 To NSeg - 1 Do
  Begin
    S := SegName[K];
    While Length(S) < 16 Do S := S + ' ';
    Log('               ' + S + ' ' + HexN(SegVA[K], 16) + '  ' + HexN(SegFS[K], 8) + '   ' + HexN(SegVS[K], 9));
  End;
  If Slide <> 0 Then Log('Placement    : image li'#130'e en ' + HexN(ImgBase - Slide, 9) + 'h, d'#130'cal'#130'e en ' + HexN(ImgBase, 8) + 'h')
  Else Log('Placement    : image en ' + HexN(ImgBase, 8) + 'h');
  If HasMain Then Log('Entr'#130'e       : LC_MAIN, main en ' + HexN(ImgBase + EntryOff, 8) + 'h')
  Else If IsArm Then Log('Entr'#130'e       : LC_UNIXTHREAD, PC = ' + HexN(ThreadRip + Slide, 8) + 'h')
  Else Log('Entr'#130'e       : LC_UNIXTHREAD, RIP = ' + HexN(ThreadRip + Slide, 8) + 'h');
  If Dylinker <> '' Then Log('Chargeur     : ' + Dylinker + ' (remplac'#130' par MACHORUN)');
  For K := 0 To NDylib - 1 Do Log('Biblioth'#138'que : ' + Dylib[K]);
  If HasChained Then S := 'LC_DYLD_CHAINED_FIXUPS'
  Else If HasDyldInfo Then S := 'LC_DYLD_INFO'
  Else S := 'aucune';
  Log('Liaisons     : ' + S + ', ' + IStr(NRebase) + ' relogement(s)');
  Log('Importations : ' + IStr(NInfoNames) + ' symbole(s)');
  For K := 0 To NInfoNames - 1 Do
  Begin
    S := InfoNames[K];
    If LookupSym(S, True) <> 0 Then S := '  ' + S Else S := '  ' + S + '   (absent de la libSystem de MACHORUN)';
    Log('             ' + S);
  End;
End;

{ --- essais --- }

Var
  TestBad : LongInt;

Procedure TChk(Name : String; Ok : Boolean);
Begin
  If Ok Then Log('  OK     ' + Name)
  Else
  Begin
    Log('  ECHEC  ' + Name);
    Inc(TestBad);
  End;
End;

Procedure SelfTest;
Var Hi, Lo, Q, R : Int64; Ok : Boolean; A, B : LongWord; V : TVa;
Begin
  TestBad := 0;
  Log('MACHORUN /TEST : d'#130'but');
  TChk('extension du signe', (SX(255, 1) = -1) And (SX(65535, 2) = -1) And (SX(4294967295, 4) = -1) And (SX(127, 1) = 127));
  TChk('comparaison sans signe', ULt(1, -1) And Not ULt(-1, 1) And ULt(5, 7) And ULt(-7, -5));
  UMul128(-1, -1, Hi, Lo);
  TChk('multiplication 128 bits sans signe', (Hi = -2) And (Lo = 1));
  Ok := UDiv128(1, 0, 3, Q, R);
  TChk('division 128 bits', Ok And (Q = 6148914691236517205) And (R = 1));
  FA80 := 0.5; HostX87(1);
  TChk('x87 de l''h'#147'te (F2XM1)', Abs(FA80 - 0.41421356237309504880) < 1.0E-15);
  InitLib;
  A := GMalloc(100); B := GMalloc(5000000);
  TChk('malloc', (A >= HEAP_LO) And (B >= HEAP_LO) And (GCap(A) >= 100) And (GCap(B) >= 5000000));
  B := GRealloc(B, 6000000);
  TChk('realloc', (B <> 0) And (GCap(B) >= 6000000));
  PutGStr(A, 'x=%d %s %.3f|%5.1e|%-4x|');
  FillChar(V, SizeOf(V), 0);
  C.Q[6] := -42; C.Q[2] := A + 50; PutGStr(A + 50, 'mac');
  Xmm[0].F[0] := 3.14159; Xmm[1].F[0] := 12345.0; C.Q[1] := 255;
  C.Q[7] := 0;
  VaStart(V, 1, 0);
  B := GMalloc(200);
  VFmtMem(B, 200, A, V);
  TChk('printf (' + GStr(B) + ')', GStr(B) = 'x=-42 mac 3.142|1.2e+04|ff  |');
  PutGStr(A, '  -123abc');
  TChk('strtol', GStrToI(A, 10, False, B) = -123);
  PutGStr(A, '2.5e3');
  TChk('strtod', GStrToD(A, B) = 2500.0);
  TChk('nom canonique', (CanonName('_stat$INODE64') = 'stat') And (CanonName('___error') = '__error'));
  TChk('symbole printf', LookupSym('_printf', False) = LIB_BASE + L_PRINTF * 8);
  TChk('symbole inconnu', LookupSym('_xyz_inconnu', True) = 0);
  If TestBad = 0 Then Log('MACHORUN /TEST : tous les essais ont r'#130'ussi')
  Else Log('MACHORUN /TEST : ' + IStr(TestBad) + ' essai(s) en '#130'chec');
End;

{ decoupage de la ligne de commande en arguments, selon la convention des
  bibliotheques C de DOS, d'OS/2 et de Windows (comme ELFRUN) }
Procedure SplitArgs(S : String; Var A : Array Of String; Var N : LongInt);
Var K, NB, J : LongInt; Cur : String; InQ, Has : Boolean;
Begin
  N := 0; Cur := ''; InQ := False; Has := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '\' Then
    Begin
      NB := 0;
      While (K <= Length(S)) And (S[K] = '\') Do
      Begin
        Inc(NB); Inc(K);
      End;
      If (K <= Length(S)) And (S[K] = '"') Then
      Begin
        For J := 1 To NB Div 2 Do Cur := Cur + '\';
        If Odd(NB) Then
        Begin
          Cur := Cur + '"'; Inc(K);
        End;
      End
      Else
        For J := 1 To NB Do Cur := Cur + '\';
      Continue;
    End;
    If S[K] = '"' Then
    Begin
      InQ := Not InQ; Has := True;
    End
    Else If ((S[K] = ' ') Or (S[K] = #9)) And Not InQ Then
    Begin
      If Has Or (Cur <> '') Then
      Begin
        If N <= High(A) Then A[N] := Cur;
        Inc(N);
      End;
      Cur := ''; Has := False;
    End
    Else Cur := Cur + S[K];
    Inc(K);
  End;
  If Has Or (Cur <> '') Then
  Begin
    If N <= High(A) Then A[N] := Cur;
    Inc(N);
  End;
  If N > High(A) + 1 Then N := High(A) + 1;
End;

Var
  CmdA : Array[0..63] Of String;
  NCmd, First, K : LongInt;
  MName, Full : String;

Begin
  HostInit;
  { exceptions du x87 et de SSE masquees (le runtime les demasque) }
  FCW80 := $037F; HostX87(18);
  {$IFDEF HOSTFPC}
  SetMXCSR($1F80);
  {$ENDIF}
  InitTables;
  OpTab2[$04] := OpTrap;
  InitX86Ext;
  FInit;
  Mxcsr := $1F80;
  Mode64 := True;
  RndState := HTicks Or 1;
  RndState := RndState * 6364136223846793005 + 1442695040888963407;
  StartTicks := HTicks;
  For K := 0 To MaxFd - 1 Do Fds[K].Kind := FK_FREE;
  Fds[0].Kind := FK_STDIN; Fds[0].H := HStdIn;
  Fds[1].Kind := FK_STDOUT; Fds[1].H := HStdOut;
  Fds[2].Kind := FK_STDERR; Fds[2].H := HStdErr;
  ConIn := HIsConsole(0);
  ConOut := HIsConsole(1);
  {$IFDEF HOSTFPC}
  NCmd := 0;
  For K := 0 To ParamCount Do
    If NCmd < 64 Then
    Begin
      CmdA[NCmd] := ParamStr(K);
      Inc(NCmd);
    End;
  {$ELSE}
  SplitArgs(HCmdLine, CmdA, NCmd);
  {$ENDIF}
  First := 1;
  While (First < NCmd) And (Length(CmdA[First]) > 1) And (CmdA[First][1] = '/') And
        ((UpS(CmdA[First]) = '/TRACE') Or (UpS(CmdA[First]) = '/INFO') Or (UpS(CmdA[First]) = '/TEST') Or
         (Copy(UpS(CmdA[First]), 1, 6) = '/STEP:') Or (Copy(UpS(CmdA[First]), 1, 6) = '/ARCH:') Or
         (CmdA[First] = '/?') Or (UpS(CmdA[First]) = '/H')) Do
  Begin
    If UpS(CmdA[First]) = '/TRACE' Then Trace := True
    Else If Copy(UpS(CmdA[First]), 1, 6) = '/STEP:' Then
    Begin
      Val(Copy(CmdA[First], 7, 10), StepMax, K);
      StepOn := StepMax > 0;
    End
    Else If Copy(UpS(CmdA[First]), 1, 6) = '/ARCH:' Then
    Begin
      If (UpS(CmdA[First]) = '/ARCH:ARM64') Or (UpS(CmdA[First]) = '/ARCH:AARCH64') Then ForceArch := 2
      Else If (UpS(CmdA[First]) = '/ARCH:X86_64') Or (UpS(CmdA[First]) = '/ARCH:X64') Then ForceArch := 1
      Else Refuse('architecture inconnue : ' + CmdA[First] + ' (ARM64 ou X86_64).', 2);
    End
    Else If UpS(CmdA[First]) = '/INFO' Then InfoOnly := True
    Else If UpS(CmdA[First]) = '/TEST' Then TestMode := True
    Else
    Begin
      Help;
      HExit(0);
    End;
    Inc(First);
  End;
  If TestMode Then
  Begin
    SelfTest;
    HExit(TestBad);
  End;
  If First >= NCmd Then
  Begin
    Help;
    HExit(0);
  End;
  MName := CmdA[First];
  {$IFDEF HOSTFPC}
  Full := FExpand(MName);
  CwdDrive := '';
  {$ELSE}
  SetZ(PathZ2, MName);
  FillChar(PathZ, SizeOf(PathZ), 0);
  KGetFullPathName(TAdr(@PathZ2), 260, TAdr(@PathZ), 0);
  Full := '';
  K := 0;
  While (K < 255) And (PathZ[K] <> #0) Do
  Begin
    Full := Full + PathZ[K]; Inc(K);
  End;
  If Full = '' Then Full := MName;
  CwdDrive := Copy(HGetCwd, 1, 2);
  If (Length(CwdDrive) < 2) Or (CwdDrive[2] <> ':') Then CwdDrive := 'C:';
  {$ENDIF}
  If InfoOnly Then
  Begin
    If IsElfFile(Full) Then InfoElf(Full) Else Info(Full);
    HExit(0);
  End;
  ExePath := Full;
  ExeLinux := LxPath(Full);
  {$IFNDEF HOSTFPC}
  If (Length(ExeLinux) > 2) And (ExeLinux[2] = ':') Then
  Begin
    If UpCase(ExeLinux[1]) = UpCase(CwdDrive[1]) Then Delete(ExeLinux, 1, 2)
    Else ExeLinux := '/' + ExeLinux;
  End;
  {$ENDIF}
  MacExe := ExeLinux;
  NArgs := 0;
  For K := First To NCmd - 1 Do
    If NArgs < 64 Then
    Begin
      GArgs[NArgs] := CmdA[K];
      Inc(NArgs);
    End;
  InitLib;
  If IsElfFile(Full) Then
  Begin
    { programme ELF aarch64 de Linux ou d'Android (demande 262) }
    LoadElfA64(Full);
    SetupStackLx;
    StartElfA64;
  End;
  LoadMacho(Full, True);
  SetupStack;
  StartProgram;
End.
