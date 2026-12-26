{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CPAN - Zero CPAN, installateur de modules Perl du CPAN (clone de cpan et du shell CPAN.pm).
}

(* Zero CPAN
   =========

   CPAN.EXE est le pendant de la commande cpan(1) de perl (App::Cpan 1.678)
   et du shell interactif de CPAN.pm 2.36, pour Zero Perl (PERL.EXE).
   Il cherche les modules dans l'index du CPAN, telecharge les
   distributions (.tar.gz), les decompresse et les deballe lui-meme (en
   Pascal), lit leurs dependances (META.json, META.yml ou Makefile.PL),
   lance leurs tests avec PERL.EXE et installe les modules dans
   C:\PERL\SITE\LIB, le repertoire que PERL.EXE met dans @INC.

   Ligne de commande (celle de cpan)
   ---------------------------------
     cpan Module...           installe les modules (comme -i) ;
     cpan install Module...   idem (le mot install est accepte) ;
     cpan .                   installe la distribution du repertoire courant ;
     cpan                     sans argument : shell interactif cpan> ;
     -a  autobundle : fichier Snapshot_AAAA_MM_JJ_NN.pm des modules installes
     -A  module...   auteur (identifiant PAUSE et nom) de chaque module
     -c  module...   nettoie le repertoire de construction de la distribution
     -C  module...   affiche le fichier Changes de la distribution
     -D  module...   details : distribution, fichier, version installee et
                     version du CPAN, auteur
     -f              force (installe meme si les tests echouent)
     -F              sans verrou (accepte ; CPAN.EXE n'en pose pas)
     -g  module...   telecharge la derniere distribution dans le repertoire courant
     -G  module...   telecharge et deballe dans le repertoire courant
     -h              aide
     -i  module...   installe (option par defaut)
     -I              local::lib (accepte, voir PERL5LIB)
     -j  Config.pm   utilise ce fichier de configuration
     -J              affiche la configuration (format de CPAN::Config)
     -l              liste des modules installes et de leur version
     -L  auteur...   modules publies par ces auteurs
     -m              make du systeme (accepte : il n'y a pas de make)
     -M  miroir,...  miroirs a utiliser pour cette commande
     -n              essai a blanc : n'installe rien
     -O              modules dont le CPAN a une version plus recente
     -p              interroge les miroirs (temps de reponse)
     -P              cherche le miroir le plus rapide et l'enregistre
     -r              recompile (rien a faire : pas de modules XS)
     -s              shell interactif
     -t  module...   teste sans installer
     -T              n'execute pas les tests
     -u              met a jour tous les modules installes
     -v              version de cpan et de CPAN.pm
     -V              version detaillee et configuration
     -w              avertissements de cpan
     -x  module...   recherche approchee des noms mal orthographies
     -X              liste de tous les espaces de noms de l'index

   Shell cpan>
   -----------
     h ?                      aide
     o conf [cle [valeur]]    configuration ; o conf init, o conf commit,
                              o conf defaults, o conf cle push/pop/shift/unshift
     m a b d [/re/|nom]       modules, auteurs, paquets (Bundle::), distributions
     i [/re/|nom]             tout ce qui correspond
     r [/re/]                 modules a mettre a jour ; u : non installes
     ls AUTEUR                distributions d'un auteur
     get make test install    telecharger, preparer, tester, installer
     clean look readme        nettoyer, ouvrir un CMD.EXE dans la
                              distribution deballee, lire son README
     perldoc Module           documentation (POD) d'un module installe
     force CMD, notest CMD    commande sans tenir compte des tests
     upgrade [/re/]           met a jour les modules
     autobundle, recompile, failed, reload index|cpan, mkmyconfig
     ! code                   execute du Perl (PERL.EXE -e)
     q quit exit              quitter

   Fonctionnement
   --------------
     - index : modules/02packages.details.txt.gz du miroir (urllist), lu
       en continu (inflate par fenetre de 32 Ko) : on ne garde en memoire
       que la forme compressee (2,6 Mo) et les lignes utiles ; le CD en
       direct n'a pas la place de la forme decompressee (30 Mo) ;
       auteurs : authors/01mailrc.txt.gz ;
     - distributions : authors/id/A/AU/AUTEUR/Nom-1.0.tar.gz, gardees dans
       <cpan_home>\sources ; deballees dans <cpan_home>\build ;
     - dependances : prereqs (runtime, build, test, configure) de
       META.json, sinon requires de META.yml, sinon PREREQ_PM de
       Makefile.PL ; les modules integres a PERL.EXE (strict, warnings,
       List::Util, POSIX, Test::More, JSON::PP...) sont deja presents ;
     - tests : PERL.EXE -Iblib\lib -Iblib\arch t\*.t, resume a la maniere
       de Test::Harness (All tests successful / Result: PASS) ;
     - installation : lib\**.pm et .pod dans C:\PERL\SITE\LIB, scripts
       (bin\, script\) dans C:\PERL\SITE\BIN, liste des fichiers dans
       C:\PERL\SITE\LIB\auto\<Dist>\.packlist ;
     - modules XS (fichiers .xs ou .c) : refuses avec un message clair,
       OS2-Zero n'a pas de compilateur C pour Perl ; -f installe quand
       meme la partie en Perl ;
     - HTTP et HTTPS : TCPIP32.DLL et TLS32.DLL (comme NPM.EXE),
       redirections, mandataire (http_proxy dans la configuration ou
       variable HTTP_PROXY / HTTPS_PROXY) ;
     - hors ligne : si l'index du miroir ne peut pas etre lu, CPAN.EXE
       utilise son depot integre (urllist zero:), un petit index de
       distributions ecrites pour OS2-Zero et embarquees dans le
       programme (Zero::Hello, Zero::Text, Zero::Table, Zero::Roman,
       Zero::Ini, et Zero::FastSum, en XS, pour montrer le refus). La
       premiere ligne de la reponse le dit ;
     - CD en direct : C: est le disque virtuel du noyau (128 fichiers au
       plus) ; cpan_home passe alors sur le RAMDISK D:\CPAN, les
       repertoires de construction sont effaces apres l'installation
       (cleanup_after_install) et l'index (2,6 Mo) reste en memoire s'il
       n'y a pas la place de l'ecrire ;
     - environnement : sous OS2-Zero les variables (PERL5LIB, TMP,
       HARNESS_ACTIVE...) sont celles de la session ; CPAN.EXE les remet
       comme elles etaient apres les tests.

   Configuration : <cpan_home>\CPAN\MyConfig.pm (C:\PERL\CPAN par
   defaut), au format de CPAN::Config ($CPAN::Config = { ... };). Cles
   utiles : urllist, cpan_home, build_dir, keep_source_where,
   http_proxy, test_report, prerequisites_policy (follow, ask, ignore),
   build_requires_install_policy, inactivity_timeout, colorize_output,
   index_expire.

   Particularites d'OS2-Zero : pas de make ni de compilateur C (les
   Makefile.PL et Build.PL ne sont pas executes, la disposition des
   fichiers suffit pour une distribution en Perl pur) ; une ligne de
   commande tient en 255 caracteres ; la sortie des tests passe par un
   fichier temporaire.

   Se compile avec OS2PC (-COS2) et avec Free Pascal sous Linux
   (fpc -Mobjfpc CPAN.PAS), ou il installe les modules pour le PERL
   compile lui aussi pour Linux (variable ZPERL, sinon perl du PATH).
*)

Program CPAN;

{$R-,S-,I-}

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-,Q-}
{$M 8388608}
{$IFNDEF OS2PC}
{$POINTERMATH ON}
{$WARN 5024 OFF}
{$WARN 5025 OFF}
{$WARN 5027 OFF}
{$WARN 4055 OFF}
{$WARN 4079 OFF}
{$WARN 4081 OFF}
{$WARN 4082 OFF}
{$WARN 5057 OFF}
{$WARN 5058 OFF}
{$WARN 6058 OFF}
{$WARN 5036 OFF}
{$WARN 5060 OFF}
{$WARN 5089 OFF}
{$WARN 5091 OFF}
{$WARN 5092 OFF}
{$WARN 5093 OFF}
{$ENDIF}

{$IFNDEF OS2PC}
Uses BaseUnix, Unix, TermIO, Strings;
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Couche systeme (OS2-Zero : noyau Win32 ; Linux : BaseUnix)  }
{ ==================================================================== }

Const
  CPAN_SCRIPT_VERSION = '1.678';
  CPAN_PM_VERSION = '2.36';
  ZCPAN_VERSION = '1.0';
  PERL_VERSION = '5.38.2';
{$IFDEF OS2PC}
  IS_OS2 = True;
  DIRSEP = '\';
{$ELSE}
  IS_OS2 = False;
  DIRSEP = '/';
{$ENDIF}

Type
  TStrArr = Array Of AnsiString;
  TBoolArr = Array Of Boolean;
  TIntArr = Array Of LongInt;
  PByteArr = ^TByteArr;
  TByteArr = Array[0..$7FFFFFF] Of Byte;
  PLWArr = ^TLWArr;
  TLWArr = Array[0..$1FFFFFF] Of LongWord;
  PPtrUInt = ^PtrUInt;
  PPtrArr = ^TPtrArr;
  TPtrArr = Array[0..$1FFFFFF] Of Pointer;

{$IFDEF OS2PC}
Function KCreateFile(PName, Access, Share, Sec, Disp, Flags, Templ : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateFileA';
Function KReadFile(H, Buf, N, PRead, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'ReadFile';
Function KWriteFile(H, Buf, N, PWritten, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'WriteFile';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KGetStdHandle(N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetStdHandle';
Function KSetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS' Name 'SetStdHandle';
Function KGetFileAttributes(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileAttributesA';
Function KSetFileAttributes(PName, A : LongInt) : LongInt; External 'DOSCALLS' Name 'SetFileAttributesA';
Function KSetFilePointer(H, Dist, PHigh, Method : LongInt) : LongInt; External 'DOSCALLS' Name 'SetFilePointer';
Function KGetFileSize(H, PHigh : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileSize';
Function KDeleteFile(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'DeleteFileA';
Function KMoveFile(PSrc, PDst : LongInt) : LongInt; External 'DOSCALLS' Name 'MoveFileA';
Function KCreateDirectory(PName, Sec : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateDirectoryA';
Function KRemoveDirectory(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'RemoveDirectoryA';
Function KGetCurrentDirectory(N, Buf : LongInt) : LongInt; External 'DOSCALLS' Name 'GetCurrentDirectoryA';
Function KSetCurrentDirectory(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'SetCurrentDirectoryA';
Function KGetFullPathName(PName, N, Buf, PFile : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFullPathNameA';
Function KGetLastError : LongInt; External 'DOSCALLS' Name 'GetLastError';
Function KCreateProcess(App, Cmd, PAttr, TAttr, Inherit, Flags, Env, Dir, SInfo, PInfo : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateProcessA';
Function KWaitForSingleObject(H, Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'WaitForSingleObject';
Function KGetExitCodeProcess(H, PCode : LongInt) : LongInt; External 'DOSCALLS' Name 'GetExitCodeProcess';
Function KGetEnvironmentVariable(PName, Buf, Size : LongInt) : LongInt; External 'DOSCALLS' Name 'GetEnvironmentVariableA';
Function KSetEnvironmentVariable(N, V : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEnvironmentVariableA';
Function KGetEnvironmentStrings : LongInt; External 'DOSCALLS' Name 'GetEnvironmentStringsA';
Function KFindFirst(PName, PData : LongInt) : LongInt; External 'DOSCALLS' Name 'FindFirstFileA';
Function KFindNext(H, PData : LongInt) : LongInt; External 'DOSCALLS' Name 'FindNextFileA';
Function KFindClose(H : LongInt) : LongInt; External 'DOSCALLS' Name 'FindClose';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KSleep(Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'Sleep';
Function KGetLocalTime(P : LongInt) : LongInt; External 'DOSCALLS' Name 'GetLocalTime';
Function KGetCommandLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
Function KGetModuleFileName(H, Buf, N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetModuleFileNameA';
Function KGetCurrentProcessId : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';
{$ENDIF}

Var
  ZBufs : Array[0..3, 0..1023] Of Char;
  ZBufN : LongInt;
  EnvList : TStrArr;           { Linux : environnement des fils }
  StdOutIsTTY, StdErrIsTTY, StdInIsTTY : Boolean;
  ExePath : AnsiString;        { chemin de ce programme }
  SpawnErrFile : AnsiString;   { sortie d'erreur du prochain processus ('*' : avec la sortie) }
  OuterOut : AnsiString;       { OS2-Zero : fichier ou notre sortie standard est redirigee (par un
                                 parent Zero Perl ou Zero CPAN, variable ZPERL_STDOUT) }
  OuterOutH : LongInt;         { poignee rouverte sur OuterOut apres un fils redirige }
  StdInAfterCR : Boolean;      { ReadStdLine : la ligne precedente finissait par CR }

{ copie ASCIIZ d'une chaine dans un des quatre tampons tournants ; rend
  son adresse (les appels du noyau recoivent des adresses 32 bits) }
Function ZStr(Const S : AnsiString) : PtrInt;
Var K, N : LongInt;
Begin
  ZBufN := (ZBufN + 1) And 3;
  N := Length(S);
  If N > 1023 Then N := 1023;
  For K := 1 To N Do ZBufs[ZBufN][K - 1] := S[K];
  ZBufs[ZBufN][N] := #0;
  Result := PtrInt(@ZBufs[ZBufN][0]);
End;

{ chaine ASCIIZ a l'adresse A }
Function FromZ(A : PtrInt) : AnsiString;
Var P : PChar; N : LongInt;
Begin
  Result := '';
  If A = 0 Then Exit;
  P := PChar(Pointer(A));
  N := 0;
  While P[N] <> #0 Do Inc(N);
  SetLength(Result, N);
  If N > 0 Then Move(P^, Result[1], N);
End;

{$IFDEF OS2PC}
Type
  TFindData = Record
    Attr : LongInt;
    T1, T2, T3, T4, T5, T6 : LongInt;
    SizeHi, SizeLo, R0, R1 : LongInt;
    Name : Array[0..259] Of Char;
    Alt : Array[0..13] Of Char;
  End;
{$ENDIF}

{ ---- sorties ---- }

Procedure OutRaw(Fd : LongInt; Const S : AnsiString);
{$IFDEF OS2PC}
Var H, W, K, N : LongInt; T : AnsiString;
{$ENDIF}
Begin
  If Length(S) = 0 Then Exit;
{$IFDEF OS2PC}
  If Fd = 2 Then H := KGetStdHandle(-12) Else H := KGetStdHandle(-11);
  W := 0;
  { la fenetre OS/2 (et CMD.EXE) attend CR LF : un LF seul descendrait
    d'une ligne sans revenir a la colonne 0 }
  N := 0;
  For K := 1 To Length(S) Do
    If (S[K] = #10) And ((K = 1) Or (S[K - 1] <> #13)) Then Inc(N);
  If N = 0 Then
  Begin
    KWriteFile(H, LongInt(Pointer(S)), Length(S), LongInt(@W), 0);
    Exit;
  End;
  SetLength(T, Length(S) + N);
  N := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = #10) And ((K = 1) Or (S[K - 1] <> #13)) Then
    Begin
      Inc(N);
      T[N] := #13;
    End;
    Inc(N);
    T[N] := S[K];
  End;
  KWriteFile(H, LongInt(@T[1]), Length(T), LongInt(@W), 0);
{$ELSE}
  fpWrite(Fd, S[1], Length(S));
{$ENDIF}
End;

Function DetectTTY(Fd : LongInt) : Boolean;
Begin
{$IFDEF OS2PC}
  { le noyau ne dit pas si la sortie standard est redirigee : on la
    suppose sur la console (l'entree : SetFilePointer echoue sur le
    clavier) }
  If Fd = 0 Then Result := KSetFilePointer(KGetStdHandle(-10), 0, 0, 1) = -1
  Else Result := True;
{$ELSE}
  Result := IsATTY(Fd) = 1;
{$ENDIF}
End;

{ lit une ligne de l'entree standard (sans la fin de ligne) ; False a la fin }
Function ReadStdLine(Var S : AnsiString) : Boolean;
Var C : Char; N : LongInt;
{$IFDEF OS2PC}
    H, Got : LongInt;
{$ENDIF}
Begin
  S := '';
  Result := False;
{$IFDEF OS2PC}
  H := KGetStdHandle(-10);
{$ENDIF}
  While True Do
  Begin
{$IFDEF OS2PC}
    Got := 0;
    If KReadFile(H, LongInt(@C), 1, LongInt(@Got), 0) = 0 Then Got := 0;
    N := Got;
{$ELSE}
    N := fpRead(0, C, 1);
{$ENDIF}
    If N <= 0 Then
    Begin
      Result := Length(S) > 0;
      Exit;
    End;
    { CR LF : le LF qui suit un CR deja rendu comme fin de ligne n'est pas
      une ligne vide de plus (console serie, fichiers DOS) }
    If (C = #10) And StdInAfterCR And (S = '') Then
    Begin
      StdInAfterCR := False;
      Continue;
    End;
    StdInAfterCR := False;
    Result := True;
    If C = #10 Then Break;
    If C <> #13 Then S := S + C
    Else If IS_OS2 Then
    Begin
      StdInAfterCR := True;
      Break;
    End;
  End;
End;

{ ---- temps ---- }

Function TickMs : Int64;
{$IFNDEF OS2PC}
Var Tv : TTimeVal;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Result := KGetTickCount;
{$ELSE}
  fpGetTimeOfDay(@Tv, Nil);
  Result := Int64(Tv.tv_sec) * 1000 + Tv.tv_usec Div 1000;
{$ENDIF}
End;

Procedure SleepMs(Ms : LongInt);
Begin
{$IFDEF OS2PC}
  KSleep(Ms);
{$ELSE}
  fpSelect(0, Nil, Nil, Nil, Ms);
{$ENDIF}
End;

{ jours depuis le 1970-01-01 }
Function DaysFromCivil(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  If Y >= 0 Then Era := Y Div 400 Else Era := (Y - 399) Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Doy := (153 * (M - 3) + 2) Div 5 + D - 1
  Else Doy := (153 * (M + 9) + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  Result := Era * 146097 + Doe - 719468;
End;

{ millisecondes depuis 1970 (UTC ; OS2-Zero : l'horloge est prise comme UTC) }
Function UnixMs : Int64;
{$IFDEF OS2PC}
Var T : Array[0..7] Of Word;
{$ELSE}
Var Tv : TTimeVal;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  KGetLocalTime(LongInt(@T[0]));
  Result := Int64(DaysFromCivil(T[0], T[1], T[3])) * 86400000 +
    Int64(T[4]) * 3600000 + Int64(T[5]) * 60000 + Int64(T[6]) * 1000 + T[7];
{$ELSE}
  fpGetTimeOfDay(@Tv, Nil);
  Result := Int64(Tv.tv_sec) * 1000 + Tv.tv_usec Div 1000;
{$ENDIF}
End;

{ ---- fichiers ---- }

Function FileRead(Const Path : AnsiString; Var Data : AnsiString) : Boolean;
Var H, N, Got, Total : LongInt;
{$IFNDEF OS2PC}
    St : Stat;
{$ENDIF}
Begin
  Result := False;
  Data := '';
{$IFDEF OS2PC}
  H := KCreateFile(ZStr(Path), LongInt($80000000), 1, 0, 3, 0, 0);
  If H = -1 Then Exit;
  N := KGetFileSize(H, 0);
  If N < 0 Then N := 0;
  SetLength(Data, N);
  Total := 0;
  While Total < N Do
  Begin
    Got := 0;
    If KReadFile(H, LongInt(@Data[Total + 1]), N - Total, LongInt(@Got), 0) = 0 Then Break;
    If Got <= 0 Then Break;
    Total := Total + Got;
  End;
  KCloseHandle(H);
  If Total < N Then SetLength(Data, Total);
{$ELSE}
  H := fpOpen(Path, O_RDONLY);
  If H < 0 Then Exit;
  If fpFStat(H, St) <> 0 Then
  Begin
    fpClose(H);
    Exit;
  End;
  If (St.st_mode And S_IFMT) = S_IFDIR Then
  Begin
    fpClose(H);
    Exit;
  End;
  N := St.st_size;
  SetLength(Data, N);
  Total := 0;
  While Total < N Do
  Begin
    Got := fpRead(H, Data[Total + 1], N - Total);
    If Got <= 0 Then Break;
    Total := Total + Got;
  End;
  fpClose(H);
  If Total < N Then SetLength(Data, Total);
{$ENDIF}
  Result := True;
End;

Function FileWrite(Const Path, Data : AnsiString) : Boolean;
Var H, W, Total, N : LongInt;
Begin
  Result := False;
{$IFDEF OS2PC}
  H := KCreateFile(ZStr(Path), LongInt($40000000), 0, 0, 2, $80, 0);
  If H = -1 Then Exit;
  Total := 0;
  N := Length(Data);
  While Total < N Do
  Begin
    W := 0;
    If KWriteFile(H, LongInt(Pointer(Data)) + Total, N - Total, LongInt(@W), 0) = 0 Then Break;
    If W <= 0 Then Break;
    Total := Total + W;
  End;
  KCloseHandle(H);
{$ELSE}
  H := fpOpen(Path, O_WRONLY Or O_CREAT Or O_TRUNC, 420);
  If H < 0 Then Exit;
  Total := 0;
  N := Length(Data);
  While Total < N Do
  Begin
    W := fpWrite(H, Data[Total + 1], N - Total);
    If W <= 0 Then Break;
    Total := Total + W;
  End;
  fpClose(H);
{$ENDIF}
  Result := Total = Length(Data);
End;

{ 0 : absent, 1 : fichier, 2 : repertoire, 3 : lien symbolique (Linux) }
Function PathKind(Const Path : AnsiString) : LongInt;
Var A : LongInt;
{$IFNDEF OS2PC}
    St : Stat;
{$ENDIF}
Begin
  Result := 0;
  If Path = '' Then Exit;
{$IFDEF OS2PC}
  A := KGetFileAttributes(ZStr(Path));
  If A = -1 Then Exit;
  If (A And $10) <> 0 Then Result := 2 Else Result := 1;
{$ELSE}
  A := 0;
  If fpLStat(Path, St) <> 0 Then Exit;
  If (St.st_mode And S_IFMT) = S_IFLNK Then
  Begin
    Result := 3;
    Exit;
  End;
  If (St.st_mode And S_IFMT) = S_IFDIR Then Result := 2 Else Result := 1;
{$ENDIF}
End;

Function FileExists(Const Path : AnsiString) : Boolean;
Var K : LongInt;
{$IFNDEF OS2PC}
    St : Stat;
{$ENDIF}
Begin
  K := PathKind(Path);
{$IFNDEF OS2PC}
  If K = 3 Then
  Begin
    If fpStat(Path, St) = 0 Then K := 1 + Ord((St.st_mode And S_IFMT) = S_IFDIR);
  End;
{$ENDIF}
  Result := K = 1;
End;

Function DirExists(Const Path : AnsiString) : Boolean;
Var K : LongInt;
{$IFNDEF OS2PC}
    St : Stat;
{$ENDIF}
Begin
  K := PathKind(Path);
{$IFNDEF OS2PC}
  If K = 3 Then
  Begin
    If fpStat(Path, St) = 0 Then K := 1 + Ord((St.st_mode And S_IFMT) = S_IFDIR);
  End;
{$ENDIF}
  Result := K = 2;
End;

Function PathExists(Const Path : AnsiString) : Boolean;
Begin
  Result := PathKind(Path) <> 0;
End;

Function MakeDir(Const Path : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KCreateDirectory(ZStr(Path), 0) <> 0;
{$ELSE}
  Result := fpMkdir(Path, 493) = 0;
{$ENDIF}
End;

Function RemoveFile(Const Path : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  KSetFileAttributes(ZStr(Path), $80);
  Result := KDeleteFile(ZStr(Path)) <> 0;
{$ELSE}
  Result := fpUnlink(Path) = 0;
{$ENDIF}
End;

Function RemoveDir(Const Path : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KRemoveDirectory(ZStr(Path)) <> 0;
{$ELSE}
  Result := fpRmdir(Path) = 0;
{$ENDIF}
End;

Function RenamePath(Const A, B : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KMoveFile(ZStr(A), ZStr(B)) <> 0;
{$ELSE}
  Result := fpRename(A, B) = 0;
{$ENDIF}
End;

{ contenu d'un repertoire (sans . ni ..) ; Kinds : 1 fichier, 2 repertoire,
  3 lien }
Function ListDir(Const Path : AnsiString; Var Names : TStrArr; Var Kinds : TIntArr) : Boolean;
Var N : LongInt; Nm : AnsiString;
{$IFDEF OS2PC}
    Fd : TFindData; H : LongInt;
{$ELSE}
    D : PDir; E : PDirent; St : Stat;
{$ENDIF}
Begin
  SetLength(Names, 0);
  SetLength(Kinds, 0);
  N := 0;
  Result := False;
{$IFDEF OS2PC}
  FillChar(Fd, SizeOf(Fd), 0);
  If (Path <> '') And (Path[Length(Path)] = '\') Then H := KFindFirst(ZStr(Path + '*'), LongInt(@Fd))
  Else H := KFindFirst(ZStr(Path + '\*'), LongInt(@Fd));
  If H = -1 Then
  Begin
    Result := DirExists(Path);
    Exit;
  End;
  Repeat
    Nm := FromZ(LongInt(@Fd.Name[0]));
    If (Nm <> '.') And (Nm <> '..') And (Nm <> '') Then
    Begin
      SetLength(Names, N + 1);
      SetLength(Kinds, N + 1);
      Names[N] := Nm;
      If (Fd.Attr And $10) <> 0 Then Kinds[N] := 2 Else Kinds[N] := 1;
      Inc(N);
    End;
    FillChar(Fd, SizeOf(Fd), 0);
  Until KFindNext(H, LongInt(@Fd)) = 0;
  KFindClose(H);
{$ELSE}
  D := fpOpenDir(Path);
  If D = Nil Then Exit;
  E := fpReadDir(D^);
  While E <> Nil Do
  Begin
    Nm := FromZ(PtrInt(@E^.d_name[0]));
    If (Nm <> '.') And (Nm <> '..') Then
    Begin
      SetLength(Names, N + 1);
      SetLength(Kinds, N + 1);
      Names[N] := Nm;
      Kinds[N] := 1;
      If fpLStat(Path + '/' + Nm, St) = 0 Then
      Begin
        If (St.st_mode And S_IFMT) = S_IFDIR Then Kinds[N] := 2
        Else If (St.st_mode And S_IFMT) = S_IFLNK Then Kinds[N] := 3;
      End;
      Inc(N);
    End;
    E := fpReadDir(D^);
  End;
  fpCloseDir(D^);
{$ENDIF}
  Result := True;
End;

Function GetCwd : AnsiString;
{$IFDEF OS2PC}
Var Buf : Array[0..511] Of Char;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Buf[0] := #0;
  KGetCurrentDirectory(500, LongInt(@Buf[0]));
  Result := FromZ(LongInt(@Buf[0]));
{$ELSE}
  Result := fpGetCwd;
{$ENDIF}
End;

Function SetCwd(Const P : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KSetCurrentDirectory(ZStr(P)) <> 0;
{$ELSE}
  Result := fpChdir(P) = 0;
{$ENDIF}
End;

{ lien symbolique (Linux) ; OS2-Zero n'en a pas : False }
Function MakeSymlink(Const Target, Link : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := False;
{$ELSE}
  Result := fpSymlink(PChar(Target), PChar(Link)) = 0;
{$ENDIF}
End;

Function ReadLinkTarget(Const Link : AnsiString) : AnsiString;
Begin
{$IFDEF OS2PC}
  Result := '';
{$ELSE}
  Result := fpReadLink(Link);
{$ENDIF}
End;

Procedure MakeExecutable(Const Path : AnsiString);
{$IFNDEF OS2PC}
Var St : Stat;
{$ENDIF}
Begin
{$IFNDEF OS2PC}
  If fpStat(Path, St) = 0 Then fpChmod(Path, (St.st_mode And 4095) Or 73);
{$ENDIF}
End;

Function IsExecutableFile(Const Path : AnsiString) : Boolean;
{$IFNDEF OS2PC}
Var St : Stat;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Result := FileExists(Path);
{$ELSE}
  Result := (fpStat(Path, St) = 0) And ((St.st_mode And 73) <> 0);
{$ENDIF}
End;

{ ---- environnement ---- }

Function GetEnvVar(Const Name : AnsiString) : AnsiString;
Var K, L : LongInt;
{$IFDEF OS2PC}
    Buf : Array[0..1023] Of Char; N : LongInt;
{$ENDIF}
Begin
  Result := '';
{$IFDEF OS2PC}
  Buf[0] := #0;
  N := KGetEnvironmentVariable(ZStr(Name), LongInt(@Buf[0]), 1000);
  If (N > 0) And (N < 1000) Then Result := FromZ(LongInt(@Buf[0]));
  K := 0; L := 0;
{$ELSE}
  L := Length(Name);
  For K := 0 To High(EnvList) Do
    If (Length(EnvList[K]) > L) And (EnvList[K][L + 1] = '=') And
       (Copy(EnvList[K], 1, L) = Name) Then
    Begin
      Result := Copy(EnvList[K], L + 2, Length(EnvList[K]));
      Exit;
    End;
{$ENDIF}
End;

Function HasEnvVar(Const Name : AnsiString) : Boolean;
Var K, L : LongInt;
{$IFDEF OS2PC}
    Buf : Array[0..7] Of Char;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Result := KGetEnvironmentVariable(ZStr(Name), LongInt(@Buf[0]), 4) > 0;
  K := 0; L := 0;
{$ELSE}
  Result := False;
  L := Length(Name);
  For K := 0 To High(EnvList) Do
    If (Length(EnvList[K]) > L) And (EnvList[K][L + 1] = '=') And
       (Copy(EnvList[K], 1, L) = Name) Then Result := True;
{$ENDIF}
End;

{ OS2-Zero : l'environnement est celui du systeme (les programmes lances
  ensuite le recoivent) ; Value vide : supprimer }
Procedure SetEnvVar(Const Name, Value : AnsiString);
Var K, L, N : LongInt;
Begin
{$IFDEF OS2PC}
  If Value = '' Then KSetEnvironmentVariable(ZStr(Name), 0)
  Else KSetEnvironmentVariable(ZStr(Name), ZStr(Value));
  K := 0; L := 0; N := 0;
{$ELSE}
  L := Length(Name);
  N := Length(EnvList);
  For K := 0 To N - 1 Do
    If (Length(EnvList[K]) > L) And (EnvList[K][L + 1] = '=') And
       (Copy(EnvList[K], 1, L) = Name) Then
    Begin
      If Value = '' Then
      Begin
        EnvList[K] := EnvList[N - 1];
        SetLength(EnvList, N - 1);
      End
      Else EnvList[K] := Name + '=' + Value;
      Exit;
    End;
  If Value = '' Then Exit;
  SetLength(EnvList, N + 1);
  EnvList[N] := Name + '=' + Value;
{$ENDIF}
End;

{ noms des variables de l'environnement }
Function EnvNames : TStrArr;
Var K, N, P : LongInt; S : AnsiString;
{$IFDEF OS2PC}
    A : LongInt;
{$ENDIF}
Begin
  SetLength(Result, 0);
  N := 0;
{$IFDEF OS2PC}
  A := KGetEnvironmentStrings;
  If A = 0 Then Exit;
  While PChar(Pointer(A))^ <> #0 Do
  Begin
    S := FromZ(A);
    A := A + Length(S) + 1;
    P := Pos('=', S);
    If P > 1 Then
    Begin
      SetLength(Result, N + 1);
      Result[N] := Copy(S, 1, P - 1);
      Inc(N);
    End;
  End;
  K := 0;
{$ELSE}
  For K := 0 To High(EnvList) Do
  Begin
    S := EnvList[K];
    P := Pos('=', S);
    If P > 1 Then
    Begin
      SetLength(Result, N + 1);
      Result[N] := Copy(S, 1, P - 1);
      Inc(N);
    End;
  End;
{$ENDIF}
End;

Procedure InitEnv;
{$IFNDEF OS2PC}
Var P : PPChar; N : LongInt;
{$ENDIF}
Begin
{$IFNDEF OS2PC}
  N := 0;
  P := envp;
  While (P <> Nil) And (P^ <> Nil) Do
  Begin
    SetLength(EnvList, N + 1);
    EnvList[N] := AnsiString(P^);
    Inc(N);
    Inc(P);
  End;
{$ENDIF}
End;

{ ---- processus ---- }

{$IFNDEF OS2PC}
Function MakeArgv(Const Args : TStrArr) : PPChar;
Var K : LongInt; P : PPChar;
Begin
  GetMem(P, (Length(Args) + 1) * SizeOf(PChar));
  For K := 0 To High(Args) Do P[K] := StrNew(PChar(Args[K]));
  P[Length(Args)] := Nil;
  Result := P;
End;

{ lance Args[0] (chemin) avec ses arguments ; OutFile <> '' : sortie
  standard redirigee dans ce fichier ; rend le code de sortie }
Function WhichProg(Const Name : AnsiString) : AnsiString; Forward;

Function SpawnWait(Const Args : TStrArr; Const Cwd, OutFile, InFile : AnsiString) : LongInt;
Var Pid, St, Fd : LongInt; Av, Ev : PPChar; A : TStrArr; W : AnsiString;
Begin
  Result := 127;
  A := Copy(Args, 0, Length(Args));
  If Length(A) = 0 Then Exit;
  { argv[0] reste le nom donne (ex. "sh"), comme child_process de node }
  W := A[0];
  If Pos('/', W) = 0 Then W := WhichProg(W);
  If W = '' Then W := A[0];
  Av := MakeArgv(A);
  Ev := MakeArgv(EnvList);
  Pid := fpFork;
  If Pid = 0 Then
  Begin
    If Cwd <> '' Then fpChdir(Cwd);
    If OutFile <> '' Then
    Begin
      Fd := fpOpen(OutFile, O_WRONLY Or O_CREAT Or O_TRUNC, 420);
      If Fd >= 0 Then
      Begin
        fpDup2(Fd, 1);
        fpClose(Fd);
      End;
    End;
    If SpawnErrFile = '*' Then fpDup2(1, 2)
    Else If SpawnErrFile <> '' Then
    Begin
      Fd := fpOpen(SpawnErrFile, O_WRONLY Or O_CREAT Or O_TRUNC, 420);
      If Fd >= 0 Then
      Begin
        fpDup2(Fd, 2);
        fpClose(Fd);
      End;
    End;
    If InFile <> '' Then
    Begin
      Fd := fpOpen(InFile, O_RDONLY);
      If Fd >= 0 Then
      Begin
        fpDup2(Fd, 0);
        fpClose(Fd);
      End;
    End;
    fpExecve(PChar(W), Av, Ev);
    fpExit(127);
  End;
  If Pid < 0 Then Exit;
  St := 0;
  fpWaitPid(Pid, St, 0);
  If WIFEXITED(St) Then Result := WEXITSTATUS(St)
  Else Result := 128 + (St And $7F);
End;
{$ENDIF}

{ cherche un programme dans PATH (Linux : bit x ; OS2-Zero : .EXE .CMD) }
Function WhichProg(Const Name : AnsiString) : AnsiString;
Var P, D : AnsiString; K : LongInt;
Begin
  Result := '';
  If (Pos('/', Name) > 0) Or (Pos('\', Name) > 0) Then
  Begin
    If FileExists(Name) Then Result := Name;
    Exit;
  End;
  P := GetEnvVar('PATH');
{$IFDEF OS2PC}
  P := '.;' + P + ';';
{$ELSE}
  P := P + ':';
{$ENDIF}
  While P <> '' Do
  Begin
{$IFDEF OS2PC}
    K := Pos(';', P);
{$ELSE}
    K := Pos(':', P);
{$ENDIF}
    D := Copy(P, 1, K - 1);
    Delete(P, 1, K);
    If D = '' Then Continue;
    If (D[Length(D)] <> '/') And (D[Length(D)] <> '\') Then D := D + DIRSEP;
{$IFDEF OS2PC}
    If FileExists(D + Name) And (Pos('.', Name) > 0) Then
    Begin
      Result := D + Name;
      Exit;
    End;
    If FileExists(D + Name + '.EXE') Then
    Begin
      Result := D + Name + '.EXE';
      Exit;
    End;
    If FileExists(D + Name + '.CMD') Then
    Begin
      Result := D + Name + '.CMD';
      Exit;
    End;
{$ELSE}
    If IsExecutableFile(D + Name) And Not DirExists(D + Name) Then
    Begin
      Result := D + Name;
      Exit;
    End;
{$ENDIF}
  End;
End;

{$IFDEF OS2PC}
{ lance la ligne de commande Cmd (programme .EXE) dans Cwd ; OutFile :
  sortie standard redirigee ; rend le code de sortie (-1 : impossible) }
{ OS2-Zero : GetStdHandle(-11) rend toujours la console, meme quand la
  sortie standard du processus est redirigee ; apres un fils redirige,
  SetStdHandle(-11, console) perdrait donc la redirection que nous avait
  donnee notre parent (fil de test lance par le harnais de CPAN qui
  appelle lui-meme open3, system avec >, ``...). Le parent Zero Perl ou
  Zero CPAN publie le fichier dans ZPERL_STDOUT ("chemin*tic") juste avant
  de lancer le fils ; le fils le lit au demarrage (InitPlatform) et, apres
  ses propres fils rediriges, rouvre ce fichier en ajout au lieu de revenir
  a la console. Le tic (GetTickCount) ecarte une valeur perimee (parent
  interrompu). }
Function KFullPath(Const S : AnsiString) : AnsiString;
Var B : Array[0..511] Of Char; N : LongInt;
Begin
  N := KGetFullPathName(ZStr(S), 512, LongInt(@B[0]), 0);
  If (N <= 0) Or (N >= 512) Then Result := S
  Else
  Begin
    SetLength(Result, N);
    Move(B[0], Pointer(Result)^, N);
  End;
End;

Procedure InitOuterOut;
Var V : AnsiString; P, T, E : LongInt;
Begin
  OuterOut := '';
  OuterOutH := -1;
  V := GetEnvVar('ZPERL_STDOUT');
  P := Pos('*', V);
  If P = 0 Then Exit;
  Val(Copy(V, P + 1, 12), T, E);
  If E <> 0 Then Exit;
  If Abs(KGetTickCount - T) > 60000 Then Exit;
  OuterOut := Copy(V, 1, P - 1);
End;

{ remettre la sortie standard ou elle etait avant un fils redirige }
Procedure RestoreStdOut;
Var H : LongInt;
Begin
  If OuterOut = '' Then
  Begin
    KSetStdHandle(-11, KGetStdHandle(-11));
    Exit;
  End;
  H := KCreateFile(ZStr(OuterOut), LongInt($40000000), 3, 0, 3, $80, 0);
  If H = -1 Then
  Begin
    KSetStdHandle(-11, KGetStdHandle(-11));
    Exit;
  End;
  KSetFilePointer(H, 0, 0, 2);
  KSetStdHandle(-11, H);
  If OuterOutH <> -1 Then KCloseHandle(OuterOutH);
  OuterOutH := H;
End;

Function RunCmdLine(Const Cmd, Cwd, OutFile, InFile : AnsiString) : LongInt;
Var PInfo : Array[0..3] Of LongInt; SInfo : Array[0..16] Of LongInt;
    Code, H, HI, HE, Old, SavOut, SavIn, SavErr : LongInt; Line, Pub : AnsiString;
Begin
  Result := -1;
  Line := Cmd;
  If Length(Line) > 255 Then Line := Copy(Line, 1, 255);
  FillChar(PInfo, SizeOf(PInfo), 0);
  FillChar(SInfo, SizeOf(SInfo), 0);
  SInfo[0] := 68;
  H := -1;
  SavOut := KGetStdHandle(-11);
  SavIn := KGetStdHandle(-10);
  If OutFile <> '' Then
  Begin
    H := KCreateFile(ZStr(OutFile), LongInt($40000000), 3, 0, 2, $80, 0);
    If H <> -1 Then KSetStdHandle(-11, H);
  End;
  Pub := '';
  If H <> -1 Then
  Begin
    Str(KGetTickCount, Pub);
    Pub := KFullPath(OutFile) + '*' + Pub;
    KSetEnvironmentVariable(ZStr('ZPERL_STDOUT'), ZStr(Pub));
  End
  Else KSetEnvironmentVariable(ZStr('ZPERL_STDOUT'), 0);
  HE := -1;
  SavErr := KGetStdHandle(-12);
  If SpawnErrFile = '*' Then
  Begin
    If H <> -1 Then KSetStdHandle(-12, H);
  End
  Else If SpawnErrFile <> '' Then
  Begin
    HE := KCreateFile(ZStr(SpawnErrFile), LongInt($40000000), 0, 0, 2, $80, 0);
    If HE <> -1 Then KSetStdHandle(-12, HE);
  End;
  HI := -1;
  If InFile <> '' Then
  Begin
    HI := KCreateFile(ZStr(InFile), LongInt($80000000), 1, 0, 3, 0, 0);
    If HI <> -1 Then KSetStdHandle(-10, HI);
  End;
  If Cwd <> '' Then Old := KCreateProcess(0, ZStr(Line), 0, 0, 1, 0, 0, ZStr(Cwd), LongInt(@SInfo[0]), LongInt(@PInfo[0]))
  Else Old := KCreateProcess(0, ZStr(Line), 0, 0, 1, 0, 0, 0, LongInt(@SInfo[0]), LongInt(@PInfo[0]));
  If Old <> 0 Then
  Begin
    KWaitForSingleObject(PInfo[0], -1);
    Code := 0;
    KGetExitCodeProcess(PInfo[0], LongInt(@Code));
    KCloseHandle(PInfo[0]);
    Result := Code;
  End;
  KSetEnvironmentVariable(ZStr('ZPERL_STDOUT'), 0);
  If H <> -1 Then
  Begin
    SavOut := 0;
    RestoreStdOut;
    KCloseHandle(H);
  End;
  If HI <> -1 Then
  Begin
    KSetStdHandle(-10, SavIn);
    KCloseHandle(HI);
  End;
  If SpawnErrFile <> '' Then KSetStdHandle(-12, SavErr);
  If HE <> -1 Then KCloseHandle(HE);
End;
{$ENDIF}

{ argument entre guillemets pour une ligne de commande d'OS/2 (ou de sh) }
Function QuoteArg(Const S : AnsiString) : AnsiString;
Var K : LongInt; Need : Boolean;
Begin
{$IFDEF OS2PC}
  Need := (S = '') Or (Pos(' ', S) > 0) Or (Pos(#9, S) > 0) Or (Pos('&', S) > 0) Or
    (Pos('|', S) > 0) Or (Pos('<', S) > 0) Or (Pos('>', S) > 0);
  If Need Then Result := '"' + S + '"' Else Result := S;
  K := 0;
{$ELSE}
  Need := S = '';
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '_', '-', '.', '/', ':', '=', '@', '%', '+', ',']) Then Need := True;
  If Not Need Then
  Begin
    Result := S;
    Exit;
  End;
  Result := '''';
  For K := 1 To Length(S) Do
    If S[K] = '''' Then Result := Result + '''\'''''
    Else Result := Result + S[K];
  Result := Result + '''';
{$ENDIF}
End;

{ execute une commande par l'interpreteur (OS2-Zero : Shell /C ; Linux :
  Shell -c) ; rend le code de sortie }
Function RunShell(Const Shell, Cmd, Cwd : AnsiString) : LongInt;
{$IFNDEF OS2PC}
Var A : TStrArr; Sh : AnsiString;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Result := RunCmdLine(Shell + ' /C ' + Cmd, Cwd, '', '');
{$ELSE}
  Sh := Shell;
  If Sh = '' Then Sh := 'sh';
  SetLength(A, 3);
  A[0] := Sh; A[1] := '-c'; A[2] := Cmd;
  Result := SpawnWait(A, Cwd, '', '');
{$ENDIF}
End;

{ lance un programme avec des arguments ; OutFile : sortie capturee }
Function RunProg(Const Prog : AnsiString; Const Args : TStrArr; Const Cwd, OutFile : AnsiString) : LongInt;
Var K : LongInt;
{$IFDEF OS2PC}
    Line : AnsiString;
{$ELSE}
    A : TStrArr;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Line := QuoteArg(Prog);
  For K := 0 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
  Result := RunCmdLine(Line, Cwd, OutFile, '');
{$ELSE}
  SetLength(A, Length(Args) + 1);
  A[0] := Prog;
  For K := 0 To High(Args) Do A[K + 1] := Args[K];
  Result := SpawnWait(A, Cwd, OutFile, '');
{$ENDIF}
End;

{ arguments du programme : OS2-Zero : decoupe de GetCommandLineA (guillemets
  comme sous Windows) ; Linux : argv }
Function ProgramArgs : TStrArr;
Var N, K : LongInt;
{$IFDEF OS2PC}
    L, Cur : AnsiString; InQ, Have : Boolean;
{$ENDIF}
Begin
  SetLength(Result, 0);
  N := 0;
{$IFDEF OS2PC}
  L := FromZ(KGetCommandLine);
  { sauter le nom du programme }
  K := 1;
  While (K <= Length(L)) And (L[K] = ' ') Do Inc(K);
  If (K <= Length(L)) And (L[K] = '"') Then
  Begin
    Inc(K);
    While (K <= Length(L)) And (L[K] <> '"') Do Inc(K);
    Inc(K);
  End
  Else
    While (K <= Length(L)) And (L[K] <> ' ') Do Inc(K);
  Cur := ''; InQ := False; Have := False;
  While K <= Length(L) Do
  Begin
    If (L[K] = '\') And (K < Length(L)) And (L[K + 1] = '"') Then
    Begin
      Cur := Cur + '"'; Have := True;
      Inc(K, 2);
      Continue;
    End;
    If L[K] = '"' Then
    Begin
      InQ := Not InQ; Have := True;
    End
    Else If ((L[K] = ' ') Or (L[K] = #9)) And Not InQ Then
    Begin
      If Have Then
      Begin
        SetLength(Result, N + 1);
        Result[N] := Cur;
        Inc(N);
      End;
      Cur := ''; Have := False;
    End
    Else
    Begin
      Cur := Cur + L[K]; Have := True;
    End;
    Inc(K);
  End;
  If Have Then
  Begin
    SetLength(Result, N + 1);
    Result[N] := Cur;
  End;
{$ELSE}
  For K := 1 To ParamCount Do
  Begin
    SetLength(Result, N + 1);
    Result[N] := ParamStr(K);
    Inc(N);
  End;
{$ENDIF}
End;

Function GetExePath : AnsiString;
{$IFDEF OS2PC}
Var Buf : Array[0..511] Of Char;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Buf[0] := #0;
  KGetModuleFileName(0, LongInt(@Buf[0]), 500);
  Result := FromZ(LongInt(@Buf[0]));
{$ELSE}
  Result := fpReadLink('/proc/self/exe');
  If Result = '' Then Result := ParamStr(0);
{$ENDIF}
End;

Function ProcessId : LongInt;
Begin
{$IFDEF OS2PC}
  Result := KGetCurrentProcessId;
{$ELSE}
  Result := fpGetPid;
{$ENDIF}
End;

{ toutes les exceptions de la virgule flottante masquees : Perl rend Inf et
  NaN au lieu de s'arreter (le runtime d'OS2PC les demasque, mot 1332h) }
{$IFDEF OS2PC}
{ OS2PC rend la chaine unique a chaque ecriture S[i] := (ASTRUNIQUE) }
Procedure UniqueString(Var S : AnsiString);
Begin
End;
{$ENDIF}

Procedure MaskFpu;
{$IFDEF OS2PC}
Var CW : Word;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  CW := $027F;
  Asm
    FLDCW CW
  End;
{$ELSE}
  SetMXCSR(GetMXCSR Or $1F80);
  Set8087CW($027F);
{$ENDIF}
End;

Procedure InitPlatform;
Begin
  MaskFpu;
  InitEnv;
  StdOutIsTTY := DetectTTY(1);
  StdErrIsTTY := DetectTTY(2);
  StdInIsTTY := DetectTTY(0);
  ExePath := GetExePath;
{$IFDEF OS2PC}
  InitOuterOut;
{$ENDIF}
End;
{ ==================================================================== }
{ Partie 2 - Chaines, chemins, encodages                                }

{ ==================================================================== }
{ Partie 2 - Nombres : conversions exactes (d'apres NODE.PAS)          }
{ ==================================================================== }

Function IntToStrA(I : Int64) : AnsiString;
Var S : AnsiString; Neg : Boolean; Buf : Array[0..24] Of Char; P : LongInt; Q : QWord;
Begin
  Neg := I < 0;
  If Neg Then Q := QWord(-I) Else Q := QWord(I);
  P := 24;
  Repeat
    Buf[P] := Chr(48 + (Q Mod 10));
    Q := Q Div 10;
    Dec(P);
  Until Q = 0;
  If Neg Then Begin Buf[P] := '-'; Dec(P); End;
  SetLength(S, 24 - P);
  Move(Buf[P + 1], S[1], 24 - P);
  IntToStrA := S;
End;

Function IntToStr(I : Int64) : AnsiString;
Begin
  Result := IntToStrA(I);
End;

Function UIntToStr(Q : QWord) : AnsiString;
Var Buf : Array[0..24] Of Char; P : LongInt;
Begin
  P := 24;
  Repeat
    Buf[P] := Chr(48 + (Q Mod 10));
    Q := Q Div 10;
    Dec(P);
  Until Q = 0;
  SetLength(Result, 24 - P);
  Move(Buf[P + 1], Result[1], 24 - P);
End;

Var
  PosInf, NegInf, NaNVal : Double;

Function IsInf(D : Double) : Boolean;
Begin
  IsInf := ((PByteArr(@D)^[7] And $7F) = $7F) And (PByteArr(@D)^[6] = $F0) And
    (PByteArr(@D)^[5] = 0) And (PByteArr(@D)^[4] = 0) And (PByteArr(@D)^[3] = 0) And
    (PByteArr(@D)^[2] = 0) And (PByteArr(@D)^[1] = 0) And (PByteArr(@D)^[0] = 0);
End;

Function IsNaN(D : Double) : Boolean;
Begin
  IsNaN := ((PByteArr(@D)^[7] And $7F) = $7F) And ((PByteArr(@D)^[6] And $F0) = $F0) And Not IsInf(D);
End;


{ ---- fichiers ouverts par le programme Perl (open, sysopen, opendir) ---- }

Var
  OsErrNo : LongInt;      { dernier code d'erreur (numeros errno d'UNIX) }

{$IFDEF OS2PC}
{ codes d'erreur du noyau (ceux de Win32) -> errno }
Function MapWinErr(E : LongInt) : LongInt;
Begin
  Case E Of
    2, 3, 15, 18, 53, 67, 161 : Result := 2;     { ENOENT }
    4 : Result := 24;                           { EMFILE }
    5, 32, 33 : Result := 13;                   { EACCES }
    6 : Result := 9;                            { EBADF }
    8, 14 : Result := 12;                       { ENOMEM }
    17 : Result := 18;                          { EXDEV }
    19 : Result := 30;                          { EROFS }
    80, 183 : Result := 17;                     { EEXIST }
    112 : Result := 28;                         { ENOSPC }
    145 : Result := 39;                         { ENOTEMPTY }
    267 : Result := 20;                         { ENOTDIR }
  Else
    If E = 0 Then Result := 0 Else Result := 22; { EINVAL }
  End;
End;
{$ENDIF}

Procedure SetOsErr;
Begin
{$IFDEF OS2PC}
  OsErrNo := MapWinErr(KGetLastError);
{$ELSE}
  OsErrNo := fpgeterrno;
{$ENDIF}
End;

Function ErrText(E : LongInt) : AnsiString;
Begin
  Case E Of
    0 : Result := '';
    1 : Result := 'Operation not permitted';
    2 : Result := 'No such file or directory';
    3 : Result := 'No such process';
    4 : Result := 'Interrupted system call';
    5 : Result := 'Input/output error';
    7 : Result := 'Argument list too long';
    8 : Result := 'Exec format error';
    9 : Result := 'Bad file descriptor';
    10 : Result := 'No child processes';
    11 : Result := 'Resource temporarily unavailable';
    12 : Result := 'Cannot allocate memory';
    13 : Result := 'Permission denied';
    17 : Result := 'File exists';
    18 : Result := 'Invalid cross-device link';
    20 : Result := 'Not a directory';
    21 : Result := 'Is a directory';
    22 : Result := 'Invalid argument';
    24 : Result := 'Too many open files';
    25 : Result := 'Inappropriate ioctl for device';
    28 : Result := 'No space left on device';
    29 : Result := 'Illegal seek';
    30 : Result := 'Read-only file system';
    32 : Result := 'Broken pipe';
    33 : Result := 'Numerical argument out of domain';
    34 : Result := 'Numerical result out of range';
    38 : Result := 'Function not implemented';
    39 : Result := 'Directory not empty';
  Else
    Result := 'Unknown error ' + IntToStr(E);
  End;
End;

{ Mode : 0 lecture, 1 ecriture (vide le fichier), 2 ajout, 3 lecture et
  ecriture d'un fichier existant, 4 lecture et ecriture (vide le fichier),
  5 ajout et lecture ; rend le descripteur ou -1 }
Function OsOpen(Const Path : AnsiString; Mode : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Acc, Disp : LongInt;
{$ELSE}
Var Fl : LongInt;
{$ENDIF}
Begin
  OsErrNo := 0;
{$IFDEF OS2PC}
  Case Mode Of
    0 : Begin Acc := LongInt($80000000); Disp := 3; End;
    1 : Begin Acc := LongInt($40000000); Disp := 2; End;
    2 : Begin Acc := LongInt($40000000); Disp := 4; End;
    3 : Begin Acc := LongInt($C0000000); Disp := 3; End;
    4 : Begin Acc := LongInt($C0000000); Disp := 2; End;
  Else
    Begin Acc := LongInt($C0000000); Disp := 4; End;
  End;
  If (Mode = 0) And DirExists(Path) Then
  Begin
    OsErrNo := 21;
    Result := -1;
    Exit;
  End;
  Result := KCreateFile(ZStr(Path), Acc, 3, 0, Disp, $80, 0);
  If Result = -1 Then SetOsErr
  Else If (Mode = 2) Or (Mode = 5) Then KSetFilePointer(Result, 0, 0, 2);
{$ELSE}
  Case Mode Of
    0 : Fl := O_RDONLY;
    1 : Fl := O_WRONLY Or O_CREAT Or O_TRUNC;
    2 : Fl := O_WRONLY Or O_CREAT Or O_APPEND;
    3 : Fl := O_RDWR;
    4 : Fl := O_RDWR Or O_CREAT Or O_TRUNC;
  Else
    Fl := O_RDWR Or O_CREAT Or O_APPEND;
  End;
  Result := fpOpen(Path, Fl, 438);
  If Result < 0 Then
  Begin
    SetOsErr;
    Result := -1;
  End
  Else If (Mode = 0) And DirExists(Path) Then
  Begin
    fpClose(Result);
    OsErrNo := 21;
    Result := -1;
  End;
{$ENDIF}
End;

Function OsRead(H : LongInt; Buf : Pointer; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Got : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Got := 0;
  If KReadFile(H, LongInt(Buf), N, LongInt(@Got), 0) = 0 Then
  Begin
    SetOsErr;
    If Got <= 0 Then Got := 0;
  End;
  Result := Got;
{$ELSE}
  Result := fpRead(H, Buf^, N);
  If Result < 0 Then
  Begin
    SetOsErr;
    Result := 0;
  End;
{$ENDIF}
End;

Function OsWrite(H : LongInt; Buf : Pointer; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var W, Total : LongInt;
{$ELSE}
Var W, Total : LongInt;
{$ENDIF}
Begin
  Total := 0;
  While Total < N Do
  Begin
{$IFDEF OS2PC}
    W := 0;
    If KWriteFile(H, LongInt(Buf) + Total, N - Total, LongInt(@W), 0) = 0 Then
    Begin
      SetOsErr;
      Break;
    End;
{$ELSE}
    W := fpWrite(H, PByteArr(Buf)^[Total], N - Total);
{$ENDIF}
    If W <= 0 Then Break;
    Total := Total + W;
  End;
  Result := Total;
End;

{ Whence : 0 debut, 1 position courante, 2 fin ; rend la nouvelle position
  ou -1 }
Function OsSeek(H : LongInt; Pos : Int64; Whence : LongInt) : Int64;
Begin
{$IFDEF OS2PC}
  Result := KSetFilePointer(H, LongInt(Pos), 0, Whence);
  If Result = -1 Then SetOsErr;
{$ELSE}
  Result := fpLSeek(H, Pos, Whence);
  If Result < 0 Then
  Begin
    SetOsErr;
    Result := -1;
  End;
{$ENDIF}
End;

Procedure OsClose(H : LongInt);
Begin
{$IFDEF OS2PC}
  KCloseHandle(H);
{$ELSE}
  fpClose(H);
{$ENDIF}
End;

{ descripteurs des entrees et sorties standard }
Function OsStd(N : LongInt) : LongInt;
Begin
{$IFDEF OS2PC}
  Result := KGetStdHandle(-10 - N);
{$ELSE}
  Result := N;
{$ENDIF}
End;

Type
  TStatInfo = Record
    Size : Int64;
    MTime, ATime, CTime : Int64;
    IsDir, ReadOnly, Exec : Boolean;
    Mode : LongInt;
  End;

{$IFDEF OS2PC}
{ FILETIME (centaines de ns depuis 1601) -> secondes depuis 1970 }
Function FtToUnix(Lo, Hi : LongInt) : Int64;
Var Q : Int64;
Begin
  Q := (Int64(LongWord(Hi)) Shl 32) Or Int64(LongWord(Lo));
  If Q = 0 Then Begin Result := 0; Exit; End;
  Result := (Q - 116444736000000000) Div 10000000;
End;
{$ENDIF}

Function OsStat(Const Path : AnsiString; Var St : TStatInfo) : Boolean;
{$IFDEF OS2PC}
Var Fd : TFindData; H, A : LongInt; P : AnsiString;
{$ELSE}
Var S : Stat;
{$ENDIF}
Begin
  FillChar(St, SizeOf(St), 0);
  Result := False;
  OsErrNo := 0;
{$IFDEF OS2PC}
  P := Path;
  While (Length(P) > 3) And ((P[Length(P)] = '\') Or (P[Length(P)] = '/')) Do SetLength(P, Length(P) - 1);
  A := KGetFileAttributes(ZStr(P));
  If A = -1 Then
  Begin
    OsErrNo := 2;
    Exit;
  End;
  St.IsDir := (A And $10) <> 0;
  St.ReadOnly := (A And 1) <> 0;
  If St.IsDir Then St.Mode := $41ED Else If St.ReadOnly Then St.Mode := $8124 Else St.Mode := $81A4;
  If (Length(P) > 4) Then
  Begin
    A := Length(P);
    If (Copy(P, A - 3, 4) = '.EXE') Or (Copy(P, A - 3, 4) = '.exe') Or (Copy(P, A - 3, 4) = '.CMD') Or
       (Copy(P, A - 3, 4) = '.cmd') Or (Copy(P, A - 3, 4) = '.COM') Or (Copy(P, A - 3, 4) = '.BAT') Then
    Begin
      St.Exec := True;
      St.Mode := St.Mode Or $49;
    End;
  End;
  If St.IsDir Then St.Exec := True;
  FillChar(Fd, SizeOf(Fd), 0);
  If Length(P) > 3 Then
  Begin
    H := KFindFirst(ZStr(P), LongInt(@Fd));
    If H <> -1 Then
    Begin
      KFindClose(H);
      St.Size := (Int64(LongWord(Fd.SizeHi)) Shl 32) Or Int64(LongWord(Fd.SizeLo));
      St.CTime := FtToUnix(Fd.T1, Fd.T2);
      St.ATime := FtToUnix(Fd.T3, Fd.T4);
      St.MTime := FtToUnix(Fd.T5, Fd.T6);
      If St.ATime = 0 Then St.ATime := St.MTime;
      If St.CTime = 0 Then St.CTime := St.MTime;
    End;
  End;
  If St.IsDir Then St.Size := 0;
  Result := True;
{$ELSE}
  If fpStat(Path, S) <> 0 Then
  Begin
    SetOsErr;
    Exit;
  End;
  St.Size := S.st_size;
  St.MTime := S.st_mtime;
  St.ATime := S.st_atime;
  St.CTime := S.st_ctime;
  St.Mode := S.st_mode;
  St.IsDir := (S.st_mode And S_IFMT) = S_IFDIR;
  St.ReadOnly := fpAccess(Path, W_OK) <> 0;
  St.Exec := fpAccess(Path, X_OK) = 0;
  Result := True;
{$ENDIF}
End;

{ heure locale : annee, mois, jour, heure, minute, seconde, ms }
Procedure OsLocalTime(Var Y, Mo, D, H, Mi, S, Ms : LongInt);
{$IFDEF OS2PC}
Var T : Array[0..7] Of Word;
{$ELSE}
Var Tv : TTimeVal; Secs, Days : Int64; Era, Doe, Yoe, Doy, Mp : Int64;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  KGetLocalTime(LongInt(@T[0]));
  Y := T[0]; Mo := T[1]; D := T[3]; H := T[4]; Mi := T[5]; S := T[6]; Ms := T[7];
{$ELSE}
  fpGetTimeOfDay(@Tv, Nil);
  Secs := Tv.tv_sec;
  Ms := Tv.tv_usec Div 1000;
  Days := Secs Div 86400;
  Secs := Secs Mod 86400;
  H := Secs Div 3600; Mi := (Secs Mod 3600) Div 60; S := Secs Mod 60;
  Days := Days + 719468;
  If Days >= 0 Then Era := Days Div 146097 Else Era := (Days - 146096) Div 146097;
  Doe := Days - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then Mo := Mp + 3 Else Mo := Mp - 9;
  Y := Yoe + Era * 400;
  If Mo <= 2 Then Inc(Y);
{$ENDIF}
End;

{ lit tout ce qui reste sur l'entree standard }
Function OsReadAllStdin : AnsiString;
Var Buf : Array[0..4095] Of Char; N : LongInt; H : LongInt;
Begin
  Result := '';
  H := OsStd(0);
  Repeat
    N := OsRead(H, @Buf[0], 4096);
    If N > 0 Then
    Begin
      SetLength(Result, Length(Result) + N);
      Move(Buf[0], Result[Length(Result) - N + 1], N);
    End;
  Until N <= 0;
End;

{ nom de fichier temporaire unique }
Var TmpSeq : LongInt;
Function TempName(Const Ext : AnsiString) : AnsiString;
Var D : AnsiString;
Begin
  Inc(TmpSeq);
{$IFDEF OS2PC}
  D := GetEnvVar('TMP');
  If D = '' Then D := GetEnvVar('TEMP');
  If (D = '') Or Not DirExists(D) Then D := 'C:\';
  If D[Length(D)] <> '\' Then D := D + '\';
  Result := D + 'PL' + IntToStr((ProcessId * 37 + TmpSeq) Mod 100000) + Ext;
{$ELSE}
  Result := '/tmp/zperl' + IntToStr(ProcessId) + '_' + IntToStr(TmpSeq) + Ext;
{$ENDIF}
End;

{ execute une ligne de commande par l'interpreteur de commandes, avec
  entree et sortie eventuellement redirigees vers des fichiers }
Var
  ShellInternal : Boolean;     { OS2-Zero : dernier ShellRun = commande interne de CMD }

Function ShellRun(Const Cmd, OutFile, InFile : AnsiString) : LongInt;
{$IFNDEF OS2PC}
Var A : TStrArr;
{$ELSE}
Var C, First, Rest, W, Ext : AnsiString; K : LongInt; Simple : Boolean;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  { commande simple (un programme, sans tube ni redirection ni variable) :
    lancee directement, sans CMD.EXE /C, plus rapide, et sans la ligne vide
    que CMD ajoute apres une commande ; sinon par CMD.EXE /C }
  C := Cmd;
  While (C <> '') And (C[1] = ' ') Do Delete(C, 1, 1);
  While (C <> '') And (C[Length(C)] = ' ') Do Delete(C, Length(C), 1);
  Simple := C <> '';
  For K := 1 To Length(C) Do
    If C[K] In ['|', '<', '>', '&', '%', '^', '"'] Then Simple := False;
  If Simple Then
  Begin
    K := Pos(' ', C);
    If K = 0 Then K := Length(C) + 1;
    First := Copy(C, 1, K - 1);
    Rest := Copy(C, K, Length(C));
    W := WhichProg(First);
    Ext := Copy(W, Length(W) - 3, 4);
    For K := 1 To Length(Ext) Do Ext[K] := UpCase(Ext[K]);
    If (W = '') Or (Ext <> '.EXE') Then Simple := False
    Else Result := RunCmdLine(QuoteArg(W) + Rest, '', OutFile, InFile);
  End;
  { commande interne de CMD (ECHO, DIR, TYPE...) : CMD ajoute une ligne
    vide apres elle ; RunCapture la retire }
  ShellInternal := False;
  If Not Simple Then
  Begin
    K := Pos(' ', C);
    If K = 0 Then K := Length(C) + 1;
    ShellInternal := (C <> '') And (WhichProg(Copy(C, 1, K - 1)) = '');
    Result := RunCmdLine('CMD.EXE /C ' + Cmd, '', OutFile, InFile);
  End;
{$ELSE}
  SetLength(A, 3);
  A[0] := '/bin/sh'; A[1] := '-c'; A[2] := Cmd;
  Result := SpawnWait(A, '', OutFile, InFile);
{$ENDIF}
End;

{ lance un programme avec une liste d'arguments (system LIST) }
Function ProgRun(Const Args : TStrArr) : LongInt;
{$IFDEF OS2PC}
Var Line, W : AnsiString; K : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  W := WhichProg(Args[0]);
  If W = '' Then
  Begin
    { commande interne de CMD.EXE (DIR, ECHO...) }
    Line := '';
    For K := 0 To High(Args) Do
    Begin
      If K > 0 Then Line := Line + ' ';
      Line := Line + QuoteArg(Args[K]);
    End;
    Result := RunCmdLine('CMD.EXE /C ' + Line, '', '', '');
    Exit;
  End;
  Line := QuoteArg(W);
  For K := 1 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
  Result := RunCmdLine(Line, '', '', '');
{$ELSE}
  Result := SpawnWait(Args, '', '', '');
{$ENDIF}
End;

{ commande d'IPC::Open3 (Internals::zrun) : Args = liste (programme et
  arguments) ou une seule ligne pour l'interpreteur ; sortie standard
  dans OutFile, erreurs selon SpawnErrFile ; rend le code de sortie }
Function ZRunCmd(Const Args : TStrArr; Const InFile, OutFile : AnsiString) : LongInt;
{$IFDEF OS2PC}
Var Line, W : AnsiString; K : LongInt;
{$ELSE}
Var A : TStrArr;
{$ENDIF}
Begin
  Result := -1;
  If Length(Args) = 0 Then Exit;
{$IFDEF OS2PC}
  If Length(Args) = 1 Then
  Begin
    Result := RunCmdLine('CMD.EXE /C ' + Args[0], '', OutFile, InFile);
    Exit;
  End;
  W := WhichProg(Args[0]);
  If W = '' Then
  Begin
    Line := 'CMD.EXE /C ' + QuoteArg(Args[0]);
    For K := 1 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
  End
  Else
  Begin
    Line := QuoteArg(W);
    For K := 1 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
  End;
  Result := RunCmdLine(Line, '', OutFile, InFile);
{$ELSE}
  If Length(Args) = 1 Then
  Begin
    SetLength(A, 3);
    A[0] := '/bin/sh'; A[1] := '-c'; A[2] := Args[0];
    Result := SpawnWait(A, '', OutFile, InFile);
  End
  Else Result := SpawnWait(Args, '', OutFile, InFile);
{$ENDIF}
End;

{ pseudo-processus d'IPC::Open3 : numero rendu par open3, code de sortie
  rendu par waitpid }
Var
  PseudoPid : Array[0..63] Of LongInt;
  PseudoCode : Array[0..63] Of LongInt;
  PseudoN, PseudoSeq : LongInt;

Function AddPseudoPid(Code : LongInt) : LongInt;
Begin
  Inc(PseudoSeq);
  Result := 30000 + PseudoSeq;
  PseudoPid[PseudoN Mod 64] := Result;
  PseudoCode[PseudoN Mod 64] := Code;
  Inc(PseudoN);
End;

{ -1 si Pid n'est pas un pseudo-processus en attente }
Function TakePseudoPid(Var Pid : LongInt; Var Code : LongInt) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To 63 Do
    If (PseudoPid[K] <> 0) And ((PseudoPid[K] = Pid) Or (Pid = -1)) Then
    Begin
      Code := PseudoCode[K];
      Pid := PseudoPid[K];
      PseudoPid[K] := 0;
      Result := True;
      Exit;
    End;
End;

{ ==================================================================== }
{ Partie 2 - Chaines, listes, sorties                                  }
{ ==================================================================== }

Type
  TSBuf = Record
    S : AnsiString;
    N : LongInt;
  End;

Var
  Verbose, Quiet : Boolean;

Function LowerCh(C : Char) : Char;
Begin
  If C In ['A'..'Z'] Then Result := Chr(Ord(C) + 32) Else Result := C;
End;

Function UpperCh(C : Char) : Char;
Begin
  If C In ['a'..'z'] Then Result := Chr(Ord(C) - 32) Else Result := C;
End;

Function LowerS(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  For K := 1 To Length(Result) Do
    If Result[K] In ['A'..'Z'] Then Result[K] := Chr(Ord(Result[K]) + 32);
End;

Function UpperS(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  For K := 1 To Length(Result) Do
    If Result[K] In ['a'..'z'] Then Result[K] := Chr(Ord(Result[K]) - 32);
End;

Function StartsWith(Const S, P : AnsiString) : Boolean;
Begin
  Result := (Length(S) >= Length(P)) And (Copy(S, 1, Length(P)) = P);
End;

Function EndsWith(Const S, P : AnsiString) : Boolean;
Begin
  Result := (Length(S) >= Length(P)) And (Copy(S, Length(S) - Length(P) + 1, Length(P)) = P);
End;

Function TrimS(Const S : AnsiString) : AnsiString;
Var A, B : LongInt;
Begin
  A := 1;
  B := Length(S);
  While (A <= B) And (S[A] In [' ', #9, #10, #13]) Do Inc(A);
  While (B >= A) And (S[B] In [' ', #9, #10, #13]) Do Dec(B);
  Result := Copy(S, A, B - A + 1);
End;

Function PosFrom(Const Sub, S : AnsiString; From : LongInt) : LongInt;
Var K : LongInt;
Begin
  Result := 0;
  If From < 1 Then From := 1;
  If Length(Sub) = 0 Then Exit;
  For K := From To Length(S) - Length(Sub) + 1 Do
    If (S[K] = Sub[1]) And (Copy(S, K, Length(Sub)) = Sub) Then
    Begin
      Result := K;
      Exit;
    End;
End;

Procedure SBInit(Var B : TSBuf);
Begin
  B.S := '';
  B.N := 0;
End;

Procedure SBAdd(Var B : TSBuf; Const S : AnsiString);
Var L : LongInt;
Begin
  L := Length(S);
  If L = 0 Then Exit;
  If B.N + L > Length(B.S) Then
  Begin
    If Length(B.S) * 2 > B.N + L Then SetLength(B.S, Length(B.S) * 2)
    Else SetLength(B.S, B.N + L + 256);
  End;
  { Pointer(S)^ et non S[1] : sous OS2PC, S[1] en position modifiable
    rendrait unique le parametre Const (compteur de references fausse) }
  Move(Pointer(S)^, B.S[B.N + 1], L);
  Inc(B.N, L);
End;

Procedure SBAddBuf(Var B : TSBuf; P : Pointer; L : LongInt);
Begin
  If L <= 0 Then Exit;
  If B.N + L > Length(B.S) Then
  Begin
    If Length(B.S) * 2 > B.N + L Then SetLength(B.S, Length(B.S) * 2)
    Else SetLength(B.S, B.N + L + 4096);
  End;
  Move(P^, B.S[B.N + 1], L);
  Inc(B.N, L);
End;

Procedure SBAddC(Var B : TSBuf; C : Char);
Begin
  If B.N + 1 > Length(B.S) Then SetLength(B.S, Length(B.S) * 2 + 64);
  Inc(B.N);
  B.S[B.N] := C;
End;

Function SBText(Var B : TSBuf) : AnsiString;
Begin
  SetLength(B.S, B.N);
  Result := B.S;
End;

Function ReplaceAll(Const S, F, R : AnsiString) : AnsiString;
Var P, Q : LongInt; B : TSBuf;
Begin
  If (F = '') Or (Pos(F, S) = 0) Then
  Begin
    Result := S;
    Exit;
  End;
  SBInit(B);
  P := 1;
  Repeat
    Q := PosFrom(F, S, P);
    If Q = 0 Then Break;
    SBAdd(B, Copy(S, P, Q - P));
    SBAdd(B, R);
    P := Q + Length(F);
  Until False;
  SBAdd(B, Copy(S, P, Length(S) - P + 1));
  Result := SBText(B);
End;

Function IfThenS(B : Boolean; Const A, C : AnsiString) : AnsiString;
Begin
  If B Then Result := A Else Result := C;
End;

Function IStr(I : Int64) : AnsiString;
Begin
  Result := IntToStr(I);
End;

Function StrToIntDef(Const S : AnsiString; D : LongInt) : LongInt;
Var K : LongInt; Neg : Boolean; V : Int64;
Begin
  Result := D;
  If S = '' Then Exit;
  K := 1;
  Neg := False;
  If S[1] In ['-', '+'] Then
  Begin
    Neg := S[1] = '-';
    Inc(K);
  End;
  If K > Length(S) Then Exit;
  V := 0;
  While K <= Length(S) Do
  Begin
    If Not (S[K] In ['0'..'9']) Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
    If V > 2000000000 Then Exit;
    Inc(K);
  End;
  If Neg Then V := -V;
  Result := V;
End;

Procedure AddStr(Var A : TStrArr; Const S : AnsiString);
Begin
  SetLength(A, Length(A) + 1);
  A[High(A)] := S;
End;

Function SplitStr(Const S : AnsiString; Sep : Char) : TStrArr;
Var P, Q : LongInt;
Begin
  SetLength(Result, 0);
  P := 1;
  While P <= Length(S) + 1 Do
  Begin
    Q := P;
    While (Q <= Length(S)) And (S[Q] <> Sep) Do Inc(Q);
    AddStr(Result, Copy(S, P, Q - P));
    P := Q + 1;
  End;
End;

{ mots separes par des blancs }
Function Words(Const S : AnsiString) : TStrArr;
Var P, Q : LongInt;
Begin
  SetLength(Result, 0);
  P := 1;
  While P <= Length(S) Do
  Begin
    While (P <= Length(S)) And (S[P] In [' ', #9, #10, #13]) Do Inc(P);
    If P > Length(S) Then Break;
    Q := P;
    While (Q <= Length(S)) And Not (S[Q] In [' ', #9, #10, #13]) Do Inc(Q);
    AddStr(Result, Copy(S, P, Q - P));
    P := Q;
  End;
End;

Function JoinStr(Const A : TStrArr; Const Sep : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(A) Do
  Begin
    If K > 0 Then Result := Result + Sep;
    Result := Result + A[K];
  End;
End;

Function InList(Const A : TStrArr; Const S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To High(A) Do
    If A[K] = S Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ N fois le caractere C (le StringOfChar d'OS2PC rend une chaine courte,
  limitee a 255 caracteres) }
Function CharsN(C : Char; N : LongInt) : AnsiString;
Begin
  Result := '';
  If N <= 0 Then Exit;
  SetLength(Result, N);
  FillChar(Result[1], N, Ord(C));
End;

Function PadR(Const S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := Result + ' ';
End;

Function PadL(Const S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := ' ' + Result;
End;

Procedure SortStrs(Var A : TStrArr);
Var I, J, Gap : LongInt; T : AnsiString;
Begin
  Gap := Length(A) Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To High(A) Do
    Begin
      T := A[I];
      J := I;
      While (J >= Gap) And (A[J - Gap] > T) Do
      Begin
        A[J] := A[J - Gap];
        J := J - Gap;
      End;
      A[J] := T;
    End;
    Gap := Gap Div 2;
  End;
End;

Function HexVal(C : Char) : LongInt;
Begin
  Case C Of
    '0'..'9' : Result := Ord(C) - 48;
    'a'..'f' : Result := Ord(C) - 87;
    'A'..'F' : Result := Ord(C) - 55;
  Else
    Result := 0;
  End;
End;

{ ---- sorties : la console d'OS/2 attend la page 850 ; les textes du
  programme sont ecrits directement en page 850 ---- }

Procedure Say(Const S : AnsiString);
Begin
  OutRaw(1, S + #10);
End;

Procedure SayN(Const S : AnsiString);
Begin
  OutRaw(1, S);
End;

Procedure Warn(Const S : AnsiString);
Begin
  OutRaw(2, S + #10);
End;

Procedure Info(Const S : AnsiString);
Begin
  If Not Quiet Then OutRaw(1, S + #10);
End;

{ ---- chemins ---- }

Function PathJoin(Const A, B : AnsiString) : AnsiString;
Begin
  If A = '' Then Result := B
  Else If (A[Length(A)] = '/') Or (A[Length(A)] = '\') Then Result := A + B
  Else Result := A + DIRSEP + B;
End;

{ chemin d'un fichier d'archive (avec des /) pour le systeme }
Function NativePath(Const P : AnsiString) : AnsiString;
Begin
  If IS_OS2 Then Result := ReplaceAll(P, '/', '\') Else Result := P;
End;

Function BaseName(Const P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And Not (P[K] In ['/', '\']) Do Dec(K);
  Result := Copy(P, K + 1, Length(P) - K);
End;

Function DirName(Const P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And Not (P[K] In ['/', '\']) Do Dec(K);
  If K <= 1 Then Result := Copy(P, 1, K) Else Result := Copy(P, 1, K - 1);
End;

{ cree un repertoire et ses parents }
Function MakePath(Const P : AnsiString) : Boolean;
Var D : AnsiString;
Begin
  Result := True;
  If (P = '') Or DirExists(P) Then Exit;
  D := DirName(P);
  If (D <> '') And (D <> P) And Not ((Length(D) = 2) And (D[2] = ':')) Then MakePath(D);
  Result := MakeDir(P) Or DirExists(P);
End;

{ supprime un repertoire et son contenu }
Procedure RemoveTree(Const P : AnsiString);
Var Names : TStrArr; Kinds : TIntArr; K : LongInt;
Begin
  If Not DirExists(P) Then
  Begin
    If FileExists(P) Then RemoveFile(P);
    Exit;
  End;
  If ListDir(P, Names, Kinds) Then
    For K := 0 To High(Names) Do
    Begin
      If (Names[K] = '.') Or (Names[K] = '..') Then Continue;
      If Kinds[K] = 2 Then RemoveTree(PathJoin(P, Names[K]))
      Else RemoveFile(PathJoin(P, Names[K]));
    End;
  RemoveDir(P);
End;

{ liste recursive des fichiers (chemins relatifs avec /) }
Procedure ListTree(Const Root, Rel : AnsiString; Var Out : TStrArr);
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; R : AnsiString;
Begin
  If Not ListDir(PathJoin(Root, NativePath(Rel)), Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
  Begin
    If (Names[K] = '.') Or (Names[K] = '..') Then Continue;
    If Rel = '' Then R := Names[K] Else R := Rel + '/' + Names[K];
    If Kinds[K] = 2 Then ListTree(Root, R, Out)
    Else AddStr(Out, R);
  End;
End;

Function CopyFile(Const Src, Dst : AnsiString) : Boolean;
Var D : AnsiString;
Begin
  Result := False;
  If Not FileRead(Src, D) Then Exit;
  MakePath(DirName(Dst));
  Result := FileWrite(Dst, D);
End;

{ date du jour AAAA_MM_JJ }
Function TodayStr(Const Sep : AnsiString) : AnsiString;
Var Y, Mo, D, H, Mi, S, Ms : LongInt;
  Function Z2(N : LongInt) : AnsiString;
  Begin
    Result := IStr(N);
    If Length(Result) < 2 Then Result := '0' + Result;
  End;
Begin
  OsLocalTime(Y, Mo, D, H, Mi, S, Ms);
  Result := IStr(Y) + Sep + Z2(Mo) + Sep + Z2(D);
End;

Function NowStamp : AnsiString;
Var Y, Mo, D, H, Mi, S, Ms : LongInt;
  Function Z2(N : LongInt) : AnsiString;
  Begin
    Result := IStr(N);
    If Length(Result) < 2 Then Result := '0' + Result;
  End;
Begin
  OsLocalTime(Y, Mo, D, H, Mi, S, Ms);
  Result := IStr(Y) + '-' + Z2(Mo) + '-' + Z2(D) + ' ' + Z2(H) + ':' + Z2(Mi) + ':' + Z2(S);
End;


{ ==================================================================== }
{ Partie 3 - Inflate en continu (gzip), archives tar                   }
{ ==================================================================== }

{ Le decodeur suit l'algorithme de ZxInflate du noyau (partie 13f) et
  d'IxInflate de NPM.PAS, mais il ecrit dans une fenetre circulaire de
  64 Ko videe par morceaux de 32 Ko : l'index du CPAN (30 Mo une fois
  decompresse) est lu ligne par ligne sans etre garde en entier. }

Const
  ZLBase : Array[0..28] Of LongInt = (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,
   35,43,51,59,67,83,99,115,131,163,195,227,258);
  ZLExt : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,
   4,4,5,5,5,5,0);
  ZDBase : Array[0..29] Of LongInt = (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,
   257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577);
  ZDExt : Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,
   10,10,11,11,12,12,13,13);
  ZClOrd : Array[0..18] Of LongInt = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,
   1,15);

  { destination de la sortie }
  ZO_STRING = 0;      { tout dans ZOut }
  ZO_LINES = 1;       { ligne par ligne vers ZLineProc }

Var
  ZSrc : PByteArr;
  ZIn, ZInEnd, ZBuf, ZCnt : LongInt;
  ZTCnt : Array[0..31] Of LongInt;
  ZTSym : Array[0..639] Of LongInt;
  ZFast : Array[0..2047] Of LongInt;
  ZLens, ZTmp : Array[0..319] Of LongInt;
  ZWin : Array[0..65535] Of Byte;
  ZWPos, ZFlushed : LongInt;
  ZMode : LongInt;
  ZOut : TSBuf;
  ZPartial : AnsiString;   { debut de ligne non termine (ZO_LINES) }
  ZLineProc : LongInt;     { traitement des lignes (voir ZLine) }
  ZStop : Boolean;         { le traitement des lignes demande l'arret }

Procedure ZLine(Const L : AnsiString); Forward;

Procedure ZEmitLines(P : PByteArr; N : LongInt);
Var K, St : LongInt; L : AnsiString;
Begin
  St := 0;
  For K := 0 To N - 1 Do
    If P^[K] = 10 Then
    Begin
      SetLength(L, K - St);
      If K > St Then Move(P^[St], L[1], K - St);
      If ZPartial <> '' Then
      Begin
        L := ZPartial + L;
        ZPartial := '';
      End;
      If (L <> '') And (L[Length(L)] = #13) Then SetLength(L, Length(L) - 1);
      If Not ZStop Then ZLine(L);
      St := K + 1;
    End;
  If St < N Then
  Begin
    SetLength(L, N - St);
    Move(P^[St], L[1], N - St);
    ZPartial := ZPartial + L;
  End;
End;

Procedure ZFlush;
Var A, B : LongInt;
Begin
  While ZFlushed < ZWPos Do
  Begin
    A := ZFlushed And 65535;
    B := ZWPos - ZFlushed;
    If A + B > 65536 Then B := 65536 - A;
    If ZMode = ZO_STRING Then SBAddBuf(ZOut, @ZWin[A], B)
    Else ZEmitLines(PByteArr(@ZWin[A]), B);
    ZFlushed := ZFlushed + B;
  End;
End;

Procedure ZFill;
Begin
  While ZCnt <= 23 Do
  Begin
    If ZIn < ZInEnd Then
    Begin
      ZBuf := ZBuf Or (LongInt(ZSrc^[ZIn]) Shl ZCnt);
      Inc(ZIn);
    End;
    ZCnt := ZCnt + 8;
  End;
End;

Function ZBits(N : LongInt) : LongInt;
Begin
  ZFill;
  Result := ZBuf And ((1 Shl N) - 1);
  ZBuf := ZBuf Shr N;
  ZCnt := ZCnt - N;
End;

Function ZBuild(T, N : LongInt) : Boolean;
Var L, S, C, R, J, Left : LongInt; Offs, Next : Array[0..16] Of LongInt;
Begin
  Result := False;
  For L := 0 To 15 Do ZTCnt[T * 16 + L] := 0;
  For S := 0 To N - 1 Do Inc(ZTCnt[T * 16 + ZLens[S]]);
  ZTCnt[T * 16] := 0;
  Left := 1;
  For L := 1 To 15 Do
  Begin
    Left := Left * 2 - ZTCnt[T * 16 + L];
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 14 Do Offs[L + 1] := Offs[L] + ZTCnt[T * 16 + L];
  C := 0;
  Next[0] := 0;
  For L := 1 To 15 Do
  Begin
    C := (C + ZTCnt[T * 16 + L - 1]) Shl 1;
    Next[L] := C;
  End;
  For J := 0 To 1023 Do ZFast[T * 1024 + J] := 0;
  For S := 0 To N - 1 Do
  Begin
    L := ZLens[S];
    If L > 0 Then
    Begin
      ZTSym[T * 320 + Offs[L]] := S;
      Inc(Offs[L]);
      C := Next[L];
      Inc(Next[L]);
      If L <= 10 Then
      Begin
        R := 0;
        For J := 1 To L Do
        Begin
          R := (R Shl 1) Or (C And 1);
          C := C Shr 1;
        End;
        J := R;
        While J < 1024 Do
        Begin
          ZFast[T * 1024 + J] := S * 16 + L;
          J := J + (1 Shl L);
        End;
      End;
    End;
  End;
  Result := True;
End;

Function ZDecode(T : LongInt) : LongInt;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
  ZFill;
  E := ZFast[T * 1024 + (ZBuf And 1023)];
  If E <> 0 Then
  Begin
    L := E And 15;
    ZBuf := ZBuf Shr L;
    ZCnt := ZCnt - L;
    Result := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Index := 0; B := ZBuf;
  For L := 1 To 15 Do
  Begin
    Code := Code Or (B And 1);
    B := B Shr 1;
    Count := ZTCnt[T * 16 + L];
    If (Code >= First) And (Code - First < Count) Then
    Begin
      ZBuf := ZBuf Shr L;
      ZCnt := ZCnt - L;
      Result := ZTSym[T * 320 + Index + Code - First];
      Exit;
    End;
    Index := Index + Count;
    First := (First + Count) Shl 1;
    Code := Code Shl 1;
  End;
  Result := -1;
End;

{ flux deflate brut ZSrc[Src..Src+SLen-1] ; False si invalide }
Function ZInflate(Src, SLen : LongInt) : Boolean;
Var Last, Typ, N, I, Sym, Len, Dist, HLit, HDist, HCLen, P, Rep, V, From : LongInt;
Begin
  Result := False;
  ZIn := Src; ZInEnd := Src + SLen; ZBuf := 0; ZCnt := 0;
  ZWPos := 0; ZFlushed := 0;
  Repeat
    Last := ZBits(1);
    Typ := ZBits(2);
    If Typ = 0 Then
    Begin
      I := ZCnt And 7;
      ZBuf := ZBuf Shr I;
      ZCnt := ZCnt - I;
      N := ZBits(16);
      If (N Xor ZBits(16)) <> $FFFF Then Exit;
      For I := 1 To N Do
      Begin
        ZWin[ZWPos And 65535] := ZBits(8);
        Inc(ZWPos);
        If ZWPos - ZFlushed >= 32768 Then ZFlush;
      End;
    End
    Else If Typ = 1 Then
    Begin
      For I := 0 To 143 Do ZLens[I] := 8;
      For I := 144 To 255 Do ZLens[I] := 9;
      For I := 256 To 279 Do ZLens[I] := 7;
      For I := 280 To 287 Do ZLens[I] := 8;
      If Not ZBuild(0, 288) Then Exit;
      For I := 0 To 29 Do ZLens[I] := 5;
      If Not ZBuild(1, 30) Then Exit;
    End
    Else If Typ = 2 Then
    Begin
      HLit := ZBits(5) + 257;
      HDist := ZBits(5) + 1;
      HCLen := ZBits(4) + 4;
      If (HLit > 286) Or (HDist > 30) Then Exit;
      For I := 0 To 18 Do ZLens[I] := 0;
      For I := 0 To HCLen - 1 Do ZLens[ZClOrd[I]] := ZBits(3);
      If Not ZBuild(0, 19) Then Exit;
      P := 0;
      While P < HLit + HDist Do
      Begin
        Sym := ZDecode(0);
        If Sym < 0 Then Exit;
        If Sym < 16 Then
        Begin
          ZTmp[P] := Sym;
          Inc(P);
        End
        Else
        Begin
          If Sym = 16 Then
          Begin
            If P = 0 Then Exit;
            V := ZTmp[P - 1];
            Rep := 3 + ZBits(2);
          End
          Else If Sym = 17 Then
          Begin
            V := 0;
            Rep := 3 + ZBits(3);
          End
          Else
          Begin
            V := 0;
            Rep := 11 + ZBits(7);
          End;
          If P + Rep > HLit + HDist Then Exit;
          While Rep > 0 Do
          Begin
            ZTmp[P] := V;
            Inc(P);
            Dec(Rep);
          End;
        End;
      End;
      For I := 0 To HLit - 1 Do ZLens[I] := ZTmp[I];
      If Not ZBuild(0, HLit) Then Exit;
      For I := 0 To HDist - 1 Do ZLens[I] := ZTmp[HLit + I];
      If Not ZBuild(1, HDist) Then Exit;
    End
    Else Exit;
    If Typ <> 0 Then
      Repeat
        Sym := ZDecode(0);
        If Sym < 256 Then
        Begin
          If Sym < 0 Then Exit;
          ZWin[ZWPos And 65535] := Sym;
          Inc(ZWPos);
          If ZWPos - ZFlushed >= 32768 Then ZFlush;
        End
        Else If Sym > 256 Then
        Begin
          Sym := Sym - 257;
          If Sym > 28 Then Exit;
          Len := ZLBase[Sym] + ZBits(ZLExt[Sym]);
          Sym := ZDecode(1);
          If (Sym < 0) Or (Sym > 29) Then Exit;
          Dist := ZDBase[Sym] + ZBits(ZDExt[Sym]);
          If Dist > ZWPos Then Exit;
          From := ZWPos - Dist;
          For I := 0 To Len - 1 Do
            ZWin[(ZWPos + I) And 65535] := ZWin[(From + I) And 65535];
          ZWPos := ZWPos + Len;
          If ZWPos - ZFlushed >= 32768 Then ZFlush;
        End;
      Until (Sym = 256) Or ZStop;
    If ZIn > ZInEnd + 4 Then Exit;
  Until (Last = 1) Or ZStop;
  ZFlush;
  Result := True;
End;

{ debut du flux deflate d'un gzip (ou d'un zlib) ; -1 si inconnu }
Function GzipStart(Const Data : AnsiString) : LongInt;
Var N, P, Fl : LongInt;
Begin
  Result := -1;
  N := Length(Data);
  If N < 10 Then Exit;
  If (Ord(Data[1]) = $1F) And (Ord(Data[2]) = $8B) Then
  Begin
    Fl := Ord(Data[4]);
    P := 11;
    If (Fl And 4) <> 0 Then P := P + 2 + Ord(Data[P]) + Ord(Data[P + 1]) * 256;
    If (Fl And 8) <> 0 Then
    Begin
      While (P <= N) And (Data[P] <> #0) Do Inc(P);
      Inc(P);
    End;
    If (Fl And 16) <> 0 Then
    Begin
      While (P <= N) And (Data[P] <> #0) Do Inc(P);
      Inc(P);
    End;
    If (Fl And 2) <> 0 Then P := P + 2;
    Result := P - 1;
  End
  Else If ((Ord(Data[1]) And 15) = 8) And (((Ord(Data[1]) * 256 + Ord(Data[2])) Mod 31) = 0) Then
    Result := 2;
End;

{ decompresse un gzip en memoire }
Function Gunzip(Const Data : AnsiString; Var Ok : Boolean) : AnsiString;
Var P : LongInt;
Begin
  Result := '';
  Ok := False;
  P := GzipStart(Data);
  If P < 0 Then Exit;
  ZSrc := PByteArr(Pointer(Data));
  ZMode := ZO_STRING;
  ZStop := False;
  SBInit(ZOut);
  Ok := ZInflate(P, Length(Data) - P);
  Result := SBText(ZOut);
  SBInit(ZOut);
End;

{ decompresse un gzip et passe chaque ligne a ZLine (mode Proc) }
Function GunzipLines(Const Data : AnsiString; Proc : LongInt) : Boolean;
Var P : LongInt;
Begin
  Result := False;
  P := GzipStart(Data);
  If P < 0 Then Exit;
  ZSrc := PByteArr(Pointer(Data));
  ZMode := ZO_LINES;
  ZLineProc := Proc;
  ZPartial := '';
  ZStop := False;
  Result := ZInflate(P, Length(Data) - P);
  If (ZPartial <> '') And Not ZStop Then ZLine(ZPartial);
  ZPartial := '';
  If ZStop Then Result := True;
End;

{ ---- archives tar (ustar, pax, noms longs GNU) ---- }

Var
  TarNames : TStrArr;     { chemins (avec /) }
  TarKinds : TIntArr;     { 1 fichier, 2 repertoire }
  TarData : TStrArr;      { contenu des fichiers }

Function TarOctal(Const T : AnsiString; Ofs, Len : LongInt) : Int64;
Var K : LongInt;
Begin
  Result := 0;
  For K := Ofs To Ofs + Len - 1 Do
  Begin
    If K > Length(T) Then Break;
    If T[K] In ['0'..'7'] Then Result := Result * 8 + Ord(T[K]) - 48
    Else If (T[K] = #0) Or ((T[K] = ' ') And (Result > 0)) Then Break;
  End;
End;

Function TarField(Const T : AnsiString; Ofs, Len : LongInt) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := Ofs To Ofs + Len - 1 Do
  Begin
    If (K > Length(T)) Or (T[K] = #0) Then Break;
    Result := Result + T[K];
  End;
End;

{ lit l'archive : remplit TarNames, TarKinds, TarData ; False si abimee }
Function TarRead(Const T : AnsiString) : Boolean;
Var P, N : LongInt; Size : Int64; Name, LongName, PaxPath, Pfx, Rec, Key : AnsiString; Typ : Char;
    Q, E, L : LongInt;
Begin
  Result := False;
  SetLength(TarNames, 0);
  SetLength(TarKinds, 0);
  SetLength(TarData, 0);
  LongName := '';
  PaxPath := '';
  P := 1;
  While P + 511 <= Length(T) Do
  Begin
    If T[P] = #0 Then
    Begin
      Result := True;
      Exit;
    End;
    Name := TarField(T, P, 100);
    Size := TarOctal(T, P + 124, 12);
    Typ := T[P + 156];
    If Copy(T, P + 257, 5) = 'ustar' Then
    Begin
      Pfx := TarField(T, P + 345, 155);
      If Pfx <> '' Then Name := Pfx + '/' + Name;
    End;
    N := P + 512;
    If (Size < 0) Or (N + Size - 1 > Length(T)) Then Exit;
    If Typ = 'L' Then
      LongName := TarField(T, N, Size)
    Else If Typ = 'x' Then
    Begin
      { en-tete pax : "longueur cle=valeur\n" }
      Q := N;
      While Q < N + Size Do
      Begin
        E := Q;
        While (E < N + Size) And (T[E] <> ' ') Do Inc(E);
        L := StrToIntDef(Copy(T, Q, E - Q), 0);
        If L <= 0 Then Break;
        Rec := Copy(T, E + 1, Q + L - E - 2);
        Key := Copy(Rec, 1, Pos('=', Rec) - 1);
        If Key = 'path' Then PaxPath := Copy(Rec, Pos('=', Rec) + 1, Length(Rec));
        Q := Q + L;
      End;
    End
    Else If Typ = 'g' Then
    Else
    Begin
      If LongName <> '' Then Name := LongName;
      If PaxPath <> '' Then Name := PaxPath;
      LongName := '';
      PaxPath := '';
      If (Typ = '0') Or (Typ = #0) Or (Typ = '7') Then
      Begin
        AddStr(TarNames, Name);
        SetLength(TarKinds, Length(TarKinds) + 1);
        TarKinds[High(TarKinds)] := 1;
        AddStr(TarData, Copy(T, N, Size));
      End
      Else If Typ = '5' Then
      Begin
        AddStr(TarNames, Name);
        SetLength(TarKinds, Length(TarKinds) + 1);
        TarKinds[High(TarKinds)] := 2;
        AddStr(TarData, '');
      End;
    End;
    P := N + ((Size + 511) Div 512) * 512;
  End;
  Result := True;
End;

{ .tar.gz, .tgz ou .tar en memoire -> entrees de l'archive }
Function ReadArchive(Const Data : AnsiString) : Boolean;
Var Ok : Boolean; T : AnsiString;
Begin
  If (Length(Data) > 2) And (Ord(Data[1]) = $1F) And (Ord(Data[2]) = $8B) Then
  Begin
    T := Gunzip(Data, Ok);
    If Not Ok Then
    Begin
      Result := False;
      Exit;
    End;
    Result := TarRead(T);
  End
  Else Result := TarRead(Data);
End;

{ ecrit les entrees sous Dest ; rend le nombre de fichiers }
Function ExtractArchive(Const Dest : AnsiString) : LongInt;
Var K : LongInt; P : AnsiString;
Begin
  Result := 0;
  For K := 0 To High(TarNames) Do
  Begin
    P := TarNames[K];
    If StartsWith(P, './') Then P := Copy(P, 3, Length(P));
    If (P = '') Or (Pos('..', P) > 0) Or StartsWith(P, '/') Then Continue;
    If Verbose Then Warn('  tar : ' + P + ' (' + IStr(TarKinds[K]) + ', ' + IStr(Length(TarData[K])) + ') -> ' + PathJoin(Dest, NativePath(P)));
    If TarKinds[K] = 2 Then MakePath(PathJoin(Dest, NativePath(P)))
    Else
    Begin
      MakePath(DirName(PathJoin(Dest, NativePath(P))));
      If FileWrite(PathJoin(Dest, NativePath(P)), TarData[K]) Then Inc(Result)
      Else If Verbose Then Warn('  echec de l''ecriture');
    End;
  End;
End;


{ ==================================================================== }
{ Partie 4 - Client HTTP/1.1 (OS2-Zero : TCPIP32 + TLS32 ; Linux : curl) }
{ ==================================================================== }

{$IFDEF OS2PC}
Function TcpSockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function TcpSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function TcpConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function TcpSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function TcpRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function TcpClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function TcpGetHostByName(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
{$ENDIF}

Function CfgGet(Const Key : AnsiString) : AnsiString; Forward;

Type
  THttpResp = Record
    Status : LongInt;
    HNames, HVals : TStrArr;   { noms en minuscules }
    Body : AnsiString;
    Err : AnsiString;          { erreur de transport }
    Url : AnsiString;          { adresse finale (apres redirections) }
  End;
  PLI = ^LongInt;

Var
  HttpTmpN : LongInt;
  HttpBytes : Int64;           { octets recus (statistiques) }
{$IFDEF OS2PC}
  ConnSock : LongInt;
  ConnKey : AnsiString;
  ConnTls : Boolean;
  NetReady : Boolean;
  RBuf : Array[0..16383] Of Byte;
  RPend : AnsiString;
{$ENDIF}

Function HdrGet(Const R : THttpResp; Const Name : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(R.HNames) Do
    If R.HNames[K] = Name Then
    Begin
      Result := R.HVals[K];
      Exit;
    End;
End;

Procedure SplitUrlParts(Const Url : AnsiString; Var Scheme, Host, Path : AnsiString; Var Port : LongInt);
Var S, Hp : AnsiString; K : LongInt;
Begin
  S := Url;
  Scheme := 'http';
  K := Pos('://', S);
  If K > 0 Then
  Begin
    Scheme := LowerS(Copy(S, 1, K - 1));
    S := Copy(S, K + 3, Length(S));
  End;
  K := Pos('/', S);
  If K > 0 Then
  Begin
    Hp := Copy(S, 1, K - 1);
    Path := Copy(S, K, Length(S));
  End
  Else
  Begin
    Hp := S;
    Path := '/';
  End;
  K := Pos('@', Hp);
  If K > 0 Then Hp := Copy(Hp, K + 1, Length(Hp));
  If Scheme = 'https' Then Port := 443 Else Port := 80;
  K := Pos(':', Hp);
  If K > 0 Then
  Begin
    Port := StrToIntDef(Copy(Hp, K + 1, Length(Hp)), Port);
    Hp := Copy(Hp, 1, K - 1);
  End;
  Host := LowerS(Hp);
End;

Function ResolveUrl(Const Base, Loc : AnsiString) : AnsiString;
Var Sc, H, P : AnsiString; Pt : LongInt;
Begin
  If Pos('://', Loc) > 0 Then
  Begin
    Result := Loc;
    Exit;
  End;
  SplitUrlParts(Base, Sc, H, P, Pt);
  If StartsWith(Loc, '//') Then Result := Sc + ':' + Loc
  Else If StartsWith(Loc, '/') Then
  Begin
    If ((Sc = 'https') And (Pt = 443)) Or ((Sc = 'http') And (Pt = 80)) Then Result := Sc + '://' + H + Loc
    Else Result := Sc + '://' + H + ':' + IStr(Pt) + Loc;
  End
  Else
  Begin
    While (P <> '') And (P[Length(P)] <> '/') Do SetLength(P, Length(P) - 1);
    Result := Sc + '://' + H + P + Loc;
  End;
End;

{ mandataire : configuration (http_proxy, no_proxy) puis variables }
Function ProxyFor(Const Scheme, Host : AnsiString) : AnsiString;
Var L : TStrArr; K : LongInt; E, V : AnsiString;
Begin
  Result := '';
  V := CfgGet('no_proxy');
  If V = '' Then V := GetEnvVar('NO_PROXY');
  If V = '' Then V := GetEnvVar('no_proxy');
  L := SplitStr(ReplaceAll(V, ' ', ','), ',');
  For K := 0 To High(L) Do
  Begin
    E := LowerS(TrimS(L[K]));
    If E = '' Then Continue;
    If StartsWith(E, '*.') Then E := Copy(E, 2, Length(E));
    If (E = '*') Or (Host = E) Or EndsWith(Host, '.' + E) Or (StartsWith(E, '.') And EndsWith(Host, E)) Then Exit;
  End;
  If Scheme = 'https' Then
  Begin
    Result := CfgGet('https_proxy');
    If Result = '' Then Result := GetEnvVar('HTTPS_PROXY');
    If Result = '' Then Result := GetEnvVar('https_proxy');
  End;
  If Result = '' Then Result := CfgGet('http_proxy');
  If Result = '' Then Result := GetEnvVar('HTTP_PROXY');
  If Result = '' Then Result := GetEnvVar('http_proxy');
End;

Procedure ParseHeaders(Const H : AnsiString; Var R : THttpResp);
Var Lines : TStrArr; K, C : LongInt;
Begin
  SetLength(R.HNames, 0);
  SetLength(R.HVals, 0);
  Lines := SplitStr(ReplaceAll(H, #13, ''), #10);
  If Length(Lines) > 0 Then
  Begin
    C := Pos(' ', Lines[0]);
    If C > 0 Then R.Status := StrToIntDef(Copy(Lines[0], C + 1, 3), 0);
  End;
  For K := 1 To High(Lines) Do
  Begin
    C := Pos(':', Lines[K]);
    If C > 0 Then
    Begin
      AddStr(R.HNames, LowerS(TrimS(Copy(Lines[K], 1, C - 1))));
      AddStr(R.HVals, TrimS(Copy(Lines[K], C + 1, Length(Lines[K]))));
    End;
  End;
End;

{$IFNDEF OS2PC}
{ ---- Linux : curl (essais du programme sous Linux) ---- }
Function HttpOnce(Const Url : AnsiString) : THttpResp;
Var A, Blocks : TStrArr; K, Code, P : LongInt; Base, HFile, BFile, H : AnsiString;
Begin
  Result.Status := 0; Result.Body := ''; Result.Err := ''; Result.Url := Url;
  SetLength(Result.HNames, 0); SetLength(Result.HVals, 0);
  Inc(HttpTmpN);
  Base := '/tmp/zerocpan-' + IStr(ProcessId) + '-' + IStr(HttpTmpN);
  HFile := Base + '.h'; BFile := Base + '.b';
  SetLength(A, 0);
  AddStr(A, 'curl'); AddStr(A, '-s'); AddStr(A, '--http1.1');
  AddStr(A, '-D'); AddStr(A, HFile); AddStr(A, '-o'); AddStr(A, BFile);
  AddStr(A, '--connect-timeout'); AddStr(A, '30');
  AddStr(A, '-A'); AddStr(A, 'CPAN.pm/' + CPAN_PM_VERSION + ' (Zero CPAN ' + ZCPAN_VERSION + ')');
  AddStr(A, Url);
  Code := SpawnWait(A, '', '', '');
  If Code <> 0 Then Result.Err := 'curl ' + IStr(Code);
  If FileRead(HFile, H) Then
  Begin
    H := ReplaceAll(H, #13, '');
    Blocks := SplitStr(H, #10);
    P := 0;
    For K := 0 To High(Blocks) Do
      If StartsWith(Blocks[K], 'HTTP/') Then P := K;
    H := '';
    For K := P To High(Blocks) Do H := H + Blocks[K] + #10;
    ParseHeaders(H, Result);
  End;
  FileRead(BFile, Result.Body);
  RemoveFile(HFile);
  RemoveFile(BFile);
End;
{$ELSE}
{ ---- OS2-Zero : sockets de TCPIP32.DLL, TLS de TLS32.DLL ---- }
Procedure ConnDrop;
Begin
  If ConnSock >= 0 Then
  Begin
    If ConnTls Then TlsClose(1);
    TcpClose(ConnSock);
  End;
  ConnSock := -1;
  ConnKey := '';
  RPend := '';
End;

Function NetSend(Const S : AnsiString) : Boolean;
Var Ofs, N, L : LongInt;
Begin
  Result := False;
  Ofs := 0;
  While Ofs < Length(S) Do
  Begin
    L := Length(S) - Ofs;
    If L > 16384 Then L := 16384;
    { adresse par Pointer(S) : S[i] rendrait la chaine unique (OS2PC) }
    If ConnTls Then N := TlsSend(1, LongInt(Pointer(S)) + Ofs, L)
    Else N := TcpSend(ConnSock, LongInt(Pointer(S)) + Ofs, L, 0);
    If N <= 0 Then Exit;
    Ofs := Ofs + N;
  End;
  Result := True;
End;

Function NetFill : Boolean;
Var N, Old : LongInt;
Begin
  If ConnTls Then N := TlsRecv(1, LongInt(@RBuf[0]), 16384)
  Else N := TcpRecv(ConnSock, LongInt(@RBuf[0]), 16384, 0);
  Result := N > 0;
  If N > 0 Then
  Begin
    Old := Length(RPend);
    SetLength(RPend, Old + N);
    Move(RBuf[0], RPend[Old + 1], N);
    HttpBytes := HttpBytes + N;
  End;
End;

Function NetLine(Var L : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  Repeat
    K := Pos(#10, RPend);
    If K > 0 Then
    Begin
      L := Copy(RPend, 1, K - 1);
      If (L <> '') And (L[Length(L)] = #13) Then SetLength(L, Length(L) - 1);
      RPend := Copy(RPend, K + 1, Length(RPend) - K);
      Result := True;
      Exit;
    End;
    If Not NetFill Then Exit;
  Until False;
End;

Function NetBytes(N : LongInt; Var Outp : TSBuf) : Boolean;
Var Take : LongInt;
Begin
  Result := False;
  While N > 0 Do
  Begin
    If RPend = '' Then
      If Not NetFill Then Exit;
    Take := Length(RPend);
    If Take > N Then Take := N;
    SBAdd(Outp, Copy(RPend, 1, Take));
    RPend := Copy(RPend, Take + 1, Length(RPend) - Take);
    N := N - Take;
  End;
  Result := True;
End;

Function NetResolve(Const H : AnsiString; Port : LongInt; Var Addr : Array Of Byte) : Boolean;
Var Hp, A, K : LongInt;
Begin
  Result := False;
  Hp := TcpGetHostByName(ZStr(H));
  If Hp = 0 Then Exit;
  A := PLI(Pointer(PLI(Pointer(Hp + 16))^))^;
  For K := 0 To 15 Do Addr[K] := 0;
  Addr[0] := 16; Addr[1] := 2; Addr[2] := Port Shr 8; Addr[3] := Port And 255;
  For K := 0 To 3 Do Addr[4 + K] := PByte(Pointer(A + K))^;
  Result := True;
End;

Function ConnOpen(Const Scheme, Host : AnsiString; Port : LongInt; Var R : THttpResp) : Boolean;
Var Addr : Array[0..15] Of Byte; Prox, PS, PH, PP, L : AnsiString; PPort, St : LongInt;
    EB : Array[0..255] Of Char;
Begin
  Result := False;
  If Not NetReady Then
  Begin
    TcpSockInit;
    NetReady := True;
  End;
  Prox := ProxyFor(Scheme, Host);
  If Prox <> '' Then
  Begin
    SplitUrlParts(Prox, PS, PH, PP, PPort);
    If Not NetResolve(PH, PPort, Addr) Then
    Begin
      R.Err := 'hote introuvable : ' + PH;
      Exit;
    End;
  End
  Else If Not NetResolve(Host, Port, Addr) Then
  Begin
    R.Err := 'hote introuvable : ' + Host;
    Exit;
  End;
  ConnSock := TcpSocket(2, 1, 0);
  If ConnSock < 0 Then
  Begin
    R.Err := 'socket';
    Exit;
  End;
  If TcpConnect(ConnSock, LongInt(@Addr[0]), 16) <> 0 Then
  Begin
    TcpClose(ConnSock);
    ConnSock := -1;
    R.Err := 'connexion refusee : ' + Host + ':' + IStr(Port);
    Exit;
  End;
  ConnTls := False;
  RPend := '';
  If (Prox <> '') And (Scheme = 'https') Then
  Begin
    NetSend('CONNECT ' + Host + ':' + IStr(Port) + ' HTTP/1.1'#13#10'Host: ' + Host + ':' + IStr(Port) + #13#10#13#10);
    If Not NetLine(L) Then L := '';
    St := StrToIntDef(Copy(L, 10, 3), 0);
    While NetLine(L) And (L <> '') Do ;
    If St <> 200 Then
    Begin
      ConnDrop;
      R.Err := 'mandataire : CONNECT ' + IStr(St);
      Exit;
    End;
  End;
  If Scheme = 'https' Then
  Begin
    If TlsOpen(ConnSock, ZStr(Host)) <> 1 Then
    Begin
      EB[0] := #0;
      TlsError(LongInt(@EB[0]), 250);
      TcpClose(ConnSock);
      ConnSock := -1;
      R.Err := 'TLS : ' + FromZ(LongInt(@EB[0]));
      Exit;
    End;
    ConnTls := True;
  End;
  ConnKey := Scheme + '://' + Host + ':' + IStr(Port);
  Result := True;
End;

Function HttpOnce(Const Url : AnsiString) : THttpResp;
Var Sc, Host, Path, Req, L, Te, Prox : AnsiString; Port, K, Try_, N : LongInt; B : TSBuf;
    Ok, Close, HeadOnly : Boolean; Cl : Int64;
Begin
  Result.Status := 0; Result.Body := ''; Result.Err := ''; Result.Url := Url;
  SetLength(Result.HNames, 0); SetLength(Result.HVals, 0);
  SplitUrlParts(Url, Sc, Host, Path, Port);
  Prox := ProxyFor(Sc, Host);
  For Try_ := 1 To 2 Do
  Begin
    Result.Err := '';
    If ConnKey <> Sc + '://' + Host + ':' + IStr(Port) Then
    Begin
      ConnDrop;
      If Not ConnOpen(Sc, Host, Port, Result) Then Exit;
    End;
    If (Prox <> '') And (Sc = 'http') Then Req := 'GET ' + Url + ' HTTP/1.1'#13#10
    Else Req := 'GET ' + Path + ' HTTP/1.1'#13#10;
    If ((Sc = 'https') And (Port = 443)) Or ((Sc = 'http') And (Port = 80)) Then Req := Req + 'Host: ' + Host + #13#10
    Else Req := Req + 'Host: ' + Host + ':' + IStr(Port) + #13#10;
    Req := Req + 'Connection: keep-alive'#13#10;
    Req := Req + 'User-Agent: CPAN.pm/' + CPAN_PM_VERSION + ' (Zero CPAN ' + ZCPAN_VERSION + ')'#13#10;
    Req := Req + #13#10;
    Ok := NetSend(Req);
    If Ok Then Ok := NetLine(L);
    If Not Ok Then
    Begin
      ConnDrop;
      Result.Err := 'connexion fermee par le serveur';
      Continue;
    End;
    Req := L + #10;
    While NetLine(L) And (L <> '') Do Req := Req + L + #10;
    ParseHeaders(Req, Result);
    If Result.Status = 100 Then
    Begin
      Req := '';
      While NetLine(L) And (L <> '') Do Req := Req + L + #10;
      ParseHeaders(Req, Result);
    End;
    SBInit(B);
    HeadOnly := (Result.Status = 204) Or (Result.Status = 304);
    Close := LowerS(HdrGet(Result, 'connection')) = 'close';
    Te := LowerS(HdrGet(Result, 'transfer-encoding'));
    If HeadOnly Then
    Else If Pos('chunked', Te) > 0 Then
    Begin
      Repeat
        If Not NetLine(L) Then Break;
        K := Pos(';', L);
        If K > 0 Then L := Copy(L, 1, K - 1);
        L := TrimS(L);
        N := 0;
        For K := 1 To Length(L) Do N := N * 16 + HexVal(L[K]);
        If N = 0 Then
        Begin
          While NetLine(L) And (L <> '') Do ;
          Break;
        End;
        If Not NetBytes(N, B) Then Break;
        NetLine(L);
      Until False;
    End
    Else If HdrGet(Result, 'content-length') <> '' Then
    Begin
      Cl := StrToIntDef(HdrGet(Result, 'content-length'), 0);
      NetBytes(Cl, B);
    End
    Else
    Begin
      SBAdd(B, RPend);
      RPend := '';
      While NetFill Do
      Begin
        SBAdd(B, RPend);
        RPend := '';
      End;
      Close := True;
    End;
    Result.Body := SBText(B);
    If Close Then ConnDrop;
    Exit;
  End;
End;
{$ENDIF}

{ GET avec redirections ; fichier local (file:) lu directement }
Function HttpGet(Const Url0 : AnsiString) : THttpResp;
Var Url, Loc : AnsiString; Redir : LongInt;
Begin
  Url := Url0;
  If StartsWith(LowerS(Url), 'file:') Then
  Begin
    Loc := Copy(Url, 6, Length(Url));
    While StartsWith(Loc, '//') Do Loc := Copy(Loc, 2, Length(Loc));
    If IS_OS2 And (Length(Loc) > 2) And (Loc[1] = '/') And (Loc[3] = ':') Then Loc := Copy(Loc, 2, Length(Loc));
    Result.Status := 0; Result.Err := ''; Result.Url := Url;
    SetLength(Result.HNames, 0); SetLength(Result.HVals, 0);
    If FileRead(NativePath(Loc), Result.Body) Then Result.Status := 200
    Else
    Begin
      Result.Status := 404;
      Result.Body := '';
    End;
    Exit;
  End;
  Redir := 0;
  Repeat
    Result := HttpOnce(Url);
    If ((Result.Status = 301) Or (Result.Status = 302) Or (Result.Status = 303) Or (Result.Status = 307) Or (Result.Status = 308)) And (Redir < 10) Then
    Begin
      Loc := HdrGet(Result, 'location');
      If Loc = '' Then Break;
      Url := ResolveUrl(Url, Loc);
      Inc(Redir);
      Continue;
    End;
    Break;
  Until False;
  Result.Url := Url;
End;


{ ==================================================================== }
{ Partie 5 - Configuration (CPAN::Config, MyConfig.pm)                 }
{ ==================================================================== }

Var
  CfgKeys, CfgVals : TStrArr;   { liste : elements separes par #1 }
  CfgIsList : TBoolArr;
  CfgFile : AnsiString;          { fichier lu ou a ecrire }
  CfgDirty : Boolean;
  CfgLoaded : Boolean;           { un MyConfig.pm a ete lu }
  CfgLoadedFrom : AnsiString;

Function CfgIndex(Const Key : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(CfgKeys) Do
    If CfgKeys[K] = Key Then
    Begin
      Result := K;
      Exit;
    End;
End;

Procedure CfgSetRaw(Const Key, Val : AnsiString; IsList : Boolean);
Var K : LongInt;
Begin
  K := CfgIndex(Key);
  If K < 0 Then
  Begin
    AddStr(CfgKeys, Key);
    AddStr(CfgVals, Val);
    SetLength(CfgIsList, Length(CfgIsList) + 1);
    K := High(CfgKeys);
  End
  Else CfgVals[K] := Val;
  CfgIsList[K] := IsList;
End;

Procedure CfgSet(Const Key, Val : AnsiString);
Begin
  CfgSetRaw(Key, Val, False);
End;

Function CfgGet(Const Key : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := CfgIndex(Key);
  If K < 0 Then Result := ''
  Else If CfgIsList[K] Then Result := ReplaceAll(CfgVals[K], #1, ' ')
  Else Result := CfgVals[K];
End;

Function CfgList(Const Key : AnsiString) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  K := CfgIndex(Key);
  If (K < 0) Or (CfgVals[K] = '') Then Exit;
  If CfgIsList[K] Then Result := SplitStr(CfgVals[K], #1)
  Else AddStr(Result, CfgVals[K]);
End;

Procedure CfgSetList(Const Key : AnsiString; Const L : TStrArr);
Begin
  CfgSetRaw(Key, JoinStr(L, #1), True);
End;

Function CfgBool(Const Key : AnsiString) : Boolean;
Var V : AnsiString;
Begin
  V := LowerS(CfgGet(Key));
  Result := (V <> '') And (V <> '0') And (V <> 'no') And (V <> 'false');
End;

{ repertoire de base de Zero Perl : C:\PERL (Linux : ~/.zperl, comme PERL) }
Function PerlHome : AnsiString;
Begin
{$IFDEF OS2PC}
  Result := GetEnvVar('ZPERL_HOME');
  If Result = '' Then Result := 'C:\PERL';
{$ELSE}
  Result := GetEnvVar('ZPERL_HOME');
  If Result = '' Then Result := GetEnvVar('HOME') + '/.zperl';
{$ENDIF}
End;

Var
  LocalLib : AnsiString;   { -I : racine de local::lib }

Function SiteLib : AnsiString;
Begin
  If LocalLib <> '' Then
  Begin
    Result := PathJoin(PathJoin(LocalLib, 'lib'), 'perl5');
    Exit;
  End;
  Result := PathJoin(PathJoin(PerlHome, IfThenS(IS_OS2, 'SITE', 'site')), IfThenS(IS_OS2, 'LIB', 'lib'));
End;

Function SiteBin : AnsiString;
Begin
  If LocalLib <> '' Then
  Begin
    Result := PathJoin(LocalLib, 'bin');
    Exit;
  End;
  Result := PathJoin(PathJoin(PerlHome, IfThenS(IS_OS2, 'SITE', 'site')), IfThenS(IS_OS2, 'BIN', 'bin'));
End;

{$IFDEF OS2PC}
Function KGetDiskFreeSpace(PRoot, PSpc, PBps, PFree, PTotal : LongInt) : LongInt; External 'DOSCALLS' Name 'GetDiskFreeSpaceA';
{$ENDIF}

{ octets libres sur l'unite de Path (-1 : inconnu) }
Function DiskFree(Const Path : AnsiString) : Int64;
{$IFDEF OS2PC}
Var Spc, Bps, Fr, Tot : LongInt; R : AnsiString;
{$ENDIF}
Begin
  Result := -1;
{$IFDEF OS2PC}
  If (Length(Path) < 2) Or (Path[2] <> ':') Then Exit;
  R := Copy(Path, 1, 2) + '\';
  Spc := 0; Bps := 0; Fr := 0; Tot := 0;
  If KGetDiskFreeSpace(ZStr(R), LongInt(@Spc), LongInt(@Bps), LongInt(@Fr), LongInt(@Tot)) <> 0 Then
    Result := Int64(Spc) * Bps * Fr;
{$ENDIF}
End;

{ CD en direct : C: est le disque virtuel en memoire du noyau (secteurs de
  2048 octets, 128 fichiers au plus) ; D: est alors le RAMDISK }
Function LiveCD : Boolean;
{$IFDEF OS2PC}
Var Spc, Bps, Fr, Tot : LongInt;
{$ENDIF}
Begin
  Result := False;
{$IFDEF OS2PC}
  Spc := 0; Bps := 0; Fr := 0; Tot := 0;
  If KGetDiskFreeSpace(ZStr('C:\'), LongInt(@Spc), LongInt(@Bps), LongInt(@Fr), LongInt(@Tot)) <> 0 Then
    Result := (Spc = 1) And (Bps = 2048);
{$ENDIF}
End;

{ assez de place pour ecrire N octets dans Path (en gardant Marge) ? }
Function RoomFor(Const Path : AnsiString; N, Marge : Int64) : Boolean;
Var F : Int64;
Begin
  F := DiskFree(Path);
  Result := (F < 0) Or (F > N + Marge);
End;

Procedure CfgDefaults;
Var Home, L : AnsiString; U : TStrArr;
Begin
  SetLength(CfgKeys, 0);
  SetLength(CfgVals, 0);
  SetLength(CfgIsList, 0);
  Home := PathJoin(PerlHome, IfThenS(IS_OS2, 'CPAN', 'cpan'));
  { CD en direct : le disque virtuel C: ne garde que 128 fichiers ; les
    sources et la construction vont sur le RAMDISK D: }
  If LiveCD And DirExists('D:\') Then Home := 'D:\CPAN';
  CfgSet('applypatch', '');
  CfgSet('auto_commit', '0');
  CfgSet('build_cache', '100');
  CfgSet('build_dir', PathJoin(Home, 'build'));
  CfgSet('build_dir_reuse', '0');
  CfgSet('build_requires_install_policy', 'yes');
  CfgSet('bzip2', '');
  CfgSet('cache_metadata', '1');
  CfgSet('check_sigs', '0');
  If LiveCD Then CfgSet('cleanup_after_install', '1') Else CfgSet('cleanup_after_install', '0');
  CfgSet('colorize_output', '0');
  CfgSet('commandnumber_in_prompt', '1');
  CfgSet('connect_to_internet_ok', '1');
  CfgSet('cpan_home', Home);
  CfgSet('ftp_passive', '1');
  CfgSet('ftp_proxy', '');
  CfgSet('getcwd', 'cwd');
  CfgSet('gpg', '');
  CfgSet('gzip', '(Zero CPAN : inflate integre)');
  CfgSet('halt_on_failure', '0');
  CfgSet('histfile', PathJoin(Home, 'histfile'));
  CfgSet('histsize', '100');
  CfgSet('http_proxy', '');
  CfgSet('https_proxy', '');
  CfgSet('inactivity_timeout', '0');
  CfgSet('index_expire', '1');
  CfgSet('inhibit_startup_message', '0');
  CfgSet('keep_source_where', PathJoin(Home, 'sources'));
  CfgSet('load_module_verbosity', 'none');
  CfgSet('make', '');
  CfgSet('make_arg', '');
  CfgSet('make_install_arg', '');
  CfgSet('make_install_make_command', '');
  CfgSet('makepl_arg', '');
  CfgSet('mbuild_arg', '');
  CfgSet('mbuild_install_arg', '');
  CfgSet('mbuild_install_build_command', '');
  CfgSet('mbuildpl_arg', '');
  CfgSet('no_proxy', '');
  CfgSet('pager', IfThenS(IS_OS2, 'MORE', 'less'));
  CfgSet('patch', '');
  CfgSet('perl5lib_verbosity', 'none');
  CfgSet('prefer_external_tar', '0');
  CfgSet('prefer_installer', 'EUMM');
  CfgSet('prefs_dir', PathJoin(Home, 'prefs'));
  CfgSet('prerequisites_policy', 'follow');
  CfgSet('recommends_policy', '0');
  CfgSet('scan_cache', 'atstart');
  CfgSet('shell', IfThenS(IS_OS2, 'CMD.EXE', '/bin/sh'));
  CfgSet('show_unparsable_versions', '0');
  CfgSet('show_upload_date', '0');
  CfgSet('show_zero_versions', '0');
  CfgSet('suggests_policy', '0');
  CfgSet('tar', '(Zero CPAN : tar integre)');
  CfgSet('tar_verbosity', 'none');
  CfgSet('term_is_latin', '1');
  CfgSet('term_ornaments', '1');
  CfgSet('test_report', '0');
  CfgSet('trust_test_report_history', '0');
  CfgSet('unzip', '');
  SetLength(U, 0);
  L := GetEnvVar('ZCPAN_MIRROR');
  If L <> '' Then AddStr(U, L) Else AddStr(U, 'https://www.cpan.org/');
  CfgSetList('urllist', U);
  CfgSet('use_prompt_default', '0');
  CfgSet('use_sqlite', '0');
  CfgSet('version_timeout', '15');
  CfgSet('wget', '');
  CfgSet('yaml_load_code', '0');
  CfgSet('yaml_module', 'YAML');
  CfgDirty := False;
End;

{ lit une valeur Perl a partir de S[P] : q[..] q(..) '..' ".." nombre }
Function ParsePerlScalar(Const S : AnsiString; Var P : LongInt) : AnsiString;
Var Open, Close : Char; Depth : LongInt;
Begin
  Result := '';
  While (P <= Length(S)) And (S[P] In [' ', #9, #10, #13]) Do Inc(P);
  If P > Length(S) Then Exit;
  If (S[P] = 'q') And (P < Length(S)) And (S[P + 1] In ['[', '{', '(', '<', '|', '/', '!']) Then
  Begin
    Inc(P);
    Open := S[P];
    Case Open Of
      '[' : Close := ']';
      '{' : Close := '}';
      '(' : Close := ')';
      '<' : Close := '>';
    Else
      Close := Open;
    End;
    Inc(P);
    Depth := 1;
    While P <= Length(S) Do
    Begin
      If (S[P] = Close) And (Open <> Close) Then
      Begin
        Dec(Depth);
        If Depth = 0 Then Break;
      End
      Else If (S[P] = Close) Then Break
      Else If S[P] = Open Then Inc(Depth);
      Result := Result + S[P];
      Inc(P);
    End;
    Inc(P);
  End
  Else If S[P] In ['''', '"'] Then
  Begin
    Close := S[P];
    Inc(P);
    While (P <= Length(S)) And (S[P] <> Close) Do
    Begin
      If (S[P] = '\') And (P < Length(S)) And (S[P + 1] In ['\', '''', '"']) Then Inc(P);
      Result := Result + S[P];
      Inc(P);
    End;
    Inc(P);
  End
  Else
  Begin
    While (P <= Length(S)) And Not (S[P] In [',', ' ', #9, #10, #13, '}', ']']) Do
    Begin
      Result := Result + S[P];
      Inc(P);
    End;
    If Result = 'undef' Then Result := '';
  End;
End;

{ lit MyConfig.pm (ou Config.pm) }
Function CfgLoad(Const Path : AnsiString) : Boolean;
Var S, Key, V : AnsiString; P, Q : LongInt; L : TStrArr;
Begin
  Result := False;
  If Not FileRead(Path, S) Then Exit;
  P := Pos('{', S);
  If P = 0 Then Exit;
  Inc(P);
  While P <= Length(S) Do
  Begin
    While (P <= Length(S)) And (S[P] In [' ', #9, #10, #13, ',']) Do Inc(P);
    If P > Length(S) Then Break;
    If S[P] = '}' Then Break;
    If S[P] = '#' Then
    Begin
      While (P <= Length(S)) And (S[P] <> #10) Do Inc(P);
      Continue;
    End;
    Key := ParsePerlScalar(S, P);
    While (P <= Length(S)) And (S[P] In [' ', #9]) Do Inc(P);
    If Copy(S, P, 2) <> '=>' Then Break;
    P := P + 2;
    While (P <= Length(S)) And (S[P] In [' ', #9, #10, #13]) Do Inc(P);
    If (P <= Length(S)) And (S[P] = '[') Then
    Begin
      Inc(P);
      SetLength(L, 0);
      Repeat
        While (P <= Length(S)) And (S[P] In [' ', #9, #10, #13, ',']) Do Inc(P);
        If (P > Length(S)) Or (S[P] = ']') Then Break;
        Q := P;
        V := ParsePerlScalar(S, P);
        If P = Q Then Break;
        AddStr(L, V);
      Until False;
      Inc(P);
      CfgSetList(Key, L);
    End
    Else If (P <= Length(S)) And (S[P] = '{') Then
    Begin
      { table : ignoree (cle conservee vide) }
      Q := 1;
      Inc(P);
      While (P <= Length(S)) And (Q > 0) Do
      Begin
        If S[P] = '{' Then Inc(Q) Else If S[P] = '}' Then Dec(Q);
        Inc(P);
      End;
    End
    Else
    Begin
      V := ParsePerlScalar(S, P);
      CfgSet(Key, V);
    End;
  End;
  CfgLoaded := True;
  CfgLoadedFrom := Path;
  Result := True;
End;

Function PerlQ(Const V : AnsiString) : AnsiString;
Begin
  If (Pos('[', V) = 0) And (Pos(']', V) = 0) Then Result := 'q[' + V + ']'
  Else Result := '''' + ReplaceAll(ReplaceAll(V, '\', '\\'), '''', '\''') + '''';
End;

{ texte de la configuration au format de CPAN::Config }
Function CfgText : AnsiString;
Var Idx : TStrArr; K, J : LongInt; L : TStrArr;
Begin
  Idx := Copy(CfgKeys, 0, Length(CfgKeys));
  SortStrs(Idx);
  Result := '$CPAN::Config = {' + #10;
  For K := 0 To High(Idx) Do
  Begin
    J := CfgIndex(Idx[K]);
    If CfgIsList[J] Then
    Begin
      L := CfgList(Idx[K]);
      Result := Result + '  ''' + Idx[K] + ''' => [';
      For J := 0 To High(L) Do
      Begin
        If J > 0 Then Result := Result + ', ';
        Result := Result + PerlQ(L[J]);
      End;
      Result := Result + '],' + #10;
    End
    Else Result := Result + '  ''' + Idx[K] + ''' => ' + PerlQ(CfgVals[J]) + ',' + #10;
  End;
  Result := Result + '};' + #10 + '1;' + #10 + '__END__' + #10;
End;

Function CfgDefaultFile : AnsiString;
Begin
  Result := PathJoin(PathJoin(CfgGet('cpan_home'), 'CPAN'), 'MyConfig.pm');
End;

Function CfgCommit : Boolean;
Var F : AnsiString;
Begin
  F := CfgFile;
  If F = '' Then F := CfgDefaultFile;
  MakePath(DirName(F));
  Result := FileWrite(F, '# Zero CPAN ' + ZCPAN_VERSION + ' : configuration de CPAN.pm' + #10 +
    '# ecrite le ' + NowStamp + #10 + CfgText);
  If Result Then
  Begin
    CfgFile := F;
    CfgDirty := False;
  End;
End;

Procedure CfgInit(Const Explicit : AnsiString);
Var F : AnsiString;
Begin
  CfgDefaults;
  CfgFile := '';
  If Explicit <> '' Then
  Begin
    If CfgLoad(Explicit) Then CfgFile := Explicit
    Else Warn('Impossible de lire la configuration ' + Explicit);
    Exit;
  End;
  F := CfgDefaultFile;
  If FileExists(F) Then
  Begin
    If CfgLoad(F) Then CfgFile := F;
  End;
End;

{ modules integres a PERL.EXE (nom=version) : deja installes }
Function CoreList : AnsiString;
Begin
  Result := '';
  Result := Result + 'Carp=1.54 Config=5.038002 Cwd=3.89 Data::Dumper=2.188 Digest::MD5=2.58 Encode=3.19 English=1.11 Errno=1.37 Exporter=5.77 Exporter::Heavy=5.77 Fcntl=1.15 File::Basename=2.86 File::Copy=2.41 ';
  Result := Result + 'File::Find=1.43 File::Path=2.18 File::Spec=3.88 File::Spec::Functions=undef File::Temp=0.2311 FileHandle=2.05 FindBin=1.53 Getopt::Long=2.57 Getopt::Std=1.13 IO::File=1.52 IO::Handle=1.52 ';
  Result := Result + 'IO::Seekable=1.52 IPC::Open2=1.06 IPC::Open3=1.22 JSON::PP=4.16 List::Util=1.63 POSIX=2.13 Scalar::Util=1.63 Storable=3.32 Symbol=1.09 Sys::Hostname=1.25 Term::ANSIColor=5.01 Test::More=1.302195 ';
  Result := Result + 'Test::Simple=1.302195 Text::ParseWords=3.31 Text::Wrap=2021.0814 Time::HiRes=1.9775 Time::Local=1.30 autouse=1.11 base=2.27 bytes=1.08 constant=1.33 diagnostics=1.39 experimental=0.031 feature=1.82 ';
  Result := Result + 'fields=2.24 filetest=1.03 if=0.0610 integer=1.01 less=0.03 lib=0.65 locale=1.10 mro=1.28 open=1.13 overload=1.37 overloading=0.02 parent=0.241 re=0.44 sort=2.05 strict=1.12 subs=1.04 utf8=1.25 ';
  Result := Result + 'vars=1.05 version=0.9929 vmsish=1.04 warnings=1.65 warnings::register=1.05 ';
End;

{ ==================================================================== }
{ Partie 6 - Versions, index du CPAN, auteurs, modules installes       }
{ ==================================================================== }

{ ---- versions (CPAN::Version) ---- }

{ forme decimale : "v1.2.3" et "1.2.3" -> "1.002003" ; "1.23_01" -> "1.2301" }
Function VNorm(Const V0 : AnsiString) : AnsiString;
Var V, P : AnsiString; Parts : TStrArr; K, Dots : LongInt;
Begin
  V := TrimS(V0);
  If (V = '') Or (V = 'undef') Then
  Begin
    Result := '0';
    Exit;
  End;
  V := ReplaceAll(V, '_', '');
  Dots := 0;
  For K := 1 To Length(V) Do If V[K] = '.' Then Inc(Dots);
  If (V[1] = 'v') Or (Dots >= 2) Then
  Begin
    If V[1] = 'v' Then V := Copy(V, 2, Length(V));
    Parts := SplitStr(V, '.');
    Result := IStr(StrToIntDef(Parts[0], 0)) + '.';
    For K := 1 To High(Parts) Do
    Begin
      P := IStr(StrToIntDef(Parts[K], 0));
      While Length(P) < 3 Do P := '0' + P;
      Result := Result + P;
    End;
    Exit;
  End;
  K := 1;
  While (K <= Length(V)) And (V[K] In ['0'..'9', '.']) Do Inc(K);
  Result := Copy(V, 1, K - 1);
  If Result = '' Then Result := '0';
End;

{ -1, 0, 1 }
Function VCmp(Const A0, B0 : AnsiString) : LongInt;
Var A, B, IA, IB, FA, FB : AnsiString; K : LongInt;
Begin
  A := VNorm(A0);
  B := VNorm(B0);
  K := Pos('.', A);
  If K > 0 Then Begin IA := Copy(A, 1, K - 1); FA := Copy(A, K + 1, Length(A)); End Else Begin IA := A; FA := ''; End;
  K := Pos('.', B);
  If K > 0 Then Begin IB := Copy(B, 1, K - 1); FB := Copy(B, K + 1, Length(B)); End Else Begin IB := B; FB := ''; End;
  While (Length(IA) > 1) And (IA[1] = '0') Do IA := Copy(IA, 2, Length(IA));
  While (Length(IB) > 1) And (IB[1] = '0') Do IB := Copy(IB, 2, Length(IB));
  If IA = '' Then IA := '0';
  If IB = '' Then IB := '0';
  If Length(IA) <> Length(IB) Then
  Begin
    If Length(IA) < Length(IB) Then Result := -1 Else Result := 1;
    Exit;
  End;
  If IA <> IB Then
  Begin
    If IA < IB Then Result := -1 Else Result := 1;
    Exit;
  End;
  While Length(FA) < Length(FB) Do FA := FA + '0';
  While Length(FB) < Length(FA) Do FB := FB + '0';
  If FA < FB Then Result := -1 Else If FA > FB Then Result := 1 Else Result := 0;
End;

{ ---- ensemble de chaines (hachage ouvert) ---- }

Type
  TStrSet = Record
    Keys, Vals : TStrArr;
    Used : TBoolArr;
    Count : LongInt;
  End;

Function StrHash(Const S : AnsiString) : LongWord;
Var K : LongInt;
Begin
  Result := 2166136261;
  For K := 1 To Length(S) Do Result := (Result Xor Ord(S[K])) * 16777619;
End;

Procedure SetInit(Var T : TStrSet; Cap : LongInt);
Var N : LongInt;
Begin
  N := 64;
  While N < Cap * 2 Do N := N * 2;
  SetLength(T.Keys, N);
  SetLength(T.Vals, N);
  SetLength(T.Used, N);
  For Cap := 0 To N - 1 Do T.Used[Cap] := False;
  T.Count := 0;
End;

Function SetFind(Const T : TStrSet; Const K : AnsiString) : LongInt;
Var H, M : LongInt;
Begin
  Result := -1;
  If Length(T.Keys) = 0 Then Exit;
  M := Length(T.Keys) - 1;
  H := LongInt(StrHash(K) And LongWord(M));
  While T.Used[H] Do
  Begin
    If T.Keys[H] = K Then
    Begin
      Result := H;
      Exit;
    End;
    H := (H + 1) And M;
  End;
End;

Procedure SetPut(Var T : TStrSet; Const K, V : AnsiString);
Var H, M : LongInt;
Begin
  If Length(T.Keys) = 0 Then SetInit(T, 32);
  M := Length(T.Keys) - 1;
  H := LongInt(StrHash(K) And LongWord(M));
  While T.Used[H] Do
  Begin
    If T.Keys[H] = K Then
    Begin
      T.Vals[H] := V;
      Exit;
    End;
    H := (H + 1) And M;
  End;
  T.Used[H] := True;
  T.Keys[H] := K;
  T.Vals[H] := V;
  Inc(T.Count);
End;

{ ---- modules integres a PERL.EXE ---- }

Var
  CoreSet : TStrSet;
  CoreNames : TStrArr;

Procedure CoreInit;
Var W : TStrArr; K, P : LongInt;
Begin
  If CoreSet.Count > 0 Then Exit;
  SetInit(CoreSet, 128);
  W := Words(CoreList);
  SetLength(CoreNames, 0);
  For K := 0 To High(W) Do
  Begin
    P := Pos('=', W[K]);
    SetPut(CoreSet, Copy(W[K], 1, P - 1), Copy(W[K], P + 1, Length(W[K])));
    AddStr(CoreNames, Copy(W[K], 1, P - 1));
  End;
End;

{ outils de construction : inutiles sous Zero Perl (pas de make) }
Function IsBuildTool(Const M : AnsiString) : Boolean;
Begin
  Result := (M = 'ExtUtils::MakeMaker') Or (M = 'Module::Build') Or (M = 'Module::Build::Tiny') Or
    (M = 'ExtUtils::Install') Or (M = 'ExtUtils::Manifest') Or (M = 'ExtUtils::CBuilder') Or
    (M = 'ExtUtils::ParseXS') Or (M = 'Dist::Zilla') Or (M = 'inc::Module::Install') Or
    (M = 'Module::Install') Or (M = 'ExtUtils::MakeMaker::CPANfile') Or (M = 'File::ShareDir::Install') Or
    (M = 'perl') Or (M = 'CPAN::Meta') Or (M = 'CPAN::Meta::Requirements') Or (M = 'ExtUtils::Config') Or
    (M = 'ExtUtils::Helpers') Or (M = 'ExtUtils::InstallPaths') Or (M = 'Module::Metadata');
End;

{ ---- modules installes ---- }

{ repertoires de modules : PERL5LIB, site\lib, lib }
Function IncDirs : TStrArr;
Var S, Sep : AnsiString; L : TStrArr; K : LongInt;
Begin
  SetLength(Result, 0);
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  S := GetEnvVar('PERL5LIB');
  If S <> '' Then
  Begin
    L := SplitStr(S, Sep[1]);
    For K := 0 To High(L) Do If L[K] <> '' Then AddStr(Result, L[K]);
  End;
  AddStr(Result, SiteLib);
  If LocalLib <> '' Then AddStr(Result, PathJoin(PathJoin(PerlHome, IfThenS(IS_OS2, 'SITE', 'site')), IfThenS(IS_OS2, 'LIB', 'lib')));
  AddStr(Result, PathJoin(PerlHome, IfThenS(IS_OS2, 'LIB', 'lib')));
End;

Function ModFile(Const M : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(M, '::', '/') + '.pm';
End;

{ $VERSION d'un fichier .pm (comme ExtUtils::MakeMaker parse_version) }
Function ParseVersion(Const Path : AnsiString) : AnsiString;
Var S, L, T : AnsiString; Lines : TStrArr; K, P, Q : LongInt; InPod : Boolean;
Begin
  Result := 'undef';
  If Not FileRead(Path, S) Then Exit;
  Lines := SplitStr(ReplaceAll(S, #13, ''), #10);
  InPod := False;
  For K := 0 To High(Lines) Do
  Begin
    L := Lines[K];
    If StartsWith(L, '=') Then
    Begin
      InPod := Not StartsWith(L, '=cut');
      Continue;
    End;
    If InPod Then Continue;
    T := TrimS(L);
    If StartsWith(T, '#') Then Continue;
    { package Nom 1.23; }
    If StartsWith(T, 'package ') Then
    Begin
      Q := Pos(';', T);
      If Q = 0 Then Q := Pos('{', T);
      If Q > 0 Then
      Begin
        T := TrimS(Copy(T, 9, Q - 9));
        P := Pos(' ', T);
        If P > 0 Then
        Begin
          T := TrimS(Copy(T, P + 1, Length(T)));
          If (T <> '') And (T[1] In ['0'..'9', 'v']) Then
          Begin
            Result := T;
            Exit;
          End;
        End;
      End;
      Continue;
    End;
    P := Pos('VERSION', L);
    If P = 0 Then Continue;
    If (P > 1) And Not (L[P - 1] In ['$', ':']) Then Continue;
    Q := PosFrom('=', L, P);
    If (Q = 0) Or ((Q < Length(L)) And (L[Q + 1] In ['=', '~'])) Then Continue;
    T := TrimS(Copy(L, Q + 1, Length(L)));
    { version->declare('1.2.3') / qv('1.2') }
    P := Pos('(', T);
    If (P > 0) And ((Pos('declare', T) > 0) Or (Pos('qv', T) > 0) Or (Pos('version->new', T) > 0)) Then T := Copy(T, P + 1, Length(T));
    If (T <> '') And (T[1] In ['''', '"']) Then
    Begin
      Q := PosFrom(T[1], T, 2);
      If Q > 0 Then
      Begin
        Result := Copy(T, 2, Q - 2);
        If Result = '' Then Result := 'undef';
        Exit;
      End;
    End
    Else If (T <> '') And (T[1] = 'q') And (Length(T) > 2) And (T[2] In ['[', '(', '{', '|', '/']) Then
    Begin
      Q := 3;
      While (Q <= Length(T)) And Not (T[Q] In [']', ')', '}', '|', '/']) Do Inc(Q);
      Result := Copy(T, 3, Q - 3);
      Exit;
    End
    Else
    Begin
      Q := 1;
      While (Q <= Length(T)) And (T[Q] In ['0'..'9', '.', '_', 'v']) Do Inc(Q);
      If Q > 1 Then
      Begin
        Result := Copy(T, 1, Q - 1);
        Exit;
      End;
    End;
  End;
End;

{ module installe ? Ver : version (undef si inconnue) ; Where : fichier
  ou "(PERL.EXE)" pour un module integre }
Function ModInstalled(Const M : AnsiString; Var Ver, Where : AnsiString) : Boolean;
Var D : TStrArr; K : LongInt; F : AnsiString;
Begin
  Result := False;
  Ver := '';
  Where := '';
  D := IncDirs;
  For K := 0 To High(D) Do
  Begin
    F := PathJoin(D[K], NativePath(ModFile(M)));
    If FileExists(F) Then
    Begin
      Ver := ParseVersion(F);
      Where := F;
      Result := True;
      Exit;
    End;
  End;
  CoreInit;
  K := SetFind(CoreSet, M);
  If K >= 0 Then
  Begin
    Ver := CoreSet.Vals[K];
    Where := '(PERL.EXE)';
    Result := True;
  End;
End;

{ nom du paquetage tel qu'ecrit dans le fichier (le disque virtuel du CD
  en direct rend les noms de fichiers en majuscules) }
Function RealPackage(Const F, M : AnsiString) : AnsiString;
Var S, L : AnsiString; Lines : TStrArr; K, P : LongInt;
Begin
  Result := M;
  If Not FileRead(F, S) Then Exit;
  Lines := SplitStr(S, #10);
  For K := 0 To High(Lines) Do
  Begin
    L := TrimS(Lines[K]);
    If Not StartsWith(L, 'package ') Then Continue;
    L := TrimS(Copy(L, 9, Length(L)));
    P := 1;
    While (P <= Length(L)) And (L[P] In ['A'..'Z', 'a'..'z', '0'..'9', '_', ':']) Do Inc(P);
    L := Copy(L, 1, P - 1);
    If UpperS(L) = UpperS(M) Then
    Begin
      Result := L;
      Exit;
    End;
  End;
End;

{ tous les modules installes : noms et versions (site, lib, integres) }
Procedure AllInstalled(Var Names, Vers : TStrArr; WithCore : Boolean);
Var D, F : TStrArr; K, J : LongInt; M, V : AnsiString; Seen : TStrSet;
Begin
  SetLength(Names, 0);
  SetLength(Vers, 0);
  SetInit(Seen, 256);
  D := IncDirs;
  For K := 0 To High(D) Do
  Begin
    SetLength(F, 0);
    ListTree(D[K], '', F);
    For J := 0 To High(F) Do
    Begin
      If Not EndsWith(LowerS(F[J]), '.pm') Then Continue;
      If StartsWith(LowerS(F[J]), 'auto/') Then Continue;
      M := ReplaceAll(Copy(F[J], 1, Length(F[J]) - 3), '/', '::');
      { la casse d'origine se lit dans le fichier (FAT en majuscules) }
      If SetFind(Seen, LowerS(M)) >= 0 Then Continue;
      SetPut(Seen, LowerS(M), '');
      V := ParseVersion(PathJoin(D[K], NativePath(F[J])));
      If M = UpperS(M) Then M := RealPackage(PathJoin(D[K], NativePath(F[J])), M);
      AddStr(Names, M);
      AddStr(Vers, V);
    End;
  End;
  If WithCore Then
  Begin
    CoreInit;
    For K := 0 To High(CoreNames) Do
      If SetFind(Seen, LowerS(CoreNames[K])) < 0 Then
      Begin
        AddStr(Names, CoreNames[K]);
        AddStr(Vers, CoreSet.Vals[SetFind(CoreSet, CoreNames[K])]);
      End;
  End;
End;

{ ---- index des modules (02packages.details.txt.gz) ---- }

Const
  IX_LOOKUP = 1;     { modules demandes (IxWant) }
  IX_SEARCH = 2;     { nom correspondant au motif }
  IX_AUTHOR = 3;     { distributions d'un auteur }
  IX_DUMP = 4;       { -X : tous les noms }
  IX_DIST = 5;       { modules d'une distribution }
  IX_FUZZY = 6;      { -x : noms proches }
  IX_COUNT = 7;      { nombre de lignes }
  IX_DSEARCH = 8;    { chemin de distribution correspondant au motif }
  IX_UNINST = 9;     { modules non installes correspondant au motif }
  IX_MAILRC = 10;    { 01mailrc : auteurs demandes }
  IX_MAILSEARCH = 11;

Var
  IxData : AnsiString;        { index compresse en memoire }
  IxLoaded : Boolean;
  IxOffline : Boolean;        { depot integre (zero:) }
  IxSource : AnsiString;      { d'ou vient l'index }
  IxInBody : Boolean;
  IxWant : TStrSet;           { IX_LOOKUP : nom -> "version chemin" }
  IxFound : LongInt;
  IxPattern : AnsiString;     { IX_SEARCH, IX_FUZZY }
  IxPatIsRe : Boolean;
  IxResults : TStrArr;
  IxMax : LongInt;
  IxCount : LongInt;
  IxAuthors : TStrArr;
  IxDistPath : AnsiString;
  IxLastUpdated : AnsiString;
  IxLineCount : AnsiString;
  MrData : AnsiString;        { 01mailrc compresse }
  MrLoaded : Boolean;
  MrWant : TStrSet;           { identifiant -> "Nom <courriel>" }

Function OfflineIndex : AnsiString; Forward;
Function ReMatch(Const Pat, S : AnsiString; ICase : Boolean) : Boolean; Forward;

{ distance d'edition (Levenshtein) limitee }
Function EditDist(Const A, B : AnsiString) : LongInt;
Var D : Array Of LongInt; I, J, Prev, Cur, C : LongInt;
Begin
  SetLength(D, Length(B) + 1);
  For J := 0 To Length(B) Do D[J] := J;
  For I := 1 To Length(A) Do
  Begin
    Prev := D[0];
    D[0] := I;
    For J := 1 To Length(B) Do
    Begin
      Cur := D[J];
      If LowerCh(A[I]) = LowerCh(B[J]) Then C := Prev Else C := Prev + 1;
      If D[J] + 1 < C Then C := D[J] + 1;
      If D[J - 1] + 1 < C Then C := D[J - 1] + 1;
      D[J] := C;
      Prev := Cur;
    End;
  End;
  Result := D[Length(B)];
End;

{ une ligne de l'index : "Module   version  A/AU/AUTEUR/Dist-1.0.tar.gz" }
Procedure IxLine(Const L : AnsiString);
Var P, Q, R, K : LongInt; M, V, Pa, Au : AnsiString;
Begin
  If Not IxInBody Then
  Begin
    If L = '' Then IxInBody := True
    Else If StartsWith(L, 'Last-Updated:') Then IxLastUpdated := TrimS(Copy(L, 14, Length(L)))
    Else If StartsWith(L, 'Line-Count:') Then IxLineCount := TrimS(Copy(L, 12, Length(L)));
    Exit;
  End;
  If L = '' Then Exit;
  Inc(IxCount);
  P := Pos(' ', L);
  If P = 0 Then Exit;
  M := Copy(L, 1, P - 1);
  Case ZLineProc Of
    IX_DUMP :
      Begin
        Say(M);
        Exit;
      End;
    IX_COUNT : Exit;
    IX_LOOKUP :
      Begin
        K := SetFind(IxWant, M);
        If K < 0 Then Exit;
      End;
    IX_SEARCH :
      If IxPatIsRe Then
      Begin
        If Not ReMatch(IxPattern, M, True) Then Exit;
      End
      Else If LowerS(M) <> LowerS(IxPattern) Then Exit;
    IX_UNINST :
      If Not ReMatch(IxPattern, M, True) Then Exit;
    IX_FUZZY :
      Begin
        If Abs(Length(M) - Length(IxPattern)) > 3 Then Exit;
        If EditDist(M, IxPattern) > 3 Then Exit;
      End;
  End;
  Q := P;
  While (Q <= Length(L)) And (L[Q] = ' ') Do Inc(Q);
  R := Q;
  While (R <= Length(L)) And (L[R] <> ' ') Do Inc(R);
  V := Copy(L, Q, R - Q);
  While (R <= Length(L)) And (L[R] = ' ') Do Inc(R);
  Pa := Copy(L, R, Length(L));
  Case ZLineProc Of
    IX_LOOKUP :
      Begin
        IxWant.Vals[K] := V + ' ' + Pa;
        Inc(IxFound);
        If IxFound >= IxWant.Count Then ZStop := True;
      End;
    IX_SEARCH, IX_FUZZY :
      Begin
        If ZLineProc = IX_FUZZY Then
          AddStr(IxResults, IStr(EditDist(M, IxPattern)) + ' ' + M + ' ' + V + ' ' + Pa)
        Else AddStr(IxResults, M + ' ' + V + ' ' + Pa);
        If (IxMax > 0) And (Length(IxResults) >= IxMax) Then ZStop := True;
      End;
    IX_AUTHOR :
      Begin
        { A/AU/AUTEUR/... }
        Au := Pa;
        If Length(Au) > 5 Then Au := Copy(Au, 6, Length(Au));
        K := Pos('/', Au);
        If K > 0 Then Au := Copy(Au, 1, K - 1);
        If InList(IxAuthors, UpperS(Au)) Then AddStr(IxResults, M + ' ' + V + ' ' + Pa);
      End;
    IX_DIST :
      If Pa = IxDistPath Then AddStr(IxResults, M + ' ' + V);
    IX_DSEARCH :
      If ReMatch(IxPattern, Pa, True) And Not InList(IxResults, Pa) Then AddStr(IxResults, Pa);
    IX_UNINST :
      AddStr(IxResults, M + ' ' + V + ' ' + Pa);
  End;
End;

{ 01mailrc : alias ID "Nom <courriel>" }
Procedure MrLine(Const L : AnsiString);
Var P, Q, K : LongInt; Id, Rest : AnsiString;
Begin
  If Not StartsWith(L, 'alias ') Then Exit;
  P := 7;
  Q := P;
  While (Q <= Length(L)) And (L[Q] <> ' ') Do Inc(Q);
  Id := Copy(L, P, Q - P);
  Rest := TrimS(Copy(L, Q, Length(L)));
  If (Rest <> '') And (Rest[1] = '"') Then Rest := Copy(Rest, 2, Length(Rest) - 2);
  If ZLineProc = IX_MAILRC Then
  Begin
    K := SetFind(MrWant, Id);
    If K >= 0 Then MrWant.Vals[K] := Rest;
  End
  Else If ReMatch(IxPattern, Id, True) Or ReMatch(IxPattern, Rest, True) Then
    AddStr(IxResults, Id + ' ' + Rest);
End;

Procedure ZLine(Const L : AnsiString);
Begin
  If ZLineProc >= IX_MAILRC Then MrLine(L) Else IxLine(L);
End;

{ adresse d'un fichier du miroir }
Function MirrorUrl(Const Base, Rel : AnsiString) : AnsiString;
Begin
  If EndsWith(Base, '/') Then Result := Base + Rel Else Result := Base + '/' + Rel;
End;

Function SourcesDir : AnsiString;
Begin
  Result := CfgGet('keep_source_where');
End;

{ age d'un fichier en jours (-1 s'il n'existe pas) }
Function FileAgeDays(Const F : AnsiString) : LongInt;
Var St : TStatInfo; Now : Int64;
Begin
  Result := -1;
  If Not OsStat(F, St) Then Exit;
  Now := UnixMs Div 1000;
  Result := (Now - St.MTime) Div 86400;
  If Result < 0 Then Result := 0;
End;

{ telecharge un fichier du miroir (essaie chaque adresse de urllist) }
Function MirrorFetch(Const Rel : AnsiString; Var Data : AnsiString; Var From : AnsiString) : Boolean;
Var U : TStrArr; K : LongInt; R : THttpResp;
Begin
  Result := False;
  U := CfgList('urllist');
  For K := 0 To High(U) Do
  Begin
    If StartsWith(LowerS(U[K]), 'zero:') Then Continue;
    Info('Fetching with Zero CPAN (HTTP) :');
    Info(MirrorUrl(U[K], Rel));
    R := HttpGet(MirrorUrl(U[K], Rel));
    If (R.Err = '') And (R.Status = 200) And (R.Body <> '') Then
    Begin
      Data := R.Body;
      From := U[K];
      Result := True;
      Exit;
    End;
    If R.Err <> '' Then Warn('  ' + R.Err)
    Else Warn('  HTTP ' + IStr(R.Status));
  End;
End;

Function OnlyOffline : Boolean;
Var U : TStrArr; K : LongInt;
Begin
  U := CfgList('urllist');
  Result := Length(U) > 0;
  For K := 0 To High(U) Do
    If Not StartsWith(LowerS(U[K]), 'zero:') Then Result := False;
End;

{ charge l'index (cache de moins de index_expire jours, sinon miroir,
  sinon depot integre) }
Function IndexLoad(Force : Boolean) : Boolean;
Var F, From : AnsiString; Age, Exp : LongInt;
Begin
  Result := True;
  If IxLoaded And Not Force Then Exit;
  IxOffline := False;
  If OnlyOffline Then
  Begin
    IxData := OfflineIndex;
    IxOffline := True;
    IxSource := 'zero: (d' + #130 + 'p' + #147 + 't int' + #130 + 'gr' + #130 + ')';
    IxLoaded := True;
    Exit;
  End;
  F := PathJoin(PathJoin(SourcesDir, 'modules'), IfThenS(IS_OS2, '02PACKAG.GZ', '02packages.details.txt.gz'));
  Exp := StrToIntDef(CfgGet('index_expire'), 1);
  Age := FileAgeDays(F);
  If (Not Force) And (Age >= 0) And (Age < Exp) And FileRead(F, IxData) And (GzipStart(IxData) >= 0) Then
  Begin
    IxSource := F;
    IxLoaded := True;
    Exit;
  End;
  If MirrorFetch('modules/02packages.details.txt.gz', IxData, From) And (GzipStart(IxData) >= 0) Then
  Begin
    IxSource := MirrorUrl(From, 'modules/02packages.details.txt.gz');
    MakePath(DirName(F));
    { pas de place (RAMDISK du CD en direct) : l'index reste en memoire }
    If Not RoomFor(F, Length(IxData), 2097152) Or Not FileWrite(F, IxData) Then
      Warn('(index garde en m' + #130 + 'moire seulement : pas de place pour ' + F + ')');
    IxLoaded := True;
    Exit;
  End;
  If (Age >= 0) And FileRead(F, IxData) And (GzipStart(IxData) >= 0) Then
  Begin
    Warn('Miroir injoignable : index en cache de ' + IStr(Age) + ' jour(s) (' + F + ').');
    IxSource := F;
    IxLoaded := True;
    Exit;
  End;
  Warn('Miroir injoignable : utilisation du d' + #130 + 'p' + #147 + 't int' + #130 + 'gr' + #130 + ' de Zero CPAN (zero:).');
  IxData := OfflineIndex;
  IxOffline := True;
  IxSource := 'zero: (d' + #130 + 'p' + #147 + 't int' + #130 + 'gr' + #130 + ')';
  IxLoaded := True;
End;

{ parcourt l'index avec le traitement Proc }
Procedure IndexScan(Proc : LongInt);
Begin
  IndexLoad(False);
  IxInBody := False;
  IxCount := 0;
  If Not GunzipLines(IxData, Proc) Then Warn('Index du CPAN illisible (' + IxSource + ')');
End;

{ cherche des modules : Names -> Vers et Paths ('' si absent) ; les
  reponses sont gardees (IxCache) : un seul parcours de l'index par lot }
Var
  IxCache : TStrSet;

Procedure IndexLookup(Const Names : TStrArr; Var Vers, Paths : TStrArr);
Var K, J, P, Miss : LongInt; V : AnsiString;
Begin
  SetLength(Vers, Length(Names));
  SetLength(Paths, Length(Names));
  If Length(IxCache.Keys) = 0 Then SetInit(IxCache, 256);
  SetInit(IxWant, Length(Names) + 8);
  Miss := 0;
  For K := 0 To High(Names) Do
    If SetFind(IxCache, Names[K]) < 0 Then
    Begin
      SetPut(IxWant, Names[K], '');
      Inc(Miss);
    End;
  IxFound := 0;
  If Miss > 0 Then
  Begin
    IndexScan(IX_LOOKUP);
    For K := 0 To High(IxWant.Keys) Do
      If IxWant.Used[K] Then SetPut(IxCache, IxWant.Keys[K], IxWant.Vals[K]);
  End;
  For K := 0 To High(Names) Do
  Begin
    J := SetFind(IxCache, Names[K]);
    Vers[K] := '';
    Paths[K] := '';
    If J < 0 Then Continue;
    V := IxCache.Vals[J];
    If V <> '' Then
    Begin
      P := Pos(' ', V);
      Vers[K] := Copy(V, 1, P - 1);
      Paths[K] := Copy(V, P + 1, Length(V));
    End;
  End;
End;

Procedure IndexForget;
Begin
  SetLength(IxCache.Keys, 0);
  SetLength(IxCache.Vals, 0);
  SetLength(IxCache.Used, 0);
  IxCache.Count := 0;
End;

Function IndexSearch(Const Pat : AnsiString; IsRe : Boolean; Max : LongInt) : TStrArr;
Begin
  IxPattern := Pat;
  IxPatIsRe := IsRe;
  IxMax := Max;
  SetLength(IxResults, 0);
  IndexScan(IX_SEARCH);
  Result := IxResults;
End;

{ auteurs (01mailrc.txt.gz) }
Function MailrcLoad : Boolean;
Var F, From : AnsiString;
Begin
  Result := True;
  If MrLoaded Then Exit;
  MrLoaded := True;
  If IxOffline Or OnlyOffline Then
  Begin
    MrData := '';
    Result := False;
    Exit;
  End;
  F := PathJoin(PathJoin(SourcesDir, 'authors'), IfThenS(IS_OS2, '01MAILRC.GZ', '01mailrc.txt.gz'));
  If (FileAgeDays(F) >= 0) And (FileAgeDays(F) < 7) And FileRead(F, MrData) Then Exit;
  If MirrorFetch('authors/01mailrc.txt.gz', MrData, From) Then
  Begin
    MakePath(DirName(F));
    FileWrite(F, MrData);
    Exit;
  End;
  MrData := '';
  Result := False;
End;

{ nom complet des auteurs Ids -> Names }
Procedure AuthorNames(Const Ids : TStrArr; Var Names : TStrArr);
Var K, J : LongInt;
Begin
  SetLength(Names, Length(Ids));
  SetInit(MrWant, Length(Ids) + 8);
  For K := 0 To High(Ids) Do SetPut(MrWant, Ids[K], '');
  If MailrcLoad And (MrData <> '') Then GunzipLines(MrData, IX_MAILRC);
  For K := 0 To High(Ids) Do
  Begin
    J := SetFind(MrWant, Ids[K]);
    If (J >= 0) And (MrWant.Vals[J] <> '') Then Names[K] := MrWant.Vals[J]
    Else If IxOffline And (Ids[K] = 'ZERO') Then Names[K] := 'OS2-Zero <support@gladir.com>'
    Else Names[K] := '';
  End;
End;

{ identifiant de l'auteur d'un chemin A/AU/AUTEUR/... }
Function PathAuthor(Const Pa : AnsiString) : AnsiString;
Var S : AnsiString; K : LongInt;
Begin
  S := Pa;
  If Length(S) > 5 Then S := Copy(S, 6, Length(S));
  K := Pos('/', S);
  If K > 0 Then Result := Copy(S, 1, K - 1) Else Result := S;
End;

{ nom de distribution d'un chemin : Text-Trim-1.04 }
Function PathDist(Const Pa : AnsiString) : AnsiString;
Var S : AnsiString;
Begin
  S := BaseName(Pa);
  If EndsWith(S, '.tar.gz') Then S := Copy(S, 1, Length(S) - 7)
  Else If EndsWith(S, '.tgz') Then S := Copy(S, 1, Length(S) - 4)
  Else If EndsWith(S, '.tar.bz2') Then S := Copy(S, 1, Length(S) - 8)
  Else If EndsWith(S, '.zip') Then S := Copy(S, 1, Length(S) - 4)
  Else If EndsWith(S, '.tar') Then S := Copy(S, 1, Length(S) - 4);
  Result := S;
End;

{ Text-Trim-1.04 -> Text-Trim }
Function DistBaseName(Const D : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(D);
  While (K > 0) And (D[K] <> '-') Do Dec(K);
  If (K > 1) And (K < Length(D)) And (D[K + 1] In ['0'..'9', 'v']) Then Result := Copy(D, 1, K - 1)
  Else Result := D;
End;


{ ==================================================================== }
{ Partie 7 - Meta-donnees des distributions (META.json, META.yml,      }
{            Makefile.PL, Build.PL)                                    }
{ ==================================================================== }

Var
  MetaKeys, MetaVals : TStrArr;   { chemins "prereqs/runtime/requires/X" }

Procedure MetaPut(Const K, V : AnsiString);
Begin
  AddStr(MetaKeys, K);
  AddStr(MetaVals, V);
End;

Function MetaGet(Const K : AnsiString) : AnsiString;
Var I : LongInt;
Begin
  Result := '';
  For I := 0 To High(MetaKeys) Do
    If MetaKeys[I] = K Then
    Begin
      Result := MetaVals[I];
      Exit;
    End;
End;

{ ---- JSON : chaque valeur simple devient "chemin=valeur" ---- }

Procedure JsSkip(Const S : AnsiString; Var P : LongInt);
Begin
  While (P <= Length(S)) And (S[P] In [' ', #9, #10, #13]) Do Inc(P);
End;

Function JsString(Const S : AnsiString; Var P : LongInt) : AnsiString;
Var C : Char; U : LongInt;
Begin
  Result := '';
  Inc(P);
  While (P <= Length(S)) And (S[P] <> '"') Do
  Begin
    C := S[P];
    If (C = '\') And (P < Length(S)) Then
    Begin
      Inc(P);
      Case S[P] Of
        'n' : Result := Result + #10;
        't' : Result := Result + #9;
        'r' : Result := Result + #13;
        'b', 'f' : ;
        'u' :
          Begin
            U := 0;
            If P + 4 <= Length(S) Then
              U := HexVal(S[P + 1]) * 4096 + HexVal(S[P + 2]) * 256 + HexVal(S[P + 3]) * 16 + HexVal(S[P + 4]);
            P := P + 4;
            If U < 128 Then Result := Result + Chr(U) Else Result := Result + '?';
          End;
      Else
        Result := Result + S[P];
      End;
    End
    Else Result := Result + C;
    Inc(P);
  End;
  Inc(P);
End;

Procedure JsValue(Const S : AnsiString; Var P : LongInt; Const Path : AnsiString; Depth : LongInt);
Var K : AnsiString; Idx, Q : LongInt;
Begin
  JsSkip(S, P);
  If (P > Length(S)) Or (Depth > 40) Then Exit;
  Case S[P] Of
    '{' :
      Begin
        Inc(P);
        Repeat
          JsSkip(S, P);
          If (P > Length(S)) Or (S[P] = '}') Then Break;
          If S[P] = ',' Then
          Begin
            Inc(P);
            Continue;
          End;
          If S[P] <> '"' Then Break;
          K := JsString(S, P);
          JsSkip(S, P);
          If (P <= Length(S)) And (S[P] = ':') Then Inc(P);
          If Path = '' Then JsValue(S, P, K, Depth + 1)
          Else JsValue(S, P, Path + '/' + K, Depth + 1);
        Until False;
        Inc(P);
      End;
    '[' :
      Begin
        Inc(P);
        Idx := 0;
        Repeat
          JsSkip(S, P);
          If (P > Length(S)) Or (S[P] = ']') Then Break;
          If S[P] = ',' Then
          Begin
            Inc(P);
            Continue;
          End;
          Q := P;
          JsValue(S, P, Path + '/' + IStr(Idx), Depth + 1);
          If P = Q Then Break;
          Inc(Idx);
        Until False;
        Inc(P);
      End;
    '"' : MetaPut(Path, JsString(S, P));
  Else
    Q := P;
    While (P <= Length(S)) And Not (S[P] In [',', '}', ']', ' ', #9, #10, #13]) Do Inc(P);
    K := Copy(S, Q, P - Q);
    If K = 'null' Then K := '';
    MetaPut(Path, K);
    If P = Q Then Inc(P);
  End;
End;

Procedure ParseMetaJson(Const S : AnsiString);
Var P : LongInt;
Begin
  P := 1;
  JsValue(S, P, '', 0);
End;

{ ---- YAML (sous-ensemble de META.yml : cles imbriquees, listes) ---- }

Function YUnquote(Const V0 : AnsiString) : AnsiString;
Var V : AnsiString;
Begin
  V := TrimS(V0);
  If (Length(V) >= 2) And (((V[1] = '''') And (V[Length(V)] = '''')) Or ((V[1] = '"') And (V[Length(V)] = '"'))) Then
    V := Copy(V, 2, Length(V) - 2);
  If V = '~' Then V := '';
  Result := V;
End;

Procedure ParseMetaYml(Const S : AnsiString);
Var Lines : TStrArr; K, Ind, C, Depth, J : LongInt; L, Key, Val, Path : AnsiString;
    Stack : Array[0..15] Of AnsiString; Inds : Array[0..15] Of LongInt; Cnt : Array[0..15] Of LongInt;
Begin
  Lines := SplitStr(ReplaceAll(S, #13, ''), #10);
  Depth := 0;
  Inds[0] := -1;
  For K := 0 To High(Lines) Do
  Begin
    L := Lines[K];
    If (TrimS(L) = '') Or StartsWith(TrimS(L), '#') Or StartsWith(L, '---') Then Continue;
    Ind := 0;
    While (Ind < Length(L)) And (L[Ind + 1] = ' ') Do Inc(Ind);
    L := TrimS(L);
    While (Depth > 0) And (Ind <= Inds[Depth]) Do Dec(Depth);
    Path := '';
    For J := 1 To Depth Do
      If Path = '' Then Path := Stack[J] Else Path := Path + '/' + Stack[J];
    If StartsWith(L, '- ') Then
    Begin
      Val := YUnquote(Copy(L, 3, Length(L)));
      If Path <> '' Then
      Begin
        MetaPut(Path + '/' + IStr(Cnt[Depth]), Val);
        Inc(Cnt[Depth]);
      End;
      Continue;
    End;
    C := Pos(':', L);
    If C = 0 Then Continue;
    Key := YUnquote(Copy(L, 1, C - 1));
    Val := TrimS(Copy(L, C + 1, Length(L)));
    If Val = '' Then
    Begin
      If Depth < 15 Then
      Begin
        Inc(Depth);
        Stack[Depth] := Key;
        Inds[Depth] := Ind;
        Cnt[Depth] := 0;
      End;
    End
    Else
    Begin
      If Path = '' Then MetaPut(Key, YUnquote(Val)) Else MetaPut(Path + '/' + Key, YUnquote(Val));
    End;
  End;
End;

{ ---- Makefile.PL / Build.PL : cles connues lues par motif ---- }

{ contenu entre accolades apres "Cle =>" ; '' si absent }
Function PlBlock(Const S, Key : AnsiString) : AnsiString;
Var P, Q, D : LongInt;
Begin
  Result := '';
  P := Pos(Key, S);
  While P > 0 Do
  Begin
    Q := P + Length(Key);
    While (Q <= Length(S)) And (S[Q] In [' ', #9, '''', '"']) Do Inc(Q);
    If Copy(S, Q, 2) = '=>' Then
    Begin
      Q := Q + 2;
      While (Q <= Length(S)) And (S[Q] In [' ', #9, #10, #13]) Do Inc(Q);
      If (Q <= Length(S)) And (S[Q] = '{') Then
      Begin
        D := 1;
        P := Q + 1;
        Inc(Q);
        While (Q <= Length(S)) And (D > 0) Do
        Begin
          If S[Q] = '{' Then Inc(D) Else If S[Q] = '}' Then Dec(D);
          Inc(Q);
        End;
        Result := Copy(S, P, Q - P - 1);
        Exit;
      End;
    End;
    P := PosFrom(Key, S, P + 1);
  End;
End;

{ valeur simple apres "Cle =>" }
Function PlScalar(Const S, Key : AnsiString) : AnsiString;
Var P, Q : LongInt;
Begin
  Result := '';
  P := Pos(Key, S);
  While P > 0 Do
  Begin
    Q := P + Length(Key);
    While (Q <= Length(S)) And (S[Q] In [' ', #9, '''', '"']) Do Inc(Q);
    If Copy(S, Q, 2) = '=>' Then
    Begin
      Q := Q + 2;
      Result := ParsePerlScalar(S, Q);
      Exit;
    End;
    P := PosFrom(Key, S, P + 1);
  End;
End;

{ 'Mod::Name' => '1.0', ... -> MetaPut(Prefix/Mod::Name, 1.0) }
Procedure PlPairs(Const B, Prefix : AnsiString);
Var P, Q : LongInt; K, V : AnsiString;
Begin
  P := 1;
  While P <= Length(B) Do
  Begin
    While (P <= Length(B)) And (B[P] In [' ', #9, #10, #13, ',']) Do Inc(P);
    If P > Length(B) Then Break;
    If B[P] = '#' Then
    Begin
      While (P <= Length(B)) And (B[P] <> #10) Do Inc(P);
      Continue;
    End;
    Q := P;
    K := ParsePerlScalar(B, P);
    While (P <= Length(B)) And (B[P] In [' ', #9]) Do Inc(P);
    If Copy(B, P, 2) = '=>' Then P := P + 2
    Else If (P <= Length(B)) And (B[P] = ',') Then Inc(P)
    Else
    Begin
      If P = Q Then Inc(P);
      Continue;
    End;
    V := ParsePerlScalar(B, P);
    If (K <> '') And (K[1] In ['A'..'Z', 'a'..'z', '_']) Then MetaPut(Prefix + '/' + K, V);
    If P = Q Then Inc(P);
  End;
End;

{ elements d'un tableau apres "Cle =>" : [ 'a', "b" ] }
Function PlList(Const S, Key : AnsiString) : TStrArr;
Var P, Q, E : LongInt; V : AnsiString;
Begin
  SetLength(Result, 0);
  P := Pos(Key, S);
  If P = 0 Then Exit;
  Q := P + Length(Key);
  While (Q <= Length(S)) And (S[Q] In [' ', #9, '''', '"']) Do Inc(Q);
  If Copy(S, Q, 2) <> '=>' Then Exit;
  Q := Q + 2;
  While (Q <= Length(S)) And (S[Q] In [' ', #9, #10, #13]) Do Inc(Q);
  If (Q > Length(S)) Or (S[Q] <> '[') Then Exit;
  E := PosFrom(']', S, Q);
  If E = 0 Then Exit;
  Inc(Q);
  While Q < E Do
  Begin
    While (Q < E) And (S[Q] In [' ', #9, #10, #13, ',']) Do Inc(Q);
    If Q >= E Then Break;
    P := Q;
    V := ParsePerlScalar(S, Q);
    If Q = P Then Break;
    If V <> '' Then AddStr(Result, V);
  End;
End;

Procedure ParseMakefilePL(Const S : AnsiString);
Var L : TStrArr; K : LongInt;
Begin
  L := PlList(S, 'EXE_FILES');
  For K := 0 To High(L) Do MetaPut('x_exe_files/' + IStr(K), L[K]);
  If MetaGet('name') = '' Then MetaPut('name', ReplaceAll(PlScalar(S, 'NAME'), '::', '-'));
  If MetaGet('x_module') = '' Then MetaPut('x_module', PlScalar(S, 'NAME'));
  If MetaGet('x_version_from') = '' Then MetaPut('x_version_from', PlScalar(S, 'VERSION_FROM'));
  If MetaGet('abstract') = '' Then MetaPut('abstract', PlScalar(S, 'ABSTRACT'));
  PlPairs(PlBlock(S, 'PREREQ_PM'), 'prereqs/runtime/requires');
  PlPairs(PlBlock(S, 'BUILD_REQUIRES'), 'prereqs/build/requires');
  PlPairs(PlBlock(S, 'TEST_REQUIRES'), 'prereqs/test/requires');
  PlPairs(PlBlock(S, 'CONFIGURE_REQUIRES'), 'prereqs/configure/requires');
  { Build.PL (Module::Build) }
  PlPairs(PlBlock(S, 'requires'), 'prereqs/runtime/requires');
  PlPairs(PlBlock(S, 'build_requires'), 'prereqs/build/requires');
  PlPairs(PlBlock(S, 'test_requires'), 'prereqs/test/requires');
End;

{ lit les meta-donnees d'une distribution deballee dans Dir }
Procedure LoadMeta(Const Dir : AnsiString);
Var S : AnsiString; K : LongInt; Old : TStrArr;
Begin
  SetLength(MetaKeys, 0);
  SetLength(MetaVals, 0);
  If FileRead(PathJoin(Dir, 'MYMETA.json'), S) Or FileRead(PathJoin(Dir, 'META.json'), S) Then
    ParseMetaJson(S)
  Else If FileRead(PathJoin(Dir, 'MYMETA.yml'), S) Or FileRead(PathJoin(Dir, 'META.yml'), S) Then
  Begin
    ParseMetaYml(S);
    { META.yml 1.x : requires / build_requires / test_requires }
    SetLength(Old, 0);
    For K := 0 To High(MetaKeys) Do
    Begin
      If StartsWith(MetaKeys[K], 'requires/') Then
        AddStr(Old, 'prereqs/runtime/requires/' + Copy(MetaKeys[K], 10, Length(MetaKeys[K])) + #1 + MetaVals[K])
      Else If StartsWith(MetaKeys[K], 'build_requires/') Then
        AddStr(Old, 'prereqs/build/requires/' + Copy(MetaKeys[K], 16, Length(MetaKeys[K])) + #1 + MetaVals[K])
      Else If StartsWith(MetaKeys[K], 'test_requires/') Then
        AddStr(Old, 'prereqs/test/requires/' + Copy(MetaKeys[K], 15, Length(MetaKeys[K])) + #1 + MetaVals[K])
      Else If StartsWith(MetaKeys[K], 'configure_requires/') Then
        AddStr(Old, 'prereqs/configure/requires/' + Copy(MetaKeys[K], 20, Length(MetaKeys[K])) + #1 + MetaVals[K]);
    End;
    For K := 0 To High(Old) Do
      MetaPut(Copy(Old[K], 1, Pos(#1, Old[K]) - 1), Copy(Old[K], Pos(#1, Old[K]) + 1, Length(Old[K])));
  End;
  { le Makefile.PL complete (ou remplace) ce qui manque }
  If FileRead(PathJoin(Dir, 'Makefile.PL'), S) Then ParseMakefilePL(S)
  Else If FileRead(PathJoin(Dir, 'Build.PL'), S) Then ParseMakefilePL(S);
End;

{ prerequis d'une phase : noms et versions }
Procedure MetaPrereqs(Const Phase : AnsiString; Var Names, Vers : TStrArr);
Var K : LongInt; Pre, M : AnsiString;
Begin
  Pre := 'prereqs/' + Phase + '/requires/';
  For K := 0 To High(MetaKeys) Do
    If StartsWith(MetaKeys[K], Pre) Then
    Begin
      M := Copy(MetaKeys[K], Length(Pre) + 1, Length(MetaKeys[K]));
      If (M = '') Or InList(Names, M) Then Continue;
      AddStr(Names, M);
      AddStr(Vers, MetaVals[K]);
    End;
End;

{ ---- la distribution contient-elle du code C (XS) ? ---- }

Function XsReason(Const Dir : AnsiString) : AnsiString;
Var F : TStrArr; K : LongInt; L, S : AnsiString;
Begin
  Result := '';
  SetLength(F, 0);
  ListTree(Dir, '', F);
  For K := 0 To High(F) Do
  Begin
    L := LowerS(F[K]);
    If StartsWith(L, 't/') Or StartsWith(L, 'xt/') Or StartsWith(L, 'inc/') Then Continue;
    If EndsWith(L, '.xs') Or EndsWith(L, '.c') Or EndsWith(L, '.cpp') Or EndsWith(L, '.cc') Or
       EndsWith(L, '.h') Or EndsWith(L, '.swg') Or EndsWith(L, '.i') Then
    Begin
      Result := 'fichier ' + F[K];
      Exit;
    End;
  End;
  If FileRead(PathJoin(Dir, 'Makefile.PL'), S) Then
  Begin
    If (Pos('Inline::', S) > 0) Or (Pos('XSMULTI', S) > 0) Or (Pos('OBJECT', S) > 0) Then
      Result := 'Makefile.PL (compilation C)';
  End;
  If FileRead(PathJoin(Dir, 'Build.PL'), S) Then
    If (Pos('c_source', S) > 0) Or (Pos('xs_files', S) > 0) Then
      Result := 'Build.PL (compilation C)';
End;


{ ==================================================================== }
{ Partie 8 - Distributions : get, make, test, install, clean           }
{ ==================================================================== }

Const
  DS_NONE = 0;
  DS_GOT = 1;
  DS_MADE = 2;
  DS_TESTED = 3;
  DS_INSTALLED = 4;
  DS_FAILED = -1;

Var
  DsPath, DsDir, DsName : TStrArr;  { chemin A/AU/AUTEUR/Dist-1.0.tar.gz }
  DsState : TIntArr;
  DsTestFail : TBoolArr;
  DsBusy : TBoolArr;                { en cours (dependances circulaires) }
  OptForce, OptNotest, OptDryRun : Boolean;
  FailCount : LongInt;              { distributions en echec (code de sortie) }
  FailList : TStrArr;
  Depth : LongInt;

Function OfflineDist(Const Path : AnsiString; Var Data : AnsiString) : Boolean; Forward;
Function InstallModule(Const M, MinVer : AnsiString; Const Why : AnsiString) : Boolean; Forward;
Function DistDo(Const Path, Goal : AnsiString) : Boolean; Forward;

{ chemin du programme Perl : variable ZPERL, sinon C:\PERL.EXE (Linux :
  ./perl a cote de ce programme) }
Function PerlExe : AnsiString;
Begin
  Result := GetEnvVar('ZPERL');
  If Result <> '' Then Exit;
{$IFDEF OS2PC}
  Result := 'C:\PERL.EXE';
{$ELSE}
  Result := PathJoin(DirName(GetExePath), 'perl');
  If Not FileExists(Result) Then Result := 'perl';
{$ENDIF}
End;

{ A/AU/AUTEUR/Dist.tar.gz -> AUTEUR/Dist.tar.gz }
Function ShortPath(Const P : AnsiString) : AnsiString;
Begin
  If (Length(P) > 5) And (P[2] = '/') And (P[5] = '/') Then Result := Copy(P, 6, Length(P))
  Else Result := P;
End;

{ AUTEUR/Dist.tar.gz -> A/AU/AUTEUR/Dist.tar.gz }
Function LongPath(Const P : AnsiString) : AnsiString;
Var K : LongInt; A : AnsiString;
Begin
  Result := P;
  If (Length(P) > 5) And (P[2] = '/') And (P[5] = '/') Then Exit;
  K := Pos('/', P);
  If K < 2 Then Exit;
  A := UpperS(Copy(P, 1, K - 1));
  Result := A[1] + '/' + Copy(A, 1, 2) + '/' + A + Copy(P, K, Length(P));
End;

Function DsIndex(Const Path : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(DsPath) Do
    If DsPath[K] = Path Then
    Begin
      Result := K;
      Exit;
    End;
End;

Function DsAdd(Const Path : AnsiString) : LongInt;
Begin
  Result := DsIndex(Path);
  If Result >= 0 Then Exit;
  AddStr(DsPath, Path);
  AddStr(DsDir, '');
  AddStr(DsName, PathDist(Path));
  SetLength(DsState, Length(DsPath));
  SetLength(DsTestFail, Length(DsPath));
  SetLength(DsBusy, Length(DsPath));
  Result := High(DsPath);
  DsState[Result] := DS_NONE;
  DsTestFail[Result] := False;
  DsBusy[Result] := False;
End;

Procedure Status(Const Path, Cmd : AnsiString; Ok : Boolean);
Begin
  Say('  ' + ShortPath(Path));
  If Ok Then Say('  ' + Cmd + ' -- OK')
  Else Say('  ' + Cmd + ' -- NOT OK');
End;

Procedure Fail(Const Path, Why : AnsiString);
Var K : LongInt;
Begin
  K := DsAdd(Path);
  DsState[K] := DS_FAILED;
  If Not InList(FailList, ShortPath(Path)) Then
  Begin
    AddStr(FailList, ShortPath(Path));
    Inc(FailCount);
  End;
  If Why <> '' Then Warn(Why);
End;

{ telecharge l'archive d'une distribution (cache keep_source_where) }
Function DistFetch(Const Path : AnsiString; Var Data : AnsiString) : Boolean;
Var F, From : AnsiString; Saved : Boolean;
Begin
  Result := False;
  F := PathJoin(PathJoin(PathJoin(SourcesDir, 'authors'), 'id'), NativePath(Path));
  If FileRead(F, Data) And (Data <> '') Then
  Begin
    Info('Fichier d' + #130 + 'j' + #133 + ' pr' + #130 + 'sent : ' + F);
    Result := True;
    Exit;
  End;
  If OfflineDist(Path, Data) Then
  Begin
    Info('Distribution du d' + #130 + 'p' + #147 + 't int' + #130 + 'gr' + #130 + ' (zero:) : ' + ShortPath(Path));
    Result := True;
  End
  Else If Not IxOffline Then
    Result := MirrorFetch('authors/id/' + Path, Data, From);
  If Not Result Then Exit;
  MakePath(DirName(F));
  Saved := RoomFor(F, Length(Data), 524288) And FileWrite(F, Data);
  If Not Saved Then Info('(archive gard' + #130 + 'e en m' + #130 + 'moire : pas de place pour ' + F + ')');
End;

{ deballe une archive sous build_dir ; rend le repertoire de la distribution }
Function DistUnpack(Const Path, Data, BuildRoot : AnsiString; Var Dir : AnsiString) : Boolean;
Var Top, N : AnsiString; K, Cnt : LongInt;
Begin
  Result := False;
  Dir := '';
  If Not ReadArchive(Data) Then
  Begin
    Warn('Archive illisible : ' + ShortPath(Path) + ' (seuls .tar.gz, .tgz et .tar sont pris en charge)');
    Exit;
  End;
  If Length(TarNames) = 0 Then
  Begin
    Warn('Archive vide : ' + ShortPath(Path));
    Exit;
  End;
  { repertoire de tete commun ? }
  Top := TarNames[0];
  If StartsWith(Top, './') Then Top := Copy(Top, 3, Length(Top));
  K := Pos('/', Top);
  If K > 0 Then Top := Copy(Top, 1, K - 1)
  Else If TarKinds[0] <> 2 Then Top := '';
  For K := 0 To High(TarNames) Do
  Begin
    N := TarNames[K];
    If StartsWith(N, './') Then N := Copy(N, 3, Length(N));
    If (Top <> '') And Not StartsWith(N, Top + '/') And (N <> Top) Then Top := '';
  End;
  If Top = '' Then
  Begin
    Dir := PathJoin(BuildRoot, PathDist(Path));
    If CfgBool('build_dir_reuse') = False Then RemoveTree(Dir);
    MakePath(Dir);
    Cnt := ExtractArchive(Dir);
  End
  Else
  Begin
    Dir := PathJoin(BuildRoot, Top);
    If CfgBool('build_dir_reuse') = False Then RemoveTree(Dir);
    MakePath(BuildRoot);
    Cnt := ExtractArchive(BuildRoot);
  End;
  SetLength(TarNames, 0);
  SetLength(TarData, 0);
  SetLength(TarKinds, 0);
  If Cnt = 0 Then
  Begin
    Warn('Impossible d''' + #130 + 'crire les fichiers dans ' + Dir + ' (disque plein ?)');
    Exit;
  End;
  Result := DirExists(Dir);
End;

Function DistGet(Idx : LongInt) : Boolean;
Var Data, Dir, Path : AnsiString;
Begin
  Result := DsState[Idx] >= DS_GOT;
  If Result Then Exit;
  Path := DsPath[Idx];
  If StartsWith(Path, '@dir:') Then
  Begin
    DsDir[Idx] := Copy(Path, 6, Length(Path));
    DsState[Idx] := DS_GOT;
    Result := True;
    Exit;
  End;
  Say('Running get for ' + ShortPath(Path));
  If StartsWith(Path, '@file:') Then
  Begin
    If Not FileRead(Copy(Path, 7, Length(Path)), Data) Then
    Begin
      Fail(Path, 'Fichier introuvable : ' + Copy(Path, 7, Length(Path)));
      Exit;
    End;
  End
  Else If Not DistFetch(Path, Data) Then
  Begin
    Fail(Path, 'Impossible de t' + #130 + 'l' + #130 + 'charger ' + ShortPath(Path));
    Exit;
  End;
  If Not DistUnpack(Path, Data, CfgGet('build_dir'), Dir) Then
  Begin
    Fail(Path, '');
    Exit;
  End;
  Info('D' + #130 + 'ball' + #130 + ' dans ' + Dir);
  DsDir[Idx] := Dir;
  DsState[Idx] := DS_GOT;
  Result := True;
End;

{ fichiers du MANIFEST absents }
Function KitComplete(Const Dir : AnsiString) : Boolean;
Var S, F : AnsiString; L : TStrArr; K, Miss : LongInt;
Begin
  Result := True;
  If Not FileRead(PathJoin(Dir, 'MANIFEST'), S) Then Exit;
  Say('Checking if your kit is complete...');
  L := SplitStr(ReplaceAll(S, #13, ''), #10);
  Miss := 0;
  For K := 0 To High(L) Do
  Begin
    F := TrimS(L[K]);
    If (F = '') Or StartsWith(F, '#') Then Continue;
    If Pos(' ', F) > 0 Then F := Copy(F, 1, Pos(' ', F) - 1);
    If Pos(#9, F) > 0 Then F := Copy(F, 1, Pos(#9, F) - 1);
    If StartsWith(F, '''') Then Continue;
    If Not PathExists(PathJoin(Dir, NativePath(F))) Then
    Begin
      If Miss = 0 Then Say('Warning: the following files are missing in your kit:');
      Say(#9 + F);
      Inc(Miss);
    End;
  End;
  If Miss = 0 Then Say('Looks good') Else Say('Please inform the author.');
End;

{ installe les prerequis d'une phase ; False si l'un manque }
Function Prereqs(Idx : LongInt) : Boolean;
Var N, V, Need, NV, NP : TStrArr; K : LongInt; Pol, Ver, Where : AnsiString;
Begin
  Result := True;
  SetLength(N, 0);
  SetLength(V, 0);
  MetaPrereqs('configure', N, V);
  MetaPrereqs('build', N, V);
  MetaPrereqs('runtime', N, V);
  If Not OptNotest Then MetaPrereqs('test', N, V);
  Pol := LowerS(CfgGet('prerequisites_policy'));
  { un seul parcours de l'index pour tous les prerequis absents }
  SetLength(Need, 0);
  For K := 0 To High(N) Do
    If (N[K] <> 'perl') And Not IsBuildTool(N[K]) And Not ModInstalled(N[K], Ver, Where) Then AddStr(Need, N[K]);
  If Length(Need) > 0 Then IndexLookup(Need, NV, NP);
  For K := 0 To High(N) Do
  Begin
    If (N[K] = 'perl') Then
    Begin
      If VCmp(PERL_VERSION, V[K]) < 0 Then
      Begin
        Warn('Cette distribution demande perl ' + V[K] + ' (Zero Perl suit ' + PERL_VERSION + ')');
        Result := False;
      End;
      Continue;
    End;
    If IsBuildTool(N[K]) Then Continue;
    If Not InstallModule(N[K], V[K], DsName[Idx]) Then
    Begin
      If Pol = 'ignore' Then Continue;
      Warn('Pr' + #130 + 'requis non satisfait : ' + N[K] + ' ' + V[K]);
      Result := False;
    End;
  End;
End;

{ blib : copie de lib/ (ou des .pm du haut) et des scripts }
Function BuildBlib(Const Dir : AnsiString) : LongInt;
Var F, Exe : TStrArr; K : LongInt; L, Dst, Modu, Pfx : AnsiString;
Begin
  Result := 0;
  RemoveTree(PathJoin(Dir, 'blib'));
  MakePath(PathJoin(PathJoin(Dir, 'blib'), 'lib'));
  MakePath(PathJoin(PathJoin(Dir, 'blib'), 'arch'));
  SetLength(F, 0);
  ListTree(Dir, '', F);
  Modu := MetaGet('x_module');
  Pfx := '';
  If Pos('::', Modu) > 0 Then
  Begin
    Pfx := ReplaceAll(Modu, '::', '/');
    Pfx := DirName(Pfx);
  End;
  { scripts : seulement ceux de EXE_FILES (comme ExtUtils::MakeMaker) }
  SetLength(Exe, 0);
  For K := 0 To High(MetaKeys) Do
    If StartsWith(MetaKeys[K], 'x_exe_files/') Then AddStr(Exe, MetaVals[K]);
  For K := 0 To High(F) Do
  Begin
    L := LowerS(F[K]);
    Dst := '';
    If StartsWith(L, 'lib/') Then
    Begin
      If EndsWith(L, '.pm') Or EndsWith(L, '.pod') Or EndsWith(L, '.pl') Or EndsWith(L, '.txt') Or EndsWith(L, '.json') Or EndsWith(L, '.dat') Then
        Dst := 'blib/lib/' + Copy(F[K], 5, Length(F[K]))
      Else If EndsWith(L, '.pm.pl') Then
        Warn('Fichier g' + #130 + 'n' + #130 + 'r' + #130 + ' non pris en charge : ' + F[K]);
    End
    Else If (Pos('/', L) = 0) And EndsWith(L, '.pm') Then
    Begin
      { vieille distribution : Module.pm au sommet }
      If Pfx <> '' Then Dst := 'blib/lib/' + Pfx + '/' + F[K]
      Else Dst := 'blib/lib/' + F[K];
    End
    Else If InList(Exe, F[K]) Then
      Dst := 'blib/script/' + BaseName(F[K]);
    If Dst = '' Then Continue;
    Say('cp ' + F[K] + ' ' + Dst);
    If CopyFile(PathJoin(Dir, NativePath(F[K])), PathJoin(Dir, NativePath(Dst))) Then Inc(Result);
  End;
End;

Function DistMake(Idx : LongInt) : Boolean;
Var Path, Dir, X, Cfg : AnsiString; SaveK, SaveV : TStrArr; PreOk : Boolean;
Begin
  Result := DsState[Idx] >= DS_MADE;
  If Result Then Exit;
  If Not DistGet(Idx) Then Exit;
  Path := DsPath[Idx];
  Dir := DsDir[Idx];
  LoadMeta(Dir);
  If FileExists(PathJoin(Dir, 'Makefile.PL')) Then Cfg := 'Makefile.PL'
  Else If FileExists(PathJoin(Dir, 'Build.PL')) Then Cfg := 'Build.PL'
  Else Cfg := '';
  Say('Configuring ' + ShortPath(Path) + ' with ' + IfThenS(Cfg = '', '(aucun Makefile.PL)', Cfg));
  KitComplete(Dir);
  X := XsReason(Dir);
  If (X <> '') And Not OptForce Then
  Begin
    Warn('');
    Warn('*** ' + DsName[Idx] + ' contient du code C (XS) : ' + X + '.');
    Warn('*** Zero Perl n''a pas de compilateur C ni de chargeur de modules');
    Warn('*** binaires : seuls les modules en Perl pur peuvent ' + #136 + 'tre install' + #130 + 's.');
    Warn('*** Cherchez une version en Perl pur (souvent nomm' + #130 + 'e ...::PP).');
    Status(Path, 'perl ' + Cfg, False);
    Fail(Path, '');
    Exit;
  End;
  Say('Zero CPAN : pas de make, construction int' + #130 + 'gr' + #130 + 'e (blib).');
  Status(Path, 'perl ' + Cfg, True);
  If MetaGet('name') <> '' Then Info('Distribution : ' + MetaGet('name') + ' ' + MetaGet('version'));
  DsBusy[Idx] := True;
  SaveK := Copy(MetaKeys, 0, Length(MetaKeys));
  SaveV := Copy(MetaVals, 0, Length(MetaVals));
  PreOk := Prereqs(Idx);
  { les prerequis ont lu leurs propres meta-donnees : on remet les notres }
  MetaKeys := SaveK;
  MetaVals := SaveV;
  If Not PreOk Then
  Begin
    DsBusy[Idx] := False;
    If Not OptForce Then
    Begin
      Say('  ' + ShortPath(Path));
      Say('  Has already been unwrapped into directory ' + Dir);
      Say('  ' + DsName[Idx] + ' : pr' + #130 + 'requis manquants, make NOT OK');
      Fail(Path, '');
      Exit;
    End;
  End;
  DsBusy[Idx] := False;
  Say('Running make for ' + ShortPath(Path));
  BuildBlib(Dir);
  Status(Path, 'make', True);
  DsState[Idx] := DS_MADE;
  Result := True;
End;

{ resultat TAP d'un fichier de test }
Procedure TapCount(Const Outp : AnsiString; Var Planned, Run, Failed, Skipped : LongInt; Var SkipAll : AnsiString);
Var L : TStrArr; K, P : LongInt; T : AnsiString;
Begin
  Planned := -1; Run := 0; Failed := 0; Skipped := 0; SkipAll := '';
  L := SplitStr(ReplaceAll(Outp, #13, ''), #10);
  For K := 0 To High(L) Do
  Begin
    T := L[K];
    If StartsWith(T, '1..') Then
    Begin
      P := 4;
      While (P <= Length(T)) And (T[P] In ['0'..'9']) Do Inc(P);
      Planned := StrToIntDef(Copy(T, 4, P - 4), 0);
      If (Planned = 0) Then
      Begin
        P := Pos('#', T);
        If P > 0 Then SkipAll := TrimS(Copy(T, P + 1, Length(T)))
        Else SkipAll := 'no tests';
        If StartsWith(UpperS(SkipAll), 'SKIP') Then SkipAll := TrimS(Copy(SkipAll, 5, Length(SkipAll)));
      End;
    End
    Else If StartsWith(T, 'ok') And ((Length(T) = 2) Or (T[3] In [' ', #9])) Then
    Begin
      Inc(Run);
      If Pos('# skip', LowerS(T)) > 0 Then Inc(Skipped);
    End
    Else If StartsWith(T, 'not ok') And ((Length(T) = 6) Or (T[7] In [' ', #9])) Then
    Begin
      Inc(Run);
      If Pos('# todo', LowerS(T)) = 0 Then Inc(Failed);
    End;
  End;
End;

Function DistTest(Idx : LongInt) : Boolean;
Var Path, Dir, Outp, Tmp, Old, Sep, Lib, Line, SkipAll, OldNL, OldHA, OldTmp : AnsiString; F, Tests, A : TStrArr;
    K, Code, Planned, Run, Failed, Skipped, NFiles, NTests, NBad : LongInt; T0 : Int64; Bad : TStrArr;
Begin
  Result := DsState[Idx] >= DS_TESTED;
  If Result Then Exit;
  If Not DistMake(Idx) Then Exit;
  Path := DsPath[Idx];
  Dir := DsDir[Idx];
  If OptNotest Then
  Begin
    Say('Skipping test because of notest pragma');
    DsState[Idx] := DS_TESTED;
    Result := True;
    Exit;
  End;
  Say('Running make test for ' + ShortPath(Path));
  SetLength(F, 0);
  ListTree(Dir, '', F);
  SetLength(Tests, 0);
  For K := 0 To High(F) Do
    If (StartsWith(LowerS(F[K]), 't/') And EndsWith(LowerS(F[K]), '.t')) Then AddStr(Tests, F[K]);
  SortStrs(Tests);
  If (Length(Tests) = 0) And FileExists(PathJoin(Dir, 'test.pl')) Then AddStr(Tests, 'test.pl');
  If Length(Tests) = 0 Then
  Begin
    Say('No tests defined for ' + DsName[Idx] + ' extension.');
    Status(Path, 'make test', True);
    DsState[Idx] := DS_TESTED;
    Result := True;
    Exit;
  End;
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  { sous OS2-Zero, l'environnement modifie ici reste celui de la session :
    on le remet en etat apres les tests }
  OldNL := GetEnvVar('PERL_DL_NONLAZY');
  OldHA := GetEnvVar('HARNESS_ACTIVE');
  OldTmp := GetEnvVar('TMP');
  If (OldTmp = '') And LiveCD And DirExists('D:\') Then SetEnvVar('TMP', 'D:\');
  Old := GetEnvVar('PERL5LIB');
  Lib := PathJoin(PathJoin(Dir, 'blib'), 'lib') + Sep + PathJoin(PathJoin(Dir, 'blib'), 'arch');
  If Old <> '' Then SetEnvVar('PERL5LIB', Lib + Sep + Old) Else SetEnvVar('PERL5LIB', Lib);
  SetEnvVar('PERL_DL_NONLAZY', '1');
  SetEnvVar('HARNESS_ACTIVE', '1');
  NFiles := 0; NTests := 0; NBad := 0;
  SetLength(Bad, 0);
  T0 := TickMs;
  For K := 0 To High(Tests) Do
  Begin
    Line := Tests[K] + ' ';
    While Length(Line) < 24 Do Line := Line + '.';
    SayN(Line + ' ');
    Tmp := TempName('.OUT');
    SetLength(A, 0);
    AddStr(A, '-Iblib' + DIRSEP + 'lib');
    AddStr(A, '-Iblib' + DIRSEP + 'arch');
    AddStr(A, NativePath(Tests[K]));
    SpawnErrFile := '*';
    Code := RunProg(PerlExe, A, Dir, Tmp);
    SpawnErrFile := '';
    Outp := '';
    FileRead(Tmp, Outp);
    RemoveFile(Tmp);
    TapCount(Outp, Planned, Run, Failed, Skipped, SkipAll);
    Inc(NFiles);
    NTests := NTests + Run;
    If SkipAll <> '' Then Say('skipped: ' + SkipAll)
    Else If (Code = 0) And (Failed = 0) And ((Planned < 0) Or (Planned = Run)) And (Run > 0) Then
    Begin
      If Skipped > 0 Then Say('ok (' + IStr(Skipped) + ' skipped)') Else Say('ok');
    End
    Else
    Begin
      Inc(NBad);
      AddStr(Bad, Tests[K]);
      If Code = -1 Then Say('impossible de lancer ' + PerlExe)
      Else If Failed > 0 Then Say('Failed ' + IStr(Failed) + '/' + IStr(Run) + ' subtests')
      Else If (Planned >= 0) And (Planned <> Run) Then Say('Dubious, test returned ' + IStr(Code) + ' (planned ' + IStr(Planned) + ', ran ' + IStr(Run) + ')')
      Else Say('Dubious, test returned ' + IStr(Code));
      If Verbose Or (Run = 0) Then
      Begin
        A := SplitStr(ReplaceAll(Outp, #13, ''), #10);
        For Code := 0 To High(A) Do
          If (Code < 12) And (A[Code] <> '') Then Say('#   ' + A[Code]);
      End;
    End;
  End;
  SetEnvVar('PERL5LIB', Old);
  SetEnvVar('PERL_DL_NONLAZY', OldNL);
  SetEnvVar('HARNESS_ACTIVE', OldHA);
  SetEnvVar('TMP', OldTmp);
  If NBad = 0 Then Say('All tests successful.')
  Else
  Begin
    Say('');
    Say('Test Summary Report');
    Say('-------------------');
    For K := 0 To High(Bad) Do Say(Bad[K]);
  End;
  Say('Files=' + IStr(NFiles) + ', Tests=' + IStr(NTests) + ', ' + IStr((TickMs - T0) Div 1000) + ' wallclock secs');
  If NBad = 0 Then Say('Result: PASS') Else Say('Result: FAIL');
  Status(Path, 'make test', NBad = 0);
  If NBad > 0 Then
  Begin
    DsTestFail[Idx] := True;
    If Not OptForce Then
    Begin
      Say(DsName[Idx] + ' : les tests ont ' + #130 + 'chou' + #130 + ' ; installation annul' + #130 + 'e (force install pour passer outre).');
      Fail(Path, '');
      Exit;
    End;
    Say('Les tests ont ' + #130 + 'chou' + #130 + ', mais l''installation est forc' + #130 + 'e.');
  End;
  DsState[Idx] := DS_TESTED;
  Result := True;
End;

Function DistInstall(Idx : LongInt) : Boolean;
Var Path, Dir, Src, Dst, Old, New, Pl, Rel, Modu : AnsiString; F, Packlist : TStrArr; K, N : LongInt;
Begin
  Result := DsState[Idx] >= DS_INSTALLED;
  If Result Then Exit;
  If Not DistTest(Idx) Then Exit;
  Path := DsPath[Idx];
  Dir := DsDir[Idx];
  Say('Running make install for ' + ShortPath(Path));
  SetLength(Packlist, 0);
  N := 0;
  SetLength(F, 0);
  ListTree(PathJoin(Dir, 'blib'), '', F);
  For K := 0 To High(F) Do
  Begin
    Rel := F[K];
    If StartsWith(LowerS(Rel), 'lib/') Then Dst := PathJoin(SiteLib, NativePath(Copy(Rel, 5, Length(Rel))))
    Else If StartsWith(LowerS(Rel), 'script/') Then Dst := PathJoin(SiteBin, NativePath(Copy(Rel, 8, Length(Rel))))
    Else Continue;
    Src := PathJoin(PathJoin(Dir, 'blib'), NativePath(Rel));
    If Not FileRead(Src, New) Then Continue;
    If FileRead(Dst, Old) And (Old = New) Then
    Begin
      Say('Skip ' + Dst + ' (unchanged)');
      AddStr(Packlist, Dst);
      Continue;
    End;
    MakePath(DirName(Dst));
    If FileWrite(Dst, New) Then
    Begin
      Say('Installing ' + Dst);
      AddStr(Packlist, Dst);
      Inc(N);
    End
    Else
    Begin
      Warn('Impossible d''' + #130 + 'crire ' + Dst + ' (disque plein ou prot' + #130 + 'g' + #130 + ' ?)');
      Status(Path, 'make install', False);
      Fail(Path, '');
      Exit;
    End;
  End;
  { .packlist (ExtUtils::Packlist) et perllocal.pod }
  LoadMeta(Dir);
  Modu := MetaGet('x_module');
  If Modu = '' Then Modu := ReplaceAll(DistBaseName(DsName[Idx]), '-', '::');
  Pl := PathJoin(PathJoin(PathJoin(SiteLib, 'auto'), NativePath(ReplaceAll(Modu, '::', '/'))), '.packlist');
  MakePath(DirName(Pl));
  FileWrite(Pl, JoinStr(Packlist, #10) + #10);
  Pl := PathJoin(PathJoin(PerlHome, IfThenS(IS_OS2, 'LIB', 'lib')), 'perllocal.pod');
  Old := '';
  FileRead(Pl, Old);
  New := '=head2 ' + NowStamp + ': C<Module> L<' + Modu + '|' + Modu + '>' + #10 + #10 +
    '=over 4' + #10 + #10 + '=item *' + #10 + #10 + 'C<installed into: ' + SiteLib + '>' + #10 + #10 +
    '=item *' + #10 + #10 + 'C<VERSION: ' + MetaGet('version') + '>' + #10 + #10 +
    '=item *' + #10 + #10 + 'C<DIST: ' + ShortPath(Path) + '>' + #10 + #10 + '=back' + #10 + #10;
  MakePath(DirName(Pl));
  If FileWrite(Pl, Old + New) Then Say('Appending installation info to ' + Pl);
  Status(Path, 'make install', True);
  DsState[Idx] := DS_INSTALLED;
  If CfgBool('cleanup_after_install') And Not StartsWith(Path, '@dir:') Then RemoveTree(Dir);
  Result := True;
End;

{ Goal : get, make, test, install, clean, look, readme }
Function DistDo(Const Path, Goal : AnsiString) : Boolean;
Var Idx : LongInt; Dir : AnsiString;
Begin
  Idx := DsAdd(Path);
  If DsState[Idx] = DS_FAILED Then
  Begin
    Result := False;
    Exit;
  End;
  If Goal = 'get' Then Result := DistGet(Idx)
  Else If Goal = 'make' Then Result := DistMake(Idx)
  Else If Goal = 'test' Then Result := DistTest(Idx)
  Else If Goal = 'install' Then Result := DistInstall(Idx)
  Else If Goal = 'clean' Then
  Begin
    Result := DistGet(Idx);
    If Result Then
    Begin
      Dir := DsDir[Idx];
      Say('Running make clean for ' + ShortPath(Path));
      RemoveTree(PathJoin(Dir, 'blib'));
      RemoveFile(PathJoin(Dir, 'MYMETA.json'));
      RemoveFile(PathJoin(Dir, 'MYMETA.yml'));
      Status(Path, 'make clean', True);
      DsState[Idx] := DS_GOT;
    End;
  End
  Else Result := False;
End;

{ ---- modules -> distributions ---- }

{ chemin de la distribution d'un module dans l'index ('' si absent) }
Function ModuleDist(Const M : AnsiString; Var Ver : AnsiString) : AnsiString;
Var N, V, P : TStrArr;
Begin
  SetLength(N, 1);
  N[0] := M;
  IndexLookup(N, V, P);
  Ver := V[0];
  Result := P[0];
End;

{ installe un module s'il manque ou s'il est trop vieux }
Function InstallModule(Const M, MinVer : AnsiString; Const Why : AnsiString) : Boolean;
Var Ver, Where, IVer, Path, Pol, Ans : AnsiString; K : LongInt;
Begin
  Result := True;
  If ModInstalled(M, Ver, Where) And ((MinVer = '') Or (MinVer = '0') Or (VCmp(Ver, MinVer) >= 0)) Then Exit;
  Path := ModuleDist(M, IVer);
  If Path = '' Then
  Begin
    Warn('Warning: prerequisite ' + M + ' ' + MinVer + ' not found.');
    Result := False;
    Exit;
  End;
  K := DsIndex(Path);
  If (K >= 0) And DsBusy[K] Then Exit;
  If (K >= 0) And (DsState[K] >= DS_INSTALLED) Then Exit;
  Pol := LowerS(CfgGet('prerequisites_policy'));
  If Pol = 'ignore' Then
  Begin
    Result := False;
    Exit;
  End;
  If OptDryRun Then
  Begin
    Say('  (essai) installerait ' + M + ' ' + IVer + ' (' + ShortPath(Path) + ') pour ' + Why);
    Exit;
  End;
  If Pol = 'ask' Then
  Begin
    SayN('Shall I follow the prerequisite ' + M + ' for ' + Why + '? [yes] ');
    Ans := '';
    If Not ReadStdLine(Ans) Then Ans := '';
    Ans := LowerS(TrimS(Ans));
    If (Ans <> '') And (Ans[1] = 'n') Then
    Begin
      Result := False;
      Exit;
    End;
  End;
  Say('---- Unsatisfied dependencies detected during ' + Why + ' -----');
  Say('    ' + M + ' ' + MinVer);
  Say('Running install for module ''' + M + '''');
  Inc(Depth);
  Result := DistDo(Path, 'install');
  Dec(Depth);
End;


{ ==================================================================== }
{ Partie 9 - Depot integre (zero:) : distributions livrees dans CPAN.EXE }
{ ==================================================================== }

{ fichier genere par cpan/genzero.py (sources dans cpan/zero) }

Const
  ZERO_NDIST = 6;
  ZeroDist : Array[0..5] Of AnsiString = ('Zero-FastSum-0.01', 'Zero-Hello-1.00', 'Zero-Ini-1.00', 'Zero-Roman-1.10', 'Zero-Table-0.90', 'Zero-Text-1.02');
  ZeroMod : Array[0..5] Of AnsiString = ('Zero::FastSum', 'Zero::Hello', 'Zero::Ini', 'Zero::Roman', 'Zero::Table', 'Zero::Text');
  ZeroAbs : Array[0..5] Of AnsiString = ('exemple de module XS (refuse par Zero CPAN)', 'premier module du depot integre de Zero CPAN', 'lecture et ecriture des fichiers INI', 'nombres romains', 'tableaux de texte encadres', 'petites fonctions de chaines (trim, center, pad)');

{ Zero-FastSum-0.01 : fichiers separes par #2, nom et contenu par #1 }
Function ZeroFiles0 : AnsiString;
Begin
  Result := '';
  Result := Result + 'Zero-FastSum-0.01/Changes' + #1 + 'Revision history for Zero-FastSum' + #10 + #10 + '0.01  2026-12-01' + #10 + '    - Version livree avec OS2-Zero.' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/FastSum.xs' + #1 + '#include "EXTERN.h"' + #10 + '#include "perl.h"' + #10 + '#include "XSUB.h"' + #10 + #10 + 'MODULE = Zero::FastSum  PACKAGE = Zero::FastSum' + #10 + #10 + 'IV' + #10 + 'sum(a, b)' + #10 + '    IV a' + #10 + '    IV b';
  Result := Result + #10 + '  CODE:' + #10 + '    RETVAL = a + b;' + #10 + '  OUTPUT:' + #10 + '    RETVAL' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/MANIFEST' + #1 + 'Changes' + #10 + 'FastSum.xs' + #10 + 'MANIFEST' + #10 + 'META.json' + #10 + 'Makefile.PL' + #10 + 'README' + #10 + 'lib/Zero/FastSum.pm' + #10 + 't/01-sum.t' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/META.json' + #1 + '{' + #10 + '   "abstract": "exemple de module XS (refuse par Zero CPAN)",' + #10 + '   "author": [' + #10 + '      "OS2-Zero <support@gladir.com>"' + #10 + '   ],' + #10 + '   "dynamic_config": 0,' + #10;
  Result := Result + '   "generated_by": "Zero CPAN genzero",' + #10 + '   "license": [' + #10 + '      "perl_5"' + #10 + '   ],' + #10 + '   "meta-spec": {' + #10 + '      "version": 2' + #10 + '   },' + #10 + '   "name": "Zero-FastSum",' + #10 + '   "prereqs": {' + #10 + '      "configure": {';
  Result := Result + #10 + '         "requires": {' + #10 + '            "ExtUtils::MakeMaker": "0"' + #10 + '         }' + #10 + '      },' + #10 + '      "runtime": {' + #10 + '         "requires": {' + #10 + '            "XSLoader": "0",' + #10 + '            "perl": "5.006"';
  Result := Result + #10 + '         }' + #10 + '      },' + #10 + '      "test": {' + #10 + '         "requires": {' + #10 + '            "Test::More": "0"' + #10 + '         }' + #10 + '      }' + #10 + '   },' + #10 + '   "release_status": "stable",' + #10 + '   "version": "0.01"';
  Result := Result + #10 + '}' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/Makefile.PL' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use ExtUtils::MakeMaker;' + #10 + #10 + 'WriteMakefile(' + #10 + '    NAME          => ''Zero::FastSum'',' + #10 + '    VERSION_FROM  => ''lib/Zero/FastSum.pm'',';
  Result := Result + #10 + '    ABSTRACT      => ''exemple de module XS (refuse par Zero CPAN)'',' + #10 + '    AUTHOR        => ''OS2-Zero <support@gladir.com>'',' + #10 + '    LICENSE       => ''perl_5'',' + #10 + '    PREREQ_PM     => {' + #10;
  Result := Result + '        ''XSLoader'' => ''0'',' + #10 + '    },' + #10 + '    TEST_REQUIRES => { ''Test::More'' => ''0'' },' + #10 + ');' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/README' + #1 + 'Zero-FastSum version 0.01' + #10 + #10 + 'Zero::FastSum - exemple de module XS (refuse par Zero CPAN).' + #10 + #10 + 'Distribution du depot integre de Zero CPAN (OS2-Zero).' + #10 + #10 + 'INSTALLATION';
  Result := Result + #10 + #10 + '    cpan Zero::FastSum' + #10 + #10 + 'ou, a la main :' + #10 + #10 + '    perl Makefile.PL' + #10 + '    make' + #10 + '    make test' + #10 + '    make install' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/lib/Zero/FastSum.pm' + #1 + 'package Zero::FastSum;' + #10 + 'use strict;' + #10 + 'use warnings;' + #10 + 'our $VERSION = ''0.01'';' + #10 + 'require XSLoader;' + #10 + 'XSLoader::load(''Zero::FastSum'', $VERSION);' + #10;
  Result := Result + '1;' + #10 + #2;
  Result := Result + 'Zero-FastSum-0.01/t/01-sum.t' + #1 + 'use Test::More tests => 1;' + #10 + 'use Zero::FastSum;' + #10 + 'is(Zero::FastSum::sum(2, 3), 5);' + #10 + #2;
End;

{ Zero-Hello-1.00 : fichiers separes par #2, nom et contenu par #1 }
Function ZeroFiles1 : AnsiString;
Begin
  Result := '';
  Result := Result + 'Zero-Hello-1.00/Changes' + #1 + 'Revision history for Zero-Hello' + #10 + #10 + '1.00  2026-12-01' + #10 + '    - Version livree avec OS2-Zero.' + #10 + #2;
  Result := Result + 'Zero-Hello-1.00/MANIFEST' + #1 + 'Changes' + #10 + 'MANIFEST' + #10 + 'META.json' + #10 + 'Makefile.PL' + #10 + 'README' + #10 + 'lib/Zero/Hello.pm' + #10 + 't/01-hello.t' + #10 + #2;
  Result := Result + 'Zero-Hello-1.00/META.json' + #1 + '{' + #10 + '   "abstract": "premier module du depot integre de Zero CPAN",' + #10 + '   "author": [' + #10 + '      "OS2-Zero <support@gladir.com>"' + #10 + '   ],' + #10 + '   "dynamic_config": 0,' + #10;
  Result := Result + '   "generated_by": "Zero CPAN genzero",' + #10 + '   "license": [' + #10 + '      "perl_5"' + #10 + '   ],' + #10 + '   "meta-spec": {' + #10 + '      "version": 2' + #10 + '   },' + #10 + '   "name": "Zero-Hello",' + #10 + '   "prereqs": {' + #10 + '      "configure": {';
  Result := Result + #10 + '         "requires": {' + #10 + '            "ExtUtils::MakeMaker": "0"' + #10 + '         }' + #10 + '      },' + #10 + '      "runtime": {' + #10 + '         "requires": {' + #10 + '            "perl": "5.006"' + #10 + '         }' + #10 + '      },';
  Result := Result + #10 + '      "test": {' + #10 + '         "requires": {' + #10 + '            "Test::More": "0"' + #10 + '         }' + #10 + '      }' + #10 + '   },' + #10 + '   "release_status": "stable",' + #10 + '   "version": "1.00"' + #10 + '}' + #10 + #2;
  Result := Result + 'Zero-Hello-1.00/Makefile.PL' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use ExtUtils::MakeMaker;' + #10 + #10 + 'WriteMakefile(' + #10 + '    NAME          => ''Zero::Hello'',' + #10 + '    VERSION_FROM  => ''lib/Zero/Hello.pm'',';
  Result := Result + #10 + '    ABSTRACT      => ''premier module du depot integre de Zero CPAN'',' + #10 + '    AUTHOR        => ''OS2-Zero <support@gladir.com>'',' + #10 + '    LICENSE       => ''perl_5'',' + #10 + '    PREREQ_PM     => {' + #10;
  Result := Result + '    },' + #10 + '    TEST_REQUIRES => { ''Test::More'' => ''0'' },' + #10 + ');' + #10 + #2;
  Result := Result + 'Zero-Hello-1.00/README' + #1 + 'Zero-Hello version 1.00' + #10 + #10 + 'Zero::Hello - premier module du depot integre de Zero CPAN.' + #10 + #10 + 'Distribution du depot integre de Zero CPAN (OS2-Zero).' + #10 + #10 + 'INSTALLATION' + #10;
  Result := Result + #10 + '    cpan Zero::Hello' + #10 + #10 + 'ou, a la main :' + #10 + #10 + '    perl Makefile.PL' + #10 + '    make' + #10 + '    make test' + #10 + '    make install' + #10 + #2;
  Result := Result + 'Zero-Hello-1.00/lib/Zero/Hello.pm' + #1 + 'package Zero::Hello;' + #10 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Exporter ''import'';' + #10 + 'our @EXPORT_OK = qw(hello greet);' + #10 + 'our $VERSION = ''1.00'';' + #10 + #10 + '# hello() : message de bienvenue';
  Result := Result + #10 + 'sub hello { return "Bonjour du CPAN de OS2-Zero !" }' + #10 + #10 + '# greet($nom) : salutation personnalisee' + #10 + 'sub greet {' + #10 + '    my ($name) = @_;' + #10 + '    $name = ''monde'' unless defined $name && length $name;';
  Result := Result + #10 + '    return "Bonjour, $name !";' + #10 + '}' + #10 + #10 + '1;' + #10 + '__END__' + #10 + #10 + '=head1 NAME' + #10 + #10 + 'Zero::Hello - premier module du depot integre de Zero CPAN' + #10 + #10 + '=head1 SYNOPSIS' + #10 + #10 + '  use Zero::Hello qw(hello greet);';
  Result := Result + #10 + '  print hello(), "\n";' + #10 + '  print greet(''Sylvain''), "\n";' + #10 + #10 + '=head1 DESCRIPTION' + #10 + #10 + 'Module de demonstration livre avec Zero CPAN (OS2-Zero).' + #10 + #10 + '=cut' + #10 + #2;
  Result := Result + 'Zero-Hello-1.00/t/01-hello.t' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Test::More tests => 4;' + #10 + 'use_ok(''Zero::Hello'', qw(hello greet));' + #10 + 'like(hello(), qr/Bonjour/, ''hello'');' + #10 + 'is(greet(''OS2''), ''Bonjour, OS2 !'', ''greet avec un nom'');';
  Result := Result + #10 + 'is(greet(), ''Bonjour, monde !'', ''greet sans nom'');' + #10 + #2;
End;

{ Zero-Ini-1.00 : fichiers separes par #2, nom et contenu par #1 }
Function ZeroFiles2 : AnsiString;
Begin
  Result := '';
  Result := Result + 'Zero-Ini-1.00/Changes' + #1 + 'Revision history for Zero-Ini' + #10 + #10 + '1.00  2026-12-01' + #10 + '    - Version livree avec OS2-Zero.' + #10 + #2;
  Result := Result + 'Zero-Ini-1.00/MANIFEST' + #1 + 'Changes' + #10 + 'MANIFEST' + #10 + 'META.json' + #10 + 'Makefile.PL' + #10 + 'README' + #10 + 'lib/Zero/Ini.pm' + #10 + 't/01-ini.t' + #10 + #2;
  Result := Result + 'Zero-Ini-1.00/META.json' + #1 + '{' + #10 + '   "abstract": "lecture et ecriture des fichiers INI",' + #10 + '   "author": [' + #10 + '      "OS2-Zero <support@gladir.com>"' + #10 + '   ],' + #10 + '   "dynamic_config": 0,' + #10 + '   "generated_by": "Zero CPAN genzero",';
  Result := Result + #10 + '   "license": [' + #10 + '      "perl_5"' + #10 + '   ],' + #10 + '   "meta-spec": {' + #10 + '      "version": 2' + #10 + '   },' + #10 + '   "name": "Zero-Ini",' + #10 + '   "prereqs": {' + #10 + '      "configure": {' + #10 + '         "requires": {';
  Result := Result + #10 + '            "ExtUtils::MakeMaker": "0"' + #10 + '         }' + #10 + '      },' + #10 + '      "runtime": {' + #10 + '         "requires": {' + #10 + '            "perl": "5.006"' + #10 + '         }' + #10 + '      },' + #10 + '      "test": {';
  Result := Result + #10 + '         "requires": {' + #10 + '            "Test::More": "0"' + #10 + '         }' + #10 + '      }' + #10 + '   },' + #10 + '   "release_status": "stable",' + #10 + '   "version": "1.00"' + #10 + '}' + #10 + #2;
  Result := Result + 'Zero-Ini-1.00/Makefile.PL' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use ExtUtils::MakeMaker;' + #10 + #10 + 'WriteMakefile(' + #10 + '    NAME          => ''Zero::Ini'',' + #10 + '    VERSION_FROM  => ''lib/Zero/Ini.pm'',' + #10 + '    ABSTRACT      => ''lecture et ecriture des fichiers INI'',';
  Result := Result + #10 + '    AUTHOR        => ''OS2-Zero <support@gladir.com>'',' + #10 + '    LICENSE       => ''perl_5'',' + #10 + '    PREREQ_PM     => {' + #10 + '    },' + #10 + '    TEST_REQUIRES => { ''Test::More'' => ''0'' },' + #10 + ');' + #10 + #2;
  Result := Result + 'Zero-Ini-1.00/README' + #1 + 'Zero-Ini version 1.00' + #10 + #10 + 'Zero::Ini - lecture et ecriture des fichiers INI.' + #10 + #10 + 'Distribution du depot integre de Zero CPAN (OS2-Zero).' + #10 + #10 + 'INSTALLATION' + #10 + #10 + '    cpan Zero::Ini';
  Result := Result + #10 + #10 + 'ou, a la main :' + #10 + #10 + '    perl Makefile.PL' + #10 + '    make' + #10 + '    make test' + #10 + '    make install' + #10 + #2;
  Result := Result + 'Zero-Ini-1.00/lib/Zero/Ini.pm' + #1 + 'package Zero::Ini;' + #10 + 'use strict;' + #10 + 'use warnings;' + #10 + 'our $VERSION = ''1.00'';' + #10 + #10 + '# lit un fichier INI (ou une chaine) : { section => { cle => valeur } }' + #10 + 'sub read_string {';
  Result := Result + #10 + '    my ($class, $text) = @_;' + #10 + '    my $self = bless {}, ref($class) || $class;' + #10 + '    my $sec = ''_'';' + #10 + '    my $n = 0;' + #10 + '    for my $line (split /\r?\n/, $text) {' + #10 + '        $n++;' + #10 + '        next if $line =~ /^\s*(?:[;#].*)?$/;';
  Result := Result + #10 + '        if ($line =~ /^\s*\[\s*(.+?)\s*\]\s*$/) { $sec = $1; $self->{$sec} ||= {}; next }' + #10 + '        if ($line =~ /^\s*([^=]+?)\s*=\s*(.*?)\s*$/) { $self->{$sec}{$1} = $2; next }' + #10 + '        die "Zero::Ini : ligne $n illisible : $line\n";';
  Result := Result + #10 + '    }' + #10 + '    return $self;' + #10 + '}' + #10 + #10 + 'sub read {' + #10 + '    my ($class, $file) = @_;' + #10 + '    open my $fh, ''<'', $file or die "Zero::Ini : $file : $!\n";' + #10 + '    local $/;' + #10 + '    my $text = <$fh>;';
  Result := Result + #10 + '    close $fh;' + #10 + '    return $class->read_string($text);' + #10 + '}' + #10 + #10 + 'sub write_string {' + #10 + '    my $self = shift;' + #10 + '    my $out = '''';' + #10 + '    for my $sec (sort { ($a eq ''_'') ? -1 : ($b eq ''_'') ? 1 : $a cmp $b } keys %$self) {';
  Result := Result + #10 + '        $out .= "[$sec]\n" unless $sec eq ''_'';' + #10 + '        $out .= "$_=$self->{$sec}{$_}\n" for sort keys %{ $self->{$sec} };' + #10 + '        $out .= "\n";' + #10 + '    }' + #10 + '    return $out;' + #10 + '}' + #10 + #10;
  Result := Result + 'sub write {' + #10 + '    my ($self, $file) = @_;' + #10 + '    open my $fh, ''>'', $file or die "Zero::Ini : $file : $!\n";' + #10 + '    print $fh $self->write_string;' + #10 + '    close $fh;' + #10 + '    return 1;' + #10 + '}' + #10 + #10;
  Result := Result + '1;' + #10 + '__END__' + #10 + #10 + '=head1 NAME' + #10 + #10 + 'Zero::Ini - lecture et ecriture des fichiers INI (comme OS2.INI en texte)' + #10 + #10 + '=cut' + #10 + #2;
  Result := Result + 'Zero-Ini-1.00/t/01-ini.t' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Test::More tests => 6;' + #10 + 'use Zero::Ini;' + #10 + 'my $ini = Zero::Ini->read_string(<<''INI'');' + #10 + '; commentaire' + #10 + 'nom = OS2-Zero' + #10 + '[PM]';
  Result := Result + #10 + 'Couleurs = 16' + #10 + 'Police=8x16' + #10 + '[Reseau]' + #10 + 'Hote = 10.0.2.15' + #10 + 'INI' + #10 + 'is($ini->{_}{nom}, ''OS2-Zero'', ''cle hors section'');' + #10 + 'is($ini->{PM}{Couleurs}, 16, ''section PM'');' + #10 + 'is($ini->{PM}{Police}, ''8x16'', ''sans espaces'');';
  Result := Result + #10 + 'is($ini->{Reseau}{Hote}, ''10.0.2.15'', ''section Reseau'');' + #10 + 'my $txt = $ini->write_string;' + #10 + 'like($txt, qr/^\[PM\]$/m, ''ecriture'');' + #10 + 'ok(!eval { Zero::Ini->read_string("pas une cle\n"); 1 }, ''ligne illisible'');';
  Result := Result + #10 + #2;
End;

{ Zero-Roman-1.10 : fichiers separes par #2, nom et contenu par #1 }
Function ZeroFiles3 : AnsiString;
Begin
  Result := '';
  Result := Result + 'Zero-Roman-1.10/Changes' + #1 + 'Revision history for Zero-Roman' + #10 + #10 + '1.10  2026-12-01' + #10 + '    - Version livree avec OS2-Zero.' + #10 + #2;
  Result := Result + 'Zero-Roman-1.10/MANIFEST' + #1 + 'Changes' + #10 + 'MANIFEST' + #10 + 'META.json' + #10 + 'Makefile.PL' + #10 + 'README' + #10 + 'lib/Zero/Roman.pm' + #10 + 't/01-roman.t' + #10 + #2;
  Result := Result + 'Zero-Roman-1.10/META.json' + #1 + '{' + #10 + '   "abstract": "nombres romains",' + #10 + '   "author": [' + #10 + '      "OS2-Zero <support@gladir.com>"' + #10 + '   ],' + #10 + '   "dynamic_config": 0,' + #10 + '   "generated_by": "Zero CPAN genzero",';
  Result := Result + #10 + '   "license": [' + #10 + '      "perl_5"' + #10 + '   ],' + #10 + '   "meta-spec": {' + #10 + '      "version": 2' + #10 + '   },' + #10 + '   "name": "Zero-Roman",' + #10 + '   "prereqs": {' + #10 + '      "configure": {' + #10 + '         "requires": {';
  Result := Result + #10 + '            "ExtUtils::MakeMaker": "0"' + #10 + '         }' + #10 + '      },' + #10 + '      "runtime": {' + #10 + '         "requires": {' + #10 + '            "Carp": "0",' + #10 + '            "perl": "5.006"' + #10 + '         }' + #10 + '      },';
  Result := Result + #10 + '      "test": {' + #10 + '         "requires": {' + #10 + '            "Test::More": "0"' + #10 + '         }' + #10 + '      }' + #10 + '   },' + #10 + '   "release_status": "stable",' + #10 + '   "version": "1.10"' + #10 + '}' + #10 + #2;
  Result := Result + 'Zero-Roman-1.10/Makefile.PL' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use ExtUtils::MakeMaker;' + #10 + #10 + 'WriteMakefile(' + #10 + '    NAME          => ''Zero::Roman'',' + #10 + '    VERSION_FROM  => ''lib/Zero/Roman.pm'',';
  Result := Result + #10 + '    ABSTRACT      => ''nombres romains'',' + #10 + '    AUTHOR        => ''OS2-Zero <support@gladir.com>'',' + #10 + '    LICENSE       => ''perl_5'',' + #10 + '    PREREQ_PM     => {' + #10 + '        ''Carp'' => ''0'',';
  Result := Result + #10 + '    },' + #10 + '    TEST_REQUIRES => { ''Test::More'' => ''0'' },' + #10 + ');' + #10 + #2;
  Result := Result + 'Zero-Roman-1.10/README' + #1 + 'Zero-Roman version 1.10' + #10 + #10 + 'Zero::Roman - nombres romains.' + #10 + #10 + 'Distribution du depot integre de Zero CPAN (OS2-Zero).' + #10 + #10 + 'INSTALLATION' + #10 + #10 + '    cpan Zero::Roman' + #10;
  Result := Result + #10 + 'ou, a la main :' + #10 + #10 + '    perl Makefile.PL' + #10 + '    make' + #10 + '    make test' + #10 + '    make install' + #10 + #2;
  Result := Result + 'Zero-Roman-1.10/lib/Zero/Roman.pm' + #1 + 'package Zero::Roman;' + #10 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Carp qw(croak);' + #10 + 'use Exporter ''import'';' + #10 + 'our @EXPORT_OK = qw(roman arabic is_roman);' + #10 + 'our $VERSION = ''1.10'';';
  Result := Result + #10 + #10 + 'my @TABLE = ([1000,''M''],[900,''CM''],[500,''D''],[400,''CD''],[100,''C''],[90,''XC''],' + #10 + '             [50,''L''],[40,''XL''],[10,''X''],[9,''IX''],[5,''V''],[4,''IV''],[1,''I'']);' + #10 + #10 + 'sub roman {';
  Result := Result + #10 + '    my $n = shift;' + #10 + '    croak "roman: $n hors limites (1..3999)" if $n < 1 || $n > 3999;' + #10 + '    my $s = '''';' + #10 + '    for my $p (@TABLE) {' + #10 + '        while ($n >= $p->[0]) { $s .= $p->[1]; $n -= $p->[0] }';
  Result := Result + #10 + '    }' + #10 + '    return $s;' + #10 + '}' + #10 + #10 + 'sub is_roman {' + #10 + '    my $s = uc(shift // '''');' + #10 + '    return $s =~ /^M{0,3}(CM|CD|D?C{0,3})(XC|XL|L?X{0,3})(IX|IV|V?I{0,3})$/ && length $s;' + #10 + '}' + #10 + #10 + 'sub arabic {';
  Result := Result + #10 + '    my $s = uc shift;' + #10 + '    croak "arabic: ''$s'' n''est pas un nombre romain" unless is_roman($s);' + #10 + '    my %v = (I => 1, V => 5, X => 10, L => 50, C => 100, D => 500, M => 1000);' + #10 + '    my ($n, $prev) = (0, 0);';
  Result := Result + #10 + '    for my $c (reverse split //, $s) {' + #10 + '        my $x = $v{$c};' + #10 + '        $n += $x < $prev ? -$x : $x;' + #10 + '        $prev = $x if $x > $prev;' + #10 + '    }' + #10 + '    return $n;' + #10 + '}' + #10 + #10 + '1;' + #10 + '__END__';
  Result := Result + #10 + #10 + '=head1 NAME' + #10 + #10 + 'Zero::Roman - nombres romains' + #10 + #10 + '=cut' + #10 + #2;
  Result := Result + 'Zero-Roman-1.10/t/01-roman.t' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Test::More;' + #10 + 'use Zero::Roman qw(roman arabic is_roman);' + #10 + 'my %cas = (1 => ''I'', 4 => ''IV'', 9 => ''IX'', 14 => ''XIV'', 40 => ''XL'', 1994 => ''MCMXCIV'', 2026 => ''MMXXVI'', 3999 => ''MMMCMXCIX'');';
  Result := Result + #10 + 'for my $n (sort { $a <=> $b } keys %cas) {' + #10 + '    is(roman($n), $cas{$n}, "roman($n)");' + #10 + '    is(arabic($cas{$n}), $n, "arabic($cas{$n})");' + #10 + '}' + #10 + 'ok(is_roman(''xii''), ''minuscules'');' + #10 + 'ok(!is_roman(''IIII''), ''IIII refuse'');';
  Result := Result + #10 + 'ok(!eval { roman(0); 1 }, ''roman(0) meurt'');' + #10 + 'like($@, qr/hors limites/, ''message'');' + #10 + 'for my $n (1 .. 300) { die "aller-retour $n" unless arabic(roman($n)) == $n }' + #10 + 'pass(''aller-retour 1..300'');';
  Result := Result + #10 + 'done_testing();' + #10 + #2;
End;

{ Zero-Table-0.90 : fichiers separes par #2, nom et contenu par #1 }
Function ZeroFiles4 : AnsiString;
Begin
  Result := '';
  Result := Result + 'Zero-Table-0.90/Changes' + #1 + 'Revision history for Zero-Table' + #10 + #10 + '0.90  2026-12-01' + #10 + '    - Version livree avec OS2-Zero.' + #10 + #2;
  Result := Result + 'Zero-Table-0.90/MANIFEST' + #1 + 'Changes' + #10 + 'MANIFEST' + #10 + 'META.json' + #10 + 'Makefile.PL' + #10 + 'README' + #10 + 'lib/Zero/Table.pm' + #10 + 't/01-table.t' + #10 + #2;
  Result := Result + 'Zero-Table-0.90/META.json' + #1 + '{' + #10 + '   "abstract": "tableaux de texte encadres",' + #10 + '   "author": [' + #10 + '      "OS2-Zero <support@gladir.com>"' + #10 + '   ],' + #10 + '   "dynamic_config": 0,' + #10 + '   "generated_by": "Zero CPAN genzero",';
  Result := Result + #10 + '   "license": [' + #10 + '      "perl_5"' + #10 + '   ],' + #10 + '   "meta-spec": {' + #10 + '      "version": 2' + #10 + '   },' + #10 + '   "name": "Zero-Table",' + #10 + '   "prereqs": {' + #10 + '      "configure": {' + #10 + '         "requires": {';
  Result := Result + #10 + '            "ExtUtils::MakeMaker": "0"' + #10 + '         }' + #10 + '      },' + #10 + '      "runtime": {' + #10 + '         "requires": {' + #10 + '            "Zero::Text": "1.00",' + #10 + '            "perl": "5.006"' + #10 + '         }';
  Result := Result + #10 + '      },' + #10 + '      "test": {' + #10 + '         "requires": {' + #10 + '            "Test::More": "0"' + #10 + '         }' + #10 + '      }' + #10 + '   },' + #10 + '   "release_status": "stable",' + #10 + '   "version": "0.90"' + #10 + '}' + #10 + #2;
  Result := Result + 'Zero-Table-0.90/Makefile.PL' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use ExtUtils::MakeMaker;' + #10 + #10 + 'WriteMakefile(' + #10 + '    NAME          => ''Zero::Table'',' + #10 + '    VERSION_FROM  => ''lib/Zero/Table.pm'',';
  Result := Result + #10 + '    ABSTRACT      => ''tableaux de texte encadres'',' + #10 + '    AUTHOR        => ''OS2-Zero <support@gladir.com>'',' + #10 + '    LICENSE       => ''perl_5'',' + #10 + '    PREREQ_PM     => {' + #10 + '        ''Zero::Text'' => ''1.00'',';
  Result := Result + #10 + '    },' + #10 + '    TEST_REQUIRES => { ''Test::More'' => ''0'' },' + #10 + ');' + #10 + #2;
  Result := Result + 'Zero-Table-0.90/README' + #1 + 'Zero-Table version 0.90' + #10 + #10 + 'Zero::Table - tableaux de texte encadres.' + #10 + #10 + 'Distribution du depot integre de Zero CPAN (OS2-Zero).' + #10 + #10 + 'INSTALLATION' + #10 + #10 + '    cpan Zero::Table';
  Result := Result + #10 + #10 + 'ou, a la main :' + #10 + #10 + '    perl Makefile.PL' + #10 + '    make' + #10 + '    make test' + #10 + '    make install' + #10 + #2;
  Result := Result + 'Zero-Table-0.90/lib/Zero/Table.pm' + #1 + 'package Zero::Table;' + #10 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Zero::Text 1.00 qw(pad_right pad_left);' + #10 + 'our $VERSION = ''0.90'';' + #10 + #10 + 'sub new {' + #10 + '    my ($class, @head) = @_;';
  Result := Result + #10 + '    return bless { head => [@head], rows => [] }, $class;' + #10 + '}' + #10 + #10 + 'sub add {' + #10 + '    my ($self, @row) = @_;' + #10 + '    push @{ $self->{rows} }, [@row];' + #10 + '    return $self;' + #10 + '}' + #10 + #10 + 'sub rows { return scalar @{ $_[0]{rows} } }';
  Result := Result + #10 + #10 + 'sub render {' + #10 + '    my $self = shift;' + #10 + '    my @all = ($self->{head}, @{ $self->{rows} });' + #10 + '    my @w;' + #10 + '    for my $r (@all) {' + #10 + '        for my $i (0 .. $#$r) {' + #10 + '            my $l = length $r->[$i];';
  Result := Result + #10 + '            $w[$i] = $l if !defined $w[$i] || $l > $w[$i];' + #10 + '        }' + #10 + '    }' + #10 + '    my $sep = ''+'' . join(''+'', map { ''-'' x ($_ + 2) } @w) . "+\n";' + #10 + '    my $line = sub {' + #10 + '        my $r = shift;';
  Result := Result + #10 + '        my @c;' + #10 + '        for my $i (0 .. $#w) {' + #10 + '            my $v = defined $r->[$i] ? $r->[$i] : '''';' + #10 + '            push @c, ($v =~ /^-?[\d.]+$/) ? pad_left($v, $w[$i]) : pad_right($v, $w[$i]);';
  Result := Result + #10 + '        }' + #10 + '        return ''| '' . join('' | '', @c) . " |\n";' + #10 + '    };' + #10 + '    my $out = $sep . $line->($self->{head}) . $sep;' + #10 + '    $out .= $line->($_) for @{ $self->{rows} };' + #10 + '    return $out . $sep;';
  Result := Result + #10 + '}' + #10 + #10 + '1;' + #10 + '__END__' + #10 + #10 + '=head1 NAME' + #10 + #10 + 'Zero::Table - tableaux de texte encadres (depend de Zero::Text)' + #10 + #10 + '=cut' + #10 + #2;
  Result := Result + 'Zero-Table-0.90/t/01-table.t' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Test::More tests => 4;' + #10 + 'use Zero::Table;' + #10 + 'my $t = Zero::Table->new(''Nom'', ''Ko'');' + #10 + 'isa_ok($t, ''Zero::Table'');' + #10 + '$t->add(''PERL.EXE'', 900)->add(''CPAN.EXE'', 250);';
  Result := Result + #10 + 'is($t->rows, 2, ''deux lignes'');' + #10 + 'my $r = $t->render;' + #10 + 'like($r, qr/^\+-+\+-+\+$/m, ''cadre'');' + #10 + 'like($r, qr/\| PERL\.EXE \| 900 \|/, ''ligne alignee'');' + #10 + #2;
End;

{ Zero-Text-1.02 : fichiers separes par #2, nom et contenu par #1 }
Function ZeroFiles5 : AnsiString;
Begin
  Result := '';
  Result := Result + 'Zero-Text-1.02/Changes' + #1 + 'Revision history for Zero-Text' + #10 + #10 + '1.02  2026-12-01' + #10 + '    - Version livree avec OS2-Zero.' + #10 + #2;
  Result := Result + 'Zero-Text-1.02/MANIFEST' + #1 + 'Changes' + #10 + 'MANIFEST' + #10 + 'META.json' + #10 + 'Makefile.PL' + #10 + 'README' + #10 + 'lib/Zero/Text.pm' + #10 + 't/01-text.t' + #10 + #2;
  Result := Result + 'Zero-Text-1.02/META.json' + #1 + '{' + #10 + '   "abstract": "petites fonctions de chaines (trim, center, pad)",' + #10 + '   "author": [' + #10 + '      "OS2-Zero <support@gladir.com>"' + #10 + '   ],' + #10 + '   "dynamic_config": 0,';
  Result := Result + #10 + '   "generated_by": "Zero CPAN genzero",' + #10 + '   "license": [' + #10 + '      "perl_5"' + #10 + '   ],' + #10 + '   "meta-spec": {' + #10 + '      "version": 2' + #10 + '   },' + #10 + '   "name": "Zero-Text",' + #10 + '   "prereqs": {' + #10 + '      "configure": {';
  Result := Result + #10 + '         "requires": {' + #10 + '            "ExtUtils::MakeMaker": "0"' + #10 + '         }' + #10 + '      },' + #10 + '      "runtime": {' + #10 + '         "requires": {' + #10 + '            "perl": "5.006"' + #10 + '         }' + #10 + '      },';
  Result := Result + #10 + '      "test": {' + #10 + '         "requires": {' + #10 + '            "Test::More": "0"' + #10 + '         }' + #10 + '      }' + #10 + '   },' + #10 + '   "release_status": "stable",' + #10 + '   "version": "1.02"' + #10 + '}' + #10 + #2;
  Result := Result + 'Zero-Text-1.02/Makefile.PL' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use ExtUtils::MakeMaker;' + #10 + #10 + 'WriteMakefile(' + #10 + '    NAME          => ''Zero::Text'',' + #10 + '    VERSION_FROM  => ''lib/Zero/Text.pm'',' + #10;
  Result := Result + '    ABSTRACT      => ''petites fonctions de chaines (trim, center, pad)'',' + #10 + '    AUTHOR        => ''OS2-Zero <support@gladir.com>'',' + #10 + '    LICENSE       => ''perl_5'',' + #10 + '    PREREQ_PM     => {' + #10;
  Result := Result + '    },' + #10 + '    TEST_REQUIRES => { ''Test::More'' => ''0'' },' + #10 + ');' + #10 + #2;
  Result := Result + 'Zero-Text-1.02/README' + #1 + 'Zero-Text version 1.02' + #10 + #10 + 'Zero::Text - petites fonctions de chaines (trim, center, pad).' + #10 + #10 + 'Distribution du depot integre de Zero CPAN (OS2-Zero).' + #10 + #10 + 'INSTALLATION';
  Result := Result + #10 + #10 + '    cpan Zero::Text' + #10 + #10 + 'ou, a la main :' + #10 + #10 + '    perl Makefile.PL' + #10 + '    make' + #10 + '    make test' + #10 + '    make install' + #10 + #2;
  Result := Result + 'Zero-Text-1.02/lib/Zero/Text.pm' + #1 + 'package Zero::Text;' + #10 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Exporter ''import'';' + #10 + 'our @EXPORT_OK = qw(trim ltrim rtrim center pad_left pad_right squeeze);' + #10 + 'our %EXPORT_TAGS = (all => \@EXPORT_OK);';
  Result := Result + #10 + 'our $VERSION = ''1.02'';' + #10 + #10 + 'sub ltrim { my $s = shift; return undef unless defined $s; $s =~ s/^\s+//; return $s }' + #10 + 'sub rtrim { my $s = shift; return undef unless defined $s; $s =~ s/\s+$//; return $s }';
  Result := Result + #10 + 'sub trim  { return rtrim(ltrim(shift)) }' + #10 + #10 + '# squeeze : espaces multiples -> un seul' + #10 + 'sub squeeze { my $s = trim(shift); return undef unless defined $s; $s =~ s/\s+/ /g; return $s }' + #10 + #10 + 'sub pad_right {';
  Result := Result + #10 + '    my ($s, $w, $c) = @_;' + #10 + '    $c = '' '' unless defined $c;' + #10 + '    $s .= $c while length($s) < $w;' + #10 + '    return $s;' + #10 + '}' + #10 + #10 + 'sub pad_left {' + #10 + '    my ($s, $w, $c) = @_;' + #10 + '    $c = '' '' unless defined $c;';
  Result := Result + #10 + '    $s = $c . $s while length($s) < $w;' + #10 + '    return $s;' + #10 + '}' + #10 + #10 + 'sub center {' + #10 + '    my ($s, $w) = @_;' + #10 + '    my $left = int(($w - length $s) / 2);' + #10 + '    $left = 0 if $left < 0;' + #10 + '    return pad_right(('' '' x $left) . $s, $w);';
  Result := Result + #10 + '}' + #10 + #10 + '1;' + #10 + '__END__' + #10 + #10 + '=head1 NAME' + #10 + #10 + 'Zero::Text - petites fonctions de chaines (trim, center, pad)' + #10 + #10 + '=cut' + #10 + #2;
  Result := Result + 'Zero-Text-1.02/t/01-text.t' + #1 + 'use strict;' + #10 + 'use warnings;' + #10 + 'use Test::More;' + #10 + 'use Zero::Text qw(:all);' + #10 + 'is(trim("  a b  "), ''a b'', ''trim'');' + #10 + 'is(ltrim("  a "), ''a '', ''ltrim'');' + #10 + 'is(rtrim("  a "), ''  a'', ''rtrim'');';
  Result := Result + #10 + 'is(squeeze("  a   b \t c "), ''a b c'', ''squeeze'');' + #10 + 'is(pad_left(''7'', 3, ''0''), ''007'', ''pad_left'');' + #10 + 'is(pad_right(''ab'', 4), ''ab  '', ''pad_right'');' + #10 + 'is(center(''ok'', 6), ''  ok  '', ''center'');';
  Result := Result + #10 + 'ok(!defined trim(undef), ''trim(undef)'');' + #10 + 'done_testing();' + #10 + #2;
End;

Function ZeroFiles(I : LongInt) : AnsiString;
Begin
  Case I Of
    0 : Result := ZeroFiles0;
    1 : Result := ZeroFiles1;
    2 : Result := ZeroFiles2;
    3 : Result := ZeroFiles3;
    4 : Result := ZeroFiles4;
    5 : Result := ZeroFiles5;
  Else
    Result := '';
  End;
End;


{ ==================================================================== }
{ Partie 10 - Depot integre : index, archives tar.gz fabriquees,       }
{             petites expressions regulieres                           }
{ ==================================================================== }

Var
  CrcTab : Array[0..255] Of LongWord;
  CrcReady : Boolean;

Function Crc32(Const S : AnsiString) : LongWord;
Var K, J : LongInt; C : LongWord;
Begin
  If Not CrcReady Then
  Begin
    For K := 0 To 255 Do
    Begin
      C := K;
      For J := 1 To 8 Do
        If (C And 1) <> 0 Then C := $EDB88320 Xor (C Shr 1) Else C := C Shr 1;
      CrcTab[K] := C;
    End;
    CrcReady := True;
  End;
  C := $FFFFFFFF;
  For K := 1 To Length(S) Do C := CrcTab[(C Xor Ord(S[K])) And 255] Xor (C Shr 8);
  Result := C Xor $FFFFFFFF;
End;

Function LE32(V : LongWord) : AnsiString;
Begin
  Result := Chr(V And 255) + Chr((V Shr 8) And 255) + Chr((V Shr 16) And 255) + Chr((V Shr 24) And 255);
End;

{ gzip sans compression (blocs deflate "stored") : lisible par tout gunzip }
Function GzipStore(Const S : AnsiString) : AnsiString;
Var B : TSBuf; P, N : LongInt;
Begin
  SBInit(B);
  SBAdd(B, #$1F#$8B#8#0#0#0#0#0#0#3);
  P := 1;
  Repeat
    N := Length(S) - P + 1;
    If N > 65535 Then N := 65535;
    If P + N > Length(S) Then SBAddC(B, #1) Else SBAddC(B, #0);
    SBAddC(B, Chr(N And 255));
    SBAddC(B, Chr(N Shr 8));
    SBAddC(B, Chr((Not N) And 255));
    SBAddC(B, Chr(((Not N) Shr 8) And 255));
    SBAdd(B, Copy(S, P, N));
    P := P + N;
  Until P > Length(S);
  SBAdd(B, LE32(Crc32(S)));
  SBAdd(B, LE32(Length(S)));
  Result := SBText(B);
End;

Function Octal(V : Int64; W : LongInt) : AnsiString;
Begin
  Result := '';
  Repeat
    Result := Chr(48 + (V And 7)) + Result;
    V := V Shr 3;
  Until V = 0;
  While Length(Result) < W - 1 Do Result := '0' + Result;
  Result := Result + #0;
End;

Function TarHeader(Const Name : AnsiString; Size : LongInt; Typ : Char) : AnsiString;
Var H : AnsiString; K, Sum : LongInt;
Begin
  SetLength(H, 512);
  FillChar(H[1], 512, 0);
  Move(Pointer(Name)^, H[1], Length(Name));
  If Typ = '5' Then Move(Pointer(AnsiString('0000755'#0))^, H[101], 8)
  Else Move(Pointer(AnsiString('0000644'#0))^, H[101], 8);
  Move(Pointer(AnsiString('0000000'#0))^, H[109], 8);
  Move(Pointer(AnsiString('0000000'#0))^, H[117], 8);
  Move(Pointer(Octal(Size, 12))^, H[125], 12);
  Move(Pointer(Octal(1796083200, 12))^, H[137], 12);
  FillChar(H[149], 8, 32);
  H[157] := Typ;
  Move(Pointer(AnsiString('ustar'#0'00'))^, H[258], 8);
  Sum := 0;
  For K := 1 To 512 Do Sum := Sum + Ord(H[K]);
  Move(Pointer(Octal(Sum, 7))^, H[149], 7);
  H[156] := ' ';
  Result := H;
End;

{ archive tar.gz d'une distribution du depot integre }
Function ZeroTarGz(I : LongInt) : AnsiString;
Var All : AnsiString; Parts : TStrArr; K, P, Pad : LongInt; B : TSBuf; Name, Body : AnsiString;
Begin
  All := ZeroFiles(I);
  Parts := SplitStr(All, #2);
  SBInit(B);
  SBAdd(B, TarHeader(ZeroDist[I] + '/', 0, '5'));
  For K := 0 To High(Parts) Do
  Begin
    P := Pos(#1, Parts[K]);
    If P = 0 Then Continue;
    Name := Copy(Parts[K], 1, P - 1);
    Body := Copy(Parts[K], P + 1, Length(Parts[K]));
    SBAdd(B, TarHeader(Name, Length(Body), '0'));
    SBAdd(B, Body);
    Pad := (512 - Length(Body) Mod 512) Mod 512;
    If Pad > 0 Then SBAdd(B, CharsN(#0, Pad));
  End;
  SBAdd(B, CharsN(#0, 1024));
  Result := GzipStore(SBText(B));
End;

Function ZeroPath(I : LongInt) : AnsiString;
Begin
  Result := 'Z/ZE/ZERO/' + ZeroDist[I] + '.tar.gz';
End;

{ 02packages.details.txt.gz du depot integre }
Function OfflineIndex : AnsiString;
Var S : AnsiString; K : LongInt;
Begin
  S := 'File:         02packages.details.txt' + #10 +
       'URL:          zero:/modules/02packages.details.txt' + #10 +
       'Description:  Package names found in directory $CPAN/authors/id/' + #10 +
       'Columns:      package name, version, path' + #10 +
       'Intended-For: Automated fetch routines, namespace documentation.' + #10 +
       'Written-By:   Zero CPAN ' + ZCPAN_VERSION + #10 +
       'Line-Count:   ' + IStr(ZERO_NDIST) + #10 +
       'Last-Updated: Tue, 01 Dec 2026 12:00:00 GMT' + #10 + #10;
  For K := 0 To ZERO_NDIST - 1 Do
    S := S + PadR(ZeroMod[K], 31) + ' ' + PadL(Copy(ZeroDist[K], Length(ZeroDist[K]) - 3, 4), 8) + '  ' + ZeroPath(K) + #10;
  Result := GzipStore(S);
End;

Function OfflineDist(Const Path : AnsiString; Var Data : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To ZERO_NDIST - 1 Do
    If Path = ZeroPath(K) Then
    Begin
      Data := ZeroTarGz(K);
      Result := True;
      Exit;
    End;
End;

{ ---- expressions regulieres simples (m /re/, r /re/, ls, -L...) :
  . [..] [^..] \w \d \s \. * + ? ^ $ et | au premier niveau ---- }

Function ReClassLen(Const P : AnsiString; I : LongInt) : LongInt;
Var J : LongInt;
Begin
  If P[I] = '\' Then Result := 2
  Else If P[I] = '[' Then
  Begin
    J := I + 1;
    If (J <= Length(P)) And (P[J] = '^') Then Inc(J);
    If (J <= Length(P)) And (P[J] = ']') Then Inc(J);
    While (J <= Length(P)) And (P[J] <> ']') Do
    Begin
      If P[J] = '\' Then Inc(J);
      Inc(J);
    End;
    Result := J - I + 1;
  End
  Else Result := 1;
End;

Function ReEsc(E, C : Char) : Boolean;
Begin
  Case E Of
    'w' : Result := C In ['A'..'Z', 'a'..'z', '0'..'9', '_'];
    'W' : Result := Not (C In ['A'..'Z', 'a'..'z', '0'..'9', '_']);
    'd' : Result := C In ['0'..'9'];
    'D' : Result := Not (C In ['0'..'9']);
    's' : Result := C In [' ', #9, #10, #13];
    'S' : Result := Not (C In [' ', #9, #10, #13]);
  Else
    Result := C = E;
  End;
End;

Function ReAtom(Const P : AnsiString; I, L : LongInt; C : Char; ICase : Boolean) : Boolean;
Var J, E : LongInt; Neg : Boolean; A, B : Char;
Begin
  If ICase Then C := LowerCh(C);
  If P[I] = '.' Then Result := C <> #10
  Else If P[I] = '\' Then Result := ReEsc(P[I + 1], C)
  Else If P[I] = '[' Then
  Begin
    J := I + 1;
    E := I + L - 1;
    Neg := (J < E) And (P[J] = '^');
    If Neg Then Inc(J);
    Result := False;
    While J < E Do
    Begin
      If P[J] = '\' Then
      Begin
        If ReEsc(P[J + 1], C) Then Result := True;
        J := J + 2;
        Continue;
      End;
      A := P[J];
      If ICase Then A := LowerCh(A);
      If (J + 2 < E) And (P[J + 1] = '-') Then
      Begin
        B := P[J + 2];
        If ICase Then B := LowerCh(B);
        If (C >= A) And (C <= B) Then Result := True;
        J := J + 3;
      End
      Else
      Begin
        If C = A Then Result := True;
        Inc(J);
      End;
    End;
    If Neg Then Result := Not Result;
  End
  Else If ICase Then Result := LowerCh(P[I]) = C
  Else Result := P[I] = C;
End;

Function ReHere(Const P : AnsiString; I : LongInt; Const S : AnsiString; J : LongInt; ICase : Boolean) : Boolean;
Var L, K, N : LongInt; Q : Char;
Begin
  If I > Length(P) Then
  Begin
    Result := True;
    Exit;
  End;
  If (P[I] = '$') And (I = Length(P)) Then
  Begin
    Result := J > Length(S);
    Exit;
  End;
  L := ReClassLen(P, I);
  If I + L <= Length(P) Then Q := P[I + L] Else Q := #0;
  If Q In ['*', '+', '?'] Then
  Begin
    N := 0;
    While (J + N <= Length(S)) And ReAtom(P, I, L, S[J + N], ICase) Do
    Begin
      Inc(N);
      If Q = '?' Then Break;
    End;
    For K := N DownTo 0 Do
    Begin
      If (Q = '+') And (K = 0) Then Break;
      If ReHere(P, I + L + 1, S, J + K, ICase) Then
      Begin
        Result := True;
        Exit;
      End;
    End;
    Result := False;
    Exit;
  End;
  Result := (J <= Length(S)) And ReAtom(P, I, L, S[J], ICase) And ReHere(P, I + L, S, J + 1, ICase);
End;

Function ReMatch1(Const Pat, S : AnsiString; ICase : Boolean) : Boolean;
Var J : LongInt;
Begin
  If (Pat <> '') And (Pat[1] = '^') Then
  Begin
    Result := ReHere(Pat, 2, S, 1, ICase);
    Exit;
  End;
  For J := 1 To Length(S) + 1 Do
    If ReHere(Pat, 1, S, J, ICase) Then
    Begin
      Result := True;
      Exit;
    End;
  Result := False;
End;

Function ReMatch(Const Pat, S : AnsiString; ICase : Boolean) : Boolean;
Var Alt : TStrArr; K, D, St : LongInt;
Begin
  { alternatives au premier niveau }
  SetLength(Alt, 0);
  D := 0;
  St := 1;
  For K := 1 To Length(Pat) Do
  Begin
    If (Pat[K] = '[') Then Inc(D)
    Else If (Pat[K] = ']') And (D > 0) Then Dec(D)
    Else If (Pat[K] = '|') And (D = 0) And ((K = 1) Or (Pat[K - 1] <> '\')) Then
    Begin
      AddStr(Alt, Copy(Pat, St, K - St));
      St := K + 1;
    End;
  End;
  AddStr(Alt, Copy(Pat, St, Length(Pat)));
  Result := False;
  For K := 0 To High(Alt) Do
    If ReMatch1(ReplaceAll(ReplaceAll(Alt[K], '(', ''), ')', ''), S, ICase) Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ argument du shell : /motif/ -> motif ; sinon '' }
Function SlashRe(Const A : AnsiString) : AnsiString;
Begin
  If (Length(A) >= 2) And (A[1] = '/') And (A[Length(A)] = '/') Then Result := Copy(A, 2, Length(A) - 2)
  Else If (Length(A) >= 3) And (A[1] = '/') And (Copy(A, Length(A) - 1, 2) = '/i') Then Result := Copy(A, 2, Length(A) - 3)
  Else Result := '';
End;


{ ==================================================================== }
{ Partie 11 - Commandes : informations, listes, mises a jour           }
{ ==================================================================== }

Var
  NotFound : LongInt;          { modules inconnus (code de sortie) }

{ "Nom <courriel>" -> nom, courriel }
Procedure SplitAuthor(Const S : AnsiString; Var Name, Mail : AnsiString);
Var P, Q : LongInt;
Begin
  P := Pos('<', S);
  Q := Pos('>', S);
  If (P > 0) And (Q > P) Then
  Begin
    Name := TrimS(Copy(S, 1, P - 1));
    Mail := Copy(S, P + 1, Q - P - 1);
  End
  Else
  Begin
    Name := S;
    Mail := '';
  End;
End;

{ une ligne de resultat de l'index "Module version chemin" }
Procedure SplitIx(Const L : AnsiString; Var M, V, Pa : AnsiString);
Var W : TStrArr;
Begin
  W := Words(L);
  M := ''; V := ''; Pa := '';
  If Length(W) > 0 Then M := W[0];
  If Length(W) > 1 Then V := W[1];
  If Length(W) > 2 Then Pa := W[2];
End;

{ m Module : fiche detaillee (comme CPAN::Module->as_string) }
Procedure ShowModule(Const M : AnsiString);
Var Ver, Path, IVer, Where, Name, Mail : AnsiString; Ids, Nm : TStrArr;
Begin
  Path := ModuleDist(M, Ver);
  If Path = '' Then
  Begin
    If ModInstalled(M, IVer, Where) Then
    Begin
      Say('Module id = ' + M);
      Say('    CPAN_FILE    (absent de l''index du CPAN)');
      Say('    INST_FILE    ' + Where);
      Say('    INST_VERSION ' + IVer);
    End
    Else Say('No objects of type Module found for argument ' + M);
    Exit;
  End;
  SetLength(Ids, 1);
  Ids[0] := PathAuthor(Path);
  AuthorNames(Ids, Nm);
  Say('Module id = ' + M);
  If Nm[0] <> '' Then Say('    CPAN_USERID  ' + Ids[0] + ' (' + Nm[0] + ')')
  Else Say('    CPAN_USERID  ' + Ids[0]);
  Say('    CPAN_VERSION ' + Ver);
  Say('    CPAN_FILE    ' + Path);
  If ModInstalled(M, IVer, Where) Then
  Begin
    Say('    INST_FILE    ' + Where);
    Say('    INST_VERSION ' + IVer);
  End
  Else Say('    INST_FILE    (not installed)');
  Name := ''; Mail := '';
End;

{ marque de l'etat d'un module : = a jour, < plus vieux, > plus recent, ' ' absent }
Function InstMark(Const M, CpanVer : AnsiString) : AnsiString;
Var IV, W : AnsiString;
Begin
  If Not ModInstalled(M, IV, W) Then Result := ' '
  Else If VCmp(IV, CpanVer) < 0 Then Result := '<'
  Else If VCmp(IV, CpanVer) > 0 Then Result := '>'
  Else Result := '=';
End;

{ m /re/ ou m Mod1 Mod2 }
Procedure CmdModules(Const Args : TStrArr; BundlesOnly : Boolean);
Var K, J, N : LongInt; Re : AnsiString; R : TStrArr; M, V, Pa : AnsiString;
Begin
  If Length(Args) = 0 Then
  Begin
    Say('Usage : m MODULE ou m /MOTIF/');
    Exit;
  End;
  N := 0;
  For K := 0 To High(Args) Do
  Begin
    Re := SlashRe(Args[K]);
    If (Re = '') And Not BundlesOnly And (Length(Args) = 1) Then
    Begin
      ShowModule(Args[K]);
      Exit;
    End;
    If Re = '' Then Re := '^' + ReplaceAll(Args[K], '::', '::') + '$';
    If BundlesOnly Then Re := '^Bundle::.*' + Re;
    R := IndexSearch(Re, True, 0);
    For J := 0 To High(R) Do
    Begin
      SplitIx(R[J], M, V, Pa);
      If BundlesOnly Then Say('Bundle  ' + InstMark(M, V) + ' ' + PadR(M, 28) + ' (' + ShortPath(Pa) + ')')
      Else Say('Module  ' + InstMark(M, V) + ' ' + PadR(M, 28) + ' (' + ShortPath(Pa) + ')');
      Inc(N);
    End;
  End;
  If N = 0 Then Say('No objects found of any type for argument ' + JoinStr(Args, ' '))
  Else Say(IStr(N) + ' items found');
End;

{ a AUTEUR ou a /re/ }
Procedure CmdAuthors(Const Args : TStrArr);
Var K, J, N : LongInt; Ids, Nm : TStrArr; Re, Name, Mail, Id, Rest : AnsiString;
Begin
  If Length(Args) = 0 Then
  Begin
    Say('Usage : a AUTEUR ou a /MOTIF/');
    Exit;
  End;
  If Not MailrcLoad And Not IxOffline Then Warn('Liste des auteurs (01mailrc.txt.gz) indisponible.');
  N := 0;
  For K := 0 To High(Args) Do
  Begin
    Re := SlashRe(Args[K]);
    If Re = '' Then
    Begin
      SetLength(Ids, 1);
      Ids[0] := UpperS(Args[K]);
      AuthorNames(Ids, Nm);
      If Nm[0] = '' Then
      Begin
        Say('No objects of type Author found for argument ' + Args[K]);
        Continue;
      End;
      SplitAuthor(Nm[0], Name, Mail);
      Say('Author id = ' + Ids[0]);
      Say('    EMAIL        ' + Mail);
      Say('    FULLNAME     ' + Name);
      Inc(N);
    End
    Else
    Begin
      SetLength(IxResults, 0);
      IxPattern := Re;
      If MrData <> '' Then GunzipLines(MrData, IX_MAILSEARCH)
      Else If IxOffline And ReMatch(Re, 'ZERO OS2-Zero', True) Then AddStr(IxResults, 'ZERO OS2-Zero <support@gladir.com>');
      For J := 0 To High(IxResults) Do
      Begin
        Id := Copy(IxResults[J], 1, Pos(' ', IxResults[J]) - 1);
        Rest := Copy(IxResults[J], Pos(' ', IxResults[J]) + 1, Length(IxResults[J]));
        SplitAuthor(Rest, Name, Mail);
        Say('Author          ' + Id + ' ("' + Name + '" <' + Mail + '>)');
        Inc(N);
      End;
    End;
  End;
  If N > 1 Then Say(IStr(N) + ' items found');
End;

{ d DIST ou d /re/ }
Procedure CmdDists(Const Args : TStrArr);
Var K, J : LongInt; Re, P, Name, Mail : AnsiString; Ids, Nm, R : TStrArr;
Begin
  If Length(Args) = 0 Then
  Begin
    Say('Usage : d AUTEUR/DIST-1.0.tar.gz ou d /MOTIF/');
    Exit;
  End;
  For K := 0 To High(Args) Do
  Begin
    Re := SlashRe(Args[K]);
    If Re <> '' Then
    Begin
      IxPattern := Re;
      SetLength(IxResults, 0);
      IndexScan(IX_DSEARCH);
      For J := 0 To High(IxResults) Do Say('Distribution    ' + IxResults[J]);
      Say(IStr(Length(IxResults)) + ' items found');
      Continue;
    End;
    P := LongPath(Args[K]);
    IxDistPath := P;
    SetLength(IxResults, 0);
    IndexScan(IX_DIST);
    If Length(IxResults) = 0 Then
    Begin
      Say('No objects of type Distribution found for argument ' + Args[K]);
      Continue;
    End;
    SetLength(Ids, 1);
    Ids[0] := PathAuthor(P);
    AuthorNames(Ids, Nm);
    Say('Distribution id = ' + P);
    If Nm[0] <> '' Then Say('    CPAN_USERID  ' + Ids[0] + ' (' + Nm[0] + ')')
    Else Say('    CPAN_USERID  ' + Ids[0]);
    R := Copy(IxResults, 0, Length(IxResults));
    For J := 0 To High(R) Do R[J] := Copy(R[J], 1, Pos(' ', R[J]) - 1);
    Say('    CONTAINSMODS ' + JoinStr(R, ' '));
    Name := ''; Mail := '';
  End;
End;

{ i : tout ce qui correspond }
Procedure CmdInfo(Const Args : TStrArr);
Var Re : AnsiString; K : LongInt; A : TStrArr;
Begin
  If Length(Args) = 0 Then
  Begin
    Say('Usage : i MOT ou i /MOTIF/');
    Exit;
  End;
  For K := 0 To High(Args) Do
  Begin
    Re := SlashRe(Args[K]);
    SetLength(A, 1);
    A[0] := Args[K];
    If Re = '' Then
    Begin
      If Pos('/', Args[K]) > 0 Then CmdDists(A)
      Else If (UpperS(Args[K]) = Args[K]) And (Pos('::', Args[K]) = 0) Then CmdAuthors(A)
      Else CmdModules(A, False);
    End
    Else
    Begin
      CmdAuthors(A);
      CmdModules(A, False);
    End;
  End;
End;

{ ls AUTEUR : fichiers du repertoire de l'auteur (CHECKSUMS) }
Procedure CmdLs(Const Args : TStrArr);
Var K, J, P, Q : LongInt; Au, Dir, Data, From, F, Size, Mt : AnsiString; Got : Boolean; R, W : TStrArr;
Begin
  For K := 0 To High(Args) Do
  Begin
    Au := UpperS(Args[K]);
    If Pos('/', Au) > 0 Then Au := Copy(Au, 1, Pos('/', Au) - 1);
    If Length(Au) < 2 Then Continue;
    Dir := Au[1] + '/' + Copy(Au, 1, 2) + '/' + Au;
    Got := False;
    If Not IxOffline Then Got := MirrorFetch('authors/id/' + Dir + '/CHECKSUMS', Data, From);
    If Got Then
    Begin
      { 'Dist.tar.gz' => ( ... 'mtime' => '2020-01-01', ... 'size' => 1234 ) }
      P := 1;
      Repeat
        P := PosFrom(''' => {', Data, P);
        If P = 0 Then Break;
        Q := P - 1;
        While (Q > 0) And (Data[Q] <> '''') Do Dec(Q);
        F := Copy(Data, Q + 1, P - Q - 1);
        Q := PosFrom('}', Data, P);
        Mt := ''; Size := '';
        J := PosFrom('''mtime'' => ''', Data, P);
        If (J > 0) And (J < Q) Then Mt := Copy(Data, J + 13, 10);
        J := PosFrom('''size'' => ', Data, P);
        If (J > 0) And (J < Q) Then
        Begin
          J := J + 10;
          While (J <= Length(Data)) And (Data[J] In ['''', ' ']) Do Inc(J);
          While (J <= Length(Data)) And (Data[J] In ['0'..'9']) Do
          Begin
            Size := Size + Data[J];
            Inc(J);
          End;
        End;
        If Pos('/', F) = 0 Then Say(PadL(Size, 9) + ' ' + Mt + ' ' + Dir + '/' + F);
        P := Q;
      Until P = 0;
    End
    Else
    Begin
      SetLength(IxAuthors, 1);
      IxAuthors[0] := Au;
      SetLength(IxResults, 0);
      IndexScan(IX_AUTHOR);
      SetLength(R, 0);
      For J := 0 To High(IxResults) Do
      Begin
        W := Words(IxResults[J]);
        F := W[2];
        If Not InList(R, F) Then AddStr(R, F);
      End;
      SortStrs(R);
      For J := 0 To High(R) Do Say('          ' + R[J]);
    End;
  End;
End;

{ -l : modules installes }
Procedure CmdList;
Var N, V : TStrArr; K : LongInt;
Begin
  AllInstalled(N, V, True);
  For K := 0 To High(N) Do Say(N[K] + #9 + V[K]);
End;

{ modules installes en retard sur le CPAN : M, IV, CV, P }
Procedure OutOfDate(Const Filter : TStrArr; Var M, IV, CV, P : TStrArr; WithCore : Boolean);
Var N, V, Vers, Paths : TStrArr; K, J : LongInt; Keep : Boolean; Re : AnsiString;
Begin
  SetLength(M, 0); SetLength(IV, 0); SetLength(CV, 0); SetLength(P, 0);
  AllInstalled(N, V, WithCore);
  IndexLookup(N, Vers, Paths);
  For K := 0 To High(N) Do
  Begin
    If Paths[K] = '' Then Continue;
    If (Vers[K] = 'undef') Or (Vers[K] = '') Then Continue;
    If VCmp(V[K], Vers[K]) >= 0 Then Continue;
    Keep := Length(Filter) = 0;
    For J := 0 To High(Filter) Do
    Begin
      Re := SlashRe(Filter[J]);
      If (Re <> '') And ReMatch(Re, N[K], True) Then Keep := True;
      If (Re = '') And (Filter[J] = N[K]) Then Keep := True;
    End;
    If Not Keep Then Continue;
    AddStr(M, N[K]); AddStr(IV, V[K]); AddStr(CV, Vers[K]); AddStr(P, Paths[K]);
  End;
End;

{ -O : modules a mettre a jour }
Procedure CmdOutOfDate;
Var M, IV, CV, P, F : TStrArr; K : LongInt;
Begin
  SetLength(F, 0);
  OutOfDate(F, M, IV, CV, P, True);
  Say(PadR('Module Name', 40) + '  ' + PadL('Local', 8) + '  ' + PadL('CPAN', 8));
  Say(CharsN('-', 62));
  For K := 0 To High(M) Do Say(PadR(M[K], 40) + '  ' + PadL(IV[K], 8) + '  ' + PadL(CV[K], 8));
End;

{ r : recommandations (comme CPAN::Shell->r) }
Procedure CmdReinstall(Const Args : TStrArr);
Var M, IV, CV, P : TStrArr; K : LongInt;
Begin
  OutOfDate(Args, M, IV, CV, P, True);
  If Length(M) = 0 Then
  Begin
    Say('All modules are up to date for ' + IfThenS(Length(Args) = 0, 'all installed modules', JoinStr(Args, ' ')));
    Exit;
  End;
  Say('');
  Say(PadR('Package namespace', 28) + PadL('installed', 10) + PadL('latest', 10) + '  in CPAN file');
  For K := 0 To High(M) Do
    Say(PadR(M[K], 28) + PadL(IV[K], 10) + PadL(CV[K], 10) + '  ' + ShortPath(P[K]));
End;

{ u /re/ : modules du CPAN non installes }
Procedure CmdUninstalled(Const Args : TStrArr);
Var K, N : LongInt; M, V, Pa, IV, W : AnsiString;
Begin
  If (Length(Args) = 0) Or (SlashRe(Args[0]) = '') Then
  Begin
    Say('Usage : u /MOTIF/ (la liste compl' + #138 + 'te compte plus de 270000 modules)');
    Exit;
  End;
  IxPattern := SlashRe(Args[0]);
  SetLength(IxResults, 0);
  IndexScan(IX_UNINST);
  N := 0;
  For K := 0 To High(IxResults) Do
  Begin
    SplitIx(IxResults[K], M, V, Pa);
    If ModInstalled(M, IV, W) Then Continue;
    Say('Module    ' + PadR(M, 30) + ' (' + ShortPath(Pa) + ')');
    Inc(N);
  End;
  Say(IStr(N) + ' items found');
End;

{ -A : auteur de chaque module }
Procedure CmdMaintainer(Const Mods : TStrArr);
Var V, P, Ids, Nm : TStrArr; K : LongInt;
Begin
  IndexLookup(Mods, V, P);
  SetLength(Ids, Length(Mods));
  For K := 0 To High(Mods) Do Ids[K] := PathAuthor(P[K]);
  AuthorNames(Ids, Nm);
  For K := 0 To High(Mods) Do
    If P[K] = '' Then Say(PadR(Mods[K], 40) + ' (module inconnu)')
    Else Say(PadR(Mods[K], 40) + ' ' + PadR(Ids[K], 12) + ' ' + Nm[K]);
End;

{ -L : modules des auteurs }
Procedure CmdByAuthor(Const Auth : TStrArr);
Var K : LongInt; M, V, Pa : AnsiString;
Begin
  SetLength(IxAuthors, 0);
  For K := 0 To High(Auth) Do AddStr(IxAuthors, UpperS(Auth[K]));
  SetLength(IxResults, 0);
  IndexScan(IX_AUTHOR);
  For K := 0 To High(IxResults) Do
  Begin
    SplitIx(IxResults[K], M, V, Pa);
    Say(PadR(M, 40) + ' ' + ShortPath(Pa));
  End;
  If Length(IxResults) = 0 Then Say('Aucun module pour ' + JoinStr(Auth, ' '));
End;

{ -D : details }
Procedure CmdDetails(Const Mods : TStrArr);
Var V, P, Ids, Nm : TStrArr; K : LongInt; IV, W, Name, Mail : AnsiString;
Begin
  IndexLookup(Mods, V, P);
  SetLength(Ids, Length(Mods));
  For K := 0 To High(Mods) Do Ids[K] := PathAuthor(P[K]);
  AuthorNames(Ids, Nm);
  For K := 0 To High(Mods) Do
  Begin
    Say(Mods[K]);
    Say(CharsN('-', 61));
    If P[K] = '' Then
    Begin
      Say(#9 + 'Absent de l''index du CPAN');
      If ModInstalled(Mods[K], IV, W) Then Say(#9 + 'Installed: ' + IV + '  (' + W + ')');
      Say('');
      Continue;
    End;
    Say(#9 + P[K]);
    If ModInstalled(Mods[K], IV, W) Then
    Begin
      Say(#9 + 'Installed: ' + IV);
      If VCmp(IV, V[K]) >= 0 Then Say(#9 + 'CPAN:      ' + V[K] + '  Up to date')
      Else Say(#9 + 'CPAN:      ' + V[K] + '  Not up to date');
    End
    Else
    Begin
      Say(#9 + 'Installed: (not installed)');
      Say(#9 + 'CPAN:      ' + V[K]);
    End;
    SplitAuthor(Nm[K], Name, Mail);
    If Name <> '' Then Say(#9 + Name + ' (' + Ids[K] + ')') Else Say(#9 + Ids[K]);
    If Mail <> '' Then Say(#9 + Mail);
    Say('');
  End;
End;

{ -x : noms proches }
Procedure CmdFuzzy(Const Mods : TStrArr);
Var K, J : LongInt; R, W : TStrArr;
Begin
  For K := 0 To High(Mods) Do
  Begin
    IxPattern := Mods[K];
    IxMax := 0;
    SetLength(IxResults, 0);
    IndexScan(IX_FUZZY);
    R := Copy(IxResults, 0, Length(IxResults));
    SortStrs(R);
    If Length(R) = 0 Then Say('Aucun nom proche de ' + Mods[K])
    Else
    Begin
      Say('Noms proches de ' + Mods[K] + ' :');
      For J := 0 To High(R) Do
        If J < 20 Then
        Begin
          W := Words(R[J]);
          Say('    ' + W[1]);
        End;
    End;
  End;
End;

{ -a / autobundle : instantane des modules installes }
Procedure CmdAutobundle;
Var N, V : TStrArr; K, Seq : LongInt; Dir, F, S, Base, Nm : AnsiString;
Begin
  AllInstalled(N, V, False);
  Dir := PathJoin(CfgGet('cpan_home'), 'Bundle');
  MakePath(Dir);
  Seq := 0;
  Repeat
    Base := 'Snapshot_' + TodayStr('_') + '_' + IfThenS(Seq < 10, '0', '') + IStr(Seq);
    F := PathJoin(Dir, Base + '.pm');
    Inc(Seq);
  Until Not FileExists(F);
  S := 'package Bundle::' + Base + ';' + #10 + #10 + '$VERSION = ''0.01'';' + #10 + #10 + '1;' + #10 + #10 +
    '__END__' + #10 + #10 + '=head1 NAME' + #10 + #10 + 'Bundle::' + Base + ' - Snapshot of installation on OS2-Zero on ' + NowStamp + #10 + #10 +
    '=head1 SYNOPSIS' + #10 + #10 + 'cpan Bundle::' + Base + #10 + #10 + '=head1 CONTENTS' + #10 + #10;
  For K := 0 To High(N) Do
  Begin
    Nm := N[K];
    If V[K] = 'undef' Then S := S + Nm + ' undef' + #10 + #10 Else S := S + Nm + ' ' + V[K] + #10 + #10;
  End;
  S := S + '=head1 CONFIGURATION' + #10 + #10 + 'Zero Perl ' + PERL_VERSION + ' (OS2-Zero), Zero CPAN ' + ZCPAN_VERSION + #10 + #10 +
    '=head1 AUTHOR' + #10 + #10 + 'This Bundle has been generated automatically by the autobundle routine in CPAN.pm.' + #10;
  If FileWrite(F, S) Then
  Begin
    Say('');
    Say('Wrote bundle file');
    Say('    ' + F);
    Say('');
  End
  Else Warn('Impossible d''' + #130 + 'crire ' + F);
End;

{ contenu d'un Bundle (section CONTENTS) }
Function BundleContents(Const M : AnsiString; Var Mods : TStrArr) : Boolean;
Var F, S : AnsiString; L, W : TStrArr; K : LongInt; InC : Boolean;
Begin
  Result := False;
  SetLength(Mods, 0);
  F := PathJoin(CfgGet('cpan_home'), NativePath(ReplaceAll(M, '::', '/')) + '.pm');
  If Not FileRead(F, S) Then Exit;
  L := SplitStr(ReplaceAll(S, #13, ''), #10);
  InC := False;
  For K := 0 To High(L) Do
  Begin
    If StartsWith(L[K], '=head1 CONTENTS') Then InC := True
    Else If StartsWith(L[K], '=') Then InC := False
    Else If InC And (TrimS(L[K]) <> '') Then
    Begin
      W := Words(L[K]);
      AddStr(Mods, W[0]);
    End;
  End;
  Result := True;
End;

{ texte d'un fichier POD (perldoc tres simplifie) }
Procedure PodShow(Const F : AnsiString);
Var S, T : AnsiString; L : TStrArr; K : LongInt; InPod : Boolean;
Begin
  If Not FileRead(F, S) Then
  Begin
    Warn('Impossible de lire ' + F);
    Exit;
  End;
  L := SplitStr(ReplaceAll(S, #13, ''), #10);
  InPod := False;
  For K := 0 To High(L) Do
  Begin
    T := L[K];
    If StartsWith(T, '=cut') Then
    Begin
      InPod := False;
      Continue;
    End;
    If StartsWith(T, '=') Then
    Begin
      InPod := True;
      If StartsWith(T, '=head1 ') Then Say(UpperS(Copy(T, 8, Length(T))))
      Else If StartsWith(T, '=head2 ') Or StartsWith(T, '=head3 ') Then Say('  ' + Copy(T, 8, Length(T)))
      Else If StartsWith(T, '=item ') Then Say('    ' + Copy(T, 7, Length(T)));
      Continue;
    End;
    If InPod Then
    Begin
      T := ReplaceAll(ReplaceAll(ReplaceAll(T, 'C<', ''), 'B<', ''), 'I<', '');
      T := ReplaceAll(ReplaceAll(T, 'L<', ''), 'F<', '');
      T := ReplaceAll(T, '>', '');
      Say('    ' + T);
    End;
  End;
End;

{ ping d'un miroir : temps en ms, -1 si injoignable }
Function PingMirror(Const U : AnsiString) : LongInt;
Var T0 : Int64; R : THttpResp;
Begin
  T0 := TickMs;
  R := HttpGet(MirrorUrl(U, 'modules/02STAMP'));
  If (R.Err = '') And (R.Status > 0) And (R.Status < 500) Then
  Begin
    Result := TickMs - T0;
    If Result < 1 Then Result := 1;
  End
  Else Result := -1;
End;

Procedure CmdPing;
Var U : TStrArr; K, T : LongInt;
Begin
  U := CfgList('urllist');
  For K := 0 To High(U) Do
  Begin
    If StartsWith(LowerS(U[K]), 'zero:') Then
    Begin
      Say('   0 ms  ' + U[K] + '  (d' + #130 + 'p' + #147 + 't int' + #130 + 'gr' + #130 + ')');
      Continue;
    End;
    T := PingMirror(U[K]);
    If T < 0 Then Say('   injoignable  ' + U[K])
    Else Say(PadL(IStr(T), 6) + ' ms  ' + U[K]);
  End;
End;

Procedure CmdBestMirrors;
Var C, Best : TStrArr; K, T, BT : LongInt; U : TStrArr;
Begin
  SetLength(C, 0);
  U := CfgList('urllist');
  For K := 0 To High(U) Do If Not StartsWith(LowerS(U[K]), 'zero:') Then AddStr(C, U[K]);
  If Not InList(C, 'https://www.cpan.org/') Then AddStr(C, 'https://www.cpan.org/');
  If Not InList(C, 'http://www.cpan.org/') Then AddStr(C, 'http://www.cpan.org/');
  If Not InList(C, 'https://cpan.metacpan.org/') Then AddStr(C, 'https://cpan.metacpan.org/');
  SetLength(Best, 0);
  BT := MaxLongInt;
  Say('Recherche des miroirs les plus rapides...');
  For K := 0 To High(C) Do
  Begin
    T := PingMirror(C[K]);
    If T < 0 Then
    Begin
      Say('   injoignable  ' + C[K]);
      Continue;
    End;
    Say(PadL(IStr(T), 6) + ' ms  ' + C[K]);
    If T < BT Then
    Begin
      BT := T;
      SetLength(Best, 0);
      AddStr(Best, C[K]);
    End;
  End;
  If Length(Best) = 0 Then
  Begin
    Warn('Aucun miroir joignable : urllist inchang' + #130 + 'e.');
    Exit;
  End;
  For K := 0 To High(C) Do If (C[K] <> Best[0]) And (PingMirror(C[K]) >= 0) Then AddStr(Best, C[K]);
  AddStr(Best, 'zero:');
  CfgSetList('urllist', Best);
  If CfgCommit Then Say('urllist = ' + JoinStr(Best, ' ') + ' (enregistr' + #130 + ' dans ' + CfgFile + ')');
End;

{ -w : verifications }
Procedure CmdWarnings;
Var D : AnsiString; K, Probs : LongInt; Dirs : TStrArr;
Begin
  Probs := 0;
  SetLength(Dirs, 0);
  AddStr(Dirs, CfgGet('cpan_home'));
  AddStr(Dirs, CfgGet('build_dir'));
  AddStr(Dirs, CfgGet('keep_source_where'));
  AddStr(Dirs, SiteLib);
  For K := 0 To High(Dirs) Do
  Begin
    D := Dirs[K];
    If Not DirExists(D) Then
    Begin
      If Not MakePath(D) Then
      Begin
        Say('Probl' + #138 + 'me : impossible de cr' + #130 + 'er ' + D);
        Inc(Probs);
        Continue;
      End;
    End;
    If Not FileWrite(PathJoin(D, 'ZCPAN.TMP'), 'x') Then
    Begin
      Say('Probl' + #138 + 'me : ' + D + ' n''est pas accessible en ' + #130 + 'criture');
      Inc(Probs);
    End
    Else RemoveFile(PathJoin(D, 'ZCPAN.TMP'));
  End;
  If Not FileExists(PerlExe) And IS_OS2 Then
  Begin
    Say('Probl' + #138 + 'me : ' + PerlExe + ' introuvable (tests impossibles)');
    Inc(Probs);
  End;
  If CfgFile = '' Then Say('Note : pas de MyConfig.pm (valeurs par d' + #130 + 'faut ; o conf commit pour l''' + #130 + 'crire)');
  If Probs = 0 Then Say('Aucun probl' + #138 + 'me trouv' + #130 + '.');
End;


{ ==================================================================== }
{ Partie 12 - Actions sur les modules, shell cpan>, options, programme }
{ ==================================================================== }

Function AbsPath(Const P : AnsiString) : AnsiString;
Begin
  If (P = '.') Then Result := GetCwd
  Else If IS_OS2 And (Length(P) > 1) And (P[2] = ':') Then Result := P
  Else If (P <> '') And (P[1] In ['/', '\']) Then Result := P
  Else Result := PathJoin(GetCwd, P);
End;

{ argument -> chemin de distribution ('' si inconnu) ; Mods : les noms de
  modules a chercher en lot dans l'index }
Function ArgKind(Const A : AnsiString) : LongInt;
Var L : AnsiString;
Begin
  L := LowerS(A);
  If (A = '.') Or DirExists(A) Then Result := 1
  Else If FileExists(A) And (EndsWith(L, '.tar.gz') Or EndsWith(L, '.tgz') Or EndsWith(L, '.tar')) Then Result := 2
  Else If (Pos('/', A) > 0) And (EndsWith(L, '.tar.gz') Or EndsWith(L, '.tgz') Or EndsWith(L, '.tar') Or EndsWith(L, '.zip') Or EndsWith(L, '.tar.bz2')) Then Result := 3
  Else Result := 0;
End;

{ applique Goal (get make test install clean look readme perldoc
  changes download unpack) a la liste d'arguments }
Procedure DoModules(Const Goal : AnsiString; Const Args0 : TStrArr);
Var Args, Mods, V, P, BMods : TStrArr; K, J, Kind : LongInt; Path, IV, Where, Dir, S, F : AnsiString;
    Names : TStrArr; Kinds : TIntArr; Found : Boolean;
Begin
  { les Bundle:: du cpan_home se remplacent par leur contenu }
  SetLength(Args, 0);
  For K := 0 To High(Args0) Do
    If StartsWith(Args0[K], 'Bundle::') And BundleContents(Args0[K], BMods) Then
    Begin
      Say('Bundle ' + Args0[K] + ' : ' + IStr(Length(BMods)) + ' modules');
      For J := 0 To High(BMods) Do AddStr(Args, BMods[J]);
    End
    Else AddStr(Args, Args0[K]);
  SetLength(Mods, 0);
  For K := 0 To High(Args) Do
    If ArgKind(Args[K]) = 0 Then AddStr(Mods, Args[K]);
  If Length(Mods) > 0 Then IndexLookup(Mods, V, P);
  J := 0;
  For K := 0 To High(Args) Do
  Begin
    Kind := ArgKind(Args[K]);
    Case Kind Of
      1 : Path := '@dir:' + AbsPath(Args[K]);
      2 : Path := '@file:' + AbsPath(Args[K]);
      3 : Path := LongPath(Args[K]);
    Else
      Begin
        Path := P[J];
        IV := V[J];
        Inc(J);
        If (Goal = 'perldoc') Then
        Begin
          If ModInstalled(Args[K], S, Where) And (Where <> '(PERL.EXE)') Then PodShow(Where)
          Else If Where = '(PERL.EXE)' Then Say(Args[K] + ' est int' + #130 + 'gr' + #130 + ' ' + #133 + ' PERL.EXE (version ' + S + ') : voir la documentation de Zero Perl.')
          Else Say('Aucune documentation pour ' + Args[K] + ' (module non install' + #130 + ').');
          Continue;
        End;
        If Path = '' Then
        Begin
          If ModInstalled(Args[K], S, Where) And (Goal = 'install') Then
          Begin
            Say(Args[K] + ' is up to date (' + S + ').');
            Continue;
          End;
          Say('Warning: Cannot install ' + Args[K] + ', don''t know what it is.');
          Say('Try the command');
          Say('');
          Say('    i /' + Args[K] + '/');
          Say('');
          Say('to find objects with matching identifiers.');
          Inc(NotFound);
          Continue;
        End;
        If (Goal = 'install') And Not OptForce And ModInstalled(Args[K], S, Where) Then
        Begin
          If (Where = '(PERL.EXE)') Then
          Begin
            Say(Args[K] + ' is up to date (' + S + ', int' + #130 + 'gr' + #130 + ' ' + #133 + ' PERL.EXE).');
            Continue;
          End;
          If VCmp(S, IV) >= 0 Then
          Begin
            Say(Args[K] + ' is up to date (' + S + ').');
            Continue;
          End;
        End;
        If Not OptDryRun Then Say('Running ' + Goal + ' for module ''' + Args[K] + '''');
      End;
    End;
    If OptDryRun Then
    Begin
      If (Kind = 0) And ModInstalled(Args[K], S, Where) Then
        Say('(essai) ' + Goal + ' ' + Args[K] + ' : ' + S + ' -> ' + IV + ' (' + ShortPath(Path) + ')')
      Else Say('(essai) ' + Goal + ' ' + Args[K] + ' -> ' + ShortPath(Path) + ' (rien n''est t' + #130 + 'l' + #130 + 'charg' + #130 + ')');
      Continue;
    End;
    If Goal = 'download' Then
    Begin
      { -g : l'archive dans le repertoire courant }
      If DistFetch(Path, S) Then
      Begin
        F := BaseName(Path);
        If FileWrite(F, S) Then Say('Checksum for ' + F + ' ok' + #10 + F)
        Else Warn('Impossible d''' + #130 + 'crire ' + F);
      End
      Else Fail(Path, 'Impossible de t' + #130 + 'l' + #130 + 'charger ' + ShortPath(Path));
      Continue;
    End;
    If Goal = 'unpack' Then
    Begin
      { -G : deballe dans le repertoire courant }
      If DistFetch(Path, S) And DistUnpack(Path, S, GetCwd, Dir) Then Say(Dir)
      Else Fail(Path, '');
      Continue;
    End;
    If (Goal = 'look') Or (Goal = 'readme') Or (Goal = 'changes') Then
    Begin
      If Not DistDo(Path, 'get') Then Continue;
      Dir := DsDir[DsIndex(Path)];
      If Goal = 'look' Then
      Begin
        Say('Working directory is ' + Dir);
        Say('(sous-shell ' + CfgGet('shell') + ' : EXIT pour revenir ' + #133 + ' cpan)');
        RunShell(CfgGet('shell'), '', Dir);
        Continue;
      End;
      Found := False;
      If ListDir(Dir, Names, Kinds) Then
        For J := 0 To High(Names) Do
        Begin
          F := UpperS(Names[J]);
          If ((Goal = 'readme') And StartsWith(F, 'README')) Or
             ((Goal = 'changes') And (StartsWith(F, 'CHANGE') Or (F = 'HISTORY') Or (F = 'NEWS'))) Then
            If FileRead(PathJoin(Dir, Names[J]), S) And Not Found Then
            Begin
              Say('Displaying file');
              Say('  ' + PathJoin(Dir, Names[J]));
              Say('with pager "' + CfgGet('pager') + '"');
              OutRaw(1, ReplaceAll(S, #13, ''));
              Found := True;
            End;
        End;
      If Not Found Then Say('Aucun fichier ' + IfThenS(Goal = 'readme', 'README', 'Changes') + ' dans ' + ShortPath(Path));
      Continue;
    End;
    DistDo(Path, Goal);
  End;
End;

{ -u / upgrade : met a jour les modules en retard (hors PERL.EXE) }
Procedure CmdUpgrade(Const Args : TStrArr);
Var M, IV, CV, P, L : TStrArr; K : LongInt; W, S : AnsiString;
Begin
  OutOfDate(Args, M, IV, CV, P, False);
  SetLength(L, 0);
  For K := 0 To High(M) Do
  Begin
    If ModInstalled(M[K], S, W) And (W = '(PERL.EXE)') Then Continue;
    If Not InList(L, M[K]) Then AddStr(L, M[K]);
  End;
  If Length(L) = 0 Then
  Begin
    Say('All modules are up to date for ' + IfThenS(Length(Args) = 0, 'all installed modules', JoinStr(Args, ' ')));
    Exit;
  End;
  Say('Modules ' + #133 + ' mettre ' + #133 + ' jour : ' + JoinStr(L, ' '));
  DoModules('install', L);
End;

{ ---- o conf ---- }

Procedure ShowCfgKey(Const K : AnsiString);
Var L : TStrArr; J, I : LongInt;
Begin
  I := CfgIndex(K);
  If I < 0 Then
  Begin
    Say('    ' + PadR(K, 26) + ' (inconnu)');
    Exit;
  End;
  If CfgIsList[I] Then
  Begin
    L := CfgList(K);
    Say('    ' + K);
    For J := 0 To High(L) Do Say('        ' + PadR('[' + IStr(J) + ']', 6) + L[J]);
  End
  Else Say('    ' + PadR(K, 26) + ' [' + CfgVals[I] + ']');
End;

Procedure CmdOConf(Const W : TStrArr);
Var K : LongInt; Key, Sub : AnsiString; Keys, L : TStrArr;
Begin
  { W[0] = 'o', W[1] = 'conf' }
  If (Length(W) < 2) Or (LowerS(W[1]) <> 'conf') Then
  Begin
    If (Length(W) >= 2) And (LowerS(W[1]) = 'debug') Then Say('Zero CPAN : pas de traces de d' + #130 + 'bogage.')
    Else Say('Usage : o conf [ cl' + #130 + ' [valeur...] | commit | init [cl' + #130 + '] | defaults | help ]');
    Exit;
  End;
  If Length(W) = 2 Then
  Begin
    Say('$CPAN::Config options from ' + IfThenS(CfgFile = '', '(valeurs par d' + #130 + 'faut)', CfgFile) + ':');
    Say('    commit             [Commit changes to disk]');
    Say('    defaults           [Reload defaults from disk]');
    Say('    help               [Short help about ''o conf'' usage]');
    Say('    init               [Interactive setting of all options]');
    Say('');
    Keys := Copy(CfgKeys, 0, Length(CfgKeys));
    SortStrs(Keys);
    For K := 0 To High(Keys) Do ShowCfgKey(Keys[K]);
    Exit;
  End;
  Key := W[2];
  If Key = 'commit' Then
  Begin
    If CfgCommit Then Say('commit: wrote ''' + CfgFile + '''')
    Else Warn('Impossible d''' + #130 + 'crire ' + CfgDefaultFile);
    Exit;
  End;
  If Key = 'help' Then
  Begin
    Say('Known options:');
    Say('  commit    commit session changes to disk');
    Say('  defaults  reload default config values from disk');
    Say('  help      this help');
    Say('  init      enter a dialog to set all or a set of parameters');
    Say('');
    Say('Edit key values as in the following (the "o" is a literal letter o):');
    Say('  o conf build_cache 15');
    Say('  o conf build_dir "/foo/bar"');
    Say('  o conf urllist shift');
    Say('  o conf urllist unshift ftp://ftp.foo.bar/');
    Say('  o conf inhibit_startup_message 1');
    Exit;
  End;
  If (Key = 'defaults') Then
  Begin
    CfgInit('');
    Say('Valeurs relues (' + IfThenS(CfgFile = '', 'd' + #130 + 'faut', CfgFile) + ').');
    Exit;
  End;
  If Key = 'init' Then
  Begin
    If Length(W) = 3 Then
    Begin
      CfgDefaults;
      CfgDirty := True;
      Say('Configuration remise aux valeurs par d' + #130 + 'faut de Zero CPAN (o conf commit pour l''enregistrer).');
    End
    Else
    Begin
      L := Copy(CfgKeys, 0, Length(CfgKeys));
      Keys := Copy(CfgVals, 0, Length(CfgVals));
      CfgDefaults;
      For K := 3 To High(W) Do
      Begin
        Sub := CfgGet(W[K]);
        ShowCfgKey(W[K]);
        Sub := '';
      End;
      { on remet les autres valeurs }
      For K := 0 To High(L) Do
        If Not InList(Copy(W, 3, Length(W)), L[K]) Then CfgSetRaw(L[K], Keys[K], CfgIsList[CfgIndex(L[K])]);
      CfgDirty := True;
    End;
    Exit;
  End;
  If Length(W) = 3 Then
  Begin
    ShowCfgKey(Key);
    Exit;
  End;
  K := CfgIndex(Key);
  If (K >= 0) And CfgIsList[K] Then
  Begin
    L := CfgList(Key);
    Sub := LowerS(W[3]);
    If Sub = 'push' Then For K := 4 To High(W) Do AddStr(L, W[K])
    Else If Sub = 'unshift' Then
    Begin
      Keys := Copy(W, 4, Length(W) - 4);
      For K := 0 To High(L) Do AddStr(Keys, L[K]);
      L := Keys;
    End
    Else If Sub = 'pop' Then
    Begin
      If Length(L) > 0 Then SetLength(L, Length(L) - 1);
    End
    Else If Sub = 'shift' Then
    Begin
      If Length(L) > 0 Then L := Copy(L, 1, Length(L) - 1);
    End
    Else L := Copy(W, 3, Length(W) - 3);
    CfgSetList(Key, L);
  End
  Else CfgSet(Key, JoinStr(Copy(W, 3, Length(W) - 3), ' '));
  CfgDirty := True;
  ShowCfgKey(Key);
  If CfgBool('auto_commit') Then CfgCommit
  Else Say('Please use ''o conf commit'' to make the config permanent!');
End;

{ ---- aide ---- }

Procedure ShellHelp;
Begin
  Say('');
  Say('Display Information                                                (ver ' + CPAN_PM_VERSION + ')');
  Say(' command  argument          description');
  Say(' a,b,d,m  WORD or /REGEXP/  about authors, bundles, distributions, modules');
  Say(' i        WORD or /REGEXP/  about any of the above');
  Say(' ls       AUTHOR or GLOB    about files in the author''s directory');
  Say('    (with WORD being a module, bundle or author name or a distribution');
  Say('    name of the form AUTHOR/DISTRIBUTION)');
  Say('');
  Say('Download, Test, Make, Install...');
  Say(' get      download                     clean    make clean');
  Say(' make     make (implies get)           look     open subshell in dist directory');
  Say(' test     make test (implies make)     readme   display these README files');
  Say(' install  make install (implies test)  perldoc  display POD documentation');
  Say('');
  Say('Upgrade installed modules');
  Say(' r        WORDs or /REGEXP/ or NONE    report updates for some/matching/all');
  Say(' upgrade  WORDs or /REGEXP/ or NONE    upgrade some/matching/all modules');
  Say('');
  Say('Pragmas');
  Say(' force  CMD    try hard to do command  fforce CMD    try harder');
  Say(' notest CMD    skip testing');
  Say('');
  Say('Other');
  Say(' h,?           display this menu       ! perl-code   eval a perl command');
  Say(' o conf [opt]  set and query options   q             quit the cpan shell');
  Say(' reload cpan   load CPAN.pm again      reload index  load newer indices');
  Say(' autobundle    Snapshot                recent        latest CPAN uploads');
  Say(' u /REGEXP/    not installed modules   failed        failed distributions');
  Say('');
  Say('Zero CPAN : modules en Perl pur seulement (pas de make ni de compilateur C).');
End;

Procedure CmdHelp;
Begin
  Say('Zero CPAN ' + ZCPAN_VERSION + ' - clone de cpan(1) ' + CPAN_SCRIPT_VERSION + ' pour Zero Perl ' + PERL_VERSION + ' (OS2-Zero)');
  Say('');
  Say('Usage : CPAN [-a | -A | -c | -C | -D | -f | -F | -g | -G | -i | -I | -l | -L');
  Say('              | -m | -n | -O | -t | -T | -u | -x | -X] [-j Config.pm] [-J]');
  Say('              [-M miroir1,miroir2...] [-p | -P | -r | -s | -v | -V | -w] module...');
  Say('');
  Say('Sans argument : shell interactif cpan> (comme -s). "install" en premier');
  Say('argument est ignor' + #130 + ' : CPAN install X = CPAN X.');
  Say('');
  Say('  -a          autobundle : instantan' + #130 + ' des modules install' + #130 + 's (Bundle::Snapshot)');
  Say('  -A module   auteur (mainteneur) de chaque module');
  Say('  -c module   make clean dans le r' + #130 + 'pertoire de la distribution');
  Say('  -C module   affiche le fichier Changes de la distribution');
  Say('  -D module   d' + #130 + 'tails : version install' + #130 + 'e, version du CPAN, auteur');
  Say('  -f          force : installe malgr' + #130 + ' les tests en ' + #130 + 'chec');
  Say('  -F          pas de verrou (accept' + #130 + ' : Zero CPAN n''en pose pas)');
  Say('  -g module   t' + #130 + 'l' + #130 + 'charge l''archive dans le r' + #130 + 'pertoire courant');
  Say('  -G module   t' + #130 + 'l' + #130 + 'charge et d' + #130 + 'balle dans le r' + #130 + 'pertoire courant');
  Say('  -h          cette aide');
  Say('  -i module   installe (action par d' + #130 + 'faut)');
  Say('  -I          local::lib : installe dans PERL_LOCAL_LIB_ROOT (C:\PERL5)');
  Say('  -j fichier  lit ce fichier de configuration (MyConfig.pm)');
  Say('  -J          affiche la configuration');
  Say('  -l          liste les modules install' + #130 + 's et leur version');
  Say('  -L auteur   liste les modules d''un ou plusieurs auteurs');
  Say('  -m module   make (construit sans tester ni installer)');
  Say('  -M miroirs  utilise ces miroirs (s' + #130 + 'par' + #130 + 's par des virgules)');
  Say('  -n          essai : montre ce qui serait fait, sans rien installer');
  Say('  -O          modules install' + #130 + 's en retard sur le CPAN');
  Say('  -p          mesure la r' + #130 + 'ponse des miroirs');
  Say('  -P          choisit les miroirs les plus rapides et les enregistre');
  Say('  -r          recompile les modules binaires (rien ' + #133 + ' faire sous Zero Perl)');
  Say('  -s          shell interactif cpan>');
  Say('  -t module   make test');
  Say('  -T          notest : installe sans lancer les tests');
  Say('  -u          met ' + #133 + ' jour tous les modules install' + #130 + 's');
  Say('  -v          version de cpan et de CPAN.pm');
  Say('  -V          version et d' + #130 + 'tails de la configuration');
  Say('  -w          v' + #130 + 'rifie les r' + #130 + 'pertoires et la configuration');
  Say('  -x module   cherche les noms de modules proches');
  Say('  -X          affiche tous les noms de modules du CPAN');
  Say('');
  Say('Miroir par d' + #130 + 'faut : https://www.cpan.org/ ; "zero:" d' + #130 + 'signe le d' + #130 + 'p' + #147 + 't int' + #130 + 'gr' + #130 + ' de');
  Say('Zero CPAN (Zero::Hello, Zero::Text, Zero::Table, Zero::Roman, Zero::Ini).');
  Say('Modules install' + #130 + 's dans ' + SiteLib + '.');
End;

Procedure CmdVersion(Detail : Boolean);
Var U : TStrArr; K : LongInt;
Begin
  Say(BaseName(GetExePath) + ' script version ' + CPAN_SCRIPT_VERSION);
  Say('CPAN.pm version ' + CPAN_PM_VERSION + ' (Zero CPAN ' + ZCPAN_VERSION + ')');
  If Not Detail Then Exit;
  Say('');
  Say('Perl         : ' + PerlExe + ' (Zero Perl ' + PERL_VERSION + ')');
  Say('Config       : ' + IfThenS(CfgFile = '', '(aucun MyConfig.pm : valeurs par d' + #130 + 'faut)', CfgFile));
  Say('cpan_home    : ' + CfgGet('cpan_home'));
  Say('build_dir    : ' + CfgGet('build_dir'));
  Say('sources      : ' + CfgGet('keep_source_where'));
  Say('Installation : ' + SiteLib);
  Say('Scripts      : ' + SiteBin);
  U := CfgList('urllist');
  For K := 0 To High(U) Do
    If K = 0 Then Say('urllist      : ' + U[K]) Else Say('               ' + U[K]);
  Say('HTTP         : ' + IfThenS(IS_OS2, 'TCPIP32.DLL et TLS32.DLL (HTTPS)', 'curl'));
  Say('Archives     : gzip (inflate) et tar int' + #130 + 'gr' + #130 + 's ; pas de make, pas de compilateur C');
  Say('Modules XS   : refus' + #130 + 's (Zero Perl ne charge pas de code binaire)');
End;

Procedure CmdRecent;
Var Data, From : AnsiString; K, N : LongInt; P, T : AnsiString;
Begin
  If IxOffline Or OnlyOffline Or Not MirrorFetch('RECENT-1d.json', Data, From) Then
  Begin
    Warn('Liste des derniers envois indisponible (RECENT-1d.json).');
    Exit;
  End;
  SetLength(MetaKeys, 0);
  SetLength(MetaVals, 0);
  ParseMetaJson(Data);
  N := 0;
  For K := 0 To High(MetaKeys) Do
    If StartsWith(MetaKeys[K], 'recent/') And EndsWith(MetaKeys[K], '/path') Then
    Begin
      P := MetaVals[K];
      T := MetaGet(Copy(MetaKeys[K], 1, Length(MetaKeys[K]) - 5) + '/type');
      If (T = 'new') And (EndsWith(P, '.tar.gz') Or EndsWith(P, '.tgz')) And StartsWith(P, 'id/') Then
      Begin
        Say(PathDist(Copy(P, 4, Length(P))) + '    ' + ShortPath(Copy(P, 4, Length(P))));
        Inc(N);
        If N >= 40 Then Break;
      End;
    End;
  If N = 0 Then Say('Aucun envoi r' + #130 + 'cent trouv' + #130 + '.');
End;

{ ! code : execute du Perl }
Procedure CmdBang(Const Code : AnsiString);
Var A : TStrArr;
Begin
  SetLength(A, 2);
  A[0] := '-e';
  A[1] := Code;
  RunProg(PerlExe, A, '', '');
End;

{ ---- le shell ---- }

{ decoupe une ligne en mots (guillemets "..." et '...') }
Function ShellWords(Const S : AnsiString) : TStrArr;
Var K : LongInt; Cur : AnsiString; Q : Char; Have : Boolean;
Begin
  SetLength(Result, 0);
  Cur := '';
  Q := #0;
  Have := False;
  For K := 1 To Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      If S[K] = Q Then Q := #0 Else Cur := Cur + S[K];
      Continue;
    End;
    If S[K] In ['"', ''''] Then
    Begin
      Q := S[K];
      Have := True;
    End
    Else If S[K] In [' ', #9] Then
    Begin
      If Have Or (Cur <> '') Then AddStr(Result, Cur);
      Cur := '';
      Have := False;
    End
    Else Cur := Cur + S[K];
  End;
  If Have Or (Cur <> '') Then AddStr(Result, Cur);
End;

Procedure ShellCommand(Const Line : AnsiString; Var Quit : Boolean);
Var W, Rest : TStrArr; C : AnsiString; SaveF, SaveT : Boolean;
Begin
  If TrimS(Line) = '' Then Exit;
  If TrimS(Line)[1] = '!' Then
  Begin
    CmdBang(Copy(TrimS(Line), 2, Length(Line)));
    Exit;
  End;
  W := ShellWords(TrimS(Line));
  If Length(W) = 0 Then Exit;
  C := LowerS(W[0]);
  Rest := Copy(W, 1, Length(W) - 1);
  SaveF := OptForce;
  SaveT := OptNotest;
  While ((C = 'force') Or (C = 'fforce') Or (C = 'notest')) And (Length(Rest) > 0) Do
  Begin
    If C = 'notest' Then OptNotest := True Else OptForce := True;
    C := LowerS(Rest[0]);
    Rest := Copy(Rest, 1, Length(Rest) - 1);
    { une distribution deja en echec peut etre reprise par force }
    If OptForce Then
    Begin
      SetLength(DsPath, 0); SetLength(DsDir, 0); SetLength(DsName, 0);
      SetLength(DsState, 0); SetLength(DsTestFail, 0); SetLength(DsBusy, 0);
    End;
  End;
  If (C = 'q') Or (C = 'quit') Or (C = 'exit') Or (C = 'bye') Then Quit := True
  Else If (C = 'h') Or (C = '?') Or (C = 'help') Then ShellHelp
  Else If C = 'o' Then CmdOConf(W)
  Else If C = 'm' Then CmdModules(Rest, False)
  Else If C = 'b' Then CmdModules(Rest, True)
  Else If C = 'a' Then CmdAuthors(Rest)
  Else If C = 'd' Then CmdDists(Rest)
  Else If C = 'i' Then CmdInfo(Rest)
  Else If C = 'ls' Then CmdLs(Rest)
  Else If C = 'r' Then CmdReinstall(Rest)
  Else If C = 'u' Then CmdUninstalled(Rest)
  Else If C = 'upgrade' Then CmdUpgrade(Rest)
  Else If (C = 'install') Or (C = 'make') Or (C = 'test') Or (C = 'get') Or (C = 'clean') Or
          (C = 'look') Or (C = 'readme') Or (C = 'perldoc') Then
  Begin
    If Length(Rest) = 0 Then Say('Usage : ' + C + ' MODULE...')
    Else DoModules(C, Rest);
  End
  Else If C = 'autobundle' Then CmdAutobundle
  Else If C = 'reload' Then
  Begin
    If (Length(Rest) > 0) And (LowerS(Rest[0]) = 'index') Then
    Begin
      IndexForget;
      IndexLoad(True);
      Say('Index recharg' + #130 + ' : ' + IxSource);
    End
    Else Say('Zero CPAN est int' + #130 + 'gr' + #130 + ' : rien ' + #133 + ' recharger (reload index pour l''index).');
  End
  Else If C = 'recent' Then CmdRecent
  Else If C = 'mkmyconfig' Then
  Begin
    If CfgCommit Then Say('Wrote ' + CfgFile);
  End
  Else If C = 'failed' Then
  Begin
    If Length(FailList) = 0 Then Say('Failed during this command: (none)')
    Else Say('Failed during this session:' + #10 + '  ' + JoinStr(FailList, #10 + '  '));
  End
  Else If (C = 'is_tested') Or (C = 'install_tested') Then
  Begin
    If C = 'is_tested' Then CmdList Else Say('install_tested : rien ' + #133 + ' installer.');
  End
  Else If C = 'recompile' Then Say('Rien ' + #133 + ' recompiler : Zero Perl ne charge pas de modules binaires (XS).')
  Else If (C = 'report') Or (C = 'smoke') Or (C = 'cvs_import') Or (C = 'scripts') Then
    Say(C + ' : non pris en charge par Zero CPAN.')
  Else Say('Unknown shell command ''' + W[0] + '''. Type ? for help.');
  OptForce := SaveF;
  OptNotest := SaveT;
End;

Procedure RunShellLoop;
Var Line, Hist : AnsiString; N : LongInt; Quit : Boolean;
Begin
  If Not CfgBool('inhibit_startup_message') Then
  Begin
    Say('');
    Say('cpan shell -- CPAN exploration and modules installation (v' + CPAN_PM_VERSION + ')');
    Say('Zero CPAN ' + ZCPAN_VERSION + ' pour Zero Perl ' + PERL_VERSION + ' (OS2-Zero) - modules en Perl pur');
    Say('Enter ''h'' for help.');
    Say('');
  End;
  N := 1;
  Quit := False;
  Hist := CfgGet('histfile');
  Repeat
    If CfgBool('commandnumber_in_prompt') Then SayN('cpan[' + IStr(N) + ']> ') Else SayN('cpan> ');
    If Not ReadStdLine(Line) Then
    Begin
      Say('');
      Break;
    End;
    Line := TrimS(ReplaceAll(Line, #13, ''));
    If Line = '' Then Continue;
    ShellCommand(Line, Quit);
    Inc(N);
  Until Quit;
  Say('Lockfile removed.');
  If CfgDirty Then Say('(modifications de la configuration non enregistr' + #130 + 'es : o conf commit)');
  Hist := '';
End;

{ ---- programme principal ---- }

Var
  Args, Mods : TStrArr;
  OptStr : AnsiString;
  K, J : LongInt;
  A, CfgArg, MirArg : AnsiString;
  OptA, OptAA, OptC, OptCC, OptD, OptG, OptGG, OptI, OptII, OptJJ, OptL, OptLL, OptM, OptO, OptP, OptPP,
  OptR, OptS, OptT, OptU, OptV, OptVV, OptW, OptX, OptXX, OptH : Boolean;
  Mir : TStrArr;

Begin
  InitPlatform;
  Args := ProgramArgs;
  Quiet := False;
  Verbose := GetEnvVar('ZCPAN_VERBOSE') <> '';
  OptStr := '';
  CfgArg := '';
  MirArg := '';
  SetLength(Mods, 0);
  { App::Cpan : "install" en tete, suivi d'autres arguments, est retire }
  If (Length(Args) > 1) And (Args[0] = 'install') Then Args := Copy(Args, 1, Length(Args) - 1);
  K := 0;
  While K <= High(Args) Do
  Begin
    A := Args[K];
    If (Length(A) >= 2) And (A[1] = '-') And (A <> '--') And (Length(Mods) = 0) Then
    Begin
      For J := 2 To Length(A) Do
      Begin
        If A[J] = 'j' Then
        Begin
          If J < Length(A) Then CfgArg := Copy(A, J + 1, Length(A))
          Else If K < High(Args) Then
          Begin
            Inc(K);
            CfgArg := Args[K];
          End;
          Break;
        End;
        If A[J] = 'M' Then
        Begin
          If J < Length(A) Then MirArg := Copy(A, J + 1, Length(A))
          Else If K < High(Args) Then
          Begin
            Inc(K);
            MirArg := Args[K];
          End;
          Break;
        End;
        If Pos(A[J], 'aAcCDfFgGhiIJlLmnOpPrstTuvVwxX?') = 0 Then
        Begin
          Warn('Option inconnue : -' + A[J] + ' (CPAN -h pour l''aide)');
          Halt(2);
        End;
        OptStr := OptStr + A[J];
      End;
    End
    Else If A = '--' Then
    Begin
      For J := K + 1 To High(Args) Do AddStr(Mods, Args[J]);
      Break;
    End
    Else AddStr(Mods, A);
    Inc(K);
  End;
  If (Length(Mods) > 1) And (Mods[0] = 'install') Then Mods := Copy(Mods, 1, Length(Mods) - 1);
  OptA := Pos('a', OptStr) > 0;  OptAA := Pos('A', OptStr) > 0;
  OptC := Pos('c', OptStr) > 0;  OptCC := Pos('C', OptStr) > 0;
  OptD := Pos('D', OptStr) > 0;  OptForce := Pos('f', OptStr) > 0;
  OptG := Pos('g', OptStr) > 0;  OptGG := Pos('G', OptStr) > 0;
  OptH := (Pos('h', OptStr) > 0) Or (Pos('?', OptStr) > 0);
  OptI := Pos('i', OptStr) > 0;  OptII := Pos('I', OptStr) > 0;
  OptJJ := Pos('J', OptStr) > 0; OptL := Pos('l', OptStr) > 0;
  OptLL := Pos('L', OptStr) > 0; OptM := Pos('m', OptStr) > 0;
  OptDryRun := Pos('n', OptStr) > 0;
  OptO := Pos('O', OptStr) > 0;  OptP := Pos('p', OptStr) > 0;
  OptPP := Pos('P', OptStr) > 0; OptR := Pos('r', OptStr) > 0;
  OptS := Pos('s', OptStr) > 0;  OptT := Pos('t', OptStr) > 0;
  OptNotest := Pos('T', OptStr) > 0;
  OptU := Pos('u', OptStr) > 0;  OptV := Pos('v', OptStr) > 0;
  OptVV := Pos('V', OptStr) > 0; OptW := Pos('w', OptStr) > 0;
  OptX := Pos('x', OptStr) > 0;  OptXX := Pos('X', OptStr) > 0;

  If OptH Then
  Begin
    CmdHelp;
    Halt(0);
  End;
  CfgInit(CfgArg);
  If MirArg <> '' Then
  Begin
    Mir := SplitStr(MirArg, ',');
    CfgSetList('urllist', Mir);
  End;
  If OptII Then
  Begin
    LocalLib := GetEnvVar('PERL_LOCAL_LIB_ROOT');
    If LocalLib = '' Then LocalLib := IfThenS(IS_OS2, 'C:\PERL5', GetEnvVar('HOME') + '/perl5');
    Say('local::lib : installation dans ' + LocalLib);
    Say('  SET PERL5LIB=' + SiteLib);
  End;
  If OptV Or OptVV Then
  Begin
    CmdVersion(OptVV);
    Halt(0);
  End;
  If OptJJ Then
  Begin
    OutRaw(1, CfgText);
    Halt(0);
  End;
  If OptW Then CmdWarnings;
  If OptP Then
  Begin
    CmdPing;
    Halt(0);
  End;
  If OptPP Then
  Begin
    CmdBestMirrors;
    Halt(0);
  End;
  If OptR Then
  Begin
    Say('Rien ' + #133 + ' recompiler : Zero Perl ne charge pas de modules binaires (XS).');
    Halt(0);
  End;
  If OptA Then CmdAutobundle
  Else If OptAA Then CmdMaintainer(Mods)
  Else If OptCC Then DoModules('changes', Mods)
  Else If OptC Then DoModules('clean', Mods)
  Else If OptD Then CmdDetails(Mods)
  Else If OptG Then DoModules('download', Mods)
  Else If OptGG Then DoModules('unpack', Mods)
  Else If OptL Then CmdList
  Else If OptLL Then CmdByAuthor(Mods)
  Else If OptM Then DoModules('make', Mods)
  Else If OptO Then CmdOutOfDate
  Else If OptT Then DoModules('test', Mods)
  Else If OptU Then CmdUpgrade(Mods)
  Else If OptX Then CmdFuzzy(Mods)
  Else If OptXX Then IndexScan(IX_DUMP)
  Else If OptS Or ((Length(Mods) = 0) And Not OptW And Not OptI And Not OptForce And Not OptNotest And Not OptDryRun And Not OptII) Then
    RunShellLoop
  Else If Length(Mods) > 0 Then DoModules('install', Mods)
  Else If Not OptW Then
  Begin
    Warn('Aucun module indiqu' + #130 + '.');
    Halt(2);
  End;
  If (FailCount > 0) Or (NotFound > 0) Then Halt(1);
  Halt(0);
End.
