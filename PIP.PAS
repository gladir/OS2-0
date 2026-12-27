{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2)
  @description: PIP - clone de la commande pip (Pip Installs Packages,
  installateur de paquets de Python) pour OS2-Zero.
}

{ PIP.EXE est la commande pip d'OS2-Zero : elle installe dans le
  site-packages lu par PYTHON3.EXE des paquets Python distribues en wheels
  (.whl), avec leurs dependances, depuis PyPI (https://pypi.org) ou depuis
  l'index local du CD (C:\PIPPKG), les met a jour, les desinstalle, les
  liste et les decrit. Les commandes, les options et les sorties machine
  (pip list, freeze, show, inspect, --format=json) sont celles de pip
  24.3.1, la derniere version de pip qui accepte Python 3.8 (PYTHON3.EXE
  est un Python 3.8.20) ; les messages sont traduits en francais.

  Commandes
  ---------
    pip --version | -V | --help | /? | help [commande]
    pip install [options] <exigence>...  | -r fichier | fichier.whl | url
      exigences PEP 508 : nom, nom==1.0, "nom>=1,<2", nom[extra],
      nom ; marqueur, nom @ url ; options -r, -c, -U, --upgrade-strategy,
      --no-deps, --force-reinstall, -I, -t/--target, --user, --prefix,
      --root, -i/--index-url, --extra-index-url, --no-index,
      -f/--find-links, --pre, --dry-run, --report, --require-hashes,
      --hash dans les fichiers d'exigences, --python-version, -q, -v
    pip uninstall [-y] <paquet>... | -r fichier
    pip list [--outdated] [--uptodate] [--not-required] [--format=columns|freeze|json]
    pip freeze [--all] [--exclude]
    pip show [-f] [-v] <paquet>...
    pip check
    pip download [-d dir] ...       pip wheel [-w dir] ...
    pip search <requete>            (erreur de pip moderne : PyPI a retire
                                     XML-RPC ; puis recherche dans C:\PIPPKG)
    pip index versions <paquet>
    pip cache dir|info|list|remove|purge
    pip config list|get|set|unset|edit|debug   (pip.ini)
    pip hash <fichier>              pip inspect          pip debug
    pip /TEST                       essais automatiques (sortie standard,
                                     donc COM1 sous la console serie)

  Emplacements (OS2-Zero)
  -----------------------
    prefixe        CONDA_PREFIX (environnement conda actif), sinon
                   PYTHONHOME, sinon D:\PYTHON38 sur le CD en direct (le
                   disque D: en memoire, seul disque inscriptible), sinon
                   C:\PYTHON38 sur un disque dur installe
    site-packages  <prefixe>\Lib\site-packages : PYTHON3.EXE l'ajoute a
                   sys.path quand il existe (comme Python sous Windows)
    scripts        <prefixe>\Scripts : nom.CMD + nom-script.py par point
                   d'entree console_scripts / gui_scripts
    --user         %APPDATA%\Python\Python38\site-packages (APPDATA, sinon
                   C:\APPDATA ou D:\APPDATA)
    pip.ini        C:\PIP\pip.ini (global), %APPDATA%\pip\pip.ini
                   (utilisateur), <prefixe>\pip.ini (site), PIP_CONFIG_FILE,
                   variables PIP_<OPTION> (PIP_INDEX_URL, PIP_NO_CACHE_DIR...)
    cache          %LOCALAPPDATA% (ou %APPDATA%)\pip\Cache\wheels
    index local    PIP_ZERO_DIR, sinon C:\PIPPKG : INDEX.JSN (format de
                   l'API simple JSON de PyPI, PEP 691) + les wheels sous des
                   noms 8.3 (champ "zero-fn"), copiees de PyPI octet pour
                   octet (empreinte sha256 verifiee a chaque lecture)
    Sous Linux (essais) : PIP_ZERO_PREFIX ou $HOME/zeropip, PIP_ZERO_DIR.

  Index
  -----
  Par defaut PIP.EXE interroge PyPI (API simple PEP 691 en JSON, sinon la
  page HTML PEP 503, METADATA par PEP 658 quand l'index la fournit,
  fichiers sur files.pythonhosted.org) en HTTPS par TLS32.DLL, avec les
  redirections et le transfert "chunked" (HttpDo, repris de CONDA.PAS).
  Si le reseau manque (erreur de transport, pas une erreur HTTP), un
  avertissement le dit et l'index local prend le relais. --zero-index :
  seulement l'index local ; --no-zero-index : jamais (pip.ini :
  zero-index-mode = only | never).

  Wheels
  ------
  Seules les wheels en Python pur s'installent (etiquettes py3, py30..py38,
  cp38, abi none, plateforme any) ; une wheel compilee est refusee par le
  message de pip ("... is not a supported wheel on this platform") ; une
  archive source (sdist) n'est pas construite (pas de compilateur C ni de
  setuptools) : message clair, utiliser une wheel. La wheel (ZIP, methodes
  stored et deflate, CRC-32 verifie) est lue en memoire ; les empreintes
  du RECORD d'origine sont verifiees ; les fichiers .data/ (purelib,
  platlib, scripts, data, headers) sont places selon leur schema ; le
  .dist-info recoit INSTALLER ("pip"), REQUESTED (paquets demandes),
  direct_url.json (fichier ou adresse) et un RECORD reecrit (sha256 en
  base64 urlsafe, tailles, lignes triees, fins de ligne CR LF : le meme
  octet pour octet que celui de pip). La desinstallation suit le RECORD.

  Resolution
  ----------
  Retour arriere en profondeur sur les candidats (versions triees, la
  version installee d'abord sauf -U), PEP 440 complet (==, !=, <=, >=, <,
  >, ~=, ===, ==1.*, epoques, post, dev, local, pre-versions seulement si
  --pre, si une specification en nomme une ou s'il n'y a rien d'autre),
  marqueurs PEP 508 (python_version 3.8, sys_platform win32, os_name nt,
  platform_system Windows, extra), Requires-Python, extras ; en cas
  d'echec, le message de conflit de pip (ResolutionImpossible).

  python -m pip
  -------------
  PIP.EXE pose dans le site-packages un petit paquet pip (pip\__main__.py)
  et pip-24.3.1.dist-info : "python -m pip ..." relance PIP.EXE avec les
  memes arguments (os.system), et pip list montre pip comme sous Windows.

  Origine : HTTP, JSON, SHA-256 et couche systeme repris de CONDA.PAS ;
  inflate, base64 et CRC-32 repris de NPM.PAS ; le reste est propre a PIP.
  Double cible : OS2PC (-COS2, DOSCALLS/TCPIP32/TLS32) et Free Pascal 3.2
  sous Linux (fpc -Mobjfpc PIP.PAS ; HTTP par curl) pour les essais.
}

Program PIP;

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-,Q-}
{$M 8388608}

{$IFNDEF OS2PC}
Uses BaseUnix, Unix, TermIO, Strings;
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Couche systeme (OS2-Zero : noyau Win32 ; Linux : BaseUnix)  }
{ ==================================================================== }

Const
  PIP_VERSION = '24.3.1';
  PY_VERSION = '3.8.20';
  ZERO_VERSION = '1.0';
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
  ProxyHttp, ProxyHttps : AnsiString;   { --proxy, pip.ini ou HTTP(S)_PROXY }
  SslVerify : Boolean;                  { --trusted-host : sans verification }
  UserAgent : AnsiString;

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
    KWriteFile(H, LongInt(@S[1]), Length(S), LongInt(@W), 0);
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
    Result := True;
    If C = #10 Then Break;
    If C <> #13 Then S := S + C
    Else If IS_OS2 Then Break;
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
    If KWriteFile(H, LongInt(@Data[Total + 1]), N - Total, LongInt(@W), 0) = 0 Then Break;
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
Function RunCmdLine(Const Cmd, Cwd, OutFile : AnsiString) : LongInt;
Var PInfo : Array[0..3] Of LongInt; SInfo : Array[0..16] Of LongInt;
    Code, H, Old : LongInt; Line : AnsiString;
Begin
  Result := -1;
  Line := Cmd;
  If Length(Line) > 255 Then Line := Copy(Line, 1, 255);
  FillChar(PInfo, SizeOf(PInfo), 0);
  FillChar(SInfo, SizeOf(SInfo), 0);
  SInfo[0] := 68;
  H := -1;
  If OutFile <> '' Then
  Begin
    H := KCreateFile(ZStr(OutFile), LongInt($40000000), 0, 0, 2, $80, 0);
    If H <> -1 Then KSetStdHandle(-11, H);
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
  If H <> -1 Then
  Begin
    KSetStdHandle(-11, 0);
    KCloseHandle(H);
  End;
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
  Result := RunCmdLine(Shell + ' /C ' + Cmd, Cwd, '');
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
  Result := RunCmdLine(Line, Cwd, OutFile);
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

Procedure InitPlatform;
Begin
  InitEnv;
  StdOutIsTTY := DetectTTY(1);
  StdErrIsTTY := DetectTTY(2);
  StdInIsTTY := DetectTTY(0);
  ExePath := GetExePath;
End;

{ ==================================================================== }
{ Partie 2 - Chaines, chemins, encodages                                }
{ ==================================================================== }

Function IStr(V : Int64) : AnsiString;
Begin
  Str(V, Result);
End;

{ entier decimal ; Ok : toute la chaine est un nombre }
Function ParseInt(Const S : AnsiString; Var V : Int64) : Boolean;
Var K : LongInt; Neg : Boolean;
Begin
  V := 0;
  Result := False;
  If S = '' Then Exit;
  K := 1;
  Neg := False;
  If S[1] = '-' Then
  Begin
    Neg := True;
    K := 2;
    If Length(S) = 1 Then Exit;
  End;
  While K <= Length(S) Do
  Begin
    If Not (S[K] In ['0'..'9']) Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
    Inc(K);
  End;
  If Neg Then V := -V;
  Result := True;
End;

Function StrToIntDef(Const S : AnsiString; D : Int64) : Int64;
Var V : Int64;
Begin
  If ParseInt(S, V) Then Result := V Else Result := D;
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

