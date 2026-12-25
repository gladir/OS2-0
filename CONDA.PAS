{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2)
  @description: CONDA - clone de la commande conda (gestionnaire de paquets
  et d'environnements de Python, Anaconda / Miniconda) pour OS2-Zero.
}

{ CONDA.EXE est la commande conda d'OS2-Zero : elle cree des environnements
  Python separes, y installe des paquets conda (archives .tar.bz2) avec
  leurs dependances, les met a jour, les retire, exporte et recree un
  environnement (environment.yml), et active un environnement dans
  CMD.EXE. Les commandes, les options et les sorties sont celles de conda
  24 ; les messages sont traduits en francais. L'interface graphique
  ZeroConda (APPS/ZCONDA.PAS, dossier Developer Kit) lance CONDA.EXE et
  lit les memes fichiers.

  Commandes
  ---------
    conda --version | --help | /?        version, aide
    conda info [--envs] [--json]         installation, environnements
    conda env list | export | create -f fichier.yml | remove -n nom
    conda create -n nom [--clone env] [python=3.8] [paquets...]
    conda activate [nom|chemin] / conda deactivate
    conda install [-n nom] paquets...    (specifications conda : toml,
                                          toml=0.10, "toml>=0.10,<1",
                                          zero::toml, toml==0.10.2=pyhd8ed1ab_0)
    conda remove|uninstall [-n nom] paquets... | --all
    conda update|upgrade [-n nom] paquets... | --all
    conda list [-n nom] [motif] [--explicit] [--export] [--json]
    conda search [motif] [--info] [--json]  (--info : fiche complete
                                          du paquet, demande 212)
    conda clean --all | --packages | --tarballs | --index-cache
    conda config --show [cle] | --add|--append|--prepend|--remove cle valeur
                 | --set cle valeur | --get [cle] | --remove-key cle
    conda run -n nom commande [arguments...]
  Options communes : -n/--name, -p/--prefix, -c/--channel,
  --override-channels, -y/--yes, --dry-run, -q/--quiet, --json.

  Fichiers (comme conda sous Windows)
  -----------------------------------
    racine (environnement base) : variable CONDA_ROOT, sinon C:\CONDA
      (systeme installe sur disque dur), ou D:\CONDA sur le CD en direct
      (reconnu a C:\OS2BOOT : C: est le CD-ROM, D: le disque virtuel) ;
    <racine>\.condarc              configuration (channels, ...) ;
    <racine>\envs\<nom>            les environnements ;
    <racine>\pkgs\<paquet>         les paquets extraits (cache) ;
    <env>\conda-meta\<paquet>.json un fichier par paquet installe (le
                                   meme contenu que conda : champs du
                                   repodata, files, paths_data, link...) ;
    <env>\conda-meta\history       journal des transactions (==> date <==,
                                   +canal::paquet, # update specs: [...]) ;
    <env>\Lib\site-packages        les modules des paquets noarch: python ;
    <env>\Scripts                  les scripts ;
    <env>\python.exe               le lanceur de Python de l'environnement.

  Canaux
  ------
    zero : le canal local du CD-ROM, C:\CONDAPKG (variable
      CONDA_ZERO_CHANNEL pour un autre emplacement). Le CD est en
      ISO 9660 niveau 1 (noms 8.3, un seul niveau de repertoires) : le
      canal y est "a plat" : REPODATA.JSN reunit les sous-repertoires
      noarch et os2-32 (champ "subdir" de chaque paquet) et le champ
      "zero_fn" de chaque paquet donne le nom 8.3 de son archive. Un canal
      local ordinaire (repertoire\noarch\repodata.json et archives aux noms
      d'origine, sur HPFS ou le disque virtuel) est lu aussi ;
    file:///X:/chemin ou X:\chemin : un canal local ;
    https://... ou un nom (conda-forge, defaults) : un canal distant,
      telecharge par TCPIP32.DLL et TLS32.DLL (repodata.json.bz2, mis en
      cache dans <racine>\pkgs\cache). Seuls les paquets "noarch" en
      Python pur sont gardes : OS2-Zero ne peut pas executer les
      bibliotheques compilees pour Windows ou Linux. Le repodata de
      conda-forge (plus de 30 Mo compresses) est trop gros pour la memoire
      d'OS2-Zero : "defaults" (repo.anaconda.com/pkgs/main, environ 1 Mo)
      convient mieux.
  Plate-forme : os2-32 (sous-repertoire des paquets propres a OS2-Zero),
  plus noarch. Paquets virtuels : __os2, __archspec.

  Le paquet python
  ----------------
  Le paquet python du canal zero (python-3.8.20-0_os2zero) n'a pas de
  fichiers : son installation ecrit <env>\python.exe, une copie de
  CONDA.EXE qui, appelee sous le nom PYTHON.EXE, sert de lanceur : elle
  place <env>\Lib\site-packages dans PYTHONPATH puis execute
  C:\PYTHON3.EXE (ou CONDA_PYTHON3) avec la meme ligne de commande, et
  rend son code de sortie. Ainsi "python" trouve les paquets de son
  environnement, avec ou sans activation (comme le python.exe d'un
  environnement de conda).
  PYTHON3 decoupe PYTHONPATH sur ':' (convention UNIX) : un chemin avec
  une lettre d'unite y serait coupe en deux. Le chemin est donc ecrit
  sans la lettre (\CONDA\envs\nom\Lib\site-packages) : il vaut pour
  l'unite courante, qui doit etre celle de la racine de conda (C: sur un
  systeme installe ; sur le CD en direct, se placer sur D:).

  Activation dans CMD.EXE
  -----------------------
  Sous OS2-Zero, l'environnement des processus est celui du systeme
  (SetEnvironmentVariableA du noyau) : CONDA.EXE, lance par CMD.EXE,
  modifie donc directement les variables que CMD.EXE et les programmes
  lances ensuite voient. "conda activate nom" ajoute <env> et <env>\Scripts
  en tete de PATH (en retirant ceux de l'environnement precedent), fixe
  CONDA_PREFIX, CONDA_DEFAULT_ENV, CONDA_SHLVL, CONDA_PREFIX_<n> (pile des
  environnements actives), CONDA_PROMPT_MODIFIER et PYTHONPATH, et met
  "(nom) " devant PROMPT : l'invite suivante de CMD.EXE devient
  "(nom) [C:\]". "conda deactivate" revient a l'environnement precedent.
  Rien a ajouter a CMD.EXE (pas de conda.bat ni de "conda init"). Une
  variable d'environnement tient en 255 caracteres (noyau) : un PATH plus
  long est tronque, avec un avertissement.

  Solveur
  -------
  Specifications de conda (MatchSpec) : nom, version (==, !=, <, <=, >,
  >=, ~=, =1.2 et 1.2.* : prefixe, |, ",", *), build, canal::nom,
  canal/sous-repertoire::nom, nom[version='...',build=...]. Comparaison
  des versions de conda (VersionOrder : epoque !, composantes numeriques
  et alphabetiques, dev < a < b < rc < finale < post, + local). Le solveur
  cherche en profondeur avec retour arriere : les paquets demandes et
  ceux deja demandes (historique) sont des contraintes, les paquets deja
  installes restent a leur version si possible (freeze-installed), la
  plus haute version satisfaisante sinon (priorite des canaux, version,
  numero de build, date). Les dependances d'un paquet retire font
  retirer les paquets qui en dependent.

  Archives : bzip2 (decodeur ecrit ici : Huffman canonique, MTF,
  transformee de Burrows-Wheeler inverse, CRC de chaque bloc) puis tar
  (ustar, pax, noms longs GNU). Le format .conda (zip + zstd) n'est pas
  lu : les paquets des canaux distants sont pris dans "packages"
  (.tar.bz2) du repodata.

  Particularites d'OS2-Zero
    - pas de liens : les fichiers sont copies du cache vers l'environnement
      (type de lien 3, copie) ;
    - la console attend CR LF ; les textes UTF-8 des paquets sont
      convertis en page de code 850 ;
    - une ligne de commande tient en 255 caracteres (conda run) ;
    - les scripts post-link des paquets et les points d'entree ne sont
      pas executes (aucun paquet du canal zero n'en a).

  Se compile avec OS2PC (-COS2) et avec Free Pascal sous Linux
  (fpc -Mobjfpc CONDA.PAS) pour les essais ; la racine est alors
  $HOME/zeroconda et le canal zero $CONDA_ZERO_CHANNEL.
}

Program CONDA;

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
  CONDA_VERSION = '24.11.3';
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
  ProxyHttp, ProxyHttps : AnsiString;   { proxy_servers du .condarc ou HTTP(S)_PROXY }
  SslVerify : Boolean;                  { ssl_verify du .condarc }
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
      { octet seul (deja en page de code 850 : messages de CONDA) }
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
          If Ind <> '' Then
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
        If Ind <> '' Then
        Begin
          SBAddC(B, #10);
          SBAdd(B, Cur);
        End;
        If P^.K = JARR Then SBAddC(B, ']') Else SBAddC(B, '}');
      End;
  End;
End;

{ JSON.stringify(P, null, Ind) }
Function JStringify(P : PJ; Const Ind : AnsiString) : AnsiString;
Var B : TSBuf;
Begin
  SBInit(B);
  JWrite(B, P, Ind, '');
  Result := SBText(B);
End;

{ tri des cles d'un objet (json-stringify-nice : valeurs simples d'abord,
  puis objets ; cles preferees d'abord, puis localeCompare) ; recursif }

{ ==================================================================== }
{ Partie 6 - Archives tar (ustar, pax, noms longs GNU)                  }
{ ==================================================================== }

Type
  TTarEntry = Record
    Name : AnsiString;     { chemin dans l'archive (/) }
    Kind : Char;           { '0' fichier, '5' repertoire, '2' lien... }
    Mode : LongInt;
    Ofs, Size : LongInt;   { donnees dans le tampon de l'archive }
    LinkName : AnsiString;
  End;
  TTarEntries = Array Of TTarEntry;

Function TarField(Const T : AnsiString; Ofs, Len : LongInt) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := Ofs + 1 To Ofs + Len Do
  Begin
    If (K > Length(T)) Or (T[K] = #0) Then Break;
    Result := Result + T[K];
  End;
End;

Function TarOctal(Const T : AnsiString; Ofs, Len : LongInt) : Int64;
Var K : LongInt;
Begin
  Result := 0;
  If (Ofs + 1 <= Length(T)) And ((Ord(T[Ofs + 1]) And $80) <> 0) Then
  Begin
    { base 256 }
    For K := Ofs + 2 To Ofs + Len Do Result := (Result Shl 8) Or Ord(T[K]);
    Exit;
  End;
  For K := Ofs + 1 To Ofs + Len Do
  Begin
    If K > Length(T) Then Break;
    If T[K] In ['0'..'7'] Then Result := Result * 8 + Ord(T[K]) - 48
    Else If (T[K] = #0) Or ((T[K] = ' ') And (Result > 0)) Then Break;
  End;
End;

{ lit les enregistrements pax (path=..., linkpath=..., size=...) }
Procedure TarPax(Const T : AnsiString; Ofs, Size : LongInt; Var PPath, PLink : AnsiString; Var PSize : Int64);
Var P, E, L, Sp : LongInt; Rec, Key, Val : AnsiString; V : Int64;
Begin
  P := Ofs + 1;
  E := Ofs + Size;
  While P <= E Do
  Begin
    Sp := P;
    While (Sp <= E) And (T[Sp] <> ' ') Do Inc(Sp);
    If Not ParseInt(Copy(T, P, Sp - P), V) Then Break;
    L := V;
    If L <= 0 Then Break;
    Rec := Copy(T, Sp + 1, L - (Sp - P) - 2);
    P := P + L;
    Key := Copy(Rec, 1, Pos('=', Rec) - 1);
    Val := Copy(Rec, Pos('=', Rec) + 1, Length(Rec));
    If Key = 'path' Then PPath := Val
    Else If Key = 'linkpath' Then PLink := Val
    Else If Key = 'size' Then
    Begin
      If ParseInt(Val, V) Then PSize := V;
    End;
  End;
End;

{ parcourt une archive tar (deja decompressee) }
Function TarList(Const T : AnsiString; Var Ents : TTarEntries) : Boolean;
Var P, N, Cnt : LongInt; Name, Prefix, PPath, PLink, LongName, LongLink : AnsiString;
    Size, PSize : Int64; Kind : Char; AllZero : Boolean; K : LongInt;
Begin
  SetLength(Ents, 0);
  Cnt := 0;
  P := 0;
  N := Length(T);
  PPath := ''; PLink := ''; PSize := -1; LongName := ''; LongLink := '';
  Result := False;
  While P + 512 <= N Do
  Begin
    AllZero := True;
    For K := P + 1 To P + 512 Do
      If T[K] <> #0 Then
      Begin
        AllZero := False;
        Break;
      End;
    If AllZero Then
    Begin
      Result := True;
      Exit;
    End;
    Name := TarField(T, P, 100);
    Prefix := '';
    If Copy(T, P + 258, 5) = 'ustar' Then Prefix := TarField(T, P + 345, 155);
    If Prefix <> '' Then Name := Prefix + '/' + Name;
    Size := TarOctal(T, P + 124, 12);
    Kind := T[P + 157];
    If PSize >= 0 Then Size := PSize;
    If (Kind = 'x') Or (Kind = 'g') Then
    Begin
      If Kind = 'x' Then TarPax(T, P + 512, Size, PPath, PLink, PSize);
      P := P + 512 + ((Size + 511) Div 512) * 512;
      Continue;
    End;
    If (Kind = 'L') Or (Kind = 'K') Then
    Begin
      If Kind = 'L' Then LongName := TarField(T, P + 512, Size)
      Else LongLink := TarField(T, P + 512, Size);
      P := P + 512 + ((Size + 511) Div 512) * 512;
      Continue;
    End;
    If LongName <> '' Then Name := LongName;
    If PPath <> '' Then Name := PPath;
    SetLength(Ents, Cnt + 1);
    Ents[Cnt].Name := Name;
    If Kind = #0 Then Kind := '0';
    Ents[Cnt].Kind := Kind;
    Ents[Cnt].Mode := TarOctal(T, P + 100, 8);
    Ents[Cnt].Ofs := P + 512;
    Ents[Cnt].Size := Size;
    Ents[Cnt].LinkName := TarField(T, P + 157, 100);
    If LongLink <> '' Then Ents[Cnt].LinkName := LongLink;
    If PLink <> '' Then Ents[Cnt].LinkName := PLink;
    Inc(Cnt);
    PPath := ''; PLink := ''; PSize := -1; LongName := ''; LongLink := '';
    If (Kind = '0') Or (Kind = '7') Then P := P + 512 + ((Size + 511) Div 512) * 512
    Else P := P + 512;
  End;
  Result := True;
End;

{ extrait une archive de paquet dans Dest, sans le premier element du
  chemin (package/) ; rend le nombre de fichiers ; -1 erreur }
Function TarExtractPkg(Const T, Dest : AnsiString) : LongInt;
Var Ents : TTarEntries; K, P : LongInt; Nm, Full, Data : AnsiString; Parts : TStrArr; Bad : Boolean; J : LongInt;
Begin
  Result := -1;
  If Not TarList(T, Ents) Then Exit;
  MakeDirs(Dest);
  Result := 0;
  For K := 0 To High(Ents) Do
  Begin
    Nm := ToSlash(Ents[K].Name);
    While StartsWith(Nm, './') Do Delete(Nm, 1, 2);
    P := Pos('/', Nm);
    If P = 0 Then
    Begin
      If Ents[K].Kind = '5' Then Continue;
      Continue;
    End;
    Nm := Copy(Nm, P + 1, Length(Nm));
    If Nm = '' Then Continue;
    { refuser .. et les chemins absolus }
    Parts := SplitStr(Nm, '/');
    Bad := False;
    For J := 0 To High(Parts) Do If Parts[J] = '..' Then Bad := True;
    If Bad Or (Nm[1] = '/') Or (Pos(':', Nm) > 0) Then Continue;
    If EndsWith(Nm, '/') Then Nm := Copy(Nm, 1, Length(Nm) - 1);
    Full := Dest + DIRSEP + ToNative(Nm);
    If Ents[K].Kind = '5' Then
    Begin
      MakeDirs(Full);
      Continue;
    End;
    If Not ((Ents[K].Kind = '0') Or (Ents[K].Kind = '7')) Then Continue;
    MakeDirs(DirName(Full));
    Data := Copy(T, Ents[K].Ofs + 1, Ents[K].Size);
    If PathKind(Full) <> 0 Then RemoveFile(Full);
    If FileWrite(Full, Data) Then
    Begin
      Inc(Result);
      If (Ents[K].Mode And 73) <> 0 Then MakeExecutable(Full);
    End;
  End;
End;

{ ---- ecriture (npm pack : format de node-tar "portable") ---- }


{ ==================================================================== }
{ Partie 10 - Client HTTP/1.1 (OS2-Zero : TCPIP32 + TLS32 ; Linux :     }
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
  Base := '/tmp/zeroconda-' + IStr(ProcessId) + '-' + IStr(HttpTmpN);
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
    If GetEnvVar('ZERO_CONDA_HTTPDBG') <> '' Then
    Begin
      L := '';
      FileRead(GetEnvVar('ZERO_CONDA_HTTPDBG'), L);
      FileWrite(GetEnvVar('ZERO_CONDA_HTTPDBG'), L + '=== ' + Method + ' ' + Url + #10 + Req + '--- te=' + Te + ' len=' + IStr(Length(Result.Body)) + ' hex=' + HexStr(Copy(Result.Body, 1, 48)) + #10 + 'rpend=' + IStr(Length(RPend)) + #10);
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
{ Partie 11 - Utilitaires de conda : sorties, date, tailles             }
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

{ taille lisible a la facon de conda : 35 KB, 1.2 MB }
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

{ liste Python ['a', 'b'] (historique de conda) }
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
{ Partie 12 - Decompression bzip2                                       }
{ ==================================================================== }
{ Format de bzip2 (Julian Seward) : en-tete "BZh" + taille de bloc ;
  chaque bloc : signature 314159265359, CRC, bit "randomise", pointeur
  d'origine, table des octets utilises, groupes de Huffman et selecteurs,
  symboles MTF/RLE2 (RUNA, RUNB), puis transformee de Burrows-Wheeler
  inverse et RLE1 (4 octets egaux suivis d'un compte). Fin du flux :
  signature 177245385090 et CRC combine. Plusieurs flux peuvent se
  suivre (pbzip2). }

Const
  BZ_MAXCODE = 23;
  BZ_MAXGROUPS = 6;
  BZ_MAXSEL = 18002;

Type
  TBzTab = Record
    MinLen, MaxLen : LongInt;
    Limit, Base : Array[0..BZ_MAXCODE + 1] Of LongInt;
    Perm : Array[0..257] Of LongInt;
  End;

Var
  BzSrc : AnsiString;
  BzPos, BzBuf, BzLive : LongInt;
  BzTT : Array Of LongInt;
  BzCrcTab : Array[0..255] Of LongWord;
  BzCrcReady : Boolean;
  BzErr : AnsiString;
  BzTabs : Array[0..BZ_MAXGROUPS - 1] Of TBzTab;
  BzSel : Array[0..BZ_MAXSEL - 1] Of Byte;
  BzOut : AnsiString;          { sortie de BzDecompress }
  BzOutLen, BzCap : LongInt;
  BzCrc : LongWord;

Procedure BzPut(C : LongInt);
Begin
  If BzOutLen >= BzCap Then
  Begin
    BzCap := BzCap * 2 + 65536;
    SetLength(BzOut, BzCap);
  End;
  Inc(BzOutLen);
  BzOut[BzOutLen] := Chr(C);
  BzCrc := (BzCrc Shl 8) Xor BzCrcTab[((BzCrc Shr 24) Xor LongWord(C)) And 255];
End;

Procedure BzCrcInit;
Var I, J : LongInt; C : LongWord;
Begin
  For I := 0 To 255 Do
  Begin
    C := LongWord(I) Shl 24;
    For J := 1 To 8 Do
      If (C And $80000000) <> 0 Then C := (C Shl 1) Xor $04C11DB7
      Else C := C Shl 1;
    BzCrcTab[I] := C;
  End;
  BzCrcReady := True;
End;

{ N bits (N <= 24) ; -1 a la fin des donnees }
Function BzBits(N : LongInt) : LongInt;
Begin
  While BzLive < N Do
  Begin
    If BzPos > Length(BzSrc) Then
    Begin
      Result := -1;
      Exit;
    End;
    BzBuf := ((BzBuf Shl 8) Or Ord(BzSrc[BzPos])) And $7FFFFFFF;
    Inc(BzPos);
    Inc(BzLive, 8);
  End;
  Result := (BzBuf Shr (BzLive - N)) And ((1 Shl N) - 1);
  Dec(BzLive, N);
End;

Function BzBit : LongInt;
Begin
  Result := BzBits(1);
End;

{ tables de decodage d'un groupe (comme hbCreateDecodeTables) }
Procedure BzMakeTab(Var T : TBzTab; Const Len : Array Of Byte; Alpha : LongInt);
Var I, J, Pp, Vec : LongInt;
Begin
  T.MinLen := 32; T.MaxLen := 0;
  For I := 0 To Alpha - 1 Do
  Begin
    If Len[I] > T.MaxLen Then T.MaxLen := Len[I];
    If Len[I] < T.MinLen Then T.MinLen := Len[I];
  End;
  Pp := 0;
  For I := T.MinLen To T.MaxLen Do
    For J := 0 To Alpha - 1 Do
      If Len[J] = I Then
      Begin
        T.Perm[Pp] := J;
        Inc(Pp);
      End;
  For I := 0 To BZ_MAXCODE + 1 Do
  Begin
    T.Base[I] := 0;
    T.Limit[I] := 0;
  End;
  For I := 0 To Alpha - 1 Do Inc(T.Base[Len[I] + 1]);
  For I := 1 To BZ_MAXCODE + 1 Do T.Base[I] := T.Base[I] + T.Base[I - 1];
  Vec := 0;
  For I := T.MinLen To T.MaxLen Do
  Begin
    Vec := Vec + (T.Base[I + 1] - T.Base[I]);
    T.Limit[I] := Vec - 1;
    Vec := Vec Shl 1;
  End;
  For I := T.MinLen + 1 To T.MaxLen Do
    T.Base[I] := ((T.Limit[I - 1] + 1) Shl 1) - T.Base[I];
End;

Function BzSym(Var T : TBzTab) : LongInt;
Var N, V, B : LongInt;
Begin
  Result := -1;
  N := T.MinLen;
  V := BzBits(N);
  If V < 0 Then Exit;
  While V > T.Limit[N] Do
  Begin
    Inc(N);
    If N > T.MaxLen Then Exit;
    B := BzBit;
    If B < 0 Then Exit;
    V := (V Shl 1) Or B;
  End;
  V := V - T.Base[N];
  If (V < 0) Or (V > 257) Then Exit;
  Result := T.Perm[V];
End;

{ decompresse Src (fichier .bz2 complet) dans Dst ; False et BzErr si
  l'archive est abimee }
Function BzDecompress(Const Src : AnsiString; Var Dst : AnsiString) : Boolean;
Var Level, BlockMax, I, J, K, T, NInUse, Alpha, NGroups, NSel, Grp, GPos, Sym, NBlock,
    OrigPtr, Run, Last, Ch, Cnt, Es, NPow, A, B, Used16 : LongInt;
    InUse : Array[0..255] Of Boolean;
    Seq : Array[0..255] Of Byte;
    Mtf : Array[0..255] Of Byte;
    Counts : Array[0..255] Of LongInt;
    Len : Array[0..257] Of Byte;
    GMtf : Array[0..BZ_MAXGROUPS - 1] Of Byte;
    BCrc : LongWord;
    Done : Boolean;

Begin
  Result := False;
  BzErr := '';
  If Not BzCrcReady Then BzCrcInit;
  BzSrc := Src;
  BzPos := 1; BzBuf := 0; BzLive := 0;
  BzCap := Length(Src) * 4 + 65536;
  SetLength(BzOut, BzCap);
  BzOutLen := 0;
  Dst := '';
  BlockMax := 0;
  Done := False;
  While Not Done Do
  Begin
    { en-tete d'un flux }
    BzLive := 0;
    If BzPos > Length(BzSrc) Then Break;
    If (BzBits(8) <> Ord('B')) Or (BzBits(8) <> Ord('Z')) Or (BzBits(8) <> Ord('h')) Then
    Begin
      If BzOutLen > 0 Then Break;   { octets de bourrage apres le dernier flux }
      BzErr := 'en-t'#136'te bzip2 absent';
      BzOut := '';
      Exit;
    End;
    Level := BzBits(8) - Ord('0');
    If (Level < 1) Or (Level > 9) Then
    Begin
      BzErr := 'taille de bloc bzip2 invalide';
      Exit;
    End;
    If Level * 100000 > BlockMax Then
    Begin
      BlockMax := Level * 100000;
      SetLength(BzTT, BlockMax);
    End;
    Repeat
      A := BzBits(24); B := BzBits(24);
      If (A = $177245) And (B = $385090) Then
      Begin
        BzBits(16); BzBits(16);      { CRC combine }
        BzLive := 0;                 { alignement sur l'octet }
        Break;
      End;
      If (A <> $314159) Or (B <> $265359) Then
      Begin
        BzErr := 'bloc bzip2 invalide';
        Exit;
      End;
      BCrc := (LongWord(BzBits(16)) Shl 16) Or LongWord(BzBits(16));
      If BzBit <> 0 Then
      Begin
        BzErr := 'bloc bzip2 randomis'#130' (non pris en charge)';
        Exit;
      End;
      OrigPtr := BzBits(24);
      { octets utilises }
      Used16 := BzBits(16);
      For I := 0 To 255 Do InUse[I] := False;
      For I := 0 To 15 Do
        If (Used16 And ($8000 Shr I)) <> 0 Then
        Begin
          K := BzBits(16);
          For J := 0 To 15 Do
            If (K And ($8000 Shr J)) <> 0 Then InUse[I * 16 + J] := True;
        End;
      NInUse := 0;
      For I := 0 To 255 Do
        If InUse[I] Then
        Begin
          Seq[NInUse] := I;
          Inc(NInUse);
        End;
      If NInUse = 0 Then
      Begin
        BzErr := 'bloc bzip2 vide';
        Exit;
      End;
      Alpha := NInUse + 2;
      NGroups := BzBits(3);
      NSel := BzBits(15);
      If (NGroups < 2) Or (NGroups > BZ_MAXGROUPS) Or (NSel < 1) Or (NSel > BZ_MAXSEL) Then
      Begin
        BzErr := 's'#130'lecteurs bzip2 invalides';
        Exit;
      End;
      For I := 0 To NGroups - 1 Do GMtf[I] := I;
      For I := 0 To NSel - 1 Do
      Begin
        J := 0;
        While BzBit = 1 Do
        Begin
          Inc(J);
          If J >= NGroups Then
          Begin
            BzErr := 's'#130'lecteur bzip2 invalide';
            Exit;
          End;
        End;
        T := GMtf[J];
        While J > 0 Do
        Begin
          GMtf[J] := GMtf[J - 1];
          Dec(J);
        End;
        GMtf[0] := T;
        BzSel[I] := T;
      End;
      { longueurs des codes de chaque groupe }
      For I := 0 To NGroups - 1 Do
      Begin
        T := BzBits(5);
        For J := 0 To Alpha - 1 Do
        Begin
          Repeat
            If (T < 1) Or (T > 20) Then
            Begin
              BzErr := 'longueur de Huffman bzip2 invalide';
              Exit;
            End;
            If BzBit = 0 Then Break;
            If BzBit = 0 Then Inc(T) Else Dec(T);
          Until False;
          Len[J] := T;
        End;
        BzMakeTab(BzTabs[I], Len, Alpha);
      End;
      { symboles : MTF et RLE2 }
      For I := 0 To 255 Do
      Begin
        Mtf[I] := I;
        Counts[I] := 0;
      End;
      NBlock := 0;
      Grp := -1; GPos := 0;
      Es := 0; NPow := 1;
      Repeat
        If GPos = 0 Then
        Begin
          Inc(Grp);
          If Grp >= NSel Then
          Begin
            BzErr := 'flux bzip2 trop long';
            Exit;
          End;
          GPos := 50;
        End;
        Dec(GPos);
        Sym := BzSym(BzTabs[BzSel[Grp]]);
        If Sym < 0 Then
        Begin
          BzErr := 'code de Huffman bzip2 invalide';
          Exit;
        End;
        If Sym <= 1 Then
        Begin
          { RUNA (0) ou RUNB (1) }
          If Sym = 0 Then Es := Es + NPow Else Es := Es + 2 * NPow;
          NPow := NPow * 2;
          If Es > BlockMax Then
          Begin
            BzErr := 'bloc bzip2 trop long';
            Exit;
          End;
          Continue;
        End;
        If Es > 0 Then
        Begin
          Ch := Seq[Mtf[0]];
          If NBlock + Es > BlockMax Then
          Begin
            BzErr := 'bloc bzip2 trop long';
            Exit;
          End;
          Counts[Ch] := Counts[Ch] + Es;
          For K := 1 To Es Do
          Begin
            BzTT[NBlock] := Ch;
            Inc(NBlock);
          End;
          Es := 0; NPow := 1;
        End;
        If Sym = NInUse + 1 Then Break;   { fin du bloc }
        J := Sym - 1;
        T := Mtf[J];
        While J > 0 Do
        Begin
          Mtf[J] := Mtf[J - 1];
          Dec(J);
        End;
        Mtf[0] := T;
        Ch := Seq[T];
        If NBlock >= BlockMax Then
        Begin
          BzErr := 'bloc bzip2 trop long';
          Exit;
        End;
        Inc(Counts[Ch]);
        BzTT[NBlock] := Ch;
        Inc(NBlock);
      Until False;
      If (OrigPtr < 0) Or (OrigPtr >= NBlock) Then
      Begin
        BzErr := 'pointeur d''origine bzip2 invalide';
        Exit;
      End;
      { transformee inverse : Counts devient le debut de chaque octet }
      K := 0;
      For I := 0 To 255 Do
      Begin
        T := Counts[I];
        Counts[I] := K;
        K := K + T;
      End;
      For I := 0 To NBlock - 1 Do
      Begin
        Ch := BzTT[I] And 255;
        BzTT[Counts[Ch]] := BzTT[Counts[Ch]] Or (I Shl 8);
        Inc(Counts[Ch]);
      End;
      { sortie et RLE1 }
      BzCrc := $FFFFFFFF;
      T := BzTT[OrigPtr] Shr 8;
      Run := 0; Last := -1;
      For I := 1 To NBlock Do
      Begin
        T := BzTT[T];
        Ch := T And 255;
        T := T Shr 8;
        If Run = 4 Then
        Begin
          For Cnt := 1 To Ch Do BzPut(Last);
          Run := 0;
          Continue;
        End;
        BzPut(Ch);
        If Ch = Last Then Inc(Run)
        Else
        Begin
          Last := Ch;
          Run := 1;
        End;
      End;
      BzCrc := Not BzCrc;
      If BzCrc <> BCrc Then
      Begin
        BzErr := 'CRC bzip2 incorrect';
        Exit;
      End;
    Until False;
  End;
  Dst := Copy(BzOut, 1, BzOutLen);
  BzOut := '';
  SetLength(BzTT, 0);
  BzSrc := '';
  Result := True;
End;

{ ==================================================================== }
{ Partie 13 - Extraction d'une archive tar dans un repertoire           }
{ ==================================================================== }

{ extrait toute l'archive T dans Dest ; Files : chemins relatifs (/) des
  fichiers ecrits ; False si l'archive est illisible }
Function TarExtractAll(Const T, Dest : AnsiString; Var Files : TStrArr) : Boolean;
Var Ents : TTarEntries; K, J : LongInt; Nm, Full : AnsiString; Parts : TStrArr; Bad : Boolean;
Begin
  SetLength(Files, 0);
  Result := False;
  If Not TarList(T, Ents) Then Exit;
  MakeDirs(Dest);
  For K := 0 To High(Ents) Do
  Begin
    Nm := ToSlash(Ents[K].Name);
    While StartsWith(Nm, './') Do Delete(Nm, 1, 2);
    If Nm = '' Then Continue;
    Parts := SplitStr(Nm, '/');
    Bad := False;
    For J := 0 To High(Parts) Do If Parts[J] = '..' Then Bad := True;
    If Bad Or (Nm[1] = '/') Or (Pos(':', Nm) > 0) Then Continue;
    If EndsWith(Nm, '/') Then Nm := Copy(Nm, 1, Length(Nm) - 1);
    Full := Dest + DIRSEP + ToNative(Nm);
    If Ents[K].Kind = '5' Then
    Begin
      MakeDirs(Full);
      Continue;
    End;
    If Not ((Ents[K].Kind = '0') Or (Ents[K].Kind = '7')) Then Continue;
    MakeDirs(DirName(Full));
    If PathKind(Full) <> 0 Then RemoveFile(Full);
    If FileWrite(Full, Copy(T, Ents[K].Ofs + 1, Ents[K].Size)) Then AddStr(Files, Nm);
  End;
  Result := True;
End;

{ ==================================================================== }
{ Partie 14 - SHA-256 (verification des archives)                       }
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
{ Partie 15 - Versions de conda (VersionOrder) et specifications        }
{             (MatchSpec)                                               }
{ ==================================================================== }
{ Une version est decoupee en composantes (separateurs . _ -), chaque
  composante en morceaux numeriques et alphabetiques ; une composante qui
  commence par une lettre recoit un 0 devant (1.1a1 = 1.1.0a1 au sens de
  la comparaison). Rangs : "dev" < autres lettres < nombres < "post".
  Les composantes absentes valent 0. Epoque (N!) d'abord, version locale
  (+...) en dernier. }

Type
  TVTok = Record
    K : LongInt;          { 0 dev, 1 lettres, 2 nombre, 3 post }
    N : Int64;
    S : AnsiString;
    C : LongInt;          { numero de la composante }
  End;
  TVToks = Array Of TVTok;

Procedure VAddTok(Var T : TVToks; Var Cnt : LongInt; K : LongInt; N : Int64; Const S : AnsiString; C : LongInt);
Begin
  If Cnt >= Length(T) Then SetLength(T, Cnt * 2 + 8);
  T[Cnt].K := K;
  T[Cnt].N := N;
  T[Cnt].S := S;
  T[Cnt].C := C;
  Inc(Cnt);
End;

{ decoupe une partie de version ; NComp : nombre de composantes }
Procedure VSplit(Const V : AnsiString; Var T : TVToks; Var Cnt, NComp : LongInt);
Var K, St, C : LongInt; Part : AnsiString; First : Boolean; N : Int64;
Begin
  Cnt := 0;
  SetLength(T, 8);
  C := 0;
  K := 1;
  NComp := 0;
  If V = '' Then Exit;
  While K <= Length(V) + 1 Do
  Begin
    { une composante }
    First := True;
    While (K <= Length(V)) And Not (V[K] In ['.', '_', '-']) Do
    Begin
      St := K;
      If V[K] In ['0'..'9'] Then
      Begin
        While (K <= Length(V)) And (V[K] In ['0'..'9']) Do Inc(K);
        Part := Copy(V, St, K - St);
        While (Length(Part) > 15) Do Delete(Part, 1, 1);
        N := StrToIntDef(Part, 0);
        VAddTok(T, Cnt, 2, N, '', C);
      End
      Else
      Begin
        While (K <= Length(V)) And Not (V[K] In ['0'..'9', '.', '_', '-']) Do Inc(K);
        Part := Copy(V, St, K - St);
        If First Then VAddTok(T, Cnt, 2, 0, '', C);
        If Part = 'dev' Then VAddTok(T, Cnt, 0, 0, Part, C)
        Else If Part = 'post' Then VAddTok(T, Cnt, 3, 0, Part, C)
        Else VAddTok(T, Cnt, 1, 0, Part, C);
      End;
      First := False;
    End;
    If First Then VAddTok(T, Cnt, 2, 0, '', C);   { composante vide }
    Inc(C);
    Inc(K);
  End;
  NComp := C;
End;

Function VTokCmp(Const A, B : TVTok) : LongInt;
Begin
  If A.K <> B.K Then
  Begin
    If A.K < B.K Then Result := -1 Else Result := 1;
    Exit;
  End;
  Result := 0;
  If A.K = 2 Then
  Begin
    If A.N < B.N Then Result := -1 Else If A.N > B.N Then Result := 1;
  End
  Else If A.K = 1 Then
  Begin
    If A.S < B.S Then Result := -1 Else If A.S > B.S Then Result := 1;
  End;
End;

Var
  VZeroTok : TVTok;

Function VCmpParts(Const A, B : AnsiString) : LongInt;
Var TA, TB : TVToks; NA, NB, CA, CB, Comp, PA, PB, NC, Cmp : LongInt;
Begin
  VSplit(A, TA, NA, CA);
  VSplit(B, TB, NB, CB);
  VZeroTok.K := 2; VZeroTok.N := 0; VZeroTok.S := ''; VZeroTok.C := 0;
  NC := CA;
  If CB > NC Then NC := CB;
  PA := 0; PB := 0;
  Result := 0;
  For Comp := 0 To NC - 1 Do
  Begin
    While ((PA < NA) And (TA[PA].C = Comp)) Or ((PB < NB) And (TB[PB].C = Comp)) Do
    Begin
      If (PA < NA) And (TA[PA].C = Comp) Then
      Begin
        If (PB < NB) And (TB[PB].C = Comp) Then
        Begin
          Cmp := VTokCmp(TA[PA], TB[PB]);
          Inc(PB);
        End
        Else Cmp := VTokCmp(TA[PA], VZeroTok);
        Inc(PA);
      End
      Else
      Begin
        Cmp := VTokCmp(VZeroTok, TB[PB]);
        Inc(PB);
      End;
      If Cmp <> 0 Then
      Begin
        Result := Cmp;
        Exit;
      End;
    End;
  End;
End;

{ compare deux versions de conda : -1, 0, 1 }
Function VCmp(Const A0, B0 : AnsiString) : LongInt;
Var A, B, EA, EB, LA, LB : AnsiString; K : LongInt; NA, NB : Int64;
Begin
  A := LowerS(TrimS(A0));
  B := LowerS(TrimS(B0));
  If A = B Then
  Begin
    Result := 0;
    Exit;
  End;
  EA := '0'; EB := '0';
  K := Pos('!', A);
  If K > 0 Then
  Begin
    EA := Copy(A, 1, K - 1);
    Delete(A, 1, K);
  End;
  K := Pos('!', B);
  If K > 0 Then
  Begin
    EB := Copy(B, 1, K - 1);
    Delete(B, 1, K);
  End;
  NA := StrToIntDef(EA, 0);
  NB := StrToIntDef(EB, 0);
  If NA <> NB Then
  Begin
    If NA < NB Then Result := -1 Else Result := 1;
    Exit;
  End;
  LA := ''; LB := '';
  K := Pos('+', A);
  If K > 0 Then
  Begin
    LA := Copy(A, K + 1, Length(A));
    A := Copy(A, 1, K - 1);
  End;
  K := Pos('+', B);
  If K > 0 Then
  Begin
    LB := Copy(B, K + 1, Length(B));
    B := Copy(B, 1, K - 1);
  End;
  Result := VCmpParts(A, B);
  If Result = 0 Then Result := VCmpParts(LA, LB);
End;

{ V commence-t-il par P (au sens des composantes : 1.2.* va a 1.2 et
  1.2.3, pas a 1.20) ? }
Function VStarts(Const V0, P0 : AnsiString) : Boolean;
Var V, P : AnsiString;
Begin
  V := LowerS(V0);
  P := LowerS(P0);
  While (P <> '') And (P[Length(P)] In ['.', '*']) Do Delete(P, Length(P), 1);
  If P = '' Then
  Begin
    Result := True;
    Exit;
  End;
  If V = P Then
  Begin
    Result := True;
    Exit;
  End;
  If StartsWith(V, P) And (Length(V) > Length(P)) And (V[Length(P) + 1] In ['.', '_', '-', '+']) Then
  Begin
    Result := True;
    Exit;
  End;
  { 3.8 et 3.8.0 : meme version au sens de conda }
  Result := VCmp(V, P) = 0;
End;

{ un terme simple : >=1.2, <2, ==1.2.3, !=3.0.5, =1.2, 1.2.*, ~=1.4 }
Function VMatchTerm(Const T0, V : AnsiString) : Boolean;
Var T, Op, X, Y : AnsiString; K : LongInt;
Begin
  T := TrimS(T0);
  Result := True;
  If (T = '') Or (T = '*') Then Exit;
  Op := '';
  If (Length(T) >= 2) And ((Copy(T, 1, 2) = '>=') Or (Copy(T, 1, 2) = '<=') Or
     (Copy(T, 1, 2) = '==') Or (Copy(T, 1, 2) = '!=') Or (Copy(T, 1, 2) = '~=')) Then
  Begin
    Op := Copy(T, 1, 2);
    X := TrimS(Copy(T, 3, Length(T)));
  End
  Else If T[1] In ['<', '>', '='] Then
  Begin
    Op := T[1];
    X := TrimS(Copy(T, 2, Length(T)));
  End
  Else X := T;
  If Op = '' Then
  Begin
    If Pos('*', X) > 0 Then
    Begin
      If (X[Length(X)] = '*') And (Pos('*', Copy(X, 1, Length(X) - 1)) = 0) Then Result := VStarts(V, X)
      Else Result := GlobMatch(LowerS(X), LowerS(V));
    End
    Else Result := VCmp(V, X) = 0;
    Exit;
  End;
  If (Op = '==') Then
  Begin
    If EndsWith(X, '*') Then Result := VStarts(V, X) Else Result := VCmp(V, X) = 0;
  End
  Else If Op = '!=' Then
  Begin
    If EndsWith(X, '*') Then Result := Not VStarts(V, X) Else Result := VCmp(V, X) <> 0;
  End
  Else If Op = '=' Then Result := VStarts(V, X)
  Else If Op = '~=' Then
  Begin
    Y := X;
    K := Length(Y);
    While (K > 0) And (Y[K] <> '.') Do Dec(K);
    If K > 0 Then Y := Copy(Y, 1, K - 1);
    Result := (VCmp(V, X) >= 0) And VStarts(V, Y);
  End
  Else
  Begin
    While (X <> '') And (X[Length(X)] In ['.', '*']) Do Delete(X, Length(X), 1);
    K := VCmp(V, X);
    If Op = '>=' Then Result := K >= 0
    Else If Op = '<=' Then Result := K <= 0
    Else If Op = '>' Then Result := K > 0
    Else If Op = '<' Then Result := K < 0;
  End;
End;

{ une specification de version complete : "|" (ou) puis "," (et) }
Function VMatch(Const Spec, V : AnsiString) : Boolean;
Var Ors, Ands : TStrArr; I, J : LongInt; Ok : Boolean; S : AnsiString;
Begin
  S := TrimS(Spec);
  Result := True;
  If (S = '') Or (S = '*') Then Exit;
  S := ReplaceAll(ReplaceAll(S, '(', ''), ')', '');
  Ors := SplitStr(S, '|');
  For I := 0 To High(Ors) Do
  Begin
    Ands := SplitStr(Ors[I], ',');
    Ok := True;
    For J := 0 To High(Ands) Do
      If Not VMatchTerm(Ands[J], V) Then
      Begin
        Ok := False;
        Break;
      End;
    If Ok Then Exit;
  End;
  Result := False;
End;

{ ---- MatchSpec ---- }

Type
  TSpec = Record
    Name : AnsiString;     { en minuscules ; '*' : tous }
    Ver : AnsiString;      { specification de version ('' : toutes) }
    Build : AnsiString;    { motif de build ('' : tous) }
    Chan : AnsiString;     { canal::  ('' : tous) }
    Subdir : AnsiString;
    Orig : AnsiString;     { texte d'origine }
    Ok : Boolean;
  End;
  TSpecs = Array Of TSpec;

Function IsNameChar(C : Char) : Boolean;
Begin
  Result := C In ['A'..'Z', 'a'..'z', '0'..'9', '_', '.', '-', '*'];
End;

Function ParseSpec(Const S0 : AnsiString) : TSpec;
Var S, R, Br, Item, Key, Val : AnsiString; K, J : LongInt; Parts : TStrArr;
Begin
  Result.Name := ''; Result.Ver := ''; Result.Build := ''; Result.Chan := '';
  Result.Subdir := ''; Result.Orig := TrimS(S0); Result.Ok := False;
  S := TrimS(S0);
  If S = '' Then Exit;
  { canal::nom ou canal/sous-repertoire::nom }
  K := Pos('::', S);
  If K > 0 Then
  Begin
    Result.Chan := Copy(S, 1, K - 1);
    Delete(S, 1, K + 1);
    J := Length(Result.Chan);
    While (J > 0) And (Result.Chan[J] <> '/') Do Dec(J);
    If J > 0 Then
    Begin
      R := Copy(Result.Chan, J + 1, Length(Result.Chan));
      If (R = 'noarch') Or (R = 'os2-32') Or (Pos('-', R) > 0) Then
      Begin
        Result.Subdir := R;
        Result.Chan := Copy(Result.Chan, 1, J - 1);
      End;
    End;
  End;
  { [version='...', build=...] }
  Br := '';
  K := Pos('[', S);
  If K > 0 Then
  Begin
    Br := Copy(S, K + 1, Length(S));
    S := TrimS(Copy(S, 1, K - 1));
    If (Br <> '') And (Br[Length(Br)] = ']') Then Delete(Br, Length(Br), 1);
  End;
  K := 1;
  While (K <= Length(S)) And IsNameChar(S[K]) Do Inc(K);
  Result.Name := LowerS(Copy(S, 1, K - 1));
  R := TrimS(Copy(S, K, Length(S)));
  If Result.Name = '' Then Exit;
  If R <> '' Then
  Begin
    R := ReplaceAll(R, ', ', ',');
    R := ReplaceAll(R, ' ,', ',');
    If (R[1] = '=') And ((Length(R) = 1) Or (R[2] <> '=')) Then
    Begin
      { nom=version[=build] }
      Parts := SplitStr(Copy(R, 2, Length(R)), '=');
      If Length(Parts) >= 1 Then Result.Ver := TrimS(Parts[0]);
      If Length(Parts) >= 2 Then
      Begin
        Result.Build := TrimS(Parts[1]);
        { avec un build : version exacte }
      End
      Else If (Result.Ver <> '') And (Pos('*', Result.Ver) = 0) And (Pos(',', Result.Ver) = 0) And
        (Pos('|', Result.Ver) = 0) Then Result.Ver := '=' + Result.Ver;
    End
    Else
    Begin
      { "version build" (depends du repodata) ou operateurs }
      K := Pos(' ', R);
      If K > 0 Then
      Begin
        Result.Ver := TrimS(Copy(R, 1, K - 1));
        Result.Build := TrimS(Copy(R, K + 1, Length(R)));
        If Pos(' ', Result.Build) > 0 Then Result.Build := Copy(Result.Build, 1, Pos(' ', Result.Build) - 1);
      End
      Else Result.Ver := R;
      { nom==version=build }
      If StartsWith(Result.Ver, '==') And (Pos('=', Copy(Result.Ver, 3, Length(Result.Ver))) > 0) Then
      Begin
        K := Pos('=', Copy(Result.Ver, 3, Length(Result.Ver))) + 2;
        Result.Build := Copy(Result.Ver, K + 1, Length(Result.Ver));
        Result.Ver := Copy(Result.Ver, 3, K - 3);
      End;
    End;
  End;
  If Br <> '' Then
  Begin
    Parts := SplitStr(Br, ',');
    For J := 0 To High(Parts) Do
    Begin
      Item := TrimS(Parts[J]);
      K := Pos('=', Item);
      If K = 0 Then Continue;
      Key := LowerS(TrimS(Copy(Item, 1, K - 1)));
      Val := TrimS(Copy(Item, K + 1, Length(Item)));
      If (Length(Val) >= 2) And (Val[1] In ['''', '"']) Then Val := Copy(Val, 2, Length(Val) - 2);
      If Key = 'version' Then Result.Ver := Val
      Else If Key = 'build' Then Result.Build := Val
      Else If Key = 'channel' Then Result.Chan := Val
      Else If Key = 'subdir' Then Result.Subdir := Val;
    End;
  End;
  Result.Ok := True;
End;

{ texte normalise d'une specification (historique, plan) }
Function SpecText(Const S : TSpec) : AnsiString;
Begin
  Result := S.Name;
  If S.Chan <> '' Then Result := S.Chan + '::' + Result;
  If (S.Ver <> '') And (S.Build <> '') And Not (S.Ver[1] In ['<', '>', '=', '!', '~']) Then
    Result := Result + '=' + S.Ver + '=' + S.Build
  Else If (S.Ver <> '') And (S.Build <> '') Then Result := Result + '[version=''' + S.Ver + ''',build=''' + S.Build + ''']'
  Else If S.Ver <> '' Then
  Begin
    If S.Ver[1] In ['<', '>', '=', '!', '~'] Then Result := Result + S.Ver
    Else Result := Result + '==' + S.Ver;
  End
  Else If S.Build <> '' Then Result := Result + '[build=' + S.Build + ']';
End;

{ ==================================================================== }
{ Partie 16 - Racine, configuration (.condarc) et canaux                }
{ ==================================================================== }

Const
  PLATFORM = 'os2-32';
  CK_SCALAR = 0;
  CK_LIST = 1;
  CK_MAP = 2;

Var
  RootPrefix : AnsiString;     { environnement base }
  RootWritable : Boolean;
  ZeroDir : AnsiString;        { canal zero du CD-ROM }
  RcFile : AnsiString;         { <racine>\.condarc }
  RcLoaded : Boolean;
  CfgKeys, CfgVals : TStrArr;  { valeurs : listes et tables jointes par #1 }
  CfgKinds : TIntArr;
  CmdChannels : TStrArr;       { -c / --channel }
  OverrideChannels : Boolean;  { --override-channels }

Function CfgIdx(Const Key : AnsiString) : LongInt;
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

Function CfgHas(Const Key : AnsiString) : Boolean;
Begin
  Result := CfgIdx(Key) >= 0;
End;

Function CfgGet(Const Key : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := CfgIdx(Key);
  If K >= 0 Then Result := CfgVals[K] Else Result := '';
End;

Function CfgList(Const Key : AnsiString) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  K := CfgIdx(Key);
  If (K < 0) Or (CfgVals[K] = '') Then Exit;
  Result := SplitStr(CfgVals[K], #1);
End;

Procedure CfgPut(Const Key, Val : AnsiString; Kind : LongInt);
Var K : LongInt;
Begin
  K := CfgIdx(Key);
  If K < 0 Then
  Begin
    K := Length(CfgKeys);
    SetLength(CfgKeys, K + 1);
    SetLength(CfgVals, K + 1);
    SetLength(CfgKinds, K + 1);
    CfgKeys[K] := Key;
  End;
  CfgVals[K] := Val;
  CfgKinds[K] := Kind;
End;

Procedure CfgPutList(Const Key : AnsiString; Const L : TStrArr);
Begin
  CfgPut(Key, JoinStr(L, #1), CK_LIST);
End;

Procedure CfgDel(Const Key : AnsiString);
Var K, J : LongInt;
Begin
  K := CfgIdx(Key);
  If K < 0 Then Exit;
  For J := K To High(CfgKeys) - 1 Do
  Begin
    CfgKeys[J] := CfgKeys[J + 1];
    CfgVals[J] := CfgVals[J + 1];
    CfgKinds[J] := CfgKinds[J + 1];
  End;
  SetLength(CfgKeys, Length(CfgKeys) - 1);
  SetLength(CfgVals, Length(CfgVals) - 1);
  SetLength(CfgKinds, Length(CfgKinds) - 1);
End;

Function Unquote(Const S0 : AnsiString) : AnsiString;
Var S : AnsiString;
Begin
  S := TrimS(S0);
  If (Length(S) >= 2) And (S[1] In ['''', '"']) And (S[Length(S)] = S[1]) Then S := Copy(S, 2, Length(S) - 2);
  Result := S;
End;

{ retire un commentaire # (pas dans une adresse file:///...#) }
Function StripComment(Const L : AnsiString) : AnsiString;
Var K : LongInt; Q : Char;
Begin
  Result := L;
  Q := #0;
  For K := 1 To Length(L) Do
  Begin
    If Q <> #0 Then
    Begin
      If L[K] = Q Then Q := #0;
      Continue;
    End;
    If L[K] In ['''', '"'] Then Q := L[K]
    Else If (L[K] = '#') And ((K = 1) Or (L[K - 1] In [' ', #9])) Then
    Begin
      Result := Copy(L, 1, K - 1);
      Exit;
    End;
  End;
End;

Function Indent(Const L : AnsiString) : LongInt;
Begin
  Result := 0;
  While (Result < Length(L)) And (L[Result + 1] In [' ', #9]) Do Inc(Result);
End;

{ lit un .condarc (sous-ensemble de YAML : cle: valeur, listes "- x" et
  [a, b], tables d'un niveau) }
Procedure CfgParse(Const Text : AnsiString);
Var Lines, Items : TStrArr; K, J, P : LongInt; L, Key, Rest, Cur : AnsiString; CurKind : LongInt;
Begin
  Lines := SplitStr(ReplaceAll(Text, #13, ''), #10);
  Cur := '';
  CurKind := CK_SCALAR;
  For K := 0 To High(Lines) Do
  Begin
    L := TrimRightS(StripComment(Lines[K]));
    If TrimS(L) = '' Then Continue;
    If Indent(L) = 0 Then
    Begin
      P := Pos(':', L);
      If P = 0 Then Continue;
      Key := TrimS(Copy(L, 1, P - 1));
      Rest := TrimS(Copy(L, P + 1, Length(L)));
      If Rest = '' Then
      Begin
        Cur := Key;
        CurKind := CK_LIST;
        CfgPut(Key, '', CK_LIST);
      End
      Else If (Rest[1] = '[') Then
      Begin
        Rest := Copy(Rest, 2, Length(Rest));
        If (Rest <> '') And (Rest[Length(Rest)] = ']') Then Delete(Rest, Length(Rest), 1);
        Items := SplitStr(Rest, ',');
        Rest := '';
        For J := 0 To High(Items) Do
          If TrimS(Items[J]) <> '' Then
          Begin
            If Rest <> '' Then Rest := Rest + #1;
            Rest := Rest + Unquote(Items[J]);
          End;
        CfgPut(Key, Rest, CK_LIST);
        Cur := '';
      End
      Else If Rest = '{}' Then
      Begin
        CfgPut(Key, '', CK_MAP);
        Cur := '';
      End
      Else
      Begin
        CfgPut(Key, Unquote(Rest), CK_SCALAR);
        Cur := '';
      End;
    End
    Else If Cur <> '' Then
    Begin
      L := TrimS(L);
      If StartsWith(L, '- ') Or (L = '-') Then
      Begin
        Rest := Unquote(Copy(L, 2, Length(L)));
        If CfgGet(Cur) <> '' Then Rest := CfgGet(Cur) + #1 + Rest;
        CfgPut(Cur, Rest, CK_LIST);
      End
      Else
      Begin
        P := Pos(':', L);
        If P = 0 Then Continue;
        Rest := TrimS(Copy(L, 1, P - 1)) + '=' + Unquote(Copy(L, P + 1, Length(L)));
        If CfgGet(Cur) <> '' Then Rest := CfgGet(Cur) + #1 + Rest;
        CfgPut(Cur, Rest, CK_MAP);
      End;
    End;
  End;
End;

Function CfgYaml : AnsiString;
Var K, J, P : LongInt; L : TStrArr;
Begin
  Result := '';
  For K := 0 To High(CfgKeys) Do
  Begin
    Case CfgKinds[K] Of
      CK_SCALAR : Result := Result + CfgKeys[K] + ': ' + CfgVals[K] + #10;
      CK_LIST :
        Begin
          If CfgVals[K] = '' Then Result := Result + CfgKeys[K] + ': []' + #10
          Else
          Begin
            Result := Result + CfgKeys[K] + ':' + #10;
            L := SplitStr(CfgVals[K], #1);
            For J := 0 To High(L) Do Result := Result + '  - ' + L[J] + #10;
          End;
        End;
      CK_MAP :
        Begin
          If CfgVals[K] = '' Then Result := Result + CfgKeys[K] + ': {}' + #10
          Else
          Begin
            Result := Result + CfgKeys[K] + ':' + #10;
            L := SplitStr(CfgVals[K], #1);
            For J := 0 To High(L) Do
            Begin
              P := Pos('=', L[J]);
              Result := Result + '  ' + Copy(L[J], 1, P - 1) + ': ' + Copy(L[J], P + 1, Length(L[J])) + #10;
            End;
          End;
        End;
    End;
  End;
End;

Function CfgMapGet(Const Key, Sub : AnsiString) : AnsiString;
Var L : TStrArr; J : LongInt;
Begin
  Result := '';
  L := CfgList(Key);
  For J := 0 To High(L) Do
    If StartsWith(L[J], Sub + '=') Then Result := Copy(L[J], Length(Sub) + 2, Length(L[J]));
End;

Function CfgTrue(Const Key : AnsiString; Def : Boolean) : Boolean;
Var V : AnsiString;
Begin
  V := LowerS(CfgGet(Key));
  If V = '' Then Result := Def
  Else Result := (V = 'true') Or (V = 'yes') Or (V = '1') Or (V = 'on');
End;

Procedure InitRoot;
Var H : AnsiString;
Begin
  RootPrefix := GetEnvVar('CONDA_ROOT');
{$IFDEF OS2PC}
  If RootPrefix = '' Then
  Begin
    { CD en direct (C:\OS2BOOT present) : C: est le CD-ROM, avec un petit
      disque en memoire superpose ; D: est le disque virtuel (4 Mo) }
    If FileExists('C:\OS2BOOT') Then RootPrefix := 'D:\CONDA'
    Else RootPrefix := 'C:\CONDA';
  End;
  ZeroDir := GetEnvVar('CONDA_ZERO_CHANNEL');
  If ZeroDir = '' Then ZeroDir := 'C:\CONDAPKG';
{$ELSE}
  If RootPrefix = '' Then
  Begin
    H := GetEnvVar('HOME');
    If H = '' Then H := '/tmp';
    RootPrefix := H + '/zeroconda';
  End;
  ZeroDir := GetEnvVar('CONDA_ZERO_CHANNEL');
{$ENDIF}
  H := '';
  RootPrefix := NormPath(ToNative(RootPrefix));
  While (Length(RootPrefix) > 3) And IsSep(RootPrefix[Length(RootPrefix)]) Do Delete(RootPrefix, Length(RootPrefix), 1);
  RcFile := RootPrefix + DIRSEP + '.condarc';
  RootWritable := True;
End;

{ cree la racine si besoin (premier usage) }
Function EnsureRoot : Boolean;
Begin
  Result := MakeDirs(RootPrefix + DIRSEP + 'conda-meta') And MakeDirs(RootPrefix + DIRSEP + 'envs') And
    MakeDirs(RootPrefix + DIRSEP + 'pkgs');
  RootWritable := Result;
  If Not FileExists(RootPrefix + DIRSEP + 'conda-meta' + DIRSEP + 'history') Then
    FileWrite(RootPrefix + DIRSEP + 'conda-meta' + DIRSEP + 'history', '');
End;

Procedure LoadRc;
Var T : AnsiString;
Begin
  If RcLoaded Then Exit;
  RcLoaded := True;
  SetLength(CfgKeys, 0); SetLength(CfgVals, 0); SetLength(CfgKinds, 0);
  T := '';
  If FileRead(RcFile, T) Then CfgParse(T);
  ProxyHttp := CfgMapGet('proxy_servers', 'http');
  ProxyHttps := CfgMapGet('proxy_servers', 'https');
  If ProxyHttp = '' Then ProxyHttp := GetEnvVar('HTTP_PROXY');
  If ProxyHttps = '' Then ProxyHttps := GetEnvVar('HTTPS_PROXY');
  SslVerify := CfgTrue('ssl_verify', True);
  If CfgTrue('always_yes', False) Then AssumeYes := True;
End;

Function SaveRc : Boolean;
Begin
  MakeDirs(DirName(RcFile));
  Result := FileWrite(RcFile, CfgYaml);
End;

Function PathToUrl(Const P : AnsiString) : AnsiString;
Begin
  Result := ToSlash(P);
  If (Result <> '') And (Result[1] = '/') Then Result := 'file://' + Result
  Else Result := 'file:///' + Result;
End;

Function UrlToPath(Const U : AnsiString) : AnsiString;
Begin
  Result := U;
  If StartsWith(LowerS(Result), 'file://') Then
  Begin
    Delete(Result, 1, 7);
{$IFDEF OS2PC}
    If (Result <> '') And (Result[1] = '/') Then Delete(Result, 1, 1);
{$ENDIF}
  End;
  Result := ToNative(Result);
End;

Function ZeroUrl : AnsiString;
Begin
  If ZeroDir = '' Then Result := '' Else Result := PathToUrl(ZeroDir);
End;

Function ChannelAlias : AnsiString;
Begin
  Result := CfgGet('channel_alias');
  If Result = '' Then Result := 'https://conda.anaconda.org';
  While EndsWith(Result, '/') Do Delete(Result, Length(Result), 1);
End;

{ listes avec valeur par defaut }
Function CfgChannels : TStrArr;
Begin
  Result := CfgList('channels');
  If Not CfgHas('channels') Then
  Begin
    SetLength(Result, 1);
    Result[0] := 'defaults';
  End;
End;

Function CfgDefaultChannels : TStrArr;
Begin
  Result := CfgList('default_channels');
  If Not CfgHas('default_channels') Then
  Begin
    SetLength(Result, 0);
    If ZeroDir <> '' Then AddStr(Result, ZeroUrl);
  End;
End;

{ nom court d'un canal a partir de son adresse (conda list, plan) }
Function ChanNameOfUrl(Const U0 : AnsiString) : AnsiString;
Var U, A : AnsiString;
Begin
  U := U0;
  While EndsWith(U, '/') Do Delete(U, Length(U), 1);
  If EndsWith(U, '/noarch') Then U := Copy(U, 1, Length(U) - 7)
  Else If EndsWith(U, '/' + PLATFORM) Then U := Copy(U, 1, Length(U) - Length(PLATFORM) - 1);
  Result := U;
  If U = '' Then Exit;
  If (ZeroDir <> '') And (LowerS(U) = LowerS(ZeroUrl)) Then
  Begin
    Result := 'zero';
    Exit;
  End;
  A := ChannelAlias + '/';
  If StartsWith(U, A) Then
  Begin
    Result := Copy(U, Length(A) + 1, Length(U));
    Exit;
  End;
  If StartsWith(U, 'https://repo.anaconda.com/') Then
  Begin
    Result := Copy(U, 27, Length(U));
    Exit;
  End;
End;

Type
  TChan = Record
    Name : AnsiString;     { nom court (zero, conda-forge, pkgs/main, adresse) }
    Url : AnsiString;      { adresse sans sous-repertoire }
    Dir : AnsiString;      { canal local : repertoire }
    Kind : LongInt;        { 0 zero (a plat), 1 local, 2 distant }
  End;
  TChans = Array Of TChan;

Procedure AddChan(Var L : TChans; Const C : TChan);
Var K : LongInt;
Begin
  For K := 0 To High(L) Do If L[K].Url = C.Url Then Exit;
  K := Length(L);
  SetLength(L, K + 1);
  L[K] := C;
End;

{ un nom de canal -> un ou plusieurs canaux (defaults) }
Procedure ResolveChannel(Const N0 : AnsiString; Var L : TChans; Depth : LongInt);
Var C : TChan; N : AnsiString; D : TStrArr; K : LongInt;
Begin
  N := TrimS(N0);
  While (Length(N) > 1) And (N[Length(N)] In ['/', '\']) And Not ((Length(N) = 3) And (N[2] = ':')) Do Delete(N, Length(N), 1);
  If N = '' Then Exit;
  C.Name := N; C.Url := N; C.Dir := ''; C.Kind := 2;
  If N = 'defaults' Then
  Begin
    If Depth > 0 Then Exit;
    D := CfgDefaultChannels;
    For K := 0 To High(D) Do ResolveChannel(D[K], L, Depth + 1);
    Exit;
  End;
  If (N = 'zero') Or ((ZeroDir <> '') And (SameText(N, ZeroDir) Or SameText(N, ZeroUrl))) Then
  Begin
    If ZeroDir = '' Then Exit;
    C.Name := 'zero'; C.Url := ZeroUrl; C.Dir := ZeroDir;
    If FileExists(ZeroDir + DIRSEP + 'REPODATA.JSN') Or FileExists(ZeroDir + DIRSEP + 'repodata.jsn') Then C.Kind := 0
    Else C.Kind := 1;
    AddChan(L, C);
    Exit;
  End;
  If StartsWith(LowerS(N), 'file:') Or IsAbsPath(N) Or StartsWith(N, '.') Then
  Begin
    If StartsWith(LowerS(N), 'file:') Then C.Dir := UrlToPath(N) Else C.Dir := PathResolve(GetCwd, ToNative(N));
    C.Url := PathToUrl(C.Dir);
    C.Name := C.Url;
    If FileExists(C.Dir + DIRSEP + 'REPODATA.JSN') Then C.Kind := 0 Else C.Kind := 1;
    AddChan(L, C);
    Exit;
  End;
  If StartsWith(LowerS(N), 'http://') Or StartsWith(LowerS(N), 'https://') Then
  Begin
    C.Url := N;
    C.Name := ChanNameOfUrl(N);
    AddChan(L, C);
    Exit;
  End;
  If StartsWith(N, 'pkgs/') Then
  Begin
    C.Url := 'https://repo.anaconda.com/' + N;
    C.Name := N;
    AddChan(L, C);
    Exit;
  End;
  C.Url := ChannelAlias + '/' + N;
  C.Name := N;
  AddChan(L, C);
End;

{ canaux de la commande : -c d'abord, puis ceux du .condarc }
Function ActiveChannels : TChans;
Var L : TStrArr; K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(CmdChannels) Do ResolveChannel(CmdChannels[K], Result, 0);
  If Not OverrideChannels Then
  Begin
    L := CfgChannels;
    For K := 0 To High(L) Do ResolveChannel(L[K], Result, 0);
  End;
End;

{ ==================================================================== }
{ Partie 17 - Index des paquets (repodata.json)                         }
{ ==================================================================== }

Type
  TPkg = Record
    Name, Version, Build : AnsiString;
    BuildNum : LongInt;
    Depends, Constrains : AnsiString;   { joints par #1 }
    Subdir, ChanName, ChanUrl : AnsiString;
    Fn : AnsiString;                     { nom de l'archive }
    Src : AnsiString;                    { chemin local ou adresse de l'archive }
    Md5, Sha256, License, Summary, Noarch, TimeStamp : AnsiString;
    Size : LongInt;
    Prio : LongInt;                      { rang du canal (0 : le premier) }
    Files : AnsiString;                  { installe : fichiers (#1) }
    ReqSpec : AnsiString;                { installe : requested_spec }
    Url : AnsiString;                    { adresse "url" de conda-meta }
  End;
  TPkgs = Array Of TPkg;

Var
  Index : TPkgs;
  IndexN : LongInt;
  NameOrd : TIntArr;                     { Index trie par nom }
  IndexChans : TChans;
  IndexLoaded : Boolean;
  IndexErr : AnsiString;

Function Dist(Const P : TPkg) : AnsiString;
Begin
  Result := P.Name + '-' + P.Version + '-' + P.Build;
End;

Procedure ClearPkg(Var P : TPkg);
Begin
  P.Name := ''; P.Version := ''; P.Build := ''; P.BuildNum := 0;
  P.Depends := ''; P.Constrains := ''; P.Subdir := ''; P.ChanName := ''; P.ChanUrl := '';
  P.Fn := ''; P.Src := ''; P.Md5 := ''; P.Sha256 := ''; P.License := ''; P.Summary := '';
  P.Noarch := ''; P.TimeStamp := ''; P.Size := 0; P.Prio := 0; P.Files := ''; P.ReqSpec := '';
  P.Url := '';
End;

Function JArrJoin(O : PJ; Const Key : AnsiString) : AnsiString;
Var A : PJ; K : LongInt;
Begin
  Result := '';
  A := JGet(O, Key);
  If (A = Nil) Or (A^.K <> JARR) Then Exit;
  For K := 0 To A^.N - 1 Do
  Begin
    If K > 0 Then Result := Result + #1;
    Result := Result + JText(A^.Vals[K]);
  End;
End;

Function JNoarch(O : PJ) : AnsiString;
Var V : PJ;
Begin
  Result := '';
  V := JGet(O, 'noarch');
  If V = Nil Then Exit;
  If V^.K = JSTR Then Result := V^.S
  Else If V^.K = JTRUE Then Result := 'generic';
End;

Procedure PkgFromJson(O : PJ; Var P : TPkg);
Begin
  P.Name := JS(O, 'name');
  P.Version := JS(O, 'version');
  P.Build := JS(O, 'build');
  If P.Build = '' Then P.Build := JS(O, 'build_string');
  P.BuildNum := StrToIntDef(JS(O, 'build_number'), 0);
  P.Depends := JArrJoin(O, 'depends');
  P.Constrains := JArrJoin(O, 'constrains');
  P.Subdir := JS(O, 'subdir');
  P.Md5 := JS(O, 'md5');
  P.Sha256 := JS(O, 'sha256');
  P.License := JS(O, 'license');
  P.Summary := JS(O, 'summary');
  P.Noarch := JNoarch(O);
  P.TimeStamp := JS(O, 'timestamp');
  P.Size := StrToIntDef(JS(O, 'size'), 0);
  P.Fn := JS(O, 'fn');
End;

Procedure IndexAdd(Const P : TPkg);
Begin
  If IndexN >= Length(Index) Then SetLength(Index, IndexN * 2 + 64);
  Index[IndexN] := P;
  Inc(IndexN);
End;

{ lit l'objet "packages" d'un repodata sans construire tout l'arbre JSON
  (le repodata d'un canal distant fait plusieurs mega-octets) }
Function ReadRepodata(Const T : AnsiString; Const C : TChan; Prio : LongInt; Const SubWant : AnsiString) : Boolean;
Var P, Q : LongInt; Key, Key2, Sub : AnsiString; Ok : Boolean; V : PJ; Pk : TPkg;
Begin
  Result := False;
  P := 1;
  JSkipWs(T, P);
  If (P > Length(T)) Or (T[P] <> '{') Then Exit;
  Inc(P);
  Repeat
    JSkipWs(T, P);
    If (P > Length(T)) Then Exit;
    If T[P] = '}' Then Break;
    If T[P] = ',' Then
    Begin
      Inc(P);
      Continue;
    End;
    Key := JParseStr(T, P, Ok);
    If Not Ok Then Exit;
    JSkipWs(T, P);
    If (P > Length(T)) Or (T[P] <> ':') Then Exit;
    Inc(P);
    JSkipWs(T, P);
    If (Key = 'packages') And (P <= Length(T)) And (T[P] = '{') Then
    Begin
      Inc(P);
      Repeat
        JSkipWs(T, P);
        If P > Length(T) Then Exit;
        If T[P] = '}' Then
        Begin
          Inc(P);
          Break;
        End;
        If T[P] = ',' Then
        Begin
          Inc(P);
          Continue;
        End;
        Key2 := JParseStr(T, P, Ok);
        If Not Ok Then Exit;
        JSkipWs(T, P);
        If (P > Length(T)) Or (T[P] <> ':') Then Exit;
        Inc(P);
        Q := P;
        V := JParseVal(T, P, 3, Key2);
        If V = Nil Then Exit;
        If Q = 0 Then;
        ClearPkg(Pk);
        PkgFromJson(V, Pk);
        If Pk.Fn = '' Then Pk.Fn := Key2;
        Sub := Pk.Subdir;
        If Sub = '' Then Sub := SubWant;
        Pk.Subdir := Sub;
        If ((Sub = 'noarch') Or (Sub = PLATFORM)) And (Pk.Name <> '') And
           ((C.Kind <> 2) Or (Pk.Noarch = 'python') Or (Pk.Noarch = 'generic')) Then
        Begin
          Pk.ChanName := C.Name;
          Pk.ChanUrl := C.Url;
          Pk.Prio := Prio;
          Pk.Url := C.Url + '/' + Sub + '/' + Pk.Fn;
          Case C.Kind Of
            0 :
              Begin
                If JS(V, 'zero_fn') <> '' Then Pk.Src := C.Dir + DIRSEP + JS(V, 'zero_fn')
                Else Pk.Src := C.Dir + DIRSEP + Pk.Fn;
              End;
            1 : Pk.Src := C.Dir + DIRSEP + Sub + DIRSEP + Pk.Fn;
          Else
            Pk.Src := Pk.Url;
          End;
          IndexAdd(Pk);
        End;
        JFree(V);
      Until False;
    End
    Else If Not JSkipVal(T, P) Then Exit;
  Until False;
  Result := True;
End;

{ petite empreinte (nom du fichier de cache, 8.3) }
Function NameHash(Const S : AnsiString) : AnsiString;
Var H : LongWord; K : LongInt;
Begin
  H := 2166136261;
  For K := 1 To Length(S) Do H := (H Xor Ord(S[K])) * 16777619;
  Result := '';
  For K := 3 DownTo 0 Do Result := Result + HexStr(Chr((H Shr (K * 8)) And 255));
End;

Function CacheDir : AnsiString;
Begin
  Result := RootPrefix + DIRSEP + 'pkgs' + DIRSEP + 'cache';
End;

{ repodata d'un canal distant (cache : pkgs\cache\XXXXXXXX.bz2) }
Function FetchRemoteRepodata(Const C : TChan; Var T : AnsiString) : Boolean;
Var F, Raw : AnsiString; R : THttpResp; H : TStrArr;
Begin
  Result := False;
  T := '';
  F := CacheDir + DIRSEP + NameHash(C.Url + '/noarch') + '.bz2';
  Raw := '';
  If Not FileRead(F, Raw) Then
  Begin
    SetLength(H, 0);
    R := HttpDo('GET', C.Url + '/noarch/repodata.json.bz2', H, '');
    If (R.ErrCode <> '') Or (R.Status <> 200) Then
    Begin
      If R.ErrCode <> '' Then IndexErr := R.Err Else IndexErr := 'HTTP ' + IStr(R.Status);
      IndexErr := 'CondaHTTPError : ' + IndexErr + ' pour l''adresse <' + C.Url + '/noarch/repodata.json.bz2>';
      Exit;
    End;
    Raw := R.Body;
    MakeDirs(CacheDir);
    FileWrite(F, Raw);
  End;
  If Not BzDecompress(Raw, T) Then
  Begin
    IndexErr := 'Repodata de ' + C.Url + ' illisible (' + BzErr + ')';
    RemoveFile(F);
    Exit;
  End;
  Result := True;
End;

Procedure SortNames(L, R : LongInt);
Var I, J, T : LongInt; P : AnsiString;
Begin
  While L < R Do
  Begin
    I := L; J := R;
    P := Index[NameOrd[(L + R) Div 2]].Name;
    Repeat
      While Index[NameOrd[I]].Name < P Do Inc(I);
      While Index[NameOrd[J]].Name > P Do Dec(J);
      If I <= J Then
      Begin
        T := NameOrd[I]; NameOrd[I] := NameOrd[J]; NameOrd[J] := T;
        Inc(I); Dec(J);
      End;
    Until I > J;
    If J - L < R - I Then
    Begin
      SortNames(L, J);
      L := I;
    End
    Else
    Begin
      SortNames(I, R);
      R := J;
    End;
  End;
End;

Procedure AddVirtual(Const N, V, B : AnsiString);
Var P : TPkg;
Begin
  ClearPkg(P);
  P.Name := N; P.Version := V; P.Build := B;
  P.ChanName := '@'; P.ChanUrl := '@'; P.Subdir := PLATFORM; P.Prio := -1;
  IndexAdd(P);
End;

{ charge les canaux actifs ; Quiet : pas de messages de progression }
Function LoadIndex : Boolean;
Var K, J : LongInt; T, F : AnsiString; C : TChan; Subs : TStrArr;
Begin
  Result := True;
  If IndexLoaded Then Exit;
  IndexLoaded := True;
  IndexN := 0;
  SetLength(Index, 0);
  IndexErr := '';
  IndexChans := ActiveChannels;
  AddVirtual('__os2', '4.0', '0');
  AddVirtual('__archspec', '1', 'x86');
  For K := 0 To High(IndexChans) Do
  Begin
    C := IndexChans[K];
    T := '';
    Case C.Kind Of
      0 :
        Begin
          F := C.Dir + DIRSEP + 'REPODATA.JSN';
          If Not FileRead(F, T) Then
          Begin
            IndexErr := 'Canal ' + C.Name + ' : ' + F + ' illisible';
            Result := False;
            Continue;
          End;
          If Not ReadRepodata(T, C, K, 'noarch') Then
          Begin
            IndexErr := 'Canal ' + C.Name + ' : ' + F + ' invalide';
            Result := False;
          End;
        End;
      1 :
        Begin
          SetLength(Subs, 2);
          Subs[0] := PLATFORM; Subs[1] := 'noarch';
          For J := 0 To 1 Do
          Begin
            F := C.Dir + DIRSEP + Subs[J] + DIRSEP + 'repodata.json';
            If FileRead(F, T) Then ReadRepodata(T, C, K, Subs[J]);
          End;
        End;
      2 :
        Begin
          If FetchRemoteRepodata(C, T) Then
          Begin
            If Not ReadRepodata(T, C, K, 'noarch') Then
            Begin
              IndexErr := 'Canal ' + C.Name + ' : repodata invalide';
              Result := False;
            End;
          End
          Else Result := False;
        End;
    End;
    T := '';
  End;
  SetLength(NameOrd, IndexN);
  For K := 0 To IndexN - 1 Do NameOrd[K] := K;
  If IndexN > 1 Then SortNames(0, IndexN - 1);
End;

{ premiere position de Name dans NameOrd (-1 : absent) }
Function FindName(Const Name : AnsiString) : LongInt;
Var L, R, M : LongInt;
Begin
  L := 0; R := IndexN - 1;
  Result := -1;
  While L <= R Do
  Begin
    M := (L + R) Div 2;
    If Index[NameOrd[M]].Name < Name Then L := M + 1
    Else
    Begin
      If Index[NameOrd[M]].Name = Name Then Result := M;
      R := M - 1;
    End;
  End;
End;

{ le paquet P repond-il a la specification S ? }
Function SpecMatch(Const S : TSpec; Const P : TPkg) : Boolean;
Begin
  Result := False;
  If (S.Name <> '*') And (Pos('*', S.Name) = 0) And (LowerS(P.Name) <> S.Name) Then Exit;
  If (Pos('*', S.Name) > 0) And Not GlobMatch(S.Name, LowerS(P.Name)) Then Exit;
  If (S.Ver <> '') And Not VMatch(S.Ver, P.Version) Then Exit;
  If (S.Build <> '') And Not GlobMatch(S.Build, P.Build) Then Exit;
  If (S.Subdir <> '') And (S.Subdir <> P.Subdir) Then Exit;
  If (S.Chan <> '') And Not (SameText(S.Chan, P.ChanName) Or SameText(S.Chan, P.ChanUrl) Or
     SameText(ChanNameOfUrl(S.Chan), P.ChanName)) Then Exit;
  Result := True;
End;

{ ordre de preference : canal, version, build_number, date }
Function PkgBetter(Const A, B : TPkg) : Boolean;
Var C : LongInt;
Begin
  If A.Prio <> B.Prio Then
  Begin
    Result := A.Prio < B.Prio;
    Exit;
  End;
  C := VCmp(A.Version, B.Version);
  If C <> 0 Then
  Begin
    Result := C > 0;
    Exit;
  End;
  If A.BuildNum <> B.BuildNum Then
  Begin
    Result := A.BuildNum > B.BuildNum;
    Exit;
  End;
  If Length(A.TimeStamp) <> Length(B.TimeStamp) Then Result := Length(A.TimeStamp) > Length(B.TimeStamp)
  Else Result := A.TimeStamp > B.TimeStamp;
End;

{ paquets de l'index qui repondent a S, du meilleur au moins bon }
Function Candidates(Const S : TSpec) : TIntArr;
Var K, N, J, T : LongInt;
Begin
  SetLength(Result, 0);
  N := 0;
  If (S.Name = '*') Or (Pos('*', S.Name) > 0) Then
  Begin
    For K := 0 To IndexN - 1 Do
      If (Index[NameOrd[K]].Prio >= 0) And SpecMatch(S, Index[NameOrd[K]]) Then
      Begin
        SetLength(Result, N + 1);
        Result[N] := NameOrd[K];
        Inc(N);
      End;
    Exit;
  End;
  K := FindName(S.Name);
  If K < 0 Then
  Begin
    { noms en majuscules dans un repodata : recherche lente }
    For J := 0 To IndexN - 1 Do
      If (LowerS(Index[J].Name) = S.Name) And SpecMatch(S, Index[J]) Then
      Begin
        SetLength(Result, N + 1);
        Result[N] := J;
        Inc(N);
      End;
  End
  Else
    While (K < IndexN) And (Index[NameOrd[K]].Name = S.Name) Do
    Begin
      If SpecMatch(S, Index[NameOrd[K]]) Then
      Begin
        SetLength(Result, N + 1);
        Result[N] := NameOrd[K];
        Inc(N);
      End;
      Inc(K);
    End;
  { tri par insertion (peu de candidats) }
  For K := 1 To N - 1 Do
  Begin
    T := Result[K];
    J := K - 1;
    While (J >= 0) And PkgBetter(Index[T], Index[Result[J]]) Do
    Begin
      Result[J + 1] := Result[J];
      Dec(J);
    End;
    Result[J + 1] := T;
  End;
End;

{ ==================================================================== }
{ Partie 18 - Environnements, paquets installes (conda-meta), historique }
{ ==================================================================== }

Function EnvsDir : AnsiString;
Var L : TStrArr;
Begin
  L := CfgList('envs_dirs');
  If Length(L) > 0 Then Result := ToNative(L[0])
  Else Result := RootPrefix + DIRSEP + 'envs';
End;

Function PkgsDir : AnsiString;
Var L : TStrArr;
Begin
  L := CfgList('pkgs_dirs');
  If Length(L) > 0 Then Result := ToNative(L[0])
  Else Result := RootPrefix + DIRSEP + 'pkgs';
End;

Function IsEnv(Const P : AnsiString) : Boolean;
Begin
  Result := DirExists(P + DIRSEP + 'conda-meta');
End;

Function PrefixOfName(Const N : AnsiString) : AnsiString;
Begin
  If (N = 'base') Or (N = 'root') Then Result := RootPrefix
  Else Result := EnvsDir + DIRSEP + N;
End;

Function EnvNameOf(Const P : AnsiString) : AnsiString;
Begin
  If SamePath(P, RootPrefix) Then Result := 'base'
  Else If SamePath(DirName(P), EnvsDir) Then Result := BaseName(P)
  Else Result := '';
End;

{ nom a afficher : base, nom, ou chemin }
Function EnvLabel(Const P : AnsiString) : AnsiString;
Begin
  Result := EnvNameOf(P);
  If Result = '' Then Result := P;
End;

Function EnvsTxt : AnsiString;
Begin
  Result := RootPrefix + DIRSEP + 'environments.txt';
End;

{ environnements crees par -p ailleurs que dans envs }
Procedure RegisterEnv(Const P : AnsiString; Add : Boolean);
Var T : AnsiString; L, O : TStrArr; K : LongInt; Found : Boolean;
Begin
  If EnvNameOf(P) <> '' Then Exit;
  T := '';
  FileRead(EnvsTxt, T);
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  SetLength(O, 0);
  Found := False;
  For K := 0 To High(L) Do
  Begin
    If TrimS(L[K]) = '' Then Continue;
    If SamePath(L[K], P) Then
    Begin
      Found := True;
      If Not Add Then Continue;
    End;
    AddStr(O, L[K]);
  End;
  If Add And Not Found Then AddStr(O, P);
  T := JoinStr(O, #10);
  If T <> '' Then T := T + #10;
  FileWrite(EnvsTxt, T);
End;

Function ListEnvs : TStrArr;
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; T : AnsiString; L : TStrArr;
Begin
  SetLength(Result, 0);
  If IsEnv(RootPrefix) Then AddStr(Result, RootPrefix);
  If ListDir(EnvsDir, Names, Kinds) Then
  Begin
    { tri alphabetique }
    For K := 0 To High(Names) Do
      If (Kinds[K] = 2) And IsEnv(EnvsDir + DIRSEP + Names[K]) Then AddStr(Result, EnvsDir + DIRSEP + Names[K]);
  End;
  T := '';
  If FileRead(EnvsTxt, T) Then
  Begin
    L := SplitStr(ReplaceAll(T, #13, ''), #10);
    For K := 0 To High(L) Do
      If (TrimS(L[K]) <> '') And IsEnv(TrimS(L[K])) Then AddUnique(Result, TrimS(L[K]));
  End;
End;

Function ActivePrefix : AnsiString;
Begin
  Result := GetEnvVar('CONDA_PREFIX');
  If (Result <> '') And Not IsEnv(Result) Then Result := '';
End;

Var
  Installed : TPkgs;
  InstalledN : LongInt;

Procedure SortPkgs(Var A : TPkgs; N : LongInt);
Var K, J : LongInt; T : TPkg;
Begin
  For K := 1 To N - 1 Do
  Begin
    T := A[K];
    J := K - 1;
    While (J >= 0) And (LowerS(A[J].Name) > LowerS(T.Name)) Do
    Begin
      A[J + 1] := A[J];
      Dec(J);
    End;
    A[J + 1] := T;
  End;
End;

{ lit <prefix>\conda-meta\*.json }
Procedure LoadPrefix(Const Prefix : AnsiString; Var A : TPkgs; Var N : LongInt);
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; T, D : AnsiString; O : PJ; P : TPkg;
Begin
  N := 0;
  SetLength(A, 0);
  D := Prefix + DIRSEP + 'conda-meta';
  If Not ListDir(D, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
  Begin
    If (Kinds[K] <> 1) Or Not EndsWith(LowerS(Names[K]), '.json') Then Continue;
    T := '';
    If Not FileRead(D + DIRSEP + Names[K], T) Then Continue;
    O := JParse(T);
    If (O = Nil) Or (O^.K <> JOBJ) Then
    Begin
      JFree(O);
      Continue;
    End;
    ClearPkg(P);
    PkgFromJson(O, P);
    P.ChanUrl := JS(O, 'channel');
    P.ChanName := ChanNameOfUrl(P.ChanUrl);
    P.Url := JS(O, 'url');
    P.Files := JArrJoin(O, 'files');
    P.ReqSpec := JS(O, 'requested_spec');
    P.Prio := 1000;
    JFree(O);
    If P.Name = '' Then Continue;
    SetLength(A, N + 1);
    A[N] := P;
    Inc(N);
  End;
  SortPkgs(A, N);
End;

Function FindPkg(Const A : TPkgs; N : LongInt; Const Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To N - 1 Do
    If LowerS(A[K].Name) = LowerS(Name) Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ specifications demandees au fil de l'historique (update/remove specs) }
Function HistorySpecs(Const Prefix : AnsiString) : TStrArr;
Var T : AnsiString; L, S : TStrArr; K, J, I : LongInt; Sp : TSpec; Upd : Boolean;
Begin
  SetLength(Result, 0);
  T := '';
  If Not FileRead(Prefix + DIRSEP + 'conda-meta' + DIRSEP + 'history', T) Then Exit;
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  For K := 0 To High(L) Do
  Begin
    If StartsWith(L[K], '# update specs:') Then Upd := True
    Else If StartsWith(L[K], '# remove specs:') Then Upd := False
    Else Continue;
    S := ParsePyList(Copy(L[K], Pos(':', L[K]) + 1, Length(L[K])));
    For J := 0 To High(S) Do
    Begin
      Sp := ParseSpec(S[J]);
      If Not Sp.Ok Then Continue;
      For I := High(Result) DownTo 0 Do
        If ParseSpec(Result[I]).Name = Sp.Name Then
        Begin
          Result[I] := Result[High(Result)];
          SetLength(Result, Length(Result) - 1);
        End;
      If Upd Then AddStr(Result, S[J]);
    End;
  End;
End;

Procedure HistoryAppend(Const Prefix : AnsiString; Const Unl, Lnk, Upd, Rem : TStrArr);
Var T, F : AnsiString; K : LongInt;
Begin
  F := Prefix + DIRSEP + 'conda-meta' + DIRSEP + 'history';
  T := '';
  FileRead(F, T);
  T := T + '==> ' + NowStr + ' <==' + #10;
  T := T + '# cmd: ' + CmdLineText + #10;
  T := T + '# conda version: ' + CONDA_VERSION + #10;
  For K := 0 To High(Unl) Do T := T + '-' + Unl[K] + #10;
  For K := 0 To High(Lnk) Do T := T + '+' + Lnk[K] + #10;
  If Length(Upd) > 0 Then T := T + '# update specs: ' + PyList(Upd) + #10;
  If Length(Rem) > 0 Then T := T + '# remove specs: ' + PyList(Rem) + #10;
  FileWrite(F, T);
End;

{ ==================================================================== }
{ Partie 19 - Solveur                                                   }
{ ==================================================================== }
{ Recherche en profondeur avec retour arriere. File d'attente : les
  specifications demandees, puis celles de l'historique, puis un nom par
  paquet deja installe ; chaque paquet choisi y ajoute ses dependances.
  Pour un nom deja choisi, la specification doit etre satisfaite par le
  choix ; sinon on essaie les candidats du meilleur au moins bon (le
  paquet installe d'abord, sauf s'il est a mettre a jour). Les
  "constrains" (run_constrained) d'un paquet choisi s'appliquent aux
  autres. }

Const
  SOLVE_MAXSTEPS = 60000;

Var
  SQ : TStrArr;            { file des specifications }
  SQFrom : TStrArr;        { qui l'a demandee (message d'erreur) }
  SQN : LongInt;
  SelIdx : TIntArr;        { paquets choisis (indices dans Index) }
  SelN : LongInt;
  PrefName : TStrArr;      { paquet installe a garder si possible }
  PrefIdx : TIntArr;
  UpdNames : TStrArr;      { noms a mettre a jour ('*' : tous) }
  SolveSteps : LongInt;
  SolveConflict : AnsiString;
  SolveMissing : TStrArr;

Procedure SQPush(Const S, From : AnsiString);
Begin
  If SQN >= Length(SQ) Then
  Begin
    SetLength(SQ, SQN * 2 + 32);
    SetLength(SQFrom, SQN * 2 + 32);
  End;
  SQ[SQN] := S;
  SQFrom[SQN] := From;
  Inc(SQN);
End;

Function SelFind(Const Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To SelN - 1 Do
    If LowerS(Index[SelIdx[K]].Name) = Name Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ le candidat C respecte-t-il les constrains des paquets choisis, et les
  siens respectent-ils les choix deja faits ? }
Function ConstrainsOk(C : LongInt) : Boolean;
Var K, J, S : LongInt; L : TStrArr; Sp : TSpec;
Begin
  Result := True;
  For K := 0 To SelN - 1 Do
  Begin
    If Index[SelIdx[K]].Constrains = '' Then Continue;
    L := SplitStr(Index[SelIdx[K]].Constrains, #1);
    For J := 0 To High(L) Do
    Begin
      Sp := ParseSpec(L[J]);
      If Sp.Ok And (Sp.Name = LowerS(Index[C].Name)) And Not SpecMatch(Sp, Index[C]) Then
      Begin
        Result := False;
        Exit;
      End;
    End;
  End;
  If Index[C].Constrains = '' Then Exit;
  L := SplitStr(Index[C].Constrains, #1);
  For J := 0 To High(L) Do
  Begin
    Sp := ParseSpec(L[J]);
    If Not Sp.Ok Then Continue;
    S := SelFind(Sp.Name);
    If (S >= 0) And Not SpecMatch(Sp, Index[SelIdx[S]]) Then
    Begin
      Result := False;
      Exit;
    End;
  End;
End;

Function SolveFrom(QPos : LongInt) : Boolean;
Var Sp : TSpec; A, K, J, Save, Pref, T : LongInt; Cands : TIntArr; Deps : TStrArr; Upd : Boolean;
Begin
  Result := False;
  Inc(SolveSteps);
  If SolveSteps > SOLVE_MAXSTEPS Then Exit;
  If QPos >= SQN Then
  Begin
    Result := True;
    Exit;
  End;
  Sp := ParseSpec(SQ[QPos]);
  If Not Sp.Ok Then
  Begin
    Result := SolveFrom(QPos + 1);
    Exit;
  End;
  A := SelFind(Sp.Name);
  If A >= 0 Then
  Begin
    If SpecMatch(Sp, Index[SelIdx[A]]) Then Result := SolveFrom(QPos + 1)
    Else SolveConflict := SQ[QPos] + ' (' + SQFrom[QPos] + ') <-> ' + Dist(Index[SelIdx[A]]);
    Exit;
  End;
  Cands := Candidates(Sp);
  If Length(Cands) = 0 Then
  Begin
    AddUnique(SolveMissing, SQ[QPos] + #1 + SQFrom[QPos]);
    Exit;
  End;
  { paquet installe en premier, sauf mise a jour }
  Upd := (IndexStr(UpdNames, '*') >= 0) Or (IndexStr(UpdNames, Sp.Name) >= 0);
  If Not Upd Then
  Begin
    Pref := -1;
    For K := 0 To High(PrefName) Do If PrefName[K] = Sp.Name Then Pref := PrefIdx[K];
    If Pref >= 0 Then
      For K := 0 To High(Cands) Do
        If Cands[K] = Pref Then
        Begin
          T := Cands[K];
          For J := K DownTo 1 Do Cands[J] := Cands[J - 1];
          Cands[0] := T;
          Break;
        End;
  End;
  For K := 0 To High(Cands) Do
  Begin
    If Not ConstrainsOk(Cands[K]) Then Continue;
    Save := SQN;
    If SelN >= Length(SelIdx) Then SetLength(SelIdx, SelN * 2 + 16);
    SelIdx[SelN] := Cands[K];
    Inc(SelN);
    If Index[Cands[K]].Depends <> '' Then
    Begin
      Deps := SplitStr(Index[Cands[K]].Depends, #1);
      For J := 0 To High(Deps) Do SQPush(Deps[J], Dist(Index[Cands[K]]));
    End;
    If SolveFrom(QPos + 1) Then
    Begin
      Result := True;
      Exit;
    End;
    Dec(SelN);
    SQN := Save;
    If SolveSteps > SOLVE_MAXSTEPS Then Exit;
  End;
End;

{ ajoute a l'index les paquets installes qu'aucun canal actif ne fournit
  (ils restent possibles tels quels) et note les preferences }
Procedure PrepareInstalled;
Var K, J, F : LongInt; Added : Boolean;
Begin
  SetLength(PrefName, 0);
  SetLength(PrefIdx, 0);
  Added := False;
  For K := 0 To InstalledN - 1 Do
  Begin
    F := -1;
    J := FindName(LowerS(Installed[K].Name));
    If J >= 0 Then
      While (J < IndexN) And (Index[NameOrd[J]].Name = LowerS(Installed[K].Name)) Do
      Begin
        If (Index[NameOrd[J]].Version = Installed[K].Version) And (Index[NameOrd[J]].Build = Installed[K].Build) Then
        Begin
          F := NameOrd[J];
          Break;
        End;
        Inc(J);
      End;
    If F < 0 Then
    Begin
      IndexAdd(Installed[K]);
      F := IndexN - 1;
      Added := True;
    End;
    SetLength(PrefName, Length(PrefName) + 1);
    SetLength(PrefIdx, Length(PrefIdx) + 1);
    PrefName[High(PrefName)] := LowerS(Installed[K].Name);
    PrefIdx[High(PrefIdx)] := F;
  End;
  If Added Then
  Begin
    SetLength(NameOrd, IndexN);
    For K := 0 To IndexN - 1 Do NameOrd[K] := K;
    If IndexN > 1 Then SortNames(0, IndexN - 1);
  End;
End;

{ resout : Specs (demandees), Hist (historique), puis les noms installes }
Function Solve(Const Specs, Hist : TStrArr) : Boolean;
Var K : LongInt; Names : TStrArr; Sp : TSpec;
Begin
  SQN := 0; SelN := 0;
  SetLength(SQ, 0); SetLength(SQFrom, 0); SetLength(SelIdx, 0);
  SolveSteps := 0;
  SolveConflict := '';
  SetLength(SolveMissing, 0);
  SetLength(Names, 0);
  For K := 0 To High(Specs) Do
  Begin
    SQPush(Specs[K], 'demand'#130);
    AddStr(Names, ParseSpec(Specs[K]).Name);
  End;
  For K := 0 To High(Hist) Do
  Begin
    Sp := ParseSpec(Hist[K]);
    If IndexStr(Names, Sp.Name) >= 0 Then Continue;
    { un paquet demande autrefois mais retire depuis n'est plus exige }
    If FindPkg(Installed, InstalledN, Sp.Name) < 0 Then Continue;
    SQPush(Hist[K], 'historique');
    AddStr(Names, Sp.Name);
  End;
  For K := 0 To InstalledN - 1 Do
    If IndexStr(Names, LowerS(Installed[K].Name)) < 0 Then SQPush(LowerS(Installed[K].Name), 'install'#130);
  Result := SolveFrom(0);
End;

{ ==================================================================== }
{ Partie 20 - Erreurs, confirmation                                     }
{ ==================================================================== }

Var
  ExitCode0 : LongInt;

{ erreur a la facon de conda : "NomErreur: message" (ou JSON) ; Msg est
  deja en page de code 850 }
Procedure CondaError(Const Name, Msg : AnsiString);
Var O : PJ;
Begin
  ExitCode0 := 1;
  If JsonOut Then
  Begin
    O := JObjV;
    JSetS(O, 'caused_by', 'None');
    JSetS(O, 'error', Name + ': ' + Msg);
    JSetS(O, 'exception_name', Name);
    JSetS(O, 'exception_type', '<class ''conda.exceptions.' + Name + '''>');
    JSetS(O, 'message', Msg);
    EmitRaw(JStringify(O, '  '));
    JFree(O);
    Exit;
  End;
  ErrSay('');
  ErrSay(Name + ': ' + Msg);
  ErrSay('');
End;

Procedure EnvNotFound(Const N : AnsiString);
Begin
  CondaError('EnvironmentNameNotFound', 'Environnement conda introuvable : ' + N + #10 +
    'La commande `conda info --envs` donne la liste des environnements.');
End;

{ Proceed ([y]/n)? ; False : refus (CondaSystemExit) }
Function Confirm : Boolean;
Var L : AnsiString;
Begin
  Result := True;
  If AssumeYes Or JsonOut Then Exit;
  OutRaw(1, #10 + 'Continuer ([y]/n) ? ');
  L := '';
  If Not ReadStdLine(L) Then
  Begin
    Result := False;
    L := 'n';
  End;
  L := LowerS(TrimS(L));
  If (L = '') Or (L = 'y') Or (L = 'yes') Or (L = 'o') Or (L = 'oui') Then
  Begin
    OutRaw(1, #10);
    Exit;
  End;
  Result := False;
  OutRaw(1, #10);
  ErrSay('');
  ErrSay('CondaSystemExit: Abandon.');
  ErrSay('');
  ExitCode0 := 1;
End;

{ ==================================================================== }
{ Partie 21 - Cache des paquets, liaison et deliaison                   }
{ ==================================================================== }

{ texte JSON d'un enregistrement du repodata (repodata_record.json, --json) }
Function PkgJson(Const P : TPkg; Full : Boolean) : PJ;
Var A : PJ; L : TStrArr; K : LongInt;
Begin
  Result := JObjV;
  JSetS(Result, 'build', P.Build);
  JSet(Result, 'build_number', JNumV(IStr(P.BuildNum)));
  JSetS(Result, 'channel', P.ChanUrl + '/' + P.Subdir);
  A := JArrV;
  If P.Constrains <> '' Then
  Begin
    L := SplitStr(P.Constrains, #1);
    For K := 0 To High(L) Do JAdd(A, JStrV(L[K]));
  End;
  JSet(Result, 'constrains', A);
  A := JArrV;
  If P.Depends <> '' Then
  Begin
    L := SplitStr(P.Depends, #1);
    For K := 0 To High(L) Do JAdd(A, JStrV(L[K]));
  End;
  JSet(Result, 'depends', A);
  JSetS(Result, 'fn', P.Fn);
  If P.License <> '' Then JSetS(Result, 'license', P.License);
  JSetS(Result, 'md5', P.Md5);
  JSetS(Result, 'name', P.Name);
  If P.Noarch <> '' Then JSetS(Result, 'noarch', P.Noarch);
  JSetS(Result, 'sha256', P.Sha256);
  JSet(Result, 'size', JNumV(IStr(P.Size)));
  JSetS(Result, 'subdir', P.Subdir);
  If Full And (P.Summary <> '') Then JSetS(Result, 'summary', P.Summary);
  If P.TimeStamp <> '' Then JSet(Result, 'timestamp', JNumV(P.TimeStamp));
  JSetS(Result, 'url', P.Url);
  JSetS(Result, 'version', P.Version);
End;

{ entree "LINK"/"UNLINK" de --json (comme conda) }
Function PkgActJson(Const P : TPkg) : PJ;
Begin
  Result := JObjV;
  JSetS(Result, 'base_url', P.ChanUrl);
  JSet(Result, 'build_number', JNumV(IStr(P.BuildNum)));
  JSetS(Result, 'build_string', P.Build);
  JSetS(Result, 'channel', P.ChanName);
  JSetS(Result, 'dist_name', Dist(P));
  JSetS(Result, 'name', P.Name);
  JSetS(Result, 'platform', P.Subdir);
  JSetS(Result, 'version', P.Version);
End;

Function ExtractedDir(Const P : TPkg) : AnsiString;
Begin
  Result := PkgsDir + DIRSEP + Dist(P);
End;

Function IsCached(Const P : TPkg) : Boolean;
Begin
  Result := FileExists(ExtractedDir(P) + DIRSEP + 'info' + DIRSEP + 'repodata_record.json');
End;

Var
  FetchErr : AnsiString;

{ met le paquet dans le cache (pkgs\<nom-version-build>) : lecture ou
  telechargement de l'archive, controle SHA-256, bzip2, tar }
Function FetchExtract(Const P : TPkg) : Boolean;
Var Raw, T, D, F, H : AnsiString; R : THttpResp; Hd, Files : TStrArr; O : PJ;
Begin
  Result := False;
  FetchErr := '';
  D := ExtractedDir(P);
  If IsCached(P) Then
  Begin
    Result := True;
    Exit;
  End;
  Raw := '';
  If (P.Src = '') And (P.Prio = 1000) Then
  Begin
    FetchErr := 'archive de ' + Dist(P) + ' introuvable (canal absent)';
    Exit;
  End;
  If StartsWith(P.Src, 'http://') Or StartsWith(P.Src, 'https://') Then
  Begin
    F := PkgsDir + DIRSEP + P.Fn;
    If Not FileRead(F, Raw) Then
    Begin
      SetLength(Hd, 0);
      R := HttpDo('GET', P.Src, Hd, '');
      If (R.ErrCode <> '') Or (R.Status <> 200) Then
      Begin
        If R.ErrCode <> '' Then FetchErr := R.Err Else FetchErr := 'HTTP ' + IStr(R.Status);
        FetchErr := 'CondaHTTPError: ' + FetchErr + ' pour l''adresse <' + P.Src + '>';
        Exit;
      End;
      Raw := R.Body;
      MakeDirs(PkgsDir);
      FileWrite(F, Raw);
    End;
  End
  Else If Not FileRead(P.Src, Raw) Then
  Begin
    FetchErr := 'archive illisible : ' + P.Src;
    Exit;
  End;
  If P.Sha256 <> '' Then
  Begin
    H := Sha256Hex(Raw);
    If LowerS(H) <> LowerS(P.Sha256) Then
    Begin
      FetchErr := 'ChecksumMismatchError: somme SHA-256 incorrecte pour ' + P.Fn + #10 +
        '  attendue : ' + P.Sha256 + #10 + '  obtenue  : ' + H;
      Exit;
    End;
  End;
  If EndsWith(LowerS(P.Fn), '.conda') Then
  Begin
    FetchErr := 'format .conda non pris en charge : ' + P.Fn;
    Exit;
  End;
  T := '';
  If Not BzDecompress(Raw, T) Then
  Begin
    FetchErr := 'archive ' + P.Fn + ' illisible (bzip2 : ' + BzErr + ')';
    Exit;
  End;
  Raw := '';
  If DirExists(D) Then RemoveTree(D);
  If Not TarExtractAll(T, D, Files) Then
  Begin
    FetchErr := 'archive ' + P.Fn + ' illisible (tar)';
    Exit;
  End;
  T := '';
  O := PkgJson(P, False);
  FileWrite(D + DIRSEP + 'info' + DIRSEP + 'repodata_record.json', JStringify(O, '  '));
  JFree(O);
  Result := True;
End;

{ chemin dans l'environnement d'un fichier d'un paquet noarch: python }
Function MapNoarch(Const P : TPkg; Const Path : AnsiString) : AnsiString;
Begin
  Result := Path;
  If P.Noarch <> 'python' Then Exit;
  If StartsWith(Path, 'site-packages/') Then Result := 'Lib/site-packages/' + Copy(Path, 15, Length(Path))
  Else If StartsWith(Path, 'python-scripts/') Then Result := 'Scripts/' + Copy(Path, 16, Length(Path));
End;

Function IsOurPython(Const P : TPkg) : Boolean;
Begin
  Result := (LowerS(P.Name) = 'python') And (Pos('os2zero', P.Build) > 0);
End;

Var
  LinkErr : AnsiString;

{ copie les fichiers du paquet du cache dans l'environnement et ecrit
  conda-meta\<nom-version-build>.json }
Function LinkPkg(Const Prefix : AnsiString; Const P : TPkg) : Boolean;
Var D, T, Src, Dst, Rel, Ph, Mode, Data : AnsiString; O, PJs, PArr, E, Meta, FilesA, PD, PDA, Lk : PJ;
    K : LongInt; L : TStrArr;
Begin
  Result := False;
  LinkErr := '';
  D := ExtractedDir(P);
  FilesA := JArrV;
  PDA := JArrV;
  T := '';
  PJs := Nil;
  If FileRead(D + DIRSEP + 'info' + DIRSEP + 'paths.json', T) Then PJs := JParse(T);
  PArr := Nil;
  If PJs <> Nil Then PArr := JGet(PJs, 'paths');
  If (PArr <> Nil) And (PArr^.K = JARR) Then
  Begin
    For K := 0 To PArr^.N - 1 Do
    Begin
      E := PArr^.Vals[K];
      Rel := JS(E, '_path');
      If Rel = '' Then Continue;
      Src := D + DIRSEP + ToNative(Rel);
      Dst := Prefix + DIRSEP + ToNative(MapNoarch(P, Rel));
      MakeDirs(DirName(Dst));
      Ph := JS(E, 'prefix_placeholder');
      If Ph <> '' Then
      Begin
        Mode := JS(E, 'file_mode');
        Data := '';
        If (Mode <> 'binary') And FileRead(Src, Data) Then
        Begin
          Data := ReplaceAll(Data, Ph, Prefix);
          If Not FileWrite(Dst, Data) Then LinkErr := Dst;
        End
        Else If Not CopyFile(Src, Dst) Then LinkErr := Dst;
      End
      Else If Not CopyFile(Src, Dst) Then LinkErr := Dst;
      If LinkErr <> '' Then
      Begin
        LinkErr := 'copie impossible : ' + LinkErr;
        JFree(PJs); JFree(FilesA); JFree(PDA);
        Exit;
      End;
      JAdd(FilesA, JStrV(MapNoarch(P, Rel)));
      O := JObjV;
      JSetS(O, '_path', MapNoarch(P, Rel));
      JSetS(O, 'path_type', 'hardlink');
      If JS(E, 'sha256') <> '' Then JSetS(O, 'sha256', JS(E, 'sha256'));
      If JS(E, 'size_in_bytes') <> '' Then JSet(O, 'size_in_bytes', JNumV(JS(E, 'size_in_bytes')));
      JAdd(PDA, O);
    End;
  End
  Else
  Begin
    { ancien format : info\files }
    T := '';
    If FileRead(D + DIRSEP + 'info' + DIRSEP + 'files', T) Then
    Begin
      L := SplitStr(ReplaceAll(T, #13, ''), #10);
      For K := 0 To High(L) Do
      Begin
        Rel := TrimS(L[K]);
        If Rel = '' Then Continue;
        Src := D + DIRSEP + ToNative(Rel);
        Dst := Prefix + DIRSEP + ToNative(MapNoarch(P, Rel));
        MakeDirs(DirName(Dst));
        If Not CopyFile(Src, Dst) Then
        Begin
          LinkErr := 'copie impossible : ' + Dst;
          JFree(PJs); JFree(FilesA); JFree(PDA);
          Exit;
        End;
        JAdd(FilesA, JStrV(MapNoarch(P, Rel)));
        O := JObjV;
        JSetS(O, '_path', MapNoarch(P, Rel));
        JSetS(O, 'path_type', 'hardlink');
        JAdd(PDA, O);
      End;
    End;
  End;
  JFree(PJs);
  { le python d'OS2-Zero : lanceur <env>\python.exe }
  If IsOurPython(P) Then
  Begin
{$IFDEF OS2PC}
    Rel := 'python.exe';
{$ELSE}
    Rel := 'python';
{$ENDIF}
    Dst := Prefix + DIRSEP + Rel;
    MakeDirs(Prefix + DIRSEP + 'Lib' + DIRSEP + 'site-packages');
    MakeDirs(Prefix + DIRSEP + 'Scripts');
    If Not CopyFile(ExePath, Dst) Then
    Begin
      LinkErr := 'copie impossible : ' + Dst;
      JFree(FilesA); JFree(PDA);
      Exit;
    End;
    MakeExecutable(Dst);
    JAdd(FilesA, JStrV(Rel));
    O := JObjV;
    JSetS(O, '_path', Rel);
    JSetS(O, 'path_type', 'hardlink');
    JAdd(PDA, O);
  End;
  { conda-meta }
  Meta := PkgJson(P, False);
  JDel(Meta, 'summary');
  JSetS(Meta, 'extracted_package_dir', D);
  JSet(Meta, 'files', FilesA);
  Lk := JObjV;
  JSetS(Lk, 'source', D);
  JSet(Lk, 'type', JNumV('3'));
  JSet(Meta, 'link', Lk);
  If StartsWith(P.Src, 'http') Then JSetS(Meta, 'package_tarball_full_path', PkgsDir + DIRSEP + P.Fn)
  Else JSetS(Meta, 'package_tarball_full_path', P.Src);
  PD := JObjV;
  JSet(PD, 'paths', PDA);
  JSet(PD, 'paths_version', JNumV('1'));
  JSet(Meta, 'paths_data', PD);
  JSetS(Meta, 'requested_spec', P.ReqSpec);
  If P.ReqSpec = '' Then JSetS(Meta, 'requested_spec', 'None');
  MakeDirs(Prefix + DIRSEP + 'conda-meta');
  Result := FileWrite(Prefix + DIRSEP + 'conda-meta' + DIRSEP + Dist(P) + '.json', JStringify(Meta, '  ') + #10);
  If Not Result Then LinkErr := 'conda-meta : ' + Prefix + DIRSEP + 'conda-meta' + DIRSEP + Dist(P) + '.json';
  JFree(Meta);
End;

{ retire les fichiers d'un paquet installe, les __pycache__ et les
  repertoires devenus vides }
Function UnlinkPkg(Const Prefix : AnsiString; Const P : TPkg) : Boolean;
Var L, Dirs : TStrArr; K, J : LongInt; F, D : AnsiString;
Begin
  SetLength(Dirs, 0);
  If P.Files <> '' Then
  Begin
    L := SplitStr(P.Files, #1);
    For K := 0 To High(L) Do
    Begin
      If L[K] = '' Then Continue;
      F := Prefix + DIRSEP + ToNative(L[K]);
      RemoveFile(F);
      D := DirName(F);
      While (Length(D) > Length(Prefix)) And (IndexStr(Dirs, D) < 0) Do
      Begin
        AddStr(Dirs, D);
        D := DirName(D);
      End;
    End;
  End;
  { du plus profond au moins profond }
  For K := 0 To High(Dirs) - 1 Do
    For J := K + 1 To High(Dirs) Do
      If Length(Dirs[J]) > Length(Dirs[K]) Then
      Begin
        D := Dirs[K]; Dirs[K] := Dirs[J]; Dirs[J] := D;
      End;
  For K := 0 To High(Dirs) Do
  Begin
    If DirExists(Dirs[K] + DIRSEP + '__pycache__') Then RemoveTree(Dirs[K] + DIRSEP + '__pycache__');
    RemoveDir(Dirs[K]);
  End;
  Result := RemoveFile(Prefix + DIRSEP + 'conda-meta' + DIRSEP + Dist(P) + '.json');
End;

{ ==================================================================== }
{ Partie 22 - Plan et execution d'une transaction                       }
{ ==================================================================== }

Function ChanSub(Const P : TPkg) : AnsiString;
Begin
  Result := P.ChanName + '/' + P.Subdir + '::' + Dist(P);
End;

Procedure ShowList(Const Title : AnsiString; Const L : TStrArr);
Var K, J : LongInt; S : TStrArr; T : AnsiString;
Begin
  If Length(L) = 0 Then Exit;
  SetLength(S, Length(L));
  For K := 0 To High(L) Do S[K] := L[K];
  For K := 1 To High(S) Do
  Begin
    T := S[K];
    J := K - 1;
    While (J >= 0) And (LowerS(S[J]) > LowerS(T)) Do
    Begin
      S[J + 1] := S[J];
      Dec(J);
    End;
    S[J + 1] := T;
  End;
  Say('');
  Say(Title);
  Say('');
  For K := 0 To High(S) Do Emit('  ' + S[K]);
End;

Procedure ActivationHint(Const Prefix : AnsiString);
Var N : AnsiString;
Begin
  N := EnvNameOf(Prefix);
  If N = '' Then N := Prefix;
  Say('#');
  Say('# Pour activer cet environnement :');
  Say('#');
  Say('#     $ conda activate ' + N);
  Say('#');
  Say('# Pour d'#130'sactiver l''environnement actif :');
  Say('#');
  Say('#     $ conda deactivate');
  Say('');
End;

{ Lnk : a installer (index) ; Unl : a retirer (installes) ; Specs : les
  specifications ajoutees ; Rem : retirees. Rend False si abandon/erreur. }
Function RunTransaction(Const Prefix : AnsiString; Var Lnk : TPkgs; LnkN : LongInt; Var Unl : TPkgs; UnlN : LongInt;
  Const Specs, Rem : TStrArr; IsCreate : Boolean) : Boolean;
Var K, J, C : LongInt; NewL, RemL, UpdL, DownL, SupL, Hist1, Hist2 : TStrArr; Found : Boolean;
    O, A, Act : PJ; Tot : LongInt; S : AnsiString;
Begin
  Result := False;
  SetLength(NewL, 0); SetLength(RemL, 0); SetLength(UpdL, 0); SetLength(DownL, 0); SetLength(SupL, 0);
  For K := 0 To LnkN - 1 Do
  Begin
    Found := False;
    For J := 0 To UnlN - 1 Do
      If LowerS(Unl[J].Name) = LowerS(Lnk[K].Name) Then
      Begin
        Found := True;
        C := VCmp(Lnk[K].Version, Unl[J].Version);
        S := PadR(Lnk[K].Name, 19) + Unl[J].Version + '-' + Unl[J].Build + ' --> ' + Lnk[K].Version + '-' + Lnk[K].Build;
        If Unl[J].ChanName <> Lnk[K].ChanName Then
          S := PadR(Lnk[K].Name, 19) + Unl[J].ChanName + '::' + Dist(Unl[J]) + ' --> ' + ChanSub(Lnk[K]);
        If C > 0 Then AddStr(UpdL, S)
        Else If C < 0 Then AddStr(DownL, S)
        Else If Lnk[K].BuildNum >= Unl[J].BuildNum Then AddStr(SupL, S)
        Else AddStr(DownL, S);
      End;
    If Not Found Then AddStr(NewL, PadR(Lnk[K].Name, 19) + ChanSub(Lnk[K]));
  End;
  For J := 0 To UnlN - 1 Do
  Begin
    Found := False;
    For K := 0 To LnkN - 1 Do If LowerS(Unl[J].Name) = LowerS(Lnk[K].Name) Then Found := True;
    If Not Found Then AddStr(RemL, Dist(Unl[J]));
  End;
  If Not JsonOut Then
  Begin
    Say('');
    Say('## Plan des paquets ##');
    Say('');
    Say('  emplacement de l''environnement : ' + Prefix);
    Say('');
    If Length(Specs) > 0 Then
    Begin
      Say('  sp'#130'cifications ajout'#130'es ou mises '#133' jour :');
      For K := 0 To High(Specs) Do Say('    - ' + Specs[K]);
      Say('');
    End;
    If Length(Rem) > 0 Then
    Begin
      Say('  sp'#130'cifications retir'#130'es :');
      For K := 0 To High(Rem) Do Say('    - ' + Rem[K]);
      Say('');
    End;
    { paquets a telecharger }
    Tot := 0;
    J := 0;
    For K := 0 To LnkN - 1 Do
      If Not IsCached(Lnk[K]) And (StartsWith(Lnk[K].Src, 'http')) Then Inc(J);
    If J > 0 Then
    Begin
      Say('');
      Say('Les paquets suivants seront t'#130'l'#130'charg'#130's :');
      Say('');
      Say('    paquet                     |            build');
      Say('    ---------------------------|-----------------');
      For K := 0 To LnkN - 1 Do
        If Not IsCached(Lnk[K]) And (StartsWith(Lnk[K].Src, 'http')) Then
        Begin
          Emit('    ' + PadR(Lnk[K].Name + '-' + Lnk[K].Version, 27) + '|' + PadL(Lnk[K].Build, 17) +
            PadL(HumanSize(Lnk[K].Size), 15) + '  ' + Lnk[K].ChanName);
          Tot := Tot + Lnk[K].Size;
        End;
      Say('    ------------------------------------------------------------');
      Say(PadL('Total :', 46) + PadL(HumanSize(Tot), 15));
      Say('');
    End;
    If Not Quiet Then
    Begin
      ShowList('Les NOUVEAUX paquets suivants seront INSTALL'#144'S :', NewL);
      ShowList('Les paquets suivants seront SUPPRIM'#144'S :', RemL);
      ShowList('Les paquets suivants seront ACTUALIS'#144'S :', UpdL);
      ShowList('Les paquets suivants seront REMPLAC'#144'S par d''autres builds :', SupL);
      ShowList('Les paquets suivants seront R'#144'TROGRAD'#144'S :', DownL);
    End;
    Say('');
  End;
  If DryRun Then
  Begin
    If JsonOut Then
    Begin
      O := JObjV;
      Act := JObjV;
      A := JArrV;
      For K := 0 To LnkN - 1 Do JAdd(A, PkgActJson(Lnk[K]));
      JSet(Act, 'LINK', A);
      JSetS(Act, 'PREFIX', Prefix);
      A := JArrV;
      For K := 0 To UnlN - 1 Do JAdd(A, PkgActJson(Unl[K]));
      JSet(Act, 'UNLINK', A);
      JSet(O, 'actions', Act);
      JSet(O, 'dry_run', JBoolV(True));
      JSetS(O, 'prefix', Prefix);
      JSet(O, 'success', JBoolV(True));
      EmitRaw(JStringify(O, '  '));
      JFree(O);
    End
    Else Say('DryRunExit: Essai '#133' blanc (--dry-run) : rien n''a '#130't'#130' modifi'#130'.');
    Result := True;
    Exit;
  End;
  If Not Confirm Then Exit;
  { telechargement et extraction }
  If LnkN > 0 Then
  Begin
    Say('');
    Say('T'#130'l'#130'chargement et extraction des paquets :');
  End;
  For K := 0 To LnkN - 1 Do
  Begin
    If Not FetchExtract(Lnk[K]) Then
    Begin
      CondaError('CondaError', FetchErr);
      Exit;
    End;
    If Not JsonOut And Not Quiet Then
      Emit(PadR(Lnk[K].Name + '-' + Lnk[K].Version, 21) + '| ' + PadR(HumanSize(Lnk[K].Size), 9) + ' | ' +
        RepStr('#', 30) + ' | 100%');
  End;
  If LnkN > 0 Then Say('');
  Say('Pr'#130'paration de la transaction : termin'#130'e');
  Say('V'#130'rification de la transaction : termin'#130'e');
  SayN('Ex'#130'cution de la transaction : ');
  MakeDirs(Prefix + DIRSEP + 'conda-meta');
  SetLength(Hist1, 0);
  SetLength(Hist2, 0);
  For K := 0 To UnlN - 1 Do
  Begin
    UnlinkPkg(Prefix, Unl[K]);
    AddStr(Hist1, Unl[K].ChanName + '::' + Dist(Unl[K]));
  End;
  For K := 0 To LnkN - 1 Do
  Begin
    If Not LinkPkg(Prefix, Lnk[K]) Then
    Begin
      If Not JsonOut Then OutRaw(1, 'ERREUR' + #10);
      CondaError('LinkError', LinkErr);
      Exit;
    End;
    AddStr(Hist2, Lnk[K].ChanName + '::' + Dist(Lnk[K]));
  End;
  HistoryAppend(Prefix, Hist1, Hist2, Specs, Rem);
  Say('termin'#130'e');
  If JsonOut Then
  Begin
    O := JObjV;
    Act := JObjV;
    A := JArrV;
    For K := 0 To LnkN - 1 Do JAdd(A, PkgActJson(Lnk[K]));
    JSet(Act, 'LINK', A);
    JSetS(Act, 'PREFIX', Prefix);
    A := JArrV;
    For K := 0 To UnlN - 1 Do JAdd(A, PkgActJson(Unl[K]));
    JSet(Act, 'UNLINK', A);
    JSet(O, 'actions', Act);
    JSetS(O, 'prefix', Prefix);
    JSet(O, 'success', JBoolV(True));
    EmitRaw(JStringify(O, '  '));
    JFree(O);
  End;
  If IsCreate Then ActivationHint(Prefix);
  Result := True;
End;

{ ==================================================================== }
{ Partie 23 - Options de la ligne de commande                           }
{ ==================================================================== }

Var
  OPos, OKeys, OVals : TStrArr;

{ Alias : '|-n:--name|-y:--yes|' ; WithVal : '|--name|--prefix|' ;
  StopAtPos : le premier argument positionnel termine les options
  (conda run) }
Procedure ParseOpts(Const A : TStrArr; From : LongInt; Const Alias, WithVal : AnsiString; StopAtPos : Boolean);
Var K, P : LongInt; S, Key, Val : AnsiString; Rest : Boolean;
Begin
  SetLength(OPos, 0); SetLength(OKeys, 0); SetLength(OVals, 0);
  Rest := False;
  K := From;
  While K <= High(A) Do
  Begin
    S := A[K];
    Inc(K);
    If Rest Then
    Begin
      AddStr(OPos, S);
      Continue;
    End;
    If S = '--' Then
    Begin
      Rest := True;
      Continue;
    End;
    If (Length(S) > 1) And (S[1] = '-') And Not (S[2] In ['0'..'9']) Then
    Begin
      Key := S; Val := '';
      P := Pos('=', S);
      If StartsWith(S, '--') And (P > 0) Then
      Begin
        Key := Copy(S, 1, P - 1);
        Val := Copy(S, P + 1, Length(S));
        AddStr(OKeys, Key);
        AddStr(OVals, Val);
        Continue;
      End;
      P := Pos('|' + Key + ':', Alias);
      If P > 0 Then
      Begin
        Key := Copy(Alias, P + Length(Key) + 2, Length(Alias));
        Key := Copy(Key, 1, Pos('|', Key) - 1);
      End;
      If Pos('|' + Key + '|', WithVal) > 0 Then
      Begin
        If K <= High(A) Then
        Begin
          Val := A[K];
          Inc(K);
        End;
      End;
      AddStr(OKeys, Key);
      AddStr(OVals, Val);
    End
    Else
    Begin
      AddStr(OPos, S);
      If StopAtPos Then Rest := True;
    End;
  End;
End;

Function CopyArr(Const A : TStrArr) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, Length(A));
  For K := 0 To High(A) Do Result[K] := A[K];
End;

Function OptHas(Const Key : AnsiString) : Boolean;
Begin
  Result := IndexStr(OKeys, Key) >= 0;
End;

Function OptVal(Const Key : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(OKeys) Do If OKeys[K] = Key Then Result := OVals[K];
End;

Function OptAll(Const Key : AnsiString) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(OKeys) Do If OKeys[K] = Key Then AddStr(Result, OVals[K]);
End;

Const
  COMMON_ALIAS = '|-n:--name|-p:--prefix|-c:--channel|-y:--yes|-q:--quiet|-d:--dry-run|-h:--help|-f:--file|-e:--export|-v:--verbose|';
  COMMON_VAL = '|--name|--prefix|--channel|--file|--clone|--cwd|';

{ options communes apres ParseOpts }
Procedure CommonFlags;
Begin
  JsonOut := OptHas('--json');
  Quiet := OptHas('--quiet');
  If OptHas('--yes') Then AssumeYes := True;
  DryRun := OptHas('--dry-run');
  CmdChannels := OptAll('--channel');
  OverrideChannels := OptHas('--override-channels');
End;

{ environnement vise : -n, -p, sinon l'environnement actif, sinon base }
Function TargetPrefix : AnsiString;
Begin
  If OptHas('--name') Then Result := PrefixOfName(OptVal('--name'))
  Else If OptHas('--prefix') Then Result := NormPath(PathResolve(GetCwd, ToNative(OptVal('--prefix'))))
  Else
  Begin
    Result := ActivePrefix;
    If Result = '' Then Result := RootPrefix;
  End;
  While (Length(Result) > 3) And IsSep(Result[Length(Result)]) Do Delete(Result, Length(Result), 1);
End;

Function NoTarget : Boolean;
Begin
  Result := Not OptHas('--name') And Not OptHas('--prefix');
End;

{ specifications d'un fichier (--file) : une par ligne, # commentaires,
  @EXPLICIT et adresses d'archives (conda list --explicit) }
Function SpecsFromFile(Const F : AnsiString; Var Specs : TStrArr) : Boolean;
Var T, L, B : AnsiString; Lines, Parts : TStrArr; K, N, J : LongInt;
Begin
  Result := False;
  T := '';
  If Not FileRead(F, T) Then Exit;
  Lines := SplitStr(ReplaceAll(T, #13, ''), #10);
  For K := 0 To High(Lines) Do
  Begin
    L := TrimS(StripComment(Lines[K]));
    If (L = '') Or (L[1] = '@') Then Continue;
    If (Pos('://', L) > 0) And (EndsWith(L, '.tar.bz2') Or EndsWith(L, '.conda')) Then
    Begin
      B := L;
      While Pos('/', B) > 0 Do Delete(B, 1, Pos('/', B));
      If EndsWith(B, '.tar.bz2') Then B := Copy(B, 1, Length(B) - 8) Else B := Copy(B, 1, Length(B) - 6);
      Parts := SplitStr(B, '-');
      N := Length(Parts);
      If N >= 3 Then
      Begin
        L := Parts[0];
        For J := 1 To N - 3 Do L := L + '-' + Parts[J];
        L := L + '=' + Parts[N - 2] + '=' + Parts[N - 1];
      End;
    End;
    AddStr(Specs, L);
  End;
  Result := True;
End;

{ ==================================================================== }
{ Partie 24 - Commandes : info, list, search                            }
{ ==================================================================== }

Function PyVersionFull : AnsiString;
Begin
  Result := PY_VERSION + '.final.0';
End;

Procedure ShowChannelsHeader(Const L : TChans);
Var K : LongInt;
Begin
  Say('Canaux :');
  For K := 0 To High(L) Do Say(' - ' + L[K].Name);
  Say('Plate-forme : ' + PLATFORM);
End;

Function ChannelUrls(Const L : TChans) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(L) Do
  Begin
    If L[K].Kind <> 2 Then AddStr(Result, L[K].Url + '/' + PLATFORM);
    AddStr(Result, L[K].Url + '/noarch');
  End;
End;

Procedure CmdEnvList;
Var L : TStrArr; K : LongInt; O, A : PJ; Act, Mark : AnsiString;
Begin
  L := ListEnvs;
  Act := ActivePrefix;
  If JsonOut Then
  Begin
    O := JObjV;
    A := JArrV;
    For K := 0 To High(L) Do JAdd(A, JStrV(L[K]));
    JSet(O, 'envs', A);
    EmitJson(JStringify(O, '  '));
    JFree(O);
    Exit;
  End;
  Emit('# environnements conda :');
  Emit('#');
  For K := 0 To High(L) Do
  Begin
    If (Act <> '') And SamePath(L[K], Act) Then Mark := '*' Else Mark := ' ';
    Emit(PadR(EnvNameOf(L[K]), 22) + Mark + '  ' + L[K]);
  End;
  Emit('');
End;

Function Lbl(Const S : AnsiString) : AnsiString;
Begin
  Result := PadL(S, 24) + ' : ';
End;

Procedure CmdInfo(Const A : TStrArr);
Var O, Arr : PJ; L : TChans; U, E : TStrArr; K : LongInt; Act, ActName, W : AnsiString;
Begin
  ParseOpts(A, 1, COMMON_ALIAS + '-e:--envs|-a:--all|-s:--system|-b:--base|', COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  If OptHas('--help') Then Exit;
  If OptHas('--envs') Then
  Begin
    CmdEnvList;
    Exit;
  End;
  If OptHas('--base') Then
  Begin
    If JsonOut Then EmitRaw('{' + #10 + '  "root_prefix": ' + JQuote(RootPrefix) + #10 + '}')
    Else Emit(RootPrefix);
    Exit;
  End;
  L := ActiveChannels;
  U := ChannelUrls(L);
  Act := ActivePrefix;
  If Act <> '' Then ActName := EnvLabel(Act) Else ActName := 'None';
  If RootWritable Then W := '(accessible en '#130'criture)' Else W := '(lecture seule)';
  If JsonOut Then
  Begin
    O := JObjV;
    If Act <> '' Then JSetS(O, 'active_prefix', Act) Else JSet(O, 'active_prefix', JNew(JNULL));
    If Act <> '' Then JSetS(O, 'active_prefix_name', ActName) Else JSet(O, 'active_prefix_name', JNew(JNULL));
    Arr := JArrV;
    For K := 0 To High(U) Do JAdd(Arr, JStrV(U[K]));
    JSet(O, 'channels', Arr);
    JSetS(O, 'conda_build_version', 'not installed');
    JSetS(O, 'conda_version', CONDA_VERSION);
    If Act <> '' Then JSetS(O, 'default_prefix', Act) Else JSetS(O, 'default_prefix', RootPrefix);
    E := ListEnvs;
    Arr := JArrV;
    For K := 0 To High(E) Do JAdd(Arr, JStrV(E[K]));
    JSet(O, 'envs', Arr);
    Arr := JArrV;
    JAdd(Arr, JStrV(EnvsDir));
    JSet(O, 'envs_dirs', Arr);
    Arr := JArrV;
    JAdd(Arr, JStrV(PkgsDir));
    JSet(O, 'pkgs_dirs', Arr);
    JSetS(O, 'platform', PLATFORM);
    JSetS(O, 'python_version', PyVersionFull);
    JSetS(O, 'rc_path', RcFile);
    JSetS(O, 'root_prefix', RootPrefix);
    JSet(O, 'root_writable', JBoolV(RootWritable));
    JSetS(O, 'user_agent', UserAgent);
    JSetS(O, 'user_rc_path', RcFile);
    Arr := JArrV;
    JAdd(Arr, JStrV('__archspec=1=x86'));
    JAdd(Arr, JStrV('__os2=4.0=0'));
    JSet(O, 'virtual_pkgs', Arr);
    JSetS(O, 'zero_channel', ZeroDir);
    EmitRaw(JStringify(O, '  '));
    JFree(O);
    Exit;
  End;
  Say('');
  Say(Lbl('environnement actif') + ActName);
  If Act <> '' Then Say(Lbl('emplacement de l''env.') + Act);
  Say(Lbl('niveau d''activation') + IStr(StrToIntDef(GetEnvVar('CONDA_SHLVL'), 0)));
  Say(Lbl('fichier de configuration') + RcFile);
  If FileExists(RcFile) Then Say(Lbl('fichiers de config. lus') + RcFile)
  Else Say(Lbl('fichiers de config. lus'));
  Say(Lbl('version de conda') + CONDA_VERSION);
  Say(Lbl('version de conda-build') + 'non install'#130);
  Say(Lbl('version de python') + PyVersionFull + ' (PYTHON3.EXE)');
  Say(Lbl('solveur') + 'zero (profondeur, retour arri'#138're)');
  Say(Lbl('paquets virtuels') + '__archspec=1=x86');
  Say(PadL('', 27) + '__os2=4.0=0');
  Say(Lbl('environnement de base') + RootPrefix + '  ' + W);
  For K := 0 To High(U) Do
    If K = 0 Then Say(Lbl('adresses des canaux') + U[K])
    Else Say(PadL('', 27) + U[K]);
  If Length(U) = 0 Then Say(Lbl('adresses des canaux'));
  Say(Lbl('cache des paquets') + PkgsDir);
  Say(Lbl('r'#130'pertoire des env.') + EnvsDir);
  Say(Lbl('plate-forme') + PLATFORM);
  Say(Lbl('user-agent') + UserAgent);
  Say(Lbl('canal zero (CD-ROM)') + ZeroDir);
  Say(Lbl('mode hors ligne') + 'False');
  Say('');
End;

{ ligne de "conda list" }
Function ListLine(Const N, V, B, C : AnsiString) : AnsiString;
Begin
  Result := PadR(N, 25) + ' ' + PadR(V, 15) + ' ' + PadL(B, 15) + '  ' + C;
End;

Function ListFilter(Const Pat, Name : AnsiString) : Boolean;
Var P : AnsiString;
Begin
  P := LowerS(Pat);
  Result := True;
  If P = '' Then Exit;
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    Result := GlobMatch(P, LowerS(Name));
    Exit;
  End;
  If StartsWith(P, '^') And EndsWith(P, '$') Then Result := LowerS(Name) = Copy(P, 2, Length(P) - 2)
  Else If StartsWith(P, '^') Then Result := StartsWith(LowerS(Name), Copy(P, 2, Length(P)))
  Else If EndsWith(P, '$') Then Result := EndsWith(LowerS(Name), Copy(P, 1, Length(P) - 1))
  Else Result := Pos(P, LowerS(Name)) > 0;
End;

Procedure ListRevisions(Const Prefix : AnsiString);
Var T : AnsiString; L : TStrArr; K, Rev : LongInt;
Begin
  T := '';
  FileRead(Prefix + DIRSEP + 'conda-meta' + DIRSEP + 'history', T);
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  Rev := -1;
  For K := 0 To High(L) Do
  Begin
    If StartsWith(L[K], '==> ') Then
    Begin
      Inc(Rev);
      If Rev > 0 Then Emit('');
      Emit(ReplaceAll(ReplaceAll(L[K], '==> ', ''), ' <==', '') + '  (rev ' + IStr(Rev) + ')');
    End
    Else If (L[K] <> '') And (L[K][1] In ['+', '-']) Then Emit('    ' + L[K]);
  End;
  Emit('');
End;

Procedure CmdList(Const A : TStrArr);
Var Prefix, Pat, C : AnsiString; K : LongInt; O, Arr : PJ;
Begin
  ParseOpts(A, 1, COMMON_ALIAS + '-r:--revisions|-c:--canonical|', COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  Prefix := TargetPrefix;
  If Not IsEnv(Prefix) Then
  Begin
    If OptHas('--name') Then EnvNotFound(OptVal('--name'))
    Else CondaError('EnvironmentLocationNotFound', 'Ce n''est pas un environnement conda : ' + Prefix);
    Exit;
  End;
  If OptHas('--revisions') Then
  Begin
    ListRevisions(Prefix);
    Exit;
  End;
  If Length(OPos) > 0 Then Pat := OPos[0] Else Pat := '';
  LoadPrefix(Prefix, Installed, InstalledN);
  If JsonOut Then
  Begin
    Arr := JArrV;
    For K := 0 To InstalledN - 1 Do
      If ListFilter(Pat, Installed[K].Name) Then
      Begin
        O := PkgActJson(Installed[K]);
        If Installed[K].ReqSpec <> '' Then JSetS(O, 'requested_spec', Installed[K].ReqSpec);
        JAdd(Arr, O);
      End;
    EmitRaw(JStringify(Arr, '  '));
    JFree(Arr);
    Exit;
  End;
  If OptHas('--explicit') Or OptHas('--export') Then
  Begin
    Emit('# Ce fichier permet de cr'#130'er un environnement :');
    Emit('# $ conda create --name <env> --file <ce fichier>');
    Emit('# platform: ' + PLATFORM);
    If OptHas('--explicit') Then Emit('@EXPLICIT');
    For K := 0 To InstalledN - 1 Do
      If ListFilter(Pat, Installed[K].Name) Then
      Begin
        If OptHas('--explicit') Then Emit(Installed[K].Url)
        Else Emit(Installed[K].Name + '=' + Installed[K].Version + '=' + Installed[K].Build);
      End;
    Exit;
  End;
  If OptHas('--canonical') Then
  Begin
    For K := 0 To InstalledN - 1 Do
      If ListFilter(Pat, Installed[K].Name) Then Emit(Installed[K].ChanName + '/' + Installed[K].Subdir + '::' + Dist(Installed[K]));
    Exit;
  End;
  Emit('# paquets de l''environnement ' + Prefix + ' :');
  Emit('#');
  Emit(ListLine('# Nom', 'Version', 'Build', 'Canal'));
  For K := 0 To InstalledN - 1 Do
    If ListFilter(Pat, Installed[K].Name) Then
    Begin
      C := Installed[K].ChanName;
      If C = 'pkgs/main' Then C := '';
      Emit(ListLine(Installed[K].Name, Installed[K].Version, Installed[K].Build, C));
    End;
End;

{ index trie par nom puis version croissante }
Procedure SortForSearch(Var L : TIntArr);
Var K, J, T, C : LongInt; Sw : Boolean;
Begin
  For K := 1 To High(L) Do
  Begin
    T := L[K];
    J := K - 1;
    While J >= 0 Do
    Begin
      Sw := False;
      If Index[L[J]].Name > Index[T].Name Then Sw := True
      Else If Index[L[J]].Name = Index[T].Name Then
      Begin
        C := VCmp(Index[L[J]].Version, Index[T].Version);
        If C > 0 Then Sw := True
        Else If (C = 0) And (Index[L[J]].BuildNum > Index[T].BuildNum) Then Sw := True
        Else If (C = 0) And (Index[L[J]].BuildNum = Index[T].BuildNum) And (Index[L[J]].Prio < Index[T].Prio) Then Sw := True;
      End;
      If Not Sw Then Break;
      L[J + 1] := L[J];
      Dec(J);
    End;
    L[J + 1] := T;
  End;
End;

Function TsText(Const Ts : AnsiString) : AnsiString;
Var V : Int64; D, Z, Era, Doe, Yoe, Y, Doy, Mp, Dd, M, Rem : Int64;
Begin
  Result := '';
  If Ts = '' Then Exit;
  V := StrToIntDef(Ts, 0);
  If V > 100000000000 Then V := V Div 1000;
  D := V Div 86400;
  Rem := V Mod 86400;
  Z := D + 719468;
  Era := Z Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  Dd := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  Result := IStr(Y) + '-' + Two(M) + '-' + Two(Dd) + ' ' + Two(Rem Div 3600) + ':' + Two((Rem Div 60) Mod 60) + ':' +
    Two(Rem Mod 60) + ' UTC';
End;

{ ---- demande 212 : fiche d'un paquet (conda search --info) ----
  Le repodata ne donne que le resume et la licence. La fiche complete
  vient du paquet lui-meme : info/about.json (home, dev_url, doc_url,
  license, summary, description) et, pour un paquet Python,
  site-packages/<nom>-<version>.dist-info/METADATA (Author,
  Author-email, Maintainer, Home-page, Summary, Description ou texte
  apres la ligne vide de l'en-tete). Le paquet est lu dans le cache
  (pkgs\<nom-version-build>, deja extrait par une installation), sinon
  dans son archive locale (.tar.bz2 du canal, decompressee en memoire,
  rien n'est ecrit). Une archive distante qui n'est pas dans le cache
  n'est pas telechargee pour cela : la fiche se limite alors au
  repodata. }

Type
  TAbout = Record
    Home, DevUrl, DocUrl, License, Summary, Descr : AnsiString;
    Author, Email, Maint, MaintEmail, Source : AnsiString;
  End;

Procedure ClearAbout(Var A : TAbout);
Begin
  A.Home := ''; A.DevUrl := ''; A.DocUrl := ''; A.License := ''; A.Summary := ''; A.Descr := '';
  A.Author := ''; A.Email := ''; A.Maint := ''; A.MaintEmail := ''; A.Source := '';
End;

{ "Nom <adresse>" : separe le nom et l'adresse (plusieurs personnes :
  "A <a>, B <b>" donne "A, B" et "a, b") }
Procedure SplitPerson(Const S : AnsiString; Var Name, Mail : AnsiString);
Var L : TStrArr; K, P, Q : LongInt; It, N, M : AnsiString;
Begin
  Name := ''; Mail := '';
  L := SplitStr(S, ',');
  For K := 0 To High(L) Do
  Begin
    It := TrimS(L[K]);
    If It = '' Then Continue;
    P := Pos('<', It);
    Q := Pos('>', It);
    If (P > 0) And (Q > P) Then
    Begin
      N := TrimS(Copy(It, 1, P - 1));
      M := TrimS(Copy(It, P + 1, Q - P - 1));
    End
    Else If Pos('@', It) > 0 Then
    Begin
      N := ''; M := It;
    End
    Else
    Begin
      N := It; M := '';
    End;
    If (Length(N) >= 2) And (N[1] = '"') And (N[Length(N)] = '"') Then N := Copy(N, 2, Length(N) - 2);
    If N <> '' Then
    Begin
      If Name <> '' Then Name := Name + ', ';
      Name := Name + N;
    End;
    If M <> '' Then
    Begin
      If Mail <> '' Then Mail := Mail + ', ';
      Mail := Mail + M;
    End;
  End;
End;

{ en-tete RFC 822 de METADATA (PEP 566) et description longue }
Procedure ParseMetadata(Const T0 : AnsiString; Var A : TAbout);
Var T, Ln, Key, Val, LastKey, Au, AuMail, Mt, MtMail, Desc, N, M, Home : AnsiString;
    P, E, C : LongInt;

  Procedure Field(Const K, V : AnsiString);
  Var Lk : AnsiString; Cc : LongInt;
  Begin
    Lk := LowerS(K);
    If Lk = 'author' Then Au := V
    Else If Lk = 'author-email' Then AuMail := V
    Else If Lk = 'maintainer' Then Mt := V
    Else If Lk = 'maintainer-email' Then MtMail := V
    Else If Lk = 'home-page' Then Home := V
    Else If (Lk = 'summary') And (A.Summary = '') Then A.Summary := V
    Else If (Lk = 'license') And (A.License = '') And (Pos(#10, V) = 0) And (Length(V) < 80) Then A.License := V
    Else If Lk = 'description' Then Desc := V
    Else If Lk = 'project-url' Then
    Begin
      Cc := Pos(',', V);
      If Cc > 0 Then
      Begin
        N := LowerS(TrimS(Copy(V, 1, Cc - 1)));
        M := TrimS(Copy(V, Cc + 1, Length(V)));
        If ((N = 'homepage') Or (N = 'home')) And (Home = '') Then Home := M
        Else If ((N = 'source') Or (N = 'source code') Or (N = 'repository')) And (A.DevUrl = '') Then A.DevUrl := M
        Else If (N = 'documentation') And (A.DocUrl = '') Then A.DocUrl := M;
      End;
    End;
  End;

Begin
  T := ReplaceAll(T0, #13#10, #10);
  Au := ''; AuMail := ''; Mt := ''; MtMail := ''; Desc := ''; Home := '';
  Key := ''; Val := ''; LastKey := '';
  P := 1;
  While P <= Length(T) Do
  Begin
    E := P;
    While (E <= Length(T)) And (T[E] <> #10) Do Inc(E);
    Ln := Copy(T, P, E - P);
    P := E + 1;
    If TrimS(Ln) = '' Then
    Begin
      { fin de l'en-tete : la suite est la description }
      If Key <> '' Then Field(Key, Val);
      Key := '';
      If P <= Length(T) Then Desc := Copy(T, P, Length(T));
      Break;
    End;
    If (Ln[1] = ' ') Or (Ln[1] = #9) Then
    Begin
      { suite du champ precedent (Description : 8 blancs ou "       |") }
      If Key <> '' Then
      Begin
        If StartsWith(Ln, '        ') Then Ln := Copy(Ln, 9, Length(Ln))
        Else If StartsWith(TrimS(Ln), '|') Then Ln := Copy(TrimS(Ln), 2, Length(Ln))
        Else Ln := TrimS(Ln);
        Val := Val + #10 + Ln;
      End;
      Continue;
    End;
    If Key <> '' Then Field(Key, Val);
    C := Pos(':', Ln);
    If C = 0 Then
    Begin
      Key := '';
      Continue;
    End;
    Key := TrimS(Copy(Ln, 1, C - 1));
    Val := TrimS(Copy(Ln, C + 1, Length(Ln)));
  End;
  If Key <> '' Then Field(Key, Val);
  If LastKey = '' Then;
  { auteur : champ Author, sinon le nom de Author-email (PEP 621) }
  SplitPerson(AuMail, N, M);
  If TrimS(Au) <> '' Then A.Author := TrimS(Au) Else A.Author := N;
  A.Email := M;
  If (A.Email = '') And (Pos('@', Au) > 0) Then SplitPerson(Au, N, A.Email);
  SplitPerson(MtMail, N, M);
  If TrimS(Mt) <> '' Then A.Maint := TrimS(Mt) Else A.Maint := N;
  A.MaintEmail := M;
  If LowerS(A.Author) = 'unknown' Then A.Author := '';
  If LowerS(A.Maint) = 'unknown' Then A.Maint := '';
  If (A.Home = '') And (LowerS(Home) <> 'unknown') Then A.Home := Home;
  Desc := TrimRightS(Desc);
  While (Desc <> '') And (Desc[1] = #10) Do Delete(Desc, 1, 1);
  If (Desc <> '') And (LowerS(Desc) <> 'unknown') Then A.Descr := Desc;
End;

Procedure ParseAboutJson(Const T : AnsiString; Var A : TAbout);
Var O : PJ;
Begin
  O := JParse(T);
  If O = Nil Then Exit;
  A.Home := JS(O, 'home');
  A.DevUrl := JS(O, 'dev_url');
  A.DocUrl := JS(O, 'doc_url');
  A.License := JS(O, 'license');
  A.Summary := JS(O, 'summary');
  A.Descr := TrimRightS(JS(O, 'description'));
  JFree(O);
End;

{ METADATA d'un paquet Python : premier <x>.dist-info (ou .egg-info) de
  site-packages ou Lib\site-packages }
Function CacheMetadata(Const D : AnsiString; Var T : AnsiString) : Boolean;
Var Names : TStrArr; Kinds : TIntArr; K, J : LongInt; Sp, F : AnsiString;
Begin
  Result := False;
  T := '';
  For J := 0 To 1 Do
  Begin
    If J = 0 Then Sp := D + DIRSEP + 'site-packages'
    Else Sp := D + DIRSEP + 'Lib' + DIRSEP + 'site-packages';
    If Not DirExists(Sp) Then Continue;
    If Not ListDir(Sp, Names, Kinds) Then Continue;
    For K := 0 To High(Names) Do
      If Kinds[K] = 2 Then
      Begin
        If EndsWith(LowerS(Names[K]), '.dist-info') Then F := Sp + DIRSEP + Names[K] + DIRSEP + 'METADATA'
        Else If EndsWith(LowerS(Names[K]), '.egg-info') Then F := Sp + DIRSEP + Names[K] + DIRSEP + 'PKG-INFO'
        Else Continue;
        If FileRead(F, T) Then
        Begin
          Result := True;
          Exit;
        End;
      End;
  End;
End;

Function PkgAbout(Const P : TPkg; Var A : TAbout) : Boolean;
Var D, T, Raw, AboutT, MetaT, Nm, Ln : AnsiString; Ents : TTarEntries; K : LongInt;
Begin
  Result := False;
  ClearAbout(A);
  AboutT := ''; MetaT := '';
  D := ExtractedDir(P);
  If FileExists(D + DIRSEP + 'info' + DIRSEP + 'index.json') Then
  Begin
    If Not FileRead(D + DIRSEP + 'info' + DIRSEP + 'about.json', AboutT) Then AboutT := '';
    If Not CacheMetadata(D, MetaT) Then MetaT := '';
    A.Source := 'cache';
  End
  Else
  Begin
    If (P.Src = '') Or StartsWith(P.Src, 'http://') Or StartsWith(P.Src, 'https://') Then Exit;
    If EndsWith(LowerS(P.Fn), '.conda') Then Exit;
    If Not FileRead(P.Src, Raw) Then Exit;
    T := '';
    If Not BzDecompress(Raw, T) Then Exit;
    Raw := '';
    If Not TarList(T, Ents) Then Exit;
    For K := 0 To High(Ents) Do
    Begin
      If Not ((Ents[K].Kind = '0') Or (Ents[K].Kind = '7')) Then Continue;
      Nm := ToSlash(Ents[K].Name);
      While StartsWith(Nm, './') Do Delete(Nm, 1, 2);
      Ln := LowerS(Nm);
      If Ln = 'info/about.json' Then AboutT := Copy(T, Ents[K].Ofs + 1, Ents[K].Size)
      Else If (MetaT = '') And (Pos('site-packages/', Ln) > 0) And
              (EndsWith(Ln, '.dist-info/metadata') Or EndsWith(Ln, '.egg-info/pkg-info')) Then
        MetaT := Copy(T, Ents[K].Ofs + 1, Ents[K].Size);
    End;
    T := '';
    A.Source := 'archive';
  End;
  If AboutT <> '' Then ParseAboutJson(AboutT, A);
  If MetaT <> '' Then ParseMetadata(MetaT, A);
  If A.License = '' Then A.License := P.License;
  Result := True;
End;

Function AboutJson(Const A : TAbout) : PJ;
Begin
  Result := JObjV;
  If A.Author <> '' Then JSetS(Result, 'author', A.Author);
  If A.Email <> '' Then JSetS(Result, 'author_email', A.Email);
  If A.Descr <> '' Then JSetS(Result, 'description', A.Descr);
  If A.DevUrl <> '' Then JSetS(Result, 'dev_url', A.DevUrl);
  If A.DocUrl <> '' Then JSetS(Result, 'doc_url', A.DocUrl);
  If A.Home <> '' Then JSetS(Result, 'home', A.Home);
  If A.License <> '' Then JSetS(Result, 'license', A.License);
  If A.Maint <> '' Then JSetS(Result, 'maintainer', A.Maint);
  If A.MaintEmail <> '' Then JSetS(Result, 'maintainer_email', A.MaintEmail);
  JSetS(Result, 'source', A.Source);
  If A.Summary <> '' Then JSetS(Result, 'summary', A.Summary);
End;

Procedure SearchInfo(Const P : TPkg);
Var Head : AnsiString; L : TStrArr; K : LongInt; A : TAbout; Have : Boolean;
Begin
  Have := PkgAbout(P, A);
  Head := P.Name + ' ' + P.Version + ' ' + P.Build;
  Emit(Head);
  Emit(RepStr('-', Length(Head)));
  Emit('nom du fichier   : ' + P.Fn);
  Emit('nom              : ' + P.Name);
  Emit('version          : ' + P.Version);
  Emit('build            : ' + P.Build);
  Emit('num'#130'ro de build : ' + IStr(P.BuildNum));
  Emit('taille           : ' + HumanSize(P.Size));
  Emit('licence          : ' + P.License);
  Emit('sous-r'#130'pertoire  : ' + P.Subdir);
  Emit('adresse          : ' + P.Url);
  Emit('md5              : ' + P.Md5);
  If P.TimeStamp <> '' Then Emit('date             : ' + TsText(P.TimeStamp));
  If P.Summary <> '' Then Emit('r'#130'sum'#130'           : ' + P.Summary);
  { demande 212 : fiche du paquet (about.json, METADATA) }
  If Have Then
  Begin
    If A.Author <> '' Then
    Begin
      If A.Email <> '' Then Emit('auteur           : ' + A.Author + ' <' + A.Email + '>')
      Else Emit('auteur           : ' + A.Author);
    End
    Else If A.Email <> '' Then Emit('auteur           : <' + A.Email + '>')
    Else Emit('auteur           : (non fourni)');
    If A.Maint <> '' Then Emit('responsable      : ' + A.Maint);
    If A.Home <> '' Then Emit('site             : ' + A.Home);
    If A.DevUrl <> '' Then Emit('sources          : ' + A.DevUrl);
    If A.DocUrl <> '' Then Emit('documentation    : ' + A.DocUrl);
  End;
  Emit('d'#130'pendances :');
  If P.Depends <> '' Then
  Begin
    L := SplitStr(P.Depends, #1);
    For K := 0 To High(L) Do Emit('  - ' + L[K]);
  End;
  If P.Constrains <> '' Then
  Begin
    Emit('contraintes :');
    L := SplitStr(P.Constrains, #1);
    For K := 0 To High(L) Do Emit('  - ' + L[K]);
  End;
  If Have And (A.Descr <> '') Then
  Begin
    Emit('description :');
    L := SplitStr(ReplaceAll(A.Descr, #13#10, #10), #10);
    For K := 0 To High(L) Do Emit('  ' + L[K]);
  End;
  Emit('');
  Emit('');
End;

Procedure NotFoundError(Const Missing : TStrArr);
Var K : LongInt; M : AnsiString; U : TStrArr;
Begin
  M := 'Les paquets suivants ne sont disponibles dans aucun des canaux actuels :' + #10 + #10;
  For K := 0 To High(Missing) Do M := M + '  - ' + Missing[K] + #10;
  M := M + #10 + 'Canaux actuels :' + #10 + #10;
  U := ChannelUrls(IndexChans);
  For K := 0 To High(U) Do M := M + '  - ' + U[K] + #10;
  M := M + #10 + 'Pour chercher d''autres canaux qui pourraient fournir ces paquets,' + #10 +
    'voyez https://anaconda.org et la commande "conda search -c conda-forge NOM".';
  CondaError('PackagesNotFoundError', M);
End;

Procedure CmdSearch(Const A : TStrArr);
Var Sp : TSpec; L : TIntArr; K, J : LongInt; O, Arr, R : PJ; S, Last : AnsiString; Miss : TStrArr; Ab : TAbout;
Begin
  ParseOpts(A, 1, COMMON_ALIAS + '-i:--info|', COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  If Length(OPos) > 0 Then S := OPos[0] Else S := '*';
  Sp := ParseSpec(S);
  If Not Sp.Ok Then
  Begin
    CondaError('InvalidMatchSpec', 'sp'#130'cification invalide : ' + S);
    Exit;
  End;
  SayN('Chargement des canaux : ');
  If Not LoadIndex Then
  Begin
    Say('');
    CondaError('CondaHTTPError', IndexErr);
    Exit;
  End;
  Say('termin'#130);
  L := Candidates(Sp);
  If (Length(L) = 0) And (Pos('*', Sp.Name) = 0) Then
  Begin
    Say('Aucun paquet trouv'#130' pour : ' + S + '. Recherche de : *' + Sp.Name + '*');
    Sp.Name := '*' + Sp.Name + '*';
    L := Candidates(Sp);
  End;
  J := 0;
  For K := 0 To High(L) Do
    If Index[L[K]].Prio >= 0 Then
    Begin
      L[J] := L[K];
      Inc(J);
    End;
  SetLength(L, J);
  If Length(L) = 0 Then
  Begin
    SetLength(Miss, 1);
    Miss[0] := S;
    NotFoundError(Miss);
    Exit;
  End;
  SortForSearch(L);
  If JsonOut Then
  Begin
    O := JObjV;
    Last := '';
    Arr := Nil;
    For K := 0 To High(L) Do
    Begin
      If Index[L[K]].Name <> Last Then
      Begin
        Arr := JArrV;
        JSet(O, Index[L[K]].Name, Arr);
        Last := Index[L[K]].Name;
      End;
      R := PkgJson(Index[L[K]], True);
      { demande 212 : --info --json ajoute le nom du canal et la fiche
        du paquet (objet "about" : auteur, site, description...) }
      If OptHas('--info') Then
      Begin
        JSetS(R, 'channel_name', Index[L[K]].ChanName);
        If PkgAbout(Index[L[K]], Ab) Then JSet(R, 'about', AboutJson(Ab));
      End;
      JAdd(Arr, R);
    End;
    EmitJson(JStringify(O, '  '));
    JFree(O);
    Exit;
  End;
  If OptHas('--info') Then
  Begin
    For K := 0 To High(L) Do SearchInfo(Index[L[K]]);
    Exit;
  End;
  Emit(PadR('# Nom', 24) + PadL('Version', 15) + PadL('Build', 16) + '  Canal');
  For K := 0 To High(L) Do
    Emit(PadR(Index[L[K]].Name, 24) + PadL(Index[L[K]].Version, 15) + PadL(Index[L[K]].Build, 16) + '  ' + Index[L[K]].ChanName);
End;

{ ==================================================================== }
{ Partie 27 - Aide                                                      }
{ ==================================================================== }

Procedure H(Const S : AnsiString);
Begin
  OutRaw(1, ConMsg(S) + #10);
End;

Procedure HelpMain;
Begin
  H('usage: conda [-h] [-v] [--no-plugins] [-V] COMMANDE ...');
  H('');
  H('conda est un outil de gestion et de d'#130'ploiement d''applications,');
  H('d''environnements et de paquets (clone pour OS2-Zero de conda ' + CONDA_VERSION + ').');
  H('');
  H('options :');
  H('  -h, --help, /?   Affiche ce message d''aide et termine.');
  H('  -V, --version    Affiche la version de conda et termine.');
  H('');
  H('commandes :');
  H('  La commande conda offre les commandes suivantes ; "conda COMMANDE --help"');
  H('  donne l''aide d''une commande.');
  H('');
  H('    activate      Active un environnement conda.');
  H('    clean         Retire les paquets et les caches inutilis'#130's.');
  H('    config        Modifie la configuration (fichier .condarc).');
  H('    create        Cr'#130'e un environnement conda '#133' partir d''une liste de paquets.');
  H('    deactivate    D'#130'sactive l''environnement conda actif.');
  H('    env           G'#138're les environnements (list, export, create, update, remove).');
  H('    info          Affiche des informations sur l''installation de conda.');
  H('    init          Pr'#130'pare l''interpr'#130'teur de commandes (inutile sous OS2-Zero).');
  H('    install       Installe une liste de paquets dans un environnement conda.');
  H('    list          Liste les paquets install'#130's dans un environnement conda.');
  H('    notices       Affiche les avis des canaux.');
  H('    remove (uninstall)');
  H('                  Retire une liste de paquets d''un environnement conda.');
  H('    rename        Renomme un environnement.');
  H('    run           Ex'#130'cute une commande dans un environnement conda.');
  H('    search        Cherche des paquets et affiche leurs informations.');
  H('    update (upgrade)');
  H('                  Met '#133' jour les paquets '#133' la derni'#138're version compatible.');
  H('');
  H('Racine : ' + RootPrefix + '   canal zero : ' + ZeroDir);
End;

Procedure HelpEnvOpts;
Begin
  H('  -n NOM, --name NOM          Nom de l''environnement.');
  H('  -p CHEMIN, --prefix CHEMIN  Chemin complet de l''environnement.');
End;

Procedure HelpChanOpts;
Begin
  H('  -c CANAL, --channel CANAL   Canal suppl'#130'mentaire (zero, defaults, conda-forge,');
  H('                              pkgs/main, https://..., file:///..., X:\chemin).');
  H('  --override-channels         N''utilise pas les canaux du .condarc.');
End;

Procedure HelpOutOpts;
Begin
  H('  -y, --yes                   Ne demande pas de confirmation.');
  H('  -d, --dry-run               Montre seulement ce qui serait fait.');
  H('  -q, --quiet                 Pas de barres de progression.');
  H('  --json                      Sortie en JSON (pour les programmes).');
End;

Procedure HelpEnv;
Begin
  H('usage: conda env [-h] {create,export,list,remove,update} ...');
  H('');
  H('G'#138're les environnements conda.');
  H('');
  H('  conda env list                       Liste les environnements.');
  H('  conda env export [-n NOM] [-f FICHIER] [--no-builds] [--from-history]');
  H('                                       Exporte un environnement (environment.yml).');
  H('  conda env create [-f FICHIER] [-n NOM]');
  H('                                       Cr'#130'e un environnement d''apr'#138's un fichier.');
  H('  conda env update [-f FICHIER] [-n NOM]');
  H('                                       Met un environnement '#133' jour d''apr'#138's un fichier.');
  H('  conda env remove -n NOM              Retire un environnement.');
End;

Procedure HelpCmd(Const C : AnsiString);
Begin
  If C = 'create' Then
  Begin
    H('usage: conda create [-h] [--clone ENV] (-n NOM | -p CHEMIN) [-c CANAL]');
    H('                    [--override-channels] [--file FICHIER] [-y] [-d] [--json]');
    H('                    [sp'#130'cification_de_paquet ...]');
    H('');
    H('Cr'#130'e un environnement conda '#133' partir d''une liste de paquets.');
    H('');
    H('exemples :');
    H('  conda create -n monenv python=3.8 toml');
    H('  conda create -n copie --clone monenv');
    H('');
    HelpEnvOpts;
    H('  --clone ENV                 Copie d''un environnement existant.');
    H('  --file FICHIER              Lit les sp'#130'cifications dans un fichier.');
    HelpChanOpts;
    HelpOutOpts;
  End
  Else If (C = 'install') Or (C = 'update') Or (C = 'upgrade') Then
  Begin
    If C = 'install' Then
    Begin
      H('usage: conda install [-h] [-n NOM | -p CHEMIN] [-c CANAL] [--file FICHIER]');
      H('                     [-y] [-d] [--json] [sp'#130'cification_de_paquet ...]');
      H('');
      H('Installe une liste de paquets (et leurs d'#130'pendances) dans un environnement.');
      H('');
      H('Sp'#130'cifications : toml, toml=0.10, "toml>=0.10,<1", zero::toml,');
      H('                 toml=0.10.2=pyhd8ed1ab_0, "toml[version=''>=0.10'']".');
    End
    Else
    Begin
      H('usage: conda update [-h] [-n NOM | -p CHEMIN] [-c CANAL] [--all] [-y] [-d]');
      H('                    [--json] [nom_de_paquet ...]');
      H('');
      H('Met '#133' jour des paquets install'#130's '#133' la derni'#138're version compatible.');
      H('');
      H('  --all                       Met '#133' jour tous les paquets.');
    End;
    H('');
    HelpEnvOpts;
    HelpChanOpts;
    HelpOutOpts;
  End
  Else If (C = 'remove') Or (C = 'uninstall') Then
  Begin
    H('usage: conda remove [-h] [-n NOM | -p CHEMIN] [--all] [-y] [-d] [--json]');
    H('                    [nom_de_paquet ...]');
    H('');
    H('Retire des paquets d''un environnement (et les paquets qui en d'#130'pendent).');
    H('');
    H('  --all                       Retire tout l''environnement.');
    HelpEnvOpts;
    HelpOutOpts;
  End
  Else If C = 'list' Then
  Begin
    H('usage: conda list [-h] [-n NOM | -p CHEMIN] [--json] [-e] [--explicit]');
    H('                  [-r] [--canonical] [motif]');
    H('');
    H('Liste les paquets install'#130's dans un environnement conda.');
    H('');
    HelpEnvOpts;
    H('  -e, --export                Sortie pour conda create --file.');
    H('  --explicit                  Liste des adresses des archives (@EXPLICIT).');
    H('  -r, --revisions             Historique des transactions.');
    H('  --canonical                 Noms complets canal/sous-r'#130'pertoire::paquet.');
    H('  --json                      Sortie en JSON.');
  End
  Else If C = 'search' Then
  Begin
    H('usage: conda search [-h] [-c CANAL] [--override-channels] [-i] [--json]');
    H('                    [sp'#130'cification]');
    H('');
    H('Cherche des paquets dans les canaux (motifs * et ?, sp'#130'cifications).');
    H('');
    H('exemples : conda search toml   conda search "*idna*"   conda search "toml>=0.10"');
    H('           conda search appdirs==1.4.4 --info');
    H('');
    H('  -i, --info                  Informations d'#130'taill'#130'es de chaque paquet : avec');
    H('                              l''auteur, le site et la description compl'#138'te,');
    H('                              lus dans le paquet (info/about.json, METADATA) ;');
    H('                              avec --json : objet "about" de chaque paquet.');
    HelpChanOpts;
    H('  --json                      Sortie en JSON.');
  End
  Else If C = 'info' Then
  Begin
    H('usage: conda info [-h] [-e] [-b] [--json]');
    H('');
    H('Affiche des informations sur l''installation de conda.');
    H('');
    H('  -e, --envs                  Liste les environnements.');
    H('  -b, --base                  Chemin de l''environnement base.');
    H('  --json                      Sortie en JSON.');
  End
  Else If C = 'config' Then
  Begin
    H('usage: conda config [-h] [--show [CLE ...]] [--show-sources] [--get [CLE]]');
    H('                    [--add CLE VALEUR] [--append CLE VALEUR] [--prepend CLE VALEUR]');
    H('                    [--remove CLE VALEUR] [--set CLE VALEUR] [--remove-key CLE]');
    H('                    [--file FICHIER] [--json]');
    H('');
    H('Modifie la configuration (' + RcFile + ').');
    H('');
    H('exemples :');
    H('  conda config --show channels');
    H('  conda config --add channels conda-forge');
    H('  conda config --set ssl_verify false');
  End
  Else If C = 'clean' Then
  Begin
    H('usage: conda clean [-h] [-a] [-i] [-p] [-t] [-y] [-d] [--json]');
    H('');
    H('Retire les paquets, les archives et les caches inutilis'#130's de ' + PkgsDir + '.');
    H('');
    H('  -a, --all                   Tout (-i -p -t).');
    H('  -i, --index-cache           Le cache des repodata des canaux distants.');
    H('  -p, --packages              Les paquets extraits qu''aucun environnement n''utilise.');
    H('  -t, --tarballs              Les archives t'#130'l'#130'charg'#130'es.');
  End
  Else If (C = 'activate') Or (C = 'deactivate') Then
  Begin
    H('usage: conda activate [--stack] [ENV_NOM_OU_CHEMIN]');
    H('       conda deactivate');
    H('');
    H('Active un environnement dans CMD.EXE : PATH, CONDA_PREFIX, PYTHONPATH et');
    H('l''invite (PROMPT) sont modifi'#130's dans l''environnement du syst'#138'me.');
    H('Sans argument : l''environnement base.');
  End
  Else If C = 'run' Then
  Begin
    H('usage: conda run [-h] [-n NOM | -p CHEMIN] [--cwd REP] COMMANDE [ARG ...]');
    H('');
    H('Ex'#130'cute une commande dans un environnement sans l''activer.');
    H('exemple : conda run -n monenv python -c "import toml; print(toml.__version__)"');
  End
  Else If C = 'rename' Then
  Begin
    H('usage: conda rename [-h] (-n NOM | -p CHEMIN) [-d] NOUVEAU_NOM');
    H('');
    H('Renomme un environnement (sauf base et l''environnement actif).');
  End
  Else If C = 'env' Then HelpEnv
  Else HelpMain;
End;


{ ==================================================================== }
{ Partie 25 - Commandes : install, create, update, remove               }
{ ==================================================================== }

Const
  MODE_INSTALL = 0;
  MODE_UPDATE = 1;
  MODE_CREATE = 2;

Var
  LnkL, UnlL : TPkgs;
  LnkN, UnlN : LongInt;

Procedure AddLnk(Const P : TPkg);
Begin
  SetLength(LnkL, LnkN + 1);
  LnkL[LnkN] := P;
  Inc(LnkN);
End;

Procedure AddUnl(Const P : TPkg);
Begin
  SetLength(UnlL, UnlN + 1);
  UnlL[UnlN] := P;
  Inc(UnlN);
End;

Procedure AllAlreadyInstalled;
Begin
  If JsonOut Then
  Begin
    Emit('{' + #10 + '  "message": "All requested packages already installed.",' + #10 + '  "success": true' + #10 + '}');
    Exit;
  End;
  Say('');
  Say('# Tous les paquets demand'#130's sont d'#130'j'#133' install'#130's.');
  Say('');
End;

{ ordre d'installation : les dependances avant les paquets qui les
  demandent (python d'abord) }
Procedure OrderLinks;
Var Done : TBoolArr; Outp : TPkgs; N, K, J, I, Pass : LongInt; Ok : Boolean; Deps : TStrArr; Nm : AnsiString;
Begin
  SetLength(Done, LnkN);
  SetLength(Outp, LnkN);
  For K := 0 To LnkN - 1 Do Done[K] := False;
  N := 0;
  For Pass := 1 To LnkN Do
    For K := 0 To LnkN - 1 Do
    Begin
      If Done[K] Then Continue;
      Ok := True;
      If LnkL[K].Depends <> '' Then
      Begin
        Deps := SplitStr(LnkL[K].Depends, #1);
        For I := 0 To High(Deps) Do
        Begin
          Nm := ParseSpec(Deps[I]).Name;
          For J := 0 To LnkN - 1 Do
            If (J <> K) And Not Done[J] And (LowerS(LnkL[J].Name) = Nm) Then Ok := False;
        End;
      End;
      If Ok Then
      Begin
        Outp[N] := LnkL[K];
        Inc(N);
        Done[K] := True;
      End;
    End;
  For K := 0 To LnkN - 1 Do
    If Not Done[K] Then
    Begin
      Outp[N] := LnkL[K];
      Inc(N);
    End;
  For K := 0 To LnkN - 1 Do LnkL[K] := Outp[K];
End;

{ install / update / create : resolution puis transaction }
Function DoInstall(Const Prefix : AnsiString; Const Specs0 : TStrArr; Mode : LongInt; UpdateAll : Boolean) : Boolean;
Var Specs, Hist, Shown, Miss, Rem : TStrArr; K, J, I : LongInt; Sp : TSpec; Found, Same : Boolean;
    M : AnsiString;
Begin
  Result := False;
  SetLength(Specs, 0);
  SetLength(Shown, 0);
  SetLength(Rem, 0);
  For K := 0 To High(Specs0) Do
  Begin
    Sp := ParseSpec(Specs0[K]);
    If Not Sp.Ok Then
    Begin
      CondaError('InvalidMatchSpec', 'sp'#130'cification invalide : ''' + Specs0[K] + '''');
      Exit;
    End;
    AddStr(Specs, SpecText(Sp));
    AddStr(Shown, Sp.Orig);
  End;
  If Mode <> MODE_CREATE Then LoadPrefix(Prefix, Installed, InstalledN)
  Else InstalledN := 0;
  { update : les paquets doivent etre installes }
  If Mode = MODE_UPDATE Then
  Begin
    SetLength(UpdNames, 0);
    If UpdateAll Then AddStr(UpdNames, '*');
    For K := 0 To High(Specs) Do
    Begin
      Sp := ParseSpec(Specs[K]);
      If FindPkg(Installed, InstalledN, Sp.Name) < 0 Then
      Begin
        CondaError('PackageNotInstalledError', 'Ce paquet n''est pas install'#130' dans l''environnement.' + #10 +
          '  environnement : ' + Prefix + #10 + '  paquet        : ' + Sp.Name);
        Exit;
      End;
      AddStr(UpdNames, Sp.Name);
    End;
  End
  Else SetLength(UpdNames, 0);
  If Not JsonOut Then ShowChannelsHeader(ActiveChannels);
  SayN('Collecte des m'#130'tadonn'#130'es des paquets (repodata.json) : ');
  If Not LoadIndex Then
  Begin
    Say(#130'chec');
    CondaError('CondaHTTPError', IndexErr);
    Exit;
  End;
  Say('termin'#130'e');
  SayN('R'#130'solution de l''environnement : ');
  { paquets introuvables }
  SetLength(Miss, 0);
  For K := 0 To High(Specs) Do
  Begin
    Sp := ParseSpec(Specs[K]);
    If (Length(Candidates(Sp)) = 0) And Not ((Mode = MODE_UPDATE) And (FindPkg(Installed, InstalledN, Sp.Name) >= 0)) Then
      AddStr(Miss, Shown[K]);
  End;
  If Length(Miss) > 0 Then
  Begin
    Say(#130'chec');
    NotFoundError(Miss);
    Exit;
  End;
  PrepareInstalled;
  If Mode = MODE_CREATE Then SetLength(Hist, 0) Else Hist := HistorySpecs(Prefix);
  If Not Solve(Specs, Hist) Then
  Begin
    Say(#130'chec');
    If SolveSteps > SOLVE_MAXSTEPS Then M := 'la recherche a '#130't'#130' abandonn'#130'e (trop de combinaisons).' + #10
    Else M := 'les sp'#130'cifications suivantes sont incompatibles :' + #10;
    For K := 0 To High(Specs) Do M := M + #10 + '  - ' + Specs[K];
    For K := 0 To High(Hist) Do M := M + #10 + '  - ' + Hist[K] + ' (historique)';
    If Length(SolveMissing) > 0 Then
    Begin
      M := M + #10 + #10 + 'D'#130'pendances introuvables :';
      For K := 0 To High(SolveMissing) Do
        M := M + #10 + '  - ' + ReplaceAll(SolveMissing[K], #1, '   (demand'#130'e par ') + ')';
    End;
    If SolveConflict <> '' Then M := M + #10 + #10 + 'Conflit : ' + ReplaceAll(SolveConflict, #1, ' ');
    CondaError('UnsatisfiableError', M);
    Exit;
  End;
  Say('termin'#130'e');
  { differences }
  LnkN := 0; UnlN := 0;
  SetLength(LnkL, 0); SetLength(UnlL, 0);
  For K := 0 To SelN - 1 Do
  Begin
    If Index[SelIdx[K]].Prio < 0 Then Continue;    { paquet virtuel }
    J := FindPkg(Installed, InstalledN, Index[SelIdx[K]].Name);
    Same := (J >= 0) And (Installed[J].Version = Index[SelIdx[K]].Version) And (Installed[J].Build = Index[SelIdx[K]].Build);
    If Same Then Continue;
    AddLnk(Index[SelIdx[K]]);
    If J >= 0 Then AddUnl(Installed[J]);
  End;
  For K := 0 To InstalledN - 1 Do
  Begin
    Found := False;
    For I := 0 To SelN - 1 Do
      If LowerS(Index[SelIdx[I]].Name) = LowerS(Installed[K].Name) Then Found := True;
    If Not Found Then AddUnl(Installed[K]);
  End;
  If (LnkN = 0) And (UnlN = 0) And (Mode <> MODE_CREATE) Then
  Begin
    AllAlreadyInstalled;
    Result := True;
    Exit;
  End;
  For K := 0 To LnkN - 1 Do
    For J := 0 To High(Specs) Do
      If ParseSpec(Specs[J]).Name = LowerS(LnkL[K].Name) Then LnkL[K].ReqSpec := Specs[J];
  OrderLinks;
  Result := RunTransaction(Prefix, LnkL, LnkN, UnlL, UnlN, Specs, Rem, Mode = MODE_CREATE);
End;

Procedure CmdInstall(Const A : TStrArr; Mode : LongInt);
Var Prefix : AnsiString; Specs, F : TStrArr; K : LongInt;
Begin
  ParseOpts(A, 1, COMMON_ALIAS + '-a:--all|', COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  Prefix := TargetPrefix;
  If Not IsEnv(Prefix) Then
  Begin
    If SamePath(Prefix, RootPrefix) And EnsureRoot Then
    Else
    Begin
      If OptHas('--name') Then EnvNotFound(OptVal('--name'))
      Else CondaError('EnvironmentLocationNotFound', 'Ce n''est pas un environnement conda : ' + Prefix);
      Exit;
    End;
  End;
  Specs := CopyArr(OPos);
  F := OptAll('--file');
  For K := 0 To High(F) Do
    If Not SpecsFromFile(F[K], Specs) Then
    Begin
      CondaError('CondaFileIOError', F[K] + ' : fichier illisible');
      Exit;
    End;
  If (Length(Specs) = 0) And Not ((Mode = MODE_UPDATE) And OptHas('--all')) Then
  Begin
    If Mode = MODE_UPDATE Then
      CondaError('CondaValueError', 'aucun nom de paquet donn'#130' (ou --all pour tout mettre '#133' jour).')
    Else CondaError('CondaValueError', 'trop peu d''arguments : donnez au moins un nom de paquet ou --file.' + #10 +
      'Exemple : conda install -n monenv toml');
    Exit;
  End;
  DoInstall(Prefix, Specs, Mode, OptHas('--all'));
End;

{ supprime un environnement entier (remove --all, env remove) }
Function RemoveEnv(Const Prefix : AnsiString) : Boolean;
Var K : LongInt; Rem : TStrArr;
Begin
  Result := False;
  If SamePath(Prefix, RootPrefix) Then
  Begin
    CondaError('CondaEnvironmentError', 'impossible de retirer l''environnement racine (base).' + #10 +
      'Pour tout retirer, supprimez le r'#130'pertoire ' + RootPrefix + '.');
    Exit;
  End;
  If SamePath(Prefix, ActivePrefix) Then
  Begin
    CondaError('CondaEnvironmentError', 'impossible de retirer l''environnement actif.' + #10 +
      'Faites "conda deactivate" puis recommencez.');
    Exit;
  End;
  If Not IsEnv(Prefix) And Not DirExists(Prefix) Then
  Begin
    CondaError('EnvironmentLocationNotFound', 'Ce n''est pas un environnement conda : ' + Prefix);
    Exit;
  End;
  LoadPrefix(Prefix, Installed, InstalledN);
  LnkN := 0; UnlN := 0;
  SetLength(LnkL, 0); SetLength(UnlL, 0);
  For K := 0 To InstalledN - 1 Do AddUnl(Installed[K]);
  SetLength(Rem, 0);
  Say('');
  Say('Retrait de tous les paquets de l''environnement ' + Prefix + ' :');
  Say('');
  If UnlN > 0 Then
  Begin
    If Not RunTransaction(Prefix, LnkL, LnkN, UnlL, UnlN, Rem, Rem, False) Then Exit;
  End
  Else If Not Confirm Then Exit;
  If DryRun Then
  Begin
    Result := True;
    Exit;
  End;
  RemoveTree(Prefix);
  RegisterEnv(Prefix, False);
  If JsonOut And (UnlN = 0) Then Emit('{' + #10 + '  "success": true' + #10 + '}');
  Result := True;
End;

Procedure CmdRemove(Const A : TStrArr);
Var Prefix : AnsiString; R, Rem, Miss, Deps : TStrArr; K, J, I : LongInt; Changed, Hit : Boolean; Sp : TSpec;
Begin
  ParseOpts(A, 1, COMMON_ALIAS, COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  If OptHas('--all') Then
  Begin
    If NoTarget Then
    Begin
      CondaError('CondaValueError', 'pr'#130'cisez l''environnement '#133' retirer : -n NOM ou -p CHEMIN.');
      Exit;
    End;
    Prefix := TargetPrefix;
    If Not IsEnv(Prefix) And OptHas('--name') Then
    Begin
      EnvNotFound(OptVal('--name'));
      Exit;
    End;
    RemoveEnv(Prefix);
    Exit;
  End;
  Prefix := TargetPrefix;
  If Not IsEnv(Prefix) Then
  Begin
    If OptHas('--name') Then EnvNotFound(OptVal('--name'))
    Else CondaError('EnvironmentLocationNotFound', 'Ce n''est pas un environnement conda : ' + Prefix);
    Exit;
  End;
  If Length(OPos) = 0 Then
  Begin
    CondaError('CondaValueError', 'aucun nom de paquet donn'#130' (ou --all pour retirer l''environnement).');
    Exit;
  End;
  LoadPrefix(Prefix, Installed, InstalledN);
  SetLength(R, 0); SetLength(Rem, 0); SetLength(Miss, 0);
  For K := 0 To High(OPos) Do
  Begin
    Sp := ParseSpec(OPos[K]);
    Hit := False;
    For J := 0 To InstalledN - 1 Do
      If SpecMatch(Sp, Installed[J]) Then
      Begin
        AddUnique(R, LowerS(Installed[J].Name));
        Hit := True;
      End;
    If Hit Then AddStr(Rem, Sp.Name) Else AddStr(Miss, OPos[K]);
  End;
  If Not JsonOut Then ShowChannelsHeader(ActiveChannels);
  Say('Collecte des m'#130'tadonn'#130'es des paquets (repodata.json) : termin'#130'e');
  If Length(Miss) > 0 Then
  Begin
    Say('R'#130'solution de l''environnement : '#130'chec');
    CondaError('PackagesNotFoundError', 'Les paquets suivants manquent dans l''environnement :' + #10 + #10 +
      '  - ' + JoinStr(Miss, #10 + '  - '));
    Exit;
  End;
  { les paquets qui dependent d'un paquet retire partent aussi }
  Repeat
    Changed := False;
    For K := 0 To InstalledN - 1 Do
    Begin
      If IndexStr(R, LowerS(Installed[K].Name)) >= 0 Then Continue;
      If Installed[K].Depends = '' Then Continue;
      Deps := SplitStr(Installed[K].Depends, #1);
      For I := 0 To High(Deps) Do
        If IndexStr(R, ParseSpec(Deps[I]).Name) >= 0 Then
        Begin
          AddStr(R, LowerS(Installed[K].Name));
          Changed := True;
          Break;
        End;
    End;
  Until Not Changed;
  Say('R'#130'solution de l''environnement : termin'#130'e');
  LnkN := 0; UnlN := 0;
  SetLength(LnkL, 0); SetLength(UnlL, 0);
  For K := 0 To InstalledN - 1 Do
    If IndexStr(R, LowerS(Installed[K].Name)) >= 0 Then AddUnl(Installed[K]);
  SetLength(Deps, 0);
  RunTransaction(Prefix, LnkL, LnkN, UnlL, UnlN, Deps, Rem, False);
End;

{ cree un environnement : Specs, ou clone de Src }
Procedure DoCreate(Const Prefix : AnsiString; Const Specs : TStrArr; Const CloneSrc : AnsiString);
Var Src : AnsiString; K, J : LongInt; Hist, Rem : TStrArr; Sp : TSpec; L : TIntArr;
Begin
  If IsEnv(Prefix) Or (DirExists(Prefix) And Not SamePath(Prefix, RootPrefix)) Then
  Begin
    If SamePath(Prefix, RootPrefix) Then
    Begin
      CondaError('CondaValueError', 'l''environnement base existe d'#130'j'#133'.');
      Exit;
    End;
    If JsonOut And Not AssumeYes Then
    Begin
      CondaError('CondaValueError', 'un environnement existe d'#130'j'#133' '#133' cet emplacement : ' + Prefix);
      Exit;
    End;
    If Not AssumeYes Then
    Begin
      OutRaw(1, ConMsg('ATTENTION : un environnement conda existe d'#130'j'#133' '#133' ' + Prefix) + #10);
      OutRaw(1, ConMsg('Supprimer l''environnement existant (y/[n]) ? '));
      Src := '';
      ReadStdLine(Src);
      Src := LowerS(TrimS(Src));
      If Not ((Src = 'y') Or (Src = 'yes') Or (Src = 'o') Or (Src = 'oui')) Then
      Begin
        ErrSay('');
        ErrSay('CondaSystemExit: Abandon.');
        ErrSay('');
        ExitCode0 := 1;
        Exit;
      End;
    End;
    If SamePath(Prefix, ActivePrefix) Then
    Begin
      CondaError('CondaEnvironmentError', 'impossible de remplacer l''environnement actif.');
      Exit;
    End;
    If Not DryRun Then
    Begin
      RemoveTree(Prefix);
      RegisterEnv(Prefix, False);
    End;
  End;
  If CloneSrc <> '' Then
  Begin
    If IsAbsPath(CloneSrc) Then Src := CloneSrc Else Src := PrefixOfName(CloneSrc);
    If Not IsEnv(Src) Then
    Begin
      EnvNotFound(CloneSrc);
      Exit;
    End;
    LoadPrefix(Src, Installed, InstalledN);
    Say('Source      : ' + Src);
    Say('Destination : ' + Prefix);
    Say('Paquets     : ' + IStr(InstalledN));
    LoadIndex;
    LnkN := 0; UnlN := 0;
    SetLength(LnkL, 0); SetLength(UnlL, 0);
    For K := 0 To InstalledN - 1 Do
    Begin
      Sp.Name := LowerS(Installed[K].Name); Sp.Ver := Installed[K].Version; Sp.Build := Installed[K].Build;
      Sp.Chan := ''; Sp.Subdir := ''; Sp.Ok := True; Sp.Orig := '';
      L := Candidates(Sp);
      J := -1;
      If Length(L) > 0 Then J := L[0];
      If J >= 0 Then AddLnk(Index[J]) Else AddLnk(Installed[K]);
      LnkL[LnkN - 1].ReqSpec := Installed[K].ReqSpec;
    End;
    Hist := HistorySpecs(Src);
    SetLength(Rem, 0);
    If Not DryRun Then MakeDirs(Prefix + DIRSEP + 'conda-meta');
    If RunTransaction(Prefix, LnkL, LnkN, UnlL, UnlN, Hist, Rem, True) And Not DryRun Then RegisterEnv(Prefix, True);
    Exit;
  End;
  If Length(Specs) = 0 Then
  Begin
    If Not JsonOut Then ShowChannelsHeader(ActiveChannels);
    Say('Collecte des m'#130'tadonn'#130'es des paquets (repodata.json) : termin'#130'e');
    Say('R'#130'solution de l''environnement : termin'#130'e');
    Say('');
    Say('## Plan des paquets ##');
    Say('');
    Say('  emplacement de l''environnement : ' + Prefix);
    Say('');
    If DryRun Then Exit;
    If Not Confirm Then Exit;
    MakeDirs(Prefix + DIRSEP + 'conda-meta');
    SetLength(Rem, 0);
    HistoryAppend(Prefix, Rem, Rem, Rem, Rem);
    RegisterEnv(Prefix, True);
    Say('');
    Say('Pr'#130'paration de la transaction : termin'#130'e');
    Say('V'#130'rification de la transaction : termin'#130'e');
    Say('Ex'#130'cution de la transaction : termin'#130'e');
    If JsonOut Then Emit('{' + #10 + '  "prefix": ' + JQuote(Prefix) + ',' + #10 + '  "success": true' + #10 + '}');
    ActivationHint(Prefix);
    Exit;
  End;
  If DoInstall(Prefix, Specs, MODE_CREATE, False) And Not DryRun Then
  Begin
    If Not IsEnv(Prefix) Then MakeDirs(Prefix + DIRSEP + 'conda-meta');
    RegisterEnv(Prefix, True);
  End;
End;

Procedure CmdCreate(Const A : TStrArr);
Var Prefix : AnsiString; Specs, F : TStrArr; K : LongInt;
Begin
  ParseOpts(A, 1, COMMON_ALIAS, COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  If NoTarget Then
  Begin
    CondaError('CondaValueError', 'un nom (-n NOM) ou un chemin (-p CHEMIN) d''environnement est obligatoire.' + #10 +
      'Exemple : conda create -n monenv python=3.8 toml');
    Exit;
  End;
  If OptHas('--name') And ((Pos('/', OptVal('--name')) > 0) Or (Pos('\', OptVal('--name')) > 0) Or
     (Pos(':', OptVal('--name')) > 0) Or (Pos(' ', OptVal('--name')) > 0)) Then
  Begin
    CondaError('CondaValueError', 'nom d''environnement invalide : ''' + OptVal('--name') + '''' + #10 +
      'Les caract'#138'res / \ : et l''espace sont interdits.');
    Exit;
  End;
  If Not EnsureRoot Then
  Begin
    CondaError('NotWritableError', 'impossible d'''#130'crire dans ' + RootPrefix + #10 +
      'D'#130'finissez CONDA_ROOT (ex. SET CONDA_ROOT=D:\CONDA).');
    Exit;
  End;
  Prefix := TargetPrefix;
  Specs := CopyArr(OPos);
  F := OptAll('--file');
  For K := 0 To High(F) Do
    If Not SpecsFromFile(F[K], Specs) Then
    Begin
      CondaError('CondaFileIOError', F[K] + ' : fichier illisible');
      Exit;
    End;
  DoCreate(Prefix, Specs, OptVal('--clone'));
End;

{ ==================================================================== }
{ Partie 26 - conda env (list, export, create, update, remove)          }
{ ==================================================================== }

{ lit un environment.yml : name, channels, dependencies (pip: ignore) }
Function ReadEnvYml(Const F : AnsiString; Var Name : AnsiString; Var Chans, Deps : TStrArr) : Boolean;
Var T, L, Key, Item : AnsiString; Lines : TStrArr; K, PipInd, P : LongInt;
Begin
  Result := False;
  Name := '';
  SetLength(Chans, 0); SetLength(Deps, 0);
  T := '';
  If Not FileRead(F, T) Then Exit;
  Lines := SplitStr(ReplaceAll(T, #13, ''), #10);
  Key := '';
  PipInd := -1;
  For K := 0 To High(Lines) Do
  Begin
    L := TrimRightS(StripComment(Lines[K]));
    If TrimS(L) = '' Then Continue;
    If (PipInd >= 0) And (Indent(L) > PipInd) Then Continue;
    PipInd := -1;
    If Indent(L) = 0 Then
    Begin
      P := Pos(':', L);
      If P = 0 Then Continue;
      Key := LowerS(TrimS(Copy(L, 1, P - 1)));
      If Key = 'name' Then Name := Unquote(Copy(L, P + 1, Length(L)));
      Continue;
    End;
    Item := TrimS(L);
    If Not StartsWith(Item, '-') Then Continue;
    Item := Unquote(Copy(Item, 2, Length(Item)));
    If Key = 'channels' Then AddStr(Chans, Item)
    Else If Key = 'dependencies' Then
    Begin
      If EndsWith(Item, ':') Then
      Begin
        PipInd := Indent(L);
        Say('Avertissement : les d'#130'pendances "' + Item + '" (pip) ne sont pas prises en charge : ignor'#130'es.');
        Continue;
      End;
      AddStr(Deps, Item);
    End;
  End;
  Result := True;
End;

Procedure CmdEnvExport(Const A : TStrArr);
Var Prefix, N, T : AnsiString; K, J : LongInt; Chans, Deps, Act : TStrArr; O, Arr : PJ; Ch : TChans;
Begin
  Prefix := TargetPrefix;
  If Not IsEnv(Prefix) Then
  Begin
    If OptHas('--name') Then EnvNotFound(OptVal('--name'))
    Else CondaError('EnvironmentLocationNotFound', 'Ce n''est pas un environnement conda : ' + Prefix);
    Exit;
  End;
  LoadPrefix(Prefix, Installed, InstalledN);
  N := EnvNameOf(Prefix);
  If N = '' Then N := BaseName(Prefix);
  SetLength(Chans, 0);
  { canaux : ceux de la commande et du .condarc qui ont servi, puis les autres }
  Ch := ActiveChannels;
  SetLength(Act, 0);
  For K := 0 To InstalledN - 1 Do AddUnique(Act, Installed[K].ChanName);
  For J := 0 To High(Ch) Do If IndexStr(Act, Ch[J].Name) >= 0 Then AddUnique(Chans, Ch[J].Name);
  For K := 0 To High(Act) Do If Act[K] <> '' Then AddUnique(Chans, Act[K]);
  SetLength(Deps, 0);
  If OptHas('--from-history') Then Deps := HistorySpecs(Prefix)
  Else
    For K := 0 To InstalledN - 1 Do
      If OptHas('--no-builds') Then AddStr(Deps, Installed[K].Name + '=' + Installed[K].Version)
      Else AddStr(Deps, Installed[K].Name + '=' + Installed[K].Version + '=' + Installed[K].Build);
  If JsonOut Then
  Begin
    O := JObjV;
    JSetS(O, 'name', N);
    Arr := JArrV;
    For K := 0 To High(Chans) Do JAdd(Arr, JStrV(Chans[K]));
    JSet(O, 'channels', Arr);
    Arr := JArrV;
    For K := 0 To High(Deps) Do JAdd(Arr, JStrV(Deps[K]));
    JSet(O, 'dependencies', Arr);
    JSetS(O, 'prefix', Prefix);
    T := JStringify(O, '  ');
    JFree(O);
  End
  Else
  Begin
    T := 'name: ' + N + #10;
    If Length(Chans) > 0 Then
    Begin
      T := T + 'channels:' + #10;
      For K := 0 To High(Chans) Do T := T + '  - ' + Chans[K] + #10;
    End;
    T := T + 'dependencies:' + #10;
    For K := 0 To High(Deps) Do T := T + '  - ' + Deps[K] + #10;
    T := T + 'prefix: ' + Prefix + #10;
  End;
  If OptHas('--file') Then
  Begin
    If Not FileWrite(OptVal('--file'), T) Then CondaError('CondaFileIOError', OptVal('--file') + ' : '#130'criture impossible');
  End
  Else OutText(1, T);
End;

Procedure CmdEnvCreate(Const A : TStrArr; Update : Boolean);
Var F, N, Prefix : AnsiString; Chans, Deps : TStrArr; K : LongInt;
Begin
  F := OptVal('--file');
  If F = '' Then F := 'environment.yml';
  If Not FileExists(F) And FileExists(F + '.yml') Then F := F + '.yml';
  If Not ReadEnvYml(F, N, Chans, Deps) Then
  Begin
    CondaError('EnvironmentFileNotFound', '''' + PathResolve(GetCwd, F) + ''' introuvable.');
    Exit;
  End;
  For K := 0 To High(Chans) Do AddStr(CmdChannels, Chans[K]);
  { conda env create / update ne demandent pas de confirmation }
  AssumeYes := True;
  If Not EnsureRoot Then
  Begin
    CondaError('NotWritableError', 'impossible d'''#130'crire dans ' + RootPrefix);
    Exit;
  End;
  If NoTarget Then
  Begin
    If N = '' Then
    Begin
      CondaError('CondaValueError', 'le fichier ne donne pas de nom (name:) : utilisez -n NOM.');
      Exit;
    End;
    Prefix := PrefixOfName(N);
  End
  Else Prefix := TargetPrefix;
  If Update Then
  Begin
    If Not IsEnv(Prefix) Then
    Begin
      EnvNotFound(EnvLabel(Prefix));
      Exit;
    End;
    If Length(Deps) = 0 Then
    Begin
      AllAlreadyInstalled;
      Exit;
    End;
    DoInstall(Prefix, Deps, MODE_INSTALL, False);
    Exit;
  End;
  If OptHas('--force') Then AssumeYes := True;
  DoCreate(Prefix, Deps, '');
End;

Procedure CmdEnv(Const A : TStrArr);
Var Sub : AnsiString; B : TStrArr; K : LongInt;
Begin
  If Length(A) < 2 Then
  Begin
    HelpEnv;
    Exit;
  End;
  Sub := LowerS(A[1]);
  SetLength(B, 0);
  For K := 1 To High(A) Do AddStr(B, A[K]);
  ParseOpts(B, 1, COMMON_ALIAS, COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  If OptHas('--help') Then
  Begin
    HelpEnv;
    Exit;
  End;
  If Sub = 'list' Then CmdEnvList
  Else If Sub = 'export' Then CmdEnvExport(B)
  Else If Sub = 'create' Then CmdEnvCreate(B, False)
  Else If Sub = 'update' Then CmdEnvCreate(B, True)
  Else If Sub = 'remove' Then
  Begin
    If NoTarget Then
    Begin
      CondaError('CondaValueError', 'pr'#130'cisez l''environnement : -n NOM ou -p CHEMIN.');
      Exit;
    End;
    If Not IsEnv(TargetPrefix) And OptHas('--name') Then
    Begin
      EnvNotFound(OptVal('--name'));
      Exit;
    End;
    RemoveEnv(TargetPrefix);
  End
  Else
  Begin
    ErrSay('usage: conda env [-h] {config,create,export,list,remove,update} ...');
    ErrSay('conda env: error: argument {config,create,export,list,remove,update}: choix invalide : ''' + A[1] + '''');
    ExitCode0 := 2;
  End;
End;
{ ==================================================================== }
{ Partie 28 - conda config                                              }
{ ==================================================================== }

Const
  LIST_KEYS = '|channels|default_channels|envs_dirs|pkgs_dirs|';
  MAP_KEYS = '|proxy_servers|';
  SCALAR_KEYS = '|always_yes|auto_activate_base|changeps1|channel_alias|channel_priority|offline|show_channel_urls|ssl_verify|';

Function KnownKey(Const K : AnsiString) : Boolean;
Begin
  Result := (Pos('|' + K + '|', LIST_KEYS + MAP_KEYS + SCALAR_KEYS) > 0);
End;

Function PyBool(Const V : AnsiString) : AnsiString;
Var L : AnsiString;
Begin
  L := LowerS(V);
  If (L = 'true') Or (L = 'yes') Or (L = '1') Then Result := 'True'
  Else If (L = 'false') Or (L = 'no') Or (L = '0') Then Result := 'False'
  Else If L = '' Then Result := 'None'
  Else Result := V;
End;

Function EffList(Const K : AnsiString) : TStrArr;
Begin
  If K = 'channels' Then Result := CfgChannels
  Else If K = 'default_channels' Then Result := CfgDefaultChannels
  Else If K = 'envs_dirs' Then
  Begin
    Result := CfgList(K);
    If Length(Result) = 0 Then AddStr(Result, EnvsDir);
  End
  Else If K = 'pkgs_dirs' Then
  Begin
    Result := CfgList(K);
    If Length(Result) = 0 Then AddStr(Result, PkgsDir);
  End
  Else Result := CfgList(K);
End;

Function EffScalar(Const K : AnsiString) : AnsiString;
Begin
  Result := CfgGet(K);
  If CfgHas(K) Then Exit;
  If K = 'auto_activate_base' Then Result := 'true'
  Else If K = 'changeps1' Then Result := 'true'
  Else If K = 'channel_alias' Then Result := ChannelAlias
  Else If K = 'channel_priority' Then Result := 'flexible'
  Else If K = 'offline' Then Result := 'false'
  Else If K = 'ssl_verify' Then Result := 'true';
End;

Procedure ShowKey(Const K : AnsiString; O : PJ);
Var L : TStrArr; J, P : LongInt; A : PJ; V : AnsiString;
Begin
  If Pos('|' + K + '|', LIST_KEYS) > 0 Then
  Begin
    L := EffList(K);
    If O <> Nil Then
    Begin
      A := JArrV;
      For J := 0 To High(L) Do JAdd(A, JStrV(L[J]));
      JSet(O, K, A);
      Exit;
    End;
    If Length(L) = 0 Then Emit(K + ': []')
    Else
    Begin
      Emit(K + ':');
      For J := 0 To High(L) Do Emit('  - ' + L[J]);
    End;
  End
  Else If Pos('|' + K + '|', MAP_KEYS) > 0 Then
  Begin
    L := CfgList(K);
    If O <> Nil Then
    Begin
      A := JObjV;
      For J := 0 To High(L) Do
      Begin
        P := Pos('=', L[J]);
        JSetS(A, Copy(L[J], 1, P - 1), Copy(L[J], P + 1, Length(L[J])));
      End;
      JSet(O, K, A);
      Exit;
    End;
    If Length(L) = 0 Then Emit(K + ': {}')
    Else
    Begin
      Emit(K + ':');
      For J := 0 To High(L) Do
      Begin
        P := Pos('=', L[J]);
        Emit('  ' + Copy(L[J], 1, P - 1) + ': ' + Copy(L[J], P + 1, Length(L[J])));
      End;
    End;
  End
  Else
  Begin
    V := EffScalar(K);
    If O <> Nil Then
    Begin
      If (LowerS(V) = 'true') Or (LowerS(V) = 'false') Then JSet(O, K, JBoolV(LowerS(V) = 'true'))
      Else If V = '' Then JSet(O, K, JNew(JNULL))
      Else JSetS(O, K, V);
      Exit;
    End;
    Emit(K + ': ' + PyBool(V));
  End;
End;

Procedure CmdConfig(Const A : TStrArr);
Var K, J, Idx : LongInt; Keys, L, NL : TStrArr; O : PJ; Op, Key, Val, Fl : AnsiString; Changed : Boolean;
Begin
  { analyse a part : --add CLE VALEUR prend deux valeurs }
  SetLength(OPos, 0); SetLength(OKeys, 0); SetLength(OVals, 0);
  K := 1;
  While K <= High(A) Do
  Begin
    Op := A[K];
    Inc(K);
    If (Op = '--add') Or (Op = '--append') Or (Op = '--prepend') Or (Op = '--remove') Or (Op = '--set') Then
    Begin
      If K + 1 > High(A) Then
      Begin
        CondaError('ArgumentError', 'l''option ' + Op + ' attend une cl'#130' et une valeur.');
        Exit;
      End;
      AddStr(OKeys, Op);
      AddStr(OVals, A[K] + #1 + A[K + 1]);
      Inc(K, 2);
    End
    Else If (Op = '--remove-key') Or (Op = '--file') Or (Op = '--describe') Then
    Begin
      AddStr(OKeys, Op);
      If K <= High(A) Then AddStr(OVals, A[K]) Else AddStr(OVals, '');
      Inc(K);
    End
    Else If StartsWith(Op, '-') Then
    Begin
      If Op = '-h' Then Op := '--help';
      AddStr(OKeys, Op);
      AddStr(OVals, '');
    End
    Else AddStr(OPos, Op);
  End;
  JsonOut := OptHas('--json');
  Quiet := OptHas('--quiet');
  If OptHas('--file') Then
  Begin
    RcFile := PathResolve(GetCwd, ToNative(OptVal('--file')));
    RcLoaded := False;
  End;
  LoadRc;
  If OptHas('--help') Then
  Begin
    HelpCmd('config');
    Exit;
  End;
  If OptHas('--show-sources') Then
  Begin
    If FileExists(RcFile) Then
    Begin
      Emit('==> ' + RcFile + ' <==');
      OutText(1, CfgYaml);
      Emit('');
    End;
    Exit;
  End;
  If OptHas('--show') Or OptHas('--describe') Then
  Begin
    If Length(OPos) > 0 Then Keys := OPos
    Else Keys := SplitStr('always_yes|auto_activate_base|changeps1|channel_alias|channel_priority|channels|default_channels|' +
      'envs_dirs|offline|pkgs_dirs|proxy_servers|show_channel_urls|ssl_verify', '|');
    For K := 0 To High(Keys) Do
      If Not KnownKey(Keys[K]) Then
      Begin
        CondaError('CondaKeyError', '''' + Keys[K] + ''' : cl'#130' de configuration inconnue.');
        Exit;
      End;
    If JsonOut Then O := JObjV Else O := Nil;
    For K := 0 To High(Keys) Do ShowKey(Keys[K], O);
    If O <> Nil Then
    Begin
      EmitJson(JStringify(O, '  '));
      JFree(O);
    End;
    Exit;
  End;
  If OptHas('--get') Then
  Begin
    { du moins prioritaire au plus prioritaire, comme conda }
    For K := 0 To High(CfgKeys) Do
    Begin
      If (Length(OPos) > 0) And (IndexStr(OPos, CfgKeys[K]) < 0) Then Continue;
      If CfgKinds[K] = CK_LIST Then
      Begin
        L := CfgList(CfgKeys[K]);
        For J := High(L) DownTo 0 Do
        Begin
          Fl := '';
          If (J = High(L)) And (Length(L) > 1) Then Fl := '   # lowest priority'
          Else If (J = 0) And (Length(L) > 1) Then Fl := '   # highest priority';
          Emit('--add ' + CfgKeys[K] + ' ''' + L[J] + '''' + Fl);
        End;
      End
      Else If CfgKinds[K] = CK_SCALAR Then Emit('--set ' + CfgKeys[K] + ' ' + PyBool(CfgVals[K]))
      Else
      Begin
        L := CfgList(CfgKeys[K]);
        For J := 0 To High(L) Do Emit('--set ' + CfgKeys[K] + '.' + ReplaceAll(L[J], '=', ' '));
      End;
    End;
    Exit;
  End;
  Changed := False;
  For K := 0 To High(OKeys) Do
  Begin
    Op := OKeys[K];
    If (Op = '--add') Or (Op = '--append') Or (Op = '--prepend') Or (Op = '--remove') Or (Op = '--set') Then
    Begin
      Key := Copy(OVals[K], 1, Pos(#1, OVals[K]) - 1);
      Val := Copy(OVals[K], Pos(#1, OVals[K]) + 1, Length(OVals[K]));
      If (Op = '--set') And (Pos('.', Key) > 0) And (Pos('|' + Copy(Key, 1, Pos('.', Key) - 1) + '|', MAP_KEYS) > 0) Then
      Begin
        { proxy_servers.https VALEUR }
        L := CfgList(Copy(Key, 1, Pos('.', Key) - 1));
        SetLength(NL, 0);
        For J := 0 To High(L) Do
          If Not StartsWith(L[J], Copy(Key, Pos('.', Key) + 1, Length(Key)) + '=') Then AddStr(NL, L[J]);
        AddStr(NL, Copy(Key, Pos('.', Key) + 1, Length(Key)) + '=' + Val);
        CfgPut(Copy(Key, 1, Pos('.', Key) - 1), JoinStr(NL, #1), CK_MAP);
        Changed := True;
        Continue;
      End;
      If Not KnownKey(Key) Then
      Begin
        CondaError('CondaValueError', 'cl'#130' ''' + Key + ''' inconnue.');
        Exit;
      End;
      If Op = '--set' Then
      Begin
        If Pos('|' + Key + '|', SCALAR_KEYS) = 0 Then
        Begin
          CondaError('CondaKeyError', '''' + Key + ''' : --set ne vaut que pour une cl'#130' simple (pas une liste).');
          Exit;
        End;
        If (PyBool(Val) = 'True') Or (PyBool(Val) = 'False') Then Val := LowerS(PyBool(Val));
        CfgPut(Key, Val, CK_SCALAR);
        Changed := True;
        Continue;
      End;
      If Pos('|' + Key + '|', LIST_KEYS) = 0 Then
      Begin
        CondaError('CondaValueError', 'la cl'#130' ''' + Key + ''' n''est pas une liste.');
        Exit;
      End;
      If CfgHas(Key) Then L := CfgList(Key)
      Else If Key = 'channels' Then
      Begin
        SetLength(L, 1);
        L[0] := 'defaults';
      End
      Else SetLength(L, 0);
      Idx := IndexStr(L, Val);
      If Op = '--remove' Then
      Begin
        If Idx < 0 Then
        Begin
          CondaError('CondaKeyError', '''' + Key + ''' : ''' + Val + ''' n''est pas dans la cl'#130' ''' + Key + ''' du fichier de configuration.');
          Exit;
        End;
        SetLength(NL, 0);
        For J := 0 To High(L) Do If J <> Idx Then AddStr(NL, L[J]);
        CfgPutList(Key, NL);
        Changed := True;
        Continue;
      End;
      SetLength(NL, 0);
      If Idx >= 0 Then
      Begin
        If Op = '--append' Then
          ErrSay('Avertissement : ''' + Val + ''' est d'#130'j'#133' dans la liste ''' + Key + ''', d'#130'plac'#130' en dernier.')
        Else
          ErrSay('Avertissement : ''' + Val + ''' est d'#130'j'#133' dans la liste ''' + Key + ''', d'#130'plac'#130' en premier.');
      End;
      If Op <> '--append' Then AddStr(NL, Val);
      For J := 0 To High(L) Do If J <> Idx Then AddStr(NL, L[J]);
      If Op = '--append' Then AddStr(NL, Val);
      CfgPutList(Key, NL);
      Changed := True;
    End
    Else If Op = '--remove-key' Then
    Begin
      If Not CfgHas(OVals[K]) Then
      Begin
        CondaError('CondaKeyError', '''' + OVals[K] + ''' : cl'#130' absente du fichier de configuration.');
        Exit;
      End;
      CfgDel(OVals[K]);
      Changed := True;
    End;
  End;
  If Changed Then
  Begin
    If Not SaveRc Then
    Begin
      CondaError('NotWritableError', RcFile + ' : '#130'criture impossible');
      Exit;
    End;
    If JsonOut Then Emit('{' + #10 + '  "success": true' + #10 + '}');
    Exit;
  End;
  HelpCmd('config');
End;

{ ==================================================================== }
{ Partie 29 - conda clean                                               }
{ ==================================================================== }

Function TreeSize(Const P : AnsiString) : LongInt;
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; T : AnsiString;
Begin
  Result := 0;
  If Not ListDir(P, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
    If Kinds[K] = 2 Then Result := Result + TreeSize(P + DIRSEP + Names[K])
    Else
    Begin
      T := '';
      If FileRead(P + DIRSEP + Names[K], T) Then Result := Result + Length(T);
    End;
End;

Procedure CmdClean(Const A : TStrArr);
Var Names, Used, Envs, MetaN, Tars, Pk : TStrArr; Kinds, MK : TIntArr; K, J, Sz, N : LongInt; All, Any : Boolean;
    D, T : AnsiString;
Begin
  ParseOpts(A, 1, '|-a:--all|-i:--index-cache|-p:--packages|-t:--tarballs|-y:--yes|-d:--dry-run|-q:--quiet|-h:--help|', '', False);
  CommonFlags;
  LoadRc;
  All := OptHas('--all');
  Any := All Or OptHas('--index-cache') Or OptHas('--packages') Or OptHas('--tarballs');
  If Not Any Then
  Begin
    CondaError('ArgumentError', 'une des options --all, --index-cache, --packages ou --tarballs est n'#130'cessaire.');
    Exit;
  End;
  D := PkgsDir;
  If All Or OptHas('--index-cache') Then
  Begin
    N := 0;
    If ListDir(CacheDir, Names, Kinds) Then N := Length(Names);
    If N = 0 Then Say('Aucun cache d''index '#133' retirer.')
    Else
    Begin
      Say(IStr(N) + ' cache(s) d''index '#133' retirer.');
      If Not DryRun And Confirm Then RemoveTree(CacheDir);
    End;
  End;
  If All Or OptHas('--tarballs') Then
  Begin
    SetLength(Tars, 0);
    Sz := 0;
    If ListDir(D, Names, Kinds) Then
      For K := 0 To High(Names) Do
        If (Kinds[K] = 1) And (EndsWith(LowerS(Names[K]), '.tar.bz2') Or EndsWith(LowerS(Names[K]), '.conda')) Then
        Begin
          AddStr(Tars, Names[K]);
          T := '';
          If FileRead(D + DIRSEP + Names[K], T) Then Sz := Sz + Length(T);
        End;
    If Length(Tars) = 0 Then Say('Aucune archive '#133' retirer.')
    Else
    Begin
      Say(IStr(Length(Tars)) + ' archive(s) '#133' retirer (' + HumanSize(Sz) + ') :');
      Say('');
      For K := 0 To High(Tars) Do Say('  ' + Tars[K]);
      Say('');
      If Not DryRun And Confirm Then
        For K := 0 To High(Tars) Do RemoveFile(D + DIRSEP + Tars[K]);
    End;
  End;
  If All Or OptHas('--packages') Then
  Begin
    { paquets extraits qu'aucun environnement n'utilise }
    SetLength(Used, 0);
    Envs := ListEnvs;
    For K := 0 To High(Envs) Do
      If ListDir(Envs[K] + DIRSEP + 'conda-meta', MetaN, MK) Then
        For J := 0 To High(MetaN) Do
          If EndsWith(LowerS(MetaN[J]), '.json') Then AddUnique(Used, LowerS(Copy(MetaN[J], 1, Length(MetaN[J]) - 5)));
    SetLength(Pk, 0);
    Sz := 0;
    If ListDir(D, Names, Kinds) Then
      For K := 0 To High(Names) Do
        If (Kinds[K] = 2) And (LowerS(Names[K]) <> 'cache') And (IndexStr(Used, LowerS(Names[K])) < 0) And
           FileExists(D + DIRSEP + Names[K] + DIRSEP + 'info' + DIRSEP + 'index.json') Then
        Begin
          AddStr(Pk, Names[K]);
          Sz := Sz + TreeSize(D + DIRSEP + Names[K]);
        End;
    If Length(Pk) = 0 Then Say('Aucun paquet inutilis'#130' '#133' retirer.')
    Else
    Begin
      Say(IStr(Length(Pk)) + ' paquet(s) '#133' retirer (' + HumanSize(Sz) + ') :');
      Say('');
      For K := 0 To High(Pk) Do Say('  ' + Pk[K]);
      Say('');
      If Not DryRun And Confirm Then
        For K := 0 To High(Pk) Do RemoveTree(D + DIRSEP + Pk[K]);
    End;
  End;
  If JsonOut Then Emit('{' + #10 + '  "success": true' + #10 + '}');
End;

{ ==================================================================== }
{ Partie 30 - activate, deactivate, run, rename                         }
{ ==================================================================== }
{ OS2-Zero : SetEnvironmentVariableA du noyau modifie l'environnement du
  systeme, que CMD.EXE (et les programmes lances ensuite) lisent. }

Const
{$IFDEF OS2PC}
  PSEP = ';';
{$ELSE}
  PSEP = ':';
{$ENDIF}

Function EnvBinDirs(Const P : AnsiString) : TStrArr;
Begin
  SetLength(Result, 2);
  Result[0] := P;
  Result[1] := P + DIRSEP + 'Scripts';
End;

Function SitePkgs(Const P : AnsiString) : AnsiString;
Begin
  Result := P + DIRSEP + 'Lib' + DIRSEP + 'site-packages';
End;

{ PATH sans les repertoires de l'environnement P }
Function PathWithout(Const Path, P : AnsiString) : AnsiString;
Var L, D, O : TStrArr; K : LongInt;
Begin
  L := SplitStr(Path, PSEP);
  D := EnvBinDirs(P);
  SetLength(O, 0);
  For K := 0 To High(L) Do
  Begin
    If L[K] = '' Then Continue;
    If (P <> '') And (SamePath(L[K], D[0]) Or SamePath(L[K], D[1])) Then Continue;
    AddStr(O, L[K]);
  End;
  Result := JoinStr(O, PSEP);
End;

Procedure SetVar(Const N, V : AnsiString);
Begin
  SetEnvVar(N, V);
{$IFNDEF OS2PC}
  If V = '' Then OutRaw(1, 'unset ' + N + #10) Else OutRaw(1, 'export ' + N + '=' + QuoteArg(V) + #10);
{$ENDIF}
End;

Procedure SetPath(Const V : AnsiString);
Var S : AnsiString;
Begin
  S := V;
  If Length(S) > 255 Then
  Begin
    ErrSay('Avertissement : PATH d'#130'passe 255 caract'#138'res (limite du noyau) : il est tronqu'#130'.');
    S := Copy(S, 1, 255);
  End;
  SetVar('PATH', S);
End;

Function PromptBase : AnsiString;
Begin
  Result := GetEnvVar('CONDA_ZERO_PROMPT');
  If Result = '' Then Result := '[$P]';
End;

{ fixe les variables de l'environnement P (sans la pile) }
Procedure ApplyEnv(Const P : AnsiString);
Var N, PP : AnsiString;
Begin
  N := EnvLabel(P);
  SetVar('CONDA_PREFIX', P);
  SetVar('CONDA_DEFAULT_ENV', N);
  SetVar('CONDA_PROMPT_MODIFIER', '(' + N + ') ');
  SetVar('CONDA_EXE', ExePath);
  If CfgTrue('changeps1', True) Then
  Begin
    { l'invite de CMD.EXE commence souvent par $i (ligne d'aide) }
    If StartsWith(LowerS(PromptBase), '$i') Then
      SetVar('PROMPT', Copy(PromptBase, 1, 2) + '(' + N + ') ' + Copy(PromptBase, 3, Length(PromptBase)))
    Else SetVar('PROMPT', '(' + N + ') ' + PromptBase);
  End;
  PP := DriveLess(SitePkgs(P));
  If GetEnvVar('CONDA_ZERO_PYTHONPATH') <> '' Then PP := PP + ':' + GetEnvVar('CONDA_ZERO_PYTHONPATH');
  SetVar('PYTHONPATH', PP);
End;

Procedure CmdActivate(Const A : TStrArr);
Var P, Old, Path : AnsiString; Lvl : LongInt; Stack : Boolean;
Begin
  ParseOpts(A, 1, '|-h:--help|', '', False);
  LoadRc;
  If OptHas('--help') Then
  Begin
    HelpCmd('activate');
    Exit;
  End;
  Stack := OptHas('--stack');
  If Length(OPos) = 0 Then P := RootPrefix
  Else If IsAbsPath(OPos[0]) Or (Pos('\', OPos[0]) > 0) Or (Pos('/', OPos[0]) > 0) Then
    P := NormPath(PathResolve(GetCwd, ToNative(OPos[0])))
  Else P := PrefixOfName(OPos[0]);
  While (Length(P) > 3) And IsSep(P[Length(P)]) Do Delete(P, Length(P), 1);
  If Not IsEnv(P) Then
  Begin
    If SamePath(P, RootPrefix) Then EnsureRoot;
    If Not IsEnv(P) Then
    Begin
      If Length(OPos) > 0 Then EnvNotFound(OPos[0]) Else EnvNotFound('base');
      Exit;
    End;
  End;
  Old := GetEnvVar('CONDA_PREFIX');
  Lvl := StrToIntDef(GetEnvVar('CONDA_SHLVL'), 0);
  If (Old <> '') And SamePath(Old, P) Then Exit;
  If Lvl <= 0 Then
  Begin
    SetVar('CONDA_ZERO_PROMPT', GetEnvVar('PROMPT'));
    SetVar('CONDA_ZERO_PYTHONPATH', GetEnvVar('PYTHONPATH'));
    Lvl := 0;
  End;
  Path := GetEnvVar('PATH');
  If (Old <> '') And Not Stack Then Path := PathWithout(Path, Old);
  Path := EnvBinDirs(P)[0] + PSEP + EnvBinDirs(P)[1] + PSEP + PathWithout(Path, P);
  SetPath(Path);
  If (Lvl > 0) And (Old <> '') Then SetVar('CONDA_PREFIX_' + IStr(Lvl), Old);
  SetVar('CONDA_SHLVL', IStr(Lvl + 1));
  ApplyEnv(P);
{$IFDEF OS2PC}
  If (Length(GetCwd) >= 2) And (Length(P) >= 2) And (UpCase(GetCwd[1]) <> UpCase(P[1])) And (P[2] = ':') Then
    Say('Note : PYTHON3 lit PYTHONPATH sans lettre d''unit'#130' : placez-vous sur ' + UpCase(P[1]) + ': pour utiliser les paquets de l''environnement.');
{$ENDIF}
End;

Procedure CmdDeactivate(Const A : TStrArr);
Var Old, Prev, Path : AnsiString; Lvl : LongInt;
Begin
  LoadRc;
  If (Length(A) > 1) And ((A[1] = '-h') Or (A[1] = '--help') Or (A[1] = '/?')) Then
  Begin
    HelpCmd('deactivate');
    Exit;
  End;
  Old := GetEnvVar('CONDA_PREFIX');
  Lvl := StrToIntDef(GetEnvVar('CONDA_SHLVL'), 0);
  If (Old = '') Or (Lvl <= 0) Then Exit;
  Path := PathWithout(GetEnvVar('PATH'), Old);
  If Lvl = 1 Then
  Begin
    SetPath(Path);
    SetVar('CONDA_PREFIX', '');
    SetVar('CONDA_DEFAULT_ENV', '');
    SetVar('CONDA_PROMPT_MODIFIER', '');
    SetVar('PROMPT', GetEnvVar('CONDA_ZERO_PROMPT'));
    SetVar('PYTHONPATH', GetEnvVar('CONDA_ZERO_PYTHONPATH'));
    SetVar('CONDA_ZERO_PROMPT', '');
    SetVar('CONDA_ZERO_PYTHONPATH', '');
    SetVar('CONDA_SHLVL', '0');
    Exit;
  End;
  Prev := GetEnvVar('CONDA_PREFIX_' + IStr(Lvl - 1));
  SetVar('CONDA_PREFIX_' + IStr(Lvl - 1), '');
  SetVar('CONDA_SHLVL', IStr(Lvl - 1));
  If Prev = '' Then
  Begin
    SetPath(Path);
    Exit;
  End;
  Path := EnvBinDirs(Prev)[0] + PSEP + EnvBinDirs(Prev)[1] + PSEP + PathWithout(Path, Prev);
  SetPath(Path);
  ApplyEnv(Prev);
End;

Procedure CmdRun(Const A : TStrArr);
Var P, Line, OldPath, OldPP, OldPre, OldDef, Cwd : AnsiString; K, Code : LongInt;
    Names : TStrArr;
{$IFNDEF OS2PC}
    Args : TStrArr;
{$ENDIF}
Begin
  ParseOpts(A, 1, COMMON_ALIAS + '|--live-stream:--no-capture-output|', COMMON_VAL, True);
  LoadRc;
  If OptHas('--help') Or (Length(OPos) = 0) Then
  Begin
    HelpCmd('run');
    If Length(OPos) = 0 Then ExitCode0 := 2;
    Exit;
  End;
  P := TargetPrefix;
  If Not IsEnv(P) Then
  Begin
    If OptHas('--name') Then EnvNotFound(OptVal('--name'))
    Else CondaError('EnvironmentLocationNotFound', 'Ce n''est pas un environnement conda : ' + P);
    Exit;
  End;
  OldPath := GetEnvVar('PATH');
  OldPP := GetEnvVar('PYTHONPATH');
  OldPre := GetEnvVar('CONDA_PREFIX');
  OldDef := GetEnvVar('CONDA_DEFAULT_ENV');
  SetEnvVar('PATH', Copy(P + PSEP + P + DIRSEP + 'Scripts' + PSEP + PathWithout(OldPath, P), 1, 255));
  SetEnvVar('PYTHONPATH', DriveLess(SitePkgs(P)));
  SetEnvVar('CONDA_PREFIX', P);
  SetEnvVar('CONDA_DEFAULT_ENV', EnvLabel(P));
  Cwd := OptVal('--cwd');
  SetLength(Names, 0);
{$IFDEF OS2PC}
  Line := '';
  For K := 0 To High(OPos) Do
  Begin
    If K > 0 Then Line := Line + ' ';
    Line := Line + QuoteArg(OPos[K]);
  End;
  Code := RunCmdLine(Line, Cwd, '');
  If Code = -1 Then Code := RunCmdLine('CMD.EXE /C ' + Line, Cwd, '');
{$ELSE}
  SetLength(Args, 0);
  For K := 1 To High(OPos) Do AddStr(Args, OPos[K]);
  Line := WhichProg(OPos[0]);
  If Line = '' Then Line := OPos[0];
  Code := RunProg(Line, Args, Cwd, '');
{$ENDIF}
  SetEnvVar('PATH', OldPath);
  SetEnvVar('PYTHONPATH', OldPP);
  SetEnvVar('CONDA_PREFIX', OldPre);
  SetEnvVar('CONDA_DEFAULT_ENV', OldDef);
  ExitCode0 := Code;
End;

Procedure CmdRename(Const A : TStrArr);
Var Src, Dst, N : AnsiString;
Begin
  ParseOpts(A, 1, COMMON_ALIAS, COMMON_VAL, False);
  CommonFlags;
  LoadRc;
  If OptHas('--help') Or NoTarget Or (Length(OPos) = 0) Then
  Begin
    HelpCmd('rename');
    If Not OptHas('--help') Then ExitCode0 := 2;
    Exit;
  End;
  Src := TargetPrefix;
  N := OPos[0];
  If IsAbsPath(N) Then Dst := N Else Dst := EnvsDir + DIRSEP + N;
  If Not IsEnv(Src) Then
  Begin
    If OptHas('--name') Then EnvNotFound(OptVal('--name')) Else CondaError('EnvironmentLocationNotFound', Src);
    Exit;
  End;
  If SamePath(Src, RootPrefix) Then
  Begin
    CondaError('CondaEnvException', 'l''environnement base ne peut pas '#136'tre renomm'#130'.');
    Exit;
  End;
  If SamePath(Src, ActivePrefix) Then
  Begin
    CondaError('CondaEnvException', 'l''environnement actif ne peut pas '#136'tre renomm'#130' : faites "conda deactivate".');
    Exit;
  End;
  If PathExists(Dst) Then
  Begin
    CondaError('CondaEnvException', 'l''environnement ''' + N + ''' existe d'#130'j'#133'.');
    Exit;
  End;
  If DryRun Then
  Begin
    Say('Renommage de ' + Src + ' en ' + Dst + ' (essai '#133' blanc).');
    Exit;
  End;
  If Not RenamePath(Src, Dst) Then
  Begin
    If Not CopyTree(Src, Dst) Then
    Begin
      CondaError('CondaEnvException', 'impossible de renommer ' + Src + ' en ' + Dst);
      Exit;
    End;
    RemoveTree(Src);
  End;
  RegisterEnv(Src, False);
  RegisterEnv(Dst, True);
  Say('Source      : ' + Src);
  Say('Destination : ' + Dst);
End;

{ ==================================================================== }
{ Partie 31 - Lanceur python.exe d'un environnement                     }
{ ==================================================================== }
{ <env>\python.exe est une copie de CONDA.EXE : appele sous ce nom, il
  place <env>\Lib\site-packages dans PYTHONPATH et lance PYTHON3.EXE avec
  la meme ligne de commande. }

Function FindPython3 : AnsiString;
Begin
  Result := GetEnvVar('CONDA_PYTHON3');
{$IFDEF OS2PC}
  If Result = '' Then
    If FileExists('C:\PYTHON3.EXE') Then Result := 'C:\PYTHON3.EXE' Else Result := WhichProg('PYTHON3');
{$ELSE}
  If Result = '' Then Result := WhichProg('python3');
{$ENDIF}
End;

Function PythonLauncher : LongInt;
Var Prefix, Py, Old, New, Tail : AnsiString;
{$IFDEF OS2PC}
    L : AnsiString; K : LongInt;
{$ELSE}
    Args : TStrArr; K : LongInt;
{$ENDIF}
Begin
  Result := 1;
  Prefix := DirName(ExePath);
  Py := FindPython3;
  If Py = '' Then
  Begin
    ErrSay('python : PYTHON3.EXE introuvable (C:\PYTHON3.EXE, PATH ou CONDA_PYTHON3).');
    Exit;
  End;
  Old := GetEnvVar('PYTHONPATH');
  New := DriveLess(SitePkgs(Prefix));
  If (Old <> '') And (Pos('site-packages', LowerS(Old)) = 0) Then New := New + ':' + Old;
  SetEnvVar('PYTHONPATH', New);
{$IFDEF OS2PC}
  L := FromZ(KGetCommandLine);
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
  Tail := Copy(L, K, Length(L));
  Result := RunCmdLine(QuoteArg(Py) + Tail, '', '');
{$ELSE}
  Tail := '';
  SetLength(Args, 0);
  For K := 1 To ParamCount Do AddStr(Args, ParamStr(K));
  Result := RunProg(Py, Args, '', '');
{$ENDIF}
  SetEnvVar('PYTHONPATH', Old);
  If Tail = '' Then;
End;

{ ==================================================================== }
{ Partie 32 - Programme principal                                       }
{ ==================================================================== }

Procedure Usage;
Begin
  ErrSay('usage: conda [-h] [-v] [--no-plugins] [-V] COMMANDE ...');
End;

Var
  Args : TStrArr;
  Cmd, B : AnsiString;
  K : LongInt;

Begin
  InitPlatform;
  ExePath := GetExePath;
  UserAgent := 'conda/' + CONDA_VERSION + ' OS2-Zero/' + ZERO_VERSION + ' (os2-32)';
  ExitCode0 := 0;
  { lanceur python.exe d'un environnement }
  B := UpperS(BaseName(ExePath));
  If (B = 'PYTHON.EXE') Or (B = 'PYTHON') Or (B = 'PYTHONW.EXE') Then Halt(PythonLauncher);
  InitRoot;
  Args := ProgramArgs;
  CmdLineText := 'conda';
  For K := 0 To High(Args) Do CmdLineText := CmdLineText + ' ' + Args[K];
  If Length(Args) = 0 Then
  Begin
    HelpMain;
    Halt(0);
  End;
  Cmd := LowerS(Args[0]);
  { aide d'une commande : conda X --help, conda X -h, conda X /? }
  If (Cmd <> 'config') And (Cmd <> 'run') And (Cmd <> 'env') Then
    For K := 1 To High(Args) Do
      If (Args[K] = '--help') Or (Args[K] = '-h') Or (Args[K] = '/?') Then
      Begin
        LoadRc;
        HelpCmd(Cmd);
        Halt(0);
      End;
  If (Cmd = '--help') Or (Cmd = '-h') Or (Cmd = '/?') Or (Cmd = 'help') Then
  Begin
    If (Cmd = 'help') And (Length(Args) > 1) Then HelpCmd(LowerS(Args[1])) Else HelpMain;
  End
  Else If (Cmd = '--version') Or (Cmd = '-v') Or (Cmd = '-V') Or (Args[0] = '-V') Then
  Begin
    If Args[0] = '-v' Then HelpMain Else OutRaw(1, 'conda ' + CONDA_VERSION + #10);
  End
  Else If Cmd = 'info' Then CmdInfo(Args)
  Else If Cmd = 'list' Then CmdList(Args)
  Else If Cmd = 'search' Then CmdSearch(Args)
  Else If Cmd = 'install' Then CmdInstall(Args, MODE_INSTALL)
  Else If (Cmd = 'update') Or (Cmd = 'upgrade') Then CmdInstall(Args, MODE_UPDATE)
  Else If (Cmd = 'remove') Or (Cmd = 'uninstall') Then CmdRemove(Args)
  Else If Cmd = 'create' Then CmdCreate(Args)
  Else If Cmd = 'env' Then CmdEnv(Args)
  Else If Cmd = 'config' Then CmdConfig(Args)
  Else If Cmd = 'clean' Then CmdClean(Args)
  Else If Cmd = 'activate' Then CmdActivate(Args)
  Else If Cmd = 'deactivate' Then CmdDeactivate(Args)
  Else If Cmd = 'run' Then CmdRun(Args)
  Else If Cmd = 'rename' Then CmdRename(Args)
  Else If Cmd = 'notices' Then
  Begin
    LoadRc;
    Say('Aucun avis pour les canaux actifs.');
  End
  Else If Cmd = 'init' Then
  Begin
    Say('Rien '#133' faire : sous OS2-Zero, CONDA.EXE modifie directement l''environnement du');
    Say('syst'#138'me ; "conda activate" et "conda deactivate" fonctionnent dans CMD.EXE');
    Say('sans script d''initialisation.');
  End
  Else
  Begin
    Usage;
    ErrSay('conda: error: argument COMMANDE: choix invalide : ''' + Args[0] + '''');
    ErrSay('(activate, clean, config, create, deactivate, env, info, init, install, list,');
    ErrSay(' notices, remove, rename, run, search, uninstall, update, upgrade)');
    ExitCode0 := 2;
  End;
  Halt(ExitCode0);
End.
