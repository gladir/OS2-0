{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: ELFRUN - couche Linux d'OS2-Zero : execute un programme
  Linux (format ELF, x86-64 ou i386) en interpretant son code et en
  traduisant ses appels systeme vers OS2-Zero.
}

{ ELFRUN programme [arguments...]
  ELFRUN /INFO programme      (decrit le fichier ELF sans l'executer)
  ELFRUN /TEST                (essais du processeur, sortie sur COM1)
  ELFRUN /?                   (aide)

  Pourquoi un interpreteur
  ------------------------
  Les programmes Linux d'aujourd'hui (ex. les commandes du dossier
  BINLINUX du depot DEV-COOLS, produites par Free Pascal) sont des
  executables ELF 64 bits pour x86-64. Leur code ne peut s'executer
  que dans le mode long du processeur, que le noyau 32 bits d'OS2-Zero
  n'utilise pas (et que QEMU n'offre pas dans qemu-system-i386). ELFRUN
  lit donc le fichier ELF, place ses segments dans une memoire propre
  au programme invite, puis execute ses instructions une a une : c'est
  un processeur x86-64 ecrit en Pascal, en mode utilisateur seulement.
  Le chargeur du noyau (LoadProgram, partie 13) reconnait la signature
  7Fh 'ELF' d'un fichier et lance ELFRUN.EXE a sa place : tout lanceur
  (CMD.EXE, Bash, North Commander, l'Explorateur, DosExecPgm,
  CreateProcess) execute donc un programme Linux sans rien en savoir.

  Memoire de l'invite
  -------------------
  Adresses de 64 bits, mais toutes les zones que l'invite recoit sont
  placees sous 4 Go : segments PT_LOAD du fichier (a partir de 400000h
  pour Free Pascal), tas de brk apres le dernier segment, zones de mmap
  a partir de 40000000h, pile de 8 Mo sous 7FFF0000h. Une table a deux
  niveaux (1024 x 1024 pages de 4 Ko) donne l'adresse dans ELFRUN de
  chaque page ; les pages sont prises a la premiere ecriture ou lecture
  (une grosse zone .bss de 100 Mo ne coute que les pages touchees),
  par morceaux de 256 Ko. Un acces hors des zones donne l'erreur 216
  de Free Pascal (comme le signal SIGSEGV sous Linux).

  Processeur
  ----------
  - instructions entieres du x86-64 (prefixes REX, 66h, 67h, F2h, F3h,
    F0h, FS/GS, adressage relatif a RIP), chaines (REP MOVS/STOS/CMPS/
    SCAS/LODS), BT/BTS/BTR/BTC, BSF/BSR, SHLD/SHRD, CMOVcc, SETcc,
    XADD, CMPXCHG, BSWAP, MUL/IMUL/DIV/IDIV jusqu'a 128 bits, CPUID,
    RDTSC, SYSCALL (et INT 80h en mode 32 bits) ;
  - indicateurs calcules a la demande : une addition, une soustraction
    ou une comparaison ne range que ses operandes et son resultat ; le
    saut conditionnel qui suit compare directement les operandes ;
  - SSE et SSE2 : mouvements (MOVSD, MOVSS, MOVAPS, MOVDQA/U, MOVQ,
    MOVD...), calcul scalaire et par paires en double et simple
    precision (ADD, SUB, MUL, DIV, SQRT, MIN, MAX, conversions,
    UCOMISD, COMISD), operations logiques et entieres courantes
    (PXOR, PAND, POR, PCMPEQB, PMOVMSKB, PSHUFD, PUNPCKL, decalages,
    PADD, PSUB...) utilisees par le runtime de Free Pascal ;
  - FPU x87 (Free Pascal sous Linux x86-64 calcule le type Extended
    sur la pile x87) : chargement et rangement 32, 64 et 80 bits,
    entiers 16, 32 et 64 bits, BCD, les quatre operations, comparaisons
    (FCOM, FUCOM, FCOMI...), FXCH, constantes, FSQRT, FSIN, FCOS,
    FSINCOS, FPTAN, FPATAN, F2XM1, FYL2X, FYL2XP1, FSCALE, FRNDINT,
    FXTRACT, FPREM, FPREM1, mot de controle et d'etat, FSAVE/FRSTOR.
    Les fonctions difficiles sont faites par le x87 du processeur hote
    (instructions assembleur en ligne) : les resultats sont ceux d'un
    vrai processeur.
  Un code d'operation inconnu affiche son adresse et ses octets et
  termine le programme (code 132, comme SIGILL).

  Appels systeme
  --------------
  Traduits vers les fonctions de fichiers du noyau (CreateFileA,
  ReadFile, WriteFile, FindFirstFileA...) : read, write, readv, writev,
  pread64, pwrite64, open, openat, creat, close, lseek, stat, fstat,
  lstat, newfstatat, statx, access, faccessat, getdents64, getdents,
  mkdir, rmdir, unlink, unlinkat, rename, renameat, chdir, fchdir,
  getcwd, readlink (/proc/self/exe), ftruncate, truncate, fsync, dup,
  dup2, dup3, fcntl, ioctl (TCGETS, TIOCGWINSZ), mmap, munmap, mremap,
  mprotect, brk, time, gettimeofday, clock_gettime, nanosleep, uname,
  getpid, getuid..., getrlimit, prlimit64, sysinfo, getrandom,
  arch_prctl (FS pour le TLS), set_tid_address, exit, exit_group.
  rt_sigprocmask, sigaltstack et madvise sont acceptes sans effet.
  Une erreur rend -errno, comme Linux. /proc/self/cmdline se lit
  (arguments separes par des octets nuls).

  Signaux (64 bits) : rt_sigaction range le gestionnaire ; une
  division entiere par zero (SIGFPE), une exception x87 ou SSE non
  masquee (SIGFPE, avec les drapeaux d'exception du mot d'etat et de
  MXCSR, que le runtime de Free Pascal lit pour choisir EDivByZero,
  EInvalidOp...) et un acces hors des zones (SIGSEGV) appellent le
  gestionnaire avec une trame rt_sigframe de Linux (ucontext, siginfo,
  zone FXSAVE) ; rt_sigreturn reprend le programme. kill, tkill et
  tgkill vers soi-meme font de meme (abort de glibc : SIGABRT, code
  134). Sans gestionnaire : message et code 128 + signal.

  fork, vfork et clone (avec CLONE_VFORK, ex. posix_spawn) sont imites a la
  maniere de vfork : le "fils" s'execute a la place du pere jusqu'a
  son execve, qui lance le programme demande (DosExecPgm du noyau,
  avec ses redirections) et attend sa fin ; wait4 rend son code. Les
  fils d'execution (pthread), pipe et les sockets rendent ENOSYS.

  Chemins : / et \ sont acceptes ; un chemin absolu /x/y designe x\y
  de l'unite courante ; C:/x, C:\x et /C:/x designent C:\x.
  readlink("/proc/self/exe") rend /x/y (unite courante) ou /C:/x/y
  (glibc exige un "/" en tete).

  Ligne de commande : decoupee comme le font les bibliotheques C de
  DOS, d'OS/2 et de Windows (guillemets, \" pour un guillemet dans un
  argument) ; Bash d'OS2-Zero ecrit ainsi les arguments d'un
  programme Linux. isatty (ioctl TCGETS) repond selon la redirection
  de l'entree ou de la sortie (KrnTaskCtl 133 du noyau). L'entree, la sortie et
  l'erreur standard sont celles du processus : redirections et tubes de
  CMD.EXE marchent (ASM68 X.ASM > Y.TXT). Vers l'ecran, LF devient
  CR LF et le texte UTF-8 des programmes Linux est converti en page
  de code 850 (accents) ; au clavier, CR LF devient LF. Un fichier ou
  un tube recoit les octets tels quels. Mode caractere (demande 238) :
  TCSETS sans ICANON (ReadKey de l'unite Crt des programmes -CLINUX32
  et -CLINUX64 d'OS2PC) fait lire chaque touche par ReadConsoleInputA,
  les touches speciales devenant des sequences d'echappement ; FIONREAD
  dit si une touche attend. PUSHAD et POPAD (60h, 61h) sont interpretes
  en mode 32 bits.

  Formats refuses avec un message clair : programme lie dynamiquement
  (PT_INTERP, il faut une version liee statiquement), autre processeur
  que x86-64 et i386, fichier qui n'est pas un executable ELF.

  Code de sortie : celui de exit ou exit_group du programme invite ;
  126 si le fichier ne peut pas etre execute, 127 s'il est introuvable,
  216 (acces memoire hors des zones), 132 (instruction inconnue), 200
  (division par zero), comme le runtime de Free Pascal sous Linux.

  Le meme source se compile avec Free Pascal sous Linux (essais : les
  memes fonctions de fichiers sont alors faites par l'unite BaseUnix),
  ce qui permet de comparer la sortie d'ELFRUN a celle du programme
  natif. }

Program ElfRun;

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
  ELFRUN_VER = '1.0';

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

  { erreurs de Linux }
  EPERM = 1; ENOENT = 2; EIO = 5; EBADF = 9; ECHILD = 10; EAGAIN = 11;
  ENOMEM = 12; EACCES = 13; EFAULT = 14; EEXIST = 17; EXDEV = 18;
  ENOTDIR = 20; EISDIR = 21; EINVAL = 22; EMFILE = 24; ENOTTY = 25;
  ENOSPC = 28; ESPIPE = 29; EROFS = 30; ERANGE = 34; ENOSYS = 38;
  ENOTEMPTY = 39; ENAMETOOLONG = 36;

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
  If W < 0 Then HLastErr := fpGetErrno;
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
  If W < 0 Then HLastErr := fpGetErrno;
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
  If H < 0 Then HLastErr := fpGetErrno;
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
  If R < 0 Then HLastErr := fpGetErrno;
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
  If fpGetErrno <> 0 Then HLastErr := fpGetErrno;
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
    HLastErr := fpGetErrno;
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
    HLastErr := fpGetErrno;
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
  HLastErr := fpGetErrno;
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
  HLastErr := fpGetErrno;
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
  HLastErr := fpGetErrno;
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
  HLastErr := fpGetErrno;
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
  HLastErr := fpGetErrno;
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
      ErrLn('ELFRUN : m'#130'moire insuffisante pour le programme Linux (' + IStr(MemPages Div 256) + ' Mo pris).');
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
  If Trace Then ErrLn('[ELFRUN : ' + Why + ' (adresse ' + HexN(A, 8) + 'h, instruction ' + HexN(Rip, 8) + 'h)]');
  If RaiseSig(11, 1, A) Then Exit;
  ErrLn('');
  ErrLn('ELFRUN : ' + Why + ' (adresse ' + HexN(A, 8) + 'h, instruction ' + HexN(Rip, 8) + 'h).');
  ErrLn('Runtime error 216 at $' + HexN(Rip, 16));
  HExit(216);
End;

Procedure BadOp;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To 11 Do
    If IP0 + LongWord(K) < IP + 8 Then S := S + ' ' + HexN(PB(IP0 + LongWord(K))^, 2);
  ErrLn('');
  ErrLn('ELFRUN : instruction non prise en charge en ' + HexN(Rip, 8) + 'h :' + S);
  ErrLn('Runtime error 216 at $' + HexN(Rip, 16));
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
Procedure DoSyscall32; Forward;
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
  If Code = 7 Then
  Begin
    ErrLn('Runtime error 207 at $' + HexN(Rip, 16));
    HExit(207);
  End;
  ErrLn('Runtime error 200 at $' + HexN(Rip, 16));
  HExit(200);
End;

Procedure DivError;
Begin
  If RaiseSig(8, 1, Rip) Then Exit;     { FPE_INTDIV }
  ErrLn('');
  ErrLn('Runtime error 200 at $' + HexN(Rip, 16));
  HExit(200);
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
    ErrLn('ELFRUN : point d''arr'#136't (INT 3) en ' + HexN(Rip, 8) + 'h.');
    HExit(133);
  End;
  N := FB8;
  If (N = $80) And Not Mode64 Then
  Begin
    DoSyscall32;
    Exit;
  End;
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
          C.D[2] := 0;                     { ni SSE3 ni AVX }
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

{ structure stat : Is32 = stat64 d'i386 }
Procedure PutStat(A : LongWord; Mode : LongInt; Size, MTime : Int64; Ino : Int64; Is32 : Boolean);
Begin
  If Is32 Then
  Begin
    FillGuest(A, 0, 96);
    WrQ(A, 2049); WrD(A + 12, LongWord(Ino));
    WrD(A + 16, Mode); WrD(A + 20, 1); WrD(A + 24, 1000); WrD(A + 28, 1000);
    WrQ(A + 44, Size); WrD(A + 52, 4096); WrQ(A + 56, (Size + 511) Div 512);
    WrD(A + 64, LongWord(MTime)); WrD(A + 72, LongWord(MTime)); WrD(A + 80, LongWord(MTime));
    WrQ(A + 88, Ino);
  End
  Else
  Begin
    FillGuest(A, 0, 144);
    WrQ(A, 2049); WrQ(A + 8, Ino); WrQ(A + 16, 1);
    WrD(A + 24, Mode); WrD(A + 28, 1000); WrD(A + 32, 1000);
    WrQ(A + 48, Size); WrQ(A + 56, 4096); WrQ(A + 64, (Size + 511) Div 512);
    WrQ(A + 72, MTime); WrQ(A + 88, MTime); WrQ(A + 104, MTime);
  End;
End;

Function PathIno(S : String) : Int64;
Var K : LongInt; H : Int64;
Begin
  H := 5381;
  For K := 1 To Length(S) Do H := H * 33 + Ord(UpCase(S[K]));
  PathIno := (H And $7FFFFFFF) + 2;
End;

Function SysStat(Path : String; A : LongWord; Is32 : Boolean) : Int64;
Var Size, MT : Int64; IsDir : Boolean; Mode : LongInt;
Begin
  {$IFNDEF HOSTFPC}
  If (UpS(Path) = 'NUL') Or (UpS(Path) = 'CON') Then
  Begin
    PutStat(A, $2190, 0, 0, 3, Is32);
    SysStat := 0;
    Exit;
  End;
  {$ENDIF}
  If Not HStatPath(Path, Size, MT, IsDir) Then
  Begin
    SysStat := -ENOENT;
    Exit;
  End;
  If IsDir Then Mode := $41ED Else Mode := $81ED;
  PutStat(A, Mode, Size, MT, PathIno(Path), Is32);
  SysStat := 0;
End;

Function SysFStat(F : Int64; A : LongWord; Is32 : Boolean) : Int64;
Var Size, MT : Int64; Sec : Int64; U : LongInt;
Begin
  If Not FdOk(F) Then
  Begin
    SysFStat := -EBADF;
    Exit;
  End;
  Case Fds[F].Kind Of
    FK_FILE : Begin
                HFStat(Fds[F].H, Size, MT);
                PutStat(A, $81ED, Size, MT, F + 100, Is32);
              End;
    FK_DIR : SysFStat := SysStat(Fds[F].Path, A, Is32);
  Else
    Begin
      HTime(Sec, U);
      If FdIsCon(F) Or (Fds[F].Kind = FK_NULL) Then PutStat(A, $2190, 0, Sec, F + 3, Is32)
      Else PutStat(A, $1180, 0, Sec, F + 3, Is32);   { tube ou fichier redirige }
    End;
  End;
  SysFStat := 0;
End;

{ statx (x86-64) }
Function SysStatx(Path : String; A : LongWord) : Int64;
Var Size, MT : Int64; IsDir : Boolean; Mode : LongInt;
Begin
  If Not HStatPath(Path, Size, MT, IsDir) Then
  Begin
    SysStatx := -ENOENT;
    Exit;
  End;
  If IsDir Then Mode := $41ED Else Mode := $81ED;
  FillGuest(A, 0, 256);
  WrD(A, $7FF); WrD(A + 4, 4096); WrD(A + 16, 1); WrD(A + 20, 1000); WrD(A + 24, 1000);
  WrW(A + 28, Mode); WrQ(A + 32, PathIno(Path)); WrQ(A + 40, Size); WrQ(A + 48, (Size + 511) Div 512);
  WrQ(A + 64, MT); WrQ(A + 80, MT); WrQ(A + 96, MT); WrQ(A + 112, MT);
  WrD(A + 136, 8); WrD(A + 140, 1);
  SysStatx := 0;
End;

{ getdents64 (Old = getdents de x86-64, Is32 = getdents d'i386) }
Function SysGetdents(F : Int64; A : LongWord; Cnt : LongInt; Old, Is32 : Boolean) : Int64;
Var Used, RecLen, L, Ty : LongInt; Nm : String; IsDir : Boolean; Ok : Boolean;
Begin
  If Not FdOk(F) Then
  Begin
    SysGetdents := -EBADF;
    Exit;
  End;
  If Fds[F].Kind <> FK_DIR Then
  Begin
    SysGetdents := -ENOTDIR;
    Exit;
  End;
  Used := 0;
  Repeat
    If Fds[F].Pos = 0 Then
    Begin
      Nm := '.'; IsDir := True; Ok := True;
    End
    Else If Fds[F].Pos = 1 Then
    Begin
      Nm := '..'; IsDir := True; Ok := True;
    End
    Else Ok := HDirEntry(Fds[F].Path, Fds[F].Pos - 2, Nm, IsDir);
    If Not Ok Then Break;
    L := Length(Nm);
    If IsDir Then Ty := 4 Else Ty := 8;
    If Is32 Then RecLen := (10 + L + 2 + 3) And Not 3
    Else If Old Then RecLen := (18 + L + 2 + 7) And Not 7
    Else RecLen := (19 + L + 1 + 7) And Not 7;
    If Used + RecLen > Cnt Then
    Begin
      If Used = 0 Then Used := -EINVAL;
      Break;
    End;
    FillGuest(A + LongWord(Used), 0, RecLen);
    If Is32 Then
    Begin
      WrD(A + LongWord(Used), Fds[F].Pos + 1000);
      WrD(A + LongWord(Used + 4), Fds[F].Pos + 1);
      WrW(A + LongWord(Used + 8), RecLen);
      PutGStr(A + LongWord(Used + 10), Nm);
      WrB(A + LongWord(Used + RecLen - 1), Ty);
    End
    Else If Old Then
    Begin
      WrQ(A + LongWord(Used), Fds[F].Pos + 1000);
      WrQ(A + LongWord(Used + 8), Fds[F].Pos + 1);
      WrW(A + LongWord(Used + 16), RecLen);
      PutGStr(A + LongWord(Used + 18), Nm);
      WrB(A + LongWord(Used + RecLen - 1), Ty);
    End
    Else
    Begin
      WrQ(A + LongWord(Used), Fds[F].Pos + 1000);
      WrQ(A + LongWord(Used + 8), Fds[F].Pos + 1);
      WrW(A + LongWord(Used + 16), RecLen);
      WrB(A + LongWord(Used + 18), Ty);
      PutGStr(A + LongWord(Used + 19), Nm);
    End;
    Used := Used + RecLen;
    Fds[F].Pos := Fds[F].Pos + 1;
  Until False;
  SysGetdents := Used;
End;

{ chemin relatif a un descripteur de repertoire (openat...) }
Function AtPath(DirFd : Int64; P : LongWord) : String;
Var S : String;
Begin
  S := GStr(P);
  If (LongInt(DirFd) <> -100) And (S <> '') And (S[1] <> '/') And Not ((Length(S) > 1) And (S[2] = ':')) Then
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

Function SysMremap(Old, OldLen, NewLen : Int64; Flags : LongInt; NewAdr : Int64) : Int64;
Var A, OL, NL, B : LongWord; K : LongInt; Free_ : Boolean;
Begin
  A := LongWord(Old);
  OL := (LongWord(OldLen) + 4095) And $FFFFF000;
  NL := (LongWord(NewLen) + 4095) And $FFFFF000;
  If NL <= OL Then
  Begin
    If NL < OL Then UnmapRange(A + NL, A + OL);
    SysMremap := A;
    Exit;
  End;
  Free_ := True;
  For K := 0 To NReg - 1 Do
    If (A + OL < RegHi[K]) And (A + NL > RegLo[K]) Then Free_ := False;
  If Free_ And (A + NL <= STACK_TOP - STACK_SIZE) Then
  Begin
    AddRegion(A + OL, A + NL);
    SysMremap := A;
    Exit;
  End;
  If (Flags And 1) = 0 Then
  Begin
    SysMremap := -ENOMEM;
    Exit;
  End;
  B := FindFree(NL);
  If B = 0 Then
  Begin
    SysMremap := -ENOMEM;
    Exit;
  End;
  AddRegion(B, B + NL);
  K := 0;
  While LongWord(K) < OL Do
  Begin
    Move(Pointer(HA(A + LongWord(K)))^, Pointer(MapPage(B + LongWord(K)))^, 4096);
    K := K + 4096;
  End;
  UnmapRange(A, A + OL);
  SysMremap := B;
End;

Function SysBrk(A : Int64) : Int64;
Var N : LongWord;
Begin
  N := LongWord(A);
  If (A = 0) Or (N < BrkBase) Or (Hi32(A) <> 0) Or (N >= MMAP_BASE) Then
  Begin
    SysBrk := BrkCur;
    Exit;
  End;
  If N > BrkCur Then AddRegion(BrkCur, N)
  Else If ((N + 4095) And $FFFFF000) < ((BrkCur + 4095) And $FFFFF000) Then
    UnmapRange((N + 4095) And $FFFFF000, BrkCur);
  BrkCur := N;
  SysBrk := N;
End;

Function SysIoctl(F, Req : Int64; Arg : LongWord) : Int64;
{$IFDEF HOSTFPC} Var Tio : Array[0..35] Of Byte; K, N : LongInt; {$ENDIF}
Begin
  If Not FdOk(F) Then
  Begin
    SysIoctl := -EBADF;
    Exit;
  End;
  Case LongInt(Req) Of
    $5401 :   { TCGETS }
      If FdIsCon(F) Then
      Begin
        { struct termios du noyau Linux : 36 octets (4 drapeaux, c_line,
          c_cc[19]) ; glibc passe un tampon de cette taille sur sa pile }
        FillGuest(Arg, 0, 36);
        WrD(Arg, $500); WrD(Arg + 4, 5); WrD(Arg + 8, $BF); WrD(Arg + 12, $8A3B);
        { mode caractere : ICANON et ECHO retires ; VMIN = 1 }
        If ConRaw Then Begin WrD(Arg + 12, $8A31); WrB(Arg + 23, 1); End;
        {$IFDEF HOSTFPC}
        If fpIoctl(ConHostFd(F), $5401, @Tio) = 0 Then
          For K := 0 To 35 Do WrB(Arg + LongWord(K), Tio[K]);
        {$ENDIF}
        SysIoctl := 0;
      End
      Else SysIoctl := -ENOTTY;
    $5402, $5403, $5404 :
      If FdIsCon(F) Then
      Begin
        ConRaw := (RdD(Arg + 12) And 2) = 0;
        {$IFDEF HOSTFPC}
        For K := 0 To 35 Do Tio[K] := RdB(Arg + LongWord(K));
        N := fpIoctl(ConHostFd(F), LongInt(Req), @Tio);
        {$ENDIF}
        SysIoctl := 0;
      End
      Else SysIoctl := -ENOTTY;
    $5413 :   { TIOCGWINSZ }
      If FdIsCon(F) Then
      Begin
        WrW(Arg, 25); WrW(Arg + 2, 80); WrW(Arg + 4, 640); WrW(Arg + 6, 400);
        SysIoctl := 0;
      End
      Else SysIoctl := -ENOTTY;
    $541B :   { FIONREAD }
      Begin
        WrD(Arg, 0);
        {$IFDEF HOSTFPC}
        If FdIsCon(F) And (fpIoctl(ConHostFd(F), $541B, @N) = 0) Then WrD(Arg, N);
        {$ELSE}
        If ConRaw And (Fds[F].Kind = FK_STDIN) And FdIsCon(F) Then WrD(Arg, KeyWaiting);
        {$ENDIF}
        SysIoctl := 0;
      End;
  Else
    SysIoctl := -ENOTTY;
  End;
End;

Procedure PutUname(A : LongWord; M : String);
Begin
  FillGuest(A, 0, 65 * 6);
  PutGStr(A, 'Linux');
  PutGStr(A + 65, 'os2zero');
  PutGStr(A + 130, '5.15.0-os2zero');
  PutGStr(A + 195, '#1 SMP OS2-Zero ELFRUN ' + ELFRUN_VER);
  PutGStr(A + 260, M);
  PutGStr(A + 325, '(none)');
End;

Procedure GuestExit(Code : LongInt);
Begin
  If InChild Then
  Begin
    { fin du fils de vfork sans execve : retour au pere }
    ChildStatus := (Code And 255) Shl 8;
    ChildDone := True;
    C := ChildSaveC; Rip := ChildSaveRip;
    Move(ChildSaveFds, Fds, SizeOf(Fds));
    InChild := False;
    C.Q[0] := ChildPid;
    Branch := True; BrTarget := Rip;
    Exit;
  End;
  If Trace Then ErrLn('[ELFRUN : fin, code ' + IStr(Code) + ', ' + IStr(ICount + RunCnt) + ' instructions, ' +
    IStr(SysCnt) + ' appels systeme, ' + IStr(MemPages * 4) + ' Ko]');
  HExit(Code And 255);
End;

{ ---------------------------------------------------------------- }
{ fork / vfork / clone puis execve : le "fils" s'execute a la place  }
{ du pere (comme vfork) jusqu'a son execve, qui lance le programme   }
{ par le systeme et attend sa fin ; le pere reprend alors au retour  }
{ de fork avec le numero du fils, et wait4 rend le code de sortie.   }
{ ---------------------------------------------------------------- }
Function RunProgram(Path : String; Args : String) : LongInt; Forward;

Function SysFork : Int64;
Begin
  If InChild Then
  Begin
    SysFork := -EAGAIN;
    Exit;
  End;
  ChildSaveC := C;
  ChildSaveRip := NextRip;
  ChildSaveFds := Fds;
  InChild := True;
  ChildDone := False;
  Inc(ChildPid);
  If ChildPid < 1000 Then ChildPid := 1000 + HPid;
  SysFork := 0;     { on est le fils }
End;

Function SysExecve(PPath, PArgv : LongWord) : Int64;
Var Path, Args, A : String; P : LongWord; K, Code : LongInt; Ptr : Int64;
Begin
  Path := OsPath(GStr(PPath));
  If HAttr(Path) = -1 Then
  Begin
    SysExecve := -ENOENT;
    Exit;
  End;
  Args := '';
  P := PArgv;
  K := 0;
  Repeat
    If Mode64 Then Ptr := RdQ(P) Else Ptr := RdD(P);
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
    If Mode64 Then P := P + 8 Else P := P + 4;
  Until (Ptr = 0) Or (K > 200);
  Code := RunProgram(Path, Args);
  If InChild Then
  Begin
    GuestExit(Code);
    SysExecve := ChildPid;
  End
  Else
  Begin
    GuestExit(Code);
    SysExecve := 0;
  End;
End;

Function SysWait4(Pid : Int64; PStatus : LongWord) : Int64;
Begin
  If Not ChildDone Then
  Begin
    SysWait4 := -ECHILD;
    Exit;
  End;
  If PStatus <> 0 Then WrD(PStatus, ChildStatus);
  ChildDone := False;
  SysWait4 := ChildPid;
End;

{ ---------------------------------------------------------------- }
{ Remise d'un signal au programme (x86-64) : cadre rt_sigframe de     }
{ Linux sur la pile (adresse de retour sa_restorer, ucontext avec les }
{ registres, siginfo, zone FXSAVE), puis appel du gestionnaire.       }
{ ---------------------------------------------------------------- }
Procedure DeliverSig;
Var Sig : LongInt; Sp, Fp, Inf, Uc, M : LongWord;
Begin
  Sig := PendSig;
  PendSig := 0;
  If PendAfter Then Rip := NextRip;     { signal leve par un appel systeme }
  PendAfter := False;
  If Trace Then ErrLn('[ELFRUN : signal ' + IStr(Sig) + ' remis au gestionnaire ' + HexN(SigH[Sig], 8) + 'h]');
  Sp := LongWord(C.Q[4]) - 128;
  Fp := (Sp - 512) And $FFFFFFC0;
  FxSave(Fp);
  Inf := (Fp - 128) And $FFFFFFF0;
  Uc := (Inf - 320) And $FFFFFFF0;
  Sp := Uc - 8;
  FillGuest(Uc, 0, Inf + 128 - Uc);
  WrQ(Sp, SigR[Sig]);
  M := Uc + 40;
  WrQ(M, C.Q[8]); WrQ(M + 8, C.Q[9]); WrQ(M + 16, C.Q[10]); WrQ(M + 24, C.Q[11]);
  WrQ(M + 32, C.Q[12]); WrQ(M + 40, C.Q[13]); WrQ(M + 48, C.Q[14]); WrQ(M + 56, C.Q[15]);
  WrQ(M + 64, C.Q[7]); WrQ(M + 72, C.Q[6]); WrQ(M + 80, C.Q[5]); WrQ(M + 88, C.Q[3]);
  WrQ(M + 96, C.Q[2]); WrQ(M + 104, C.Q[0]); WrQ(M + 112, C.Q[1]); WrQ(M + 120, C.Q[4]);
  WrQ(M + 128, Rip); WrQ(M + 136, GetFlags); WrW(M + 144, $33); WrW(M + 150, $2B);
  If Sig = 11 Then
  Begin
    WrQ(M + 152, 4); WrQ(M + 160, 14); WrQ(M + 176, PendAddr);
  End;
  WrQ(M + 184, Fp);
  WrD(Inf, Sig); WrD(Inf + 8, PendCode); WrQ(Inf + 16, PendAddr);
  If (SigF[Sig] And $40000000) = 0 Then SigBusy[Sig] := True;   { sauf SA_NODEFER }
  If (SigF[Sig] And $80000000) <> 0 Then SigH[Sig] := 0;        { SA_RESETHAND }
  C.Q[7] := Sig; C.Q[6] := Inf; C.Q[2] := Uc; C.Q[0] := 0;
  C.Q[4] := Sp;
  Rip := LongWord(SigH[Sig]);
  If SigH[Sig] = 0 Then Rip := LongWord(RdQ(Sp + 8));
End;

Procedure SigReturn;
Var Uc, M, Fp : LongWord; K : LongInt;
Begin
  Uc := LongWord(C.Q[4]);
  M := Uc + 40;
  C.Q[8] := RdQ(M); C.Q[9] := RdQ(M + 8); C.Q[10] := RdQ(M + 16); C.Q[11] := RdQ(M + 24);
  C.Q[12] := RdQ(M + 32); C.Q[13] := RdQ(M + 40); C.Q[14] := RdQ(M + 48); C.Q[15] := RdQ(M + 56);
  C.Q[7] := RdQ(M + 64); C.Q[6] := RdQ(M + 72); C.Q[5] := RdQ(M + 80); C.Q[3] := RdQ(M + 88);
  C.Q[2] := RdQ(M + 96); C.Q[0] := RdQ(M + 104); C.Q[1] := RdQ(M + 112); C.Q[4] := RdQ(M + 120);
  SetFlags(RdQ(M + 136));
  Fp := LongWord(RdQ(M + 184));
  If Fp <> 0 Then FxRstor(Fp);
  For K := 1 To 64 Do SigBusy[K] := False;
  Branch := True;
  BrTarget := LongWord(RdQ(M + 128));
End;

{ signal envoye a soi-meme (raise, abort) : gestionnaire du programme,
  sinon action par defaut de Linux }
Function SelfSignal(Sig : LongInt) : Int64;
Begin
  SelfSignal := 0;
  If (Sig <= 0) Or (Sig > 64) Then
  Begin
    If Sig <> 0 Then SelfSignal := -EINVAL;
    Exit;
  End;
  If SigH[Sig] = 1 Then Exit;                 { SIG_IGN }
  If (SigH[Sig] <> 0) And RaiseSig(Sig, -6, 0) Then
  Begin
    PendAfter := True;                         { apres l'appel systeme }
    Exit;
  End;
  { action par defaut : ignorer ou terminer }
  If (Sig = 17) Or (Sig = 23) Or (Sig = 28) Or (Sig = 18) Then Exit;
  Case Sig Of
    6 : ErrLn('Abandon (SIGABRT)');
    15 : ErrLn('Termin'#130' (SIGTERM)');
    2 : ;
  Else
    ErrLn('ELFRUN : programme arr'#136't'#130' par le signal ' + IStr(Sig) + '.');
  End;
  HExit(128 + Sig);
End;

{ appel systeme de x86-64 : numero RAX, arguments RDI RSI RDX R10 R8 R9 }
Procedure DoSyscall;
Var N : LongInt; A1, A2, A3, A4, A5, A6, R, Sec : Int64; U, K : LongInt; S : String;
    Size, MT : Int64; IsDir : Boolean; P : LongWord; T : Int64;
Begin
  IsDir := False;
  Inc(SysCnt);
  N := LongInt(C.Q[0]);
  A1 := C.Q[7]; A2 := C.Q[6]; A3 := C.Q[2]; A4 := C.Q[10]; A5 := C.Q[8]; A6 := C.Q[9];
  { RCX et R11 : adresse de retour et RFLAGS }
  C.Q[1] := NextRip;
  C.Q[11] := GetFlags;
  If Trace Then ErrLn('[syscall ' + IStr(N) + ' (' + HexN(A1, 8) + ', ' + HexN(A2, 8) + ', ' + HexN(A3, 8) + ')]');
  R := -ENOSYS;
  Case N Of
    0 : R := SysRead(A1, LongWord(A2), A3);
    1 : R := SysWrite(A1, LongWord(A2), A3);
    2 : R := SysOpen(OsPath(GStr(LongWord(A1))), A2);
    3 : R := SysClose(A1);
    4, 6 : R := SysStat(OsPath(GStr(LongWord(A1))), LongWord(A2), False);
    5 : R := SysFStat(A1, LongWord(A2), False);
    7 : Begin   { poll : tout est pret }
          For K := 0 To LongInt(A2) - 1 Do
            WrW(LongWord(A1) + LongWord(K * 8 + 6), RdW(LongWord(A1) + LongWord(K * 8 + 4)) And 5);
          R := A2;
        End;
    8 : R := SysLseek(A1, A2, LongInt(A3));
    9 : R := SysMmap(A1, A2, LongInt(A3), LongInt(A4), SX(A5, 4), A6);
    10, 26, 28 : R := 0;    { mprotect, msync, madvise }
    11 : Begin
           UnmapRange(LongWord(A1), LongWord(A1) + LongWord(A2));
           R := 0;
         End;
    12 : R := SysBrk(A1);
    13 : If (A1 < 1) Or (A1 > 64) Or (A1 = 9) Or (A1 = 19) Then R := -EINVAL
         Else
         Begin  { rt_sigaction }
           If A3 <> 0 Then
           Begin
             FillGuest(LongWord(A3), 0, 32);
             WrQ(LongWord(A3), SigH[A1]); WrQ(LongWord(A3) + 8, SigF[A1]); WrQ(LongWord(A3) + 16, SigR[A1]);
           End;
           If A2 <> 0 Then
           Begin
             SigH[A1] := RdQ(LongWord(A2)); SigF[A1] := RdQ(LongWord(A2) + 8); SigR[A1] := RdQ(LongWord(A2) + 16);
           End;
           R := 0;
         End;
    14 : Begin  { rt_sigprocmask : SIG_UNBLOCK et SIG_SETMASK debloquent }
           If (A3 <> 0) Then WrQ(LongWord(A3), 0);
           If (A2 <> 0) And ((A1 = 1) Or (A1 = 2)) Then
           Begin
             T := RdQ(LongWord(A2));
             For K := 1 To 63 Do
               If (A1 = 2) Or (((T Shr (K - 1)) And 1) <> 0) Then SigBusy[K] := False;
           End;
           R := 0;
         End;
    15 : Begin  { rt_sigreturn }
           SigReturn;
           Exit;
         End;
    16 : R := SysIoctl(A1, A2, LongWord(A3));
    17, 18 :    { pread64, pwrite64 }
         If FdOk(A1) And (Fds[A1].Kind = FK_FILE) Then
         Begin
           T := HSeek(Fds[A1].H, 0, 1);
           HSeek(Fds[A1].H, A4, 0);
           If N = 17 Then R := SysRead(A1, LongWord(A2), A3) Else R := SysWrite(A1, LongWord(A2), A3);
           HSeek(Fds[A1].H, T, 0);
         End
         Else R := -ESPIPE;
    19, 20 :    { readv, writev }
         Begin
           R := 0;
           For K := 0 To LongInt(A3) - 1 Do
           Begin
             P := LongWord(A2) + LongWord(K * 16);
             If N = 19 Then T := SysRead(A1, LongWord(RdQ(P)), RdQ(P + 8))
             Else T := SysWrite(A1, LongWord(RdQ(P)), RdQ(P + 8));
             If T < 0 Then
             Begin
               If R = 0 Then R := T;
               Break;
             End;
             R := R + T;
             If T < RdQ(P + 8) Then Break;
           End;
         End;
    21 : If HAttr(OsPath(GStr(LongWord(A1)))) = -1 Then R := -ENOENT Else R := 0;
    22, 293 : R := -ENOSYS;   { pipe }
    24 : R := 0;              { sched_yield }
    25 : R := SysMremap(A1, A2, A3, LongInt(A4), A5);
    32 : If FdOk(A1) Then
         Begin
           K := NewFd(0);
           If K >= 0 Then Fds[K] := Fds[A1];
           R := K;
         End
         Else R := -EBADF;
    33, 292 :   { dup2, dup3 }
         If FdOk(A1) And (A2 >= 0) And (A2 < MaxFd) Then
         Begin
           If A1 <> A2 Then
           Begin
             If Fds[A2].Kind <> FK_FREE Then SysClose(A2);
             Fds[A2] := Fds[A1];
           End;
           R := A2;
         End
         Else R := -EBADF;
    35 : Begin  { nanosleep }
           T := RdQ(LongWord(A1)) * 1000 + RdQ(LongWord(A1) + 8) Div 1000000;
           If T > 0 Then HSleep(LongInt(T));
           If A2 <> 0 Then FillGuest(LongWord(A2), 0, 16);
           R := 0;
         End;
    39, 186 : R := HPid;
    57, 58 : R := SysFork;
    56 : If (A1 And $4000) <> 0 Then R := SysFork Else R := -ENOSYS;   { clone(CLONE_VFORK) }
    59 : R := SysExecve(LongWord(A1), LongWord(A2));
    60, 231 : Begin
                GuestExit(LongInt(A1));
                R := ChildPid;   { fin du fils de vfork : retour au pere }
              End;
    61 : R := SysWait4(A1, LongWord(A2));
    62 : If (A1 = HPid) Or (A1 = 0) Then R := SelfSignal(LongInt(A2)) Else R := 0;   { kill }
    200 : R := SelfSignal(LongInt(A2));      { tkill }
    63 : Begin
           PutUname(LongWord(A1), 'x86_64');
           R := 0;
         End;
    72 : Case LongInt(A2) Of     { fcntl }
           0, 1030 : If FdOk(A1) Then
                     Begin
                       K := NewFd(LongInt(A3));
                       If K >= 0 Then Fds[K] := Fds[A1];
                       R := K;
                     End
                     Else R := -EBADF;
           1, 2, 4 : If FdOk(A1) Then R := 0 Else R := -EBADF;
           3 : If FdOk(A1) Then R := Fds[A1].Flags And $FFF Else R := -EBADF;
         Else
           R := 0;
         End;
    73, 74, 75 : R := 0;   { flock, fsync, fdatasync }
    76 : Begin   { truncate }
           K := HOpen(OsPath(GStr(LongWord(A1))), 2, 3);
           If K = HOST_BAD Then R := -ENOENT
           Else
           Begin
             If HTruncate(K, A2) Then R := 0 Else R := -EIO;
             HClose(K);
           End;
         End;
    77 : If FdOk(A1) And (Fds[A1].Kind = FK_FILE) Then
         Begin
           T := HSeek(Fds[A1].H, 0, 1);
           If HTruncate(Fds[A1].H, A2) Then R := 0 Else R := -EIO;
           HSeek(Fds[A1].H, T, 0);
         End
         Else R := -EINVAL;
    78 : R := SysGetdents(A1, LongWord(A2), LongInt(A3), True, False);
    217 : R := SysGetdents(A1, LongWord(A2), LongInt(A3), False, False);
    79 : Begin  { getcwd }
           S := LxPath(HGetCwd);
           If Length(S) + 1 > A2 Then R := -ERANGE
           Else
           Begin
             PutGStr(LongWord(A1), S);
             R := Length(S) + 1;
           End;
         End;
    80 : If HChDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -ENOENT;
    81 : If FdOk(A1) And (Fds[A1].Kind = FK_DIR) Then
         Begin
           If HChDir(Fds[A1].Path) Then R := 0 Else R := -ENOENT;
         End
         Else R := -ENOTDIR;
    82 : If HRename(OsPath(GStr(LongWord(A1))), OsPath(GStr(LongWord(A2)))) Then R := 0 Else R := -HLastErr;
    264, 316 : If HRename(AtPath(A1, LongWord(A2)), AtPath(A3, LongWord(A4))) Then R := 0 Else R := -HLastErr;
    83 : If HMkDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -EEXIST;
    258 : If HMkDir(AtPath(A1, LongWord(A2))) Then R := 0 Else R := -EEXIST;
    84 : If HRmDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -HLastErr;
    85 : R := SysOpen(OsPath(GStr(LongWord(A1))), $241);
    87 : If HDelete(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -ENOENT;
    263 : If (A3 And $200) <> 0 Then
          Begin
            If HRmDir(AtPath(A1, LongWord(A2))) Then R := 0 Else R := -HLastErr;
          End
          Else If HDelete(AtPath(A1, LongWord(A2))) Then R := 0 Else R := -ENOENT;
    89, 267 :   { readlink, readlinkat }
         Begin
           If N = 89 Then
           Begin
             S := GStr(LongWord(A1)); P := LongWord(A2); T := A3;
           End
           Else
           Begin
             S := GStr(LongWord(A2)); P := LongWord(A3); T := A4;
           End;
           If S = '/proc/self/exe' Then
           Begin
             If Length(ExeLinux) < T Then K := Length(ExeLinux) Else K := LongInt(T);
             For U := 1 To K Do WrB(P + LongWord(U - 1), Ord(ExeLinux[U]));
             R := K;
           End
           Else If HAttr(OsPath(S)) = -1 Then R := -ENOENT
           Else R := -EINVAL;
         End;
    90, 91, 92, 93, 94, 132, 235, 280 : R := 0;   { chmod, chown, utime... }
    95 : R := $12;      { umask }
    96 : Begin  { gettimeofday }
           HTime(Sec, U);
           If A1 <> 0 Then
           Begin
             WrQ(LongWord(A1), Sec); WrQ(LongWord(A1) + 8, U);
           End;
           If A2 <> 0 Then WrQ(LongWord(A2), 0);
           R := 0;
         End;
    97 : Begin  { getrlimit }
           Case LongInt(A1) Of
             3 : Begin WrQ(LongWord(A2), STACK_SIZE); WrQ(LongWord(A2) + 8, -1); End;
             7 : Begin WrQ(LongWord(A2), MaxFd); WrQ(LongWord(A2) + 8, MaxFd); End;
           Else
             WrQ(LongWord(A2), -1); WrQ(LongWord(A2) + 8, -1);
           End;
           R := 0;
         End;
    302 : Begin  { prlimit64 }
            If A4 <> 0 Then
              Case LongInt(A2) Of
                3 : Begin WrQ(LongWord(A4), STACK_SIZE); WrQ(LongWord(A4) + 8, -1); End;
                7 : Begin WrQ(LongWord(A4), MaxFd); WrQ(LongWord(A4) + 8, MaxFd); End;
              Else
                WrQ(LongWord(A4), -1); WrQ(LongWord(A4) + 8, -1);
              End;
            R := 0;
          End;
    98 : Begin
           FillGuest(LongWord(A2), 0, 144);
           T := HTicks - StartTicks;
           WrQ(LongWord(A2), T Div 1000); WrQ(LongWord(A2) + 8, (T Mod 1000) * 1000);
           R := 0;
         End;
    99 : Begin  { sysinfo }
           FillGuest(LongWord(A1), 0, 112);
           WrQ(LongWord(A1), (HTicks - StartTicks) Div 1000);
           WrQ(LongWord(A1) + 32, 268435456); WrQ(LongWord(A1) + 40, 134217728);
           WrW(LongWord(A1) + 80, 1); WrD(LongWord(A1) + 104, 1);
           R := 0;
         End;
    100 : Begin  { times }
            T := (HTicks - StartTicks) Div 10;
            If A1 <> 0 Then
            Begin
              FillGuest(LongWord(A1), 0, 32);
              WrQ(LongWord(A1), T);
            End;
            R := T;
          End;
    102, 104, 107, 108 : R := 1000;   { getuid, getgid, geteuid, getegid }
    110 : R := 1;                     { getppid }
    109, 111, 112, 105, 106 : R := 0;
    115 : R := 0;
    131 : Begin  { sigaltstack }
            If A2 <> 0 Then
            Begin
              FillGuest(LongWord(A2), 0, 24);
              WrD(LongWord(A2) + 8, 2);
            End;
            R := 0;
          End;
    137, 138 : Begin  { statfs }
                 FillGuest(LongWord(A2), 0, 120);
                 WrQ(LongWord(A2), $F15F); WrQ(LongWord(A2) + 8, 4096);
                 WrQ(LongWord(A2) + 16, 65536); WrQ(LongWord(A2) + 24, 32768); WrQ(LongWord(A2) + 32, 32768);
                 WrQ(LongWord(A2) + 72, 255);
                 R := 0;
               End;
    157 : R := 0;     { prctl }
    158 : Begin       { arch_prctl }
            Case LongInt(A1) Of
              $1001 : GsBase := LongWord(A2);
              $1002 : FsBase := LongWord(A2);
              $1003 : WrQ(LongWord(A2), FsBase);
              $1004 : WrQ(LongWord(A2), GsBase);
            End;
            R := 0;
          End;
    201 : Begin       { time }
            HTime(Sec, U);
            If A1 <> 0 Then WrQ(LongWord(A1), Sec);
            R := Sec;
          End;
    202 : R := 0;     { futex }
    204 : Begin       { sched_getaffinity }
            If A2 >= 8 Then
            Begin
              WrQ(LongWord(A3), 1);
              R := 8;
            End
            Else R := -EINVAL;
          End;
    218 : R := HPid;  { set_tid_address }
    228 : Begin       { clock_gettime }
            If (A1 = 0) Or (A1 = 5) Or (A1 = 8) Then
            Begin
              HTime(Sec, U);
              WrQ(LongWord(A2), Sec); WrQ(LongWord(A2) + 8, Int64(U) * 1000);
            End
            Else
            Begin
              T := HTicks;
              If (A1 = 2) Or (A1 = 3) Then T := T - StartTicks;
              WrQ(LongWord(A2), T Div 1000); WrQ(LongWord(A2) + 8, (T Mod 1000) * 1000000);
            End;
            R := 0;
          End;
    229 : Begin
            If A2 <> 0 Then
            Begin
              WrQ(LongWord(A2), 0); WrQ(LongWord(A2) + 8, 1000000);
            End;
            R := 0;
          End;
    230 : Begin       { clock_nanosleep }
            T := RdQ(LongWord(A3)) * 1000 + RdQ(LongWord(A3) + 8) Div 1000000;
            If (A2 And 1) <> 0 Then
            Begin
              HTime(Sec, U);
              T := T - (Sec * 1000 + U Div 1000);
            End;
            If T > 0 Then HSleep(LongInt(T));
            R := 0;
          End;
    234 : R := SelfSignal(LongInt(A3));      { tgkill }
    257 : R := SysOpen(AtPath(A1, LongWord(A2)), A3);
    262 : Begin       { newfstatat }
            S := GStr(LongWord(A2));
            If (S = '') And ((A4 And $1000) <> 0) Then R := SysFStat(A1, LongWord(A3), False)
            Else R := SysStat(AtPath(A1, LongWord(A2)), LongWord(A3), False);
          End;
    269, 439 : If HAttr(AtPath(A1, LongWord(A2))) = -1 Then R := -ENOENT Else R := 0;
    273 : R := 0;     { set_robust_list }
    318 : Begin       { getrandom }
            For K := 0 To LongInt(A2) - 1 Do WrB(LongWord(A1) + LongWord(K), LongInt(Rnd64 Shr 24) And 255);
            R := A2;
          End;
    332 : Begin       { statx }
            S := GStr(LongWord(A2));
            If (S = '') And ((A3 And $1000) <> 0) And FdOk(A1) And (Fds[A1].Kind = FK_FILE) Then
            Begin
              HFStat(Fds[A1].H, Size, MT);
              FillGuest(LongWord(A5), 0, 256);
              WrD(LongWord(A5), $7FF); WrD(LongWord(A5) + 4, 4096); WrD(LongWord(A5) + 16, 1);
              WrW(LongWord(A5) + 28, $81ED); WrQ(LongWord(A5) + 40, Size);
              WrQ(LongWord(A5) + 112, MT);
              R := 0;
            End
            Else R := SysStatx(AtPath(A1, LongWord(A2)), LongWord(A5));
          End;
    334 : R := -ENOSYS;   { rseq }
  Else
    Begin
      If Trace Then ErrLn('[ELFRUN : appel syst'#138'me ' + IStr(N) + ' non pris en charge]');
      R := -ENOSYS;
    End;
  End;
  If IsDir Then ;
  C.Q[0] := R;
End;

{ appel systeme d'i386 (INT 80h) : numero EAX, arguments EBX ECX EDX ESI
  EDI EBP ; traduit vers les fonctions de x86-64 }
Procedure DoSyscall32;
Var N, K : LongInt; A1, A2, A3, A4, A5, A6, R, Sec, T : Int64; U : LongInt; S : String;
    P : LongWord;
Begin
  Inc(SysCnt);
  N := LongInt(C.D[0]);
  A1 := C.D[6]; A2 := C.D[2]; A3 := C.D[4]; A4 := C.D[12]; A5 := C.D[14]; A6 := C.D[10];
  If Trace Then ErrLn('[int80 ' + IStr(N) + ' (' + HexN(A1, 8) + ', ' + HexN(A2, 8) + ', ' + HexN(A3, 8) + ')]');
  R := -ENOSYS;
  Case N Of
    1, 252 : Begin
               GuestExit(LongInt(A1));
               R := ChildPid;
             End;
    2, 190 : R := SysFork;
    3 : R := SysRead(A1, LongWord(A2), A3);
    4 : R := SysWrite(A1, LongWord(A2), A3);
    5 : R := SysOpen(OsPath(GStr(LongWord(A1))), A2);
    6 : R := SysClose(A1);
    7 : R := SysWait4(A1, LongWord(A2));
    8 : R := SysOpen(OsPath(GStr(LongWord(A1))), $241);
    10 : If HDelete(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -ENOENT;
    11 : R := SysExecve(LongWord(A1), LongWord(A2));
    12 : If HChDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -ENOENT;
    13 : Begin
           HTime(Sec, U);
           If A1 <> 0 Then WrD(LongWord(A1), LongWord(Sec));
           R := Sec;
         End;
    15, 16, 30, 94, 95, 198, 207, 212 : R := 0;
    19 : R := SysLseek(A1, SX(A2, 4), LongInt(A3));
    140 : Begin   { _llseek }
            R := SysLseek(A1, (A2 Shl 32) Or A3, LongInt(A5));
            If R >= 0 Then
            Begin
              WrQ(LongWord(A4), R);
              R := 0;
            End;
          End;
    20, 224 : R := HPid;
    24, 47, 49, 50, 199, 200, 201, 202 : R := 1000;
    64 : R := 1;
    33 : If HAttr(OsPath(GStr(LongWord(A1)))) = -1 Then R := -ENOENT Else R := 0;
    37 : R := 0;
    38 : If HRename(OsPath(GStr(LongWord(A1))), OsPath(GStr(LongWord(A2)))) Then R := 0 Else R := -HLastErr;
    39 : If HMkDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -EEXIST;
    40 : If HRmDir(OsPath(GStr(LongWord(A1)))) Then R := 0 Else R := -HLastErr;
    41 : If FdOk(A1) Then
         Begin
           K := NewFd(0);
           If K >= 0 Then Fds[K] := Fds[A1];
           R := K;
         End
         Else R := -EBADF;
    63, 330 :
         If FdOk(A1) And (A2 >= 0) And (A2 < MaxFd) Then
         Begin
           If A1 <> A2 Then
           Begin
             If Fds[A2].Kind <> FK_FREE Then SysClose(A2);
             Fds[A2] := Fds[A1];
           End;
           R := A2;
         End
         Else R := -EBADF;
    45 : R := SysBrk(A1);
    54 : R := SysIoctl(A1, A2, LongWord(A3));
    55, 221 : Case LongInt(A2) Of
                0, 1030 : If FdOk(A1) Then
                          Begin
                            K := NewFd(LongInt(A3));
                            If K >= 0 Then Fds[K] := Fds[A1];
                            R := K;
                          End
                          Else R := -EBADF;
                3 : If FdOk(A1) Then R := Fds[A1].Flags And $FFF Else R := -EBADF;
              Else
                R := 0;
              End;
    60 : R := $12;
    67, 174, 175, 126, 186 :
         Begin
           If (N = 174) And (A3 <> 0) Then FillGuest(LongWord(A3), 0, 20);
           If (N = 175) And (A3 <> 0) Then WrQ(LongWord(A3), 0);
           R := 0;
         End;
    78 : Begin
           HTime(Sec, U);
           If A1 <> 0 Then
           Begin
             WrD(LongWord(A1), LongWord(Sec)); WrD(LongWord(A1) + 4, U);
           End;
           R := 0;
         End;
    85 : Begin
           S := GStr(LongWord(A1));
           If S = '/proc/self/exe' Then
           Begin
             If Length(ExeLinux) < A3 Then K := Length(ExeLinux) Else K := LongInt(A3);
             For U := 1 To K Do WrB(LongWord(A2) + LongWord(U - 1), Ord(ExeLinux[U]));
             R := K;
           End
           Else R := -EINVAL;
         End;
    90 : R := SysMmap(RdD(LongWord(A1)), RdD(LongWord(A1) + 4), RdD(LongWord(A1) + 8),
                      RdD(LongWord(A1) + 12), SX(RdD(LongWord(A1) + 16), 4), RdD(LongWord(A1) + 20));
    192 : R := SysMmap(A1, A2, LongInt(A3), LongInt(A4), SX(A5, 4), A6 * 4096);
    91 : Begin
           UnmapRange(LongWord(A1), LongWord(A1) + LongWord(A2));
           R := 0;
         End;
    125, 219, 144 : R := 0;
    163 : R := SysMremap(A1, A2, A3, LongInt(A4), A5);
    93, 194 : If FdOk(A1) And (Fds[A1].Kind = FK_FILE) Then
              Begin
                If N = 194 Then T := (A3 Shl 32) Or A2 Else T := A2;
                If HTruncate(Fds[A1].H, T) Then R := 0 Else R := -EIO;
              End
              Else R := -EINVAL;
    106, 107, 195, 196 : R := SysStat(OsPath(GStr(LongWord(A1))), LongWord(A2), True);
    108, 197 : R := SysFStat(A1, LongWord(A2), True);
    300 : R := SysStat(AtPath(SX(A1, 4), LongWord(A2)), LongWord(A3), True);
    122 : Begin
            PutUname(LongWord(A1), 'i686');
            R := 0;
          End;
    141 : R := SysGetdents(A1, LongWord(A2), LongInt(A3), False, True);
    220 : R := SysGetdents(A1, LongWord(A2), LongInt(A3), False, False);
    145, 146 :
         Begin
           R := 0;
           For K := 0 To LongInt(A3) - 1 Do
           Begin
             P := LongWord(A2) + LongWord(K * 8);
             If N = 145 Then T := SysRead(A1, RdD(P), RdD(P + 4))
             Else T := SysWrite(A1, RdD(P), RdD(P + 4));
             If T < 0 Then
             Begin
               If R = 0 Then R := T;
               Break;
             End;
             R := R + T;
           End;
         End;
    162 : Begin
            T := Int64(RdD(LongWord(A1))) * 1000 + RdD(LongWord(A1) + 4) Div 1000000;
            If T > 0 Then HSleep(LongInt(T));
            R := 0;
          End;
    183 : Begin
            S := LxPath(HGetCwd);
            If Length(S) + 1 > A2 Then R := -ERANGE
            Else
            Begin
              PutGStr(LongWord(A1), S);
              R := Length(S) + 1;
            End;
          End;
    191, 76 : Begin
                Case LongInt(A1) Of
                  3 : Begin WrD(LongWord(A2), STACK_SIZE); WrD(LongWord(A2) + 4, $FFFFFFFF); End;
                  7 : Begin WrD(LongWord(A2), MaxFd); WrD(LongWord(A2) + 4, MaxFd); End;
                Else
                  WrD(LongWord(A2), $FFFFFFFF); WrD(LongWord(A2) + 4, $FFFFFFFF);
                End;
                R := 0;
              End;
    243 : Begin   { set_thread_area : un seul descripteur, base de GS }
            WrD(LongWord(A1), 12);
            GsBase := RdD(LongWord(A1) + 4);
            R := 0;
          End;
    258 : R := HPid;
    265 : Begin
            If (A1 = 0) Or (A1 = 5) Then
            Begin
              HTime(Sec, U);
              WrD(LongWord(A2), LongWord(Sec)); WrD(LongWord(A2) + 4, U * 1000);
            End
            Else
            Begin
              T := HTicks;
              WrD(LongWord(A2), LongWord(T Div 1000)); WrD(LongWord(A2) + 4, LongWord((T Mod 1000) * 1000000));
            End;
            R := 0;
          End;
    295 : R := SysOpen(AtPath(SX(A1, 4), LongWord(A2)), A3);
    340 : Begin
            If A4 <> 0 Then
            Begin
              WrQ(LongWord(A4), -1); WrQ(LongWord(A4) + 8, -1);
            End;
            R := 0;
          End;
    355 : Begin
            For K := 0 To LongInt(A2) - 1 Do WrB(LongWord(A1) + LongWord(K), LongInt(Rnd64 Shr 24) And 255);
            R := A2;
          End;
  Else
    If Trace Then ErrLn('[ELFRUN : appel syst'#138'me i386 ' + IStr(N) + ' non pris en charge]');
  End;
  SetR(0, 4, R);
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
Procedure SetMode32;
Var K : LongInt;
Begin
  For K := $40 To $4F Do OpTab[K] := OpIncDec32;
  OpTab[$60] := OpPushA; OpTab[$61] := OpPopA;
  OpTab[$63] := OpBad;
End;

Var StepOn : Boolean; StepMax : LongInt;   { /STEP:n : trace des n premieres instructions }
{$IFDEF HOSTFPC}
Var StepF : Text; StepFile : Boolean;
{$ENDIF}

Procedure Run;
Var Op, K : LongInt; Tb : PB; PfxSeen : Boolean;
Begin
  If Mode64 Then Tb := PB(TAdr(@PfxK)) Else Tb := PB(TAdr(@PfxK32));
  RunCnt := 0;
  {$IFDEF HOSTFPC}
  If GetEnv('ELFRUN_STEPLOG') <> '' Then
  Begin
    Assign(StepF, GetEnv('ELFRUN_STEPLOG'));
    Rewrite(StepF);
    StepOn := True; StepFile := True;
    StepMax := 3000000;
  End;
  {$ENDIF}
  PfxSeen := True;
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
    If PendSig <> 0 Then
    Begin
      Branch := False;
      DeliverSig;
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
{ Chargeur ELF                                                          }
{ ==================================================================== }

Var
  EhBuf : Array[0..63] Of Byte;
  PhBuf : Array[0..4095] Of Byte;
  EEntry, EPhdr : LongWord;
  EPhNum, EPhEnt : LongInt;
  ElfMachine : LongInt;
  Is64 : Boolean;
  GArgs : Array[0..63] Of String;
  NArgs : LongInt;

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
  ErrLn('ELFRUN : ' + Msg);
  HExit(Code);
End;

{ charger le fichier ELF Path ; rend False (message affiche) s'il n'est
  pas executable }
Procedure LoadElf(Path : String);
Var H, K, Ty : LongInt; PhOff, Off, VA, FSz, MSz : Int64; Hi_, Lo_, Bias : LongWord;
    N : LongInt; DynType : Boolean;
Begin
  H := HOpen(Path, 0, 3);
  If H = HOST_BAD Then Refuse(Path + ' : fichier introuvable.', 127);
  FillChar(EhBuf, SizeOf(EhBuf), 0);
  N := HRead(H, TAdr(@EhBuf), 64);
  If (N < 52) Or (EhBuf[0] <> $7F) Or (EhBuf[1] <> Ord('E')) Or (EhBuf[2] <> Ord('L')) Or (EhBuf[3] <> Ord('F')) Then
    Refuse(Path + ' n''est pas un programme Linux (format ELF).', 126);
  If EhBuf[5] <> 1 Then Refuse(Path + ' : ELF gros-boutiste, non pris en charge.', 126);
  Is64 := EhBuf[4] = 2;
  Ty := U16(EhBuf, 16);
  ElfMachine := U16(EhBuf, 18);
  If (Ty <> 2) And (Ty <> 3) Then
    Refuse(Path + ' : fichier ELF qui n''est pas un ex'#130'cutable (objet ou biblioth'#138'que).', 126);
  If Is64 And (ElfMachine <> 62) Then
    Refuse(Path + ' : programme Linux 64 bits pour un autre processeur que x86-64 (machine ' + IStr(ElfMachine) + ').', 126);
  If (Not Is64) And (ElfMachine <> 3) Then
    Refuse(Path + ' : programme Linux 32 bits pour un autre processeur que i386 (machine ' + IStr(ElfMachine) + ').', 126);
  If Is64 Then
  Begin
    EEntry := LongWord(U64(EhBuf, 24));
    PhOff := U64(EhBuf, 32);
    EPhEnt := U16(EhBuf, 54); EPhNum := U16(EhBuf, 56);
  End
  Else
  Begin
    EEntry := U32(EhBuf, 24);
    PhOff := U32(EhBuf, 28);
    EPhEnt := U16(EhBuf, 42); EPhNum := U16(EhBuf, 44);
  End;
  If (EPhNum = 0) Or (EPhNum * EPhEnt > SizeOf(PhBuf)) Then Refuse(Path + ' : en-t'#136'tes de programme ELF invalides.', 126);
  HSeek(H, PhOff, 0);
  If HRead(H, TAdr(@PhBuf), EPhNum * EPhEnt) <> EPhNum * EPhEnt Then Refuse(Path + ' : fichier ELF tronqu'#130'.', 126);
  { lie dynamiquement ? }
  DynType := False;
  For K := 0 To EPhNum - 1 Do
    If U32(PhBuf, K * EPhEnt) = 3 Then DynType := True;
  If DynType Then
  Begin
    ErrLn('ELFRUN : ' + Path + ' est un programme Linux li'#130' dynamiquement (biblioth'#138'ques partag'#130'es) :');
    ErrLn('non pris en charge, il faut une version li'#130'e statiquement (ex. Free Pascal, gcc -static).');
    HExit(126);
  End;
  { ET_DYN statique (PIE) : place a 400000h }
  Bias := 0;
  If Ty = 3 Then Bias := $00400000;
  Hi_ := 0; Lo_ := $FFFFFFFF;
  EPhdr := 0;
  For K := 0 To EPhNum - 1 Do
  Begin
    If U32(PhBuf, K * EPhEnt) = 1 Then
    Begin
      If Is64 Then
      Begin
        Off := U64(PhBuf, K * EPhEnt + 8); VA := U64(PhBuf, K * EPhEnt + 16);
        FSz := U64(PhBuf, K * EPhEnt + 32); MSz := U64(PhBuf, K * EPhEnt + 40);
      End
      Else
      Begin
        Off := U32(PhBuf, K * EPhEnt + 4); VA := U32(PhBuf, K * EPhEnt + 8);
        FSz := U32(PhBuf, K * EPhEnt + 16); MSz := U32(PhBuf, K * EPhEnt + 20);
      End;
      VA := VA + Bias;
      If (Hi32(VA + MSz) <> 0) Or (VA + MSz > MMAP_BASE) Then
        Refuse(Path + ' : segment ELF au-del'#133' de 1 Go (' + HexN(VA, 16) + 'h), non pris en charge.', 126);
      AddRegion(LongWord(VA), LongWord(VA + MSz));
      If FSz > 0 Then
        If Not LoadBytes(H, Off, LongWord(VA), FSz) Then Refuse(Path + ' : lecture du fichier impossible.', 126);
      If (PhOff >= Off) And (PhOff < Off + FSz) Then EPhdr := LongWord(VA + (PhOff - Off));
      If LongWord(VA) < Lo_ Then Lo_ := LongWord(VA);
      If LongWord(VA + MSz) > Hi_ Then Hi_ := LongWord(VA + MSz);
    End;
  End;
  HClose(H);
  If Hi_ = 0 Then Refuse(Path + ' : aucun segment a charger.', 126);
  EEntry := EEntry + Bias;
  BrkBase := (Hi_ + 4095) And $FFFFF000;
  BrkCur := BrkBase;
  Mode64 := Is64;
End;

{ pile initiale de Linux : argc, argv, envp, auxv }
Procedure SetupStack;
Var Sp, PRand, PPlat, PFn : LongWord; ArgP : Array[0..63] Of LongWord;
    EnvS : Array[0..63] Of String; EnvA : Array[0..63] Of LongWord;
    NEnv, K, W, Words : LongInt; P : TAdr; S : String; HasHome : Boolean;
    {$IFDEF HOSTFPC} Pe : PPChar; {$ENDIF}

  Procedure PutW(V : Int64);
  Begin
    If Is64 Then
    Begin
      WrQ(Sp, V); Sp := Sp + 8;
    End
    Else
    Begin
      WrD(Sp, LongWord(V)); Sp := Sp + 4;
    End;
  End;

  Function PushS(S : String) : LongWord;
  Begin
    Sp := Sp - LongWord(Length(S) + 1);
    PutGStr(Sp, S);
    PushS := Sp;
  End;

Begin
  AddRegion(STACK_TOP - STACK_SIZE, STACK_TOP);
  Sp := STACK_TOP - 16;
  { environnement }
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
  MemLen := 0;
  For K := 0 To NArgs - 1 Do
    If MemLen + Length(GArgs[K]) + 1 <= SizeOf(MemBuf) Then
    Begin
      For W := 1 To Length(GArgs[K]) Do MemBuf[MemLen + W - 1] := Ord(GArgs[K][W]);
      MemLen := MemLen + Length(GArgs[K]);
      MemBuf[MemLen] := 0;
      Inc(MemLen);
    End;
  PFn := PushS(ExeLinux);
  If Is64 Then PPlat := PushS('x86_64') Else PPlat := PushS('i686');
  For K := NEnv - 1 DownTo 0 Do EnvA[K] := PushS(EnvS[K]);
  For K := NArgs - 1 DownTo 0 Do ArgP[K] := PushS(GArgs[K]);
  Sp := (Sp - 16) And $FFFFFFF0;
  PRand := Sp;
  For K := 0 To 15 Do WrB(PRand + LongWord(K), LongInt(Rnd64 Shr 20) And 255);
  { mots : argc, argv[], NULL, envp[], NULL, auxv (16 paires), AT_NULL }
  Words := 1 + NArgs + 1 + NEnv + 1 + 2 * 17;
  If Is64 Then W := 8 Else W := 4;
  Sp := Sp - LongWord(Words * W);
  Sp := Sp And $FFFFFFF0;
  C.Q[4] := Sp;
  PutW(NArgs);
  For K := 0 To NArgs - 1 Do PutW(ArgP[K]);
  PutW(0);
  For K := 0 To NEnv - 1 Do PutW(EnvA[K]);
  PutW(0);
  PutW(3); PutW(EPhdr);
  PutW(4); PutW(EPhEnt);
  PutW(5); PutW(EPhNum);
  PutW(6); PutW(4096);
  PutW(7); PutW(0);
  PutW(8); PutW(0);
  PutW(9); PutW(EEntry);
  PutW(11); PutW(1000);
  PutW(12); PutW(1000);
  PutW(13); PutW(1000);
  PutW(14); PutW(1000);
  PutW(15); PutW(PPlat);
  PutW(16); PutW($078BFBFF);
  PutW(17); PutW(100);
  PutW(23); PutW(0);
  PutW(25); PutW(PRand);
  PutW(31); PutW(PFn);
  PutW(0); PutW(0);
End;

{ ==================================================================== }
{ Essais (/TEST), description (/INFO), aide, programme principal        }
{ ==================================================================== }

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

Procedure Help;
Begin
  Log('ELFRUN ' + ELFRUN_VER + ' - couche Linux d''OS2-Zero : ex'#130'cute un programme Linux (ELF).');
  Log('');
  Log('ELFRUN programme [arguments...]   ex'#130'cute le programme Linux');
  Log('ELFRUN /INFO programme            d'#130'crit le fichier ELF sans l''ex'#130'cuter');
  Log('ELFRUN /TRACE programme [...]     trace les appels syst'#138'me (erreur standard)');
  Log('ELFRUN /TEST                      essais du processeur et des appels syst'#138'me');
  Log('');
  Log('Formats : ELF 64 bits x86-64 et ELF 32 bits i386, li'#130's statiquement (ex.');
  Log('programmes de Free Pascal). Le code est interpr'#130't'#130' (processeur x86-64 en');
  Log('Pascal) et les appels syst'#138'me de Linux sont traduits vers OS2-Zero.');
  Log('Le chargeur du syst'#138'me lance ELFRUN tout seul pour un fichier ELF : il');
  Log('suffit de taper le nom du programme (ex. ASM68 TEST.ASM) dans CMD, Bash,');
  Log('North Commander ou l''Explorateur OS2-Zero.');
  Log('Chemins : / et \ accept'#130's ; /x/y = x\y de l''unit'#130' courante.');
  Log('Code de sortie : celui du programme ; 126 fichier non ex'#130'cutable,');
  Log('127 fichier introuvable, 132 instruction inconnue, 216 acc'#138's m'#130'moire.');
End;

Procedure Info(Path : String);
Var H, N, K, Ty, M : LongInt; PhOff, Off, VA, FSz, MSz : Int64; S : String;
Begin
  H := HOpen(Path, 0, 3);
  If H = HOST_BAD Then Refuse(Path + ' : fichier introuvable.', 127);
  FillChar(EhBuf, SizeOf(EhBuf), 0);
  N := HRead(H, TAdr(@EhBuf), 64);
  If (N < 52) Or (EhBuf[0] <> $7F) Or (EhBuf[1] <> Ord('E')) Or (EhBuf[2] <> Ord('L')) Or (EhBuf[3] <> Ord('F')) Then
    Refuse(Path + ' n''est pas un fichier ELF.', 126);
  Is64 := EhBuf[4] = 2;
  Ty := U16(EhBuf, 16); M := U16(EhBuf, 18);
  Log('Fichier      : ' + Path);
  If Is64 Then S := 'ELF 64 bits' Else S := 'ELF 32 bits';
  If EhBuf[5] = 1 Then S := S + ', petit-boutiste' Else S := S + ', gros-boutiste';
  Log('Classe       : ' + S);
  Case Ty Of
    1 : S := 'objet relogeable';
    2 : S := 'ex'#130'cutable';
    3 : S := 'objet partag'#130' (ou ex'#130'cutable PIE)';
    4 : S := 'image m'#130'moire (core)';
  Else
    S := IStr(Ty);
  End;
  Log('Type         : ' + S);
  Case M Of
    3 : S := 'i386';
    62 : S := 'x86-64';
    40 : S := 'ARM';
    183 : S := 'AArch64';
    8 : S := 'MIPS';
    20 : S := 'PowerPC';
    243 : S := 'RISC-V';
  Else
    S := IStr(M);
  End;
  Log('Processeur   : ' + S);
  If Is64 Then
  Begin
    Log('Entr'#130'e       : ' + HexN(U64(EhBuf, 24), 16) + 'h');
    PhOff := U64(EhBuf, 32); EPhEnt := U16(EhBuf, 54); EPhNum := U16(EhBuf, 56);
  End
  Else
  Begin
    Log('Entr'#130'e       : ' + HexN(U32(EhBuf, 24), 8) + 'h');
    PhOff := U32(EhBuf, 28); EPhEnt := U16(EhBuf, 42); EPhNum := U16(EhBuf, 44);
  End;
  If (EPhNum > 0) And (EPhNum * EPhEnt <= SizeOf(PhBuf)) Then
  Begin
    HSeek(H, PhOff, 0);
    HRead(H, TAdr(@PhBuf), EPhNum * EPhEnt);
    Log('Segments     : type     adresse            fichier    m'#130'moire');
    For K := 0 To EPhNum - 1 Do
    Begin
      If Is64 Then
      Begin
        Off := U64(PhBuf, K * EPhEnt + 8); VA := U64(PhBuf, K * EPhEnt + 16);
        FSz := U64(PhBuf, K * EPhEnt + 32); MSz := U64(PhBuf, K * EPhEnt + 40);
      End
      Else
      Begin
        Off := U32(PhBuf, K * EPhEnt + 4); VA := U32(PhBuf, K * EPhEnt + 8);
        FSz := U32(PhBuf, K * EPhEnt + 16); MSz := U32(PhBuf, K * EPhEnt + 20);
      End;
      Case U32(PhBuf, K * EPhEnt) Of
        1 : S := 'LOAD    ';
        2 : S := 'DYNAMIC ';
        3 : S := 'INTERP  ';
        4 : S := 'NOTE    ';
        6 : S := 'PHDR    ';
        7 : S := 'TLS     ';
      Else
        S := HexN(U32(PhBuf, K * EPhEnt), 8);
      End;
      Log('               ' + S + ' ' + HexN(VA, 16) + '  ' + HexN(FSz, 8) + '   ' + HexN(MSz, 8));
      If U32(PhBuf, K * EPhEnt) = 3 Then
      Begin
        HSeek(H, Off, 0);
        FillChar(HostBuf, 256, 0);
        HRead(H, TAdr(@HostBuf), 200);
        S := '';
        N := 0;
        While (N < 200) And (HostBuf[N] <> 0) Do
        Begin
          S := S + Chr(HostBuf[N]); Inc(N);
        End;
        Log('Interpr'#138'te  : ' + S + ' (li'#130' dynamiquement : non pris en charge)');
      End;
    End;
  End;
  HClose(H);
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

{ programme ELF d'essai (x86-64, ecrit en assembleur pour ELFRUN) }
{$I-}
Const
  TestElfLen = 0;
  TestElf : Array[0..0] Of Byte = (0);

Procedure SelfTest;
Var Hi, Lo, Q, R : Int64; Ok : Boolean;
Begin
  TestBad := 0;
  Log('ELFRUN /TEST : d'#130'but');
  { fonctions de base (arithmetique de 64 et 128 bits) }
  TChk('extension du signe', (SX(255, 1) = -1) And (SX(65535, 2) = -1) And (SX(4294967295, 4) = -1) And (SX(127, 1) = 127));
  TChk('comparaison sans signe', ULt(1, -1) And Not ULt(-1, 1) And ULt(5, 7) And ULt(-7, -5));
  UMul128(-1, -1, Hi, Lo);
  TChk('multiplication 128 bits sans signe', (Hi = -2) And (Lo = 1));
  SMul128(-3, 5, Hi, Lo);
  TChk('multiplication 128 bits sign'#130'e', (Hi = -1) And (Lo = -15));
  Ok := UDiv128(1, 0, 3, Q, R);
  TChk('division 128 bits', Ok And (Q = 6148914691236517205) And (R = 1));
  Ok := SDiv128(-1, -7, 2, Q, R);
  TChk('division sign'#130'e', Ok And (Q = -3) And (R = -1));
  TChk('d'#130'bordement de division', Not UDiv128(5, 0, 3, Q, R));
  FA80 := 0.5; HostX87(1);
  TChk('x87 de l''h'#147'te (F2XM1)', Abs(FA80 - 0.41421356237309504880) < 1.0E-15);
  TChk('conversion r'#130'el -> entier 64 bits', ExtToI64(2.5, $037F) = 2);
  TChk('conversion r'#130'el -> entier 64 bits (troncature)', ExtToI64(-2.7, $0F7F) = -2);
  Q := 1; Q := Q Shl 40;
  TChk('conversion entier 64 bits -> r'#130'el', I64ToExt(Q) = 1099511627776.0);
  If TestBad = 0 Then Log('ELFRUN /TEST : tous les essais ont r'#130'ussi')
  Else Log('ELFRUN /TEST : ' + IStr(TestBad) + ' essai(s) en '#130'chec');
End;

{ d'couper la ligne de commande en arguments (guillemets) }
{ decoupage de la ligne de commande en arguments, selon la convention des
  bibliotheques C de DOS, d'OS/2 et de Windows : les guillemets regroupent
  (et ne sont pas gardes) ; \" donne un guillemet ; 2n barres obliques
  inverses suivies d'un guillemet en donnent n (et le guillemet regroupe),
  2n+1 en donnent n suivies d'un guillemet ; ailleurs une barre oblique
  inverse reste telle quelle (chemins C:\LINUX\ASM68) }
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
  ElfName, Full : String;

Begin
  HostInit;
  {$IFNDEF HOSTFPC}
  { exceptions x87 masquees (le runtime charge 1332h) }
  FCW80 := $037F; HostX87(18);
  {$ENDIF}
  InitTables;
  FInit;
  Mxcsr := $1F80;
  RndState := HTicks Or 1;
  RndState := RndState * 6364136223846793005 + 1442695040888963407;
  StartTicks := HTicks;
  For K := 0 To MaxFd - 1 Do Fds[K].Kind := FK_FREE;
  Fds[0].Kind := FK_STDIN; Fds[0].H := HStdIn;
  Fds[1].Kind := FK_STDOUT; Fds[1].H := HStdOut;
  Fds[2].Kind := FK_STDERR; Fds[2].H := HStdErr;
  ConIn := HIsConsole(0);
  ConOut := HIsConsole(1);
  { la ligne de commande : ELFRUN [options] programme arguments }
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
         (Copy(UpS(CmdA[First]), 1, 6) = '/STEP:') Or
         (CmdA[First] = '/?') Or (UpS(CmdA[First]) = '/H')) Do
  Begin
    If UpS(CmdA[First]) = '/TRACE' Then Trace := True
    Else If Copy(UpS(CmdA[First]), 1, 6) = '/STEP:' Then
    Begin
      Val(Copy(CmdA[First], 7, 10), StepMax, K);
      StepOn := StepMax > 0;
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
  ElfName := CmdA[First];
  If InfoOnly Then
  Begin
    Info(ElfName);
    HExit(0);
  End;
  { chemin complet du programme (ParamStr(0) de l'invite) }
  {$IFDEF HOSTFPC}
  Full := FExpand(ElfName);
  CwdDrive := '';
  {$ELSE}
  SetZ(PathZ2, ElfName);
  FillChar(PathZ, SizeOf(PathZ), 0);
  KGetFullPathName(TAdr(@PathZ2), 260, TAdr(@PathZ), 0);
  Full := '';
  K := 0;
  While (K < 255) And (PathZ[K] <> #0) Do
  Begin
    Full := Full + PathZ[K]; Inc(K);
  End;
  If Full = '' Then Full := ElfName;
  CwdDrive := Copy(HGetCwd, 1, 2);
  If (Length(CwdDrive) < 2) Or (CwdDrive[2] <> ':') Then CwdDrive := 'C:';
  {$ENDIF}
  ExePath := Full;
  ExeLinux := LxPath(Full);
  { /proc/self/exe : chemin absolu a la Linux (glibc exige un "/" en tete) ;
    l'unite est omise quand c'est l'unite courante, sinon /C:/x/y }
  {$IFNDEF HOSTFPC}
  If (Length(ExeLinux) > 2) And (ExeLinux[2] = ':') Then
  Begin
    { autre unite : /C:/x/y (ouvert tel quel par les appels systeme) }
    If UpCase(ExeLinux[1]) = UpCase(CwdDrive[1]) Then Delete(ExeLinux, 1, 2)
    Else ExeLinux := '/' + ExeLinux;
  End;
  {$ENDIF}
  { arguments de l'invite : argv[0] = nom tel que donne }
  NArgs := 0;
  For K := First To NCmd - 1 Do
    If NArgs < 64 Then
    Begin
      GArgs[NArgs] := CmdA[K];
      Inc(NArgs);
    End;
  LoadElf(Full);
  If Not Mode64 Then SetMode32;
  SetupStack;
  Rip := EEntry;
  CodeVA := 1;
  FOp := FL_NONE; RFl := 0;
  Run;
End.
