{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: NPM - gestionnaire de paquets de Zero Node.js, compatible
  avec la commande npm 10 de Node.js.
}

{ NPM.EXE fait partie de Zero Node.js (NODE.EXE, NPM.EXE, NPX.EXE), la
  plate-forme JavaScript d'OS2-Zero compatible avec Node.js 22 / npm 10.

  But
  ---
  Un developpeur Node.js doit pouvoir taper sous OS2-Zero exactement les
  commandes qu'il connait (npm init, npm install, npm run, npm ls, npm
  view, npm publish...) avec les memes options, et obtenir les memes
  fichiers (package.json, package-lock.json version 3, node_modules,
  node_modules/.package-lock.json) et les memes sorties qu'avec npm 10.
  Les sorties lisibles par une machine (--json, --parseable, le verrou,
  les messages "npm error ...") restent en anglais et identiques a
  celles de npm ; seuls l'aide (npm help, npm --help) et --zero-version
  ajoutent un message en francais indiquant la compatibilite et les ajouts
  de Zero Node.js. Les ajouts sont marques "(Zero Node.js)" dans l'aide.

  NPM.EXE est un programme natif : il ne lance NODE.EXE (variable NODE,
  C:\NODE.EXE ou le node du PATH) que pour les scripts du package.json, les
  executables des paquets et "npm exec" / NPX.EXE.

  Organisation du source (un seul fichier, sans unite ni inclusion)
  -----------------------------------------------------------------
    Partie 1  plate-forme : appels de DOSCALLS (OS2-Zero) ou de Linux
              (Free Pascal, pour les essais) : fichiers, repertoires,
              environnement, processus ;
    Partie 2  outils : chaines, chemins, tri "localeCompare" d'ICU ;
    Partie 3  JSON : lecture et ecriture a l'identique de JSON.stringify
              (ordre des cles, indentation et fin de ligne d'origine) ;
    Partie 4  empreintes : SHA-1, SHA-256, SHA-512, base64, SRI ;
    Partie 5  zlib : inflate et deflate (archives .tgz) ;
    Partie 6  tar : lecture et ecriture des archives des paquets ;
    Partie 7  semver : versions et intervalles (node-semver) ;
    Partie 8  npa : specifications de paquets (npm-package-arg) ;
    Partie 9  configuration : .npmrc (projet, utilisateur, global,
              integre), variables npm_config_*, ligne de commande (nopt),
              journal (npm error ... / A complete log of this run...) ;
    Partie 10 HTTP : curl sous Linux, TCPIP32.DLL et TLS32.DLL sous
              OS2-Zero (HTTPS, mandataire, redirections, gzip) ;
    Partie 11 registre : documents des paquets (packuments), cache
              (C:\NPM\CACHE\_zcache sous OS2-Zero), archives, integrite ;
    Partie 12 arbre : arbre reel (node_modules), virtuel (verrou) et
              ideal, comme @npmcli/arborist (placement, deduplication,
              drapeaux dev/optional/peer, plate-formes os/cpu/libc) ;
    Partie 13 reification : extraction, liens .bin, scripts du cycle de
              vie, verrou et verrou cache, ordre des lignes de --dry-run ;
    Parties 14 et 15 commandes : install, ci, uninstall, update, prune,
              dedupe, ls, outdated, explain, fund, audit, run, exec,
              init, view, pack, publish, config, cache, version, pkg,
              search, dist-tag, owner, access, token, docs, sbom, query...
    Partie 16 aide (textes d'usage de npm 10), doctor, diff, completion ;
    Partie 17 programme principal : options globales, alias et
              abreviations des commandes, repartition.

  Particularites d'OS2-Zero
  -------------------------
    - les liens symboliques n'existent pas : node_modules/.bin contient
      des lanceurs NOM.cmd (CMD.EXE) et NOM (sh pour BASH.EXE), et un
      "npm link" copie le paquet (fichier .zlink) ;
    - les scripts passent par CMD.EXE, ou par BASH.EXE quand ils ont une
      syntaxe de sh evidente (&&, $VAR, rm, cp...) ;
    - une ligne de commande de processus tient en 255 caracteres et une
      variable d'environnement aussi : le PATH des scripts est raccourci
      en retirant d'abord les dossiers ancetres ;
    - le noyau ne dit pas si la sortie standard est redirigee : les sorties
      sont celles d'une console ;
    - les modules natifs (node-gyp) ne peuvent pas etre construits : un
      avertissement est affiche et l'installation continue ;
    - la console attend CR LF : les fins de ligne LF sont completees ;
      unicode vaut false par defaut (arbre de npm ls en ASCII, comme npm
      sans LANG en UTF-8) ; unicode=true donne les traits de la CP850 ;
    - les entrees du cache portent des noms 8.3 (8 chiffres hexadecimaux) :
      une unite FAT sans noms longs les garde distinctes. Le projet
      lui-meme (node_modules, package-lock.json) demande une unite a noms
      longs (HPFS, FAT32 avec VFAT, disque virtuel D:) ;
    - OS2PC limite une constante chaine a 255 caracteres : les longues
      listes (options) sont en morceaux reunis a l'execution.

  Ajouts de Zero Node.js (en plus des options de npm 10)
    --zero-version   version de Zero Node.js et message de compatibilite ;
    ZERO_NPM_HTTPDBG variable d'environnement : nom d'un fichier ou chaque
                     requete HTTP (en-tetes de la reponse, taille du corps,
                     decompression) est ajoutee, pour le diagnostic.
    /BENCH[:dossier] banc d'essai sans reseau (Partie 17) : temps et
                     empreintes des calculs internes et des commandes
                     pack, install, ls, ci ; /BENCH[:dossier] commande...
                     chronometre une seule commande npm.

  Optimisations (demande 366)
    - directive OPTIMIZATION REGVAR,PEEPHOLE pour tout le programme (OS2PC
      seulement), et Register sur les petites routines appelees le plus
      (IsSep, HexVal, SBAddC, ZLPutByte, ZLSendBits, ZLInsertString,
      IxBits, IxDecode...) ;
    - SHA-512 sur des moities de 32 bits (OS2PC fait les decalages de
      64 bits bit par bit dans le runtime), rotations de SHA-1 et
      SHA-256 ecrites en ligne : integrity 7 fois plus rapide ;
    - deflate : boucle de recherche des correspondances par adresses,
      Adler-32 en LongInt ; conversion UTF-8 -> CP850 de la console sans
      concatenation caractere par caractere ;
    - correction : @S[i] (ou Move(S[1], ...)) sur un parametre Const
      AnsiString fait, dans OS2PC, une copie privee qui rend la reference
      de l'appelant (chaine liberee trop tot) ; ces endroits passent par
      Pointer(S) (tailles fausses dans les notices de npm pack,
      empreintes de npm install qui changeaient d'une fois a l'autre).

  Se compile avec OS2PC (-COS2) et avec Free Pascal sous Linux
  (fpc -Mobjfpc NPM.PAS), ou il se compare directement au vrai npm.
}

Program NPM;

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-,Q-}
{$M 8388608}

{ optimiseur d'OS2PC (demande 366) : variables dans ESI, EDI et EBX,
  optimisations a lucarne ; sauf le banc d'essai (Partie 17) }
{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{$IFNDEF OS2PC}
Uses BaseUnix, Unix, TermIO, Strings;
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Couche systeme (OS2-Zero : noyau Win32 ; Linux : BaseUnix)  }
{ ==================================================================== }

Const
  NPM_VERSION = '10.9.0';
  NODE_VERSION = 'v22.12.0';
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
Const
  CollPunct = '_-,;:!?.''"()[]{}@*/\&#%`^+<=>|~$';

Function CollWeight(C : Char) : LongInt;
Var P : LongInt;
Begin
  If C In ['a'..'z'] Then Result := 1000 + (Ord(C) - 97) * 2
  Else If C In ['A'..'Z'] Then Result := 1000 + (Ord(C) - 65) * 2
  Else If C In ['0'..'9'] Then Result := 500 + Ord(C) - 48
  Else
  Begin
    If C = ' ' Then
    Begin
      Result := 1;
      Exit;
    End;
    P := Pos(C, CollPunct);
    If P > 0 Then Result := 10 + P Else Result := 100 + Ord(C);
    If Ord(C) >= 128 Then Result := 2000 + Ord(C);
  End;
End;

Function LocaleCompare(Const A, B : AnsiString) : LongInt;
Var K, N, Wa, Wb : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
  Begin
    Wa := CollWeight(A[K]);
    Wb := CollWeight(B[K]);
    If Wa <> Wb Then
    Begin
      If Wa < Wb Then Result := -1 Else Result := 1;
      Exit;
    End;
  End;
  If Length(A) <> Length(B) Then
  Begin
    If Length(A) < Length(B) Then Result := -1 Else Result := 1;
    Exit;
  End;
  { niveau tertiaire : minuscule d'abord }
  For K := 1 To N Do
    If A[K] <> B[K] Then
    Begin
      If (A[K] In ['a'..'z']) And (B[K] In ['A'..'Z']) Then Result := -1
      Else If (A[K] In ['A'..'Z']) And (B[K] In ['a'..'z']) Then Result := 1
      Else If A[K] < B[K] Then Result := -1
      Else Result := 1;
      Exit;
    End;
  Result := 0;
End;

Function AsciiCompare(Const A, B : AnsiString) : LongInt;
Begin
  If A < B Then Result := -1 Else If A > B Then Result := 1 Else Result := 0;
End;

{ tri d'un tableau de chaines (insertion par dichotomie ; Locale : ordre
  de localeCompare, sinon ordre des octets) }
Procedure SortStrArr(Var A : TStrArr; Locale : Boolean);
Var K, J, Lo, Hi, Mid, C : LongInt; T : AnsiString;
Begin
  For K := 1 To High(A) Do
  Begin
    T := A[K];
    Lo := 0; Hi := K - 1;
    While Lo <= Hi Do
    Begin
      Mid := (Lo + Hi) Div 2;
      If Locale Then C := LocaleCompare(A[Mid], T) Else C := AsciiCompare(A[Mid], T);
      If C <= 0 Then Lo := Mid + 1 Else Hi := Mid - 1;
    End;
    For J := K DownTo Lo + 1 Do A[J] := A[J - 1];
    A[Lo] := T;
  End;
End;

{ ---- chemins ---- }

Function IsSep(C : Char) : Boolean; Register;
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

Function HexVal(C : Char) : LongInt; Register;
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

Function Base64Dec(Const S : AnsiString) : AnsiString;
Var K, V, Bits, D : LongInt;
Begin
  Result := '';
  V := 0;
  Bits := 0;
  For K := 1 To Length(S) Do
  Begin
    D := Pos(S[K], B64Chars) - 1;
    If S[K] = '-' Then D := 62;
    If S[K] = '_' Then D := 63;
    If D < 0 Then Continue;
    V := ((V Shl 6) Or D) And $FFFFFF;
    Bits := Bits + 6;
    If Bits >= 8 Then
    Begin
      Bits := Bits - 8;
      Result := Result + Chr((V Shr Bits) And 255);
    End;
  End;
End;

{ ---- URL ---- }

Function UrlEncode(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '!', '~', '*', '''', '(', ')'] Then
      Result := Result + S[K]
    Else Result := Result + '%' + UpperS(HexStr(S[K]));
End;

Function UrlDecode(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) And (HexVal(S[K + 1]) >= 0) And (HexVal(S[K + 2]) >= 0) Then
    Begin
      Result := Result + Chr(HexVal(S[K + 1]) * 16 + HexVal(S[K + 2]));
      K := K + 3;
    End
    Else
    Begin
      Result := Result + S[K];
      Inc(K);
    End;
  End;
End;

{ nom de paquet dans une URL du registre : @scope/nom -> @scope%2fnom }
Function EscapePkgName(Const N : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(N, '/', '%2f');
End;

{ ---- UTF-8 -> page de code 850 (console d'OS2-Zero) ---- }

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

Function Utf8ToCon(Const S : AnsiString) : AnsiString;
Var K, U, N, C, J : LongInt;
Begin
  { demande 366 : texte tout en ASCII (le cas courant) rendu tel quel, et
    sinon resultat ecrit en place (au plus Length(S) caracteres) ; avant,
    Result := Result + S[K] recopiait tout le texte a chaque caractere
    (npm ls --json --long : un quart du temps) }
  K := 1;
  While (K <= Length(S)) And (Ord(S[K]) < 128) Do Inc(K);
  If K > Length(S) Then
  Begin
    Result := S;
    Exit;
  End;
  SetLength(Result, Length(S));
  J := 0;
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then
    Begin
      Inc(J);
      Result[J] := Chr(C);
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
      Inc(J);
      Result[J] := '?';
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
    Inc(J);
    Result[J] := Chr(UnicodeTo850(U));
  End;
  SetLength(Result, J);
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

{ duree au format de "ms" : 432ms, 2s, 1m }
Function FmtMs(Ms : Int64) : AnsiString;
Begin
  If Ms >= 86400000 Then Result := IStr((Ms + 43200000) Div 86400000) + 'd'
  Else If Ms >= 3600000 Then Result := IStr((Ms + 1800000) Div 3600000) + 'h'
  Else If Ms >= 60000 Then Result := IStr((Ms + 30000) Div 60000) + 'm'
  Else If Ms >= 1000 Then Result := IStr((Ms + 500) Div 1000) + 's'
  Else Result := IStr(Ms) + 'ms';
End;

{ date ISO 8601 (2024-01-02T03:04:05.678Z) d'un temps Unix en ms }
Function IsoDate(Ms : Int64) : AnsiString;
Var Days, Z, Era, Doe, Yoe, Y, Doy, Mp, D, M, Rem : Int64;
  Function Two(V : Int64) : AnsiString;
  Begin
    Result := IStr(V);
    If Length(Result) < 2 Then Result := '0' + Result;
  End;
Begin
  Days := Ms Div 86400000;
  Rem := Ms Mod 86400000;
  Z := Days + 719468;
  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  Result := IStr(Y) + '-' + Two(M) + '-' + Two(D) + 'T' + Two(Rem Div 3600000) + ':' +
    Two((Rem Div 60000) Mod 60) + ':' + Two((Rem Div 1000) Mod 60) + '.';
  Rem := Rem Mod 1000;
  If Rem < 10 Then Result := Result + '00' Else If Rem < 100 Then Result := Result + '0';
  Result := Result + IStr(Rem) + 'Z';
End;

{ temps Unix (ms) d'une date ISO 8601 ; -1 si illisible }
Function ParseIsoDate(Const S : AnsiString) : Int64;
Var Y, Mo, D, H, Mi, Se, Ms : Int64;
Begin
  Result := -1;
  If Length(S) < 10 Then Exit;
  If Not ParseInt(Copy(S, 1, 4), Y) Or Not ParseInt(Copy(S, 6, 2), Mo) Or Not ParseInt(Copy(S, 9, 2), D) Then Exit;
  H := 0; Mi := 0; Se := 0; Ms := 0;
  If Length(S) >= 19 Then
  Begin
    ParseInt(Copy(S, 12, 2), H);
    ParseInt(Copy(S, 15, 2), Mi);
    ParseInt(Copy(S, 18, 2), Se);
    If (Length(S) >= 23) And (S[20] = '.') Then ParseInt(Copy(S, 21, 3), Ms);
  End;
  Result := Int64(DaysFromCivil(Y, Mo, D)) * 86400000 + H * 3600000 + Mi * 60000 + Se * 1000 + Ms;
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
  Move(Pointer(S)^, B.D[B.L + 1], N);
  B.L := B.L + N;
End;

Procedure SBAddC(Var B : TSBuf; C : Char); Register;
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
  JFilterVersions : Boolean;    { analyse d'un document du registre : ne garder
                                  que les champs utiles des versions }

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

Function JKeepVersionKey(Const K : AnsiString) : Boolean;
Begin
  Result := (K = 'name') Or (K = 'version') Or (K = 'dependencies') Or
    (K = 'optionalDependencies') Or (K = 'peerDependencies') Or
    (K = 'peerDependenciesMeta') Or (K = 'bundleDependencies') Or
    (K = 'bundledDependencies') Or (K = 'engines') Or (K = 'os') Or
    (K = 'cpu') Or (K = 'libc') Or (K = 'bin') Or (K = 'directories') Or
    (K = 'dist') Or (K = 'deprecated') Or (K = 'hasInstallScript') Or
    (K = '_hasShrinkwrap') Or (K = 'license') Or (K = 'funding') Or
    (K = 'acceptDependencies');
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
          If JFilterVersions And (Depth = 2) And (PKey = '#v') And Not JKeepVersionKey(Key) Then
          Begin
            If Not JSkipVal(T, P) Then
            Begin
              JErr := 'Unexpected end of JSON input';
              JFree(Result);
              Result := Nil;
              Exit;
            End;
          End
          Else
          Begin
            If (Depth = 0) And (Key = 'versions') Then V := JParseVal(T, P, Depth + 1, '#versions')
            Else If (Depth = 1) And (PKey = '#versions') Then V := JParseVal(T, P, Depth + 1, '#v')
            Else V := JParseVal(T, P, Depth + 1, Key);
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
Function JKeyRank(Const K : AnsiString; Const Pref : TStrArr) : LongInt;
Begin
  Result := IndexStr(Pref, K);
End;

Procedure JSortNice(P : PJ; Const Pref : TStrArr);
Var K, J, C : LongInt; Tk : AnsiString; Tv : PJ;
  Function Cmp(I1, I2 : LongInt) : LongInt;
  Var Ra, Rb : LongInt; Oa, Ob : Boolean;
  Begin
    Oa := JIsObj(P^.Vals[I1]);
    Ob := JIsObj(P^.Vals[I2]);
    If Oa <> Ob Then
    Begin
      If Oa Then Result := 1 Else Result := -1;
      Exit;
    End;
    Ra := JKeyRank(P^.Keys[I1], Pref);
    Rb := JKeyRank(P^.Keys[I2], Pref);
    If (Ra >= 0) And (Rb < 0) Then Result := -1
    Else If (Rb >= 0) And (Ra < 0) Then Result := 1
    Else If (Ra >= 0) And (Rb >= 0) Then Result := Ra - Rb
    Else Result := LocaleCompare(P^.Keys[I1], P^.Keys[I2]);
  End;
Begin
  If P = Nil Then Exit;
  If P^.K = JARR Then
  Begin
    For K := 0 To P^.N - 1 Do JSortNice(P^.Vals[K], Pref);
    Exit;
  End;
  If P^.K <> JOBJ Then Exit;
  For K := 0 To P^.N - 1 Do JSortNice(P^.Vals[K], Pref);
  { tri par insertion stable }
  For K := 1 To P^.N - 1 Do
  Begin
    J := K;
    While J > 0 Do
    Begin
      C := Cmp(J - 1, J);
      If C <= 0 Then Break;
      Tk := P^.Keys[J]; P^.Keys[J] := P^.Keys[J - 1]; P^.Keys[J - 1] := Tk;
      Tv := P^.Vals[J]; P^.Vals[J] := P^.Vals[J - 1]; P^.Vals[J - 1] := Tv;
      Dec(J);
    End;
  End;
End;

{ trie les cles d'un objet seulement (localeCompare), comme npm pour les
  listes de dependances de package.json }
Procedure JSortKeys(P : PJ);
Var K, J : LongInt; Tk : AnsiString; Tv : PJ;
Begin
  If (P = Nil) Or (P^.K <> JOBJ) Then Exit;
  For K := 1 To P^.N - 1 Do
  Begin
    J := K;
    While (J > 0) And (LocaleCompare(P^.Keys[J - 1], P^.Keys[J]) > 0) Do
    Begin
      Tk := P^.Keys[J]; P^.Keys[J] := P^.Keys[J - 1]; P^.Keys[J - 1] := Tk;
      Tv := P^.Vals[J]; P^.Vals[J] := P^.Vals[J - 1]; P^.Vals[J - 1] := Tv;
      Dec(J);
    End;
  End;
End;

{ fichier JSON : texte, indentation et fin de ligne d'origine (comme
  json-parse-even-better-errors) }
Function DetectIndent(Const T : AnsiString) : AnsiString;
Var K, St : LongInt;
Begin
  Result := '  ';
  K := Pos(#10, T);
  If K = 0 Then Exit;
  Inc(K);
  St := K;
  While (K <= Length(T)) And (T[K] In [' ', #9]) Do Inc(K);
  If K > St Then Result := Copy(T, St, K - St);
End;

Function DetectNewline(Const T : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Pos(#10, T);
  If (K > 1) And (T[K - 1] = #13) Then Result := #13#10 Else Result := #10;
End;

Function JReadFile(Const Path : AnsiString; Var Ind, Nl : AnsiString) : PJ;
Var T : AnsiString;
Begin
  Result := Nil;
  Ind := '  ';
  Nl := #10;
  If Not FileRead(Path, T) Then
  Begin
    JErr := 'ENOENT';
    Exit;
  End;
  Ind := DetectIndent(T);
  Nl := DetectNewline(T);
  Result := JParse(T);
End;

Function JWriteFile(Const Path : AnsiString; P : PJ; Const Ind, Nl : AnsiString) : Boolean;
Var T : AnsiString;
Begin
  T := JStringify(P, Ind) + #10;
  If Nl <> #10 Then T := ReplaceAll(T, #10, Nl);
  Result := FileWrite(Path, T);
End;

{ chemin a.b[0].c dans un document }
Function JPath(P : PJ; Const Path : AnsiString) : PJ;
Var K, St : LongInt; Part : AnsiString; Idx : Int64;
Begin
  Result := P;
  K := 1;
  While (K <= Length(Path)) And (Result <> Nil) Do
  Begin
    If Path[K] = '.' Then
    Begin
      Inc(K);
      Continue;
    End;
    If Path[K] = '[' Then
    Begin
      St := K + 1;
      While (K <= Length(Path)) And (Path[K] <> ']') Do Inc(K);
      Part := Copy(Path, St, K - St);
      Inc(K);
      If (Length(Part) >= 2) And (Part[1] In ['''', '"']) Then Part := Copy(Part, 2, Length(Part) - 2);
    End
    Else
    Begin
      St := K;
      While (K <= Length(Path)) And Not (Path[K] In ['.', '[']) Do Inc(K);
      Part := Copy(Path, St, K - St);
    End;
    If Result^.K = JARR Then
    Begin
      If ParseInt(Part, Idx) And (Idx >= 0) And (Idx < Result^.N) Then Result := Result^.Vals[Idx]
      Else Result := Nil;
    End
    Else Result := JGet(Result, Part);
  End;
End;
{ ==================================================================== }
{ Partie 4 - Empreintes : SHA-1, SHA-256, SHA-512, CRC-32               }
{ ==================================================================== }

Type
  TSha1 = Record
    H : Array[0..4] Of LongWord;
    Buf : Array[0..63] Of Byte;
    BufN : LongInt;
    Total : Int64;
  End;
  TSha512 = Record
    Hh, Hl : Array[0..7] Of LongWord;   { poids forts et faibles }
    Buf : Array[0..127] Of Byte;
    BufN : LongInt;
    Total : Int64;
  End;
  TSha256 = Record
    H : Array[0..7] Of LongWord;
    Buf : Array[0..63] Of Byte;
    BufN : LongInt;
    Total : Int64;
  End;

Const
  K512H : Array[0..79] Of LongWord = (
    $428A2F98, $71374491, $B5C0FBCF, $E9B5DBA5, $3956C25B, $59F111F1, $923F82A4, $AB1C5ED5,
    $D807AA98, $12835B01, $243185BE, $550C7DC3, $72BE5D74, $80DEB1FE, $9BDC06A7, $C19BF174,
    $E49B69C1, $EFBE4786, $0FC19DC6, $240CA1CC, $2DE92C6F, $4A7484AA, $5CB0A9DC, $76F988DA,
    $983E5152, $A831C66D, $B00327C8, $BF597FC7, $C6E00BF3, $D5A79147, $06CA6351, $14292967,
    $27B70A85, $2E1B2138, $4D2C6DFC, $53380D13, $650A7354, $766A0ABB, $81C2C92E, $92722C85,
    $A2BFE8A1, $A81A664B, $C24B8B70, $C76C51A3, $D192E819, $D6990624, $F40E3585, $106AA070,
    $19A4C116, $1E376C08, $2748774C, $34B0BCB5, $391C0CB3, $4ED8AA4A, $5B9CCA4F, $682E6FF3,
    $748F82EE, $78A5636F, $84C87814, $8CC70208, $90BEFFFA, $A4506CEB, $BEF9A3F7, $C67178F2,
    $CA273ECE, $D186B8C7, $EADA7DD6, $F57D4F7F, $06F067AA, $0A637DC5, $113F9804, $1B710B35,
    $28DB77F5, $32CAAB7B, $3C9EBE0A, $431D67C4, $4CC5D4BE, $597F299C, $5FCB6FAB, $6C44198C);
  K512L : Array[0..79] Of LongWord = (
    $D728AE22, $23EF65CD, $EC4D3B2F, $8189DBBC, $F348B538, $B605D019, $AF194F9B, $DA6D8118,
    $A3030242, $45706FBE, $4EE4B28C, $D5FFB4E2, $F27B896F, $3B1696B1, $25C71235, $CF692694,
    $9EF14AD2, $384F25E3, $8B8CD5B5, $77AC9C65, $592B0275, $6EA6E483, $BD41FBD4, $831153B5,
    $EE66DFAB, $2DB43210, $98FB213F, $BEEF0EE4, $3DA88FC2, $930AA725, $E003826F, $0A0E6E70,
    $46D22FFC, $5C26C926, $5AC42AED, $9D95B3DF, $8BAF63DE, $3C77B2A8, $47EDAEE6, $1482353B,
    $4CF10364, $BC423001, $D0F89791, $0654BE30, $D6EF5218, $5565A910, $5771202A, $32BBD1B8,
    $B8D2D0C8, $5141AB53, $DF8EEB99, $E19B48A8, $C5C95A63, $E3418ACB, $7763E373, $D6B2B8A3,
    $5DEFB2FC, $43172F60, $A1F0AB72, $1A6439EC, $23631E28, $DE82BDE9, $B2C67915, $E372532B,
    $EA26619C, $21C0C207, $CDE0EB1E, $EE6ED178, $72176FBA, $A2C898A6, $BEF90DAE, $131C471B,
    $23047D84, $40C72493, $15C9BEBC, $9C100D4C, $CB3E42B6, $FC657E2A, $3AD6FAEC, $4A475817);
  K256 : Array[0..63] Of LongWord = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2);

{ les blocs de SHA-1 et SHA-256 font leurs rotations eux-memes (decalages
  par une constante : une instruction chacun) }
{ ---- SHA-1 ---- }

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H[0] := $67452301; C.H[1] := $EFCDAB89; C.H[2] := $98BADCFE;
  C.H[3] := $10325476; C.H[4] := $C3D2E1F0;
  C.BufN := 0;
  C.Total := 0;
End;

Procedure Sha1Block(Var C : TSha1; P : PByte);
Var W : Array[0..79] Of LongWord; A, B, Cc, D, E, K, T : LongWord; I : LongInt;
Begin
  For I := 0 To 15 Do
    W[I] := (LongWord(P[I * 4]) Shl 24) Or (LongWord(P[I * 4 + 1]) Shl 16) Or
            (LongWord(P[I * 4 + 2]) Shl 8) Or LongWord(P[I * 4 + 3]);
  For I := 16 To 79 Do
  Begin
    T := W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16];
    W[I] := (T Shl 1) Or (T Shr 31);
  End;
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3]; E := C.H[4];
  { quatre boucles de 20 tours (fonction et constante de chaque quart) }
  K := $5A827999;
  For I := 0 To 19 Do
  Begin
    T := ((A Shl 5) Or (A Shr 27)) + ((B And Cc) Or ((Not B) And D)) + E + K + W[I];
    E := D; D := Cc; Cc := (B Shl 30) Or (B Shr 2); B := A; A := T;
  End;
  K := $6ED9EBA1;
  For I := 20 To 39 Do
  Begin
    T := ((A Shl 5) Or (A Shr 27)) + (B Xor Cc Xor D) + E + K + W[I];
    E := D; D := Cc; Cc := (B Shl 30) Or (B Shr 2); B := A; A := T;
  End;
  K := $8F1BBCDC;
  For I := 40 To 59 Do
  Begin
    T := ((A Shl 5) Or (A Shr 27)) + ((B And Cc) Or (B And D) Or (Cc And D)) + E + K + W[I];
    E := D; D := Cc; Cc := (B Shl 30) Or (B Shr 2); B := A; A := T;
  End;
  K := $CA62C1D6;
  For I := 60 To 79 Do
  Begin
    T := ((A Shl 5) Or (A Shr 27)) + (B Xor Cc Xor D) + E + K + W[I];
    E := D; D := Cc; Cc := (B Shl 30) Or (B Shr 2); B := A; A := T;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc;
  C.H[3] := C.H[3] + D; C.H[4] := C.H[4] + E;
End;

Procedure Sha1Update(Var C : TSha1; P : PByte; N : LongInt);
Var Take : LongInt;
Begin
  C.Total := C.Total + N;
  While N > 0 Do
  Begin
    If (C.BufN = 0) And (N >= 64) Then
    Begin
      Sha1Block(C, P);
      Inc(P, 64);
      Dec(N, 64);
      Continue;
    End;
    Take := 64 - C.BufN;
    If Take > N Then Take := N;
    Move(P^, C.Buf[C.BufN], Take);
    C.BufN := C.BufN + Take;
    Inc(P, Take);
    Dec(N, Take);
    If C.BufN = 64 Then
    Begin
      Sha1Block(C, @C.Buf[0]);
      C.BufN := 0;
    End;
  End;
End;

Function Sha1Final(Var C : TSha1) : AnsiString;
Var Pad : Array[0..71] Of Byte; Bits : Int64; N, I : LongInt;
Begin
  Bits := C.Total * 8;
  FillChar(Pad, SizeOf(Pad), 0);
  Pad[0] := $80;
  If C.BufN < 56 Then N := 56 - C.BufN Else N := 120 - C.BufN;
  Sha1Update(C, @Pad[0], N);
  For I := 0 To 7 Do Pad[I] := (Bits Shr ((7 - I) * 8)) And 255;
  Sha1Update(C, @Pad[0], 8);
  SetLength(Result, 20);
  For I := 0 To 4 Do
  Begin
    Result[I * 4 + 1] := Chr((C.H[I] Shr 24) And 255);
    Result[I * 4 + 2] := Chr((C.H[I] Shr 16) And 255);
    Result[I * 4 + 3] := Chr((C.H[I] Shr 8) And 255);
    Result[I * 4 + 4] := Chr(C.H[I] And 255);
  End;
End;

{ ---- SHA-256 ---- }

Procedure Sha256Init(Var C : TSha256);
Begin
  C.H[0] := $6a09e667; C.H[1] := $bb67ae85; C.H[2] := $3c6ef372; C.H[3] := $a54ff53a;
  C.H[4] := $510e527f; C.H[5] := $9b05688c; C.H[6] := $1f83d9ab; C.H[7] := $5be0cd19;
  C.BufN := 0;
  C.Total := 0;
End;

Procedure Sha256Block(Var C : TSha256; P : PByte);
Var W : Array[0..63] Of LongWord; A, B, Cc, D, E, F, G, H, S0, S1, T1, T2, X : LongWord; I : LongInt;
Begin
  For I := 0 To 15 Do
    W[I] := (LongWord(P[I * 4]) Shl 24) Or (LongWord(P[I * 4 + 1]) Shl 16) Or
            (LongWord(P[I * 4 + 2]) Shl 8) Or LongWord(P[I * 4 + 3]);
  For I := 16 To 63 Do
  Begin
    X := W[I - 15];
    S0 := ((X Shr 7) Or (X Shl 25)) Xor ((X Shr 18) Or (X Shl 14)) Xor (X Shr 3);
    X := W[I - 2];
    S1 := ((X Shr 17) Or (X Shl 15)) Xor ((X Shr 19) Or (X Shl 13)) Xor (X Shr 10);
    W[I] := W[I - 16] + S0 + W[I - 7] + S1;
  End;
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  E := C.H[4]; F := C.H[5]; G := C.H[6]; H := C.H[7];
  For I := 0 To 63 Do
  Begin
    S1 := ((E Shr 6) Or (E Shl 26)) Xor ((E Shr 11) Or (E Shl 21)) Xor ((E Shr 25) Or (E Shl 7));
    T1 := H + S1 + ((E And F) Xor ((Not E) And G)) + K256[I] + W[I];
    S0 := ((A Shr 2) Or (A Shl 30)) Xor ((A Shr 13) Or (A Shl 19)) Xor ((A Shr 22) Or (A Shl 10));
    T2 := S0 + ((A And B) Xor (A And Cc) Xor (B And Cc));
    H := G; G := F; F := E; E := D + T1; D := Cc; Cc := B; B := A; A := T1 + T2;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
  C.H[4] := C.H[4] + E; C.H[5] := C.H[5] + F; C.H[6] := C.H[6] + G; C.H[7] := C.H[7] + H;
End;

Procedure Sha256Update(Var C : TSha256; P : PByte; N : LongInt);
Var Take : LongInt;
Begin
  C.Total := C.Total + N;
  While N > 0 Do
  Begin
    Take := 64 - C.BufN;
    If Take > N Then Take := N;
    Move(P^, C.Buf[C.BufN], Take);
    C.BufN := C.BufN + Take;
    Inc(P, Take);
    Dec(N, Take);
    If C.BufN = 64 Then
    Begin
      Sha256Block(C, @C.Buf[0]);
      C.BufN := 0;
    End;
  End;
End;

Function Sha256Final(Var C : TSha256) : AnsiString;
Var Pad : Array[0..71] Of Byte; Bits : Int64; N, I : LongInt;
Begin
  Bits := C.Total * 8;
  FillChar(Pad, SizeOf(Pad), 0);
  Pad[0] := $80;
  If C.BufN < 56 Then N := 56 - C.BufN Else N := 120 - C.BufN;
  Sha256Update(C, @Pad[0], N);
  For I := 0 To 7 Do Pad[I] := (Bits Shr ((7 - I) * 8)) And 255;
  Sha256Update(C, @Pad[0], 8);
  SetLength(Result, 32);
  For I := 0 To 7 Do
  Begin
    Result[I * 4 + 1] := Chr((C.H[I] Shr 24) And 255);
    Result[I * 4 + 2] := Chr((C.H[I] Shr 16) And 255);
    Result[I * 4 + 3] := Chr((C.H[I] Shr 8) And 255);
    Result[I * 4 + 4] := Chr(C.H[I] And 255);
  End;
End;

{ ---- SHA-512 ---- }

Procedure Sha512Init(Var C : TSha512);
Begin
  C.Hh[0] := $6A09E667; C.Hl[0] := $F3BCC908; C.Hh[1] := $BB67AE85; C.Hl[1] := $84CAA73B;
  C.Hh[2] := $3C6EF372; C.Hl[2] := $FE94F82B; C.Hh[3] := $A54FF53A; C.Hl[3] := $5F1D36F1;
  C.Hh[4] := $510E527F; C.Hl[4] := $ADE682D1; C.Hh[5] := $9B05688C; C.Hl[5] := $2B3E6C1F;
  C.Hh[6] := $1F83D9AB; C.Hl[6] := $FB41BD6B; C.Hh[7] := $5BE0CD19; C.Hl[7] := $137E2179;
  C.BufN := 0;
  C.Total := 0;
End;

{ bloc de 128 octets ; chaque mot de 64 bits est fait de deux LongWord
  (h : poids forts, l : poids faibles) : OS2PC decale un QWord bit par
  bit (boucle du runtime) alors qu'un LongWord se decale en une
  instruction. Rotation a droite de n < 32 : h' = h Shr n Or l Shl
  (32 - n), l' = l Shr n Or h Shl (32 - n) ; de n >= 32 : la meme sur
  les deux moities echangees. Addition : retenue des poids faibles par
  comparaison (Lo + X < X). }
Procedure Sha512Block(Var C : TSha512; P : PByte);
Var Wh, Wl : Array[0..79] Of LongWord;
    Ah, Al, Bh, Bl, Ch, Cl, Dh, Dl, Eh, El, Fh, Fl, Gh, Gl, Hh, Hl : LongWord;
    Xh, Xl, Sh, Sl, Th, Tl, U : LongWord; I : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    Wh[I] := (LongWord(P[I * 8]) Shl 24) Or (LongWord(P[I * 8 + 1]) Shl 16) Or
             (LongWord(P[I * 8 + 2]) Shl 8) Or LongWord(P[I * 8 + 3]);
    Wl[I] := (LongWord(P[I * 8 + 4]) Shl 24) Or (LongWord(P[I * 8 + 5]) Shl 16) Or
             (LongWord(P[I * 8 + 6]) Shl 8) Or LongWord(P[I * 8 + 7]);
  End;
  For I := 16 To 79 Do
  Begin
    { s0 = ror 1 Xor ror 8 Xor shr 7 de W[I - 15] }
    Xh := Wh[I - 15]; Xl := Wl[I - 15];
    Sh := ((Xh Shr 1) Or (Xl Shl 31)) Xor ((Xh Shr 8) Or (Xl Shl 24)) Xor (Xh Shr 7);
    Sl := ((Xl Shr 1) Or (Xh Shl 31)) Xor ((Xl Shr 8) Or (Xh Shl 24)) Xor ((Xl Shr 7) Or (Xh Shl 25));
    { + W[I - 16] }
    Tl := Sl + Wl[I - 16]; Th := Sh + Wh[I - 16];
    If Tl < Sl Then Inc(Th);
    { s1 = ror 19 Xor ror 61 Xor shr 6 de W[I - 2] }
    Xh := Wh[I - 2]; Xl := Wl[I - 2];
    Sh := ((Xh Shr 19) Or (Xl Shl 13)) Xor ((Xl Shr 29) Or (Xh Shl 3)) Xor (Xh Shr 6);
    Sl := ((Xl Shr 19) Or (Xh Shl 13)) Xor ((Xh Shr 29) Or (Xl Shl 3)) Xor ((Xl Shr 6) Or (Xh Shl 26));
    U := Tl + Sl; Th := Th + Sh;
    If U < Sl Then Inc(Th);
    { + W[I - 7] }
    Tl := U + Wl[I - 7]; Th := Th + Wh[I - 7];
    If Tl < U Then Inc(Th);
    Wh[I] := Th; Wl[I] := Tl;
  End;
  Ah := C.Hh[0]; Al := C.Hl[0]; Bh := C.Hh[1]; Bl := C.Hl[1];
  Ch := C.Hh[2]; Cl := C.Hl[2]; Dh := C.Hh[3]; Dl := C.Hl[3];
  Eh := C.Hh[4]; El := C.Hl[4]; Fh := C.Hh[5]; Fl := C.Hl[5];
  Gh := C.Hh[6]; Gl := C.Hl[6]; Hh := C.Hh[7]; Hl := C.Hl[7];
  For I := 0 To 79 Do
  Begin
    { T1 = H + S1(E) + Ch(E, F, G) + K[I] + W[I] }
    Sh := ((Eh Shr 14) Or (El Shl 18)) Xor ((Eh Shr 18) Or (El Shl 14)) Xor ((El Shr 9) Or (Eh Shl 23));
    Sl := ((El Shr 14) Or (Eh Shl 18)) Xor ((El Shr 18) Or (Eh Shl 14)) Xor ((Eh Shr 9) Or (El Shl 23));
    Tl := Hl + Sl; Th := Hh + Sh;
    If Tl < Sl Then Inc(Th);
    Xl := (El And Fl) Xor ((Not El) And Gl);
    U := Tl + Xl; Th := Th + ((Eh And Fh) Xor ((Not Eh) And Gh));
    If U < Xl Then Inc(Th);
    Xl := K512L[I];
    Tl := U + Xl; Th := Th + K512H[I];
    If Tl < Xl Then Inc(Th);
    Xl := Wl[I];
    U := Tl + Xl; Th := Th + Wh[I];
    If U < Xl Then Inc(Th);
    Tl := U;
    { T2 = S0(A) + Maj(A, B, C) }
    Sh := ((Ah Shr 28) Or (Al Shl 4)) Xor ((Al Shr 2) Or (Ah Shl 30)) Xor ((Al Shr 7) Or (Ah Shl 25));
    Sl := ((Al Shr 28) Or (Ah Shl 4)) Xor ((Ah Shr 2) Or (Al Shl 30)) Xor ((Ah Shr 7) Or (Al Shl 25));
    Xl := (Al And Bl) Xor (Al And Cl) Xor (Bl And Cl);
    U := Sl + Xl; Sh := Sh + ((Ah And Bh) Xor (Ah And Ch) Xor (Bh And Ch));
    If U < Xl Then Inc(Sh);
    Sl := U;
    { decalage des variables ; E = D + T1, A = T1 + T2 }
    Hh := Gh; Hl := Gl; Gh := Fh; Gl := Fl; Fh := Eh; Fl := El;
    El := Dl + Tl; Eh := Dh + Th;
    If El < Tl Then Inc(Eh);
    Dh := Ch; Dl := Cl; Ch := Bh; Cl := Bl; Bh := Ah; Bl := Al;
    Al := Tl + Sl; Ah := Th + Sh;
    If Al < Sl Then Inc(Ah);
  End;
  U := C.Hl[0] + Al; C.Hh[0] := C.Hh[0] + Ah; If U < Al Then Inc(C.Hh[0]); C.Hl[0] := U;
  U := C.Hl[1] + Bl; C.Hh[1] := C.Hh[1] + Bh; If U < Bl Then Inc(C.Hh[1]); C.Hl[1] := U;
  U := C.Hl[2] + Cl; C.Hh[2] := C.Hh[2] + Ch; If U < Cl Then Inc(C.Hh[2]); C.Hl[2] := U;
  U := C.Hl[3] + Dl; C.Hh[3] := C.Hh[3] + Dh; If U < Dl Then Inc(C.Hh[3]); C.Hl[3] := U;
  U := C.Hl[4] + El; C.Hh[4] := C.Hh[4] + Eh; If U < El Then Inc(C.Hh[4]); C.Hl[4] := U;
  U := C.Hl[5] + Fl; C.Hh[5] := C.Hh[5] + Fh; If U < Fl Then Inc(C.Hh[5]); C.Hl[5] := U;
  U := C.Hl[6] + Gl; C.Hh[6] := C.Hh[6] + Gh; If U < Gl Then Inc(C.Hh[6]); C.Hl[6] := U;
  U := C.Hl[7] + Hl; C.Hh[7] := C.Hh[7] + Hh; If U < Hl Then Inc(C.Hh[7]); C.Hl[7] := U;
End;

Procedure Sha512Update(Var C : TSha512; P : PByte; N : LongInt);
Var Take : LongInt;
Begin
  C.Total := C.Total + N;
  While N > 0 Do
  Begin
    If (C.BufN = 0) And (N >= 128) Then
    Begin
      Sha512Block(C, P);
      Inc(P, 128);
      Dec(N, 128);
      Continue;
    End;
    Take := 128 - C.BufN;
    If Take > N Then Take := N;
    Move(P^, C.Buf[C.BufN], Take);
    C.BufN := C.BufN + Take;
    Inc(P, Take);
    Dec(N, Take);
    If C.BufN = 128 Then
    Begin
      Sha512Block(C, @C.Buf[0]);
      C.BufN := 0;
    End;
  End;
End;

Function Sha512Final(Var C : TSha512) : AnsiString;
Var Pad : Array[0..143] Of Byte; Bits : Int64; N, I, J : LongInt;
Begin
  Bits := C.Total * 8;
  FillChar(Pad, SizeOf(Pad), 0);
  Pad[0] := $80;
  If C.BufN < 112 Then N := 112 - C.BufN Else N := 240 - C.BufN;
  Sha512Update(C, @Pad[0], N);
  FillChar(Pad, 16, 0);
  For I := 0 To 7 Do Pad[8 + I] := (Bits Shr ((7 - I) * 8)) And 255;
  Sha512Update(C, @Pad[0], 16);
  SetLength(Result, 64);
  For I := 0 To 7 Do
    For J := 0 To 3 Do
    Begin
      Result[I * 8 + J + 1] := Chr((C.Hh[I] Shr ((3 - J) * 8)) And 255);
      Result[I * 8 + J + 5] := Chr((C.Hl[I] Shr ((3 - J) * 8)) And 255);
    End;
End;

Function Sha1Of(Const S : AnsiString) : AnsiString;
Var C : TSha1;
Begin
  Sha1Init(C);
  If S <> '' Then Sha1Update(C, PByte(Pointer(S)), Length(S));
  Result := Sha1Final(C);
End;

Function Sha256Of(Const S : AnsiString) : AnsiString;
Var C : TSha256;
Begin
  Sha256Init(C);
  If S <> '' Then Sha256Update(C, PByte(Pointer(S)), Length(S));
  Result := Sha256Final(C);
End;

Function Sha512Of(Const S : AnsiString) : AnsiString;
Var C : TSha512;
Begin
  Sha512Init(C);
  If S <> '' Then Sha512Update(C, PByte(Pointer(S)), Length(S));
  Result := Sha512Final(C);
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

{ "integrity" (Subresource Integrity) : sha512-<base64> }
Function SriSha512(Const Data : AnsiString) : AnsiString;
Begin
  Result := 'sha512-' + Base64Enc(Sha512Of(Data));
End;

{ verifie Data contre une chaine integrity (sha512-.. sha1-.. ; plusieurs
  separees par des blancs) ou un shasum hexadecimal (sha1) }
Function CheckIntegrity(Const Data, Integ, ShaSum : AnsiString) : Boolean;
Var Parts : TStrArr; K : LongInt; P, Alg, V : AnsiString; Any : Boolean;
Begin
  Any := False;
  Parts := SplitWords(Integ);
  For K := 0 To High(Parts) Do
  Begin
    P := Parts[K];
    If Pos('?', P) > 0 Then P := Copy(P, 1, Pos('?', P) - 1);
    Alg := Copy(P, 1, Pos('-', P) - 1);
    V := Copy(P, Pos('-', P) + 1, Length(P));
    If Alg = 'sha512' Then
    Begin
      Any := True;
      If Base64Enc(Sha512Of(Data)) <> V Then
      Begin
        Result := False;
        Exit;
      End;
      Result := True;
      Exit;
    End;
  End;
  For K := 0 To High(Parts) Do
  Begin
    P := Parts[K];
    Alg := Copy(P, 1, Pos('-', P) - 1);
    V := Copy(P, Pos('-', P) + 1, Length(P));
    If Alg = 'sha1' Then
    Begin
      Any := True;
      If Base64Enc(Sha1Of(Data)) <> V Then
      Begin
        Result := False;
        Exit;
      End;
    End
    Else If Alg = 'sha256' Then
    Begin
      Any := True;
      If Base64Enc(Sha256Of(Data)) <> V Then
      Begin
        Result := False;
        Exit;
      End;
    End;
  End;
  If (Not Any) And (ShaSum <> '') Then
    If LowerS(HexStr(Sha1Of(Data))) <> LowerS(ShaSum) Then
    Begin
      Result := False;
      Exit;
    End;
  Result := True;
End;
{ ==================================================================== }
{ Partie 5 - Compression : deflate (zlib niveau 9, repris de            }
{ TOOLS/MKZEXE.PAS et APPS/ANYMP4.PAS) et inflate (meme algorithme que  }
{ le noyau) ; gzip                                                      }
{ ==================================================================== }

Type TEABuffer=Array[0..2147483000] Of Byte; PEABuffer=^TEABuffer;

{ ===== Deflate (niveau 9) : zlib porte en Pascal, repris de APPS/ANYMP4.PAS ===== }
Const
 ZLWSize = 32768;
 ZLWMask = 32767;
 ZLHashMask = 32767;
 ZLHashShift = 5;
 ZLLitBuf = 16384;
 ZLPendSize = 65536;
 ZLSymEnd = 49149;
 ZLWinSize = 65536;
 ZLMaxDist = 32506;
 ZLMinLook = 262;
 ZLHeapSize = 573;
 ZLCfg: Array[0..9,0..3] Of LongInt = (
  (0,0,0,0),(4,4,8,4),(4,5,16,8),(4,6,32,32),(4,4,16,16),(8,16,32,32),
  (8,16,128,128),(8,32,128,256),(32,128,258,1024),(32,258,258,4096));
 ZLExtraL: Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,
  4,4,4,5,5,5,5,0);
 ZLExtraD: Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,
  9,10,10,11,11,12,12,13,13);
 ZLExtraBL: Array[0..18] Of LongInt = (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,3,7);
 ZLBLOrder: Array[0..18] Of Byte = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,
  15);
Type
 ZLCt = Record
  Fc,Dl: Word;
 End;
 ZLTree = Array[0..572] Of ZLCt;
 ZLWArr = Array[0..65535] Of Word;
 PZLWArr = ^ZLWArr;
Var
 ZLIn,ZLOut,ZLWin,ZLPend: PEABuffer;
 ZLInPos,ZLAvailIn,ZLOutPos,ZLAvailOut: LongInt;
 ZLTotalIn,ZLTotalOut,ZLAdler: Int64;
 ZLPrev,ZLHead: PZLWArr;
 ZLDynL,ZLDynD,ZLBlT,ZLStL,ZLStD: ZLTree;
 ZLLMax,ZLDMax,ZLBMax: LongInt;
 ZLHeap: Array[0..572] Of LongInt;
 ZLDepth: Array[0..572] Of Byte;
 ZLBlCount: Array[0..15] Of Word;
 ZLLenCode: Array[0..255] Of Byte;
 ZLDistCode: Array[0..511] Of Byte;
 ZLBaseLen: Array[0..28] Of LongInt;
 ZLBaseDist: Array[0..29] Of LongInt;
 ZLStaticDone: Boolean;
 ZLHeapLen,ZLHeapMax: LongInt;
 ZLOptLen,ZLStaticLen: Int64;
 ZLSymNext,ZLMatches,ZLPending,ZLPendOut: LongInt;
 ZLBiBuf,ZLBiValid: LongInt;
 ZLStatus,ZLLevel,ZLLastFlush,ZLWrap: LongInt;
 ZLStrStart,ZLBlockStart,ZLLookahead,ZLInsert,ZLInsH: LongInt;
 ZLMatchLen,ZLPrevLen,ZLMatchStart,ZLPrevMatch,ZLMatchAvail: LongInt;
 ZLMaxLazy,ZLGood,ZLNice,ZLMaxChain: LongInt;
 ZLHighWater: LongInt;
Procedure ZLPutByte(C: LongInt); Register;Begin
 ZLPend^[ZLPending]:=C And 255; Inc(ZLPending);
End;
Procedure ZLPutShort(W: LongInt); Register;Begin
 ZLPutByte(W And 255); ZLPutByte((W Shr 8) And 255);
End;
Procedure ZLSendBits(Value,Len: LongInt); Register;Begin
 Value:=Value And $FFFF;
 If ZLBiValid>16-Len Then Begin
  ZLBiBuf:=(ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
  ZLPutShort(ZLBiBuf);
  ZLBiBuf:=Value Shr (16-ZLBiValid);
  ZLBiValid:=ZLBiValid+Len-16;
 End
  Else
 Begin
  ZLBiBuf:=(ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
  ZLBiValid:=ZLBiValid+Len;
 End;
End;
Procedure ZLBiFlush;Begin
 If ZLBiValid=16 Then Begin
  ZLPutShort(ZLBiBuf); ZLBiBuf:=0; ZLBiValid:=0;
 End
  Else
 If ZLBiValid>=8 Then Begin
  ZLPutByte(ZLBiBuf); ZLBiBuf:=ZLBiBuf Shr 8; ZLBiValid:=ZLBiValid-8;
 End;
End;
Procedure ZLBiWindup;Begin
 If ZLBiValid>8 Then ZLPutShort(ZLBiBuf)
  Else
 If ZLBiValid>0 Then ZLPutByte(ZLBiBuf);
 ZLBiBuf:=0; ZLBiValid:=0;
End;
Function ZLBiReverse(Code,Len: LongInt): LongInt;
Var
 Res: LongInt;
Begin
 Res:=0;
 Repeat
  Res:=Res Or (Code And 1); Code:=Code Shr 1; Res:=Res Shl 1; Dec(Len);
 Until Len<=0;
 ZLBiReverse:=Res Shr 1;
End;
Procedure ZLGenCodes(Var Tree: ZLTree; MaxCode: LongInt);
Var
 NextCode: Array[0..15] Of LongInt;
 Code,Bits,N,Len: LongInt;
Begin
 Code:=0;
 For Bits:=1 To 15 Do Begin
  Code:=((Code+ZLBlCount[Bits-1]) Shl 1) And $FFFF; NextCode[Bits]:=Code;
 End;
 For N:=0 To MaxCode Do Begin
  Len:=Tree[N].Dl;
  If Len<>0 Then Begin
   Tree[N].Fc:=ZLBiReverse(NextCode[Len],Len); NextCode[Len]:=(NextCode[Len]+1)
    And $FFFF;
  End;
 End;
End;
Procedure ZLStaticInit;
Var
 N,Bits,Length,Code,Dist: LongInt;
Begin
 If ZLStaticDone Then Exit;
 Length:=0;
 For Code:=0 To 27 Do Begin
  ZLBaseLen[Code]:=Length;
  For N:=0 To (1 Shl ZLExtraL[Code])-1 Do Begin
   ZLLenCode[Length]:=Code; Inc(Length);
  End;
 End;
 ZLLenCode[Length-1]:=28;
 Dist:=0;
 For Code:=0 To 15 Do Begin
  ZLBaseDist[Code]:=Dist;
  For N:=0 To (1 Shl ZLExtraD[Code])-1 Do Begin
   ZLDistCode[Dist]:=Code; Inc(Dist);
  End;
 End;
 Dist:=Dist Shr 7;
 For Code:=16 To 29 Do Begin
  ZLBaseDist[Code]:=Dist Shl 7;
  For N:=0 To (1 Shl (ZLExtraD[Code]-7))-1 Do Begin
   ZLDistCode[256+Dist]:=Code; Inc(Dist);
  End;
 End;
 For Bits:=0 To 15 Do ZLBlCount[Bits]:=0;
 N:=0;
 While N<=143 Do Begin ZLStL[N].Dl:=8; Inc(ZLBlCount[8]); Inc(N); End;
 While N<=255 Do Begin ZLStL[N].Dl:=9; Inc(ZLBlCount[9]); Inc(N); End;
 While N<=279 Do Begin ZLStL[N].Dl:=7; Inc(ZLBlCount[7]); Inc(N); End;
 While N<=287 Do Begin ZLStL[N].Dl:=8; Inc(ZLBlCount[8]); Inc(N); End;
 ZLGenCodes(ZLStL,287);
 For N:=0 To 29 Do Begin
  ZLStD[N].Dl:=5; ZLStD[N].Fc:=ZLBiReverse(N,5);
 End;
 ZLStaticDone:=True;
End;
Function ZLDCode(Dist: LongInt): LongInt; Register;Begin
 If Dist<256 Then ZLDCode:=ZLDistCode[Dist] Else ZLDCode:=ZLDistCode[256+(Dist
  Shr 7)];
End;
Procedure ZLInitBlock;
Var
 N: LongInt;
Begin
 For N:=0 To 285 Do ZLDynL[N].Fc:=0;
 For N:=0 To 29 Do ZLDynD[N].Fc:=0;
 For N:=0 To 18 Do ZLBlT[N].Fc:=0;
 ZLDynL[256].Fc:=1;
 ZLOptLen:=0; ZLStaticLen:=0; ZLSymNext:=0; ZLMatches:=0;
End;
Function ZLSmaller(Var Tree: ZLTree; N,M: LongInt): Boolean;Begin
 ZLSmaller:=(Tree[N].Fc<Tree[M].Fc) Or ((Tree[N].Fc=Tree[M].Fc) And (ZLDepth[
  N]<=ZLDepth[M]));
End;
Procedure ZLPqDownHeap(Var Tree: ZLTree; K: LongInt);
Var
 V,J: LongInt;
Begin
 V:=ZLHeap[K]; J:=K Shl 1;
 While J<=ZLHeapLen Do Begin
  If (J<ZLHeapLen) And ZLSmaller(Tree,ZLHeap[J+1],ZLHeap[J]) Then Inc(J);
  If ZLSmaller(Tree,V,ZLHeap[J]) Then Break;
  ZLHeap[K]:=ZLHeap[J]; K:=J; J:=J Shl 1;
 End;
 ZLHeap[K]:=V;
End;
Procedure ZLGenBitLen(Var Tree: ZLTree; Which,MaxCode: LongInt);
Var
 Base,MaxLength,H,N,M,Bits,XBits,Overflow,F: LongInt;
Begin
 Overflow:=0;
 Case Which Of
  0: Begin Base:=257; MaxLength:=15; End;
  1: Begin Base:=0; MaxLength:=15; End;
  Else Begin Base:=0; MaxLength:=7; End;
 End;
 For Bits:=0 To 15 Do ZLBlCount[Bits]:=0;
 Tree[ZLHeap[ZLHeapMax]].Dl:=0;
 For H:=ZLHeapMax+1 To ZLHeapSize-1 Do Begin
  N:=ZLHeap[H];
  Bits:=Tree[Tree[N].Dl].Dl+1;
  If Bits>MaxLength Then Begin Bits:=MaxLength; Inc(Overflow); End;
  Tree[N].Dl:=Bits;
  If N<=MaxCode Then Begin
   Inc(ZLBlCount[Bits]);
   XBits:=0;
   If N>=Base Then Begin
    Case Which Of
     0: XBits:=ZLExtraL[N-Base];
     1: XBits:=ZLExtraD[N-Base];
     Else XBits:=ZLExtraBL[N-Base];
    End;
   End;
   F:=Tree[N].Fc;
   ZLOptLen:=ZLOptLen+Int64(F)*(Bits+XBits);
   If Which=0 Then ZLStaticLen:=ZLStaticLen+Int64(F)*(ZLStL[N].Dl+XBits)
    Else If Which=1 Then ZLStaticLen:=ZLStaticLen+Int64(F)*(ZLStD[N].Dl+XBits);
  End;
 End;
 If Overflow=0 Then Exit;
 H:=ZLHeapSize;
 Repeat
  Bits:=MaxLength-1;
  While ZLBlCount[Bits]=0 Do Dec(Bits);
  Dec(ZLBlCount[Bits]);
  ZLBlCount[Bits+1]:=ZLBlCount[Bits+1]+2;
  Dec(ZLBlCount[MaxLength]);
  Overflow:=Overflow-2;
 Until Overflow<=0;
 Bits:=MaxLength;
 While Bits<>0 Do Begin
  N:=ZLBlCount[Bits];
  While N<>0 Do Begin
   Dec(H); M:=ZLHeap[H];
   If M<=MaxCode Then Begin
    If Tree[M].Dl<>Bits Then Begin
     ZLOptLen:=ZLOptLen+(Int64(Bits)-Tree[M].Dl)*Tree[M].Fc;
     Tree[M].Dl:=Bits;
    End;
    Dec(N);
   End;
  End;
  Dec(Bits);
 End;
End;
Procedure ZLBuildTree(Var Tree: ZLTree; Which: LongInt; Var MaxCodeOut:
 LongInt);
Var
 Elems,N,M,Node,MaxCode: LongInt;
Begin
 Case Which Of
  0: Elems:=286;
  1: Elems:=30;
  Else Elems:=19;
 End;
 MaxCode:=-1; ZLHeapLen:=0; ZLHeapMax:=ZLHeapSize;
 For N:=0 To Elems-1 Do Begin
  If Tree[N].Fc<>0 Then Begin
   Inc(ZLHeapLen); ZLHeap[ZLHeapLen]:=N; MaxCode:=N; ZLDepth[N]:=0;
  End
   Else
  Tree[N].Dl:=0;
 End;
 While ZLHeapLen<2 Do Begin
  Inc(ZLHeapLen);
  If MaxCode<2 Then Begin Inc(MaxCode); Node:=MaxCode; End Else Node:=0;
  ZLHeap[ZLHeapLen]:=Node;
  Tree[Node].Fc:=1; ZLDepth[Node]:=0;
  Dec(ZLOptLen);
  If Which=0 Then ZLStaticLen:=ZLStaticLen-ZLStL[Node].Dl
   Else If Which=1 Then ZLStaticLen:=ZLStaticLen-ZLStD[Node].Dl;
 End;
 MaxCodeOut:=MaxCode;
 For N:=ZLHeapLen Div 2 DownTo 1 Do ZLPqDownHeap(Tree,N);
 Node:=Elems;
 Repeat
  N:=ZLHeap[1];
  ZLHeap[1]:=ZLHeap[ZLHeapLen]; Dec(ZLHeapLen);
  ZLPqDownHeap(Tree,1);
  M:=ZLHeap[1];
  Dec(ZLHeapMax); ZLHeap[ZLHeapMax]:=N;
  Dec(ZLHeapMax); ZLHeap[ZLHeapMax]:=M;
  Tree[Node].Fc:=(Tree[N].Fc+Tree[M].Fc) And $FFFF;
  If ZLDepth[N]>=ZLDepth[M] Then ZLDepth[Node]:=ZLDepth[N]+1 Else ZLDepth[
   Node]:=ZLDepth[M]+1;
  Tree[N].Dl:=Node; Tree[M].Dl:=Node;
  ZLHeap[1]:=Node; Inc(Node);
  ZLPqDownHeap(Tree,1);
 Until ZLHeapLen<2;
 Dec(ZLHeapMax); ZLHeap[ZLHeapMax]:=ZLHeap[1];
 ZLGenBitLen(Tree,Which,MaxCode);
 ZLGenCodes(Tree,MaxCode);
End;
Procedure ZLScanTree(Var Tree: ZLTree; MaxCode: LongInt);
Var
 N,PrevLen,CurLen,NextLen,Count,MaxCount,MinCount: LongInt;
Begin
 PrevLen:=-1; NextLen:=Tree[0].Dl; Count:=0; MaxCount:=7; MinCount:=4;
 If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End;
 Tree[MaxCode+1].Dl:=$FFFF;
 For N:=0 To MaxCode Do Begin
  CurLen:=NextLen; NextLen:=Tree[N+1].Dl;
  Inc(Count);
  If (Count<MaxCount) And (CurLen=NextLen) Then Continue
  Else If Count<MinCount Then ZLBlT[CurLen].Fc:=(ZLBlT[CurLen].Fc+Count) And
   $FFFF
  Else If CurLen<>0 Then Begin
   If CurLen<>PrevLen Then ZLBlT[CurLen].Fc:=(ZLBlT[CurLen].Fc+1) And $FFFF;
   ZLBlT[16].Fc:=(ZLBlT[16].Fc+1) And $FFFF;
  End
  Else If Count<=10 Then ZLBlT[17].Fc:=(ZLBlT[17].Fc+1) And $FFFF
  Else ZLBlT[18].Fc:=(ZLBlT[18].Fc+1) And $FFFF;
  Count:=0; PrevLen:=CurLen;
  If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End
  Else If CurLen=NextLen Then Begin MaxCount:=6; MinCount:=3; End
  Else Begin MaxCount:=7; MinCount:=4; End;
 End;
End;
Procedure ZLSendCode(C: LongInt; Var Tree: ZLTree); Register;Begin
 ZLSendBits(Tree[C].Fc,Tree[C].Dl);
End;
Procedure ZLSendTree(Var Tree: ZLTree; MaxCode: LongInt);
Var
 N,PrevLen,CurLen,NextLen,Count,MaxCount,MinCount: LongInt;
Begin
 PrevLen:=-1; NextLen:=Tree[0].Dl; Count:=0; MaxCount:=7; MinCount:=4;
 If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End;
 For N:=0 To MaxCode Do Begin
  CurLen:=NextLen; NextLen:=Tree[N+1].Dl;
  Inc(Count);
  If (Count<MaxCount) And (CurLen=NextLen) Then Continue
  Else If Count<MinCount Then Begin
   Repeat
    ZLSendCode(CurLen,ZLBlT); Dec(Count);
   Until Count=0;
  End
  Else If CurLen<>0 Then Begin
   If CurLen<>PrevLen Then Begin
    ZLSendCode(CurLen,ZLBlT); Dec(Count);
   End;
   ZLSendCode(16,ZLBlT); ZLSendBits(Count-3,2);
  End
  Else If Count<=10 Then Begin
   ZLSendCode(17,ZLBlT); ZLSendBits(Count-3,3);
  End
  Else Begin
   ZLSendCode(18,ZLBlT); ZLSendBits(Count-11,7);
  End;
  Count:=0; PrevLen:=CurLen;
  If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End
  Else If CurLen=NextLen Then Begin MaxCount:=6; MinCount:=3; End
  Else Begin MaxCount:=7; MinCount:=4; End;
 End;
End;
Function ZLBuildBlTree: LongInt;
Var
 MaxBlIndex: LongInt;
Begin
 ZLScanTree(ZLDynL,ZLLMax);
 ZLScanTree(ZLDynD,ZLDMax);
 ZLBuildTree(ZLBlT,2,ZLBMax);
 MaxBlIndex:=18;
 While MaxBlIndex>=3 Do Begin
  If ZLBlT[ZLBLOrder[MaxBlIndex]].Dl<>0 Then Break;
  Dec(MaxBlIndex);
 End;
 ZLOptLen:=ZLOptLen+3*(Int64(MaxBlIndex)+1)+5+5+4;
 ZLBuildBlTree:=MaxBlIndex;
End;
Procedure ZLSendAllTrees(LCodes,DCodes,BlCodes: LongInt);
Var
 Rank: LongInt;
Begin
 ZLSendBits(LCodes-257,5);
 ZLSendBits(DCodes-1,5);
 ZLSendBits(BlCodes-4,4);
 For Rank:=0 To BlCodes-1 Do ZLSendBits(ZLBlT[ZLBLOrder[Rank]].Dl,3);
 ZLSendTree(ZLDynL,LCodes-1);
 ZLSendTree(ZLDynD,DCodes-1);
End;
Procedure ZLStoredBlock(BufAt: LongInt; StoredLen: LongInt; Last: LongInt);Begin
 ZLSendBits(Last,3);
 ZLBiWindup;
 ZLPutShort(StoredLen And $FFFF);
 ZLPutShort((Not StoredLen) And $FFFF);
 If StoredLen<>0 Then Move(ZLWin^[BufAt],ZLPend^[ZLPending],StoredLen);
 Inc(ZLPending,StoredLen);
End;
Procedure ZLCompressBlock(Var LTree,DTree: ZLTree);
Var
 Dist,Lc,Sx,Code,Extra: LongInt;
Begin
 Sx:=0;
 If ZLSymNext<>0 Then
 Repeat
  Dist:=ZLPend^[ZLLitBuf+Sx]; Inc(Sx);
  Dist:=Dist+ZLPend^[ZLLitBuf+Sx]*256; Inc(Sx);
  Lc:=ZLPend^[ZLLitBuf+Sx]; Inc(Sx);
  If Dist=0 Then ZLSendCode(Lc,LTree)
   Else
  Begin
   Code:=ZLLenCode[Lc];
   ZLSendCode(Code+257,LTree);
   Extra:=ZLExtraL[Code];
   If Extra<>0 Then Begin
    Lc:=Lc-ZLBaseLen[Code]; ZLSendBits(Lc,Extra);
   End;
   Dec(Dist);
   Code:=ZLDCode(Dist);
   ZLSendCode(Code,DTree);
   Extra:=ZLExtraD[Code];
   If Extra<>0 Then Begin
    Dist:=Dist-ZLBaseDist[Code]; ZLSendBits(Dist,Extra);
   End;
  End;
 Until Sx>=ZLSymNext;
 ZLSendCode(256,LTree);
End;
Procedure ZLFlushBlock(BufAt,StoredLen,Last: LongInt);
Var
 OptLenB,StaticLenB: Int64;
 MaxBlIndex: LongInt;
Begin
 MaxBlIndex:=0;
 If ZLLevel>0 Then Begin
  ZLBuildTree(ZLDynL,0,ZLLMax);
  ZLBuildTree(ZLDynD,1,ZLDMax);
  MaxBlIndex:=ZLBuildBlTree;
  OptLenB:=(ZLOptLen+3+7) Shr 3;
  StaticLenB:=(ZLStaticLen+3+7) Shr 3;
  If StaticLenB<=OptLenB Then OptLenB:=StaticLenB;
 End
  Else
 Begin
  OptLenB:=Int64(StoredLen)+5; StaticLenB:=OptLenB;
 End;
 If (StoredLen+4<=OptLenB) And (BufAt>=0) Then ZLStoredBlock(BufAt,StoredLen,
  Last)
  Else
 If StaticLenB=OptLenB Then Begin
  ZLSendBits(2+Last,3);
  ZLCompressBlock(ZLStL,ZLStD);
 End
  Else
 Begin
  ZLSendBits(4+Last,3);
  ZLSendAllTrees(ZLLMax+1,ZLDMax+1,MaxBlIndex+1);
  ZLCompressBlock(ZLDynL,ZLDynD);
 End;
 ZLInitBlock;
 If Last<>0 Then ZLBiWindup;
End;
Function ZLTallyLit(C: LongInt): Boolean; Register;Begin
 ZLPend^[ZLLitBuf+ZLSymNext]:=0; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=0; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=C; Inc(ZLSymNext);
 ZLDynL[C].Fc:=(ZLDynL[C].Fc+1) And $FFFF;
 ZLTallyLit:=ZLSymNext=ZLSymEnd;
End;
Function ZLTallyDist(Dist,Len: LongInt): Boolean; Register;
Var
 Code: LongInt;
Begin
 Dist:=Dist And $FFFF; Len:=Len And 255;
 ZLPend^[ZLLitBuf+ZLSymNext]:=Dist And 255; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=Dist Shr 8; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=Len; Inc(ZLSymNext);
 Dec(Dist);
 Code:=ZLLenCode[Len]+257;
 ZLDynL[Code].Fc:=(ZLDynL[Code].Fc+1) And $FFFF;
 Code:=ZLDCode(Dist);
 ZLDynD[Code].Fc:=(ZLDynD[Code].Fc+1) And $FFFF;
 ZLTallyDist:=ZLSymNext=ZLSymEnd;
End;
Procedure ZLClearHash;Begin
 FillChar(ZLHead^,ZLWSize*2,0);
End;
Procedure ZLSlideHash;
Var
 N,M: LongInt;
Begin
 For N:=0 To ZLWSize-1 Do Begin
  M:=ZLHead^[N];
  If M>=ZLWSize Then ZLHead^[N]:=M-ZLWSize Else ZLHead^[N]:=0;
  M:=ZLPrev^[N];
  If M>=ZLWSize Then ZLPrev^[N]:=M-ZLWSize Else ZLPrev^[N]:=0;
 End;
End;
Procedure ZLAdlerUpd(Buf: PEABuffer; At,Len: LongInt);
Var
 A,B: LongInt;
 K,N: LongInt;
Begin
 { demande 366 : sommes en LongInt (et non Int64), par tranches de 3800
   octets : B reste sous 2^31 (65520 + 3800 * 65520 + 3800 * 3801 / 2 *
   255), et le reste modulo 65521 ne depend pas du decoupage }
 A:=LongInt(ZLAdler And $FFFF); B:=LongInt((ZLAdler Shr 16) And $FFFF);
 While Len>0 Do Begin
  N:=Len; If N>3800 Then N:=3800;
  Dec(Len,N);
  For K:=0 To N-1 Do Begin
   A:=A+Buf^[At+K]; B:=B+A;
  End;
  Inc(At,N);
  A:=A Mod 65521; B:=B Mod 65521;
 End;
 ZLAdler:=Int64(B)*65536+A;
End;
Function ZLReadBuf(Buf: PEABuffer; At,Size: LongInt): LongInt;
Var
 Len: LongInt;
Begin
 Len:=ZLAvailIn; If Len>Size Then Len:=Size;
 If Len=0 Then Begin ZLReadBuf:=0; Exit; End;
 Dec(ZLAvailIn,Len);
 Move(ZLIn^[ZLInPos],Buf^[At],Len);
 If ZLWrap=1 Then ZLAdlerUpd(Buf,At,Len);
 Inc(ZLInPos,Len); Inc(ZLTotalIn,Len);
 ZLReadBuf:=Len;
End;
Procedure ZLUpdHash(C: LongInt); Register;Begin
 ZLInsH:=((ZLInsH Shl ZLHashShift) Xor C) And ZLHashMask;
End;
Function ZLInsertString(Str: LongInt): LongInt; Register;
Var
 H: LongInt;
Begin
 { ZLUpdHash ecrit ici directement (demande 366) }
 ZLInsH:=((ZLInsH Shl ZLHashShift) Xor ZLWin^[Str+2]) And ZLHashMask;
 H:=ZLHead^[ZLInsH];
 ZLPrev^[Str And ZLWMask]:=H;
 ZLHead^[ZLInsH]:=Str;
 ZLInsertString:=H;
End;
Procedure ZLFillWindow;
Var
 N,More,Str,Curr,Init: LongInt;
Begin
 Repeat
  More:=ZLWinSize-ZLLookahead-ZLStrStart;
  If ZLStrStart>=ZLWSize+ZLMaxDist Then Begin
   Move(ZLWin^[ZLWSize],ZLWin^[0],ZLWSize-More);
   Dec(ZLMatchStart,ZLWSize);
   Dec(ZLStrStart,ZLWSize);
   Dec(ZLBlockStart,ZLWSize);
   If ZLInsert>ZLStrStart Then ZLInsert:=ZLStrStart;
   ZLSlideHash;
   Inc(More,ZLWSize);
  End;
  If ZLAvailIn=0 Then Break;
  N:=ZLReadBuf(ZLWin,ZLStrStart+ZLLookahead,More);
  Inc(ZLLookahead,N);
  If ZLLookahead+ZLInsert>=3 Then Begin
   Str:=ZLStrStart-ZLInsert;
   ZLInsH:=ZLWin^[Str];
   ZLUpdHash(ZLWin^[Str+1]);
   While ZLInsert<>0 Do Begin
    ZLUpdHash(ZLWin^[Str+2]);
    ZLPrev^[Str And ZLWMask]:=ZLHead^[ZLInsH];
    ZLHead^[ZLInsH]:=Str;
    Inc(Str); Dec(ZLInsert);
    If ZLLookahead+ZLInsert<3 Then Break;
   End;
  End;
 Until (ZLLookahead>=ZLMinLook) Or (ZLAvailIn=0);
 If ZLHighWater<ZLWinSize Then Begin
  Curr:=ZLStrStart+ZLLookahead;
  If ZLHighWater<Curr Then Begin
   Init:=ZLWinSize-Curr; If Init>258 Then Init:=258;
   FillChar(ZLWin^[Curr],Init,0);
   ZLHighWater:=Curr+Init;
  End
   Else
  If ZLHighWater<Curr+258 Then Begin
   Init:=Curr+258-ZLHighWater;
   If Init>ZLWinSize-ZLHighWater Then Init:=ZLWinSize-ZLHighWater;
   FillChar(ZLWin^[ZLHighWater],Init,0);
   Inc(ZLHighWater,Init);
  End;
 End;
End;
Function ZLLongestMatch(CurMatch: LongInt): LongInt;
Var
 Chain,Scan,Len,BestLen,NiceMatch,Limit: LongInt;
 WA,AE,PB: PtrInt;
 End1,End0,C0,C1: Byte;
 A,B: PByte;
Begin
 { demande 366 : adresse de la fenetre lue une fois (WA), deux premiers
   octets de la chaine gardes (C0, C1), PB = adresse de
   ZLWin^[BestLen - 1], tests imbriques (pas de booleens intermediaires)
   et comparaison par pointeurs (A, B) ; meme resultat que la boucle de
   zlib }
 WA:=PtrInt(ZLWin);
 Chain:=ZLMaxChain; Scan:=ZLStrStart; BestLen:=ZLPrevLen; NiceMatch:=ZLNice;
 If ZLStrStart>ZLMaxDist Then Limit:=ZLStrStart-ZLMaxDist Else Limit:=0;
 AE:=WA+ZLStrStart+258;
 End1:=PByte(WA+Scan+BestLen-1)^; End0:=PByte(WA+Scan+BestLen)^;
 C0:=PByte(WA+Scan)^; C1:=PByte(WA+Scan+1)^;
 PB:=WA+BestLen-1;
 If ZLPrevLen>=ZLGood Then Chain:=Chain Shr 2;
 If NiceMatch>ZLLookahead Then NiceMatch:=ZLLookahead;
 Repeat
  If PByte(PB+CurMatch+1)^=End0 Then
   If PByte(PB+CurMatch)^=End1 Then
    If PByte(WA+CurMatch)^=C0 Then
     If PByte(WA+CurMatch+1)^=C1 Then
      Begin
      A:=PByte(WA+Scan+2); B:=PByte(WA+CurMatch+2);
      Repeat
       Inc(A); Inc(B);
      Until (A^<>B^) Or (PtrInt(A)>=AE);
      Len:=258-(AE-PtrInt(A));
      If Len>BestLen Then Begin
       ZLMatchStart:=CurMatch; BestLen:=Len;
       If Len>=NiceMatch Then Break;
       End1:=PByte(WA+Scan+BestLen-1)^; End0:=PByte(WA+Scan+BestLen)^;
       PB:=WA+BestLen-1;
      End;
     End;
  CurMatch:=ZLPrev^[CurMatch And ZLWMask];
  If CurMatch<=Limit Then Break;
  Dec(Chain);
 Until Chain=0;
 If BestLen<=ZLLookahead Then ZLLongestMatch:=BestLen Else ZLLongestMatch:=
  ZLLookahead;
End;
Procedure ZLFlushPending;
Var
 Len: LongInt;
Begin
 ZLBiFlush;
 Len:=ZLPending; If Len>ZLAvailOut Then Len:=ZLAvailOut;
 If Len=0 Then Exit;
 Move(ZLPend^[ZLPendOut],ZLOut^[ZLOutPos],Len);
 Inc(ZLOutPos,Len); Inc(ZLPendOut,Len); Inc(ZLTotalOut,Len);
 Dec(ZLAvailOut,Len); Dec(ZLPending,Len);
 If ZLPending=0 Then ZLPendOut:=0;
End;
Procedure ZLFlushBlockOnly(Last: LongInt);Begin
 If ZLBlockStart>=0 Then ZLFlushBlock(ZLBlockStart,ZLStrStart-ZLBlockStart,Last)
  Else ZLFlushBlock(-1,ZLStrStart-ZLBlockStart,Last);
 ZLBlockStart:=ZLStrStart;
 ZLFlushPending;
End;
Function ZLDeflateStored(Flush: LongInt): LongInt;
Var
 MinBlock,Len,Left,Have,Last,Used: LongInt;
Begin
 MinBlock:=ZLPendSize-5; If MinBlock>ZLWSize Then MinBlock:=ZLWSize;
 Last:=0; Used:=ZLAvailIn;
 Repeat
  Len:=65535;
  Have:=(ZLBiValid+42) Shr 3;
  If ZLAvailOut<Have Then Break;
  Have:=ZLAvailOut-Have;
  Left:=ZLStrStart-ZLBlockStart;
  If Len>Left+ZLAvailIn Then Len:=Left+ZLAvailIn;
  If Len>Have Then Len:=Have;
  If (Len<MinBlock) And (((Len=0) And (Flush<>4)) Or (Flush=0) Or (Len<>Left+
   ZLAvailIn)) Then Break;
  If (Flush=4) And (Len=Left+ZLAvailIn) Then Last:=1 Else Last:=0;
  ZLStoredBlock(0,0,Last);
  ZLPend^[ZLPending-4]:=Len And 255;
  ZLPend^[ZLPending-3]:=(Len Shr 8) And 255;
  ZLPend^[ZLPending-2]:=(Not Len) And 255;
  ZLPend^[ZLPending-1]:=((Not Len) Shr 8) And 255;
  ZLFlushPending;
  If Left<>0 Then Begin
   If Left>Len Then Left:=Len;
   Move(ZLWin^[ZLBlockStart],ZLOut^[ZLOutPos],Left);
   Inc(ZLOutPos,Left); Dec(ZLAvailOut,Left); Inc(ZLTotalOut,Left);
   Inc(ZLBlockStart,Left);
   Dec(Len,Left);
  End;
  If Len<>0 Then Begin
   ZLReadBuf(ZLOut,ZLOutPos,Len);
   Inc(ZLOutPos,Len); Dec(ZLAvailOut,Len); Inc(ZLTotalOut,Len);
  End;
 Until Last<>0;
 Dec(Used,ZLAvailIn);
 If Used<>0 Then Begin
  If Used>=ZLWSize Then Begin
   ZLMatches:=2;
   Move(ZLIn^[ZLInPos-ZLWSize],ZLWin^[0],ZLWSize);
   ZLStrStart:=ZLWSize;
   ZLInsert:=ZLStrStart;
  End
   Else
  Begin
   If ZLWinSize-ZLStrStart<=Used Then Begin
    Dec(ZLStrStart,ZLWSize);
    Move(ZLWin^[ZLWSize],ZLWin^[0],ZLStrStart);
    If ZLMatches<2 Then Inc(ZLMatches);
    If ZLInsert>ZLStrStart Then ZLInsert:=ZLStrStart;
   End;
   Move(ZLIn^[ZLInPos-Used],ZLWin^[ZLStrStart],Used);
   Inc(ZLStrStart,Used);
   If Used<ZLWSize-ZLInsert Then Inc(ZLInsert,Used) Else Inc(ZLInsert,ZLWSize-
    ZLInsert);
  End;
  ZLBlockStart:=ZLStrStart;
 End;
 If ZLHighWater<ZLStrStart Then ZLHighWater:=ZLStrStart;
 If Last<>0 Then Begin ZLDeflateStored:=3; Exit; End;
 If (Flush<>0) And (Flush<>4) And (ZLAvailIn=0) And (ZLStrStart=ZLBlockStart)
  Then Begin
  ZLDeflateStored:=1; Exit;
 End;
 Have:=ZLWinSize-ZLStrStart;
 If (ZLAvailIn>Have) And (ZLBlockStart>=ZLWSize) Then Begin
  Dec(ZLBlockStart,ZLWSize);
  Dec(ZLStrStart,ZLWSize);
  Move(ZLWin^[ZLWSize],ZLWin^[0],ZLStrStart);
  If ZLMatches<2 Then Inc(ZLMatches);
  Inc(Have,ZLWSize);
  If ZLInsert>ZLStrStart Then ZLInsert:=ZLStrStart;
 End;
 If Have>ZLAvailIn Then Have:=ZLAvailIn;
 If Have<>0 Then Begin
  ZLReadBuf(ZLWin,ZLStrStart,Have);
  Inc(ZLStrStart,Have);
  If Have<ZLWSize-ZLInsert Then Inc(ZLInsert,Have) Else Inc(ZLInsert,ZLWSize-
   ZLInsert);
 End;
 If ZLHighWater<ZLStrStart Then ZLHighWater:=ZLStrStart;
 Have:=(ZLBiValid+42) Shr 3;
 Have:=ZLPendSize-Have; If Have>65535 Then Have:=65535;
 MinBlock:=Have; If MinBlock>ZLWSize Then MinBlock:=ZLWSize;
 Left:=ZLStrStart-ZLBlockStart;
 If (Left>=MinBlock) Or (((Left<>0) Or (Flush=4)) And (Flush<>0) And (
  ZLAvailIn=0) And (Left<=Have)) Then Begin
  Len:=Left; If Len>Have Then Len:=Have;
  If (Flush=4) And (ZLAvailIn=0) And (Len=Left) Then Last:=1 Else Last:=0;
  ZLStoredBlock(ZLBlockStart,Len,Last);
  Inc(ZLBlockStart,Len);
  ZLFlushPending;
 End;
 If Last<>0 Then ZLDeflateStored:=2 Else ZLDeflateStored:=0;
End;
Function ZLDeflateFast(Flush: LongInt): LongInt;
Var
 HashHead,BFlush: LongInt;
 Fl: Boolean;
Begin
 Repeat
  If ZLLookahead<ZLMinLook Then Begin
   ZLFillWindow;
   If (ZLLookahead<ZLMinLook) And (Flush=0) Then Begin ZLDeflateFast:=0; Exit;
    End;
   If ZLLookahead=0 Then Break;
  End;
  HashHead:=0;
  If ZLLookahead>=3 Then HashHead:=ZLInsertString(ZLStrStart);
  If (HashHead<>0) And (ZLStrStart-HashHead<=ZLMaxDist) Then ZLMatchLen:=
   ZLLongestMatch(HashHead);
  If ZLMatchLen>=3 Then Begin
   Fl:=ZLTallyDist(ZLStrStart-ZLMatchStart,ZLMatchLen-3);
   Dec(ZLLookahead,ZLMatchLen);
   If (ZLMatchLen<=ZLMaxLazy) And (ZLLookahead>=3) Then Begin
    Dec(ZLMatchLen);
    Repeat
     Inc(ZLStrStart);
     HashHead:=ZLInsertString(ZLStrStart);
     Dec(ZLMatchLen);
    Until ZLMatchLen=0;
    Inc(ZLStrStart);
   End
    Else
   Begin
    Inc(ZLStrStart,ZLMatchLen);
    ZLMatchLen:=0;
    ZLInsH:=ZLWin^[ZLStrStart];
    ZLUpdHash(ZLWin^[ZLStrStart+1]);
   End;
  End
   Else
  Begin
   Fl:=ZLTallyLit(ZLWin^[ZLStrStart]);
   Dec(ZLLookahead); Inc(ZLStrStart);
  End;
  If Fl Then Begin
   ZLFlushBlockOnly(0);
   If ZLAvailOut=0 Then Begin ZLDeflateFast:=0; Exit; End;
  End;
 Until False;
 If ZLStrStart<2 Then ZLInsert:=ZLStrStart Else ZLInsert:=2;
 If Flush=4 Then Begin
  ZLFlushBlockOnly(1);
  If ZLAvailOut=0 Then ZLDeflateFast:=2 Else ZLDeflateFast:=3;
  Exit;
 End;
 If ZLSymNext<>0 Then Begin
  ZLFlushBlockOnly(0);
  If ZLAvailOut=0 Then Begin ZLDeflateFast:=0; Exit; End;
 End;
 ZLDeflateFast:=1;
End;
Function ZLDeflateSlow(Flush: LongInt): LongInt;
Var
 HashHead,MaxInsert: LongInt;
 Fl: Boolean;
Begin
 Fl:=False;
 Repeat
  If ZLLookahead<ZLMinLook Then Begin
   ZLFillWindow;
   If (ZLLookahead<ZLMinLook) And (Flush=0) Then Begin ZLDeflateSlow:=0; Exit;
    End;
   If ZLLookahead=0 Then Break;
  End;
  HashHead:=0;
  If ZLLookahead>=3 Then HashHead:=ZLInsertString(ZLStrStart);
  ZLPrevLen:=ZLMatchLen; ZLPrevMatch:=ZLMatchStart;
  ZLMatchLen:=2;
  If (HashHead<>0) And (ZLPrevLen<ZLMaxLazy) And (ZLStrStart-
   HashHead<=ZLMaxDist) Then Begin
   ZLMatchLen:=ZLLongestMatch(HashHead);
   If (ZLMatchLen<=5) And (ZLMatchLen=3) And (ZLStrStart-ZLMatchStart>4096) Then
    ZLMatchLen:=2;
  End;
  If (ZLPrevLen>=3) And (ZLMatchLen<=ZLPrevLen) Then Begin
   MaxInsert:=ZLStrStart+ZLLookahead-3;
   Fl:=ZLTallyDist(ZLStrStart-1-ZLPrevMatch,ZLPrevLen-3);
   Dec(ZLLookahead,ZLPrevLen-1);
   Dec(ZLPrevLen,2);
   Repeat
    Inc(ZLStrStart);
    If ZLStrStart<=MaxInsert Then HashHead:=ZLInsertString(ZLStrStart);
    Dec(ZLPrevLen);
   Until ZLPrevLen=0;
   ZLMatchAvail:=0;
   ZLMatchLen:=2;
   Inc(ZLStrStart);
   If Fl Then Begin
    ZLFlushBlockOnly(0);
    If ZLAvailOut=0 Then Begin ZLDeflateSlow:=0; Exit; End;
   End;
  End
   Else
  If ZLMatchAvail<>0 Then Begin
   Fl:=ZLTallyLit(ZLWin^[ZLStrStart-1]);
   If Fl Then ZLFlushBlockOnly(0);
   Inc(ZLStrStart); Dec(ZLLookahead);
   If ZLAvailOut=0 Then Begin ZLDeflateSlow:=0; Exit; End;
  End
   Else
  Begin
   ZLMatchAvail:=1; Inc(ZLStrStart); Dec(ZLLookahead);
  End;
 Until False;
 If ZLMatchAvail<>0 Then Begin
  Fl:=ZLTallyLit(ZLWin^[ZLStrStart-1]);
  ZLMatchAvail:=0;
 End;
 If ZLStrStart<2 Then ZLInsert:=ZLStrStart Else ZLInsert:=2;
 If Flush=4 Then Begin
  ZLFlushBlockOnly(1);
  If ZLAvailOut=0 Then ZLDeflateSlow:=2 Else ZLDeflateSlow:=3;
  Exit;
 End;
 If ZLSymNext<>0 Then Begin
  ZLFlushBlockOnly(0);
  If ZLAvailOut=0 Then Begin ZLDeflateSlow:=0; Exit; End;
 End;
 ZLDeflateSlow:=1;
End;
Procedure ZLLmInit;Begin
 ZLClearHash;
 ZLMaxLazy:=ZLCfg[ZLLevel,1]; ZLGood:=ZLCfg[ZLLevel,0];
 ZLNice:=ZLCfg[ZLLevel,2]; ZLMaxChain:=ZLCfg[ZLLevel,3];
 ZLStrStart:=0; ZLBlockStart:=0; ZLLookahead:=0; ZLInsert:=0;
 ZLMatchLen:=2; ZLPrevLen:=2; ZLMatchAvail:=0; ZLInsH:=0;
End;
Procedure ZLDeflateInit(Level: LongInt);Begin
 If Level<0 Then Level:=6;
 If Level>9 Then Level:=9;
 ZLStaticInit;
 GetMem(ZLWin,ZLWinSize+512); FillChar(ZLWin^,ZLWinSize+512,0);
 GetMem(ZLPend,ZLPendSize);
 GetMem(ZLPrev,ZLWSize*2); GetMem(ZLHead,ZLWSize*2);
 FillChar(ZLPrev^,ZLWSize*2,0);
 ZLHighWater:=0; ZLLevel:=Level; ZLWrap:=1;
 ZLTotalIn:=0; ZLTotalOut:=0; ZLPending:=0; ZLPendOut:=0;
 ZLStatus:=42; ZLAdler:=1; ZLLastFlush:=-2;
 ZLBiBuf:=0; ZLBiValid:=0;
 ZLInitBlock;
 ZLLmInit;
 ZLInPos:=0; ZLAvailIn:=0; ZLOutPos:=0; ZLAvailOut:=0;
End;
Procedure ZLDeflateEnd;Begin
 FreeMem(ZLWin,ZLWinSize+512); FreeMem(ZLPend,ZLPendSize);
 FreeMem(ZLPrev,ZLWSize*2); FreeMem(ZLHead,ZLWSize*2);
End;
Function ZLDeflate(Flush: LongInt): LongInt;
Var
 OldFlush,Header,LevelFlags,BState: LongInt;
Begin
 If ZLAvailOut=0 Then Begin ZLDeflate:=-5; Exit; End;
 If (ZLStatus=666) And (Flush<>4) Then Begin ZLDeflate:=-2; Exit; End;
 OldFlush:=ZLLastFlush; ZLLastFlush:=Flush;
 If ZLPending<>0 Then Begin
  ZLFlushPending;
  If ZLAvailOut=0 Then Begin ZLLastFlush:=-1; ZLDeflate:=0; Exit; End;
 End
  Else
 If (ZLAvailIn=0) And (Flush<>4) And
 (Flush*2-Ord(Flush>4)*9<=OldFlush*2-Ord(OldFlush>4)*9) Then Begin
  ZLDeflate:=-5; Exit;
 End;
 If (ZLStatus=666) And (ZLAvailIn<>0) Then Begin ZLDeflate:=-5; Exit; End;
 If ZLStatus=42 Then Begin
  Header:=(8+((15-8) Shl 4)) Shl 8;
  If ZLLevel<2 Then LevelFlags:=0
   Else If ZLLevel<6 Then LevelFlags:=1
   Else If ZLLevel=6 Then LevelFlags:=2
   Else LevelFlags:=3;
  Header:=Header Or (LevelFlags Shl 6);
  Header:=Header+31-(Header Mod 31);
  ZLPutByte(Header Shr 8); ZLPutByte(Header And 255);
  ZLAdler:=1;
  ZLStatus:=113;
  ZLFlushPending;
  If ZLPending<>0 Then Begin ZLLastFlush:=-1; ZLDeflate:=0; Exit; End;
 End;
 If (ZLAvailIn<>0) Or (ZLLookahead<>0) Or ((Flush<>0) And (ZLStatus<>666)) Then
  Begin
  If ZLLevel=0 Then BState:=ZLDeflateStored(Flush)
   Else If ZLLevel<=3 Then BState:=ZLDeflateFast(Flush)
   Else BState:=ZLDeflateSlow(Flush);
  If (BState=2) Or (BState=3) Then ZLStatus:=666;
  If (BState=0) Or (BState=2) Then Begin
   If ZLAvailOut=0 Then ZLLastFlush:=-1;
   ZLDeflate:=0; Exit;
  End;
  If (BState=1) And (Flush=2) Then Begin
   ZLStoredBlock(0,0,0);
   ZLFlushPending;
   If ZLAvailOut=0 Then Begin ZLLastFlush:=-1; ZLDeflate:=0; Exit; End;
  End;
 End;
 If Flush<>4 Then Begin ZLDeflate:=0; Exit; End;
 If ZLWrap<=0 Then Begin ZLDeflate:=1; Exit; End;
 ZLPutByte((ZLAdler Shr 24) And 255); ZLPutByte((ZLAdler Shr 16) And 255);
 ZLPutByte((ZLAdler Shr 8) And 255); ZLPutByte(ZLAdler And 255);
 ZLFlushPending;
 If ZLWrap>0 Then ZLWrap:=-ZLWrap;
 If ZLPending<>0 Then ZLDeflate:=0 Else ZLDeflate:=1;
End;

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

Function IxBits(N : LongInt) : LongInt; Register;
Begin
 If IxCnt <= 23 Then IxFill;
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

Function IxDecode(T : LongInt) : LongInt; Register;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
 If IxCnt <= 23 Then IxFill;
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


{ gzip (RFC 1952) de Data : en-tete de npm/tar (mtime 0, XFL 2, OS 3),
  flux deflate de niveau 9, CRC-32 et taille }
Function GzipStr(Const Data : AnsiString) : AnsiString;
Var Cap, N, R : LongInt; Out : PEABuffer; Crc : LongWord; Hd : AnsiString;
Begin
  Cap := Length(Data) + Length(Data) Div 8 + 65536;
  GetMem(Out, Cap);
  ZLDeflateInit(9);
  ZLIn := PEABuffer(Pointer(Data));
  If Length(Data) = 0 Then ZLIn := Out;
  ZLInPos := 0;
  ZLAvailIn := Length(Data);
  ZLOut := Out;
  ZLOutPos := 0;
  ZLAvailOut := Cap;
  Repeat
    R := ZLDeflate(4);
  Until (R <> 0) Or (ZLAvailOut = 0);
  N := ZLOutPos;
  ZLDeflateEnd;
  { flux zlib : retirer l'en-tete (2 octets) et l'Adler-32 (4 octets) }
  Hd := #$1F#$8B#8#0#0#0#0#0#2#3;
  SetLength(Result, 10 + (N - 6) + 8);
  Move(Hd[1], Result[1], 10);
  If N > 6 Then Move(Out^[2], Result[11], N - 6);
  FreeMem(Out, Cap);
  If Length(Data) > 0 Then Crc := Crc32Upd(0, PByte(Pointer(Data)), Length(Data)) Else Crc := 0;
  N := 10 + (N - 6);
  Result[N + 1] := Chr(Crc And 255);
  Result[N + 2] := Chr((Crc Shr 8) And 255);
  Result[N + 3] := Chr((Crc Shr 16) And 255);
  Result[N + 4] := Chr((Crc Shr 24) And 255);
  R := Length(Data);
  Result[N + 5] := Chr(R And 255);
  Result[N + 6] := Chr((R Shr 8) And 255);
  Result[N + 7] := Chr((R Shr 16) And 255);
  Result[N + 8] := Chr((R Shr 24) And 255);
End;

{ decompresse un flux gzip (ou zlib) ; Ok : flux valide }
Function GunzipStr(Const Data : AnsiString; Var Ok : Boolean) : AnsiString;
Var P, Fl, Size, N, Got : LongInt;
Begin
  Result := '';
  Ok := False;
  N := Length(Data);
  If N < 18 Then
  Begin
    { zlib ? }
    If (N >= 6) And ((Ord(Data[1]) And 15) = 8) And (((Ord(Data[1]) * 256 + Ord(Data[2])) Mod 31) = 0) Then
    Else Exit;
  End;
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
    Size := Ord(Data[N - 3]) Or (Ord(Data[N - 2]) Shl 8) Or (Ord(Data[N - 1]) Shl 16) Or (Ord(Data[N]) Shl 24);
  End
  Else If ((Ord(Data[1]) And 15) = 8) Then
  Begin
    { zlib : taille inconnue }
    P := 3;
    Size := N * 8 + 65536;
  End
  Else Exit;
  If Size < 0 Then Exit;
  SetLength(Result, Size + 1);
  IxSrc := PEABuffer(Pointer(Data));
  IxDst := PEABuffer(Pointer(PtrInt(@Result[1])));
  Got := IxInflate(P - 1, N - (P - 1), Size + 1);
  If Got < 0 Then
  Begin
    Result := '';
    Exit;
  End;
  SetLength(Result, Got);
  Ok := True;
End;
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

Function TarOct(V : Int64; Len : LongInt) : AnsiString;
Var S : AnsiString;
Begin
  S := '';
  Repeat
    S := Chr(48 + (V And 7)) + S;
    V := V Shr 3;
  Until V = 0;
  While Length(S) < Len - 1 Do S := '0' + S;
  Result := S + ' ';
  If Len - 1 < Length(S) Then Result := S;
End;

Procedure TarPut(Var H : AnsiString; Ofs : LongInt; Const S : AnsiString);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do H[Ofs + K] := S[K];
End;

Function TarHeader(Const Name : AnsiString; Mode : LongInt; Size, MTime : Int64; Kind : Char) : AnsiString;
Var Sum, K, Sp : LongInt; Nm, Pre : AnsiString;
Begin
  SetLength(Result, 512);
  FillChar(Result[1], 512, 0);
  Nm := Name;
  Pre := '';
  If Length(Nm) > 100 Then
  Begin
    Sp := Length(Nm);
    While (Sp > 0) And Not ((Nm[Sp] = '/') And (Length(Nm) - Sp <= 100) And (Sp - 1 <= 155)) Do Dec(Sp);
    If Sp > 0 Then
    Begin
      Pre := Copy(Nm, 1, Sp - 1);
      Nm := Copy(Nm, Sp + 1, Length(Nm));
    End;
  End;
  TarPut(Result, 0, Copy(Nm, 1, 100));
  TarPut(Result, 100, TarOct(Mode, 7) + #0);
  Result[108] := #0; Result[116] := #0;
  TarPut(Result, 124, TarOct(Size, 11) + #0);
  TarPut(Result, 136, TarOct(MTime, 11) + #0);
  TarPut(Result, 148, '        ');
  Result[157] := Kind;
  TarPut(Result, 257, 'ustar'#0'00');
  TarPut(Result, 329, '000000 '#0'000000 '#0);
  If Pre <> '' Then TarPut(Result, 345, Copy(Pre, 1, 155));
  Sum := 0;
  For K := 1 To 512 Do Sum := Sum + Ord(Result[K]);
  { node-tar : 6 chiffres, espace, NUL }
  TarPut(Result, 148, TarOct(Sum, 7) + #0);
End;

Function TarPaxHeader(Const Name : AnsiString; MTime : Int64) : AnsiString;
Var Rec, Body : AnsiString; L : LongInt;
Begin
  Rec := ' path=' + Name + #10;
  L := Length(Rec) + 1;
  While Length(IStr(L)) + Length(Rec) <> L Do L := Length(IStr(L)) + Length(Rec);
  Body := IStr(L) + Rec;
  Result := TarHeader('PaxHeader/' + Copy(BaseName(Name), 1, 80), 420, Length(Body), MTime, 'x') + Body;
  While (Length(Result) Mod 512) <> 0 Do Result := Result + #0;
End;
{ ==================================================================== }
{ Partie 7 - Semver (node-semver : versions, intervalles, inc)          }
{ ==================================================================== }

Type
  TSemVer = Record
    Ok : Boolean;
    Major, Minor, Patch : Int64;
    Pre : TStrArr;
    Build : AnsiString;
  End;
  TComp = Record
    Any : Boolean;
    Op : AnsiString;       { '' = < <= > >= }
    V : TSemVer;
  End;
  TCompSet = Array Of TComp;
  TRange = Record
    Ok : Boolean;
    Sets : Array Of TCompSet;
  End;

Function IsNumId(Const S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := S <> '';
  For K := 1 To Length(S) Do If Not (S[K] In ['0'..'9']) Then Result := False;
End;

{ analyse une version (tolerante : '=', 'v' et blancs en tete) }
Function SvParse(Const S0 : AnsiString) : TSemVer;
Var S, Num : AnsiString; K, Part : LongInt; V : Int64;
Begin
  Result.Ok := False;
  Result.Major := 0; Result.Minor := 0; Result.Patch := 0;
  SetLength(Result.Pre, 0);
  Result.Build := '';
  S := TrimS(S0);
  While (S <> '') And (S[1] In ['=', 'v', 'V', ' ']) Do Delete(S, 1, 1);
  K := Pos('+', S);
  If K > 0 Then
  Begin
    Result.Build := Copy(S, K + 1, Length(S));
    S := Copy(S, 1, K - 1);
  End;
  K := Pos('-', S);
  If K > 0 Then
  Begin
    Result.Pre := SplitStr(Copy(S, K + 1, Length(S)), '.');
    S := Copy(S, 1, K - 1);
    For Part := 0 To High(Result.Pre) Do
      If Result.Pre[Part] = '' Then Exit;
  End;
  Part := 0;
  Num := '';
  For K := 1 To Length(S) + 1 Do
  Begin
    If (K > Length(S)) Or (S[K] = '.') Then
    Begin
      If Not ParseInt(Num, V) Or (V < 0) Or (Num[1] = '-') Then Exit;
      Case Part Of
        0 : Result.Major := V;
        1 : Result.Minor := V;
        2 : Result.Patch := V;
      Else
        Exit;
      End;
      Inc(Part);
      Num := '';
    End
    Else If S[K] In ['0'..'9'] Then Num := Num + S[K]
    Else Exit;
  End;
  Result.Ok := Part = 3;
End;

Function SvValid(Const S : AnsiString) : Boolean;
Begin
  Result := SvParse(S).Ok;
End;

Function SvStr(Const V : TSemVer) : AnsiString;
Begin
  Result := IStr(V.Major) + '.' + IStr(V.Minor) + '.' + IStr(V.Patch);
  If Length(V.Pre) > 0 Then Result := Result + '-' + JoinStr(V.Pre, '.');
End;

{ version normalisee (1.2.3-beta.1) ; '' si invalide }
Function SvClean(Const S : AnsiString) : AnsiString;
Var V : TSemVer;
Begin
  V := SvParse(S);
  If V.Ok Then Result := SvStr(V) Else Result := '';
End;

Function CmpInt(A, B : Int64) : LongInt;
Begin
  If A < B Then Result := -1 Else If A > B Then Result := 1 Else Result := 0;
End;

Function SvComparePre(Const A, B : TSemVer) : LongInt;
Var K : LongInt; Na, Nb : Boolean; Va, Vb : Int64;
Begin
  If (Length(A.Pre) = 0) And (Length(B.Pre) = 0) Then
  Begin
    Result := 0;
    Exit;
  End;
  If Length(A.Pre) = 0 Then
  Begin
    Result := 1;
    Exit;
  End;
  If Length(B.Pre) = 0 Then
  Begin
    Result := -1;
    Exit;
  End;
  K := 0;
  While True Do
  Begin
    If (K > High(A.Pre)) And (K > High(B.Pre)) Then
    Begin
      Result := 0;
      Exit;
    End;
    If K > High(B.Pre) Then
    Begin
      Result := 1;
      Exit;
    End;
    If K > High(A.Pre) Then
    Begin
      Result := -1;
      Exit;
    End;
    If A.Pre[K] <> B.Pre[K] Then
    Begin
      Na := IsNumId(A.Pre[K]);
      Nb := IsNumId(B.Pre[K]);
      If Na And Nb Then
      Begin
        ParseInt(A.Pre[K], Va);
        ParseInt(B.Pre[K], Vb);
        Result := CmpInt(Va, Vb);
      End
      Else If Na Then Result := -1
      Else If Nb Then Result := 1
      Else Result := AsciiCompare(A.Pre[K], B.Pre[K]);
      Exit;
    End;
    Inc(K);
  End;
End;

Function SvCompare(Const A, B : TSemVer) : LongInt;
Begin
  Result := CmpInt(A.Major, B.Major);
  If Result = 0 Then Result := CmpInt(A.Minor, B.Minor);
  If Result = 0 Then Result := CmpInt(A.Patch, B.Patch);
  If Result = 0 Then Result := SvComparePre(A, B);
End;

Function SvCmpStr(Const A, B : AnsiString) : LongInt;
Begin
  Result := SvCompare(SvParse(A), SvParse(B));
End;

{ ---- intervalles ---- }

Function IsXPart(Const S : AnsiString) : Boolean;
Begin
  Result := (S = '') Or (S = 'x') Or (S = 'X') Or (S = '*');
End;

{ decoupe une version partielle [op]M.m.p-pre+build }
Procedure SplitPartial(Const S0 : AnsiString; Var Op, M, Mi, P, Pr : AnsiString; Var Ok : Boolean);
Var S, Core : AnsiString; K : LongInt; Parts : TStrArr;
Begin
  Ok := False;
  S := S0;
  Op := '';
  While (S <> '') And (S[1] In ['<', '>', '=']) Do
  Begin
    Op := Op + S[1];
    Delete(S, 1, 1);
  End;
  While (S <> '') And (S[1] In ['v', 'V', '=', ' ']) Do Delete(S, 1, 1);
  K := Pos('+', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  Pr := '';
  Core := S;
  K := Pos('-', S);
  If K > 0 Then
  Begin
    Pr := Copy(S, K + 1, Length(S));
    Core := Copy(S, 1, K - 1);
  End;
  Parts := SplitStr(Core, '.');
  M := ''; Mi := ''; P := '';
  If (Length(Parts) < 1) Or (Length(Parts) > 3) Then Exit;
  M := Parts[0];
  If Length(Parts) > 1 Then Mi := Parts[1];
  If Length(Parts) > 2 Then P := Parts[2];
  For K := 0 To High(Parts) Do
    If Not (IsNumId(Parts[K]) Or (Parts[K] = 'x') Or (Parts[K] = 'X') Or (Parts[K] = '*')) Then Exit;
  If M = '' Then Exit;
  Ok := True;
End;

Function IncS(Const S : AnsiString) : AnsiString;
Begin
  Result := IStr(StrToIntDef(S, 0) + 1);
End;

{ traduit un comparateur (caret, tilde, x, *) en comparateurs simples
  separes par des blancs ; '' = tout }
Function Desugar(Const C : AnsiString; Var Ok : Boolean) : AnsiString;
Var Op, M, Mi, P, Pr, Rest : AnsiString;
Begin
  Ok := True;
  Result := C;
  If (C = '') Or (C = '*') Or (C = 'x') Or (C = 'X') Then
  Begin
    Result := '';
    Exit;
  End;
  If C[1] = '^' Then
  Begin
    SplitPartial(Copy(C, 2, Length(C)), Op, M, Mi, P, Pr, Ok);
    If Not Ok Or (Op <> '') Then
    Begin
      Ok := False;
      Exit;
    End;
    If IsXPart(M) Then Result := ''
    Else If IsXPart(Mi) Then Result := '>=' + M + '.0.0 <' + IncS(M) + '.0.0-0'
    Else If IsXPart(P) Then
    Begin
      If M = '0' Then Result := '>=' + M + '.' + Mi + '.0 <' + M + '.' + IncS(Mi) + '.0-0'
      Else Result := '>=' + M + '.' + Mi + '.0 <' + IncS(M) + '.0.0-0';
    End
    Else
    Begin
      If Pr <> '' Then Rest := '-' + Pr Else Rest := '';
      If M = '0' Then
      Begin
        If Mi = '0' Then Result := '>=' + M + '.' + Mi + '.' + P + Rest + ' <' + M + '.' + Mi + '.' + IncS(P) + '-0'
        Else Result := '>=' + M + '.' + Mi + '.' + P + Rest + ' <' + M + '.' + IncS(Mi) + '.0-0';
      End
      Else Result := '>=' + M + '.' + Mi + '.' + P + Rest + ' <' + IncS(M) + '.0.0-0';
    End;
    Exit;
  End;
  If C[1] = '~' Then
  Begin
    Rest := Copy(C, 2, Length(C));
    If (Rest <> '') And (Rest[1] = '>') Then Delete(Rest, 1, 1);
    SplitPartial(Rest, Op, M, Mi, P, Pr, Ok);
    If Not Ok Or (Op <> '') Then
    Begin
      Ok := False;
      Exit;
    End;
    If IsXPart(M) Then Result := ''
    Else If IsXPart(Mi) Then Result := '>=' + M + '.0.0 <' + IncS(M) + '.0.0-0'
    Else If IsXPart(P) Then Result := '>=' + M + '.' + Mi + '.0 <' + M + '.' + IncS(Mi) + '.0-0'
    Else If Pr <> '' Then Result := '>=' + M + '.' + Mi + '.' + P + '-' + Pr + ' <' + M + '.' + IncS(Mi) + '.0-0'
    Else Result := '>=' + M + '.' + Mi + '.' + P + ' <' + M + '.' + IncS(Mi) + '.0-0';
    Exit;
  End;
  SplitPartial(C, Op, M, Mi, P, Pr, Ok);
  If Not Ok Then Exit;
  If (Op <> '') And (Op <> '<') And (Op <> '>') And (Op <> '<=') And (Op <> '>=') And (Op <> '=') Then
  Begin
    Ok := False;
    Exit;
  End;
  If IsXPart(M) Or IsXPart(Mi) Or IsXPart(P) Then
  Begin
    If Op = '=' Then Op := '';
    If IsXPart(M) Then
    Begin
      If (Op = '>') Or (Op = '<') Then Result := '<0.0.0-0' Else Result := '';
      Exit;
    End;
    If Op <> '' Then
    Begin
      Rest := '';
      If IsXPart(Mi) Then
      Begin
        Mi := '0'; P := '0';
        If Op = '>' Then
        Begin
          Op := '>='; M := IncS(M);
        End
        Else If Op = '<=' Then
        Begin
          Op := '<'; M := IncS(M);
        End;
      End
      Else
      Begin
        P := '0';
        If Op = '>' Then
        Begin
          Op := '>='; Mi := IncS(Mi);
        End
        Else If Op = '<=' Then
        Begin
          Op := '<'; Mi := IncS(Mi);
        End;
      End;
      If Op = '<' Then Rest := '-0';
      Result := Op + M + '.' + Mi + '.' + P + Rest;
      Exit;
    End;
    If IsXPart(Mi) Then Result := '>=' + M + '.0.0 <' + IncS(M) + '.0.0-0'
    Else Result := '>=' + M + '.' + Mi + '.0 <' + M + '.' + IncS(Mi) + '.0-0';
    Exit;
  End;
  { comparateur simple }
  Result := C;
End;

{ remplace "a - b" }
Function DesugarHyphen(Const A, B : AnsiString; Var Ok : Boolean) : AnsiString;
Var Op, M, Mi, P, Pr, F, T : AnsiString;
Begin
  SplitPartial(A, Op, M, Mi, P, Pr, Ok);
  If Not Ok Then Exit;
  If IsXPart(M) Then F := ''
  Else If IsXPart(Mi) Then F := '>=' + M + '.0.0'
  Else If IsXPart(P) Then F := '>=' + M + '.' + Mi + '.0'
  Else If Pr <> '' Then F := '>=' + M + '.' + Mi + '.' + P + '-' + Pr
  Else F := '>=' + M + '.' + Mi + '.' + P;
  SplitPartial(B, Op, M, Mi, P, Pr, Ok);
  If Not Ok Then Exit;
  If IsXPart(M) Then T := ''
  Else If IsXPart(Mi) Then T := '<' + IncS(M) + '.0.0-0'
  Else If IsXPart(P) Then T := '<' + M + '.' + IncS(Mi) + '.0-0'
  Else If Pr <> '' Then T := '<=' + M + '.' + Mi + '.' + P + '-' + Pr
  Else T := '<=' + M + '.' + Mi + '.' + P;
  Result := TrimS(F + ' ' + T);
End;

Function ParseComp(Const C : AnsiString; Var R : TComp) : Boolean;
Var K : LongInt;
Begin
  R.Any := False;
  R.Op := '';
  If C = '' Then
  Begin
    R.Any := True;
    Result := True;
    Exit;
  End;
  K := 1;
  While (K <= Length(C)) And (C[K] In ['<', '>', '=']) Do Inc(K);
  R.Op := Copy(C, 1, K - 1);
  If R.Op = '=' Then R.Op := '';
  R.V := SvParse(Copy(C, K, Length(C)));
  Result := R.V.Ok;
End;

{ analyse un intervalle de node-semver }
Function RangeParse(Const S0 : AnsiString) : TRange;
Var Alts, Words, Alts2 : TStrArr; K, J, N, Ns : LongInt; S, Part, D, W : AnsiString; Ok : Boolean;
    Cmp : TComp; CS : TCompSet; Toks : TStrArr;
Begin
  Result.Ok := False;
  SetLength(Result.Sets, 0);
  S := TrimS(S0);
  { separer sur || }
  SetLength(Alts, 0);
  Part := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '|') And (K < Length(S)) And (S[K + 1] = '|') Then
    Begin
      AddStr(Alts, TrimS(Part));
      Part := '';
      K := K + 2;
      Continue;
    End;
    Part := Part + S[K];
    Inc(K);
  End;
  AddStr(Alts, TrimS(Part));
  Ns := 0;
  For K := 0 To High(Alts) Do
  Begin
    Part := Alts[K];
    { colle les operateurs a leur version : ">= 1.2.3" -> ">=1.2.3" }
    W := '';
    J := 1;
    While J <= Length(Part) Do
    Begin
      W := W + Part[J];
      If (Part[J] In ['<', '>', '=', '~', '^']) Then
      Begin
        While (J < Length(Part)) And (Part[J + 1] In [' ', #9]) Do Inc(J);
      End;
      Inc(J);
    End;
    Part := W;
    Words := SplitWords(Part);
    SetLength(Toks, 0);
    { intervalle "a - b" }
    If (Length(Words) = 3) And (Words[1] = '-') Then
    Begin
      D := DesugarHyphen(Words[0], Words[2], Ok);
      If Not Ok Then Exit;
      Toks := SplitWords(D);
    End
    Else
    Begin
      For J := 0 To High(Words) Do
      Begin
        D := Desugar(Words[J], Ok);
        If Not Ok Then Exit;
        Words[J] := D;
        If D <> '' Then
        Begin
          Alts2 := SplitWords(D);
          For N := 0 To High(Alts2) Do AddStr(Toks, Alts2[N]);
        End;
      End;
    End;
    SetLength(CS, 0);
    If Length(Toks) = 0 Then
    Begin
      SetLength(CS, 1);
      CS[0].Any := True;
      CS[0].Op := '';
    End
    Else
      For J := 0 To High(Toks) Do
      Begin
        If Not ParseComp(Toks[J], Cmp) Then Exit;
        N := Length(CS);
        SetLength(CS, N + 1);
        CS[N] := Cmp;
      End;
    SetLength(Result.Sets, Ns + 1);
    Result.Sets[Ns] := CS;
    Inc(Ns);
  End;
  Result.Ok := Ns > 0;
End;

Function CompTest(Const C : TComp; Const V : TSemVer) : Boolean;
Var R : LongInt;
Begin
  If C.Any Then
  Begin
    Result := True;
    Exit;
  End;
  R := SvCompare(V, C.V);
  If C.Op = '' Then Result := R = 0
  Else If C.Op = '<' Then Result := R < 0
  Else If C.Op = '<=' Then Result := R <= 0
  Else If C.Op = '>' Then Result := R > 0
  Else If C.Op = '>=' Then Result := R >= 0
  Else Result := False;
End;

Function RangeTest(Const R : TRange; Const V : TSemVer; IncPre : Boolean) : Boolean;
Var K, J : LongInt; All, Allowed : Boolean;
Begin
  Result := False;
  If Not R.Ok Or Not V.Ok Then Exit;
  For K := 0 To High(R.Sets) Do
  Begin
    All := True;
    For J := 0 To High(R.Sets[K]) Do
      If Not CompTest(R.Sets[K][J], V) Then
      Begin
        All := False;
        Break;
      End;
    If Not All Then Continue;
    If (Length(V.Pre) > 0) And Not IncPre Then
    Begin
      Allowed := False;
      For J := 0 To High(R.Sets[K]) Do
        If Not R.Sets[K][J].Any And (Length(R.Sets[K][J].V.Pre) > 0) And
           (R.Sets[K][J].V.Major = V.Major) And (R.Sets[K][J].V.Minor = V.Minor) And
           (R.Sets[K][J].V.Patch = V.Patch) Then Allowed := True;
      If Not Allowed Then Continue;
    End;
    Result := True;
    Exit;
  End;
End;

Function Satisfies(Const Ver, Rng : AnsiString) : Boolean;
Var R : TRange; V : TSemVer;
Begin
  V := SvParse(Ver);
  If Not V.Ok Then
  Begin
    Result := False;
    Exit;
  End;
  R := RangeParse(Rng);
  Result := RangeTest(R, V, False);
End;

Function ValidRange(Const Rng : AnsiString) : Boolean;
Begin
  Result := RangeParse(Rng).Ok;
End;

{ plus petite version qui satisfait l'intervalle (minVersion) }
Function MinVersionOf(Const Rng : AnsiString) : AnsiString;
Var R : TRange; K, J : LongInt; Best, Cand : TSemVer; Have : Boolean;
Begin
  Result := '';
  R := RangeParse(Rng);
  If Not R.Ok Then Exit;
  Have := False;
  If RangeTest(R, SvParse('0.0.0'), False) Then
  Begin
    Result := '0.0.0';
    Exit;
  End;
  For K := 0 To High(R.Sets) Do
    For J := 0 To High(R.Sets[K]) Do
    Begin
      If R.Sets[K][J].Any Then Continue;
      Cand := R.Sets[K][J].V;
      If R.Sets[K][J].Op = '>' Then
      Begin
        If Length(Cand.Pre) = 0 Then Inc(Cand.Patch) Else AddStr(Cand.Pre, '0');
      End;
      If ((R.Sets[K][J].Op = '>') Or (R.Sets[K][J].Op = '>=') Or (R.Sets[K][J].Op = '')) And
         RangeTest(R, Cand, True) Then
        If (Not Have) Or (SvCompare(Cand, Best) < 0) Then
        Begin
          Best := Cand;
          Have := True;
        End;
    End;
  If Have Then Result := SvStr(Best);
End;

{ semver.inc : major, minor, patch, premajor, preminor, prepatch,
  prerelease ; Id : --preid }
Function SvInc(Const Ver, Release, Id : AnsiString) : AnsiString;
Var V : TSemVer; K : LongInt; Found : Boolean; N : Int64;
  Procedure IncPre;
  Var J : LongInt;
  Begin
    If Length(V.Pre) = 0 Then
    Begin
      If Id <> '' Then
      Begin
        SetLength(V.Pre, 2);
        V.Pre[0] := Id; V.Pre[1] := '0';
      End
      Else
      Begin
        SetLength(V.Pre, 1);
        V.Pre[0] := '0';
      End;
      Exit;
    End;
    Found := False;
    For J := High(V.Pre) DownTo 0 Do
      If IsNumId(V.Pre[J]) Then
      Begin
        ParseInt(V.Pre[J], N);
        V.Pre[J] := IStr(N + 1);
        Found := True;
        Break;
      End;
    If Not Found Then AddStr(V.Pre, '0');
    If (Id <> '') And (V.Pre[0] <> Id) Then
    Begin
      SetLength(V.Pre, 2);
      V.Pre[0] := Id; V.Pre[1] := '0';
    End;
  End;
Begin
  Result := '';
  V := SvParse(Ver);
  If Not V.Ok Then Exit;
  K := 0;
  If Release = 'major' Then
  Begin
    If (V.Minor <> 0) Or (V.Patch <> 0) Or (Length(V.Pre) = 0) Then Inc(V.Major);
    V.Minor := 0; V.Patch := 0; SetLength(V.Pre, 0);
  End
  Else If Release = 'minor' Then
  Begin
    If (V.Patch <> 0) Or (Length(V.Pre) = 0) Then Inc(V.Minor);
    V.Patch := 0; SetLength(V.Pre, 0);
  End
  Else If Release = 'patch' Then
  Begin
    If Length(V.Pre) = 0 Then Inc(V.Patch);
    SetLength(V.Pre, 0);
  End
  Else If Release = 'premajor' Then
  Begin
    SetLength(V.Pre, 0);
    Inc(V.Major); V.Minor := 0; V.Patch := 0;
    IncPre;
  End
  Else If Release = 'preminor' Then
  Begin
    SetLength(V.Pre, 0);
    Inc(V.Minor); V.Patch := 0;
    IncPre;
  End
  Else If Release = 'prepatch' Then
  Begin
    SetLength(V.Pre, 0);
    Inc(V.Patch);
    IncPre;
  End
  Else If Release = 'prerelease' Then
  Begin
    If Length(V.Pre) = 0 Then Inc(V.Patch);
    IncPre;
  End
  Else Exit;
  Result := SvStr(V);
  K := K;
End;

{ plus haute version de la liste qui satisfait l'intervalle }
Function MaxSatisfying(Const Vers : TStrArr; Const Rng : AnsiString) : AnsiString;
Var R : TRange; K : LongInt; Best, V : TSemVer; Have : Boolean;
Begin
  Result := '';
  R := RangeParse(Rng);
  If Not R.Ok Then Exit;
  Have := False;
  For K := 0 To High(Vers) Do
  Begin
    V := SvParse(Vers[K]);
    If RangeTest(R, V, False) Then
      If (Not Have) Or (SvCompare(V, Best) > 0) Then
      Begin
        Best := V;
        Have := True;
        Result := Vers[K];
      End;
  End;
End;
{ ==================================================================== }
{ Partie 8 - Specifications de paquets (npm-package-arg)                }
{ ==================================================================== }

Type
  TSpec = Record
    Raw, Name, RawSpec : AnsiString;
    Typ : AnsiString;        { version range tag alias file directory remote git }
    FetchSpec : AnsiString;  { version, intervalle, etiquette, chemin, URL }
    SaveSpec : AnsiString;
    SubName, SubTyp, SubFetch, SubRaw : AnsiString;   { alias npm:nom@spec }
    GitHost, GitUser, GitRepo, GitCommittish, GitRange, GitUrl : AnsiString;
    Err, ErrCode : AnsiString;
  End;

{ nom de paquet acceptable (validate-npm-package-name, validForOldPackages) }
Function ValidPkgName(Const N : AnsiString) : Boolean;
Var K, Sl : LongInt; Body : AnsiString;
Begin
  Result := False;
  If (N = '') Or (Length(N) > 214) Then Exit;
  If (N[1] = '.') Or (N[1] = '_') Or (TrimS(N) <> N) Then Exit;
  Body := N;
  If N[1] = '@' Then
  Begin
    Sl := Pos('/', N);
    If (Sl < 3) Or (Sl = Length(N)) Then Exit;
    For K := 2 To Sl - 1 Do
      If Not (N[K] In ['a'..'z', 'A'..'Z', '0'..'9', '-', '.', '_', '~', '!', '*', '''', '(', ')']) Then Exit;
    Body := Copy(N, Sl + 1, Length(N));
    If (Body = '') Or (Body[1] = '.') Or (Body[1] = '_') Then Exit;
  End;
  For K := 1 To Length(Body) Do
    If Not (Body[K] In ['a'..'z', 'A'..'Z', '0'..'9', '-', '.', '_', '~', '!', '*', '''', '(', ')']) Then Exit;
  If (LowerS(N) = 'node_modules') Or (LowerS(N) = 'favicon.ico') Then Exit;
  Result := True;
End;

Function IsUrlSpec(Const S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  K := 1;
  If StartsWith(LowerS(S), 'git+') Then K := 5;
  If (K > Length(S)) Or Not (S[K] In ['a'..'z', 'A'..'Z']) Then Exit;
  While (K <= Length(S)) And (S[K] In ['a'..'z', 'A'..'Z']) Do Inc(K);
  Result := (K <= Length(S)) And (S[K] = ':');
  { lettre d'unite C: (OS/2) : pas une URL }
  If Result And (K = 2) Then Result := False;
End;

Function IsTarballName(Const S : AnsiString) : Boolean;
Var L : AnsiString;
Begin
  L := LowerS(S);
  Result := EndsWith(L, '.tgz') Or EndsWith(L, '.tar.gz') Or EndsWith(L, '.tar');
End;

Function IsFileSpec(Const S : AnsiString) : Boolean;
Begin
  Result := False;
  If S = '' Then Exit;
  If StartsWith(LowerS(S), 'file:') Then
  Begin
    Result := True;
    Exit;
  End;
  If (S[1] = '.') Or (S[1] = '/') Or StartsWith(S, '~/') Then Result := True;
  If (Length(S) >= 2) And (S[2] = ':') And (S[1] In ['a'..'z', 'A'..'Z']) Then Result := True;
  If IS_OS2 And (S[1] = '\') Then Result := True;
End;

{ depot git heberge : github:u/r, gitlab:, bitbucket:, u/r, URL github... }
Function ParseHosted(Const S0 : AnsiString; Var Sp : TSpec) : Boolean;
Var S, Rest, Host, Cm : AnsiString; K : LongInt; Parts : TStrArr;
Begin
  Result := False;
  S := S0;
  Cm := '';
  K := Pos('#', S);
  If K > 0 Then
  Begin
    Cm := Copy(S, K + 1, Length(S));
    S := Copy(S, 1, K - 1);
  End;
  Host := '';
  Rest := '';
  If StartsWith(S, 'github:') Then
  Begin
    Host := 'github'; Rest := Copy(S, 8, Length(S));
  End
  Else If StartsWith(S, 'gitlab:') Then
  Begin
    Host := 'gitlab'; Rest := Copy(S, 8, Length(S));
  End
  Else If StartsWith(S, 'bitbucket:') Then
  Begin
    Host := 'bitbucket'; Rest := Copy(S, 11, Length(S));
  End
  Else If StartsWith(S, 'gist:') Then
  Begin
    Host := 'gist'; Rest := Copy(S, 6, Length(S));
  End
  Else
  Begin
    { URL https://github.com/u/r(.git), git+https://, git+ssh://git@github.com/u/r, git://github.com/u/r }
    Rest := S;
    If StartsWith(Rest, 'git+') Then Delete(Rest, 1, 4);
    For K := 0 To 2 Do
    Begin
      Case K Of
        0 : Host := 'github.com';
        1 : Host := 'gitlab.com';
        2 : Host := 'bitbucket.org';
      End;
      If StartsWith(Rest, 'https://' + Host + '/') Then Rest := Copy(Rest, 9 + Length(Host) + 1, Length(Rest))
      Else If StartsWith(Rest, 'http://' + Host + '/') Then Rest := Copy(Rest, 8 + Length(Host) + 1, Length(Rest))
      Else If StartsWith(Rest, 'ssh://git@' + Host + '/') Then Rest := Copy(Rest, 11 + Length(Host) + 1, Length(Rest))
      Else If StartsWith(Rest, 'git://' + Host + '/') Then Rest := Copy(Rest, 7 + Length(Host) + 1, Length(Rest))
      Else If StartsWith(Rest, 'git@' + Host + ':') Then Rest := Copy(Rest, 5 + Length(Host) + 1, Length(Rest))
      Else If StartsWith(Rest, 'ssh://git@' + Host + ':') Then Rest := Copy(Rest, 11 + Length(Host) + 1, Length(Rest))
      Else If StartsWith(Rest, 'ssh://' + Host + '/') Then Rest := Copy(Rest, 7 + Length(Host) + 1, Length(Rest))
      Else Continue;
      Host := Copy(Host, 1, Pos('.', Host) - 1);
      Break;
    End;
    If Rest = S Then
    Begin
      { raccourci u/r }
      Host := '';
      If (Pos(':', S) = 0) And (Pos('@', S) = 0) And Not IsTarballName(S) And Not IsFileSpec(S) Then
      Begin
        Parts := SplitStr(S, '/');
        If (Length(Parts) = 2) And (Parts[0] <> '') And (Parts[1] <> '') Then
        Begin
          Host := 'github';
          Rest := S;
        End;
      End;
      If Host = '' Then Exit;
    End;
  End;
  If Host = '' Then Exit;
  If EndsWith(Rest, '.git') Then Rest := Copy(Rest, 1, Length(Rest) - 4);
  Parts := SplitStr(Rest, '/');
  If (Length(Parts) <> 2) Or (Parts[0] = '') Or (Parts[1] = '') Then Exit;
  Sp.Typ := 'git';
  Sp.GitHost := Host;
  Sp.GitUser := Parts[0];
  Sp.GitRepo := Parts[1];
  Sp.GitCommittish := '';
  Sp.GitRange := '';
  If StartsWith(Cm, 'semver:') Then Sp.GitRange := UrlDecode(Copy(Cm, 8, Length(Cm)))
  Else Sp.GitCommittish := Cm;
  Sp.SaveSpec := Host + ':' + Parts[0] + '/' + Parts[1];
  If Cm <> '' Then Sp.SaveSpec := Sp.SaveSpec + '#' + Cm;
  Sp.GitUrl := 'https://' + Host + '.com/' + Parts[0] + '/' + Parts[1] + '.git';
  If Host = 'bitbucket' Then Sp.GitUrl := 'https://bitbucket.org/' + Parts[0] + '/' + Parts[1] + '.git';
  Sp.FetchSpec := Sp.GitUrl;
  Result := True;
End;

Procedure SpecInit(Var Sp : TSpec);
Begin
  Sp.Raw := ''; Sp.Name := ''; Sp.RawSpec := ''; Sp.Typ := ''; Sp.FetchSpec := '';
  Sp.SaveSpec := ''; Sp.SubName := ''; Sp.SubTyp := ''; Sp.SubFetch := ''; Sp.SubRaw := '';
  Sp.GitHost := ''; Sp.GitUser := ''; Sp.GitRepo := ''; Sp.GitCommittish := '';
  Sp.GitRange := ''; Sp.GitUrl := ''; Sp.Err := ''; Sp.ErrCode := '';
End;

{ partie "registre" : version, intervalle ou etiquette }
Procedure SpecRegistry(Var Sp : TSpec; Const Spec : AnsiString);
Var S : AnsiString;
Begin
  S := TrimS(Spec);
  If S = '' Then S := '*';
  If SvValid(S) And (Pos(' ', S) = 0) And Not (S[1] In ['<', '>', '~', '^']) Then
  Begin
    Sp.Typ := 'version';
    Sp.FetchSpec := SvClean(S);
  End
  Else If ValidRange(S) Then
  Begin
    Sp.Typ := 'range';
    Sp.FetchSpec := S;
  End
  Else
  Begin
    Sp.Typ := 'tag';
    Sp.FetchSpec := S;
    If UrlEncode(S) <> S Then
    Begin
      Sp.ErrCode := 'EINVALIDTAGNAME';
      Sp.Err := 'Invalid tag name "' + S + '" of package "' + Sp.Raw + '": Tags may not have any characters that encodeURIComponent encodes.';
    End;
  End;
End;

Procedure SpecResolve(Var Sp : TSpec; Const Name, Spec, Where : AnsiString);
Var S, P, L : AnsiString; Sub : TSpec; K : LongInt;
Begin
  Sp.Name := Name;
  Sp.RawSpec := Spec;
  S := Spec;
  If (Name <> '') And Not ValidPkgName(Name) Then
  Begin
    Sp.ErrCode := 'EINVALIDPACKAGENAME';
    Sp.Err := 'Invalid package name "' + Name + '" of package "' + Sp.Raw + '": name can only contain URL-friendly characters.';
    Exit;
  End;
  L := LowerS(S);
  If IsFileSpec(S) Then
  Begin
    P := S;
    If StartsWith(L, 'file:') Then
    Begin
      P := Copy(S, 6, Length(S));
      If StartsWith(P, '//') Then P := Copy(P, 3, Length(P));
    End;
    If IsTarballName(P) Then Sp.Typ := 'file' Else Sp.Typ := 'directory';
    If StartsWith(P, '~/') Then Sp.FetchSpec := PathJoin(GetEnvVar('HOME'), Copy(P, 3, Length(P)))
    Else Sp.FetchSpec := PathResolve(Where, P);
    If IsAbsPath(P) Then Sp.SaveSpec := 'file:' + ToSlash(Sp.FetchSpec)
    Else Sp.SaveSpec := 'file:' + RelPath(Where, Sp.FetchSpec);
    Exit;
  End;
  If StartsWith(L, 'npm:') Then
  Begin
    Sp.Typ := 'alias';
    P := Copy(S, 5, Length(S));
    SpecInit(Sub);
    K := Pos('@', Copy(P, 2, Length(P)));
    If K > 0 Then
    Begin
      Sub.Name := Copy(P, 1, K);
      SpecRegistry(Sub, Copy(P, K + 2, Length(P)));
    End
    Else
    Begin
      Sub.Name := P;
      SpecRegistry(Sub, '*');
    End;
    Sp.SubName := Sub.Name;
    Sp.SubTyp := Sub.Typ;
    Sp.SubFetch := Sub.FetchSpec;
    Sp.SubRaw := P;
    Sp.FetchSpec := Sub.FetchSpec;
    If Not ValidPkgName(Sub.Name) Then
    Begin
      Sp.ErrCode := 'EINVALIDPACKAGENAME';
      Sp.Err := 'Invalid package name "' + Sub.Name + '"';
    End;
    Exit;
  End;
  If StartsWith(L, 'workspace:') Then
  Begin
    { protocole workspace: (pnpm, yarn) : accepte, lien vers l'espace de travail }
    Sp.Typ := 'directory';
    Sp.FetchSpec := '';
    Sp.SaveSpec := S;
    Exit;
  End;
  If ParseHosted(S, Sp) Then Exit;
  If IsUrlSpec(S) Then
  Begin
    If StartsWith(L, 'git') Then
    Begin
      Sp.Typ := 'git';
      Sp.SaveSpec := S;
      P := S;
      If StartsWith(P, 'git+') Then Delete(P, 1, 4);
      K := Pos('#', P);
      If K > 0 Then
      Begin
        Sp.GitCommittish := Copy(P, K + 1, Length(P));
        P := Copy(P, 1, K - 1);
      End;
      Sp.GitUrl := P;
      Sp.FetchSpec := P;
    End
    Else If StartsWith(L, 'http:') Or StartsWith(L, 'https:') Then
    Begin
      Sp.Typ := 'remote';
      Sp.FetchSpec := S;
      Sp.SaveSpec := S;
    End
    Else
    Begin
      Sp.ErrCode := 'EUNSUPPORTEDPROTOCOL';
      Sp.Err := 'Unsupported URL Type "' + Copy(S, 1, Pos(':', S)) + '": ' + S;
    End;
    Exit;
  End;
  If (Pos('/', S) > 0) Or IsTarballName(S) Or (IS_OS2 And (Pos('\', S) > 0)) Then
  Begin
    If IsTarballName(S) Then Sp.Typ := 'file' Else Sp.Typ := 'directory';
    Sp.FetchSpec := PathResolve(Where, S);
    Sp.SaveSpec := 'file:' + RelPath(Where, Sp.FetchSpec);
    Exit;
  End;
  SpecRegistry(Sp, S);
End;

{ npa(arg) : "nom@spec", "@scope/nom@spec", chemin, URL... }
Function ParseSpec(Const Arg, Where : AnsiString) : TSpec;
Var K : LongInt; NamePart, Name, Spec : AnsiString;
Begin
  SpecInit(Result);
  Result.Raw := Arg;
  K := Pos('@', Copy(Arg, 2, Length(Arg)));
  If K > 0 Then K := K + 1;
  If K > 0 Then NamePart := Copy(Arg, 1, K - 1) Else NamePart := Arg;
  Name := '';
  If IsUrlSpec(Arg) Then Spec := Arg
  Else If (Pos('@', Arg) > 1) And (Pos(':', Arg) > Pos('@', Arg)) And (Pos('.', Copy(Arg, Pos('@', Arg), Length(Arg))) > 0) And
          (Pos('/', Copy(Arg, 1, Pos('@', Arg))) = 0) And (Arg[1] <> '@') Then
    Spec := 'git+ssh://' + Arg
  Else If (NamePart <> '') And (NamePart[1] <> '@') And ((Pos('/', NamePart) > 0) Or IsTarballName(NamePart) Or
          (IS_OS2 And (Pos('\', NamePart) > 0))) Then Spec := Arg
  Else If K > 0 Then
  Begin
    Name := NamePart;
    Spec := Copy(Arg, K + 1, Length(Arg));
    If Spec = '' Then Spec := '*';
  End
  Else If ValidPkgName(Arg) Then
  Begin
    Name := Arg;
    Spec := '*';
  End
  Else Spec := Arg;
  SpecResolve(Result, Name, Spec, Where);
  If (Name <> '') And (Result.Typ = 'tag') And (Copy(Arg, Length(Arg), 1) <> '@') And (K = 0) Then
  Begin
    { "nom" seul : etiquette latest }
    Result.Typ := 'tag';
  End;
End;

{ dependance de package.json : nom + spec }
Function DepSpec(Const Name, Spec, Where : AnsiString) : TSpec;
Begin
  SpecInit(Result);
  Result.Raw := Name + '@' + Spec;
  SpecResolve(Result, Name, Spec, Where);
End;

Function IsRegistrySpec(Const Sp : TSpec) : Boolean;
Begin
  Result := (Sp.Typ = 'version') Or (Sp.Typ = 'range') Or (Sp.Typ = 'tag') Or (Sp.Typ = 'alias');
End;
{ ==================================================================== }
{ Partie 9 - Configuration (.npmrc, npm_config_*, ligne de commande),    }
{            journal et erreurs au format de npm                         }
{ ==================================================================== }

Const
  L_CLI = 0; L_ENV = 1; L_PROJ = 2; L_USER = 3; L_GLOB = 4; L_BUILTIN = 5; L_DEF = 6;
  LayerNames : Array[0..6] Of String[12] = ('cli', 'env', 'project', 'user', 'global', 'builtin', 'default');

  { options booleennes de npm 10 (definitions de @npmcli/config) }
  BoolOpts1 = ' all allow-same-version audit bin-links commit-hooks description dev diff-ignore-all-space diff-name-only diff-no-prefix diff-text dry-run engine-strict expect-results force foreground-scripts ';
  BoolOpts2 = ' format-package-lock fund git-tag-version global global-style if-present ignore-scripts include-staged include-workspace-root install-links json legacy-bundling legacy-peer-deps link long offline ';
  BoolOpts3 = ' omit-lockfile-registry-resolved optional package-lock package-lock-only parseable prefer-dedupe prefer-offline prefer-online production progress provenance read-only rebuild-bundle save save-bundle ';
  BoolOpts4 = ' save-dev save-exact save-optional save-peer save-prod shrinkwrap sign-git-commit sign-git-tag strict-peer-deps strict-ssl timing unicode update-notifier usage version versions workspaces ';
  BoolOpts5 = ' workspaces-update yes zero-utf8 zero-version call-shell shell-auto-fallback ignore-existing no-install ';
  { options a valeur ([] : multiples, ? : valeur ou booleen) }
  StrOpts1 = ' _auth access also audit-level auth-type before browser? ca[] cache cache-max cache-min cafile call cert cidr[] color? cpu depth diff[] diff-dst-prefix diff-src-prefix diff-unified editor ';
  StrOpts2 = ' expect-result-count fetch-retries fetch-retry-factor fetch-retry-maxtimeout fetch-retry-mintimeout fetch-timeout git globalconfig heading https-proxy include[] init-author-email init-author-name ';
  StrOpts3 = ' init-author-url init-license init-module init-version init.author.email init.author.name init.author.url init.license init.module init.version install-strategy key libc local-address location ';
  StrOpts4 = ' lockfile-version loglevel logs-dir logs-max maxsockets message node-options noproxy[] omit[] only os otp pack-destination package[] prefix preid provenance-file proxy registry replace-registry-host ';
  StrOpts5 = ' save-prefix sbom-format sbom-type scope script-shell searchexclude searchlimit searchopts searchstaleness shell tag tag-version-prefix umask user-agent userconfig viewer which workspace[] ';

Type
  TLayer = Record
    Keys, Vals : TStrArr;
    Src : AnsiString;
    Loaded : Boolean;
  End;

Var
  Cfg : Array[0..6] Of TLayer;
  Positional : TStrArr;         { arguments restants (commande et parametres) }
  RawArgv : TStrArr;
  LogLevel : LongInt;           { 0 silent 1 error 2 warn 3 notice 4 http 5 timing 6 info 7 verbose 8 silly }
  DebugLog : TSBuf;
  DebugN : LongInt;
  LogFilePath : AnsiString;
  StartMs : Int64;
  LocalPrefix, GlobalPrefix, CacheDir, HomeDir, NodeExe, NpmCmdName : AnsiString;
  ExitCodeV : LongInt;
  UseColor, ErrColor : Boolean;
  UnknownOpts : TStrArr;
  ProjectRcLoaded : Boolean;

Function HomePath : AnsiString;
Begin
  Result := GetEnvVar('HOME');
  If Result = '' Then Result := GetEnvVar('USERPROFILE');
  If (Result = '') And IS_OS2 Then Result := 'C:\NPM';
  If Result = '' Then Result := '/';
End;

Procedure LayerSet(L : LongInt; Const Key, Val : AnsiString);
Var K : LongInt;
Begin
  For K := 0 To High(Cfg[L].Keys) Do
    If Cfg[L].Keys[K] = Key Then
    Begin
      Cfg[L].Vals[K] := Val;
      Exit;
    End;
  AddStr(Cfg[L].Keys, Key);
  AddStr(Cfg[L].Vals, Val);
End;

Procedure LayerDel(L : LongInt; Const Key : AnsiString);
Var K, J : LongInt;
Begin
  For K := 0 To High(Cfg[L].Keys) Do
    If Cfg[L].Keys[K] = Key Then
    Begin
      For J := K To High(Cfg[L].Keys) - 1 Do
      Begin
        Cfg[L].Keys[J] := Cfg[L].Keys[J + 1];
        Cfg[L].Vals[J] := Cfg[L].Vals[J + 1];
      End;
      SetLength(Cfg[L].Keys, Length(Cfg[L].Keys) - 1);
      SetLength(Cfg[L].Vals, Length(Cfg[L].Vals) - 1);
      Exit;
    End;
End;

Function LayerIdx(L : LongInt; Const Key : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(Cfg[L].Keys) Do
    If Cfg[L].Keys[K] = Key Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ valeur d'une cle (premiere couche qui la definit) }
Function CfgGet(Const Key : AnsiString) : AnsiString;
Var L, K : LongInt;
Begin
  Result := '';
  For L := 0 To 6 Do
  Begin
    K := LayerIdx(L, Key);
    If K >= 0 Then
    Begin
      Result := Cfg[L].Vals[K];
      Exit;
    End;
  End;
End;

Function CfgWhere(Const Key : AnsiString) : LongInt;
Var L : LongInt;
Begin
  Result := -1;
  For L := 0 To 6 Do
    If LayerIdx(L, Key) >= 0 Then
    Begin
      Result := L;
      Exit;
    End;
End;

Function CfgHas(Const Key : AnsiString) : Boolean;
Begin
  Result := CfgWhere(Key) >= 0;
End;

Function CfgBool(Const Key : AnsiString) : Boolean;
Var V : AnsiString;
Begin
  V := LowerS(CfgGet(Key));
  Result := (V <> '') And (V <> 'false') And (V <> '0') And (V <> 'null') And (V <> 'undefined');
End;

{ liste (valeurs multiples separees par #1) }
Function CfgList(Const Key : AnsiString) : TStrArr;
Var V : AnsiString; A : TStrArr; K : LongInt;
Begin
  SetLength(Result, 0);
  V := CfgGet(Key);
  If V = '' Then Exit;
  A := SplitStr(V, #1);
  For K := 0 To High(A) Do
    If A[K] <> '' Then AddStr(Result, A[K]);
End;

Function CfgInt(Const Key : AnsiString; D : LongInt) : LongInt;
Begin
  Result := StrToIntDef(CfgGet(Key), D);
End;

Procedure CfgSetCli(Const Key, Val : AnsiString);
Begin
  LayerSet(L_CLI, Key, Val);
End;

Procedure CfgAddCli(Const Key, Val : AnsiString);
Var K : LongInt;
Begin
  K := LayerIdx(L_CLI, Key);
  If (K >= 0) And (Cfg[L_CLI].Vals[K] <> '') Then Cfg[L_CLI].Vals[K] := Cfg[L_CLI].Vals[K] + #1 + Val
  Else LayerSet(L_CLI, Key, Val);
End;

{ type d'une option : 0 inconnue, 1 booleenne, 2 valeur, 3 valeurs
  multiples, 4 valeur ou booleen. Les listes sont en morceaux : OS2PC
  limite une constante chaine a 255 caracteres ; elles sont reunies une
  fois, a l'execution. }
Var
  BoolOptsV, StrOptsV : AnsiString;

Function OptType(Const Key : AnsiString) : LongInt;
Begin
  If BoolOptsV = '' Then
  Begin
    BoolOptsV := BoolOptsV + BoolOpts1;
    BoolOptsV := BoolOptsV + BoolOpts2;
    BoolOptsV := BoolOptsV + BoolOpts3;
    BoolOptsV := BoolOptsV + BoolOpts4;
    BoolOptsV := BoolOptsV + BoolOpts5;
    StrOptsV := StrOptsV + StrOpts1;
    StrOptsV := StrOptsV + StrOpts2;
    StrOptsV := StrOptsV + StrOpts3;
    StrOptsV := StrOptsV + StrOpts4;
    StrOptsV := StrOptsV + StrOpts5;
  End;
  Result := 0;
  If Pos(' ' + Key + ' ', BoolOptsV) > 0 Then Result := 1
  Else If Pos(' ' + Key + ' ', StrOptsV) > 0 Then Result := 2
  Else If Pos(' ' + Key + '[] ', StrOptsV) > 0 Then Result := 3
  Else If Pos(' ' + Key + '? ', StrOptsV) > 0 Then Result := 4;
End;

{ ---- fichiers .npmrc (format ini) ---- }

Function ExpandEnvRefs(Const S : AnsiString) : AnsiString;
Var K, E : LongInt; Nm : AnsiString; Opt : Boolean;
Begin
  Result := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) And (S[K + 1] = '$') Then
    Begin
      Result := Result + '$';
      Inc(K, 2);
      Continue;
    End;
    If (S[K] = '$') And (K < Length(S)) And (S[K + 1] = '{') Then
    Begin
      E := K + 2;
      While (E <= Length(S)) And (S[E] <> '}') Do Inc(E);
      If E <= Length(S) Then
      Begin
        Nm := Copy(S, K + 2, E - K - 2);
        Opt := (Nm <> '') And (Nm[Length(Nm)] = '?');
        If Opt Then Delete(Nm, Length(Nm), 1);
        If HasEnvVar(Nm) Or Opt Then Result := Result + GetEnvVar(Nm)
        Else Result := Result + Copy(S, K, E - K + 1);
        K := E + 1;
        Continue;
      End;
    End;
    Result := Result + S[K];
    Inc(K);
  End;
End;

Procedure LoadRc(L : LongInt; Const Path : AnsiString);
Var T, Line, Key, Val : AnsiString; Lines : TStrArr; K, E : LongInt; P : PJ;
Begin
  Cfg[L].Src := Path;
  If Not FileRead(Path, T) Then Exit;
  Cfg[L].Loaded := True;
  T := ReplaceAll(T, #13, '');
  Lines := SplitStr(T, #10);
  For K := 0 To High(Lines) Do
  Begin
    Line := TrimS(Lines[K]);
    If (Line = '') Or (Line[1] = ';') Or (Line[1] = '#') Or (Line[1] = '[') Then Continue;
    E := Pos('=', Line);
    If E = 0 Then
    Begin
      Key := Line;
      Val := 'true';
    End
    Else
    Begin
      Key := TrimS(Copy(Line, 1, E - 1));
      Val := TrimS(Copy(Line, E + 1, Length(Line)));
    End;
    If (Length(Val) >= 2) And (Val[1] = '"') And (Val[Length(Val)] = '"') Then
    Begin
      P := JParse(Val);
      If (P <> Nil) And (P^.K = JSTR) Then Val := P^.S;
      JFree(P);
    End
    Else If (Length(Val) >= 2) And (Val[1] = '''') And (Val[Length(Val)] = '''') Then
      Val := Copy(Val, 2, Length(Val) - 2);
    Key := ExpandEnvRefs(Key);
    Val := ExpandEnvRefs(Val);
    If EndsWith(Key, '[]') Then
    Begin
      Key := Copy(Key, 1, Length(Key) - 2);
      E := LayerIdx(L, Key);
      If E >= 0 Then Cfg[L].Vals[E] := Cfg[L].Vals[E] + #1 + Val
      Else LayerSet(L, Key, Val);
    End
    Else LayerSet(L, Key, Val);
  End;
End;

Function RcText(L : LongInt) : AnsiString;
Var K, J : LongInt; Vs : TStrArr;
Begin
  Result := '';
  For K := 0 To High(Cfg[L].Keys) Do
  Begin
    If Pos(#1, Cfg[L].Vals[K]) > 0 Then
    Begin
      Vs := SplitStr(Cfg[L].Vals[K], #1);
      For J := 0 To High(Vs) Do Result := Result + Cfg[L].Keys[K] + '[]=' + Vs[J] + #10;
    End
    Else Result := Result + Cfg[L].Keys[K] + '=' + Cfg[L].Vals[K] + #10;
  End;
End;

Function SaveRc(L : LongInt) : Boolean;
Begin
  MakeDirs(DirName(Cfg[L].Src));
  Result := FileWrite(Cfg[L].Src, RcText(L));
End;

{ ---- journal ---- }

Function LevelNum(Const S : AnsiString) : LongInt;
Begin
  If S = 'silent' Then Result := 0
  Else If S = 'error' Then Result := 1
  Else If S = 'warn' Then Result := 2
  Else If S = 'notice' Then Result := 3
  Else If S = 'http' Then Result := 4
  Else If S = 'timing' Then Result := 5
  Else If S = 'info' Then Result := 6
  Else If (S = 'verbose') Then Result := 7
  Else If S = 'silly' Then Result := 8
  Else Result := 3;
End;

Procedure DebugAdd(Const Lvl, Msg : AnsiString);
Var Lines : TStrArr; K : LongInt;
Begin
  Lines := SplitStr(Msg, #10);
  For K := 0 To High(Lines) Do
    SBAdd(DebugLog, IStr(DebugN) + ' ' + Lvl + ' ' + Lines[K] + #10);
  Inc(DebugN);
End;

Function LvlPrefix(Const Lvl : AnsiString) : AnsiString;
Begin
  Result := 'npm ' + Lvl;
  If ErrColor Then
  Begin
    If Lvl = 'error' Then Result := 'npm ' + #27'[31m' + Lvl + #27'[39m'
    Else If Lvl = 'warn' Then Result := 'npm ' + #27'[33m' + Lvl + #27'[39m'
    Else If Lvl = 'notice' Then Result := 'npm ' + #27'[34m' + Lvl + #27'[39m'
    Else If Lvl = 'http' Then Result := 'npm ' + #27'[32m' + Lvl + #27'[39m'
    Else Result := 'npm ' + #27'[90m' + Lvl + #27'[39m';
  End;
End;

Procedure NLog(Const Lvl, Msg : AnsiString);
Var Lines : TStrArr; K : LongInt;
Begin
  DebugAdd(Lvl, Msg);
  If LevelNum(Lvl) > LogLevel Then Exit;
  Lines := SplitStr(Msg, #10);
  For K := 0 To High(Lines) Do
    If Lines[K] = '' Then OutText(2, LvlPrefix(Lvl) + #10)
    Else OutText(2, LvlPrefix(Lvl) + ' ' + Lines[K] + #10);
End;

Procedure LogWarn(Const Msg : AnsiString);
Begin
  NLog('warn', Msg);
End;

Procedure LogNotice(Const Msg : AnsiString);
Begin
  NLog('notice', Msg);
End;

Procedure LogHttp(Const Msg : AnsiString);
Begin
  NLog('http', Msg);
End;

Procedure LogInfo(Const Msg : AnsiString);
Begin
  NLog('info', Msg);
End;

Procedure LogVerbose(Const Msg : AnsiString);
Begin
  NLog('verbose', Msg);
End;

Procedure LogSilly(Const Msg : AnsiString);
Begin
  NLog('silly', Msg);
End;

{ sortie "npm error" : chaque ligne precedee du prefixe }
Var
  { erreur en cours, pour la sortie JSON de --json (output-error.js) }
  JErrCode, JErrText, JErrSummary, JErrDetail : AnsiString;
  JErrExplicit, JErrDone : Boolean;

Procedure LogError(Const Msg : AnsiString);
Begin
  NLog('error', Msg);
  If StartsWith(Msg, 'code ') And (JErrCode = '') Then JErrCode := Copy(Msg, 6, Length(Msg))
  Else JErrText := JErrText + Msg + #10;
End;

Procedure LogErrorP(Const Pfx, Msg : AnsiString);
Var Lines : TStrArr; K : LongInt;
Begin
  Lines := SplitStr(Msg, #10);
  For K := 0 To High(Lines) Do
  Begin
    If Pfx = '' Then NLog('error', Lines[K])
    Else If Lines[K] = '' Then NLog('error', Pfx)
    Else NLog('error', Pfx + ' ' + Lines[K]);
    JErrText := JErrText + Lines[K] + #10;
  End;
End;

{ resume et details d'une erreur (sortie JSON) }
Procedure SetJsonErr(Const Summary, Detail : AnsiString);
Begin
  JErrSummary := Summary;
  JErrDetail := Detail;
  JErrExplicit := True;
End;

Function LogsDir : AnsiString;
Begin
  Result := CfgGet('logs-dir');
  If Result = '' Then Result := PathJoin(CacheDir, '_logs');
End;

Procedure WriteDebugLog;
Var Names : TStrArr; Kinds : TIntArr; K, Max, N : LongInt; Old : TStrArr;
Begin
  Max := CfgInt('logs-max', 10);
  If Max <= 0 Then Exit;
  If LogFilePath = '' Then Exit;
  MakeDirs(LogsDir);
  FileWrite(LogFilePath, SBText(DebugLog));
  { menage : garder les Max derniers journaux }
  If ListDir(LogsDir, Names, Kinds) Then
  Begin
    SetLength(Old, 0);
    For K := 0 To High(Names) Do
      If EndsWith(Names[K], '-debug-0.log') Then AddStr(Old, Names[K]);
    SortStrArr(Old, False);
    N := Length(Old) - Max;
    For K := 0 To N - 1 Do RemoveFile(PathJoin(LogsDir, Old[K]));
  End;
End;

Function TrimNl(Const S : AnsiString) : AnsiString;
Var A, B : LongInt;
Begin
  A := 1;
  B := Length(S);
  While (A <= B) And (S[A] In [' ', #9, #10, #13]) Do Inc(A);
  While (B >= A) And (S[B] In [' ', #9, #10, #13]) Do Dec(B);
  Result := Copy(S, A, B - A + 1);
End;

Procedure LogFinalLine;
Begin
  If (LogFilePath <> '') And (CfgInt('logs-max', 10) > 0) Then
    NLog('error', 'A complete log of this run can be found in: ' + LogFilePath);
  { --json : l'erreur aussi en JSON sur la sortie standard }
  If CfgBool('json') And Not JErrDone And ((JErrCode <> '') Or (JErrText <> '') Or JErrExplicit) Then
  Begin
    JErrDone := True;
    If Not JErrExplicit Then
    Begin
      JErrSummary := JErrText;
      JErrDetail := '';
    End;
    StdOut('{');
    StdOut('  "error": {');
    If JErrCode <> '' Then StdOut('    "code": ' + JQuote(JErrCode) + ',');
    StdOut('    "summary": ' + JQuote(TrimNl(JErrSummary)) + ',');
    StdOut('    "detail": ' + JQuote(TrimNl(JErrDetail)));
    StdOut('  }');
    StdOut('}');
  End;
End;

{ erreur fatale au format de npm : code, lignes de details, journal }
Procedure NpmFail(Const Code, Detail : AnsiString; Ec : LongInt);
Begin
  If Code <> '' Then LogError('code ' + Code);
  If Detail <> '' Then LogErrorP('', Detail);
  LogFinalLine;
  ExitCodeV := Ec;
End;

{ ---- analyse de la ligne de commande (comme nopt) ---- }

Procedure ApplyShort(Const S : AnsiString; Var Out : TStrArr);
Begin
  If (S = 'd') Then Begin AddStr(Out, '--loglevel'); AddStr(Out, 'info'); End
  Else If (S = 'dd') Or (S = 'verbose') Then Begin AddStr(Out, '--loglevel'); AddStr(Out, 'verbose'); End
  Else If S = 'ddd' Then Begin AddStr(Out, '--loglevel'); AddStr(Out, 'silly'); End
  Else If (S = 'q') Or (S = 'quiet') Then Begin AddStr(Out, '--loglevel'); AddStr(Out, 'warn'); End
  Else If (S = 's') Or (S = 'silent') Then Begin AddStr(Out, '--loglevel'); AddStr(Out, 'silent'); End
  Else If S = 'enjoy-by' Then AddStr(Out, '--before')
  Else If S = 'desc' Then AddStr(Out, '--description')
  Else If (S = 'help') Or (S = 'h') Or (S = 'H') Or (S = '?') Then AddStr(Out, '--usage')
  Else If S = 'local' Then AddStr(Out, '--no-global')
  Else If (S = 'n') Or (S = 'no') Then AddStr(Out, '--no-yes')
  Else If (S = 'porcelain') Or (S = 'p') Then AddStr(Out, '--parseable')
  Else If S = 'readonly' Then AddStr(Out, '--read-only')
  Else If S = 'reg' Then AddStr(Out, '--registry')
  Else If S = 'iwr' Then AddStr(Out, '--include-workspace-root')
  Else If S = 'a' Then AddStr(Out, '--all')
  Else If S = 'c' Then AddStr(Out, '--call')
  Else If S = 'f' Then AddStr(Out, '--force')
  Else If S = 'g' Then AddStr(Out, '--global')
  Else If S = 'L' Then AddStr(Out, '--location')
  Else If S = 'l' Then AddStr(Out, '--long')
  Else If S = 'm' Then AddStr(Out, '--message')
  Else If S = 'C' Then AddStr(Out, '--prefix')
  Else If S = 'S' Then AddStr(Out, '--save')
  Else If S = 'B' Then AddStr(Out, '--save-bundle')
  Else If S = 'D' Then AddStr(Out, '--save-dev')
  Else If S = 'E' Then AddStr(Out, '--save-exact')
  Else If S = 'O' Then AddStr(Out, '--save-optional')
  Else If S = 'P' Then AddStr(Out, '--save-prod')
  Else If S = 'v' Then AddStr(Out, '--version')
  Else If S = 'w' Then AddStr(Out, '--workspace')
  Else If S = 'ws' Then AddStr(Out, '--workspaces')
  Else If S = 'y' Then AddStr(Out, '--yes')
  Else AddStr(Out, '--' + S);
End;

Function IsShort(Const S : AnsiString) : Boolean;
Begin
  Result := (S = 'd') Or (S = 'dd') Or (S = 'ddd') Or (S = 'q') Or (S = 's') Or (S = 'h') Or (S = 'H') Or
    (S = '?') Or (S = 'n') Or (S = 'p') Or (S = 'a') Or (S = 'c') Or (S = 'f') Or (S = 'g') Or (S = 'L') Or
    (S = 'l') Or (S = 'm') Or (S = 'C') Or (S = 'S') Or (S = 'B') Or (S = 'D') Or (S = 'E') Or (S = 'O') Or
    (S = 'P') Or (S = 'v') Or (S = 'w') Or (S = 'ws') Or (S = 'y') Or (S = 'quiet') Or (S = 'silent') Or
    (S = 'verbose') Or (S = 'desc') Or (S = 'help') Or (S = 'local') Or (S = 'no') Or (S = 'porcelain') Or
    (S = 'readonly') Or (S = 'reg') Or (S = 'iwr') Or (S = 'enjoy-by');
End;

{ developpe les raccourcis ; -abc -> -a -b -c quand chaque lettre en est un }
Function ExpandArgs(Const A : TStrArr) : TStrArr;
Var K, J : LongInt; S, Nm, Eq : AnsiString; All : Boolean;
Begin
  SetLength(Result, 0);
  K := 0;
  While K <= High(A) Do
  Begin
    S := A[K];
    If S = '--' Then
    Begin
      For J := K To High(A) Do AddStr(Result, A[J]);
      Exit;
    End;
    If (Length(S) >= 2) And (S[1] = '-') And (S <> '-') Then
    Begin
      If S[2] = '-' Then Nm := Copy(S, 3, Length(S)) Else Nm := Copy(S, 2, Length(S));
      Eq := '';
      J := Pos('=', Nm);
      If J > 0 Then
      Begin
        Eq := Copy(Nm, J, Length(Nm));
        Nm := Copy(Nm, 1, J - 1);
      End;
      If (OptType(Nm) = 0) And IsShort(Nm) Then
      Begin
        ApplyShort(Nm, Result);
        If Eq <> '' Then Result[High(Result)] := Result[High(Result)] + Eq;
      End
      Else If (S[2] <> '-') And (Length(Nm) > 1) And (Eq = '') And (OptType(Nm) = 0) Then
      Begin
        All := True;
        For J := 1 To Length(Nm) Do
          If Not IsShort(Nm[J]) Then All := False;
        If All Then
          For J := 1 To Length(Nm) Do ApplyShort(Nm[J], Result)
        Else AddStr(Result, '--' + Nm + Eq);
      End
      Else AddStr(Result, '--' + Nm + Eq);
    End
    Else AddStr(Result, S);
    Inc(K);
  End;
End;

{ analyse les options ; rend les arguments positionnels }
Procedure ParseCli(Const Args0 : TStrArr);
Var A : TStrArr; K, T : LongInt; S, Nm, Val : AnsiString; HadEq, Neg : Boolean;
Begin
  A := ExpandArgs(Args0);
  SetLength(Positional, 0);
  K := 0;
  While K <= High(A) Do
  Begin
    S := A[K];
    { /? : aide, a la facon des commandes d'OS/2 et de DOS (comme -h,
      -? et --help : npm /? donne l'aide generale, npm install /? celle
      de la commande) }
    If S = '/?' Then
    Begin
      A[K] := '--usage';
      S := A[K];
    End;
    If S = '--' Then
    Begin
      Inc(K);
      AddStr(Positional, '--');
      While K <= High(A) Do
      Begin
        AddStr(Positional, A[K]);
        Inc(K);
      End;
      Break;
    End;
    If StartsWith(S, '--') And (Length(S) > 2) Then
    Begin
      Nm := Copy(S, 3, Length(S));
      HadEq := Pos('=', Nm) > 0;
      Val := '';
      If HadEq Then
      Begin
        Val := Copy(Nm, Pos('=', Nm) + 1, Length(Nm));
        Nm := Copy(Nm, 1, Pos('=', Nm) - 1);
      End;
      Neg := False;
      If StartsWith(Nm, 'no-') And (OptType(Nm) = 0) Then
      Begin
        Neg := True;
        Nm := Copy(Nm, 4, Length(Nm));
      End;
      T := OptType(Nm);
      If Neg Then
      Begin
        If T = 3 Then LayerSet(L_CLI, Nm, '')
        Else CfgSetCli(Nm, 'false');
      End
      Else If T = 1 Then
      Begin
        If HadEq Then
        Begin
          If (LowerS(Val) = 'false') Or (Val = '0') Or (Val = '') Then CfgSetCli(Nm, 'false')
          Else CfgSetCli(Nm, 'true');
        End
        Else If (K < High(A)) And ((A[K + 1] = 'true') Or (A[K + 1] = 'false')) Then
        Begin
          CfgSetCli(Nm, A[K + 1]);
          Inc(K);
        End
        Else CfgSetCli(Nm, 'true');
      End
      Else If (T = 2) Or (T = 3) Then
      Begin
        If Not HadEq Then
        Begin
          If K < High(A) Then
          Begin
            Val := A[K + 1];
            Inc(K);
          End
          Else Val := '';
        End;
        If T = 3 Then CfgAddCli(Nm, Val) Else CfgSetCli(Nm, Val);
      End
      Else If T = 4 Then
      Begin
        If HadEq Then CfgSetCli(Nm, Val)
        Else If (K < High(A)) And ((A[K + 1] = 'always') Or (A[K + 1] = 'true') Or (A[K + 1] = 'false')) Then
        Begin
          CfgSetCli(Nm, A[K + 1]);
          Inc(K);
        End
        Else CfgSetCli(Nm, 'true');
      End
      Else
      Begin
        { option inconnue : booleenne sauf avec "=" (comme nopt) }
        AddStr(UnknownOpts, Nm);
        If HadEq Then CfgSetCli(Nm, Val) Else CfgSetCli(Nm, 'true');
      End;
    End
    Else AddStr(Positional, S);
    Inc(K);
  End;
End;

{ ---- chargement ---- }

Function FindLocalPrefix(Const Start : AnsiString) : AnsiString;
Var D, P : AnsiString;
Begin
  D := Start;
  Repeat
    If FileExists(PathJoin(D, 'package.json')) Or DirExists(PathJoin(D, 'node_modules')) Then
    Begin
      Result := D;
      Exit;
    End;
    P := DirName(D);
    If (P = D) Or (P = '') Then Break;
    D := P;
  Until False;
  Result := Start;
End;

Function DefaultGlobalPrefix : AnsiString;
Begin
  If IS_OS2 Then Result := 'C:\NPM'
  Else
  Begin
    Result := GetEnvVar('PREFIX');
    If Result = '' Then Result := DirName(DirName(NodeExe));
    If Result = '' Then Result := '/usr/local';
  End;
End;

Procedure SetDefaults;
Begin
  LayerSet(L_DEF, 'registry', 'https://registry.npmjs.org/');
  LayerSet(L_DEF, 'loglevel', 'notice');
  LayerSet(L_DEF, 'save', 'true');
  LayerSet(L_DEF, 'save-prefix', '^');
  LayerSet(L_DEF, 'fund', 'true');
  LayerSet(L_DEF, 'audit', 'true');
  LayerSet(L_DEF, 'package-lock', 'true');
  LayerSet(L_DEF, 'bin-links', 'true');
  LayerSet(L_DEF, 'color', 'true');
  LayerSet(L_DEF, 'progress', 'true');
  LayerSet(L_DEF, 'strict-ssl', 'true');
  LayerSet(L_DEF, 'tag', 'latest');
  LayerSet(L_DEF, 'init-version', '1.0.0');
  LayerSet(L_DEF, 'init-license', 'ISC');
  LayerSet(L_DEF, 'init-module', PathJoin(HomeDir, '.npm-init.js'));
  LayerSet(L_DEF, 'tag-version-prefix', 'v');
  LayerSet(L_DEF, 'git-tag-version', 'true');
  LayerSet(L_DEF, 'commit-hooks', 'true');
  LayerSet(L_DEF, 'depth', '');
  LayerSet(L_DEF, 'logs-max', '10');
  LayerSet(L_DEF, 'auth-type', 'web');
  LayerSet(L_DEF, 'searchlimit', '20');
  LayerSet(L_DEF, 'searchstaleness', '900');
  LayerSet(L_DEF, 'fetch-retries', '2');
  LayerSet(L_DEF, 'fetch-timeout', '300000');
  LayerSet(L_DEF, 'maxsockets', '15');
  { npm : vrai si LANG/LC_ALL demande UTF-8 ; la console d'OS2-Zero est en
    CP850 et sa police n'a pas les traits de l'arbre : faux par defaut }
  If IS_OS2 Then LayerSet(L_DEF, 'unicode', 'false') Else LayerSet(L_DEF, 'unicode', 'true');
  LayerSet(L_DEF, 'update-notifier', 'true');
  LayerSet(L_DEF, 'optional', 'true');
  LayerSet(L_DEF, 'install-strategy', 'hoisted');
  LayerSet(L_DEF, 'lockfile-version', '');
  LayerSet(L_DEF, 'diff-unified', '3');
  LayerSet(L_DEF, 'diff-src-prefix', 'a/');
  LayerSet(L_DEF, 'diff-dst-prefix', 'b/');
  LayerSet(L_DEF, 'sbom-type', 'library');
  LayerSet(L_DEF, 'heading', 'npm');
  LayerSet(L_DEF, 'umask', '18');
  LayerSet(L_DEF, 'git', 'git');
  LayerSet(L_DEF, 'cache', CacheDir);
  LayerSet(L_DEF, 'prefix', GlobalPrefix);
  LayerSet(L_DEF, 'userconfig', PathJoin(HomeDir, '.npmrc'));
  If IS_OS2 Then
  Begin
    LayerSet(L_DEF, 'globalconfig', PathJoin(GlobalPrefix, 'etc\npmrc'));
    LayerSet(L_DEF, 'script-shell', '');
    LayerSet(L_DEF, 'shell', 'C:\CMD.EXE');
    LayerSet(L_DEF, 'editor', 'C:\E.EXE');
    LayerSet(L_DEF, 'browser', '');
    LayerSet(L_DEF, 'viewer', 'browser');
  End
  Else
  Begin
    LayerSet(L_DEF, 'globalconfig', PathJoin(GlobalPrefix, 'etc/npmrc'));
    LayerSet(L_DEF, 'shell', '/bin/bash');
    LayerSet(L_DEF, 'editor', 'vi');
    LayerSet(L_DEF, 'viewer', 'man');
  End;
  LayerSet(L_DEF, 'node-version', NODE_VERSION);
  If IS_OS2 Then LayerSet(L_DEF, 'user-agent', 'npm/' + NPM_VERSION + ' node/' + NODE_VERSION + ' win32 ia32 workspaces/false')
  Else LayerSet(L_DEF, 'user-agent', 'npm/' + NPM_VERSION + ' node/' + NODE_VERSION + ' linux x64 workspaces/false');
  LayerSet(L_DEF, 'npm-version', NPM_VERSION);
End;

Procedure LoadEnvConfig;
Var Names : TStrArr; K : LongInt; N, Key : AnsiString;
Begin
  Names := EnvNames;
  For K := 0 To High(Names) Do
  Begin
    N := Names[K];
    If StartsWith(LowerS(N), 'npm_config_') Then
    Begin
      Key := Copy(N, 12, Length(N));
      If (Key = '') Then Continue;
      If Not StartsWith(Key, '//') Then Key := ReplaceChar(LowerS(Key), '_', '-');
      If (Key = 'cache-lock-stale') Or (Key = 'global-prefix') Or (Key = 'local-prefix') Then Continue;
      { les variables posees par npm pour ses scripts ne reviennent pas }
      If (Key = 'node-gyp') Or (Key = 'user-agent') Or (Key = 'npm-version') Or (Key = 'node-version') Then Continue;
      LayerSet(L_ENV, Key, GetEnvVar(N));
    End;
  End;
End;

Procedure ResolveLogLevel;
Var V : AnsiString;
Begin
  V := CfgGet('loglevel');
  LogLevel := LevelNum(V);
  If CfgBool('silent') Then LogLevel := 0;
End;

Procedure LoadConfig(Const Args : TStrArr);
Var Cwd, V, P : AnsiString; K : LongInt;
Begin
  StartMs := TickMs;
  SBInit(DebugLog);
  DebugN := 0;
  HomeDir := HomePath;
  For K := 0 To 6 Do
  Begin
    SetLength(Cfg[K].Keys, 0);
    SetLength(Cfg[K].Vals, 0);
    Cfg[K].Src := '';
    Cfg[K].Loaded := False;
  End;
  ParseCli(Args);
  { node : variable NODE, sinon le node du PATH }
  NodeExe := GetEnvVar('NODE');
  If (NodeExe = '') Or Not FileExists(NodeExe) Then
  Begin
    If IS_OS2 Then
    Begin
      NodeExe := WhichProg('NODE.EXE');
      If NodeExe = '' Then NodeExe := 'C:\NODE.EXE';
    End
    Else
    Begin
      NodeExe := WhichProg('node');
      If NodeExe = '' Then NodeExe := '/usr/local/bin/node';
    End;
  End;
  LoadEnvConfig;
  { prefixe global et cache }
  GlobalPrefix := CfgGet('prefix');
  If GlobalPrefix = '' Then GlobalPrefix := DefaultGlobalPrefix;
  If IS_OS2 Then CacheDir := 'C:\NPM\CACHE' Else CacheDir := PathJoin(HomeDir, '.npm');
  V := CfgGet('cache');
  If V <> '' Then CacheDir := V;
  SetDefaults;
  LoadRc(L_BUILTIN, PathJoin(DirName(ExePath), 'npmrc'));
  V := CfgGet('globalconfig');
  LoadRc(L_GLOB, V);
  V := CfgGet('userconfig');
  If StartsWith(V, '~/') Then V := PathJoin(HomeDir, Copy(V, 3, Length(V)));
  LoadRc(L_USER, V);
  Cwd := GetCwd;
  { prefixe local : --prefix, sinon le dossier du package.json }
  P := '';
  K := LayerIdx(L_CLI, 'prefix');
  If K >= 0 Then P := PathResolve(Cwd, Cfg[L_CLI].Vals[K]);
  If (P = '') And (CfgWhere('prefix') = L_ENV) Then P := PathResolve(Cwd, CfgGet('prefix'));
  If P <> '' Then LocalPrefix := P Else LocalPrefix := FindLocalPrefix(Cwd);
  If CfgBool('global') Or (CfgGet('location') = 'global') Then
  Begin
    LocalPrefix := GlobalPrefix;
    If K >= 0 Then LocalPrefix := PathResolve(Cwd, Cfg[L_CLI].Vals[K]);
  End;
  If LocalPrefix <> HomeDir Then LoadRc(L_PROJ, PathJoin(LocalPrefix, '.npmrc'))
  Else Cfg[L_PROJ].Src := PathJoin(LocalPrefix, '.npmrc');
  { relire ce qui depend des fichiers }
  V := CfgGet('prefix');
  If (V <> '') And (CfgWhere('prefix') <> L_DEF) Then GlobalPrefix := PathResolve(Cwd, V);
  V := CfgGet('cache');
  If (V <> '') Then CacheDir := PathResolve(Cwd, V);
  If StartsWith(CacheDir, '~/') Then CacheDir := PathJoin(HomeDir, Copy(CacheDir, 3, Length(CacheDir)));
  If CfgBool('global') And (LayerIdx(L_CLI, 'prefix') < 0) Then LocalPrefix := GlobalPrefix;
  ConUtf8 := CfgBool('zero-utf8');
  ResolveLogLevel;
  V := CfgGet('color');
  UseColor := StdOutIsTTY And (V <> 'false') And Not IS_OS2 And (GetEnvVar('NO_COLOR') = '');
  If V = 'always' Then UseColor := True;
  ErrColor := StdErrIsTTY And (V <> 'false') And Not IS_OS2 And (GetEnvVar('NO_COLOR') = '');
  If V = 'always' Then ErrColor := True;
  LogFilePath := PathJoin(LogsDir, ReplaceAll(ReplaceAll(IsoDate(UnixMs), ':', '_'), '.', '_') + '-debug-0.log');
  DebugAdd('verbose', 'cli ' + NodeExe + ' ' + ExePath);
  DebugAdd('info', 'using npm@' + NPM_VERSION);
  DebugAdd('info', 'using node@' + NODE_VERSION);
  DebugAdd('info', 'using Zero Node.js ' + ZERO_VERSION);
  For K := 0 To 6 Do
    If Cfg[K].Src <> '' Then DebugAdd('silly', 'config load:file:' + Cfg[K].Src);
End;

{ jeton d'authentification pour une adresse de registre }
Function RegistryKey(Const Url : AnsiString) : AnsiString;
Var S : AnsiString; K : LongInt;
Begin
  S := Url;
  K := Pos('://', S);
  If K > 0 Then S := Copy(S, K + 1, Length(S));
  If Not EndsWith(S, '/') Then S := S + '/';
  Result := S;
End;

Function AuthFor(Const Url : AnsiString) : AnsiString;
Var Key, V, U, P : AnsiString;
Begin
  Result := '';
  Key := RegistryKey(Url);
  While (Key <> '') And (Key <> '//') Do
  Begin
    V := CfgGet(Key + ':_authToken');
    If V <> '' Then
    Begin
      Result := 'Bearer ' + V;
      Exit;
    End;
    V := CfgGet(Key + ':_auth');
    If V <> '' Then
    Begin
      Result := 'Basic ' + V;
      Exit;
    End;
    U := CfgGet(Key + ':username');
    P := CfgGet(Key + ':_password');
    If (U <> '') And (P <> '') Then
    Begin
      Result := 'Basic ' + Base64Enc(U + ':' + Base64Dec(P));
      Exit;
    End;
    { remonter d'un niveau de chemin }
    Delete(Key, Length(Key), 1);
    While (Key <> '') And (Key[Length(Key)] <> '/') Do Delete(Key, Length(Key), 1);
  End;
  V := CfgGet('_auth');
  If V <> '' Then Result := 'Basic ' + V;
End;

Function RegistryFor(Const PkgName : AnsiString) : AnsiString;
Var Sc : AnsiString;
Begin
  Result := '';
  If StartsWith(PkgName, '@') And (Pos('/', PkgName) > 0) Then
  Begin
    Sc := Copy(PkgName, 1, Pos('/', PkgName) - 1);
    Result := CfgGet(Sc + ':registry');
  End;
  If Result = '' Then Result := CfgGet('registry');
  If Not EndsWith(Result, '/') Then Result := Result + '/';
End;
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
  V := JoinStr(CfgList('noproxy'), ',');
  If V = '' Then V := GetEnvVar('NO_PROXY');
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
  If Scheme = 'https' Then Result := CfgGet('https-proxy');
  If Result = '' Then Result := CfgGet('proxy');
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
  Base := '/tmp/zeronpm-' + IStr(ProcessId) + '-' + IStr(HttpTmpN);
  HFile := Base + '.h'; BFile := Base + '.b'; DFile := Base + '.d';
  SetLength(A, 0);
  AddStr(A, 'curl'); AddStr(A, '-s'); AddStr(A, '--http1.1'); AddStr(A, '-X'); AddStr(A, Method);
  AddStr(A, '-D'); AddStr(A, HFile); AddStr(A, '-o'); AddStr(A, BFile);
  AddStr(A, '--connect-timeout'); AddStr(A, '30');
  If Not CfgBool('strict-ssl') Then AddStr(A, '-k');
  SplitUrlParts(Url, Sc, Hs, Pa, Pt);
  If (CfgWhere('https-proxy') <> L_ENV) And (CfgWhere('proxy') <> L_ENV) Then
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
    If ConnTls Then N := TlsSend(1, LongInt(Pointer(S)) + Ofs - 1, L)
    Else N := TcpSend(ConnSock, LongInt(Pointer(S)) + Ofs - 1, L, 0);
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
    If GetEnvVar('ZERO_NPM_HTTPDBG') <> '' Then
    Begin
      L := '';
      FileRead(GetEnvVar('ZERO_NPM_HTTPDBG'), L);
      FileWrite(GetEnvVar('ZERO_NPM_HTTPDBG'), L + '=== ' + Method + ' ' + Url + #10 + Req + '--- te=' + Te + ' len=' + IStr(Length(Result.Body)) + ' hex=' + HexStr(Copy(Result.Body, 1, 48)) + #10 + 'rpend=' + IStr(Length(RPend)) + #10);
    End;
    If Close Then ConnDrop;
    Exit;
  End;
End;
{$ENDIF}

{ requete avec redirections et decompression gzip }
Function HttpDo(Const Method, Url0 : AnsiString; Const Hdrs : TStrArr; Const Body : AnsiString) : THttpResp;
Var Url, Loc, Enc, D : AnsiString; Redir, Retry : LongInt; Ok : Boolean; H2 : TStrArr; K : LongInt; T0 : Int64;
Begin
  Url := Url0;
  SetLength(H2, 0);
  For K := 0 To High(Hdrs) Do AddStr(H2, Hdrs[K]);
  AddStr(H2, 'Accept-Encoding: gzip');
  AddStr(H2, 'User-Agent: ' + CfgGet('user-agent'));
  Redir := 0;
  Retry := 0;
  Repeat
    T0 := TickMs;
    Inc(HttpReqCount);
    Result := HttpOnce(Method, Url, H2, Body);
    If (Result.ErrCode <> '') And (Retry < CfgInt('fetch-retries', 2)) Then
    Begin
      Inc(Retry);
      LogWarn('retry will retry, error on last attempt: ' + Result.Err);
      SleepMs(1000 * Retry);
      Continue;
    End;
    If Result.ErrCode = '' Then
      LogHttp('fetch ' + Method + ' ' + IStr(Result.Status) + ' ' + Url + ' ' + IStr(TickMs - T0) + 'ms');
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
  Enc := LowerS(HdrGet(Result, 'content-encoding'));
  If (Enc = 'gzip') Or (Enc = 'x-gzip') Then
  Begin
    D := GunzipStr(Result.Body, Ok);
    If GetEnvVar('ZERO_NPM_HTTPDBG') <> '' Then
    Begin
      Loc := '';
      FileRead(GetEnvVar('ZERO_NPM_HTTPDBG'), Loc);
      If Ok Then Loc := Loc + 'gunzip ok ' Else Loc := Loc + 'gunzip ECHEC ';
      FileWrite(GetEnvVar('ZERO_NPM_HTTPDBG'), Loc + IStr(Length(D)) + ' ' + Copy(D, 1, 40) + #10);
    End;
    If Ok Then Result.Body := D;
  End;
End;
{ ==================================================================== }
{ Partie 11 - Registre : documents des paquets, cache, choix de la      }
{             version (npm-pick-manifest), archives .tgz                }
{ ==================================================================== }

Type
  TPackCache = Record
    Key : AnsiString;
    Doc : PJ;
  End;

Var
  PackCache : Array Of TPackCache;
  RegErrCode, RegErrMsg, RegErrDetail : AnsiString;   { derniere erreur du registre }
  RegErrStatus : LongInt;
  FetchCount : LongInt;

Function ZCacheDir : AnsiString;
Begin
  Result := PathJoin(CacheDir, '_zcache');
End;

{ nom d'une entree du cache : sous OS2-Zero, 8 chiffres hexadecimaux
  (8.3), pour qu'une unite FAT sans noms longs garde les fichiers .b, .h
  et .u distincts ; sous Linux, le condense SHA-1 complet }
Function CacheName(Const Hex : AnsiString) : AnsiString;
Begin
{$IFDEF OS2PC}
  Result := Copy(Hex, 1, 8);
{$ELSE}
  Result := Hex;
{$ENDIF}
End;

Function RegHeaders(Const Url, Accept : AnsiString) : TStrArr;
Var A : AnsiString;
Begin
  SetLength(Result, 0);
  If Accept <> '' Then AddStr(Result, 'Accept: ' + Accept);
  AddStr(Result, 'npm-command: ' + NpmCmdName);
  A := AuthFor(Url);
  If A <> '' Then AddStr(Result, 'Authorization: ' + A);
  If CfgGet('otp') <> '' Then AddStr(Result, 'npm-otp: ' + CfgGet('otp'));
End;

{ erreur HTTP au format de npm-registry-fetch }
Procedure SetHttpErr(Const Method, Url : AnsiString; Const R : THttpResp; Const Spec : AnsiString);
Var J : PJ; Msg : AnsiString;
Begin
  RegErrStatus := R.Status;
  If R.ErrCode <> '' Then
  Begin
    RegErrCode := R.ErrCode;
    RegErrMsg := R.Err;
    RegErrDetail := 'request to ' + Url + ' failed, reason: ' + R.Err;
    Exit;
  End;
  RegErrCode := 'E' + IStr(R.Status);
  Msg := '';
  J := JParse(R.Body);
  If J <> Nil Then
  Begin
    Msg := JS(J, 'error');
    If Msg = '' Then Msg := JS(J, 'message');
    JFree(J);
  End;
  If (Msg = '') And (Length(R.Body) < 200) Then Msg := TrimS(R.Body);
  Case R.Status Of
    400 : RegErrMsg := '400 Bad Request';
    401 : RegErrMsg := '401 Unauthorized';
    403 : RegErrMsg := '403 Forbidden';
    404 : RegErrMsg := '404 Not Found';
    409 : RegErrMsg := '409 Conflict';
    422 : RegErrMsg := '422 Unprocessable Entity';
    429 : RegErrMsg := '429 Too Many Requests';
    500 : RegErrMsg := '500 Internal Server Error';
    502 : RegErrMsg := '502 Bad Gateway';
    503 : RegErrMsg := '503 Service Unavailable';
  Else RegErrMsg := IStr(R.Status) + ' ' + 'HTTP Error';
  End;
  RegErrMsg := RegErrMsg + ' - ' + Method + ' ' + Url;
  If Msg <> '' Then RegErrMsg := RegErrMsg + ' - ' + Msg;
  RegErrDetail := Spec;
End;

{ affiche l'erreur du registre comme npm (E404 : paragraphe d'aide) }
Procedure ReportRegErr(Const Spec : AnsiString);
Begin
  LogError('code ' + RegErrCode);
  If RegErrCode = 'E404' Then
  Begin
    LogError(RegErrMsg);
    LogError('404');
    LogError('404  ''' + Spec + ''' is not in this registry.');
    LogError('404');
    LogError('404 Note that you can also install from a');
    LogError('404 tarball, folder, http url, or git url.');
    If StartsWith(RegErrMsg, '404 ') Then
      SetJsonErr(Copy(RegErrMsg, 5, Length(RegErrMsg)), '''' + Spec + ''' is not in this registry.' + #10#10 +
        'Note that you can also install from a' + #10 + 'tarball, folder, http url, or git url.')
    Else SetJsonErr(RegErrMsg, '''' + Spec + ''' is not in this registry.' + #10#10 +
        'Note that you can also install from a' + #10 + 'tarball, folder, http url, or git url.');
  End
  Else If RegErrCode = 'ETARGET' Then
  Begin
    LogError('notarget ' + RegErrMsg);
    LogError('notarget In most cases you or one of your dependencies are requesting');
    LogError('notarget a package version that doesn''t exist.');
    SetJsonErr(RegErrMsg, 'In most cases you or one of your dependencies are requesting' + #10 +
      'a package version that doesn''t exist.');
  End
  Else If (RegErrCode = 'E401') Or (RegErrCode = 'E403') Then
  Begin
    LogError(RegErrMsg);
    If RegErrCode = 'E401' Then LogError('To correct this please try logging in again with:' + #10 + '    npm login');
  End
  Else If (RegErrCode = 'ENOTFOUND') Or (RegErrCode = 'ECONNREFUSED') Or (RegErrCode = 'ECONNRESET') Or
    (RegErrCode = 'ETIMEDOUT') Then
  Begin
    LogError('errno ' + RegErrCode);
    LogError('network ' + RegErrDetail);
    LogError('network This is a problem related to network connectivity.');
    LogError('network In most cases you are behind a proxy or have bad network settings.');
    LogError('network');
    LogError('network If you are behind a proxy, please make sure that the');
    LogError('network ''proxy'' config is set properly.  See: ''npm help config''');
  End
  Else LogError(RegErrMsg);
  LogFinalLine;
  ExitCodeV := 1;
End;

{ GET avec cache disque (ETag / Last-Modified) ; Accept : document abrege
  ou complet }
Function CachedGet(Const Url, Accept : AnsiString; Var Body : AnsiString; Var R : THttpResp) : Boolean;
Var F, Meta, Et, Lm, Cached : AnsiString; H : TStrArr; Lines : TStrArr; Have, Offline : Boolean;
Begin
  Result := False;
  F := PathJoin(PathJoin(ZCacheDir, 'index'), CacheName(HexStr(Sha1Of(Accept + ' ' + Url))));
  Have := FileRead(F + '.b', Cached);
  Et := ''; Lm := '';
  If Have And FileRead(F + '.h', Meta) Then
  Begin
    Lines := SplitStr(Meta, #10);
    If Length(Lines) > 0 Then Et := Lines[0];
    If Length(Lines) > 1 Then Lm := Lines[1];
  End;
  Offline := CfgBool('offline');
  If Have And (Offline Or CfgBool('prefer-offline')) Then
  Begin
    Body := Cached;
    R.Status := 200;
    Result := True;
    Exit;
  End;
  If Offline Then
  Begin
    R.Status := 0;
    R.ErrCode := 'ENOTCACHED';
    R.Err := 'request to ' + Url + ' failed: cache mode is ''only-if-cached'' but no cached response is available.';
    Exit;
  End;
  H := RegHeaders(Url, Accept);
  If Have And Not CfgBool('prefer-online') Then
  Begin
    If Et <> '' Then AddStr(H, 'If-None-Match: ' + Et);
    If Lm <> '' Then AddStr(H, 'If-Modified-Since: ' + Lm);
  End;
  R := HttpDo('GET', Url, H, '');
  If (R.Status = 304) And Have Then
  Begin
    Body := Cached;
    R.Status := 200;
    Result := True;
    Exit;
  End;
  If R.ErrCode <> '' Then
  Begin
    If Have Then
    Begin
      Body := Cached;
      R.Status := 200;
      Result := True;
    End;
    Exit;
  End;
  If (R.Status >= 200) And (R.Status < 300) Then
  Begin
    Body := R.Body;
    MakeDirs(DirName(F));
    FileWrite(F + '.b', Body);
    FileWrite(F + '.h', HdrGet(R, 'etag') + #10 + HdrGet(R, 'last-modified') + #10 + Url + #10);
    Result := True;
  End;
End;

{ document d'un paquet (abrege si Full = False) ; Nil si erreur (Reg*) }
Function FetchPackument(Const Name : AnsiString; Full : Boolean) : PJ;
Var Url, Key, Body, Acc : AnsiString; K : LongInt; R : THttpResp;
Begin
  Result := Nil;
  Url := RegistryFor(Name) + EscapePkgName(Name);
  If Full Then Key := 'F' + Url Else Key := 'C' + Url;
  For K := 0 To High(PackCache) Do
    If PackCache[K].Key = Key Then
    Begin
      Result := PackCache[K].Doc;
      Exit;
    End;
  { un document complet sert aussi d'abrege }
  If Not Full Then
    For K := 0 To High(PackCache) Do
      If PackCache[K].Key = 'F' + Url Then
      Begin
        Result := PackCache[K].Doc;
        Exit;
      End;
  If Full Then Acc := 'application/json'
  Else Acc := 'application/vnd.npm.install-v1+json; q=1.0, application/json; q=0.8, */*';
  R.ErrCode := ''; R.Err := ''; R.Status := 0;
  Inc(FetchCount);
  If Not CachedGet(Url, Acc, Body, R) Then
  Begin
    SetHttpErr('GET', Url, R, Name);
    Exit;
  End;
  JFilterVersions := Not Full;
  Result := JParse(Body);
  JFilterVersions := False;
  If (Result <> Nil) And Full And JIsObj(Result) Then JSet(Result, '_contentLength', JNumV(IStr(Length(Body))));
  Body := '';
  If Result = Nil Then
  Begin
    RegErrCode := 'EJSONPARSE';
    RegErrMsg := 'Invalid JSON from ' + Url + ': ' + JErr;
    Exit;
  End;
  K := Length(PackCache);
  SetLength(PackCache, K + 1);
  PackCache[K].Key := Key;
  PackCache[K].Doc := Result;
End;

{ ---- choix d'une version (npm-pick-manifest) ---- }

Function EnginesOk(V : PJ) : Boolean;
Var E : PJ; N : AnsiString;
Begin
  Result := True;
  E := JGet(V, 'engines');
  If Not JIsObj(E) Then Exit;
  N := JS(E, 'node');
  If (N <> '') And Not Satisfies(Copy(NODE_VERSION, 2, 50), N) Then Result := False;
  N := JS(E, 'npm');
  If (N <> '') And Not Satisfies(NPM_VERSION, N) Then Result := False;
End;

Function IsDeprecated(V : PJ) : Boolean;
Var D : PJ;
Begin
  D := JGet(V, 'deprecated');
  Result := (D <> Nil) And JTruthy(D);
End;

{ rend l'objet version (dans le document) ou Nil ; RegErr* = ETARGET }
Function PickManifest(Doc : PJ; Const Wanted, Typ : AnsiString; Const Name : AnsiString) : PJ;
Var Vers, Tags, V, Best : PJ; K, BestScore, Sc : LongInt; Tag, W, Lt, Before : AnsiString;
    BestV : AnsiString; Times : PJ; Tm : Int64; Bm : Int64;
Begin
  Result := Nil;
  Vers := JGet(Doc, 'versions');
  Tags := JGet(Doc, 'dist-tags');
  W := Wanted;
  If W = '' Then W := '*';
  Before := CfgGet('before');
  Bm := 0;
  If Before <> '' Then Bm := ParseIsoDate(Before);
  Times := JGet(Doc, 'time');
  If Vers = Nil Then
  Begin
    RegErrCode := 'ENOVERSIONS';
    RegErrMsg := 'No versions available for ' + Name;
    Exit;
  End;
  If Typ = 'tag' Then
  Begin
    Tag := JS(Tags, W);
    If Tag = '' Then
    Begin
      RegErrCode := 'ETARGET';
      RegErrMsg := 'No matching version found for ' + Name + '@' + W + '.';
      Exit;
    End;
    Result := JGet(Vers, Tag);
    If Result = Nil Then
    Begin
      RegErrCode := 'ETARGET';
      RegErrMsg := 'No matching version found for ' + Name + '@' + W + '.';
    End;
    Exit;
  End;
  If Typ = 'version' Then
  Begin
    Result := JGet(Vers, SvClean(W));
    If Result <> Nil Then Exit;
  End;
  { la version "latest" si elle convient }
  Lt := JS(Tags, CfgGet('tag'));
  If (Lt <> '') And (Bm = 0) Then
  Begin
    V := JGet(Vers, Lt);
    If (V <> Nil) And Satisfies(Lt, W) And Not IsDeprecated(V) And EnginesOk(V) Then
    Begin
      Result := V;
      Exit;
    End;
  End;
  Best := Nil;
  BestScore := -1;
  BestV := '';
  For K := 0 To Vers^.N - 1 Do
  Begin
    If Not Satisfies(Vers^.Keys[K], W) Then
    Begin
      { "*" accepte une preversion si c'est la seule (comme semver avec includePrerelease) }
      Continue;
    End;
    V := Vers^.Vals[K];
    If (Bm <> 0) And (Times <> Nil) Then
    Begin
      Tm := ParseIsoDate(JS(Times, Vers^.Keys[K]));
      If (Tm = 0) Or (Tm > Bm) Then Continue;
    End;
    Sc := 0;
    If EnginesOk(V) And Not IsDeprecated(V) Then Sc := Sc + 4;
    If EnginesOk(V) Then Sc := Sc + 2;
    If Not IsDeprecated(V) Then Sc := Sc + 1;
    If (Sc > BestScore) Or ((Sc = BestScore) And (SvCmpStr(Vers^.Keys[K], BestV) > 0)) Then
    Begin
      Best := V;
      BestScore := Sc;
      BestV := Vers^.Keys[K];
    End;
  End;
  If Best = Nil Then
  Begin
    RegErrCode := 'ETARGET';
    RegErrMsg := 'No matching version found for ' + Name + '@' + W + '.';
  End;
  Result := Best;
End;

{ version choisie pour nom@spec (texte vide si erreur) }
Function ResolveRegistry(Const Name, Spec : AnsiString; Var Man : PJ) : Boolean;
Var Doc : PJ; Sp : TSpec;
Begin
  Result := False;
  Man := Nil;
  Sp := DepSpec(Name, Spec, LocalPrefix);
  Doc := FetchPackument(Name, False);
  If Doc = Nil Then Exit;
  Man := PickManifest(Doc, Sp.FetchSpec, Sp.Typ, Name);
  Result := Man <> Nil;
End;

{ ---- archives ---- }

Function TarballCachePath(Const Integ, Url : AnsiString) : AnsiString;
Begin
  If Integ <> '' Then Result := PathJoin(PathJoin(ZCacheDir, 'content'), CacheName(HexStr(Sha1Of(Integ))))
  Else Result := PathJoin(PathJoin(ZCacheDir, 'content'), CacheName(HexStr(Sha1Of(Url))));
End;

{ telecharge (ou prend dans le cache) l'archive ; controle l'integrite }
Function FetchTarball(Const Url, Integ, ShaSum : AnsiString; Var Data : AnsiString) : Boolean;
Var F : AnsiString; R : THttpResp;
Begin
  Result := False;
  F := TarballCachePath(Integ, Url);
  If FileRead(F, Data) Then
  Begin
    If CheckIntegrity(Data, Integ, ShaSum) Then
    Begin
      Result := True;
      Exit;
    End;
  End;
  If CfgBool('offline') Then
  Begin
    RegErrCode := 'ENOTCACHED';
    RegErrMsg := 'request to ' + Url + ' failed: cache mode is ''only-if-cached'' but no cached response is available.';
    Exit;
  End;
  R := HttpDo('GET', Url, RegHeaders(Url, '*/*'), '');
  If (R.ErrCode <> '') Or (R.Status <> 200) Then
  Begin
    SetHttpErr('GET', Url, R, Url);
    Exit;
  End;
  Data := R.Body;
  If ((Integ <> '') Or (ShaSum <> '')) And Not CheckIntegrity(Data, Integ, ShaSum) Then
  Begin
    RegErrCode := 'EINTEGRITY';
    RegErrMsg := 'sha512-' + Copy(SriSha512(Data), 8, 200) + ' integrity checksum failed when using sha512: wanted ' + Integ +
      ' but got ' + SriSha512(Data) + '. (' + IStr(Length(Data)) + ' bytes)';
    Exit;
  End;
  MakeDirs(DirName(F));
  FileWrite(F, Data);
  { adresse de l'archive (npm cache ls) }
  FileWrite(F + '.u', Url);
  Result := True;
End;
{ ==================================================================== }
{ Partie 12 - Arbre des dependances (comme @npmcli/arborist) :          }
{   noeuds, aretes, resolution a la Node.js, chargement de node_modules }
{   et du verrou, arbre ideal (placement, dedoublonnage), indicateurs   }
{   dev/optional/peer, ecriture de package-lock.json                    }
{ ==================================================================== }

Const
  ET_PROD = 1; ET_DEV = 2; ET_OPT = 3; ET_PEER = 4; ET_PEEROPT = 5; ET_WS = 6;
  CP_CONFLICT = 0; CP_OK = 1; CP_KEEP = 2; CP_REPLACE = 3;

Type
  PNode = ^TNode;
  TNodeArr = Array Of PNode;
  TNode = Record
    Name : AnsiString;            { nom dans node_modules (nom d'alias) }
    Loc : AnsiString;             { emplacement relatif a la racine ('' : racine) }
    Version, Resolved, Integrity : AnsiString;
    Pkg : PJ;                     { manifeste / package.json }
    LockPkg : PJ;                 { paquet vu par le verrou cache (ls --long) }
    Parent : PNode;               { dossier node_modules qui le contient }
    FsParent : PNode;             { pour une cible de lien dans le projet }
    Children : TNodeArr;
    Dev, Optional, DevOptional, Peer, Extraneous : Boolean;
    IsLink : Boolean;
    Target : PNode;               { cible d'un lien }
    LinkPath : AnsiString;        { chemin absolu de la cible }
    InBundle, InShrinkwrap, HasShrinkwrap, HasInstallScript : Boolean;
    IsRoot, IsWorkspace, Gone, Fresh, Failed : Boolean;
    TarData : AnsiString;         { archive deja telechargee (fichier, git) }
    Source : AnsiString;          { 'registry' 'file' 'dir' 'remote' 'git' }
    Seen : Boolean;
    Mark : LongInt;
  End;

  TEdge = Record
    Name, Spec : AnsiString;
    Typ : LongInt;
  End;
  TEdgeArr = Array Of TEdge;

Var
  AllNodes : TNodeArr;
  RootNode : PNode;
  PlatformOs, PlatformCpu : AnsiString;
  LegacyPeers, ForceOpt, StrictPeers, GlobalMode : Boolean;
  OmitDev, OmitOptional, OmitPeer : Boolean;
  ExplicitNames : TStrArr;        { paquets demandes sur la ligne de commande }
  UpdateNames : TStrArr;
  UpdateAll : Boolean;
  TreeErr : AnsiString;
  TreeErrCode : AnsiString;
  NodeQueue : TNodeArr;
  WarnedDeprecated : TStrArr;
  InstallStrategy : AnsiString;

Function NewNode(Const Name : AnsiString; Parent : PNode) : PNode;
Var K : LongInt;
Begin
  New(Result);
  Result^.Name := Name;
  Result^.Loc := '';
  Result^.Version := ''; Result^.Resolved := ''; Result^.Integrity := '';
  Result^.Pkg := Nil;
  Result^.LockPkg := Nil;
  Result^.Parent := Parent;
  Result^.FsParent := Nil;
  SetLength(Result^.Children, 0);
  Result^.Dev := False; Result^.Optional := False; Result^.DevOptional := False;
  Result^.Peer := False; Result^.Extraneous := False;
  Result^.IsLink := False; Result^.Target := Nil; Result^.LinkPath := '';
  Result^.InBundle := False; Result^.InShrinkwrap := False; Result^.HasShrinkwrap := False;
  Result^.HasInstallScript := False;
  Result^.IsRoot := False; Result^.IsWorkspace := False; Result^.Gone := False;
  Result^.Fresh := False; Result^.Failed := False;
  Result^.TarData := ''; Result^.Source := 'registry';
  Result^.Seen := False; Result^.Mark := 0;
  If Parent <> Nil Then
  Begin
    If Parent^.Loc = '' Then Result^.Loc := 'node_modules/' + Name
    Else Result^.Loc := Parent^.Loc + '/node_modules/' + Name;
    K := Length(Parent^.Children);
    SetLength(Parent^.Children, K + 1);
    Parent^.Children[K] := Result;
  End;
  K := Length(AllNodes);
  SetLength(AllNodes, K + 1);
  AllNodes[K] := Result;
End;

Function FindChild(P : PNode; Const Name : AnsiString) : PNode;
Var K : LongInt;
Begin
  Result := Nil;
  If P = Nil Then Exit;
  For K := 0 To High(P^.Children) Do
    If (P^.Children[K]^.Name = Name) And Not P^.Children[K]^.Gone Then
    Begin
      Result := P^.Children[K];
      Exit;
    End;
End;

Procedure MarkGone(N : PNode);
Var K : LongInt;
Begin
  N^.Gone := True;
  For K := 0 To High(N^.Children) Do MarkGone(N^.Children[K]);
End;

Procedure DetachNode(N : PNode);
Var P : PNode; K, J : LongInt;
Begin
  P := N^.Parent;
  If P <> Nil Then
  Begin
    J := 0;
    For K := 0 To High(P^.Children) Do
      If P^.Children[K] <> N Then
      Begin
        P^.Children[J] := P^.Children[K];
        Inc(J);
      End;
    SetLength(P^.Children, J);
  End;
  MarkGone(N);
End;

Function NodeDepth(N : PNode) : LongInt;
Begin
  Result := 0;
  While (N <> Nil) And (N^.Parent <> Nil) Do
  Begin
    Inc(Result);
    N := N^.Parent;
  End;
End;

{ parent de resolution : dossier node_modules englobant, ou le dossier
  du projet pour une cible de lien }
Function ResParent(N : PNode) : PNode;
Begin
  If N^.Parent <> Nil Then Result := N^.Parent Else Result := N^.FsParent;
End;

Function ResolveDep(From : PNode; Const Name : AnsiString) : PNode;
Var N, C : PNode;
Begin
  Result := Nil;
  N := From;
  If (N <> Nil) And N^.IsLink And (N^.Target <> Nil) Then N := N^.Target;
  While N <> Nil Do
  Begin
    C := FindChild(N, Name);
    If C <> Nil Then
    Begin
      Result := C;
      Exit;
    End;
    N := ResParent(N);
  End;
End;

Function IsDescendantOf(N, Anc : PNode) : Boolean;
Begin
  Result := False;
  While N <> Nil Do
  Begin
    If N = Anc Then
    Begin
      Result := True;
      Exit;
    End;
    N := ResParent(N);
  End;
End;

Function PkgName(N : PNode) : AnsiString;
Begin
  Result := JS(N^.Pkg, 'name');
  If Result = '' Then Result := N^.Name;
End;

{ ---- aretes ---- }

Procedure AddEdge(Var E : TEdgeArr; Const Name, Spec : AnsiString; Typ : LongInt);
Var K : LongInt;
Begin
  For K := 0 To High(E) Do
    If E[K].Name = Name Then
    Begin
      If E[K].Typ = ET_WS Then Exit;
      E[K].Spec := Spec;
      E[K].Typ := Typ;
      Exit;
    End;
  K := Length(E);
  SetLength(E, K + 1);
  E[K].Name := Name;
  E[K].Spec := Spec;
  E[K].Typ := Typ;
End;

Procedure AddDepObj(Var E : TEdgeArr; O : PJ; Typ : LongInt);
Var K : LongInt;
Begin
  If Not JIsObj(O) Then Exit;
  For K := 0 To O^.N - 1 Do AddEdge(E, O^.Keys[K], JText(O^.Vals[K]), Typ);
End;

Function NodeEdges(N : PNode) : TEdgeArr;
Var P, Pd, Pm, Po : PJ; K : LongInt; Nm : AnsiString;
Begin
  SetLength(Result, 0);
  If N^.IsLink Then Exit;
  P := N^.Pkg;
  If P = Nil Then Exit;
  Pd := JGet(P, 'peerDependencies');
  If JIsObj(Pd) And Not LegacyPeers Then
  Begin
    Pm := JGet(P, 'peerDependenciesMeta');
    For K := 0 To Pd^.N - 1 Do
    Begin
      Nm := Pd^.Keys[K];
      Po := JGet(Pm, Nm);
      If JBool(Po, 'optional') Then AddEdge(Result, Nm, JText(Pd^.Vals[K]), ET_PEEROPT)
      Else AddEdge(Result, Nm, JText(Pd^.Vals[K]), ET_PEER);
    End;
  End;
  AddDepObj(Result, JGet(P, 'dependencies'), ET_PROD);
  AddDepObj(Result, JGet(P, 'optionalDependencies'), ET_OPT);
  If N^.IsRoot And Not GlobalMode Then AddDepObj(Result, JGet(P, 'devDependencies'), ET_DEV);
  { le paquet d'un espace de travail (dossier) lie dans la racine : ses
    devDependencies comptent aussi }
  If N^.IsWorkspace Then AddDepObj(Result, JGet(P, 'devDependencies'), ET_DEV);
End;

Function EdgeIsDev(T : LongInt) : Boolean;
Begin
  Result := T = ET_DEV;
End;

Function EdgeIsOpt(T : LongInt) : Boolean;
Begin
  Result := (T = ET_OPT) Or (T = ET_PEEROPT);
End;

Function EdgeIsPeer(T : LongInt) : Boolean;
Begin
  Result := (T = ET_PEER) Or (T = ET_PEEROPT);
End;

Function EdgeTypeName(T : LongInt) : AnsiString;
Begin
  Case T Of
    ET_PROD : Result := 'prod';
    ET_DEV : Result := 'dev';
    ET_OPT : Result := 'optional';
    ET_PEER : Result := 'peer';
    ET_PEEROPT : Result := 'peerOptional';
    ET_WS : Result := 'workspace';
  Else Result := 'prod';
  End;
End;

{ ---- surcharges (overrides) du package.json racine ---- }

Function OverrideSpec(From : PNode; Const Name, Spec : AnsiString) : AnsiString;
Var Ov, V, Sub, A : PJ; K : LongInt; Key, KName, KRange, R : AnsiString; N : PNode;
Begin
  Result := Spec;
  If (RootNode = Nil) Or (RootNode^.Pkg = Nil) Then Exit;
  Ov := JGet(RootNode^.Pkg, 'overrides');
  If Not JIsObj(Ov) Then Exit;
  { surcharge imbriquee : "parent": { "nom": spec } }
  N := From;
  While (N <> Nil) And Not N^.IsRoot Do
  Begin
    Sub := JGet(Ov, PkgName(N));
    If JIsObj(Sub) Then
    Begin
      V := JGet(Sub, Name);
      If V <> Nil Then
      Begin
        If V^.K = JSTR Then R := V^.S
        Else R := JS(V, '.');
        If R <> '' Then
        Begin
          Result := R;
          Break;
        End;
      End;
    End;
    N := ResParent(N);
  End;
  If Result <> Spec Then
  Begin
    If StartsWith(Result, '$') Then
    Begin
      A := JGet(RootNode^.Pkg, 'dependencies');
      R := JS(A, Copy(Result, 2, Length(Result)));
      If R = '' Then R := JS(JGet(RootNode^.Pkg, 'devDependencies'), Copy(Result, 2, Length(Result)));
      If R <> '' Then Result := R;
    End;
    Exit;
  End;
  For K := 0 To Ov^.N - 1 Do
  Begin
    Key := Ov^.Keys[K];
    KName := Key;
    KRange := '';
    If Pos('@', Copy(Key, 2, Length(Key))) > 0 Then
    Begin
      KName := Copy(Key, 1, Pos('@', Copy(Key, 2, Length(Key))));
      KRange := Copy(Key, Length(KName) + 2, Length(Key));
    End;
    If KName <> Name Then Continue;
    V := Ov^.Vals[K];
    If V^.K = JSTR Then R := V^.S
    Else R := JS(V, '.');
    If R = '' Then Continue;
    If (KRange <> '') And Not (ValidRange(Spec) And (Satisfies(MinVersionOf(Spec), KRange))) Then Continue;
    If StartsWith(R, '$') Then
    Begin
      A := JGet(RootNode^.Pkg, 'dependencies');
      R := JS(A, Copy(R, 2, Length(R)));
    End;
    If R <> '' Then Result := R;
    Exit;
  End;
End;

{ ---- validite d'une arete (dep-valid) ---- }

Function NodeSatisfies(N : PNode; Const Name, Spec0 : AnsiString) : Boolean;
Var Sp : TSpec; V, Spec : AnsiString;
Begin
  Result := False;
  If N = Nil Then Exit;
  Spec := Spec0;
  If N^.IsLink And (N^.Target <> Nil) Then V := JS(N^.Target^.Pkg, 'version') Else V := N^.Version;
  If StartsWith(Spec, 'workspace:') Then
  Begin
    Result := True;
    Exit;
  End;
  Sp := DepSpec(Name, Spec, LocalPrefix);
  If Sp.Typ = 'alias' Then
  Begin
    If (N^.Pkg <> Nil) And (JS(N^.Pkg, 'name') <> '') And (JS(N^.Pkg, 'name') <> Sp.SubName) Then Exit;
    If Sp.SubTyp = 'tag' Then Result := True
    Else Result := Satisfies(V, Sp.SubFetch) Or (Sp.SubFetch = '*');
    Exit;
  End;
  If (Sp.Typ = 'range') Or (Sp.Typ = 'version') Then
  Begin
    If N^.IsLink And (N^.Target <> Nil) And (Sp.FetchSpec = '*') Then
    Begin
      Result := True;
      Exit;
    End;
    If Sp.FetchSpec = '*' Then Result := V <> ''
    Else Result := Satisfies(V, Sp.FetchSpec);
    If Not Result And (N^.Source = 'git') Then Result := True;
    Exit;
  End;
  If Sp.Typ = 'tag' Then
  Begin
    Result := True;
    Exit;
  End;
  If Sp.Typ = 'directory' Then
  Begin
    Result := N^.IsLink And (NormPath(N^.LinkPath) = NormPath(Sp.FetchSpec));
    If Not Result And (N^.Resolved <> '') Then
      Result := NormPath(PathResolve(LocalPrefix, Copy(N^.Resolved, 6, Length(N^.Resolved)))) = NormPath(Sp.FetchSpec);
    Exit;
  End;
  If Sp.Typ = 'file' Then
  Begin
    Result := (N^.Resolved <> '') And (NormPath(PathResolve(LocalPrefix, Copy(N^.Resolved, 6, Length(N^.Resolved)))) = NormPath(Sp.FetchSpec));
    Exit;
  End;
  If Sp.Typ = 'remote' Then
  Begin
    Result := N^.Resolved = Sp.FetchSpec;
    Exit;
  End;
  If Sp.Typ = 'git' Then
  Begin
    Result := (N^.Resolved <> '') And ((Pos(LowerS(Sp.GitUser + '/' + Sp.GitRepo), LowerS(N^.Resolved)) > 0) Or
      (Pos(LowerS(Sp.GitUrl), LowerS(N^.Resolved)) > 0));
    If Result And (Sp.GitRange <> '') Then Result := Satisfies(V, Sp.GitRange);
    Exit;
  End;
  Result := True;
End;

Function EdgeValid(From : PNode; Const E : TEdge) : Boolean;
Var T : PNode;
Begin
  T := ResolveDep(From, E.Name);
  If T = Nil Then
  Begin
    Result := EdgeIsOpt(E.Typ);
    Exit;
  End;
  Result := NodeSatisfies(T, E.Name, OverrideSpec(From, E.Name, E.Spec));
End;

{ ---- plateforme ---- }

Function ListAllows(L : PJ; Const V : AnsiString) : Boolean;
Var K : LongInt; S : AnsiString; HavePos, Pos_ : Boolean;
Begin
  Result := True;
  If (L = Nil) Then Exit;
  If L^.K = JSTR Then
  Begin
    S := L^.S;
    If StartsWith(S, '!') Then Result := Copy(S, 2, 100) <> V Else Result := S = V;
    Exit;
  End;
  If L^.K <> JARR Then Exit;
  If L^.N = 0 Then Exit;
  HavePos := False; Pos_ := False;
  For K := 0 To L^.N - 1 Do
  Begin
    S := JText(L^.Vals[K]);
    If StartsWith(S, '!') Then
    Begin
      If Copy(S, 2, 100) = V Then
      Begin
        Result := False;
        Exit;
      End;
    End
    Else
    Begin
      HavePos := True;
      If (S = V) Or (S = 'any') Then Pos_ := True;
    End;
  End;
  If HavePos Then Result := Pos_;
End;

Function PlatformOk(P : PJ) : Boolean;
Begin
  Result := ListAllows(JGet(P, 'os'), PlatformOs) And ListAllows(JGet(P, 'cpu'), PlatformCpu);
End;

Procedure WarnEngine(P : PJ);
Var E : PJ; N, Np, Req : AnsiString;
Begin
  E := JGet(P, 'engines');
  If Not JIsObj(E) Then Exit;
  If EnginesOk(P) Then Exit;
  N := JS(E, 'node'); Np := JS(E, 'npm');
  Req := '';
  If N <> '' Then Req := 'node: ''' + N + '''';
  If Np <> '' Then
  Begin
    If Req <> '' Then Req := Req + ', ';
    Req := Req + 'npm: ''' + Np + '''';
  End;
  If CfgBool('engine-strict') Then
  Begin
    TreeErrCode := 'EBADENGINE';
    TreeErr := 'notsup Unsupported engine for ' + JS(P, 'name') + '@' + JS(P, 'version') + ': wanted: {' + Req + '} (current: {"node":"' +
      NODE_VERSION + '","npm":"' + NPM_VERSION + '"})';
    Exit;
  End;
  LogWarn('EBADENGINE Unsupported engine {' + #10 +
    'EBADENGINE   package: ''' + JS(P, 'name') + '@' + JS(P, 'version') + ''',' + #10 +
    'EBADENGINE   required: { ' + Req + ' },' + #10 +
    'EBADENGINE   current: { node: ''' + NODE_VERSION + ''', npm: ''' + NPM_VERSION + ''' }' + #10 +
    'EBADENGINE }');
End;

{ ---- chargement de l'arbre reel (node_modules) ---- }

Procedure LoadModulesDir(Parent : PNode; Const Dir : AnsiString);
Var Names : TStrArr; Kinds : TIntArr; K, J : LongInt; Sub : TStrArr; SubK : TIntArr;
    Path, Nm, Ind, Nl : AnsiString;

  Procedure AddOne(Const Name, Full : AnsiString; Kind : LongInt);
  Var C : PNode; Tg : AnsiString;
  Begin
    C := NewNode(Name, Parent);
    If Kind = 3 Then
    Begin
      C^.IsLink := True;
      Tg := ReadLinkTarget(Full);
      If (Tg <> '') And Not IsAbsPath(Tg) Then Tg := PathResolve(DirName(Full), Tg);
      C^.LinkPath := Tg;
      C^.Pkg := JReadFile(PathJoin(Full, 'package.json'), Ind, Nl);
      If C^.Pkg = Nil Then C^.Pkg := JObjV;
      C^.Version := JS(C^.Pkg, 'version');
      C^.Source := 'dir';
      Exit;
    End;
    C^.Pkg := JReadFile(PathJoin(Full, 'package.json'), Ind, Nl);
    If C^.Pkg = Nil Then
    Begin
      { un dossier sans package.json (ou un lien de jonction d'OS2-Zero ecrit
        par npm link : fichier .zlink) }
      If FileRead(PathJoin(Full, '.zlink'), Tg) Then
      Begin
        C^.IsLink := True;
        C^.LinkPath := TrimS(Tg);
        C^.Pkg := JReadFile(PathJoin(C^.LinkPath, 'package.json'), Ind, Nl);
        If C^.Pkg = Nil Then C^.Pkg := JObjV;
        C^.Version := JS(C^.Pkg, 'version');
        C^.Source := 'dir';
        Exit;
      End;
      C^.Pkg := JObjV;
    End;
    C^.Version := JS(C^.Pkg, 'version');
    If DirExists(PathJoin(Full, 'node_modules')) Then LoadModulesDir(C, PathJoin(Full, 'node_modules'));
  End;

Begin
  If Not ListDir(Dir, Names, Kinds) Then Exit;
  SortStrArr(Names, True);
  For K := 0 To High(Names) Do
  Begin
    Nm := Names[K];
    If (Nm = '') Or (Nm[1] = '.') Then Continue;
    Path := PathJoin(Dir, Nm);
    If (Nm[1] = '@') Then
    Begin
      If Not ListDir(Path, Sub, SubK) Then Continue;
      SortStrArr(Sub, True);
      For J := 0 To High(Sub) Do
        If (Sub[J] <> '') And (Sub[J][1] <> '.') Then AddOne(Nm + '/' + Sub[J], PathJoin(Path, Sub[J]), PathKind(PathJoin(Path, Sub[J])));
      Continue;
    End;
    AddOne(Nm, Path, PathKind(Path));
  End;
End;

Function NodeByLoc(Const Loc : AnsiString) : PNode;
Var K : LongInt;
Begin
  Result := Nil;
  For K := 0 To High(AllNodes) Do
    If Not AllNodes[K]^.Gone And (AllNodes[K]^.Loc = Loc) And Not AllNodes[K]^.IsRoot Then
    Begin
      Result := AllNodes[K];
      Exit;
    End;
End;

Procedure LinkTargets;
Var K : LongInt; N, T : PNode; Rel : AnsiString;
Begin
  For K := 0 To High(AllNodes) Do
  Begin
    N := AllNodes[K];
    If N^.Gone Or Not N^.IsLink Or (N^.Target <> Nil) Then Continue;
    Rel := RelPath(LocalPrefix, N^.LinkPath);
    If StartsWith(Rel, '../') Or (Rel = '..') Or IsAbsPath(Rel) Then
    Begin
      { cible hors du projet : noeud a part }
      T := NewNode(N^.Name, Nil);
      T^.Loc := Rel;
    End
    Else
    Begin
      T := NodeByLoc(Rel);
      If T = Nil Then
      Begin
        T := NewNode(N^.Name, Nil);
        T^.Loc := Rel;
      End;
    End;
    T^.FsParent := RootNode;
    T^.Pkg := N^.Pkg;
    T^.Version := N^.Version;
    T^.Source := 'dir';
    N^.Target := T;
    N^.Resolved := 'file:' + Rel;
    If DirExists(PathJoin(N^.LinkPath, 'node_modules')) And (Length(T^.Children) = 0) Then
      LoadModulesDir(T, PathJoin(N^.LinkPath, 'node_modules'));
  End;
End;

{ fusionne les informations du verrou cache (node_modules/.package-lock.json) }
Procedure MergeHiddenLock(Const Path : AnsiString);
Var L, Pk, E : PJ; K, Q : LongInt; N : PNode; Ind, Nl : AnsiString;
Begin
  L := JReadFile(Path, Ind, Nl);
  If L = Nil Then Exit;
  Pk := JGet(L, 'packages');
  If JIsObj(Pk) Then
    For K := 0 To Pk^.N - 1 Do
    Begin
      N := NodeByLoc(Pk^.Keys[K]);
      E := Pk^.Vals[K];
      If (N = Nil) Or (E = Nil) Then Continue;
      If JS(E, 'version') <> N^.Version Then Continue;
      N^.Resolved := JS(E, 'resolved');
      N^.Integrity := JS(E, 'integrity');
      N^.InBundle := JBool(E, 'inBundle');
      N^.HasInstallScript := JBool(E, 'hasInstallScript');
      { comme arborist : le paquet d'un noeud lu du verrou cache }
      N^.LockPkg := JObjV;
      If JS(E, 'name') <> '' Then JSetS(N^.LockPkg, 'name', JS(E, 'name')) Else JSetS(N^.LockPkg, 'name', N^.Name);
      For Q := 0 To E^.N - 1 Do
        If (E^.Keys[Q] <> 'name') And (E^.Keys[Q] <> 'dev') And (E^.Keys[Q] <> 'optional') And
           (E^.Keys[Q] <> 'devOptional') And (E^.Keys[Q] <> 'peer') And (E^.Keys[Q] <> 'inBundle') And
           (E^.Keys[Q] <> 'hasInstallScript') And (E^.Keys[Q] <> 'extraneous') And (E^.Keys[Q] <> 'link') Then
          JSet(N^.LockPkg, E^.Keys[Q], JClone(E^.Vals[Q]));
      JSetS(N^.LockPkg, '_id', JS(N^.LockPkg, 'name') + '@' + N^.Version);
      If StartsWith(N^.Resolved, 'git') Then N^.Source := 'git'
      Else If StartsWith(N^.Resolved, 'file:') Then N^.Source := 'file';
    End;
  JFree(L);
End;

Function ReadRootPkg(Const Dir : AnsiString; Var Ind, Nl : AnsiString) : PJ;
Begin
  Result := JReadFile(PathJoin(Dir, 'package.json'), Ind, Nl);
End;

Procedure ResetTree;
Begin
  SetLength(AllNodes, 0);
  RootNode := Nil;
End;

{ racine + node_modules ; RootPkg : package.json deja lu (ou Nil) }
Function LoadActual(Const Dir : AnsiString; RootPkg : PJ) : PNode;
Var K : LongInt; Deps : PJ;
Begin
  Result := NewNode('', Nil);
  Result^.IsRoot := True;
  If RootPkg <> Nil Then Result^.Pkg := RootPkg Else Result^.Pkg := JObjV;
  Result^.Name := JS(Result^.Pkg, 'name');
  If Result^.Name = '' Then Result^.Name := BaseName(Dir);
  Result^.Version := JS(Result^.Pkg, 'version');
  RootNode := Result;
  LoadModulesDir(Result, PathJoin(Dir, 'node_modules'));
  LinkTargets;
  { comme arborist en -g : la racine globale "depend" de chaque paquet installe }
  If GlobalMode And (JGet(Result^.Pkg, 'dependencies') = Nil) Then
  Begin
    Deps := JObjV;
    For K := 0 To High(Result^.Children) Do
      If Result^.Children[K]^.IsLink Then JSetS(Deps, Result^.Children[K]^.Name, 'file:' + Result^.Children[K]^.LinkPath)
      Else JSetS(Deps, Result^.Children[K]^.Name, '*');
    JSet(Result^.Pkg, 'dependencies', Deps);
  End;
  MergeHiddenLock(PathJoin(PathJoin(Dir, 'node_modules'), '.package-lock.json'));
  For K := 0 To High(AllNodes) Do AllNodes[K]^.Seen := False;
End;

{ ---- chargement du verrou (arbre virtuel) ---- }

Function NodeFromLockEntry(Const Loc : AnsiString; E : PJ) : PNode;
Var ParLoc, Nm : AnsiString; K : LongInt; Par : PNode;
Begin
  Result := Nil;
  K := Length(Loc);
  { nom : ce qui suit le dernier "node_modules/" }
  While (K > 0) And (Copy(Loc, K, 13) <> 'node_modules/') Do Dec(K);
  If K = 0 Then
  Begin
    { cible de lien dans le projet (espace de travail) }
    Result := NewNode(JS(E, 'name'), Nil);
    If Result^.Name = '' Then Result^.Name := BaseName(Loc);
    Result^.Loc := Loc;
    Result^.FsParent := RootNode;
    Result^.Source := 'dir';
  End
  Else
  Begin
    Nm := Copy(Loc, K + 13, Length(Loc));
    ParLoc := Copy(Loc, 1, K - 1);
    If (ParLoc <> '') And (ParLoc[Length(ParLoc)] = '/') Then Delete(ParLoc, Length(ParLoc), 1);
    If ParLoc = '' Then Par := RootNode Else Par := NodeByLoc(ParLoc);
    If Par = Nil Then Exit;
    Result := NewNode(Nm, Par);
  End;
  Result^.Version := JS(E, 'version');
  Result^.Resolved := JS(E, 'resolved');
  Result^.Integrity := JS(E, 'integrity');
  Result^.Dev := JBool(E, 'dev');
  Result^.Optional := JBool(E, 'optional');
  Result^.DevOptional := JBool(E, 'devOptional');
  Result^.Peer := JBool(E, 'peer');
  Result^.InBundle := JBool(E, 'inBundle');
  Result^.HasInstallScript := JBool(E, 'hasInstallScript');
  Result^.HasShrinkwrap := JBool(E, 'hasShrinkwrap');
  Result^.Pkg := JClone(E);
  If JS(Result^.Pkg, 'name') = '' Then JSetS(Result^.Pkg, 'name', Result^.Name);
  { dependance optionnelle d'une autre plateforme : dans le verrou, pas sur le disque }
  If (Result^.Optional Or Result^.DevOptional) And Not PlatformOk(E) Then Result^.Failed := True;
  If StartsWith(Result^.Resolved, 'git') Then Result^.Source := 'git'
  Else If StartsWith(Result^.Resolved, 'file:') And IsTarballName(Result^.Resolved) Then Result^.Source := 'file'
  Else If StartsWith(Result^.Resolved, 'http') And Not StartsWith(Result^.Resolved, RegistryFor(Result^.Name)) And
    (Pos('/-/', Result^.Resolved) = 0) Then Result^.Source := 'remote';
  If JBool(E, 'link') Then
  Begin
    Result^.IsLink := True;
    Result^.LinkPath := PathResolve(LocalPrefix, Result^.Resolved);
    Result^.Source := 'dir';
  End;
End;

Function LoadVirtual(Const Dir : AnsiString; RootPkg : PJ; Lock : PJ) : PNode;
Var Pk : PJ; K : LongInt; Keys : TStrArr; N, T : PNode; I1, N1 : AnsiString;
Begin
  Result := NewNode('', Nil);
  Result^.IsRoot := True;
  Result^.Pkg := RootPkg;
  Result^.Name := JS(RootPkg, 'name');
  If Result^.Name = '' Then Result^.Name := BaseName(Dir);
  Result^.Version := JS(RootPkg, 'version');
  RootNode := Result;
  Pk := JGet(Lock, 'packages');
  If Not JIsObj(Pk) Then Exit;
  SetLength(Keys, 0);
  For K := 0 To Pk^.N - 1 Do
    If Pk^.Keys[K] <> '' Then AddStr(Keys, Pk^.Keys[K]);
  { les parents d'abord (un parent est un prefixe de ses enfants) }
  SortStrArr(Keys, False);
  For K := 0 To High(Keys) Do
    NodeFromLockEntry(Keys[K], JGet(Pk, Keys[K]));
  { liens }
  For K := 0 To High(AllNodes) Do
  Begin
    N := AllNodes[K];
    If N^.IsLink Then
    Begin
      T := NodeByLoc(RelPath(LocalPrefix, N^.LinkPath));
      If T = Nil Then
      Begin
        T := NewNode(N^.Name, Nil);
        T^.Loc := RelPath(LocalPrefix, N^.LinkPath);
        T^.FsParent := RootNode;
        T^.Pkg := JReadFile(PathJoin(N^.LinkPath, 'package.json'), I1, N1);
        If T^.Pkg = Nil Then T^.Pkg := JObjV;
      End;
      N^.Target := T;
      If (JGet(N^.Pkg, 'version') = Nil) Then N^.Version := JS(T^.Pkg, 'version');
    End;
  End;
End;

{ ---- liste des noeuds en ordre de profondeur (inventaire) ---- }

Function LiveNodes : TNodeArr;
Var K, N : LongInt;
Begin
  SetLength(Result, Length(AllNodes));
  N := 0;
  For K := 0 To High(AllNodes) Do
    If Not AllNodes[K]^.Gone Then
    Begin
      Result[N] := AllNodes[K];
      Inc(N);
    End;
  SetLength(Result, N);
End;

{ noeuds qui dependent de N (aretes entrantes) }
Procedure EdgesIn(N : PNode; Var Froms : TNodeArr; Var Es : TEdgeArr);
Var K, J : LongInt; E : TEdgeArr; F : PNode;
Begin
  SetLength(Froms, 0);
  SetLength(Es, 0);
  For K := 0 To High(AllNodes) Do
  Begin
    F := AllNodes[K];
    If F^.Gone Then Continue;
    If F^.IsLink Then Continue;
    E := NodeEdges(F);
    For J := 0 To High(E) Do
      If (E[J].Name = N^.Name) And (ResolveDep(F, E[J].Name) = N) Then
      Begin
        SetLength(Froms, Length(Froms) + 1);
        Froms[High(Froms)] := F;
        SetLength(Es, Length(Es) + 1);
        Es[High(Es)] := E[J];
      End;
  End;
  { les liens vers une cible : leurs dependants passent par le lien }
End;

{ ---- indicateurs dev / optional / peer (calc-dep-flags) ---- }

Procedure UnsetFlag(N : PNode; Flag : LongInt);
Var Stack : TNodeArr; Sp, J : LongInt; X, T, Tg : PNode; E : TEdgeArr; Has : Boolean;

  Function GetF(Y : PNode) : Boolean;
  Begin
    Case Flag Of
      1 : Result := Y^.Dev;
      2 : Result := Y^.Optional;
      3 : Result := Y^.DevOptional;
    Else Result := Y^.Peer;
    End;
  End;

  Procedure SetF(Y : PNode);
  Begin
    Case Flag Of
      1 : Y^.Dev := False;
      2 : Y^.Optional := False;
      3 : Y^.DevOptional := False;
    Else Y^.Peer := False;
    End;
  End;

Begin
  If Not GetF(N) Then Exit;
  SetF(N);
  SetLength(Stack, 1);
  Stack[0] := N;
  Sp := 1;
  While Sp > 0 Do
  Begin
    Dec(Sp);
    X := Stack[Sp];
    X^.Extraneous := False;
    SetF(X);
    Tg := X;
    If X^.IsLink And (X^.Target <> Nil) Then
    Begin
      Tg := X^.Target;
      SetF(Tg);
      Tg^.Extraneous := False;
    End;
    E := NodeEdges(Tg);
    For J := 0 To High(E) Do
    Begin
      T := ResolveDep(Tg, E[J].Name);
      If T = Nil Then Continue;
      Has := GetF(T);
      If Has And (((Flag <> 4) And (E[J].Typ = ET_PEER)) Or (E[J].Typ = ET_PROD)) Then
      Begin
        SetF(T);
        If Sp >= Length(Stack) Then SetLength(Stack, Sp * 2 + 4);
        Stack[Sp] := T;
        Inc(Sp);
      End;
    End;
  End;
End;

Procedure CalcDepFlags;
Var Nodes, Queue : TNodeArr; K, J, Qh : LongInt; N, T, Tg : PNode; E : TEdgeArr;
    UnsetDevOpt, UnsetDev, UnsetOpt, UnsetPeer, Dv, Op, Pe : Boolean;
Begin
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    N^.Seen := False;
    If N^.IsRoot Then
    Begin
      N^.Dev := False; N^.Optional := False; N^.DevOptional := False; N^.Peer := False; N^.Extraneous := False;
    End
    Else
    Begin
      N^.Dev := True; N^.Optional := True; N^.DevOptional := True; N^.Peer := True; N^.Extraneous := True;
    End;
  End;
  { les cibles de liens dans le projet (espaces de travail) sont des racines }
  For K := 0 To High(Nodes) Do
    If (Nodes[K]^.Parent = Nil) And Not Nodes[K]^.IsRoot And Nodes[K]^.IsWorkspace Then
    Begin
      Nodes[K]^.Dev := False; Nodes[K]^.Optional := False; Nodes[K]^.DevOptional := False;
      Nodes[K]^.Peer := False; Nodes[K]^.Extraneous := False;
    End;
  { parcours en profondeur comme depth() : chaque noeud une fois }
  SetLength(Queue, 1);
  Queue[0] := RootNode;
  Qh := 1;
  While Qh > 0 Do
  Begin
    Dec(Qh);
    N := Queue[Qh];
    If N^.Seen Then Continue;
    N^.Seen := True;
    N^.Extraneous := False;
    Tg := N;
    If N^.IsLink And (N^.Target <> Nil) Then
    Begin
      Tg := N^.Target;
      Tg^.Dev := N^.Dev; Tg^.Optional := N^.Optional; Tg^.DevOptional := N^.DevOptional;
      Tg^.Peer := N^.Peer; Tg^.Extraneous := N^.Extraneous;
    End;
    E := NodeEdges(Tg);
    For J := High(E) DownTo 0 Do
    Begin
      T := ResolveDep(Tg, E[J].Name);
      If T = Nil Then Continue;
      T^.Extraneous := False;
      Dv := EdgeIsDev(E[J].Typ); Op := EdgeIsOpt(E[J].Typ); Pe := EdgeIsPeer(E[J].Typ);
      UnsetDevOpt := Not Tg^.DevOptional And Not Tg^.Dev And Not Tg^.Optional And Not Dv And Not Op;
      UnsetDev := UnsetDevOpt Or (Not Tg^.Dev And Not Dv);
      UnsetOpt := UnsetDevOpt Or (Not Tg^.Optional And Not Op);
      UnsetPeer := Not Tg^.Peer And Not Pe;
      If UnsetPeer Then UnsetFlag(T, 4);
      If UnsetDevOpt Then UnsetFlag(T, 3);
      If UnsetDev Then UnsetFlag(T, 1);
      If UnsetOpt Then UnsetFlag(T, 2);
      If Not T^.Seen Then
      Begin
        If Qh >= Length(Queue) Then SetLength(Queue, Qh * 2 + 4);
        Queue[Qh] := T;
        Inc(Qh);
      End;
    End;
  End;
  { les noeuds du paquet regroupe (inBundle) suivent leur parent }
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    If N^.IsLink And (N^.Target <> Nil) Then
    Begin
      N^.Target^.Dev := N^.Dev; N^.Target^.Optional := N^.Optional; N^.Target^.Peer := N^.Peer;
      N^.Target^.DevOptional := N^.DevOptional; N^.Target^.Extraneous := N^.Extraneous;
    End;
  End;
End;

{ ---- arbre ideal ---- }

Procedure QueueNode(N : PNode);
Var K : LongInt;
Begin
  For K := 0 To High(NodeQueue) Do
    If NodeQueue[K] = N Then Exit;
  K := Length(NodeQueue);
  SetLength(NodeQueue, K + 1);
  NodeQueue[K] := N;
End;

{ le plus petit (profondeur, chemin) }
Function PopQueue : PNode;
Var K, Best, D, Bd : LongInt;
Begin
  Result := Nil;
  If Length(NodeQueue) = 0 Then Exit;
  Best := 0;
  Bd := NodeDepth(NodeQueue[0]);
  For K := 1 To High(NodeQueue) Do
  Begin
    D := NodeDepth(NodeQueue[K]);
    If (D < Bd) Or ((D = Bd) And (LocaleCompare(NodeQueue[K]^.Loc, NodeQueue[Best]^.Loc) < 0)) Then
    Begin
      Best := K;
      Bd := D;
    End;
  End;
  Result := NodeQueue[Best];
  For K := Best To High(NodeQueue) - 1 Do NodeQueue[K] := NodeQueue[K + 1];
  SetLength(NodeQueue, Length(NodeQueue) - 1);
End;

{ manifeste d'un paquet a installer (copie a liberer) ; Src, Res, Integ }
Type
  TDepInfo = Record
    Man : PJ;
    Source, Resolved, Integrity, LinkPath, TarData : AnsiString;
    Err, ErrCode : AnsiString;
  End;

Function GitRefSha(Const Sp : TSpec; Var Sha : AnsiString) : Boolean; Forward;

Function PkgJsonFromTar(Const Tgz : AnsiString) : PJ;
Var T : AnsiString; Ok : Boolean; Ents : TTarEntries; K, P : LongInt; Nm : AnsiString;
Begin
  Result := Nil;
  T := GunzipStr(Tgz, Ok);
  If Not Ok Then T := Tgz;
  If Not TarList(T, Ents) Then Exit;
  For K := 0 To High(Ents) Do
  Begin
    Nm := Ents[K].Name;
    P := Pos('/', Nm);
    If (P > 0) And (Copy(Nm, P + 1, Length(Nm)) = 'package.json') Then
    Begin
      Result := JParse(Copy(T, Ents[K].Ofs + 1, Ents[K].Size));
      Exit;
    End;
  End;
End;

Function FetchDepInfo(Const Name, Spec : AnsiString; Var D : TDepInfo) : Boolean;
Var Sp : TSpec; Doc, V : PJ; Data, Ind, Nl, Sha, Url, Nm : AnsiString;
Begin
  Result := False;
  D.Man := Nil; D.Source := 'registry'; D.Resolved := ''; D.Integrity := ''; D.LinkPath := '';
  D.TarData := ''; D.Err := ''; D.ErrCode := '';
  Sp := DepSpec(Name, Spec, LocalPrefix);
  If Name = '' Then Sp := ParseSpec(Spec, LocalPrefix);
  If Sp.ErrCode <> '' Then
  Begin
    D.ErrCode := Sp.ErrCode;
    D.Err := Sp.Err;
    Exit;
  End;
  If IsRegistrySpec(Sp) Then
  Begin
    Nm := Sp.Name;
    If Sp.Typ = 'alias' Then Nm := Sp.SubName;
    Doc := FetchPackument(Nm, False);
    If Doc = Nil Then
    Begin
      D.ErrCode := RegErrCode;
      D.Err := RegErrMsg;
      Exit;
    End;
    If Sp.Typ = 'alias' Then V := PickManifest(Doc, Sp.SubFetch, Sp.SubTyp, Nm)
    Else V := PickManifest(Doc, Sp.FetchSpec, Sp.Typ, Nm);
    If V = Nil Then
    Begin
      D.ErrCode := RegErrCode;
      D.Err := RegErrMsg;
      Exit;
    End;
    D.Man := JClone(V);
    If JS(D.Man, 'name') = '' Then JSetS(D.Man, 'name', Nm);
    D.Resolved := JS(JGet(V, 'dist'), 'tarball');
    D.Integrity := JS(JGet(V, 'dist'), 'integrity');
    If D.Integrity = '' Then
      If JS(JGet(V, 'dist'), 'shasum') <> '' Then
        D.Integrity := 'sha1-' + Base64Enc(UnHex(JS(JGet(V, 'dist'), 'shasum')));
    Result := True;
    Exit;
  End;
  If Sp.Typ = 'directory' Then
  Begin
    D.Source := 'dir';
    D.LinkPath := Sp.FetchSpec;
    D.Man := JReadFile(PathJoin(Sp.FetchSpec, 'package.json'), Ind, Nl);
    If D.Man = Nil Then
    Begin
      D.ErrCode := 'ENOENT';
      D.Err := 'Could not read package.json: Error: ENOENT: no such file or directory, open ''' + PathJoin(Sp.FetchSpec, 'package.json') + '''';
      Exit;
    End;
    D.Resolved := Sp.SaveSpec;
    Result := True;
    Exit;
  End;
  If Sp.Typ = 'file' Then
  Begin
    D.Source := 'file';
    If Not FileRead(Sp.FetchSpec, Data) Then
    Begin
      D.ErrCode := 'ENOENT';
      D.Err := 'ENOENT: no such file or directory, open ''' + Sp.FetchSpec + '''';
      Exit;
    End;
    D.TarData := Data;
    D.Man := PkgJsonFromTar(Data);
    D.Resolved := Sp.SaveSpec;
    D.Integrity := SriSha512(Data);
    Result := D.Man <> Nil;
    If Not Result Then
    Begin
      D.ErrCode := 'ENOENT';
      D.Err := 'no package.json in ' + Sp.FetchSpec;
    End;
    Exit;
  End;
  If Sp.Typ = 'remote' Then
  Begin
    D.Source := 'remote';
    If Not FetchTarball(Sp.FetchSpec, '', '', Data) Then
    Begin
      D.ErrCode := RegErrCode;
      D.Err := RegErrMsg;
      Exit;
    End;
    D.TarData := Data;
    D.Man := PkgJsonFromTar(Data);
    D.Resolved := Sp.FetchSpec;
    D.Integrity := SriSha512(Data);
    Result := D.Man <> Nil;
    Exit;
  End;
  If Sp.Typ = 'git' Then
  Begin
    D.Source := 'git';
    If (Sp.GitHost <> 'github') And (Sp.GitHost <> 'gitlab') And (Sp.GitHost <> 'bitbucket') Then
    Begin
      D.ErrCode := 'ENOGIT';
      D.Err := 'Zero Node.js: only hosted git repositories (github, gitlab, bitbucket) are supported: ' + Spec;
      Exit;
    End;
    If Not GitRefSha(Sp, Sha) Then
    Begin
      D.ErrCode := 'ENOGIT';
      If D.Err = '' Then D.Err := 'Could not resolve git reference ' + Spec;
      Exit;
    End;
    If Sp.GitHost = 'github' Then Url := 'https://codeload.github.com/' + Sp.GitUser + '/' + Sp.GitRepo + '/tar.gz/' + Sha
    Else If Sp.GitHost = 'gitlab' Then Url := 'https://gitlab.com/' + Sp.GitUser + '/' + Sp.GitRepo + '/-/archive/' + Sha + '/' + Sp.GitRepo + '-' + Sha + '.tar.gz'
    Else Url := 'https://bitbucket.org/' + Sp.GitUser + '/' + Sp.GitRepo + '/get/' + Sha + '.tar.gz';
    If Not FetchTarball(Url, '', '', Data) Then
    Begin
      D.ErrCode := RegErrCode;
      D.Err := RegErrMsg;
      Exit;
    End;
    D.TarData := Data;
    D.Man := PkgJsonFromTar(Data);
    If Sp.GitHost = 'github' Then D.Resolved := 'git+ssh://git@github.com/' + Sp.GitUser + '/' + Sp.GitRepo + '.git#' + Sha
    Else If Sp.GitHost = 'gitlab' Then D.Resolved := 'git+ssh://git@gitlab.com/' + Sp.GitUser + '/' + Sp.GitRepo + '.git#' + Sha
    Else D.Resolved := 'git+ssh://git@bitbucket.org/' + Sp.GitUser + '/' + Sp.GitRepo + '.git#' + Sha;
    Result := D.Man <> Nil;
    Exit;
  End;
  D.ErrCode := 'EUNSUPPORTEDPROTOCOL';
  D.Err := 'Unsupported spec ' + Spec;
End;

{ ls-remote par HTTPS (protocole "smart" de git) : sha du ref demande }
Function GitRefSha(Const Sp : TSpec; Var Sha : AnsiString) : Boolean;
Var Url, B, Line, Ref, S, Want, HeadSha, Best, BestV : AnsiString; R : THttpResp; P, L : LongInt; H : TStrArr;
Begin
  Result := False;
  Sha := '';
  Want := Sp.GitCommittish;
  If (Length(Want) = 40) And (UnHex(Want) <> '') Then
  Begin
    Sha := LowerS(Want);
    Result := True;
    Exit;
  End;
  If Sp.GitHost = 'github' Then Url := 'https://github.com/' + Sp.GitUser + '/' + Sp.GitRepo + '.git/info/refs?service=git-upload-pack'
  Else If Sp.GitHost = 'gitlab' Then Url := 'https://gitlab.com/' + Sp.GitUser + '/' + Sp.GitRepo + '.git/info/refs?service=git-upload-pack'
  Else Url := 'https://bitbucket.org/' + Sp.GitUser + '/' + Sp.GitRepo + '.git/info/refs?service=git-upload-pack';
  SetLength(H, 0);
  R := HttpDo('GET', Url, H, '');
  If R.Status <> 200 Then
  Begin
    SetHttpErr('GET', Url, R, Url);
    Exit;
  End;
  B := R.Body;
  P := 1;
  HeadSha := ''; Best := ''; BestV := '';
  While P + 4 <= Length(B) Do
  Begin
    L := HexVal(B[P]) * 4096 + HexVal(B[P + 1]) * 256 + HexVal(B[P + 2]) * 16 + HexVal(B[P + 3]);
    If L = 0 Then
    Begin
      Inc(P, 4);
      Continue;
    End;
    Line := Copy(B, P + 4, L - 4);
    Inc(P, L);
    If (Line <> '') And (Line[Length(Line)] = #10) Then Delete(Line, Length(Line), 1);
    If Pos(#0, Line) > 0 Then Line := Copy(Line, 1, Pos(#0, Line) - 1);
    If (Length(Line) < 42) Or (Line[1] = '#') Then Continue;
    S := Copy(Line, 1, 40);
    Ref := Copy(Line, 42, Length(Line));
    If EndsWith(Ref, '^{}') Then Ref := Copy(Ref, 1, Length(Ref) - 3);
    If Ref = 'HEAD' Then HeadSha := S;
    If Want <> '' Then
    Begin
      If (Ref = 'refs/heads/' + Want) Or (Ref = 'refs/tags/' + Want) Or (Ref = Want) Then Sha := S;
    End;
    If (Sp.GitRange <> '') And StartsWith(Ref, 'refs/tags/') Then
    Begin
      S := Copy(Ref, 11, Length(Ref));
      If Satisfies(SvClean(S), Sp.GitRange) And ((BestV = '') Or (SvCmpStr(SvClean(S), BestV) > 0)) Then
      Begin
        BestV := SvClean(S);
        Best := Copy(Line, 1, 40);
      End;
    End;
  End;
  If Sp.GitRange <> '' Then Sha := Best;
  If (Sha = '') And (Want = '') And (Sp.GitRange = '') Then Sha := HeadSha;
  If (Sha = '') And (Length(Want) >= 7) Then Sha := Want;  { sha abrege }
  Result := Sha <> '';
End;

{ le noeud courant peut-il etre remplace par la version V (tous les
  dependants hors de son sous-arbre restent satisfaits) ? }
Function CanReplace(Cur : PNode; Const Name : AnsiString; NewVer : PNode) : Boolean;
Var Froms : TNodeArr; Es : TEdgeArr; K : LongInt;
Begin
  Result := True;
  EdgesIn(Cur, Froms, Es);
  For K := 0 To High(Froms) Do
  Begin
    If IsDescendantOf(Froms[K], Cur) Then Continue;
    If Not NodeSatisfies(NewVer, Name, OverrideSpec(Froms[K], Name, Es[K].Spec)) Then
    Begin
      Result := False;
      Exit;
    End;
  End;
End;

{ CanPlaceDep : Dep est un noeud provisoire (sans parent) }
Function CanPlace(Target : PNode; Dep : PNode; Const E : TEdge; From : PNode; Explicit : Boolean) : LongInt;
Var Cur, Res : PNode; Te : TEdgeArr; K : LongInt; Froms : TNodeArr; Es : TEdgeArr;
Begin
  Cur := FindChild(Target, E.Name);
  { la cible depend elle-meme de ce nom, autrement }
  If Cur = Nil Then
  Begin
    Te := NodeEdges(Target);
    For K := 0 To High(Te) Do
      If (Te[K].Name = E.Name) And Not ((Target = From)) Then
        If Not NodeSatisfies(Dep, E.Name, OverrideSpec(Target, E.Name, Te[K].Spec)) Then
        Begin
          Result := CP_CONFLICT;
          Exit;
        End;
    { ce que le nom resout ici : ses dependants plus bas doivent rester satisfaits }
    If Target <> From Then
    Begin
      Res := ResolveDep(Target, E.Name);
      If Res <> Nil Then
      Begin
        EdgesIn(Res, Froms, Es);
        For K := 0 To High(Froms) Do
          If IsDescendantOf(Froms[K], Target) And NodeSatisfies(Res, Es[K].Name, OverrideSpec(Froms[K], Es[K].Name, Es[K].Spec)) Then
            If Not NodeSatisfies(Dep, Es[K].Name, OverrideSpec(Froms[K], Es[K].Name, Es[K].Spec)) Then
            Begin
              Result := CP_CONFLICT;
              Exit;
            End;
      End;
    End;
    Result := CP_OK;
    Exit;
  End;
  { un noeud du meme nom est deja la }
  If (Cur^.Version = Dep^.Version) And (Cur^.Resolved = Dep^.Resolved) Or
     ((Cur^.Version = Dep^.Version) And (Dep^.Source = 'registry') And (Cur^.Source = 'registry')) Then
  Begin
    If NodeSatisfies(Cur, E.Name, OverrideSpec(From, E.Name, E.Spec)) Then
    Begin
      Result := CP_KEEP;
      Exit;
    End;
  End;
  If (Cur^.Version <> '') And (Dep^.Version <> '') And (SvCmpStr(Dep^.Version, Cur^.Version) >= 0) And
     CanReplace(Cur, E.Name, Dep) Then
  Begin
    Result := CP_REPLACE;
    Exit;
  End;
  If NodeSatisfies(Cur, E.Name, OverrideSpec(From, E.Name, E.Spec)) And Not Explicit Then
  Begin
    Result := CP_KEEP;
    Exit;
  End;
  { la place la plus profonde possible : chez le dependant lui-meme }
  If (Target = From) And Not EdgeIsPeer(E.Typ) Then
  Begin
    Result := CP_REPLACE;
    Exit;
  End;
  Result := CP_CONFLICT;
End;

Procedure WarnDeprecated(Man : PJ);
Var D : AnsiString; Id : AnsiString;
Begin
  D := JS(Man, 'deprecated');
  If D = '' Then Exit;
  Id := JS(Man, 'name') + '@' + JS(Man, 'version');
  If IndexStr(WarnedDeprecated, Id) >= 0 Then Exit;
  AddStr(WarnedDeprecated, Id);
  LogWarn('deprecated ' + Id + ': ' + D);
End;

{ retire les doublons rendus inutiles par un noeud place plus haut }
Procedure PruneDedupable(Placed : PNode);
Var K : LongInt; N : PNode; Froms : TNodeArr; Es : TEdgeArr; Ok : Boolean; J : LongInt; Nodes : TNodeArr;
Begin
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    If N^.Gone Or (N = Placed) Or (N^.Name <> Placed^.Name) Or N^.IsLink Then Continue;
    If (Placed^.Parent = Nil) Or Not IsDescendantOf(N, Placed^.Parent) Then Continue;
    If IsDescendantOf(N, Placed) Then Continue;
    EdgesIn(N, Froms, Es);
    Ok := True;
    For J := 0 To High(Froms) Do
      If Not IsDescendantOf(Froms[J], N) Then
      Begin
        { sans N, le dependant resoudrait-il vers Placed ? }
        N^.Gone := True;
        If ResolveDep(Froms[J], N^.Name) <> Placed Then Ok := False
        Else If Not NodeSatisfies(Placed, Es[J].Name, OverrideSpec(Froms[J], Es[J].Name, Es[J].Spec)) Then Ok := False;
        N^.Gone := False;
      End;
    If Ok And (Length(Froms) > 0) Then
    Begin
      LogSilly('placeDep prune ' + N^.Loc);
      DetachNode(N);
    End;
  End;
End;

Function TargetOk(T : PNode; Start : PNode) : Boolean;
Begin
  Result := True;
  If (InstallStrategy = 'nested') And (T <> Start) Then Result := False;
  { shallow (global-style, et toujours en -g) : les dependances d'un paquet }
  { restent sous lui ; seule la racine place directement sous elle         }
  If ((InstallStrategy = 'shallow') Or CfgBool('global-style') Or GlobalMode) And (T <> Start) Then
    If Not Start^.IsRoot And T^.IsRoot Then Result := False;
End;

{ place la dependance E de From ; rend False sur une erreur fatale }
Function PlaceDep(From : PNode; Const E : TEdge; Explicit : Boolean) : Boolean;
Var D : TDepInfo; Dep, Start, T, Best, Cur, NewN : PNode; Cp, BestCp, K : LongInt; Spec : AnsiString; PlatFail : Boolean;
    FullDoc : PJ;
Begin
  Result := True;
  PlatFail := False;
  Spec := OverrideSpec(From, E.Name, E.Spec);
  LogSilly('placeDep ' + From^.Loc + ' ' + E.Name + '@' + Spec);
  If Not FetchDepInfo(E.Name, Spec, D) Then
  Begin
    If EdgeIsOpt(E.Typ) Then
    Begin
      LogVerbose('optional SKIPPING OPTIONAL DEPENDENCY: ' + E.Name + '@' + Spec + ' ' + D.Err);
      Exit;
    End;
    TreeErrCode := D.ErrCode;
    TreeErr := D.Err;
    If TreeErrCode = 'E404' Then TreeErr := '404 ' + D.Err + #10 + E.Name + '@' + Spec;
    Result := False;
    Exit;
  End;
  { os / cpu }
  If Not PlatformOk(D.Man) Then
  Begin
    If EdgeIsOpt(E.Typ) Or (From^.Optional And Not From^.IsRoot) Then
    Begin
      { comme npm : le noeud reste dans l'arbre ideal et dans package-lock.json, }
      { mais il n'est pas installe (voir OnDisk) }
      LogVerbose('reify failed optional dependency ' + E.Name);
      PlatFail := True;
    End
    Else
    If Not CfgBool('force') Then
    Begin
      TreeErrCode := 'EBADPLATFORM';
      TreeErr := 'notsup Unsupported platform for ' + JS(D.Man, 'name') + '@' + JS(D.Man, 'version') + ': wanted {"os":"' +
        JoinStr(SplitStr(ReplaceAll(ReplaceAll(JStringify(JGet(D.Man, 'os'), ''), '"', ''), '[', ''), ']'), '') +
        '","cpu":"' + ReplaceAll(ReplaceAll(ReplaceAll(JStringify(JGet(D.Man, 'cpu'), ''), '"', ''), '[', ''), ']', '') +
        '"} (current: {"os":"' + PlatformOs + '","cpu":"' + PlatformCpu + '"})';
      JFree(D.Man);
      Result := False;
      Exit;
    End;
  End;
  WarnDeprecated(D.Man);
  WarnEngine(D.Man);
  If TreeErrCode = 'EBADENGINE' Then
  Begin
    Result := False;
    Exit;
  End;
  { noeud provisoire }
  New(Dep);
  FillChar(Dep^, SizeOf(TNode), 0);
  Dep^.Name := E.Name;
  Dep^.Version := JS(D.Man, 'version');
  Dep^.Resolved := D.Resolved;
  Dep^.Integrity := D.Integrity;
  Dep^.Source := D.Source;
  Dep^.Pkg := D.Man;
  { point de depart : le dependant ; pour un pair, son parent }
  Start := From;
  If From^.IsLink And (From^.Target <> Nil) Then Start := From^.Target;
  If EdgeIsPeer(E.Typ) And Not Start^.IsRoot And (ResParent(Start) <> Nil) Then Start := ResParent(Start);
  Best := Nil;
  BestCp := CP_CONFLICT;
  T := Start;
  While T <> Nil Do
  Begin
    If Not TargetOk(T, Start) Then Break;
    Cp := CanPlace(T, Dep, E, From, Explicit);
    If Cp = CP_CONFLICT Then Break;
    Best := T;
    BestCp := Cp;
    If Cp = CP_KEEP Then Break;
    If T^.IsRoot Then Break;
    T := ResParent(T);
  End;
  If Best = Nil Then
  Begin
    { impossible sans conflit : un pair -> avertissement ERESOLVE ; sinon
      sous le dependant }
    If EdgeIsPeer(E.Typ) Then
    Begin
      If StrictPeers Then
      Begin
        TreeErrCode := 'ERESOLVE';
        TreeErr := 'ERESOLVE unable to resolve dependency tree' + #10 + #10 + 'While resolving: ' + PkgName(From) + '@' + From^.Version +
          #10 + 'Could not resolve dependency:' + #10 + 'peer ' + E.Name + '@"' + Spec + '" from ' + PkgName(From) + '@' + From^.Version;
        Result := False;
        Exit;
      End;
      LogWarn('ERESOLVE overriding peer dependency' + #10 + 'While resolving: ' + PkgName(From) + '@' + From^.Version + #10 +
        'Found: ' + E.Name + '@' + Dep^.Version + #10 + 'Could not resolve dependency:' + #10 + 'peer ' + E.Name + '@"' + Spec + '" from ' +
        PkgName(From) + '@' + From^.Version);
      Cur := ResolveDep(From, E.Name);
      If Cur <> Nil Then
      Begin
        JFree(Dep^.Pkg);
        Dispose(Dep);
        Exit;
      End;
    End;
    Best := From;
    If From^.IsLink And (From^.Target <> Nil) Then Best := From^.Target;
    If FindChild(Best, E.Name) <> Nil Then BestCp := CP_REPLACE Else BestCp := CP_OK;
  End;
  If BestCp = CP_KEEP Then
  Begin
    JFree(Dep^.Pkg);
    Dispose(Dep);
    Exit;
  End;
  If BestCp = CP_REPLACE Then
  Begin
    Cur := FindChild(Best, E.Name);
    If Cur <> Nil Then DetachNode(Cur);
  End;
  NewN := NewNode(E.Name, Best);
  NewN^.Version := Dep^.Version;
  NewN^.Resolved := Dep^.Resolved;
  NewN^.Integrity := Dep^.Integrity;
  NewN^.Source := Dep^.Source;
  NewN^.Pkg := Dep^.Pkg;
  NewN^.TarData := D.TarData;
  NewN^.Fresh := True;
  NewN^.Failed := PlatFail;
  If PlatFail And (NewN^.Source = 'registry') And Not JHas(NewN^.Pkg, 'license') Then
  Begin
    { npm 10 lit les manifestes complets : la licence d'un paquet d'une autre }
    { plateforme (jamais extrait) va quand meme dans package-lock.json        }
    FullDoc := FetchPackument(PkgName(NewN), True);
    FullDoc := JGet(JGet(FullDoc, 'versions'), NewN^.Version);
    If JGet(FullDoc, 'license') <> Nil Then JSet(NewN^.Pkg, 'license', JClone(JGet(FullDoc, 'license')));
  End;
  NewN^.HasInstallScript := JBool(NewN^.Pkg, 'hasInstallScript');
  If JHas(JGet(NewN^.Pkg, 'scripts'), 'install') Or JHas(JGet(NewN^.Pkg, 'scripts'), 'preinstall') Or
     JHas(JGet(NewN^.Pkg, 'scripts'), 'postinstall') Then NewN^.HasInstallScript := True;
  If D.Source = 'dir' Then
  Begin
    NewN^.IsLink := True;
    NewN^.LinkPath := D.LinkPath;
    NewN^.Target := NewNode(E.Name, Nil);
    NewN^.Target^.Loc := RelPath(LocalPrefix, D.LinkPath);
    NewN^.Target^.FsParent := RootNode;
    NewN^.Target^.Pkg := JClone(NewN^.Pkg);
    NewN^.Target^.Version := NewN^.Version;
    NewN^.Target^.Source := 'dir';
    NewN^.Resolved := 'file:' + NewN^.Target^.Loc;
    QueueNode(NewN^.Target);
  End;
  Dispose(Dep);
  K := 0;
  PruneDedupable(NewN);
  QueueNode(NewN);
  { les dependants dont l'arete devient invalide sont a revoir }
  For K := 0 To High(AllNodes) Do
    If Not AllNodes[K]^.Gone And Not AllNodes[K]^.Fresh And (AllNodes[K] <> NewN) Then
      If IsDescendantOf(AllNodes[K], Best) Then QueueNode(AllNodes[K]);
End;

Function IsProblem(N : PNode; Const E : TEdge) : Boolean;
Var T : PNode; Bd : PJ; K : LongInt;
Begin
  Result := False;
  If Not N^.IsRoot And Not N^.IsWorkspace Then
  Begin
    Bd := JGet(N^.Pkg, 'bundleDependencies');
    If Bd = Nil Then Bd := JGet(N^.Pkg, 'bundledDependencies');
    If (Bd <> Nil) And (Bd^.K = JARR) Then
      For K := 0 To Bd^.N - 1 Do
        If JText(Bd^.Vals[K]) = E.Name Then Exit;
    If (Bd <> Nil) And (Bd^.K = JTRUE) Then Exit;
  End;
  T := ResolveDep(N, E.Name);
  If (T = Nil) Then
  Begin
    Result := (E.Typ <> ET_PEEROPT) Or (N^.IsRoot And (IndexStr(ExplicitNames, E.Name) >= 0));
    If Result And (E.Typ = ET_DEV) And OmitDev And CfgBool('package-lock-only') Then Result := True;
    Exit;
  End;
  If T^.InShrinkwrap Then Exit;
  If Not NodeSatisfies(T, E.Name, OverrideSpec(N, E.Name, E.Spec)) Then
  Begin
    Result := True;
    Exit;
  End;
  If T^.IsWorkspace Then Exit;
  If N^.IsRoot And (IndexStr(ExplicitNames, E.Name) >= 0) Then Result := True;
  If (IndexStr(UpdateNames, E.Name) >= 0) Or UpdateAll Then
    If (T^.Source = 'registry') Then Result := True;
End;

{ construit l'arbre ideal a partir de l'arbre courant (RootNode) }
Function BuildIdeal : Boolean;
Var N : PNode; E : TEdgeArr; K, J, Guard : LongInt; Ex : Boolean; Nodes : TNodeArr; Te : TEdge;
Begin
  Result := True;
  SetLength(NodeQueue, 0);
  QueueNode(RootNode);
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    Nodes[K]^.Mark := 0;
    If Not Nodes[K]^.IsRoot Then QueueNode(Nodes[K]);
  End;
  Guard := 0;
  While Length(NodeQueue) > 0 Do
  Begin
    Inc(Guard);
    If Guard > 200000 Then Break;
    N := PopQueue;
    If N^.Gone Then Continue;
    If N^.HasShrinkwrap Then Continue;
    Inc(N^.Mark);
    If N^.Mark > 50 Then Continue;
    E := NodeEdges(N);
    { ordre des noms (build-ideal-tree trie les taches par localeCompare) }
    For K := 1 To High(E) Do
    Begin
      J := K;
      While (J > 0) And (LocaleCompare(E[J - 1].Name, E[J].Name) > 0) Do
      Begin
        Te := E[J]; E[J] := E[J - 1]; E[J - 1] := Te;
        Dec(J);
      End;
    End;
    For K := 0 To High(E) Do
    Begin
      If N^.Gone Then Break;
      If Not IsProblem(N, E[K]) Then Continue;
      If (E[K].Typ = ET_DEV) And OmitDev And CfgBool('omit-dev-resolve') Then Continue;
      Ex := N^.IsRoot And (IndexStr(ExplicitNames, E[K].Name) >= 0);
      If Not PlaceDep(N, E[K], Ex) Then
      Begin
        Result := False;
        Exit;
      End;
    End;
  End;
  CalcDepFlags;
End;

{ retire les noeuds etrangers (prune) et ceux qu'on omet }
Procedure PruneExtraneous(Omit : Boolean);
Var Nodes : TNodeArr; K : LongInt; N : PNode;
Begin
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    If N^.Gone Or N^.IsRoot Or (N^.Parent = Nil) Then Continue;
    If N^.InBundle Then Continue;
    If N^.Extraneous Then DetachNode(N)
    Else If Omit Then
    Begin
      If (OmitDev And N^.Dev) Or (OmitOptional And N^.Optional) Or (OmitPeer And N^.Peer) Or
         (OmitDev And OmitOptional And N^.DevOptional) Then DetachNode(N);
    End;
  End;
End;

{ ---- ecriture du verrou ---- }

{ secureAndUnixifyPath de npm : \ -> /, sans ./ ni .. en tete }
Function CleanBinPath(S : AnsiString) : AnsiString;
Var Parts, Out : TStrArr; K : LongInt;
Begin
  S := ReplaceChar(S, '\', '/');
  Parts := SplitStr(S, '/');
  SetLength(Out, 0);
  For K := 0 To High(Parts) Do
    If (Parts[K] = '') Or (Parts[K] = '.') Then Continue
    Else If Parts[K] = '..' Then
    Begin
      If Length(Out) > 0 Then SetLength(Out, Length(Out) - 1);
    End
    Else AddStr(Out, Parts[K]);
  Result := JoinStr(Out, '/');
End;

Function MetaFromNode(N : PNode; ForRoot : Boolean) : PJ;
Var P, V, Lic : PJ; K, Q : LongInt; Key : AnsiString;
Const
  Keys : Array[0..16] Of String[24] = ('version', 'dependencies', 'peerDependencies', 'peerDependenciesMeta',
    'optionalDependencies', 'bundleDependencies', 'acceptDependencies', 'funding', 'engines', 'os', 'cpu',
    '_integrity', 'license', '_hasShrinkwrap', 'hasInstallScript', 'bin', 'deprecated');
Begin
  Result := JObjV;
  If N^.IsLink Then
  Begin
    JSetS(Result, 'resolved', N^.Resolved);
    JSet(Result, 'link', JBoolV(True));
    Exit;
  End;
  P := N^.Pkg;
  If ForRoot Or ((P <> Nil) And (JS(P, 'name') <> '') And (JS(P, 'name') <> N^.Name)) Then
    If JS(P, 'name') <> '' Then JSetS(Result, 'name', JS(P, 'name'));
  For K := 0 To 16 Do
  Begin
    Key := Keys[K];
    V := JGet(P, Key);
    If V = Nil Then
    Begin
      If Key = 'bundleDependencies' Then V := JGet(P, 'bundledDependencies');
      If V = Nil Then Continue;
    End;
    If (Key = 'version') And (V^.K = JSTR) And (V^.S = '') Then Continue;
    If Key = 'license' Then
    Begin
      If V^.K = JOBJ Then
      Begin
        Lic := JGet(V, 'type');
        If Lic <> Nil Then JSet(Result, 'license', JClone(Lic));
        Continue;
      End;
    End;
    If Key = 'bundleDependencies' Then
    Begin
      If (V^.K = JARR) And (V^.N = 0) Then Continue;
      If V^.K = JFALSE Then Continue;
    End;
    If (Key = 'hasInstallScript') And Not JTruthy(V) Then Continue;
    If (Key = '_hasShrinkwrap') Then
    Begin
      If JTruthy(V) Then JSet(Result, 'hasShrinkwrap', JBoolV(True));
      Continue;
    End;
    If (Key = 'deprecated') And Not JTruthy(V) Then Continue;
    If (Key = 'bin') And (V^.K = JSTR) Then
    Begin
      { forme courte "bin": "x.js" -> { nom: "x.js" } }
      Lic := JObjV;
      Key := JS(P, 'name');
      If Pos('/', Key) > 0 Then Key := Copy(Key, Pos('/', Key) + 1, Length(Key));
      JSetS(Lic, Key, CleanBinPath(V^.S));
      JSet(Result, 'bin', Lic);
      Continue;
    End;
    If ((Key = 'dependencies') Or (Key = 'optionalDependencies') Or (Key = 'peerDependencies')) And (V^.K = JOBJ) And (V^.N = 0) Then Continue;
    If Key = '_integrity' Then Continue;
    V := JClone(V);
    { optionalDedupe : une dependance optionnelle n'est pas aussi dans dependencies }
    If (Key = 'dependencies') And (V^.K = JOBJ) And JIsObj(JGet(P, 'optionalDependencies')) Then
    Begin
      Lic := JGet(P, 'optionalDependencies');
      For Q := 0 To Lic^.N - 1 Do JDel(V, Lic^.Keys[Q]);
      If V^.N = 0 Then
      Begin
        JFree(V);
        Continue;
      End;
    End;
    { funding : une chaine devient { url } }
    If (Key = 'funding') And (V^.K = JSTR) Then
    Begin
      Lic := JObjV;
      JSetS(Lic, 'url', V^.S);
      JFree(V);
      V := Lic;
    End;
    { bin : chemins unixifies, sans ./ }
    If (Key = 'bin') And (V^.K = JOBJ) Then
      For Q := 0 To V^.N - 1 Do
        If V^.Vals[Q]^.K = JSTR Then V^.Vals[Q]^.S := CleanBinPath(V^.Vals[Q]^.S);
    JSet(Result, Key, V);
  End;
  If ForRoot Then
  Begin
    V := JGet(P, 'devDependencies');
    If (V <> Nil) And JIsObj(V) And (V^.N > 0) Then JSet(Result, 'devDependencies', JClone(V));
    V := JGet(P, 'workspaces');
    If V <> Nil Then JSet(Result, 'workspaces', JClone(V));
    Exit;
  End;
  If N^.Resolved <> '' Then JSetS(Result, 'resolved', N^.Resolved);
  If N^.Integrity <> '' Then JSetS(Result, 'integrity', N^.Integrity);
  If N^.InBundle Then JSet(Result, 'inBundle', JBoolV(True));
  If N^.HasInstallScript Then JSet(Result, 'hasInstallScript', JBoolV(True));
  If N^.Extraneous Then JSet(Result, 'extraneous', JBoolV(True))
  Else
  Begin
    If N^.Dev Then JSet(Result, 'dev', JBoolV(True));
    If N^.Optional Then JSet(Result, 'optional', JBoolV(True));
    If N^.DevOptional And Not N^.Dev And Not N^.Optional Then JSet(Result, 'devOptional', JBoolV(True));
    If N^.Peer Then JSet(Result, 'peer', JBoolV(True));
  End;
End;

Function LockOrder : TStrArr;
Begin
  SetLength(Result, 8);
  Result[0] := 'name'; Result[1] := 'version'; Result[2] := 'lockfileVersion'; Result[3] := 'resolved';
  Result[4] := 'integrity'; Result[5] := 'requires'; Result[6] := 'packages'; Result[7] := 'dependencies';
End;

{ Hidden : verrou cache de node_modules (sans la racine, sans le lien
  vers l'exterieur) }
Function BuildLock(Hidden : Boolean) : PJ;
Var Pk, M : PJ; Nodes : TNodeArr; K : LongInt; N : PNode; Locs : TStrArr;
Begin
  Result := JObjV;
  JSetS(Result, 'name', JS(RootNode^.Pkg, 'name'));
  If JS(RootNode^.Pkg, 'name') = '' Then JSetS(Result, 'name', RootNode^.Name);
  If JS(RootNode^.Pkg, 'version') <> '' Then JSetS(Result, 'version', JS(RootNode^.Pkg, 'version'));
  JSet(Result, 'lockfileVersion', JNumV('3'));
  JSet(Result, 'requires', JBoolV(True));
  Pk := JObjV;
  JSet(Result, 'packages', Pk);
  If Not Hidden Then JSet(Pk, '', MetaFromNode(RootNode, True));
  Nodes := LiveNodes;
  SetLength(Locs, 0);
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    If N^.IsRoot Then Continue;
    If Hidden And (N^.Parent = Nil) Then Continue;
    If Hidden And N^.Extraneous Then Continue;
    If N^.Loc = '' Then Continue;
    If IndexStr(Locs, N^.Loc) >= 0 Then Continue;
    AddStr(Locs, N^.Loc);
    M := MetaFromNode(N, False);
    JSet(Pk, N^.Loc, M);
  End;
  JSortNice(Result, LockOrder);
End;

Function LockText(L : PJ; Const Ind : AnsiString) : AnsiString;
Begin
  Result := JStringify(L, Ind) + #10;
End;
{ ==================================================================== }
{ Partie 13 - Mise en place (reify) : extraction des paquets, liens des  }
{   executables (.bin : .cmd pour CMD.EXE, sh pour BASH.EXE), scripts   }
{   du cycle de vie et "npm run" (environnement npm_*)                  }
{ ==================================================================== }

Type
  TActual = Record
    Loc, Version, Resolved : AnsiString;
    IsLink : Boolean;
    Pkg : PJ;
  End;

Var
  ActList : Array Of TActual;
  NAdded, NRemoved, NChanged : LongInt;
  ReifyLines : TStrArr;           { --dry-run / --long : add x 1.0.0 }
  ScriptsRun : LongInt;
  EnvSaveN, EnvSaveV : TStrArr;

Procedure MergeExtractedPkg(N : PNode); Forward;

Function NodeDirOf(N : PNode) : AnsiString;
Begin
  If N^.IsRoot Then Result := LocalPrefix
  Else If (N^.Parent = Nil) And (N^.LinkPath <> '') Then Result := N^.LinkPath
  Else Result := PathResolve(LocalPrefix, ToNative(N^.Loc));
End;

Procedure SnapshotActual;
Var Nodes : TNodeArr; K, J : LongInt;
Begin
  Nodes := LiveNodes;
  SetLength(ActList, 0);
  For K := 0 To High(Nodes) Do
  Begin
    If Nodes[K]^.IsRoot Or (Nodes[K]^.Parent = Nil) Then Continue;
    J := Length(ActList);
    SetLength(ActList, J + 1);
    ActList[J].Loc := Nodes[K]^.Loc;
    ActList[J].Version := Nodes[K]^.Version;
    ActList[J].Resolved := Nodes[K]^.Resolved;
    ActList[J].IsLink := Nodes[K]^.IsLink;
    ActList[J].Pkg := Nodes[K]^.Pkg;
  End;
End;

Function ActualIdx(Const Loc : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(ActList) Do
    If ActList[K].Loc = Loc Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ un noeud de l'arbre ideal doit-il etre sur le disque ? }
Function OnDisk(N : PNode) : Boolean;
Begin
  Result := Not N^.Gone And Not N^.IsRoot And (N^.Parent <> Nil);
  If Not Result Then Exit;
  If OmitDev And N^.Dev Then Result := False;
  If OmitOptional And N^.Optional Then Result := False;
  If OmitPeer And N^.Peer Then Result := False;
  If OmitDev And OmitOptional And N^.DevOptional Then Result := False;
  If N^.Failed Then Result := False;
End;

{ ---- executables ---- }

Procedure BinsOf(N : PNode; Var Names, Paths : TStrArr);
Var B, D : PJ; K : LongInt; Nm, Dir, Full : AnsiString; Fn : TStrArr; Kd : TIntArr;
Begin
  SetLength(Names, 0);
  SetLength(Paths, 0);
  B := JGet(N^.Pkg, 'bin');
  If (B <> Nil) And (B^.K = JSTR) And (B^.S <> '') Then
  Begin
    Nm := PkgName(N);
    If Pos('/', Nm) > 0 Then Nm := Copy(Nm, Pos('/', Nm) + 1, Length(Nm));
    AddStr(Names, Nm);
    AddStr(Paths, B^.S);
  End
  Else If JIsObj(B) Then
  Begin
    For K := 0 To B^.N - 1 Do
    Begin
      Nm := B^.Keys[K];
      If Pos('/', Nm) > 0 Then Nm := Copy(Nm, Pos('/', Nm) + 1, Length(Nm));
      If (Nm = '') Or (Nm = '.') Or (Nm = '..') Then Continue;
      AddStr(Names, Nm);
      AddStr(Paths, JText(B^.Vals[K]));
    End;
  End
  Else
  Begin
    D := JGet(N^.Pkg, 'directories');
    If JS(D, 'bin') <> '' Then
    Begin
      Dir := PathJoin(NodeDirOf(N), ToNative(JS(D, 'bin')));
      If ListDir(Dir, Fn, Kd) Then
        For K := 0 To High(Fn) Do
          If (Kd[K] = 1) And (Fn[K][1] <> '.') Then
          Begin
            Full := JS(D, 'bin') + '/' + Fn[K];
            AddStr(Names, Fn[K]);
            AddStr(Paths, Full);
          End;
    End;
  End;
End;

Function BinDirFor(N : PNode) : AnsiString;
Begin
  If GlobalMode And (N^.Parent = RootNode) Then
  Begin
    If IS_OS2 Then Result := GlobalPrefix Else Result := PathJoin(GlobalPrefix, 'bin');
  End
  Else If N^.Parent^.IsRoot Then Result := PathJoin(PathJoin(NodeDirOf(N^.Parent), 'node_modules'), '.bin')
  Else Result := PathJoin(PathJoin(NodeDirOf(N^.Parent), 'node_modules'), '.bin');
End;

{ interpreteur designe par la ligne #! d'un script }
Function ShebangProg(Const Path : AnsiString; Var Args : AnsiString) : AnsiString;
Var T, L : AnsiString; K : LongInt; W : TStrArr;
Begin
  Result := '';
  Args := '';
  If Not FileRead(Path, T) Then Exit;
  If Not StartsWith(T, '#!') Then Exit;
  K := Pos(#10, T);
  If K = 0 Then K := Length(T) + 1;
  L := TrimS(ReplaceAll(Copy(T, 3, K - 3), #13, ''));
  W := SplitWords(L);
  If Length(W) = 0 Then Exit;
  K := 0;
  If BaseName(W[0]) = 'env' Then
  Begin
    K := 1;
    While (K <= High(W)) And StartsWith(W[K], '-') Do Inc(K);
  End;
  If K > High(W) Then Exit;
  Result := BaseName(W[K]);
  Args := '';
  For K := K + 1 To High(W) Do Args := Args + ' ' + W[K];
End;

Function NodeCmdName : AnsiString;
Begin
  If IS_OS2 Then
  Begin
    If FileExists('C:\NODE.EXE') Then Result := 'C:\NODE.EXE' Else Result := 'node';
  End
  Else Result := 'node';
End;

{ ecrit les lanceurs d'un executable (OS2-Zero) : NOM.cmd et NOM (sh) }
Procedure WriteShims(Const BinDir, Name, Target : AnsiString);
Var Prog, Args, Cmd, Sh, ProgSh : AnsiString;
Begin
  Prog := ShebangProg(Target, Args);
  If (Prog = '') Or (Prog = 'node') Or (Prog = 'nodejs') Then
  Begin
    Prog := NodeCmdName;
    ProgSh := 'node';
  End
  Else If (Prog = 'sh') Or (Prog = 'bash') Then
  Begin
    Prog := 'C:\BASH.EXE';
    ProgSh := 'sh';
  End
  Else ProgSh := Prog;
  MakeDirs(BinDir);
  Cmd := '@ECHO OFF' + #13#10 + Prog + Args + ' "' + Target + '" %1 %2 %3 %4 %5 %6 %7 %8 %9' + #13#10;
  FileWrite(PathJoin(BinDir, Name + '.cmd'), Cmd);
  Sh := '#!/bin/sh' + #10 + '# Zero Node.js : lanceur de ' + Name + #10 +
    'exec ' + ProgSh + Args + ' "' + ReplaceChar(Target, '\', '/') + '" "$@"' + #10;
  FileWrite(PathJoin(BinDir, Name), Sh);
End;

Procedure LinkBin(Const BinDir, Name, Target : AnsiString);
Var L : AnsiString;
Begin
  MakeDirs(BinDir);
  If IS_OS2 Then WriteShims(BinDir, Name, Target)
  Else
  Begin
    L := PathJoin(BinDir, Name);
    RemoveFile(L);
    MakeSymlink(RelPath(BinDir, Target), L);
    MakeExecutable(Target);
  End;
End;

Procedure UnlinkBin(Const BinDir, Name : AnsiString);
Begin
  RemoveFile(PathJoin(BinDir, Name));
  If IS_OS2 Then
  Begin
    RemoveFile(PathJoin(BinDir, Name + '.cmd'));
    RemoveFile(PathJoin(BinDir, Name + '.ps1'));
  End;
End;

Procedure LinkNodeBins(N : PNode);
Var Names, Paths : TStrArr; K : LongInt; Dir, BD : AnsiString;
Begin
  If Not CfgBool('bin-links') Then Exit;
  If N^.Parent = Nil Then Exit;
  BinsOf(N, Names, Paths);
  If Length(Names) = 0 Then Exit;
  Dir := NodeDirOf(N);
  If N^.IsLink And (N^.LinkPath <> '') And Not IS_OS2 Then Dir := N^.LinkPath;
  BD := BinDirFor(N);
  For K := 0 To High(Names) Do
    LinkBin(BD, Names[K], NormPath(PathJoin(Dir, ToNative(Paths[K]))));
End;

Procedure UnlinkPkgBins(Pkg : PJ; Const Loc : AnsiString);
Var Tmp : TNode; Names, Paths : TStrArr; K : LongInt; BD, ParLoc : AnsiString; P : LongInt;
Begin
  FillChar(Tmp, SizeOf(Tmp), 0);
  Tmp.Pkg := Pkg;
  Tmp.Name := JS(Pkg, 'name');
  BinsOf(@Tmp, Names, Paths);
  If Length(Names) = 0 Then Exit;
  P := Length(Loc);
  While (P > 0) And (Copy(Loc, P, 13) <> 'node_modules/') Do Dec(P);
  ParLoc := Copy(Loc, 1, P + 11);
  If GlobalMode And (P = 1) Then
  Begin
    If IS_OS2 Then BD := GlobalPrefix Else BD := PathJoin(GlobalPrefix, 'bin');
  End
  Else BD := PathJoin(PathResolve(LocalPrefix, ToNative(ParLoc)), '.bin');
  For K := 0 To High(Names) Do UnlinkBin(BD, Names[K]);
End;

{ ---- scripts ---- }

Procedure EnvPush(Const Name, Value : AnsiString);
Begin
  AddStr(EnvSaveN, Name);
  If HasEnvVar(Name) Then AddStr(EnvSaveV, #1 + GetEnvVar(Name)) Else AddStr(EnvSaveV, '');
  SetEnvVar(Name, Value);
End;

Procedure EnvPopAll;
Var K : LongInt;
Begin
  For K := High(EnvSaveN) DownTo 0 Do
    If EnvSaveV[K] = '' Then SetEnvVar(EnvSaveN[K], '')
    Else SetEnvVar(EnvSaveN[K], Copy(EnvSaveV[K], 2, Length(EnvSaveV[K])));
  SetLength(EnvSaveN, 0);
  SetLength(EnvSaveV, 0);
End;

{ PATH d'un script : Pre (liste terminee par le separateur) devant le PATH ;
  OS2-Zero : une variable ne depasse pas 255 caracteres, on retire alors
  les derniers elements de Pre (les dossiers ancetres) plutot que le PATH }
Function FitPath(Const Pre : AnsiString) : AnsiString;
Var P, Sep : AnsiString; K : LongInt;
Begin
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  P := Pre;
  Result := P + GetEnvVar('PATH');
  If Not IS_OS2 Then Exit;
  While (Length(Result) > 250) And (P <> '') Do
  Begin
    K := Length(P) - 1;
    While (K > 0) And (P[K] <> Sep) Do Dec(K);
    P := Copy(P, 1, K);
    Result := P + GetEnvVar('PATH');
  End;
  If Length(Result) > 250 Then Result := Copy(Result, 1, 250);
End;

{ tous les node_modules/.bin des ancetres, puis le dossier de node (chaque
  element suivi du separateur) }
Function ScriptPathPre(Const Dir : AnsiString) : AnsiString;
Var D, P, Sep : AnsiString;
Begin
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  Result := '';
  D := Dir;
  Repeat
    If DirExists(PathJoin(PathJoin(D, 'node_modules'), '.bin')) Or (D = Dir) Then
      Result := Result + PathJoin(PathJoin(D, 'node_modules'), '.bin') + Sep;
    P := DirName(D);
    If (P = D) Or (P = '') Then Break;
    D := P;
  Until False;
  If DirName(NodeExe) <> '' Then Result := Result + DirName(NodeExe) + Sep;
End;

Function ScriptPath(Const Dir : AnsiString) : AnsiString;
Begin
  Result := FitPath(ScriptPathPre(Dir));
End;

{ la commande a-t-elle une syntaxe de sh evidente ? }
Function LooksLikeSh(Const C : AnsiString) : Boolean;
Var W : TStrArr; F : AnsiString;
Begin
  Result := (Pos('&&', C) > 0) Or (Pos('||', C) > 0) Or (Pos('$', C) > 0) Or (Pos('''', C) > 0) Or
    (Pos('`', C) > 0) Or (Pos(';', C) > 0) Or (Pos('2>', C) > 0) Or (Pos('/dev/null', C) > 0);
  If Result Then Exit;
  W := SplitWords(C);
  If Length(W) = 0 Then Exit;
  F := W[0];
  Result := (F = 'rm') Or (F = 'cp') Or (F = 'mv') Or (F = 'export') Or (F = 'cat') Or (F = 'ls') Or
    (F = 'test') Or (F = '[') Or (F = 'true') Or (F = 'false') Or (F = 'sh') Or (F = 'touch') Or
    (F = 'grep') Or (F = 'sed') Or (F = 'printf') Or (F = 'env') Or ((F = 'mkdir') And (Pos('-p', C) > 0));
End;

Function ScriptShellFor(Const C : AnsiString; Var Flag : AnsiString) : AnsiString;
Var S : AnsiString;
Begin
  S := CfgGet('script-shell');
  If IS_OS2 Then
  Begin
    If S = '' Then
    Begin
      If LooksLikeSh(C) And FileExists('C:\BASH.EXE') Then S := 'C:\BASH.EXE'
      Else
      Begin
        S := GetEnvVar('COMSPEC');
        If S = '' Then S := 'C:\CMD.EXE';
      End;
    End
    Else If (LowerS(S) = 'bash') Or (LowerS(S) = 'sh') Then S := 'C:\BASH.EXE';
    If Pos('BASH', UpperS(S)) > 0 Then Flag := '-c' Else Flag := '/C';
  End
  Else
  Begin
    If S = '' Then S := 'sh';
    Flag := '-c';
  End;
  Result := S;
End;

{ variables npm_package_* (les champs simples du package.json) }
Procedure PushPkgEnv(P : PJ; Const Prefix : AnsiString; Depth : LongInt);
Var K : LongInt; V : PJ; Nm : AnsiString;
Begin
  If (P = Nil) Or (P^.K <> JOBJ) Then Exit;
  For K := 0 To P^.N - 1 Do
  Begin
    V := P^.Vals[K];
    Nm := Prefix + ReplaceChar(ReplaceChar(ReplaceChar(P^.Keys[K], '-', '_'), '/', '_'), '@', '_');
    If (V^.K = JSTR) Or (V^.K = JNUM) Then
    Begin
      If IS_OS2 And (Length(V^.S) > 200) Then Continue;
      EnvPush(Nm, V^.S);
    End
    Else If (V^.K = JTRUE) Then EnvPush(Nm, 'true')
    Else If (V^.K = JOBJ) And (Depth < 1) And Not IS_OS2 Then PushPkgEnv(V, Nm + '_', Depth + 1);
  End;
End;

Var
  ScriptExtraPath : AnsiString;   { dossiers ajoutes devant le PATH (npm exec) }

{ execute un script ; Banner : affiche "> nom@version evenement" ;
  Capture : sortie dans un fichier (scripts des dependances) ; rend le code }
Function RunOneScript(Const Dir : AnsiString; Pkg : PJ; Const Event, Cmd0 : AnsiString; Const Extra : TStrArr;
  Banner, Capture : Boolean) : LongInt;
Var Cmd, Sh, Flag, Out, Tmp, Txt : AnsiString; K : LongInt; A : TStrArr;
Begin
  Cmd := Cmd0;
  For K := 0 To High(Extra) Do Cmd := Cmd + ' ' + QuoteArg(Extra[K]);
  If Banner And (LogLevel > 0) And Not CfgBool('json') Then
  Begin
    Out := #10 + '> ' + JS(Pkg, 'name');
    If JS(Pkg, 'version') <> '' Then Out := Out + '@' + JS(Pkg, 'version');
    Out := Out + ' ' + Event + #10 + '> ' + Cmd + #10;
    If IS_OS2 Then Out := ReplaceAll(Out, #10, #13#10);
    OutText(1, Out + #10);
  End;
  Inc(ScriptsRun);
  LogInfo('run ' + JS(Pkg, 'name') + '@' + JS(Pkg, 'version') + ' ' + Event + ' ' + Dir + ' ' + Cmd);
  SetLength(EnvSaveN, 0);
  SetLength(EnvSaveV, 0);
  EnvPush('PATH', FitPath(ScriptExtraPath + ScriptPathPre(Dir)));
  EnvPush('npm_lifecycle_event', Event);
  EnvPush('npm_lifecycle_script', Copy(Cmd0, 1, 200));
  EnvPush('npm_package_json', PathJoin(Dir, 'package.json'));
  EnvPush('npm_node_execpath', NodeExe);
  EnvPush('NODE', NodeExe);
  EnvPush('npm_execpath', ExePath);
  EnvPush('npm_command', NpmCmdName);
  EnvPush('INIT_CWD', GetCwd);
  EnvPush('npm_config_user_agent', CfgGet('user-agent'));
  EnvPush('npm_config_node_gyp', '');
  EnvPush('COLOR', '0');
  If IS_OS2 Then
  Begin
    EnvPush('npm_package_name', JS(Pkg, 'name'));
    EnvPush('npm_package_version', JS(Pkg, 'version'));
    EnvPush('npm_config_registry', CfgGet('registry'));
    If CfgBool('global') Then EnvPush('npm_config_global', 'true');
  End
  Else
  Begin
    EnvPush('npm_config_cache', CacheDir);
    EnvPush('npm_config_globalconfig', CfgGet('globalconfig'));
    EnvPush('npm_config_userconfig', CfgGet('userconfig'));
    EnvPush('npm_config_prefix', GlobalPrefix);
    EnvPush('npm_config_local_prefix', LocalPrefix);
    EnvPush('npm_config_registry', CfgGet('registry'));
    EnvPush('npm_config_noproxy', JoinStr(CfgList('noproxy'), ','));
    EnvPush('EDITOR', CfgGet('editor'));
    For K := 0 To High(Cfg[L_CLI].Keys) Do
      If (Pos(':', Cfg[L_CLI].Keys[K]) = 0) And (Cfg[L_CLI].Keys[K] <> '') Then
        EnvPush('npm_config_' + ReplaceChar(Cfg[L_CLI].Keys[K], '-', '_'), ReplaceAll(Cfg[L_CLI].Vals[K], #1, #10));
    PushPkgEnv(Pkg, 'npm_package_', 0);
  End;
  Sh := ScriptShellFor(Cmd, Flag);
  Tmp := '';
  If Capture And Not CfgBool('foreground-scripts') Then
    Tmp := PathJoin(ZCacheDir, 'S' + IStr(ProcessId) + '.out');
  If Tmp <> '' Then MakeDirs(DirName(Tmp));
{$IFDEF OS2PC}
  Result := RunCmdLine(Sh + ' ' + Flag + ' ' + Cmd, Dir, Tmp);
  K := 0;
  SetLength(A, 0);
{$ELSE}
  SetLength(A, 3);
  A[0] := Sh;
  A[1] := Flag;
  A[2] := Cmd;
  Result := SpawnWait(A, Dir, Tmp, '');
{$ENDIF}
  EnvPopAll;
  If Tmp <> '' Then
  Begin
    If (Result <> 0) And FileRead(Tmp, Txt) Then OutText(2, Txt);
    RemoveFile(Tmp);
  End;
  If Result < 0 Then Result := 1;
End;

{ script du cycle de vie d'un paquet installe (s'il existe) }
Function RunPkgScript(N : PNode; Const Event : AnsiString; Banner : Boolean) : LongInt;
Var S : PJ; C : AnsiString; None : TStrArr; Dir, Fl : AnsiString;
Begin
  Result := 0;
  If CfgBool('ignore-scripts') Then Exit;
  Dir := NodeDirOf(N);
  If Not N^.IsRoot And (N^.Mark <> -7) And FileExists(PathJoin(Dir, 'package.json')) Then MergeExtractedPkg(N);
  S := JGet(N^.Pkg, 'scripts');
  C := JS(S, Event);
  If (C = '') And (Event = 'install') And Not N^.IsRoot And FileExists(PathJoin(Dir, 'binding.gyp')) And
     Not JHas(S, 'preinstall') Then
  Begin
    LogWarn('Zero Node.js: ' + PkgName(N) + '@' + N^.Version + ' needs node-gyp (native addon), which is not available; skipping build');
    Exit;
  End;
  If C = '' Then Exit;
  SetLength(None, 0);
  Result := RunOneScript(Dir, N^.Pkg, Event, C, None, Banner, Not N^.IsRoot);
  If (Result <> 0) And Not N^.IsRoot Then
  Begin
    If N^.Optional Then
    Begin
      LogVerbose('reify failed optional dependency ' + Dir);
      Result := 0;
      Exit;
    End;
    TreeErrCode := IStr(Result);
    Fl := '';
    TreeErr := 'path ' + Dir + #10 + 'command failed' + #10 + 'command ' + ScriptShellFor(C, Fl) + ' ' + Fl + ' ' + C;
  End;
End;

{ ---- extraction ---- }

Procedure ClearDirKeepModules(Const Dir : AnsiString);
Var Names : TStrArr; Kinds : TIntArr; K : LongInt;
Begin
  If Not ListDir(Dir, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
  Begin
    If Names[K] = 'node_modules' Then Continue;
    If Kinds[K] = 2 Then RemoveTree(PathJoin(Dir, Names[K])) Else RemoveFile(PathJoin(Dir, Names[K]));
  End;
End;

{ ajoute a l'arbre les paquets regroupes (bundleDependencies) livres dans l'archive }
Procedure LoadBundled(N : PNode);
Var Bd : PJ; Dir : AnsiString; K, Before : LongInt;
Begin
  Bd := JGet(N^.Pkg, 'bundleDependencies');
  If Bd = Nil Then Bd := JGet(N^.Pkg, 'bundledDependencies');
  If Not JTruthy(Bd) Then Exit;
  Dir := PathJoin(NodeDirOf(N), 'node_modules');
  If Not DirExists(Dir) Then Exit;
  Before := Length(AllNodes);
  LoadModulesDir(N, Dir);
  For K := Before To High(AllNodes) Do
  Begin
    AllNodes[K]^.InBundle := True;
    AllNodes[K]^.Resolved := '';
  End;
End;

{ le package.json extrait complete le manifeste du registre (license,
  scripts...) comme le fait npm }
Procedure MergeExtractedPkg(N : PNode);
Var P, S : PJ; K : LongInt; Key, I1, N1 : AnsiString;
Begin
  P := JReadFile(PathJoin(NodeDirOf(N), 'package.json'), I1, N1);
  If P = Nil Then Exit;
  For K := 0 To P^.N - 1 Do
  Begin
    Key := P^.Keys[K];
    If (Key = 'version') Or (Key = 'deprecated') Or (Key = '_hasShrinkwrap') Or (Key = 'dist') Then Continue;
    If (Key = 'name') And (JS(N^.Pkg, 'name') <> '') Then Continue;
    JSet(N^.Pkg, Key, JClone(P^.Vals[K]));
  End;
  S := JGet(P, 'scripts');
  If JHas(S, 'preinstall') Or JHas(S, 'install') Or JHas(S, 'postinstall') Or
     (Not JHas(S, 'install') And FileExists(PathJoin(NodeDirOf(N), 'binding.gyp')) And (JGet(P, 'gypfile') = Nil)) Then
  Begin
    N^.HasInstallScript := True;
    JSet(N^.Pkg, 'hasInstallScript', JBoolV(True));
  End;
  JFree(P);
  N^.Mark := -7;
End;

Function ExtractNode(N : PNode) : Boolean;
Var Dir, Data, T : AnsiString; Ok : Boolean;
Begin
  Result := False;
  Dir := NodeDirOf(N);
  If N^.IsLink Then
  Begin
    RemoveTree(Dir);
    RemoveFile(Dir);
    MakeDirs(DirName(Dir));
    If IS_OS2 Then
    Begin
      { pas de liens symboliques sous OS2-Zero : copie + marque .zlink }
      CopyTree(N^.LinkPath, Dir);
      FileWrite(PathJoin(Dir, '.zlink'), N^.LinkPath + #13#10);
      Result := True;
    End
    Else Result := MakeSymlink(RelPath(DirName(Dir), N^.LinkPath), Dir);
    Exit;
  End;
  Data := N^.TarData;
  If Data = '' Then
  Begin
    If N^.Resolved = '' Then
    Begin
      TreeErrCode := 'ENOTARBALL';
      TreeErr := 'No tarball for ' + N^.Name + '@' + N^.Version;
      Exit;
    End;
    If StartsWith(N^.Resolved, 'file:') Then
    Begin
      If Not FileRead(PathResolve(LocalPrefix, Copy(N^.Resolved, 6, Length(N^.Resolved))), Data) Then
      Begin
        TreeErrCode := 'ENOENT';
        TreeErr := 'ENOENT: no such file or directory, open ''' + Copy(N^.Resolved, 6, Length(N^.Resolved)) + '''';
        Exit;
      End;
    End
    Else If N^.Source = 'git' Then
    Begin
      TreeErrCode := 'ENOGIT';
      TreeErr := 'git dependency needs a fresh resolve: ' + N^.Resolved;
      Exit;
    End
    Else If Not FetchTarball(N^.Resolved, N^.Integrity, '', Data) Then
    Begin
      TreeErrCode := RegErrCode;
      TreeErr := RegErrMsg;
      Exit;
    End;
  End;
  T := GunzipStr(Data, Ok);
  If Not Ok Then T := Data;
  If DirExists(Dir) Then ClearDirKeepModules(Dir);
  MakeDirs(Dir);
  If TarExtractPkg(T, Dir) < 0 Then
  Begin
    TreeErrCode := 'EBADTAR';
    TreeErr := 'invalid tar file for ' + N^.Name + '@' + N^.Version;
    Exit;
  End;
  N^.TarData := '';
  MergeExtractedPkg(N);
  LoadBundled(N);
  Result := True;
End;

Var
  ReifyLocs : TStrArr;            { emplacement de chaque ligne de ReifyLines }

Procedure AddReifyLine(Const S, Loc : AnsiString);
Begin
  AddStr(ReifyLines, S);
  AddStr(ReifyLocs, Loc);
End;

{ emplacement du dossier node_modules parent ('' : la racine) }
Function ParentLocOf(Const Loc : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(Loc) - 13;
  While (K > 0) And (Copy(Loc, K, 14) <> '/node_modules/') Do Dec(K);
  If K > 0 Then Result := Copy(Loc, 1, K - 1) Else Result := '';
End;

{ nom du paquet a cet emplacement (apres le dernier node_modules/) }
Function NameOfLoc(Const Loc : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(Loc) - 12;
  While (K > 0) And (Copy(Loc, K, 13) <> 'node_modules/') Do Dec(K);
  If K > 0 Then Result := Copy(Loc, K + 13, Length(Loc)) Else Result := BaseName(Loc);
End;

{ ordre des lignes de reify-output : parcours en profondeur de l'arbre des
  differences d'arborist (diff.js), dont les enfants sont ceux de l'arbre
  reel puis ceux de l'arbre ideal, pris en pile (donc a l'envers) }
Procedure OrderReifyLines;
Var Out, OutLocs, Done : TStrArr;
  Procedure Walk(Const PLoc : AnsiString);
  Var Kids : TStrArr; K, I : LongInt; P : PNode;
  Begin
    SetLength(Kids, 0);
    For K := 0 To High(ActList) Do
      If (ParentLocOf(ActList[K].Loc) = PLoc) And (IndexStr(Kids, ActList[K].Loc) < 0) Then AddStr(Kids, ActList[K].Loc);
    If PLoc = '' Then P := RootNode Else P := NodeByLoc(PLoc);
    If P <> Nil Then
      For K := 0 To High(P^.Children) Do
        If Not P^.Children[K]^.Gone And (IndexStr(Kids, P^.Children[K]^.Loc) < 0) Then AddStr(Kids, P^.Children[K]^.Loc);
    For K := High(Kids) DownTo 0 Do
    Begin
      If IndexStr(Done, Kids[K]) >= 0 Then Continue;
      AddStr(Done, Kids[K]);
      For I := 0 To High(ReifyLocs) Do
        If ReifyLocs[I] = Kids[K] Then
        Begin
          AddStr(Out, ReifyLines[I]);
          AddStr(OutLocs, ReifyLocs[I]);
        End;
      Walk(Kids[K]);
    End;
  End;
Var K : LongInt;
Begin
  SetLength(Out, 0);
  SetLength(OutLocs, 0);
  SetLength(Done, 0);
  Walk('');
  { ce qui n'a pas ete rencontre (liens hors de node_modules...) a la fin }
  For K := 0 To High(ReifyLines) Do
    If IndexStr(OutLocs, ReifyLocs[K]) < 0 Then
    Begin
      AddStr(Out, ReifyLines[K]);
      AddStr(OutLocs, ReifyLocs[K]);
    End;
  ReifyLines := Out;
  ReifyLocs := OutLocs;
End;

{ applique l'arbre ideal sur le disque ; Diff pour l'affichage }
Function Reify(DryRun : Boolean) : Boolean;
Var Nodes, Todo : TNodeArr; K, J, I : LongInt; N : PNode; Need : Boolean; Locs : TStrArr; Ev : AnsiString;
    Rm : TStrArr; RmDepth : TIntArr; Dirs : AnsiString;
Begin
  Result := True;
  NAdded := 0; NRemoved := 0; NChanged := 0;
  SetLength(ReifyLines, 0);
  SetLength(ReifyLocs, 0);
  Nodes := LiveNodes;
  SetLength(Todo, 0);
  SetLength(Locs, 0);
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    If N^.InBundle Then Continue;
    If Not OnDisk(N) Then
    Begin
      { comme npm : en --dry-run, le controle de plateforme n'a pas lieu et }
      { les paquets optionnels d'autres plateformes paraissent "ajoutes"   }
      If Not (DryRun And N^.Failed) Then Continue;
      N^.Failed := False;
      Need := OnDisk(N);
      N^.Failed := True;
      If Not Need Then Continue;
    End;
    AddStr(Locs, N^.Loc);
    J := ActualIdx(N^.Loc);
    Need := False;
    If J < 0 Then
    Begin
      Need := True;
      Inc(NAdded);
      AddReifyLine('add ' + N^.Name + ' ' + N^.Version, N^.Loc);
    End
    Else If (ActList[J].Version <> N^.Version) Or (ActList[J].IsLink <> N^.IsLink) Or
      ((N^.Resolved <> '') And (ActList[J].Resolved <> '') And (ActList[J].Resolved <> N^.Resolved) And (N^.Source <> 'registry')) Then
    Begin
      Need := True;
      Inc(NChanged);
      AddReifyLine('change ' + N^.Name + ' ' + ActList[J].Version + ' => ' + N^.Version, N^.Loc);
      UnlinkPkgBins(ActList[J].Pkg, ActList[J].Loc);
    End
    Else If N^.Fresh And (N^.TarData <> '') Then Need := True;
    If Need Then
    Begin
      N^.Fresh := True;
      SetLength(Todo, Length(Todo) + 1);
      Todo[High(Todo)] := N;
    End
    Else N^.Fresh := False;
  End;
  { a retirer : dans node_modules mais plus dans l'arbre (ou omis) }
  SetLength(Rm, 0);
  SetLength(RmDepth, 0);
  For K := 0 To High(ActList) Do
    If IndexStr(Locs, ActList[K].Loc) < 0 Then
    Begin
      { un noeud regroupe dans un paquet garde reste }
      N := NodeByLoc(ActList[K].Loc);
      If (N <> Nil) And N^.InBundle Then Continue;
      Inc(NRemoved);
      AddReifyLine('remove ' + NameOfLoc(ActList[K].Loc) + ' ' + ActList[K].Version, ActList[K].Loc);
      AddStr(Rm, ActList[K].Loc);
    End;
  OrderReifyLines;
  If DryRun Then Exit;
  { retraits : les plus profonds d'abord }
  For K := High(Rm) DownTo 0 Do
  Begin
    I := ActualIdx(Rm[K]);
    If I >= 0 Then UnlinkPkgBins(ActList[I].Pkg, Rm[K]);
    Dirs := PathResolve(LocalPrefix, ToNative(Rm[K]));
    If (I >= 0) And ActList[I].IsLink And Not IS_OS2 Then RemoveFile(Dirs) Else RemoveTree(Dirs);
    { dossier de portee vide (@scope) }
    If StartsWith(BaseName(DirName(Dirs)), '@') Then RemoveDir(DirName(Dirs));
  End;
  { ajouts et changements : parents d'abord }
  For K := 1 To High(Todo) Do
  Begin
    J := K;
    While (J > 0) And (NodeDepth(Todo[J - 1]) > NodeDepth(Todo[J])) Do
    Begin
      N := Todo[J]; Todo[J] := Todo[J - 1]; Todo[J - 1] := N;
      Dec(J);
    End;
  End;
  For K := 0 To High(Todo) Do
  Begin
    If StdErrIsTTY And (LogLevel >= 3) And Not IS_OS2 And CfgBool('progress') Then
      OutRaw(2, #13 + PadR(Copy('reify:' + Todo[K]^.Name, 1, 70), 72) + #13);
    If Not ExtractNode(Todo[K]) Then
    Begin
      If Todo[K]^.Optional Then
      Begin
        Todo[K]^.Failed := True;
        TreeErrCode := '';
        Continue;
      End;
      Result := False;
      If StdErrIsTTY And Not IS_OS2 Then OutRaw(2, #13 + PadR('', 72) + #13);
      Exit;
    End;
  End;
  If StdErrIsTTY And (LogLevel >= 3) And Not IS_OS2 And CfgBool('progress') And (Length(Todo) > 0) Then
    OutRaw(2, #13 + PadR('', 72) + #13);
  { executables : tous les noeuds sur le disque (les nouveaux d'abord) }
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
    If OnDisk(Nodes[K]) And (Nodes[K]^.Fresh Or Not CfgBool('zero-fast-bins')) Then LinkNodeBins(Nodes[K]);
  { scripts des dependances : preinstall, install, postinstall (les plus profonds d'abord) }
  If Not CfgBool('ignore-scripts') Then
    For I := 0 To 2 Do
    Begin
      Case I Of
        0 : Ev := 'preinstall';
        1 : Ev := 'install';
      Else Ev := 'postinstall';
      End;
      For K := High(Todo) DownTo 0 Do
        If Not Todo[K]^.Failed And Not Todo[K]^.IsLink Then
          If RunPkgScript(Todo[K], Ev, False) <> 0 Then
          Begin
            Result := False;
            Exit;
          End;
    End;
End;

{ verrou cache node_modules/.package-lock.json }
Procedure WriteHiddenLock;
Var L : PJ; Dir : AnsiString; Nodes : TNodeArr; K : LongInt; Any : Boolean;
Begin
  { npm n'ecrit pas de verrou cache dans le dossier global }
  If GlobalMode Then Exit;
  Dir := PathJoin(LocalPrefix, 'node_modules');
  Nodes := LiveNodes;
  Any := False;
  For K := 0 To High(Nodes) Do
    If OnDisk(Nodes[K]) Then Any := True;
  If Not Any Then
  Begin
    RemoveFile(PathJoin(Dir, '.package-lock.json'));
    Exit;
  End;
  { les noeuds omis ne sont pas sur le disque : retirer temporairement }
  For K := 0 To High(Nodes) Do
    If Not Nodes[K]^.IsRoot And (Nodes[K]^.Parent <> Nil) And Not OnDisk(Nodes[K]) And Not Nodes[K]^.InBundle Then
      Nodes[K]^.Gone := True;
  L := BuildLock(True);
  For K := 0 To High(Nodes) Do Nodes[K]^.Gone := False;
  MakeDirs(Dir);
  FileWrite(PathJoin(Dir, '.package-lock.json'), LockText(L, '  '));
  JFree(L);
End;
{ ==================================================================== }
{ Partie 14 - Commandes (1) : install, ci, uninstall, update, dedupe,   }
{   prune, link, rebuild, ls, outdated, explain, fund, audit            }
{ ==================================================================== }

Var
  RootInd, RootNl : AnsiString;     { indentation et fin de ligne du package.json }
  RootPkgText : AnsiString;         { texte lu (pour savoir s'il a change) }
  HadPkgJson : Boolean;
  UnicodeOut : Boolean;
  AuditVulns : PJ;                  { resultat de l'audit (nom -> avis) }
  AuditTotal : LongInt;
  AuditSev : Array[0..4] Of LongInt; { info low moderate high critical }

Procedure UsageError(Const Cmd, Msg : AnsiString); Forward;
Function CmdUsage(Const Cmd : AnsiString) : AnsiString; Forward;
Function OpenUrl(Const U : AnsiString) : Boolean; Forward;

Function GlobalModulesDir : AnsiString;
Begin
  If IS_OS2 Then Result := PathJoin(GlobalPrefix, 'node_modules')
  Else Result := PathJoin(PathJoin(GlobalPrefix, 'lib'), 'node_modules');
End;

Function GlobalBinDir : AnsiString;
Begin
  If IS_OS2 Then Result := GlobalPrefix Else Result := PathJoin(GlobalPrefix, 'bin');
End;

Procedure ApplyOmit;
Var Om, Inc : TStrArr;
Begin
  Om := CfgList('omit');
  Inc := CfgList('include');
  If (Length(Om) = 0) And (GetEnvVar('NODE_ENV') = 'production') Then AddStr(Om, 'dev');
  If CfgBool('production') Or (CfgGet('only') = 'prod') Or (CfgGet('only') = 'production') Then AddStr(Om, 'dev');
  If (CfgGet('also') = 'dev') Or CfgBool('dev') Then AddStr(Inc, 'dev');
  If (CfgWhere('optional') = L_CLI) And Not CfgBool('optional') Then AddStr(Om, 'optional');
  OmitDev := (IndexStr(Om, 'dev') >= 0) And (IndexStr(Inc, 'dev') < 0);
  OmitOptional := (IndexStr(Om, 'optional') >= 0) And (IndexStr(Inc, 'optional') < 0);
  OmitPeer := (IndexStr(Om, 'peer') >= 0) And (IndexStr(Inc, 'peer') < 0);
End;

Procedure TreeOptions;
Begin
  LegacyPeers := CfgBool('legacy-peer-deps');
  StrictPeers := CfgBool('strict-peer-deps');
  InstallStrategy := CfgGet('install-strategy');
  If CfgBool('global-style') Then InstallStrategy := 'shallow';
  If CfgBool('legacy-bundling') Then InstallStrategy := 'nested';
  If IS_OS2 Then
  Begin
    PlatformOs := 'win32';
    PlatformCpu := 'ia32';
  End
  Else
  Begin
    PlatformOs := 'linux';
    PlatformCpu := 'x64';
  End;
  If CfgGet('os') <> '' Then PlatformOs := CfgGet('os');
  If CfgGet('cpu') <> '' Then PlatformCpu := CfgGet('cpu');
  ApplyOmit;
End;

{ package.json de la racine (Nil s'il manque) }
Function ReadProjectPkg : PJ;
Begin
  RootPkgText := '';
  HadPkgJson := FileRead(PathJoin(LocalPrefix, 'package.json'), RootPkgText);
  Result := Nil;
  If Not HadPkgJson Then Exit;
  Result := JReadFile(PathJoin(LocalPrefix, 'package.json'), RootInd, RootNl);
End;

Procedure FailNoPkgJson;
Var P : AnsiString;
Begin
  P := PathJoin(LocalPrefix, 'package.json');
  LogError('code ENOENT');
  LogError('syscall open');
  LogError('path ' + P);
  LogError('errno -2');
  LogError('enoent Could not read package.json: Error: ENOENT: no such file or directory, open ''' + P + '''');
  LogError('enoent This is related to npm not being able to find a file.');
  LogError('enoent');
  LogFinalLine;
  ExitCodeV := 254;
End;

Procedure FailJsonParse(Const Path : AnsiString);
Begin
  LogError('code EJSONPARSE');
  LogError('path ' + Path);
  LogError('JSON.parse ' + JErr);
  LogError('JSON.parse Failed to parse JSON data.');
  LogError('JSON.parse Note: package.json must be actual JSON, not just JavaScript.');
  LogFinalLine;
  ExitCodeV := 1;
End;

Var
  ImplicitTag : TStrArr;        { x@latest venus de "npm install x" }

Procedure ReportTreeErr;
Var Lines : TStrArr; K : LongInt;
Begin
  If (TreeErrCode = 'E404') Or (TreeErrCode = 'ETARGET') Or (TreeErrCode = 'ENOTFOUND') Or (TreeErrCode = 'ECONNREFUSED') Or
     (TreeErrCode = 'ECONNRESET') Or (TreeErrCode = 'ETIMEDOUT') Or (TreeErrCode = 'E401') Or (TreeErrCode = 'E403') Or
     (TreeErrCode = 'E500') Then
  Begin
    RegErrCode := TreeErrCode;
    Lines := SplitStr(TreeErr, #10);
    If TreeErrCode = 'E404' Then
    Begin
      RegErrMsg := Copy(Lines[0], 5, Length(Lines[0]));
      If (Length(Lines) > 1) And (IndexStr(ImplicitTag, Lines[1]) >= 0) Then
        Lines[1] := Copy(Lines[1], 1, Length(Lines[1]) - Length(CfgGet('tag'))) + '*';
      If Length(Lines) > 1 Then ReportRegErr(Lines[1]) Else ReportRegErr('');
    End
    Else
    Begin
      RegErrMsg := TreeErr;
      ReportRegErr('');
    End;
    Exit;
  End;
  If TreeErrCode <> '' Then LogError('code ' + TreeErrCode);
  Lines := SplitStr(TreeErr, #10);
  For K := 0 To High(Lines) Do LogError(Lines[K]);
  LogFinalLine;
  ExitCodeV := 1;
  If (TreeErrCode <> '') And (TreeErrCode[1] In ['0'..'9']) Then ExitCodeV := StrToIntDef(TreeErrCode, 1);
End;

{ type de dependance ou enregistrer un paquet }
Function SaveTypeFor(Root : PJ; Const Name : AnsiString) : AnsiString;
Begin
  If CfgBool('save-dev') Then Result := 'devDependencies'
  Else If CfgBool('save-optional') Then Result := 'optionalDependencies'
  Else If CfgBool('save-peer') Then Result := 'peerDependencies'
  Else If CfgBool('save-prod') Then Result := 'dependencies'
  Else If JHas(JGet(Root, 'devDependencies'), Name) Then Result := 'devDependencies'
  Else If JHas(JGet(Root, 'optionalDependencies'), Name) Then Result := 'optionalDependencies'
  Else If JHas(JGet(Root, 'peerDependencies'), Name) Then Result := 'peerDependencies'
  Else Result := 'dependencies';
End;

Procedure RemoveDepEverywhere(Root : PJ; Const Name : AnsiString; Const Except_ : AnsiString);
Const
  Ts : Array[0..3] Of String[24] = ('dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies');
Var K : LongInt; O : PJ;
Begin
  For K := 0 To 3 Do
  Begin
    If Ts[K] = Except_ Then Continue;
    O := JGet(Root, Ts[K]);
    If JIsObj(O) Then
    Begin
      JDel(O, Name);
      If (O^.N = 0) Then JDel(Root, Ts[K]);
    End;
  End;
End;

{ la plage ^x.y.z est-elle incluse dans Rng ? (subset approche) }
Function PrefixSubset(Const Ver, Pfx, Rng : AnsiString) : Boolean;
Var V : TSemVer; Hi : AnsiString;
Begin
  Result := False;
  If Not Satisfies(Ver, Rng) Then Exit;
  V := SvParse(Ver);
  If Pfx = '^' Then
  Begin
    If V.Major > 0 Then Hi := IStr(V.Major) + '.999999.999999'
    Else If V.Minor > 0 Then Hi := '0.' + IStr(V.Minor) + '.999999'
    Else Hi := Ver;
  End
  Else If Pfx = '~' Then Hi := IStr(V.Major) + '.' + IStr(V.Minor) + '.999999'
  Else Hi := Ver;
  Result := Satisfies(Hi, Rng);
End;

{ specification enregistree dans package.json pour un paquet installe }
Function SaveSpecFor(Const Sp : TSpec; N : PNode) : AnsiString;
Var Pfx, Rng, Sub : AnsiString;
Begin
  Result := Sp.RawSpec;
  If N = Nil Then Exit;
  If (Sp.Typ = 'directory') Or (Sp.Typ = 'file') Or (Sp.Typ = 'git') Then
  Begin
    If Sp.SaveSpec <> '' Then Result := Sp.SaveSpec;
    Exit;
  End;
  If Sp.Typ = 'remote' Then
  Begin
    Result := Sp.FetchSpec;
    Exit;
  End;
  Pfx := CfgGet('save-prefix');
  If CfgBool('save-exact') Then Pfx := '';
  Rng := Sp.FetchSpec;
  If Sp.Typ = 'alias' Then Rng := Sp.SubFetch;
  If Pfx + N^.Version <> '' Then
  Begin
    If (Sp.Typ = 'alias') Then Sub := Sp.SubTyp Else Sub := Sp.Typ;
    If (Sub <> 'range') Or (Rng = '*') Or (Rng = '') Or PrefixSubset(N^.Version, Pfx, Rng) Then Rng := Pfx + N^.Version;
  End;
  If Sp.Typ = 'alias' Then Result := 'npm:' + Sp.SubName + '@' + Rng
  Else Result := Rng;
End;

{ ---- audit ---- }

Function SevIdx(Const S : AnsiString) : LongInt;
Begin
  If S = 'info' Then Result := 0
  Else If S = 'low' Then Result := 1
  Else If S = 'moderate' Then Result := 2
  Else If S = 'high' Then Result := 3
  Else If S = 'critical' Then Result := 4
  Else Result := 2;
End;

{ POST /-/npm/v1/security/advisories/bulk ; rend False si l'audit echoue }
Function RunAudit(Quiet : Boolean) : Boolean;
Var Body, M, Arr, R0, Adv, A, V : PJ; Nodes : TNodeArr; K, J, I, Best : LongInt; Url : AnsiString; R : THttpResp; H : TStrArr;
    Nm : AnsiString;
Begin
  Result := False;
  AuditTotal := 0;
  For K := 0 To 4 Do AuditSev[K] := 0;
  If AuditVulns <> Nil Then JFree(AuditVulns);
  AuditVulns := JObjV;
  Body := JObjV;
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    If Nodes[K]^.IsRoot Or Nodes[K]^.IsLink Or (Nodes[K]^.Version = '') Then Continue;
    If Not OnDisk(Nodes[K]) And (Nodes[K]^.Parent <> Nil) Then Continue;
    Nm := PkgName(Nodes[K]);
    Arr := JGet(Body, Nm);
    If Arr = Nil Then
    Begin
      Arr := JArrV;
      JSet(Body, Nm, Arr);
    End;
    For J := 0 To Arr^.N - 1 Do
      If JText(Arr^.Vals[J]) = Nodes[K]^.Version Then Arr := Nil;
    If Arr <> Nil Then JAdd(Arr, JStrV(Nodes[K]^.Version));
  End;
  If Body^.N = 0 Then
  Begin
    JFree(Body);
    Result := True;
    Exit;
  End;
  Url := CfgGet('registry');
  If Not EndsWith(Url, '/') Then Url := Url + '/';
  Url := Url + '-/npm/v1/security/advisories/bulk';
  H := RegHeaders(Url, 'application/json');
  AddStr(H, 'Content-Type: application/json');
  R := HttpDo('POST', Url, H, JStringify(Body, ''));
  JFree(Body);
  If (R.ErrCode <> '') Or (R.Status <> 200) Then
  Begin
    If Not Quiet Then LogWarn('audit ' + IStr(R.Status) + ' ' + R.Err);
    Exit;
  End;
  R0 := JParse(R.Body);
  If Not JIsObj(R0) Then Exit;
  For K := 0 To R0^.N - 1 Do
  Begin
    Arr := R0^.Vals[K];
    If (Arr = Nil) Or (Arr^.K <> JARR) Then Continue;
    Best := -1;
    M := JArrV;
    For J := 0 To Arr^.N - 1 Do
    Begin
      Adv := Arr^.Vals[J];
      { une version installee est-elle touchee ? }
      For I := 0 To High(Nodes) Do
        If (PkgName(Nodes[I]) = R0^.Keys[K]) And Satisfies(Nodes[I]^.Version, JS(Adv, 'vulnerable_versions')) Then
        Begin
          A := JClone(Adv);
          JSetS(A, 'name', R0^.Keys[K]);
          JSetS(A, 'node', Nodes[I]^.Loc);
          JAdd(M, A);
          If SevIdx(JS(Adv, 'severity')) > Best Then Best := SevIdx(JS(Adv, 'severity'));
          Break;
        End;
    End;
    If M^.N > 0 Then
    Begin
      V := JObjV;
      JSetS(V, 'name', R0^.Keys[K]);
      Case Best Of
        0 : JSetS(V, 'severity', 'info');
        1 : JSetS(V, 'severity', 'low');
        2 : JSetS(V, 'severity', 'moderate');
        3 : JSetS(V, 'severity', 'high');
      Else JSetS(V, 'severity', 'critical');
      End;
      JSet(V, 'via', M);
      JSet(AuditVulns, R0^.Keys[K], V);
      Inc(AuditTotal);
      Inc(AuditSev[Best]);
    End
    Else JFree(M);
  End;
  JFree(R0);
  Result := True;
End;

Function AuditSummary : AnsiString;
Var K, Kinds : LongInt; S : AnsiString;
Const
  Names : Array[0..4] Of String[10] = ('info', 'low', 'moderate', 'high', 'critical');
Begin
  If AuditTotal = 0 Then
  Begin
    Result := 'found 0 vulnerabilities';
    Exit;
  End;
  Kinds := 0;
  S := '';
  For K := 1 To 4 Do
    If AuditSev[K] > 0 Then
    Begin
      Inc(Kinds);
      If S <> '' Then S := S + ', ';
      S := S + IStr(AuditSev[K]) + ' ' + Names[K];
    End;
  If Kinds > 1 Then Result := IStr(AuditTotal) + ' vulnerabilities (' + S + ')'
  Else
  Begin
    For K := 1 To 4 Do
      If AuditSev[K] > 0 Then
      Begin
        If AuditSev[K] = 1 Then Result := '1 ' + Names[K] + ' severity vulnerability'
        Else Result := IStr(AuditSev[K]) + ' ' + Names[K] + ' severity vulnerabilities';
      End;
    If Kinds = 0 Then Result := IStr(AuditTotal) + ' info severity vulnerabilities';
  End;
  Result := Result + #10#10 + 'To address all issues, run:' + #10 + '  npm audit fix' + #10#10 + 'Run `npm audit` for details.';
End;

{ ---- resume de l'installation (reify-output) ---- }

Function FundingCount : LongInt;
Var Nodes : TNodeArr; K : LongInt; Seen : TStrArr; Id : AnsiString;
Begin
  Result := 0;
  SetLength(Seen, 0);
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    If Nodes[K]^.IsRoot Or Not OnDisk(Nodes[K]) Then Continue;
    If Not JTruthy(JGet(Nodes[K]^.Pkg, 'funding')) Then Continue;
    Id := PkgName(Nodes[K]) + '@' + Nodes[K]^.Version;
    If IndexStr(Seen, Id) >= 0 Then Continue;
    AddStr(Seen, Id);
    Inc(Result);
  End;
End;

Function InventoryCount : LongInt;
Var Nodes : TNodeArr; K : LongInt;
Begin
  Result := 0;
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
    If Nodes[K]^.IsRoot Or OnDisk(Nodes[K]) Or ((Nodes[K]^.Parent = Nil) And (Nodes[K]^.FsParent <> Nil)) Then Inc(Result);
End;

{ metadata d'un rapport d'audit (audit-report.js d'arborist) }
Function AuditMetadata(OnlyDisk : Boolean) : PJ;
Var A : PJ; Ns : TNodeArr; K, Cp, Cd, Co, Cpe, Tot : LongInt;
Begin
  Result := JObjV;
  A := JObjV;
  JSet(A, 'info', JNumV(IStr(AuditSev[0])));
  JSet(A, 'low', JNumV(IStr(AuditSev[1])));
  JSet(A, 'moderate', JNumV(IStr(AuditSev[2])));
  JSet(A, 'high', JNumV(IStr(AuditSev[3])));
  JSet(A, 'critical', JNumV(IStr(AuditSev[4])));
  JSet(A, 'total', JNumV(IStr(AuditTotal)));
  JSet(Result, 'vulnerabilities', A);
  Ns := LiveNodes;
  Cp := 0; Cd := 0; Co := 0; Cpe := 0; Tot := -1;
  For K := 0 To High(Ns) Do
  Begin
    { apres une installation : l'arbre reel (ce qui est sur le disque) }
    If OnlyDisk And Not Ns[K]^.IsRoot And Not OnDisk(Ns[K]) Then Continue;
    Inc(Tot);
    If Ns[K]^.Dev Then Inc(Cd);
    If Ns[K]^.Optional Then Inc(Co);
    If Ns[K]^.Peer Then Inc(Cpe);
    If Not Ns[K]^.Dev And Not Ns[K]^.Optional And Not Ns[K]^.Peer Then Inc(Cp);
  End;
  A := JObjV;
  JSet(A, 'prod', JNumV(IStr(Cp)));
  JSet(A, 'dev', JNumV(IStr(Cd)));
  JSet(A, 'optional', JNumV(IStr(Co)));
  JSet(A, 'peer', JNumV(IStr(Cpe)));
  JSet(A, 'peerOptional', JNumV('0'));
  JSet(A, 'total', JNumV(IStr(Tot)));
  JSet(Result, 'dependencies', A);
End;

{ financements dans l'arbre reel d'avant l'operation (pour --dry-run) }
Function FundingCountActual : LongInt;
Var K : LongInt; Seen : TStrArr; Id : AnsiString;
Begin
  Result := 0;
  SetLength(Seen, 0);
  For K := 0 To High(ActList) Do
  Begin
    If Not JTruthy(JGet(ActList[K].Pkg, 'funding')) Then Continue;
    Id := JS(ActList[K].Pkg, 'name') + '@' + ActList[K].Version;
    If IndexStr(Seen, Id) >= 0 Then Continue;
    AddStr(Seen, Id);
    Inc(Result);
  End;
End;

Var
  QuietSummary : Boolean;       { npm exec : installation sans resume }

Procedure PrintSummary(Audited : Boolean);
Var Msg : AnsiString; Aud, Fund, K : LongInt; J : PJ;
Begin
  If (LogLevel = 0) Or QuietSummary Then Exit;
  If Audited Then Aud := InventoryCount Else Aud := 0;
  Fund := 0;
  If CfgBool('fund') Then
  Begin
    Fund := FundingCount;
  End;
  If CfgBool('dry-run') Or CfgBool('long') Then
    For K := 0 To High(ReifyLines) Do StdOut(ReifyLines[K]);
  If CfgBool('json') Then
  Begin
    J := JObjV;
    JSet(J, 'added', JNumV(IStr(NAdded)));
    JSet(J, 'removed', JNumV(IStr(NRemoved)));
    JSet(J, 'changed', JNumV(IStr(NChanged)));
    JSet(J, 'audited', JNumV(IStr(Aud)));
    JSet(J, 'funding', JNumV(IStr(Fund)));
    If Audited Then JSet(J, 'audit', AuditMetadata(True));
    StdOut(JStringify(J, '  '));
    JFree(J);
    Exit;
  End;
  Msg := '';
  If (NAdded = 0) And (NRemoved = 0) And (NChanged = 0) Then
  Begin
    Msg := 'up to date';
    If Aud > 0 Then Msg := Msg + ', ';
  End
  Else
  Begin
    If NAdded > 0 Then
    Begin
      Msg := 'added ' + IStr(NAdded) + ' package';
      If NAdded <> 1 Then Msg := Msg + 's';
    End;
    If NRemoved > 0 Then
    Begin
      If NAdded > 0 Then Msg := Msg + ', ';
      If (NAdded > 0) And (Aud = 0) And (NChanged = 0) Then Msg := Msg + 'and ';
      Msg := Msg + 'removed ' + IStr(NRemoved) + ' package';
      If NRemoved <> 1 Then Msg := Msg + 's';
    End;
    If NChanged > 0 Then
    Begin
      If (NAdded > 0) Or (NRemoved > 0) Then Msg := Msg + ', ';
      If (Aud = 0) And ((NAdded > 0) Or (NRemoved > 0)) Then Msg := Msg + 'and ';
      Msg := Msg + 'changed ' + IStr(NChanged) + ' package';
      If NChanged <> 1 Then Msg := Msg + 's';
    End;
    If Aud > 0 Then Msg := Msg + ', and ';
  End;
  If Aud > 0 Then
  Begin
    Msg := Msg + 'audited ' + IStr(Aud) + ' package';
    If Aud <> 1 Then Msg := Msg + 's';
  End;
  Msg := Msg + ' in ' + FmtMs(TickMs - StartMs);
  StdOut('');
  StdOut(Msg);
  If Fund > 0 Then
  Begin
    StdOut('');
    If Fund = 1 Then StdOut('1 package is looking for funding') Else StdOut(IStr(Fund) + ' packages are looking for funding');
    StdOut('  run `npm fund` for details');
  End;
  If Audited Then
  Begin
    StdOut('');
    StdOut(AuditSummary);
  End;
End;

{ ---- installation (et ses variantes) ---- }

Const
  M_INSTALL = 0; M_CI = 1; M_UNINSTALL = 2; M_UPDATE = 3; M_DEDUPE = 4; M_PRUNE = 5; M_LINK = 6; M_LOCKONLY = 7;

Function LockPath : AnsiString;
Begin
  If FileExists(PathJoin(LocalPrefix, 'npm-shrinkwrap.json')) Then Result := PathJoin(LocalPrefix, 'npm-shrinkwrap.json')
  Else Result := PathJoin(LocalPrefix, 'package-lock.json');
End;

{ package.json et verrou sont-ils accordes ? (npm ci) ; Msg : detail }
Function LockInSync(Root, Lock : PJ; Var Msg : AnsiString) : Boolean;
Const
  Ts : Array[0..3] Of String[24] = ('dependencies', 'devDependencies', 'optionalDependencies', 'peerDependencies');
Var K, J : LongInt; A, B, Pk, E : PJ; Nm, Sp, V : AnsiString;
Begin
  Result := True;
  Msg := '';
  Pk := JGet(Lock, 'packages');
  B := JGet(Pk, '');
  For K := 0 To 3 Do
  Begin
    A := JGet(Root, Ts[K]);
    If Not JIsObj(A) Then Continue;
    For J := 0 To A^.N - 1 Do
    Begin
      Nm := A^.Keys[J];
      Sp := JText(A^.Vals[J]);
      E := JGet(Pk, 'node_modules/' + Nm);
      If (E = Nil) Then
      Begin
        If (Ts[K] = 'peerDependencies') Or (Ts[K] = 'optionalDependencies') Then Continue;
        Result := False;
        Msg := Msg + 'Missing: ' + Nm + '@' + Sp + ' from lock file' + #10;
        Continue;
      End;
      V := JS(E, 'version');
      If JBool(E, 'link') Then Continue;
      If (JS(JGet(B, Ts[K]), Nm) <> Sp) Then
      Begin
        If (V <> '') And ValidRange(Sp) And Not Satisfies(V, Sp) Then
        Begin
          Result := False;
          Msg := Msg + 'Invalid: lock file''s ' + Nm + '@' + V + ' does not satisfy ' + Nm + '@' + Sp + #10;
        End;
      End;
    End;
  End;
End;

Function DoInstall(Const Args : TStrArr; Mode : LongInt) : Boolean;
Var Root, Lock, P, O : PJ; Specs : TStrArr; Sps : Array Of TSpec; K, J : LongInt; Sp : TSpec; D : TDepInfo;
    Nm, Ty, Msg, LockFile, Txt, Lt : AnsiString; N : PNode; UseLock, Changed, Audit, DryRun, Explicit : Boolean;
    LockOnly, SaveIt, Ok : Boolean; Names : TStrArr; Kinds : TIntArr;
Begin
  Result := False;
  TreeOptions;
  GlobalMode := CfgBool('global') Or (CfgGet('location') = 'global');
  DryRun := CfgBool('dry-run');
  LockOnly := CfgBool('package-lock-only') Or (Mode = M_LOCKONLY);
  SetLength(ExplicitNames, 0);
  SetLength(UpdateNames, 0);
  UpdateAll := False;
  TreeErr := ''; TreeErrCode := '';
  If GlobalMode Then
  Begin
    LocalPrefix := DirName(GlobalModulesDir);
    MakeDirs(GlobalModulesDir);
  End;
  { package.json }
  Root := Nil;
  If Not GlobalMode Then
  Begin
    Root := ReadProjectPkg;
    If HadPkgJson And (Root = Nil) Then
    Begin
      FailJsonParse(PathJoin(LocalPrefix, 'package.json'));
      Exit;
    End;
    If Root = Nil Then
    Begin
      If ((Mode = M_INSTALL) Or (Mode = M_LINK)) And (Length(Args) > 0) Then
      Begin
        Root := JObjV;
        RootInd := '  ';
        RootNl := #10;
      End
      Else If (Mode = M_UNINSTALL) Or (Mode = M_UPDATE) Or (Mode = M_PRUNE) Or (Mode = M_DEDUPE) Then
      Begin
        Root := JObjV;
        RootInd := '  ';
        RootNl := #10;
      End
      Else
      Begin
        FailNoPkgJson;
        Exit;
      End;
    End;
  End
  Else Root := JObjV;
  { arguments -> specifications }
  SetLength(Sps, 0);
  For K := 0 To High(Args) Do
  Begin
    If Mode = M_UNINSTALL Then
    Begin
      Sp := ParseSpec(Args[K], GetCwd);
      If Sp.Name = '' Then Sp.Name := Args[K];
      AddStr(ExplicitNames, Sp.Name);
      SetLength(Sps, Length(Sps) + 1);
      Sps[High(Sps)] := Sp;
      Continue;
    End;
    If Mode = M_UPDATE Then
    Begin
      Sp := ParseSpec(Args[K], GetCwd);
      AddStr(UpdateNames, Sp.Name);
      Continue;
    End;
    Sp := ParseSpec(Args[K], GetCwd);
    If Sp.ErrCode <> '' Then
    Begin
      NpmFail(Sp.ErrCode, Sp.Err, 1);
      Exit;
    End;
    If Sp.Name = '' Then
    Begin
      { git, dossier, archive : le nom vient du manifeste }
      If Not FetchDepInfo('', Args[K], D) Then
      Begin
        TreeErrCode := D.ErrCode;
        TreeErr := D.Err;
        ReportTreeErr;
        Exit;
      End;
      Sp.Name := JS(D.Man, 'name');
      JFree(D.Man);
    End;
    { "npm install x" sans version : etiquette par defaut }
    If (Sp.Typ = 'range') And (Sp.FetchSpec = '*') And (Pos('@', Copy(Args[K], 2, Length(Args[K]))) = 0) Then
    Begin
      Sp.Typ := 'tag';
      AddStr(ImplicitTag, Sp.Name + '@' + CfgGet('tag'));
      Sp.FetchSpec := CfgGet('tag');
      Sp.RawSpec := CfgGet('tag');
    End;
    SetLength(Sps, Length(Sps) + 1);
    Sps[High(Sps)] := Sp;
    AddStr(ExplicitNames, Sp.Name);
  End;
  If (Mode = M_UPDATE) And (Length(UpdateNames) = 0) Then UpdateAll := True;
  { arbre reel }
  ResetTree;
  LoadActual(LocalPrefix, JClone(Root));
  SnapshotActual;
  { point de depart de l'arbre ideal : le verrou, sinon node_modules }
  LockFile := LockPath;
  Lock := Nil;
  UseLock := CfgBool('package-lock') And Not GlobalMode And FileRead(LockFile, Txt);
  If UseLock Then
  Begin
    Lock := JParse(Txt);
    If (Lock = Nil) Or (JGet(Lock, 'packages') = Nil) Then
    Begin
      If Lock <> Nil Then
        LogWarn('old lockfile' + #10 + 'old lockfile The package-lock.json file was created with an old version of npm,' + #10 +
          'old lockfile so supplemental metadata must be fetched from the registry.');
      JFree(Lock);
      Lock := Nil;
      UseLock := False;
    End;
  End;
  If Mode = M_CI Then
  Begin
    If Lock = Nil Then
    Begin
      LogError('code EUSAGE');
      LogError('');
      LogError('The `npm ci` command can only install with an existing package-lock.json or');
      LogError('npm-shrinkwrap.json with lockfileVersion >= 1. Run an install with npm@5 or');
      LogError('later to generate a package-lock.json file, then try again.');
      LogError('');
      LogErrorP('', CmdUsage('ci'));
      LogFinalLine;
      ExitCodeV := 1;
      Exit;
    End;
    If Not LockInSync(Root, Lock, Msg) Then
    Begin
      LogError('code EUSAGE');
      LogError('');
      LogError('`npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.');
      LogError('');
      LogErrorP('', TrimRightS(Msg));
      LogError('');
      LogErrorP('', CmdUsage('ci'));
      LogFinalLine;
      ExitCodeV := 1;
      Exit;
    End;
    { npm ci : node_modules repart de zero }
    If Not DryRun Then
    Begin
      If ListDir(PathJoin(LocalPrefix, 'node_modules'), Names, Kinds) Then
        For K := 0 To High(Names) Do
          If Kinds[K] = 2 Then RemoveTree(PathJoin(PathJoin(LocalPrefix, 'node_modules'), Names[K]))
          Else RemoveFile(PathJoin(PathJoin(LocalPrefix, 'node_modules'), Names[K]));
    End;
    SetLength(ActList, 0);
  End;
  If GlobalMode Then
  Begin
    { racine globale : chaque paquet installe est une dependance demandee }
    O := JObjV;
    For K := 0 To High(RootNode^.Children) Do
      If Not RootNode^.Children[K]^.Gone Then
      Begin
        If RootNode^.Children[K]^.IsLink Then JSetS(O, RootNode^.Children[K]^.Name, 'file:' + RootNode^.Children[K]^.LinkPath)
        Else JSetS(O, RootNode^.Children[K]^.Name, '*');
      End;
    JSet(Root, 'dependencies', O);
  End;
  If UseLock Then
  Begin
    ResetTree;
    LoadVirtual(LocalPrefix, JClone(Root), Lock);
  End
  Else
  Begin
    ResetTree;
    LoadActual(LocalPrefix, JClone(Root));
  End;
  { modifications demandees du package.json racine }
  If Mode = M_UNINSTALL Then
  Begin
    For K := 0 To High(Sps) Do
    Begin
      RemoveDepEverywhere(RootNode^.Pkg, Sps[K].Name, '');
      If GlobalMode Then
      Begin
        N := FindChild(RootNode, Sps[K].Name);
        If N <> Nil Then DetachNode(N);
      End;
    End;
  End
  Else
    For K := 0 To High(Sps) Do
    Begin
      Ty := SaveTypeFor(RootNode^.Pkg, Sps[K].Name);
      If GlobalMode Then Ty := 'dependencies';
      RemoveDepEverywhere(RootNode^.Pkg, Sps[K].Name, Ty);
      If Sps[K].Typ = 'alias' Then Nm := 'npm:' + Sps[K].SubRaw
      Else If Sps[K].Typ = 'tag' Then Nm := Sps[K].FetchSpec
      Else If (Sps[K].Typ = 'directory') Or (Sps[K].Typ = 'file') Then Nm := Sps[K].SaveSpec
      Else If Sps[K].Typ = 'git' Then Nm := Sps[K].Raw
      Else Nm := Sps[K].FetchSpec;
      If (Sps[K].Typ = 'git') And (Sps[K].Name <> '') And (Copy(Sps[K].Raw, 1, Length(Sps[K].Name) + 1) = Sps[K].Name + '@') Then
        Nm := Copy(Sps[K].Raw, Length(Sps[K].Name) + 2, Length(Sps[K].Raw));
      JSetS(JObjOf(RootNode^.Pkg, Ty), Sps[K].Name, Nm);
      If Ty = 'peerDependencies' Then JSetS(JObjOf(RootNode^.Pkg, 'devDependencies'), Sps[K].Name, Nm);
    End;
  { arbre ideal }
  If Mode <> M_CI Then
  Begin
    If Not BuildIdeal Then
    Begin
      ReportTreeErr;
      Exit;
    End;
    If (Mode <> M_LINK) Then PruneExtraneous(False);
    CalcDepFlags;
  End
  Else CalcDepFlags;
  { specifications a enregistrer }
  SaveIt := CfgBool('save') And Not GlobalMode;
  If (Mode = M_INSTALL) Or (Mode = M_LINK) Then
    For K := 0 To High(Sps) Do
    Begin
      N := FindChild(RootNode, Sps[K].Name);
      If N = Nil Then Continue;
      Ty := SaveTypeFor(RootNode^.Pkg, Sps[K].Name);
      If GlobalMode Then Ty := 'dependencies';
      JSetS(JObjOf(RootNode^.Pkg, Ty), Sps[K].Name, SaveSpecFor(Sps[K], N));
      If Ty = 'peerDependencies' Then JSetS(JObjOf(RootNode^.Pkg, 'devDependencies'), Sps[K].Name, SaveSpecFor(Sps[K], N));
    End;
  If (Mode = M_UPDATE) And SaveIt Then
  Begin
    { npm update enregistre les nouvelles versions des dependances directes }
    For J := 0 To 2 Do
    Begin
      Case J Of
        0 : O := JGet(RootNode^.Pkg, 'dependencies');
        1 : O := JGet(RootNode^.Pkg, 'devDependencies');
      Else O := JGet(RootNode^.Pkg, 'optionalDependencies');
      End;
      If Not JIsObj(O) Then Continue;
      For K := 0 To O^.N - 1 Do
      Begin
        N := FindChild(RootNode, O^.Keys[K]);
        If (N = Nil) Or (N^.Source <> 'registry') Then Continue;
        If (Length(UpdateNames) > 0) And (IndexStr(UpdateNames, O^.Keys[K]) < 0) Then Continue;
        Txt := JText(O^.Vals[K]);
        If (Length(Txt) > 1) And (Txt[1] In ['^', '~']) And SvValid(Copy(Txt, 2, Length(Txt))) And Satisfies(N^.Version, Txt) Then
          JSetS(O, O^.Keys[K], Txt[1] + N^.Version);
      End;
    End;
  End;
  { mise en place }
  Ok := True;
  If Not LockOnly Then
  Begin
    Ok := Reify(DryRun);
    If Not Ok Then
    Begin
      ReportTreeErr;
      Exit;
    End;
  End;
  If Not DryRun Then
  Begin
    If Not LockOnly Then WriteHiddenLock;
    { package.json }
    If SaveIt And (Mode <> M_CI) And ((Length(Sps) > 0) Or (Mode = M_UPDATE)) Then
    Begin
      If (Mode = M_UNINSTALL) Or (Mode = M_INSTALL) Or (Mode = M_LINK) Or (Mode = M_UPDATE) Then
      Begin
        P := RootNode^.Pkg;
        For K := 0 To 3 Do
        Begin
          Case K Of
            0 : O := JGet(P, 'dependencies');
            1 : O := JGet(P, 'devDependencies');
            2 : O := JGet(P, 'optionalDependencies');
          Else O := JGet(P, 'peerDependencies');
          End;
          If JIsObj(O) Then JSortKeys(O);
        End;
        Txt := JStringify(P, RootInd) + #10;
        If RootNl <> #10 Then Txt := ReplaceAll(Txt, #10, RootNl);
        If Txt <> RootPkgText Then FileWrite(PathJoin(LocalPrefix, 'package.json'), Txt);
      End;
    End;
    { verrou }
    If CfgBool('package-lock') And Not GlobalMode And (Mode <> M_CI) Then
    Begin
      Lock := BuildLock(False);
      Lt := LockText(Lock, '  ');
      If Not FileRead(LockFile, Txt) Or (Txt <> Lt) Then FileWrite(LockFile, Lt);
      JFree(Lock);
    End;
  End;
  { scripts de la racine (installation sans argument) }
  Explicit := Length(Args) > 0;
  If Not DryRun And Not LockOnly And Not GlobalMode And Not Explicit And ((Mode = M_INSTALL) Or (Mode = M_CI)) And
     Not CfgBool('ignore-scripts') Then
  Begin
    For K := 0 To 6 Do
    Begin
      Case K Of
        0 : Nm := 'preinstall';
        1 : Nm := 'install';
        2 : Nm := 'postinstall';
        3 : Nm := 'prepublish';
        4 : Nm := 'preprepare';
        5 : Nm := 'prepare';
      Else Nm := 'postprepare';
      End;
      If JS(JGet(RootNode^.Pkg, 'scripts'), Nm) <> '' Then
      Begin
        J := RunPkgScript(RootNode, Nm, True);
        If J <> 0 Then
        Begin
          ExitCodeV := J;
          Exit;
        End;
      End;
    End;
  End;
  Audit := CfgBool('audit') And Not GlobalMode And Not DryRun And Not LockOnly And (Mode <> M_LINK);
  If Audit Then Audit := RunAudit(True);
  If LockOnly And Not DryRun Then
  Begin
    NAdded := 0; NRemoved := 0; NChanged := 0;
  End;
  PrintSummary(Audit);
  Changed := True;
  If Changed Then Result := True;
End;

{ ==================================================================== }
{ Partie 14b - ls, outdated, explain, fund, audit, link, rebuild,       }
{   prune, dedupe, find-dupes, shrinkwrap                               }
{ ==================================================================== }

Type
  TLsItem = Record
    Node : PNode;
    Name, Pkgid, Required, Invalid, Missing : AnsiString;
    Typ : LongInt;
    Dedupe, Include, FilteredBy : Boolean;
    Parent, Depth : LongInt;
    Kids : TIntArr;
    Problems : TStrArr;
  End;

Var
  LsItems : Array Of TLsItem;

Function RelPathDot(Const A, B : AnsiString) : AnsiString;
Begin
  Result := RelPath(A, B);
  If Not StartsWith(Result, '..') Then Result := './' + Result;
End;

Function NodePkgid(N : PNode) : AnsiString;
Var Pn : AnsiString;
Begin
  Pn := JS(N^.Pkg, 'name');
  If N^.IsRoot Then
  Begin
    If Pn = '' Then Pn := N^.Name;
    Result := Pn + '@' + JS(N^.Pkg, 'version');
    { sans package.json : le nom seul ; avec un package.json sans version :
      "nom@" (pkgid d'arborist) }
    If (JS(N^.Pkg, 'version') = '') And Not FileExists(PathJoin(LocalPrefix, 'package.json')) Then Result := Pn;
    Exit;
  End;
  If (Pn <> '') And (Pn <> N^.Name) And Not N^.IsLink Then Result := N^.Name + '@npm:' + Pn + '@' + N^.Version
  Else Result := N^.Name + '@' + N^.Version;
End;

Function NodePath(N : PNode) : AnsiString;
Begin
  If N^.IsRoot Then Result := LocalPrefix
  Else If N^.Parent = Nil Then Result := N^.LinkPath
  Else Result := PathResolve(LocalPrefix, ToNative(N^.Loc));
  If (N^.Parent = Nil) And Not N^.IsRoot And (Result = '') Then Result := PathResolve(LocalPrefix, ToNative(N^.Loc));
End;

Function NodeLocation(N : PNode) : AnsiString;
Begin
  Result := N^.Loc;
End;

Function LsNew(N : PNode; Par : LongInt) : LongInt;
Begin
  Result := Length(LsItems);
  SetLength(LsItems, Result + 1);
  FillChar(LsItems[Result], SizeOf(TLsItem), 0);
  LsItems[Result].Node := N;
  LsItems[Result].Parent := Par;
  If N <> Nil Then
  Begin
    LsItems[Result].Name := N^.Name;
    LsItems[Result].Pkgid := NodePkgid(N);
  End;
End;

Function ArgMatches(N : PNode; Const Args : TStrArr) : Boolean;
Var K : LongInt; Sp : TSpec;
Begin
  Result := Length(Args) = 0;
  If (N = Nil) Or Result Then Exit;
  For K := 0 To High(Args) Do
  Begin
    Sp := ParseSpec(Args[K], LocalPrefix);
    If (Sp.Name <> N^.Name) And (Sp.Name <> PkgName(N)) Then Continue;
    If (Sp.Typ = 'range') Or (Sp.Typ = 'version') Then
    Begin
      If (Sp.FetchSpec = '*') Or Satisfies(N^.Version, Sp.FetchSpec) Then Result := True;
    End
    Else Result := True;
    If Result Then Exit;
  End;
End;

{ caractere de l'arbre : UTF-8 (unicode) ou ASCII ; sous OS2-Zero, la
  console est en page de code 850 : les traits UTF-8 y deviennent les
  traits de la CP850 }
Function LsChar(Const U, A : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  If Not UnicodeOut Then
  Begin
    Result := A;
    Exit;
  End;
{$IFDEF OS2PC}
  Result := '';
  K := 1;
  While K + 2 <= Length(U) Do
  Begin
    Case Ord(U[K + 2]) Of
      128 : Result := Result + #196;
      130 : Result := Result + #179;
      148 : Result := Result + #192;
      156 : Result := Result + #195;
      172 : Result := Result + #194;
    Else Result := Result + '-';
    End;
    K := K + 3;
  End;
{$ELSE}
  K := 0;
  Result := U;
{$ENDIF}
End;

Function ArchyRender(I : LongInt; Const Prefix : AnsiString) : AnsiString;
Var K : LongInt; Lbl, Pfx2, Sub, Spl : AnsiString; Last, More : Boolean; Lines : TStrArr; Nodes : TIntArr;
Begin
  Nodes := LsItems[I].Kids;
  Lbl := '';
  { etiquette }
  Lbl := LsItems[I].Problems[0];
  If Length(Nodes) > 0 Then Spl := #10 + Prefix + LsChar(#226#148#130, '|') + ' ' Else Spl := #10 + Prefix + '  ';
  Lines := SplitStr(Lbl, #10);
  Result := Prefix + JoinStr(Lines, Spl) + #10;
  For K := 0 To High(Nodes) Do
  Begin
    Last := K = High(Nodes);
    More := Length(LsItems[Nodes[K]].Kids) > 0;
    If Last Then Pfx2 := Prefix + '  ' Else Pfx2 := Prefix + LsChar(#226#148#130, '|') + ' ';
    Sub := ArchyRender(Nodes[K], Pfx2);
    Sub := Copy(Sub, Length(Pfx2) + 1, Length(Sub));
    If Last Then Result := Result + Prefix + LsChar(#226#148#148, '`') Else Result := Result + Prefix + LsChar(#226#148#156, '+');
    Result := Result + LsChar(#226#148#128, '-');
    If More Then Result := Result + LsChar(#226#148#172, '-') Else Result := Result + LsChar(#226#148#128, '-');
    Result := Result + ' ' + Sub;
  End;
End;


{ paquet montre par ls --long : celui du verrou cache s'il existe (comme
  arborist), avec _id comme read-package-json }
Function LsPkg(N : PNode) : PJ;
Begin
  If N^.LockPkg <> Nil Then
  Begin
    Result := N^.LockPkg;
    Exit;
  End;
  Result := N^.Pkg;
  If (Result <> Nil) And (JS(Result, 'name') <> '') And (JS(Result, 'version') <> '') And Not JHas(Result, '_id') Then
    JSetS(Result, '_id', JS(Result, 'name') + '@' + JS(Result, 'version'));
End;

Function LsJsonItem(I : LongInt; Long : Boolean) : PJ;
Var N : PNode; It : TLsItem; K : LongInt; D, Arr, P : PJ;
Begin
  It := LsItems[I];
  N := It.Node;
  Result := JObjV;
  If (N <> Nil) And (N^.Version <> '') Then JSetS(Result, 'version', N^.Version);
  If (N <> Nil) And Not It.Dedupe And (N^.Resolved <> '') Then JSetS(Result, 'resolved', N^.Resolved);
  If (N <> Nil) And Not N^.IsRoot And Not It.Dedupe Then JSet(Result, 'overridden', JBoolV(False));
  If (N <> Nil) And N^.IsRoot And (P^.N > 0) Then
  Begin
    If JS(N^.Pkg, 'name') <> '' Then JSetS(Result, 'name', JS(N^.Pkg, 'name')) Else JSetS(Result, 'name', N^.Name);
  End;
  If Long And (N <> Nil) And (It.Missing = '') Then
  Begin
    JSetS(Result, 'name', It.Name);
    P := LsPkg(N);
    For K := 0 To P^.N - 1 Do
      If (P^.Keys[K] <> 'dependencies') And Not JHas(Result, P^.Keys[K]) Then
        JSet(Result, P^.Keys[K], JClone(P^.Vals[K]));
    JSet(Result, 'extraneous', JBoolV(False));
    JSetS(Result, 'path', NodePath(N));
    D := JObjV;
    Arr := JGet(P, 'dependencies');
    If JIsObj(Arr) Then
      For K := 0 To Arr^.N - 1 Do JSet(D, Arr^.Keys[K], JClone(Arr^.Vals[K]));
    Arr := JGet(P, 'optionalDependencies');
    If JIsObj(Arr) Then
      For K := 0 To Arr^.N - 1 Do JSet(D, Arr^.Keys[K], JClone(Arr^.Vals[K]));
    JSet(Result, '_dependencies', D);
    If Not JHas(Result, 'devDependencies') Then JSet(Result, 'devDependencies', JObjV);
    If Not JHas(Result, 'peerDependencies') Then JSet(Result, 'peerDependencies', JObjV);
  End;
  If (N <> Nil) And N^.Extraneous And Not GlobalMode And Not It.Dedupe Then JSet(Result, 'extraneous', JBoolV(True));
  If It.Invalid <> '' Then JSetS(Result, 'invalid', It.Invalid);
  If (It.Missing <> '') And Not EdgeIsOpt(It.Typ) Then
  Begin
    JSetS(Result, 'required', It.Required);
    JSet(Result, 'missing', JBoolV(True));
  End;
  If It.Include And (Length(It.Problems) > 1) Then
  Begin
    Arr := JArrV;
    For K := 1 To High(It.Problems) Do JAdd(Arr, JStrV(It.Problems[K]));
    JSet(Result, 'problems', Arr);
  End;
End;

Function CmdLs(Const Args : TStrArr; Long : Boolean) : Boolean;
Var Root : PJ; Qh, I, K, J, D, DepthToPrint, Cur : LongInt; N, T, C : PNode; E : TEdgeArr; Seen : TStrArr;
    Kids : TIntArr; Lbl, Path, S : AnsiString; Problems : TStrArr; Json, Parse, All, Only : Boolean;
    Out, Items, Pd : Array Of PJ; R : PJ; SeenPaths : TStrArr; Lock : PJ; Txt : AnsiString; Valid : Boolean;
Begin
  Result := True;
  TreeOptions;
  GlobalMode := CfgBool('global');
  If GlobalMode Then LocalPrefix := DirName(GlobalModulesDir);
  Json := CfgBool('json');
  Parse := CfgBool('parseable');
  All := CfgBool('all');
  UnicodeOut := CfgBool('unicode');
  If Not IS_OS2 And (CfgWhere('unicode') = L_DEF) Then
  Begin
    S := GetEnvVar('LC_ALL');
    If S = '' Then S := GetEnvVar('LC_CTYPE');
    If S = '' Then S := GetEnvVar('LANG');
    UnicodeOut := (Pos('UTF-8', UpperS(S)) > 0) Or (Pos('UTF8', UpperS(S)) > 0);
  End;
  Root := ReadProjectPkg;
  If GlobalMode Then Root := Nil;
  ResetTree;
  If CfgBool('package-lock-only') Then
  Begin
    Lock := Nil;
    If FileRead(LockPath, Txt) Then Lock := JParse(Txt);
    If Root = Nil Then Root := JObjV;
    If Lock = Nil Then Lock := JObjV;
    LoadVirtual(LocalPrefix, Root, Lock);
  End
  Else LoadActual(LocalPrefix, Root);
  If GlobalMode Then RootNode^.Name := BaseName(LocalPrefix);
  CalcDepFlags;
  If CfgGet('depth') = '' Then
  Begin
    If All Or (Length(Args) > 0) Then DepthToPrint := MaxInt Else DepthToPrint := 0;
  End
  Else If CfgGet('depth') = 'Infinity' Then DepthToPrint := MaxInt
  Else
  Begin
    DepthToPrint := CfgInt('depth', 0);
    If (DepthToPrint = 0) And (All Or (Length(Args) > 0)) And (CfgGet('depth') = '') Then DepthToPrint := MaxInt;
  End;
  SetLength(LsItems, 0);
  SetLength(Seen, 0);
  I := LsNew(RootNode, -1);
  LsItems[I].Include := Length(Args) = 0;
  LsItems[I].Depth := 0;
  AddStr(Seen, NodePath(RootNode));
  SetLength(Problems, 0);
  Qh := 0;
  While Qh < Length(LsItems) Do
  Begin
    I := Qh;
    Inc(Qh);
    { visite : problemes et etiquette }
    N := LsItems[I].Node;
    SetLength(LsItems[I].Problems, 1);
    If (LsItems[I].Missing <> '') And Not EdgeIsOpt(LsItems[I].Typ) Then
      AddStr(LsItems[I].Problems, 'missing: ' + LsItems[I].Pkgid + ', required by ' + LsItems[I].Missing);
    If (LsItems[I].Invalid <> '') And (N <> Nil) Then AddStr(LsItems[I].Problems, 'invalid: ' + LsItems[I].Pkgid + ' ' + NodePath(N));
    If (N <> Nil) And N^.Extraneous And Not GlobalMode And Not LsItems[I].Dedupe Then
      AddStr(LsItems[I].Problems, 'extraneous: ' + LsItems[I].Pkgid + ' ' + NodePath(N));
    If LsItems[I].Include Then
    Begin
      For K := 1 To High(LsItems[I].Problems) Do AddUnique(Problems, LsItems[I].Problems[K]);
      J := LsItems[I].Parent;
      While J >= 0 Do
      Begin
        LsItems[J].Include := True;
        J := LsItems[J].Parent;
      End;
    End;
    { etiquette humaine }
    Lbl := LsItems[I].Pkgid;
    If (N <> Nil) And N^.IsRoot Then
    Begin
      If (N^.Pkg^.N = 0) Or GlobalMode Then Lbl := NodePath(N)
      Else If Long Then Lbl := Lbl + #10 + NodePath(N)
      Else Lbl := Lbl + ' ' + NodePath(N);
    End;
    If LsItems[I].Missing <> '' Then
    Begin
      If EdgeIsOpt(LsItems[I].Typ) Then Lbl := 'UNMET OPTIONAL DEPENDENCY ' + Lbl Else Lbl := 'UNMET DEPENDENCY ' + Lbl;
    End;
    If LsItems[I].Dedupe Then Lbl := Lbl + ' deduped';
    If LsItems[I].Invalid <> '' Then Lbl := Lbl + ' invalid: ' + LsItems[I].Invalid;
    If (N <> Nil) And N^.Extraneous And Not GlobalMode Then Lbl := Lbl + ' extraneous';
    If (N <> Nil) And (N^.Source = 'git') And (N^.Resolved <> '') Then Lbl := Lbl + ' (' + N^.Resolved + ')';
    If (N <> Nil) And N^.IsLink Then Lbl := Lbl + ' -> ' + RelPathDot(LocalPrefix, N^.LinkPath);
    If Long And (N <> Nil) Then Lbl := Lbl + #10 + JS(LsPkg(N), 'description');
    LsItems[I].Problems[0] := Lbl;
    { enfants }
    If (N = Nil) Or LsItems[I].Dedupe Then Continue;
    Cur := LsItems[I].Depth;
    If (N^.IsWorkspace) Then Cur := 0;
    If Cur > DepthToPrint Then Continue;
    T := N;
    If N^.IsLink And (N^.Target <> Nil) Then T := N^.Target;
    E := NodeEdges(T);
    If T^.IsRoot And GlobalMode Then
    Begin
      SetLength(E, 0);
      For K := 0 To High(T^.Children) Do
        If Not T^.Children[K]^.Gone Then AddEdge(E, T^.Children[K]^.Name, '*', ET_PROD);
    End;
    SetLength(Kids, 0);
    SetLength(SeenPaths, 0);
    For K := 0 To High(E) Do
    Begin
      If Cur = 0 Then
      Begin
        If OmitDev And (E[K].Typ = ET_DEV) Then Continue;
        If OmitOptional And EdgeIsOpt(E[K].Typ) Then Continue;
        If OmitPeer And EdgeIsPeer(E[K].Typ) Then Continue;
        If CfgBool('link') And Not ((ResolveDep(T, E[K].Name) <> Nil) And ResolveDep(T, E[K].Name)^.IsLink) Then Continue;
      End;
      C := ResolveDep(T, E[K].Name);
      If (C = Nil) And EdgeIsOpt(E[K].Typ) And (E[K].Typ = ET_PEEROPT) Then Continue;
      J := LsNew(C, I);
      LsItems[J].Required := E[K].Spec;
      If LsItems[J].Required = '' Then LsItems[J].Required := '*';
      LsItems[J].Typ := E[K].Typ;
      If C = Nil Then
      Begin
        LsItems[J].Name := E[K].Name;
        LsItems[J].Pkgid := E[K].Name + '@' + E[K].Spec;
        LsItems[J].Missing := LsItems[I].Pkgid;
      End
      Else
      Begin
        AddStr(SeenPaths, NodePath(C));
        Valid := NodeSatisfies(C, E[K].Name, OverrideSpec(T, E[K].Name, E[K].Spec));
        If Not Valid Then
        Begin
          If T^.Loc <> '' Then S := T^.Loc Else S := 'the root project';
          LsItems[J].Invalid := JQuote(LsItems[J].Required) + ' from ' + S;
        End;
      End;
      SetLength(Kids, Length(Kids) + 1);
      Kids[High(Kids)] := J;
    End;
    { enfants etrangers }
    For K := 0 To High(T^.Children) Do
    Begin
      C := T^.Children[K];
      If C^.Gone Or Not C^.Extraneous Or (IndexStr(SeenPaths, NodePath(C)) >= 0) Then Continue;
      J := LsNew(C, I);
      LsItems[J].Required := '*';
      SetLength(Kids, Length(Kids) + 1);
      Kids[High(Kids)] := J;
    End;
    { tri par pkgid }
    For K := 1 To High(Kids) Do
    Begin
      J := K;
      While (J > 0) And (LocaleCompare(LsItems[Kids[J - 1]].Pkgid, LsItems[Kids[J]].Pkgid) > 0) Do
      Begin
        D := Kids[J]; Kids[J] := Kids[J - 1]; Kids[J - 1] := D;
        Dec(J);
      End;
    End;
    { deja vus : deduped ; profondeur }
    For K := 0 To High(Kids) Do
    Begin
      J := Kids[K];
      C := LsItems[J].Node;
      If C <> Nil Then
      Begin
        If IndexStr(Seen, NodePath(C)) >= 0 Then LsItems[J].Dedupe := True
        Else AddStr(Seen, NodePath(C));
      End;
      LsItems[J].Include := ArgMatches(C, Args);
      LsItems[J].Depth := Cur + 1;
    End;
    { l'ordre de la file suit Kids : les elements crees sont deja dans l'ordre de creation ;
      on reordonne la portion de LsItems }
    If Length(Kids) > 1 Then
    Begin
      SetLength(Items, 0);
      D := Kids[0];
      For K := 1 To High(Kids) Do
        If Kids[K] < D Then D := Kids[K];
      { copie dans l'ordre trie }
      SetLength(Out, 0);
      J := Length(LsItems);
      For K := 0 To High(Kids) Do
      Begin
        SetLength(LsItems, Length(LsItems) + 1);
        LsItems[High(LsItems)] := LsItems[Kids[K]];
      End;
      For K := 0 To High(Kids) Do LsItems[D + K] := LsItems[J + K];
      SetLength(LsItems, J);
    End;
  End;
  { liens parent -> enfants inclus }
  For I := 1 To High(LsItems) Do
    If LsItems[I].Include And (LsItems[I].Parent >= 0) Then
    Begin
      J := LsItems[I].Parent;
      SetLength(LsItems[J].Kids, Length(LsItems[J].Kids) + 1);
      LsItems[J].Kids[High(LsItems[J].Kids)] := I;
    End;
  If Json Then
  Begin
    SetLength(Pd, Length(LsItems));
    For I := 0 To High(LsItems) Do Pd[I] := LsJsonItem(I, Long);
    R := Pd[0];
    If Length(Problems) > 0 Then
    Begin
      Root := JArrV;
      For K := 0 To High(Problems) Do JAdd(Root, JStrV(Problems[K]));
      JSet(R, 'problems', Root);
    End;
    For I := 1 To High(LsItems) Do
      If LsItems[I].Include And (LsItems[I].Parent >= 0) Then
        JSet(JObjOf(Pd[LsItems[I].Parent], 'dependencies'), LsItems[I].Name, Pd[I]);
    StdOut(JStringify(R, '  '));
  End
  Else If Parse Then
  Begin
    Txt := '';
    SetLength(Seen, 0);
    For I := 0 To High(LsItems) Do
    Begin
      N := LsItems[I].Node;
      If (N = Nil) Or Not LsItems[I].Include Or LsItems[I].Dedupe Then Continue;
      Path := NodePath(N);
      If IndexStr(Seen, Path) >= 0 Then Continue;
      AddStr(Seen, Path);
      If Long Then
      Begin
        Path := Path + ':' + LsItems[I].Pkgid;
        If N^.Extraneous Then Path := Path + ':EXTRANEOUS';
        If LsItems[I].Invalid <> '' Then Path := Path + ':INVALID';
      End;
      Txt := Txt + Path + #10;
    End;
    If Txt <> '' Then OutText(1, Txt);
  End
  Else
  Begin
    If Length(LsItems[0].Kids) = 0 Then
    Begin
      J := LsNew(Nil, 0);
      SetLength(LsItems[J].Problems, 1);
      LsItems[J].Problems[0] := '(empty)';
      SetLength(LsItems[0].Kids, 1);
      LsItems[0].Kids[0] := J;
    End;
    StdOut(ArchyRender(0, ''));
  End;
  If (Length(Args) > 0) And Not LsItems[0].Include Then ExitCodeV := 1;
  J := 0;
  For K := 0 To High(Problems) Do
    If Not StartsWith(Problems[K], 'extraneous:') Then J := 1;
  If J = 1 Then
  Begin
    LogError('code ELSPROBLEMS');
    For K := 0 To High(Problems) Do LogError(Problems[K]);
    LogFinalLine;
    ExitCodeV := 1;
  End;
End;

{ ---- outdated ---- }

Function CmdOutdated(Const Args : TStrArr) : Boolean;
Var Root, Doc, M, J, O : PJ; Nodes : TNodeArr; K, I, W, Cnt : LongInt; N, From, C : PNode; E : TEdgeArr;
    Rows : Array Of TStrArr; Row : TStrArr; Cur, Wanted, Latest, Dep, Loc, Nm, Typ, Hp : AnsiString; Widths : TIntArr;
    Long, All : Boolean; Line : AnsiString; Seen : TStrArr;
Begin
  Result := True;
  TreeOptions;
  GlobalMode := CfgBool('global');
  If GlobalMode Then LocalPrefix := DirName(GlobalModulesDir);
  Long := CfgBool('long');
  All := CfgBool('all') Or (CfgGet('depth') <> '');
  Root := ReadProjectPkg;
  ResetTree;
  LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  SetLength(Rows, 0);
  SetLength(Seen, 0);
  J := JObjV;
  Nodes := LiveNodes;
  For I := 0 To High(Nodes) Do
  Begin
    From := Nodes[I];
    If From^.IsLink Then Continue;
    If Not From^.IsRoot And Not All Then Continue;
    If Not From^.IsRoot And (From^.Parent = Nil) Then Continue;
    E := NodeEdges(From);
    If From^.IsRoot And GlobalMode Then
    Begin
      SetLength(E, 0);
      For K := 0 To High(From^.Children) Do AddEdge(E, From^.Children[K]^.Name, '*', ET_PROD);
    End;
    For K := 0 To High(E) Do
    Begin
      If (Length(Args) > 0) And (IndexStr(Args, E[K].Name) < 0) Then Continue;
      If EdgeIsPeer(E[K].Typ) And (E[K].Typ = ET_PEEROPT) Then Continue;
      If OmitDev And (E[K].Typ = ET_DEV) Then Continue;
      C := ResolveDep(From, E[K].Name);
      If (C <> Nil) And C^.IsLink Then Continue;
      Nm := E[K].Name;
      If (Pos(':', E[K].Spec) > 0) And Not StartsWith(E[K].Spec, 'npm:') Then Continue;
      If StartsWith(E[K].Spec, 'npm:') Then Nm := DepSpec(E[K].Name, E[K].Spec, LocalPrefix).SubName;
      Doc := FetchPackument(Nm, False);
      If Doc = Nil Then Continue;
      Latest := JS(JGet(Doc, 'dist-tags'), 'latest');
      M := PickManifest(Doc, DepSpec(E[K].Name, OverrideSpec(From, E[K].Name, E[K].Spec), LocalPrefix).FetchSpec, 'range', Nm);
      If StartsWith(E[K].Spec, 'npm:') Then M := PickManifest(Doc, DepSpec(E[K].Name, E[K].Spec, LocalPrefix).SubFetch, 'range', Nm);
      If M <> Nil Then Wanted := JS(M, 'version') Else Wanted := Latest;
      If C = Nil Then Cur := '' Else Cur := C^.Version;
      If (Cur = Wanted) And (Cur = Latest) Then Continue;
      If (Cur <> '') And (Wanted = Cur) And (SvCmpStr(Cur, Latest) > 0) Then Continue;
      If From^.IsRoot Then
      Begin
        Dep := JS(From^.Pkg, 'name');
        If Dep = '' Then Dep := BaseName(LocalPrefix);
        If GlobalMode Then Dep := 'global';
      End
      Else Dep := PkgName(From);
      If C <> Nil Then Loc := C^.Loc
      Else If From^.IsRoot Then Loc := 'node_modules/' + E[K].Name
      Else Loc := From^.Loc + '/node_modules/' + E[K].Name;
      Case E[K].Typ Of
        ET_DEV : Typ := 'devDependencies';
        ET_OPT : Typ := 'optionalDependencies';
        ET_PEER : Typ := 'peerDependencies';
      Else Typ := 'dependencies';
      End;
      If IndexStr(Seen, Nm + ' ' + Loc + ' ' + Dep) >= 0 Then Continue;
      AddStr(Seen, Nm + ' ' + Loc + ' ' + Dep);
      SetLength(Row, 0);
      AddStr(Row, E[K].Name);
      If Cur = '' Then AddStr(Row, 'MISSING') Else AddStr(Row, Cur);
      AddStr(Row, Wanted); AddStr(Row, Latest); AddStr(Row, Loc); AddStr(Row, Dep);
      If Long Then
      Begin
        AddStr(Row, Typ);
        Hp := '';
        If C <> Nil Then Hp := JS(C^.Pkg, 'homepage');
        AddStr(Row, Hp);
      End;
      SetLength(Rows, Length(Rows) + 1);
      Rows[High(Rows)] := Row;
      O := JObjV;
      If Cur <> '' Then JSetS(O, 'current', Cur);
      JSetS(O, 'wanted', Wanted);
      JSetS(O, 'latest', Latest);
      JSetS(O, 'dependent', Dep);
      JSetS(O, 'location', PathResolve(LocalPrefix, ToNative(Loc)));
      If Long Then
      Begin
        JSetS(O, 'type', Typ);
        If Hp <> '' Then JSetS(O, 'homepage', Hp);
      End;
      JSet(J, E[K].Name, O);
    End;
  End;
  { tri par nom }
  For K := 1 To High(Rows) Do
  Begin
    I := K;
    While (I > 0) And (LocaleCompare(Rows[I - 1][0], Rows[I][0]) > 0) Do
    Begin
      Row := Rows[I]; Rows[I] := Rows[I - 1]; Rows[I - 1] := Row;
      Dec(I);
    End;
  End;
  Cnt := Length(Rows);
  If CfgBool('json') Then
  Begin
    JSortKeys(J);
    StdOut(JStringify(J, '  '));
  End
  Else If CfgBool('parseable') Then
  Begin
    For K := 0 To High(Rows) Do
    Begin
      Line := PathResolve(LocalPrefix, ToNative(Rows[K][4])) + ':' + Rows[K][0] + '@' + Rows[K][2] + ':';
      If Rows[K][1] <> 'MISSING' Then Line := Line + Rows[K][0] + '@' + Rows[K][1];
      Line := Line + ':' + Rows[K][0] + '@' + Rows[K][3] + ':' + Rows[K][5];
      StdOut(Line);
    End;
  End
  Else If Cnt > 0 Then
  Begin
    SetLength(Row, 0);
    AddStr(Row, 'Package'); AddStr(Row, 'Current'); AddStr(Row, 'Wanted'); AddStr(Row, 'Latest');
    AddStr(Row, 'Location'); AddStr(Row, 'Depended by');
    If Long Then
    Begin
      AddStr(Row, 'Package Type');
      AddStr(Row, 'Homepage');
    End;
    SetLength(Rows, Length(Rows) + 1);
    For K := High(Rows) DownTo 1 Do Rows[K] := Rows[K - 1];
    Rows[0] := Row;
    SetLength(Widths, Length(Row));
    For K := 0 To High(Rows) Do
      For I := 0 To High(Rows[K]) Do
        If Length(Rows[K][I]) > Widths[I] Then Widths[I] := Length(Rows[K][I]);
    For K := 0 To High(Rows) Do
    Begin
      Line := '';
      For I := 0 To High(Rows[K]) Do
      Begin
        If (I >= 1) And (I <= 3) Then Line := Line + PadL(Rows[K][I], Widths[I]) + '  '
        Else If I < High(Rows[K]) Then Line := Line + PadR(Rows[K][I], Widths[I]) + '  '
        Else Line := Line + Rows[K][I];
      End;
      StdOut(TrimRightS(Line));
    End;
  End;
  JFree(J);
  W := 0;
  If W = 0 Then ;
  If Cnt > 0 Then ExitCodeV := 1;
End;

{ ---- explain / why ---- }

Procedure ExplainNode(N : PNode; Const Indent : AnsiString; Depth : LongInt; Var Txt : AnsiString; Var Visited : TStrArr);
Var Froms : TNodeArr; Es : TEdgeArr; K : LongInt; Ty, Fr : AnsiString; F : PNode; Links : TNodeArr;
    All : TNodeArr;
Begin
  EdgesIn(N, Froms, Es);
  { aussi par les liens }
  If (N^.Parent = Nil) And Not N^.IsRoot Then
  Begin
    All := LiveNodes;
    For K := 0 To High(All) Do
      If All[K]^.IsLink And (All[K]^.Target = N) Then
      Begin
        ExplainNode(All[K], Indent, Depth, Txt, Visited);
        Exit;
      End;
  End;
  SetLength(Links, 0);
  For K := 0 To High(Froms) Do
  Begin
    F := Froms[K];
    Case Es[K].Typ Of
      ET_DEV : Ty := 'dev ';
      ET_OPT : Ty := 'optional ';
      ET_PEER : Ty := 'peer ';
      ET_PEEROPT : Ty := 'peerOptional ';
    Else Ty := '';
    End;
    If F^.IsRoot Then Fr := 'the root project' Else Fr := NodePkgid(F);
    Txt := Txt + Indent + Ty + Es[K].Name + '@"' + Es[K].Spec + '" from ' + Fr + #10;
    If Not F^.IsRoot Then
    Begin
      If Depth > 60 Then Continue;
      { comme arborist : on peut revoir un noeud, mais pas boucler (chemin) }
      If IndexStr(Visited, F^.Loc) >= 0 Then Continue;
      AddStr(Visited, F^.Loc);
      If F^.Loc <> '' Then Txt := Txt + Indent + F^.Loc + #10;
      ExplainNode(F, Indent + '  ', Depth + 1, Txt, Visited);
      SetLength(Visited, Length(Visited) - 1);
    End;
  End;
End;

Function CmdExplain(Const Args : TStrArr) : Boolean;
Var Root : PJ; Nodes : TNodeArr; K, I, Found : LongInt; N : PNode; Txt, Flags : AnsiString; Visited : TStrArr; Sp : TSpec;
    Arr, O : PJ;
Begin
  Result := True;
  TreeOptions;
  If Length(Args) = 0 Then
  Begin
    UsageError('explain', '');
    Exit;
  End;
  Root := ReadProjectPkg;
  ResetTree;
  LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  Nodes := LiveNodes;
  Found := 0;
  Arr := JArrV;
  For I := 0 To High(Args) Do
  Begin
    Sp := ParseSpec(Args[I], LocalPrefix);
    For K := 0 To High(Nodes) Do
    Begin
      N := Nodes[K];
      If N^.IsRoot Or ((N^.Parent = Nil) And Not N^.IsLink) Then Continue;
      If Not ((N^.Name = Sp.Name) Or (N^.Loc = Args[I]) Or (N^.Loc = 'node_modules/' + Args[I])) Then Continue;
      If (Sp.Typ = 'range') And (Sp.FetchSpec <> '*') And Not Satisfies(N^.Version, Sp.FetchSpec) Then Continue;
      Inc(Found);
      Flags := '';
      If N^.Dev Then Flags := Flags + ' dev';
      If N^.Optional Then Flags := Flags + ' optional';
      If N^.Peer Then Flags := Flags + ' peer';
      If N^.InBundle Then Flags := Flags + ' bundled';
      If N^.Extraneous Then Flags := Flags + ' extraneous';
      Txt := NodePkgid(N) + Flags + #10 + N^.Loc + #10;
      SetLength(Visited, 0);
      ExplainNode(N, '  ', 0, Txt, Visited);
      If CfgBool('json') Then
      Begin
        O := JObjV;
        JSetS(O, 'name', PkgName(N));
        JSetS(O, 'version', N^.Version);
        JSetS(O, 'location', N^.Loc);
        JSet(O, 'isWorkspace', JBoolV(False));
        If N^.Dev Then JSet(O, 'dev', JBoolV(True));
        If N^.Optional Then JSet(O, 'optional', JBoolV(True));
        If N^.Peer Then JSet(O, 'peer', JBoolV(True));
        JAdd(Arr, O);
      End
      Else
      Begin
        If Found > 1 Then StdOut('');
        OutText(1, Txt);
      End;
    End;
  End;
  If CfgBool('json') Then StdOut(JStringify(Arr, '  '));
  JFree(Arr);
  If Found = 0 Then NpmFail('ENOMATCH', 'No dependencies found matching ' + JoinStr(Args, ' '), 1);
End;

{ ---- fund ---- }

Function FundUrl(F : PJ) : AnsiString;
Begin
  Result := '';
  If F = Nil Then Exit;
  If F^.K = JSTR Then Result := F^.S
  Else If F^.K = JOBJ Then Result := JS(F, 'url')
  Else If (F^.K = JARR) And (F^.N > 0) Then Result := FundUrl(F^.Vals[0]);
End;

{ ---- fund : arbre de libnpmfund (readTree) et affichage archy ---- }

Var
  FundSeen : TStrArr;

Function FundNorm(F : PJ) : PJ;
Var K : LongInt;
Begin
  If F = Nil Then
  Begin
    Result := Nil;
    Exit;
  End;
  If F^.K = JSTR Then
  Begin
    Result := JObjV;
    JSetS(Result, 'url', F^.S);
  End
  Else If F^.K = JARR Then
  Begin
    Result := JArrV;
    For K := 0 To F^.N - 1 Do JAdd(Result, FundNorm(F^.Vals[K]));
  End
  Else Result := JClone(F);
End;

Function FundValid(F : PJ) : Boolean;
Var U : AnsiString;
Begin
  U := FundUrl(F);
  Result := StartsWith(U, 'http://') Or StartsWith(U, 'https://');
End;

{ dependances financees de N (objet nom -> element) ; Trailing recoit les }
{ dependances financees des paquets non finances                         }
Function FundDeps(N : PNode; Var Trailing : PJ) : PJ;
Var Es : TEdgeArr; K, Q, C : LongInt; T : PNode; Item, Sub, Tr, F : PJ; Key : AnsiString;
    Ts : TNodeArr; Items : Array Of PJ;
Begin
  Result := JObjV;
  Trailing := Nil;
  Es := NodeEdges(N);
  { 1er passage (le map de libnpmfund) : tous les enfants directs sont }
  { marques "vus" avant toute descente                                 }
  SetLength(Ts, 0);
  SetLength(Items, 0);
  For K := 0 To High(Es) Do
  Begin
    T := ResolveDep(N, Es[K].Name);
    If T = Nil Then Continue;
    If T^.IsLink And (T^.Target <> Nil) Then T := T^.Target;
    If T^.Pkg = Nil Then Continue;
    Key := JS(T^.Pkg, 'name') + JS(T^.Pkg, 'version');
    If IndexStr(FundSeen, Key) >= 0 Then Continue;
    AddStr(FundSeen, Key);
    Item := JObjV;
    If JS(T^.Pkg, 'version') <> '' Then JSetS(Item, 'version', JS(T^.Pkg, 'version'));
    F := JGet(T^.Pkg, 'funding');
    If (F <> Nil) And FundValid(F) Then JSet(Item, 'funding', FundNorm(F));
    C := Length(Ts);
    SetLength(Ts, C + 1);
    SetLength(Items, C + 1);
    Ts[C] := T;
    Items[C] := Item;
  End;
  { 2e passage (le reduce) : descente }
  For K := 0 To High(Ts) Do
  Begin
    T := Ts[K];
    Item := Items[K];
    Sub := FundDeps(T, Tr);
    If Tr <> Nil Then
    Begin
      For Q := 0 To Tr^.N - 1 Do JSet(Sub, Tr^.Keys[Q], Tr^.Vals[Q]);
    End;
    If Sub^.N > 0 Then JSet(Item, 'dependencies', Sub);
    If JHas(Item, 'funding') Then JSet(Result, JS(T^.Pkg, 'name'), Item)
    Else If JHas(Item, 'dependencies') Then
    Begin
      If Trailing = Nil Then Trailing := JObjV;
      Sub := JGet(Item, 'dependencies');
      For Q := 0 To Sub^.N - 1 Do JSet(Trailing, Sub^.Keys[Q], Sub^.Vals[Q]);
    End;
  End;
End;

Function FundCountAll(O : PJ) : LongInt;
Var K : LongInt; D : PJ;
Begin
  Result := 0;
  D := JGet(O, 'dependencies');
  If Not JIsObj(D) Then Exit;
  For K := 0 To D^.N - 1 Do
  Begin
    If JHas(D^.Vals[K], 'funding') Then Inc(Result);
    Result := Result + FundCountAll(D^.Vals[K]);
  End;
End;

Type
  TFundItem = Record
    Lbl : AnsiString;
    Kids : TIntArr;
  End;

Var
  FundItems : Array Of TFundItem;
  FundUrls : TStrArr;
  FundUrlItem : TIntArr;

Function FundNew(Const L : AnsiString) : LongInt;
Begin
  Result := Length(FundItems);
  SetLength(FundItems, Result + 1);
  FundItems[Result].Lbl := L;
  SetLength(FundItems[Result].Kids, 0);
End;

{ visite de treeverse.depth : rend l'element (-1 : aucun) }
Function FundVisit(Const Name : AnsiString; O : PJ) : LongInt;
Var Ref, U : AnsiString; I, K, C : LongInt; D : PJ;
Begin
  Ref := Name;
  If JS(O, 'version') <> '' Then Ref := Ref + '@' + JS(O, 'version');
  U := '';
  If JGet(O, 'funding') <> Nil Then U := FundUrl(JGet(O, 'funding'));
  If U = '' Then Result := FundNew(Ref)
  Else
  Begin
    I := IndexStr(FundUrls, U);
    If I >= 0 Then
    Begin
      FundItems[FundUrlItem[I]].Lbl := FundItems[FundUrlItem[I]].Lbl + ', ' + Ref;
      Result := -1;
    End
    Else
    Begin
      Result := FundNew(U + #10 + LsChar(#226#148#148#226#148#128#226#148#128, '`--') + ' ' + Ref);
      AddStr(FundUrls, U);
      SetLength(FundUrlItem, Length(FundUrlItem) + 1);
      FundUrlItem[High(FundUrlItem)] := Result;
    End;
  End;
  D := JGet(O, 'dependencies');
  If JIsObj(D) Then
    For K := 0 To D^.N - 1 Do
    Begin
      C := FundVisit(D^.Keys[K], D^.Vals[K]);
      If (C >= 0) And (Result >= 0) Then
      Begin
        SetLength(FundItems[Result].Kids, Length(FundItems[Result].Kids) + 1);
        FundItems[Result].Kids[High(FundItems[Result].Kids)] := C;
      End;
    End;
End;

Function FundArchy(I : LongInt; Const Prefix : AnsiString) : AnsiString;
Var K : LongInt; Spl, Pfx2, Sub : AnsiString; Last, More : Boolean; Nodes : TIntArr;
Begin
  Nodes := FundItems[I].Kids;
  If Length(Nodes) > 0 Then Spl := #10 + Prefix + LsChar(#226#148#130, '|') + ' ' Else Spl := #10 + Prefix + '  ';
  Result := Prefix + JoinStr(SplitStr(FundItems[I].Lbl, #10), Spl) + #10;
  For K := 0 To High(Nodes) Do
  Begin
    Last := K = High(Nodes);
    More := Length(FundItems[Nodes[K]].Kids) > 0;
    If Last Then Pfx2 := Prefix + '  ' Else Pfx2 := Prefix + LsChar(#226#148#130, '|') + ' ';
    Sub := FundArchy(Nodes[K], Pfx2);
    Sub := Copy(Sub, Length(Pfx2) + 1, Length(Sub));
    If Last Then Result := Result + Prefix + LsChar(#226#148#148, '`') Else Result := Result + Prefix + LsChar(#226#148#156, '+');
    Result := Result + LsChar(#226#148#128, '-');
    If More Then Result := Result + LsChar(#226#148#172, '-') Else Result := Result + LsChar(#226#148#128, '-');
    Result := Result + ' ' + Sub;
  End;
End;

Function CmdFund(Const Args : TStrArr) : Boolean;
Var Root, J, D, Tr : PJ; Nodes : TNodeArr; K, Q, R : LongInt; S, U : AnsiString; N : PNode;
Begin
  Result := True;
  If CfgBool('global') Then
  Begin
    NpmFail('EFUNDGLOBAL', '`npm fund` does not support global packages', 1);
    Exit;
  End;
  TreeOptions;
  Root := ReadProjectPkg;
  ResetTree;
  LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  S := GetEnvVar('LC_ALL');
  If S = '' Then S := GetEnvVar('LC_CTYPE');
  If S = '' Then S := GetEnvVar('LANG');
  UnicodeOut := (Pos('UTF-8', UpperS(S)) > 0) Or (Pos('UTF8', UpperS(S)) > 0);
  If CfgWhere('unicode') <> L_DEF Then UnicodeOut := CfgBool('unicode');
  If IS_OS2 And (CfgWhere('unicode') = L_DEF) Then UnicodeOut := False;
  If Length(Args) > 0 Then
  Begin
    { npm fund <paquet> : l'adresse de financement }
    Nodes := LiveNodes;
    For K := 0 To High(Nodes) Do
    Begin
      N := Nodes[K];
      If N^.IsRoot Or (PkgName(N) <> Args[0]) Then Continue;
      U := FundUrl(JGet(N^.Pkg, 'funding'));
      If U = '' Then
      Begin
        NpmFail('', 'No valid funding method available for: ' + Args[0], 1);
        Exit;
      End;
      OpenUrl(U);
      Exit;
    End;
    NpmFail('', 'No valid funding method available for: ' + Args[0], 1);
    Exit;
  End;
  SetLength(FundSeen, 0);
  D := FundDeps(RootNode, Tr);
  If Tr <> Nil Then
    For Q := 0 To Tr^.N - 1 Do JSet(D, Tr^.Keys[Q], Tr^.Vals[Q]);
  J := JObjV;
  JSet(J, 'length', JNumV('0'));
  If JS(RootNode^.Pkg, 'name') <> '' Then JSetS(J, 'name', JS(RootNode^.Pkg, 'name'))
  Else JSetS(J, 'name', BaseName(LocalPrefix));
  If JS(RootNode^.Pkg, 'version') <> '' Then JSetS(J, 'version', JS(RootNode^.Pkg, 'version'));
  If FundValid(JGet(RootNode^.Pkg, 'funding')) Then JSet(J, 'funding', FundNorm(JGet(RootNode^.Pkg, 'funding')));
  JSet(J, 'dependencies', D);
  JSet(J, 'length', JNumV(IStr(FundCountAll(J))));
  If CfgBool('json') Then
  Begin
    StdOut(JStringify(J, '  '));
    JFree(J);
    Exit;
  End;
  SetLength(FundItems, 0);
  SetLength(FundUrls, 0);
  SetLength(FundUrlItem, 0);
  R := FundVisit(JS(J, 'name'), J);
  If R >= 0 Then OutText(1, FundArchy(R, '') + #10);
  JFree(J);
End;
{ ---- audit ---- }

Function CmdAudit(Const Args : TStrArr) : Boolean;
Var Root, V, Via, A, Out, Lk : PJ; K, J : LongInt; Txt : AnsiString; Names : TStrArr; Ns : TNodeArr;
    Cp, Cd, Co, Cpe : LongInt;
Begin
  Result := True;
  TreeOptions;
  If (Length(Args) > 0) And (Args[0] = 'signatures') Then
  Begin
    StdOut('audited 0 packages in ' + FmtMs(TickMs - StartMs));
    StdOut('');
    LogWarn('Zero Node.js: registry signature verification is not available');
    Exit;
  End;
  Root := ReadProjectPkg;
  If Root = Nil Then
  Begin
    FailNoPkgJson;
    Exit;
  End;
  If Not FileExists(LockPath) And Not DirExists(PathJoin(LocalPrefix, 'node_modules')) Then
  Begin
    NpmFail('ENOLOCK', 'audit This command requires an existing lockfile.' + #10 +
      'audit Try creating one first with: npm i --package-lock-only' + #10 +
      'audit Original error: loadVirtual requires existing shrinkwrap file', 1);
    Exit;
  End;
  If (Length(Args) > 0) And (Args[0] = 'fix') Then
  Begin
    ResetTree;
    LoadActual(LocalPrefix, JClone(Root));
    CalcDepFlags;
    If Not RunAudit(False) Then
    Begin
      NpmFail('EAUDITNOPJSON', 'audit endpoint returned an error', 1);
      Exit;
    End;
    SetLength(Names, 0);
    For K := 0 To AuditVulns^.N - 1 Do AddStr(Names, AuditVulns^.Keys[K]);
    If Length(Names) = 0 Then
    Begin
      StdOut('');
      StdOut('up to date, audited ' + IStr(InventoryCount) + ' packages in ' + FmtMs(TickMs - StartMs));
      StdOut('');
      StdOut('found 0 vulnerabilities');
      Exit;
    End;
    DoInstall(Names, M_UPDATE);
    Exit;
  End;
  { comme npm : l'arbre du verrou s'il existe, sinon node_modules }
  ResetTree;
  Lk := Nil;
  If FileRead(LockPath, Txt) Then Lk := JParse(Txt);
  If Lk <> Nil Then LoadVirtual(LocalPrefix, Root, Lk) Else LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  If Not RunAudit(False) Then
  Begin
    NpmFail('EAUDITNOPJSON', 'audit endpoint returned an error', 1);
    Exit;
  End;
  If CfgBool('json') Then
  Begin
    Out := JObjV;
    JSet(Out, 'auditReportVersion', JNumV('2'));
    JSet(Out, 'vulnerabilities', JClone(AuditVulns));
    V := AuditMetadata(False);
    JSet(Out, 'metadata', V);
    StdOut(JStringify(Out, '  '));
    JFree(Out);
  End
  Else If AuditTotal = 0 Then StdOut('found 0 vulnerabilities')
  Else
  Begin
    Txt := '# npm audit report' + #10#10;
    For K := 0 To AuditVulns^.N - 1 Do
    Begin
      V := AuditVulns^.Vals[K];
      Via := JGet(V, 'via');
      A := Via^.Vals[0];
      Txt := Txt + AuditVulns^.Keys[K] + '  ' + JS(A, 'vulnerable_versions') + #10;
      Txt := Txt + 'Severity: ' + JS(V, 'severity') + #10;
      For J := 0 To Via^.N - 1 Do
        Txt := Txt + JS(Via^.Vals[J], 'title') + ' - ' + JS(Via^.Vals[J], 'url') + #10;
      Txt := Txt + 'fix available via `npm audit fix`' + #10;
      For J := 0 To Via^.N - 1 Do
        If Pos(JS(Via^.Vals[J], 'node') + #10, Txt) = 0 Then Txt := Txt + JS(Via^.Vals[J], 'node') + #10;
      Txt := Txt + #10;
    End;
    Txt := Txt + AuditSummary;
    Txt := ReplaceAll(Txt, #10#10'Run `npm audit` for details.', '');
    StdOut(Txt);
    If CfgGet('audit-level') <> 'none' Then ExitCodeV := 1;
  End;
End;

{ ---- rebuild ---- }

Function CmdRebuild(Const Args : TStrArr) : Boolean;
Var Root : PJ; Nodes : TNodeArr; K, I : LongInt; Ev : AnsiString; N : PNode;
Begin
  Result := True;
  TreeOptions;
  GlobalMode := CfgBool('global');
  If GlobalMode Then LocalPrefix := DirName(GlobalModulesDir);
  Root := ReadProjectPkg;
  ResetTree;
  LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  Nodes := LiveNodes;
  For K := 0 To High(Nodes) Do
  Begin
    N := Nodes[K];
    If N^.IsRoot Or (N^.Parent = Nil) Then Continue;
    If (Length(Args) > 0) And Not ArgMatches(N, Args) Then Continue;
    If CfgBool('bin-links') Then LinkNodeBins(N);
  End;
  If Not CfgBool('ignore-scripts') Then
    For I := 0 To 2 Do
    Begin
      Case I Of
        0 : Ev := 'preinstall';
        1 : Ev := 'install';
      Else Ev := 'postinstall';
      End;
      For K := High(Nodes) DownTo 0 Do
      Begin
        N := Nodes[K];
        If N^.IsRoot Or (N^.Parent = Nil) Or N^.IsLink Then Continue;
        If (Length(Args) > 0) And Not ArgMatches(N, Args) Then Continue;
        If RunPkgScript(N, Ev, False) <> 0 Then
        Begin
          ReportTreeErr;
          Exit;
        End;
      End;
    End;
  StdOut('rebuilt dependencies successfully');
End;

{ ---- link ---- }

Function CmdLink(Const Args : TStrArr) : Boolean;
Var A : TStrArr; K : LongInt; Nm, Cwd, Gdir, Ind, Nl : AnsiString; P : PJ; N : PNode; Sp : TSpec;
Begin
  Result := True;
  Cwd := LocalPrefix;
  If Length(Args) = 0 Then
  Begin
    { npm link : lien global vers ce paquet }
    P := JReadFile(PathJoin(Cwd, 'package.json'), Ind, Nl);
    If P = Nil Then
    Begin
      FailNoPkgJson;
      Exit;
    End;
    Nm := JS(P, 'name');
    SetLength(A, 1);
    A[0] := 'file:' + Cwd;
    CfgSetCli('global', 'true');
    CfgSetCli('save', 'false');
    Result := DoInstall(A, M_LINK);
    Exit;
  End;
  { npm link <nom> : lien vers le paquet global (lie d'abord s'il manque) }
  SetLength(A, 0);
  Gdir := GlobalModulesDir;
  For K := 0 To High(Args) Do
  Begin
    Sp := ParseSpec(Args[K], Cwd);
    If (Sp.Typ = 'directory') Then
    Begin
      AddStr(A, 'file:' + Sp.FetchSpec);
      Continue;
    End;
    Nm := Sp.Name;
    If Not PathExists(PathJoin(Gdir, ToNative(Nm))) Then
    Begin
      LogWarn('Zero Node.js: ' + Nm + ' is not linked globally; installing it globally first');
      SetLength(Ind, 0);
      CfgSetCli('global', 'true');
      DoInstall(Copy(Args, K, 1), M_INSTALL);
      CfgSetCli('global', 'false');
      LocalPrefix := Cwd;
    End;
    If PathKind(PathJoin(Gdir, ToNative(Nm))) = 3 Then AddStr(A, 'file:' + ReadLinkTarget(PathJoin(Gdir, ToNative(Nm))))
    Else If FileExists(PathJoin(PathJoin(Gdir, ToNative(Nm)), '.zlink')) And FileRead(PathJoin(PathJoin(Gdir, ToNative(Nm)), '.zlink'), Ind) Then
      AddStr(A, 'file:' + TrimS(Ind))
    Else AddStr(A, 'file:' + PathJoin(Gdir, ToNative(Nm)));
  End;
  If CfgWhere('save') <> L_CLI Then CfgSetCli('save', 'false');
  N := Nil;
  If N = Nil Then ;
  Result := DoInstall(A, M_LINK);
End;

{ ---- dedupe / find-dupes ---- }

Function CmdDedupe(DryRun : Boolean) : Boolean;
Var Root : PJ; Nodes : TNodeArr; K : LongInt; N, Top : PNode; Moved : Boolean; Froms : TNodeArr; Es : TEdgeArr;
    J : LongInt; Ok : Boolean; Pass : LongInt; Aud : Boolean; Txt : AnsiString; Lk : PJ;
Begin
  Result := True;
  TreeOptions;
  Root := ReadProjectPkg;
  If Root = Nil Then
  Begin
    FailNoPkgJson;
    Exit;
  End;
  ResetTree;
  LoadActual(LocalPrefix, JClone(Root));
  SnapshotActual;
  { comme npm : on part du verrou s'il existe (il garde les paquets }
  { optionnels des autres plateformes)                             }
  If FileRead(LockPath, Txt) Then
  Begin
    Lk := JParse(Txt);
    If Lk <> Nil Then
    Begin
      ResetTree;
      LoadVirtual(LocalPrefix, JClone(Root), Lk);
    End;
  End;
  CalcDepFlags;
  For Pass := 1 To 3 Do
  Begin
    Moved := False;
    Nodes := LiveNodes;
    For K := 0 To High(Nodes) Do
    Begin
      N := Nodes[K];
      If N^.Gone Or N^.IsRoot Or (N^.Parent = Nil) Or (N^.Parent = RootNode) Or N^.IsLink Or N^.InBundle Then Continue;
      Top := FindChild(RootNode, N^.Name);
      EdgesIn(N, Froms, Es);
      Ok := True;
      For J := 0 To High(Froms) Do
        If Not IsDescendantOf(Froms[J], N) Then
        Begin
          If (Top <> Nil) And Not NodeSatisfies(Top, Es[J].Name, Es[J].Spec) Then Ok := False;
          If (Top = Nil) And Not NodeSatisfies(N, Es[J].Name, Es[J].Spec) Then Ok := False;
        End;
      If Not Ok Then Continue;
      If Top <> Nil Then
      Begin
        { les dependants passent au paquet du haut }
        N^.Gone := True;
        For J := 0 To High(Froms) Do
          If Not IsDescendantOf(Froms[J], N) And (ResolveDep(Froms[J], N^.Name) <> Top) Then Ok := False;
        N^.Gone := False;
        If Ok Then
        Begin
          DetachNode(N);
          Moved := True;
        End;
      End;
    End;
    If Not Moved Then Break;
  End;
  CalcDepFlags;
  If Not DryRun Then CfgSetCli('dry-run', 'false') Else CfgSetCli('dry-run', 'true');
  If Not Reify(DryRun) Then
  Begin
    ReportTreeErr;
    Exit;
  End;
  If Not DryRun Then
  Begin
    WriteHiddenLock;
    If CfgBool('package-lock') Then FileWrite(LockPath, LockText(BuildLock(False), '  '));
  End;
  Aud := CfgBool('audit') And Not DryRun;
  If Aud Then Aud := RunAudit(True);
  PrintSummary(Aud);
End;

{ ---- shrinkwrap ---- }

Function CmdShrinkwrap : Boolean;
Var A, B : AnsiString;
Begin
  Result := True;
  A := PathJoin(LocalPrefix, 'package-lock.json');
  B := PathJoin(LocalPrefix, 'npm-shrinkwrap.json');
  If FileExists(B) Then
  Begin
    LogNotice('npm-shrinkwrap.json up to date');
    Exit;
  End;
  If Not FileExists(A) Then
  Begin
    CfgSetCli('package-lock-only', 'true');
    CfgSetCli('audit', 'false');
    DoInstall(Nil, M_LOCKONLY);
  End;
  If FileExists(A) And RenamePath(A, B) Then LogNotice('package-lock.json has been renamed to npm-shrinkwrap.json')
  Else LogNotice('created a lockfile as npm-shrinkwrap.json');
End;
{ ==================================================================== }
{ Partie 15 - Commandes (2) : run-script, exec, init, view, pack,       }
{   publish, config, cache, search, version, pkg, et les commandes du   }
{   registre (dist-tag, owner, access, star, token, whoami...)          }
{ ==================================================================== }

{ ---- util.inspect de Node (pour npm view) ---- }

Var
  InsIndent, InsCurDepth : LongInt;

Function InsQuote(Const S : AnsiString) : AnsiString;
Var Q : Char; K : LongInt; R : AnsiString;
Begin
  Q := '''';
  If (Pos('''', S) > 0) Then
  Begin
    If Pos('"', S) = 0 Then Q := '"'
    Else If Pos('`', S) = 0 Then Q := '`';
  End;
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If S[K] = Q Then R := R + '\' + Q
    Else If S[K] = '\' Then R := R + '\\'
    Else If S[K] = #10 Then R := R + '\n'
    Else If S[K] = #9 Then R := R + '\t'
    Else If S[K] = #13 Then R := R + '\r'
    Else If S[K] < ' ' Then R := R + '\x' + LowerS(HexStr(S[K]))
    Else R := R + S[K];
  End;
  Result := Q + R + Q;
End;

Function InsKey(Const K : AnsiString) : AnsiString;
Var I : LongInt; Ok : Boolean;
Begin
  Ok := (K <> '') And (K[1] In ['a'..'z', 'A'..'Z', '_']);
  For I := 2 To Length(K) Do
    If Not (K[I] In ['a'..'z', 'A'..'Z', '_', '0'..'9']) Then Ok := False;
  If Ok Then Result := K Else Result := InsQuote(K);
End;

Function InsValue(P : PJ; Depth : LongInt) : AnsiString; Forward;

Function InsGroup(Var Outp : TStrArr; P : PJ) : TStrArr;
Var Total, MaxL, I, J, Cols, OutLen, Mx : LongInt; DataLen, MaxLine : TIntArr; ActualMax : LongInt;
    AvgBias, BiasedMax : Double; Str : AnsiString; PadStart : Boolean;
Begin
  Result := Outp;
  OutLen := Length(Outp);
  Total := 0; MaxL := 0;
  SetLength(DataLen, OutLen);
  For I := 0 To OutLen - 1 Do
  Begin
    DataLen[I] := Length(Outp[I]);
    Total := Total + DataLen[I] + 2;
    If DataLen[I] > MaxL Then MaxL := DataLen[I];
  End;
  ActualMax := MaxL + 2;
  If (ActualMax * 3 + InsIndent < 80) And ((Total / ActualMax > 5) Or (MaxL <= 6)) Then
  Begin
    AvgBias := Sqrt(ActualMax - Total / OutLen);
    BiasedMax := ActualMax - 3 - AvgBias;
    If BiasedMax < 1 Then BiasedMax := 1;
    Cols := Round(Sqrt(2.5 * BiasedMax * OutLen) / BiasedMax);
    If (80 - InsIndent) Div ActualMax < Cols Then Cols := (80 - InsIndent) Div ActualMax;
    If Cols > 12 Then Cols := 12;
    If Cols > 15 Then Cols := 15;
    If Cols <= 1 Then Exit;
    SetLength(MaxLine, Cols);
    For I := 0 To Cols - 1 Do
    Begin
      Mx := 0;
      J := I;
      While J < OutLen Do
      Begin
        If DataLen[J] > Mx Then Mx := DataLen[J];
        J := J + Cols;
      End;
      MaxLine[I] := Mx + 2;
    End;
    PadStart := True;
    For I := 0 To P^.N - 1 Do
      If P^.Vals[I]^.K <> JNUM Then PadStart := False;
    SetLength(Result, 0);
    I := 0;
    While I < OutLen Do
    Begin
      Mx := I + Cols;
      If Mx > OutLen Then Mx := OutLen;
      Str := '';
      J := I;
      While J < Mx - 1 Do
      Begin
        If PadStart Then Str := Str + PadL(Outp[J] + ', ', MaxLine[J - I])
        Else Str := Str + PadR(Outp[J] + ', ', MaxLine[J - I]);
        Inc(J);
      End;
      If PadStart Then Str := Str + PadL(Outp[J], MaxLine[J - I] - 2)
      Else Str := Str + Outp[J];
      AddStr(Result, Str);
      I := I + Cols;
    End;
  End;
End;

Function InsValue(P : PJ; Depth : LongInt) : AnsiString;
Var Outp, G : TStrArr; K, Total, Start : LongInt; Ind, Br0, Br1, Sv : AnsiString; Lines : TStrArr;
Begin
  If P = Nil Then
  Begin
    Result := 'undefined';
    Exit;
  End;
  Case P^.K Of
    JNULL : Result := 'null';
    JTRUE : Result := 'true';
    JFALSE : Result := 'false';
    JNUM : Result := P^.S;
    JSTR :
      Begin
        If (Length(P^.S) > 16) And (Length(P^.S) > 80 - InsIndent - 4) And (Pos(#10, P^.S) > 0) And
           (Pos(#10, P^.S) < Length(P^.S)) Then
        Begin
          Lines := SplitStr(P^.S, #10);
          Result := '';
          For K := 0 To High(Lines) Do
          Begin
            If K < High(Lines) Then Sv := InsQuote(Lines[K] + #10) Else Sv := InsQuote(Lines[K]);
            If (K = High(Lines)) And (Lines[K] = '') Then Break;
            If Result <> '' Then Result := Result + ' +' + #10 + RepStr(' ', InsIndent + 2);
            Result := Result + Sv;
          End;
        End
        Else Result := InsQuote(P^.S);
      End;
  Else
    Begin
      InsCurDepth := Depth;
      If P^.K = JARR Then
      Begin
        Br0 := '['; Br1 := ']';
      End
      Else
      Begin
        Br0 := '{'; Br1 := '}';
      End;
      If P^.N = 0 Then
      Begin
        Result := Br0 + Br1;
        Exit;
      End;
      If Depth > 5 Then
      Begin
        If P^.K = JARR Then Result := '[Array]' Else Result := '[Object]';
        Exit;
      End;
      SetLength(Outp, P^.N);
      For K := 0 To P^.N - 1 Do
      Begin
        InsIndent := InsIndent + 2;
        If P^.K = JARR Then Outp[K] := InsValue(P^.Vals[K], Depth + 1)
        Else Outp[K] := InsKey(P^.Keys[K]) + ': ' + InsValue(P^.Vals[K], Depth + 1);
        InsIndent := InsIndent - 2;
      End;
      G := Outp;
      If (P^.K = JARR) And (Length(Outp) > 6) Then G := InsGroup(Outp, P);
      If (InsCurDepth - Depth < 3) And (Length(G) = Length(Outp)) Then
      Begin
        Start := Length(Outp) + InsIndent + Length(Br0) + 10;
        Total := Length(Outp) + Start;
        For K := 0 To High(Outp) Do Total := Total + Length(Outp[K]);
        If Total <= 80 Then
        Begin
          Sv := JoinStr(Outp, ', ');
          If Pos(#10, Sv) = 0 Then
          Begin
            Result := Br0 + ' ' + Sv + ' ' + Br1;
            Exit;
          End;
        End;
      End;
      Ind := #10 + RepStr(' ', InsIndent);
      Result := Br0 + Ind + '  ' + JoinStr(G, ',' + Ind + '  ') + Ind + Br1;
    End;
  End;
End;

Function Inspect(P : PJ) : AnsiString;
Begin
  InsIndent := 0;
  InsCurDepth := 0;
  Result := InsValue(P, 0);
End;

{ ---- run-script ---- }

Function IsLifecycleName(Const S : AnsiString) : Boolean;
Begin
  Result := (S = 'prepare') Or (S = 'prepublishOnly') Or (S = 'prepack') Or (S = 'postpack') Or
    (S = 'dependencies') Or (S = 'install') Or (S = 'preinstall') Or (S = 'postinstall') Or
    (S = 'test') Or (S = 'start') Or (S = 'stop') Or (S = 'restart') Or (S = 'version') Or
    (S = 'preversion') Or (S = 'postversion') Or (S = 'publish') Or (S = 'prepublish') Or
    (S = 'postpublish') Or (S = 'uninstall') Or (S = 'preuninstall') Or (S = 'postuninstall') Or
    (S = 'shrinkwrap') Or (S = 'pretest') Or (S = 'posttest') Or (S = 'prestart') Or (S = 'poststart') Or
    (S = 'prestop') Or (S = 'poststop') Or (S = 'prerestart') Or (S = 'postrestart');
End;

Procedure ListScripts(P : PJ);
Var S : PJ; K : LongInt; Life, Other : TStrArr; Id : AnsiString;
Begin
  S := JGet(P, 'scripts');
  If Not JIsObj(S) Or (S^.N = 0) Then Exit;
  Id := JS(P, 'name') + '@' + JS(P, 'version');
  If CfgBool('json') Then
  Begin
    StdOut(JStringify(S, '  '));
    Exit;
  End;
  If CfgBool('parseable') Then
  Begin
    For K := 0 To S^.N - 1 Do StdOut(S^.Keys[K] + ':' + JText(S^.Vals[K]));
    Exit;
  End;
  SetLength(Life, 0);
  SetLength(Other, 0);
  For K := 0 To S^.N - 1 Do
    If IsLifecycleName(S^.Keys[K]) Then AddStr(Life, S^.Keys[K]) Else AddStr(Other, S^.Keys[K]);
  If Length(Life) > 0 Then
  Begin
    StdOut('Lifecycle scripts included in ' + Id + ':');
    For K := 0 To High(Life) Do
    Begin
      StdOut('  ' + Life[K]);
      StdOut('    ' + JS(S, Life[K]));
    End;
  End;
  If Length(Other) > 0 Then
  Begin
    StdOut('available via `npm run-script`:');
    For K := 0 To High(Other) Do
    Begin
      StdOut('  ' + Other[K]);
      StdOut('    ' + JS(S, Other[K]));
    End;
  End;
End;

Function CmdRunScript(Const Args0 : TStrArr; Const Fixed : AnsiString) : Boolean;
Var P, S : PJ; Name, Cmd : AnsiString; Extra, Args : TStrArr; K, Code : LongInt; Root : TNode; Ind, Nl : AnsiString;
    Dir : AnsiString;
Begin
  Result := True;
  Args := Args0;
  If Fixed <> '' Then
  Begin
    SetLength(Args, Length(Args0) + 1);
    Args[0] := Fixed;
    For K := 0 To High(Args0) Do Args[K + 1] := Args0[K];
  End;
  Dir := LocalPrefix;
  P := JReadFile(PathJoin(Dir, 'package.json'), Ind, Nl);
  If P = Nil Then
  Begin
    If FileExists(PathJoin(Dir, 'package.json')) Then FailJsonParse(PathJoin(Dir, 'package.json'))
    Else FailNoPkgJson;
    Exit;
  End;
  If Length(Args) = 0 Then
  Begin
    ListScripts(P);
    Exit;
  End;
  Name := Args[0];
  SetLength(Extra, 0);
  For K := 1 To High(Args) Do
    If Not ((K = 1) And (Args[K] = '--')) Then AddStr(Extra, Args[K]);
  S := JGet(P, 'scripts');
  Cmd := JS(S, Name);
  If Not JHas(S, Name) Then
  Begin
    If (Name = 'start') And FileExists(PathJoin(Dir, 'server.js')) Then Cmd := 'node server.js'
    Else If (Name = 'restart') And (JHas(S, 'start') Or JHas(S, 'stop')) Then
    Begin
      SetLength(Args, 0);
      If JHas(S, 'stop') Then CmdRunScript(Extra, 'stop');
      If ExitCodeV = 0 Then CmdRunScript(Extra, 'start');
      Exit;
    End
    Else If CfgBool('if-present') Then Exit
    Else
    Begin
      If (Name = 'stop') Then Exit;
      LogError('Missing script: "' + Name + '"');
      LogError('');
      LogError('To see a list of scripts, run:');
      LogError('  npm run');
      LogFinalLine;
      ExitCodeV := 1;
      Exit;
    End;
  End;
  FillChar(Root, SizeOf(Root), 0);
  Root.IsRoot := True;
  Root.Pkg := P;
  { pre<nom>, <nom>, post<nom> }
  If Not CfgBool('ignore-scripts') And (JS(S, 'pre' + Name) <> '') Then
  Begin
    Code := RunOneScript(Dir, P, 'pre' + Name, JS(S, 'pre' + Name), Nil, LogLevel > 0, False);
    If Code <> 0 Then
    Begin
      ExitCodeV := Code;
      Exit;
    End;
  End;
  Code := RunOneScript(Dir, P, Name, Cmd, Extra, LogLevel > 0, False);
  If Code <> 0 Then
  Begin
    ExitCodeV := Code;
    Exit;
  End;
  If Not CfgBool('ignore-scripts') And (JS(S, 'post' + Name) <> '') Then
  Begin
    Code := RunOneScript(Dir, P, 'post' + Name, JS(S, 'post' + Name), Nil, LogLevel > 0, False);
    If Code <> 0 Then ExitCodeV := Code;
  End;
End;

{ ---- exec (npx) ---- }

Function FindLocalBin(Const Name : AnsiString) : AnsiString;
Var D, P, B : AnsiString;
Begin
  Result := '';
  D := LocalPrefix;
  Repeat
    B := PathJoin(PathJoin(PathJoin(D, 'node_modules'), '.bin'), Name);
    If IS_OS2 Then
    Begin
      If FileExists(B + '.cmd') Then
      Begin
        Result := B;
        Exit;
      End;
    End
    Else If PathExists(B) Then
    Begin
      Result := B;
      Exit;
    End;
    P := DirName(D);
    If (P = D) Or (P = '') Then Break;
    D := P;
  Until False;
  B := PathJoin(GlobalBinDir, Name);
  If IS_OS2 Then
  Begin
    If FileExists(B + '.cmd') Then Result := B;
  End
  Else If PathExists(B) Then Result := B;
End;

{ lance un executable de .bin avec ses arguments ; OS2-Zero : directement
  par node quand le lanceur designe node }
Function RunBin(Const Bin : AnsiString; Const Args : TStrArr; Const PathPre : AnsiString) : LongInt;
Var T, Line, Prog : AnsiString; A : TStrArr; K, P1, P2 : LongInt;
Begin
  SetLength(EnvSaveN, 0);
  SetLength(EnvSaveV, 0);
  If PathPre <> '' Then EnvPush('PATH', FitPath(PathPre));
  EnvPush('npm_command', 'exec');
  EnvPush('npm_lifecycle_event', 'npx');
  EnvPush('npm_config_user_agent', CfgGet('user-agent'));
  If IS_OS2 Then
  Begin
    { le lanceur .cmd : "@ECHO OFF" puis PROG "CIBLE" %1... }
    Prog := '';
    If FileRead(Bin + '.cmd', T) Then
    Begin
      Line := Copy(T, Pos(#10, T) + 1, Length(T));
      P1 := Pos('"', Line);
      P2 := Pos('" %1', Line);
      If (P1 > 0) And (P2 > P1) Then
      Begin
        Prog := TrimS(Copy(Line, 1, P1 - 1));
        SetLength(A, 1);
        A[0] := Copy(Line, P1 + 1, P2 - P1 - 1);
        For K := 0 To High(Args) Do AddStr(A, Args[K]);
        Result := RunProg(Prog, A, GetCwd, '');
      End;
    End;
    If Prog = '' Then
    Begin
      Line := Bin + '.cmd';
      For K := 0 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
      {$IFDEF OS2PC}
      Result := RunCmdLine('C:\CMD.EXE /C ' + Line, GetCwd, '');
      {$ENDIF}
    End;
  End
  Else
  Begin
    SetLength(A, 1);
    A[0] := Bin;
    For K := 0 To High(Args) Do AddStr(A, Args[K]);
    {$IFNDEF OS2PC}
    Result := SpawnWait(A, GetCwd, '', '');
    {$ENDIF}
  End;
  EnvPopAll;
End;

Function BinFromManifest(M : PJ) : AnsiString;
Var B : PJ; Nm : AnsiString;
Begin
  Result := '';
  B := JGet(M, 'bin');
  Nm := JS(M, 'name');
  If Pos('/', Nm) > 0 Then Nm := Copy(Nm, Pos('/', Nm) + 1, Length(Nm));
  If (B <> Nil) And (B^.K = JSTR) Then Result := Nm
  Else If JIsObj(B) Then
  Begin
    If B^.N = 1 Then Result := B^.Keys[0]
    Else If JHas(B, Nm) Then Result := Nm;
  End;
End;

Function AskYes(Const Q : AnsiString) : Boolean;
Var L : AnsiString;
Begin
  OutText(1, Q);
  If Not ReadStdLine(L) Then L := '';
  L := LowerS(TrimS(L));
  Result := (L = '') Or (L = 'y') Or (L = 'yes');
End;

Function CmdExec(Const Args0 : TStrArr) : Boolean;
Var Pkgs, Args, Need, Specs : TStrArr; K : LongInt; Cmd, Bin, Hash, Dir, Saved, BinPath, Nm, Call : AnsiString;
    Sp : TSpec; Man : PJ; D : TDepInfo; P : PJ; Yes, Ok : Boolean; SavedLvl : LongInt; SavedRoot : PNode;
    PathPre, Sep : AnsiString; A : TStrArr; Code : LongInt;
Begin
  Result := True;
  Args := Args0;
  If (Length(Args) > 0) And (Args[0] = '--') Then Args := Copy(Args, 1, Length(Args));
  Pkgs := CfgList('package');
  Call := CfgGet('call');
  If (Call <> '') And (Length(Args) > 0) Then
  Begin
    UsageError('exec', '');
    Exit;
  End;
  If (Length(Args) = 0) And (Call = '') Then
  Begin
    If Length(Pkgs) = 0 Then
    Begin
      { mode interactif (libnpmexec) : l'interpreteur de scripts, avec
        node_modules/.bin dans le PATH }
      If IS_OS2 Then Sep := ';' Else Sep := ':';
      If StdInIsTTY Then
        StdOut(#10'Entering npm script environment at location:'#10 + GetCwd + #10'Type ''exit'' or ^D when finished'#10);
      SetLength(EnvSaveN, 0);
      SetLength(EnvSaveV, 0);
      EnvPush('PATH', ScriptPath(LocalPrefix));
      Cmd := ScriptShellFor('', Saved);
{$IFDEF OS2PC}
      Code := RunCmdLine(Cmd, GetCwd, '');
{$ELSE}
      SetLength(A, 1);
      A[0] := Cmd;
      Code := SpawnWait(A, GetCwd, '', '');
{$ENDIF}
      EnvPopAll;
      ExitCodeV := Code;
      Exit;
    End;
  End;
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  PathPre := '';
  { paquets a installer : --package, sinon le premier argument }
  SetLength(Need, 0);
  SetLength(Specs, 0);
  If (Length(Pkgs) = 0) And (Call = '') Then
  Begin
    Cmd := Args[0];
    BinPath := '';
    If Not CfgBool('ignore-existing') Then BinPath := FindLocalBin(Cmd);
    If (BinPath = '') And (Pos('/', Cmd) = 0) Then
    Begin
      Sp := ParseSpec(Cmd, GetCwd);
      If Sp.Name = '' Then Sp.Name := Cmd;
      BinPath := FindLocalBin(BaseName(Sp.Name));
      If BinPath <> '' Then Cmd := BaseName(Sp.Name);
    End;
    If BinPath <> '' Then
    Begin
      ExitCodeV := RunBin(BinPath, Copy(Args, 1, Length(Args)), ScriptPathPre(LocalPrefix));
      Exit;
    End;
    AddStr(Pkgs, Args[0]);
  End;
  { installation dans le cache _npx/<hash> }
  For K := 0 To High(Pkgs) Do AddStr(Specs, Pkgs[K]);
  SortStrArr(Specs, False);
  Hash := Copy(HexStr(Sha512Of(JoinStr(Specs, #10))), 1, 16);
  Dir := PathJoin(PathJoin(CacheDir, '_npx'), Hash);
  P := JObjV;
  JSet(P, 'dependencies', JObjV);
  Ok := True;
  For K := 0 To High(Pkgs) Do
  Begin
    Sp := ParseSpec(Pkgs[K], GetCwd);
    Nm := Sp.Name;
    If Nm = '' Then
    Begin
      If Not FetchDepInfo('', Pkgs[K], D) Then
      Begin
        TreeErrCode := D.ErrCode; TreeErr := D.Err;
        ReportTreeErr;
        Exit;
      End;
      Nm := JS(D.Man, 'name');
    End
    Else
    Begin
      If Not FetchDepInfo(Nm, Sp.RawSpec, D) Then
      Begin
        If D.ErrCode = 'E404' Then
        Begin
          RegErrCode := 'E404'; RegErrMsg := D.Err;
          ReportRegErr(Nm + '@' + Sp.RawSpec);
        End
        Else
        Begin
          TreeErrCode := D.ErrCode; TreeErr := D.Err;
          ReportTreeErr;
        End;
        Exit;
      End;
    End;
    JSetS(JGet(P, 'dependencies'), Nm, Sp.RawSpec);
    If Sp.Typ <> 'range' Then JSetS(JGet(P, 'dependencies'), Nm, Pkgs[K]);
    If IsRegistrySpec(Sp) Then JSetS(JGet(P, 'dependencies'), Nm, Sp.RawSpec);
    If (Sp.Typ = 'tag') Or (Sp.RawSpec = '*') Then JSetS(JGet(P, 'dependencies'), Nm, '^' + JS(D.Man, 'version'));
    { deja installe et a jour ? }
    Man := JReadFile(PathJoin(PathJoin(PathJoin(Dir, 'node_modules'), ToNative(Nm)), 'package.json'), Saved, Saved);
    If (Man = Nil) Or (JS(Man, 'version') <> JS(D.Man, 'version')) Then
    Begin
      Ok := False;
      AddStr(Need, Nm + '@' + JS(D.Man, 'version'));
    End;
    If (K = 0) And (Call = '') And (Length(CfgList('package')) = 0) Then
    Begin
      Bin := BinFromManifest(D.Man);
      If Bin = '' Then
      Begin
        NpmFail('', 'could not determine executable to run', 1);
        Exit;
      End;
    End;
  End;
  If Not Ok Then
  Begin
    Yes := CfgBool('yes');
    If CfgWhere('yes') >= 0 Then
    Begin
      If Not Yes Then
      Begin
        LogError('canceled');
        LogFinalLine;
        ExitCodeV := 1;
        Exit;
      End;
    End
    Else If StdInIsTTY And StdOutIsTTY Then
    Begin
      Saved := 'Need to install the following packages:' + #10;
      For K := 0 To High(Need) Do Saved := Saved + Need[K] + #10;
      If Not AskYes(Saved + 'Ok to proceed? (y) ') Then
      Begin
        LogError('canceled');
        LogFinalLine;
        ExitCodeV := 1;
        Exit;
      End;
    End
    Else
    Begin
      If Length(Need) = 1 Then LogWarn('exec The following package was not found and will be installed: ' + Need[0])
      Else LogWarn('exec The following packages were not found and will be installed: ' + JoinStr(Need, ', '));
    End;
    MakeDirs(Dir);
    FileWrite(PathJoin(Dir, 'package.json'), JStringify(P, '  ') + #10);
    Saved := LocalPrefix;
    SavedLvl := LogLevel;
    LocalPrefix := Dir;
    If LogLevel > 1 Then LogLevel := 1;
    CfgSetCli('audit', 'false');
    CfgSetCli('fund', 'false');
    CfgSetCli('save', 'false');
    CfgSetCli('global', 'false');
    SavedRoot := RootNode;
    A := Nil;
    QuietSummary := True;
    Ok := DoInstall(A, M_INSTALL);
    QuietSummary := False;
    LocalPrefix := Saved;
    LogLevel := SavedLvl;
    If ExitCodeV <> 0 Then Exit;
    If SavedRoot = Nil Then ;
  End;
  PathPre := PathJoin(PathJoin(Dir, 'node_modules'), '.bin') + Sep + ScriptPathPre(LocalPrefix);
  If Call <> '' Then
  Begin
    { -c : commande passee a l'interpreteur, comme le script "npx" du
      package.json du projet (libnpmexec/run-script.js) }
    P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Saved, Nm);
    If P = Nil Then P := JObjV;
    If Not JIsObj(JGet(P, 'scripts')) Then JSet(P, 'scripts', JObjV);
    JSetS(JGet(P, 'scripts'), 'npx', Call);
    ScriptExtraPath := PathJoin(PathJoin(Dir, 'node_modules'), '.bin') + Sep;
    SetLength(A, 0);
    Code := RunOneScript(GetCwd, P, 'npx', Call, A, False, False);
    ScriptExtraPath := '';
    ExitCodeV := Code;
    Exit;
  End;
  If Length(CfgList('package')) > 0 Then
  Begin
    If Length(Args) = 0 Then
    Begin
      UsageError('exec', 'Must provide a command to run');
      Exit;
    End;
    Bin := Args[0];
    Args := Copy(Args, 1, Length(Args));
  End
  Else Args := Copy(Args, 1, Length(Args));
  BinPath := PathJoin(PathJoin(PathJoin(Dir, 'node_modules'), '.bin'), Bin);
  If Not (FileExists(BinPath + '.cmd') Or PathExists(BinPath)) Then BinPath := FindLocalBin(Bin);
  If BinPath = '' Then
  Begin
    { une commande du systeme (ex. npx -p x -- node ...) }
    Cmd := Bin;
    For K := 0 To High(Args) Do Cmd := Cmd + ' ' + QuoteArg(Args[K]);
    SetLength(EnvSaveN, 0);
    SetLength(EnvSaveV, 0);
    EnvPush('PATH', FitPath(PathPre));
    ExitCodeV := RunShell(ScriptShellFor(Cmd, Saved), Cmd, GetCwd);
    EnvPopAll;
    Exit;
  End;
  ExitCodeV := RunBin(BinPath, Args, PathPre);
End;

{ ---- init ---- }

Function NiceName(Const S : AnsiString) : AnsiString;
Begin
  Result := S;
  If StartsWith(Result, 'node-') Then Delete(Result, 1, 5);
  If EndsWith(Result, '.js') Or EndsWith(Result, '-js') Then Delete(Result, Length(Result) - 2, 3);
  Result := LowerS(ReplaceChar(TrimS(Result), ' ', '-'));
End;

Function Prompt(Const Q, Def : AnsiString) : AnsiString;
Var L : AnsiString;
Begin
  If Def <> '' Then OutText(1, Q + ': (' + Def + ') ') Else OutText(1, Q + ': ');
  If Not ReadStdLine(L) Then L := '';
  L := TrimS(L);
  If L = '' Then Result := Def Else Result := L;
End;

Function CmdInit(Const Args : TStrArr) : Boolean;
Var P, Old, S, A : PJ; Dir, Nm, Ver, Desc, Main, Test, Repo, Kw, Author, Lic, Txt, Ind, Nl, Pkg, Scope : AnsiString;
    Yes : Boolean; K : LongInt; Words, XArgs : TStrArr;
Begin
  Result := True;
  { npm init <initialiseur> -> npm exec create-<initialiseur> }
  If (Length(Args) > 0) And (Args[0] <> '') And (Args[0][1] <> '-') Then
  Begin
    Pkg := Args[0];
    If StartsWith(Pkg, '@') Then
    Begin
      If Pos('/', Pkg) = 0 Then Pkg := Pkg + '/create'
      Else
      Begin
        Scope := Copy(Pkg, 1, Pos('/', Pkg));
        Pkg := Scope + 'create-' + Copy(Pkg, Pos('/', Pkg) + 1, Length(Pkg));
      End;
    End
    Else Pkg := 'create-' + Pkg;
    SetLength(XArgs, 0);
    { la version : create-x@1.2 }
    AddStr(XArgs, Pkg);
    For K := 1 To High(Args) Do AddStr(XArgs, Args[K]);
    CfgSetCli('package', Pkg);
    SetLength(XArgs, 0);
    Nm := Pkg;
    If (Pos('@', Copy(Nm, 2, Length(Nm))) > 0) Then Nm := Copy(Nm, 1, Pos('@', Copy(Nm, 2, Length(Nm))));
    Nm := BaseName(Nm);
    If StartsWith(Nm, '@') Then Nm := 'create';
    AddStr(XArgs, Nm);
    For K := 1 To High(Args) Do AddStr(XArgs, Args[K]);
    Result := CmdExec(XArgs);
    Exit;
  End;
  Dir := GetCwd;
  If CfgWhere('prefix') = L_CLI Then Dir := LocalPrefix;
  Yes := CfgBool('yes') Or CfgBool('force');
  Old := JReadFile(PathJoin(Dir, 'package.json'), Ind, Nl);
  If Old = Nil Then
  Begin
    Old := JObjV;
    Ind := '  ';
  End;
  Nm := JS(Old, 'name');
  If Nm = '' Then Nm := NiceName(BaseName(Dir));
  Scope := CfgGet('scope');
  If (Scope <> '') And Not StartsWith(Nm, '@') Then
  Begin
    If Not StartsWith(Scope, '@') Then Scope := '@' + Scope;
    Nm := Scope + '/' + Nm;
  End;
  Ver := JS(Old, 'version');
  If Ver = '' Then Ver := CfgGet('init-version');
  If Ver = '' Then Ver := '1.0.0';
  Desc := JS(Old, 'description');
  Main := JS(Old, 'main');
  If Main = '' Then Main := 'index.js';
  Test := JS(JGet(Old, 'scripts'), 'test');
  If Test = '' Then Test := 'echo "Error: no test specified" && exit 1';
  Author := CfgGet('init-author-name');
  If Author = '' Then Author := CfgGet('init.author.name');
  If (Author <> '') And (CfgGet('init-author-email') <> '') Then Author := Author + ' <' + CfgGet('init-author-email') + '>';
  If (Author <> '') And (CfgGet('init-author-url') <> '') Then Author := Author + ' (' + CfgGet('init-author-url') + ')';
  Lic := CfgGet('init-license');
  If Lic = '' Then Lic := 'ISC';
  Repo := '';
  Kw := '';
  If Not Yes Then
  Begin
    StdOut('This utility will walk you through creating a package.json file.');
    StdOut('It only covers the most common items, and tries to guess sensible defaults.');
    StdOut('');
    StdOut('See `npm help init` for definitive documentation on these fields');
    StdOut('and exactly what they do.');
    StdOut('');
    StdOut('Use `npm install <pkg>` afterwards to install a package and');
    StdOut('save it as a dependency in the package.json file.');
    StdOut('');
    StdOut('Press ^C at any time to quit.');
    Nm := Prompt('package name', Nm);
    Ver := Prompt('version', Ver);
    Desc := Prompt('description', Desc);
    Main := Prompt('entry point', Main);
    Test := Prompt('test command', '');
    If Test = '' Then Test := 'echo "Error: no test specified" && exit 1';
    Repo := Prompt('git repository', '');
    Kw := Prompt('keywords', '');
    Author := Prompt('author', Author);
    Lic := Prompt('license', Lic);
  End;
  P := JClone(Old);
  JSetS(P, 'name', Nm);
  JSetS(P, 'version', Ver);
  JSetS(P, 'description', Desc);
  JSetS(P, 'main', Main);
  S := JObjOf(P, 'scripts');
  If Not JHas(S, 'test') Or Not Yes Then JSetS(S, 'test', Test);
  If Repo <> '' Then
  Begin
    A := JObjV;
    JSetS(A, 'type', 'git');
    If Pos('://', Repo) = 0 Then Repo := 'git+https://github.com/' + Repo + '.git';
    JSetS(A, 'url', Repo);
    JSet(P, 'repository', A);
  End;
  If Not JHas(P, 'keywords') Or (Kw <> '') Then
  Begin
    A := JArrV;
    Words := SplitStr(ReplaceChar(Kw, ',', ' '), ' ');
    For K := 0 To High(Words) Do
      If TrimS(Words[K]) <> '' Then JAdd(A, JStrV(TrimS(Words[K])));
    JSet(P, 'keywords', A);
  End;
  If Not JHas(P, 'author') Or (Author <> '') Then JSetS(P, 'author', Author);
  JSetS(P, 'license', Lic);
  { l'ordre de npm : name version description main scripts keywords author license }
  Txt := JStringify(P, Ind) + #10;
  If Not Yes Then
  Begin
    StdOut('About to write to ' + PathJoin(Dir, 'package.json') + ':');
    StdOut('');
    OutText(1, Txt);
    StdOut('');
    StdOut('');
    If Not AskYes('Is this OK? (yes) ') Then
    Begin
      StdOut('Aborted.');
      Exit;
    End;
  End;
  FileWrite(PathJoin(Dir, 'package.json'), Txt);
  If Yes And (LogLevel > 0) Then
  Begin
    StdOut('Wrote to ' + PathJoin(Dir, 'package.json') + ':');
    StdOut('');
    OutText(1, Txt);
    StdOut('');
    StdOut('');
    StdOut('');
  End;
End;
{ ==================================================================== }
{ Partie 15b - view, pack, publish, config, cache, search, version,     }
{   pkg et commandes du registre                                        }
{ ==================================================================== }

Function RelDate(Ms : Int64) : AnsiString;
Var D, Now_ : Int64; Mi, Hr, Dy, Wk, Mo, Yr : Int64;
Begin
  Now_ := UnixMs;
  D := Abs(Now_ - Ms) Div 1000;
  Mi := 60; Hr := 3600; Dy := 86400; Wk := Dy * 7; Mo := Dy * 30; Yr := Dy * 365;
  If (D > Dy) And (D < Wk) Then
  Begin
    { minuit du jour de la date (heure locale prise comme UTC) }
    Ms := (Ms Div 86400000) * 86400000;
    D := Abs(Now_ - Ms) Div 1000;
  End;
  If D < 30 Then Result := 'just now'
  Else If D < Mi Then Result := IStr(D) + ' seconds ago'
  Else If D < 2 * Mi Then Result := 'a minute ago'
  Else If D < Hr Then Result := IStr(D Div Mi) + ' minutes ago'
  Else If D Div Hr = 1 Then Result := 'an hour ago'
  Else If D < Dy Then Result := IStr(D Div Hr) + ' hours ago'
  Else If D < 2 * Dy Then Result := 'yesterday'
  Else If D < Wk Then Result := IStr(D Div Dy) + ' days ago'
  Else If D Div Wk = 1 Then Result := 'a week ago'
  Else If D < Mo Then Result := IStr(D Div Wk) + ' weeks ago'
  Else If D Div Mo = 1 Then Result := 'a month ago'
  Else If D < Yr Then Result := IStr(D Div Mo) + ' months ago'
  Else If D Div Yr = 1 Then Result := 'a year ago'
  Else Result := 'over a year ago';
End;

Function FmtBytes(B : Int64; Space : Boolean) : AnsiString;
Var Sp : AnsiString; V : Int64;
Begin
  If Space Then Sp := ' ' Else Sp := '';
  If B < 1000 Then Result := IStr(B) + Sp + 'B'
  Else
  Begin
    If B < 1000000 Then V := (B * 10 + 500) Div 1000
    Else If B < 1000000000 Then V := (B * 10 + 500000) Div 1000000
    Else V := (B * 10 + 500000000) Div 1000000000;
    Result := IStr(V Div 10) + '.' + IStr(V Mod 10) + Sp;
    If B < 1000000 Then Result := Result + 'kB'
    Else If B < 1000000000 Then Result := Result + 'MB'
    Else Result := Result + 'GB';
  End;
End;

Function UnparsePerson(P : PJ) : AnsiString;
Begin
  If (P <> Nil) And (P^.K = JSTR) Then
  Begin
    Result := P^.S;
    Exit;
  End;
  Result := JS(P, 'name');
  If JS(P, 'email') <> '' Then Result := Result + ' <' + JS(P, 'email') + '>';
  If JS(P, 'url') <> '' Then Result := Result + ' (' + JS(P, 'url') + ')';
End;

{ colonnes de cli-columns (une seule colonne hors console) }
Function Columns(Cells : TStrArr; Padding : LongInt) : AnsiString;
Var K, W, Cw, Cols, Rows, R, C, I : LongInt; Line : AnsiString;
Begin
  SortStrArr(Cells, False);
  If Not StdOutIsTTY Or (Length(Cells) = 0) Then
  Begin
    Result := JoinStr(Cells, #10);
    Exit;
  End;
  W := 80;
  If IS_OS2 Then W := 80;
  Cw := 0;
  For K := 0 To High(Cells) Do
    If Length(Cells[K]) > Cw Then Cw := Length(Cells[K]);
  Cw := Cw + Padding;
  Cols := W Div Cw;
  If Cols < 1 Then Cols := 1;
  Rows := (Length(Cells) + Cols - 1) Div Cols;
  If Cols = 1 Then
  Begin
    Result := JoinStr(Cells, #10);
    Exit;
  End;
  Result := '';
  For R := 0 To Rows - 1 Do
  Begin
    Line := '';
    For C := 0 To Cols - 1 Do
    Begin
      I := C * Rows + R;
      If I <= High(Cells) Then Line := Line + PadR(Cells[I], Cw);
    End;
    { l'ordre de cli-columns : cellule i dans la ligne i mod Rows }
    If R > 0 Then Result := Result + #10;
    Result := Result + Line;
  End;
  { cli-columns range en fait par i mod rows : refaire }
  Result := '';
  For R := 0 To Rows - 1 Do
  Begin
    Line := '';
    I := R;
    While I <= High(Cells) Do
    Begin
      Line := Line + PadR(Cells[I], Cw);
      I := I + Rows;
    End;
    If R > 0 Then Result := Result + #10;
    Result := Result + Line;
  End;
End;

Function VersionsSorted(Doc : PJ) : TStrArr;
Var V : PJ; K, J : LongInt; T : AnsiString;
Begin
  SetLength(Result, 0);
  V := JGet(Doc, 'versions');
  If Not JIsObj(V) Then Exit;
  For K := 0 To V^.N - 1 Do
    If SvValid(V^.Keys[K]) Then AddStr(Result, V^.Keys[K]);
  For K := 1 To High(Result) Do
  Begin
    J := K;
    While (J > 0) And (SvCmpStr(Result[J - 1], Result[J]) > 0) Do
    Begin
      T := Result[J]; Result[J] := Result[J - 1]; Result[J - 1] := T;
      Dec(J);
    End;
  End;
End;

Function PrettyView(Doc, M : PJ; NVers : LongInt) : AnsiString;
Var Deps, B, Kw, Mt, Tags, Lic, D : PJ; Cells : TStrArr; K : LongInt; L, Site, Pub : AnsiString; Res : TStrArr;
Begin
  SetLength(Res, 0);
  AddStr(Res, '');
  Deps := JGet(M, 'dependencies');
  Lic := JGet(M, 'license');
  If Lic = Nil Then L := 'Proprietary'
  Else If Lic^.K = JSTR Then L := Lic^.S
  Else L := JS(Lic, 'type');
  If L = '' Then L := 'Proprietary';
  Site := JS(M, 'homepage');
  If JIsObj(JGet(M, 'homepage')) Then Site := JS(JGet(M, 'homepage'), 'url');
  If JIsObj(Deps) And (Deps^.N > 0) Then
    AddStr(Res, JS(M, 'name') + '@' + JS(M, 'version') + ' | ' + L + ' | deps: ' + IStr(Deps^.N) + ' | versions: ' + IStr(NVers))
  Else AddStr(Res, JS(M, 'name') + '@' + JS(M, 'version') + ' | ' + L + ' | deps: none | versions: ' + IStr(NVers));
  If JS(M, 'description') <> '' Then AddStr(Res, JS(M, 'description'));
  If Site <> '' Then AddStr(Res, Site);
  If JS(M, 'deprecated') <> '' Then AddStr(Res, #10 + 'DEPRECATED!! - ' + JS(M, 'deprecated'));
  Kw := JGet(Doc, 'keywords');
  If (Kw <> Nil) And (Kw^.K = JARR) And (Kw^.N > 0) Then
  Begin
    L := '';
    For K := 0 To Kw^.N - 1 Do
    Begin
      If K > 0 Then L := L + ', ';
      L := L + JText(Kw^.Vals[K]);
    End;
    AddStr(Res, #10 + 'keywords: ' + L);
  End;
  B := JGet(M, 'bin');
  If JIsObj(B) And (B^.N > 0) Then
  Begin
    L := '';
    For K := 0 To B^.N - 1 Do
    Begin
      If K > 0 Then L := L + ', ';
      L := L + B^.Keys[K];
    End;
    AddStr(Res, #10 + 'bin: ' + L);
  End;
  D := JGet(M, 'dist');
  AddStr(Res, #10 + 'dist');
  AddStr(Res, '.tarball: ' + JS(D, 'tarball'));
  AddStr(Res, '.shasum: ' + JS(D, 'shasum'));
  If JS(D, 'integrity') <> '' Then AddStr(Res, '.integrity: ' + JS(D, 'integrity'));
  If JS(D, 'unpackedSize') <> '' Then AddStr(Res, '.unpackedSize: ' + FmtBytes(StrToIntDef(JS(D, 'unpackedSize'), 0), True));
  If JIsObj(Deps) And (Deps^.N > 0) Then
  Begin
    AddStr(Res, #10 + 'dependencies:');
    SetLength(Cells, 0);
    For K := 0 To Deps^.N - 1 Do
      If K < 24 Then AddStr(Cells, Deps^.Keys[K] + ': ' + JText(Deps^.Vals[K]));
    AddStr(Res, Columns(Cells, 1));
    If Deps^.N > 24 Then AddStr(Res, '(...and ' + IStr(Deps^.N - 24) + ' more.)');
  End;
  Mt := JGet(Doc, 'maintainers');
  If (Mt <> Nil) And (Mt^.K = JARR) And (Mt^.N > 0) Then
  Begin
    AddStr(Res, #10 + 'maintainers:');
    For K := 0 To Mt^.N - 1 Do AddStr(Res, '- ' + UnparsePerson(Mt^.Vals[K]));
  End;
  AddStr(Res, #10 + 'dist-tags:');
  Tags := JGet(Doc, 'dist-tags');
  SetLength(Cells, 0);
  If JIsObj(Tags) Then
    For K := 0 To Tags^.N - 1 Do AddStr(Cells, Tags^.Keys[K] + ': ' + JText(Tags^.Vals[K]));
  AddStr(Res, Columns(Cells, 2));
  Pub := '';
  If JGet(M, '_npmUser') <> Nil Then Pub := UnparsePerson(JGet(M, '_npmUser'));
  If (Pub <> '') Or (JGet(Doc, 'time') <> Nil) Then
  Begin
    L := 'published';
    If JGet(Doc, 'time') <> Nil Then L := L + ' ' + RelDate(ParseIsoDate(JS(JGet(Doc, 'time'), JS(M, 'version'))));
    If Pub <> '' Then L := L + ' by ' + Pub;
    AddStr(Res, '');
    AddStr(Res, L);
  End;
  Result := JoinStr(Res, #10);
End;

{ requete d'un champ : a.b[0].c }
Function QueryField(O : PJ; Const F : AnsiString) : PJ;
Begin
  Result := JPath(O, F);
  If (Result = Nil) And (JGet(O, F) <> Nil) Then Result := JGet(O, F);
End;

{ personne en texte (cleanup de view) }
Function CleanupPerson(P : PJ) : PJ;
Var K : LongInt; Nk : LongInt;
Begin
  Result := P;
  If P = Nil Then Exit;
  If P^.K = JARR Then
  Begin
    For K := 0 To P^.N - 1 Do P^.Vals[K] := CleanupPerson(P^.Vals[K]);
    Exit;
  End;
  If P^.K <> JOBJ Then Exit;
  Nk := P^.N;
  If (Nk <= 3) And (JS(P, 'name') <> '') And ((Nk = 1) Or ((Nk = 3) And (JS(P, 'email') <> '') And (JS(P, 'url') <> '')) Or
     ((Nk = 2) And ((JS(P, 'email') <> '') Or (JS(P, 'url') <> '')))) Then
    Result := JStrV(UnparsePerson(P));
End;

Function CmdView(Const Args : TStrArr) : Boolean;
Var Pkg, Ver, Ind, Nl, Line : AnsiString; Sp : TSpec; Doc, Vers, V, Merged, Val, Res, Arr, Tags : PJ; Fields, Out, VList : TStrArr;
    K, J, I, NV : LongInt; Json, IncVers, IncFields : Boolean; P : PJ; Sorted : TStrArr; Matches : TStrArr;
Begin
  Result := True;
  If Length(Args) = 0 Then Pkg := '.' Else Pkg := Args[0];
  SetLength(Fields, 0);
  For K := 1 To High(Args) Do AddStr(Fields, Args[K]);
  If (Pkg = '.') Or StartsWith(Pkg, '.@') Then
  Begin
    P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
    If (P = Nil) Or (JS(P, 'name') = '') Then
    Begin
      NpmFail('EUSAGE', 'Invalid package.json, no "name" field', 1);
      Exit;
    End;
    Pkg := JS(P, 'name') + Copy(Pkg, 2, Length(Pkg));
  End;
  Json := CfgBool('json');
  Sp := ParseSpec(Pkg, GetCwd);
  If Sp.Typ = 'alias' Then Sp := ParseSpec(Sp.SubRaw, GetCwd);
  Doc := FetchPackument(Sp.Name, True);
  If Doc = Nil Then
  Begin
    If Sp.RawSpec = '*' Then ReportRegErr(Sp.Name + '@*') Else ReportRegErr(Sp.Name + '@' + Sp.RawSpec);
    Exit;
  End;
  Ver := CfgGet('tag');
  If (Sp.RawSpec <> '*') And (Sp.RawSpec <> '') Then Ver := Sp.RawSpec;
  Tags := JGet(Doc, 'dist-tags');
  If JS(Tags, Ver) <> '' Then Ver := JS(Tags, Ver);
  Vers := JGet(Doc, 'versions');
  Sorted := VersionsSorted(Doc);
  NV := Length(Sorted);
  SetLength(Matches, 0);
  If JIsObj(Vers) Then
    For K := 0 To Vers^.N - 1 Do
      If Satisfies(Vers^.Keys[K], Ver) Or (Vers^.Keys[K] = Ver) Then AddStr(Matches, Vers^.Keys[K]);
  If Length(Matches) = 0 Then
  Begin
    If Ver <> 'latest' Then
    Begin
      RegErrCode := 'E404';
      RegErrMsg := 'No match found for version ' + Ver;
      LogError('code E404');
      LogError('404 No match found for version ' + Ver);
      LogError('404');
      LogError('404  ''' + Sp.Name + '@' + Ver + ''' is not in this registry.');
      LogError('404');
      LogError('404 Note that you can also install from a');
      LogError('404 tarball, folder, http url, or git url.');
      SetJsonErr(RegErrMsg, '''' + Sp.Name + '@' + Ver + ''' is not in this registry.' + #10#10 +
        'Note that you can also install from a' + #10 + 'tarball, folder, http url, or git url.');
      LogFinalLine;
      ExitCodeV := 1;
    End;
    Exit;
  End;
  { document fusionne : le paquet puis la version }
  If (Length(Fields) = 0) And Not Json Then
  Begin
    For K := 0 To High(Matches) Do StdOut(PrettyView(Doc, JGet(Vers, Matches[K]), NV));
    Exit;
  End;
  SetLength(Out, 0);
  Res := JArrV;
  IncVers := Length(Matches) > 1;
  IncFields := Length(Fields) > 1;
  For K := 0 To High(Matches) Do
  Begin
    Merged := JObjV;
    For J := 0 To Doc^.N - 1 Do
    Begin
      If (Doc^.Keys[J] = 'readme') And (IndexStr(Fields, 'readme') < 0) Then Continue;
      If Doc^.Keys[J] = 'versions' Then
      Begin
        Arr := JArrV;
        For I := 0 To High(Sorted) Do JAdd(Arr, JStrV(Sorted[I]));
        JSet(Merged, 'versions', Arr);
      End
      Else JSet(Merged, Doc^.Keys[J], JClone(Doc^.Vals[J]));
    End;
    V := JGet(Vers, Matches[K]);
    For J := 0 To V^.N - 1 Do
      If Not ((V^.Keys[J] = 'readme') And (IndexStr(Fields, 'readme') < 0)) Then JSet(Merged, V^.Keys[J], JClone(V^.Vals[J]));
    If Length(Fields) = 0 Then
    Begin
      For J := 0 To Merged^.N - 1 Do Merged^.Vals[J] := CleanupPerson(Merged^.Vals[J]);
      JAdd(Res, Merged);
      Continue;
    End;
    P := JObjV;
    For J := 0 To High(Fields) Do
    Begin
      Val := QueryField(Merged, Fields[J]);
      If Val = Nil Then Continue;
      Val := JClone(Val);
      If Not Json And (Val^.K = JARR) And (Val^.N = 1) Then Val := JClone(Val^.Vals[0]);
      If Json Then Val := CleanupPerson(Val);
      JSet(P, Fields[J], Val);
    End;
    If P^.N > 1 Then IncFields := True;
    If P^.N > 0 Then
    Begin
      If Json Then
      Begin
        If P^.N = 1 Then JAdd(Res, JClone(P^.Vals[0])) Else JAdd(Res, JClone(P));
      End
      Else
        For J := 0 To P^.N - 1 Do
        Begin
          Val := CleanupPerson(P^.Vals[J]);
          If IncVers Or IncFields Or (Val^.K <> JSTR) Then Line := Inspect(Val) Else Line := Val^.S;
          If IncFields Then Line := P^.Keys[J] + ' = ' + Line;
          If IncVers Then Line := Sp.Name + '@' + Matches[K] + ' ' + Line;
          AddStr(Out, Line);
        End;
    End;
    JFree(Merged);
  End;
  If Json Then
  Begin
    If Res^.N = 1 Then StdOut(JStringify(Res^.Vals[0], '  '))
    Else If Res^.N > 1 Then StdOut(JStringify(Res, '  '));
  End
  Else If Length(Out) > 0 Then StdOut(TrimS(JoinStr(Out, #10)));
  VList := Nil;
  If VList = Nil Then ;
End;

{ ---- pack ---- }

Type
  TPackFile = Record
    Path : AnsiString;     { relatif, avec / }
    Data : AnsiString;
    Mode : LongInt;
  End;
  TPackFiles = Array Of TPackFile;

{ motif de type glob (gitignore simplifie) : *, **, ? }
Function GlobMatch(Const Pat, S : AnsiString) : Boolean;
Var P, I, Sp, Si : LongInt;
Begin
  { ** : n'importe quoi, y compris / }
  If Pos('**', Pat) > 0 Then
  Begin
    P := Pos('**', Pat);
    If GlobMatch(Copy(Pat, 1, P - 1) + Copy(Pat, P + 3, Length(Pat)), S) And (Copy(Pat, P + 2, 1) = '/') Then
    Begin
      Result := True;
      Exit;
    End;
    For I := P - 1 To Length(S) Do
      If GlobMatch(Copy(Pat, P + 2, Length(Pat)), Copy(S, I + 1, Length(S))) And
         GlobMatch(Copy(Pat, 1, P - 1) + '*', Copy(S, 1, I)) Then
      Begin
        Result := True;
        Exit;
      End;
    Result := False;
    Exit;
  End;
  P := 1; I := 1; Sp := 0; Si := 0;
  While I <= Length(S) Do
  Begin
    If (P <= Length(Pat)) And ((Pat[P] = '?') And (S[I] <> '/') Or (Pat[P] = S[I])) Then
    Begin
      Inc(P);
      Inc(I);
    End
    Else If (P <= Length(Pat)) And (Pat[P] = '*') Then
    Begin
      Sp := P;
      Si := I;
      Inc(P);
    End
    Else If (Sp > 0) And (S[Si] <> '/') Then
    Begin
      P := Sp + 1;
      Inc(Si);
      I := Si;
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

{ le chemin relatif R correspond-il a une regle (ignore / files) ? }
Function RuleMatch(Rule : AnsiString; Const R : AnsiString; IsDir : Boolean) : Boolean;
Var Parts : TStrArr; K : LongInt; Acc : AnsiString;
Begin
  Result := False;
  If EndsWith(Rule, '/') Then
  Begin
    Delete(Rule, Length(Rule), 1);
    If Not IsDir And (Pos('/', R) = 0) Then Exit;
  End;
  If StartsWith(Rule, './') Then Delete(Rule, 1, 2);
  If StartsWith(Rule, '/') Then
  Begin
    Delete(Rule, 1, 1);
    Result := GlobMatch(Rule, R) Or StartsWith(R, Rule + '/');
    Exit;
  End;
  If Pos('/', Rule) > 0 Then
  Begin
    Result := GlobMatch(Rule, R) Or GlobMatch(Rule + '/**', R);
    Exit;
  End;
  { sans / : un element du chemin }
  Parts := SplitStr(R, '/');
  Acc := '';
  For K := 0 To High(Parts) Do
    If GlobMatch(Rule, Parts[K]) Then
    Begin
      Result := True;
      Exit;
    End;
End;

Procedure WalkFiles(Const Root, Rel : AnsiString; Var List : TStrArr);
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; R : AnsiString;
Begin
  If Not ListDir(PathJoin(Root, ToNative(Rel)), Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
  Begin
    If Rel = '' Then R := Names[K] Else R := Rel + '/' + Names[K];
    If Kinds[K] = 2 Then
    Begin
      If (Names[K] = '.git') Or (Names[K] = 'CVS') Or (Names[K] = '.svn') Or (Names[K] = '.hg') Then Continue;
      If (Rel = '') And (Names[K] = 'node_modules') Then Continue;
      WalkFiles(Root, R, List);
    End
    Else If Kinds[K] = 1 Then AddStr(List, R);
  End;
End;

Function DefaultIgnored(Const R : AnsiString) : Boolean;
Var B : AnsiString;
Begin
  B := BaseName(R);
  Result := (B = '.npmrc') Or (B = '.DS_Store') Or (B = 'npm-debug.log') Or EndsWith(B, '.orig') Or
    (StartsWith(B, '.') And EndsWith(B, '.swp')) Or (B = '._.DS_Store') Or (B = '.lock-wscript') Or
    (B = '.wafpickle-N') Or (B = 'config.gypi') Or (B = 'package-lock.json') Or (B = 'yarn.lock') Or
    (B = 'pnpm-lock.yaml') Or (B = '.gitignore') Or (B = '.npmignore') Or (B = 'archived-packages') Or
    StartsWith(B, '.#') Or ((Pos('/', R) = 0) And EndsWith(B, '.tgz') And False);
End;

Function AlwaysIncluded(Const R : AnsiString) : Boolean;
Var U : AnsiString;
Begin
  Result := False;
  If Pos('/', R) > 0 Then Exit;
  U := UpperS(R);
  Result := (R = 'package.json') Or StartsWith(U, 'README') Or StartsWith(U, 'LICENSE') Or StartsWith(U, 'LICENCE') Or
    StartsWith(U, 'COPYING');
End;

Function PackFileList(Const Dir : AnsiString; P : PJ) : TStrArr;
Var All, Rules, Neg : TStrArr; K, J : LongInt; F, B, M : PJ; R, T, Rule : AnsiString; Inc, Ign : Boolean;
Begin
  SetLength(All, 0);
  WalkFiles(Dir, '', All);
  SetLength(Result, 0);
  F := JGet(P, 'files');
  If (F <> Nil) And (F^.K = JARR) Then
  Begin
    { liste "files" : inclusion explicite }
    For K := 0 To High(All) Do
    Begin
      R := All[K];
      Inc := AlwaysIncluded(R);
      For J := 0 To F^.N - 1 Do
      Begin
        Rule := JText(F^.Vals[J]);
        If StartsWith(Rule, '!') Then Continue;
        If StartsWith(Rule, './') Then Delete(Rule, 1, 2);
        If EndsWith(Rule, '/') Then Delete(Rule, Length(Rule), 1);
        If (R = Rule) Or StartsWith(R, Rule + '/') Or GlobMatch(Rule, R) Or GlobMatch(Rule + '/**', R) Then Inc := True;
      End;
      For J := 0 To F^.N - 1 Do
      Begin
        Rule := JText(F^.Vals[J]);
        If StartsWith(Rule, '!') And RuleMatch(Copy(Rule, 2, Length(Rule)), R, False) Then Inc := False;
      End;
      If (JS(P, 'main') <> '') And (NormPath(JS(P, 'main')) = R) Then Inc := True;
      If Inc And Not DefaultIgnored(R) Then AddStr(Result, R)
      Else If Inc And (R = 'package.json') Then AddStr(Result, R);
    End;
  End
  Else
  Begin
    { .npmignore, sinon .gitignore }
    SetLength(Rules, 0);
    If FileRead(PathJoin(Dir, '.npmignore'), T) Or FileRead(PathJoin(Dir, '.gitignore'), T) Then
    Begin
      Rules := SplitStr(ReplaceAll(T, #13, ''), #10);
    End;
    For K := 0 To High(All) Do
    Begin
      R := All[K];
      If DefaultIgnored(R) Then Continue;
      Ign := False;
      For J := 0 To High(Rules) Do
      Begin
        Rule := TrimS(Rules[J]);
        If (Rule = '') Or (Rule[1] = '#') Then Continue;
        If Rule[1] = '!' Then
        Begin
          If RuleMatch(Copy(Rule, 2, Length(Rule)), R, False) Then Ign := False;
        End
        Else If RuleMatch(Rule, R, False) Then Ign := True;
      End;
      If AlwaysIncluded(R) Then Ign := False;
      If Not Ign Then AddStr(Result, R);
    End;
  End;
  B := Nil; M := Nil; Neg := Nil;
  If (B = M) And (Neg = Nil) Then ;
End;

Function ExtLower(Const R : AnsiString) : AnsiString;
Var B : AnsiString; K : LongInt;
Begin
  B := BaseName(R);
  Result := '';
  K := Length(B);
  While (K > 1) And (B[K] <> '.') Do Dec(K);
  If K > 1 Then Result := LowerS(Copy(B, K, Length(B)));
End;

Function PackCompare(Const A, B : AnsiString) : LongInt;
Begin
  Result := LocaleCompare(ExtLower(A), ExtLower(B));
  If Result = 0 Then Result := LocaleCompare(LowerS(BaseName(A)), LowerS(BaseName(B)));
  If Result = 0 Then Result := LocaleCompare(A, B);
End;

{ fabrique l'archive ; rend les octets gzip }
Function BuildTarball(Const Dir : AnsiString; P : PJ; Var Files : TPackFiles; Var Unpacked : Int64) : AnsiString;
Var L : TStrArr; K, J : LongInt; T, D, Nm : AnsiString; Tmp : AnsiString; Bins : TStrArr; B : PJ; Tb : TSBuf;
Begin
  L := PackFileList(Dir, P);
  For K := 1 To High(L) Do
  Begin
    J := K;
    While (J > 0) And (PackCompare(L[J - 1], L[J]) > 0) Do
    Begin
      Tmp := L[J]; L[J] := L[J - 1]; L[J - 1] := Tmp;
      Dec(J);
    End;
  End;
  SetLength(Bins, 0);
  B := JGet(P, 'bin');
  If (B <> Nil) And (B^.K = JSTR) Then AddStr(Bins, NormPath(B^.S))
  Else If JIsObj(B) Then
    For K := 0 To B^.N - 1 Do AddStr(Bins, NormPath(JText(B^.Vals[K])));
  SetLength(Files, Length(L));
  SBInit(Tb);
  Unpacked := 0;
  For K := 0 To High(L) Do
  Begin
    D := '';
    FileRead(PathJoin(Dir, ToNative(L[K])), D);
    Files[K].Path := L[K];
    Files[K].Data := D;
    Files[K].Mode := 420;
    { comme npm : le mode du fichier sur le disque (au moins 644) }
    If Not IS_OS2 And IsExecutableFile(PathJoin(Dir, ToNative(L[K]))) Then Files[K].Mode := 493;
    Unpacked := Unpacked + Length(D);
    Nm := 'package/' + L[K];
    SBAdd(Tb, TarHeader(Nm, Files[K].Mode, Length(D), 499162500, '0'));
    SBAdd(Tb, D);
    If (Length(D) Mod 512) <> 0 Then SBAdd(Tb, RepStr(#0, 512 - (Length(D) Mod 512)));
  End;
  SBAdd(Tb, RepStr(#0, 1024));
  T := SBText(Tb);
  Result := GzipStr(T);
  { node-tar "portable" : systeme d'origine inconnu (255) dans l'en-tete gzip }
  If Length(Result) > 10 Then Result[10] := #255;
End;

Function PackFileName(Const Name, Ver : AnsiString) : AnsiString;
Var N : AnsiString;
Begin
  N := Name;
  If StartsWith(N, '@') Then N := Copy(N, 2, Length(N));
  N := ReplaceChar(N, '/', '-');
  Result := N + '-' + Ver + '.tgz';
End;

Function UpperFirst(Const S : AnsiString) : Boolean;
Begin
  Result := (S <> '') And Not (S[1] In ['a'..'z']);
End;

Procedure LogTarball(P : PJ; Const Files : TPackFiles; Const Tgz : AnsiString; Unpacked : Int64; Json : PJ);
Var K, J, I : LongInt; Up, Lo : TStrArr; Fn, Integ, Sha : AnsiString; Arr, O : PJ; T : AnsiString;
Begin
  Fn := PackFileName(JS(P, 'name'), JS(P, 'version'));
  Integ := SriSha512(Tgz);
  Sha := HexStr(Sha1Of(Tgz));
  { ordre de npm (utils/tar.js) : noms commencant par une majuscule (ou un }
  { caractere sans casse) d'abord, puis les autres, chacun par localeCompare }
  SetLength(Up, 0);
  SetLength(Lo, 0);
  For K := 0 To High(Files) Do
    If UpperFirst(Files[K].Path) Then AddStr(Up, Files[K].Path) Else AddStr(Lo, Files[K].Path);
  For K := 1 To High(Up) Do
  Begin
    J := K;
    While (J > 0) And (LocaleCompare(Up[J - 1], Up[J]) > 0) Do
    Begin
      T := Up[J]; Up[J] := Up[J - 1]; Up[J - 1] := T;
      Dec(J);
    End;
  End;
  For K := 1 To High(Lo) Do
  Begin
    J := K;
    While (J > 0) And (LocaleCompare(Lo[J - 1], Lo[J]) > 0) Do
    Begin
      T := Lo[J]; Lo[J] := Lo[J - 1]; Lo[J - 1] := T;
      Dec(J);
    End;
  End;
  For K := 0 To High(Lo) Do AddStr(Up, Lo[K]);
  If Json <> Nil Then
  Begin
    O := JObjV;
    JSetS(O, 'id', JS(P, 'name') + '@' + JS(P, 'version'));
    JSetS(O, 'name', JS(P, 'name'));
    JSetS(O, 'version', JS(P, 'version'));
    JSet(O, 'size', JNumV(IStr(Length(Tgz))));
    JSet(O, 'unpackedSize', JNumV(IStr(Unpacked)));
    JSetS(O, 'shasum', Sha);
    JSetS(O, 'integrity', Integ);
    JSetS(O, 'filename', Fn);
    Arr := JArrV;
    For K := 0 To High(Up) Do
      For J := 0 To High(Files) Do
        If Files[J].Path = Up[K] Then
        Begin
          I := Arr^.N;
          JAdd(Arr, JObjV);
          JSetS(Arr^.Vals[I], 'path', Files[J].Path);
          JSet(Arr^.Vals[I], 'size', JNumV(IStr(Length(Files[J].Data))));
          JSet(Arr^.Vals[I], 'mode', JNumV(IStr(Files[J].Mode)));
        End;
    JSet(O, 'files', Arr);
    JSet(O, 'entryCount', JNumV(IStr(Length(Files))));
    JSet(O, 'bundled', JArrV);
    JAdd(Json, O);
    Exit;
  End;
  LogNotice('');
  LogNotice('package: ' + JS(P, 'name') + '@' + JS(P, 'version'));
  LogNotice('Tarball Contents');
  For K := 0 To High(Up) Do
    For J := 0 To High(Files) Do
      If Files[J].Path = Up[K] Then LogNotice(FmtBytes(Length(Files[J].Data), False) + ' ' + Up[K]);
  LogNotice('Tarball Details');
  LogNotice('name: ' + JS(P, 'name'));
  LogNotice('version: ' + JS(P, 'version'));
  LogNotice('filename: ' + Fn);
  LogNotice('package size: ' + FmtBytes(Length(Tgz), True));
  LogNotice('unpacked size: ' + FmtBytes(Unpacked, True));
  LogNotice('shasum: ' + Sha);
  LogNotice('integrity: ' + Copy(Integ, 1, 20) + '[...]' + Copy(Integ, 81, Length(Integ)));
  LogNotice('total files: ' + IStr(Length(Files)));
  LogNotice('');
End;

Function RunRootScript(Const Dir : AnsiString; P : PJ; Const Ev : AnsiString) : Boolean;
Var C : AnsiString;
Begin
  Result := True;
  If CfgBool('ignore-scripts') Then Exit;
  C := JS(JGet(P, 'scripts'), Ev);
  If C = '' Then Exit;
  ExitCodeV := RunOneScript(Dir, P, Ev, C, Nil, LogLevel > 0, False);
  Result := ExitCodeV = 0;
End;

Function CmdPack(Const Args : TStrArr) : Boolean;
Var Dir, Ind, Nl, Fn, Dest, Tgz : AnsiString; P, Json : PJ; Files : TPackFiles; Un : Int64; K : LongInt; Sp : TSpec;
    D : TDepInfo; Names : TStrArr;
Begin
  Result := True;
  Json := Nil;
  If CfgBool('json') Then Json := JArrV;
  SetLength(Names, 0);
  If Length(Args) = 0 Then AddStr(Names, '.') Else Names := Args;
  For K := 0 To High(Names) Do
  Begin
    Sp := ParseSpec(Names[K], GetCwd);
    If (Names[K] = '.') Or (Sp.Typ = 'directory') Then
    Begin
      If Names[K] = '.' Then Dir := LocalPrefix Else Dir := Sp.FetchSpec;
      P := JReadFile(PathJoin(Dir, 'package.json'), Ind, Nl);
      If P = Nil Then
      Begin
        FailNoPkgJson;
        Exit;
      End;
      If Not CfgBool('dry-run') Then
      Begin
        If Not RunRootScript(Dir, P, 'prepack') Then Exit;
        If Not RunRootScript(Dir, P, 'prepare') Then Exit;
      End;
      Tgz := BuildTarball(Dir, P, Files, Un);
    End
    Else
    Begin
      If Not FetchDepInfo(Sp.Name, Sp.RawSpec, D) Then
      Begin
        RegErrCode := D.ErrCode; RegErrMsg := D.Err;
        ReportRegErr(Names[K]);
        Exit;
      End;
      P := D.Man;
      If D.TarData = '' Then
        If Not FetchTarball(D.Resolved, D.Integrity, '', D.TarData) Then
        Begin
          ReportRegErr(Names[K]);
          Exit;
        End;
      Tgz := D.TarData;
      SetLength(Files, 0);
      Un := 0;
    End;
    LogTarball(P, Files, Tgz, Un, Json);
    Fn := PackFileName(JS(P, 'name'), JS(P, 'version'));
    Dest := CfgGet('pack-destination');
    If Dest = '' Then Dest := GetCwd Else Dest := PathResolve(GetCwd, Dest);
    If Not CfgBool('dry-run') Then
    Begin
      FileWrite(PathJoin(Dest, Fn), Tgz);
      If (Names[K] = '.') Then RunRootScript(Dir, P, 'postpack');
    End;
    If Json = Nil Then StdOut(Fn);
  End;
  If Json <> Nil Then StdOut(JStringify(Json, '  '));
End;

{ ---- publish ---- }

Function CmdPublish(Const Args : TStrArr) : Boolean;
Var Dir, Ind, Nl, Tgz, Url, Tag, Acc, Name, Ver, Fn, Reg : AnsiString; P, Doc, V, Att, A, Dist : PJ; Files : TPackFiles;
    Un : Int64; R : THttpResp; H : TStrArr; Dry : Boolean;
Begin
  Result := True;
  Dir := LocalPrefix;
  If (Length(Args) > 0) And DirExists(Args[0]) Then Dir := PathResolve(GetCwd, Args[0]);
  P := JReadFile(PathJoin(Dir, 'package.json'), Ind, Nl);
  If P = Nil Then
  Begin
    FailNoPkgJson;
    Exit;
  End;
  Name := JS(P, 'name');
  Ver := JS(P, 'version');
  If JBool(P, 'private') Then
  Begin
    NpmFail('EPRIVATE', 'This package has been marked as private' + #10 +
      'Remove the ''private'' field from the package.json to publish it.', 1);
    Exit;
  End;
  Dry := CfgBool('dry-run');
  If Not Dry Then
  Begin
    If Not RunRootScript(Dir, P, 'prepublishOnly') Then Exit;
    If Not RunRootScript(Dir, P, 'prepack') Then Exit;
    If Not RunRootScript(Dir, P, 'prepare') Then Exit;
  End;
  Tgz := BuildTarball(Dir, P, Files, Un);
  LogTarball(P, Files, Tgz, Un, Nil);
  Reg := RegistryFor(Name);
  Tag := CfgGet('tag');
  If JS(JGet(P, 'publishConfig'), 'tag') <> '' Then Tag := JS(JGet(P, 'publishConfig'), 'tag');
  Acc := CfgGet('access');
  If JS(JGet(P, 'publishConfig'), 'access') <> '' Then Acc := JS(JGet(P, 'publishConfig'), 'access');
  If JS(JGet(P, 'publishConfig'), 'registry') <> '' Then Reg := JS(JGet(P, 'publishConfig'), 'registry');
  If Not EndsWith(Reg, '/') Then Reg := Reg + '/';
  If Dry Then
    LogNotice('Publishing to ' + Reg + ' with tag ' + Tag + ' and default access (dry-run)')
  Else
    LogNotice('Publishing to ' + Reg + ' with tag ' + Tag + ' and default access');
  If Not Dry Then
  Begin
    If AuthFor(Reg) = '' Then
    Begin
      NpmFail('ENEEDAUTH', 'need auth This command requires you to be logged in to ' + Reg + #10 +
        'need auth You need to authorize this machine using `npm adduser`', 1);
      Exit;
    End;
    Fn := PackFileName(Name, Ver);
    Doc := JObjV;
    JSetS(Doc, '_id', Name);
    JSetS(Doc, 'name', Name);
    JSetS(Doc, 'description', JS(P, 'description'));
    JSet(Doc, 'dist-tags', JObjV);
    JSetS(JGet(Doc, 'dist-tags'), Tag, Ver);
    JSet(Doc, 'versions', JObjV);
    V := JClone(P);
    JSetS(V, '_id', Name + '@' + Ver);
    JSetS(V, '_nodeVersion', Copy(NODE_VERSION, 2, 20));
    JSetS(V, '_npmVersion', NPM_VERSION);
    Dist := JObjV;
    JSetS(Dist, 'integrity', SriSha512(Tgz));
    JSetS(Dist, 'shasum', HexStr(Sha1Of(Tgz)));
    JSetS(Dist, 'tarball', Reg + EscapePkgName(Name) + '/-/' + Fn);
    JSet(V, 'dist', Dist);
    JSet(JGet(Doc, 'versions'), Ver, V);
    If Acc <> '' Then JSetS(Doc, 'access', Acc) Else JSet(Doc, 'access', JNew(JNULL));
    Att := JObjV;
    A := JObjV;
    JSetS(A, 'content_type', 'application/octet-stream');
    JSetS(A, 'data', Base64Enc(Tgz));
    JSet(A, 'length', JNumV(IStr(Length(Tgz))));
    JSet(Att, Fn, A);
    JSet(Doc, '_attachments', Att);
    Url := Reg + EscapePkgName(Name);
    H := RegHeaders(Url, 'application/json');
    AddStr(H, 'Content-Type: application/json');
    R := HttpDo('PUT', Url, H, JStringify(Doc, ''));
    JFree(Doc);
    If (R.ErrCode <> '') Or (R.Status < 200) Or (R.Status >= 300) Then
    Begin
      SetHttpErr('PUT', Url, R, Name);
      If R.Status = 403 Then
      Begin
        LogError('code E403');
        LogError('403 ' + RegErrMsg);
        LogError('403 In most cases, you or one of your dependencies are requesting');
        LogError('403 a package version that is forbidden by your security policy, or');
        LogError('403 on a server you do not have access to.');
        LogFinalLine;
        ExitCodeV := 1;
      End
      Else ReportRegErr(Name);
      Exit;
    End;
    RunRootScript(Dir, P, 'publish');
    RunRootScript(Dir, P, 'postpublish');
  End;
  StdOut('+ ' + Name + '@' + Ver);
End;

{ requete simple au registre (JSON) ; Nil si erreur (deja affichee) }
Function RegJson(Const Method, Path, Body : AnsiString; Var Status : LongInt) : PJ;
Var Url : AnsiString; R : THttpResp; H : TStrArr;
Begin
  Result := Nil;
  Url := CfgGet('registry');
  If Not EndsWith(Url, '/') Then Url := Url + '/';
  Url := Url + Path;
  H := RegHeaders(Url, 'application/json');
  If Body <> '' Then AddStr(H, 'Content-Type: application/json');
  R := HttpDo(Method, Url, H, Body);
  Status := R.Status;
  If (R.ErrCode <> '') Or (R.Status < 200) Or (R.Status >= 300) Then
  Begin
    SetHttpErr(Method, Url, R, Path);
    If (R.Status = 401) And (AuthFor(Url) = '') Then
      NpmFail('ENEEDAUTH', 'need auth This command requires you to be logged in to ' + CfgGet('registry') + #10 +
        'need auth You need to authorize this machine using `npm adduser`', 1)
    Else ReportRegErr(Path);
    Exit;
  End;
  Result := JParse(R.Body);
  If Result = Nil Then Result := JObjV;
End;

Function CmdWhoami : Boolean;
Var J : PJ; St : LongInt;
Begin
  Result := True;
  If AuthFor(CfgGet('registry')) = '' Then
  Begin
    LogError('code ENEEDAUTH');
    LogError('need auth This command requires you to be logged in.');
    LogError('need auth You need to authorize this machine using `npm adduser`');
    LogFinalLine;
    ExitCodeV := 1;
    Exit;
  End;
  J := RegJson('GET', '-/whoami', '', St);
  If J = Nil Then Exit;
  If CfgBool('json') Then StdOut(JQuote(JS(J, 'username'))) Else StdOut(JS(J, 'username'));
End;

Function CmdPing : Boolean;
Var J : PJ; St : LongInt; T0 : Int64;
Begin
  Result := True;
  T0 := TickMs;
  LogNotice('PING ' + CfgGet('registry'));
  J := RegJson('GET', '-/ping?write=true', '', St);
  If J = Nil Then Exit;
  LogNotice('PONG ' + IStr(TickMs - T0) + 'ms');
  If CfgBool('json') Then StdOut(JStringify(J, '  '));
End;

Function CmdLogin : Boolean;
Var U, Pw, Em, Body, Key : AnsiString; J : PJ; St : LongInt;
Begin
  Result := True;
  LogNotice('Log in on ' + CfgGet('registry'));
  If (CfgGet('auth-type') = 'web') And False Then ;
  OutText(1, 'Username: ');
  If Not ReadStdLine(U) Then U := '';
  OutText(1, 'Password: ');
  If Not ReadStdLine(Pw) Then Pw := '';
  OutText(1, 'Email: (this IS public) ');
  If Not ReadStdLine(Em) Then Em := '';
  Body := '{"_id":"org.couchdb.user:' + U + '","name":' + JQuote(U) + ',"password":' + JQuote(Pw) +
    ',"email":' + JQuote(Em) + ',"type":"user","roles":[],"date":"' + IsoDate(UnixMs) + '"}';
  J := RegJson('PUT', '-/user/org.couchdb.user:' + UrlEncode(U), Body, St);
  If J = Nil Then Exit;
  Key := RegistryKey(CfgGet('registry'));
  LayerSet(L_USER, Key + ':_authToken', JS(J, 'token'));
  SaveRc(L_USER);
  StdOut('Logged in on ' + CfgGet('registry') + '.');
End;

Function CmdLogout : Boolean;
Var Key : AnsiString; J : PJ; St, L : LongInt;
Begin
  Result := True;
  Key := RegistryKey(CfgGet('registry'));
  If CfgGet(Key + ':_authToken') = '' Then
  Begin
    NpmFail('ENEEDAUTH', 'not logged in to ' + CfgGet('registry') + ', so can''t log out!', 1);
    Exit;
  End;
  J := RegJson('DELETE', '-/user/token/' + CfgGet(Key + ':_authToken'), '', St);
  For L := L_PROJ To L_GLOB Do
    If LayerIdx(L, Key + ':_authToken') >= 0 Then
    Begin
      LayerDel(L, Key + ':_authToken');
      SaveRc(L);
    End;
  If J <> Nil Then JFree(J);
End;

{ ---- dist-tag ---- }

Function CmdDistTag(Const Args : TStrArr) : Boolean;
Var Sub, Pkg, Tag, Ver, Ind, Nl : AnsiString; J, P : PJ; St, K : LongInt; Sp : TSpec;
Begin
  Result := True;
  If Length(Args) = 0 Then Sub := 'ls' Else Sub := Args[0];
  If (Sub = 'ls') Or (Sub = 'list') Then
  Begin
    If Length(Args) > 1 Then Pkg := Args[1]
    Else
    Begin
      P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
      Pkg := JS(P, 'name');
    End;
    J := RegJson('GET', '-/package/' + EscapePkgName(Pkg) + '/dist-tags', '', St);
    If J = Nil Then Exit;
    For K := 0 To J^.N - 1 Do StdOut(J^.Keys[K] + ': ' + JText(J^.Vals[K]));
    Exit;
  End;
  If (Sub = 'add') And (Length(Args) >= 2) Then
  Begin
    Sp := ParseSpec(Args[1], GetCwd);
    If Length(Args) > 2 Then Tag := Args[2] Else Tag := CfgGet('tag');
    Ver := Sp.FetchSpec;
    J := RegJson('PUT', '-/package/' + EscapePkgName(Sp.Name) + '/dist-tags/' + UrlEncode(Tag), JQuote(Ver), St);
    If J = Nil Then Exit;
    StdOut('+' + Tag + ': ' + Sp.Name + '@' + Ver);
    Exit;
  End;
  If ((Sub = 'rm') Or (Sub = 'remove')) And (Length(Args) >= 3) Then
  Begin
    J := RegJson('DELETE', '-/package/' + EscapePkgName(Args[1]) + '/dist-tags/' + UrlEncode(Args[2]), '', St);
    If J = Nil Then Exit;
    StdOut('-' + Args[2] + ': ' + Args[1]);
    Exit;
  End;
  UsageError('dist-tag', '');
End;

{ ---- deprecate / unpublish / owner / access / star ---- }

Function CmdDeprecate(Const Args : TStrArr) : Boolean;
Var Sp : TSpec; Doc, V : PJ; K, St : LongInt; R : THttpResp; Url : AnsiString; H : TStrArr;
Begin
  Result := True;
  If Length(Args) < 2 Then
  Begin
    UsageError('deprecate', '');
    Exit;
  End;
  Sp := ParseSpec(Args[0], GetCwd);
  Doc := FetchPackument(Sp.Name, True);
  If Doc = Nil Then
  Begin
    ReportRegErr(Args[0]);
    Exit;
  End;
  V := JGet(Doc, 'versions');
  For K := 0 To V^.N - 1 Do
    If (Sp.FetchSpec = '*') Or Satisfies(V^.Keys[K], Sp.FetchSpec) Then JSetS(V^.Vals[K], 'deprecated', Args[1]);
  Url := RegistryFor(Sp.Name) + EscapePkgName(Sp.Name);
  H := RegHeaders(Url, 'application/json');
  AddStr(H, 'Content-Type: application/json');
  R := HttpDo('PUT', Url, H, JStringify(Doc, ''));
  If (R.Status < 200) Or (R.Status >= 300) Then
  Begin
    SetHttpErr('PUT', Url, R, Args[0]);
    ReportRegErr(Args[0]);
  End;
  St := 0;
  If St = 0 Then ;
End;

Function CmdUnpublish(Const Args : TStrArr) : Boolean;
Var Sp : TSpec; Doc, Vers : PJ; Url, Rev, Ind, Nl : AnsiString; R : THttpResp; H : TStrArr; P : PJ;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
    If P = Nil Then
    Begin
      UsageError('unpublish', '');
      Exit;
    End;
    Sp := ParseSpec(JS(P, 'name') + '@' + JS(P, 'version'), GetCwd);
  End
  Else Sp := ParseSpec(Args[0], GetCwd);
  If ((Sp.FetchSpec = '*') Or (Sp.FetchSpec = '')) And Not CfgBool('force') Then
  Begin
    NpmFail('EUSAGE', 'Refusing to delete entire project.' + #10 + 'Run with --force to do this.', 1);
    Exit;
  End;
  Doc := FetchPackument(Sp.Name, True);
  If Doc = Nil Then
  Begin
    ReportRegErr(Sp.Name);
    Exit;
  End;
  Rev := JS(Doc, '_rev');
  Url := RegistryFor(Sp.Name) + EscapePkgName(Sp.Name) + '/-rev/' + Rev;
  H := RegHeaders(Url, 'application/json');
  If CfgBool('dry-run') Then
  Begin
    StdOut('- ' + Sp.Name + '@' + Sp.FetchSpec);
    Exit;
  End;
  If (Sp.FetchSpec = '*') Then R := HttpDo('DELETE', Url, H, '')
  Else
  Begin
    Vers := JGet(Doc, 'versions');
    JDel(Vers, Sp.FetchSpec);
    AddStr(H, 'Content-Type: application/json');
    R := HttpDo('PUT', Url, H, JStringify(Doc, ''));
  End;
  If (R.Status < 200) Or (R.Status >= 300) Then
  Begin
    SetHttpErr('PUT', Url, R, Sp.Name);
    ReportRegErr(Sp.Name);
    Exit;
  End;
  If Sp.FetchSpec = '*' Then StdOut('- ' + Sp.Name) Else StdOut('- ' + Sp.Name + '@' + Sp.FetchSpec);
End;

Function CmdOwner(Const Args : TStrArr) : Boolean;
Var Doc, M : PJ; K : LongInt; Pkg : AnsiString;
Begin
  Result := True;
  If (Length(Args) >= 1) And ((Args[0] = 'ls') Or (Args[0] = 'list')) Then
  Begin
    If Length(Args) > 1 Then Pkg := Args[1] Else Pkg := '';
    If Pkg = '' Then
    Begin
      UsageError('owner', '');
      Exit;
    End;
    Doc := FetchPackument(ParseSpec(Pkg, GetCwd).Name, True);
    If Doc = Nil Then
    Begin
      ReportRegErr(Pkg);
      Exit;
    End;
    M := JGet(Doc, 'maintainers');
    If (M <> Nil) And (M^.K = JARR) Then
      For K := 0 To M^.N - 1 Do StdOut(JS(M^.Vals[K], 'name') + ' <' + JS(M^.Vals[K], 'email') + '>');
    Exit;
  End;
  If (Length(Args) >= 1) And ((Args[0] = 'add') Or (Args[0] = 'rm') Or (Args[0] = 'remove')) Then
  Begin
    NpmFail('ENOTSUP', 'Zero Node.js: npm owner ' + Args[0] + ' is not supported by this version', 1);
    Exit;
  End;
  UsageError('owner', '');
End;

Function CmdStars(Const Args : TStrArr; Const Which : AnsiString) : Boolean;
Var J, R : PJ; St, K : LongInt; User : AnsiString;
Begin
  Result := True;
  If Which = 'stars' Then
  Begin
    If Length(Args) > 0 Then User := Args[0]
    Else
    Begin
      J := RegJson('GET', '-/whoami', '', St);
      If J = Nil Then Exit;
      User := JS(J, 'username');
    End;
    J := RegJson('GET', '-/_view/starredByUser?key=%22' + UrlEncode(User) + '%22', '', St);
    If J = Nil Then Exit;
    R := JGet(J, 'rows');
    If (R <> Nil) And (R^.K = JARR) Then
      For K := 0 To R^.N - 1 Do StdOut(JS(R^.Vals[K], 'value'));
    Exit;
  End;
  If Length(Args) = 0 Then
  Begin
    UsageError(Which, '');
    Exit;
  End;
  NpmFail('ENOTSUP', 'Zero Node.js: npm ' + Which + ' needs the registry user API, which is not available in this version', 1);
End;

{ ---- search ---- }

Function CmdSearch(Const Args : TStrArr) : Boolean;
Var Q, Url, Line, Ex : AnsiString; J, Objs, O, P, M, Kw, Arr : PJ; K, I, Lim : LongInt; R : THttpResp; H : TStrArr;
    First : Boolean;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    NpmFail('', 'search must be called with arguments', 1);
    Exit;
  End;
  Q := JoinStr(Args, ' ');
  If CfgGet('searchopts') <> '' Then Q := Q + ' ' + CfgGet('searchopts');
  Lim := CfgInt('searchlimit', 20);
  Url := CfgGet('registry');
  If Not EndsWith(Url, '/') Then Url := Url + '/';
  Url := Url + '-/v1/search?text=' + UrlEncode(Q) + '&size=' + IStr(Lim) + '&from=0&quality=0.65&popularity=0.98&maintenance=0.5';
  H := RegHeaders(Url, 'application/json');
  R := HttpDo('GET', Url, H, '');
  If (R.ErrCode <> '') Or (R.Status <> 200) Then
  Begin
    SetHttpErr('GET', Url, R, Q);
    ReportRegErr(Q);
    Exit;
  End;
  J := JParse(R.Body);
  Objs := JGet(J, 'objects');
  If ((Objs = Nil) Or (Objs^.N = 0)) And Not CfgBool('json') Then
  Begin
    StdOut('No matches found for "' + Q + '"');
    Exit;
  End;
  Ex := LowerS(CfgGet('searchexclude'));
  If CfgBool('json') Then
  Begin
    First := True;
    If Objs <> Nil Then
    For K := 0 To Objs^.N - 1 Do
    Begin
      P := JClone(JGet(Objs^.Vals[K], 'package'));
      If (Ex <> '') And (Pos(Ex, LowerS(JS(P, 'name') + ' ' + JS(P, 'description'))) > 0) Then Continue;
      If First Then StdOut('[') Else
      Begin
        StdOut('');
        StdOut(',');
      End;
      StdOut('');
      StdOut(JStringify(P, ''));
      First := False;
    End;
    If First Then
    Begin
      StdOut('');
      StdOut('[]');
    End
    Else StdOut(']');
    StdOut('');
    Exit;
  End;
  For K := 0 To Objs^.N - 1 Do
  Begin
    P := JGet(Objs^.Vals[K], 'package');
    If (Ex <> '') And (Pos(Ex, LowerS(JS(P, 'name') + ' ' + JS(P, 'description'))) > 0) Then Continue;
    If CfgBool('parseable') Then
    Begin
      { format-search-stream.js : [name, description, author (toujours
        absent), date, version, keywords].filter(Boolean).join(tab) }
      Line := ReplaceChar(JS(P, 'name'), #9, ' ');
      If JS(P, 'description') <> '' Then Line := Line + #9 + ReplaceChar(JS(P, 'description'), #9, ' ');
      If JS(P, 'date') <> '' Then Line := Line + #9 + Copy(JS(P, 'date'), 1, 10) Else Line := Line + #9'prehistoric';
      If JS(P, 'version') <> '' Then Line := Line + #9 + JS(P, 'version');
      Line := Line + #9;
      Kw := JGet(P, 'keywords');
      If (Kw <> Nil) And (Kw^.K = JARR) Then
        For I := 0 To Kw^.N - 1 Do
        Begin
          If I > 0 Then Line := Line + ',';
          Line := Line + ReplaceChar(JText(Kw^.Vals[I]), #9, ' ');
        End
      Else If (Kw <> Nil) And (Kw^.K = JSTR) Then Line := Line + ReplaceChar(JText(Kw), #9, ' ');
      StdOut(Line);
      Continue;
    End;
    StdOut(JS(P, 'name'));
    If JS(P, 'description') <> '' Then StdOut(JS(P, 'description'));
    Line := 'Version ' + JS(P, 'version') + ' published ' + Copy(JS(P, 'date'), 1, 10);
    If JS(JGet(P, 'publisher'), 'username') <> '' Then Line := Line + ' by ' + JS(JGet(P, 'publisher'), 'username');
    StdOut(Line);
    M := JGet(P, 'maintainers');
    If (M <> Nil) And (M^.K = JARR) And (M^.N > 0) Then
    Begin
      Line := 'Maintainers:';
      For I := 0 To M^.N - 1 Do Line := Line + ' ' + JS(M^.Vals[I], 'username');
      StdOut(Line);
    End;
    Kw := JGet(P, 'keywords');
    If (Kw <> Nil) And (Kw^.K = JARR) And (Kw^.N > 0) Then
    Begin
      Line := 'Keywords:';
      For I := 0 To Kw^.N - 1 Do Line := Line + ' ' + JText(Kw^.Vals[I]);
      StdOut(Line);
    End;
    StdOut('https://npm.im/' + JS(P, 'name'));
    StdOut('');
  End;
  Arr := Nil; O := Nil;
  If Arr = O Then ;
End;


{ ---- config ---- }

Function CfgDisplay(Const V : AnsiString) : AnsiString;
Var A : TStrArr; K : LongInt;
Begin
  If Pos(#1, V) > 0 Then
  Begin
    A := SplitStr(V, #1);
    Result := '[';
    For K := 0 To High(A) Do
    Begin
      If K > 0 Then Result := Result + ',';
      Result := Result + JQuote(A[K]);
    End;
    Result := Result + ']';
  End
  Else If (V = 'true') Or (V = 'false') Or (V = 'null') Then Result := V
  Else Result := JQuote(V);
End;

Function IsSecretKey(Const K : AnsiString) : Boolean;
Begin
  Result := EndsWith(K, '_authToken') Or EndsWith(K, '_auth') Or EndsWith(K, '_password') Or (K = '_auth');
End;

{ ---- definitions de @npmcli/config (npm 10) : nom, types, defaut JSON ----
  types : b booleen, n nombre, a tableau, z null, s chaine }
Const
  NPM_DEF_N = 156;
  NPM_DEFS : Array[0..155] Of String[120] = (
    '_auth|zs|null',
    'access|zs|null',
    'all|b|false',
    'allow-same-version|b|false',
    'also|zs|null',
    'audit|b|true',
    'audit-level|zs|null',
    'auth-type|s|"web"',
    'before|zs|null',
    'bin-links|b|true',
    'browser|bzs|null',
    'ca|azs|null',
    'cache|s|@',
    'cache-max|n|null',
    'cache-min|n|0',
    'cafile|s|null',
    'call|s|""',
    'cert|zs|null',
    'cidr|azs|null',
    'color|bs|true',
    'commit-hooks|b|true',
    'cpu|zs|null',
    'depth|nz|null',
    'description|b|true',
    'dev|b|false',
    'diff|as|[]',
    'diff-ignore-all-space|b|false',
    'diff-name-only|b|false',
    'diff-no-prefix|b|false',
    'diff-dst-prefix|s|"b/"',
    'diff-src-prefix|s|"a/"',
    'diff-text|b|false',
    'diff-unified|n|3',
    'dry-run|b|false',
    'editor|s|@',
    'engine-strict|b|false',
    'expect-result-count|nz|null',
    'expect-results|bz|null',
    'fetch-retries|n|2',
    'fetch-retry-factor|n|10',
    'fetch-retry-maxtimeout|n|60000',
    'fetch-retry-mintimeout|n|10000',
    'fetch-timeout|n|300000',
    'force|b|false',
    'foreground-scripts|b|false',
    'format-package-lock|b|true',
    'fund|b|true',
    'git|s|"git"',
    'git-tag-version|b|true',
    'global|b|false',
    'globalconfig|s|@',
    'global-style|b|false',
    'heading|s|"npm"',
    'https-proxy|zs|null',
    'if-present|b|false',
    'ignore-scripts|b|false',
    'include|as|[]',
    'include-staged|b|false',
    'include-workspace-root|b|false',
    'init-author-email|s|""',
    'init-author-name|s|""',
    'init-author-url|s|""',
    'init-license|s|"ISC"',
    'init-module|s|@',
    'init-version|s|"1.0.0"',
    'init.author.email|s|""',
    'init.author.name|s|""',
    'init.author.url|s|""',
    'init.license|s|"ISC"',
    'init.module|s|@',
    'init.version|s|"1.0.0"',
    'install-links|b|false',
    'install-strategy|s|"hoisted"',
    'json|b|false',
    'key|zs|null',
    'legacy-bundling|b|false',
    'legacy-peer-deps|b|false',
    'libc|zs|null',
    'link|b|false',
    'local-address|zs|null',
    'location|s|"user"',
    'lockfile-version|zs|null',
    'loglevel|s|"notice"',
    'logs-dir|zs|null',
    'logs-max|n|10',
    'long|b|false',
    'maxsockets|n|15',
    'message|s|"%s"',
    'node-options|zs|null',
    'noproxy|as|""',
    'offline|b|false',
    'omit|as|[]',
    'omit-lockfile-registry-resolved|b|false',
    'only|zs|null',
    'optional|bz|null',
    'os|zs|null',
    'otp|zs|null',
    'package|as|[]',
    'package-lock|b|true',
    'package-lock-only|b|false',
    'pack-destination|s|"."',
    'parseable|b|false',
    'prefer-dedupe|b|false',
    'prefer-offline|b|false',
    'prefer-online|b|false',
    'prefix|s|@',
    'preid|s|""',
    'production|bz|null',
    'progress|b|true',
    'provenance|b|false',
    'provenance-file|s|null',
    'proxy|zs|null',
    'read-only|b|false',
    'rebuild-bundle|b|true',
    'registry|s|"https://registry.npmjs.org/"',
    'replace-registry-host|s|"npmjs"',
    'save|b|true',
    'save-bundle|b|false',
    'save-dev|b|false',
    'save-exact|b|false',
    'save-optional|b|false',
    'save-peer|b|false',
    'save-prefix|s|"^"',
    'save-prod|b|false',
    'sbom-format|s|null',
    'sbom-type|s|"library"',
    'scope|s|""',
    'script-shell|zs|null',
    'searchexclude|s|""',
    'searchlimit|n|20',
    'searchopts|s|""',
    'searchstaleness|n|900',
    'shell|s|@',
    'shrinkwrap|b|true',
    'sign-git-commit|b|false',
    'sign-git-tag|b|false',
    'strict-peer-deps|b|false',
    'strict-ssl|b|true',
    'tag|s|"latest"',
    'tag-version-prefix|s|"v"',
    'timing|b|false',
    'umask|s|0',
    'unicode|b|false',
    'update-notifier|b|true',
    'usage|b|false',
    'user-agent|s|"npm/{npm-version} node/{node-version} {platform} {arch} workspaces/{workspaces} {ci}"',
    'userconfig|s|@',
    'version|b|false',
    'versions|b|false',
    'viewer|s|"man"',
    'which|nz|null',
    'workspace|as|[]',
    'workspaces|bz|null',
    'workspaces-update|b|true',
    'yes|bz|null',
    'npm-version|s|@');

Function DefIdx(Const Key : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To NPM_DEF_N - 1 Do
    If Copy(NPM_DEFS[K], 1, Pos('|', NPM_DEFS[K]) - 1) = Key Then
    Begin
      Result := K;
      Exit;
    End;
End;

Function DefKey(K : LongInt) : AnsiString;
Begin
  Result := Copy(NPM_DEFS[K], 1, Pos('|', NPM_DEFS[K]) - 1);
End;

Function DefFlags(K : LongInt) : AnsiString;
Var S : AnsiString;
Begin
  S := NPM_DEFS[K];
  Delete(S, 1, Pos('|', S));
  Result := Copy(S, 1, Pos('|', S) - 1);
End;

{ valeur par defaut affichee (JSON) ; "@" : calculee ici }
Function DefJson(K : LongInt) : AnsiString;
Var S, Key, V : AnsiString;
Begin
  S := NPM_DEFS[K];
  Delete(S, 1, Pos('|', S));
  Delete(S, 1, Pos('|', S));
  Result := S;
  { type tableau et defaut chaine : affiche comme un tableau (noproxy) }
  If (S <> '') And (S[1] = '"') And (Pos('a', DefFlags(K)) > 0) Then Result := '[' + S + ']';
  If S <> '@' Then Exit;
  Key := DefKey(K);
  If Key = 'cache' Then V := CacheDir
  Else If Key = 'globalconfig' Then
  Begin
    If IS_OS2 Then V := PathJoin(DefaultGlobalPrefix, 'npmrc') Else V := PathJoin(PathJoin(DefaultGlobalPrefix, 'etc'), 'npmrc');
  End
  Else If (Key = 'init-module') Or (Key = 'init.module') Then V := PathJoin(HomeDir, '.npm-init.js')
  Else If Key = 'prefix' Then V := DefaultGlobalPrefix
  Else If Key = 'userconfig' Then V := PathJoin(HomeDir, '.npmrc')
  Else If Key = 'npm-version' Then V := NPM_VERSION
  Else If Key = 'shell' Then
  Begin
    If IS_OS2 Then V := GetEnvVar('COMSPEC') Else V := GetEnvVar('SHELL');
    If V = '' Then
    Begin
      If IS_OS2 Then V := 'CMD.EXE' Else V := 'sh';
    End;
  End
  Else If Key = 'editor' Then
  Begin
    V := GetEnvVar('EDITOR');
    If V = '' Then V := GetEnvVar('VISUAL');
    If V = '' Then
    Begin
      If IS_OS2 Then V := 'E.EXE' Else V := 'vi';
    End;
  End;
  Result := JQuote(V);
End;

{ valeur brute d'une couche (tableaux : #1) -> JSON type selon la definition }
Function TypedJson(Const Key, Raw : AnsiString) : AnsiString;
Var K, I : LongInt; F : AnsiString; A : TStrArr; Ok : Boolean;
  Function One(Const V : AnsiString) : AnsiString;
  Var J : LongInt; Num : Boolean;
  Begin
    If (Pos('b', F) > 0) And ((V = 'true') Or (V = 'false')) Then Result := V
    Else If (Pos('z', F) > 0) And (V = 'null') Then Result := V
    Else If (Pos('n', F) > 0) And (V <> '') Then
    Begin
      Num := True;
      For J := 1 To Length(V) Do
        If Not (V[J] In ['0'..'9', '.', '-']) Then Num := False;
      If Num Then Result := V Else Result := JQuote(V);
    End
    Else Result := JQuote(V);
  End;
Begin
  K := DefIdx(Key);
  If K < 0 Then
  Begin
    If Pos(#1, Raw) > 0 Then
    Begin
      A := SplitStr(Raw, #1);
      Result := '[';
      For I := 0 To High(A) Do
      Begin
        If I > 0 Then Result := Result + ',';
        Result := Result + JQuote(A[I]);
      End;
      Result := Result + ']';
    End
    Else Result := JQuote(Raw);
    Exit;
  End;
  F := DefFlags(K);
  Ok := Pos('a', F) > 0;
  If Ok Or (Pos(#1, Raw) > 0) Then
  Begin
    A := SplitStr(Raw, #1);
    Result := '[';
    For I := 0 To High(A) Do
    Begin
      If I > 0 Then Result := Result + ',';
      Result := Result + One(A[I]);
    End;
    Result := Result + ']';
  End
  Else Result := One(Raw);
End;

{ valeur pour "npm config get" (String() de JavaScript) }
Function CfgGetText(Const Key : AnsiString) : AnsiString;
Var L, K : LongInt; J : AnsiString;
Begin
  L := CfgWhere(Key);
  If (L >= 0) And (L <> L_DEF) Then
  Begin
    J := TypedJson(Key, Cfg[L].Vals[LayerIdx(L, Key)]);
  End
  Else
  Begin
    K := DefIdx(Key);
    If K < 0 Then
    Begin
      Result := 'undefined';
      Exit;
    End;
    J := DefJson(K);
  End;
  If (J <> '') And (J[1] = '"') Then Result := JText(JParse(J))
  Else If (J <> '') And (J[1] = '[') Then Result := ReplaceAll(ReplaceAll(Copy(J, 2, Length(J) - 2), '","', ','), '"', '')
  Else Result := J;
End;

Function CmdConfig(Const Args : TStrArr) : Boolean;
Var Sub, Key, Val, Loc, Out : AnsiString; K, L, I, Where : LongInt; Lst : Boolean; J : PJ; Kv : TStrArr;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    UsageError('config', '');
    Exit;
  End;
  Sub := Args[0];
  Loc := CfgGet('location');
  If CfgBool('global') Then Loc := 'global';
  If Loc = '' Then Loc := 'user';
  If Loc = 'global' Then L := L_GLOB Else If Loc = 'project' Then L := L_PROJ Else L := L_USER;
  If Sub = 'set' Then
  Begin
    If Length(Args) < 2 Then
    Begin
      UsageError('config', '');
      Exit;
    End;
    For K := 1 To High(Args) Do
    Begin
      Key := Args[K];
      If Pos('=', Key) > 0 Then
      Begin
        Val := Copy(Key, Pos('=', Key) + 1, Length(Key));
        Key := Copy(Key, 1, Pos('=', Key) - 1);
      End
      Else If K < High(Args) Then
      Begin
        Val := Args[K + 1];
        LayerSet(L, Key, Val);
        Break;
      End
      Else Val := '';
      LayerSet(L, Key, Val);
    End;
    { cles connues seulement (config.js) }
    For K := 1 To High(Args) Do
    Begin
      Key := Args[K];
      If Pos('=', Key) > 0 Then Key := Copy(Key, 1, Pos('=', Key) - 1);
      While Pos(':', Key) > 0 Do Delete(Key, 1, Pos(':', Key));
      If (DefIdx(Key) < 0) And Not ((Key = '_auth') Or (Key = '_authToken') Or (Key = '_password') Or
         (Key = 'certfile') Or (Key = 'email') Or (Key = 'keyfile') Or (Key = 'username')) Then
      Begin
        NpmFail('', '`' + Key + '` is not a valid npm option', 1);
        Exit;
      End;
      If (Pos('=', Args[K]) = 0) And (K < High(Args)) Then Break;
    End;
    If Not SaveRc(L) Then NpmFail('EACCES', 'cannot write ' + Cfg[L].Src, 1);
    Exit;
  End;
  If Sub = 'get' Then
  Begin
    If Length(Args) = 1 Then
    Begin
      Sub := 'list';
    End
    Else
    Begin
      For K := 1 To High(Args) Do
      Begin
        Key := Args[K];
        If IsSecretKey(Key) Then
        Begin
          NpmFail('EUSAGE', 'The ' + Key + ' option is protected, and can not be retrieved in this way', 1);
          Exit;
        End;
        If Key = 'prefix' Then Val := GlobalPrefix
        Else If (Key = 'cache') Then Val := CacheDir
        Else Val := CfgGetText(Key);
        If Length(Args) > 2 Then StdOut(Key + '=' + Val) Else StdOut(Val);
      End;
      Exit;
    End;
  End;
  If (Sub = 'delete') Or (Sub = 'rm') Or (Sub = 'del') Then
  Begin
    For K := 1 To High(Args) Do LayerDel(L, Args[K]);
    SaveRc(L);
    Exit;
  End;
  If (Sub = 'list') Or (Sub = 'ls') Then
  Begin
    Lst := CfgBool('long');
    If CfgBool('json') Then
    Begin
      { toutes les cles : celles des couches (cli d'abord), puis les defauts }
      J := JObjV;
      For L := 0 To 5 Do
        For K := 0 To High(Cfg[L].Keys) Do
          If Not JHas(J, Cfg[L].Keys[K]) And Not IsSecretKey(Cfg[L].Keys[K]) Then
            JSet(J, Cfg[L].Keys[K], JParse(TypedJson(Cfg[L].Keys[K], Cfg[L].Vals[K])));
      For K := 0 To NPM_DEF_N - 1 Do
        If Not JHas(J, DefKey(K)) And Not IsSecretKey(DefKey(K)) Then JSet(J, DefKey(K), JParse(DefJson(K)));
      StdOut(JStringify(J, '  '));
      Exit;
    End;
    Out := '';
    For L := 6 DownTo 0 Do
    Begin
      If (L = L_DEF) And Not Lst Then Continue;
      If L = L_DEF Then
      Begin
        SetLength(Kv, 0);
        For K := 0 To NPM_DEF_N - 1 Do AddStr(Kv, DefKey(K));
      End
      Else Kv := Copy(Cfg[L].Keys, 0, Length(Cfg[L].Keys));
      If Length(Kv) = 0 Then Continue;
      SortStrArr(Kv, True);
      If L = L_CLI Then Out := Out + '; "cli" config from command line options' + #10#10
      Else If L = L_ENV Then Out := Out + '; "env" config from environment' + #10#10
      Else If L = L_DEF Then Out := Out + '; "default" config from default values' + #10#10
      Else Out := Out + '; "' + LayerNames[L] + '" config from ' + Cfg[L].Src + #10#10;
      For I := 0 To High(Kv) Do
      Begin
        If IsSecretKey(Kv[I]) Then Val := '(protected)'
        Else If L = L_DEF Then Val := DefJson(DefIdx(Kv[I]))
        Else Val := TypedJson(Kv[I], Cfg[L].Vals[LayerIdx(L, Kv[I])]);
        Where := CfgWhere(Kv[I]);
        If (Where >= 0) And (Where < L) Then Out := Out + '; ' + Kv[I] + ' = ' + Val + ' ; overridden by ' + LayerNames[Where] + #10
        Else Out := Out + Kv[I] + ' = ' + Val + #10;
      End;
      Out := Out + #10;
    End;
    If Not Lst Then
      Out := Out + '; node bin location = ' + NodeExe + #10 + '; node version = ' + NODE_VERSION + #10 +
        '; npm local prefix = ' + LocalPrefix + #10 + '; npm version = ' + NPM_VERSION + #10 + '; cwd = ' + GetCwd + #10 +
        '; HOME = ' + HomeDir + #10 + '; Run `npm config ls -l` to show all defaults.' + #10#10;
    If Not CfgBool('global') Then
    Begin
      J := JReadFile(PathJoin(LocalPrefix, 'package.json'), Val, Key);
      If (J <> Nil) And JIsObj(JGet(J, 'publishConfig')) Then
      Begin
        Out := Out + '; "publishConfig" from ' + PathJoin(LocalPrefix, 'package.json') + #10 +
          '; This set of config values will be used at publish-time.' + #10#10;
        Kv := Copy(JGet(J, 'publishConfig')^.Keys, 0, JGet(J, 'publishConfig')^.N);
        SortStrArr(Kv, True);
        For I := 0 To High(Kv) Do
          If IsSecretKey(Kv[I]) Then Out := Out + Kv[I] + ' = (protected)' + #10
          Else Out := Out + Kv[I] + ' = ' + JStringify(JGet(JGet(J, 'publishConfig'), Kv[I]), '') + #10;
        Out := Out + #10;
      End;
    End;
    StdOut(TrimNl(Out));
    Exit;
  End;
  If Sub = 'edit' Then
  Begin
    If Not FileExists(Cfg[L].Src) Then SaveRc(L);
    ExitCodeV := RunShell(CfgGet('shell'), CfgGet('editor') + ' ' + QuoteArg(Cfg[L].Src), GetCwd);
    Exit;
  End;
  If Sub = 'fix' Then Exit;
  UsageError('config', '');
End;

{ ---- cache ---- }

Function DirSize(Const D : AnsiString; Var Files : LongInt) : Int64;
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; T : AnsiString;
Begin
  Result := 0;
  If Not ListDir(D, Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
    If Kinds[K] = 2 Then Result := Result + DirSize(PathJoin(D, Names[K]), Files)
    Else If FileRead(PathJoin(D, Names[K]), T) Then
    Begin
      Result := Result + Length(T);
      Inc(Files);
    End;
End;

Function CmdCache(Const Args : TStrArr) : Boolean;
Var Sub, F, Msg : AnsiString; N, K : LongInt; Sz : Int64; Sp : TSpec; D : TDepInfo; Data : AnsiString;
    Keys, Names, Lines, Out : TStrArr; Kinds : TIntArr; Ok : Boolean;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    UsageError('cache', '');
    Exit;
  End;
  Sub := Args[0];
  If (Sub = 'clean') Or (Sub = 'clear') Or (Sub = 'rm') Then
  Begin
    If Not CfgBool('force') Then
    Begin
      { message en plusieurs instructions : OS2PC limite une chaine
        constante a 255 caracteres }
      Msg := 'As of npm@5, the npm cache self-heals from corruption issues' + #10 +
        '  by treating integrity mismatches as cache misses.  As a result,' + #10 +
        '  data extracted from the cache is guaranteed to be valid.  If you' + #10;
      Msg := Msg + '  want to make sure everything is consistent, use `npm cache verify`' + #10 +
        '  instead.  Deleting the cache can only make npm go slower, and is' + #10 +
        '  not likely to correct any problems you may be encountering!' + #10 + #10;
      Msg := Msg + '  On the other hand, if you''re debugging an issue with the installer,' + #10 +
        '  or race conditions that depend on the timing of writing to an empty' + #10 +
        '  cache, you can use `npm install --cache /tmp/empty-cache` to use a' + #10;
      Msg := Msg + '  temporary cache instead of nuking the actual one.' + #10 + #10 +
        '  If you''re sure you want to delete the entire cache, rerun this command' + #10 +
        '  with --force.';
      { npm : une simple Error, sans code }
      NpmFail('', Msg, 1);
      Exit;
    End;
    RemoveTree(ZCacheDir);
    Exit;
  End;
  If Sub = 'verify' Then
  Begin
    N := 0;
    Sz := DirSize(ZCacheDir, N);
    F := ZCacheDir;
    If StartsWith(F, HomeDir) Then F := '~' + Copy(F, Length(HomeDir) + 1, Length(F));
    StdOut('Cache verified and compressed (' + F + ')');
    StdOut('Content verified: ' + IStr(N) + ' (' + IStr(Sz) + ' bytes)');
    StdOut('Index entries: ' + IStr(N));
    StdOut('Finished in ' + IStr((TickMs - StartMs) Div 1000) + '.' + IStr(((TickMs - StartMs) Mod 1000) Div 100) + 's');
    Exit;
  End;
  If Sub = 'add' Then
  Begin
    For K := 1 To High(Args) Do
    Begin
      Sp := ParseSpec(Args[K], GetCwd);
      If FetchDepInfo(Sp.Name, Sp.RawSpec, D) Then
      Begin
        If D.TarData = '' Then FetchTarball(D.Resolved, D.Integrity, '', Data);
      End
      Else
      Begin
        RegErrCode := D.ErrCode; RegErrMsg := D.Err;
        ReportRegErr(Args[K]);
        Exit;
      End;
    End;
    Exit;
  End;
  If (Sub = 'ls') Or (Sub = 'list') Then
  Begin
    { cles du cache, comme cacache : make-fetch-happen:request-cache:<url> }
    SetLength(Keys, 0);
    If ListDir(PathJoin(ZCacheDir, 'index'), Names, Kinds) Then
      For K := 0 To High(Names) Do
        If EndsWith(LowerS(Names[K]), '.h') And FileRead(PathJoin(PathJoin(ZCacheDir, 'index'), Names[K]), Data) Then
        Begin
          Lines := SplitStr(ReplaceAll(Data, #13, ''), #10);
          If (Length(Lines) >= 3) And (Lines[2] <> '') Then AddStr(Keys, Lines[2]);
        End;
    If ListDir(PathJoin(ZCacheDir, 'content'), Names, Kinds) Then
      For K := 0 To High(Names) Do
        If EndsWith(LowerS(Names[K]), '.u') And FileRead(PathJoin(PathJoin(ZCacheDir, 'content'), Names[K]), Data) Then
          AddStr(Keys, TrimS(Data));
    SetLength(Out, 0);
    For K := 0 To High(Keys) Do
    Begin
      Ok := Length(Args) < 2;
      For N := 1 To High(Args) Do
      Begin
        Sp := ParseSpec(Args[N], GetCwd);
        F := EscapePkgName(Sp.Name);
        If EndsWith(Keys[K], '/' + F) Or (Pos('/' + Sp.Name + '/-/', Keys[K]) > 0) Then
        Begin
          If (Pos('/-/', Keys[K]) > 0) And (Sp.Typ <> 'tag') And (Sp.FetchSpec <> '') Then
          Begin
            F := Keys[K];
            While Pos('-', F) > 0 Do Delete(F, 1, Pos('-', F));
            If EndsWith(F, '.tgz') Then F := Copy(F, 1, Length(F) - 4);
            Ok := Ok Or Satisfies(F, Sp.FetchSpec);
          End
          Else Ok := True;
        End;
      End;
      If Ok And (IndexStr(Out, 'make-fetch-happen:request-cache:' + Keys[K]) < 0) Then
        AddStr(Out, 'make-fetch-happen:request-cache:' + Keys[K]);
    End;
    SortStrArr(Out, True);
    For K := 0 To High(Out) Do StdOut(Out[K]);
    Exit;
  End;
  If Sub = 'npx' Then
  Begin
    If (Length(Args) > 1) And ((Args[1] = 'rm') Or (Args[1] = 'clean')) Then RemoveTree(PathJoin(CacheDir, '_npx'))
    Else StdOut(PathJoin(CacheDir, '_npx'));
    Exit;
  End;
  UsageError('cache', '');
End;

{ ---- version ---- }

Function CmdVersion(Const Args : TStrArr) : Boolean;
Var P, J : PJ; Ind, Nl, Old, New_, Txt, Pfx, Lock : AnsiString; Lk : PJ; Inc_ : AnsiString;
Begin
  Result := True;
  P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
  If Length(Args) = 0 Then
  Begin
    J := JObjV;
    If (P <> Nil) And (JS(P, 'name') <> '') Then JSetS(J, JS(P, 'name'), JS(P, 'version'));
    JSetS(J, 'npm', NPM_VERSION);
    JSetS(J, 'node', Copy(NODE_VERSION, 2, 20));
    JSetS(J, 'zero-node', ZERO_VERSION);
    JSetS(J, 'acorn', '8.14.0');
    JSetS(J, 'ada', '2.9.2');
    JSetS(J, 'modules', '127');
    JSetS(J, 'napi', '9');
    JSetS(J, 'uv', '1.49.1');
    JSetS(J, 'v8', '12.4.254.21-node.21');
    If CfgBool('json') Then StdOut(JStringify(J, '  ')) Else StdOut(Inspect(J));
    JFree(J);
    Exit;
  End;
  If P = Nil Then
  Begin
    FailNoPkgJson;
    Exit;
  End;
  Old := JS(P, 'version');
  Inc_ := Args[0];
  If (Inc_ = 'major') Or (Inc_ = 'minor') Or (Inc_ = 'patch') Or (Inc_ = 'premajor') Or (Inc_ = 'preminor') Or
     (Inc_ = 'prepatch') Or (Inc_ = 'prerelease') Then New_ := SvInc(Old, Inc_, CfgGet('preid'))
  Else If Inc_ = 'from-git' Then
  Begin
    NpmFail('ENOGIT', 'Zero Node.js: version from-git needs git', 1);
    Exit;
  End
  Else New_ := SvClean(Inc_);
  If New_ = '' Then
  Begin
    NpmFail('', 'Invalid version: ' + Inc_, 1);
    Exit;
  End;
  If (New_ = Old) And Not CfgBool('allow-same-version') Then
  Begin
    NpmFail('', 'Version not changed, might want --allow-same-version', 1);
    Exit;
  End;
  If Not RunRootScript(LocalPrefix, P, 'preversion') Then Exit;
  JSetS(P, 'version', New_);
  Txt := JStringify(P, Ind) + #10;
  If Nl <> #10 Then Txt := ReplaceAll(Txt, #10, Nl);
  FileWrite(PathJoin(LocalPrefix, 'package.json'), Txt);
  Lock := LockPath;
  Lk := JReadFile(Lock, Ind, Nl);
  If Lk <> Nil Then
  Begin
    JSetS(Lk, 'version', New_);
    If JGet(JGet(Lk, 'packages'), '') <> Nil Then JSetS(JGet(JGet(Lk, 'packages'), ''), 'version', New_);
    JWriteFile(Lock, Lk, Ind, Nl);
  End;
  If Not RunRootScript(LocalPrefix, P, 'version') Then Exit;
  Pfx := CfgGet('tag-version-prefix');
  StdOut(Pfx + New_);
  If CfgBool('git-tag-version') And DirExists(PathJoin(LocalPrefix, '.git')) And (WhichProg('git') <> '') Then
  Begin
    RunShell(CfgGet('shell'), 'git add package.json && git commit -m ' + QuoteArg(ReplaceAll(CfgGet('message'), '%s', New_)) +
      ' && git tag ' + Pfx + New_, LocalPrefix);
  End;
  RunRootScript(LocalPrefix, P, 'postversion');
End;

{ ---- pkg ---- }

Function SetPath(O : PJ; Const Path : AnsiString; V : PJ) : Boolean;
Var Parts : TStrArr; K : LongInt; C, N : PJ; Key : AnsiString;
Begin
  Result := False;
  Parts := SplitStr(ReplaceAll(ReplaceAll(Path, '[', '.'), ']', ''), '.');
  C := O;
  For K := 0 To High(Parts) - 1 Do
  Begin
    Key := Parts[K];
    N := JGet(C, Key);
    If (N = Nil) Or ((N^.K <> JOBJ) And (N^.K <> JARR)) Then
    Begin
      N := JObjV;
      JSet(C, Key, N);
    End;
    C := N;
  End;
  If C^.K = JARR Then
  Begin
    K := StrToIntDef(Parts[High(Parts)], -1);
    If (K >= 0) And (K < C^.N) Then C^.Vals[K] := V
    Else JAdd(C, V);
  End
  Else JSet(C, Parts[High(Parts)], V);
  Result := True;
End;

Function CmdPkg(Const Args : TStrArr) : Boolean;
Var P, V, R : PJ; Ind, Nl, Sub, Key, Val, Txt : AnsiString; K, E : LongInt; Parts : TStrArr; C : PJ;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    UsageError('pkg', '');
    Exit;
  End;
  P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
  If P = Nil Then
  Begin
    FailNoPkgJson;
    Exit;
  End;
  Sub := Args[0];
  If Sub = 'get' Then
  Begin
    If Length(Args) = 1 Then
    Begin
      StdOut(JStringify(P, '  '));
      Exit;
    End;
    If Length(Args) = 2 Then
    Begin
      V := JPath(P, Args[1]);
      If V <> Nil Then StdOut(JStringify(V, '  '));
      Exit;
    End;
    R := JObjV;
    For K := 1 To High(Args) Do
    Begin
      V := JPath(P, Args[K]);
      If V <> Nil Then JSet(R, Args[K], JClone(V));
    End;
    StdOut(JStringify(R, '  '));
    Exit;
  End;
  If Sub = 'set' Then
  Begin
    For K := 1 To High(Args) Do
    Begin
      E := Pos('=', Args[K]);
      If E = 0 Then
      Begin
        NpmFail('EUSAGE', 'npm pkg set expects a key=value pair of args.', 1);
        Exit;
      End;
      Key := Copy(Args[K], 1, E - 1);
      Val := Copy(Args[K], E + 1, Length(Args[K]));
      If EndsWith(Key, '[]') Then Key := Copy(Key, 1, Length(Key) - 2) + '[999999]';
      If CfgBool('json') Then
      Begin
        V := JParse(Val);
        If V = Nil Then V := JStrV(Val);
      End
      Else V := JStrV(Val);
      SetPath(P, Key, V);
    End;
  End
  Else If Sub = 'delete' Then
  Begin
    For K := 1 To High(Args) Do
    Begin
      Parts := SplitStr(Args[K], '.');
      C := P;
      For E := 0 To High(Parts) - 1 Do C := JGet(C, Parts[E]);
      If C <> Nil Then JDel(C, Parts[High(Parts)]);
    End;
  End
  Else If Sub = 'fix' Then
  Begin
    If JS(P, 'name') <> '' Then JSetS(P, 'name', LowerS(TrimS(JS(P, 'name'))));
    If JS(P, 'version') <> '' Then JSetS(P, 'version', SvClean(JS(P, 'version')));
  End
  Else
  Begin
    UsageError('pkg', '');
    Exit;
  End;
  Txt := JStringify(P, Ind) + #10;
  If Nl <> #10 Then Txt := ReplaceAll(Txt, #10, Nl);
  FileWrite(PathJoin(LocalPrefix, 'package.json'), Txt);
End;

{ ---- docs / bugs / repo ---- }

Function OpenUrl(Const U : AnsiString) : Boolean;
Var B : AnsiString;
Begin
  Result := True;
  B := CfgGet('browser');
  If (B = 'false') Or Not StdOutIsTTY Then
  Begin
    StdOut(U);
    Exit;
  End;
  StdOut(U);
  If IS_OS2 Then
  Begin
    {$IFDEF OS2PC}
    If FileExists('C:\EXPLORER.EXE') Then RunCmdLine('C:\EXPLORER.EXE ' + U, GetCwd, '');
    {$ENDIF}
  End
  Else If B <> '' Then RunShell('/bin/sh', B + ' ' + QuoteArg(U), GetCwd);
End;

Function RepoUrl(P : PJ) : AnsiString;
Var R : PJ;
Begin
  R := JGet(P, 'repository');
  If (R <> Nil) And (R^.K = JSTR) Then Result := R^.S Else Result := JS(R, 'url');
  If StartsWith(Result, 'git+') Then Delete(Result, 1, 4);
  If StartsWith(Result, 'git://') Then Result := 'https://' + Copy(Result, 7, Length(Result));
  If StartsWith(Result, 'git@github.com:') Then Result := 'https://github.com/' + Copy(Result, 16, Length(Result));
  If StartsWith(Result, 'ssh://git@') Then Result := 'https://' + Copy(Result, 11, Length(Result));
  If EndsWith(Result, '.git') Then Result := Copy(Result, 1, Length(Result) - 4);
  If StartsWith(Result, 'github:') Then Result := 'https://github.com/' + Copy(Result, 8, Length(Result));
  If (Result <> '') And (Pos('://', Result) = 0) And (Pos('/', Result) > 0) Then Result := 'https://github.com/' + Result;
End;

Function CmdDocs(Const Args : TStrArr; Const Which : AnsiString) : Boolean;
Var Names : TStrArr; K : LongInt; P, Doc, V : PJ; Ind, Nl, U : AnsiString; Sp : TSpec;
Begin
  Result := True;
  SetLength(Names, 0);
  If Length(Args) = 0 Then AddStr(Names, '.') Else Names := Args;
  For K := 0 To High(Names) Do
  Begin
    If Names[K] = '.' Then P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl)
    Else
    Begin
      Sp := ParseSpec(Names[K], GetCwd);
      Doc := FetchPackument(Sp.Name, True);
      If Doc = Nil Then
      Begin
        ReportRegErr(Names[K]);
        Exit;
      End;
      V := PickManifest(Doc, Sp.FetchSpec, Sp.Typ, Sp.Name);
      If V = Nil Then V := Doc;
      P := V;
      If JGet(P, 'repository') = Nil Then JSet(P, 'repository', JClone(JGet(Doc, 'repository')));
      If JGet(P, 'bugs') = Nil Then JSet(P, 'bugs', JClone(JGet(Doc, 'bugs')));
      If JGet(P, 'homepage') = Nil Then JSet(P, 'homepage', JClone(JGet(Doc, 'homepage')));
    End;
    U := '';
    If Which = 'docs' Then
    Begin
      U := JS(P, 'homepage');
      If U = '' Then
      Begin
        U := RepoUrl(P);
        If U <> '' Then U := U + '#readme';
      End;
      If U = '' Then U := 'https://www.npmjs.com/package/' + JS(P, 'name');
    End
    Else If Which = 'bugs' Then
    Begin
      If JGet(P, 'bugs') <> Nil Then
      Begin
        If JGet(P, 'bugs')^.K = JSTR Then U := JS(P, 'bugs') Else U := JS(JGet(P, 'bugs'), 'url');
      End;
      If U = '' Then
      Begin
        U := RepoUrl(P);
        If U <> '' Then U := U + '/issues';
      End;
      If U = '' Then U := 'https://www.npmjs.com/package/' + JS(P, 'name');
    End
    Else
    Begin
      U := RepoUrl(P);
      If U = '' Then
      Begin
        NpmFail('', 'no repository information found for ' + JS(P, 'name'), 1);
        Exit;
      End;
    End;
    OpenUrl(U);
  End;
End;
{ ==================================================================== }
{ Partie 16 - Textes d'aide (ceux de npm 10) et erreurs d'usage        }
{ ==================================================================== }

Const
  CMD_NAMES : Array[0..66] Of String[16] = (
    'access', 'adduser', 'audit', 'bugs', 'cache', 'ci',
    'completion', 'config', 'dedupe', 'deprecate', 'diff', 'dist-tag',
    'docs', 'doctor', 'edit', 'exec', 'explain', 'explore',
    'find-dupes', 'fund', 'get', 'help', 'help-search', 'hook',
    'init', 'install', 'install-ci-test', 'install-test', 'link', 'll',
    'login', 'logout', 'ls', 'org', 'outdated', 'owner',
    'pack', 'ping', 'pkg', 'prefix', 'profile', 'prune',
    'publish', 'query', 'rebuild', 'repo', 'restart', 'root',
    'run-script', 'sbom', 'search', 'set', 'shrinkwrap', 'star',
    'stars', 'start', 'stop', 'team', 'test', 'token',
    'uninstall', 'unpublish', 'unstar', 'update', 'version', 'view',
    'whoami');

{ texte d'aide d'une commande : description, puis usage }
Function HelpRaw(Const Cmd : AnsiString) : AnsiString;
Begin
  Result := '';
  If Cmd = 'access' Then
  Begin
    Result := Result + 'Set access level on published packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm access list packages [<user>|<scope>|<scope:team>] [<package>]' + #10;
    Result := Result + 'npm access list collaborators [<package> [<user>]]' + #10;
    Result := Result + 'npm access get status [<package>]' + #10;
    Result := Result + 'npm access set status=public|private [<package>]' + #10;
    Result := Result + 'npm access set mfa=none|publish|automation [<package>]' + #10;
    Result := Result + 'npm access grant <read-only|read-write> <scope:team> [<package>]' + #10;
    Result := Result + 'npm access revoke <scope:team> [<package>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--json] [--otp <otp>] [--registry <registry>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help access" for more info' + #10;
  End
  Else If Cmd = 'adduser' Then
  Begin
    Result := Result + 'Add a registry user account' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm adduser' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--scope <@scope>] [--auth-type <legacy|web>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: add-user' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help adduser" for more info' + #10;
  End
  Else If Cmd = 'audit' Then
  Begin
    Result := Result + 'Run a security audit' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm audit [fix|signatures]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--audit-level <info|low|moderate|high|critical|none>] [--dry-run] [-f|--force]' + #10;
    Result := Result + '[--json] [--package-lock-only] [--no-package-lock]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--foreground-scripts] [--ignore-scripts]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help audit" for more info' + #10;
  End
  Else If Cmd = 'bugs' Then
  Begin
    Result := Result + 'Report bugs for a package in a web browser' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm bugs [<pkgname> [<pkgname> ...]]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--no-browser|--browser <browser>] [--registry <registry>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: issues' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help bugs" for more info' + #10;
  End
  Else If Cmd = 'cache' Then
  Begin
    Result := Result + 'Manipulates packages cache' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm cache add <package-spec>' + #10;
    Result := Result + 'npm cache clean [<key>]' + #10;
    Result := Result + 'npm cache ls [<name>@<version>]' + #10;
    Result := Result + 'npm cache verify' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--cache <cache>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help cache" for more info' + #10;
  End
  Else If Cmd = 'ci' Then
  Begin
    Result := Result + 'Clean install a project' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm ci' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--strict-peer-deps] [--foreground-scripts] [--ignore-scripts] [--no-audit]' + #10;
    Result := Result + '[--no-bin-links] [--no-fund] [--dry-run]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: clean-install, ic, install-clean, isntall-clean' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help ci" for more info' + #10;
  End
  Else If Cmd = 'completion' Then
  Begin
    Result := Result + 'Tab Completion for npm' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm completion' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help completion" for more info' + #10;
  End
  Else If Cmd = 'config' Then
  Begin
    Result := Result + 'Manage the npm configuration files' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm config set <key>=<value> [<key>=<value> ...]' + #10;
    Result := Result + 'npm config get [<key> [<key> ...]]' + #10;
    Result := Result + 'npm config delete <key> [<key> ...]' + #10;
    Result := Result + 'npm config list [--json]' + #10;
    Result := Result + 'npm config edit' + #10;
    Result := Result + 'npm config fix' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--json] [-g|--global] [--editor <editor>] [-L|--location <global|user|project>]' + #10;
    Result := Result + '[-l|--long]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: c' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help config" for more info' + #10;
  End
  Else If Cmd = 'dedupe' Then
  Begin
    Result := Result + 'Reduce duplication in the package tree' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm dedupe' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--strict-peer-deps] [--no-package-lock]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--ignore-scripts] [--no-audit] [--no-bin-links] [--no-fund] [--dry-run]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: ddp' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help dedupe" for more info' + #10;
  End
  Else If Cmd = 'deprecate' Then
  Begin
    Result := Result + 'Deprecate a version of a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm deprecate <package-spec> <message>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--otp <otp>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help deprecate" for more info' + #10;
  End
  Else If Cmd = 'diff' Then
  Begin
    Result := Result + 'The registry diff command' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm diff [...<paths>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--diff <package-spec> [--diff <package-spec> ...]] [--diff-name-only]' + #10;
    Result := Result + '[--diff-unified <number>] [--diff-ignore-all-space] [--diff-no-prefix]' + #10;
    Result := Result + '[--diff-src-prefix <path>] [--diff-dst-prefix <path>] [--diff-text] [-g|--global]' + #10;
    Result := Result + '[--tag <tag>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help diff" for more info' + #10;
  End
  Else If Cmd = 'dist-tag' Then
  Begin
    Result := Result + 'Modify package distribution tags' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm dist-tag add <package-spec (with version)> [<tag>]' + #10;
    Result := Result + 'npm dist-tag rm <package-spec> <tag>' + #10;
    Result := Result + 'npm dist-tag ls [<package-spec>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: dist-tags' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help dist-tag" for more info' + #10;
  End
  Else If Cmd = 'docs' Then
  Begin
    Result := Result + 'Open documentation for a package in a web browser' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm docs [<pkgname> [<pkgname> ...]]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--no-browser|--browser <browser>] [--registry <registry>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: home' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help docs" for more info' + #10;
  End
  Else If Cmd = 'doctor' Then
  Begin
    Result := Result + 'Check the health of your npm environment' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm doctor [connection] [registry] [versions] [environment] [permissions] [cache]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help doctor" for more info' + #10;
  End
  Else If Cmd = 'edit' Then
  Begin
    Result := Result + 'Edit an installed package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm edit <pkg>[/<subpkg>...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--editor <editor>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help edit" for more info' + #10;
  End
  Else If Cmd = 'exec' Then
  Begin
    Result := Result + 'Run a command from a local or remote npm package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm exec -- <pkg>[@<version>] [args...]' + #10;
    Result := Result + 'npm exec --package=<pkg>[@<version>] -- <cmd> [args...]' + #10;
    Result := Result + 'npm exec -c ''<cmd> [args...]''' + #10;
    Result := Result + 'npm exec --package=foo -c ''<cmd> [args...]''' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--package <package-spec> [--package <package-spec> ...]] [-c|--call <call>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: x' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help exec" for more info' + #10;
  End
  Else If Cmd = 'explain' Then
  Begin
    Result := Result + 'Explain installed packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm explain <package-spec>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--json] [-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: why' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help explain" for more info' + #10;
  End
  Else If Cmd = 'explore' Then
  Begin
    Result := Result + 'Browse an installed package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm explore <pkg> [ -- <command>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--shell <shell>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help explore" for more info' + #10;
  End
  Else If Cmd = 'find-dupes' Then
  Begin
    Result := Result + 'Find duplication in the package tree' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm find-dupes' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--strict-peer-deps] [--no-package-lock]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--ignore-scripts] [--no-audit] [--no-bin-links] [--no-fund]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help find-dupes" for more info' + #10;
  End
  Else If Cmd = 'fund' Then
  Begin
    Result := Result + 'Retrieve funding information' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm fund [<package-spec>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--json] [--no-browser|--browser <browser>] [--unicode]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[--which <fundingSourceNumber>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help fund" for more info' + #10;
  End
  Else If Cmd = 'get' Then
  Begin
    Result := Result + 'Get a value from the npm configuration' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm get [<key> ...] (See `npm config`)' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-l|--long]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help get" for more info' + #10;
  End
  Else If Cmd = 'help' Then
  Begin
    Result := Result + 'Get help on npm' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm help <term> [<terms..>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--viewer <viewer>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: hlep' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help help" for more info' + #10;
  End
  Else If Cmd = 'help-search' Then
  Begin
    Result := Result + 'Search npm help documentation' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm help-search <text>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-l|--long]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help help-search" for more info' + #10;
  End
  Else If Cmd = 'hook' Then
  Begin
    Result := Result + 'Manage registry hooks' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm hook add <pkg> <url> <secret> [--type=<type>]' + #10;
    Result := Result + 'npm hook ls [pkg]' + #10;
    Result := Result + 'npm hook rm <id>' + #10;
    Result := Result + 'npm hook update <id> <url> <secret>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--otp <otp>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help hook" for more info' + #10;
  End
  Else If Cmd = 'init' Then
  Begin
    Result := Result + 'Create a package.json file' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm init <package-spec> (same as `npx create-<package-spec>`)' + #10;
    Result := Result + 'npm init <@scope> (same as `npx <@scope>/create`)' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--init-author-name <name>] [--init-author-url <url>] [--init-license <license>]' + #10;
    Result := Result + '[--init-module <module>] [--init-version <version>] [-y|--yes] [-f|--force]' + #10;
    Result := Result + '[--scope <@scope>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--no-workspaces-update] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: create, innit' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help init" for more info' + #10;
  End
  Else If Cmd = 'install' Then
  Begin
    Result := Result + 'Install a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm install [<package-spec> ...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-S|--save|--no-save|--save-prod|--save-dev|--save-optional|--save-peer|--save-bundle]' + #10;
    Result := Result + '[-E|--save-exact] [-g|--global]' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--strict-peer-deps] [--prefer-dedupe] [--no-package-lock] [--package-lock-only]' + #10;
    Result := Result + '[--foreground-scripts] [--ignore-scripts] [--no-audit] [--no-bin-links]' + #10;
    Result := Result + '[--no-fund] [--dry-run] [--cpu <cpu>] [--os <os>] [--libc <libc>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: add, i, in, ins, inst, insta, instal, isnt, isnta, isntal, isntall' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help install" for more info' + #10;
  End
  Else If Cmd = 'install-ci-test' Then
  Begin
    Result := Result + 'Install a project with a clean slate and run tests' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm install-ci-test' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--strict-peer-deps] [--foreground-scripts] [--ignore-scripts] [--no-audit]' + #10;
    Result := Result + '[--no-bin-links] [--no-fund] [--dry-run]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: cit, clean-install-test, sit' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help install-ci-test" for more info' + #10;
  End
  Else If Cmd = 'install-test' Then
  Begin
    Result := Result + 'Install package(s) and run tests' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm install-test [<package-spec> ...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-S|--save|--no-save|--save-prod|--save-dev|--save-optional|--save-peer|--save-bundle]' + #10;
    Result := Result + '[-E|--save-exact] [-g|--global]' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--strict-peer-deps] [--prefer-dedupe] [--no-package-lock] [--package-lock-only]' + #10;
    Result := Result + '[--foreground-scripts] [--ignore-scripts] [--no-audit] [--no-bin-links]' + #10;
    Result := Result + '[--no-fund] [--dry-run] [--cpu <cpu>] [--os <os>] [--libc <libc>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: it' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help install-test" for more info' + #10;
  End
  Else If Cmd = 'link' Then
  Begin
    Result := Result + 'Symlink a package folder' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm link [<package-spec>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-S|--save|--no-save|--save-prod|--save-dev|--save-optional|--save-peer|--save-bundle]' + #10;
    Result := Result + '[-E|--save-exact] [-g|--global]' + #10;
    Result := Result + '[--install-strategy <hoisted|nested|shallow|linked>] [--legacy-bundling]' + #10;
    Result := Result + '[--global-style] [--strict-peer-deps] [--no-package-lock]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--ignore-scripts] [--no-audit] [--no-bin-links] [--no-fund] [--dry-run]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: ln' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help link" for more info' + #10;
  End
  Else If Cmd = 'll' Then
  Begin
    Result := Result + 'List installed packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm ll [[<@scope>/]<pkg> ...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-a|--all] [--json] [-l|--long] [-p|--parseable] [-g|--global] [--depth <depth>]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--link] [--package-lock-only] [--unicode]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: la' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help ll" for more info' + #10;
  End
  Else If Cmd = 'login' Then
  Begin
    Result := Result + 'Login to a registry user account' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm login' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--scope <@scope>] [--auth-type <legacy|web>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help login" for more info' + #10;
  End
  Else If Cmd = 'logout' Then
  Begin
    Result := Result + 'Log out of the registry' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm logout' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--scope <@scope>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help logout" for more info' + #10;
  End
  Else If Cmd = 'ls' Then
  Begin
    Result := Result + 'List installed packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm ls <package-spec>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-a|--all] [--json] [-l|--long] [-p|--parseable] [-g|--global] [--depth <depth>]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--link] [--package-lock-only] [--unicode]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: list' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help ls" for more info' + #10;
  End
  Else If Cmd = 'org' Then
  Begin
    Result := Result + 'Manage orgs' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm org set orgname username [developer | admin | owner]' + #10;
    Result := Result + 'npm org rm orgname username' + #10;
    Result := Result + 'npm org ls orgname [<username>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--otp <otp>] [--json] [-p|--parseable]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: ogr' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help org" for more info' + #10;
  End
  Else If Cmd = 'outdated' Then
  Begin
    Result := Result + 'Check for outdated packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm outdated [<package-spec> ...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-a|--all] [--json] [-l|--long] [-p|--parseable] [-g|--global]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help outdated" for more info' + #10;
  End
  Else If Cmd = 'owner' Then
  Begin
    Result := Result + 'Manage package owners' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm owner add <user> <package-spec>' + #10;
    Result := Result + 'npm owner rm <user> <package-spec>' + #10;
    Result := Result + 'npm owner ls <package-spec>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--otp <otp>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: author' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help owner" for more info' + #10;
  End
  Else If Cmd = 'pack' Then
  Begin
    Result := Result + 'Create a tarball from a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm pack <package-spec>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--dry-run] [--json] [--pack-destination <pack-destination>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help pack" for more info' + #10;
  End
  Else If Cmd = 'ping' Then
  Begin
    Result := Result + 'Ping npm registry' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm ping' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help ping" for more info' + #10;
  End
  Else If Cmd = 'pkg' Then
  Begin
    Result := Result + 'Manages your package.json' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm pkg set <key>=<value> [<key>=<value> ...]' + #10;
    Result := Result + 'npm pkg get [<key> [<key> ...]]' + #10;
    Result := Result + 'npm pkg delete <key> [<key> ...]' + #10;
    Result := Result + 'npm pkg set [<array>[<index>].<key>=<value> ...]' + #10;
    Result := Result + 'npm pkg set [<array>[].<key>=<value> ...]' + #10;
    Result := Result + 'npm pkg fix' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-f|--force] [--json]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help pkg" for more info' + #10;
  End
  Else If Cmd = 'prefix' Then
  Begin
    Result := Result + 'Display prefix' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm prefix [-g]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-g|--global]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help prefix" for more info' + #10;
  End
  Else If Cmd = 'profile' Then
  Begin
    Result := Result + 'Change settings on your registry profile' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm profile enable-2fa [auth-only|auth-and-writes]' + #10;
    Result := Result + 'npm profile disable-2fa' + #10;
    Result := Result + 'npm profile get [<key>]' + #10;
    Result := Result + 'npm profile set <key> <value>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--json] [-p|--parseable] [--otp <otp>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help profile" for more info' + #10;
  End
  Else If Cmd = 'prune' Then
  Begin
    Result := Result + 'Remove extraneous packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm prune [[<@scope>/]<pkg>...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--dry-run] [--json] [--foreground-scripts] [--ignore-scripts]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help prune" for more info' + #10;
  End
  Else If Cmd = 'publish' Then
  Begin
    Result := Result + 'Publish a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm publish <package-spec>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--tag <tag>] [--access <restricted|public>] [--dry-run] [--otp <otp>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '[--provenance|--provenance-file <file>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help publish" for more info' + #10;
  End
  Else If Cmd = 'query' Then
  Begin
    Result := Result + 'Retrieve a filtered list of packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm query <selector>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-g|--global]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--package-lock-only]' + #10;
    Result := Result + '[--expect-results|--expect-result-count <count>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help query" for more info' + #10;
  End
  Else If Cmd = 'rebuild' Then
  Begin
    Result := Result + 'Rebuild a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm rebuild [<package-spec>] ...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-g|--global] [--no-bin-links] [--foreground-scripts] [--ignore-scripts]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: rb' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help rebuild" for more info' + #10;
  End
  Else If Cmd = 'repo' Then
  Begin
    Result := Result + 'Open package repository page in the browser' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm repo [<pkgname> [<pkgname> ...]]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--no-browser|--browser <browser>] [--registry <registry>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help repo" for more info' + #10;
  End
  Else If Cmd = 'restart' Then
  Begin
    Result := Result + 'Restart a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm restart [-- <args>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--ignore-scripts] [--script-shell <script-shell>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help restart" for more info' + #10;
  End
  Else If Cmd = 'root' Then
  Begin
    Result := Result + 'Display npm root' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm root' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-g|--global]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help root" for more info' + #10;
  End
  Else If Cmd = 'run-script' Then
  Begin
    Result := Result + 'Run arbitrary package scripts' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm run-script <command> [-- <args>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--if-present] [--ignore-scripts]' + #10;
    Result := Result + '[--foreground-scripts] [--script-shell <script-shell>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: run, rum, urn' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help run-script" for more info' + #10;
  End
  Else If Cmd = 'sbom' Then
  Begin
    Result := Result + 'Generate a Software Bill of Materials (SBOM)' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm sbom' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--package-lock-only] [--sbom-format <cyclonedx|spdx>]' + #10;
    Result := Result + '[--sbom-type <library|application|framework>]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help sbom" for more info' + #10;
  End
  Else If Cmd = 'search' Then
  Begin
    Result := Result + 'Search for packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm search <search term> [<search term> ...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--json] [--color|--no-color|--color always] [-p|--parseable] [--no-description]' + #10;
    Result := Result + '[--searchlimit <number>] [--searchopts <searchopts>]' + #10;
    Result := Result + '[--searchexclude <searchexclude>] [--registry <registry>] [--prefer-online]' + #10;
    Result := Result + '[--prefer-offline] [--offline]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: find, s, se' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help search" for more info' + #10;
  End
  Else If Cmd = 'set' Then
  Begin
    Result := Result + 'Set a value in the npm configuration' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm set <key>=<value> [<key>=<value> ...] (See `npm config`)' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-g|--global] [-L|--location <global|user|project>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help set" for more info' + #10;
  End
  Else If Cmd = 'shrinkwrap' Then
  Begin
    Result := Result + 'Lock down dependency versions for publication' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm shrinkwrap' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help shrinkwrap" for more info' + #10;
  End
  Else If Cmd = 'star' Then
  Begin
    Result := Result + 'Mark your favorite packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm star [<package-spec>...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--unicode] [--otp <otp>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help star" for more info' + #10;
  End
  Else If Cmd = 'stars' Then
  Begin
    Result := Result + 'View packages marked as favorites' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm stars [<user>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help stars" for more info' + #10;
  End
  Else If Cmd = 'start' Then
  Begin
    Result := Result + 'Start a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm start [-- <args>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--ignore-scripts] [--script-shell <script-shell>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help start" for more info' + #10;
  End
  Else If Cmd = 'stop' Then
  Begin
    Result := Result + 'Stop a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm stop [-- <args>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--ignore-scripts] [--script-shell <script-shell>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help stop" for more info' + #10;
  End
  Else If Cmd = 'team' Then
  Begin
    Result := Result + 'Manage organization teams and team memberships' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm team create <scope:team> [--otp <otpcode>]' + #10;
    Result := Result + 'npm team destroy <scope:team> [--otp <otpcode>]' + #10;
    Result := Result + 'npm team add <scope:team> <user> [--otp <otpcode>]' + #10;
    Result := Result + 'npm team rm <scope:team> <user> [--otp <otpcode>]' + #10;
    Result := Result + 'npm team ls <scope>|<scope:team>' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--otp <otp>] [-p|--parseable] [--json]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help team" for more info' + #10;
  End
  Else If Cmd = 'test' Then
  Begin
    Result := Result + 'Test a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm test [-- <args>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--ignore-scripts] [--script-shell <script-shell>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: tst, t' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help test" for more info' + #10;
  End
  Else If Cmd = 'token' Then
  Begin
    Result := Result + 'Manage your authentication tokens' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm token list' + #10;
    Result := Result + 'npm token revoke <id|token>' + #10;
    Result := Result + 'npm token create [--read-only] [--cidr=list]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--read-only] [--cidr <cidr> [--cidr <cidr> ...]] [--registry <registry>]' + #10;
    Result := Result + '[--otp <otp>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help token" for more info' + #10;
  End
  Else If Cmd = 'uninstall' Then
  Begin
    Result := Result + 'Remove a package' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm uninstall [<@scope>/]<pkg>...' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-S|--save|--no-save|--save-prod|--save-dev|--save-optional|--save-peer|--save-bundle]' + #10;
    Result := Result + '[-g|--global]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: unlink, remove, rm, r, un' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help uninstall" for more info' + #10;
  End
  Else If Cmd = 'unpublish' Then
  Begin
    Result := Result + 'Remove a package from the registry' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm unpublish [<package-spec>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--dry-run] [-f|--force]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help unpublish" for more info' + #10;
  End
  Else If Cmd = 'unstar' Then
  Begin
    Result := Result + 'Remove an item from your favorite packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm unstar [<package-spec>...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>] [--unicode] [--otp <otp>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help unstar" for more info' + #10;
  End
  Else If Cmd = 'update' Then
  Begin
    Result := Result + 'Update packages' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm update [<pkg>...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[-S|--save|--no-save|--save-prod|--save-dev|--save-optional|--save-peer|--save-bundle]' + #10;
    Result := Result + '[-g|--global] [--install-strategy <hoisted|nested|shallow|linked>]' + #10;
    Result := Result + '[--legacy-bundling] [--global-style]' + #10;
    Result := Result + '[--omit <dev|optional|peer> [--omit <dev|optional|peer> ...]]' + #10;
    Result := Result + '[--include <prod|dev|optional|peer> [--include <prod|dev|optional|peer> ...]]' + #10;
    Result := Result + '[--strict-peer-deps] [--no-package-lock] [--foreground-scripts]' + #10;
    Result := Result + '[--ignore-scripts] [--no-audit] [--no-bin-links] [--no-fund] [--dry-run]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root] [--install-links]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: up, upgrade, udpate' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help update" for more info' + #10;
  End
  Else If Cmd = 'version' Then
  Begin
    Result := Result + 'Bump a package version' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm version [<newversion> | major | minor | patch | premajor | preminor | prepatch | prerelease | from-git]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--allow-same-version] [--no-commit-hooks] [--no-git-tag-version] [--json]' + #10;
    Result := Result + '[--preid prerelease-id] [--sign-git-tag]' + #10;
    Result := Result + '[-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--no-workspaces-update] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'alias: verison' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help version" for more info' + #10;
  End
  Else If Cmd = 'view' Then
  Begin
    Result := Result + 'View registry info' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm view [<package-spec>] [<field>[.subfield]...]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--json] [-w|--workspace <workspace-name> [-w|--workspace <workspace-name> ...]]' + #10;
    Result := Result + '[-ws|--workspaces] [--include-workspace-root]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'aliases: info, show, v' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help view" for more info' + #10;
  End
  Else If Cmd = 'whoami' Then
  Begin
    Result := Result + 'Display npm username' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Usage:' + #10;
    Result := Result + 'npm whoami' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Options:' + #10;
    Result := Result + '[--registry <registry>]' + #10;
    Result := Result + '' + #10;
    Result := Result + 'Run "npm help whoami" for more info' + #10;
  End;
  If Result <> '' Then SetLength(Result, Length(Result) - 1);
End;

{ ==================================================================== }
{ Partie 16b - Aide generale, message de compatibilite, petites         }
{   commandes (prefix, root, doctor, query, sbom, diff, explore...)      }
{ ==================================================================== }

{ texte CP850 -> UTF-8 sous Linux (les messages francais sont en CP850 }
{ dans le source, comme partout dans OS2-Zero)                          }
Function Fr(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  If IS_OS2 Then
  Begin
    Result := S;
    Exit;
  End;
  Result := '';
  For K := 1 To Length(S) Do
    Case Ord(S[K]) Of
      130 : Result := Result + #195#169;   { e aigu }
      138 : Result := Result + #195#168;   { e grave }
      136 : Result := Result + #195#170;   { e circonflexe }
      133 : Result := Result + #195#160;   { a grave }
      135 : Result := Result + #195#167;   { c cedille }
      147 : Result := Result + #195#180;   { o circonflexe }
      139 : Result := Result + #195#175;   { i trema }
      Else Result := Result + S[K];
    End;
End;

{ sortie brute (sans conversion UTF-8 -> CP850) d'un texte deja en CP850 }
Procedure FrOutLn(Const S : AnsiString);
Begin
  OutRaw(1, Fr(S) + #10);
End;

Procedure CompatMessage;
Begin
  FrOutLn('Zero Node.js ' + ZERO_VERSION + ' pour OS2-Zero - compatible Node.js ' + NODE_VERSION + ' (npm ' + NPM_VERSION + ')');
  FrOutLn('Ce npm est compatible avec celui de Node.js : vos projets,');
  FrOutLn('package.json, package-lock.json et commandes habituelles');
  FrOutLn('fonctionnent sans changement. Il peut comporter quelques ajouts ou');
  FrOutLn('diff'#130'rences par rapport '#133' l''original (marqu'#130's "(Zero Node.js)"');
  FrOutLn('dans l''aide).');
End;

Function NpmDir : AnsiString;
Begin
  Result := DirName(ExePath);
  If Result = '' Then Result := GetCwd;
End;

Function UserConfigPath : AnsiString;
Begin
  Result := CfgGet('userconfig');
  If StartsWith(Result, '~/') Then Result := PathJoin(HomeDir, Copy(Result, 3, Length(Result)));
End;

Function CmdUsage(Const Cmd : AnsiString) : AnsiString;
Begin
  Result := HelpRaw(Cmd);
  If Result = '' Then Result := 'npm ' + Cmd;
End;

Procedure UsageError(Const Cmd, Msg : AnsiString);
Begin
  LogError('code EUSAGE');
  LogError('');
  If Msg <> '' Then
  Begin
    LogErrorP('', Msg);
    LogError('');
  End;
  LogErrorP('', CmdUsage(Cmd));
  LogFinalLine;
  ExitCodeV := 1;
End;

Procedure TopUsage(Long : Boolean);
Var K : LongInt; Lines : TStrArr; J : LongInt; H : AnsiString;
Begin
  StdOut('npm <command>');
  StdOut('');
  StdOut('Usage:');
  StdOut('');
  StdOut('npm install        install all the dependencies in your project');
  StdOut('npm install <foo>  add the <foo> dependency to your project');
  StdOut('npm test           run this project''s tests');
  StdOut('npm run <foo>      run the script named <foo>');
  StdOut('npm <command> -h   quick help on <command>');
  StdOut('npm -l             display usage info for all commands');
  StdOut('npm help <term>    search for help on <term>');
  StdOut('npm help npm       more involved overview');
  StdOut('npm --zero-version show the Zero Node.js version (Zero Node.js)');
  StdOut('npm /?             same as npm -h; npm <command> /? (Zero Node.js)');
  StdOut('npm /BENCH[:dir]   benchmark, times and fingerprints (Zero Node.js)');
  StdOut('');
  StdOut('All commands:');
  StdOut('');
  If Long Then
  Begin
    For K := 0 To High(CMD_NAMES) Do
    Begin
      H := HelpRaw(CMD_NAMES[K]);
      Lines := SplitStr(H, #10);
      StdOut('    ' + PadR(CMD_NAMES[K], 16) + Lines[0]);
      For J := 1 To High(Lines) Do StdOut(RepStr(' ', 20) + Lines[J]);
      StdOut('');
    End;
  End
  Else
  Begin
    StdOut('    access, adduser, audit, bugs, cache, ci, completion,');
    StdOut('    config, dedupe, deprecate, diff, dist-tag, docs, doctor,');
    StdOut('    edit, exec, explain, explore, find-dupes, fund, get, help,');
    StdOut('    help-search, hook, init, install, install-ci-test,');
    StdOut('    install-test, link, ll, login, logout, ls, org, outdated,');
    StdOut('    owner, pack, ping, pkg, prefix, profile, prune, publish,');
    StdOut('    query, rebuild, repo, restart, root, run-script, sbom,');
    StdOut('    search, set, shrinkwrap, star, stars, start, stop, team,');
    StdOut('    test, token, uninstall, unpublish, unstar, update, version,');
    StdOut('    view, whoami');
    StdOut('');
  End;
  StdOut('Specify configs in the ini-formatted file:');
  StdOut('    ' + UserConfigPath);
  StdOut('or on the command line via: npm <command> --key=value');
  StdOut('');
  StdOut('More configuration info: npm help config');
  StdOut('Configuration fields: npm help 7 config');
  StdOut('');
  StdOut('Zero Node.js additions: /?, /BENCH, --zero-version, --zero-utf8, script-shell=bash|cmd');
  StdOut('');
  StdOut('npm@' + NPM_VERSION + ' ' + NpmDir);
End;

{ ---- alias et abreviations des commandes (cmd-list.js de npm 10) ---- }

Const
  ALIAS_N = 63;
  ALIAS_FROM : Array[0..ALIAS_N - 1] Of String[20] = (
    'author', 'home', 'issues', 'info', 'show', 'find', 'add', 'unlink', 'remove', 'rm', 'r',
    'un', 'rb', 'list', 'ln', 'create', 'i', 'it', 'cit', 'up', 'c', 's', 'se', 'tst', 't',
    'ddp', 'v', 'run', 'clean-install', 'clean-install-test', 'x', 'why', 'la', 'verison', 'ic',
    'innit', 'in', 'ins', 'inst', 'insta', 'instal', 'isnt', 'isnta', 'isntal', 'isntall',
    'install-clean', 'isntall-clean', 'hlep', 'dist-tags', 'upgrade', 'udpate', 'rum', 'sit',
    'urn', 'ogr', 'add-user', 'login-user', 'whomai', 'adduser-user', 'udpate-all', 'ls-all',
    'run-scripts', 'runscript');
  ALIAS_TO : Array[0..ALIAS_N - 1] Of String[20] = (
    'owner', 'docs', 'bugs', 'view', 'view', 'search', 'install', 'uninstall', 'uninstall',
    'uninstall', 'uninstall', 'uninstall', 'rebuild', 'ls', 'link', 'init', 'install',
    'install-test', 'install-ci-test', 'update', 'config', 'search', 'search', 'test', 'test',
    'dedupe', 'view', 'run-script', 'ci', 'install-ci-test', 'exec', 'explain', 'll', 'version',
    'ci', 'init', 'install', 'install', 'install', 'install', 'install', 'install', 'install',
    'install', 'install', 'ci', 'ci', 'help', 'dist-tag', 'update', 'update', 'run-script',
    'install-ci-test', 'run-script', 'org', 'adduser', '', '', '', '', '', '', '');

Function IsCommand(Const C : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To High(CMD_NAMES) Do
    If CMD_NAMES[K] = C Then
    Begin
      Result := True;
      Exit;
    End;
End;

Function AliasOf(Const C : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To ALIAS_N - 1 Do
    If (ALIAS_FROM[K] = C) And (ALIAS_TO[K] <> '') Then
    Begin
      Result := ALIAS_TO[K];
      Exit;
    End;
End;

{ deref de npm : exact, alias, puis abreviation non ambigue }
Function DerefCmd(C : AnsiString) : AnsiString;
Var K, N : LongInt; Hit, U : AnsiString;
Begin
  Result := '';
  If C = '' Then Exit;
  U := '';
  For K := 1 To Length(C) Do
    If C[K] In ['A'..'Z'] Then U := U + '-' + Chr(Ord(C[K]) + 32) Else U := U + C[K];
  C := U;
  If IsCommand(C) Then
  Begin
    Result := C;
    Exit;
  End;
  If AliasOf(C) <> '' Then
  Begin
    Result := AliasOf(C);
    Exit;
  End;
  { abreviation : prefixe d'un seul nom (commande ou alias), ou nom exact }
  N := 0;
  Hit := '';
  For K := 0 To High(CMD_NAMES) Do
    If StartsWith(CMD_NAMES[K], C) Then
    Begin
      Inc(N);
      Hit := CMD_NAMES[K];
    End;
  For K := 0 To ALIAS_N - 1 Do
    If (ALIAS_TO[K] <> '') And StartsWith(ALIAS_FROM[K], C) Then
    Begin
      Inc(N);
      Hit := ALIAS_FROM[K];
    End;
  If N = 1 Then
  Begin
    While AliasOf(Hit) <> '' Do Hit := AliasOf(Hit);
    Result := Hit;
  End;
End;

{ ---- help / help-search ---- }

Function CmdHelpSearch(Const Args : TStrArr) : Boolean;
Var K, J, N : LongInt; Lines : TStrArr; Term : AnsiString; Hits : TStrArr; Bar : AnsiString;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    UsageError('help-search', '');
    Exit;
  End;
  Term := LowerS(JoinStr(Args, ' '));
  SetLength(Hits, 0);
  For K := 0 To High(CMD_NAMES) Do
  Begin
    Lines := SplitStr(HelpRaw(CMD_NAMES[K]), #10);
    N := 0;
    For J := 0 To High(Lines) Do
      If Pos(Term, LowerS(Lines[J])) > 0 Then Inc(N);
    If Pos(Term, CMD_NAMES[K]) > 0 Then Inc(N);
    If N > 0 Then AddStr(Hits, PadR('npm help ' + CMD_NAMES[K], 80 - Length(Term + ':' + IStr(N))) + Term + ':' + IStr(N));
  End;
  If Length(Hits) = 0 Then
  Begin
    StdOut('No matches in help for: ' + JoinStr(Args, ' '));
    StdOut('');
    Exit;
  End;
  If IS_OS2 Then Bar := RepStr('-', 79) Else Bar := RepStr(#226#128#148, 80);
  StdOut('Top hits for "' + JoinStr(Args, ' ') + '"');
  StdOut(Bar);
  For K := 0 To High(Hits) Do StdOut(Hits[K]);
  StdOut(Bar);
  StdOut('(run with -l or --long to see more context)');
End;

Function CmdHelp(Const Args : TStrArr) : Boolean;
Var C : AnsiString;
Begin
  Result := True;
  If (Length(Args) = 0) Or ((Length(Args) = 1) And (Args[0] = 'npm')) Then
  Begin
    CompatMessage;
    StdOut('');
    TopUsage(CfgBool('long'));
    Exit;
  End;
  C := Args[High(Args)];
  If DerefCmd(C) <> '' Then
  Begin
    StdOut(CmdUsage(DerefCmd(C)));
    Exit;
  End;
  CmdHelpSearch(Args);
End;

{ ---- prefix / root ---- }

Function CmdPrefix : Boolean;
Begin
  Result := True;
  If CfgBool('global') Then StdOut(GlobalPrefix) Else StdOut(LocalPrefix);
End;

Function CmdRoot : Boolean;
Begin
  Result := True;
  If CfgBool('global') Then StdOut(GlobalModulesDir) Else StdOut(PathJoin(LocalPrefix, 'node_modules'));
End;

{ ---- doctor ---- }

Var
  DocFail : Boolean;

{ une verification de npm doctor : titre, puis "Ok" (et le resultat) ou
  "Not ok" et la recommandation, puis une ligne vide }
Procedure DocCheck(Const Title : AnsiString; Ok : Boolean; Const Res : AnsiString);
Begin
  StdOut(Title);
  If Ok Then
  Begin
    If Res <> '' Then StdOut('Ok' + #10 + Res + #10) Else StdOut('Ok' + #10);
  End
  Else
  Begin
    StdOut('Not ok' + #10 + Res + #10);
    DocFail := True;
  End;
End;

{ le dossier existe et se lit (et s'ecrit si W) ; Missing : absence permise }
Function DocPerm(Const D : AnsiString; W, Missing : Boolean) : Boolean;
Var T : AnsiString;
Begin
  If Not PathExists(D) Then
  Begin
    Result := Missing;
    Exit;
  End;
  Result := True;
  If W And DirExists(D) Then
  Begin
    T := PathJoin(D, '_zdoctor.tmp');
    Result := FileWrite(T, 'ok');
    RemoveFile(T);
  End;
End;

Function CmdDoctor(Const Args : TStrArr) : Boolean;
Const
  DOC_GROUPS : Array[0..11] Of AnsiString = ('connection ping registry', 'versions', 'versions', 'registry',
    'environment', 'environment', 'permissions cache', 'permissions', 'permissions', 'permissions', 'permissions',
    'cache');
Var R : THttpResp; H : TStrArr; Url, V, Sep : AnsiString; K, I, N : LongInt;
    Doc : PJ; Want : Array[0..11] Of Boolean;
Begin
  Result := True;
  DocFail := False;
  LogInfo('doctor Running checkup');
  For K := 0 To 11 Do
  Begin
    Want[K] := Length(Args) = 0;
    For I := 0 To High(Args) Do
      If Pos(' ' + Args[I] + ' ', ' ' + DOC_GROUPS[K] + ' ') > 0 Then Want[K] := True;
  End;
  If Want[0] Then
  Begin
    Url := CfgGet('registry');
    If Not EndsWith(Url, '/') Then Url := Url + '/';
    Url := Url + '-/ping?write=true';
    H := RegHeaders(Url, 'application/json');
    R := HttpDo('GET', Url, H, '');
    If R.ErrCode <> '' Then DocCheck('Connecting to the registry', False, 'request to ' + Url + ' failed, reason: ' + R.ErrCode)
    Else If R.Status <> 200 Then DocCheck('Connecting to the registry', False, IStr(R.Status) + ' - GET ' + Url)
    Else DocCheck('Connecting to the registry', True, '');
  End;
  If Want[1] Then
  Begin
    Doc := FetchPackument('npm', False);
    V := JS(JGet(Doc, 'dist-tags'), 'latest');
    { Zero Node.js : npm fait partie du systeme ; une version plus recente du
      npm de Node.js n'est pas une erreur }
    If V = '' Then DocCheck('Checking npm version', False, 'Unable to get npm@latest from the registry')
    Else DocCheck('Checking npm version', True, 'current: v' + NPM_VERSION + ', latest: v' + V + ' (Zero Node.js ' + ZERO_VERSION + ')');
  End;
  If Want[2] Then DocCheck('Checking node version', True, 'current: ' + NODE_VERSION + ', recommended: ' + NODE_VERSION + ' (Zero Node.js)');
  If Want[3] Then
  Begin
    If CfgGet('registry') <> 'https://registry.npmjs.org/' Then
      DocCheck('Checking configured npm registry', False, 'Try `npm config set registry=https://registry.npmjs.org/`')
    Else DocCheck('Checking configured npm registry', True, 'using default registry (https://registry.npmjs.org/)');
  End;
  If Want[4] Then
  Begin
    V := WhichProg('git');
    If V <> '' Then DocCheck('Checking for git executable in PATH', True, V)
    Else If IS_OS2 Then DocCheck('Checking for git executable in PATH', True, 'not found (Zero Node.js: git dependencies are not available)')
    Else DocCheck('Checking for git executable in PATH', False, 'Error: Install git and ensure it''s in your PATH.');
  End;
  If Want[5] Then
  Begin
    If IS_OS2 Then Sep := ';' Else Sep := ':';
    V := GetEnvVar('PATH');
    If Pos(GlobalBinDir, V) = 0 Then
      DocCheck('Checking for global bin folder in PATH', False, 'Error: Add ' + GlobalBinDir + ' to your $PATH')
    Else DocCheck('Checking for global bin folder in PATH', True, GlobalBinDir);
  End;
  If Want[6] Then
    If DocPerm(CacheDir, True, False) Then DocCheck('Checking permissions on cached files (this may take awhile)', True, '')
    Else DocCheck('Checking permissions on cached files (this may take awhile)', False,
      'Check the permissions of files in ' + CacheDir + ' (should be owned by current user)');
  If Want[7] Then
    If DocPerm(PathJoin(LocalPrefix, 'node_modules'), True, True) Then
      DocCheck('Checking permissions on local node_modules (this may take awhile)', True, '')
    Else DocCheck('Checking permissions on local node_modules (this may take awhile)', False,
      'Check the permissions of files in ' + PathJoin(LocalPrefix, 'node_modules') + ' (should be owned by current user)');
  If Want[8] Then
    If DocPerm(GlobalModulesDir, False, False) Then
      DocCheck('Checking permissions on global node_modules (this may take awhile)', True, '')
    Else DocCheck('Checking permissions on global node_modules (this may take awhile)', False,
      'Check the permissions of files in ' + GlobalModulesDir);
  If Want[9] Then
    If DocPerm(PathJoin(PathJoin(LocalPrefix, 'node_modules'), '.bin'), True, True) Then
      DocCheck('Checking permissions on local bin folder', True, '')
    Else DocCheck('Checking permissions on local bin folder', False,
      'Check the permissions of files in ' + PathJoin(PathJoin(LocalPrefix, 'node_modules'), '.bin'));
  If Want[10] Then
    If DocPerm(GlobalBinDir, False, False) Then DocCheck('Checking permissions on global bin folder', True, '')
    Else DocCheck('Checking permissions on global bin folder', False, 'Check the permissions of files in ' + GlobalBinDir);
  If Want[11] Then
  Begin
    N := 0;
    DirSize(ZCacheDir, N);
    DocCheck('Verifying cache contents (this may take awhile)', True, 'verified ' + IStr(N) + ' tarballs');
  End;
  If DocFail Then
  Begin
    LogError('Some problems found. See above for recommendations.');
    LogFinalLine;
    ExitCodeV := 1;
  End;
End;

{ ---- completion ---- }

Function CmdCompletion(Const Args : TStrArr) : Boolean;
Var K : LongInt; L : AnsiString;
Begin
  Result := True;
  If IS_OS2 And (Length(Args) = 0) Then
  Begin
    StdOut('###-begin-npm-completion-###');
    StdOut('# Zero Node.js : la completion se fait avec BASH.EXE (source <(npm completion)).');
    StdOut('###-end-npm-completion-###');
  End;
  If Length(Args) > 0 Then
  Begin
    { mots possibles pour le dernier argument }
    For K := 0 To High(CMD_NAMES) Do
      If StartsWith(CMD_NAMES[K], Args[High(Args)]) Then StdOut(CMD_NAMES[K]);
    Exit;
  End;
  If IS_OS2 Then Exit;
  StdOut('###-begin-npm-completion-###');
  StdOut('#');
  StdOut('# npm command completion script');
  StdOut('#');
  StdOut('# Installation: npm completion >> ~/.bashrc  (or ~/.zshrc)');
  StdOut('# Or, maybe: npm completion > /usr/local/etc/bash_completion.d/npm');
  StdOut('#');
  StdOut('');
  StdOut('if type complete &>/dev/null; then');
  StdOut('  _npm_completion () {');
  StdOut('    local words cword');
  StdOut('    if type _get_comp_words_by_ref &>/dev/null; then');
  StdOut('      _get_comp_words_by_ref -n = -n @ -n : -w words -i cword');
  StdOut('    else');
  StdOut('      cword="$COMP_CWORD"');
  StdOut('      words=("${COMP_WORDS[@]}")');
  StdOut('    fi');
  StdOut('');
  StdOut('    local si="$IFS"');
  StdOut('    if ! IFS=$''\n'' COMPREPLY=($(COMP_CWORD="$cword" \');
  StdOut('                           COMP_LINE="$COMP_LINE" \');
  StdOut('                           COMP_POINT="$COMP_POINT" \');
  StdOut('                           npm completion -- "${words[@]}" \');
  StdOut('                           2>/dev/null)); then');
  StdOut('      local ret=$?');
  StdOut('      IFS="$si"');
  StdOut('      return $ret');
  StdOut('    fi');
  StdOut('    IFS="$si"');
  StdOut('    if type __ltrim_colon_completions &>/dev/null; then');
  StdOut('      __ltrim_colon_completions "${words[cword]}"');
  StdOut('    fi');
  StdOut('  }');
  StdOut('  complete -o default -F _npm_completion npm');
  StdOut('fi');
  StdOut('###-end-npm-completion-###');
  L := '';
  If L = '' Then ;
End;

{ ---- edit / explore ---- }

Function CmdEdit(Const Args : TStrArr) : Boolean;
Var Dir, Ed : AnsiString;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    UsageError('edit', '');
    Exit;
  End;
  Dir := PathJoin(PathJoin(LocalPrefix, 'node_modules'), ToNative(Args[0]));
  If Not DirExists(Dir) Then
  Begin
    NpmFail('ENOENT', 'ENOENT: no such file or directory, lstat ''' + Dir + '''', 1);
    Exit;
  End;
  Ed := CfgGet('editor');
  If Ed = '' Then If IS_OS2 Then Ed := 'E.EXE' Else Ed := 'vi';
  ExitCodeV := RunShell(CfgGet('shell'), Ed + ' ' + QuoteArg(Dir), Dir);
  If ExitCodeV = 0 Then CmdRebuild(Args);
End;

Function CmdExplore(Const Args : TStrArr) : Boolean;
Var Dir, Sh, C : AnsiString; K : LongInt;
Begin
  Result := True;
  If Length(Args) = 0 Then
  Begin
    UsageError('explore', '');
    Exit;
  End;
  Dir := PathJoin(PathJoin(LocalPrefix, 'node_modules'), ToNative(Args[0]));
  If Not DirExists(Dir) Then
  Begin
    NpmFail('', 'It doesn''t look like ' + Args[0] + ' is installed.', 1);
    Exit;
  End;
  Sh := CfgGet('shell');
  C := '';
  For K := 1 To High(Args) Do
  Begin
    If C <> '' Then C := C + ' ';
    C := C + Args[K];
  End;
  If C = '' Then
  Begin
    StdOut('');
    StdOut('Exploring ' + Dir);
    StdOut('Type ''exit'' or ^D when finished');
    StdOut('');
    ExitCodeV := RunProg(Sh, Nil, Dir, '');
  End
  Else ExitCodeV := RunShell(Sh, C, Dir);
End;

{ ---- query (sous-ensemble des selecteurs) ---- }

{ read-package-json-fast : normalisation du package.json d'un noeud de
  l'arbre reel (_ retires, _id, bundleDependencies, optionnels repetes,
  scripts, funding, bin) }
Function NormRpj(P0 : PJ; IsRoot : Boolean) : PJ;
Var P, D, O, B, Nb : PJ; K : LongInt; Nm, Base : AnsiString;
Begin
  Result := JObjV;
  If P0 = Nil Then Exit;
  P := JClone(P0);
  For K := 0 To P^.N - 1 Do
    If (P^.Keys[K] <> '') And (P^.Keys[K][1] <> '_') Then JSet(Result, P^.Keys[K], P^.Vals[K]);
  P := Result;
  If (JS(P, 'name') <> '') And (JS(P, 'version') <> '') Then JSetS(P, '_id', JS(P, 'name') + '@' + JS(P, 'version'));
  B := JGet(P, 'bundleDependencies');
  If B = Nil Then B := JGet(P, 'bundledDependencies');
  If (B = Nil) Or (B^.K = JNULL) Then JDel(P, 'bundleDependencies')
  Else If B^.K = JFALSE Then JSet(P, 'bundleDependencies', JArrV)
  Else If B^.K = JTRUE Then
  Begin
    Nb := JArrV;
    D := JGet(P, 'dependencies');
    If JIsObj(D) Then For K := 0 To D^.N - 1 Do JAdd(Nb, JStrV(D^.Keys[K]));
    JSet(P, 'bundleDependencies', Nb);
  End
  Else If JIsObj(B) Then
  Begin
    Nb := JArrV;
    For K := 0 To B^.N - 1 Do JAdd(Nb, JStrV(B^.Keys[K]));
    JSet(P, 'bundleDependencies', Nb);
  End
  Else If B^.K = JARR Then JSet(P, 'bundleDependencies', B)
  Else JDel(P, 'bundleDependencies');
  JDel(P, 'bundledDependencies');
  O := JGet(P, 'optionalDependencies');
  D := JGet(P, 'dependencies');
  If JIsObj(O) And JIsObj(D) Then
    For K := 0 To O^.N - 1 Do JDel(D, O^.Keys[K]);
  If Not JIsObj(D) Or (D^.N = 0) Then JDel(P, 'dependencies');
  D := JGet(P, 'scripts');
  If D <> Nil Then
  Begin
    If Not JIsObj(D) Then JDel(P, 'scripts')
    Else
    Begin
      K := 0;
      While K < D^.N Do
        If D^.Vals[K]^.K <> JSTR Then JDel(D, D^.Keys[K]) Else Inc(K);
    End;
  End;
  D := JGet(P, 'funding');
  If (D <> Nil) And (D^.K = JSTR) And (D^.S <> '') Then
  Begin
    O := JObjV;
    JSetS(O, 'url', D^.S);
    JSet(P, 'funding', O);
  End;
  B := JGet(P, 'bin');
  If (B = Nil) Or (B^.K = JNULL) Or (B^.K = JFALSE) Or ((B^.K = JSTR) And (B^.S = '')) Then JDel(P, 'bin')
  Else
  Begin
    Nb := JObjV;
    If B^.K = JSTR Then
    Begin
      If JS(P, 'name') <> '' Then JSetS(Nb, JS(P, 'name'), B^.S);
    End
    Else If B^.K = JARR Then
    Begin
      For K := 0 To B^.N - 1 Do
        If B^.Vals[K]^.K = JSTR Then JSetS(Nb, BaseName(ReplaceChar(B^.Vals[K]^.S, '\', '/')), B^.Vals[K]^.S);
    End
    Else If JIsObj(B) Then Nb := JClone(B);
    O := JObjV;
    For K := 0 To Nb^.N - 1 Do
    Begin
      If Nb^.Vals[K]^.K <> JSTR Then Continue;
      Nm := ReplaceChar(ReplaceChar(Nb^.Keys[K], '\', '/'), ':', '/');
      Base := BaseName(Nm);
      If (Base = '') Or (Base = '.') Or (Base = '..') Then Continue;
      Nm := CleanBinPath(Nb^.Vals[K]^.S);
      If Nm = '' Then Continue;
      JSetS(O, Base, Nm);
    End;
    If O^.N > 0 Then JSet(P, 'bin', O) Else JDel(P, 'bin');
  End;
  If IsRoot Then ;
End;

Function QueryNodeJson(N : PNode) : PJ;
Var K : LongInt; A : PJ; Froms : TNodeArr; Es : TEdgeArr; T : PNode;
Begin
  Result := NormRpj(N^.Pkg, N^.IsRoot);
  If JS(Result, 'name') = '' Then JSetS(Result, 'name', N^.Name);
  JSetS(Result, 'pkgid', NodePkgid(N));
  JSetS(Result, 'location', N^.Loc);
  JSetS(Result, 'path', NodePath(N));
  JSetS(Result, 'realpath', NodePath(N));
  If N^.Resolved <> '' Then JSetS(Result, 'resolved', N^.Resolved) Else JSet(Result, 'resolved', JNew(JNULL));
  { from : emplacements des aretes entrantes ; to : cibles des sortantes }
  A := JArrV;
  EdgesIn(N, Froms, Es);
  For K := 0 To High(Froms) Do JAdd(A, JStrV(Froms[K]^.Loc));
  JSet(Result, 'from', A);
  A := JArrV;
  Es := NodeEdges(N);
  For K := 0 To High(Es) Do
  Begin
    T := ResolveDep(N, Es[K].Name);
    If T <> Nil Then JAdd(A, JStrV(T^.Loc));
  End;
  JSet(Result, 'to', A);
  JSet(Result, 'dev', JBoolV(N^.Dev));
  JSet(Result, 'inBundle', JBoolV(N^.InBundle));
  JSet(Result, 'deduped', JBoolV(False));
  JSet(Result, 'overridden', JBoolV(False));
  JSet(Result, 'queryContext', JObjV);
End;

Function InNodeList(Const L : TNodeArr; N : PNode) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To High(L) Do
    If L[K] = N Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ arborist edgeIsType : une arete entrante du type, ou venant d'un noeud
  marque de ce type, ou de proche en proche }
Function QEdgeIsType(N : PNode; Const Ty : AnsiString; Var Seen : TNodeArr) : Boolean;
Var Froms : TNodeArr; Es : TEdgeArr; K : LongInt; F : PNode; T : Boolean;
Begin
  Result := False;
  If InNodeList(Seen, N) Then Exit;
  SetLength(Seen, Length(Seen) + 1);
  Seen[High(Seen)] := N;
  EdgesIn(N, Froms, Es);
  For K := 0 To High(Froms) Do
  Begin
    F := Froms[K];
    If Ty = 'dev' Then T := (Es[K].Typ = ET_DEV) Or F^.Dev
    Else If Ty = 'optional' Then T := (Es[K].Typ = ET_OPT) Or F^.Optional
    Else T := (Es[K].Typ = ET_PEER) Or F^.Peer;
    If T Or QEdgeIsType(F, Ty, Seen) Then
    Begin
      Result := True;
      Exit;
    End;
  End;
End;

Function QTyped(N : PNode; Const Ty : AnsiString) : Boolean;
Var Seen : TNodeArr;
Begin
  SetLength(Seen, 0);
  If Ty = 'dev' Then Result := N^.Dev
  Else If Ty = 'optional' Then Result := N^.Optional
  Else Result := N^.Peer;
  If Not Result Then Result := QEdgeIsType(N, Ty, Seen);
End;

{ ---- moteur de selecteurs (comme @npmcli/arborist query-selector-all) ----
  Les selecteurs sont evalues de gauche a droite sur des ensembles de
  noeuds, exactement comme arborist : liste "a, b", combinateurs ">"
  (dependance directe), "" (dependance transitive), "~" (meme
  dependant) ; * #nom .prod .dev .optional .peer .workspace .bundled
  [attr] [attr=v] (^= $= *= ~= |=, "i") :root :scope :empty :private
  :link :deduped :extraneous :invalid :overridden :missing :not() :is()
  :has() :semver(v[, attr][, fonction]) :type(t) :path(motif)
  :attr(prop, [attr=v]). :outdated et :vuln (reseau) ne trouvent rien. }

Var
  QErr, QErrCode : AnsiString;

{ decoupe S au premier niveau (hors parentheses, crochets, guillemets) }
Function QSplitTop(Const S : AnsiString; Sep : Char) : TStrArr;
Var K, Depth : LongInt; Cur : AnsiString; Q : Char;
Begin
  SetLength(Result, 0);
  Cur := ''; Depth := 0; Q := #0;
  For K := 1 To Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      If S[K] = Q Then Q := #0;
    End
    Else If (S[K] = '"') Or (S[K] = '''') Then Q := S[K]
    Else If (S[K] = '(') Or (S[K] = '[') Then Inc(Depth)
    Else If (S[K] = ')') Or (S[K] = ']') Then Dec(Depth)
    Else If (S[K] = Sep) And (Depth = 0) Then
    Begin
      AddStr(Result, TrimS(Cur));
      Cur := '';
      Continue;
    End;
    Cur := Cur + S[K];
  End;
  AddStr(Result, TrimS(Cur));
End;

Procedure QAdd(Var L : TNodeArr; N : PNode);
Begin
  If InNodeList(L, N) Then Exit;
  SetLength(L, Length(L) + 1);
  L[High(L)] := N;
End;

Function QUnquote(Const S : AnsiString) : AnsiString;
Begin
  Result := TrimS(S);
  If (Length(Result) >= 2) And ((Result[1] = '"') Or (Result[1] = '''')) And (Result[Length(Result)] = Result[1]) Then
    Result := Copy(Result, 2, Length(Result) - 2);
End;

{ hasParent : une arete entrante vient d'un des noeuds de L }
Function QHasParent(N : PNode; Const L : TNodeArr) : Boolean;
Var Froms : TNodeArr; Es : TEdgeArr; K, J : LongInt; C : PNode;
Begin
  Result := False;
  EdgesIn(N, Froms, Es);
  For J := 0 To High(L) Do
  Begin
    C := L[J];
    If C^.IsLink And (C^.Target <> Nil) Then C := C^.Target;
    For K := 0 To High(Froms) Do
      If Froms[K] = C Then
      Begin
        Result := True;
        Exit;
      End;
  End;
End;

Function QHasAscendant(N : PNode; Const L : TNodeArr; Var Seen : TNodeArr) : Boolean;
Var Froms : TNodeArr; Es : TEdgeArr; K : LongInt;
Begin
  Result := QHasParent(N, L);
  If Result Then Exit;
  EdgesIn(N, Froms, Es);
  For K := 0 To High(Froms) Do
  Begin
    If InNodeList(Seen, Froms[K]) Then Continue;
    SetLength(Seen, Length(Seen) + 1);
    Seen[High(Seen)] := Froms[K];
    If QHasAscendant(Froms[K], L, Seen) Then
    Begin
      Result := True;
      Exit;
    End;
  End;
End;

Function QCombine(Const C : AnsiString; Const Prev, Next : TNodeArr) : TNodeArr;
Var K, J : LongInt; Seen, Parents, Froms : TNodeArr; Es : TEdgeArr;
Begin
  SetLength(Result, 0);
  If C = '>' Then
  Begin
    For K := 0 To High(Next) Do
      If QHasParent(Next[K], Prev) Then QAdd(Result, Next[K]);
  End
  Else If C = '~' Then
  Begin
    SetLength(Parents, 0);
    For K := 0 To High(Prev) Do
    Begin
      EdgesIn(Prev[K], Froms, Es);
      For J := 0 To High(Froms) Do QAdd(Parents, Froms[J]);
    End;
    For K := 0 To High(Next) Do
      If Not InNodeList(Prev, Next[K]) And QHasParent(Next[K], Parents) Then QAdd(Result, Next[K]);
  End
  Else
    For K := 0 To High(Next) Do
    Begin
      SetLength(Seen, 0);
      If QHasAscendant(Next[K], Prev, Seen) Then QAdd(Result, Next[K]);
    End;
End;

{ attributeMatch sur un objet JSON ("[nom op valeur i]") }
Function QAttrObj(Const A : AnsiString; Obj : PJ) : Boolean;
Var K : LongInt; Key, Op, Val, V : AnsiString; J : PJ; Ins : Boolean;
  Function OpOk(V : AnsiString) : Boolean;
  Var W : AnsiString; I : LongInt;
  Begin
    If Ins Then V := LowerS(V);
    If Op = '=' Then Result := V = Val
    Else If Op = '^=' Then Result := StartsWith(V, Val)
    Else If Op = '$=' Then Result := EndsWith(V, Val)
    Else If Op = '*=' Then Result := Pos(Val, V) > 0
    Else If Op = '|=' Then Result := StartsWith(V, Val + '-')
    Else If Op = '~=' Then
    Begin
      Result := False;
      W := '';
      For I := 1 To Length(V) + 1 Do
        If (I <= Length(V)) And (V[I] In ['A'..'Z', 'a'..'z', '0'..'9', '_']) Then W := W + V[I]
        Else
        Begin
          If (W <> '') And (W = Val) Then Result := True;
          W := '';
        End;
    End
    Else Result := False;
  End;
Begin
  Result := False;
  K := 1;
  While (K <= Length(A)) And Not (A[K] In ['=', '^', '$', '*', '~', '|']) Do Inc(K);
  Key := TrimS(Copy(A, 1, K - 1));
  Op := '';
  While (K <= Length(A)) And (A[K] In ['=', '^', '$', '*', '~', '|']) Do
  Begin
    Op := Op + A[K];
    Inc(K);
  End;
  Val := TrimS(Copy(A, K, Length(A)));
  Ins := False;
  If (Length(Val) > 2) And (LowerS(Copy(Val, Length(Val) - 1, 2)) = ' i') Then
  Begin
    Ins := True;
    Val := TrimS(Copy(Val, 1, Length(Val) - 2));
  End;
  Val := QUnquote(Val);
  If Ins Then Val := LowerS(Val);
  J := JGet(Obj, Key);
  If Op = '' Then
  Begin
    Result := (J <> Nil) And Not ((J^.K = JNULL) Or (J^.K = JFALSE) Or ((J^.K = JSTR) And (J^.S = '')) Or
      ((J^.K = JNUM) And ((J^.S = '0') Or (J^.S = '-0'))));
    Exit;
  End;
  If J = Nil Then
  Begin
    Result := OpOk('');
    Exit;
  End;
  If J^.K = JARR Then
  Begin
    For K := 0 To J^.N - 1 Do
      If (J^.Vals[K]^.K In [JSTR, JNUM]) And OpOk(J^.Vals[K]^.S) Then Result := True;
    Exit;
  End;
  If J^.K = JSTR Then Result := OpOk(J^.S)
  Else If J^.K = JNUM Then Result := OpOk(J^.S)
  Else If (J^.K = JNULL) Or (J^.K = JFALSE) Then Result := OpOk('');
End;

Function QEval(Const Sel : AnsiString; Const Initial, Inventory : TNodeArr; Target : PNode) : TNodeArr; Forward;

{ :semver(valeur[, attribut][, fonction]) }
Function QSemver(N : PNode; Const Arg : AnsiString) : Boolean;
Var Parts : TStrArr; Value, Attr, Fn, AV : AnsiString; K : LongInt; VIsVer, AIsVer : Boolean;
Begin
  Result := False;
  Parts := QSplitTop(Arg, ',');
  Value := ''; Attr := '[version]'; Fn := 'infer';
  For K := 0 To High(Parts) Do
  Begin
    If StartsWith(Parts[K], '[') Or StartsWith(Parts[K], ':attr') Then Attr := Parts[K]
    Else If (K = High(Parts)) And (K > 0) And (Value <> '') Then Fn := QUnquote(Parts[K])
    Else If Value = '' Then Value := QUnquote(Parts[K]);
  End;
  If StartsWith(Attr, '[') Then Attr := Copy(Attr, 2, Length(Attr) - 2);
  AV := JS(N^.Pkg, TrimS(Attr));
  If AV = '' Then Exit;
  VIsVer := SvValid(Value);
  AIsVer := SvValid(AV);
  If Fn = 'infer' Then
  Begin
    If VIsVer And AIsVer Then Fn := 'eq'
    Else If Not VIsVer And Not AIsVer Then Fn := 'intersects'
    Else Fn := 'satisfies';
  End;
  If Fn = 'eq' Then Result := VIsVer And AIsVer And (SvCmpStr(AV, Value) = 0)
  Else If Fn = 'neq' Then Result := VIsVer And AIsVer And (SvCmpStr(AV, Value) <> 0)
  Else If Fn = 'gt' Then Result := VIsVer And AIsVer And (SvCmpStr(AV, Value) > 0)
  Else If Fn = 'gte' Then Result := VIsVer And AIsVer And (SvCmpStr(AV, Value) >= 0)
  Else If Fn = 'lt' Then Result := VIsVer And AIsVer And (SvCmpStr(AV, Value) < 0)
  Else If Fn = 'lte' Then Result := VIsVer And AIsVer And (SvCmpStr(AV, Value) <= 0)
  Else If Fn = 'satisfies' Then
  Begin
    If VIsVer Then Result := Satisfies(Value, AV) Else If AIsVer Then Result := Satisfies(AV, Value);
  End
  Else If Fn = 'intersects' Then
  Begin
    If AIsVer Then Result := Satisfies(AV, Value)
    Else If VIsVer Then Result := Satisfies(Value, AV)
    Else Result := True;    { deux intervalles : approximation }
  End;
End;

{ filtre d'un composant sur la liste Items }
Function QFilter(Const Tok : AnsiString; Const Items, Inventory : TNodeArr; Target : PNode) : TNodeArr;
Var K, J, P : LongInt; N, T : PNode; Nm, Arg, S : AnsiString; Sub, One, Froms : TNodeArr; Es : TEdgeArr;
    Parts : TStrArr; Obj : PJ; Ok : Boolean; Sp : TSpec;
Begin
  SetLength(Result, 0);
  If Tok = '*' Then
  Begin
    Result := Items;
    Exit;
  End;
  If Tok[1] = '#' Then
  Begin
    Nm := Copy(Tok, 2, Length(Tok));
    For K := 0 To High(Items) Do
      If (Items[K]^.Name = Nm) Or (JS(Items[K]^.Pkg, 'name') = Nm) Then QAdd(Result, Items[K]);
    Exit;
  End;
  If Tok[1] = '.' Then
  Begin
    Nm := Copy(Tok, 2, Length(Tok));
    For K := 0 To High(Items) Do
    Begin
      N := Items[K];
      If Nm = 'prod' Then Ok := Not N^.Dev
      Else If (Nm = 'dev') Or (Nm = 'optional') Or (Nm = 'peer') Then Ok := QTyped(N, Nm)
      Else If Nm = 'workspace' Then Ok := N^.IsWorkspace
      Else If Nm = 'bundled' Then Ok := N^.InBundle
      Else
      Begin
        QErr := '`' + Tok + '` is not a supported dependency type.';
        QErrCode := 'EQUERYNODEPTYPE';
        Exit;
      End;
      If Ok Then QAdd(Result, N);
    End;
    Exit;
  End;
  If Tok[1] = '[' Then
  Begin
    S := Copy(Tok, 2, Length(Tok) - 2);
    For K := 0 To High(Items) Do
      If QAttrObj(S, Items[K]^.Pkg) Then QAdd(Result, Items[K]);
    Exit;
  End;
  { pseudo-classe }
  P := Pos('(', Tok);
  If P > 0 Then
  Begin
    Nm := LowerS(Copy(Tok, 2, P - 2));
    Arg := Copy(Tok, P + 1, Length(Tok) - P - 1);
  End
  Else
  Begin
    Nm := LowerS(Copy(Tok, 2, Length(Tok)));
    Arg := '';
  End;
  If (Nm = 'not') Or (Nm = 'is') Then
  Begin
    Sub := QEval(Arg, Items, Inventory, Nil);
    For K := 0 To High(Items) Do
      If InNodeList(Sub, Items[K]) = (Nm = 'is') Then QAdd(Result, Items[K]);
    Exit;
  End;
  If Nm = 'has' Then
  Begin
    For K := 0 To High(Items) Do
    Begin
      SetLength(One, 1);
      One[0] := Items[K];
      Sub := QEval(Arg, One, Inventory, Items[K]);
      If Length(Sub) > 0 Then QAdd(Result, Items[K]);
      If QErr <> '' Then Exit;
    End;
    Exit;
  End;
  If Nm = 'type' Then
  Begin
    Arg := QUnquote(Arg);
    If Arg = '' Then
    Begin
      Result := Items;
      Exit;
    End;
    For K := 0 To High(Items) Do
    Begin
      EdgesIn(Items[K], Froms, Es);
      For J := 0 To High(Es) Do
      Begin
        Sp := ParseSpec(Es[J].Name + '@' + Es[J].Spec, LocalPrefix);
        If Sp.Typ = Arg Then QAdd(Result, Items[K]);
      End;
    End;
    Exit;
  End;
  If Nm = 'attr' Then
  Begin
    Parts := QSplitTop(Arg, ',');
    For K := 0 To High(Items) Do
    Begin
      Obj := Items[K]^.Pkg;
      For J := 0 To High(Parts) - 1 Do Obj := JGet(Obj, QUnquote(Parts[J]));
      If (Obj <> Nil) And (High(Parts) >= 0) And StartsWith(Parts[High(Parts)], '[') Then
      Begin
        S := Parts[High(Parts)];
        S := Copy(S, 2, Length(S) - 2);
        Ok := False;
        If Obj^.K = JARR Then
        Begin
          For J := 0 To Obj^.N - 1 Do
            If QAttrObj(S, Obj^.Vals[J]) Then Ok := True;
        End
        Else Ok := QAttrObj(S, Obj);
        If Ok Then QAdd(Result, Items[K]);
      End;
    End;
    Exit;
  End;
  For K := 0 To High(Items) Do
  Begin
    N := Items[K];
    If Nm = 'root' Then Ok := N = RootNode
    Else If Nm = 'scope' Then Ok := (Target <> Nil) And (N = Target)
    Else If Nm = 'empty' Then Ok := Length(NodeEdges(N)) = 0
    Else If Nm = 'private' Then Ok := JBool(N^.Pkg, 'private')
    Else If Nm = 'link' Then Ok := N^.IsLink
    Else If Nm = 'extraneous' Then Ok := N^.Extraneous
    Else If (Nm = 'overridden') Or (Nm = 'missing') Or (Nm = 'outdated') Or (Nm = 'vuln') Then Ok := False
    Else If Nm = 'deduped' Then
    Begin
      T := N;
      If T^.IsLink And (T^.Target <> Nil) Then T := T^.Target;
      EdgesIn(T, Froms, Es);
      Ok := Length(Froms) > 1;
    End
    Else If Nm = 'invalid' Then
    Begin
      Ok := False;
      EdgesIn(N, Froms, Es);
      For J := 0 To High(Froms) Do
        If Not EdgeValid(Froms[J], Es[J]) Then Ok := True;
    End
    Else If Nm = 'semver' Then Ok := QSemver(N, Arg)
    Else If Nm = 'path' Then Ok := (Arg = '') Or GlobMatch(QUnquote(Arg), N^.Loc)
    Else
    Begin
      QErr := '`:' + Nm + '` is not a supported pseudo selector.';
      QErrCode := 'EQUERYNOPSEUDO';
      Exit;
    End;
    If Ok Then QAdd(Result, N);
  End;
End;

{ jetons d'un selecteur : composants simples et combinateurs }
Function QTokens(Const S : AnsiString) : TStrArr;
Var K, J, Depth : LongInt; Pend : AnsiString; Q : Char; Toks : TStrArr;
  Procedure Push(Const T : AnsiString);
  Begin
    If Pend <> '' Then
    Begin
      If Length(Toks) > 0 Then AddStr(Toks, Pend)
      Else If Pend <> ' ' Then AddStr(Toks, Pend);
      Pend := '';
    End;
    AddStr(Toks, T);
  End;
Begin
  SetLength(Toks, 0);
  Pend := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] In [' ', #9, '>', '~', '+'] Then
    Begin
      If S[K] In ['>', '~', '+'] Then Pend := S[K]
      Else If Pend = '' Then Pend := ' ';
      Inc(K);
      Continue;
    End;
    J := K;
    If S[K] = '*' Then Inc(J)
    Else If S[K] In ['#', '.'] Then
    Begin
      Inc(J);
      While (J <= Length(S)) And Not (S[J] In [' ', #9, '>', '~', '+', '.', ':', '[', '#', '*', ',', '(', ')']) Do Inc(J);
    End
    Else If S[K] = '[' Then
    Begin
      Q := #0;
      Inc(J);
      While J <= Length(S) Do
      Begin
        If Q <> #0 Then
        Begin
          If S[J] = Q Then Q := #0;
        End
        Else If (S[J] = '"') Or (S[J] = '''') Then Q := S[J]
        Else If S[J] = ']' Then Break;
        Inc(J);
      End;
      Inc(J);
    End
    Else If S[K] = ':' Then
    Begin
      Inc(J);
      While (J <= Length(S)) And (S[J] In ['a'..'z', 'A'..'Z', '0'..'9', '-', '_']) Do Inc(J);
      If (J <= Length(S)) And (S[J] = '(') Then
      Begin
        Depth := 0;
        Q := #0;
        Repeat
          If Q <> #0 Then
          Begin
            If S[J] = Q Then Q := #0;
          End
          Else If (S[J] = '"') Or (S[J] = '''') Then Q := S[J]
          Else If S[J] = '(' Then Inc(Depth)
          Else If S[J] = ')' Then Dec(Depth);
          Inc(J);
        Until (Depth = 0) Or (J > Length(S));
      End;
    End
    Else
    Begin
      { nom de balise : arborist n'en connait pas }
      While (J <= Length(S)) And Not (S[J] In [' ', #9, '>', '~', '.', ':', '[', '#']) Do Inc(J);
      QErr := '`tag` is not a supported selector.';
      QErrCode := 'EQUERYNOSELECTOR';
    End;
    Push(Copy(S, K, J - K));
    K := J;
  End;
  If Pend <> '' Then AddStr(Toks, Pend);
  Result := Toks;
End;

Function QEval(Const Sel : AnsiString; Const Initial, Inventory : TNodeArr; Target : PNode) : TNodeArr;
Var Sels, Toks : TStrArr; I, K, J : LongInt; Cur, Items, Next : TNodeArr; Pend : AnsiString;
Begin
  SetLength(Result, 0);
  Sels := QSplitTop(Sel, ',');
  For I := 0 To High(Sels) Do
  Begin
    If Sels[I] = '' Then Continue;
    Toks := QTokens(Sels[I]);
    If QErr <> '' Then Exit;
    If I = 0 Then Cur := Initial Else SetLength(Cur, 0);
    Pend := '';
    For K := 0 To High(Toks) Do
    Begin
      If (Toks[K] = '>') Or (Toks[K] = '~') Or (Toks[K] = ' ') Or (Toks[K] = '+') Then
      Begin
        Pend := Toks[K];
        Continue;
      End;
      If K = 0 Then Items := Initial
      Else If (Toks[K - 1] = '>') Or (Toks[K - 1] = '~') Or (Toks[K - 1] = ' ') Or (Toks[K - 1] = '+') Then Items := Inventory
      Else Items := Cur;
      Next := QFilter(Toks[K], Items, Inventory, Target);
      If QErr <> '' Then Exit;
      If Pend <> '' Then
      Begin
        If Pend = '+' Then
        Begin
          QErr := '`+` is not a supported combinator.';
          QErrCode := 'EQUERYNOCOMBINATOR';
          Exit;
        End;
        Cur := QCombine(Pend, Cur, Next);
        Pend := '';
      End
      Else Cur := Next;
    End;
    For J := 0 To High(Cur) Do QAdd(Result, Cur[J]);
  End;
End;

Function CmdQuery(Const Args : TStrArr) : Boolean;
Var Root, Arr, Lk : PJ; Ns, Hits, Res : TNodeArr; K, J : LongInt; Tmp, N : PNode; Txt : AnsiString;
Begin
  Result := True;
  { comme npm : query est toujours en mode JSON }
  CfgSetCli('json', 'true');
  If (Length(Args) = 0) Or (Args[0] = '') Then
  Begin
    StdOut('[]');
    Exit;
  End;
  TreeOptions;
  Root := ReadProjectPkg;
  ResetTree;
  Lk := Nil;
  If CfgBool('package-lock-only') Then
  Begin
    If FileRead(PathJoin(LocalPrefix, 'npm-shrinkwrap.json'), Txt) Then Lk := JParse(Txt)
    Else If FileRead(PathJoin(LocalPrefix, 'package-lock.json'), Txt) Then Lk := JParse(Txt);
  End;
  If Lk <> Nil Then LoadVirtual(LocalPrefix, Root, Lk) Else LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  Ns := LiveNodes;
  QErr := '';
  QErrCode := '';
  Res := QEval(Args[0], Ns, Ns, RootNode);
  If QErr <> '' Then
  Begin
    NpmFail(QErrCode, QErr, 1);
    Exit;
  End;
  SetLength(Hits, 0);
  For K := 0 To High(Res) Do
  Begin
    N := Res[K];
    If N^.IsLink And (N^.Target <> Nil) Then N := N^.Target;
    QAdd(Hits, N);
  End;
  { ordre d'arborist : localeCompare des emplacements }
  For K := 1 To High(Hits) Do
  Begin
    Tmp := Hits[K];
    J := K - 1;
    While (J >= 0) And (LocaleCompare(Hits[J]^.Loc, Tmp^.Loc) > 0) Do
    Begin
      Hits[J + 1] := Hits[J];
      Dec(J);
    End;
    Hits[J + 1] := Tmp;
  End;
  Arr := JArrV;
  For K := 0 To High(Hits) Do JAdd(Arr, QueryNodeJson(Hits[K]));
  StdOut(JStringify(Arr, '  '));
  If CfgBool('expect-results') And (Length(Hits) = 0) Then
  Begin
    LogError('Expected results but found none');
    LogFinalLine;
    ExitCodeV := 1;
  End;
End;

{ ---- sbom (CycloneDX 1.5 ou SPDX 2.3, comme npm 10) ---- }

Function PurlOf(N : PNode) : AnsiString;
Var Nm : AnsiString;
Begin
  Nm := PkgName(N);
  If StartsWith(Nm, '@') Then Nm := '%40' + Copy(Nm, 2, Length(Nm));
  Result := 'pkg:npm/' + Nm + '@' + N^.Version;
  If (N^.Source = 'git') And (N^.Resolved <> '') Then Result := Result + '?vcs_url=' + N^.Resolved;
End;

{ UUID aleatoire (version 4) }
Function RandomUuid : AnsiString;
Const HX : Array[0..15] Of Char = ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f');
Var K, V : LongInt;
Begin
  RandSeed := LongInt(UnixMs And $7FFFFFFF) Xor (ProcessId * 7919);
  Result := '';
  For K := 0 To 31 Do
  Begin
    V := Random(16);
    If K = 12 Then V := 4;
    If K = 16 Then V := 8 + (V And 3);
    If (K = 8) Or (K = 12) Or (K = 16) Or (K = 20) Then Result := Result + '-';
    Result := Result + HX[V];
  End;
End;

{ hosted-git-info (github, gitlab, bitbucket) : adresse normalisee du depot
  (normalize-package-data), page de documentation et des anomalies }
Function HostedRepo(Const Url : AnsiString; Var Norm, Docs, Bugs : AnsiString) : Boolean;
Var Sp : TSpec; Host, Base, Cm, U : AnsiString;
Begin
  Result := False;
  SpecInit(Sp);
  If Not ParseHosted(Url, Sp) Then Exit;
  If Sp.GitHost = 'gist' Then Exit;
  If Sp.GitHost = 'bitbucket' Then Host := 'bitbucket.org' Else Host := Sp.GitHost + '.com';
  Cm := Sp.GitCommittish;
  Base := Host + '/' + Sp.GitUser + '/' + Sp.GitRepo;
  U := Url;
  If StartsWith(U, 'git+') Then Delete(U, 1, 4);
  If StartsWith(U, 'git://') Then Norm := 'git://' + Base + '.git'
  Else If StartsWith(U, 'https://') Then Norm := 'git+https://' + Base + '.git'
  Else If StartsWith(U, 'http://') Or StartsWith(U, 'ssh://') Or StartsWith(U, 'git@') Then
    Norm := 'git+ssh://git@' + Base + '.git'
  Else Norm := 'git+https://' + Base + '.git';   { raccourci : https() }
  If Cm <> '' Then Norm := Norm + '#' + Cm;
  If Cm <> '' Then Docs := 'https://' + Base + '/tree/' + Cm + '#readme' Else Docs := 'https://' + Base + '#readme';
  Bugs := 'https://' + Base + '/issues';
  Result := True;
End;

{ champs normalises d'un paquet pour la nomenclature }
Procedure SbomPkgInfo(P : PJ; Var Author, Repo, Home, Bugs, Lic : AnsiString);
Var R, B, A : PJ; Norm, Docs, HBugs, S : AnsiString; Hosted : Boolean; K : LongInt;
Begin
  Author := ''; Repo := ''; Home := ''; Bugs := ''; Lic := '';
  A := JGet(P, 'author');
  If (A <> Nil) And (A^.K = JOBJ) Then Author := JS(A, 'name')
  Else If (A <> Nil) And (A^.K = JSTR) Then
  Begin
    S := A^.S;
    K := Pos('<', S);
    If K = 0 Then K := Pos('(', S);
    If K > 0 Then S := Copy(S, 1, K - 1);
    Author := TrimS(S);
  End;
  R := JGet(P, 'repository');
  If (R <> Nil) And (R^.K = JSTR) Then Repo := R^.S
  Else If JIsObj(R) Then Repo := JS(R, 'url');
  Hosted := False;
  Norm := ''; Docs := ''; HBugs := '';
  If Repo <> '' Then Hosted := HostedRepo(Repo, Norm, Docs, HBugs);
  If Hosted Then Repo := Norm;
  Home := JS(P, 'homepage');
  If (Home = '') And Hosted Then Home := Docs;
  If (Home <> '') And (Pos(':', Home) = 0) Then Home := 'http://' + Home;
  B := JGet(P, 'bugs');
  If B = Nil Then
  Begin
    If Hosted Then Bugs := HBugs;
  End
  Else If B^.K = JSTR Then
  Begin
    If Pos('://', B^.S) > 0 Then Bugs := B^.S;
  End
  Else If Pos('://', JS(B, 'url')) > 0 Then Bugs := JS(B, 'url');
  B := JGet(P, 'license');
  If (B <> Nil) And (B^.K = JOBJ) Then Lic := JS(B, 'type')
  Else If (B <> Nil) And (B^.K = JSTR) Then Lic := B^.S;
End;

{ spdx-expression-parse, simplifie : 0 invalide, 1 identifiant, 2 expression }
Function SpdxKind(Const L : AnsiString; Var Id : AnsiString) : LongInt;
Var K : LongInt; U : AnsiString; Ok : Boolean;
Begin
  Result := 0;
  Id := TrimS(L);
  If Id = '' Then Exit;
  U := UpperS(' ' + Id + ' ');
  If (Pos(' OR ', U) > 0) Or (Pos(' AND ', U) > 0) Then
  Begin
    Result := 2;
    Exit;
  End;
  If (Id[1] = '(') And (Id[Length(Id)] = ')') Then Id := TrimS(Copy(Id, 2, Length(Id) - 2));
  K := Pos(' WITH ', UpperS(Id));
  If K > 0 Then Id := Copy(Id, 1, K - 1);
  Ok := True;
  For K := 1 To Length(Id) Do
    If Not (Id[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '-', '+']) Then Ok := False;
  U := UpperS(Id);
  If (U = 'UNLICENSED') Or (U = 'UNKNOWN') Or (U = 'NONE') Or (U = 'BSD') Or (U = 'GPL') Or (U = 'LGPL') Or
     (U = 'PROPRIETARY') Or (U = 'PUBLIC') Or (U = 'COMMERCIAL') Or (U = 'CUSTOM') Then Ok := False;
  If Ok Then Result := 1;
End;

{ empreinte de l'integrite : algorithme et hexadecimal }
Function IntegrityHex(Const I : AnsiString; Var Alg : AnsiString) : AnsiString;
Var K : LongInt; S : AnsiString;
Begin
  Result := '';
  S := TrimS(I);
  K := Pos(' ', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos('-', S);
  If K = 0 Then Exit;
  Alg := Copy(S, 1, K - 1);
  Result := LowerS(HexStr(Base64Dec(Copy(S, K + 1, Length(S)))));
End;

Function SpdxId(N : PNode) : AnsiString;
Var Nm : AnsiString;
Begin
  Nm := PkgName(N);
  If StartsWith(Nm, '@') Then Delete(Nm, 1, 1);
  Result := 'SPDXRef-Package-' + ReplaceChar(Nm, '/', '.') + '-' + N^.Version;
End;

{ element CycloneDX d'un noeud }
Function CdxItem(N : PNode; Const Ty : AnsiString) : PJ;
Var C, Props, Refs, L, O : PJ; Author, Repo, Home, Bugs, Lic, Id, Alg, Hx : AnsiString; P : PJ;
  Procedure AddProp(Const Nm, V : AnsiString);
  Begin
    O := JObjV;
    JSetS(O, 'name', Nm);
    JSetS(O, 'value', V);
    JAdd(Props, O);
  End;
  Procedure AddRef(Const T, U : AnsiString);
  Begin
    O := JObjV;
    JSetS(O, 'type', T);
    JSetS(O, 'url', U);
    JAdd(Refs, O);
  End;
Begin
  P := N^.Pkg;
  SbomPkgInfo(P, Author, Repo, Home, Bugs, Lic);
  C := JObjV;
  JSetS(C, 'bom-ref', PkgName(N) + '@' + N^.Version);
  JSetS(C, 'type', Ty);
  If N^.IsRoot Then JSetS(C, 'name', JS(P, 'name')) Else JSetS(C, 'name', N^.Name);
  JSetS(C, 'version', N^.Version);
  If (N^.Optional Or N^.DevOptional Or N^.Dev) And Not N^.IsRoot Then JSetS(C, 'scope', 'optional')
  Else JSetS(C, 'scope', 'required');
  If Author <> '' Then JSetS(C, 'author', Author);
  If JS(P, 'description') <> '' Then JSetS(C, 'description', JS(P, 'description'));
  JSetS(C, 'purl', PurlOf(N));
  Props := JArrV;
  AddProp('cdx:npm:package:path', N^.Loc);
  Refs := JArrV;
  JSet(C, 'properties', Props);
  JSet(C, 'externalReferences', Refs);
  If N^.Integrity <> '' Then
  Begin
    Hx := IntegrityHex(N^.Integrity, Alg);
    L := JArrV;
    O := JObjV;
    If Alg = 'sha1' Then JSetS(O, 'alg', 'SHA-1')
    Else If Alg = 'sha256' Then JSetS(O, 'alg', 'SHA-256')
    Else If Alg = 'sha384' Then JSetS(O, 'alg', 'SHA-384')
    Else JSetS(O, 'alg', 'SHA-512');
    JSetS(O, 'content', Hx);
    JAdd(L, O);
    JSet(C, 'hashes', L);
  End;
  If N^.Dev And Not N^.IsRoot Then AddProp('cdx:npm:package:development', 'true');
  If JBool(P, 'private') Then AddProp('cdx:npm:package:private', 'true');
  If N^.Extraneous Then AddProp('cdx:npm:package:extraneous', 'true');
  If N^.InBundle Then AddProp('cdx:npm:package:bundled', 'true');
  If Not N^.IsLink And (N^.Resolved <> '') Then AddRef('distribution', N^.Resolved);
  If Repo <> '' Then AddRef('vcs', Repo);
  If Home <> '' Then AddRef('website', Home);
  If Bugs <> '' Then AddRef('issue-tracker', Bugs);
  Case SpdxKind(Lic, Id) Of
    1 :
      Begin
        L := JArrV;
        O := JObjV;
        JSet(O, 'license', JObjV);
        JSetS(JGet(O, 'license'), 'id', Id);
        JAdd(L, O);
        JSet(C, 'licenses', L);
      End;
    2 :
      Begin
        L := JArrV;
        O := JObjV;
        JSetS(O, 'expression', Lic);
        JAdd(L, O);
        JSet(C, 'licenses', L);
      End;
  End;
  Result := C;
End;

{ element SPDX d'un noeud }
Function SpdxItem(N : PNode; Const Ty : AnsiString) : PJ;
Var Pk, L, O : PJ; Author, Repo, Home, Bugs, Lic, Alg, Hx : AnsiString; P : PJ;
Begin
  P := N^.Pkg;
  SbomPkgInfo(P, Author, Repo, Home, Bugs, Lic);
  Pk := JObjV;
  JSetS(Pk, 'name', PkgName(N));
  JSetS(Pk, 'SPDXID', SpdxId(N));
  JSetS(Pk, 'versionInfo', N^.Version);
  JSetS(Pk, 'packageFileName', N^.Loc);
  If JS(P, 'description') <> '' Then JSetS(Pk, 'description', JS(P, 'description'));
  If Ty <> '' Then JSetS(Pk, 'primaryPackagePurpose', UpperS(Ty));
  If Not N^.IsLink And (N^.Resolved <> '') Then JSetS(Pk, 'downloadLocation', N^.Resolved)
  Else JSetS(Pk, 'downloadLocation', 'NOASSERTION');
  JSet(Pk, 'filesAnalyzed', JBoolV(False));
  If Home <> '' Then JSetS(Pk, 'homepage', Home) Else JSetS(Pk, 'homepage', 'NOASSERTION');
  If Lic <> '' Then JSetS(Pk, 'licenseDeclared', Lic) Else JSetS(Pk, 'licenseDeclared', 'NOASSERTION');
  L := JArrV;
  O := JObjV;
  JSetS(O, 'referenceCategory', 'PACKAGE-MANAGER');
  JSetS(O, 'referenceType', 'purl');
  JSetS(O, 'referenceLocator', PurlOf(N));
  JAdd(L, O);
  JSet(Pk, 'externalRefs', L);
  If N^.Integrity <> '' Then
  Begin
    Hx := IntegrityHex(N^.Integrity, Alg);
    L := JArrV;
    O := JObjV;
    JSetS(O, 'algorithm', UpperS(Alg));
    JSetS(O, 'checksumValue', Hx);
    JAdd(L, O);
    JSet(Pk, 'checksums', L);
  End;
  Result := Pk;
End;

Function CmdSbom : Boolean;
Var Fmt, Ty, S, Errs : AnsiString; Root, Doc, Comps, Md, Deps, D, Arr, Tool, Rel, O, Lk : PJ;
    Ns, Items : TNodeArr; K, J : LongInt; E : TEdgeArr; T, N, Tmp : PNode; Omit : TStrArr; Keep : Boolean;
    Seen : TNodeArr;
Begin
  Result := True;
  Fmt := CfgGet('sbom-format');
  If Fmt = '' Then
  Begin
    UsageError('sbom', 'Must specify --sbom-format flag with one of: cyclonedx, spdx.');
    Exit;
  End;
  TreeOptions;
  Root := ReadProjectPkg;
  If Root = Nil Then
  Begin
    FailNoPkgJson;
    Exit;
  End;
  ResetTree;
  If CfgBool('package-lock-only') Then
  Begin
    Lk := Nil;
    If FileRead(PathJoin(LocalPrefix, 'npm-shrinkwrap.json'), S) Then Lk := JParse(S)
    Else If FileRead(PathJoin(LocalPrefix, 'package-lock.json'), S) Then Lk := JParse(S);
    If Lk = Nil Then
    Begin
      UsageError('sbom', 'A package lock or shrinkwrap file is required in package-lock-only mode');
      Exit;
    End;
    LoadVirtual(LocalPrefix, Root, Lk);
  End
  Else LoadActual(LocalPrefix, Root);
  CalcDepFlags;
  { selecteur ":root, :root *:not(.omis), :extraneous" }
  Ns := LiveNodes;
  Omit := CfgList('omit');
  SetLength(Items, 0);
  For K := 0 To High(Ns) Do
  Begin
    N := Ns[K];
    Keep := True;
    If Not N^.IsRoot And Not N^.Extraneous Then
      For J := 0 To High(Omit) Do
        If ((Omit[J] = 'dev') And N^.Dev) Or ((Omit[J] = 'optional') And N^.Optional) Or
           ((Omit[J] = 'peer') And N^.Peer) Then Keep := False;
    If Keep Then
    Begin
      SetLength(Items, Length(Items) + 1);
      Items[High(Items)] := N;
    End;
  End;
  { tri par emplacement (localeCompare) }
  For K := 1 To High(Items) Do
  Begin
    Tmp := Items[K];
    J := K - 1;
    While (J >= 0) And (LocaleCompare(Items[J]^.Loc, Tmp^.Loc) > 0) Do
    Begin
      Items[J + 1] := Items[J];
      Dec(J);
    End;
    Items[J + 1] := Tmp;
  End;
  { dependances manquantes ou invalides : ESBOMPROBLEMS }
  Errs := '';
  For K := 0 To High(Items) Do
  Begin
    E := NodeEdges(Items[K]);
    For J := 0 To High(E) Do
    Begin
      T := ResolveDep(Items[K], E[J].Name);
      If T = Nil Then
      Begin
        If Not EdgeIsOpt(E[J].Typ) Then
        Begin
          S := 'missing: ' + E[J].Name + '@' + E[J].Spec + ', required by ' + NodePkgid(Items[K]);
          If Pos(#10 + S + #10, #10 + Errs) = 0 Then Errs := Errs + S + #10;
        End;
      End
      Else If Not EdgeValid(Items[K], E[J]) Then
      Begin
        S := 'invalid: ' + NodePkgid(T) + ', ' + E[J].Spec + ' required by ' + NodePkgid(Items[K]);
        If Pos(#10 + S + #10, #10 + Errs) = 0 Then Errs := Errs + S + #10;
      End;
    End;
  End;
  If Errs <> '' Then
  Begin
    NpmFail('ESBOMPROBLEMS', Copy(Errs, 1, Length(Errs) - 1), 1);
    Exit;
  End;
  Ty := CfgGet('sbom-type');
  If Ty = '' Then Ty := 'library';
  If Fmt = 'cyclonedx' Then
  Begin
    Doc := JObjV;
    JSetS(Doc, '$schema', 'http://cyclonedx.org/schema/bom-1.5.schema.json');
    JSetS(Doc, 'bomFormat', 'CycloneDX');
    JSetS(Doc, 'specVersion', '1.5');
    JSetS(Doc, 'serialNumber', 'urn:uuid:' + RandomUuid);
    JSet(Doc, 'version', JNumV('1'));
    Md := JObjV;
    JSetS(Md, 'timestamp', IsoDate(UnixMs));
    Arr := JArrV;
    O := JObjV;
    If CfgBool('package-lock-only') Then JSetS(O, 'phase', 'pre-build') Else JSetS(O, 'phase', 'build');
    JAdd(Arr, O);
    JSet(Md, 'lifecycles', Arr);
    Arr := JArrV;
    O := JObjV;
    JSetS(O, 'vendor', 'npm');
    JSetS(O, 'name', 'cli');
    JSetS(O, 'version', NPM_VERSION);
    JAdd(Arr, O);
    JSet(Md, 'tools', Arr);
    JSet(Md, 'component', CdxItem(RootNode, Ty));
    JSet(Doc, 'metadata', Md);
    Comps := JArrV;
    For K := 0 To High(Items) Do
      If Not Items[K]^.IsRoot And Not Items[K]^.IsLink Then JAdd(Comps, CdxItem(Items[K], 'library'));
    JSet(Doc, 'components', Comps);
    Deps := JArrV;
    SetLength(Seen, 0);
    For K := 0 To High(Items) Do
    Begin
      N := Items[K];
      If N^.IsLink And (N^.Target <> Nil) Then N := N^.Target;
      If InNodeList(Seen, N) Then Continue;
      SetLength(Seen, Length(Seen) + 1);
      Seen[High(Seen)] := N;
      D := JObjV;
      JSetS(D, 'ref', PkgName(N) + '@' + N^.Version);
      Arr := JArrV;
      E := NodeEdges(N);
      For J := 0 To High(E) Do
      Begin
        T := ResolveDep(N, E[J].Name);
        If (T <> Nil) And InNodeList(Items, T) Then
        Begin
          If T^.IsLink And (T^.Target <> Nil) Then JAdd(Arr, JStrV(PkgName(T) + '@' + T^.Target^.Version))
          Else JAdd(Arr, JStrV(PkgName(T) + '@' + T^.Version));
        End;
      End;
      JSet(D, 'dependsOn', Arr);
      JAdd(Deps, D);
    End;
    JSet(Doc, 'dependencies', Deps);
    StdOut(JStringify(Doc, '  '));
    Exit;
  End;
  If Fmt = 'spdx' Then
  Begin
    Doc := JObjV;
    JSetS(Doc, 'spdxVersion', 'SPDX-2.3');
    JSetS(Doc, 'dataLicense', 'CC0-1.0');
    JSetS(Doc, 'SPDXID', 'SPDXRef-DOCUMENT');
    JSetS(Doc, 'name', NodePkgid(RootNode));
    S := JS(Root, 'name');
    If StartsWith(S, '@') Then S := '@' + ReplaceAll(Copy(S, 2, Length(S)), '/', '%2f');
    JSetS(Doc, 'documentNamespace', 'http://spdx.org/spdxdocs/' + S + '-' + JS(Root, 'version') + '-' + RandomUuid);
    Md := JObjV;
    JSetS(Md, 'created', IsoDate(UnixMs));
    Tool := JArrV;
    JAdd(Tool, JStrV('Tool: npm/cli-' + NPM_VERSION));
    JSet(Md, 'creators', Tool);
    JSet(Doc, 'creationInfo', Md);
    Arr := JArrV;
    JAdd(Arr, JStrV(SpdxId(RootNode)));
    JSet(Doc, 'documentDescribes', Arr);
    Comps := JArrV;
    JAdd(Comps, SpdxItem(RootNode, Ty));
    For K := 0 To High(Items) Do
      If Not Items[K]^.IsRoot And Not Items[K]^.IsLink Then JAdd(Comps, SpdxItem(Items[K], ''));
    JSet(Doc, 'packages', Comps);
    Rel := JArrV;
    O := JObjV;
    JSetS(O, 'spdxElementId', 'SPDXRef-DOCUMENT');
    JSetS(O, 'relatedSpdxElement', SpdxId(RootNode));
    JSetS(O, 'relationshipType', 'DESCRIBES');
    JAdd(Rel, O);
    SetLength(Seen, 0);
    For K := 0 To High(Items) Do
    Begin
      N := Items[K];
      If N^.IsLink And (N^.Target <> Nil) Then N := N^.Target;
      If InNodeList(Seen, N) Then Continue;
      SetLength(Seen, Length(Seen) + 1);
      Seen[High(Seen)] := N;
      E := NodeEdges(N);
      For J := 0 To High(E) Do
      Begin
        T := ResolveDep(N, E[J].Name);
        If (T = Nil) Or Not InNodeList(Items, T) Then Continue;
        D := JObjV;
        JSetS(D, 'spdxElementId', SpdxId(T));
        JSetS(D, 'relatedSpdxElement', SpdxId(N));
        If E[J].Typ = ET_PEER Then JSetS(D, 'relationshipType', 'PREREQUISITE_FOR')
        Else If E[J].Typ = ET_OPT Then JSetS(D, 'relationshipType', 'OPTIONAL_DEPENDENCY_OF')
        Else If E[J].Typ = ET_DEV Then JSetS(D, 'relationshipType', 'DEV_DEPENDENCY_OF')
        Else JSetS(D, 'relationshipType', 'DEPENDENCY_OF');
        JAdd(Rel, D);
      End;
    End;
    For K := 0 To High(Items) Do
      If Items[K]^.Extraneous Then
      Begin
        D := JObjV;
        JSetS(D, 'spdxElementId', SpdxId(Items[K]));
        JSetS(D, 'relatedSpdxElement', SpdxId(RootNode));
        JSetS(D, 'relationshipType', 'OPTIONAL_DEPENDENCY_OF');
        JAdd(Rel, D);
      End;
    JSet(Doc, 'relationships', Rel);
    StdOut(JStringify(Doc, '  '));
    Exit;
  End;
  UsageError('sbom', 'Must specify --sbom-format flag with one of: cyclonedx, spdx.');
End;

{ ---- diff ---- }

{ diff unifie simple (plus longue sous-suite commune), 3 lignes de contexte }
Procedure UniDiff(Const Name, A, B : AnsiString);
Var La, Lb : TStrArr; N, M, I, J, K : LongInt; T : Array Of LongInt; Ops : TStrArr; Out : TStrArr; S : AnsiString;
    Ctx, Start, Ai, Bi, Ac, Bc, E : LongInt; Kind : TIntArr; Hunk : TStrArr;
Begin
  La := SplitStr(A, #10);
  Lb := SplitStr(B, #10);
  N := Length(La);
  M := Length(Lb);
  StdOut('diff --git a/' + Name + ' b/' + Name);
  StdOut('index v' + '..v' + ' 100644');
  StdOut('--- a/' + Name);
  StdOut('+++ b/' + Name);
  If Int64(N) * Int64(M) > 4000000 Then
  Begin
    StdOut('@@ -1,' + IStr(N) + ' +1,' + IStr(M) + ' @@');
    For I := 0 To N - 1 Do StdOut('-' + La[I]);
    For I := 0 To M - 1 Do StdOut('+' + Lb[I]);
    Exit;
  End;
  SetLength(T, (N + 1) * (M + 1));
  For I := N DownTo 0 Do
    For J := M DownTo 0 Do
      If (I = N) Or (J = M) Then T[I * (M + 1) + J] := 0
      Else If La[I] = Lb[J] Then T[I * (M + 1) + J] := T[(I + 1) * (M + 1) + J + 1] + 1
      Else If T[(I + 1) * (M + 1) + J] >= T[I * (M + 1) + J + 1] Then T[I * (M + 1) + J] := T[(I + 1) * (M + 1) + J]
      Else T[I * (M + 1) + J] := T[I * (M + 1) + J + 1];
  SetLength(Ops, 0);
  SetLength(Kind, 0);
  I := 0; J := 0;
  While (I < N) Or (J < M) Do
  Begin
    SetLength(Kind, Length(Kind) + 1);
    If (I < N) And (J < M) And (La[I] = Lb[J]) Then
    Begin
      AddStr(Ops, ' ' + La[I]); Kind[High(Kind)] := 0; Inc(I); Inc(J);
    End
    Else If (J < M) And ((I = N) Or (T[I * (M + 1) + J + 1] >= T[(I + 1) * (M + 1) + J])) Then
    Begin
      AddStr(Ops, '+' + Lb[J]); Kind[High(Kind)] := 2; Inc(J);
    End
    Else
    Begin
      AddStr(Ops, '-' + La[I]); Kind[High(Kind)] := 1; Inc(I);
    End;
  End;
  Ctx := 3;
  K := 0;
  Ai := 1; Bi := 1;
  While K <= High(Ops) Do
  Begin
    If Kind[K] = 0 Then
    Begin
      Inc(Ai); Inc(Bi); Inc(K);
      Continue;
    End;
    { debut d'un bloc : reculer du contexte }
    Start := K - Ctx;
    If Start < 0 Then Start := 0;
    While (Start < K) And (Kind[Start] <> 0) Do Inc(Start);
    Ac := Ai - (K - Start); Bc := Bi - (K - Start);
    E := K;
    I := 0;
    While (E <= High(Ops)) Do
    Begin
      If Kind[E] = 0 Then
      Begin
        Inc(I);
        If I > 2 * Ctx Then Break;
      End
      Else I := 0;
      Inc(E);
    End;
    { E : premier element apres le bloc ; garder Ctx lignes de contexte }
    If E > High(Ops) Then
    Begin
      E := High(Ops) + 1;
      J := E - 1;
      I := 0;
      While (J >= K) And (Kind[J] = 0) Do Begin Inc(I); Dec(J); End;
      If I > Ctx Then E := E - (I - Ctx);
    End
    Else E := E - Ctx;
    SetLength(Hunk, 0);
    I := 0; J := 0;
    For N := Start To E - 1 Do
    Begin
      AddStr(Hunk, Ops[N]);
      If Kind[N] <> 2 Then Inc(I);
      If Kind[N] <> 1 Then Inc(J);
    End;
    StdOut('@@ -' + IStr(Ac) + ',' + IStr(I) + ' +' + IStr(Bc) + ',' + IStr(J) + ' @@');
    For N := 0 To High(Hunk) Do StdOut(Hunk[N]);
    For N := K To E - 1 Do
    Begin
      If Kind[N] <> 2 Then Inc(Ai);
      If Kind[N] <> 1 Then Inc(Bi);
    End;
    K := E;
  End;
  Out := Nil;
  If Out = Nil Then ;
End;

{ fichiers d'un paquet (tgz) -> noms et contenus }
Procedure TgzFiles(Const Tgz : AnsiString; Var Names, Datas : TStrArr);
Var T, Nm : AnsiString; Ok : Boolean; Ents : TTarEntries; K, P : LongInt;
Begin
  SetLength(Names, 0);
  SetLength(Datas, 0);
  T := GunzipStr(Tgz, Ok);
  If Not Ok Then T := Tgz;
  If Not TarList(T, Ents) Then Exit;
  For K := 0 To High(Ents) Do
  Begin
    If Ents[K].Kind <> '0' Then Continue;
    Nm := Ents[K].Name;
    P := Pos('/', Nm);
    If P > 0 Then Nm := Copy(Nm, P + 1, Length(Nm));
    AddStr(Names, Nm);
    AddStr(Datas, Copy(T, Ents[K].Ofs + 1, Ents[K].Size));
  End;
End;

Function DiffSideTgz(Spec : AnsiString; Var Tgz, Label_ : AnsiString) : Boolean;
Var Sp : TSpec; D : TDepInfo; P : PJ; Files : TPackFiles; Un : Int64; Ind, Nl : AnsiString;
Begin
  Result := False;
  If (Spec = '.') Or DirExists(Spec) Then
  Begin
    If Spec = '.' Then Spec := LocalPrefix;
    P := JReadFile(PathJoin(Spec, 'package.json'), Ind, Nl);
    If P = Nil Then Exit;
    Tgz := BuildTarball(Spec, P, Files, Un);
    Label_ := 'file:' + Spec;
    Result := True;
    Exit;
  End;
  Sp := ParseSpec(Spec, GetCwd);
  If Not FetchDepInfo(Sp.Name, Sp.RawSpec, D) Then
  Begin
    RegErrCode := D.ErrCode; RegErrMsg := D.Err;
    ReportRegErr(Spec);
    Exit;
  End;
  Tgz := D.TarData;
  If Tgz = '' Then
    If Not FetchTarball(D.Resolved, D.Integrity, '', Tgz) Then Exit;
  Label_ := JS(D.Man, 'version');
  Result := True;
End;

Function CmdDiff(Const Args : TStrArr) : Boolean;
Var Specs : TStrArr; A, B, La, Lb, Ind, Nl : AnsiString; Na, Da, Nb, Db, All : TStrArr; K, I, J : LongInt; P : PJ;
    NameOnly : Boolean;
Begin
  Result := True;
  Specs := CfgList('diff');
  P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
  If Length(Specs) = 0 Then
  Begin
    If P = Nil Then
    Begin
      UsageError('diff', '');
      Exit;
    End;
    SetLength(Specs, 2);
    Specs[0] := JS(P, 'name') + '@' + CfgGet('tag');
    Specs[1] := '.';
  End
  Else If Length(Specs) = 1 Then
  Begin
    If (P <> Nil) And (Pos('@', Copy(Specs[0], 2, Length(Specs[0]))) = 0) And (Specs[0] <> JS(P, 'name')) And
       SvValid(Specs[0]) Then Specs[0] := JS(P, 'name') + '@' + Specs[0];
    AddStr(Specs, '.');
  End;
  If Not DiffSideTgz(Specs[0], A, La) Then Exit;
  If Not DiffSideTgz(Specs[1], B, Lb) Then Exit;
  TgzFiles(A, Na, Da);
  TgzFiles(B, Nb, Db);
  SetLength(All, 0);
  For K := 0 To High(Na) Do AddStr(All, Na[K]);
  For K := 0 To High(Nb) Do
    If IndexStr(All, Nb[K]) < 0 Then AddStr(All, Nb[K]);
  SortStrArr(All, True);
  NameOnly := CfgBool('diff-name-only');
  For K := 0 To High(All) Do
  Begin
    I := IndexStr(Na, All[K]);
    J := IndexStr(Nb, All[K]);
    If (I >= 0) And (J >= 0) And (Da[I] = Db[J]) Then Continue;
    If (CfgList('diff-files') <> Nil) And (IndexStr(CfgList('diff-files'), All[K]) < 0) Then Continue;
    If NameOnly Then
    Begin
      StdOut(All[K]);
      Continue;
    End;
    If I < 0 Then UniDiff(All[K], '', Db[J])
    Else If J < 0 Then UniDiff(All[K], Da[I], '')
    Else UniDiff(All[K], Da[I], Db[J]);
  End;
End;

Function IIfS(C : Boolean; Const A, B : AnsiString) : AnsiString;
Begin
  If C Then Result := A Else Result := B;
End;

{ ---- commandes de compte et d'organisation (API du registre) ---- }

Function CmdRegList(Const Cmd : AnsiString; Const Args : TStrArr) : Boolean;
Var J, V : PJ; St, K : LongInt; Sub, Path, Pkg, Ind, Nl : AnsiString; P : PJ;
Begin
  Result := True;
  If Length(Args) > 0 Then Sub := Args[0] Else Sub := '';
  Path := '';
  If (Cmd = 'token') And ((Sub = 'list') Or (Sub = 'ls') Or (Sub = '')) Then Path := '-/npm/v1/tokens'
  Else If (Cmd = 'profile') And (Sub = 'get') Then Path := '-/npm/v1/user'
  Else If (Cmd = 'hook') And ((Sub = 'ls') Or (Sub = 'list')) Then Path := '-/npm/v1/hooks'
  Else If (Cmd = 'org') And ((Sub = 'ls') Or (Sub = 'list')) And (Length(Args) > 1) Then
    Path := '-/org/' + UrlEncode(ReplaceAll(Args[1], '@', '')) + '/user'
  Else If (Cmd = 'team') And ((Sub = 'ls') Or (Sub = 'list')) And (Length(Args) > 1) Then
  Begin
    If Pos(':', Args[1]) > 0 Then
      Path := '-/team/' + UrlEncode(ReplaceAll(Copy(Args[1], 1, Pos(':', Args[1]) - 1), '@', '')) + '/' +
        UrlEncode(Copy(Args[1], Pos(':', Args[1]) + 1, Length(Args[1]))) + '/user'
    Else Path := '-/org/' + UrlEncode(ReplaceAll(Args[1], '@', '')) + '/team';
  End
  Else If (Cmd = 'access') And (Sub = 'get') And (Length(Args) > 1) And (Args[1] = 'status') Then
  Begin
    If Length(Args) > 2 Then Pkg := Args[2]
    Else
    Begin
      P := JReadFile(PathJoin(LocalPrefix, 'package.json'), Ind, Nl);
      Pkg := JS(P, 'name');
    End;
    Path := '-/package/' + EscapePkgName(Pkg) + '/visibility';
  End
  Else If (Cmd = 'access') And (Sub = 'list') And (Length(Args) > 2) And (Args[1] = 'packages') Then
  Begin
    If StartsWith(Args[2], '@') Then Path := '-/org/' + UrlEncode(Copy(Args[2], 2, Length(Args[2]))) + '/package'
    Else Path := '-/user/' + UrlEncode(Args[2]) + '/package';
  End
  Else If (Cmd = 'access') And (Sub = 'list') And (Length(Args) > 2) And (Args[1] = 'collaborators') Then
    Path := '-/package/' + EscapePkgName(Args[2]) + '/collaborators';
  If Path = '' Then
  Begin
    If Sub = '' Then UsageError(Cmd, '')
    Else NpmFail('ENOTSUP', 'Zero Node.js: npm ' + Cmd + ' ' + Sub + ' is not available in this version.', 1);
    Exit;
  End;
  J := RegJson('GET', Path, '', St);
  If J = Nil Then Exit;
  If CfgBool('json') Then
  Begin
    StdOut(JStringify(J, '  '));
    Exit;
  End;
  If (Cmd = 'access') And (Sub = 'get') Then
  Begin
    If JBool(J, 'public') Then StdOut(Pkg + ': public') Else StdOut(Pkg + ': private');
    Exit;
  End;
  V := JGet(J, 'objects');
  If V = Nil Then V := J;
  If V^.K = JARR Then
  Begin
    For K := 0 To V^.N - 1 Do
      If V^.Vals[K]^.K = JSTR Then StdOut(V^.Vals[K]^.S)
      Else If Cmd = 'token' Then
        StdOut(Copy(JS(V^.Vals[K], 'key'), 1, 6) + ' ' + JS(V^.Vals[K], 'token') + ' ' + Copy(JS(V^.Vals[K], 'created'), 1, 10) +
          ' ' + IIfS(JBool(V^.Vals[K], 'readonly'), 'yes', 'no'))
      Else If Cmd = 'hook' Then
        StdOut(JS(V^.Vals[K], 'id') + ' ' + JS(V^.Vals[K], 'name') + ' ' + JS(V^.Vals[K], 'endpoint'))
      Else StdOut(JStringify(V^.Vals[K], ''));
  End
  Else If V^.K = JOBJ Then
    For K := 0 To V^.N - 1 Do StdOut(V^.Keys[K] + ': ' + JText(V^.Vals[K]));
End;

{ ==================================================================== }
{ Partie 17 - Programme principal : options globales et repartition     }
{ ==================================================================== }

{ ---- banc d'essai : NPM /BENCH (Zero Node.js) ----
  NPM /BENCH[:dossier] mesure NPM sans reseau. Partie interne (dans ce
  processus, donnees synthetiques toujours les memes) : SHA-512 des
  "integrity", SHA-1 et SHA-256, gzip de npm pack, gunzip de
  l'extraction, lecture et ecriture JSON d'un verrou de 300 paquets,
  choix des versions par semver. Partie commandes (NPM.EXE lance par
  lui-meme, sortie dans un fichier) : dans dossier\NPMBENCH (dossier :
  le repertoire courant par defaut, unite a noms longs), 16 paquets
  locaux sont crees puis empaquetes (npm pack), installes dans une
  application (npm install des fichiers .tgz), listes (npm ls --all,
  --json), reinstalles (npm ci) et verifies (npm install a jour). Pour
  chaque etape : le temps (ms) et une empreinte (FNV-1a sur 32 bits) du
  resultat, qui ne doit pas changer d'une version a l'autre de NPM.
  Sortie sur la console et sur COM1 ; NPMBENCH est efface a la fin.
  NPM /BENCH[:dossier] commande... chronometre seulement "npm commande..."
  lancee dans dossier (ex. NPM /BENCH:D:\EX ci --offline). }

{$IFDEF OS2PC}
{$OPTIMIZATION OFF}
{$ENDIF}

Const
  BN_PKGS = 16;

Var
  BnH : LongWord;
  BnTot : Int64;

Procedure BnSerial(Const S : AnsiString);
{$IFDEF OS2PC}
Var I, C : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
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
      mov eax,C
      out dx,al
    end;
  End;
{$ENDIF}
End;

Procedure BnOut(Const S : AnsiString);
Begin
  FrOut(1, S);
  BnSerial(S + #13#10);
End;

Procedure BnMix(Const S : AnsiString);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do BnH := (BnH Xor Ord(S[K])) * 16777619;
  BnH := (BnH Xor 255) * 16777619;
End;

Function BnHex(V : LongWord) : AnsiString;
Const D : Array[0..15] Of Char = '0123456789ABCDEF';
Var K : LongInt;
Begin
  SetLength(Result, 8);
  For K := 8 DownTo 1 Do
  Begin
    Result[K] := D[V And 15];
    V := V Shr 4;
  End;
End;

Procedure BnLine(Const Titre : AnsiString; T0 : Int64);
Var Ms : Int64;
Begin
  Ms := TickMs - T0;
  BnTot := BnTot + Ms;
  BnOut(PadR(Titre, 46) + PadL(IStr(Ms), 7) + ' ms  empreinte ' + BnHex(BnH));
End;

{ texte synthetique : des lignes de JavaScript, toujours les memes }
Function BnText(N, Seed : LongInt) : AnsiString;
Var B : TSBuf; X : LongWord; L : LongInt;
Begin
  SBInit(B);
  X := Seed;
  L := 0;
  While B.L < N Do
  Begin
    X := X * 1103515245 + 12345;
    Inc(L);
    SBAdd(B, 'function f' + IStr(L) + '(a, b) { return a * ' + IStr((X Shr 16) And 1023) +
      ' + b - ' + IStr((X Shr 8) And 255) + '; } // ligne ' + IStr(L) + ' module ' + IStr(Seed) + #10);
    If (X And 7) = 0 Then SBAdd(B, 'module.exports.f' + IStr(L) + ' = f' + IStr(L) + ';' + #10);
  End;
  Result := Copy(SBText(B), 1, N);
End;

{ verrou synthetique (lockfileVersion 3) de N paquets }
Function BnLock(N : LongInt) : AnsiString;
Var B : TSBuf; K, J : LongInt;
Begin
  SBInit(B);
  SBAdd(B, '{' + #10 + '  "name": "banc",' + #10 + '  "version": "1.0.0",' + #10 +
    '  "lockfileVersion": 3,' + #10 + '  "requires": true,' + #10 + '  "packages": {' + #10 +
    '    "": {' + #10 + '      "name": "banc",' + #10 + '      "version": "1.0.0",' + #10 +
    '      "dependencies": {' + #10);
  For K := 1 To 20 Do
  Begin
    SBAdd(B, '        "paquet-' + IStr(K) + '": "^' + IStr(K Mod 5) + '.' + IStr(K) + '.0"');
    If K < 20 Then SBAdd(B, ',');
    SBAdd(B, #10);
  End;
  SBAdd(B, '      }' + #10 + '    }');
  For K := 1 To N Do
  Begin
    SBAdd(B, ',' + #10 + '    "node_modules/paquet-' + IStr(K) + '": {' + #10);
    SBAdd(B, '      "version": "' + IStr(K Mod 5) + '.' + IStr(K) + '.' + IStr(K Mod 7) + '",' + #10);
    SBAdd(B, '      "resolved": "https://registry.npmjs.org/paquet-' + IStr(K) + '/-/paquet-' + IStr(K) + '-' +
      IStr(K Mod 5) + '.' + IStr(K) + '.' + IStr(K Mod 7) + '.tgz",' + #10);
    SBAdd(B, '      "integrity": "' + SriSha512(IStr(K)) + '",' + #10);
    If (K Mod 3) = 0 Then SBAdd(B, '      "dev": true,' + #10);
    SBAdd(B, '      "license": "MIT",' + #10);
    SBAdd(B, '      "dependencies": {' + #10);
    For J := 1 To 1 + (K Mod 4) Do
    Begin
      SBAdd(B, '        "paquet-' + IStr((K * 7 + J) Mod N + 1) + '": "~' + IStr(J) + '.' + IStr(K Mod 9) + '.0"');
      If J < 1 + (K Mod 4) Then SBAdd(B, ',');
      SBAdd(B, #10);
    End;
    SBAdd(B, '      },' + #10 + '      "engines": {' + #10 + '        "node": ">=0.' + IStr(K Mod 12) +
      '"' + #10 + '      }' + #10 + '    }');
  End;
  SBAdd(B, #10 + '  }' + #10 + '}' + #10);
  Result := SBText(B);
End;

Procedure BnInternal;
Var D, G, U, J, S : AnsiString; K, R : LongInt; T0 : Int64; Ok : Boolean; P : PJ;
    Vers : TStrArr; Rng : TStrArr;
Begin
  D := BnText(1048576, 1);
  { SHA-512 (integrity de chaque archive) }
  BnH := 2166136261;
  T0 := TickMs;
  For K := 1 To 4 Do BnMix(SriSha512(D));
  BnLine('SHA-512 (integrity), 1 Mo x 4', T0);
  { SHA-1 et SHA-256 (shasum, cache) }
  BnH := 2166136261;
  T0 := TickMs;
  For K := 1 To 2 Do
  Begin
    BnMix(HexStr(Sha1Of(D)));
    BnMix(HexStr(Sha256Of(D)));
  End;
  BnLine('SHA-1 et SHA-256, 1 Mo x 2', T0);
  { gzip (npm pack) }
  S := Copy(D, 1, 262144);
  BnH := 2166136261;
  T0 := TickMs;
  G := '';
  For K := 1 To 2 Do
  Begin
    G := GzipStr(S);
    BnMix(G);
  End;
  BnLine('gzip niveau 9 (npm pack), 256 Ko x 2', T0);
  { gunzip (extraction des archives) }
  BnH := 2166136261;
  T0 := TickMs;
  For K := 1 To 10 Do
  Begin
    U := GunzipStr(G, Ok);
    If Not Ok Then U := 'erreur';
    BnMix(U);
  End;
  BnLine('gunzip (extraction), 256 Ko x 10', T0);
  { JSON : verrou de 300 paquets lu puis ecrit }
  J := BnLock(300);
  BnH := 2166136261;
  T0 := TickMs;
  For K := 1 To 5 Do
  Begin
    P := JParse(J);
    If P = Nil Then BnMix('erreur') Else BnMix(JStringify(P, '  '));
    JFree(P);
  End;
  BnLine('JSON : verrou de 300 paquets, lu et ecrit x 5', T0);
  { semver : choix d'une version (npm-pick-manifest) }
  SetLength(Vers, 0);
  For K := 0 To 299 Do
  Begin
    AddStr(Vers, IStr(K Div 60) + '.' + IStr((K Div 6) Mod 10) + '.' + IStr(K Mod 6));
    If (K Mod 25) = 0 Then AddStr(Vers, IStr(K Div 60) + '.' + IStr((K Div 6) Mod 10) + '.' + IStr(K Mod 6) + '-beta.' + IStr(K Mod 4));
  End;
  SetLength(Rng, 0);
  AddStr(Rng, '^1.2.3'); AddStr(Rng, '~2.3'); AddStr(Rng, '>=1.0.0 <2.0.0 || ^3.1.0'); AddStr(Rng, '1.x');
  AddStr(Rng, '*'); AddStr(Rng, '1.2.3 - 2.3.4'); AddStr(Rng, '^0.4.2'); AddStr(Rng, '~4.9.1');
  AddStr(Rng, '>3.5.5'); AddStr(Rng, '<=2.0.0'); AddStr(Rng, '^4.0.0-beta.0'); AddStr(Rng, '2 || 3 || 4');
  AddStr(Rng, '>=0.1.0 <0.9.0'); AddStr(Rng, '^3.0.0'); AddStr(Rng, '0.x || >=4.5'); AddStr(Rng, '~1.0.0');
  BnH := 2166136261;
  T0 := TickMs;
  For R := 1 To 2 Do
    For K := 0 To High(Rng) Do BnMix(MaxSatisfying(Vers, Rng[K]));
  BnLine('semver : 312 versions, 16 intervalles x 2', T0);
End;

{ lance NPM.EXE (ce programme) avec Args dans Cwd ; sortie standard et
  d'erreur dans OutFile ('' : console) ; rend le code de sortie }
Function BnRun(Const Args : TStrArr; Const Cwd, OutFile : AnsiString) : LongInt;
{$IFDEF OS2PC}
Var PInfo : Array[0..3] Of LongInt; SInfo : Array[0..16] Of LongInt;
    Code, H, Ok, K : LongInt; Line : AnsiString;
Begin
  Result := -1;
  Line := QuoteArg(ExePath);
  For K := 0 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
  If Length(Line) > 255 Then Line := Copy(Line, 1, 255);
  FillChar(PInfo, SizeOf(PInfo), 0);
  FillChar(SInfo, SizeOf(SInfo), 0);
  SInfo[0] := 68;
  H := -1;
  If OutFile <> '' Then
  Begin
    H := KCreateFile(ZStr(OutFile), LongInt($40000000), 0, 0, 2, $80, 0);
    If H <> -1 Then
    Begin
      KSetStdHandle(-11, H);
      KSetStdHandle(-12, H);
    End;
  End;
  Ok := KCreateProcess(0, ZStr(Line), 0, 0, 1, 0, 0, ZStr(Cwd), LongInt(@SInfo[0]), LongInt(@PInfo[0]));
  If Ok <> 0 Then
  Begin
    KWaitForSingleObject(PInfo[0], -1);
    Code := 0;
    KGetExitCodeProcess(PInfo[0], LongInt(@Code));
    KCloseHandle(PInfo[0]);
    Result := Code;
  End;
  If H <> -1 Then
  Begin
    KSetStdHandle(-12, 0);
    KSetStdHandle(-11, 0);
    KCloseHandle(H);
  End;
End;
{$ELSE}
Var Pid, St, Fd, K : LongInt; Av, Ev : PPChar; A : TStrArr;
Begin
  Result := 127;
  SetLength(A, Length(Args) + 1);
  A[0] := ExePath;
  For K := 0 To High(Args) Do A[K + 1] := Args[K];
  Av := MakeArgv(A);
  Ev := MakeArgv(EnvList);
  Pid := fpFork;
  If Pid = 0 Then
  Begin
    fpChdir(Cwd);
    If OutFile <> '' Then
    Begin
      Fd := fpOpen(OutFile, O_WRONLY Or O_CREAT Or O_TRUNC, 420);
      If Fd >= 0 Then
      Begin
        fpDup2(Fd, 1);
        fpDup2(Fd, 2);
        fpClose(Fd);
      End;
    End;
    fpExecve(PChar(ExePath), Av, Ev);
    fpExit(127);
  End;
  If Pid < 0 Then Exit;
  St := 0;
  fpWaitPid(Pid, St, 0);
  If WIFEXITED(St) Then Result := WEXITSTATUS(St)
  Else Result := 128 + (St And $7F);
End;
{$ENDIF}

Function BnArgs(Const S : AnsiString) : TStrArr;
Begin
  Result := SplitWords(S);
End;

{ empreinte d'une sortie : lignes sans les durees ("added 16 packages in
  2s", "up to date ... in 90ms") }
Procedure BnMixOut(Const F : AnsiString);
Var T, L : AnsiString; Lines : TStrArr; K : LongInt;
Begin
  If Not FileRead(F, T) Then
  Begin
    BnMix('absent');
    Exit;
  End;
  Lines := SplitStr(T, #10);
  For K := 0 To High(Lines) Do
  Begin
    L := Lines[K];
    If (L <> '') And (L[Length(L)] = #13) Then SetLength(L, Length(L) - 1);
    If StartsWith(L, 'added ') Or StartsWith(L, 'up to date') Or StartsWith(L, 'removed ') Or
      StartsWith(L, 'changed ') Then L := Copy(L, 1, Pos(' in ', L));
    BnMix(L);
  End;
End;

Procedure BnMixFile(Const F : AnsiString);
Var T : AnsiString;
Begin
  If FileRead(F, T) Then BnMix(T) Else BnMix('absent');
End;

Procedure BnCommands(Const Base : AnsiString);
Var Root, Src, App, Cache, Opt, Pk, Ver, Deps, Js, OutF : AnsiString; K, F, Rc : LongInt; T0 : Int64;
Begin
  Root := PathJoin(Base, 'NPMBENCH');
  RemoveTree(Root);
  Src := PathJoin(Root, 'src');
  App := PathJoin(Root, 'app');
  Cache := PathJoin(Root, 'cache');
  OutF := PathJoin(Root, 'sortie.txt');
  If Not MakeDirs(App) Or Not FileWrite(PathJoin(Root, 'essai.tmp'), 'x') Then
  Begin
    BnOut('NPM /BENCH : impossible d''ecrire dans ' + Root + ' (unite a noms longs ?)');
    ExitCodeV := 1;
    Exit;
  End;
  Opt := ' --offline --no-audit --no-fund --no-update-notifier --cache=' + Cache;
  { paquets locaux : pkN depend de pk(N-1) (^1.N-1.0, place a la racine) }
  Deps := '';
  For K := 1 To BN_PKGS Do
  Begin
    Pk := PathJoin(Src, 'pk' + IStr(K));
    Ver := '1.' + IStr(K) + '.0';
    MakeDirs(PathJoin(Pk, 'lib'));
    Js := '{' + #10 + '  "name": "pk' + IStr(K) + '",' + #10 + '  "version": "' + Ver + '",' + #10 +
      '  "description": "paquet du banc d''essai ' + IStr(K) + '",' + #10 +
      '  "main": "lib/index.js",' + #10 + '  "license": "MIT"';
    If K > 1 Then
      Js := Js + ',' + #10 + '  "dependencies": {' + #10 + '    "pk' + IStr(K - 1) + '": "^1.' +
        IStr(K - 1) + '.0"' + #10 + '  }';
    Js := Js + #10 + '}' + #10;
    FileWrite(PathJoin(Pk, 'package.json'), Js);
    For F := 1 To 4 Do FileWrite(PathJoin(PathJoin(Pk, 'lib'), 'm' + IStr(F) + '.js'), BnText(6000 + F * 1500, K * 10 + F));
    FileWrite(PathJoin(PathJoin(Pk, 'lib'), 'index.js'), 'module.exports = require(''./m1'');' + #10);
    FileWrite(PathJoin(Pk, 'README.md'), '# pk' + IStr(K) + #10 + #10 + BnText(2000, K) + #10);
    If K > 1 Then Deps := Deps + ',' + #10;
    Deps := Deps + '    "pk' + IStr(K) + '": "file:../src/pk' + IStr(K) + '-' + Ver + '.tgz"';
  End;
  FileWrite(PathJoin(App, 'package.json'), '{' + #10 + '  "name": "app",' + #10 + '  "version": "1.0.0",' + #10 +
    '  "license": "ISC",' + #10 + '  "dependencies": {' + #10 + Deps + #10 + '  }' + #10 + '}' + #10);
  { npm pack }
  BnH := 2166136261;
  Rc := 0;
  T0 := TickMs;
  For K := 1 To BN_PKGS Do
  Begin
    Rc := Rc + BnRun(BnArgs('pack ./pk' + IStr(K) + Opt), Src, OutF);
    BnMixOut(OutF);
  End;
  BnLine('npm pack (16 paquets), code ' + IStr(Rc), T0);
  { empreinte des archives elles-memes (hors temps) }
  For K := 1 To BN_PKGS Do BnMixFile(PathJoin(Src, 'pk' + IStr(K) + '-1.' + IStr(K) + '.0.tgz'));
  BnOut(PadR('  archives .tgz', 46) + '           empreinte ' + BnHex(BnH));
  { npm install des archives }
  BnH := 2166136261;
  T0 := TickMs;
  Rc := BnRun(BnArgs('install' + Opt), App, OutF);
  BnMixOut(OutF);
  BnMixFile(PathJoin(App, 'package-lock.json'));
  BnMixFile(PathJoin(PathJoin(App, 'node_modules'), '.package-lock.json'));
  BnMixFile(PathJoin(PathJoin(PathJoin(PathJoin(App, 'node_modules'), 'pk7'), 'lib'), 'm3.js'));
  BnLine('npm install (16 archives .tgz), code ' + IStr(Rc), T0);
  { npm ls }
  BnH := 2166136261;
  T0 := TickMs;
  Rc := BnRun(BnArgs('ls --all' + Opt), App, OutF);
  BnMixOut(OutF);
  Rc := Rc + BnRun(BnArgs('ls --all --json --long' + Opt), App, OutF);
  BnMixOut(OutF);
  BnLine('npm ls --all et --all --json --long, code ' + IStr(Rc), T0);
  { npm ci }
  BnH := 2166136261;
  T0 := TickMs;
  Rc := BnRun(BnArgs('ci' + Opt), App, OutF);
  BnMixOut(OutF);
  BnMixFile(PathJoin(PathJoin(App, 'node_modules'), '.package-lock.json'));
  BnLine('npm ci, code ' + IStr(Rc), T0);
  { npm install a jour }
  BnH := 2166136261;
  T0 := TickMs;
  Rc := BnRun(BnArgs('install' + Opt), App, OutF);
  BnMixOut(OutF);
  BnLine('npm install (a jour), code ' + IStr(Rc), T0);
  RemoveTree(Root);
End;

Procedure RunBench(Const Args : TStrArr);
Var Base, A : AnsiString; Rest : TStrArr; K, Rc : LongInt; T0 : Int64;
Begin
  A := Args[0];
  Base := '';
  If (Length(A) > 7) And (A[7] = ':') Then Base := Copy(A, 8, Length(A));
  If Base = '' Then Base := GetCwd Else Base := PathResolve(GetCwd, Base);
  SetLength(Rest, 0);
  For K := 1 To High(Args) Do AddStr(Rest, Args[K]);
  If Length(Rest) > 0 Then
  Begin
    { chronometre d'une commande npm }
    T0 := TickMs;
    Rc := BnRun(Rest, Base, '');
    BnOut('NPM /BENCH : npm ' + JoinStr(Rest, ' ') + ' : ' + IStr(TickMs - T0) + ' ms, code ' + IStr(Rc));
    ExitCodeV := Rc;
    Exit;
  End;
  BnOut('NPM /BENCH - Zero Node.js ' + ZERO_VERSION + ' (npm ' + NPM_VERSION + ')');
  BnOut('dossier : ' + PathJoin(Base, 'NPMBENCH'));
  BnTot := 0;
  T0 := TickMs;
  BnInternal;
  BnOut(PadR('Partie interne', 46) + PadL(IStr(TickMs - T0), 7) + ' ms');
  T0 := TickMs;
  BnCommands(Base);
  BnOut(PadR('Commandes npm', 46) + PadL(IStr(TickMs - T0), 7) + ' ms');
  BnOut(PadR('Total', 46) + PadL(IStr(BnTot), 7) + ' ms');
End;

{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Procedure ZeroVersion;
Begin
  FrOutLn('Zero Node.js ' + ZERO_VERSION + ' pour OS2-Zero - compatible Node.js ' + NODE_VERSION + ' (npm ' + NPM_VERSION + ')');
  FrOutLn('Ce npm est compatible avec celui de Node.js : un projet Node.js');
  FrOutLn('s''utilise sans changement. Il peut toutefois comporter quelques');
  FrOutLn('ajouts ou diff'#130'rences par rapport '#133' l''original.');
End;

Function WithoutDashes(Const A : TStrArr) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(A) Do
    If A[K] <> '--' Then AddStr(Result, A[K]);
End;

Procedure Dispatch(Const Cmd : AnsiString; Const Rest : TStrArr);
Var A, B : TStrArr; K : LongInt;
Begin
  A := WithoutDashes(Rest);
  If (Cmd = 'install') Then DoInstall(A, M_INSTALL)
  Else If Cmd = 'ci' Then DoInstall(A, M_CI)
  Else If Cmd = 'uninstall' Then
  Begin
    If Length(A) = 0 Then
    Begin
      If CfgBool('global') Then UsageError('uninstall', '')
      Else DoInstall(A, M_UNINSTALL);
    End
    Else DoInstall(A, M_UNINSTALL);
  End
  Else If Cmd = 'update' Then DoInstall(A, M_UPDATE)
  Else If Cmd = 'prune' Then DoInstall(A, M_PRUNE)
  Else If Cmd = 'dedupe' Then CmdDedupe(CfgBool('dry-run'))
  Else If Cmd = 'find-dupes' Then CmdDedupe(True)
  Else If (Cmd = 'install-test') Or (Cmd = 'install-ci-test') Then
  Begin
    If Cmd = 'install-test' Then DoInstall(A, M_INSTALL) Else DoInstall(A, M_CI);
    If ExitCodeV = 0 Then
    Begin
      SetLength(B, 0);
      CmdRunScript(B, 'test');
    End;
  End
  Else If Cmd = 'ls' Then CmdLs(A, CfgBool('long'))
  Else If Cmd = 'll' Then CmdLs(A, True)
  Else If Cmd = 'outdated' Then CmdOutdated(A)
  Else If Cmd = 'explain' Then CmdExplain(A)
  Else If Cmd = 'fund' Then CmdFund(A)
  Else If Cmd = 'audit' Then CmdAudit(A)
  Else If Cmd = 'rebuild' Then CmdRebuild(A)
  Else If Cmd = 'link' Then CmdLink(A)
  Else If Cmd = 'shrinkwrap' Then CmdShrinkwrap
  Else If Cmd = 'run-script' Then CmdRunScript(Rest, '')
  Else If (Cmd = 'test') Or (Cmd = 'start') Or (Cmd = 'stop') Or (Cmd = 'restart') Then CmdRunScript(Rest, Cmd)
  Else If Cmd = 'exec' Then CmdExec(Rest)
  Else If Cmd = 'init' Then CmdInit(A)
  Else If Cmd = 'view' Then CmdView(A)
  Else If Cmd = 'pack' Then CmdPack(A)
  Else If Cmd = 'publish' Then CmdPublish(A)
  Else If Cmd = 'unpublish' Then CmdUnpublish(A)
  Else If Cmd = 'deprecate' Then CmdDeprecate(A)
  Else If Cmd = 'dist-tag' Then CmdDistTag(A)
  Else If Cmd = 'owner' Then CmdOwner(A)
  Else If (Cmd = 'star') Or (Cmd = 'unstar') Or (Cmd = 'stars') Then CmdStars(A, Cmd)
  Else If Cmd = 'whoami' Then CmdWhoami
  Else If Cmd = 'ping' Then CmdPing
  Else If (Cmd = 'login') Or (Cmd = 'adduser') Then CmdLogin
  Else If Cmd = 'logout' Then CmdLogout
  Else If Cmd = 'search' Then CmdSearch(A)
  Else If Cmd = 'config' Then CmdConfig(A)
  Else If (Cmd = 'set') And (Length(A) = 0) Then UsageError('set', '')
  Else If (Cmd = 'get') Or (Cmd = 'set') Then
  Begin
    SetLength(B, 0);
    AddStr(B, Cmd);
    For K := 0 To High(A) Do AddStr(B, A[K]);
    If (Cmd = 'get') And (Length(A) = 0) Then
    Begin
      B[0] := 'list';
    End;
    CmdConfig(B);
  End
  Else If Cmd = 'cache' Then CmdCache(A)
  Else If Cmd = 'version' Then CmdVersion(A)
  Else If Cmd = 'pkg' Then CmdPkg(A)
  Else If (Cmd = 'docs') Or (Cmd = 'bugs') Or (Cmd = 'repo') Then CmdDocs(A, Cmd)
  Else If Cmd = 'prefix' Then CmdPrefix
  Else If Cmd = 'root' Then CmdRoot
  Else If Cmd = 'doctor' Then CmdDoctor(A)
  Else If Cmd = 'completion' Then CmdCompletion(A)
  Else If Cmd = 'edit' Then CmdEdit(A)
  Else If Cmd = 'explore' Then CmdExplore(A)
  Else If Cmd = 'query' Then CmdQuery(A)
  Else If Cmd = 'sbom' Then CmdSbom
  Else If Cmd = 'diff' Then CmdDiff(A)
  Else If Cmd = 'help' Then CmdHelp(A)
  Else If Cmd = 'help-search' Then CmdHelpSearch(A)
  Else If (Cmd = 'access') Or (Cmd = 'token') Or (Cmd = 'profile') Or (Cmd = 'hook') Or (Cmd = 'org') Or
          (Cmd = 'team') Then CmdRegList(Cmd, A)
  Else UsageError(Cmd, '');
End;

Var
  MainArgs, Rest : TStrArr;
  MainCmd, Raw : AnsiString;
  MK : LongInt;

Begin
  InitPlatform;
  {$IFDEF OS2PC}
  ConnSock := -1;
  {$ENDIF}
  ExitCodeV := 0;
  MainArgs := ProgramArgs;
  { NPM /BENCH (Zero Node.js) : banc d'essai, voir RunBench }
  If (Length(MainArgs) > 0) And StartsWith(UpperS(MainArgs[0]), '/BENCH') Then
  Begin
    RunBench(MainArgs);
    Halt(ExitCodeV);
  End;
  LoadConfig(MainArgs);
  If CfgBool('zero-version') Then
  Begin
    ZeroVersion;
    Halt(0);
  End;
  { comme npm : --version (ligne de commande) l'emporte sur la commande }
  If CfgBool('version') Then
  Begin
    If CfgBool('json') Then StdOut(JQuote(NPM_VERSION)) Else StdOut(NPM_VERSION);
    Halt(0);
  End;
  If Length(Positional) = 0 Then
  Begin
    If CfgBool('usage') Then
    Begin
      CompatMessage;
      StdOut('');
      TopUsage(CfgBool('long'));
      Halt(0);
    End;
    TopUsage(CfgBool('long'));
    Halt(1);
  End;
  Raw := Positional[0];
  MainCmd := DerefCmd(Raw);
  SetLength(Rest, 0);
  For MK := 1 To High(Positional) Do AddStr(Rest, Positional[MK]);
  DebugAdd('verbose', 'title npm ' + JoinStr(Positional, ' '));
  DebugAdd('verbose', 'argv ' + JoinStr(MainArgs, ' '));
  If MainCmd = '' Then
  Begin
    StdOut('Unknown command: "' + Raw + '"');
    StdOut('');
    StdOut('To see a list of supported npm commands, run:');
    StdOut('  npm help');
    ExitCodeV := 1;
  End
  Else If CfgBool('usage') And (MainCmd <> 'help') Then
  Begin
    If MainCmd = 'help' Then CompatMessage;
    StdOut(CmdUsage(MainCmd));
  End
  Else
  Begin
    NpmCmdName := MainCmd;
    Dispatch(MainCmd, Rest);
  End;
  {$IFDEF OS2PC}
  If ConnSock >= 0 Then ConnDrop;
  {$ENDIF}
  DebugAdd('verbose', 'exit ' + IStr(ExitCodeV));
  If ExitCodeV = 0 Then DebugAdd('info', 'ok');
  WriteDebugLog;
  Halt(ExitCodeV);
End.