Function TrimS(Const S : AnsiString) : AnsiString;
Var A, B : LongInt;
Begin
  A := 1;
  B := Length(S);
  While (A <= B) And (S[A] In [' ', #9, #10, #13]) Do Inc(A);
  While (B >= A) And (S[B] In [' ', #9, #10, #13]) Do Dec(B);
  Result := Copy(S, A, B - A + 1);
End;

Function TrimRightS(Const S : AnsiString) : AnsiString;
Var B : LongInt;
Begin
  B := Length(S);
  While (B >= 1) And (S[B] In [' ', #9, #10, #13]) Do Dec(B);
  Result := Copy(S, 1, B);
End;

Function StartsWith(Const S, P : AnsiString) : Boolean;
Begin
  Result := (Length(S) >= Length(P)) And (Copy(S, 1, Length(P)) = P);
End;

Function EndsWith(Const S, P : AnsiString) : Boolean;
Begin
  Result := (Length(S) >= Length(P)) And (Copy(S, Length(S) - Length(P) + 1, Length(P)) = P);
End;

Function ReplaceAll(Const S, F, R : AnsiString) : AnsiString;
Var K, L : LongInt;
Begin
  Result := '';
  L := Length(F);
  If L = 0 Then
  Begin
    Result := S;
    Exit;
  End;
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = F[1]) And (Copy(S, K, L) = F) Then
    Begin
      Result := Result + R;
      K := K + L;
    End
    Else
    Begin
      Result := Result + S[K];
      Inc(K);
    End;
  End;
End;

Function ReplaceChar(Const S : AnsiString; A, B : Char) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  For K := 1 To Length(Result) Do If Result[K] = A Then Result[K] := B;
End;

Function SplitStr(Const S : AnsiString; Sep : Char) : TStrArr;
Var K, N, St : LongInt;
Begin
  SetLength(Result, 0);
  N := 0;
  St := 1;
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = Sep) Then
    Begin
      SetLength(Result, N + 1);
      Result[N] := Copy(S, St, K - St);
      Inc(N);
      St := K + 1;
    End;
End;

{ decoupe sur les blancs (mots non vides) }
Function SplitWords(Const S : AnsiString) : TStrArr;
Var K, N : LongInt; Cur : AnsiString;
Begin
  SetLength(Result, 0);
  N := 0;
  Cur := '';
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] In [' ', #9, #10, #13]) Then
    Begin
      If Cur <> '' Then
      Begin
        SetLength(Result, N + 1);
        Result[N] := Cur;
        Inc(N);
      End;
      Cur := '';
    End
    Else Cur := Cur + S[K];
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

Procedure AddStr(Var A : TStrArr; Const S : AnsiString);
Var N : LongInt;
Begin
  N := Length(A);
  SetLength(A, N + 1);
  A[N] := S;
End;

Function IndexStr(Const A : TStrArr; Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(A) Do
    If A[K] = S Then
    Begin
      Result := K;
      Exit;
    End;
End;

Procedure AddUnique(Var A : TStrArr; Const S : AnsiString);
Begin
  If IndexStr(A, S) < 0 Then AddStr(A, S);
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

Function RepStr(Const S : AnsiString; N : LongInt) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To N Do Result := Result + S;
End;

{ ---- comparaison "localeCompare('en')" (ICU, racine) ----
  Poids primaire : ponctuation et symboles, puis chiffres, puis lettres
  (sans tenir compte de la casse) ; a egalite, la minuscule passe avant la
  majuscule (niveau tertiaire). }


{ ---- chemins ---- }

Function IsSep(C : Char) : Boolean;
Begin
  Result := (C = '/') Or (C = '\');
End;

Function IsAbsPath(Const P : AnsiString) : Boolean;
Begin
  Result := (P <> '') And (IsSep(P[1]) Or ((Length(P) >= 2) And (P[2] = ':')));
End;

Function ToSlash(Const P : AnsiString) : AnsiString;
Begin
  Result := ReplaceChar(P, '\', '/');
End;

Function ToNative(Const P : AnsiString) : AnsiString;
Begin
{$IFDEF OS2PC}
  Result := ReplaceChar(P, '/', '\');
{$ELSE}
  Result := ReplaceChar(P, '\', '/');
{$ENDIF}
End;

{ normalise un chemin absolu ou relatif (. et .., separateurs) }
Function NormPath(Const P : AnsiString) : AnsiString;
Var Parts, Outp : TStrArr; K, N : LongInt; Prefix, S : AnsiString; Abs : Boolean;
Begin
  S := ToSlash(P);
  Prefix := '';
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    Prefix := Copy(S, 1, 2);
    Delete(S, 1, 2);
  End;
  Abs := (S <> '') And (S[1] = '/');
  Parts := SplitStr(S, '/');
  SetLength(Outp, 0);
  N := 0;
  For K := 0 To High(Parts) Do
  Begin
    If (Parts[K] = '') Or (Parts[K] = '.') Then Continue;
    If Parts[K] = '..' Then
    Begin
      If (N > 0) And (Outp[N - 1] <> '..') Then
      Begin
        Dec(N);
        SetLength(Outp, N);
      End
      Else If Not Abs Then
      Begin
        SetLength(Outp, N + 1);
        Outp[N] := '..';
        Inc(N);
      End;
      Continue;
    End;
    SetLength(Outp, N + 1);
    Outp[N] := Parts[K];
    Inc(N);
  End;
  Result := JoinStr(Outp, '/');
  If Abs Then Result := '/' + Result;
  Result := Prefix + Result;
  If Result = '' Then Result := '.';
  If (Prefix <> '') And Not Abs And (Result = Prefix) Then Result := Prefix + '.';
  Result := ToNative(Result);
End;

Function PathJoin(Const A, B : AnsiString) : AnsiString;
Begin
  If A = '' Then
  Begin
    Result := B;
    Exit;
  End;
  If B = '' Then
  Begin
    Result := A;
    Exit;
  End;
  If IsAbsPath(B) Then
  Begin
    Result := NormPath(B);
    Exit;
  End;
  If IsSep(A[Length(A)]) Then Result := NormPath(A + B)
  Else Result := NormPath(A + DIRSEP + B);
End;

Function PathResolve(Const Base, P : AnsiString) : AnsiString;
Begin
  If IsAbsPath(P) Then
  Begin
    {$IFDEF OS2PC}
    If (P <> '') And IsSep(P[1]) And (Length(Base) >= 2) And (Base[2] = ':') Then
    Begin
      Result := NormPath(Copy(Base, 1, 2) + P);
      Exit;
    End;
    {$ENDIF}
    Result := NormPath(P);
  End
  Else Result := PathJoin(Base, P);
End;

Function DirName(Const P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And IsSep(P[K]) Do Dec(K);
  While (K > 0) And Not IsSep(P[K]) Do Dec(K);
  If K = 0 Then
  Begin
    Result := '.';
    Exit;
  End;
  Result := Copy(P, 1, K - 1);
  If Result = '' Then Result := Copy(P, 1, 1);
  If (Length(Result) = 2) And (Result[2] = ':') Then Result := Result + DIRSEP;
End;

Function BaseName(Const P : AnsiString) : AnsiString;
Var K, E : LongInt;
Begin
  E := Length(P);
  While (E > 0) And IsSep(P[E]) Do Dec(E);
  K := E;
  While (K > 0) And Not IsSep(P[K]) Do Dec(K);
  Result := Copy(P, K + 1, E - K);
End;

{ chemin relatif de From vers Too (separateur /, comme dans le verrou) }
Function RelPath(Const From, Too : AnsiString) : AnsiString;
Var A, B : TStrArr; K, I : LongInt; Fa, Ta : AnsiString;
Begin
  Fa := ToSlash(NormPath(From));
  Ta := ToSlash(NormPath(Too));
  If IS_OS2 Then
  Begin
    If LowerS(Fa) = LowerS(Ta) Then
    Begin
      Result := '';
      Exit;
    End;
  End
  Else If Fa = Ta Then
  Begin
    Result := '';
    Exit;
  End;
  A := SplitStr(Fa, '/');
  B := SplitStr(Ta, '/');
  I := 0;
  While (I <= High(A)) And (I <= High(B)) And
    ((A[I] = B[I]) Or (IS_OS2 And (LowerS(A[I]) = LowerS(B[I])))) Do Inc(I);
  Result := '';
  For K := I To High(A) Do
    If A[K] <> '' Then
    Begin
      If Result <> '' Then Result := Result + '/';
      Result := Result + '..';
    End;
  For K := I To High(B) Do
    If B[K] <> '' Then
    Begin
      If Result <> '' Then Result := Result + '/';
      Result := Result + B[K];
    End;
End;

Function MakeDirs(Const Path : AnsiString) : Boolean;
Var Parent : AnsiString;
Begin
  Result := True;
  If (Path = '') Or DirExists(Path) Then Exit;
  Parent := DirName(Path);
  If (Parent <> Path) And (Parent <> '.') And (Parent <> '') Then MakeDirs(Parent);
  Result := MakeDir(Path) Or DirExists(Path);
End;

Function RemoveTree(Const Path : AnsiString) : Boolean;
Var Names : TStrArr; Kinds : TIntArr; K : LongInt;
Begin
  K := PathKind(Path);
  If K = 0 Then
  Begin
    Result := True;
    Exit;
  End;
  If K <> 2 Then
  Begin
    Result := RemoveFile(Path);
    Exit;
  End;
  If ListDir(Path, Names, Kinds) Then
    For K := 0 To High(Names) Do
      If Kinds[K] = 2 Then RemoveTree(Path + DIRSEP + Names[K])
      Else RemoveFile(Path + DIRSEP + Names[K]);
  Result := RemoveDir(Path);
End;

Function CopyFile(Const A, B : AnsiString) : Boolean;
Var D : AnsiString;
Begin
  Result := FileRead(A, D) And FileWrite(B, D);
End;

Function CopyTree(Const A, B : AnsiString) : Boolean;
Var Names : TStrArr; Kinds : TIntArr; K : LongInt;
Begin
  Result := True;
  If DirExists(A) Then
  Begin
    MakeDirs(B);
    If ListDir(A, Names, Kinds) Then
      For K := 0 To High(Names) Do
        If Not CopyTree(A + DIRSEP + Names[K], B + DIRSEP + Names[K]) Then Result := False;
  End
  Else Result := CopyFile(A, B);
End;

{ ---- hexadecimal, base64 ---- }

Const
  HexDig = '0123456789abcdef';
  B64Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

{ Note OS2PC : avant sa correction, OS2PC lisait le caractere I + 1 quand
  on indexait directement une constante chaine (HexDig[I]) ; la constante
  est recopiee dans une variable avant d'etre indexee (ici et dans
  Base64Enc), ce qui reste juste avec le compilateur corrige. }

Function HexStr(Const S : AnsiString) : AnsiString;
Var K : LongInt; Dg : AnsiString;
Begin
  Dg := HexDig;
  SetLength(Result, Length(S) * 2);
  For K := 1 To Length(S) Do
  Begin
    Result[K * 2 - 1] := Dg[(Ord(S[K]) Shr 4) + 1];
    Result[K * 2] := Dg[(Ord(S[K]) And 15) + 1];
  End;
End;

Function HexVal(C : Char) : LongInt;
Begin
  If C In ['0'..'9'] Then Result := Ord(C) - 48
  Else If C In ['a'..'f'] Then Result := Ord(C) - 87
  Else If C In ['A'..'F'] Then Result := Ord(C) - 55
  Else Result := -1;
End;

Function UnHex(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  SetLength(Result, Length(S) Div 2);
  For K := 1 To Length(S) Div 2 Do
    Result[K] := Chr(HexVal(S[K * 2 - 1]) * 16 + HexVal(S[K * 2]));
End;

Function UnicodeTo850(U : LongInt) : LongInt;
Const
  Hi : Array[128..255] Of Word = (
    $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
    $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,
    $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
    $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,$00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,
    $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,$255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,
    $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,$00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,
    $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,$00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,
    $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,$00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0);
Var K : LongInt;
Begin
  Result := Ord('?');
  If U < 128 Then
  Begin
    Result := U;
    Exit;
  End;
  For K := 128 To 255 Do
    If Hi[K] = U Then
    Begin
      Result := K;
      Exit;
    End;
  { quelques equivalents }
  Case U Of
    $2026 : Result := Ord('.');
    $2018, $2019 : Result := Ord('''');
    $201C, $201D : Result := Ord('"');
    $2013, $2014 : Result := Ord('-');
    $2713, $2714 : Result := Ord('+');
    $2716, $2717 : Result := Ord('x');
    $256D : Result := $DA;
    $256E : Result := $BF;
    $256F : Result := $D9;
    $2570 : Result := $C0;
  End;
End;

{ Json : le texte est du JSON (sortie --json) : un caractere converti en
  " ou \ (guillemets typographiques U+201C, U+201D...) est echappe, sinon
  il fermerait la chaine (demande 212 : description d'idna) }
Function Utf8ToConX(Const S : AnsiString; Json : Boolean) : AnsiString;
Var K, U, N, C : LongInt;
Begin
  Result := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then
    Begin
      Result := Result + S[K];
      Inc(K);
      Continue;
    End;
    If (C And $E0) = $C0 Then
    Begin
      U := C And $1F; N := 1;
    End
    Else If (C And $F0) = $E0 Then
    Begin
      U := C And $0F; N := 2;
    End
    Else If (C And $F8) = $F0 Then
    Begin
      U := C And $07; N := 3;
    End
    Else
    Begin
      { octet seul (deja en page de code 850 : messages de PIP) }
      If (C And $C0) = $80 Then Result := Result + S[K] Else Result := Result + '?';
      Inc(K);
      Continue;
    End;
    Inc(K);
    While (N > 0) And (K <= Length(S)) And ((Ord(S[K]) And $C0) = $80) Do
    Begin
      U := (U Shl 6) Or (Ord(S[K]) And $3F);
      Inc(K);
      Dec(N);
    End;
    C := UnicodeTo850(U);
    If Json And ((C = 34) Or (C = 92)) Then Result := Result + '\';
    Result := Result + Chr(C);
  End;
End;

Function Utf8ToCon(Const S : AnsiString) : AnsiString;
Begin
  Result := Utf8ToConX(S, False);
End;

{ ecrit sur la sortie (Fd 1) ou l'erreur (Fd 2) : UTF-8 tel quel, ou
  converti pour la console d'OS2-Zero }
Var
  ConUtf8 : Boolean;           { --zero-utf8 : pas de conversion }

Procedure OutText(Fd : LongInt; Const S : AnsiString);
Begin
  If IS_OS2 And Not ConUtf8 Then OutRaw(Fd, Utf8ToCon(S))
  Else OutRaw(Fd, S);
End;

{ texte JSON : converti comme OutText, guillemets proteges }
Procedure EmitJson(Const S : AnsiString);
Begin
  If IS_OS2 And Not ConUtf8 Then OutRaw(1, Utf8ToConX(S + #10, True))
  Else OutRaw(1, S + #10);
End;

Procedure StdOut(Const S : AnsiString);
Begin
  OutText(1, S + #10);
End;

Procedure StdErrLn(Const S : AnsiString);
Begin
  OutText(2, S + #10);
End;

{ texte francais des messages en plus (deja en page de code 850) }
Procedure FrOut(Fd : LongInt; Const S : AnsiString);
Begin
  OutRaw(Fd, S + #10);
End;


{ ==================================================================== }
{ Partie 3 - Tampon de texte et JSON                                    }
{ ==================================================================== }

Type
  TSBuf = Record
    D : AnsiString;
    L : LongInt;
  End;

Procedure SBInit(Var B : TSBuf);
Begin
  B.D := '';
  B.L := 0;
End;

Procedure SBAdd(Var B : TSBuf; Const S : AnsiString);
Var N, C : LongInt;
Begin
  N := Length(S);
  If N = 0 Then Exit;
  C := Length(B.D);
  If B.L + N > C Then
  Begin
    C := C * 2;
    If C < B.L + N + 256 Then C := B.L + N + 256;
    SetLength(B.D, C);
  End;
  Move(S[1], B.D[B.L + 1], N);
  B.L := B.L + N;
End;

Procedure SBAddC(Var B : TSBuf; C : Char);
Var Cap : LongInt;
Begin
  Cap := Length(B.D);
  If B.L + 1 > Cap Then
  Begin
    Cap := Cap * 2;
    If Cap < 256 Then Cap := 256;
    SetLength(B.D, Cap);
  End;
  Inc(B.L);
  B.D[B.L] := C;
End;

Procedure SBAddBuf(Var B : TSBuf; P : PByte; N : LongInt);
Var C : LongInt;
Begin
  If N <= 0 Then Exit;
  C := Length(B.D);
  If B.L + N > C Then
  Begin
    C := C * 2;
    If C < B.L + N + 256 Then C := B.L + N + 256;
    SetLength(B.D, C);
  End;
  Move(P^, B.D[B.L + 1], N);
  B.L := B.L + N;
End;

Function SBText(Var B : TSBuf) : AnsiString;
Begin
  Result := Copy(B.D, 1, B.L);
End;

Const
  JNULL = 0;
  JFALSE = 1;
  JTRUE = 2;
  JNUM = 3;
  JSTR = 4;
  JARR = 5;
  JOBJ = 6;

Type
  PJ = ^TJ;
  TJArr = Array Of PJ;
  TJ = Record
    K : LongInt;
    S : AnsiString;
    N : LongInt;
    Keys : TStrArr;
    Vals : TJArr;
  End;

Var
  JErr : AnsiString;            { erreur de la derniere analyse }

Function JNew(K : LongInt) : PJ;
Begin
  New(Result);
  Result^.K := K;
  Result^.S := '';
  Result^.N := 0;
  SetLength(Result^.Keys, 0);
  SetLength(Result^.Vals, 0);
End;

Function JStrV(Const S : AnsiString) : PJ;
Begin
  Result := JNew(JSTR);
  Result^.S := S;
End;

Function JNumV(Const S : AnsiString) : PJ;
Begin
  Result := JNew(JNUM);
  Result^.S := S;
End;

Function JBoolV(B : Boolean) : PJ;
Begin
  If B Then Result := JNew(JTRUE) Else Result := JNew(JFALSE);
End;

Function JObjV : PJ;
Begin
  Result := JNew(JOBJ);
End;

Function JArrV : PJ;
Begin
  Result := JNew(JARR);
End;

Procedure JFree(P : PJ);
Var K : LongInt;
Begin
  If P = Nil Then Exit;
  For K := 0 To P^.N - 1 Do JFree(P^.Vals[K]);
  SetLength(P^.Vals, 0);
  SetLength(P^.Keys, 0);
  P^.S := '';
  Dispose(P);
End;

Function JClone(P : PJ) : PJ;
Var K : LongInt;
Begin
  Result := Nil;
  If P = Nil Then Exit;
  Result := JNew(P^.K);
  Result^.S := P^.S;
  Result^.N := P^.N;
  SetLength(Result^.Vals, P^.N);
  If P^.K = JOBJ Then SetLength(Result^.Keys, P^.N);
  For K := 0 To P^.N - 1 Do
  Begin
    Result^.Vals[K] := JClone(P^.Vals[K]);
    If P^.K = JOBJ Then Result^.Keys[K] := P^.Keys[K];
  End;
End;

Function JIdx(O : PJ; Const Key : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  If (O = Nil) Or (O^.K <> JOBJ) Then Exit;
  For K := 0 To O^.N - 1 Do
    If O^.Keys[K] = Key Then
    Begin
      Result := K;
      Exit;
    End;
End;

Function JGet(O : PJ; Const Key : AnsiString) : PJ;
Var K : LongInt;
Begin
  K := JIdx(O, Key);
  If K < 0 Then Result := Nil Else Result := O^.Vals[K];
End;

Function JHas(O : PJ; Const Key : AnsiString) : Boolean;
Begin
  Result := JIdx(O, Key) >= 0;
End;

{ valeur textuelle (chaine, nombre, booleen) ; '' sinon }
Function JText(P : PJ) : AnsiString;
Begin
  Result := '';
  If P = Nil Then Exit;
  Case P^.K Of
    JSTR, JNUM : Result := P^.S;
    JTRUE : Result := 'true';
    JFALSE : Result := 'false';
    JNULL : Result := 'null';
  End;
End;

Function JS(O : PJ; Const Key : AnsiString) : AnsiString;
Var P : PJ;
Begin
  P := JGet(O, Key);
  If (P <> Nil) And ((P^.K = JSTR) Or (P^.K = JNUM)) Then Result := P^.S Else Result := '';
End;

Function JBool(O : PJ; Const Key : AnsiString) : Boolean;
Var P : PJ;
Begin
  P := JGet(O, Key);
  Result := (P <> Nil) And (P^.K = JTRUE);
End;

{ "vrai" au sens de JavaScript }
Function JTruthy(P : PJ) : Boolean;
Begin
  Result := False;
  If P = Nil Then Exit;
  Case P^.K Of
    JTRUE, JARR, JOBJ : Result := True;
    JSTR : Result := P^.S <> '';
    JNUM : Result := (P^.S <> '0') And (P^.S <> '-0');
  End;
End;

Function JIsObj(P : PJ) : Boolean;
Begin
  Result := (P <> Nil) And (P^.K = JOBJ);
End;

Procedure JSet(O : PJ; Const Key : AnsiString; V : PJ);
Var K : LongInt;
Begin
  If (O = Nil) Or (O^.K <> JOBJ) Then
  Begin
    JFree(V);
    Exit;
  End;
  K := JIdx(O, Key);
  If K >= 0 Then
  Begin
    If O^.Vals[K] <> V Then JFree(O^.Vals[K]);
    O^.Vals[K] := V;
    Exit;
  End;
  K := O^.N;
  If K >= Length(O^.Vals) Then
  Begin
    SetLength(O^.Vals, K * 2 + 4);
    SetLength(O^.Keys, K * 2 + 4);
  End;
  O^.Keys[K] := Key;
  O^.Vals[K] := V;
  O^.N := K + 1;
End;

Procedure JSetS(O : PJ; Const Key, V : AnsiString);
Begin
  JSet(O, Key, JStrV(V));
End;

Procedure JAdd(A : PJ; V : PJ);
Var K : LongInt;
Begin
  If A = Nil Then Exit;
  K := A^.N;
  If K >= Length(A^.Vals) Then SetLength(A^.Vals, K * 2 + 4);
  A^.Vals[K] := V;
  A^.N := K + 1;
End;

{ retire Key ; rend la valeur detachee (a liberer) ou Nil }
Function JDetach(O : PJ; Const Key : AnsiString) : PJ;
Var K, J : LongInt;
Begin
  Result := Nil;
  K := JIdx(O, Key);
  If K < 0 Then Exit;
  Result := O^.Vals[K];
  For J := K To O^.N - 2 Do
  Begin
    O^.Keys[J] := O^.Keys[J + 1];
    O^.Vals[J] := O^.Vals[J + 1];
  End;
  Dec(O^.N);
  O^.Keys[O^.N] := '';
  O^.Vals[O^.N] := Nil;
End;

Procedure JDel(O : PJ; Const Key : AnsiString);
Begin
  JFree(JDetach(O, Key));
End;

{ objet O[Key], cree s'il manque }
Function JObjOf(O : PJ; Const Key : AnsiString) : PJ;
Begin
  Result := JGet(O, Key);
  If (Result = Nil) Or (Result^.K <> JOBJ) Then
  Begin
    Result := JObjV;
    JSet(O, Key, Result);
  End;
End;

{ ---- analyse ---- }

Procedure AddUtf8(Var B : TSBuf; U : LongInt);
Begin
  If U < $80 Then SBAddC(B, Chr(U))
  Else If U < $800 Then
  Begin
    SBAddC(B, Chr($C0 Or (U Shr 6)));
    SBAddC(B, Chr($80 Or (U And $3F)));
  End
  Else If U < $10000 Then
  Begin
    SBAddC(B, Chr($E0 Or (U Shr 12)));
    SBAddC(B, Chr($80 Or ((U Shr 6) And $3F)));
    SBAddC(B, Chr($80 Or (U And $3F)));
  End
  Else
  Begin
    SBAddC(B, Chr($F0 Or (U Shr 18)));
    SBAddC(B, Chr($80 Or ((U Shr 12) And $3F)));
    SBAddC(B, Chr($80 Or ((U Shr 6) And $3F)));
    SBAddC(B, Chr($80 Or (U And $3F)));
  End;
End;

Procedure JSkipWs(Const T : AnsiString; Var P : LongInt);
Begin
  While (P <= Length(T)) And (T[P] In [' ', #9, #10, #13]) Do Inc(P);
End;

Function JParseStr(Const T : AnsiString; Var P : LongInt; Var Ok : Boolean) : AnsiString;
Var B : TSBuf; St, U, U2, K : LongInt;
Begin
  Result := '';
  Ok := False;
  Inc(P);   { guillemet }
  St := P;
  While (P <= Length(T)) And (T[P] <> '"') And (T[P] <> '\') Do Inc(P);
  If P > Length(T) Then Exit;
  If T[P] = '"' Then
  Begin
    Result := Copy(T, St, P - St);
    Inc(P);
    Ok := True;
    Exit;
  End;
  SBInit(B);
  SBAdd(B, Copy(T, St, P - St));
  While P <= Length(T) Do
  Begin
    If T[P] = '"' Then
    Begin
      Inc(P);
      Result := SBText(B);
      Ok := True;
      Exit;
    End;
    If T[P] = '\' Then
    Begin
      Inc(P);
      If P > Length(T) Then Exit;
      Case T[P] Of
        'n' : SBAddC(B, #10);
        't' : SBAddC(B, #9);
        'r' : SBAddC(B, #13);
        'b' : SBAddC(B, #8);
        'f' : SBAddC(B, #12);
        'u' :
          Begin
            U := 0;
            For K := 1 To 4 Do
              If P + K <= Length(T) Then U := U * 16 + HexVal(T[P + K]);
            P := P + 4;
            If (U >= $D800) And (U <= $DBFF) And (P + 6 <= Length(T)) And (T[P + 1] = '\') And (T[P + 2] = 'u') Then
            Begin
              U2 := 0;
              For K := 1 To 4 Do U2 := U2 * 16 + HexVal(T[P + 2 + K]);
              If (U2 >= $DC00) And (U2 <= $DFFF) Then
              Begin
                U := $10000 + ((U - $D800) Shl 10) + (U2 - $DC00);
                P := P + 6;
              End;
            End;
            AddUtf8(B, U);
          End;
      Else
        SBAddC(B, T[P]);
      End;
      Inc(P);
      Continue;
    End;
    St := P;
    While (P <= Length(T)) And (T[P] <> '"') And (T[P] <> '\') Do Inc(P);
    SBAdd(B, Copy(T, St, P - St));
  End;
End;


Function JParseVal(Const T : AnsiString; Var P : LongInt; Depth : LongInt; Const PKey : AnsiString) : PJ; Forward;

{ saute une valeur sans la construire }
Function JSkipVal(Const T : AnsiString; Var P : LongInt) : Boolean;
Var D : LongInt; InS : Boolean;
Begin
  Result := False;
  JSkipWs(T, P);
  If P > Length(T) Then Exit;
  If T[P] = '"' Then
  Begin
    Inc(P);
    While (P <= Length(T)) And (T[P] <> '"') Do
    Begin
      If T[P] = '\' Then Inc(P);
      Inc(P);
    End;
    Inc(P);
    Result := P <= Length(T) + 1;
    Exit;
  End;
  If (T[P] = '{') Or (T[P] = '[') Then
  Begin
    D := 0;
    InS := False;
    While P <= Length(T) Do
    Begin
      If InS Then
      Begin
        If T[P] = '\' Then Inc(P)
        Else If T[P] = '"' Then InS := False;
      End
      Else If T[P] = '"' Then InS := True
      Else If (T[P] = '{') Or (T[P] = '[') Then Inc(D)
      Else If (T[P] = '}') Or (T[P] = ']') Then
      Begin
        Dec(D);
        If D = 0 Then
        Begin
          Inc(P);
          Result := True;
          Exit;
        End;
      End;
      Inc(P);
    End;
    Exit;
  End;
  While (P <= Length(T)) And Not (T[P] In [',', '}', ']', ' ', #9, #10, #13]) Do Inc(P);
  Result := True;
End;


Function JParseVal(Const T : AnsiString; Var P : LongInt; Depth : LongInt; Const PKey : AnsiString) : PJ;
Var V : PJ; Key : AnsiString; Ok : Boolean; St : LongInt;
Begin
  Result := Nil;
  JSkipWs(T, P);
  If P > Length(T) Then
  Begin
    JErr := 'Unexpected end of JSON input';
    Exit;
  End;
  Case T[P] Of
    '{' :
      Begin
        Result := JNew(JOBJ);
        Inc(P);
        JSkipWs(T, P);
        If (P <= Length(T)) And (T[P] = '}') Then
        Begin
          Inc(P);
          Exit;
        End;
        While True Do
        Begin
          JSkipWs(T, P);
          If (P > Length(T)) Or (T[P] <> '"') Then
          Begin
            JErr := 'Expected property name';
            JFree(Result);
            Result := Nil;
            Exit;
          End;
          Key := JParseStr(T, P, Ok);
          If Not Ok Then
          Begin
            JErr := 'Unterminated string in JSON';
            JFree(Result);
            Result := Nil;
            Exit;
          End;
          JSkipWs(T, P);
          If (P > Length(T)) Or (T[P] <> ':') Then
          Begin
            JErr := 'Expected '':'' after property name';
            JFree(Result);
            Result := Nil;
            Exit;
          End;
          Inc(P);
          Begin
            V := JParseVal(T, P, Depth + 1, Key);
            If V = Nil Then
            Begin
              JFree(Result);
              Result := Nil;
              Exit;
            End;
            JSet(Result, Key, V);
          End;
          JSkipWs(T, P);
          If P > Length(T) Then
          Begin
            JErr := 'Unexpected end of JSON input';
            JFree(Result);
            Result := Nil;
            Exit;
          End;
          If T[P] = ',' Then
          Begin
            Inc(P);
            Continue;
          End;
          If T[P] = '}' Then
          Begin
            Inc(P);
            Exit;
          End;
          JErr := 'Expected '','' or ''}'' after property value in JSON at position ' + IStr(P - 1);
          JFree(Result);
          Result := Nil;
          Exit;
        End;
      End;
    '[' :
      Begin
        Result := JNew(JARR);
        Inc(P);
        JSkipWs(T, P);
        If (P <= Length(T)) And (T[P] = ']') Then
        Begin
          Inc(P);
          Exit;
        End;
        While True Do
        Begin
          V := JParseVal(T, P, Depth + 1, '');
          If V = Nil Then
          Begin
            JFree(Result);
            Result := Nil;
            Exit;
          End;
          JAdd(Result, V);
          JSkipWs(T, P);
          If P > Length(T) Then
          Begin
            JErr := 'Unexpected end of JSON input';
            JFree(Result);
            Result := Nil;
            Exit;
          End;
          If T[P] = ',' Then
          Begin
            Inc(P);
            Continue;
          End;
          If T[P] = ']' Then
          Begin
            Inc(P);
            Exit;
          End;
          JErr := 'Expected '','' or '']'' after array element in JSON at position ' + IStr(P - 1);
          JFree(Result);
          Result := Nil;
          Exit;
        End;
      End;
    '"' :
      Begin
        Key := JParseStr(T, P, Ok);
        If Not Ok Then
        Begin
          JErr := 'Unterminated string in JSON at position ' + IStr(P - 1);
          Exit;
        End;
        Result := JStrV(Key);
      End;
    't' :
      If Copy(T, P, 4) = 'true' Then
      Begin
        Result := JNew(JTRUE);
        P := P + 4;
      End;
    'f' :
      If Copy(T, P, 5) = 'false' Then
      Begin
        Result := JNew(JFALSE);
        P := P + 5;
      End;
    'n' :
      If Copy(T, P, 4) = 'null' Then
      Begin
        Result := JNew(JNULL);
        P := P + 4;
      End;
    '-', '0'..'9' :
      Begin
        St := P;
        Inc(P);
        While (P <= Length(T)) And (T[P] In ['0'..'9', '.', 'e', 'E', '+', '-']) Do Inc(P);
        Result := JNumV(Copy(T, St, P - St));
      End;
  End;
  If (Result = Nil) And (JErr = '') Then
    JErr := 'Unexpected token ''' + T[P] + ''', "' + Copy(T, P, 20) + '" is not valid JSON';
End;

Function JParse(Const T : AnsiString) : PJ;
Var P : LongInt;
Begin
  JErr := '';
  P := 1;
  If (Length(T) >= 3) And (T[1] = #$EF) And (T[2] = #$BB) And (T[3] = #$BF) Then P := 4;
  Result := JParseVal(T, P, 0, '');
  If Result <> Nil Then
  Begin
    JSkipWs(T, P);
    If P <= Length(T) Then
    Begin
      JErr := 'Unexpected non-whitespace character after JSON at position ' + IStr(P - 1);
      JFree(Result);
      Result := Nil;
    End;
  End;
End;

{ ---- ecriture (JSON.stringify) ---- }

Function JQuote(Const S : AnsiString) : AnsiString;
Var B : TSBuf; K, St : LongInt; C : Char;
Begin
  SBInit(B);
  SBAddC(B, '"');
  St := 1;
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If (C = '"') Or (C = '\') Or (Ord(C) < 32) Then
    Begin
      If K > St Then SBAdd(B, Copy(S, St, K - St));
      St := K + 1;
      Case C Of
        '"' : SBAdd(B, '\"');
        '\' : SBAdd(B, '\\');
        #10 : SBAdd(B, '\n');
        #13 : SBAdd(B, '\r');
        #9 : SBAdd(B, '\t');
        #8 : SBAdd(B, '\b');
        #12 : SBAdd(B, '\f');
      Else
        SBAdd(B, '\u00' + HexStr(C));
      End;
    End;
  End;
  If Length(S) >= St Then SBAdd(B, Copy(S, St, Length(S) - St + 1));
  SBAddC(B, '"');
  Result := SBText(B);
End;

Procedure JWrite(Var B : TSBuf; P : PJ; Const Ind, Cur : AnsiString);
Var K : LongInt; Nx : AnsiString;
Begin
  If P = Nil Then
  Begin
    SBAdd(B, 'null');
    Exit;
  End;
  Case P^.K Of
    JNULL : SBAdd(B, 'null');
    JTRUE : SBAdd(B, 'true');
    JFALSE : SBAdd(B, 'false');
    JNUM : SBAdd(B, P^.S);
    JSTR : SBAdd(B, JQuote(P^.S));
    JARR, JOBJ :
      Begin
        If P^.N = 0 Then
        Begin
          If P^.K = JARR Then SBAdd(B, '[]') Else SBAdd(B, '{}');
          Exit;
        End;
        If P^.K = JARR Then SBAddC(B, '[') Else SBAddC(B, '{');
        Nx := Cur + Ind;
        For K := 0 To P^.N - 1 Do
        Begin
          If K > 0 Then SBAddC(B, ',');
          If (K > 0) And (Ind = #0) Then SBAddC(B, ' ');
          If (Ind <> '') And (Ind <> #0) Then
          Begin
            SBAddC(B, #10);
            SBAdd(B, Nx);
          End;
          If P^.K = JOBJ Then
          Begin
            SBAdd(B, JQuote(P^.Keys[K]));
            If Ind <> '' Then SBAdd(B, ': ') Else SBAddC(B, ':');
          End;
          JWrite(B, P^.Vals[K], Ind, Nx);
        End;
        If (Ind <> '') And (Ind <> #0) Then
        Begin
          SBAddC(B, #10);
          SBAdd(B, Cur);
        End;
        If P^.K = JARR Then SBAddC(B, ']') Else SBAddC(B, '}');
      End;
  End;
End;

{ JSON.stringify(P, null, Ind) ; Ind = #0 : sur une ligne a la facon de
  json.dumps de Python (", " et ": ") }
Function JStringify(P : PJ; Const Ind : AnsiString) : AnsiString;
Var B : TSBuf;
Begin
  SBInit(B);
  JWrite(B, P, Ind, '');
  Result := SBText(B);
End;

Function Base64Enc(Const S : AnsiString) : AnsiString;
Var K, N, V : LongInt; Bc : AnsiString;
Begin
  Bc := B64Chars;
  Result := '';
  K := 1;
  N := Length(S);
  While K <= N Do
  Begin
    V := Ord(S[K]) Shl 16;
    If K + 1 <= N Then V := V Or (Ord(S[K + 1]) Shl 8);
    If K + 2 <= N Then V := V Or Ord(S[K + 2]);
    Result := Result + Bc[((V Shr 18) And 63) + 1] + Bc[((V Shr 12) And 63) + 1];
    If K + 1 <= N Then Result := Result + Bc[((V Shr 6) And 63) + 1] Else Result := Result + '=';
    If K + 2 <= N Then Result := Result + Bc[(V And 63) + 1] Else Result := Result + '=';
    K := K + 3;
  End;
End;


{ ---- CRC-32 (gzip) ---- }

Var
  CrcTab : Array[0..255] Of LongWord;
  CrcReady : Boolean;

Procedure CrcInit;
Var N, K : LongInt; C : LongWord;
Begin
  For N := 0 To 255 Do
  Begin
    C := N;
    For K := 0 To 7 Do
      If (C And 1) <> 0 Then C := $EDB88320 Xor (C Shr 1) Else C := C Shr 1;
    CrcTab[N] := C;
  End;
  CrcReady := True;
End;

Function Crc32Upd(Crc : LongWord; P : PByte; N : LongInt) : LongWord;
Var K : LongInt;
Begin
  If Not CrcReady Then CrcInit;
  Crc := Crc Xor $FFFFFFFF;
  For K := 0 To N - 1 Do Crc := CrcTab[(Crc Xor P[K]) And 255] Xor (Crc Shr 8);
  Result := Crc Xor $FFFFFFFF;
End;

{ ==================================================================== }
{ Partie 4 - SHA-256 (verification des archives)                        }
{ ==================================================================== }

Const
  ShaK : Array[0..63] Of LongWord = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2);

Function Ror32(X : LongWord; N : LongInt) : LongWord;
Begin
  Result := (X Shr N) Or (X Shl (32 - N));
End;

Function Sha256Hex(Const Data : AnsiString) : AnsiString;
Var H : Array[0..7] Of LongWord; W : Array[0..63] Of LongWord;
    A, B, C, D, E, F, G, Hh, T1, T2, S0, S1 : LongWord;
    M : AnsiString; L, K, J, Blk : LongInt; Bits : Int64;
Begin
  H[0] := $6a09e667; H[1] := $bb67ae85; H[2] := $3c6ef372; H[3] := $a54ff53a;
  H[4] := $510e527f; H[5] := $9b05688c; H[6] := $1f83d9ab; H[7] := $5be0cd19;
  L := Length(Data);
  Bits := Int64(L) * 8;
  K := 64 - ((L + 9) Mod 64);
  If K = 64 Then K := 0;
  { seul le dernier morceau est recopie : bourrage et longueur }
  Blk := (L Div 64) * 64;
  M := Copy(Data, Blk + 1, L - Blk) + #$80 + StringOfChar(#0, K) +
    Chr((Bits Shr 56) And 255) + Chr((Bits Shr 48) And 255) + Chr((Bits Shr 40) And 255) +
    Chr((Bits Shr 32) And 255) + Chr((Bits Shr 24) And 255) + Chr((Bits Shr 16) And 255) +
    Chr((Bits Shr 8) And 255) + Chr(Bits And 255);
  J := 0;
  While J < Blk + Length(M) Do
  Begin
    For K := 0 To 15 Do
      If J < Blk Then
        W[K] := (LongWord(Ord(Data[J + K * 4 + 1])) Shl 24) Or (LongWord(Ord(Data[J + K * 4 + 2])) Shl 16) Or
                (LongWord(Ord(Data[J + K * 4 + 3])) Shl 8) Or LongWord(Ord(Data[J + K * 4 + 4]))
      Else
        W[K] := (LongWord(Ord(M[J - Blk + K * 4 + 1])) Shl 24) Or (LongWord(Ord(M[J - Blk + K * 4 + 2])) Shl 16) Or
                (LongWord(Ord(M[J - Blk + K * 4 + 3])) Shl 8) Or LongWord(Ord(M[J - Blk + K * 4 + 4]));
    For K := 16 To 63 Do
    Begin
      S0 := Ror32(W[K - 15], 7) Xor Ror32(W[K - 15], 18) Xor (W[K - 15] Shr 3);
      S1 := Ror32(W[K - 2], 17) Xor Ror32(W[K - 2], 19) Xor (W[K - 2] Shr 10);
      W[K] := W[K - 16] + S0 + W[K - 7] + S1;
    End;
    A := H[0]; B := H[1]; C := H[2]; D := H[3]; E := H[4]; F := H[5]; G := H[6]; Hh := H[7];
    For K := 0 To 63 Do
    Begin
      S1 := Ror32(E, 6) Xor Ror32(E, 11) Xor Ror32(E, 25);
      T1 := Hh + S1 + ((E And F) Xor ((Not E) And G)) + ShaK[K] + W[K];
      S0 := Ror32(A, 2) Xor Ror32(A, 13) Xor Ror32(A, 22);
      T2 := S0 + ((A And B) Xor (A And C) Xor (B And C));
      Hh := G; G := F; F := E; E := D + T1;
      D := C; C := B; B := A; A := T1 + T2;
    End;
    H[0] := H[0] + A; H[1] := H[1] + B; H[2] := H[2] + C; H[3] := H[3] + D;
    H[4] := H[4] + E; H[5] := H[5] + F; H[6] := H[6] + G; H[7] := H[7] + Hh;
    Inc(J, 64);
  End;
  Result := '';
  For K := 0 To 7 Do
    For J := 3 DownTo 0 Do
      Result := Result + HexStr(Chr((H[K] Shr (J * 8)) And 255));
End;

{ ==================================================================== }

{ empreinte SHA-256 brute (32 octets) }
Function Sha256Raw(Const Data : AnsiString) : AnsiString;
Begin
  Result := UnHex(Sha256Hex(Data));
End;

{ base64 "urlsafe" sans bourrage (RECORD des wheels, PEP 376 / 427) }
Function B64Url(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := Base64Enc(S);
  While (Result <> '') And (Result[Length(Result)] = '=') Do Delete(Result, Length(Result), 1);
  For K := 1 To Length(Result) Do
    If Result[K] = '+' Then Result[K] := '-'
    Else If Result[K] = '/' Then Result[K] := '_';
End;

{ ==================================================================== }
{ Partie 5 - Inflate (meme algorithme que ZxInflate du noyau, partie    }
{            13f, repris de NPM.PAS) et lecture des archives ZIP        }
{ ==================================================================== }

Type TEABuffer = Array[0..2147483000] Of Byte; PEABuffer = ^TEABuffer;

{ ===== Inflate : le meme algorithme que ZxInflate du noyau (partie 13f) ===== }
Const
 IxLBase : Array[0..28] Of LongInt = (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,
  35,43,51,59,67,83,99,115,131,163,195,227,258);
 IxLExt : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,
  4,4,5,5,5,5,0);
 IxDBase : Array[0..29] Of LongInt = (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,
  257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577);
 IxDExt : Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,
  10,10,11,11,12,12,13,13);
 IxClOrd : Array[0..18] Of LongInt = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,
  1,15);
Var
 IxSrc, IxDst : PEABuffer;
 IxIn, IxInEnd, IxBuf, IxCnt, IxOut, IxOutEnd : LongInt;
 IxTCnt : Array[0..31] Of LongInt;
 IxTSym : Array[0..639] Of LongInt;
 IxFast : Array[0..2047] Of LongInt;
 IxLens, IxTmp : Array[0..319] Of LongInt;

Procedure IxFill;
Begin
 While IxCnt <= 23 Do Begin
  If IxIn < IxInEnd Then Begin
   IxBuf := IxBuf Or (LongInt(IxSrc^[IxIn]) Shl IxCnt);
   Inc(IxIn);
  End;
  IxCnt := IxCnt + 8;
 End;
End;

Function IxBits(N : LongInt) : LongInt;
Begin
 IxFill;
 IxBits := IxBuf And ((1 Shl N) - 1);
 IxBuf := IxBuf Shr N;
 IxCnt := IxCnt - N;
End;

Function IxBuild(T, N : LongInt) : Boolean;
Var L, S, C, R, J, Left : LongInt; Offs, Next : Array[0..16] Of LongInt;
Begin
 IxBuild := False;
 For L := 0 To 15 Do IxTCnt[T * 16 + L] := 0;
 For S := 0 To N - 1 Do Inc(IxTCnt[T * 16 + IxLens[S]]);
 IxTCnt[T * 16] := 0;
 Left := 1;
 For L := 1 To 15 Do Begin
  Left := Left * 2 - IxTCnt[T * 16 + L];
  If Left < 0 Then Exit;
 End;
 Offs[1] := 0;
 For L := 1 To 14 Do Offs[L + 1] := Offs[L] + IxTCnt[T * 16 + L];
 C := 0; Next[0] := 0;
 For L := 1 To 15 Do Begin
  C := (C + IxTCnt[T * 16 + L - 1]) Shl 1;
  Next[L] := C;
 End;
 For J := 0 To 1023 Do IxFast[T * 1024 + J] := 0;
 For S := 0 To N - 1 Do Begin
  L := IxLens[S];
  If L > 0 Then Begin
   IxTSym[T * 320 + Offs[L]] := S; Inc(Offs[L]);
   C := Next[L]; Inc(Next[L]);
   If L <= 10 Then Begin
    R := 0;
    For J := 1 To L Do Begin R := (R Shl 1) Or (C And 1); C := C Shr 1; End;
    J := R;
    While J < 1024 Do Begin IxFast[T * 1024 + J] := S * 16 + L; J := J + (1 Shl L); End;
   End;
  End;
 End;
 IxBuild := True;
End;

Function IxDecode(T : LongInt) : LongInt;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
 IxFill;
 E := IxFast[T * 1024 + (IxBuf And 1023)];
 If E <> 0 Then Begin
  L := E And 15;
  IxBuf := IxBuf Shr L; IxCnt := IxCnt - L;
  IxDecode := E Shr 4;
  Exit;
 End;
 Code := 0; First := 0; Index := 0; B := IxBuf;
 For L := 1 To 15 Do Begin
  Code := Code Or (B And 1); B := B Shr 1;
  Count := IxTCnt[T * 16 + L];
  If (Code >= First) And (Code - First < Count) Then Begin
   IxBuf := IxBuf Shr L; IxCnt := IxCnt - L;
   IxDecode := IxTSym[T * 320 + Index + Code - First];
   Exit;
  End;
  Index := Index + Count; First := (First + Count) Shl 1; Code := Code Shl 1;
 End;
 IxDecode := -1;
End;

{ flux deflate brut IxSrc[Src..Src+SLen-1] -> IxDst[0..DCap-1] ; rend la
  longueur produite, -1 si le flux est invalide }
Function IxInflate(Src, SLen, DCap : LongInt) : LongInt;
Var Last, Typ, N, I, Sym, Len, Dist, HLit, HDist, HCLen, P, Rep, V : LongInt;
Begin
 IxInflate := -1;
 IxIn := Src; IxInEnd := Src + SLen; IxBuf := 0; IxCnt := 0;
 IxOut := 0; IxOutEnd := DCap;
 Repeat
  Last := IxBits(1); Typ := IxBits(2);
  If Typ = 0 Then Begin
   I := IxCnt And 7; IxBuf := IxBuf Shr I; IxCnt := IxCnt - I;
   N := IxBits(16);
   If (N Xor IxBits(16)) <> $FFFF Then Exit;
   If IxOut + N > IxOutEnd Then Exit;
   For I := 1 To N Do Begin IxDst^[IxOut] := IxBits(8); Inc(IxOut); End;
  End
  Else If Typ = 1 Then Begin
   For I := 0 To 143 Do IxLens[I] := 8;
   For I := 144 To 255 Do IxLens[I] := 9;
   For I := 256 To 279 Do IxLens[I] := 7;
   For I := 280 To 287 Do IxLens[I] := 8;
   If Not IxBuild(0, 288) Then Exit;
   For I := 0 To 29 Do IxLens[I] := 5;
   If Not IxBuild(1, 30) Then Exit;
  End
  Else If Typ = 2 Then Begin
   HLit := IxBits(5) + 257; HDist := IxBits(5) + 1; HCLen := IxBits(4) + 4;
   If (HLit > 286) Or (HDist > 30) Then Exit;
   For I := 0 To 18 Do IxLens[I] := 0;
   For I := 0 To HCLen - 1 Do IxLens[IxClOrd[I]] := IxBits(3);
   If Not IxBuild(0, 19) Then Exit;
   P := 0;
   While P < HLit + HDist Do Begin
    Sym := IxDecode(0);
    If Sym < 0 Then Exit;
    If Sym < 16 Then Begin IxTmp[P] := Sym; Inc(P); End
    Else Begin
     If Sym = 16 Then Begin
      If P = 0 Then Exit;
      V := IxTmp[P - 1]; Rep := 3 + IxBits(2);
     End
     Else If Sym = 17 Then Begin V := 0; Rep := 3 + IxBits(3); End
     Else Begin V := 0; Rep := 11 + IxBits(7); End;
     If P + Rep > HLit + HDist Then Exit;
     While Rep > 0 Do Begin IxTmp[P] := V; Inc(P); Dec(Rep); End;
    End;
   End;
   For I := 0 To HLit - 1 Do IxLens[I] := IxTmp[I];
   If Not IxBuild(0, HLit) Then Exit;
   For I := 0 To HDist - 1 Do IxLens[I] := IxTmp[HLit + I];
   If Not IxBuild(1, HDist) Then Exit;
  End
  Else Exit;
  If Typ <> 0 Then
   Repeat
    Sym := IxDecode(0);
    If Sym < 256 Then Begin
     If (Sym < 0) Or (IxOut >= IxOutEnd) Then Exit;
     IxDst^[IxOut] := Sym; Inc(IxOut);
    End
    Else If Sym > 256 Then Begin
     Sym := Sym - 257;
     If Sym > 28 Then Exit;
     Len := IxLBase[Sym] + IxBits(IxLExt[Sym]);
     Sym := IxDecode(1);
     If (Sym < 0) Or (Sym > 29) Then Exit;
     Dist := IxDBase[Sym] + IxBits(IxDExt[Sym]);
     If (Dist > IxOut) Or (IxOut + Len > IxOutEnd) Then Exit;
     For I := 0 To Len - 1 Do IxDst^[IxOut + I] := IxDst^[IxOut + I - Dist];
     IxOut := IxOut + Len;
    End;
   Until Sym = 256;
  If IxIn > IxInEnd Then Exit;
 Until Last = 1;
 IxInflate := IxOut;
End;



{ ---- archives ZIP (une wheel est un ZIP : PEP 427) ---- }

Type
  TZipEnt = Record
    Name : AnsiString;     { chemin dans l'archive (separateur /) }
    Method : LongInt;      { 0 : stockee, 8 : deflate }
    CSize, USize : LongInt;
    Crc : LongWord;
    LOfs : LongInt;        { position de l'en-tete local (0 = debut) }
    Flags : LongInt;
  End;
  TZipEnts = Array Of TZipEnt;

Var
  ZipErr : AnsiString;

Function RdU16(Const D : AnsiString; P : LongInt) : LongInt;
Begin
  Result := Ord(D[P]) Or (Ord(D[P + 1]) Shl 8);
End;

Function RdU32(Const D : AnsiString; P : LongInt) : LongWord;
Begin
  Result := LongWord(Ord(D[P])) Or (LongWord(Ord(D[P + 1])) Shl 8) Or
    (LongWord(Ord(D[P + 2])) Shl 16) Or (LongWord(Ord(D[P + 3])) Shl 24);
End;

{ lit le repertoire central d'une archive ZIP }
Function ZipList(Const D : AnsiString; Var E : TZipEnts) : Boolean;
Var P, Lim, N, K, Q, NL, EL, CL : LongInt; CdOfs : LongWord;
Begin
  Result := False;
  ZipErr := '';
  SetLength(E, 0);
  If Length(D) < 22 Then
  Begin
    ZipErr := 'archive trop courte';
    Exit;
  End;
  P := Length(D) - 21;
  Lim := P - 65535;
  If Lim < 1 Then Lim := 1;
  While (P >= Lim) And Not ((D[P] = 'P') And (D[P + 1] = 'K') And (D[P + 2] = #5) And (D[P + 3] = #6)) Do Dec(P);
  If P < Lim Then
  Begin
    ZipErr := 'fin du repertoire central introuvable (ce n''est pas un ZIP)';
    Exit;
  End;
  N := RdU16(D, P + 10);
  CdOfs := RdU32(D, P + 16);
  If (CdOfs = $FFFFFFFF) Or (N = $FFFF) Then
  Begin
    ZipErr := 'ZIP64 non pris en charge';
    Exit;
  End;
  Q := LongInt(CdOfs) + 1;
  SetLength(E, N);
  For K := 0 To N - 1 Do
  Begin
    If (Q + 46 > Length(D) + 1) Or Not ((D[Q] = 'P') And (D[Q + 1] = 'K') And (D[Q + 2] = #1) And (D[Q + 3] = #2)) Then
    Begin
      ZipErr := 'repertoire central endommage';
      SetLength(E, 0);
      Exit;
    End;
    E[K].Flags := RdU16(D, Q + 8);
    E[K].Method := RdU16(D, Q + 10);
    E[K].Crc := RdU32(D, Q + 16);
    E[K].CSize := LongInt(RdU32(D, Q + 20));
    E[K].USize := LongInt(RdU32(D, Q + 24));
    NL := RdU16(D, Q + 28);
    EL := RdU16(D, Q + 30);
    CL := RdU16(D, Q + 32);
    E[K].LOfs := LongInt(RdU32(D, Q + 42));
    E[K].Name := Copy(D, Q + 46, NL);
    Q := Q + 46 + NL + EL + CL;
  End;
  Result := True;
End;

{ contenu decompresse d'une entree (CRC-32 verifie) }
Function ZipRead(Const D : AnsiString; Const E : TZipEnt; Var Outp : AnsiString) : Boolean;
Var P, DP, Got : LongInt; C : LongWord;
Begin
  Result := False;
  Outp := '';
  ZipErr := '';
  P := E.LOfs + 1;
  If (P < 1) Or (P + 30 > Length(D) + 1) Or Not ((D[P] = 'P') And (D[P + 1] = 'K') And (D[P + 2] = #3) And (D[P + 3] = #4)) Then
  Begin
    ZipErr := 'en-tete local endommage : ' + E.Name;
    Exit;
  End;
  If (E.Flags And 1) <> 0 Then
  Begin
    ZipErr := 'entree chiffree : ' + E.Name;
    Exit;
  End;
  DP := P + 30 + RdU16(D, P + 26) + RdU16(D, P + 28);
  If DP + E.CSize > Length(D) + 1 Then
  Begin
    ZipErr := 'donnees tronquees : ' + E.Name;
    Exit;
  End;
  If E.Method = 0 Then Outp := Copy(D, DP, E.CSize)
  Else If E.Method = 8 Then
  Begin
    If E.USize > 0 Then
    Begin
      SetLength(Outp, E.USize);
      IxSrc := PEABuffer(Pointer(PtrInt(@D[1])));
      IxDst := PEABuffer(Pointer(PtrInt(@Outp[1])));
      Got := IxInflate(DP - 1, E.CSize, E.USize);
      If Got <> E.USize Then
      Begin
        Outp := '';
        ZipErr := 'flux deflate invalide : ' + E.Name;
        Exit;
      End;
    End;
  End
  Else
  Begin
    ZipErr := 'methode de compression ' + IStr(E.Method) + ' non prise en charge : ' + E.Name;
    Exit;
  End;
  If Length(Outp) > 0 Then C := Crc32Upd(0, @Outp[1], Length(Outp)) Else C := 0;
  If C <> E.Crc Then
  Begin
    ZipErr := 'CRC-32 incorrect : ' + E.Name;
    Outp := '';
    Exit;
  End;
  Result := True;
End;

Function ZipFind(Const E : TZipEnts; Const Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(E) Do
    If E[K].Name = Name Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ lit l'entree Name ; '' si absente }
Function ZipGet(Const D : AnsiString; Const E : TZipEnts; Const Name : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  K := ZipFind(E, Name);
  If K >= 0 Then ZipRead(D, E[K], Result);
End;

{ ==================================================================== }
{ Partie 6 - Client HTTP/1.1 (OS2-Zero : TCPIP32 + TLS32 ; Linux :      }
{             curl en sous-processus pour les essais)                   }
{ ==================================================================== }

{$IFDEF OS2PC}
Function TcpSockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function TcpSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function TcpConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function TcpSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function TcpRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function TcpClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function TcpErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function TcpGetHostByName(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
{$ENDIF}

Type
  THttpResp = Record
    Status : LongInt;
    HNames, HVals : TStrArr;   { noms en minuscules }
    Body : AnsiString;
    Err, ErrCode : AnsiString; { erreur de transport (ECONNREFUSED...) }
    Url : AnsiString;          { adresse finale (apres redirections) }
  End;

Type
  PLI = ^LongInt;

Var
  HttpReqCount : LongInt;
  HttpTmpN : LongInt;
{$IFDEF OS2PC}
  ConnSock : LongInt;          { connexion gardee ouverte (keep-alive) }
  ConnKey : AnsiString;        { schema://hote:port de cette connexion }
  ConnTls : Boolean;
  NetReady : Boolean;
  RBuf : Array[0..16383] Of Byte;
  RPend : AnsiString;          { octets recus et pas encore consommes }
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
    While (P <> '') And (P[Length(P)] <> '/') Do Delete(P, Length(P), 1);
    Result := Sc + '://' + H + P + Loc;
  End;
End;

{ l'hote est-il exclu du proxy (noproxy / NO_PROXY) ? }
Function NoProxyFor(Const Host : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt; E, V : AnsiString;
Begin
  Result := False;
  V := GetEnvVar('NO_PROXY');
  If V = '' Then V := GetEnvVar('no_proxy');
  L := SplitStr(ReplaceChar(V, ' ', ','), ',');
  For K := 0 To High(L) Do
  Begin
    E := LowerS(TrimS(L[K]));
    If E = '' Then Continue;
    If E = '*' Then Result := True;
    If StartsWith(E, '*.') Then E := Copy(E, 2, Length(E));
    If (Host = E) Or (StartsWith(E, '.') And EndsWith(Host, E)) Or EndsWith(Host, '.' + E) Then Result := True;
    If Result Then Exit;
  End;
End;

Function ProxyFor(Const Scheme, Host : AnsiString) : AnsiString;
Begin
  Result := '';
  If NoProxyFor(Host) Then Exit;
  If Scheme = 'https' Then Result := ProxyHttps;
  If Result = '' Then Result := ProxyHttp;
  If (Result = '') Or (Result = 'false') Or (Result = 'null') Then Result := '';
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
{ ---- Linux : curl ---- }
Function HttpOnce(Const Method, Url : AnsiString; Const Hdrs : TStrArr; Const Body : AnsiString) : THttpResp;
Var A : TStrArr; K, Code, P : LongInt; Base, HFile, BFile, DFile, H, Prox : AnsiString;
    Sc, Hs, Pa : AnsiString; Pt : LongInt; Blocks : TStrArr;
Begin
  Result.Status := 0; Result.Body := ''; Result.Err := ''; Result.ErrCode := ''; Result.Url := Url;
  SetLength(Result.HNames, 0); SetLength(Result.HVals, 0);
  Inc(HttpTmpN);
  Base := '/tmp/zeropip-' + IStr(ProcessId) + '-' + IStr(HttpTmpN);
  HFile := Base + '.h'; BFile := Base + '.b'; DFile := Base + '.d';
  SetLength(A, 0);
  AddStr(A, 'curl'); AddStr(A, '-s'); AddStr(A, '--http1.1'); AddStr(A, '-X'); AddStr(A, Method);
  AddStr(A, '-D'); AddStr(A, HFile); AddStr(A, '-o'); AddStr(A, BFile);
  AddStr(A, '--connect-timeout'); AddStr(A, '30');
  If Not SslVerify Then AddStr(A, '-k');
  SplitUrlParts(Url, Sc, Hs, Pa, Pt);
  If (ProxyHttps <> '') Or (ProxyHttp <> '') Then
  Begin
    Prox := ProxyFor(Sc, Hs);
    If Prox <> '' Then
    Begin
      AddStr(A, '--proxy'); AddStr(A, Prox);
    End;
  End;
  For K := 0 To High(Hdrs) Do
  Begin
    AddStr(A, '-H'); AddStr(A, Hdrs[K]);
  End;
  If (Body <> '') Or (Method = 'PUT') Or (Method = 'POST') Then
  Begin
    FileWrite(DFile, Body);
    AddStr(A, '--data-binary'); AddStr(A, '@' + DFile);
  End;
  AddStr(A, Url);
  Code := SpawnWait(A, '', '', '');
  If Code <> 0 Then
  Begin
    Result.Err := 'request to ' + Url + ' failed (curl ' + IStr(Code) + ')';
    If Code = 6 Then Result.ErrCode := 'ENOTFOUND'
    Else If Code = 7 Then Result.ErrCode := 'ECONNREFUSED'
    Else If Code = 28 Then Result.ErrCode := 'ETIMEDOUT'
    Else Result.ErrCode := 'ECONNRESET';
  End;
  If FileRead(HFile, H) Then
  Begin
    { derniere reponse (apres "100 Continue" ou un tunnel de proxy) }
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
  RemoveFile(HFile); RemoveFile(BFile); RemoveFile(DFile);
End;
{$ELSE}
{ ---- OS2-Zero : sockets ---- }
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
  Ofs := 1;
  While Ofs <= Length(S) Do
  Begin
    L := Length(S) - Ofs + 1;
    If L > 16384 Then L := 16384;
    If ConnTls Then N := TlsSend(1, LongInt(@S[Ofs]), L)
    Else N := TcpSend(ConnSock, LongInt(@S[Ofs]), L, 0);
    If N <= 0 Then Exit;
    Ofs := Ofs + N;
  End;
  Result := True;
End;

{ recoit des octets dans RPend ; False a la fin de la connexion }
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
      If (L <> '') And (L[Length(L)] = #13) Then Delete(L, Length(L), 1);
      { pas de Delete : RPend contient des octets #0 (voir NetBytes) }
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
    { Note : le Delete des AnsiString d'OS2PC (ASTRDELETE) s'arretait au
      premier #0 de la fin deplacee (corrige dans OS2PC.PAS) ; Copy reste
      sur avec un compilateur plus ancien }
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
      R.ErrCode := 'ENOTFOUND';
      R.Err := 'getaddrinfo ENOTFOUND ' + PH;
      Exit;
    End;
  End
  Else If Not NetResolve(Host, Port, Addr) Then
  Begin
    R.ErrCode := 'ENOTFOUND';
    R.Err := 'getaddrinfo ENOTFOUND ' + Host;
    Exit;
  End;
  ConnSock := TcpSocket(2, 1, 0);
  If ConnSock < 0 Then
  Begin
    R.ErrCode := 'ECONNREFUSED';
    R.Err := 'socket';
    Exit;
  End;
  If TcpConnect(ConnSock, LongInt(@Addr[0]), 16) <> 0 Then
  Begin
    TcpClose(ConnSock);
    ConnSock := -1;
    R.ErrCode := 'ECONNREFUSED';
    R.Err := 'connect ECONNREFUSED ' + Host + ':' + IStr(Port);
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
      R.ErrCode := 'ECONNREFUSED';
      R.Err := 'proxy CONNECT ' + IStr(St);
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
      R.ErrCode := 'ECONNRESET';
      R.Err := 'TLS: ' + FromZ(LongInt(@EB[0]));
      Exit;
    End;
    ConnTls := True;
  End;
  ConnKey := Scheme + '://' + Host + ':' + IStr(Port);
  Result := True;
End;

Function HttpOnce(Const Method, Url : AnsiString; Const Hdrs : TStrArr; Const Body : AnsiString) : THttpResp;
Var Sc, Host, Path, Req, L, Te, Prox : AnsiString; Port, K, Try_, N : LongInt; B : TSBuf;
    Ok, Close, HeadOnly : Boolean; Cl : Int64;
Begin
  Result.Status := 0; Result.Body := ''; Result.Err := ''; Result.ErrCode := ''; Result.Url := Url;
  SetLength(Result.HNames, 0); SetLength(Result.HVals, 0);
  SplitUrlParts(Url, Sc, Host, Path, Port);
  Prox := ProxyFor(Sc, Host);
  For Try_ := 1 To 2 Do
  Begin
    Result.Err := ''; Result.ErrCode := '';
    If ConnKey <> Sc + '://' + Host + ':' + IStr(Port) Then
    Begin
      ConnDrop;
      If Not ConnOpen(Sc, Host, Port, Result) Then Exit;
    End;
    If (Prox <> '') And (Sc = 'http') Then Req := Method + ' ' + Url + ' HTTP/1.1'#13#10
    Else Req := Method + ' ' + Path + ' HTTP/1.1'#13#10;
    If ((Sc = 'https') And (Port = 443)) Or ((Sc = 'http') And (Port = 80)) Then Req := Req + 'Host: ' + Host + #13#10
    Else Req := Req + 'Host: ' + Host + ':' + IStr(Port) + #13#10;
    Req := Req + 'Connection: keep-alive'#13#10;
    For K := 0 To High(Hdrs) Do Req := Req + Hdrs[K] + #13#10;
    If (Body <> '') Or (Method = 'PUT') Or (Method = 'POST') Then
      Req := Req + 'Content-Length: ' + IStr(Length(Body)) + #13#10;
    Req := Req + #13#10;
    Ok := NetSend(Req);
    If Ok And (Body <> '') Then Ok := NetSend(Body);
    If Ok Then Ok := NetLine(L);
    If Not Ok Then
    Begin
      { connexion fermee par le serveur pendant l'attente : une reprise }
      ConnDrop;
      Result.ErrCode := 'ECONNRESET';
      Result.Err := 'request to ' + Url + ' failed, reason: socket hang up';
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
    HeadOnly := (Method = 'HEAD') Or (Result.Status = 204) Or (Result.Status = 304);
    Close := LowerS(HdrGet(Result, 'connection')) = 'close';
    Te := LowerS(HdrGet(Result, 'transfer-encoding'));
    If HeadOnly Then N := 0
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
      { jusqu'a la fermeture }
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
    If GetEnvVar('ZERO_PIP_HTTPDBG') <> '' Then
    Begin
      L := '';
      FileRead(GetEnvVar('ZERO_PIP_HTTPDBG'), L);
      FileWrite(GetEnvVar('ZERO_PIP_HTTPDBG'), L + '=== ' + Method + ' ' + Url + #10 + Req + '--- te=' + Te + ' len=' + IStr(Length(Result.Body)) + ' hex=' + HexStr(Copy(Result.Body, 1, 48)) + #10 + 'rpend=' + IStr(Length(RPend)) + #10);
    End;
    If Close Then ConnDrop;
    Exit;
  End;
End;
{$ENDIF}

{ requete avec redirections }
Function HttpDo(Const Method, Url0 : AnsiString; Const Hdrs : TStrArr; Const Body : AnsiString) : THttpResp;
Var Url, Loc : AnsiString; Redir, Retry : LongInt; H2 : TStrArr; K : LongInt; T0 : Int64;
Begin
  Url := Url0;
  SetLength(H2, 0);
  For K := 0 To High(Hdrs) Do AddStr(H2, Hdrs[K]);
  AddStr(H2, 'User-Agent: ' + UserAgent);
  Redir := 0;
  Retry := 0;
  Repeat
    T0 := TickMs;
    Inc(HttpReqCount);
    Result := HttpOnce(Method, Url, H2, Body);
    If (Result.ErrCode <> '') And (Retry < 2) Then
    Begin
      Inc(Retry);
      SleepMs(1000 * Retry);
      Continue;
    End;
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
{ Partie 7 - Utilitaires : sorties, date, tailles                       }
{ ==================================================================== }

Var
  JsonOut : Boolean;           { --json : sorties en JSON seulement }
  Quiet : Boolean;             { -q }
  AssumeYes : Boolean;         { -y / always_yes }
  DryRun : Boolean;            { --dry-run }
  CmdLineText : AnsiString;    { ligne de commande (historique) }

{ Linux (essais) : les messages en page de code 850 sont montres en UTF-8 }
Function ConMsg(Const S : AnsiString) : AnsiString;
{$IFNDEF OS2PC}
Var K : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Result := S;
{$ELSE}
  Result := '';
  For K := 1 To Length(S) Do
    Case Ord(S[K]) Of
      130 : Result := Result + #$C3#$A9;
      133 : Result := Result + #$C3#$A0;
      135 : Result := Result + #$C3#$A7;
      136 : Result := Result + #$C3#$AA;
      138 : Result := Result + #$C3#$A8;
      139 : Result := Result + #$C3#$AF;
      144 : Result := Result + #$C3#$89;
      147 : Result := Result + #$C3#$B4;
      150 : Result := Result + #$C3#$BB;
      151 : Result := Result + #$C3#$B9;
      140 : Result := Result + #$C3#$AE;
    Else
      Result := Result + S[K];
    End;
{$ENDIF}
End;

{ message en page de code 850 (deja traduit) }
Procedure Say(Const S : AnsiString);
Begin
  If JsonOut Or Quiet Then Exit;
  OutRaw(1, ConMsg(S) + #10);
End;

Procedure SayN(Const S : AnsiString);
Begin
  If JsonOut Or Quiet Then Exit;
  OutRaw(1, ConMsg(S));
End;

{ sortie toujours ecrite (listes, JSON) ; texte UTF-8 converti }
Procedure Emit(Const S : AnsiString);
Begin
  OutText(1, S + #10);
End;

Procedure EmitRaw(Const S : AnsiString);
Begin
  OutRaw(1, S + #10);
End;

Procedure ErrSay(Const S : AnsiString);
Begin
  OutRaw(2, ConMsg(S) + #10);
End;

Function Two(V : LongInt) : AnsiString;
Begin
  Result := IStr(V);
  If Length(Result) < 2 Then Result := '0' + Result;
End;

{ date et heure locales : 2026-12-24 16:30:05 }
Function NowStr : AnsiString;
{$IFDEF OS2PC}
Var T : Array[0..7] Of Word;
{$ELSE}
Var Ms, Days, Z, Era, Doe, Yoe, Y, Doy, Mp, D, M, Rem : Int64;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  FillChar(T, SizeOf(T), 0);
  KGetLocalTime(LongInt(@T[0]));
  Result := IStr(T[0]) + '-' + Two(T[1]) + '-' + Two(T[3]) + ' ' + Two(T[4]) + ':' + Two(T[5]) + ':' + Two(T[6]);
{$ELSE}
  Ms := UnixMs;
  Days := Ms Div 86400000;
  Rem := Ms Mod 86400000;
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
  Result := IStr(Y) + '-' + Two(M) + '-' + Two(D) + ' ' + Two(Rem Div 3600000) + ':' +
    Two((Rem Div 60000) Mod 60) + ':' + Two((Rem Div 1000) Mod 60);
{$ENDIF}
End;

{ taille lisible (conda) : 35 KB, 1.2 MB }
Function HumanSize(N : Int64) : AnsiString;
Var T : Int64;
Begin
  If N < 1024 Then Result := IStr(N) + ' B'
  Else If N < 1024 * 1024 Then Result := IStr((N + 512) Div 1024) + ' KB'
  Else
  Begin
    T := (N * 10 + 524288) Div 1048576;
    Result := IStr(T Div 10) + '.' + IStr(T Mod 10) + ' MB';
  End;
End;

{ glob simple : * et ? }
Function GlobMatch(Const Pat, S : AnsiString) : Boolean;
Var P, Q, StarP, StarQ : LongInt;
Begin
  P := 1; Q := 1; StarP := 0; StarQ := 0;
  While Q <= Length(S) Do
  Begin
    If (P <= Length(Pat)) And ((Pat[P] = '?') Or (Pat[P] = S[Q])) Then
    Begin
      Inc(P); Inc(Q);
    End
    Else If (P <= Length(Pat)) And (Pat[P] = '*') Then
    Begin
      StarP := P; StarQ := Q;
      Inc(P);
    End
    Else If StarP > 0 Then
    Begin
      P := StarP + 1;
      Inc(StarQ);
      Q := StarQ;
    End
    Else
    Begin
      Result := False;
      Exit;
    End;
  End;
  While (P <= Length(Pat)) And (Pat[P] = '*') Do Inc(P);
  Result := P > Length(Pat);
End;

{ chemin d'OS2-Zero sans la lettre d'unite (PYTHONPATH de PYTHON3) }
Function DriveLess(Const P : AnsiString) : AnsiString;
Begin
  Result := P;
{$IFDEF OS2PC}
  If (Length(Result) >= 2) And (Result[2] = ':') Then Delete(Result, 1, 2);
{$ENDIF}
End;

Function SameText(Const A, B : AnsiString) : Boolean;
Begin
  Result := LowerS(A) = LowerS(B);
End;

{ chemins egaux (OS2-Zero : sans tenir compte de la casse) }
Function SamePath(Const A, B : AnsiString) : Boolean;
Var X, Y : AnsiString;
Begin
  X := ToNative(A); Y := ToNative(B);
  While (Length(X) > 3) And IsSep(X[Length(X)]) Do Delete(X, Length(X), 1);
  While (Length(Y) > 3) And IsSep(Y[Length(Y)]) Do Delete(Y, Length(Y), 1);
  If IS_OS2 Then Result := LowerS(X) = LowerS(Y) Else Result := X = Y;
End;

{ liste Python ['a', 'b'] (textes) }
Function PyList(Const A : TStrArr) : AnsiString;
Var K : LongInt;
Begin
  Result := '[';
  For K := 0 To High(A) Do
  Begin
    If K > 0 Then Result := Result + ', ';
    Result := Result + '''' + A[K] + '''';
  End;
  Result := Result + ']';
End;

{ lit une liste Python ['a', "b"] }
Function ParsePyList(Const S : AnsiString) : TStrArr;
Var K : LongInt; Q : Char; Cur : AnsiString; InQ : Boolean;
Begin
  SetLength(Result, 0);
  InQ := False; Q := ''''; Cur := '';
  For K := 1 To Length(S) Do
  Begin
    If InQ Then
    Begin
      If S[K] = Q Then
      Begin
        AddStr(Result, Cur);
        Cur := '';
        InQ := False;
      End
      Else Cur := Cur + S[K];
    End
    Else If (S[K] = '''') Or (S[K] = '"') Then
    Begin
      InQ := True; Q := S[K];
    End;
  End;
End;


{ ==================================================================== }
{ Partie 8 - Versions PEP 440 et specifications de version              }
{ ==================================================================== }
{ Une version PEP 440 : [N!]N(.N)*[(a|b|rc)N][.postN][.devN][+local].
  Formes tolerees et normalisees comme packaging.version : majuscules,
  "v" en tete, alpha/beta/c/pre/preview, separateurs - _ . facultatifs,
  numeros implicites (1.0a = 1.0a0), post implicite (1.0-1 = 1.0.post1),
  r et rev pour post. Ordre : epoque, publication (zeros finals ignores),
  puis dev seul < a < b < rc < finale < post, dev avant sa version, local
  apres. }

Type
  TI64Arr = Array Of Int64;
  TVer = Record
    Ok : Boolean;
    Epoch : Int64;
    Rel : TI64Arr;
    PreK : LongInt;          { 0 : aucune, 1 : a, 2 : b, 3 : rc }
    PreN : Int64;
    Post : Int64;            { -1 : aucune }
    Dev : Int64;             { -1 : aucune }
    Local : AnsiString;      { normalisee : minuscules, segments separes par . }
  End;

Function VIsDig(C : Char) : Boolean;
Begin
  Result := (C >= '0') And (C <= '9');
End;

{ lit un nombre en S[P..] ; -1 s'il n'y en a pas }
Function VNum(Const S : AnsiString; Var P : LongInt) : Int64;
Begin
  If (P > Length(S)) Or Not VIsDig(S[P]) Then
  Begin
    Result := -1;
    Exit;
  End;
  Result := 0;
  While (P <= Length(S)) And VIsDig(S[P]) Do
  Begin
    If Result < 100000000000000 Then Result := Result * 10 + Ord(S[P]) - 48;
    Inc(P);
  End;
End;

Function VWord(Const S : AnsiString; Var P : LongInt; Const W : AnsiString) : Boolean;
Begin
  Result := Copy(S, P, Length(W)) = W;
  If Result Then P := P + Length(W);
End;

Function VSepAt(Const S : AnsiString; P : LongInt) : Boolean;
Begin
  Result := (P <= Length(S)) And ((S[P] = '.') Or (S[P] = '-') Or (S[P] = '_'));
End;

Function VParse(Const S0 : AnsiString; Var V : TVer) : Boolean;
Var S, L : AnsiString; P, Q, N : LongInt; X : Int64;
Begin
  V.Ok := False; V.Epoch := 0; SetLength(V.Rel, 0); V.PreK := 0; V.PreN := 0;
  V.Post := -1; V.Dev := -1; V.Local := '';
  Result := False;
  S := LowerS(TrimS(S0));
  If S = '' Then Exit;
  P := 1;
  If S[1] = 'v' Then P := 2;
  { epoque }
  Q := P;
  X := VNum(S, Q);
  If (X >= 0) And (Q <= Length(S)) And (S[Q] = '!') Then
  Begin
    V.Epoch := X;
    P := Q + 1;
  End;
  { publication }
  X := VNum(S, P);
  If X < 0 Then Exit;
  N := 1;
  SetLength(V.Rel, 1);
  V.Rel[0] := X;
  While (P < Length(S)) And (S[P] = '.') And VIsDig(S[P + 1]) Do
  Begin
    Inc(P);
    X := VNum(S, P);
    SetLength(V.Rel, N + 1);
    V.Rel[N] := X;
    Inc(N);
  End;
  { pre-version }
  Q := P;
  If VSepAt(S, Q) Then Inc(Q);
  If VWord(S, Q, 'alpha') Then V.PreK := 1
  Else If VWord(S, Q, 'a') Then V.PreK := 1
  Else If VWord(S, Q, 'beta') Then V.PreK := 2
  Else If VWord(S, Q, 'b') Then V.PreK := 2
  Else If VWord(S, Q, 'preview') Then V.PreK := 3
  Else If VWord(S, Q, 'pre') Then V.PreK := 3
  Else If VWord(S, Q, 'rc') Then V.PreK := 3
  Else If VWord(S, Q, 'c') Then V.PreK := 3;
  If V.PreK > 0 Then
  Begin
    If VSepAt(S, Q) And (Q < Length(S)) And VIsDig(S[Q + 1]) Then Inc(Q);
    X := VNum(S, Q);
    If X < 0 Then X := 0;
    V.PreN := X;
    P := Q;
  End;
  { post-version }
  Q := P;
  If (Q < Length(S)) And (S[Q] = '-') And VIsDig(S[Q + 1]) Then
  Begin
    Inc(Q);
    V.Post := VNum(S, Q);
    P := Q;
  End
  Else
  Begin
    If VSepAt(S, Q) Then Inc(Q);
    If VWord(S, Q, 'post') Or VWord(S, Q, 'rev') Or VWord(S, Q, 'r') Then
    Begin
      If VSepAt(S, Q) And (Q < Length(S)) And VIsDig(S[Q + 1]) Then Inc(Q);
      X := VNum(S, Q);
      If X < 0 Then X := 0;
      V.Post := X;
      P := Q;
    End;
  End;
  { dev }
  Q := P;
  If VSepAt(S, Q) Then Inc(Q);
  If VWord(S, Q, 'dev') Then
  Begin
    If VSepAt(S, Q) And (Q < Length(S)) And VIsDig(S[Q + 1]) Then Inc(Q);
    X := VNum(S, Q);
    If X < 0 Then X := 0;
    V.Dev := X;
    P := Q;
  End;
  { local }
  If (P <= Length(S)) And (S[P] = '+') Then
  Begin
    L := Copy(S, P + 1, Length(S));
    If L = '' Then Exit;
    For Q := 1 To Length(L) Do
      If (L[Q] = '-') Or (L[Q] = '_') Then L[Q] := '.'
      Else If Not (VIsDig(L[Q]) Or ((L[Q] >= 'a') And (L[Q] <= 'z')) Or (L[Q] = '.')) Then Exit;
    If (L[1] = '.') Or (L[Length(L)] = '.') Or (Pos('..', L) > 0) Then Exit;
    V.Local := L;
    P := Length(S) + 1;
  End;
  If P <= Length(S) Then Exit;
  V.Ok := True;
  Result := True;
End;

{ forme normalisee (str(Version(...))) }
Function VNormV(Const V : TVer) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  If V.Epoch <> 0 Then Result := IStr(V.Epoch) + '!';
  For K := 0 To High(V.Rel) Do
  Begin
    If K > 0 Then Result := Result + '.';
    Result := Result + IStr(V.Rel[K]);
  End;
  Case V.PreK Of
    1 : Result := Result + 'a' + IStr(V.PreN);
    2 : Result := Result + 'b' + IStr(V.PreN);
    3 : Result := Result + 'rc' + IStr(V.PreN);
  End;
  If V.Post >= 0 Then Result := Result + '.post' + IStr(V.Post);
  If V.Dev >= 0 Then Result := Result + '.dev' + IStr(V.Dev);
  If V.Local <> '' Then Result := Result + '+' + V.Local;
End;

Function VNorm(Const S : AnsiString) : AnsiString;
Var V : TVer;
Begin
  If VParse(S, V) Then Result := VNormV(V) Else Result := S;
End;

Function VValid(Const S : AnsiString) : Boolean;
Var V : TVer;
Begin
  Result := VParse(S, V);
End;

Function VIsPreV(Const V : TVer) : Boolean;
Begin
  Result := (V.PreK > 0) Or (V.Dev >= 0);
End;

Function VIsPre(Const S : AnsiString) : Boolean;
Var V : TVer;
Begin
  Result := VParse(S, V) And VIsPreV(V);
End;

Function CmpI64(A, B : Int64) : LongInt;
Begin
  If A < B Then Result := -1 Else If A > B Then Result := 1 Else Result := 0;
End;

{ compare deux segments locaux (entiers > chaines) }
Function VCmpLocal(Const A, B : AnsiString) : LongInt;
Var X, Y : TStrArr; K : LongInt; NA, NB : Int64; IA, IB : Boolean;
Begin
  If A = B Then
  Begin
    Result := 0;
    Exit;
  End;
  If A = '' Then
  Begin
    Result := -1;
    Exit;
  End;
  If B = '' Then
  Begin
    Result := 1;
    Exit;
  End;
  X := SplitStr(A, '.');
  Y := SplitStr(B, '.');
  K := 0;
  While (K <= High(X)) And (K <= High(Y)) Do
  Begin
    IA := ParseInt(X[K], NA);
    IB := ParseInt(Y[K], NB);
    If IA And IB Then Result := CmpI64(NA, NB)
    Else If IA Then Result := 1
    Else If IB Then Result := -1
    Else If X[K] < Y[K] Then Result := -1
    Else If X[K] > Y[K] Then Result := 1
    Else Result := 0;
    If Result <> 0 Then Exit;
    Inc(K);
  End;
  Result := CmpI64(Length(X), Length(Y));
End;

Function VCmpRel(Const A, B : TVer) : LongInt;
Var K, N : LongInt; X, Y : Int64;
Begin
  Result := CmpI64(A.Epoch, B.Epoch);
  If Result <> 0 Then Exit;
  N := Length(A.Rel);
  If Length(B.Rel) > N Then N := Length(B.Rel);
  For K := 0 To N - 1 Do
  Begin
    If K <= High(A.Rel) Then X := A.Rel[K] Else X := 0;
    If K <= High(B.Rel) Then Y := B.Rel[K] Else Y := 0;
    Result := CmpI64(X, Y);
    If Result <> 0 Then Exit;
  End;
End;

Procedure VPreKey(Const V : TVer; Var K1 : LongInt; Var K2 : Int64);
Begin
  If (V.PreK = 0) And (V.Post < 0) And (V.Dev >= 0) Then
  Begin
    K1 := 0; K2 := 0;
  End
  Else If V.PreK = 0 Then
  Begin
    K1 := 4; K2 := 0;
  End
  Else
  Begin
    K1 := V.PreK; K2 := V.PreN;
  End;
End;

{ comparaison PEP 440 ; WithLocal : tenir compte du segment local }
Function VCmpVX(Const A, B : TVer; WithLocal : Boolean) : LongInt;
Var A1, B1 : LongInt; A2, B2, DA, DB : Int64;
Begin
  Result := VCmpRel(A, B);
  If Result <> 0 Then Exit;
  VPreKey(A, A1, A2);
  VPreKey(B, B1, B2);
  Result := CmpI64(A1, B1);
  If Result = 0 Then Result := CmpI64(A2, B2);
  If Result <> 0 Then Exit;
  Result := CmpI64(A.Post, B.Post);
  If Result <> 0 Then Exit;
  If A.Dev < 0 Then DA := Int64(1000000000) * 1000000 Else DA := A.Dev;
  If B.Dev < 0 Then DB := Int64(1000000000) * 1000000 Else DB := B.Dev;
  Result := CmpI64(DA, DB);
  If (Result = 0) And WithLocal Then Result := VCmpLocal(A.Local, B.Local);
End;

{ compare deux versions (chaines) ; une version invalide passe apres les
  versions valides et se compare comme texte }
Function VCmp(Const A, B : AnsiString) : LongInt;
Var X, Y : TVer; OA, OB : Boolean;
Begin
  OA := VParse(A, X);
  OB := VParse(B, Y);
  If OA And OB Then Result := VCmpVX(X, Y, True)
  Else If OA Then Result := 1
  Else If OB Then Result := -1
  Else If A < B Then Result := -1
  Else If A > B Then Result := 1
  Else Result := 0;
End;

{ publication de B prefixe de celle de A (Count premiers nombres ; A
  complete par des zeros) }
Function VRelPrefix(Const A, B : TVer; Count : LongInt) : Boolean;
Var K : LongInt; X : Int64;
Begin
  Result := A.Epoch = B.Epoch;
  If Not Result Then Exit;
  For K := 0 To Count - 1 Do
  Begin
    If K <= High(A.Rel) Then X := A.Rel[K] Else X := 0;
    If K > High(B.Rel) Then Break;
    If X <> B.Rel[K] Then
    Begin
      Result := False;
      Exit;
    End;
  End;
End;

{ une clause de specification (Op Ver) contient-elle la version C ? }
Function SpecItemMatch(Const Op, SV, Cand : AnsiString) : Boolean;
Var C, V : TVer; Pfx : AnsiString; N : LongInt;
Begin
  Result := False;
  If Op = '===' Then
  Begin
    Result := LowerS(TrimS(Cand)) = LowerS(TrimS(SV));
    Exit;
  End;
  If Not VParse(Cand, C) Then Exit;
  If ((Op = '==') Or (Op = '!=')) And EndsWith(SV, '.*') Then
  Begin
    Pfx := Copy(SV, 1, Length(SV) - 2);
    If Not VParse(Pfx, V) Then Exit;
    Result := VRelPrefix(C, V, Length(V.Rel));
    If Result And ((V.PreK > 0) Or (V.Post >= 0) Or (V.Dev >= 0)) Then
      Result := (VCmpRel(C, V) = 0) And (C.PreK = V.PreK) And ((V.PreK = 0) Or (C.PreN = V.PreN)) And
        ((V.Post < 0) Or (C.Post = V.Post));
    If Op = '!=' Then Result := Not Result;
    Exit;
  End;
  If Not VParse(SV, V) Then Exit;
  If (Op = '==') Or (Op = '!=') Then
  Begin
    If V.Local = '' Then Result := VCmpVX(C, V, False) = 0
    Else Result := VCmpVX(C, V, True) = 0;
    If Op = '!=' Then Result := Not Result;
  End
  Else If Op = '~=' Then
  Begin
    N := Length(V.Rel);
    If N < 2 Then Exit;
    Result := (VCmpVX(C, V, False) >= 0) And VRelPrefix(C, V, N - 1);
  End
  Else If Op = '<=' Then Result := VCmpVX(C, V, False) <= 0
  Else If Op = '>=' Then Result := VCmpVX(C, V, False) >= 0
  Else If Op = '<' Then
  Begin
    Result := VCmpVX(C, V, False) < 0;
    { <V exclut les pre-versions de V, sauf si V en est une }
    If Result And Not VIsPreV(V) And VIsPreV(C) And (VCmpRel(C, V) = 0) Then Result := False;
  End
  Else If Op = '>' Then
  Begin
    Result := VCmpVX(C, V, False) > 0;
    { >V exclut les post-versions et les versions locales de V }
    If Result And (V.Post < 0) And (C.Post >= 0) And (VCmpRel(C, V) = 0) Then Result := False;
    If Result And (C.Local <> '') And (VCmpRel(C, V) = 0) And (C.PreK = V.PreK) And (C.Post = V.Post) And (C.Dev = V.Dev) Then Result := False;
  End;
End;

{ decoupe une specification (">=1.0, <2") en clauses ; False si invalide }
Function SpecSplit(Const Spec : AnsiString; Var Ops, Vers : TStrArr) : Boolean;
Var Parts : TStrArr; K, J : LongInt; T, O : AnsiString;
Begin
  Result := True;
  SetLength(Ops, 0);
  SetLength(Vers, 0);
  Parts := SplitStr(Spec, ',');
  For K := 0 To High(Parts) Do
  Begin
    T := TrimS(Parts[K]);
    If T = '' Then Continue;
    J := 1;
    While (J <= Length(T)) And (T[J] In ['=', '!', '<', '>', '~']) Do Inc(J);
    O := Copy(T, 1, J - 1);
    If (O <> '==') And (O <> '!=') And (O <> '<=') And (O <> '>=') And (O <> '<') And (O <> '>') And
       (O <> '~=') And (O <> '===') Then
    Begin
      Result := False;
      Exit;
    End;
    T := TrimS(Copy(T, J, Length(T)));
    If T = '' Then
    Begin
      Result := False;
      Exit;
    End;
    If (O <> '===') And Not (VValid(T) Or (((O = '==') Or (O = '!=')) And EndsWith(T, '.*') And VValid(Copy(T, 1, Length(T) - 2)))) Then
    Begin
      Result := False;
      Exit;
    End;
    AddStr(Ops, O);
    AddStr(Vers, T);
  End;
End;

{ la specification nomme-t-elle une pre-version (elle les autorise alors) ? }
Function SpecHasPre(Const Spec : AnsiString) : Boolean;
Var Ops, Vers : TStrArr; K : LongInt; T : AnsiString;
Begin
  Result := False;
  If Not SpecSplit(Spec, Ops, Vers) Then Exit;
  For K := 0 To High(Ops) Do
  Begin
    T := Vers[K];
    If EndsWith(T, '.*') Then T := Copy(T, 1, Length(T) - 2);
    If (Ops[K] <> '!=') And VIsPre(T) Then Result := True;
  End;
End;

{ la version Cand satisfait-elle toutes les clauses (sans filtrer les
  pre-versions) ? }
Function SpecMatch(Const Spec, Cand : AnsiString) : Boolean;
Var Ops, Vers : TStrArr; K : LongInt;
Begin
  Result := False;
  If Not SpecSplit(Spec, Ops, Vers) Then Exit;
  For K := 0 To High(Ops) Do
    If Not SpecItemMatch(Ops[K], Vers[K], Cand) Then Exit;
  Result := True;
End;

{ forme canonique d'une specification (comme str(SpecifierSet)) :
  clauses triees, sans espaces }
Function SpecText(Const Spec : AnsiString) : AnsiString;
Var Ops, Vers, L : TStrArr; K, J : LongInt; T : AnsiString;
Begin
  Result := '';
  If Not SpecSplit(Spec, Ops, Vers) Then
  Begin
    Result := TrimS(Spec);
    Exit;
  End;
  SetLength(L, 0);
  For K := 0 To High(Ops) Do AddStr(L, Ops[K] + Vers[K]);
  For K := 1 To High(L) Do
  Begin
    T := L[K];
    J := K - 1;
    While (J >= 0) And (L[J] > T) Do
    Begin
      L[J + 1] := L[J];
      Dec(J);
    End;
    L[J + 1] := T;
  End;
  Result := JoinStr(L, ',');
End;

{ ==================================================================== }
{ Partie 9 - Noms, marqueurs d'environnement (PEP 508) et exigences     }
{ ==================================================================== }

Var
  PyVer : AnsiString;          { 3.8 (ou --python-version) }
  PyFull : AnsiString;         { 3.8.20 }
  MarkErr : AnsiString;

{ nom normalise (PEP 503) : minuscules, suites de - _ . -> - }
Function NormName(Const S : AnsiString) : AnsiString;
Var K : LongInt; Sep : Boolean;
Begin
  Result := '';
  Sep := False;
  For K := 1 To Length(S) Do
    If (S[K] = '-') Or (S[K] = '_') Or (S[K] = '.') Then Sep := True
    Else
    Begin
      If Sep And (Result <> '') Then Result := Result + '-';
      Sep := False;
      If (S[K] >= 'A') And (S[K] <= 'Z') Then Result := Result + Chr(Ord(S[K]) + 32)
      Else Result := Result + S[K];
    End;
End;

{ nom de fichier d'une distribution (dist-info, wheel) : - et . -> _ }
Function FileSafeName(Const S : AnsiString) : AnsiString;
Begin
  Result := ReplaceChar(ReplaceChar(S, '-', '_'), '.', '_');
End;

Function IsNameCh(C : Char) : Boolean;
Begin
  Result := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
    (C = '-') Or (C = '_') Or (C = '.');
End;

{ valeur d'une variable de marqueur (environnement d'OS2-Zero : PYTHON3
  se presente comme un CPython 3.8 sous win32, comme sous Windows) }
Function MarkVar(Const N : AnsiString; Const Extra : AnsiString; Var Ok : Boolean) : AnsiString;
Begin
  Ok := True;
  If N = 'python_version' Then Result := PyVer
  Else If N = 'python_full_version' Then Result := PyFull
  Else If (N = 'os_name') Or (N = 'os.name') Then Result := 'nt'
  Else If (N = 'sys_platform') Or (N = 'sys.platform') Then Result := 'win32'
  Else If N = 'platform_system' Then Result := 'Windows'
  Else If (N = 'platform_machine') Or (N = 'platform.machine') Then Result := 'x86'
  Else If N = 'platform_release' Then Result := ''
  Else If (N = 'platform_version') Or (N = 'platform.version') Then Result := ''
  Else If (N = 'platform_python_implementation') Or (N = 'platform.python_implementation') Or
          (N = 'python_implementation') Then Result := 'CPython'
  Else If N = 'implementation_name' Then Result := 'cpython'
  Else If N = 'implementation_version' Then Result := PyFull
  Else If N = 'extra' Then Result := Extra
  Else
  Begin
    Ok := False;
    Result := '';
  End;
End;

Function IsVersionVar(Const N : AnsiString) : Boolean;
Begin
  Result := (N = 'python_version') Or (N = 'python_full_version') Or (N = 'implementation_version') Or
    (N = 'platform_release');
End;

{ ---- analyse lexicale d'un marqueur ---- }

Var
  MkTok : TStrArr;     { jetons ; une chaine garde un guillemet " en tete }
  MkPos : LongInt;

Function MkLex(Const S : AnsiString) : Boolean;
Var P, Q : LongInt; C, Qc : Char;
Begin
  Result := False;
  SetLength(MkTok, 0);
  P := 1;
  While P <= Length(S) Do
  Begin
    C := S[P];
    If (C = ' ') Or (C = #9) Then
    Begin
      Inc(P);
      Continue;
    End;
    If (C = '(') Or (C = ')') Then
    Begin
      AddStr(MkTok, C);
      Inc(P);
    End
    Else If (C = '''') Or (C = '"') Then
    Begin
      Qc := C;
      Q := P + 1;
      While (Q <= Length(S)) And (S[Q] <> Qc) Do Inc(Q);
      If Q > Length(S) Then
      Begin
        MarkErr := 'guillemet non ferme';
        Exit;
      End;
      AddStr(MkTok, '"' + Copy(S, P + 1, Q - P - 1));
      P := Q + 1;
    End
    Else If C In ['=', '!', '<', '>', '~'] Then
    Begin
      Q := P;
      While (Q <= Length(S)) And (S[Q] In ['=', '!', '<', '>', '~']) Do Inc(Q);
      AddStr(MkTok, Copy(S, P, Q - P));
      P := Q;
    End
    Else If IsNameCh(C) Then
    Begin
      Q := P;
      While (Q <= Length(S)) And IsNameCh(S[Q]) Do Inc(Q);
      AddStr(MkTok, Copy(S, P, Q - P));
      P := Q;
    End
    Else
    Begin
      MarkErr := 'caractere inattendu : ' + C;
      Exit;
    End;
  End;
  Result := True;
End;

Function MkPeek : AnsiString;
Begin
  If MkPos <= High(MkTok) Then Result := MkTok[MkPos] Else Result := '';
End;

{ valeur d'un operande : variable ou chaine }
Function MkValue(Const T, Extra : AnsiString; Var IsVar : Boolean; Var Ok : Boolean) : AnsiString;
Begin
  Ok := True;
  IsVar := False;
  If (T <> '') And (T[1] = '"') Then Result := Copy(T, 2, Length(T))
  Else
  Begin
    IsVar := True;
    Result := MarkVar(T, Extra, Ok);
    If Not Ok Then MarkErr := 'variable de marqueur inconnue : ' + T;
  End;
End;

Function MkCompare(Const L, Op, R : AnsiString; VerVar, IsExtra : Boolean) : Boolean;
Var A, B : AnsiString;
Begin
  A := L; B := R;
  If IsExtra Then
  Begin
    A := NormName(A);
    B := NormName(B);
  End;
  If Op = 'in' Then
  Begin
    Result := Pos(A, B) > 0;
    Exit;
  End;
  If Op = 'not in' Then
  Begin
    Result := Pos(A, B) = 0;
    Exit;
  End;
  { comparaison de versions quand les deux cotes en sont (packaging) }
  If (Op <> '===') And VValid(A) And (VValid(B) Or (((Op = '==') Or (Op = '!=')) And EndsWith(B, '.*'))) And
     (VerVar Or ((Op <> '==') And (Op <> '!='))) Then
  Begin
    Result := SpecItemMatch(Op, B, A);
    Exit;
  End;
  If (Op = '==') Or (Op = '===') Then Result := A = B
  Else If Op = '!=' Then Result := A <> B
  Else If Op = '<' Then Result := A < B
  Else If Op = '<=' Then Result := A <= B
  Else If Op = '>' Then Result := A > B
  Else If Op = '>=' Then Result := A >= B
  Else Result := False;
End;

Function MkOr(Const Extra : AnsiString; Var Ok : Boolean) : Boolean; Forward;

Function MkAtom(Const Extra : AnsiString; Var Ok : Boolean) : Boolean;
Var Op, TL, TR, VL, VR : AnsiString; IL, IR, O1, O2 : Boolean;
Begin
  Result := False;
  If MkPeek = '(' Then
  Begin
    Inc(MkPos);
    Result := MkOr(Extra, Ok);
    If Not Ok Then Exit;
    If MkPeek <> ')' Then
    Begin
      Ok := False;
      MarkErr := 'parenthese fermante attendue';
      Exit;
    End;
    Inc(MkPos);
    Exit;
  End;
  TL := MkPeek;
  Inc(MkPos);
  Op := MkPeek;
  Inc(MkPos);
  If Op = 'not' Then
  Begin
    If MkPeek <> 'in' Then
    Begin
      Ok := False;
      MarkErr := '"in" attendu apres "not"';
      Exit;
    End;
    Inc(MkPos);
    Op := 'not in';
  End;
  If (Op <> 'in') And (Op <> 'not in') And (Op <> '==') And (Op <> '!=') And (Op <> '<') And (Op <> '<=') And
     (Op <> '>') And (Op <> '>=') And (Op <> '~=') And (Op <> '===') Then
  Begin
    Ok := False;
    MarkErr := 'operateur de marqueur invalide : ' + Op;
    Exit;
  End;
  TR := MkPeek;
  Inc(MkPos);
  If (TL = '') Or (TR = '') Or (TL = '(') Or (TR = ')') Then
  Begin
    Ok := False;
    MarkErr := 'marqueur incomplet';
    Exit;
  End;
  VL := MkValue(TL, Extra, IL, O1);
  VR := MkValue(TR, Extra, IR, O2);
  If Not (O1 And O2) Then
  Begin
    Ok := False;
    Exit;
  End;
  Result := MkCompare(VL, Op, VR, (IL And IsVersionVar(TL)) Or (IR And IsVersionVar(TR)),
    (IL And (TL = 'extra')) Or (IR And (TR = 'extra')));
End;

Function MkAnd(Const Extra : AnsiString; Var Ok : Boolean) : Boolean;
Var B : Boolean;
Begin
  Result := MkAtom(Extra, Ok);
  While Ok And (MkPeek = 'and') Do
  Begin
    Inc(MkPos);
    B := MkAtom(Extra, Ok);
    Result := Result And B;
  End;
End;

Function MkOr(Const Extra : AnsiString; Var Ok : Boolean) : Boolean;
Var B : Boolean;
Begin
  Result := MkAnd(Extra, Ok);
  While Ok And (MkPeek = 'or') Do
  Begin
    Inc(MkPos);
    B := MkAnd(Extra, Ok);
    Result := Result Or B;
  End;
End;

{ evalue un marqueur ; Extra : valeur de la variable extra ('' : aucune) ;
  Ok faux : marqueur invalide (MarkErr) }
Function MarkerEvalX(Const M, Extra : AnsiString; Var Ok : Boolean) : Boolean;
Begin
  Result := True;
  Ok := True;
  MarkErr := '';
  If TrimS(M) = '' Then Exit;
  If Not MkLex(M) Then
  Begin
    Ok := False;
    Result := False;
    Exit;
  End;
  MkPos := 0;
  Result := MkOr(Extra, Ok);
  If Ok And (MkPos <= High(MkTok)) Then
  Begin
    Ok := False;
    MarkErr := 'jeton inattendu : ' + MkTok[MkPos];
  End;
  If Not Ok Then Result := False;
End;

Function MarkerEval(Const M, Extra : AnsiString) : Boolean;
Var Ok : Boolean;
Begin
  Result := MarkerEvalX(M, Extra, Ok);
End;

{ marqueur vrai sans extra ou pour une des extras demandees }
Function MarkerForExtras(Const M : AnsiString; Const Extras : TStrArr) : Boolean;
Var K : LongInt;
Begin
  Result := MarkerEval(M, '');
  If Result Then Exit;
  For K := 0 To High(Extras) Do
    If MarkerEval(M, Extras[K]) Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ ---- exigences (PEP 508) : nom[extras] spec ; marqueur, nom @ url ---- }

Type
  TReq = Record
    Ok : Boolean;
    Err : AnsiString;
    Name : AnsiString;       { tel qu'ecrit }
    Key : AnsiString;        { normalise }
    Extras : TStrArr;        { normalisees }
    Spec : AnsiString;       { clauses sans espaces : >=1,<2 }
    Url : AnsiString;        { nom @ url }
    Marker : AnsiString;
    Text : AnsiString;
    Hashes : TStrArr;        { --hash=sha256:... d'un fichier d'exigences }
  End;

Function ReqParse(Const S0 : AnsiString) : TReq;
Var S, M, Rest, X : AnsiString; P, Q, K, At : LongInt; Ops, Vers, Ex : TStrArr; InQ, MOk : Boolean; Qc : Char;
Begin
  Result.Ok := False; Result.Err := ''; Result.Name := ''; Result.Key := ''; Result.Spec := '';
  Result.Url := ''; Result.Marker := ''; SetLength(Result.Extras, 0); SetLength(Result.Hashes, 0);
  Result.Text := TrimS(S0);
  S := Result.Text;
  { marqueur : premier ; hors guillemets (forme url : " ;") }
  P := 0;
  At := Pos('@', S);
  InQ := False; Qc := '"';
  For K := 1 To Length(S) Do
  Begin
    If InQ Then
    Begin
      If S[K] = Qc Then InQ := False;
    End
    Else If (S[K] = '"') Or (S[K] = '''') Then
    Begin
      InQ := True; Qc := S[K];
    End
    Else If S[K] = ';' Then
      If (At = 0) Or (At > K) Or ((K > 1) And ((S[K - 1] = ' ') Or (S[K - 1] = #9))) Then
      Begin
        P := K;
        Break;
      End;
  End;
  If P > 0 Then
  Begin
    M := TrimS(Copy(S, P + 1, Length(S)));
    S := TrimS(Copy(S, 1, P - 1));
    Result.Marker := M;
    MarkerEvalX(M, '', MOk);
    If Not MOk Then
    Begin
      Result.Err := 'marqueur invalide : ' + MarkErr;
      Exit;
    End;
  End;
  P := 1;
  While (P <= Length(S)) And IsNameCh(S[P]) Do Inc(P);
  Result.Name := Copy(S, 1, P - 1);
  If (Result.Name = '') Or Not (Result.Name[1] In ['A'..'Z', 'a'..'z', '0'..'9']) Then
  Begin
    Result.Err := 'nom de projet attendu';
    Exit;
  End;
  Result.Key := NormName(Result.Name);
  Rest := TrimS(Copy(S, P, Length(S)));
  If (Rest <> '') And (Rest[1] = '[') Then
  Begin
    Q := Pos(']', Rest);
    If Q = 0 Then
    Begin
      Result.Err := 'crochet fermant attendu';
      Exit;
    End;
    Ex := SplitStr(Copy(Rest, 2, Q - 2), ',');
    For K := 0 To High(Ex) Do
    Begin
      X := TrimS(Ex[K]);
      If X <> '' Then AddUnique(Result.Extras, NormName(X));
    End;
    Rest := TrimS(Copy(Rest, Q + 1, Length(Rest)));
  End;
  If (Rest <> '') And (Rest[1] = '@') Then
  Begin
    Result.Url := TrimS(Copy(Rest, 2, Length(Rest)));
    If Result.Url = '' Then
    Begin
      Result.Err := 'adresse attendue apres @';
      Exit;
    End;
    Result.Ok := True;
    Exit;
  End;
  If (Rest <> '') And (Rest[1] = '(') Then
  Begin
    If Rest[Length(Rest)] <> ')' Then
    Begin
      Result.Err := 'parenthese fermante attendue';
      Exit;
    End;
    Rest := TrimS(Copy(Rest, 2, Length(Rest) - 2));
  End;
  If Rest <> '' Then
  Begin
    If Not SpecSplit(Rest, Ops, Vers) Then
    Begin
      Result.Err := 'specification de version invalide : ' + Rest;
      Exit;
    End;
    X := '';
    For K := 0 To High(Ops) Do
    Begin
      If X <> '' Then X := X + ',';
      X := X + Ops[K] + Vers[K];
    End;
    Result.Spec := X;
  End;
  Result.Ok := True;
End;

{ texte d'une exigence a la facon de pip : nom[extras]spec }
Function ReqStr(Const R : TReq) : AnsiString;
Begin
  Result := R.Name;
  If Length(R.Extras) > 0 Then Result := Result + '[' + JoinStr(R.Extras, ',') + ']';
  If R.Url <> '' Then Result := Result + ' @ ' + R.Url
  Else Result := Result + SpecText(R.Spec);
End;

{ ==================================================================== }
{ Partie 10 - Messages, ligne de commande, configuration (pip.ini) et   }
{             emplacements                                              }
{ ==================================================================== }

Var
  ExitCode0 : LongInt;
  VerboseN : LongInt;          { -v (cumulable) }
  QuietN : LongInt;            { -q (cumulable) }
  CmdName : AnsiString;        { commande (install, list...) }
  OptKeys, OptVals : TStrArr;  { options (nom long sans --) }
  PosArgs : TStrArr;           { arguments positionnels }
  BadOpt : AnsiString;         { option inconnue }

{ taille a la facon de pip (format_size) : 11.1 kB, 64 kB, 1.3 MB }
Function PipSize(N : Int64) : AnsiString;
Begin
  If N > 1000000 Then Result := IStr(N Div 1000000) + '.' + IStr((N Mod 1000000) Div 100000) + ' MB'
  Else If N > 10000 Then Result := IStr(N Div 1000) + ' kB'
  Else If N > 1000 Then Result := IStr(N Div 1000) + '.' + IStr((N Mod 1000) Div 100) + ' kB'
  Else Result := IStr(N) + ' bytes';
End;

{ message ordinaire (cache par -q) }
Procedure Info(Const S : AnsiString);
Begin
  If QuietN > 0 Then Exit;
  OutRaw(1, ConMsg(S) + #10);
End;

{ message de -v }
Procedure Dbg(Const S : AnsiString);
Begin
  If (VerboseN = 0) Or (QuietN > 0) Then Exit;
  OutRaw(1, ConMsg(S) + #10);
End;

Procedure Warn(Const S : AnsiString);
Begin
  If QuietN > 1 Then Exit;
  OutRaw(2, ConMsg('AVERTISSEMENT : ' + S) + #10);
End;

Procedure PipErr(Const S : AnsiString);
Begin
  If QuietN > 2 Then Exit;
  OutRaw(2, ConMsg('ERREUR : ' + S) + #10);
  If ExitCode0 = 0 Then ExitCode0 := 1;
End;

{ ---- options ---- }

{ options qui prennent une valeur }
Const
  VALUE_OPTS = ' requirement constraint target index-url extra-index-url find-links root prefix src ' +
    'upgrade-strategy dest python-version platform implementation abi log proxy retries timeout ' +
    'exists-action trusted-host cert client-cert cache-dir format path python report editor ' +
    'progress-bar root-user-action use-feature use-deprecated no-binary only-binary config-settings ' +
    'global-option keyring-provider wheel-dir exclude editable algorithm hash zero-dir build-option ';

Function TakesValue(Const K : AnsiString) : Boolean;
Begin
  Result := Pos(' ' + K + ' ', VALUE_OPTS) > 0;
End;

{ option courte -> nom long (selon la commande) }
Function ShortOpt(C : Char) : AnsiString;
Begin
  Result := '';
  Case C Of
    'h' : Result := 'help';
    'q' : Result := 'quiet';
    'v' : Result := 'verbose';
    'V' : Result := 'version';
    'r' : Result := 'requirement';
    'c' : Result := 'constraint';
    't' : Result := 'target';
    'i' : Result := 'index-url';
    'f' : If CmdName = 'show' Then Result := 'files' Else Result := 'find-links';
    'U' : Result := 'upgrade';
    'I' : Result := 'ignore-installed';
    'y' : Result := 'yes';
    'e' : Result := 'editable';
    'l' : Result := 'local';
    'o' : Result := 'outdated';
    'u' : Result := 'uptodate';
    'd' : Result := 'dest';
    'w' : Result := 'wheel-dir';
    'a' : Result := 'algorithm';
    'C' : Result := 'config-settings';
  End;
End;

Function ValueOpt(Const K : AnsiString) : Boolean;
Begin
  { pip list / freeze : -e est --editable sans valeur }
  If (K = 'editable') And ((CmdName = 'list') Or (CmdName = 'freeze')) Then Result := False
  Else Result := TakesValue(K);
End;

Procedure OptAdd(Const K, V : AnsiString);
Begin
  AddStr(OptKeys, K);
  AddStr(OptVals, V);
  If K = 'quiet' Then Inc(QuietN);
  If K = 'verbose' Then Inc(VerboseN);
End;

{ analyse les arguments A[From..] (options avant ou apres la commande) }
Procedure ParseArgs(Const A : TStrArr; From : LongInt);
Var K, J, P : LongInt; S, N, V, L : AnsiString; Rest : Boolean;
Begin
  Rest := False;
  K := From;
  While K <= High(A) Do
  Begin
    S := A[K];
    If Rest Or (S = '') Or (S = '-') Or (S[1] <> '-') Then
    Begin
      AddStr(PosArgs, S);
      Inc(K);
      Continue;
    End;
    If S = '--' Then
    Begin
      Rest := True;
      Inc(K);
      Continue;
    End;
    If Copy(S, 1, 2) = '--' Then
    Begin
      N := Copy(S, 3, Length(S));
      P := Pos('=', N);
      If P > 0 Then
      Begin
        V := Copy(N, P + 1, Length(N));
        N := LowerS(Copy(N, 1, P - 1));
        OptAdd(N, V);
      End
      Else
      Begin
        N := LowerS(N);
        If ValueOpt(N) Then
        Begin
          If K < High(A) Then
          Begin
            Inc(K);
            OptAdd(N, A[K]);
          End
          Else BadOpt := '--' + N + ' : valeur attendue';
        End
        Else OptAdd(N, '');
      End;
      Inc(K);
      Continue;
    End;
    { options courtes groupees : -qq, -Uq, -rfichier }
    J := 2;
    While J <= Length(S) Do
    Begin
      L := ShortOpt(S[J]);
      If L = '' Then
      Begin
        BadOpt := '-' + S[J];
        Break;
      End;
      If ValueOpt(L) Then
      Begin
        If J < Length(S) Then OptAdd(L, Copy(S, J + 1, Length(S)))
        Else If K < High(A) Then
        Begin
          Inc(K);
          OptAdd(L, A[K]);
        End
        Else BadOpt := '-' + S[J] + ' : valeur attendue';
        Break;
      End;
      OptAdd(L, '');
      Inc(J);
    End;
    Inc(K);
  End;
End;

Function OptHas(Const K : AnsiString) : Boolean;
Begin
  Result := IndexStr(OptKeys, K) >= 0;
End;

Function OptVal(Const K : AnsiString) : AnsiString;
Var J : LongInt;
Begin
  Result := '';
  For J := 0 To High(OptKeys) Do
    If OptKeys[J] = K Then Result := OptVals[J];
End;

Function OptAll(Const K : AnsiString) : TStrArr;
Var J : LongInt;
Begin
  SetLength(Result, 0);
  For J := 0 To High(OptKeys) Do
    If OptKeys[J] = K Then AddStr(Result, OptVals[J]);
End;

{ ---- fichiers de configuration (pip.ini) ---- }

Var
  CfgFileG, CfgFileU, CfgFileS : AnsiString;   { global, utilisateur, site }
  CfgSec, CfgKey, CfgVal, CfgFrom : TStrArr;   { valeurs lues (dans l'ordre) }

Function CfgNormKey(Const K : AnsiString) : AnsiString;
Begin
  Result := ReplaceChar(LowerS(TrimS(K)), '_', '-');
End;

{ lit un fichier INI ; les lignes indentees continuent la valeur }
Procedure IniParse(Const T, From : AnsiString; Var Sec, Key, Val, Fr : TStrArr);
Var L : TStrArr; K, P, Last : LongInt; S, Cur : AnsiString;
Begin
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  Cur := '';
  Last := -1;
  For K := 0 To High(L) Do
  Begin
    S := L[K];
    If TrimS(S) = '' Then Continue;
    If (TrimS(S)[1] = '#') Or (TrimS(S)[1] = ';') Then Continue;
    If ((S[1] = ' ') Or (S[1] = #9)) And (Last >= 0) Then
    Begin
      Val[Last] := TrimS(Val[Last] + #10 + TrimS(S));
      Continue;
    End;
    S := TrimS(S);
    If S[1] = '[' Then
    Begin
      P := Pos(']', S);
      If P = 0 Then P := Length(S) + 1;
      Cur := LowerS(TrimS(Copy(S, 2, P - 2)));
      Last := -1;
      Continue;
    End;
    P := Pos('=', S);
    If P = 0 Then P := Pos(':', S);
    If P = 0 Then Continue;
    AddStr(Sec, Cur);
    AddStr(Key, CfgNormKey(Copy(S, 1, P - 1)));
    AddStr(Val, TrimS(Copy(S, P + 1, Length(S))));
    AddStr(Fr, From);
    Last := High(Key);
  End;
End;

Procedure LoadConfig;
Var T, F : AnsiString;
Begin
  SetLength(CfgSec, 0); SetLength(CfgKey, 0); SetLength(CfgVal, 0); SetLength(CfgFrom, 0);
  If OptHas('isolated') Then Exit;
  F := GetEnvVar('PIP_CONFIG_FILE');
  If (F <> '') And ((LowerS(F) = 'nul') Or (F = '/dev/null')) Then Exit;
  T := '';
  If FileRead(CfgFileG, T) Then IniParse(T, CfgFileG, CfgSec, CfgKey, CfgVal, CfgFrom);
  If FileRead(CfgFileU, T) Then IniParse(T, CfgFileU, CfgSec, CfgKey, CfgVal, CfgFrom);
  If FileRead(CfgFileS, T) Then IniParse(T, CfgFileS, CfgSec, CfgKey, CfgVal, CfgFrom);
  If (F <> '') And FileRead(F, T) Then IniParse(T, F, CfgSec, CfgKey, CfgVal, CfgFrom);
End;

{ valeur de configuration d'une cle (variable PIP_..., puis section de la
  commande, puis [global]) ; Found : trouvee }
Function CfgLookup(Const K : AnsiString; Var Found : Boolean) : AnsiString;
Var J : LongInt; E : AnsiString;
Begin
  Result := '';
  Found := False;
  If Not OptHas('isolated') Then
  Begin
    E := 'PIP_' + UpperS(ReplaceChar(K, '-', '_'));
    If HasEnvVar(E) Then
    Begin
      Result := GetEnvVar(E);
      Found := True;
      Exit;
    End;
  End;
  For J := 0 To High(CfgKey) Do
    If (CfgKey[J] = K) And (CfgSec[J] = 'global') Then
    Begin
      Result := CfgVal[J];
      Found := True;
    End;
  For J := 0 To High(CfgKey) Do
    If (CfgKey[J] = K) And (CfgSec[J] = CmdName) And (CmdName <> '') Then
    Begin
      Result := CfgVal[J];
      Found := True;
    End;
End;

{ valeur effective : ligne de commande, puis configuration }
Function Setting(Const K : AnsiString) : AnsiString;
Var F : Boolean;
Begin
  If OptHas(K) Then Result := OptVal(K) Else Result := CfgLookup(K, F);
End;

Function IsTrue(Const V : AnsiString) : Boolean;
Var L : AnsiString;
Begin
  L := LowerS(TrimS(V));
  Result := (L = '1') Or (L = 'yes') Or (L = 'true') Or (L = 'on') Or (L = 'y');
End;

{ option sans valeur, ou cle de configuration vraie }
Function Flag(Const K : AnsiString) : Boolean;
Var F : Boolean; V : AnsiString;
Begin
  If OptHas(K) Then
  Begin
    Result := True;
    Exit;
  End;
  V := CfgLookup(K, F);
  Result := F And IsTrue(V);
End;

{ liste : valeurs de la ligne de commande puis de la configuration
  (separees par des blancs ou des fins de ligne) }
Function SettingList(Const K : AnsiString) : TStrArr;
Var F : Boolean; V : AnsiString; L : TStrArr; J : LongInt;
Begin
  Result := OptAll(K);
  V := CfgLookup(K, F);
  If F Then
  Begin
    L := SplitWords(ReplaceChar(V, #10, ' '));
    For J := 0 To High(L) Do AddUnique(Result, L[J]);
  End;
End;

{ ---- emplacements ---- }

Var
  PyPrefix : AnsiString;       { racine du Python (sys.prefix) }
  SiteDir : AnsiString;        { site-packages par defaut }
  ScriptsDir : AnsiString;
  AppDataDir : AnsiString;
  UserBase, UserSite, UserScripts : AnsiString;
  CacheRoot : AnsiString;
  ZeroDir : AnsiString;        { index local d'OS2-Zero (C:\PIPPKG) }
  InConda : Boolean;
  LiveCD : Boolean;
  PythonExe : AnsiString;      { interpreteur des scripts }
  PipExe : AnsiString;
  { schema d'installation de la commande en cours }
  InstSite, InstScripts, InstPrefix : AnsiString;
  TargetMode : Boolean;

Function PyTag : AnsiString;
Begin
  Result := ReplaceAll(PyVer, '.', '');
End;

Function NoTrail(Const P : AnsiString) : AnsiString;
Begin
  Result := P;
  While (Length(Result) > 3) And IsSep(Result[Length(Result)]) Do Delete(Result, Length(Result), 1);
End;

Function AbsPath(Const P : AnsiString) : AnsiString;
Begin
  If P = '' Then Result := ''
  Else Result := NoTrail(PathResolve(GetCwd, ToNative(P)));
End;

Procedure InitLocations;
Var H : AnsiString;
Begin
  InConda := False;
  PyPrefix := GetEnvVar('CONDA_PREFIX');
  If PyPrefix <> '' Then InConda := True;
{$IFDEF OS2PC}
  LiveCD := FileExists('C:\OS2BOOT');
  If PyPrefix = '' Then PyPrefix := GetEnvVar('PYTHONHOME');
  If PyPrefix = '' Then
    If LiveCD Then PyPrefix := 'D:\PYTHON38' Else PyPrefix := 'C:\PYTHON38';
  AppDataDir := GetEnvVar('APPDATA');
  If AppDataDir = '' Then
    If LiveCD Then AppDataDir := 'D:\APPDATA' Else AppDataDir := 'C:\APPDATA';
  ZeroDir := GetEnvVar('PIP_ZERO_DIR');
  If ZeroDir = '' Then ZeroDir := 'C:\PIPPKG';
  CfgFileG := 'C:\PIP\pip.ini';
{$ELSE}
  LiveCD := False;
  H := GetEnvVar('HOME');
  If H = '' Then H := '/tmp';
  If PyPrefix = '' Then PyPrefix := GetEnvVar('PIP_ZERO_PREFIX');
  If PyPrefix = '' Then PyPrefix := H + '/zeropip';
  AppDataDir := GetEnvVar('PIP_ZERO_APPDATA');
  If AppDataDir = '' Then AppDataDir := PyPrefix + '/AppData';
  ZeroDir := GetEnvVar('PIP_ZERO_DIR');
  CfgFileG := PyPrefix + '/etc/pip.ini';
{$ENDIF}
  H := '';
  PyPrefix := NoTrail(NormPath(ToNative(PyPrefix)));
  SiteDir := PyPrefix + DIRSEP + 'Lib' + DIRSEP + 'site-packages';
  ScriptsDir := PyPrefix + DIRSEP + 'Scripts';
  UserBase := GetEnvVar('PYTHONUSERBASE');
  If UserBase = '' Then UserBase := AppDataDir + DIRSEP + 'Python';
  UserSite := UserBase + DIRSEP + 'Python' + PyTag + DIRSEP + 'site-packages';
  UserScripts := UserBase + DIRSEP + 'Python' + PyTag + DIRSEP + 'Scripts';
  CfgFileU := AppDataDir + DIRSEP + 'pip' + DIRSEP + 'pip.ini';
  CfgFileS := PyPrefix + DIRSEP + 'pip.ini';
  H := GetEnvVar('LOCALAPPDATA');
  If H = '' Then H := AppDataDir;
  CacheRoot := H + DIRSEP + 'pip' + DIRSEP + 'Cache';
{$IFDEF OS2PC}
  PythonExe := GetEnvVar('PIP_PYTHON3');
  If PythonExe = '' Then
    If InConda And FileExists(PyPrefix + '\python.exe') Then PythonExe := PyPrefix + '\python.exe'
    Else PythonExe := 'C:\PYTHON3.EXE';
{$ELSE}
  PythonExe := GetEnvVar('PIP_PYTHON3');
  If PythonExe = '' Then PythonExe := WhichProg('python3');
  If PythonExe = '' Then PythonExe := '/usr/bin/python3';
{$ENDIF}
  PipExe := ExePath;
  InstSite := SiteDir;
  InstScripts := ScriptsDir;
  InstPrefix := PyPrefix;
  TargetMode := False;
End;

{ repertoire du cache (--cache-dir, PIP_CACHE_DIR, pip.ini) ; '' : desactive }
Function CacheDir : AnsiString;
Var V : AnsiString;
Begin
  If Flag('no-cache-dir') Then
  Begin
    Result := '';
    Exit;
  End;
  V := Setting('cache-dir');
  If (V <> '') And Not IsTrue(V) And (LowerS(V) <> 'false') And (LowerS(V) <> 'no') And (V <> '0') Then
    Result := AbsPath(V)
  Else If (V <> '') And ((LowerS(V) = 'false') Or (LowerS(V) = 'no') Or (V = '0')) Then Result := ''
  Else Result := CacheRoot;
End;

{ repertoires lus par list, freeze, show, check, uninstall }
Function SearchSites : TStrArr;
Var P : TStrArr; K : LongInt;
Begin
  SetLength(Result, 0);
  P := OptAll('path');
  If Length(P) > 0 Then
  Begin
    For K := 0 To High(P) Do AddStr(Result, AbsPath(P[K]));
    Exit;
  End;
  If OptHas('user') Then
  Begin
    AddStr(Result, UserSite);
    Exit;
  End;
  If Not InConda And Not OptHas('local') And DirExists(UserSite) Then AddStr(Result, UserSite);
  AddStr(Result, SiteDir);
End;

{ chemin a la facon de pip dans les messages (minuscules sous OS2-Zero,
  comme Windows normcase) }
Function DispPath(Const P : AnsiString) : AnsiString;
Begin
  If IS_OS2 Then Result := LowerS(P) Else Result := P;
End;

{ ==================================================================== }
{ Partie 11 - Metadonnees (METADATA) et distributions installees        }
{             (*.dist-info, *.egg-info)                                 }
{ ==================================================================== }

{ en-tetes de METADATA (format des courriels, RFC 822) : lignes "Cle:
  valeur", suites indentees ; le corps (description) suit la ligne vide }
Procedure MetaParse(Const T : AnsiString; Var Names, Vals : TStrArr; Var Body : AnsiString);
Var L : TStrArr; K, P, N : LongInt; S : AnsiString;
Begin
  SetLength(Names, 0);
  SetLength(Vals, 0);
  Body := '';
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  N := -1;
  For K := 0 To High(L) Do
  Begin
    S := L[K];
    If S = '' Then
    Begin
      For P := K + 1 To High(L) Do
      Begin
        If P > K + 1 Then Body := Body + #10;
        Body := Body + L[P];
      End;
      Exit;
    End;
    If ((S[1] = ' ') Or (S[1] = #9)) And (N >= 0) Then
    Begin
      Vals[N] := Vals[N] + #10 + S;
      Continue;
    End;
    P := Pos(':', S);
    If P = 0 Then Continue;
    AddStr(Names, TrimS(Copy(S, 1, P - 1)));
    AddStr(Vals, TrimS(Copy(S, P + 1, Length(S))));
    N := High(Names);
  End;
End;

Function MGet(Const Names, Vals : TStrArr; Const K : AnsiString) : AnsiString;
Var J : LongInt; L : AnsiString;
Begin
  Result := '';
  L := LowerS(K);
  For J := 0 To High(Names) Do
    If LowerS(Names[J]) = L Then
    Begin
      Result := Vals[J];
      Exit;
    End;
End;

Function MAll(Const Names, Vals : TStrArr; Const K : AnsiString) : TStrArr;
Var J : LongInt; L : AnsiString;
Begin
  SetLength(Result, 0);
  L := LowerS(K);
  For J := 0 To High(Names) Do
    If LowerS(Names[J]) = L Then AddStr(Result, Vals[J]);
End;

{ champ d'un texte METADATA }
Function MetaField(Const T, K : AnsiString) : AnsiString;
Var N, V : TStrArr; B : AnsiString;
Begin
  MetaParse(T, N, V, B);
  Result := MGet(N, V, K);
End;

Function MetaFields(Const T, K : AnsiString) : TStrArr;
Var N, V : TStrArr; B : AnsiString;
Begin
  MetaParse(T, N, V, B);
  Result := MAll(N, V, K);
End;

Type
  TDist = Record
    Name, Key, Version : AnsiString;
    InfoDir : AnsiString;      { chemin complet du .dist-info }
    InfoName : AnsiString;     { nom du repertoire (six-1.17.0.dist-info) }
    Site : AnsiString;         { repertoire site-packages }
    Meta : AnsiString;         { texte METADATA (PKG-INFO) }
    Installer : AnsiString;
    DirectUrl : AnsiString;    { direct_url.json }
    Requested, Egg : Boolean;
  End;
  TDists = Array Of TDist;

Function LoadDist(Const Site, Dn : AnsiString; Var D : TDist) : Boolean;
Var P, T : AnsiString;
Begin
  Result := False;
  D.InfoName := Dn;
  D.InfoDir := Site + DIRSEP + Dn;
  D.Site := Site;
  D.Egg := EndsWith(LowerS(Dn), '.egg-info');
  D.Meta := ''; D.Installer := ''; D.DirectUrl := '';
  If D.Egg Then
  Begin
    If Not FileRead(D.InfoDir + DIRSEP + 'PKG-INFO', D.Meta) Then
      If Not FileRead(D.InfoDir, D.Meta) Then Exit;
  End
  Else If Not FileRead(D.InfoDir + DIRSEP + 'METADATA', D.Meta) Then Exit;
  D.Name := MetaField(D.Meta, 'Name');
  D.Version := MetaField(D.Meta, 'Version');
  If D.Name = '' Then
  Begin
    P := Copy(Dn, 1, Pos('-', Dn + '-') - 1);
    D.Name := P;
  End;
  D.Key := NormName(D.Name);
  T := '';
  If FileRead(D.InfoDir + DIRSEP + 'INSTALLER', T) Then D.Installer := TrimS(T);
  D.Requested := FileExists(D.InfoDir + DIRSEP + 'REQUESTED');
  If FileRead(D.InfoDir + DIRSEP + 'direct_url.json', T) Then D.DirectUrl := T;
  Result := True;
End;

Procedure SortDists(Var A : TDists);
Var K, J : LongInt; T : TDist;
Begin
  For K := 1 To High(A) Do
  Begin
    T := A[K];
    J := K - 1;
    While (J >= 0) And (A[J].Key > T.Key) Do
    Begin
      A[J + 1] := A[J];
      Dec(J);
    End;
    A[J + 1] := T;
  End;
End;

{ distributions d'un repertoire (ajoutees a A, sans doublon de nom) }
Procedure ScanSite(Const Site : AnsiString; Var A : TDists);
Var Names : TStrArr; Kinds : TIntArr; K, J, N : LongInt; D : TDist; L : AnsiString; Dup : Boolean;
Begin
  If Not ListDir(Site, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
  Begin
    L := LowerS(Names[K]);
    If Not (EndsWith(L, '.dist-info') Or EndsWith(L, '.egg-info')) Then Continue;
    If Not LoadDist(Site, Names[K], D) Then Continue;
    Dup := False;
    For J := 0 To High(A) Do
      If A[J].Key = D.Key Then Dup := True;
    If Dup Then Continue;
    N := Length(A);
    SetLength(A, N + 1);
    A[N] := D;
  End;
End;

Function ScanSites(Const Sites : TStrArr) : TDists;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(Sites) Do ScanSite(Sites[K], Result);
  SortDists(Result);
End;

Function FindDist(Const A : TDists; Const Key : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(A) Do
    If A[K].Key = Key Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ exigences (Requires-Dist) d'un texte METADATA, pour un ensemble
  d'extras ; BaseToo : les exigences sans extra aussi }
Function MetaDeps(Const Meta : AnsiString; Const Extras : TStrArr; BaseToo : Boolean) : TStrArr;
Var L : TStrArr; K, J : LongInt; R : TReq; Inc_ : Boolean;
Begin
  SetLength(Result, 0);
  L := MetaFields(Meta, 'Requires-Dist');
  For K := 0 To High(L) Do
  Begin
    R := ReqParse(L[K]);
    If Not R.Ok Then Continue;
    Inc_ := False;
    If BaseToo And MarkerEval(R.Marker, '') Then Inc_ := True;
    If Not Inc_ Then
      For J := 0 To High(Extras) Do
        If MarkerEval(R.Marker, Extras[J]) And Not MarkerEval(R.Marker, '') Then Inc_ := True;
    If Inc_ Then AddStr(Result, L[K]);
  End;
End;

{ noms (normalises) des dependances de base d'une distribution }
Function DistDepKeys(Const D : TDist) : TStrArr;
Var L, E : TStrArr; K : LongInt; R : TReq;
Begin
  SetLength(Result, 0);
  SetLength(E, 0);
  L := MetaDeps(D.Meta, E, True);
  For K := 0 To High(L) Do
  Begin
    R := ReqParse(L[K]);
    AddUnique(Result, R.Key);
  End;
End;

{ ---- RECORD (PEP 376) : chemin,sha256=...,taille (format CSV) ---- }

Function CsvSplit(Const L : AnsiString) : TStrArr;
Var K : LongInt; Cur : AnsiString; InQ : Boolean;
Begin
  SetLength(Result, 0);
  Cur := '';
  InQ := False;
  K := 1;
  While K <= Length(L) Do
  Begin
    If InQ Then
    Begin
      If L[K] = '"' Then
      Begin
        If (K < Length(L)) And (L[K + 1] = '"') Then
        Begin
          Cur := Cur + '"';
          Inc(K);
        End
        Else InQ := False;
      End
      Else Cur := Cur + L[K];
    End
    Else If L[K] = '"' Then InQ := True
    Else If L[K] = ',' Then
    Begin
      AddStr(Result, Cur);
      Cur := '';
    End
    Else Cur := Cur + L[K];
    Inc(K);
  End;
  AddStr(Result, Cur);
End;

Function CsvField(Const S : AnsiString) : AnsiString;
Begin
  If (Pos(',', S) > 0) Or (Pos('"', S) > 0) Then Result := '"' + ReplaceAll(S, '"', '""') + '"'
  Else Result := S;
End;

{ chemins (relatifs au site-packages, separateur /) listes dans RECORD }
Function RecordPaths(Const D : TDist; Var Ok : Boolean) : TStrArr;
Var T : AnsiString; L, F : TStrArr; K : LongInt;
Begin
  SetLength(Result, 0);
  Ok := False;
  T := '';
  If D.Egg Then
  Begin
    If Not FileRead(D.InfoDir + DIRSEP + 'installed-files.txt', T) Then Exit;
    L := SplitStr(ReplaceAll(T, #13, ''), #10);
    For K := 0 To High(L) Do
      If TrimS(L[K]) <> '' Then AddStr(Result, ToSlash(D.InfoName + '/' + TrimS(L[K])));
    Ok := True;
    Exit;
  End;
  If Not FileRead(D.InfoDir + DIRSEP + 'RECORD', T) Then Exit;
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  For K := 0 To High(L) Do
  Begin
    If TrimS(L[K]) = '' Then Continue;
    F := CsvSplit(L[K]);
    If (Length(F) > 0) And (F[0] <> '') Then AddStr(Result, ToSlash(F[0]));
  End;
  Ok := True;
End;

{ chemin complet d'une entree de RECORD }
Function RecordFull(Const D : TDist; Const P : AnsiString) : AnsiString;
Begin
  If IsAbsPath(P) Then Result := NormPath(ToNative(P))
  Else Result := NormPath(D.Site + DIRSEP + ToNative(P));
End;

{ ==================================================================== }
{ Partie 12 - Index : PyPI (API "simple" JSON PEP 691 ou HTML PEP 503), }
{             --find-links, index local d'OS2-Zero (C:\PIPPKG)          }
{ ==================================================================== }
{ L'index local du CD-ROM est "a plat" et en noms 8.3 (ISO 9660 niveau
  1) : INDEX.JSN donne, pour chaque projet, ses fichiers avec leur vrai
  nom de wheel ("filename"), le nom 8.3 sur le CD ("zero-fn"), le
  sha256, la taille et "requires-python" ; c'est le format des fichiers
  de l'API simple JSON de PyPI (PEP 691), plus "zero-fn". Un repertoire
  donne a --find-links est lu de la meme facon s'il contient INDEX.JSN,
  sinon ses fichiers *.whl (et *.tar.gz, signales) sont pris par leur
  nom. }

Const
  PYPI_SIMPLE = 'https://pypi.org/simple';

Type
  TCand = Record
    Name, Key, Version : AnsiString;
    FileName : AnsiString;     { vrai nom de la wheel }
    Url : AnsiString;          { adresse (index distant) }
    LocalPath : AnsiString;    { fichier local (index local, --find-links) }
    Sha256 : AnsiString;       { empreinte attendue (hexadecimal) }
    MetaSha : AnsiString;      { empreinte du .metadata (PEP 658) }
    ReqPy : AnsiString;        { Requires-Python }
    Source : AnsiString;       { pypi, zero, links, file, installed }
    Size : Int64;
    Yanked, HasMeta, IsSdist, Supported : Boolean;
    Inst : LongInt;            { >= 0 : distribution deja installee }
  End;
  TCands = Array Of TCand;
  TCandsArr = Array Of TCands;

Var
  Installed : TDists;          { distributions du schema d'installation }
  ProjKeys : TStrArr;
  ProjList : TCandsArr;
  ProjSumm : TStrArr;          { resume (index local) }
  CacheKeys, CacheFiles : TStrArr;   { fichiers verifies (sha256) deja lus }
  TmpDlDir : AnsiString;              { telechargements sans cache }
  MetaKeys, MetaVals : TStrArr;
  IndexUrls, FindLinks : TStrArr;
  NoIndex : Boolean;
  ZeroMode : LongInt;          { 0 : auto, 1 : seulement, 2 : jamais }
  IndexDown : Boolean;
  IndexDownWhy : AnsiString;
  ZeroShown, IndexShown : Boolean;
  ZeroJ : PJ;
  ZeroTried : Boolean;
  NoCacheDl : Boolean;

{ ---- noms de fichiers des distributions ---- }

{ six-1.17.0-py2.py3-none-any.whl -> nom, version, etiquettes }
Function WheelInfo(Const Fn : AnsiString; Var Name, Ver, PyT, Abi, Plat : AnsiString) : Boolean;
Var B : AnsiString; P : TStrArr; N : LongInt;
Begin
  Result := False;
  Name := ''; Ver := ''; PyT := ''; Abi := ''; Plat := '';
  If Not EndsWith(LowerS(Fn), '.whl') Then Exit;
  B := BaseName(ToSlash(Fn));
  B := Copy(B, 1, Length(B) - 4);
  P := SplitStr(B, '-');
  N := Length(P);
  If (N <> 5) And (N <> 6) Then Exit;
  Name := P[0];
  Ver := P[1];
  PyT := P[N - 3];
  Abi := P[N - 2];
  Plat := P[N - 1];
  Result := (Name <> '') And (Ver <> '');
End;

{ etiquettes compatibles avec le Python d'OS2-Zero : Python pur }
Function TagSupported(Const PyT, Abi, Plat : AnsiString) : Boolean;
Var L : TStrArr; K, J, Minor : LongInt; T : AnsiString; OkPy, OkAbi, OkPlat : Boolean;
Begin
  OkPy := False; OkAbi := False; OkPlat := False;
  Minor := StrToIntDef(Copy(PyVer, 3, 3), 8);
  L := SplitStr(LowerS(PyT), '.');
  For K := 0 To High(L) Do
  Begin
    T := L[K];
    If (T = 'py3') Or (T = 'cp' + PyTag) Then OkPy := True;
    For J := 0 To Minor Do
      If T = 'py3' + IStr(J) Then OkPy := True;
  End;
  L := SplitStr(LowerS(Abi), '.');
  For K := 0 To High(L) Do
    If L[K] = 'none' Then OkAbi := True;
  L := SplitStr(LowerS(Plat), '.');
  For K := 0 To High(L) Do
    If L[K] = 'any' Then OkPlat := True;
  Result := OkPy And OkAbi And OkPlat;
End;

{ OS2PC : pas de "F(Var ...) And G(...)" (voir l'en-tete) }
Function WheelSupported(Const Fn : AnsiString) : Boolean;
Var N, V, Pt, Ab, Pl : AnsiString;
Begin
  Result := False;
  If Not WheelInfo(Fn, N, V, Pt, Ab, Pl) Then Exit;
  Result := TagSupported(Pt, Ab, Pl);
End;

{ archive source : nom-version.tar.gz / .zip }
Function SdistInfo(Const Fn, Key : AnsiString; Var Ver : AnsiString) : Boolean;
Var B, L : AnsiString; K : LongInt;
Begin
  Result := False;
  Ver := '';
  B := BaseName(ToSlash(Fn));
  L := LowerS(B);
  If EndsWith(L, '.tar.gz') Then B := Copy(B, 1, Length(B) - 7)
  Else If EndsWith(L, '.zip') Or EndsWith(L, '.tgz') Then B := Copy(B, 1, Length(B) - 4)
  Else If EndsWith(L, '.tar.bz2') Then B := Copy(B, 1, Length(B) - 8)
  Else Exit;
  For K := Length(B) DownTo 1 Do
    If B[K] = '-' Then
    Begin
      If NormName(Copy(B, 1, K - 1)) = Key Then
      Begin
        Ver := Copy(B, K + 1, Length(B));
        Result := Ver <> '';
      End;
      Exit;
    End;
End;

Function ReqPyOk(Const Spec : AnsiString) : Boolean;
Var O, V : TStrArr;
Begin
  If TrimS(Spec) = '' Then Result := True
  Else If Not SpecSplit(Spec, O, V) Then Result := True
  Else Result := SpecMatch(Spec, PyFull);
End;

{ ajoute un fichier d'index a la liste des candidats du projet Key }
Procedure AddFile(Var L : TCands; Const Key, Fn, Url, Local, Sha, ReqPy, Src : AnsiString; Size : Int64;
  Yanked, HasMeta : Boolean; Const MetaSha : AnsiString);
Var C : TCand; N, V, A, B, T : AnsiString; K : LongInt;
Begin
  C.FileName := Fn; C.Url := Url; C.LocalPath := Local; C.Sha256 := LowerS(Sha); C.ReqPy := ReqPy;
  C.Source := Src; C.Size := Size; C.Yanked := Yanked; C.HasMeta := HasMeta; C.MetaSha := MetaSha;
  C.Inst := -1; C.IsSdist := False; C.Supported := False;
  If WheelInfo(Fn, N, V, A, B, T) Then
  Begin
    If NormName(N) <> Key Then Exit;
    C.Name := N;
    C.Version := V;
    C.Supported := TagSupported(A, B, T);
  End
  Else If SdistInfo(Fn, Key, V) Then
  Begin
    C.Name := Copy(BaseName(ToSlash(Fn)), 1, Length(BaseName(ToSlash(Fn))) - Length(V) - 1);
    C.Version := V;
    C.IsSdist := True;
  End
  Else Exit;
  C.Key := Key;
  If Not VValid(C.Version) Then Exit;
  For K := 0 To High(L) Do
    If (L[K].FileName = C.FileName) And (L[K].Source = C.Source) Then Exit;
  K := Length(L);
  SetLength(L, K + 1);
  L[K] := C;
End;

{ ---- index local d'OS2-Zero (INDEX.JSN) ---- }

Function ZeroLoad : Boolean;
Var T : AnsiString;
Begin
  If Not ZeroTried Then
  Begin
    ZeroTried := True;
    ZeroJ := Nil;
    T := '';
    If (ZeroDir <> '') And FileRead(ZeroDir + DIRSEP + 'INDEX.JSN', T) Then ZeroJ := JParse(T);
  End;
  Result := ZeroJ <> Nil;
End;

{ fichiers d'un projet dans un objet "projects" d'un INDEX.JSN }
Procedure JsnCands(J : PJ; Const Dir, Key, Src : AnsiString; Var L : TCands; Var Summ : AnsiString);
Var P, Fs, F : PJ; K : LongInt; Fn, Loc : AnsiString;
Begin
  P := JGet(JGet(J, 'projects'), Key);
  If P = Nil Then Exit;
  If Summ = '' Then Summ := JS(P, 'summary');
  Fs := JGet(P, 'files');
  If (Fs = Nil) Or (Fs^.K <> JARR) Then Exit;
  For K := 0 To Fs^.N - 1 Do
  Begin
    F := Fs^.Vals[K];
    Fn := JS(F, 'filename');
    Loc := JS(F, 'zero-fn');
    If Loc = '' Then Loc := Fn;
    AddFile(L, Key, Fn, '', Dir + DIRSEP + Loc, JS(JGet(F, 'hashes'), 'sha256'), JS(F, 'requires-python'), Src,
      StrToIntDef(JS(F, 'size'), 0), JTruthy(JGet(F, 'yanked')), False, '');
  End;
End;

Procedure ShowZero;
Begin
  If ZeroShown Then Exit;
  ZeroShown := True;
  Info('Recherche dans l''index local d''OS2-Zero : ' + ZeroDir);
End;

{ un repertoire de --find-links }
Procedure DirCands(Const Dir, Key : AnsiString; Var L : TCands; Var Summ : AnsiString);
Var T : AnsiString; J : PJ; Names : TStrArr; Kinds : TIntArr; K : LongInt;
Begin
  T := '';
  If FileRead(Dir + DIRSEP + 'INDEX.JSN', T) Then
  Begin
    J := JParse(T);
    If J <> Nil Then
    Begin
      JsnCands(J, Dir, Key, 'links', L, Summ);
      JFree(J);
      Exit;
    End;
  End;
  If Not ListDir(Dir, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
    If Kinds[K] <> 2 Then
      AddFile(L, Key, Names[K], '', Dir + DIRSEP + Names[K], '', '', 'links', 0, False, False, '');
End;

{ ---- pages d'index distantes ---- }

Function HtmlUnesc(Const S : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(ReplaceAll(ReplaceAll(ReplaceAll(ReplaceAll(S, '&lt;', '<'), '&gt;', '>'), '&quot;', '"'),
    '&#39;', ''''), '&amp;', '&');
End;

{ valeur d'un attribut dans une balise <a ...> }
Function HtmlAttr(Const Tag, Name : AnsiString; Var Found : Boolean) : AnsiString;
Var L : AnsiString; P, Q : LongInt; Qc : Char;
Begin
  Result := '';
  Found := False;
  L := LowerS(Tag);
  P := Pos(' ' + Name, L);
  While P > 0 Do
  Begin
    Q := P + 1 + Length(Name);
    If (Q > Length(L)) Or (L[Q] In [' ', '=', '>', '/']) Then Break;
    L[P] := '_';
    P := Pos(' ' + Name, L);
  End;
  If P = 0 Then Exit;
  Found := True;
  Q := P + 1 + Length(Name);
  While (Q <= Length(Tag)) And (Tag[Q] = ' ') Do Inc(Q);
  If (Q > Length(Tag)) Or (Tag[Q] <> '=') Then Exit;
  Inc(Q);
  While (Q <= Length(Tag)) And (Tag[Q] = ' ') Do Inc(Q);
  If Q > Length(Tag) Then Exit;
  If (Tag[Q] = '"') Or (Tag[Q] = '''') Then
  Begin
    Qc := Tag[Q];
    P := Q + 1;
    Q := P;
    While (Q <= Length(Tag)) And (Tag[Q] <> Qc) Do Inc(Q);
    Result := HtmlUnesc(Copy(Tag, P, Q - P));
  End
  Else
  Begin
    P := Q;
    While (Q <= Length(Tag)) And Not (Tag[Q] In [' ', '>']) Do Inc(Q);
    Result := HtmlUnesc(Copy(Tag, P, Q - P));
  End;
End;

{ separe l'empreinte d'une adresse (#sha256=...) }
Procedure UrlHash(Var Url : AnsiString; Var Sha : AnsiString);
Var P : LongInt;
Begin
  P := Pos('#sha256=', Url);
  If P > 0 Then
  Begin
    Sha := Copy(Url, P + 8, 64);
    Url := Copy(Url, 1, P - 1);
  End
  Else
  Begin
    P := Pos('#', Url);
    If P > 0 Then Url := Copy(Url, 1, P - 1);
  End;
End;

Procedure HtmlCands(Const Page, Body, Key, Src : AnsiString; Var L : TCands);
Var P, Q, E : LongInt; Tag, Href, Fn, Sha, Rp, Lb : AnsiString; Fd, Yk, Hm : Boolean; Low : AnsiString;
Begin
  Low := LowerS(Body);
  P := Pos('<a ', Low);
  While P > 0 Do
  Begin
    Q := P;
    While (Q <= Length(Body)) And (Body[Q] <> '>') Do Inc(Q);
    Tag := Copy(Body, P, Q - P + 1);
    E := Q + 1;
    While (E <= Length(Body)) And (Body[E] <> '<') Do Inc(E);
    Lb := TrimS(HtmlUnesc(Copy(Body, Q + 1, E - Q - 1)));
    Href := HtmlAttr(Tag, 'href', Fd);
    Sha := '';
    UrlHash(Href, Sha);
    Fn := BaseName(Href);
    If Pos('?', Fn) > 0 Then Fn := Copy(Fn, 1, Pos('?', Fn) - 1);
    If (Lb <> '') And (Pos('/', Lb) = 0) And (Pos(' ', Lb) = 0) Then Fn := Lb;
    Rp := HtmlAttr(Tag, 'data-requires-python', Fd);
    HtmlAttr(Tag, 'data-yanked', Yk);
    HtmlAttr(Tag, 'data-core-metadata', Hm);
    If Not Hm Then HtmlAttr(Tag, 'data-dist-info-metadata', Hm);
    If Href <> '' Then AddFile(L, Key, Fn, ResolveUrl(Page, Href), '', Sha, Rp, Src, 0, Yk, Hm, '');
    Low[P] := '_';
    P := Pos('<a ', Low);
  End;
End;

Procedure JsonCands(Const Page : AnsiString; J : PJ; Const Key, Src : AnsiString; Var L : TCands);
Var Fs, F, M : PJ; K : LongInt; Url, Sha, MSha : AnsiString; Hm : Boolean;
Begin
  Fs := JGet(J, 'files');
  If (Fs = Nil) Or (Fs^.K <> JARR) Then Exit;
  For K := 0 To Fs^.N - 1 Do
  Begin
    F := Fs^.Vals[K];
    Url := JS(F, 'url');
    Sha := JS(JGet(F, 'hashes'), 'sha256');
    M := JGet(F, 'core-metadata');
    If M = Nil Then M := JGet(F, 'data-dist-info-metadata');
    Hm := JTruthy(M);
    MSha := '';
    If (M <> Nil) And (M^.K = JOBJ) Then MSha := JS(M, 'sha256');
    AddFile(L, Key, JS(F, 'filename'), ResolveUrl(Page, Url), '', Sha, JS(F, 'requires-python'), Src,
      StrToIntDef(JS(F, 'size'), 0), JTruthy(JGet(F, 'yanked')), Hm, MSha);
  End;
End;

{ erreur de transport vers un index : PyPI est declare inaccessible pour
  la suite de la commande }
Procedure MarkDown(Const Url, Why : AnsiString);
Begin
  If IndexDown Then Exit;
  IndexDown := True;
  IndexDownWhy := Why;
  If ZeroMode = 0 Then
    Warn('index ' + Url + ' inaccessible (' + Why + ') ; utilisation de l''index local d''OS2-Zero ' + ZeroDir)
  Else
    Warn('index ' + Url + ' inaccessible (' + Why + ')');
End;

{ page d'un projet sur un index (API simple) }
Procedure IndexCands(Const Base, Key : AnsiString; Var L : TCands);
Var Url, Ct : AnsiString; H : TStrArr; R : THttpResp; J : PJ;
Begin
  If IndexDown Then Exit;
  Url := Base;
  While EndsWith(Url, '/') Do Delete(Url, Length(Url), 1);
  Url := Url + '/' + Key + '/';
  SetLength(H, 0);
  AddStr(H, 'Accept: application/vnd.pypi.simple.v1+json, application/vnd.pypi.simple.v1+html; q=0.1, text/html; q=0.01');
  Dbg('GET ' + Url);
  R := HttpDo('GET', Url, H, '');
  If R.ErrCode <> '' Then
  Begin
    MarkDown(Base, R.Err);
    Exit;
  End;
  If R.Status = 404 Then Exit;
  If R.Status <> 200 Then
  Begin
    Warn('l''index ' + Url + ' a repondu ' + IStr(R.Status));
    Exit;
  End;
  Ct := LowerS(HdrGet(R, 'content-type'));
  If (Pos('json', Ct) > 0) Or ((R.Body <> '') And (TrimS(R.Body)[1] = '{')) Then
  Begin
    J := JParse(R.Body);
    If J <> Nil Then
    Begin
      JsonCands(R.Url, J, Key, 'pypi', L);
      JFree(J);
    End;
  End
  Else HtmlCands(R.Url, R.Body, Key, 'pypi', L);
End;

{ page de --find-links distante }
Procedure LinkPageCands(Const Url, Key : AnsiString; Var L : TCands);
Var H : TStrArr; R : THttpResp;
Begin
  SetLength(H, 0);
  R := HttpDo('GET', Url, H, '');
  If (R.ErrCode <> '') Or (R.Status <> 200) Then
  Begin
    Warn('impossible de lire ' + Url + ' (' + R.Err + IStr(R.Status) + ')');
    Exit;
  End;
  HtmlCands(R.Url, R.Body, Key, 'links', L);
End;

Function IsUrl(Const S : AnsiString) : Boolean;
Var L : AnsiString;
Begin
  L := LowerS(S);
  Result := StartsWith(L, 'http://') Or StartsWith(L, 'https://') Or StartsWith(L, 'file:');
End;

Function FileUrlPath(Const U : AnsiString) : AnsiString;
Begin
  Result := U;
  If StartsWith(LowerS(Result), 'file://') Then Delete(Result, 1, 7)
  Else If StartsWith(LowerS(Result), 'file:') Then Delete(Result, 1, 5);
{$IFDEF OS2PC}
  If (Length(Result) >= 3) And (Result[1] = '/') And (Result[3] = ':') Then Delete(Result, 1, 1);
{$ENDIF}
  Result := ToNative(Result);
End;

Function PathToFileUrl(Const P : AnsiString) : AnsiString;
Begin
  Result := ToSlash(P);
  If (Result <> '') And (Result[1] = '/') Then Result := 'file://' + Result
  Else Result := 'file:///' + Result;
End;

{ candidats d'un projet (toutes sources, mis en memoire) ; rend l'indice
  dans ProjList }
Function ProjectCands(Const Key : AnsiString) : LongInt;
Var L : TCands; K : LongInt; Summ, F : AnsiString; UseZero : Boolean;
Begin
  Result := IndexStr(ProjKeys, Key);
  If Result >= 0 Then Exit;
  SetLength(L, 0);
  Summ := '';
  { --find-links }
  For K := 0 To High(FindLinks) Do
  Begin
    F := FindLinks[K];
    If StartsWith(LowerS(F), 'http://') Or StartsWith(LowerS(F), 'https://') Then LinkPageCands(F, Key, L)
    Else
    Begin
      If StartsWith(LowerS(F), 'file:') Then F := FileUrlPath(F);
      F := AbsPath(F);
      If DirExists(F) Then DirCands(F, Key, L, Summ)
      Else If FileExists(F) Then AddFile(L, Key, BaseName(F), '', F, '', '', 'links', 0, False, False, '');
    End;
  End;
  { index distants }
  If (ZeroMode <> 1) And Not NoIndex Then
  Begin
    If Not IndexShown And ((Length(IndexUrls) <> 1) Or (IndexUrls[0] <> PYPI_SIMPLE)) Then
    Begin
      IndexShown := True;
      Info('Recherche dans les index : ' + JoinStr(IndexUrls, ', '));
    End;
    For K := 0 To High(IndexUrls) Do IndexCands(IndexUrls[K], Key, L);
  End;
  { index local : seul (--zero-index), ou en secours }
  UseZero := (ZeroMode = 1) Or ((ZeroMode = 0) And (IndexDown Or NoIndex Or (Length(IndexUrls) = 0)));
  If UseZero And ZeroLoad Then
  Begin
    ShowZero;
    JsnCands(ZeroJ, ZeroDir, Key, 'zero', L, Summ);
  End
  Else If UseZero And Not ZeroShown Then
  Begin
    ZeroShown := True;
    Warn('index local d''OS2-Zero introuvable : ' + ZeroDir + DIRSEP + 'INDEX.JSN (variable PIP_ZERO_DIR ou ' +
      'option --zero-dir)');
  End;
  AddStr(ProjKeys, Key);
  AddStr(ProjSumm, Summ);
  K := Length(ProjList);
  SetLength(ProjList, K + 1);
  ProjList[K] := L;
  Result := K;
End;

{ ---- telechargement et METADATA d'un candidat ---- }

Function CandKey(Const C : TCand) : AnsiString;
Begin
  If C.LocalPath <> '' Then Result := C.LocalPath Else Result := C.Url;
End;

{ METADATA (et nom du .dist-info) d'une wheel en memoire }
Function WheelMeta(Const Data : AnsiString; Var Meta, Di : AnsiString) : Boolean;
Var E : TZipEnts; K, P : LongInt; N : AnsiString;
Begin
  Result := False;
  Meta := ''; Di := '';
  If Not ZipList(Data, E) Then Exit;
  For K := 0 To High(E) Do
  Begin
    N := E[K].Name;
    P := Pos('/', N);
    If (P > 0) And (Copy(N, P, Length(N)) = '/METADATA') And EndsWith(LowerS(Copy(N, 1, P - 1)), '.dist-info') Then
    Begin
      Di := Copy(N, 1, P - 1);
      Result := ZipRead(Data, E[K], Meta);
      Exit;
    End;
  End;
  ZipErr := 'pas de .dist-info/METADATA dans la wheel';
End;

{ octets d'un candidat (fichier local, cache ou telechargement ; sha256
  verifie) }
Function CandData(Const C : TCand; Var Data : AnsiString; Var Err : AnsiString) : Boolean;
Var K : LongInt; R : THttpResp; H : TStrArr; Cd, Cf, Got, U : AnsiString;
Begin
  Result := False;
  Err := '';
  Data := '';
  { deja lu et verifie : relire le fichier (OS2PC : garder la wheel dans
    un tableau global d'AnsiString la corrompait ; voir l'en-tete) }
  K := IndexStr(CacheKeys, CandKey(C));
  If K >= 0 Then
  Begin
    If Not FileRead(CacheFiles[K], Data) Then
    Begin
      Err := 'impossible de relire ' + CacheFiles[K];
      Exit;
    End;
    Result := True;
    Exit;
  End;
  Cf := '';
  If C.LocalPath <> '' Then
  Begin
    If Not FileRead(C.LocalPath, Data) Then
    Begin
      Err := 'impossible de lire ' + C.LocalPath;
      Exit;
    End;
    If C.Source = 'zero' Then
      Info('  Utilisation de ' + C.FileName + ' (' + PipSize(Length(Data)) + ', index local : ' + BaseName(C.LocalPath) + ')')
    Else Info('  Traitement de ' + C.LocalPath);
  End
  Else If StartsWith(LowerS(C.Url), 'file:') Then
  Begin
    U := FileUrlPath(C.Url);
    If Not FileRead(U, Data) Then
    Begin
      Err := 'impossible de lire ' + U;
      Exit;
    End;
  End
  Else
  Begin
    Cd := CacheDir;
    Cf := '';
    If Cd <> '' Then Cf := Cd + DIRSEP + 'wheels' + DIRSEP + C.FileName;
    If (Cf <> '') And (C.Sha256 <> '') And FileRead(Cf, Data) And (Sha256Hex(Data) = C.Sha256) Then
      Info('  Utilisation du cache : ' + C.FileName + ' (' + PipSize(Length(Data)) + ')')
    Else
    Begin
      If C.Size > 0 Then Info('  T'#130'l'#130'chargement de ' + C.FileName + ' (' + PipSize(C.Size) + ')')
      Else Info('  T'#130'l'#130'chargement de ' + C.FileName);
      SetLength(H, 0);
      R := HttpDo('GET', C.Url, H, '');
      If (R.ErrCode <> '') Or (R.Status <> 200) Then
      Begin
        If R.ErrCode <> '' Then Err := R.Err Else Err := 'HTTP ' + IStr(R.Status) + ' pour ' + C.Url;
        Exit;
      End;
      Data := R.Body;
      If (Cf = '') Or NoCacheDl Then
      Begin
        If TmpDlDir = '' Then
        Begin
{$IFDEF OS2PC}
          TmpDlDir := GetEnvVar('TEMP');
          If TmpDlDir = '' Then TmpDlDir := GetEnvVar('TMP');
          If TmpDlDir = '' Then
            If LiveCD Then TmpDlDir := 'D:' Else TmpDlDir := 'C:';
          TmpDlDir := NoTrail(TmpDlDir);
          If Not IsSep(TmpDlDir[Length(TmpDlDir)]) Then TmpDlDir := TmpDlDir + '\';
          TmpDlDir := TmpDlDir + 'PIPDL.TMP';
{$ELSE}
          TmpDlDir := '/tmp/zeropip-dl-' + IStr(ProcessId);
{$ENDIF}
        End;
        Cf := TmpDlDir + DIRSEP + C.FileName;
      End;
      MakeDirs(DirName(Cf));
      If Not FileWrite(Cf, Data) Then
      Begin
        Err := 'impossible d'''#130'crire ' + Cf;
        Data := '';
        Exit;
      End;
    End;
  End;
  If C.Sha256 <> '' Then
  Begin
    Got := Sha256Hex(Data);
    If Got <> C.Sha256 Then
    Begin
      Err := 'LES EMPREINTES NE CORRESPONDENT PAS (THESE PACKAGES DO NOT MATCH THE HASHES)' + #10 +
        '    ' + C.FileName + ' :' + #10 + '        attendu : sha256 ' + C.Sha256 + #10 +
        '        obtenu  : sha256 ' + Got;
      Data := '';
      Exit;
    End;
  End;
  AddStr(CacheKeys, CandKey(C));
  If C.LocalPath <> '' Then AddStr(CacheFiles, C.LocalPath)
  Else If StartsWith(LowerS(C.Url), 'file:') Then AddStr(CacheFiles, U)
  Else AddStr(CacheFiles, Cf);
  Result := True;
End;

{ METADATA d'un candidat (PEP 658 si l'index le propose) }
Function CandMeta(Const C : TCand; Var Meta : AnsiString; Var Err : AnsiString) : Boolean;
Var K : LongInt; Data, Di : AnsiString; R : THttpResp; H : TStrArr;
Begin
  Result := False;
  Err := '';
  Meta := '';
  If C.Inst >= 0 Then
  Begin
    Meta := Installed[C.Inst].Meta;
    Result := True;
    Exit;
  End;
  K := IndexStr(MetaKeys, CandKey(C));
  If K >= 0 Then
  Begin
    Meta := MetaVals[K];
    Result := True;
    Exit;
  End;
  If C.HasMeta And (C.LocalPath = '') And Not StartsWith(LowerS(C.Url), 'file:') And
     (IndexStr(CacheKeys, CandKey(C)) < 0) Then
  Begin
    SetLength(H, 0);
    R := HttpDo('GET', C.Url + '.metadata', H, '');
    If (R.ErrCode = '') And (R.Status = 200) And ((C.MetaSha = '') Or (Sha256Hex(R.Body) = LowerS(C.MetaSha))) Then
    Begin
      Info('  T'#130'l'#130'chargement de ' + C.FileName + '.metadata (' + PipSize(Length(R.Body)) + ')');
      Meta := R.Body;
      AddStr(MetaKeys, CandKey(C));
      Di := Meta;
      AddStr(MetaVals, Di);
      Result := True;
      Exit;
    End;
  End;
  If Not CandData(C, Data, Err) Then Exit;
  If Not WheelMeta(Data, Meta, Di) Then
  Begin
    Err := C.FileName + ' : ' + ZipErr;
    Exit;
  End;
  AddStr(MetaKeys, CandKey(C));
  Di := Meta;
  AddStr(MetaVals, Di);
  Result := True;
End;

{ candidat pour un fichier ou une adresse donnes directement (pip install
  fichier.whl) }
Function CandFromPath(Const P : AnsiString; Var C : TCand; Var Err : AnsiString) : Boolean;
Var N, V, A, B, T, Fn, U, Sha : AnsiString;
Begin
  Result := False;
  Err := '';
  U := P;
  Sha := '';
  If IsUrl(U) And Not StartsWith(LowerS(U), 'file:') Then
  Begin
    UrlHash(U, Sha);
    Fn := BaseName(U);
  End
  Else
  Begin
    If StartsWith(LowerS(U), 'file:') Then U := FileUrlPath(U);
    U := AbsPath(U);
    Fn := BaseName(U);
  End;
  If Not WheelInfo(Fn, N, V, A, B, T) Then
  Begin
    If SdistInfo(Fn, NormName(Copy(Fn, 1, Pos('-', Fn + '-') - 1)), V) Or DirExists(U) Then
      Err := Fn + ' : la construction d''une distribution source (sdist ou repertoire de projet) n''est pas ' +
        'prise en charge par le pip d''OS2-Zero ; utilisez une wheel (.whl)'
    Else Err := 'fichier de distribution invalide : ' + Fn;
    Exit;
  End;
  C.Name := N; C.Key := NormName(N); C.Version := V; C.FileName := Fn; C.Sha256 := Sha; C.MetaSha := '';
  C.ReqPy := ''; C.Size := 0; C.Yanked := False; C.HasMeta := False; C.IsSdist := False; C.Inst := -1;
  C.Supported := TagSupported(A, B, T);
  If IsUrl(U) Then
  Begin
    C.Url := U; C.LocalPath := ''; C.Source := 'url';
  End
  Else
  Begin
    C.Url := PathToFileUrl(U); C.LocalPath := U; C.Source := 'file';
    If Not FileExists(U) Then
    Begin
      Err := 'impossible de trouver le fichier ' + U + ' (Could not install packages due to an OSError)';
      Exit;
    End;
  End;
  If Not C.Supported Then
  Begin
    Err := Fn + ' is not a supported wheel on this platform. (OS2-Zero : seules les wheels en Python pur ' +
      '-none-any sont installables)';
    Exit;
  End;
  Result := True;
End;

{ ==================================================================== }
{ Partie 13 - Resolution des dependances                                }
{ ==================================================================== }
{ Recherche en profondeur avec retour arriere (comme le resolveur de pip,
  resolvelib, en plus simple) : une file d'exigences (celles de
  l'utilisateur, puis les Requires-Dist des candidats choisis) ; pour
  chaque projet pas encore fixe, les candidats compatibles avec toutes
  les exigences connues sur ce projet (et les contraintes -c) sont
  essayes du meilleur au moins bon : version installee d'abord si elle
  convient (strategie only-if-needed), sauf -U pour les projets demandes ;
  sinon la plus haute version (pre-versions seulement avec --pre, si la
  specification en nomme une, ou s'il n'y a rien d'autre). Une exigence
  sur un projet deja fixe est verifiee ; en cas d'echec, retour au choix
  precedent. Les extras ajoutent leurs exigences quand ils apparaissent. }

Type
  TRq = Record
    Key, Name, Spec : AnsiString;
    Extras : TStrArr;
    User : Boolean;
    FromName, FromVer : AnsiString;   { parent (dependance) }
    Text : AnsiString;
  End;
  TRqs = Array Of TRq;
  TStrArrArr = Array Of TStrArr;

Var
  RQ : TRqs;
  RQN : LongInt;
  PinKeys : TStrArr;
  PinC : TCands;
  PinEx : TStrArrArr;
  ExplKeys : TStrArr;          { fichiers ou adresses donnes directement }
  ExplC : TCands;
  UpgKeys : TStrArr;           { -U : projets a mettre a jour }
  UpgEager : Boolean;          { --upgrade-strategy eager }
  ForceRe, IgnoreInst, NoDepsF, AllowPre, IgnoreReqPy : Boolean;
  ConKeys, ConSpecs : TStrArr; { contraintes (-c) }
  Announced, SatShown : TStrArr;
  Steps : LongInt;
  FatalErr : AnsiString;
  FailPos : LongInt;
  FailKey : AnsiString;
  FailReqs : TRqs;             { exigences sur FailKey au moment de l'echec }
  HashKeys, HashVals : TStrArr; { --hash des fichiers d'exigences }
  RequireHashes : Boolean;

Function RqText(Const R : TRq) : AnsiString;
Begin
  Result := R.Name;
  If Length(R.Extras) > 0 Then Result := Result + '[' + JoinStr(R.Extras, ',') + ']';
  Result := Result + SpecText(R.Spec);
End;

Procedure RqPush(Const R : TRq);
Begin
  If RQN >= Length(RQ) Then SetLength(RQ, RQN * 2 + 16);
  RQ[RQN] := R;
  Inc(RQN);
End;

{ specification combinee de toutes les exigences connues sur Key }
Function KeySpec(Const Key : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To RQN - 1 Do
    If (RQ[K].Key = Key) And (RQ[K].Spec <> '') Then
    Begin
      If Result <> '' Then Result := Result + ',';
      Result := Result + RQ[K].Spec;
    End;
  For K := 0 To High(ConKeys) Do
    If (ConKeys[K] = Key) And (ConSpecs[K] <> '') Then
    Begin
      If Result <> '' Then Result := Result + ',';
      Result := Result + ConSpecs[K];
    End;
End;

Function SpecPinned(Const Spec : AnsiString) : Boolean;
Var O, V : TStrArr; K : LongInt;
Begin
  Result := False;
  If SpecSplit(Spec, O, V) Then
    For K := 0 To High(O) Do
      If ((O[K] = '==') And Not EndsWith(V[K], '.*')) Or (O[K] = '===') Then Result := True;
End;

Procedure SortCands(Var L : TCands);
Var K, J : LongInt; T : TCand;
Begin
  For K := 1 To High(L) Do
  Begin
    T := L[K];
    J := K - 1;
    While (J >= 0) And (VCmp(L[J].Version, T.Version) < 0) Do
    Begin
      L[J + 1] := L[J];
      Dec(J);
    End;
    L[J + 1] := T;
  End;
End;

Procedure CandAdd(Var L : TCands; Const C : TCand);
Var N : LongInt;
Begin
  N := Length(L);
  SetLength(L, N + 1);
  L[N] := C;
End;

{ candidats ordonnes pour Key (selon toutes les exigences connues) }
Procedure CandsFor(Const Key : AnsiString; Var Outp : TCands);
Var Spec : AnsiString; I, K, J, Inst : LongInt; Src, Tmp : TCands; C, IC : TCand; Pre, AnyFinal, Dup : Boolean;
Begin
  SetLength(Outp, 0);
  SetLength(Tmp, 0);
  Spec := KeySpec(Key);
  K := IndexStr(ExplKeys, Key);
  If K >= 0 Then
  Begin
    SetLength(Src, 1);
    Src[0] := ExplC[K];
  End
  Else
  Begin
    I := ProjectCands(Key);
    Src := ProjList[I];
  End;
  For K := 0 To High(Src) Do
  Begin
    C := Src[K];
    If C.IsSdist Or Not C.Supported Then Continue;
    If Not IgnoreReqPy And Not ReqPyOk(C.ReqPy) Then Continue;
    If C.Yanked And Not SpecPinned(Spec) Then Continue;
    If (Spec <> '') And Not SpecMatch(Spec, C.Version) Then Continue;
    Dup := False;
    For J := 0 To High(Tmp) Do
      If VCmp(Tmp[J].Version, C.Version) = 0 Then Dup := True;
    If Not Dup Then CandAdd(Tmp, C);
  End;
  { pre-versions }
  Pre := AllowPre Or SpecHasPre(Spec);
  AnyFinal := False;
  For K := 0 To High(Tmp) Do
    If Not VIsPre(Tmp[K].Version) Then AnyFinal := True;
  For K := 0 To High(Tmp) Do
    If Pre Or Not AnyFinal Or Not VIsPre(Tmp[K].Version) Then CandAdd(Outp, Tmp[K]);
  SortCands(Outp);
  { version installee }
  If IgnoreInst Or ForceRe Or TargetMode Or (IndexStr(ExplKeys, Key) >= 0) Then Exit;
  Inst := FindDist(Installed, Key);
  If Inst < 0 Then Exit;
  If (Spec <> '') And Not SpecMatch(Spec, Installed[Inst].Version) Then Exit;
  IC.Name := Installed[Inst].Name; IC.Key := Key; IC.Version := Installed[Inst].Version;
  IC.FileName := ''; IC.Url := ''; IC.LocalPath := ''; IC.Sha256 := ''; IC.MetaSha := ''; IC.ReqPy := '';
  IC.Source := 'installed'; IC.Size := 0; IC.Yanked := False; IC.HasMeta := False; IC.IsSdist := False;
  IC.Supported := True; IC.Inst := Inst;
  SetLength(Tmp, 0);
  If (IndexStr(UpgKeys, Key) >= 0) Or UpgEager Then
  Begin
    { -U : la version installee prend la place de la meme version de
      l'index ; une version plus haute passe devant }
    Dup := False;
    For K := 0 To High(Outp) Do
    Begin
      If Not Dup And (VCmp(Outp[K].Version, IC.Version) <= 0) Then
      Begin
        CandAdd(Tmp, IC);
        Dup := True;
      End;
      If VCmp(Outp[K].Version, IC.Version) <> 0 Then CandAdd(Tmp, Outp[K]);
    End;
    If Not Dup Then CandAdd(Tmp, IC);
  End
  Else
  Begin
    CandAdd(Tmp, IC);
    For K := 0 To High(Outp) Do
      If VCmp(Outp[K].Version, IC.Version) <> 0 Then CandAdd(Tmp, Outp[K]);
  End;
  Outp := Tmp;
End;

Procedure Announce(Const R : TRq);
Var S : AnsiString;
Begin
  If IndexStr(Announced, R.Key) >= 0 Then Exit;
  AddStr(Announced, R.Key);
  S := 'Collecte de ' + RqText(R);
  If Not R.User Then S := S + ' (depuis ' + R.FromName + ')';
  Info(S);
End;

Procedure NoteFail(Pos : LongInt; Const Key : AnsiString);
Var K, N : LongInt;
Begin
  If Pos < FailPos Then Exit;
  FailPos := Pos;
  FailKey := Key;
  SetLength(FailReqs, 0);
  For K := 0 To RQN - 1 Do
    If RQ[K].Key = Key Then
    Begin
      N := Length(FailReqs);
      SetLength(FailReqs, N + 1);
      FailReqs[N] := RQ[K];
    End;
End;

{ ajoute les exigences du candidat fixe P (extras Ex ; BaseToo : celles
  sans extra) }
Function PushDeps(P : LongInt; Const Ex : TStrArr; BaseToo : Boolean) : Boolean;
Var Meta, Err : AnsiString; L : TStrArr; K : LongInt; R : TReq; Q : TRq;
Begin
  Result := False;
  If Not CandMeta(PinC[P], Meta, Err) Then
  Begin
    FatalErr := Err;
    Exit;
  End;
  L := MetaDeps(Meta, Ex, BaseToo);
  For K := 0 To High(L) Do
  Begin
    R := ReqParse(L[K]);
    If Not R.Ok Then Continue;
    Q.Key := R.Key; Q.Name := R.Name; Q.Spec := R.Spec; Q.Extras := R.Extras; Q.User := False;
    Q.FromName := MetaField(Meta, 'Name');
    If Q.FromName = '' Then Q.FromName := PinC[P].Name;
    Q.FromVer := PinC[P].Version; Q.Text := L[K];
    RqPush(Q);
  End;
  Result := True;
End;

Function Solve(Pos : LongInt) : Boolean;
Var R : TRq; P, K, J, OldRQ, N : LongInt; Cands : TCands; NewEx, OldEx, AllEx : TStrArr; Meta, Err, Rp : AnsiString;
Begin
  Result := True;
  If Pos >= RQN Then Exit;
  Result := False;
  Inc(Steps);
  If Steps > 5000 Then
  Begin
    If FatalErr = '' Then FatalErr := 'resolution trop longue (plus de 5000 essais) : precisez les versions';
    Exit;
  End;
  R := RQ[Pos];
  P := IndexStr(PinKeys, R.Key);
  If P >= 0 Then
  Begin
    If ((R.Spec <> '') And Not SpecMatch(R.Spec, PinC[P].Version)) Or
       ((KeySpec(R.Key) <> '') And Not SpecMatch(KeySpec(R.Key), PinC[P].Version)) Then
    Begin
      NoteFail(Pos, R.Key);
      Exit;
    End;
    SetLength(NewEx, 0);
    For K := 0 To High(R.Extras) Do
      If IndexStr(PinEx[P], R.Extras[K]) < 0 Then AddStr(NewEx, R.Extras[K]);
    If (Length(NewEx) > 0) And Not NoDepsF Then
    Begin
      OldRQ := RQN;
      OldEx := PinEx[P];
      SetLength(AllEx, 0);
      For K := 0 To High(OldEx) Do AddStr(AllEx, OldEx[K]);
      For K := 0 To High(NewEx) Do AddStr(AllEx, NewEx[K]);
      PinEx[P] := AllEx;
      If Not PushDeps(P, NewEx, False) Then Exit;
      If Solve(Pos + 1) Then
      Begin
        Result := True;
        Exit;
      End;
      RQN := OldRQ;
      PinEx[P] := OldEx;
      Exit;
    End;
    Result := Solve(Pos + 1);
    Exit;
  End;
  Announce(R);
  CandsFor(R.Key, Cands);
  If Length(Cands) = 0 Then
  Begin
    NoteFail(Pos, R.Key);
    Exit;
  End;
  For K := 0 To High(Cands) Do
  Begin
    If Not CandMeta(Cands[K], Meta, Err) Then
    Begin
      FatalErr := Err;
      Exit;
    End;
    { Requires-Python du METADATA (index sans data-requires-python) }
    Rp := MetaField(Meta, 'Requires-Python');
    If (Cands[K].Inst < 0) And Not IgnoreReqPy And Not ReqPyOk(Rp) Then
    Begin
      Dbg('  ' + Cands[K].Name + ' ' + Cands[K].Version + ' ignore : Requires-Python ' + Rp);
      Continue;
    End;
    N := Length(PinKeys);
    AddStr(PinKeys, R.Key);
    SetLength(PinC, N + 1);
    PinC[N] := Cands[K];
    SetLength(PinEx, N + 1);
    SetLength(AllEx, 0);
    For J := 0 To High(R.Extras) Do AddStr(AllEx, R.Extras[J]);
    PinEx[N] := AllEx;
    If (Cands[K].Inst >= 0) And (IndexStr(SatShown, R.Key) < 0) Then
    Begin
      AddStr(SatShown, R.Key);
      If R.User Then
        Info('Exigence d'#130'j'#133' satisfaite : ' + RqText(R) + ' dans ' + DispPath(Installed[Cands[K].Inst].Site) +
          ' (' + Cands[K].Version + ')')
      Else
        Info('Exigence d'#130'j'#133' satisfaite : ' + RqText(R) + ' dans ' + DispPath(Installed[Cands[K].Inst].Site) +
          ' (depuis ' + R.FromName + ') (' + Cands[K].Version + ')');
    End;
    OldRQ := RQN;
    If Not NoDepsF Then
      If Not PushDeps(N, PinEx[N], True) Then Exit;
    If Solve(Pos + 1) Then
    Begin
      Result := True;
      Exit;
    End;
    RQN := OldRQ;
    SetLength(PinKeys, N);
    SetLength(PinC, N);
    SetLength(PinEx, N);
    If FatalErr <> '' Then Exit;
  End;
  NoteFail(Pos, R.Key);
End;

{ toutes les versions (wheels pures) connues d'un projet, croissantes }
Function AllVersions(Const Key : AnsiString; Var IgnPy : AnsiString) : TStrArr;
Var I, K, J : LongInt; L : TCands; T : AnsiString;
Begin
  SetLength(Result, 0);
  IgnPy := '';
  K := IndexStr(ExplKeys, Key);
  If K >= 0 Then
  Begin
    AddStr(Result, ExplC[K].Version);
    Exit;
  End;
  I := ProjectCands(Key);
  L := ProjList[I];
  For K := 0 To High(L) Do
  Begin
    If L[K].IsSdist Or Not L[K].Supported Then Continue;
    If Not IgnoreReqPy And Not ReqPyOk(L[K].ReqPy) Then
    Begin
      If Pos(L[K].Version + ' ', IgnPy + ' ') = 0 Then
      Begin
        If IgnPy <> '' Then IgnPy := IgnPy + '; ';
        IgnPy := IgnPy + L[K].Version + ' Requires-Python ' + L[K].ReqPy;
      End;
      Continue;
    End;
    AddUnique(Result, L[K].Version);
  End;
  For K := 1 To High(Result) Do
  Begin
    T := Result[K];
    J := K - 1;
    While (J >= 0) And (VCmp(Result[J], T) > 0) Do
    Begin
      Result[J + 1] := Result[J];
      Dec(J);
    End;
    Result[J + 1] := T;
  End;
End;

{ y a-t-il des archives sources (ou des wheels non pures) pour ce projet ? }
Function OnlyUnsupported(Const Key : AnsiString; Var Sd, Np : Boolean) : Boolean;
Var I, K : LongInt; L : TCands;
Begin
  Sd := False; Np := False;
  Result := False;
  If IndexStr(ExplKeys, Key) >= 0 Then Exit;
  I := ProjectCands(Key);
  L := ProjList[I];
  For K := 0 To High(L) Do
    If L[K].IsSdist Then Sd := True
    Else If Not L[K].Supported Then Np := True;
  Result := Sd Or Np;
End;

{ message d'echec de la resolution (comme pip) }
Procedure ReportFail;
Var Vers : TStrArr; K, J : LongInt; Ign, S : AnsiString; Found, Sd, Np : Boolean; Users : TStrArr;
Begin
  If FatalErr <> '' Then
  Begin
    PipErr(FatalErr);
    Exit;
  End;
  If (FailKey = '') Or (Length(FailReqs) = 0) Then
  Begin
    PipErr('ResolutionImpossible');
    Exit;
  End;
  Vers := AllVersions(FailKey, Ign);
  { une exigence sans aucune version : "introuvable" }
  For K := 0 To High(FailReqs) Do
  Begin
    Found := False;
    For J := 0 To High(Vers) Do
      If (FailReqs[K].Spec = '') Or SpecMatch(FailReqs[K].Spec, Vers[J]) Then Found := True;
    If Not Found Then
    Begin
      If Ign <> '' Then
        PipErr('versions ignor'#130'es parce qu''elles demandent une autre version de Python : ' + Ign);
      If Length(Vers) = 0 Then S := 'none' Else S := JoinStr(Vers, ', ');
      PipErr('aucune version ne satisfait l''exigence ' + RqText(FailReqs[K]) + ' (versions disponibles : ' + S + ')');
      If OnlyUnsupported(FailKey, Sd, Np) And (Length(Vers) = 0) Then
      Begin
        If Sd Then PipErr('ce projet n''existe qu''en archive source (sdist) : la construction de sdist n''est pas ' +
          'prise en charge par le pip d''OS2-Zero ; utilisez une wheel (.whl) en Python pur');
        If Np Then PipErr('les wheels de ce projet contiennent du code compil'#130' (cp3xx-win32, manylinux...) : ' +
          'OS2-Zero ne peut pas les ex'#130'cuter');
      End;
      PipErr('aucune distribution correspondante trouv'#130'e pour ' + RqText(FailReqs[K]));
      Exit;
    End;
  End;
  SetLength(Users, 0);
  For K := 0 To RQN - 1 Do
    If RQ[K].User Then AddUnique(Users, RqText(RQ[K]));
  If Length(Users) = 0 Then
    For K := 0 To High(FailReqs) Do
      If FailReqs[K].User Then AddUnique(Users, RqText(FailReqs[K]));
  S := '';
  For K := 0 To High(Users) Do
  Begin
    If K = High(Users) Then
    Begin
      If K > 0 Then S := S + ' et ';
    End
    Else If K > 0 Then S := S + ', ';
    S := S + Users[K];
  End;
  PipErr('impossible d''installer ' + S + ' : ces versions de paquets ont des d'#130'pendances en conflit.');
  OutRaw(2, #10 + ConMsg('Le conflit vient de :') + #10);
  For K := 0 To High(FailReqs) Do
    If FailReqs[K].User Then OutRaw(2, ConMsg('    L''utilisateur a demand'#130' ' + RqText(FailReqs[K])) + #10)
    Else OutRaw(2, ConMsg('    ' + FailReqs[K].FromName + ' ' + FailReqs[K].FromVer + ' d'#130'pend de ' +
      RqText(FailReqs[K])) + #10);
  OutRaw(2, #10 + ConMsg('Pour le r'#130'soudre, vous pouvez :') + #10);
  OutRaw(2, ConMsg('1. assouplir les versions de paquets que vous avez indiqu'#130'es') + #10);
  OutRaw(2, ConMsg('2. retirer des versions de paquets pour laisser pip tenter de r'#130'soudre le conflit') + #10 + #10);
  PipErr('ResolutionImpossible : voir https://pip.pypa.io/en/latest/topics/dependency-resolution/#dealing-with-dependency-conflicts');
End;

{ ordre d'installation : dependances d'abord }
Var
  OrdMark : TBoolArr;
  OrdList : TIntArr;

Procedure OrdVisit(P : LongInt);
Var Meta, Err : AnsiString; L : TStrArr; K, Q, N : LongInt; R : TReq;
Begin
  If OrdMark[P] Then Exit;
  OrdMark[P] := True;
  If CandMeta(PinC[P], Meta, Err) Then
  Begin
    L := MetaDeps(Meta, PinEx[P], True);
    For K := 0 To High(L) Do
    Begin
      R := ReqParse(L[K]);
      Q := IndexStr(PinKeys, R.Key);
      If Q >= 0 Then OrdVisit(Q);
    End;
  End;
  N := Length(OrdList);
  SetLength(OrdList, N + 1);
  OrdList[N] := P;
End;

Procedure InstallOrder;
Var K : LongInt;
Begin
  SetLength(OrdMark, Length(PinKeys));
  For K := 0 To High(OrdMark) Do OrdMark[K] := False;
  SetLength(OrdList, 0);
  For K := 0 To High(PinKeys) Do OrdVisit(K);
End;

Procedure ResetResolver;
Begin
  SetLength(RQ, 0); RQN := 0;
  SetLength(PinKeys, 0); SetLength(PinC, 0); SetLength(PinEx, 0);
  SetLength(Announced, 0); SetLength(SatShown, 0);
  Steps := 0; FatalErr := ''; FailPos := -1; FailKey := ''; SetLength(FailReqs, 0);
End;

{ resout les exigences de l'utilisateur deja placees dans RQ }
Function Resolve : Boolean;
Begin
  Result := Solve(0);
  If Result Then InstallOrder;
End;

{ ==================================================================== }
{ Partie 14 - Installation d'une wheel (PEP 427), RECORD, scripts des   }
{             points d'entree, desinstallation                          }
{ ==================================================================== }

Var
  RecLines : TStrArr;          { RECORD de l'installation en cours }
  RecSite : AnsiString;
  ScriptsMade : TStrArr;       { scripts crees (avertissement PATH) }
  WriteErr : AnsiString;

{ ecrit un fichier installe et sa ligne de RECORD }
{ RECORD : lignes triees (ordre des octets) et fins de ligne CR LF, comme
  le module csv de pip }
Function ByteCmp(Const A, B : AnsiString) : LongInt;
Var K, N : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
    If A[K] <> B[K] Then
    Begin
      Result := Ord(A[K]) - Ord(B[K]);
      Exit;
    End;
  Result := Length(A) - Length(B);
End;

Procedure SortRec(Var L : TStrArr);
Var K, J : LongInt; T : AnsiString;
Begin
  For K := 1 To High(L) Do
  Begin
    T := L[K];
    J := K - 1;
    While (J >= 0) And (ByteCmp(L[J], T) > 0) Do
    Begin
      L[J + 1] := L[J];
      Dec(J);
    End;
    L[J + 1] := T;
  End;
End;

Function WriteRec(Const Full, Data : AnsiString) : Boolean;
Begin
  Result := False;
  If Not MakeDirs(DirName(Full)) Then
  Begin
    WriteErr := 'impossible de cr'#130'er ' + DirName(Full);
    Exit;
  End;
  If Not FileWrite(Full, Data) Then
  Begin
    WriteErr := 'impossible d'''#130'crire ' + Full + ' (disque plein ou en lecture seule ?)';
    Exit;
  End;
  AddStr(RecLines, CsvField(RelPath(RecSite, Full)) + ',sha256=' + B64Url(Sha256Raw(Data)) + ',' + IStr(Length(Data)));
  Result := True;
End;

{ retire les fichiers deja ecrits (installation interrompue) }
Procedure RecRollback;
Var K : LongInt; F : TStrArr;
Begin
  For K := 0 To High(RecLines) Do
  Begin
    F := CsvSplit(RecLines[K]);
    If Length(F) > 0 Then RemoveFile(NormPath(RecSite + DIRSEP + ToNative(F[0])));
  End;
  SetLength(RecLines, 0);
End;

Function InPath(Const Dir : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt; P : AnsiString;
Begin
  Result := False;
  P := GetEnvVar('PATH');
{$IFDEF OS2PC}
  L := SplitStr(P, ';');
{$ELSE}
  L := SplitStr(P, ':');
{$ENDIF}
  For K := 0 To High(L) Do
    If (TrimS(L[K]) <> '') And SamePath(TrimS(L[K]), Dir) Then Result := True;
End;

{ script d'un point d'entree console_scripts : nom = module:objet }
Function MakeEntryScript(Const Spec : AnsiString) : Boolean;
Var P, Q : LongInt; Nm, Target, Md, Fn, Head, Body, Full : AnsiString;
Begin
  Result := True;
  P := Pos('=', Spec);
  If P = 0 Then Exit;
  Nm := TrimS(Copy(Spec, 1, P - 1));
  Target := TrimS(Copy(Spec, P + 1, Length(Spec)));
  Q := Pos('[', Target);
  If Q > 0 Then Target := TrimS(Copy(Target, 1, Q - 1));
  Q := Pos(':', Target);
  If (Nm = '') Or (Q = 0) Then Exit;
  Md := TrimS(Copy(Target, 1, Q - 1));
  Fn := TrimS(Copy(Target, Q + 1, Length(Target)));
  Head := Fn;
  If Pos('.', Head) > 0 Then Head := Copy(Head, 1, Pos('.', Head) - 1);
  Body := '# -*- coding: utf-8 -*-' + #10 + '# cree par pip (OS2-Zero) : ' + Nm + ' = ' + Target + #10 +
    'import re' + #10 + 'import sys' + #10 +
    '_site = r''' + InstSite + '''' + #10 +
    'if _site not in sys.path:' + #10 + '    sys.path.insert(0, _site)' + #10 +
    'from ' + Md + ' import ' + Head + #10 +
    'if __name__ == ''__main__'':' + #10 +
    '    sys.argv[0] = re.sub(r''(-script\.pyw|\.exe)?$'', '''', sys.argv[0])' + #10 +
    '    sys.exit(' + Fn + '())' + #10;
{$IFDEF OS2PC}
  Full := InstScripts + DIRSEP + Nm + '-script.py';
  If Not WriteRec(Full, Body) Then
  Begin
    Result := False;
    Exit;
  End;
  { CMD.EXE d'OS2-Zero ne connait pas %* dans un fichier de commandes :
    %1 a %9 (9 arguments au plus) }
  Body := '@ECHO OFF' + #13#10 + 'REM pip (OS2-Zero) : point d''entree ' + Nm + ' = ' + Target + #13#10 +
    PythonExe + ' ' + Full + ' %1 %2 %3 %4 %5 %6 %7 %8 %9' + #13#10;
  If Not WriteRec(InstScripts + DIRSEP + Nm + '.CMD', Body) Then
  Begin
    Result := False;
    Exit;
  End;
{$ELSE}
  Full := InstScripts + DIRSEP + Nm;
  If Not WriteRec(Full, '#!' + PythonExe + #10 + Body) Then
  Begin
    Result := False;
    Exit;
  End;
  MakeExecutable(Full);
{$ENDIF}
  AddStr(ScriptsMade, Nm);
End;

{ points d'entree d'entry_points.txt (sections console_scripts et
  gui_scripts) }
Function MakeScripts(Const Ep : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt; Sec, S : AnsiString;
Begin
  Result := True;
  L := SplitStr(ReplaceAll(Ep, #13, ''), #10);
  Sec := '';
  For K := 0 To High(L) Do
  Begin
    S := TrimS(L[K]);
    If (S = '') Or (S[1] = '#') Or (S[1] = ';') Then Continue;
    If S[1] = '[' Then
    Begin
      Sec := LowerS(Copy(S, 2, Pos(']', S + ']') - 2));
      Continue;
    End;
    If (Sec = 'console_scripts') Or (Sec = 'gui_scripts') Then
      If Not MakeEntryScript(S) Then
      Begin
        Result := False;
        Exit;
      End;
  End;
End;

{ chemin d'une entree d'archive : ni absolu, ni "..", ni lettre d'unite }
Function SafeEntry(Const N : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt;
Begin
  Result := False;
  If (N = '') Or (N[1] = '/') Or (N[1] = '\') Or (Pos(':', N) > 0) Then Exit;
  L := SplitStr(ReplaceChar(N, '\', '/'), '/');
  For K := 0 To High(L) Do
    If L[K] = '..' Then Exit;
  Result := True;
End;

{ installe une wheel en memoire dans InstSite ; Requested : demandee par
  l'utilisateur (fichier REQUESTED) ; DirectUrl : contenu de
  direct_url.json ('' : depuis un index) }
Function InstallWheel(Const Data, WhlName : AnsiString; Requested : Boolean; Const DirectUrl : AnsiString;
  Var Err : AnsiString) : Boolean;
Var E : TZipEnts; K, P : LongInt; Di, N, Wh, Meta, Orig, DataPfx, Rest, Scheme, Sub, Dest, Body, H, Nm : AnsiString;
    OrigNames, OrigHash, F : TStrArr; OL : TStrArr; Ok : Boolean;
Begin
  Result := False;
  Err := '';
  WriteErr := '';
  SetLength(RecLines, 0);
  SetLength(ScriptsMade, 0);
  RecSite := InstSite;
  If Not ZipList(Data, E) Then
  Begin
    Err := WhlName + ' : ' + ZipErr + ' (' + IStr(Length(Data)) + ' octets)';
    Exit;
  End;
  Di := '';
  For K := 0 To High(E) Do
  Begin
    N := E[K].Name;
    P := Pos('/', N);
    If (P > 0) And (Copy(N, P, Length(N)) = '/WHEEL') And EndsWith(LowerS(Copy(N, 1, P - 1)), '.dist-info') Then
      Di := Copy(N, 1, P - 1);
  End;
  If Di = '' Then
  Begin
    Err := WhlName + ' n''est pas une wheel valide : .dist-info/WHEEL introuvable';
    Exit;
  End;
  Wh := ZipGet(Data, E, Di + '/WHEEL');
  H := MetaField(Wh, 'Wheel-Version');
  If (H <> '') And (Copy(H, 1, 2) <> '1.') Then
  Begin
    Err := WhlName + ' : Wheel-Version ' + H + ' non prise en charge (1.x seulement)';
    Exit;
  End;
  Meta := ZipGet(Data, E, Di + '/METADATA');
  If Meta = '' Then
  Begin
    Err := WhlName + ' : METADATA introuvable';
    Exit;
  End;
  Nm := MetaField(Meta, 'Name');
  { RECORD d'origine : empreintes verifiees a l'extraction }
  SetLength(OrigNames, 0);
  SetLength(OrigHash, 0);
  Orig := ZipGet(Data, E, Di + '/RECORD');
  OL := SplitStr(ReplaceAll(Orig, #13, ''), #10);
  For K := 0 To High(OL) Do
  Begin
    F := CsvSplit(OL[K]);
    If (Length(F) >= 2) And (F[1] <> '') Then
    Begin
      AddStr(OrigNames, F[0]);
      AddStr(OrigHash, F[1]);
    End;
  End;
  DataPfx := Copy(Di, 1, Length(Di) - 10) + '.data/';
  For K := 0 To High(E) Do
  Begin
    N := E[K].Name;
    If (N = '') Or (N[Length(N)] = '/') Then Continue;
    If (N = Di + '/RECORD') Or (N = Di + '/RECORD.jws') Or (N = Di + '/RECORD.p7s') Then Continue;
    If Not SafeEntry(N) Then
    Begin
      RecRollback;
      Err := WhlName + ' : chemin refus'#130' dans l''archive : ' + N;
      Exit;
    End;
    If StartsWith(N, DataPfx) Then
    Begin
      Rest := Copy(N, Length(DataPfx) + 1, Length(N));
      P := Pos('/', Rest);
      Scheme := Copy(Rest, 1, P - 1);
      Sub := ToNative(Copy(Rest, P + 1, Length(Rest)));
      If (Scheme = 'purelib') Or (Scheme = 'platlib') Then Dest := InstSite + DIRSEP + Sub
      Else If Scheme = 'scripts' Then Dest := InstScripts + DIRSEP + Sub
      Else If Scheme = 'headers' Then Dest := InstPrefix + DIRSEP + 'Include' + DIRSEP + Nm + DIRSEP + Sub
      Else If Scheme = 'data' Then Dest := InstPrefix + DIRSEP + Sub
      Else
      Begin
        RecRollback;
        Err := WhlName + ' : sch'#130'ma .data inconnu : ' + Scheme;
        Exit;
      End;
    End
    Else Dest := InstSite + DIRSEP + ToNative(N);
    If Not ZipRead(Data, E[K], Body) Then
    Begin
      RecRollback;
      Err := WhlName + ' : ' + ZipErr + ' (' + IStr(Length(Data)) + ' octets)';
      Exit;
    End;
    P := IndexStr(OrigNames, N);
    If (P >= 0) And StartsWith(OrigHash[P], 'sha256=') And (OrigHash[P] <> 'sha256=' + B64Url(Sha256Raw(Body))) Then
    Begin
      RecRollback;
      Err := WhlName + ' : l''empreinte de ' + N + ' ne correspond pas au RECORD de la wheel';
      Exit;
    End;
    If Not WriteRec(Dest, Body) Then
    Begin
      RecRollback;
      Err := WriteErr;
      Exit;
    End;
  End;
  { scripts des points d'entree }
  Body := ZipGet(Data, E, Di + '/entry_points.txt');
  If Body <> '' Then
    If Not MakeScripts(Body) Then
    Begin
      RecRollback;
      Err := WriteErr;
      Exit;
    End;
  Dest := InstSite + DIRSEP + ToNative(Di) + DIRSEP;
  Ok := WriteRec(Dest + 'INSTALLER', 'pip' + #10);
  If Ok And Requested Then Ok := WriteRec(Dest + 'REQUESTED', '');
  If Ok And (DirectUrl <> '') Then Ok := WriteRec(Dest + 'direct_url.json', DirectUrl);
  If Not Ok Then
  Begin
    RecRollback;
    Err := WriteErr;
    Exit;
  End;
  AddStr(RecLines, Di + '/RECORD,,');
  SortRec(RecLines);
  If Not FileWrite(Dest + 'RECORD', JoinStr(RecLines, #13#10) + #13#10) Then
  Begin
    RecRollback;
    Err := 'impossible d'''#130'crire ' + Dest + 'RECORD';
    Exit;
  End;
  Result := True;
End;

{ avertissement "script hors de PATH" (comme pip) }
Procedure WarnScripts;
Var S : AnsiString;
Begin
  If (Length(ScriptsMade) = 0) Or Flag('no-warn-script-location') Or InPath(InstScripts) Or TargetMode Then Exit;
  If Length(ScriptsMade) = 1 Then
    S := 'le script ' + ScriptsMade[0] + ' est install'#130' dans ''' + InstScripts + ''', qui n''est pas dans PATH.'
  Else
    S := 'les scripts ' + JoinStr(ScriptsMade, ', ') + ' sont install'#130's dans ''' + InstScripts +
      ''', qui n''est pas dans PATH.';
  Warn(S);
  OutRaw(2, ConMsg('  Ajoutez ce r'#130'pertoire '#133' PATH ou, pour ne plus voir cet avertissement, utilisez ' +
    '--no-warn-script-location.') + #10);
End;

{ ---- desinstallation (fichiers du RECORD) ---- }

{ chemins a retirer, sous la forme compacte de pip (repertoire\*) }
Function RemovalView(Const D : TDist; Const Paths : TStrArr) : TStrArr;
Var K : LongInt; P, Top, Full : AnsiString;
Begin
  SetLength(Result, 0);
  For K := 0 To High(Paths) Do
  Begin
    P := Paths[K];
    Full := RecordFull(D, P);
    If StartsWith(P, '../') Or IsAbsPath(P) Or (Pos('/', P) = 0) Then
    Begin
      If (Pos('/', P) = 0) Or Not StartsWith(LowerS(Full), LowerS(D.Site)) Then AddUnique(Result, Full)
      Else AddUnique(Result, Full);
      Continue;
    End;
    Top := Copy(P, 1, Pos('/', P) - 1);
    If Top = '__pycache__' Then Continue;
    AddUnique(Result, D.Site + DIRSEP + Top + DIRSEP + '*');
  End;
End;

{ retire une distribution ; Show : messages de pip }
Function UninstallDist(Const D : TDist; Show : Boolean; Var Err : AnsiString) : Boolean;
Var Paths, Dirs : TStrArr; Ok : Boolean; K, J : LongInt; Full, Dd, T : AnsiString;
Begin
  Result := False;
  Err := '';
  Paths := RecordPaths(D, Ok);
  If Not Ok Then
  Begin
    Err := 'impossible de d'#130'sinstaller ' + D.Name + ' ' + D.Version + ' : fichier RECORD introuvable. ' +
      'Essayez : ''pip install --force-reinstall --no-deps ' + D.Name + '==' + D.Version + '''.';
    Exit;
  End;
  SetLength(Dirs, 0);
  For K := 0 To High(Paths) Do
  Begin
    Full := RecordFull(D, Paths[K]);
    If FileExists(Full) Then RemoveFile(Full);
    If EndsWith(LowerS(Full), '.py') Then
      RemoveFile(DirName(Full) + DIRSEP + '__pycache__' + DIRSEP + Copy(BaseName(Full), 1, Length(BaseName(Full)) - 3) +
        '.cpython-' + PyTag + '.pyc');
    Dd := DirName(Full);
    While (Length(Dd) > Length(D.Site)) And StartsWith(LowerS(Dd), LowerS(D.Site)) Do
    Begin
      AddUnique(Dirs, Dd);
      Dd := DirName(Dd);
    End;
  End;
  { repertoires devenus vides : les plus profonds d'abord }
  For K := 1 To High(Dirs) Do
  Begin
    T := Dirs[K];
    J := K - 1;
    While (J >= 0) And (Length(Dirs[J]) < Length(T)) Do
    Begin
      Dirs[J + 1] := Dirs[J];
      Dec(J);
    End;
    Dirs[J + 1] := T;
  End;
  For K := 0 To High(Dirs) Do
  Begin
    If DirExists(Dirs[K] + DIRSEP + '__pycache__') Then RemoveTree(Dirs[K] + DIRSEP + '__pycache__');
    RemoveDir(Dirs[K]);
  End;
  If DirExists(D.InfoDir) Then RemoveTree(D.InfoDir);
  If Show Then Info('  ' + D.Name + '-' + D.Version + ' d'#130'sinstall'#130' avec succ'#138's');
  Result := True;
End;

{ ---- pip lui-meme dans site-packages : "python -m pip" et pip list ---- }

Function PipStubMain : AnsiString;
Begin
  Result := '"""pip d''OS2-Zero : la commande est le programme natif PIP.EXE ;' + #10 +
    '"python -m pip ..." le lance avec les memes arguments."""' + #10 +
    'import os' + #10 + 'import sys' + #10 + #10 +
    'PIP_EXE = r''' + PipExe + '''' + #10 + #10 + #10 +
    'def main(args=None):' + #10 +
    '    if args is None:' + #10 +
    '        args = sys.argv[1:]' + #10 +
    '    exe = os.environ.get(''PIP_EXE'', PIP_EXE)' + #10 +
    '    if sys.platform != ''win32'':' + #10 +
    '        import subprocess' + #10 +
    '        return subprocess.call([exe] + list(args))' + #10 +
    '    line = '' ''.join([''"%s"'' % a if (not a or '' '' in a) else a for a in args])' + #10 +
    '    return os.system(exe + '' '' + line)' + #10 + #10 + #10 +
    'if __name__ == ''__main__'':' + #10 +
    '    sys.exit(main())' + #10;
End;

{ cree pip\ et pip-24.3.1.dist-info dans le site-packages s'ils manquent }
Procedure EnsurePipStub(Const Site : AnsiString);
Var Di, OldSite : AnsiString; Ok : Boolean;
Begin
  Di := Site + DIRSEP + 'pip-' + PIP_VERSION + '.dist-info';
  If DirExists(Di) Then Exit;
  OldSite := RecSite;
  RecSite := Site;
  SetLength(RecLines, 0);
  Ok := WriteRec(Site + DIRSEP + 'pip' + DIRSEP + '__init__.py',
    '"""pip d''OS2-Zero (PIP.EXE)."""' + #10 + '__version__ = "' + PIP_VERSION + '"' + #10 + #10 + #10 +
    'def main(args=None):' + #10 + '    from pip.__main__ import main as _main' + #10 +
    '    return _main(args)' + #10);
  If Ok Then Ok := WriteRec(Site + DIRSEP + 'pip' + DIRSEP + '__main__.py', PipStubMain);
  If Ok Then Ok := WriteRec(Di + DIRSEP + 'METADATA', 'Metadata-Version: 2.1' + #10 + 'Name: pip' + #10 +
    'Version: ' + PIP_VERSION + #10 + 'Summary: The PyPA recommended tool for installing Python packages.' + #10 +
    'Home-page: https://www.gladir.com/os2-0' + #10 + 'Author: Sylvain Maltais' + #10 +
    'Author-email: support@gladir.com' + #10 + 'License: MIT' + #10 + 'Requires-Python: >=3.8' + #10 + #10 +
    'pip d''OS2-Zero : clone natif (PIP.EXE) de pip 24, ecrit en Pascal.' + #10);
  If Ok Then Ok := WriteRec(Di + DIRSEP + 'WHEEL', 'Wheel-Version: 1.0' + #10 + 'Generator: OS2-Zero' + #10 +
    'Root-Is-Purelib: true' + #10 + 'Tag: py3-none-any' + #10);
  If Ok Then Ok := WriteRec(Di + DIRSEP + 'INSTALLER', 'pip' + #10);
  If Ok Then
  Begin
    AddStr(RecLines, 'pip-' + PIP_VERSION + '.dist-info/RECORD,,');
    SortRec(RecLines);
    FileWrite(Di + DIRSEP + 'RECORD', JoinStr(RecLines, #13#10) + #13#10);
  End;
  RecSite := OldSite;
  SetLength(RecLines, 0);
End;

{ ==================================================================== }
{ Partie 15 - pip install, pip download, pip wheel                      }
{ ==================================================================== }

Const
  MODE_INSTALL = 0;
  MODE_DOWNLOAD = 1;
  MODE_WHEEL = 2;

Var
  AllScripts : TStrArr;

{ index, liens, options de resolution (ligne de commande et pip.ini) }
Procedure SetupIndexes;
Var V, M : AnsiString; L : TStrArr; K : LongInt;
Begin
  SetLength(IndexUrls, 0);
  V := Setting('index-url');
  If V = '' Then V := PYPI_SIMPLE;
  AddStr(IndexUrls, V);
  L := SettingList('extra-index-url');
  For K := 0 To High(L) Do AddUnique(IndexUrls, L[K]);
  FindLinks := SettingList('find-links');
  NoIndex := Flag('no-index');
  ZeroMode := 0;
  M := LowerS(Setting('zero-index-mode'));
  If (M = 'only') Or (M = 'seulement') Then ZeroMode := 1
  Else If (M = 'off') Or (M = 'never') Or (M = 'jamais') Then ZeroMode := 2;
  If OptHas('zero-index') Then ZeroMode := 1;
  If OptHas('no-zero-index') Then ZeroMode := 2;
  If OptHas('zero-dir') Then ZeroDir := AbsPath(OptVal('zero-dir'));
  V := Setting('proxy');
  If V <> '' Then
  Begin
    If Pos('://', V) = 0 Then V := 'http://' + V;
    ProxyHttp := V;
    ProxyHttps := V;
  End;
  AllowPre := Flag('pre');
  IgnoreReqPy := Flag('ignore-requires-python');
  NoDepsF := Flag('no-deps');
  NoCacheDl := CacheDir = '';
  V := Setting('python-version');
  If V <> '' Then
  Begin
    If Pos('.', V) = 0 Then V := Copy(V, 1, 1) + '.' + Copy(V, 2, Length(V));
    PyVer := V;
    PyFull := V;
    If Length(SplitStr(V, '.')) = 2 Then PyFull := V + '.0';
    L := SplitStr(V, '.');
    If Length(L) > 2 Then PyVer := L[0] + '.' + L[1];
  End;
End;

{ schema d'installation : --target, --prefix, --root, --user, ou defaut }
Function SetupScheme : Boolean;
Var T : AnsiString;
Begin
  Result := True;
  InstSite := SiteDir;
  InstScripts := ScriptsDir;
  InstPrefix := PyPrefix;
  TargetMode := False;
  If OptHas('user') Then
  Begin
    If InConda Then
    Begin
      PipErr('installation --user impossible : les paquets du site utilisateur ne sont pas visibles dans ' +
        'l''environnement conda actif (' + PyPrefix + ').');
      Result := False;
      Exit;
    End;
    InstSite := UserSite;
    InstScripts := UserScripts;
    InstPrefix := UserBase + DIRSEP + 'Python' + PyTag;
  End;
  T := Setting('prefix');
  If OptHas('prefix') And (T <> '') Then
  Begin
    InstPrefix := AbsPath(T);
    InstSite := InstPrefix + DIRSEP + 'Lib' + DIRSEP + 'site-packages';
    InstScripts := InstPrefix + DIRSEP + 'Scripts';
  End;
  T := Setting('target');
  If T <> '' Then
  Begin
    TargetMode := True;
    InstSite := AbsPath(T);
    InstPrefix := InstSite;
    InstScripts := InstSite + DIRSEP + 'bin';
  End;
  T := Setting('root');
  If OptHas('root') And (T <> '') Then
  Begin
    T := AbsPath(T);
    InstSite := T + DriveLess(InstSite);
    InstScripts := T + DriveLess(InstScripts);
    InstPrefix := T + DriveLess(InstPrefix);
  End;
End;

{ variables de la forme $ accolade NOM accolade d'un fichier d'exigences }
Function ExpandVars(Const S : AnsiString) : AnsiString;
Var P, Q : LongInt; N : AnsiString;
Begin
  Result := S;
  P := Pos('${', Result);
  While P > 0 Do
  Begin
    Q := P + 2;
    While (Q <= Length(Result)) And (Result[Q] <> '}') Do Inc(Q);
    If Q > Length(Result) Then Break;
    N := Copy(Result, P + 2, Q - P - 2);
    Result := Copy(Result, 1, P - 1) + GetEnvVar(N) + Copy(Result, Q + 1, Length(Result));
    P := Pos('${', Result);
  End;
End;

{ un fichier ou une adresse de distribution plutot qu'un nom ? }
Function LooksLikePath(Const S : AnsiString) : Boolean;
Var L : AnsiString;
Begin
  L := LowerS(S);
  Result := EndsWith(L, '.whl') Or EndsWith(L, '.tar.gz') Or EndsWith(L, '.zip') Or IsUrl(S) Or
    (Pos('/', S) > 0) Or (Pos('\', S) > 0) Or (S = '.') Or (S = '..');
  If Result And (Pos(' @ ', S) > 0) Then Result := False;
End;

Function AddConstraint(Const T : AnsiString) : Boolean;
Var R : TReq;
Begin
  R := ReqParse(T);
  Result := R.Ok;
  If Not R.Ok Then
  Begin
    PipErr('contrainte invalide : ' + T + ' (' + R.Err + ')');
    Exit;
  End;
  If Not MarkerEval(R.Marker, '') Then Exit;
  AddStr(ConKeys, R.Key);
  AddStr(ConSpecs, R.Spec);
End;

{ ajoute une exigence de l'utilisateur ; Hashes : --hash du fichier }
Function AddUserReq(Const T : AnsiString; Const Hashes : TStrArr) : Boolean;
Var R : TReq; Q : TRq; C : TCand; Err : AnsiString; K : LongInt;
Begin
  Result := False;
  If OptHas('editable') Or StartsWith(T, '-e ') Then
  Begin
    PipErr('les installations modifiables (-e, --editable) ne sont pas prises en charge par le pip d''OS2-Zero');
    Exit;
  End;
  If LooksLikePath(T) Then
  Begin
    If Not CandFromPath(T, C, Err) Then
    Begin
      PipErr(Err);
      Exit;
    End;
    Q.Key := C.Key; Q.Name := C.Name; Q.Spec := ''; SetLength(Q.Extras, 0);
  End
  Else
  Begin
    R := ReqParse(T);
    If Not R.Ok Then
    Begin
      PipErr('exigence invalide : ''' + T + ''' (' + R.Err + ')');
      Exit;
    End;
    If Not MarkerEval(R.Marker, '') Then
    Begin
      Info('Ignor'#130' : ' + R.Name + ' : les marqueurs ''' + R.Marker + ''' ne correspondent pas '#133' votre environnement');
      Result := True;
      Exit;
    End;
    If R.Url <> '' Then
    Begin
      If Not CandFromPath(R.Url, C, Err) Then
      Begin
        PipErr(Err);
        Exit;
      End;
      If C.Key <> R.Key Then
      Begin
        PipErr('le nom de la wheel (' + C.Name + ') ne correspond pas a l''exigence ' + R.Name);
        Exit;
      End;
    End;
    Q.Key := R.Key; Q.Name := R.Name; Q.Spec := R.Spec; Q.Extras := R.Extras;
  End;
  If LooksLikePath(T) Or (R.Url <> '') Then
  Begin
    K := IndexStr(ExplKeys, C.Key);
    If K >= 0 Then ExplC[K] := C
    Else
    Begin
      AddStr(ExplKeys, C.Key);
      K := Length(ExplC);
      SetLength(ExplC, K + 1);
      ExplC[K] := C;
    End;
  End;
  Q.User := True; Q.FromName := ''; Q.FromVer := ''; Q.Text := T;
  RqPush(Q);
  If Flag('upgrade') Then AddUnique(UpgKeys, Q.Key);
  For K := 0 To High(Hashes) Do
  Begin
    AddStr(HashKeys, Q.Key);
    AddStr(HashVals, LowerS(Hashes[K]));
    RequireHashes := True;
  End;
  Result := True;
End;

{ lit un fichier d'exigences (ou de contraintes) }
Function ReadReqFile(Const F0 : AnsiString; Constraint : Boolean; Depth : LongInt) : Boolean;
Var T, F, S, Cur, A, V : AnsiString; L, W, Hs : TStrArr; K, J, P : LongInt;
Begin
  Result := False;
  F := F0;
  If Not IsUrl(F) Then F := AbsPath(F);
  T := '';
  If Not FileRead(F, T) Then
  Begin
    PipErr('impossible d''ouvrir le fichier d''exigences : [Errno 2] No such file or directory: ''' + F0 + '''');
    Exit;
  End;
  If Depth > 10 Then Exit;
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  Cur := '';
  For K := 0 To High(L) Do
  Begin
    S := L[K];
    If (S <> '') And (S[Length(S)] = '\') Then
    Begin
      Cur := Cur + Copy(S, 1, Length(S) - 1) + ' ';
      Continue;
    End;
    S := Cur + S;
    Cur := '';
    { commentaire : # en debut de ligne ou apres un blanc }
    If (S <> '') And (S[1] = '#') Then S := '';
    P := Pos(' #', S);
    If P > 0 Then S := Copy(S, 1, P - 1);
    P := Pos(#9'#', S);
    If P > 0 Then S := Copy(S, 1, P - 1);
    S := TrimS(ExpandVars(S));
    If S = '' Then Continue;
    If S[1] = '-' Then
    Begin
      W := SplitWords(S);
      A := W[0];
      V := '';
      If Pos('=', A) > 0 Then
      Begin
        V := Copy(A, Pos('=', A) + 1, Length(A));
        A := Copy(A, 1, Pos('=', A) - 1);
      End
      Else If Length(W) > 1 Then V := W[1];
      If (A = '-r') Or (A = '--requirement') Then
      Begin
        If Not ReadReqFile(PathResolve(DirName(F), V), Constraint, Depth + 1) Then Exit;
      End
      Else If (A = '-c') Or (A = '--constraint') Then
      Begin
        If Not ReadReqFile(PathResolve(DirName(F), V), True, Depth + 1) Then Exit;
      End
      Else If (A = '-i') Or (A = '--index-url') Then
      Begin
        If Length(IndexUrls) > 0 Then IndexUrls[0] := V Else AddStr(IndexUrls, V);
      End
      Else If A = '--extra-index-url' Then AddUnique(IndexUrls, V)
      Else If (A = '-f') Or (A = '--find-links') Then
      Begin
        If Not IsUrl(V) Then V := PathResolve(DirName(F), V);
        AddUnique(FindLinks, V);
      End
      Else If A = '--no-index' Then NoIndex := True
      Else If A = '--pre' Then AllowPre := True
      Else If A = '--require-hashes' Then RequireHashes := True
      Else If (A = '-e') Or (A = '--editable') Then
      Begin
        PipErr('les installations modifiables (-e) ne sont pas prises en charge par le pip d''OS2-Zero : ' + S);
        Exit;
      End
      Else Dbg('option ignor'#130'e dans ' + F0 + ' : ' + A);
      Continue;
    End;
    { --hash=sha256:... sur la ligne d'une exigence }
    SetLength(Hs, 0);
    P := Pos(' --hash', S);
    While P > 0 Do
    Begin
      A := TrimS(Copy(S, P + 7, Length(S)));
      If (A <> '') And (A[1] = '=') Then A := TrimS(Copy(A, 2, Length(A)));
      W := SplitWords(A);
      If Length(W) = 0 Then AddStr(W, '');
      If StartsWith(LowerS(W[0]), 'sha256:') Then AddStr(Hs, Copy(W[0], 8, 64));
      S := TrimS(Copy(S, 1, P - 1)) + ' ' + Copy(A, Length(W[0]) + 1, Length(A));
      S := TrimS(S);
      P := Pos(' --hash', S);
    End;
    If Constraint Then
    Begin
      If Not AddConstraint(S) Then Exit;
    End
    Else If Not AddUserReq(S, Hs) Then Exit;
  End;
  J := 0;
  If J = 0 Then Result := True;
End;

{ exigences de la ligne de commande et des fichiers -r / -c }
Function CollectReqs : Boolean;
Var L, E : TStrArr; K : LongInt;
Begin
  Result := False;
  SetLength(E, 0);
  SetLength(ExplKeys, 0); SetLength(ExplC, 0); SetLength(UpgKeys, 0);
  SetLength(ConKeys, 0); SetLength(ConSpecs, 0);
  SetLength(HashKeys, 0); SetLength(HashVals, 0);
  RequireHashes := Flag('require-hashes');
  L := OptAll('constraint');
  For K := 0 To High(L) Do
    If Not ReadReqFile(L[K], True, 0) Then Exit;
  For K := 0 To High(PosArgs) Do
    If Not AddUserReq(PosArgs[K], E) Then Exit;
  L := OptAll('requirement');
  For K := 0 To High(L) Do
    If Not ReadReqFile(L[K], False, 0) Then Exit;
  Result := True;
End;

Function JsonDirectUrl(Const C : TCand; Const Sha : AnsiString) : AnsiString;
Begin
  Result := '{"archive_info": {"hash": "sha256=' + Sha + '", "hashes": {"sha256": "' + Sha + '"}}, "url": ' +
    JQuote(C.Url) + '}';
End;

{ verification --require-hashes / --hash }
Function HashOk(Const C : TCand; Const Data : AnsiString) : Boolean;
Var K : LongInt; H : AnsiString; Any, Found : Boolean;
Begin
  Result := True;
  If Not RequireHashes Then Exit;
  H := Sha256Hex(Data);
  Any := False; Found := False;
  For K := 0 To High(HashKeys) Do
    If HashKeys[K] = C.Key Then
    Begin
      Any := True;
      If HashVals[K] = H Then Found := True;
    End;
  If Not Any Then
  Begin
    PipErr('des empreintes sont exig'#130'es (--require-hashes), mais il en manque pour ' + C.Name + ' :' + #10 +
      '    ' + C.Name + '==' + C.Version + ' --hash=sha256:' + H);
    Result := False;
  End
  Else If Not Found Then
  Begin
    PipErr('LES EMPREINTES NE CORRESPONDENT PAS (THESE PACKAGES DO NOT MATCH THE HASHES) :' + #10 +
      '    ' + C.FileName + ' : obtenu sha256 ' + H);
    Result := False;
  End;
End;

Function RqFromReq(Const R : TReq) : TRq;
Begin
  Result.Key := R.Key; Result.Name := R.Name; Result.Spec := R.Spec; Result.Extras := R.Extras;
  Result.User := False; Result.FromName := ''; Result.FromVer := ''; Result.Text := R.Text;
End;

{ conflits apres installation (comme pip : "pip's dependency resolver does
  not currently take into account all the packages that are installed") }
Procedure CheckAfterInstall(Const Changed : TStrArr);
Var A : TDists; K, J, I : LongInt; L, E, Msg : TStrArr; R : TReq; Sites : TStrArr;
Begin
  If Flag('no-warn-conflicts') Or TargetMode Then Exit;
  SetLength(Sites, 0);
  AddStr(Sites, InstSite);
  If Not SamePath(InstSite, SiteDir) Then AddStr(Sites, SiteDir);
  A := ScanSites(Sites);
  SetLength(E, 0);
  SetLength(Msg, 0);
  For K := 0 To High(A) Do
  Begin
    L := MetaDeps(A[K].Meta, E, True);
    For J := 0 To High(L) Do
    Begin
      R := ReqParse(L[J]);
      If Not R.Ok Then Continue;
      If (IndexStr(Changed, A[K].Key) < 0) And (IndexStr(Changed, R.Key) < 0) Then Continue;
      I := FindDist(A, R.Key);
      If I < 0 Then AddStr(Msg, A[K].Name + ' ' + A[K].Version + ' demande ' + R.Name + ', qui n''est pas install'#130'.')
      Else If (R.Spec <> '') And Not SpecMatch(R.Spec, A[I].Version) Then
        AddStr(Msg, A[K].Name + ' ' + A[K].Version + ' demande ' + RqText(RqFromReq(R)) + ', mais vous avez ' +
          A[I].Name + ' ' + A[I].Version + ', incompatible.');
    End;
  End;
  If Length(Msg) = 0 Then Exit;
  PipErr('le r'#130'solveur de pip ne tient pas encore compte de tous les paquets install'#130's. Cela cause ' +
    'les conflits de d'#130'pendances suivants :');
  For K := 0 To High(Msg) Do OutRaw(2, ConMsg(Msg[K]) + #10);
  ExitCode0 := 0;
End;

{ rapport --report (format "1" de pip) }
Procedure WriteReport(Const F : AnsiString);
Var J, I, M, Env : PJ; K, P : LongInt; C : TCand; Meta : AnsiString; Err : AnsiString; Ex : TStrArr;
Begin
  J := JObjV;
  JSetS(J, 'version', '1');
  JSetS(J, 'pip_version', PIP_VERSION);
  I := JArrV;
  For K := 0 To High(OrdList) Do
  Begin
    P := OrdList[K];
    C := PinC[P];
    M := JObjV;
    JSet(M, 'download_info', JObjV);
    If C.Url <> '' Then JSetS(JGet(M, 'download_info'), 'url', C.Url)
    Else JSetS(JGet(M, 'download_info'), 'url', PathToFileUrl(C.LocalPath));
    If C.Sha256 <> '' Then
    Begin
      JSet(JGet(M, 'download_info'), 'archive_info', JObjV);
      JSetS(JGet(JGet(M, 'download_info'), 'archive_info'), 'hash', 'sha256=' + C.Sha256);
    End;
    JSet(M, 'is_direct', JBoolV(IndexStr(ExplKeys, C.Key) >= 0));
    JSet(M, 'is_yanked', JBoolV(C.Yanked));
    Ex := PinEx[P];
    JSet(M, 'requested', JBoolV(False));
    For P := 0 To RQN - 1 Do
      If RQ[P].User And (RQ[P].Key = C.Key) Then JSet(M, 'requested', JBoolV(True));
    JSet(M, 'metadata', JObjV);
    If CandMeta(C, Meta, Err) Then
    Begin
      JSetS(JGet(M, 'metadata'), 'metadata_version', MetaField(Meta, 'Metadata-Version'));
      JSetS(JGet(M, 'metadata'), 'name', MetaField(Meta, 'Name'));
      JSetS(JGet(M, 'metadata'), 'version', MetaField(Meta, 'Version'));
      JSetS(JGet(M, 'metadata'), 'summary', MetaField(Meta, 'Summary'));
    End;
    JAdd(I, M);
  End;
  JSet(J, 'install', I);
  Env := JObjV;
  JSetS(Env, 'implementation_name', 'cpython');
  JSetS(Env, 'implementation_version', PyFull);
  JSetS(Env, 'os_name', 'nt');
  JSetS(Env, 'platform_machine', 'x86');
  JSetS(Env, 'platform_python_implementation', 'CPython');
  JSetS(Env, 'platform_system', 'Windows');
  JSetS(Env, 'python_full_version', PyFull);
  JSetS(Env, 'python_version', PyVer);
  JSetS(Env, 'sys_platform', 'win32');
  JSet(J, 'environment', Env);
  If F = '-' Then EmitRaw(JStringify(J, '  '))
  Else FileWrite(AbsPath(F), JStringify(J, '  ') + #10);
  JFree(J);
End;

Procedure CmdInstall(Mode : LongInt);
Var K, P, I, J : LongInt; C : TCand; Data, Err, Dest, Names, DU, Sha, Meta : AnsiString; ToDo : TIntArr;
    Here : TDists; Done, Changed, L : TStrArr; Ok : Boolean; Sites : TStrArr;
Begin
  SetupIndexes;
  If Mode = MODE_INSTALL Then
  Begin
    If Not SetupScheme Then Exit;
  End;
  IgnoreInst := Flag('ignore-installed') Or (Mode <> MODE_INSTALL) Or TargetMode;
  ForceRe := Flag('force-reinstall');
  UpgEager := LowerS(Setting('upgrade-strategy')) = 'eager';
  If Not Flag('upgrade') Then UpgEager := False;
  SetLength(Installed, 0);
  If Not IgnoreInst Then
  Begin
    SetLength(Sites, 0);
    If Not SamePath(InstSite, SiteDir) And Not SamePath(InstSite, UserSite) Then AddStr(Sites, InstSite)
    Else Sites := SearchSites;
    Installed := ScanSites(Sites);
  End;
  ResetResolver;
  If Not CollectReqs Then Exit;
  If RQN = 0 Then
  Begin
    If (Length(PosArgs) = 0) And (Length(OptAll('requirement')) = 0) Then
      PipErr('vous devez indiquer au moins une exigence '#133' ' + CmdName + ' (voir "pip help ' + CmdName + '")');
    Exit;
  End;
  If Not Resolve Then
  Begin
    ReportFail;
    ExitCode0 := 1;
    Exit;
  End;
  If OptHas('report') Then WriteReport(OptVal('report'));
  { ce qu'il faut installer ou telecharger, dans l'ordre }
  SetLength(ToDo, 0);
  For K := 0 To High(OrdList) Do
  Begin
    P := OrdList[K];
    If PinC[P].Inst >= 0 Then Continue;
    I := Length(ToDo);
    SetLength(ToDo, I + 1);
    ToDo[I] := P;
  End;
  If Length(ToDo) = 0 Then Exit;
  { nom affiche : celui du METADATA (charset-normalizer, pas charset_normalizer) }
  For K := 0 To High(ToDo) Do
  Begin
    C := PinC[ToDo[K]];
    Meta := '';
    If CandMeta(C, Meta, Err) Then
    Begin
      Meta := MetaField(Meta, 'Name');
      If Meta <> '' Then PinC[ToDo[K]].Name := Meta;
    End;
  End;
  If Flag('dry-run') Then
  Begin
    Names := '';
    For K := 0 To High(ToDo) Do Names := Names + ' ' + PinC[ToDo[K]].Name + '-' + PinC[ToDo[K]].Version;
    If Mode = MODE_INSTALL Then Info('Installerait :' + Names) Else Info('T'#130'l'#130'chargerait :' + Names);
    Exit;
  End;
  { telechargements (et verification des empreintes) }
  For K := 0 To High(ToDo) Do
  Begin
    C := PinC[ToDo[K]];
    If Not CandData(C, Data, Err) Then
    Begin
      PipErr(Err);
      Exit;
    End;
    If Not HashOk(C, Data) Then Exit;
  End;
  If Mode <> MODE_INSTALL Then
  Begin
    If Mode = MODE_DOWNLOAD Then Dest := Setting('dest') Else Dest := Setting('wheel-dir');
    If Dest = '' Then Dest := GetCwd;
    Dest := AbsPath(Dest);
    MakeDirs(Dest);
    Names := '';
    For K := 0 To High(ToDo) Do
    Begin
      C := PinC[ToDo[K]];
      CandData(C, Data, Err);
      If Not FileWrite(Dest + DIRSEP + C.FileName, Data) Then
      Begin
        PipErr('impossible d'''#130'crire ' + Dest + DIRSEP + C.FileName);
        Exit;
      End;
      Info('Enregistr'#130' : ' + Dest + DIRSEP + C.FileName);
      If Names <> '' Then Names := Names + ' ';
      Names := Names + C.Name;
    End;
    If Mode = MODE_DOWNLOAD Then Info('T'#130'l'#130'charg'#130' avec succ'#138's : ' + Names);
    Exit;
  End;
  { installation }
  Names := '';
  For K := 0 To High(ToDo) Do
  Begin
    If K > 0 Then Names := Names + ', ';
    Names := Names + PinC[ToDo[K]].Name;
  End;
  Info('Installation des paquets collect'#130's : ' + Names);
  SetLength(Done, 0);
  SetLength(Changed, 0);
  SetLength(AllScripts, 0);
  For K := 0 To High(ToDo) Do
  Begin
    C := PinC[ToDo[K]];
    SetLength(Here, 0);
    ScanSite(InstSite, Here);
    I := FindDist(Here, C.Key);
    If I >= 0 Then
    Begin
      Info('  Tentative de d'#130'sinstallation : ' + Here[I].Name);
      Info('    Installation existante trouv'#130'e : ' + Here[I].Name + ' ' + Here[I].Version);
      Info('    D'#130'sinstallation de ' + Here[I].Name + '-' + Here[I].Version + ' :');
      If Not UninstallDist(Here[I], False, Err) Then
      Begin
        PipErr(Err);
        Exit;
      End;
      Info('      ' + Here[I].Name + '-' + Here[I].Version + ' d'#130'sinstall'#130' avec succ'#138's');
    End;
    Data := '';
    If Not CandData(C, Data, Err) Then
    Begin
      PipErr(Err);
      Exit;
    End;
    Dbg('  ' + C.FileName + ' : ' + IStr(Length(Data)) + ' octets, sha256 ' + Sha256Hex(Data));
    DU := '';
    If IndexStr(ExplKeys, C.Key) >= 0 Then
    Begin
      Sha := Sha256Hex(Data);
      DU := JsonDirectUrl(C, Sha);
    End;
    Ok := False;
    For J := 0 To RQN - 1 Do
      If RQ[J].User And (RQ[J].Key = C.Key) Then Ok := True;
    If Not InstallWheel(Data, C.FileName, Ok, DU, Err) Then
    Begin
      PipErr('impossible d''installer ' + C.Name + ' : ' + Err);
      Exit;
    End;
    For J := 0 To High(ScriptsMade) Do AddStr(AllScripts, ScriptsMade[J]);
    AddStr(Done, C.Name + '-' + C.Version);
    AddStr(Changed, C.Key);
  End;
  ScriptsMade := AllScripts;
  WarnScripts;
  If Not TargetMode And (SamePath(InstSite, SiteDir) Or SamePath(InstSite, UserSite)) Then EnsurePipStub(InstSite);
  CheckAfterInstall(Changed);
  { "Successfully installed" : noms tries }
  L := Done;
  For K := 1 To High(L) Do
  Begin
    Data := L[K];
    J := K - 1;
    While (J >= 0) And (LowerS(L[J]) > LowerS(Data)) Do
    Begin
      L[J + 1] := L[J];
      Dec(J);
    End;
    L[J + 1] := Data;
  End;
  Info('Install'#130' avec succ'#138's : ' + JoinStr(L, ' '));
End;

{ ==================================================================== }
{ Partie 16 - pip uninstall, list, freeze, show, check, inspect         }
{ ==================================================================== }

Function AskYes(Const Q : AnsiString) : Boolean;
Var L : AnsiString;
Begin
  OutRaw(1, ConMsg(Q));
  If Not ReadStdLine(L) Then L := '';
  L := LowerS(TrimS(L));
  Result := (L = '') Or (L = 'y') Or (L = 'yes') Or (L = 'o') Or (L = 'oui');
End;

Procedure CmdUninstall;
Var A : TDists; Names, L, View : TStrArr; K, I, J : LongInt; R : TReq; T, Err : AnsiString; Yes, RecOk : Boolean;
Begin
  SetLength(Names, 0);
  For K := 0 To High(PosArgs) Do AddStr(Names, PosArgs[K]);
  L := OptAll('requirement');
  For K := 0 To High(L) Do
  Begin
    T := '';
    If Not FileRead(AbsPath(L[K]), T) Then
    Begin
      PipErr('impossible d''ouvrir le fichier d''exigences : ' + L[K]);
      Exit;
    End;
    View := SplitStr(ReplaceAll(T, #13, ''), #10);
    For J := 0 To High(View) Do
    Begin
      T := TrimS(View[J]);
      If Pos('#', T) > 0 Then T := TrimS(Copy(T, 1, Pos('#', T) - 1));
      If (T <> '') And (T[1] <> '-') Then AddStr(Names, T);
    End;
  End;
  If Length(Names) = 0 Then
  Begin
    PipErr('vous devez indiquer au moins une exigence '#133' uninstall (voir "pip help uninstall")');
    Exit;
  End;
  A := ScanSites(SearchSites);
  Yes := Flag('yes');
  For K := 0 To High(Names) Do
  Begin
    R := ReqParse(Names[K]);
    If Not R.Ok Then
    Begin
      PipErr('exigence invalide : ''' + Names[K] + '''');
      Continue;
    End;
    I := FindDist(A, R.Key);
    If I < 0 Then
    Begin
      Warn(R.Name + ' ignor'#130' : il n''est pas install'#130'.');
      Continue;
    End;
    If R.Key = 'pip' Then
    Begin
      PipErr('pip est la commande PIP.EXE d''OS2-Zero : il ne se d'#130'sinstalle pas (fichiers ' +
        A[I].InfoDir + ' laiss'#130's en place).');
      Continue;
    End;
    Info('Installation existante trouv'#130'e : ' + A[I].Name + ' ' + A[I].Version);
    Info('D'#130'sinstallation de ' + A[I].Name + '-' + A[I].Version + ' :');
    If Not Yes Then
    Begin
      View := RemovalView(A[I], RecordPaths(A[I], RecOk));
      Info('  Fichiers '#133' retirer :');
      For J := 0 To High(View) Do Info('    ' + DispPath(View[J]));
      If Not AskYes('Continuer (O/n) ? ') Then
      Begin
        Info('Abandon.');
        Continue;
      End;
    End;
    If Not UninstallDist(A[I], True, Err) Then PipErr(Err);
  End;
End;

{ derniere version disponible (wheel pure) d'un projet ; '' si aucune }
Function LatestVersion(Const Key : AnsiString) : AnsiString;
Var I, K : LongInt; L : TCands;
Begin
  Result := '';
  I := ProjectCands(Key);
  L := ProjList[I];
  For K := 0 To High(L) Do
  Begin
    If L[K].IsSdist Or Not L[K].Supported Or L[K].Yanked Then Continue;
    If Not ReqPyOk(L[K].ReqPy) Then Continue;
    If VIsPre(L[K].Version) And Not AllowPre Then Continue;
    If (Result = '') Or (VCmp(L[K].Version, Result) > 0) Then Result := L[K].Version;
  End;
End;

{ la distribution est-elle demandee par une autre ? }
Function RequiredBy(Const A : TDists; Const Key : AnsiString) : TStrArr;
Var K, J : LongInt; D : TStrArr;
Begin
  SetLength(Result, 0);
  For K := 0 To High(A) Do
  Begin
    D := DistDepKeys(A[K]);
    For J := 0 To High(D) Do
      If D[J] = Key Then AddUnique(Result, A[K].Name);
  End;
End;

Procedure SortStrsI(Var L : TStrArr);
Var K, J : LongInt; T : AnsiString;
Begin
  For K := 1 To High(L) Do
  Begin
    T := L[K];
    J := K - 1;
    While (J >= 0) And (LowerS(L[J]) > LowerS(T)) Do
    Begin
      L[J + 1] := L[J];
      Dec(J);
    End;
    L[J + 1] := T;
  End;
End;

Procedure CmdList;
Var A, B : TDists; K, J, N : LongInt; Fmt, Lat : AnsiString; Ex : TStrArr; Cols : Array Of TStrArr;
    W : TIntArr; Line : AnsiString; Js, O : PJ; Outd, Upd, Verb : Boolean; Lats : TStrArr;
Begin
  SetupIndexes;
  A := ScanSites(SearchSites);
  Ex := OptAll('exclude');
  For K := 0 To High(Ex) Do Ex[K] := NormName(Ex[K]);
  Outd := OptHas('outdated');
  Upd := OptHas('uptodate');
  If Outd And Upd Then
  Begin
    PipErr('les options "--outdated" et "--uptodate" ne peuvent pas '#136'tre combin'#130'es.');
    Exit;
  End;
  SetLength(B, 0);
  SetLength(Lats, 0);
  For K := 0 To High(A) Do
  Begin
    If IndexStr(Ex, A[K].Key) >= 0 Then Continue;
    If OptHas('editable') Then Continue;
    If OptHas('not-required') And (Length(RequiredBy(A, A[K].Key)) > 0) Then Continue;
    Lat := '';
    If Outd Or Upd Then
    Begin
      Lat := LatestVersion(A[K].Key);
      If Lat = '' Then Continue;
      If Outd And (VCmp(Lat, A[K].Version) <= 0) Then Continue;
      If Upd And (VCmp(Lat, A[K].Version) > 0) Then Continue;
    End;
    N := Length(B);
    SetLength(B, N + 1);
    B[N] := A[K];
    AddStr(Lats, Lat);
  End;
  Fmt := LowerS(Setting('format'));
  If Fmt = '' Then Fmt := 'columns';
  If Fmt = 'freeze' Then
  Begin
    If Outd Then
    Begin
      PipErr('les options "--outdated" et "--format=freeze" ne peuvent pas '#136'tre combin'#130'es.');
      Exit;
    End;
    For K := 0 To High(B) Do Emit(B[K].Name + '==' + B[K].Version);
    Exit;
  End;
  If Fmt = 'json' Then
  Begin
    Js := JArrV;
    For K := 0 To High(B) Do
    Begin
      O := JObjV;
      JSetS(O, 'name', B[K].Name);
      JSetS(O, 'version', B[K].Version);
      If Outd Then
      Begin
        JSetS(O, 'latest_version', Lats[K]);
        JSetS(O, 'latest_filetype', 'wheel');
      End;
      If VerboseN > 0 Then
      Begin
        JSetS(O, 'location', B[K].Site);
        JSetS(O, 'installer', B[K].Installer);
      End;
      JAdd(Js, O);
    End;
    EmitJson(JStringify(Js, #0));
    JFree(Js);
    Exit;
  End;
  If Fmt <> 'columns' Then
  Begin
    PipErr('format invalide : ''' + Fmt + ''' (columns, freeze, json)');
    ExitCode0 := 2;
    Exit;
  End;
  If Length(B) = 0 Then Exit;
  Verb := VerboseN > 0;
  SetLength(Cols, Length(B) + 1);
  SetLength(Ex, 0);
  AddStr(Ex, 'Package'); AddStr(Ex, 'Version');
  If Outd Then
  Begin
    AddStr(Ex, 'Latest'); AddStr(Ex, 'Type');
  End;
  If Verb Then
  Begin
    AddStr(Ex, 'Location'); AddStr(Ex, 'Installer');
  End;
  Cols[0] := Ex;
  For K := 0 To High(B) Do
  Begin
    SetLength(Ex, 0);
    AddStr(Ex, B[K].Name); AddStr(Ex, B[K].Version);
    If Outd Then
    Begin
      AddStr(Ex, Lats[K]); AddStr(Ex, 'wheel');
    End;
    If Verb Then
    Begin
      AddStr(Ex, DispPath(B[K].Site)); AddStr(Ex, B[K].Installer);
    End;
    Cols[K + 1] := Ex;
  End;
  SetLength(W, Length(Cols[0]));
  For J := 0 To High(W) Do W[J] := 0;
  For K := 0 To High(Cols) Do
  Begin
    Ex := Cols[K];
    For J := 0 To High(W) Do
      If Length(Ex[J]) > W[J] Then W[J] := Length(Ex[J]);
  End;
  For K := 0 To High(Cols) Do
  Begin
    Line := '';
    Ex := Cols[K];
    For J := 0 To High(W) Do
    Begin
      If J > 0 Then Line := Line + ' ';
      If J < High(W) Then Line := Line + PadR(Ex[J], W[J]) Else Line := Line + Ex[J];
    End;
    Emit(TrimRightS(Line));
    If K = 0 Then
    Begin
      Line := '';
      For J := 0 To High(W) Do
      Begin
        If J > 0 Then Line := Line + ' ';
        Line := Line + RepStr('-', W[J]);
      End;
      Emit(Line);
    End;
  End;
End;

{ url d'origine (direct_url.json) }
Function DirectUrlOf(Const D : TDist) : AnsiString;
Var J : PJ;
Begin
  Result := '';
  If D.DirectUrl = '' Then Exit;
  J := JParse(D.DirectUrl);
  If J = Nil Then Exit;
  If JGet(J, 'dir_info') = Nil Then Result := JS(J, 'url');
  JFree(J);
End;

Procedure CmdFreeze;
Var A : TDists; K : LongInt; Ex : TStrArr; U : AnsiString; All : Boolean;
Begin
  A := ScanSites(SearchSites);
  Ex := OptAll('exclude');
  For K := 0 To High(Ex) Do Ex[K] := NormName(Ex[K]);
  All := OptHas('all');
  For K := 0 To High(A) Do
  Begin
    If IndexStr(Ex, A[K].Key) >= 0 Then Continue;
    If Not All And ((A[K].Key = 'pip') Or (A[K].Key = 'setuptools') Or (A[K].Key = 'wheel') Or
       (A[K].Key = 'distribute')) Then Continue;
    U := DirectUrlOf(A[K]);
    If U <> '' Then Emit(A[K].Name + ' @ ' + U) Else Emit(A[K].Name + '==' + A[K].Version);
  End;
End;

{ page d'accueil : Home-page, sinon Project-URL "Homepage" (pip 23.1+) }
Function HomePage(Const N, V : TStrArr) : AnsiString;
Var L : TStrArr; K, P : LongInt; Lb : AnsiString;
Begin
  Result := MGet(N, V, 'Home-page');
  If Result <> '' Then Exit;
  L := MAll(N, V, 'Project-URL');
  For K := 0 To High(L) Do
  Begin
    P := Pos(',', L[K]);
    If P = 0 Then Continue;
    Lb := LowerS(ReplaceAll(ReplaceAll(TrimS(Copy(L[K], 1, P - 1)), '-', ''), '_', ''));
    If (Lb = 'homepage') Or (Lb = 'home') Then
    Begin
      Result := TrimS(Copy(L[K], P + 1, Length(L[K])));
      Exit;
    End;
  End;
End;

Procedure CmdShow;
Var A : TDists; K, I, J : LongInt; R : TReq; N, V, Deps, L, Miss : TStrArr; Body, S, T : AnsiString;
    Ok, First : Boolean; E : TStrArr;
Begin
  If Length(PosArgs) = 0 Then
  Begin
    PipErr('Please provide a package name or names.');
    Exit;
  End;
  A := ScanSites(SearchSites);
  SetLength(Miss, 0);
  First := True;
  SetLength(E, 0);
  For K := 0 To High(PosArgs) Do
  Begin
    R := ReqParse(PosArgs[K]);
    I := -1;
    If R.Ok Then I := FindDist(A, R.Key);
    If I < 0 Then
    Begin
      AddStr(Miss, PosArgs[K]);
      Continue;
    End;
    If Not First Then Emit('---');
    First := False;
    MetaParse(A[I].Meta, N, V, Body);
    Emit('Name: ' + A[I].Name);
    Emit('Version: ' + A[I].Version);
    Emit('Summary: ' + MGet(N, V, 'Summary'));
    Emit('Home-page: ' + HomePage(N, V));
    Emit('Author: ' + MGet(N, V, 'Author'));
    Emit('Author-email: ' + MGet(N, V, 'Author-email'));
    S := MGet(N, V, 'License');
    If S = '' Then S := MGet(N, V, 'License-Expression');
    Emit('License: ' + S);
    Emit('Location: ' + DispPath(A[I].Site));
    Deps := MetaDeps(A[I].Meta, E, True);
    SetLength(L, 0);
    For J := 0 To High(Deps) Do
    Begin
      R := ReqParse(Deps[J]);
      AddUnique(L, R.Name);
    End;
    SortStrsI(L);
    Emit('Requires: ' + JoinStr(L, ', '));
    L := RequiredBy(A, A[I].Key);
    SortStrsI(L);
    Emit('Required-by: ' + JoinStr(L, ', '));
    If VerboseN > 0 Then
    Begin
      Emit('Metadata-Version: ' + MGet(N, V, 'Metadata-Version'));
      Emit('Installer: ' + A[I].Installer);
      Emit('Classifiers:');
      L := MAll(N, V, 'Classifier');
      For J := 0 To High(L) Do Emit('  ' + L[J]);
      Emit('Entry-points:');
      T := '';
      If FileRead(A[I].InfoDir + DIRSEP + 'entry_points.txt', T) Then
      Begin
        L := SplitStr(ReplaceAll(T, #13, ''), #10);
        For J := 0 To High(L) Do
          If TrimS(L[J]) <> '' Then Emit('  ' + TrimS(L[J]));
      End;
      Emit('Project-URLs:');
      L := MAll(N, V, 'Project-URL');
      For J := 0 To High(L) Do Emit('  ' + L[J]);
    End;
    If OptHas('files') Then
    Begin
      L := RecordPaths(A[I], Ok);
      If Not Ok Then Emit('Cannot locate RECORD or installed-files.txt')
      Else
      Begin
        Emit('Files:');
        For J := 0 To High(L) Do
          If IS_OS2 Then Emit('  ' + ToNative(L[J])) Else Emit('  ' + L[J]);
      End;
    End;
  End;
  If Length(Miss) > 0 Then
  Begin
    Warn('paquet(s) introuvable(s) : ' + JoinStr(Miss, ', '));
    ExitCode0 := 1;
  End;
End;

Procedure CmdCheck;
Var A : TDists; K, J, I, Bad : LongInt; L, E : TStrArr; R : TReq;
Begin
  A := ScanSites(SearchSites);
  SetLength(E, 0);
  Bad := 0;
  For K := 0 To High(A) Do
  Begin
    L := MetaDeps(A[K].Meta, E, True);
    For J := 0 To High(L) Do
    Begin
      R := ReqParse(L[J]);
      If Not R.Ok Then Continue;
      I := FindDist(A, R.Key);
      If I < 0 Then
      Begin
        Emit(A[K].Name + ' ' + A[K].Version + ' requires ' + R.Name + ', which is not installed.');
        Inc(Bad);
      End
      Else If (R.Spec <> '') And Not SpecMatch(R.Spec, A[I].Version) Then
      Begin
        Emit(A[K].Name + ' ' + A[K].Version + ' has requirement ' + R.Name + SpecText(R.Spec) + ', but you have ' +
          A[I].Name + ' ' + A[I].Version + '.');
        Inc(Bad);
      End;
    End;
    If Not ReqPyOk(MetaField(A[K].Meta, 'Requires-Python')) Then
    Begin
      Emit(A[K].Name + ' ' + A[K].Version + ' requires Python ' + MetaField(A[K].Meta, 'Requires-Python') +
        ', but you have Python ' + PyFull + '.');
      Inc(Bad);
    End;
  End;
  If Bad = 0 Then Emit('No broken requirements found.')
  Else ExitCode0 := 1;
End;

{ METADATA -> JSON (PEP 566, comme importlib.metadata.json) }
Function MetaJson(Const Meta : AnsiString) : PJ;
Var N, V : TStrArr; Body, K2 : AnsiString; K : LongInt; Multi : AnsiString;
Begin
  Result := JObjV;
  MetaParse(Meta, N, V, Body);
  Multi := ' classifier requires_dist provides_extra project_url platform supported_platform dynamic ' +
    'license_file obsoletes_dist provides_dist requires_external ';
  For K := 0 To High(N) Do
  Begin
    K2 := ReplaceChar(LowerS(N[K]), '-', '_');
    If K2 = 'keywords' Then
    Begin
      If JGet(Result, 'keywords') = Nil Then JSet(Result, 'keywords', JArrV);
      Continue;
    End;
    If Pos(' ' + K2 + ' ', Multi) > 0 Then
    Begin
      If JGet(Result, K2) = Nil Then JSet(Result, K2, JArrV);
      JAdd(JGet(Result, K2), JStrV(V[K]));
    End
    Else JSetS(Result, K2, V[K]);
  End;
  If MGet(N, V, 'Keywords') <> '' Then
  Begin
    JSet(Result, 'keywords', JArrV);
    N := SplitStr(ReplaceChar(MGet(N, V, 'Keywords'), ' ', ','), ',');
    For K := 0 To High(N) Do
      If TrimS(N[K]) <> '' Then JAdd(JGet(Result, 'keywords'), JStrV(TrimS(N[K])));
  End;
  If Body <> '' Then JSetS(Result, 'description', Body);
End;

Function EnvJson : PJ;
Begin
  Result := JObjV;
  JSetS(Result, 'implementation_name', 'cpython');
  JSetS(Result, 'implementation_version', PyFull);
  JSetS(Result, 'os_name', 'nt');
  JSetS(Result, 'platform_machine', 'x86');
  JSetS(Result, 'platform_release', '');
  JSetS(Result, 'platform_system', 'Windows');
  JSetS(Result, 'platform_version', '');
  JSetS(Result, 'python_full_version', PyFull);
  JSetS(Result, 'platform_python_implementation', 'CPython');
  JSetS(Result, 'python_version', PyVer);
  JSetS(Result, 'sys_platform', 'win32');
End;

Procedure CmdInspect;
Var A : TDists; J, L, O, D : PJ; K : LongInt;
Begin
  A := ScanSites(SearchSites);
  J := JObjV;
  JSetS(J, 'version', '1');
  JSetS(J, 'pip_version', PIP_VERSION);
  L := JArrV;
  For K := 0 To High(A) Do
  Begin
    O := JObjV;
    JSet(O, 'metadata', MetaJson(A[K].Meta));
    JSetS(O, 'metadata_location', A[K].InfoDir);
    If A[K].DirectUrl <> '' Then
    Begin
      D := JParse(A[K].DirectUrl);
      If D <> Nil Then JSet(O, 'direct_url', D);
    End;
    JSet(O, 'installer', JStrV(A[K].Installer));
    JSet(O, 'requested', JBoolV(A[K].Requested));
    JAdd(L, O);
  End;
  JSet(J, 'installed', L);
  JSet(J, 'environment', EnvJson);
  EmitJson(JStringify(J, '  '));
  JFree(J);
End;

{ ==================================================================== }
{ Partie 17 - pip search, index, cache, config, hash, debug, completion }
{ ==================================================================== }

Procedure CmdSearch;
Var Q : AnsiString; P, F : PJ; K, N, J : LongInt; Nm, Summ, Ver, V, T1, T2, T3, T4 : AnsiString; Fs : PJ;
Begin
  If Length(PosArgs) = 0 Then
  Begin
    PipErr('Missing required argument (search query).');
    Exit;
  End;
  Q := LowerS(JoinStr(PosArgs, ' '));
  SetupIndexes;
  If ZeroMode <> 1 Then
  Begin
    OutRaw(2, ConMsg('ERREUR : XMLRPC request failed [code: -32500]') + #10);
    OutRaw(2, ConMsg('RuntimeError: PyPI ne prend plus en charge ''pip search'' (ni la recherche XML-RPC). ' +
      'Utilisez https://pypi.org/search (dans un navigateur). Voir ' +
      'https://warehouse.pypa.io/api-reference/xml-rpc.html#deprecated-methods.') + #10);
    ExitCode0 := 1;
  End;
  If (ZeroMode = 2) Or Not ZeroLoad Then Exit;
  P := JGet(ZeroJ, 'projects');
  If P = Nil Then Exit;
  N := 0;
  For K := 0 To P^.N - 1 Do
  Begin
    F := P^.Vals[K];
    Nm := JS(F, 'name');
    Summ := JS(F, 'summary');
    If (Pos(Q, LowerS(Nm)) = 0) And (Pos(Q, LowerS(Summ)) = 0) Then Continue;
    If N = 0 Then
    Begin
      If ZeroMode <> 1 Then OutRaw(1, #10);
      Info('Index local d''OS2-Zero (' + ZeroDir + ') :');
    End;
    Inc(N);
    Ver := '';
    Fs := JGet(F, 'files');
    If Fs <> Nil Then
      For J := 0 To Fs^.N - 1 Do
      Begin
        V := '';
        If WheelInfo(JS(Fs^.Vals[J], 'filename'), T1, V, T2, T3, T4) Then;
        If (V <> '') And ((Ver = '') Or (VCmp(V, Ver) > 0)) Then Ver := V;
      End;
    Emit(PadR(Nm + ' (' + Ver + ')', 30) + ' - ' + Summ);
  End;
  If N > 0 Then ExitCode0 := 0;
End;

Procedure CmdIndex;
Var Sub, Key, Ins : AnsiString; I, K : LongInt; L : TCands; Vers : TStrArr; A : TDists; R : TReq;
Begin
  If Length(PosArgs) = 0 Then
  Begin
    PipErr('Need an action (versions) to perform.');
    Exit;
  End;
  Sub := LowerS(PosArgs[0]);
  If Sub <> 'versions' Then
  Begin
    PipErr('Need an action (versions) to perform.');
    Exit;
  End;
  If Length(PosArgs) < 2 Then
  Begin
    PipErr('You need to specify exactly one argument');
    Exit;
  End;
  Warn('pip index est une commande exp'#130'rimentale. Elle peut changer ou dispara'#140'tre dans une ' +
    'prochaine version sans avertissement.');
  SetupIndexes;
  R := ReqParse(PosArgs[1]);
  Key := R.Key;
  I := ProjectCands(Key);
  L := ProjList[I];
  SetLength(Vers, 0);
  For K := 0 To High(L) Do
    If Not L[K].IsSdist And L[K].Supported And Not L[K].Yanked And (IgnoreReqPy Or ReqPyOk(L[K].ReqPy)) And
       (AllowPre Or Not VIsPre(L[K].Version)) Then AddUnique(Vers, VNorm(L[K].Version));
  If Length(Vers) = 0 Then
  Begin
    PipErr('aucune distribution correspondante trouv'#130'e pour ' + PosArgs[1]);
    Exit;
  End;
  For K := 1 To High(Vers) Do
  Begin
    Ins := Vers[K];
    I := K - 1;
    While (I >= 0) And (VCmp(Vers[I], Ins) < 0) Do
    Begin
      Vers[I + 1] := Vers[I];
      Dec(I);
    End;
    Vers[I + 1] := Ins;
  End;
  Emit(R.Name + ' (' + Vers[0] + ')');
  Emit('Available versions: ' + JoinStr(Vers, ', '));
  A := ScanSites(SearchSites);
  I := FindDist(A, Key);
  If I >= 0 Then
  Begin
    Emit('  INSTALLED: ' + A[I].Version);
    Emit('  LATEST:    ' + Vers[0]);
  End;
End;

{ ---- cache ---- }

Function DirFiles(Const D : AnsiString; Var Size : Int64) : TStrArr;
Var Names : TStrArr; Kinds : TIntArr; K, J : LongInt; Sub : TStrArr; S : Int64; T : AnsiString;
Begin
  SetLength(Result, 0);
  If Not ListDir(D, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
    If Kinds[K] = 2 Then
    Begin
      S := 0;
      Sub := DirFiles(D + DIRSEP + Names[K], S);
      Size := Size + S;
      For J := 0 To High(Sub) Do AddStr(Result, Sub[J]);
    End
    Else
    Begin
      AddStr(Result, D + DIRSEP + Names[K]);
      T := '';
      If FileRead(D + DIRSEP + Names[K], T) Then Size := Size + Length(T);
    End;
End;

Procedure CmdCache;
Var Sub, Cd, Pat : AnsiString; L : TStrArr; Sz, Sz2 : Int64; K, N : LongInt; T : AnsiString;
Begin
  If Length(PosArgs) = 0 Then
  Begin
    PipErr('Need an action (dir, info, list, remove, purge) to perform.');
    Exit;
  End;
  Sub := LowerS(PosArgs[0]);
  Cd := CacheDir;
  If Cd = '' Then
  Begin
    PipErr('pip cache commands can not function since cache is disabled.');
    Exit;
  End;
  If Sub = 'dir' Then Emit(Cd)
  Else If Sub = 'info' Then
  Begin
    Sz := 0;
    L := DirFiles(Cd + DIRSEP + 'http-v2', Sz);
    N := Length(L);
    Sz2 := 0;
    L := DirFiles(Cd + DIRSEP + 'wheels', Sz2);
    Emit('Package index page cache location (pip v23.3+): ' + Cd + DIRSEP + 'http-v2');
    Emit('Package index page cache location (older pips): ' + Cd + DIRSEP + 'http');
    Emit('Package index page cache size: ' + PipSize(Sz));
    Emit('Number of HTTP files: ' + IStr(N));
    Emit('Locally built wheels location: ' + Cd + DIRSEP + 'wheels');
    Emit('Locally built wheels size: ' + PipSize(Sz2));
    Emit('Number of locally built wheels: ' + IStr(Length(L)));
  End
  Else If Sub = 'list' Then
  Begin
    Sz := 0;
    L := DirFiles(Cd + DIRSEP + 'wheels', Sz);
    If Length(PosArgs) > 1 Then Pat := LowerS(PosArgs[1]) Else Pat := '*';
    N := 0;
    For K := 0 To High(L) Do
      If EndsWith(LowerS(L[K]), '.whl') And GlobMatch(Pat + '-*', LowerS(BaseName(L[K]))) Or
         (EndsWith(LowerS(L[K]), '.whl') And (Pat = '*')) Then
      Begin
        If N = 0 Then
          If LowerS(Setting('format')) <> 'abspath' Then
          Begin
            Emit('Cache contents:');
            Emit('');
          End;
        Inc(N);
        T := '';
        FileRead(L[K], T);
        If LowerS(Setting('format')) = 'abspath' Then Emit(L[K])
        Else Emit(' - ' + BaseName(L[K]) + ' (' + PipSize(Length(T)) + ')');
      End;
    If (N = 0) And (LowerS(Setting('format')) <> 'abspath') Then Emit('No locally built wheels cached.');
  End
  Else If (Sub = 'purge') Or (Sub = 'remove') Then
  Begin
    If (Sub = 'remove') And (Length(PosArgs) < 2) Then
    Begin
      PipErr('Please provide a pattern');
      Exit;
    End;
    Sz := 0;
    L := DirFiles(Cd, Sz);
    N := 0;
    For K := 0 To High(L) Do
    Begin
      If (Sub = 'remove') And Not (EndsWith(LowerS(L[K]), '.whl') And
         GlobMatch(LowerS(PosArgs[1]) + '-*', LowerS(BaseName(L[K])))) Then Continue;
      If RemoveFile(L[K]) Then Inc(N);
    End;
    If (Sub = 'remove') And (N = 0) Then Warn('No matching packages for pattern "' + PosArgs[1] + '"');
    Emit('Files removed: ' + IStr(N));
  End
  Else PipErr('Need an action (dir, info, list, remove, purge) to perform.');
End;

{ ---- config ---- }

Function CfgTargetFile : AnsiString;
Begin
  If OptHas('global') Then Result := CfgFileG
  Else If OptHas('site') Then Result := CfgFileS
  Else If OptHas('user') Then Result := CfgFileU
  Else If InConda Then Result := CfgFileS
  Else Result := CfgFileU;
End;

{ reecrit un fichier INI a partir de ses valeurs }
Function IniWrite(Const F : AnsiString; Const Sec, Key, Val : TStrArr) : Boolean;
Var Secs, L : TStrArr; K, J, I : LongInt; T : AnsiString;
Begin
  SetLength(Secs, 0);
  For K := 0 To High(Sec) Do AddUnique(Secs, Sec[K]);
  T := '';
  For J := 0 To High(Secs) Do
  Begin
    If T <> '' Then T := T + #10;
    T := T + '[' + Secs[J] + ']' + #10;
    For K := 0 To High(Key) Do
      If Sec[K] = Secs[J] Then
      Begin
        L := SplitStr(Val[K], #10);
        T := T + Key[K] + ' = ' + L[0] + #10;
        For I := 1 To High(L) Do T := T + '    ' + L[I] + #10;
      End;
  End;
  MakeDirs(DirName(F));
  Result := FileWrite(F, T);
End;

Procedure SplitCfgName(Const N : AnsiString; Var S, K : AnsiString);
Var P : LongInt;
Begin
  P := Pos('.', N);
  If P = 0 Then
  Begin
    S := ''; K := '';
    Exit;
  End;
  S := LowerS(Copy(N, 1, P - 1));
  K := CfgNormKey(Copy(N, P + 1, Length(N)));
End;

Procedure CmdConfig;
Var Sub, F, S, K2, T, Ed : AnsiString; Sec, Key, Val, Fr, Names : TStrArr; K, I : LongInt; A : TStrArr;
Begin
  If Length(PosArgs) = 0 Then
  Begin
    PipErr('Need an action (debug, edit, get, list, set, unset) to perform.');
    Exit;
  End;
  Sub := LowerS(PosArgs[0]);
  If Sub = 'list' Then
  Begin
    For K := 0 To High(CfgKey) Do Emit(CfgSec[K] + '.' + CfgKey[K] + '=''' + CfgVal[K] + '''');
    Names := EnvNames;
    For K := 0 To High(Names) Do
      If StartsWith(UpperS(Names[K]), 'PIP_') And (UpperS(Names[K]) <> 'PIP_CONFIG_FILE') And
         (UpperS(Names[K]) <> 'PIP_EXE') Then
        Emit(':env:.' + ReplaceChar(LowerS(Copy(Names[K], 5, Length(Names[K]))), '_', '-') + '=''' +
          GetEnvVar(Names[K]) + '''');
    Exit;
  End;
  If Sub = 'debug' Then
  Begin
    Emit('env_var:');
    If GetEnvVar('PIP_CONFIG_FILE') <> '' Then Emit('  ' + GetEnvVar('PIP_CONFIG_FILE'));
    Emit('env:');
    Names := EnvNames;
    For K := 0 To High(Names) Do
      If StartsWith(UpperS(Names[K]), 'PIP_') Then Emit('  ' + Names[K] + '=' + GetEnvVar(Names[K]));
    SetLength(A, 3);
    A[0] := CfgFileG; A[1] := CfgFileS; A[2] := CfgFileU;
    For I := 0 To 2 Do
    Begin
      If I = 0 Then Emit('global:') Else If I = 1 Then Emit('site:') Else Emit('user:');
      If FileExists(A[I]) Then Emit('  ' + A[I] + ', exists: True') Else Emit('  ' + A[I] + ', exists: False');
      For K := 0 To High(CfgKey) Do
        If SamePath(CfgFrom[K], A[I]) Then Emit('    ' + CfgSec[K] + '.' + CfgKey[K] + ': ' + CfgVal[K]);
    End;
    Exit;
  End;
  F := CfgTargetFile;
  SetLength(Sec, 0); SetLength(Key, 0); SetLength(Val, 0); SetLength(Fr, 0);
  T := '';
  If FileRead(F, T) Then IniParse(T, F, Sec, Key, Val, Fr);
  If Sub = 'edit' Then
  Begin
    Ed := OptVal('editor');
    If Ed = '' Then Ed := GetEnvVar('VISUAL');
    If Ed = '' Then Ed := GetEnvVar('EDITOR');
{$IFDEF OS2PC}
    If Ed = '' Then Ed := 'EDIT';
{$ELSE}
    If Ed = '' Then Ed := 'vi';
{$ENDIF}
    If Not FileExists(F) Then
    Begin
      MakeDirs(DirName(F));
      FileWrite(F, '');
    End;
    SetLength(A, 1);
    A[0] := F;
{$IFDEF OS2PC}
    ExitCode0 := RunCmdLine(Ed + ' ' + QuoteArg(F), '', '');
{$ELSE}
    ExitCode0 := RunProg(Ed, A, '', '');
{$ENDIF}
    If ExitCode0 < 0 Then
    Begin
      PipErr('impossible de lancer l''editeur ' + Ed);
      ExitCode0 := 1;
    End;
    Exit;
  End;
  If Length(PosArgs) < 2 Then
  Begin
    PipErr('Got unexpected number of arguments, expected ' + IStr(Ord(Sub = 'set') + 1) + '. (example: "pip config ' +
      Sub + ' global.index-url ...")');
    Exit;
  End;
  SplitCfgName(PosArgs[1], S, K2);
  If S = '' Then
  Begin
    PipErr('Key does not contain dot separated section and key. Perhaps you wanted to use ''global.' +
      PosArgs[1] + ''' instead?');
    Exit;
  End;
  If Sub = 'get' Then
  Begin
    T := '';
    I := -1;
    For K := 0 To High(CfgKey) Do
      If (CfgSec[K] = S) And (CfgKey[K] = K2) Then I := K;
    If I < 0 Then
    Begin
      PipErr('No such key - ' + PosArgs[1]);
      Exit;
    End;
    Emit(CfgVal[I]);
  End
  Else If Sub = 'set' Then
  Begin
    If Length(PosArgs) < 3 Then
    Begin
      PipErr('Got unexpected number of arguments, expected 2. (example: "pip config set global.index-url ' +
        'https://example.org/")');
      Exit;
    End;
    I := -1;
    For K := 0 To High(Key) Do
      If (Sec[K] = S) And (Key[K] = K2) Then I := K;
    If I >= 0 Then Val[I] := PosArgs[2]
    Else
    Begin
      AddStr(Sec, S); AddStr(Key, K2); AddStr(Val, PosArgs[2]);
    End;
    Info('Writing to ' + F);
    If Not IniWrite(F, Sec, Key, Val) Then PipErr('impossible d'''#130'crire ' + F);
  End
  Else If Sub = 'unset' Then
  Begin
    I := -1;
    For K := 0 To High(Key) Do
      If (Sec[K] = S) And (Key[K] = K2) Then I := K;
    If I < 0 Then
    Begin
      PipErr('No such key - ' + PosArgs[1]);
      Exit;
    End;
    For K := I To High(Key) - 1 Do
    Begin
      Sec[K] := Sec[K + 1]; Key[K] := Key[K + 1]; Val[K] := Val[K + 1];
    End;
    SetLength(Sec, Length(Sec) - 1); SetLength(Key, Length(Key) - 1); SetLength(Val, Length(Val) - 1);
    Info('Writing to ' + F);
    If Not IniWrite(F, Sec, Key, Val) Then PipErr('impossible d'''#130'crire ' + F);
  End
  Else PipErr('Need an action (debug, edit, get, list, set, unset) to perform.');
End;

Procedure CmdHash;
Var K : LongInt; D, Alg : AnsiString;
Begin
  If Length(PosArgs) = 0 Then
  Begin
    PipErr('You must give at least one file to hash.');
    Exit;
  End;
  Alg := LowerS(Setting('algorithm'));
  If (Alg <> '') And (Alg <> 'sha256') Then
  Begin
    PipErr('algorithme ' + Alg + ' non pris en charge par le pip d''OS2-Zero (sha256 seulement)');
    ExitCode0 := 2;
    Exit;
  End;
  For K := 0 To High(PosArgs) Do
  Begin
    D := '';
    If Not FileRead(AbsPath(PosArgs[K]), D) Then
    Begin
      PipErr('[Errno 2] No such file or directory: ''' + PosArgs[K] + '''');
      Continue;
    End;
    Emit(PosArgs[K] + ':');
    Emit('--hash=sha256:' + Sha256Hex(D));
  End;
End;

Function PipVersionLine : AnsiString;
Begin
  Result := 'pip ' + PIP_VERSION + ' from ' + SiteDir + DIRSEP + 'pip (python ' + PyVer + ')';
End;

Procedure CmdDebug;
Var K, Minor : LongInt;
Begin
  Warn('cette commande ne sert qu''au d'#130'bogage. Sa sortie et ses options peuvent changer sans ' +
    'avertissement.');
  Emit('pip version: ' + PipVersionLine);
  Emit('sys.version: ' + PyFull + ' (OS2-Zero, PYTHON3.EXE)');
  Emit('sys.executable: ' + PythonExe);
  Emit('sys.getdefaultencoding: utf-8');
  Emit('sys.getfilesystemencoding: utf-8');
  Emit('locale.getpreferredencoding: cp850');
  Emit('sys.platform: win32');
  Emit('sys.implementation:');
  Emit('  name: cpython');
  Emit('''cert'' config value: Not specified');
  Emit('REQUESTS_CA_BUNDLE: ' + GetEnvVar('REQUESTS_CA_BUNDLE'));
  Emit('CURL_CA_BUNDLE: ' + GetEnvVar('CURL_CA_BUNDLE'));
  Emit('pip._vendor.certifi.where(): (aucun : TLS par TLS32.DLL)');
  Emit('pip._vendor.DEFAULT_CA_BUNDLE_PATH: (aucun)');
  Emit('vendored library versions: (aucune : PIP.EXE est un programme natif en Pascal)');
  Emit('site-packages: ' + SiteDir);
  Emit('user site-packages: ' + UserSite);
  Emit('index local d''OS2-Zero: ' + ZeroDir);
  Emit('cache: ' + CacheDir);
  Minor := StrToIntDef(Copy(PyVer, 3, 3), 8);
  Emit('Compatible tags: ' + IStr(Minor + 3));
  Emit('  cp' + PyTag + '-none-any');
  Emit('  py' + PyTag + '-none-any');
  Emit('  py3-none-any');
  For K := Minor - 1 DownTo 0 Do Emit('  py3' + IStr(K) + '-none-any');
End;

Procedure CmdCompletion;
Begin
  If OptHas('bash') Or OptHas('zsh') Or OptHas('fish') Or OptHas('powershell') Then
    Info('# pip d''OS2-Zero : CMD.EXE n''a pas de compl'#130'tion programmable ; rien '#133' installer.')
  Else
    PipErr('You must pass --bash or --fish or --powershell or --zsh');
End;

{ ==================================================================== }
{ Partie 18 - Aide (pip help, --help, /?)                               }
{ ==================================================================== }

Procedure H(Const S : AnsiString);
Begin
  OutRaw(1, ConMsg(S) + #10);
End;

Procedure HelpGeneralOpts;
Begin
  H('');
  H('Options g'#130'n'#130'rales :');
  H('  -h, --help                  Afficher l''aide.');
  H('  --debug                     (accept'#130'e, sans effet)');
  H('  --isolated                  Ignorer les variables PIP_* et les fichiers pip.ini.');
  H('  -v, --verbose               Plus de d'#130'tails (cumulable).');
  H('  -V, --version               Afficher la version et quitter.');
  H('  -q, --quiet                 Moins de messages (cumulable : AVERTISSEMENT, ERREUR, CRITIQUE).');
  H('  --proxy <proxy>             Mandataire : [utilisateur:mdp@]proxy.serveur:port.');
  H('  --retries <n>, --timeout <s>, --trusted-host <h>, --cert <f>   (accept'#130'es)');
  H('  --cache-dir <dir>           R'#130'pertoire du cache.');
  H('  --no-cache-dir              Ne pas utiliser le cache.');
  H('  --disable-pip-version-check, --no-color, --no-input             (accept'#130'es)');
  H('');
  H('Ajouts d''OS2-Zero :');
  H('  --zero-index                Seulement l''index local d''OS2-Zero (C:\PIPPKG).');
  H('  --no-zero-index             Jamais l''index local (pas de secours hors ligne).');
  H('  --zero-dir <dir>            Autre emplacement de l''index local (aussi PIP_ZERO_DIR).');
  H('  /TEST, --test               Essais automatiques (PEP 440, marqueurs, inflate, SHA-256, wheels).');
End;

Procedure HelpMain;
Begin
  H('');
  H('Usage :');
  H('  pip <commande> [options]');
  H('');
  H('Commandes :');
  H('  install                     Installer des paquets.');
  H('  download                    T'#130'l'#130'charger des paquets.');
  H('  uninstall                   D'#130'sinstaller des paquets.');
  H('  freeze                      Lister les paquets install'#130's au format des fichiers d''exigences.');
  H('  inspect                     Examiner l''environnement Python (JSON).');
  H('  list                        Lister les paquets install'#130's.');
  H('  show                        Afficher des informations sur des paquets install'#130's.');
  H('  check                       V'#130'rifier que les d'#130'pendances des paquets install'#130's sont compatibles.');
  H('  config                      G'#130'rer la configuration locale et globale (pip.ini).');
  H('  search                      Chercher sur PyPI (retir'#130' par PyPI) et dans l''index local.');
  H('  cache                       Examiner et g'#130'rer le cache des wheels de pip.');
  H('  index                       Examiner les informations des index de paquets.');
  H('  wheel                       Construire des wheels (copie des wheels d'#130'j'#133' construites).');
  H('  hash                        Calculer l''empreinte d''archives de paquets.');
  H('  completion                  Compl'#130'tion de commandes (sans objet sous CMD.EXE).');
  H('  debug                       Informations utiles au d'#130'bogage.');
  H('  help                        Afficher l''aide des commandes.');
  HelpGeneralOpts;
End;

Procedure HelpCmd(Const C : AnsiString);
Begin
  If C = 'install' Then
  Begin
    H('');
    H('Usage :');
    H('  pip install [options] <exigence> [...]');
    H('  pip install [options] -r <fichier d''exigences> [...]');
    H('  pip install [options] <chemin ou adresse d''une wheel> ...');
    H('');
    H('Description :');
    H('  Installe des paquets depuis :');
    H('  - PyPI (et d''autres index) avec des sp'#130'cifications d''exigences (PEP 508) ;');
    H('  - l''index local d''OS2-Zero (C:\PIPPKG) quand PyPI est injoignable ;');
    H('  - des fichiers d''archives locaux ou distants (.whl).');
    H('  Seules les wheels en Python pur (py3-none-any) s''installent sous OS2-Zero.');
    H('');
    H('Options d''installation :');
    H('  -r, --requirement <fichier> Installer d''apr'#138's ce fichier d''exigences (cumulable).');
    H('  -c, --constraint <fichier>  Contraindre les versions avec ce fichier.');
    H('  --no-deps                   Ne pas installer les d'#130'pendances.');
    H('  --pre                       Accepter les pr'#130'-versions et versions de d'#130'veloppement.');
    H('  --dry-run                   Ne rien installer : afficher ce qui serait fait.');
    H('  -t, --target <dir>          Installer dans ce r'#130'pertoire.');
    H('  --user                      Installer dans le site utilisateur (%APPDATA%\Python).');
    H('  --root <dir>, --prefix <dir> Autre racine ou pr'#130'fixe d''installation.');
    H('  -U, --upgrade               Mettre '#133' jour les paquets demand'#130's.');
    H('  --upgrade-strategy <s>      only-if-needed (d'#130'faut) ou eager.');
    H('  --force-reinstall           R'#130'installer m'#136'me si '#133' jour.');
    H('  -I, --ignore-installed      Ignorer les paquets install'#130's.');
    H('  --ignore-requires-python    Ignorer Requires-Python.');
    H('  --no-warn-script-location, --no-warn-conflicts');
    H('  --require-hashes            Exiger une empreinte (--hash) pour chaque exigence.');
    H('  --report <fichier>          Rapport d''installation JSON ("-" : sortie standard).');
    H('');
    H('Options des index :');
    H('  -i, --index-url <url>       Index principal (d'#130'faut : https://pypi.org/simple).');
    H('  --extra-index-url <url>     Index suppl'#130'mentaire (cumulable).');
    H('  --no-index                  Pas d''index distant (--find-links, index local).');
    H('  -f, --find-links <url|dir>  R'#130'pertoire ou page de liens vers des archives.');
  End
  Else If C = 'download' Then
  Begin
    H('');
    H('Usage :');
    H('  pip download [options] <exigence> [...]');
    H('  pip download [options] -r <fichier d''exigences> [...]');
    H('');
    H('  -d, --dest <dir>            R'#130'pertoire de destination (d'#130'faut : r'#130'pertoire courant).');
    H('  --no-deps, --pre, -r, -c, -i, --extra-index-url, --no-index, -f, --python-version');
  End
  Else If C = 'wheel' Then
  Begin
    H('');
    H('Usage :');
    H('  pip wheel [options] <exigence> [...]');
    H('');
    H('  -w, --wheel-dir <dir>       R'#130'pertoire des wheels (d'#130'faut : r'#130'pertoire courant).');
    H('  Sous OS2-Zero, pip wheel copie les wheels d'#130'j'#133' construites ; la construction');
    H('  depuis une archive source (sdist) n''est pas prise en charge.');
  End
  Else If C = 'uninstall' Then
  Begin
    H('');
    H('Usage :');
    H('  pip uninstall [options] <paquet> ...');
    H('  pip uninstall [options] -r <fichier d''exigences> ...');
    H('');
    H('  -r, --requirement <fichier> D'#130'sinstaller les paquets de ce fichier.');
    H('  -y, --yes                   Ne pas demander de confirmation.');
  End
  Else If C = 'list' Then
  Begin
    H('');
    H('Usage :');
    H('  pip list [options]');
    H('');
    H('  -o, --outdated              Paquets p'#130'rim'#130's.');
    H('  -u, --uptodate              Paquets '#133' jour.');
    H('  -e, --editable, -l, --local, --user, --path <dir>');
    H('  --pre                       Tenir compte des pr'#130'-versions.');
    H('  --format <format>           columns (d'#130'faut), freeze ou json.');
    H('  --not-required              Paquets dont aucun autre ne d'#130'pend.');
    H('  --exclude <paquet>          Exclure ce paquet (cumulable).');
  End
  Else If C = 'freeze' Then
  Begin
    H('');
    H('Usage :');
    H('  pip freeze [options]');
    H('');
    H('  -l, --local, --user, --path <dir>, --all (pip, setuptools, wheel aussi), --exclude <paquet>');
  End
  Else If C = 'show' Then
  Begin
    H('');
    H('Usage :');
    H('  pip show [options] <paquet> ...');
    H('');
    H('  -f, --files                 Lister les fichiers install'#130's.');
    H('  -v, --verbose               Classificateurs, points d''entr'#130'e, adresses du projet.');
  End
  Else If C = 'check' Then
  Begin
    H('');
    H('Usage :');
    H('  pip check [options]');
  End
  Else If C = 'inspect' Then
  Begin
    H('');
    H('Usage :');
    H('  pip inspect [options]');
    H('  --local, --user, --path <dir>');
  End
  Else If C = 'config' Then
  Begin
    H('');
    H('Usage :');
    H('  pip config [<options>] list');
    H('  pip config [<options>] [--editor <editeur>] edit');
    H('  pip config [<options>] get section.cle');
    H('  pip config [<options>] set section.cle valeur');
    H('  pip config [<options>] unset section.cle');
    H('  pip config [<options>] debug');
    H('');
    H('  --global                    ' + CfgFileG);
    H('  --user                      ' + CfgFileU + ' (d'#130'faut)');
    H('  --site                      ' + CfgFileS);
    H('  Aussi : PIP_CONFIG_FILE, variables PIP_<OPTION> (ex. PIP_INDEX_URL).');
  End
  Else If C = 'search' Then
  Begin
    H('');
    H('Usage :');
    H('  pip search [options] <requ'#136'te>');
    H('  PyPI a retir'#130' son API de recherche (XML-RPC) : pip search affiche l''erreur de pip,');
    H('  puis les paquets de l''index local d''OS2-Zero qui correspondent.');
  End
  Else If C = 'cache' Then
  Begin
    H('');
    H('Usage :');
    H('  pip cache dir');
    H('  pip cache info');
    H('  pip cache list [<motif>] [--format=[human, abspath]]');
    H('  pip cache remove <motif>');
    H('  pip cache purge');
  End
  Else If C = 'index' Then
  Begin
    H('');
    H('Usage :');
    H('  pip index versions <paquet>');
    H('  --pre, -i, --extra-index-url, --no-index, -f');
  End
  Else If C = 'hash' Then
  Begin
    H('');
    H('Usage :');
    H('  pip hash [options] <fichier> ...');
    H('  -a, --algorithm sha256');
  End
  Else If C = 'debug' Then
  Begin
    H('');
    H('Usage :');
    H('  pip debug <options>');
  End
  Else If C = 'completion' Then
  Begin
    H('');
    H('Usage :');
    H('  pip completion --bash|--zsh|--fish|--powershell');
  End
  Else If C = 'help' Then
  Begin
    H('');
    H('Usage :');
    H('  pip help <commande>');
  End
  Else
  Begin
    PipErr('unknown command "' + C + '"');
    Exit;
  End;
  HelpGeneralOpts;
End;

{ ==================================================================== }
{ Partie 19 - Essais automatiques (pip /TEST, sortie sur la console :   }
{             COM1 quand CMD.EXE tourne sur la console serie)           }
{ ==================================================================== }

Var
  TNum, TOk : LongInt;

Procedure Check(Const Name : AnsiString; Cond : Boolean);
Begin
  Inc(TNum);
  If Cond Then
  Begin
    Inc(TOk);
    OutRaw(1, '  OK     ' + Name + #10);
  End
  Else OutRaw(1, '  ECHEC  ' + Name + #10);
End;

Function HexBytes(Const H : AnsiString) : AnsiString;
Begin
  Result := UnHex(H);
End;

Function Inflated(Const Hex : AnsiString; N : LongInt) : AnsiString;
Var Src : AnsiString; Got : LongInt;
Begin
  Src := HexBytes(Hex);
  SetLength(Result, N);
  IxSrc := PEABuffer(Pointer(PtrInt(@Src[1])));
  IxDst := PEABuffer(Pointer(PtrInt(@Result[1])));
  Got := IxInflate(0, Length(Src), N);
  If Got <> N Then Result := '';
End;

{ resolution d'exigences separees par ; (resultat : nom==version tries) }
Function TResolve(Const Reqs : AnsiString; Var Pins : AnsiString) : Boolean;
Var L, E, P : TStrArr; K : LongInt; Old : LongInt;
Begin
  Old := QuietN;
  QuietN := 3;
  ResetResolver;
  SetLength(ExplKeys, 0); SetLength(ExplC, 0); SetLength(UpgKeys, 0); SetLength(ConKeys, 0); SetLength(ConSpecs, 0);
  IgnoreInst := True; ForceRe := False; NoDepsF := False; AllowPre := False; IgnoreReqPy := False;
  SetLength(E, 0);
  L := SplitStr(Reqs, ';');
  For K := 0 To High(L) Do AddUserReq(L[K], E);
  Result := Resolve;
  SetLength(P, 0);
  If Result Then
    For K := 0 To High(PinKeys) Do AddStr(P, PinC[K].Key + '==' + PinC[K].Version);
  SortStrsI(P);
  Pins := JoinStr(P, ' ');
  QuietN := Old;
  ExitCode0 := 0;
End;

Procedure RunTests;
Var T, Pins, Tmp, D, Rec : AnsiString; R : TReq; A : TDists; I : LongInt; E : TZipEnts; C : TCand;
    Ok : Boolean; Sites : TStrArr; Err : AnsiString;
Begin
  TNum := 0; TOk := 0;
  OutRaw(1, 'PIP /TEST : pip ' + PIP_VERSION + ' d''OS2-Zero' + #10);
  OutRaw(1, '-- versions PEP 440' + #10);
  Check('normalisation 1.0.0-ALPHA.1 -> 1.0.0a1', VNorm('1.0.0-ALPHA.1') = '1.0.0a1');
  Check('normalisation v1.0-1 -> 1.0.post1', VNorm('v1.0-1') = '1.0.post1');
  Check('normalisation 1!2.0.DEV2 -> 1!2.0.dev2', VNorm('1!2.0.DEV2') = '1!2.0.dev2');
  Check('normalisation 1.0+Ubuntu-1 -> 1.0+ubuntu.1', VNorm('1.0+Ubuntu-1') = '1.0+ubuntu.1');
  Check('normalisation 2.9.0.post0', VNorm('2.9.0.post0') = '2.9.0.post0');
  Check('version invalide : 1.0-foo', Not VValid('1.0-foo'));
  Check('ordre 1.0.dev1 < 1.0a1 < 1.0b2 < 1.0rc1 < 1.0', (VCmp('1.0.dev1', '1.0a1') < 0) And (VCmp('1.0a1', '1.0b2') < 0) And
    (VCmp('1.0b2', '1.0rc1') < 0) And (VCmp('1.0rc1', '1.0') < 0));
  Check('ordre 1.0 < 1.0.post1 < 1.1.dev0 < 1.1', (VCmp('1.0', '1.0.post1') < 0) And (VCmp('1.0.post1', '1.1.dev0') < 0) And
    (VCmp('1.1.dev0', '1.1') < 0));
  Check('1.0 == 1.0.0, 1.0+local > 1.0', (VCmp('1.0', '1.0.0') = 0) And (VCmp('1.0+local', '1.0') > 0));
  Check('2024.8.30 > 2017.4.17', VCmp('2024.8.30', '2017.4.17') > 0);
  OutRaw(1, '-- specifications' + #10);
  Check('>=1.0,<2 : 1.5 oui, 2.0 non', SpecMatch('>=1.0,<2', '1.5') And Not SpecMatch('>=1.0,<2', '2.0'));
  Check('~=2.2 : 2.3 oui, 3.0 non', SpecMatch('~=2.2', '2.3') And Not SpecMatch('~=2.2', '3.0'));
  Check('~=1.4.5 : 1.4.9 oui, 1.5.0 non', SpecMatch('~=1.4.5', '1.4.9') And Not SpecMatch('~=1.4.5', '1.5.0'));
  Check('==1.* : 1.9 oui, 2.0 non', SpecMatch('==1.*', '1.9') And Not SpecMatch('==1.*', '2.0'));
  Check('!=1.5 et ==1.5.0', Not SpecMatch('!=1.5', '1.5.0') And SpecMatch('==1.5.0', '1.5'));
  Check('<2.0 exclut 2.0rc1', Not SpecMatch('<2.0', '2.0rc1') And SpecMatch('<2.0rc2', '2.0rc1'));
  Check('>1.7 exclut 1.7.post1', Not SpecMatch('>1.7', '1.7.post1') And SpecMatch('>1.7', '1.7.1'));
  Check('==1.0 accepte 1.0+local', SpecMatch('==1.0', '1.0+abc') And Not SpecMatch('==1.0+def', '1.0+abc'));
  Check('Requires-Python >=2.7, !=3.0.* pour 3.8.20', SpecMatch('>=2.7, !=3.0.*, !=3.1.*', '3.8.20'));
  Check('Requires-Python >=3.9 refuse 3.8.20', Not ReqPyOk('>=3.9'));
  Check('pre-version nommee : SpecHasPre(>=2.0b1)', SpecHasPre('>=2.0b1') And Not SpecHasPre('>=2.0'));
  OutRaw(1, '-- marqueurs et exigences (PEP 508)' + #10);
  Check('python_version >= "3.6"', MarkerEval('python_version >= "3.6"', ''));
  Check('sys_platform == "linux" faux', Not MarkerEval('sys_platform == "linux"', ''));
  Check('platform_system == "Windows" (PYTHON3 : win32)', MarkerEval('platform_system == "Windows"', ''));
  Check('extra == "socks" avec extra socks', MarkerEval('extra == "socks"', 'socks') And Not MarkerEval('extra == "socks"', ''));
  Check('python_version < "3.8" or (os_name == "nt" and extra != "x")',
    MarkerEval('python_version < "3.8" or (os_name == "nt" and extra != "x")', ''));
  Check('"win" in sys_platform', MarkerEval('"win" in sys_platform', ''));
  R := ReqParse('requests[security,socks] >=2.8.1, ==2.8.* ; python_version < "2.7"');
  Check('exigence complete analysee', R.Ok And (R.Key = 'requests') And (Length(R.Extras) = 2) And
    (SpecText(R.Spec) = '==2.8.*,>=2.8.1') And (R.Marker = 'python_version < "2.7"'));
  R := ReqParse('charset-normalizer (<4,>=2)');
  Check('forme ancienne nom (spec)', R.Ok And (R.Spec = '<4,>=2'));
  R := ReqParse('Python_Dateutil.Foo==1');
  Check('nom normalise python-dateutil-foo', R.Ok And (R.Key = 'python-dateutil-foo'));
  R := ReqParse('six @ https://example.org/six-1.17.0-py2.py3-none-any.whl');
  Check('exigence nom @ url', R.Ok And (R.Url = 'https://example.org/six-1.17.0-py2.py3-none-any.whl'));
  Check('exigence invalide refusee', Not ReqParse('>=1.0').Ok);
  OutRaw(1, '-- inflate, SHA-256, CRC-32, base64' + #10);
  Check('inflate bloc fixe', Inflated('73cacfcbca2f2d52f00f36d28d4a2dca5750547022460800', 56) =
    'Bonjour OS2-Zero ! Bonjour OS2-Zero ! Bonjour OS2-Zero !');
  T := Inflated('bdcbc90d80300c00c156dc0012f721aa31898140080687b37a288117cf9566d93018271ead25d02470f444568' +
    '0b7f50d8d4e408ca780518dd891d4c03f1cd8284d6dd79b61b4939b7959c56ffb715e7718c5499ae545597d310f', 222);
  Check('inflate bloc dynamique (SHA-256 du resultat)',
    Sha256Hex(T) = 'f6bbe1830b03959114d91528ba0972725857807e099c228097511291acb44c6c');
  Check('SHA-256("abc")', Sha256Hex('abc') = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  Check('SHA-256("")', Sha256Hex('') = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
  Check('RECORD : base64 urlsafe de SHA-256("abc")', B64Url(Sha256Raw('abc')) = 'ungWv48Bz-pBQUDeXa4iI7ADYaOWF3qctBD_YfIAFa0');
  T := '123456789';
  Check('CRC-32("123456789") = CBF43926', Crc32Upd(0, @T[1], 9) = $CBF43926);
  OutRaw(1, '-- noms de wheels et etiquettes' + #10);
  T := 'six-1.17.0-py2.py3-none-any.whl';
  Ok := WheelSupported(T);
  Check('six-1.17.0-py2.py3-none-any.whl compatible', Ok);
  T := 'tomli-2.2.1-py3-none-any.whl';
  Ok := WheelSupported(T);
  Check('tomli-2.2.1-py3-none-any.whl compatible', Ok);
  Check('numpy-1.24.4-cp38-cp38-win32.whl refusee', Not WheelSupported('numpy-1.24.4-cp38-cp38-win32.whl'));
  Check('x-1.0-cp311-cp311-manylinux_2_17_x86_64.whl refusee', Not WheelSupported('x-1.0-cp311-cp311-manylinux_2_17_x86_64.whl'));
  Check('py312-none-any refusee pour Python 3.8', Not WheelSupported('x-1.0-py312-none-any.whl'));
  If Not ZeroLoad Then
  Begin
    OutRaw(1, '-- index local ' + ZeroDir + ' absent : essais des wheels et de l''installation ignores' + #10);
  End
  Else
  Begin
    OutRaw(1, '-- index local ' + ZeroDir + #10);
    ZeroMode := 1;
    SetLength(IndexUrls, 0);
    SetLength(FindLinks, 0);
    I := ProjectCands('six');
    Check('INDEX.JSN : six present', Length(ProjList[I]) > 0);
    If Length(ProjList[I]) > 0 Then
    Begin
      C := ProjList[I][High(ProjList[I])];
      Ok := CandData(C, D, Err);
      Check('lecture et sha256 de ' + C.FileName, Ok);
      Check('repertoire central ZIP', Ok And ZipList(D, E) And (Length(E) >= 4));
      Ok := WheelMeta(D, T, Rec);
      Check('METADATA de la wheel (Name: six)', Ok And (MetaField(T, 'Name') = 'six'));
    End;
    Check('resolution : requests', TResolve('requests', Pins) And (Pos('certifi==', Pins) > 0) And
      (Pos('charset-normalizer==', Pins) > 0) And (Pos('idna==3.10', Pins) > 0) And (Pos('urllib3==', Pins) > 0));
    Check('resolution : requests et idna==3.7', TResolve('requests;idna==3.7', Pins) And (Pos('idna==3.7', Pins) > 0));
    Check('resolution : click (colorama ; platform_system == "Windows")', TResolve('click', Pins) And
      (Pos('colorama==', Pins) > 0));
    Check('resolution : python-dateutil -> six', TResolve('python-dateutil', Pins) And (Pos('six==1.17.0', Pins) > 0));
    Check('resolution : six<1.17 -> 1.16.0', TResolve('six<1.17', Pins) And (Pins = 'six==1.16.0'));
    Check('conflit detecte : requests et urllib3<2', Not TResolve('requests;urllib3<2', Pins));
    Check('introuvable : six==9.9', Not TResolve('six==9.9', Pins));
    { installation dans un repertoire temporaire }
{$IFDEF OS2PC}
    Tmp := GetEnvVar('TEMP');
    If Tmp = '' Then Tmp := GetEnvVar('TMP');
    If Tmp = '' Then
      If LiveCD Then Tmp := 'D:\' Else Tmp := 'C:\';
    Tmp := NoTrail(Tmp);
    If Not IsSep(Tmp[Length(Tmp)]) Then Tmp := Tmp + '\';
    Tmp := Tmp + 'PIPTEST.TMP';
{$ELSE}
    Tmp := '/tmp/piptest-' + IStr(ProcessId);
{$ENDIF}
    RemoveTree(Tmp);
    SetLength(OptKeys, 0); SetLength(OptVals, 0);
    OptAdd('target', Tmp);
    OptAdd('zero-index', '');
    OptAdd('no-cache-dir', '');
    SetLength(PosArgs, 0);
    AddStr(PosArgs, 'python-dateutil');
    CmdName := 'install';
    I := QuietN;
    QuietN := 3;
    CmdInstall(MODE_INSTALL);
    QuietN := I;
    Check('install --target : six.py et dateutil\', FileExists(Tmp + DIRSEP + 'six.py') And
      DirExists(Tmp + DIRSEP + 'dateutil'));
    D := ''; Rec := '';
    FileRead(Tmp + DIRSEP + 'six.py', D);
    FileRead(Tmp + DIRSEP + 'six-1.17.0.dist-info' + DIRSEP + 'RECORD', Rec);
    Check('RECORD : six.py,sha256=...,taille', Pos('six.py,sha256=' + B64Url(Sha256Raw(D)) + ',' + IStr(Length(D)), Rec) > 0);
    Check('RECORD : INSTALLER et RECORD,,', (Pos('six-1.17.0.dist-info/INSTALLER,sha256=', Rec) > 0) And
      (Pos('six-1.17.0.dist-info/RECORD,,', Rec) > 0));
    T := '';
    FileRead(Tmp + DIRSEP + 'six-1.17.0.dist-info' + DIRSEP + 'INSTALLER', T);
    Check('INSTALLER = pip', TrimS(T) = 'pip');
    Check('REQUESTED : python-dateutil oui, six non',
      FileExists(Tmp + DIRSEP + 'python_dateutil-2.9.0.post0.dist-info' + DIRSEP + 'REQUESTED') And
      Not FileExists(Tmp + DIRSEP + 'six-1.17.0.dist-info' + DIRSEP + 'REQUESTED'));
    SetLength(Sites, 1);
    Sites[0] := Tmp;
    A := ScanSites(Sites);
    I := FindDist(A, 'six');
    Check('list : six 1.17.0, python-dateutil 2.9.0.post0', (I >= 0) And (A[I].Version = '1.17.0') And
      (FindDist(A, 'python-dateutil') >= 0));
    Check('show : python-dateutil requiert six', (FindDist(A, 'python-dateutil') >= 0) And
      (IndexStr(DistDepKeys(A[FindDist(A, 'python-dateutil')]), 'six') >= 0));
    Check('freeze : six==1.17.0', (I >= 0) And (DirectUrlOf(A[I]) = '') And (A[I].Name + '==' + A[I].Version = 'six==1.17.0'));
    If I >= 0 Then
    Begin
      Ok := UninstallDist(A[I], False, Err);
      D := Tmp + DIRSEP + 'six.py';
      If FileExists(D) Then Ok := False;
      D := Tmp + DIRSEP + 'six-1.17.0.dist-info';
      If DirExists(D) Then Ok := False;
      Check('uninstall six : fichiers et dist-info retires', Ok);
    End;
    I := FindDist(A, 'python-dateutil');
    If I >= 0 Then
    Begin
      Ok := UninstallDist(A[I], False, Err);
      D := Tmp + DIRSEP + 'dateutil';
      If DirExists(D) Then Ok := False;
      Check('uninstall python-dateutil : repertoire dateutil\ retire', Ok);
    End;
    RemoveTree(Tmp);
    SetLength(OptKeys, 0); SetLength(OptVals, 0);
  End;
  OutRaw(1, 'PIP /TEST : ' + IStr(TNum) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TNum - TOk) + ' ECHEC' + #10);
  If TOk <> TNum Then ExitCode0 := 1 Else ExitCode0 := 0;
End;

{ ==================================================================== }
{ Partie 20 - Programme principal                                       }
{ ==================================================================== }

Const
  CMD_LIST = ' install download uninstall freeze inspect list show check config search cache index wheel hash ' +
    'completion debug help ';

Var
  Args : TStrArr;
  K : LongInt;
  First, V : AnsiString;
  WantTest, WantHelp, WantVer : Boolean;

Begin
  InitPlatform;
  ExePath := GetExePath;
  UserAgent := 'pip/' + PIP_VERSION + ' OS2-Zero/' + ZERO_VERSION + ' (os2-32) CPython/3.8.20';
  ExitCode0 := 0;
  VerboseN := 0;
  QuietN := 0;
  PyVer := '3.8';
  PyFull := PY_VERSION;
  Args := ProgramArgs;
  CmdLineText := 'pip';
  For K := 0 To High(Args) Do CmdLineText := CmdLineText + ' ' + Args[K];
  { commande : premier argument qui n'est pas une option (les options
    generales peuvent venir avant : pip -q install six) }
  CmdName := '';
  WantTest := False;
  WantHelp := False;
  WantVer := False;
  First := '';
  K := 0;
  While K <= High(Args) Do
  Begin
    V := Args[K];
    If (UpperS(V) = '/TEST') Or (LowerS(V) = '--test') Then WantTest := True
    Else If V = '/?' Then WantHelp := True
    Else If (V <> '') And (V[1] <> '-') And (CmdName = '') Then
    Begin
      CmdName := LowerS(V);
      First := V;
      Break;
    End
    Else If (V = '--python') Or (V = '--cache-dir') Or (V = '--proxy') Or (V = '--log') Or
      (V = '--timeout') Or (V = '--retries') Or (V = '--cert') Or (V = '--client-cert') Or
      (V = '--trusted-host') Or (V = '--exists-action') Or (V = '--zero-dir') Or
      (V = '--use-feature') Or (V = '--use-deprecated') Or (V = '--keyring-provider') Or
      (V = '--python-version') Then Inc(K);
    Inc(K);
  End;
  { options et arguments : tout sauf le nom de la commande }
  SetLength(PosArgs, 0);
  SetLength(OptKeys, 0);
  SetLength(OptVals, 0);
  BadOpt := '';
  ParseArgs(Args, 0);
  If CmdName <> '' Then
  Begin
    { retirer le nom de la commande des arguments positionnels }
    K := IndexStr(PosArgs, First);
    If K >= 0 Then
    Begin
      While K < High(PosArgs) Do
      Begin
        PosArgs[K] := PosArgs[K + 1];
        Inc(K);
      End;
      SetLength(PosArgs, Length(PosArgs) - 1);
    End;
  End;
  { /TEST, /? sont lus comme arguments positionnels : les retirer }
  K := 0;
  While K <= High(PosArgs) Do
    If (UpperS(PosArgs[K]) = '/TEST') Or (PosArgs[K] = '/?') Then
    Begin
      While K < High(PosArgs) Do
      Begin
        PosArgs[K] := PosArgs[K + 1];
        Inc(K);
      End;
      SetLength(PosArgs, Length(PosArgs) - 1);
      K := 0;
    End
    Else Inc(K);
  If OptHas('test') Then WantTest := True;
  If OptHas('help') Then WantHelp := True;
  If OptHas('version') Then WantVer := True;
  If OptHas('python-version') And Not WantTest Then
  Begin
    V := OptVal('python-version');
    If Pos('.', V) = 0 Then V := Copy(V, 1, 1) + '.' + Copy(V, 2, Length(V));
    PyVer := V;
  End;
  If OptHas('no-input') Then AssumeYes := True;
  Quiet := QuietN > 0;
  InitLocations;
  LoadConfig;
  { -q / -v aussi dans pip.ini ou PIP_QUIET / PIP_VERBOSE }
  If Not OptHas('quiet') Then
  Begin
    V := Setting('quiet');
    If (V <> '') And (StrToIntDef(V, -1) > 0) Then QuietN := StrToIntDef(V, 0)
    Else If IsTrue(V) Then QuietN := 1;
  End;
  If Not OptHas('verbose') Then
  Begin
    V := Setting('verbose');
    If (V <> '') And (StrToIntDef(V, -1) > 0) Then VerboseN := StrToIntDef(V, 0)
    Else If IsTrue(V) Then VerboseN := 1;
  End;
  If WantTest Then
  Begin
    RunTests;
    Halt(ExitCode0);
  End;
  If (CmdName = '') And WantVer Then
  Begin
    OutRaw(1, ConMsg(PipVersionLine) + #10);
    Halt(0);
  End;
  If CmdName = '' Then
  Begin
    HelpMain;
    If (BadOpt <> '') Or ((Length(OptKeys) > 0) And Not WantHelp) Then
    Begin
      If BadOpt <> '' Then ErrSay('ERREUR : no such option: ' + BadOpt);
      Halt(2);
    End;
    Halt(0);
  End;
  If Pos(' ' + CmdName + ' ', CMD_LIST) = 0 Then
  Begin
    V := '';
    If CmdName = 'remove' Then V := 'uninstall'
    Else If CmdName = 'update' Then V := 'install -U'
    Else If (CmdName = 'upgrade') Then V := 'install --upgrade'
    Else If CmdName = 'info' Then V := 'show'
    Else If CmdName = 'version' Then V := '--version';
    ErrSay('ERREUR : unknown command "' + First + '"');
    If V <> '' Then ErrSay(' - peut-'#136'tre voulez-vous dire "' + V + '"');
    Halt(1);
  End;
  If WantHelp Or (CmdName = 'help') Then
  Begin
    If CmdName = 'help' Then
    Begin
      If Length(PosArgs) > 0 Then HelpCmd(LowerS(PosArgs[0])) Else HelpMain;
    End
    Else HelpCmd(CmdName);
    Halt(ExitCode0);
  End;
  If WantVer Then
  Begin
    OutRaw(1, ConMsg(PipVersionLine) + #10);
    Halt(0);
  End;
  If BadOpt <> '' Then
  Begin
    ErrSay('');
    ErrSay('Usage :');
    ErrSay('  pip ' + CmdName + ' [options]');
    ErrSay('');
    ErrSay('ERREUR : no such option: ' + BadOpt);
    Halt(2);
  End;
  If CmdName = 'install' Then CmdInstall(MODE_INSTALL)
  Else If CmdName = 'download' Then CmdInstall(MODE_DOWNLOAD)
  Else If CmdName = 'wheel' Then CmdInstall(MODE_WHEEL)
  Else If CmdName = 'uninstall' Then CmdUninstall
  Else If CmdName = 'list' Then CmdList
  Else If CmdName = 'freeze' Then CmdFreeze
  Else If CmdName = 'show' Then CmdShow
  Else If CmdName = 'check' Then CmdCheck
  Else If CmdName = 'inspect' Then CmdInspect
  Else If CmdName = 'search' Then CmdSearch
  Else If CmdName = 'index' Then CmdIndex
  Else If CmdName = 'cache' Then CmdCache
  Else If CmdName = 'config' Then CmdConfig
  Else If CmdName = 'hash' Then CmdHash
  Else If CmdName = 'debug' Then CmdDebug
  Else If CmdName = 'completion' Then CmdCompletion;
  If TmpDlDir <> '' Then RemoveTree(TmpDlDir);
  Halt(ExitCode0);
End.
