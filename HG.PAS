{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: HG - Zero Hg, la commande hg d'OS2-Zero : clone de
  Mercurial (init, clone, add, remove, status, commit, log, diff, update,
  cat, manifest, branch, tag, heads, summary, pull, push, serve...).
}

{ HG.EXE est un programme console (CMD.EXE, Bash, Fenetre OS/2, plein
  ecran, session SSH) qui reprend la commande hg de Mercurial : memes
  sous-commandes et alias (st, ci, up, co, rm, id, sum...), memes options
  principales, memes sorties en anglais (hg status, hg log, hg diff, hg
  summary... : utilisables par les scripts) et memes codes de retour (0 ;
  1 pour "nothing changed", "no changes found", fichiers non resolus ;
  255 pour "abort:"). L'aide (hg help, hg commande --help, hg /?) est
  propre a Zero Hg et en francais.

  Demande 301 : "creer les deux commandes cvs (CVS.PAS) et hg (HG.PAS)
  etant des clones des commandes cvs et Mercurial", en lien avec
  l'application Migration de VCS (demande 300).

  Organisation du source (un seul fichier, sans unite ni inclusion)
  -----------------------------------------------------------------
    Partie 1 a 6  plate-forme (noyau d'OS2-Zero ou Linux), outils,
                  empreintes (SHA-1), inflate (zlib), reseau (TCP),
                  differences (Myers), diff unifie, fusion a trois voies :
                  reprises de SVN.PAS (Zero SVN) ;
    Partie 7      dates de Mercurial, messages, configuration (hgrc) ;
    Partie 8      revlog (format 1) : index, morceaux, chaines de deltas,
                  deltas binaires (bdiff), nodeid ;
    Partie 9      depot : requires, store (noms encodes, fncache),
                  changelog, manifests, branches, etiquettes, revisions ;
    Partie 10     copie de travail : dirstate (format 1), .hgignore
                  (expressions rationnelles et glob), etat des fichiers ;
    Partie 11     options, affichage des changesets et des differences ;
    Partie 12     commandes locales ;
    Partie 13     echanges : clone, pull, push, incoming, outgoing (depots
                  locaux), clone et pull http:// (protocole 1 de
                  Mercurial : capabilities, heads, known, getbundle,
                  changegroup 1), hg serve (serveur HTTP en lecture) ;
    Partie 14     aide ; Partie 15 programme principal.

  Format du depot
  ---------------
  Celui de Mercurial : .hg\requires (dotencode, fncache, generaldelta,
  revlogv1, store), .hg\store\00changelog.i, 00manifest.i, data\*.i (noms
  encodes comme Mercurial : majuscule -> _minuscule, ~2e pour un point
  initial...), fncache, .hg\dirstate, .hg\branch, .hg\hgrc, .hgtags,
  .hg\localtags. Le nodeid d'une revision est le SHA-1 de ses parents et
  de son texte, comme Mercurial : un changeset a le meme identifiant dans
  Zero Hg et dans Mercurial. Zero Hg ecrit des revlogs inline, avec des
  deltas binaires non compresses (morceaux 'u') ; il lit les morceaux
  compresses par zlib ('x') de Mercurial. Essais sous Linux : le
  Mercurial d'origine lit, verifie (hg verify) et modifie un depot de
  Zero Hg, et Zero Hg lit un depot cree par Mercurial avec
  --config format.revlog-compression=zlib.

  Limites
  -------
  Pas de compression zstd (format par defaut des Mercurial recents : un
  tel depot est refuse avec un message), pas de dirstate-v2, pas de
  bundle2, pas de push par HTTP ni par SSH, pas d'extensions, pas de
  revsets (seulement N, A:B, tip, ., null, etiquette, branche, prefixe
  hexadecimal), pas de signets (bookmarks), pas de phases (tout est
  public), pas de suivi des copies et renommages.

  Se compile avec OS2PC (os2pc -Q HG.PAS HG.EXE) et avec Free Pascal sous
  Linux (fpc -Mobjfpc HG.PAS) pour les essais contre le vrai Mercurial.
}

Program Hg;

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-,Q-}
{$M 8388608}

{$IFNDEF OS2PC}
Uses BaseUnix, Unix, UnixUtil, TermIO, Strings, Sockets, NetDB;
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Couche systeme (OS2-Zero : noyau Win32 ; Linux : BaseUnix)  }
{ ==================================================================== }

Const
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
Function ZStr(S : AnsiString) : PtrInt;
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

Procedure OutRaw(Fd : LongInt; S : AnsiString);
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

Function FileRead(Path : AnsiString; Var Data : AnsiString) : Boolean;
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

Function FileWrite(Path, Data : AnsiString) : Boolean;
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
Function PathKind(Path : AnsiString) : LongInt;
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

Function FileExists(Path : AnsiString) : Boolean;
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

Function DirExists(Path : AnsiString) : Boolean;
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

Function PathExists(Path : AnsiString) : Boolean;
Begin
  Result := PathKind(Path) <> 0;
End;

Function MakeDir(Path : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KCreateDirectory(ZStr(Path), 0) <> 0;
{$ELSE}
  Result := fpMkdir(Path, 493) = 0;
{$ENDIF}
End;

Function RemoveFile(Path : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  KSetFileAttributes(ZStr(Path), $80);
  Result := KDeleteFile(ZStr(Path)) <> 0;
{$ELSE}
  Result := fpUnlink(Path) = 0;
{$ENDIF}
End;

Function RemoveDir(Path : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KRemoveDirectory(ZStr(Path)) <> 0;
{$ELSE}
  Result := fpRmdir(Path) = 0;
{$ENDIF}
End;

Function RenamePath(A, B : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KMoveFile(ZStr(A), ZStr(B)) <> 0;
{$ELSE}
  Result := fpRename(A, B) = 0;
{$ENDIF}
End;

{ contenu d'un repertoire (sans . ni ..) ; Kinds : 1 fichier, 2 repertoire,
  3 lien }
Function ListDir(Path : AnsiString; Var Names : TStrArr; Var Kinds : TIntArr) : Boolean;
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

{ egalite sans tenir compte de la casse (ASCII) }
Function SameNoCase(A, B : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  If Length(A) <> Length(B) Then Exit;
  For K := 1 To Length(A) Do
    If UpCase(A[K]) <> UpCase(B[K]) Then Exit;
  Result := True;
End;

{ OS2-Zero : nom exact sur le disque (casse comprise) d'un chemin absolu
  'X:\a\b' ; comme APR_FILEPATH_TRUENAME de svn sous Windows. Les fichiers
  de la copie de travail sont retrouves meme si on tape 'src\bonjour.pas'
  pour 'src\BONJOUR.PAS'. Les composants qui n'existent pas restent tels
  quels. Sous Linux : chemin inchange. }
Function TrueName(P : AnsiString) : AnsiString;
{$IFDEF OS2PC}
Var Fd : TFindData; H, I, J : LongInt; Cur, Comp, Nm : AnsiString; Found : Boolean;
{$ENDIF}
Begin
  Result := P;
{$IFDEF OS2PC}
  If (Length(P) < 3) Or (P[2] <> ':') Or (P[3] <> '\') Then Exit;
  Cur := UpCase(P[1]) + ':\';
  I := 4;
  Found := True;
  While I <= Length(P) Do
  Begin
    J := I;
    While (J <= Length(P)) And (P[J] <> '\') Do Inc(J);
    Comp := Copy(P, I, J - I);
    If Found And (Comp <> '') And (Comp <> '.') And (Comp <> '..') And
      (Pos('*', Comp) = 0) And (Pos('?', Comp) = 0) Then
    Begin
      FillChar(Fd, SizeOf(Fd), 0);
      H := KFindFirst(ZStr(Cur + Comp), LongInt(@Fd));
      If H <> -1 Then
      Begin
        KFindClose(H);
        Nm := FromZ(LongInt(@Fd.Name[0]));
        If (Nm <> '') And SameNoCase(Nm, Comp) Then
          Comp := Nm;
      End
      Else Found := False;
    End;
    Cur := Cur + Comp;
    If J <= Length(P) Then Cur := Cur + '\';
    I := J + 1;
  End;
  Result := Cur;
{$ENDIF}
End;

Function GetCwd : AnsiString;
{$IFDEF OS2PC}
Var Buf : Array[0..511] Of Char;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  Buf[0] := #0;
  KGetCurrentDirectory(500, LongInt(@Buf[0]));
  Result := TrueName(FromZ(LongInt(@Buf[0])));
{$ELSE}
  Result := fpGetCwd;
{$ENDIF}
End;

Function SetCwd(P : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := KSetCurrentDirectory(ZStr(P)) <> 0;
{$ELSE}
  Result := fpChdir(P) = 0;
{$ENDIF}
End;

{ lien symbolique (Linux) ; OS2-Zero n'en a pas : False }
Function MakeSymlink(Target, Link : AnsiString) : Boolean;
Begin
{$IFDEF OS2PC}
  Result := False;
{$ELSE}
  Result := fpSymlink(PChar(Target), PChar(Link)) = 0;
{$ENDIF}
End;

Function ReadLinkTarget(Link : AnsiString) : AnsiString;
Begin
{$IFDEF OS2PC}
  Result := '';
{$ELSE}
  Result := fpReadLink(Link);
{$ENDIF}
End;

Procedure MakeExecutable(Path : AnsiString);
{$IFNDEF OS2PC}
Var St : Stat;
{$ENDIF}
Begin
{$IFNDEF OS2PC}
  If fpStat(Path, St) = 0 Then fpChmod(Path, (St.st_mode And 4095) Or 73);
{$ENDIF}
End;

Function IsExecutableFile(Path : AnsiString) : Boolean;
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

Function GetEnvVar(Name : AnsiString) : AnsiString;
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

Function HasEnvVar(Name : AnsiString) : Boolean;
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
Procedure SetEnvVar(Name, Value : AnsiString);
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
Function WhichProg(Name : AnsiString) : AnsiString; Forward;

Function SpawnWait(Const Args : TStrArr; Cwd, OutFile, InFile : AnsiString) : LongInt;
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
Function WhichProg(Name : AnsiString) : AnsiString;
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
Function RunCmdLine(Cmd, Cwd, OutFile : AnsiString) : LongInt;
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
Function QuoteArg(S : AnsiString) : AnsiString;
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
Function RunShell(Shell, Cmd, Cwd : AnsiString) : LongInt;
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
Function RunProg(Prog : AnsiString; Const Args : TStrArr; Cwd, OutFile : AnsiString) : LongInt;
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

{$IFDEF OS2PC}
Function KbdCharIn(PKey, Wait, H : LongInt) : LongInt; External 'KBDCALLS';
{$ENDIF}

{ taille et date de modification d'un fichier (secondes ; 0 : inconnu) }
Function FileStamp(Path : AnsiString; Var Size, MTime : Int64) : Boolean;
{$IFDEF OS2PC}
Var Fd : TFindData; H, D, T : LongInt;
{$ELSE}
Var St : Stat;
{$ENDIF}
Begin
  Result := False;
  Size := -1; MTime := 0;
{$IFDEF OS2PC}
  FillChar(Fd, SizeOf(Fd), 0);
  H := KFindFirst(ZStr(Path), LongInt(@Fd));
  If H = -1 Then Exit;
  KFindClose(H);
  If (Fd.Attr And $10) <> 0 Then Exit;
  Size := Int64(LongWord(Fd.SizeLo)) + Int64(LongWord(Fd.SizeHi)) * 4294967296;
  If LongWord(Fd.T6) = $5432534F Then
  Begin
    { OS2-Zero : le noyau rend la date et l'heure DOS dans le mot bas
      (marque 'OS2T' dans le mot haut) ; secondes depuis 1601 comme un
      FILETIME, pour garder un seul calcul ensuite }
    D := (LongWord(Fd.T5) Shr 16) And $FFFF;
    T := LongWord(Fd.T5) And $FFFF;
    MTime := Int64(DaysFromCivil(1980 + (D Shr 9), (D Shr 5) And 15, D And 31)) * 86400 +
      (T Shr 11) * 3600 + ((T Shr 5) And 63) * 60 + (T And 31) * 2 + 11644473600;
  End
  Else
    MTime := (Int64(LongWord(Fd.T6)) * 4294967296 + Int64(LongWord(Fd.T5))) Div 10000000;
{$ELSE}
  If fpStat(Path, St) <> 0 Then Exit;
  If (St.st_mode And S_IFMT) = S_IFDIR Then Exit;
  Size := St.st_size;
  MTime := St.st_mtime;
{$ENDIF}
  Result := True;
End;

{ lit une ligne au clavier sans l'afficher (mot de passe) }
Function ReadSecretLine(Var S : AnsiString) : Boolean;
{$IFDEF OS2PC}
Var K : Array[0..9] Of Byte; C : LongInt;
{$ELSE}
Var T, T0 : TermIos;
{$ENDIF}
Begin
  S := '';
{$IFDEF OS2PC}
  If Not StdInIsTTY Then
  Begin
    Result := ReadStdLine(S);
    Exit;
  End;
  Repeat
    FillChar(K, 10, 0);
    KbdCharIn(LongInt(@K), 0, 0);
    C := K[0];
    If (C = 8) And (S <> '') Then SetLength(S, Length(S) - 1)
    Else If C = 27 Then
    Begin
      Result := False;
      OutRaw(2, #10);
      Exit;
    End
    Else If C >= 32 Then S := S + Chr(C);
  Until (C = 13) Or (C = 10);
  OutRaw(2, #10);
  Result := True;
{$ELSE}
  If TCGetAttr(0, T0) = 0 Then
  Begin
    T := T0;
    T.c_lflag := T.c_lflag And Not ECHO;
    TCSetAttr(0, TCSANOW, T);
    Result := ReadStdLine(S);
    TCSetAttr(0, TCSANOW, T0);
    OutRaw(2, #10);
  End
  Else Result := ReadStdLine(S);
{$ENDIF}
End;

Var
  ExitCodeVal : LongInt;

{ fin du programme avec un code de retour }
Procedure Quit(Code : LongInt);
Begin
  Halt(Code);
End;

{ ==================================================================== }
{ Partie 2 - Outils : chaines, chemins, hexadecimal, UTF-8, dates        }
{ ==================================================================== }

Function IStr(V : Int64) : AnsiString;
Begin
  Str(V, Result);
End;

{ entier decimal ; Ok : toute la chaine est un nombre }
Function ParseInt(S : AnsiString; Var V : Int64) : Boolean;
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

Function StrToIntDef(S : AnsiString; D : Int64) : Int64;
Var V : Int64;
Begin
  If ParseInt(S, V) Then Result := V Else Result := D;
End;

Function LowerS(S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  For K := 1 To Length(Result) Do
    If Result[K] In ['A'..'Z'] Then Result[K] := Chr(Ord(Result[K]) + 32);
End;

Function UpperS(S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  For K := 1 To Length(Result) Do
    If Result[K] In ['a'..'z'] Then Result[K] := Chr(Ord(Result[K]) - 32);
End;

Function TrimS(S : AnsiString) : AnsiString;
Var A, B : LongInt;
Begin
  A := 1;
  B := Length(S);
  While (A <= B) And (S[A] In [' ', #9, #10, #13]) Do Inc(A);
  While (B >= A) And (S[B] In [' ', #9, #10, #13]) Do Dec(B);
  Result := Copy(S, A, B - A + 1);
End;

Function TrimRightS(S : AnsiString) : AnsiString;
Var B : LongInt;
Begin
  B := Length(S);
  While (B >= 1) And (S[B] In [' ', #9, #10, #13]) Do Dec(B);
  Result := Copy(S, 1, B);
End;

Function StartsWith(S, P : AnsiString) : Boolean;
Begin
  Result := (Length(S) >= Length(P)) And (Copy(S, 1, Length(P)) = P);
End;

Function EndsWith(S, P : AnsiString) : Boolean;
Begin
  Result := (Length(S) >= Length(P)) And (Copy(S, Length(S) - Length(P) + 1, Length(P)) = P);
End;

Function ReplaceAll(S, F, R : AnsiString) : AnsiString;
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

Function ReplaceChar(S : AnsiString; A, B : Char) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  For K := 1 To Length(Result) Do If Result[K] = A Then Result[K] := B;
End;

Function SplitStr(S : AnsiString; Sep : Char) : TStrArr;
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
Function SplitWords(S : AnsiString) : TStrArr;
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

Function JoinStr(Const A : TStrArr; Sep : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(A) Do
  Begin
    If K > 0 Then Result := Result + Sep;
    Result := Result + A[K];
  End;
End;

Procedure AddStr(Var A : TStrArr; S : AnsiString);
Var N : LongInt;
Begin
  N := Length(A);
  SetLength(A, N + 1);
  A[N] := S;
End;

Function IndexStr(Const A : TStrArr; S : AnsiString) : LongInt;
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

Procedure AddUnique(Var A : TStrArr; S : AnsiString);
Begin
  If IndexStr(A, S) < 0 Then AddStr(A, S);
End;

Function PadR(S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := Result + ' ';
End;

Function PadL(S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := ' ' + Result;
End;

Function RepStr(S : AnsiString; N : LongInt) : AnsiString;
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

Function LocaleCompare(A, B : AnsiString) : LongInt;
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

Function AsciiCompare(A, B : AnsiString) : LongInt;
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

Function IsSep(C : Char) : Boolean;
Begin
  Result := (C = '/') Or (C = '\');
End;

Function IsAbsPath(P : AnsiString) : Boolean;
Begin
  Result := (P <> '') And (IsSep(P[1]) Or ((Length(P) >= 2) And (P[2] = ':')));
End;

Function ToSlash(P : AnsiString) : AnsiString;
Begin
  Result := ReplaceChar(P, '\', '/');
End;

Function ToNative(P : AnsiString) : AnsiString;
Begin
{$IFDEF OS2PC}
  Result := ReplaceChar(P, '/', '\');
{$ELSE}
  Result := ReplaceChar(P, '\', '/');
{$ENDIF}
End;

{ normalise un chemin absolu ou relatif (. et .., separateurs) }
Function NormPath(P : AnsiString) : AnsiString;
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

Function PathJoin(A, B : AnsiString) : AnsiString;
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

Function PathResolve(Base, P : AnsiString) : AnsiString;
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

Function DirName(P : AnsiString) : AnsiString;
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

Function BaseName(P : AnsiString) : AnsiString;
Var K, E : LongInt;
Begin
  E := Length(P);
  While (E > 0) And IsSep(P[E]) Do Dec(E);
  K := E;
  While (K > 0) And Not IsSep(P[K]) Do Dec(K);
  Result := Copy(P, K + 1, E - K);
End;

{ chemin relatif de From vers Too (separateur /, comme dans le verrou) }
Function RelPath(From, Too : AnsiString) : AnsiString;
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

Function MakeDirs(Path : AnsiString) : Boolean;
Var Parent : AnsiString;
Begin
  Result := True;
  If (Path = '') Or DirExists(Path) Then Exit;
  Parent := DirName(Path);
  If (Parent <> Path) And (Parent <> '.') And (Parent <> '') Then MakeDirs(Parent);
  Result := MakeDir(Path) Or DirExists(Path);
End;

Function RemoveTree(Path : AnsiString) : Boolean;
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

Function CopyFile(A, B : AnsiString) : Boolean;
Var D : AnsiString;
Begin
  Result := FileRead(A, D) And FileWrite(B, D);
End;

Function CopyTree(A, B : AnsiString) : Boolean;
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
Function HexStr(S : AnsiString) : AnsiString;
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

Function UnHex(S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  SetLength(Result, Length(S) Div 2);
  For K := 1 To Length(S) Div 2 Do
    Result[K] := Chr(HexVal(S[K * 2 - 1]) * 16 + HexVal(S[K * 2]));
End;

Function Base64Enc(S : AnsiString) : AnsiString;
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

Function Base64Dec(S : AnsiString) : AnsiString;
Var K, V, Bits, D : LongInt; Ob : AnsiString; N : LongInt;
Begin
  SetLength(Ob, Length(S));
  N := 0;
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
      Inc(N);
      Ob[N] := Chr((V Shr Bits) And 255);
    End;
  End;
  SetLength(Ob, N);
  Result := Ob;
End;

{ ---- URL ---- }

Function UrlEncode(S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '!', '~', '*', '''', '(', ')'] Then
      Result := Result + S[K]
    Else Result := Result + '%' + UpperS(HexStr(S[K]));
End;

Function UrlDecode(S : AnsiString) : AnsiString;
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


{ ---- UTF-8 -> page de code 850 (console d'OS2-Zero) ---- }

Const
  Cp850Hi : Array[128..255] Of Word = (
    $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
    $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,
    $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
    $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,$00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,
    $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,$255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,
    $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,$00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,
    $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,$00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,
    $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,$00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0);

Function UnicodeTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  Result := Ord('?');
  If U < 128 Then
  Begin
    Result := U;
    Exit;
  End;
  For K := 128 To 255 Do
    If Cp850Hi[K] = U Then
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

Function Utf8ToCon(S : AnsiString) : AnsiString;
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
      Result := Result + '?';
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
    Result := Result + Chr(UnicodeTo850(U));
  End;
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
Function ParseIsoDate(S : AnsiString) : Int64;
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

{ ---- tampon de chaine extensible ---- }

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

Procedure SBAdd(Var B : TSBuf; S : AnsiString);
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

{ chaine d'un octet : sous OS2PC, Chr(0) converti en chaine donne une
  chaine vide ; les donnees binaires passent par ici }
Function ChrS(B : LongInt) : AnsiString;
Begin
  SetLength(Result, 1);
  Result[1] := Chr(B And 255);
End;

{ ---- page de code 850 -> UTF-8 ---- }

Function Cp850ToUtf8(S : AnsiString) : AnsiString;
Var K, U : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then
    Begin
      SBAddC(B, S[K]);
      Continue;
    End;
    U := Cp850Hi[Ord(S[K])];
    If U < $800 Then
    Begin
      SBAddC(B, Chr($C0 Or (U Shr 6)));
      SBAddC(B, Chr($80 Or (U And $3F)));
    End
    Else
    Begin
      SBAddC(B, Chr($E0 Or (U Shr 12)));
      SBAddC(B, Chr($80 Or ((U Shr 6) And $3F)));
      SBAddC(B, Chr($80 Or (U And $3F)));
    End;
  End;
  Result := SBText(B);
End;

Function IsUtf8(S : AnsiString) : Boolean;
Var K, N, C : LongInt;
Begin
  Result := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then N := 0
    Else If (C And $E0) = $C0 Then N := 1
    Else If (C And $F0) = $E0 Then N := 2
    Else If (C And $F8) = $F0 Then N := 3
    Else Exit;
    Inc(K);
    While N > 0 Do
    Begin
      If (K > Length(S)) Or ((Ord(S[K]) And $C0) <> $80) Then Exit;
      Inc(K);
      Dec(N);
    End;
  End;
  Result := True;
End;

{ texte du depot (UTF-8) -> texte local (OS2-Zero : page 850) }
Function U2N(S : AnsiString) : AnsiString;
Var K : LongInt; Ascii : Boolean;
Begin
  Ascii := True;
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then
    Begin
      Ascii := False;
      Break;
    End;
  If Ascii Or Not IS_OS2 Then Result := S
  Else Result := Utf8ToCon(S);
End;

{ texte local -> UTF-8 }
Function N2U(S : AnsiString) : AnsiString;
Var K : LongInt; Ascii : Boolean;
Begin
  Ascii := True;
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then
    Begin
      Ascii := False;
      Break;
    End;
  If Ascii Or Not IS_OS2 Then Result := S
  Else Result := Cp850ToUtf8(S);
End;

{ ---- sorties (tampon de la sortie standard) ---- }

Var
  OutBuf : TSBuf;
  OutCapture : Boolean;         { sortie gardee en memoire (hg log -G) }

Procedure FlushOut;
Begin
  If OutBuf.L > 0 Then OutRaw(1, SBText(OutBuf));
  SBInit(OutBuf);
End;

Procedure Wr(S : AnsiString);
Begin
  SBAdd(OutBuf, S);
  If (OutBuf.L > 8192) And Not OutCapture Then FlushOut;
End;

Procedure WrLn(S : AnsiString);
Begin
  Wr(S);
  Wr(#10);
End;

Procedure ErrOut(S : AnsiString);
Begin
  FlushOut;
  OutRaw(2, S);
End;

Procedure ErrLn(S : AnsiString);
Begin
  ErrOut(S + #10);
End;

{ copie neuve d'une chaine (sous OS2PC, une chaine rendue par une chaine
  de fonctions peut avoir un compte de references trop bas : on garde une
  copie a soi quand le texte doit vivre longtemps) }
Function StrClone(S : AnsiString) : AnsiString;
Begin
  Result := '';
  SetLength(Result, Length(S));
  If Length(S) > 0 Then Move(S[1], Result[1], Length(S));
End;

{ "%s" remplaces dans l'ordre }
Function FmtA(F : AnsiString; Const A : TStrArr) : AnsiString;
Var K, I : LongInt;
Begin
  Result := '';
  I := 0;
  K := 1;
  While K <= Length(F) Do
  Begin
    If (F[K] = '%') And (K < Length(F)) And (F[K + 1] = 's') Then
    Begin
      If I <= High(A) Then Result := Result + A[I];
      Inc(I);
      K := K + 2;
    End
    Else
    Begin
      Result := Result + F[K];
      Inc(K);
    End;
  End;
End;

Function Fmt1(F, A : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 1);
  V[0] := A;
  Result := FmtA(F, V);
End;

Function Fmt2(F, A, B : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 2);
  V[0] := A; V[1] := B;
  Result := FmtA(F, V);
End;

Function Fmt3(F, A, B, C : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 3);
  V[0] := A; V[1] := B; V[2] := C;
  Result := FmtA(F, V);
End;

Function Fmt4(F, A, B, C, D : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 4);
  V[0] := A; V[1] := B; V[2] := C; V[3] := D;
  Result := FmtA(F, V);
End;

Function PadLeft(S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := ' ' + Result;
End;

Function PadRight(S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := Result + ' ';
End;

{ position de Sub dans S a partir de From }
Function PosFrom(Sub, S : AnsiString; From : LongInt) : LongInt;
Var K, L : LongInt;
Begin
  Result := 0;
  L := Length(Sub);
  If L = 0 Then Exit;
  For K := From To Length(S) - L + 1 Do
    If (S[K] = Sub[1]) And (Copy(S, K, L) = Sub) Then
    Begin
      Result := K;
      Exit;
    End;
End;

Procedure DelStr(Var A : TStrArr; Idx : LongInt);
Var K : LongInt;
Begin
  If (Idx < 0) Or (Idx > High(A)) Then Exit;
  For K := Idx To High(A) - 1 Do A[K] := A[K + 1];
  SetLength(A, Length(A) - 1);
End;

Function Int64Str(V : Int64) : AnsiString;
Begin
  Result := IStr(V);
End;

{ ---- chemins du depot (UTF-8, separateur '/') ---- }

{ encodage URI de svn (svn_path_uri_encode) }
Function UriEncode(S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '!', '$', '&', '''', '(', ')', '*', '+', ',',
       '-', '.', '/', ':', '=', '@', '_', '~'] Then Result := Result + S[K]
    Else Result := Result + '%' + UpperS(HexStr(S[K]));
End;

{ a/b + c -> a/b/c ; '' + c -> c }
Function RJoin(A, B : AnsiString) : AnsiString;
Begin
  If A = '' Then Result := B
  Else If B = '' Then Result := A
  Else If A[Length(A)] = '/' Then Result := A + B
  Else Result := A + '/' + B;
End;

Function RDir(P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '/') Do Dec(K);
  If K = 0 Then Result := '' Else Result := Copy(P, 1, K - 1);
End;

Function RBase(P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '/') Do Dec(K);
  Result := Copy(P, K + 1, Length(P));
End;

{ P est-il Anc ou sous Anc ? }
Function RIsAncestor(Anc, P : AnsiString) : Boolean;
Begin
  If Anc = '' Then Result := True
  Else Result := (P = Anc) Or ((Length(P) > Length(Anc)) And (Copy(P, 1, Length(Anc)) = Anc) And (P[Length(Anc) + 1] = '/'));
End;

{ chemin de P relatif a Anc ('' si egal) }
Function RSkip(Anc, P : AnsiString) : AnsiString;
Begin
  If Anc = '' Then Result := P
  Else If P = Anc Then Result := ''
  Else Result := Copy(P, Length(Anc) + 2, Length(P));
End;

Function RCanon(P : AnsiString) : AnsiString;
Var Parts : TStrArr; K : LongInt;
Begin
  Parts := SplitStr(ReplaceChar(P, '\', '/'), '/');
  Result := '';
  For K := 0 To High(Parts) Do
    If (Parts[K] <> '') And (Parts[K] <> '.') Then Result := RJoin(Result, Parts[K]);
End;

{ comparaison des chemins de svn : '/' avant les autres caracteres }
Function PathCmp(A, B : AnsiString) : LongInt;
Var K, N, Ca, Cb : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
  Begin
    Ca := Ord(A[K]); Cb := Ord(B[K]);
    If Ca = Ord('/') Then Ca := 0;
    If Cb = Ord('/') Then Cb := 0;
    If Ca <> Cb Then
    Begin
      Result := Ca - Cb;
      Exit;
    End;
  End;
  Result := Length(A) - Length(B);
End;

Procedure SortPaths(Var A : TStrArr);
Var K, J : LongInt; T : AnsiString;
Begin
  For K := 1 To High(A) Do
  Begin
    T := A[K];
    J := K - 1;
    While (J >= 0) And (PathCmp(A[J], T) > 0) Do
    Begin
      A[J + 1] := A[J];
      Dec(J);
    End;
    A[J + 1] := T;
  End;
End;

{ ---- URL ---- }

Type
  TUrl = Record
    Scheme, User, Host : AnsiString;
    Port : LongInt;
    Path : AnsiString;         { chemin decode (UTF-8), sans '/' au debut }
  End;

Function IsUrl(S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  K := Pos('://', S);
  Result := (K > 1);
  If Result Then
    For K := 1 To K - 1 Do
      If Not (S[K] In ['a'..'z', 'A'..'Z', '+', '0'..'9']) Then Result := False;
End;

Function ParseUrl(S : AnsiString; Var U : TUrl) : Boolean;
Var K : LongInt; R, Hp : AnsiString;
Begin
  Result := False;
  U.Scheme := ''; U.User := ''; U.Host := ''; U.Port := 0; U.Path := '';
  K := Pos('://', S);
  If K = 0 Then Exit;
  U.Scheme := LowerS(Copy(S, 1, K - 1));
  R := Copy(S, K + 3, Length(S));
  K := Pos('/', R);
  If K > 0 Then
  Begin
    Hp := Copy(R, 1, K - 1);
    R := Copy(R, K + 1, Length(R));
  End
  Else
  Begin
    Hp := R;
    R := '';
  End;
  K := Pos('@', Hp);
  If K > 0 Then
  Begin
    U.User := UrlDecode(Copy(Hp, 1, K - 1));
    Hp := Copy(Hp, K + 1, Length(Hp));
  End;
  If U.Scheme = 'svn' Then U.Port := 3690
  Else If U.Scheme = 'https' Then U.Port := 443
  Else U.Port := 80;
  If (Hp <> '') And (Hp[1] = '[') Then
  Begin
    K := Pos(']', Hp);
    U.Host := Copy(Hp, 2, K - 2);
    Hp := Copy(Hp, K + 1, Length(Hp));
    If (Hp <> '') And (Hp[1] = ':') Then U.Port := StrToIntDef(Copy(Hp, 2, 10), U.Port);
  End
  Else
  Begin
    K := Pos(':', Hp);
    If K > 0 Then
    Begin
      U.Port := StrToIntDef(Copy(Hp, K + 1, 10), U.Port);
      Hp := Copy(Hp, 1, K - 1);
    End;
    U.Host := LowerS(Hp);
  End;
  U.Path := RCanon(UrlDecode(R));
  Result := True;
End;

{ forme canonique d'une URL (schema et hote en minuscules, chemin encode,
  sans '/' final) }
Function CanonUrl(S : AnsiString) : AnsiString;
Var U : TUrl; Hp : AnsiString;
Begin
  If Not ParseUrl(S, U) Then
  Begin
    Result := S;
    Exit;
  End;
  Hp := U.Host;
  If Pos(':', Hp) > 0 Then Hp := '[' + Hp + ']';
  If ((U.Scheme = 'svn') And (U.Port <> 3690)) Or ((U.Scheme = 'http') And (U.Port <> 80)) Or
     ((U.Scheme = 'https') And (U.Port <> 443)) Then
  Begin
    { le port explicite est garde tel quel }
    If Pos(':', Copy(S, Pos('://', S) + 3, Length(S))) > 0 Then Hp := Hp + ':' + IStr(U.Port);
  End;
  If U.User <> '' Then Hp := U.User + '@' + Hp;
  If U.Scheme = 'file' Then Result := 'file://' + Hp + '/' + UriEncode(U.Path)
  Else If U.Path = '' Then Result := U.Scheme + '://' + Hp
  Else Result := U.Scheme + '://' + Hp + '/' + UriEncode(U.Path);
End;

{ URL + chemin relatif (UTF-8, non encode) }
Function UrlJoin(Url, Rel : AnsiString) : AnsiString;
Begin
  If Rel = '' Then Result := Url
  Else Result := Url + '/' + UriEncode(Rel);
End;

{ chemin (decode) de Url sous Root ; '' si egal ; #1 si Url n'est pas
  sous Root }
Function UrlSkip(Root, Url : AnsiString) : AnsiString;
Var A, B : TUrl;
Begin
  Result := #1;
  If Not ParseUrl(Root, A) Or Not ParseUrl(Url, B) Then Exit;
  If (A.Scheme <> B.Scheme) Or (A.Host <> B.Host) Then Exit;
  If Not RIsAncestor(A.Path, B.Path) Then Exit;
  Result := RSkip(A.Path, B.Path);
End;

Function UrlPathPart(Url : AnsiString) : AnsiString;
Var U : TUrl;
Begin
  If ParseUrl(Url, U) Then Result := U.Path Else Result := '';
End;

Function UrlDirName(Url : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(Url);
  While (K > 0) And (Url[K] <> '/') Do Dec(K);
  If (K > 0) And (K > Pos('://', Url) + 2) Then Result := Copy(Url, 1, K - 1) Else Result := Url;
End;

Function UrlBaseName(Url : AnsiString) : AnsiString;
Begin
  Result := RBase(UrlPathPart(Url));
End;

{ ==================================================================== }
{ Partie 3 - Empreintes : MD5 (RFC 1321), HMAC-MD5, SHA-1                }
{ ==================================================================== }

Type
  TMd5 = Record
    H : Array[0..3] Of LongWord;
    Buf : Array[0..63] Of Byte;
    BufN : LongInt;
    Total : Int64;
  End;

Const
  Md5S : Array[0..63] Of Byte = (
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21);
  Md5K : Array[0..63] Of LongWord = (
    $d76aa478, $e8c7b756, $242070db, $c1bdceee, $f57c0faf, $4787c62a, $a8304613, $fd469501,
    $698098d8, $8b44f7af, $ffff5bb1, $895cd7be, $6b901122, $fd987193, $a679438e, $49b40821,
    $f61e2562, $c040b340, $265e5a51, $e9b6c7aa, $d62f105d, $02441453, $d8a1e681, $e7d3fbc8,
    $21e1cde6, $c33707d6, $f4d50d87, $455a14ed, $a9e3e905, $fcefa3f8, $676f02d9, $8d2a4c8a,
    $fffa3942, $8771f681, $6d9d6122, $fde5380c, $a4beea44, $4bdecfa9, $f6bb4b60, $bebfbc70,
    $289b7ec6, $eaa127fa, $d4ef3085, $04881d05, $d9d4d039, $e6db99e5, $1fa27cf8, $c4ac5665,
    $f4292244, $432aff97, $ab9423a7, $fc93a039, $655b59c3, $8f0ccc92, $ffeff47d, $85845dd1,
    $6fa87e4f, $fe2ce6e0, $a3014314, $4e0811a1, $f7537e82, $bd3af235, $2ad7d2bb, $eb86d391);

Procedure Md5Init(Var C : TMd5);
Begin
  C.H[0] := $67452301; C.H[1] := $EFCDAB89; C.H[2] := $98BADCFE; C.H[3] := $10325476;
  C.BufN := 0;
  C.Total := 0;
End;

Procedure Md5Block(Var C : TMd5; P : PByte);
Var M : Array[0..15] Of LongWord; A, B, Cc, D, F, T : LongWord; I, G : LongInt;
Begin
  For I := 0 To 15 Do
    M[I] := LongWord(P[I * 4]) Or (LongWord(P[I * 4 + 1]) Shl 8) Or
            (LongWord(P[I * 4 + 2]) Shl 16) Or (LongWord(P[I * 4 + 3]) Shl 24);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  For I := 0 To 63 Do
  Begin
    If I < 16 Then
    Begin
      F := (B And Cc) Or ((Not B) And D); G := I;
    End
    Else If I < 32 Then
    Begin
      F := (D And B) Or ((Not D) And Cc); G := (5 * I + 1) And 15;
    End
    Else If I < 48 Then
    Begin
      F := B Xor Cc Xor D; G := (3 * I + 5) And 15;
    End
    Else
    Begin
      F := Cc Xor (B Or (Not D)); G := (7 * I) And 15;
    End;
    T := D;
    D := Cc;
    Cc := B;
    F := F + A + Md5K[I] + M[G];
    B := B + ((F Shl Md5S[I]) Or (F Shr (32 - Md5S[I])));
    A := T;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
End;

Procedure Md5Update(Var C : TMd5; P : PByte; N : LongInt);
Var Take : LongInt;
Begin
  C.Total := C.Total + N;
  While N > 0 Do
  Begin
    If (C.BufN = 0) And (N >= 64) Then
    Begin
      Md5Block(C, P);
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
      Md5Block(C, @C.Buf[0]);
      C.BufN := 0;
    End;
  End;
End;

Function Md5Final(Var C : TMd5) : AnsiString;
Var Pad : Array[0..71] Of Byte; Bits : Int64; N, I : LongInt;
Begin
  Bits := C.Total * 8;
  FillChar(Pad, SizeOf(Pad), 0);
  Pad[0] := $80;
  If C.BufN < 56 Then N := 56 - C.BufN Else N := 120 - C.BufN;
  Md5Update(C, @Pad[0], N);
  For I := 0 To 7 Do Pad[I] := (Bits Shr (I * 8)) And 255;
  Md5Update(C, @Pad[0], 8);
  SetLength(Result, 16);
  For I := 0 To 3 Do
  Begin
    Result[I * 4 + 1] := Chr(C.H[I] And 255);
    Result[I * 4 + 2] := Chr((C.H[I] Shr 8) And 255);
    Result[I * 4 + 3] := Chr((C.H[I] Shr 16) And 255);
    Result[I * 4 + 4] := Chr((C.H[I] Shr 24) And 255);
  End;
End;

{ MD5 binaire (16 octets) }
Function Md5Bin(S : AnsiString) : AnsiString;
Var C : TMd5;
Begin
  Md5Init(C);
  If S <> '' Then Md5Update(C, @S[1], Length(S));
  Result := Md5Final(C);
End;

{ MD5 en hexadecimal (32 caracteres), comme les sommes de controle de svn }
Function Md5Hex(S : AnsiString) : AnsiString;
Begin
  Result := LowerS(HexStr(Md5Bin(S)));
End;

Function HmacMd5Hex(Key, Msg : AnsiString) : AnsiString;
Var K, I, O : AnsiString; J : LongInt;
Begin
  K := Key;
  If Length(K) > 64 Then K := Md5Bin(K);
  SetLength(I, 64);
  SetLength(O, 64);
  For J := 1 To 64 Do
  Begin
    If J <= Length(K) Then
    Begin
      I[J] := Chr(Ord(K[J]) Xor $36);
      O[J] := Chr(Ord(K[J]) Xor $5C);
    End
    Else
    Begin
      I[J] := Chr($36);
      O[J] := Chr($5C);
    End;
  End;
  Result := LowerS(HexStr(Md5Bin(O + Md5Bin(I + Msg))));
End;

{ ---- SHA-1 (somme "Checksum" de svn info) ---- }

Type
  TSha1 = Record
    H : Array[0..4] Of LongWord;
    Buf : Array[0..63] Of Byte;
    BufN : LongInt;
    Total : Int64;
  End;

Function Rol32(X : LongWord; N : LongInt) : LongWord;
Begin
  Result := (X Shl N) Or (X Shr (32 - N));
End;


{ ---- SHA-1 ---- }

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H[0] := $67452301; C.H[1] := $EFCDAB89; C.H[2] := $98BADCFE;
  C.H[3] := $10325476; C.H[4] := $C3D2E1F0;
  C.BufN := 0;
  C.Total := 0;
End;

Procedure Sha1Block(Var C : TSha1; P : PByte);
Var W : Array[0..79] Of LongWord; A, B, Cc, D, E, F, K, T : LongWord; I : LongInt;
Begin
  For I := 0 To 15 Do
    W[I] := (LongWord(P[I * 4]) Shl 24) Or (LongWord(P[I * 4 + 1]) Shl 16) Or
            (LongWord(P[I * 4 + 2]) Shl 8) Or LongWord(P[I * 4 + 3]);
  For I := 16 To 79 Do W[I] := Rol32(W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16], 1);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3]; E := C.H[4];
  For I := 0 To 79 Do
  Begin
    If I < 20 Then
    Begin
      F := (B And Cc) Or ((Not B) And D); K := $5A827999;
    End
    Else If I < 40 Then
    Begin
      F := B Xor Cc Xor D; K := $6ED9EBA1;
    End
    Else If I < 60 Then
    Begin
      F := (B And Cc) Or (B And D) Or (Cc And D); K := $8F1BBCDC;
    End
    Else
    Begin
      F := B Xor Cc Xor D; K := $CA62C1D6;
    End;
    T := Rol32(A, 5) + F + E + K + W[I];
    E := D; D := Cc; Cc := Rol32(B, 30); B := A; A := T;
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


Function Sha1Of(S : AnsiString) : AnsiString;
Var C : TSha1;
Begin
  Sha1Init(C);
  If S <> '' Then Sha1Update(C, @S[1], Length(S));
  Result := Sha1Final(C);
End;

{ ==================================================================== }
{ Partie 4 - Inflate (zlib)                                             }
{ ==================================================================== }

Type TEABuffer=Array[0..2147483000] Of Byte; PEABuffer=^TEABuffer;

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



{ decompresse un flux zlib dont on connait la taille d'origine }
Function ZlibInflate(Data : AnsiString; OrigLen : LongInt; Var Ok : Boolean) : AnsiString;
Var Got : LongInt;
Begin
  Result := '';
  Ok := False;
  If (Length(Data) < 2) Or (OrigLen < 0) Then Exit;
  SetLength(Result, OrigLen + 1);
  IxSrc := PEABuffer(Pointer(PtrInt(@Data[1])));
  IxDst := PEABuffer(Pointer(PtrInt(@Result[1])));
  Got := IxInflate(2, Length(Data) - 2, OrigLen + 1);
  If Got <> OrigLen Then
  Begin
    Result := '';
    Exit;
  End;
  SetLength(Result, Got);
  Ok := True;
End;

{ messages : les sorties restent en anglais, comme l'original (pour les
  scripts) ; Tr est garde pour la partie reseau reprise de SVN.PAS }
Function Tr(S : AnsiString) : AnsiString;
Begin
  Result := S;
End;

{ ==================================================================== }
{ Partie 5 - Reseau : TCP (OS2-Zero : TCPIP32.DLL ; Linux : sockets) et  }
{            TLS (TLS32.DLL : une session a la fois)                     }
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

Type
  PLI = ^LongInt;

Var
  NetSock : LongInt = -1;
  NetTls : Boolean;
  NetReady : Boolean;
  NetErr : AnsiString;
  NetIn : AnsiString;          { octets recus }
  NetPos : LongInt;            { prochain octet a lire dans NetIn }
  NetRaw : Array[0..16383] Of Byte;
  NetErrCode : LongInt;        { code d'erreur (repris de SVN.PAS) }
  NetTrace : AnsiString;       { fichier de trace du reseau (vide : aucun) }

Procedure NetLog(Dir, S : AnsiString);
Var T : AnsiString;
Begin
  If NetTrace = '' Then Exit;
  T := '';
  FileRead(NetTrace, T);
  FileWrite(NetTrace, T + #10 + Dir + ' ' + S);
End;

Procedure NetClose;
Begin
  If NetSock >= 0 Then
  Begin
{$IFDEF OS2PC}
    If NetTls Then TlsClose(1);
    TcpClose(NetSock);
{$ELSE}
    fpShutdown(NetSock, 2);
    CloseSocket(NetSock);
{$ENDIF}
  End;
  NetSock := -1;
  NetTls := False;
  NetIn := '';
  NetPos := 1;
End;

Function NetConnect(Host : AnsiString; Port : LongInt; UseTls : Boolean) : Boolean;
{$IFDEF OS2PC}
Var Addr : Array[0..15] Of Byte; Hp, A, K : LongInt; EB : Array[0..255] Of Char;
{$ELSE}
Var Sa : TInetSockAddr; He : THostEntry; Ia : in_addr;
{$ENDIF}
Begin
  Result := False;
  NetClose;
  NetErr := '';
{$IFDEF OS2PC}
  If Not NetReady Then
  Begin
    TcpSockInit;
    NetReady := True;
  End;
  Hp := TcpGetHostByName(ZStr(Host));
  If Hp = 0 Then
  Begin
    NetErr := Fmt1(Tr('Unknown hostname ''%s'''), Host);
    NetErrCode := 670002;
    Exit;
  End;
  A := PLI(Pointer(PLI(Pointer(Hp + 16))^))^;
  For K := 0 To 15 Do Addr[K] := 0;
  Addr[0] := 16; Addr[1] := 2; Addr[2] := Port Shr 8; Addr[3] := Port And 255;
  For K := 0 To 3 Do Addr[4 + K] := PByte(Pointer(A + K))^;
  NetSock := TcpSocket(2, 1, 0);
  If NetSock < 0 Then
  Begin
    NetErr := Tr('Can''t create socket');
    Exit;
  End;
  If TcpConnect(NetSock, LongInt(@Addr[0]), 16) <> 0 Then
  Begin
    TcpClose(NetSock);
    NetSock := -1;
    NetErr := Fmt1(Tr('Can''t connect to host ''%s'''), Host) + ': ' + Tr('Connection refused');
    NetErrCode := 111;
    Exit;
  End;
  If UseTls Then
  Begin
    If TlsOpen(NetSock, ZStr(Host)) <> 1 Then
    Begin
      EB[0] := #0;
      TlsError(LongInt(@EB[0]), 250);
      TcpClose(NetSock);
      NetSock := -1;
      NetErr := 'TLS handshake failed: ' + FromZ(LongInt(@EB[0]));
      Exit;
    End;
    NetTls := True;
  End;
{$ELSE}
  If UseTls Then
  Begin
    NetErr := 'https:// is not supported by the Linux test build';
    Exit;
  End;
  Ia := StrToNetAddr(Host);
  If Ia.s_addr = 0 Then
  Begin
    If LowerS(Host) = 'localhost' Then Ia := StrToNetAddr('127.0.0.1')
    Else If ResolveHostByName(Host, He) Then Ia := HostToNet(He.Addr)
    Else
    Begin
      NetErr := Fmt1(Tr('Unknown hostname ''%s'''), Host);
    NetErrCode := 670002;
      Exit;
    End;
  End;
  NetSock := fpSocket(AF_INET, SOCK_STREAM, 0);
  If NetSock < 0 Then
  Begin
    NetErr := Tr('Can''t create socket');
    Exit;
  End;
  FillChar(Sa, SizeOf(Sa), 0);
  Sa.sin_family := AF_INET;
  Sa.sin_port := htons(Port);
  Sa.sin_addr := Ia;
  If fpConnect(NetSock, @Sa, SizeOf(Sa)) <> 0 Then
  Begin
    CloseSocket(NetSock);
    NetSock := -1;
    NetErr := Fmt1(Tr('Can''t connect to host ''%s'''), Host) + ': ' + Tr('Connection refused');
    NetErrCode := 111;
    Exit;
  End;
{$ENDIF}
  NetIn := '';
  NetPos := 1;
  Result := True;
End;

Function NetSend(S : AnsiString) : Boolean;
Var Ofs, N, L : LongInt;
Begin
  Result := False;
  If NetSock < 0 Then Exit;
  NetLog('C>', S);
  Ofs := 1;
  While Ofs <= Length(S) Do
  Begin
    L := Length(S) - Ofs + 1;
    If L > 16384 Then L := 16384;
{$IFDEF OS2PC}
    If NetTls Then N := TlsSend(1, LongInt(@S[Ofs]), L)
    Else N := TcpSend(NetSock, LongInt(@S[Ofs]), L, 0);
{$ELSE}
    N := fpSend(NetSock, @S[Ofs], L, 0);
{$ENDIF}
    If N <= 0 Then
    Begin
      NetErr := 'Connection reset';
      Exit;
    End;
    Ofs := Ofs + N;
  End;
  Result := True;
End;

{ recoit des octets ; False a la fin de la connexion }
Function NetFill : Boolean;
Var N, Old : LongInt; T : AnsiString;
Begin
  Result := False;
  If NetSock < 0 Then Exit;
{$IFDEF OS2PC}
  If NetTls Then N := TlsRecv(1, LongInt(@NetRaw[0]), 16384)
  Else N := TcpRecv(NetSock, LongInt(@NetRaw[0]), 16384, 0);
{$ELSE}
  N := fpRecv(NetSock, @NetRaw[0], 16384, 0);
{$ENDIF}
  If N <= 0 Then Exit;
  If NetPos > 65536 Then
  Begin
    NetIn := Copy(NetIn, NetPos, Length(NetIn) - NetPos + 1);
    NetPos := 1;
  End;
  Old := Length(NetIn);
  SetLength(NetIn, Old + N);
  Move(NetRaw[0], NetIn[Old + 1], N);
  If NetTrace <> '' Then
  Begin
    SetLength(T, N);
    Move(NetRaw[0], T[1], N);
    NetLog('S>', T);
  End;
  Result := True;
End;

Function NetAvail : LongInt;
Begin
  Result := Length(NetIn) - NetPos + 1;
End;

{ octet suivant ; -1 a la fin }
Function NetByte : LongInt;
Begin
  If NetPos > Length(NetIn) Then
    If Not NetFill Then
    Begin
      Result := -1;
      Exit;
    End;
  Result := Ord(NetIn[NetPos]);
  Inc(NetPos);
End;

{ N octets exactement }
Function NetBytes(N : LongInt; Var S : AnsiString) : Boolean;
Var Take, Have : LongInt;
Begin
  Result := False;
  SetLength(S, N);
  Have := 0;
  While Have < N Do
  Begin
    If NetPos > Length(NetIn) Then
      If Not NetFill Then Exit;
    Take := Length(NetIn) - NetPos + 1;
    If Take > N - Have Then Take := N - Have;
    Move(NetIn[NetPos], S[Have + 1], Take);
    NetPos := NetPos + Take;
    Have := Have + Take;
  End;
  Result := True;
End;

{ ligne terminee par LF (CR retire) }
Function NetLine(Var L : AnsiString) : Boolean;
Var C : LongInt; B : TSBuf;
Begin
  SBInit(B);
  Result := False;
  Repeat
    C := NetByte;
    If C < 0 Then
    Begin
      L := SBText(B);
      Result := L <> '';
      Exit;
    End;
    If C = 10 Then Break;
    SBAddC(B, Chr(C));
  Until False;
  L := SBText(B);
  If (L <> '') And (L[Length(L)] = #13) Then SetLength(L, Length(L) - 1);
  Result := True;
End;

{ ==================================================================== }
{ Partie 6 - Differences (Myers), diff unifie, fusion a trois voies      }
{ ==================================================================== }

Type
  TLines = Array Of AnsiString;

{ decoupe en lignes (fins de ligne gardees) }
Function SplitLines(S : AnsiString) : TLines;
Var K, St, N : LongInt;
Begin
  SetLength(Result, 0);
  N := 0;
  St := 1;
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = #10) Or (S[K] = #13) Then
    Begin
      If (S[K] = #13) And (K < Length(S)) And (S[K + 1] = #10) Then Inc(K);
      If N >= Length(Result) Then SetLength(Result, N * 2 + 16);
      Result[N] := Copy(S, St, K - St + 1);
      Inc(N);
      St := K + 1;
    End;
    Inc(K);
  End;
  If St <= Length(S) Then
  Begin
    If N >= Length(Result) Then SetLength(Result, N + 1);
    Result[N] := Copy(S, St, Length(S));
    Inc(N);
  End;
  SetLength(Result, N);
End;

{ ligne sans sa fin }
Function LineBody(L : AnsiString) : AnsiString;
Var N : LongInt;
Begin
  N := Length(L);
  While (N > 0) And ((L[N] = #10) Or (L[N] = #13)) Do Dec(N);
  Result := Copy(L, 1, N);
End;

Function HasEol(L : AnsiString) : Boolean;
Begin
  Result := (L <> '') And ((L[Length(L)] = #10) Or (L[Length(L)] = #13));
End;

Var
  DfIgnoreSpace : LongInt;      { -x -b : 1 ; -x -w : 2 }
  DfIgnoreEol : Boolean;        { -x --ignore-eol-style }

Function LineKey(L : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf; Sp : Boolean;
Begin
  If (DfIgnoreSpace = 0) And Not DfIgnoreEol Then
  Begin
    Result := L;
    Exit;
  End;
  If DfIgnoreEol Then Result := LineBody(L) + #10 Else Result := L;
  If DfIgnoreSpace = 0 Then Exit;
  SBInit(B);
  Sp := False;
  For K := 1 To Length(Result) Do
    If Result[K] In [' ', #9] Then Sp := True
    Else
    Begin
      If Sp And (DfIgnoreSpace = 1) And (B.L > 0) Then SBAddC(B, ' ');
      Sp := False;
      SBAddC(B, Result[K]);
    End;
  Result := SBText(B);
End;

{ correspondances (plus longue sous-suite commune) : MA[i] = j ou -1 }
Procedure DiffMatch(Const A, B : TLines; Var MA, MB : TIntArr);
Var N, M, Pre, Suf, I, J, D, K, X, Y, Max, Off, NN, MM : LongInt;
    KA, KB : TStrArr; HA, HB : TIntArr; V : TIntArr; Trace : Array Of TIntArr; Found : Boolean;
  Function Eq(P, Q : LongInt) : Boolean;
  Begin
    Result := (HA[P] = HB[Q]) And (KA[P] = KB[Q]);
  End;
  Function Hs(S : AnsiString) : LongInt;
  Var Z : LongInt; H : LongWord;
  Begin
    H := 2166136261;
    For Z := 1 To Length(S) Do H := (H Xor Ord(S[Z])) * 16777619;
    Result := LongInt(H And $7FFFFFFF);
  End;
Begin
  N := Length(A);
  M := Length(B);
  SetLength(MA, N);
  SetLength(MB, M);
  For I := 0 To N - 1 Do MA[I] := -1;
  For I := 0 To M - 1 Do MB[I] := -1;
  SetLength(KA, N); SetLength(HA, N);
  SetLength(KB, M); SetLength(HB, M);
  For I := 0 To N - 1 Do
  Begin
    KA[I] := LineKey(A[I]); HA[I] := Hs(KA[I]);
  End;
  For I := 0 To M - 1 Do
  Begin
    KB[I] := LineKey(B[I]); HB[I] := Hs(KB[I]);
  End;
  Pre := 0;
  While (Pre < N) And (Pre < M) And Eq(Pre, Pre) Do
  Begin
    MA[Pre] := Pre; MB[Pre] := Pre;
    Inc(Pre);
  End;
  Suf := 0;
  While (Suf < N - Pre) And (Suf < M - Pre) And Eq(N - 1 - Suf, M - 1 - Suf) Do
  Begin
    MA[N - 1 - Suf] := M - 1 - Suf; MB[M - 1 - Suf] := N - 1 - Suf;
    Inc(Suf);
  End;
  { comme svn, on garde 50 lignes de la fin dans la recherche }
  For I := 1 To 50 Do
    If Suf > 0 Then
    Begin
      Dec(Suf);
      MA[N - 1 - Suf] := -1; MB[M - 1 - Suf] := -1;
    End;
  NN := N - Pre - Suf;
  MM := M - Pre - Suf;
  If (NN = 0) Or (MM = 0) Then Exit;
  { Myers : V[k] = x le plus loin sur la diagonale k }
  Max := NN + MM;
  If Max > 2000 Then Max := 2000;
  Off := Max + 1;
  SetLength(V, 2 * Max + 3);
  For I := 0 To High(V) Do V[I] := 0;
  SetLength(Trace, 0);
  Found := False;
  For D := 0 To Max Do
  Begin
    SetLength(Trace, D + 1);
    Trace[D] := Copy(V, Off - D - 1, 2 * D + 3);
    K := -D;
    While K <= D Do
    Begin
      If (K = -D) Or ((K <> D) And (V[Off + K - 1] < V[Off + K + 1])) Then X := V[Off + K + 1]
      Else X := V[Off + K - 1] + 1;
      Y := X - K;
      While (X < NN) And (Y < MM) And Eq(Pre + X, Pre + Y) Do
      Begin
        Inc(X); Inc(Y);
      End;
      V[Off + K] := X;
      If (X >= NN) And (Y >= MM) Then
      Begin
        Found := True;
        Break;
      End;
      K := K + 2;
    End;
    If Found Then Break;
  End;
  If Not Found Then Exit;
  { retour en arriere }
  X := NN; Y := MM;
  While D > 0 Do
  Begin
    V := Trace[D];
    K := X - Y;
    If (K = -D) Or ((K <> D) And (V[K - 1 + D + 1] < V[K + 1 + D + 1])) Then I := K + 1 Else I := K - 1;
    J := V[I + D + 1];
    { diagonale entre (J, J - I) apres le pas et (X, Y) }
    If I = K + 1 Then
    Begin
      { insertion : (J, J-I) -> (J, J-I+1) }
      While (X > J) And (Y > J - I + 1) Do
      Begin
        Dec(X); Dec(Y);
        MA[Pre + X] := Pre + Y; MB[Pre + Y] := Pre + X;
      End;
    End
    Else
    Begin
      While (X > J + 1) And (Y > J - I) Do
      Begin
        Dec(X); Dec(Y);
        MA[Pre + X] := Pre + Y; MB[Pre + Y] := Pre + X;
      End;
    End;
    X := J;
    Y := J - I;
    Dec(D);
  End;
  While (X > 0) And (Y > 0) Do
  Begin
    Dec(X); Dec(Y);
    MA[Pre + X] := Pre + Y; MB[Pre + Y] := Pre + X;
  End;
End;

Var
  DfFullRange : Boolean;        { toujours ecrire le nombre de lignes (hg) }

Function DiffRange(St, Cnt : LongInt) : AnsiString;
Begin
  If (Cnt = 1) And Not DfFullRange Then Result := IStr(St)
  Else If Cnt = 0 Then Result := IStr(St) + ',0'
  Else Result := IStr(St) + ',' + IStr(Cnt);
End;

{ diff unifie ; '' si identiques. Ctx : lignes de contexte }
Function UnifiedDiffBody(Const A, B : TLines; Ctx : LongInt; Eol : AnsiString) : AnsiString;
Var MA, MB : TIntArr; Out_ : TSBuf; I, J, N, M, HS, HE, AI, BI, AE, BE, HA0, HB0, CA, CB, K : LongInt;
    Ops : TIntArr; OA, OB : TIntArr; NOps, P, Q, Last : LongInt;
  Procedure EmitLine(Pfx : AnsiString; L : AnsiString);
  Begin
    SBAdd(Out_, Pfx + LineBody(L) + Eol);
    If Not HasEol(L) Then SBAdd(Out_, '\ No newline at end of file' + Eol);
  End;
Begin
  Result := '';
  DiffMatch(A, B, MA, MB);
  N := Length(A);
  M := Length(B);
  { liste d'operations : 0 egal, 1 suppression, 2 ajout }
  SetLength(Ops, N + M);
  SetLength(OA, N + M);
  SetLength(OB, N + M);
  NOps := 0;
  I := 0; J := 0;
  While (I < N) Or (J < M) Do
  Begin
    If (I < N) And (MA[I] < 0) Then
    Begin
      Ops[NOps] := 1; OA[NOps] := I; OB[NOps] := J; Inc(NOps); Inc(I);
    End
    Else If (J < M) And (MB[J] < 0) Then
    Begin
      Ops[NOps] := 2; OA[NOps] := I; OB[NOps] := J; Inc(NOps); Inc(J);
    End
    Else
    Begin
      Ops[NOps] := 0; OA[NOps] := I; OB[NOps] := J; Inc(NOps); Inc(I); Inc(J);
    End;
  End;
  SBInit(Out_);
  P := 0;
  While P < NOps Do
  Begin
    If Ops[P] = 0 Then
    Begin
      Inc(P);
      Continue;
    End;
    { debut d'un bloc : contexte avant }
    HS := P - Ctx;
    If HS < 0 Then HS := 0;
    While (HS < P) And (Ops[HS] <> 0) Do Inc(HS);
    { fin : etendre tant que les changements sont a moins de 2*Ctx }
    Q := P;
    Last := P;
    While Q < NOps Do
    Begin
      If Ops[Q] <> 0 Then Last := Q
      Else If Q - Last > 2 * Ctx Then Break;
      Inc(Q);
    End;
    HE := Last + Ctx;
    If HE >= NOps Then HE := NOps - 1;
    { compter }
    CA := 0; CB := 0;
    For K := HS To HE Do
    Begin
      If Ops[K] <> 2 Then Inc(CA);
      If Ops[K] <> 1 Then Inc(CB);
    End;
    HA0 := OA[HS]; HB0 := OB[HS];
    If CA = 0 Then AI := HA0 Else AI := HA0 + 1;
    If CB = 0 Then BI := HB0 Else BI := HB0 + 1;
    SBAdd(Out_, '@@ -' + DiffRange(AI, CA) + ' +' + DiffRange(BI, CB) + ' @@' + Eol);
    For K := HS To HE Do
      Case Ops[K] Of
        0 : EmitLine(' ', A[OA[K]]);
        1 : EmitLine('-', A[OA[K]]);
        2 : EmitLine('+', B[OB[K]]);
      End;
    P := HE + 1;
  End;
  AE := 0; BE := 0;
  Result := SBText(Out_);
End;

{ ---- fusion a trois voies ---- }

Var
  M3Conflicts : LongInt;

{ fusionne Mine et Theirs depuis Base ; marqueurs de conflit avec les
  etiquettes donnees }
Function Merge3(Base, Mine, Theirs : AnsiString; LMine, LBase, LTheirs : AnsiString; ShowBase : Boolean) : AnsiString;
Var BL, ML, TL : TLines; MAm, MBm, MAt, MBt : TIntArr; I, J, K, I2, J2, K2, NB : LongInt; B : TSBuf; Eol : AnsiString;
  Procedure Emit(Const L : TLines; F, T : LongInt);
  Var Z : LongInt;
  Begin
    For Z := F To T - 1 Do SBAdd(B, L[Z]);
  End;
  Function SameChunk(Const L1 : TLines; F1, T1 : LongInt; Const L2 : TLines; F2, T2 : LongInt) : Boolean;
  Var Z : LongInt;
  Begin
    Result := False;
    If T1 - F1 <> T2 - F2 Then Exit;
    For Z := 0 To T1 - F1 - 1 Do
      If L1[F1 + Z] <> L2[F2 + Z] Then Exit;
    Result := True;
  End;
  Procedure EnsureEol;
  Begin
    If (B.L > 0) And (B.D[B.L] <> #10) And (B.D[B.L] <> #13) Then SBAdd(B, Eol);
  End;
  Procedure Chunk(I1, I2, J1, J2, K1, K2 : LongInt);
  Begin
    If (I1 = I2) And (J1 = J2) And (K1 = K2) Then Exit;
    If SameChunk(BL, I1, I2, ML, J1, J2) Then Emit(TL, K1, K2)
    Else If SameChunk(BL, I1, I2, TL, K1, K2) Then Emit(ML, J1, J2)
    Else If SameChunk(ML, J1, J2, TL, K1, K2) Then Emit(ML, J1, J2)
    Else If LMine = #1 Then Emit(TL, K1, K2)
    Else If LMine = #2 Then Emit(ML, J1, J2)
    Else
    Begin
      Inc(M3Conflicts);
      EnsureEol;
      SBAdd(B, '<<<<<<< ' + LMine + Eol);
      Emit(ML, J1, J2);
      EnsureEol;
      If ShowBase Then
      Begin
        SBAdd(B, '||||||| ' + LBase + Eol);
        Emit(BL, I1, I2);
        EnsureEol;
      End;
      SBAdd(B, '=======' + Eol);
      Emit(TL, K1, K2);
      EnsureEol;
      SBAdd(B, '>>>>>>> ' + LTheirs + Eol);
    End;
  End;
Begin
  M3Conflicts := 0;
  BL := SplitLines(Base);
  ML := SplitLines(Mine);
  TL := SplitLines(Theirs);
  Eol := #10;
  If (Length(ML) > 0) And EndsWith(ML[0], #13#10) Then Eol := #13#10;
  DiffMatch(BL, ML, MAm, MBm);
  DiffMatch(BL, TL, MAt, MBt);
  SBInit(B);
  NB := Length(BL);
  I := 0; J := 0; K := 0;
  I2 := 0;
  While I2 <= NB Do
  Begin
    { prochaine ligne de base presente dans les deux, apres J et K }
    While (I2 < NB) And Not ((MAm[I2] >= J) And (MAt[I2] >= K)) Do Inc(I2);
    If I2 >= NB Then
    Begin
      Chunk(I, NB, J, Length(ML), K, Length(TL));
      Break;
    End;
    J2 := MAm[I2];
    K2 := MAt[I2];
    Chunk(I, I2, J, J2, K, K2);
    SBAdd(B, ML[J2]);
    I := I2 + 1; J := J2 + 1; K := K2 + 1;
    I2 := I;
  End;
  Result := SBText(B);
End;


{ ==================================================================== }
{ Partie 7 - Dates, messages, configuration (hgrc)                      }
{ ==================================================================== }

Const
  HG_VERSION = '6.9';
  ZERO_VERSION = '1.0';
  MonNames = 'JanFebMarAprMayJunJulAugSepOctNovDec';
  DayNames = 'ThuFriSatSunMonTueWed';

Var
  CmdName : AnsiString;
  OptQuiet, OptVerbose, OptDebug, OptNonInteractive : Boolean;
  CfgSec, CfgKey, CfgVal : TStrArr;     { configuration lue (hgrc, --config) }

Function Two(V : LongInt) : AnsiString;
Begin
  Result := IStr(V);
  If Length(Result) < 2 Then Result := '0' + Result;
End;

Function Bq(S : AnsiString) : AnsiString;
Begin
  Result := '''' + S + '''';
End;

Procedure UnixToCivil(T : Int64; Var Y, Mo, D, H, Mi, S, Wd : LongInt);
Var Days, Rem, Z, Era, Doe, Yoe, Doy, Mp : Int64;
Begin
  Days := T Div 86400;
  Rem := T Mod 86400;
  If Rem < 0 Then
  Begin
    Rem := Rem + 86400;
    Dec(Days);
  End;
  Wd := LongInt(((Days Mod 7) + 7) Mod 7);
  Z := Days + 719468;
  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then Mo := Mp + 3 Else Mo := Mp - 9;
  If Mo <= 2 Then Inc(Y);
  H := Rem Div 3600;
  Mi := (Rem Div 60) Mod 60;
  S := Rem Mod 60;
End;

Function MonName(M : LongInt) : AnsiString;
Var T : AnsiString;
Begin
  T := MonNames;
  Result := Copy(T, (M - 1) * 3 + 1, 3);
End;

Function DayName(Wd : LongInt) : AnsiString;
Var T : AnsiString;
Begin
  T := DayNames;
  Result := Copy(T, Wd * 3 + 1, 3);
End;

Function NowUnix : Int64;
Begin
  Result := UnixMs Div 1000;
End;

Function FileMTime(Path : AnsiString) : Int64;
Var Sz, Mt : Int64;
Begin
  Result := 0;
  If Not FileStamp(Path, Sz, Mt) Then Exit;
{$IFDEF OS2PC}
  If Mt > 11644473600 Then Result := Mt - 11644473600 Else Result := 0;
{$ELSE}
  Result := Mt;
{$ENDIF}
End;

Function FileSizeOf(Path : AnsiString) : Int64;
Var Mt : Int64;
Begin
  If Not FileStamp(Path, Result, Mt) Then Result := -1;
End;

{ decalage horaire local (secondes a l'ouest de UTC, comme Mercurial) ;
  HGTZ peut le donner en minutes a l'est (ex. 60 pour +0100) }
Function LocalTz : LongInt;
Var V : Int64;
Begin
  Result := 0;
  If ParseInt(GetEnvVar('HGTZ'), V) Then Result := -LongInt(V) * 60;
End;

Function TzStr(Tz : LongInt) : AnsiString;
Var A : LongInt;
Begin
  If Tz > 0 Then Result := '-' Else Result := '+';
  A := Abs(Tz) Div 60;
  Result := Result + Two(A Div 60) + Two(A Mod 60);
End;

{ "Sun Dec 27 16:16:53 2026 +0000" }
Function HgDate(T : Int64; Tz : LongInt) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T - Tz, Y, Mo, D, H, Mi, S, Wd);
  Result := DayName(Wd) + ' ' + MonName(Mo) + ' ' + Two(D) + ' ' + Two(H) + ':' + Two(Mi) + ':' + Two(S) + ' ' +
    IStr(Y) + ' ' + TzStr(Tz);
End;

{ "2026-12-27 16:16 +0000" }
Function IsoShort(T : Int64; Tz : LongInt) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T - Tz, Y, Mo, D, H, Mi, S, Wd);
  Result := IStr(Y) + '-' + Two(Mo) + '-' + Two(D) + ' ' + Two(H) + ':' + Two(Mi) + ' ' + TzStr(Tz);
End;

{ date donnee par -d : "1000000 0", "2026-12-27 10:00[:00] [+0100]", "now" }
Function ParseHgDate(S0 : AnsiString; Var T : Int64; Var Tz : LongInt) : Boolean;
Var S, Dt, Tm : AnsiString; W, P : TStrArr; Y, Mo, D, H, Mi, Se, V : Int64; K : LongInt;
Begin
  Result := False;
  S := TrimS(S0);
  Tz := LocalTz;
  If (S = '') Or (LowerS(S) = 'now') Then
  Begin
    T := NowUnix;
    Result := True;
    Exit;
  End;
  W := SplitWords(S);
  If (Length(W) = 2) And ParseInt(W[0], Y) And ParseInt(W[1], V) Then
  Begin
    T := Y;
    Tz := LongInt(V);
    Result := True;
    Exit;
  End;
  If (Length(W) = 1) And ParseInt(W[0], Y) Then
  Begin
    T := Y;
    Result := True;
    Exit;
  End;
  Dt := W[0];
  Tm := '';
  If Length(W) > 1 Then Tm := W[1];
  P := SplitStr(ReplaceChar(Dt, '/', '-'), '-');
  If Length(P) <> 3 Then Exit;
  If Not ParseInt(P[0], Y) Or Not ParseInt(P[1], Mo) Or Not ParseInt(P[2], D) Then Exit;
  H := 0; Mi := 0; Se := 0;
  If Tm <> '' Then
  Begin
    P := SplitStr(Tm, ':');
    If Length(P) >= 1 Then ParseInt(P[0], H);
    If Length(P) >= 2 Then ParseInt(P[1], Mi);
    If Length(P) >= 3 Then ParseInt(P[2], Se);
  End;
  If Length(W) > 2 Then
  Begin
    Tm := W[2];
    If (Length(Tm) = 5) And ((Tm[1] = '+') Or (Tm[1] = '-')) And ParseInt(Copy(Tm, 2, 4), V) Then
    Begin
      K := LongInt((V Div 100) * 3600 + (V Mod 100) * 60);
      If Tm[1] = '+' Then Tz := -K Else Tz := K;
    End;
  End;
  T := Int64(DaysFromCivil(Y, Mo, D)) * 86400 + H * 3600 + Mi * 60 + Se + Tz;
  Result := True;
End;

{ ---- messages ---- }

Procedure Abort_(S : AnsiString);
Begin
  FlushOut;
  ErrLn('abort: ' + S);
  Quit(255);
End;

Procedure AbortHint(S, Hint : AnsiString);
Begin
  FlushOut;
  ErrLn('abort: ' + S);
  ErrLn('(' + Hint + ')');
  Quit(255);
End;

Procedure Warn(S : AnsiString);
Begin
  FlushOut;
  ErrLn(S);
End;

Procedure Status_(S : AnsiString);
Begin
  If Not OptQuiet Then WrLn(S);
End;

Procedure Note(S : AnsiString);
Begin
  If OptVerbose Then WrLn(S);
End;

{ ---- configuration ---- }

Procedure CfgSet(Sec, Key, Val : AnsiString);
Var K : LongInt;
Begin
  For K := 0 To High(CfgSec) Do
    If (CfgSec[K] = Sec) And (CfgKey[K] = Key) Then
    Begin
      CfgVal[K] := Val;
      Exit;
    End;
  AddStr(CfgSec, Sec);
  AddStr(CfgKey, Key);
  AddStr(CfgVal, Val);
End;

Function CfgGet(Sec, Key, Def : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := Def;
  For K := 0 To High(CfgSec) Do
    If (CfgSec[K] = Sec) And (CfgKey[K] = Key) Then Result := CfgVal[K];
End;

Function CfgBool(Sec, Key : AnsiString; Def : Boolean) : Boolean;
Var V : AnsiString;
Begin
  V := LowerS(CfgGet(Sec, Key, ''));
  If V = '' Then Result := Def
  Else Result := (V = '1') Or (V = 'yes') Or (V = 'true') Or (V = 'on') Or (V = 'always');
End;

{ lit un fichier hgrc ([section], cle = valeur, lignes de suite, %include) }
Procedure CfgLoad(Path : AnsiString);
Var D, Sec, Key, L : AnsiString; Ls : TStrArr; K, P : LongInt;
Begin
  If Not FileRead(Path, D) Then Exit;
  Ls := SplitStr(ReplaceAll(D, #13, ''), #10);
  Sec := '';
  Key := '';
  For K := 0 To High(Ls) Do
  Begin
    L := Ls[K];
    If (L <> '') And ((L[1] = ' ') Or (L[1] = #9)) And (Key <> '') And (TrimS(L) <> '') Then
    Begin
      CfgSet(Sec, Key, CfgGet(Sec, Key, '') + #10 + TrimS(L));
      Continue;
    End;
    L := TrimS(L);
    Key := '';
    If (L = '') Or (L[1] = '#') Or (L[1] = ';') Then Continue;
    If L[1] = '[' Then
    Begin
      P := Pos(']', L);
      If P > 0 Then Sec := TrimS(Copy(L, 2, P - 2));
      Continue;
    End;
    If StartsWith(L, '%include ') Then
    Begin
      CfgLoad(PathResolve(DirName(Path), TrimS(Copy(L, 10, Length(L)))));
      Continue;
    End;
    If StartsWith(L, '%unset ') Then
    Begin
      CfgSet(Sec, TrimS(Copy(L, 8, Length(L))), '');
      Continue;
    End;
    P := Pos('=', L);
    If P = 0 Then Continue;
    Key := TrimS(Copy(L, 1, P - 1));
    CfgSet(Sec, Key, TrimS(Copy(L, P + 1, Length(L))));
  End;
End;

Function HomeDir : AnsiString;
Begin
  Result := GetEnvVar('HOME');
  If Result = '' Then Result := GetEnvVar('USERPROFILE');
  If Result = '' Then
  Begin
    If IS_OS2 Then Result := 'C:\' Else Result := '.';
  End;
End;

{ fichiers de configuration de l'utilisateur : HGRCPATH, sinon
  ~/.hgrc et ~/mercurial.ini (OS2-Zero : C:\.hgrc, C:\MERCURIAL.INI) }
Procedure CfgLoadUser;
Var P : AnsiString; L : TStrArr; K : LongInt;
Begin
  If HasEnvVar('HGRCPATH') Then
  Begin
    P := GetEnvVar('HGRCPATH');
    If IS_OS2 Then L := SplitStr(P, ';') Else L := SplitStr(P, ':');
    For K := 0 To High(L) Do
      If L[K] <> '' Then
      Begin
        If DirExists(L[K]) Then CfgLoad(PathJoin(L[K], 'hgrc')) Else CfgLoad(L[K]);
      End;
    Exit;
  End;
  If IS_OS2 Then CfgLoad('C:\MERCURIAL.INI');
  CfgLoad(PathJoin(HomeDir, 'mercurial.ini'));
  CfgLoad(PathJoin(HomeDir, '.hgrc'));
End;

{ auteur : HGUSER, ui.username, EMAIL, sinon utilisateur@localhost }
Function HgUser : AnsiString;
Begin
  Result := GetEnvVar('HGUSER');
  If Result = '' Then Result := CfgGet('ui', 'username', '');
  If Result = '' Then Result := GetEnvVar('EMAIL');
  If Result = '' Then
  Begin
    Result := GetEnvVar('USER');
    If Result = '' Then Result := GetEnvVar('LOGNAME');
    If Result = '' Then Result := GetEnvVar('USERNAME');
    If Result = '' Then Result := 'os2user';
    Result := Result + '@localhost';
    Warn('no username found, using ''' + Result + ''' instead');
  End;
End;

{ partie courte de l'auteur (hg log -q, annotate -u) }
Function ShortUser(U : AnsiString) : AnsiString;
Var P : LongInt;
Begin
  Result := U;
  P := Pos('@', Result);
  If P > 0 Then Result := Copy(Result, 1, P - 1);
  P := Pos('<', Result);
  If P > 0 Then Result := Copy(Result, P + 1, Length(Result));
  P := Pos(' ', Result);
  If P > 0 Then Result := Copy(Result, 1, P - 1);
  P := Pos('.', Result);
  If P > 0 Then Result := Copy(Result, 1, P - 1);
End;

{ ==================================================================== }
{ Partie 8 - Revlog (format 1 de Mercurial) et deltas binaires (bdiff)  }
{ ==================================================================== }

{ Un revlog est un fichier d'index (.i) de 64 octets par revision :
    6 octets  position des donnees (la premiere entree porte a la place
              l'en-tete : version 1, drapeaux 1 shl 16 inline, 1 shl 17
              generaldelta)
    2 octets  drapeaux de la revision
    4 octets  longueur compressee, 4 octets longueur du texte
    4 octets  revision de base (debut de chaine, ou base du delta en
              generaldelta), 4 octets revision du changeset (linkrev)
    4 + 4     parents (-1 : aucun), 32 octets nodeid (20 utilises)
  Les donnees sont dans le .i (inline) ou dans le .d. Un morceau commence
  par 'x' (zlib), 'u' (non compresse), #0 (brut) ; '(' est zstd (non pris
  en charge). Le texte d'une revision = texte de base + deltas binaires
  (debut, fin, longueur, donnees ; entiers 32 bits gros-boutistes).
  nodeid = SHA-1(min(p1, p2) + max(p1, p2) + texte).
  Zero Hg ecrit des revlogs inline, generaldelta, morceaux non compresses
  ('u'), deltas contre la revision precedente : format lu par Mercurial. }

Const
  RL_INLINE = $10000;
  RL_GD = $20000;

Type
  TRevlog = Record
    IdxPath, DatPath : AnsiString;
    Inline, GD : Boolean;
    Header : LongInt;
    N : LongInt;
    Off : Array Of Int64;
    CLen, ULen, Base, Link, P1, P2, Flg, DPos : TIntArr;
    Node : TStrArr;
    Idx, Dat : AnsiString;        { contenu des fichiers }
    CacheRev : LongInt;
    CacheText : AnsiString;
    Dirty : Boolean;
    Loaded : Boolean;
  End;

Var
  RL : Array Of TRevlog;          { revlogs ouverts (poignee = indice) }
  NullId : AnsiString;            { 20 octets nuls }

Function Zeros(N : LongInt) : AnsiString;
Begin
  SetLength(Result, N);
  If N > 0 Then FillChar(Result[1], N, 0);
End;

Function BE32(V : LongInt) : AnsiString;
Begin
  SetLength(Result, 4);
  Result[1] := Chr((V Shr 24) And 255);
  Result[2] := Chr((V Shr 16) And 255);
  Result[3] := Chr((V Shr 8) And 255);
  Result[4] := Chr(V And 255);
End;

Function RdBE32(S : AnsiString; P : LongInt) : LongInt;
Begin
  Result := LongInt((LongWord(Ord(S[P])) Shl 24) Or (LongWord(Ord(S[P + 1])) Shl 16) Or
    (LongWord(Ord(S[P + 2])) Shl 8) Or LongWord(Ord(S[P + 3])));
End;

Function RdBE16(S : AnsiString; P : LongInt) : LongInt;
Begin
  Result := (Ord(S[P]) Shl 8) Or Ord(S[P + 1]);
End;

Function BytesEq(A, B : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  If Length(A) <> Length(B) Then Exit;
  For K := 1 To Length(A) Do
    If A[K] <> B[K] Then Exit;
  Result := True;
End;

Function BytesLess(A, B : AnsiString) : Boolean;
Var K, N : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
    If A[K] <> B[K] Then
    Begin
      Result := Ord(A[K]) < Ord(B[K]);
      Exit;
    End;
  Result := Length(A) < Length(B);
End;

Function HexNode(N : AnsiString) : AnsiString;
Begin
  Result := LowerS(HexStr(N));
End;

Function ShortHex(N : AnsiString) : AnsiString;
Begin
  Result := Copy(HexNode(N), 1, 12);
End;

Function HashRev(Text, P1, P2 : AnsiString) : AnsiString;
Var C : TSha1;
Begin
  Sha1Init(C);
  If BytesLess(P2, P1) Then
  Begin
    Sha1Update(C, @P2[1], 20);
    Sha1Update(C, @P1[1], 20);
  End
  Else
  Begin
    Sha1Update(C, @P1[1], 20);
    Sha1Update(C, @P2[1], 20);
  End;
  If Text <> '' Then Sha1Update(C, @Text[1], Length(Text));
  Result := Sha1Final(C);
End;

{ applique un delta binaire }
Function ApplyPatch(Base, Patch : AnsiString) : AnsiString;
Var P, St, En, Ln, Last : LongInt; B : TSBuf;
Begin
  SBInit(B);
  P := 1;
  Last := 0;
  While P + 11 <= Length(Patch) Do
  Begin
    St := RdBE32(Patch, P);
    En := RdBE32(Patch, P + 4);
    Ln := RdBE32(Patch, P + 8);
    Inc(P, 12);
    If (St < Last) Or (En < St) Or (En > Length(Base)) Then
    Begin
      ErrLn('abort: patch cannot be decoded');
      Quit(255);
    End;
    If St > Last Then SBAdd(B, Copy(Base, Last + 1, St - Last));
    If Ln > 0 Then SBAdd(B, Copy(Patch, P, Ln));
    Inc(P, Ln);
    Last := En;
  End;
  If Last < Length(Base) Then SBAdd(B, Copy(Base, Last + 1, Length(Base) - Last));
  Result := SBText(B);
End;

{ delta binaire par lignes (Myers) de A vers B }
Function MakePatch(A, B : AnsiString) : AnsiString;
Var LA, LB : TLines; MA, MB : TIntArr; OffA : TIntArr; I, J, K, I0, J0 : LongInt; Out_, Ins : TSBuf;
Begin
  LA := SplitLines(A);
  LB := SplitLines(B);
  DiffMatch(LA, LB, MA, MB);
  SetLength(OffA, Length(LA) + 1);
  OffA[0] := 0;
  For K := 0 To High(LA) Do OffA[K + 1] := OffA[K] + Length(LA[K]);
  SBInit(Out_);
  I := 0;
  J := 0;
  While (I < Length(LA)) Or (J < Length(LB)) Do
  Begin
    If (I < Length(LA)) And (J < Length(LB)) And (MA[I] = J) Then
    Begin
      Inc(I);
      Inc(J);
      Continue;
    End;
    I0 := I;
    J0 := J;
    While (I < Length(LA)) And (MA[I] < 0) Do Inc(I);
    While (J < Length(LB)) And (MB[J] < 0) Do Inc(J);
    If (I = I0) And (J = J0) Then
    Begin
      { ne devrait pas arriver : avancer prudemment }
      If I < Length(LA) Then Inc(I);
      If J < Length(LB) Then Inc(J);
    End;
    SBInit(Ins);
    For K := J0 To J - 1 Do SBAdd(Ins, LB[K]);
    SBAdd(Out_, BE32(OffA[I0]) + BE32(OffA[I]) + BE32(Ins.L));
    If Ins.L > 0 Then SBAdd(Out_, SBText(Ins));
  End;
  Result := SBText(Out_);
End;

{ ---- lecture ---- }

Function RlOpen(IdxPath : AnsiString) : LongInt;
Var H, P, K : LongInt; Ofs : Int64; Hi : LongWord;
Begin
  H := Length(RL);
  SetLength(RL, H + 1);
  Result := H;
  RL[H].IdxPath := IdxPath;
  RL[H].DatPath := Copy(IdxPath, 1, Length(IdxPath) - 2) + '.d';
  RL[H].N := 0;
  RL[H].CacheRev := -1;
  RL[H].CacheText := '';
  RL[H].Dirty := False;
  RL[H].Idx := '';
  RL[H].Dat := '';
  RL[H].Inline := True;
  RL[H].GD := True;
  RL[H].Header := 1 Or RL_INLINE Or RL_GD;
  RL[H].Loaded := True;
  If Not FileRead(IdxPath, RL[H].Idx) Or (Length(RL[H].Idx) < 4) Then
  Begin
    RL[H].Idx := '';
    Exit;
  End;
  RL[H].Header := RdBE32(RL[H].Idx, 1);
  If (RL[H].Header And $FFFF) <> 1 Then
  Begin
    If (RL[H].Header And $FFFF) = 0 Then
      Abort_('revlog version 0 is not supported: ' + IdxPath)
    Else
      Abort_('unknown revlog version ' + IStr(RL[H].Header And $FFFF) + ' (revlogv2 is not supported): ' + IdxPath);
  End;
  RL[H].Inline := (RL[H].Header And RL_INLINE) <> 0;
  RL[H].GD := (RL[H].Header And RL_GD) <> 0;
  If Not RL[H].Inline Then
    If Not FileRead(RL[H].DatPath, RL[H].Dat) Then RL[H].Dat := '';
  P := 1;
  K := 0;
  While P + 63 <= Length(RL[H].Idx) Do
  Begin
    If K >= Length(RL[H].CLen) Then
    Begin
      SetLength(RL[H].Off, K * 2 + 16);
      SetLength(RL[H].CLen, K * 2 + 16);
      SetLength(RL[H].ULen, K * 2 + 16);
      SetLength(RL[H].Base, K * 2 + 16);
      SetLength(RL[H].Link, K * 2 + 16);
      SetLength(RL[H].P1, K * 2 + 16);
      SetLength(RL[H].P2, K * 2 + 16);
      SetLength(RL[H].Flg, K * 2 + 16);
      SetLength(RL[H].DPos, K * 2 + 16);
      SetLength(RL[H].Node, K * 2 + 16);
    End;
    If K = 0 Then Ofs := 0
    Else
    Begin
      Hi := LongWord(RdBE16(RL[H].Idx, P));
      Ofs := Int64(Hi) * 4294967296 + Int64(LongWord(RdBE32(RL[H].Idx, P + 2)));
    End;
    RL[H].Off[K] := Ofs;
    RL[H].Flg[K] := RdBE16(RL[H].Idx, P + 6);
    RL[H].CLen[K] := RdBE32(RL[H].Idx, P + 8);
    RL[H].ULen[K] := RdBE32(RL[H].Idx, P + 12);
    RL[H].Base[K] := RdBE32(RL[H].Idx, P + 16);
    RL[H].Link[K] := RdBE32(RL[H].Idx, P + 20);
    RL[H].P1[K] := RdBE32(RL[H].Idx, P + 24);
    RL[H].P2[K] := RdBE32(RL[H].Idx, P + 28);
    RL[H].Node[K] := Copy(RL[H].Idx, P + 32, 20);
    If RL[H].Inline Then
    Begin
      RL[H].DPos[K] := P + 64;
      P := P + 64 + RL[H].CLen[K];
    End
    Else
    Begin
      RL[H].DPos[K] := LongInt(Ofs) + 1;
      P := P + 64;
    End;
    Inc(K);
  End;
  RL[H].N := K;
End;

Function RlFind(H : LongInt; Node : AnsiString) : LongInt;
Var K : LongInt;
Begin
  For K := RL[H].N - 1 DownTo 0 Do
    If BytesEq(RL[H].Node[K], Node) Then
    Begin
      Result := K;
      Exit;
    End;
  Result := -1;
End;

Function RlNode(H, R : LongInt) : AnsiString;
Begin
  If (R < 0) Or (R >= RL[H].N) Then Result := NullId Else Result := RL[H].Node[R];
End;

{ inflate sans taille connue : tailles croissantes }
Function InflateAny(D : AnsiString) : AnsiString;
Var Cap, Got : LongInt; Ok : Boolean;
Begin
  Result := '';
  If Length(D) < 2 Then Exit;
  Cap := Length(D) * 4 + 65536;
  Repeat
    SetLength(Result, Cap);
    IxSrc := PEABuffer(Pointer(PtrInt(@D[1])));
    IxDst := PEABuffer(Pointer(PtrInt(@Result[1])));
    Got := IxInflate(2, Length(D) - 2, Cap);
    If (Got >= 0) And (Got < Cap) Then
    Begin
      SetLength(Result, Got);
      Exit;
    End;
    If Cap > 256 * 1024 * 1024 Then Break;
    Cap := Cap * 4;
  Until False;
  Abort_('cannot decompress the changegroup');
  If Ok Then ;
End;

Function RlChunk(H, R : LongInt) : AnsiString;
Var C : AnsiString; Ok : Boolean;
Begin
  If RL[H].Inline Then C := Copy(RL[H].Idx, RL[H].DPos[R], RL[H].CLen[R])
  Else C := Copy(RL[H].Dat, RL[H].DPos[R], RL[H].CLen[R]);
  If C = '' Then
  Begin
    Result := '';
    Exit;
  End;
  Case C[1] Of
    #0 : Result := C;
    'u' : Result := Copy(C, 2, Length(C));
    'x' :
      Begin
        { taille inconnue pour un delta : essayer des tailles croissantes }
        Result := ZlibInflate(C, RL[H].ULen[R], Ok);
        If Not Ok Then Result := InflateAny(C);
      End;
    '(' : Abort_('zstd compressed revlog is not supported by Zero Hg: ' + RL[H].IdxPath +
            ' (create the repository with --config format.revlog-compression=zlib)');
  Else
    Abort_('unknown compression type ' + Bq(C[1]) + ' in ' + RL[H].IdxPath);
  End;
End;

{ texte complet d'une revision (chaine de deltas) }
Function RlText(H, R : LongInt) : AnsiString;
Var Chain : TIntArr; N, C, K : LongInt; T : AnsiString;
Begin
  If (R < 0) Or (R >= RL[H].N) Then
  Begin
    Result := '';
    Exit;
  End;
  If RL[H].CacheRev = R Then
  Begin
    Result := RL[H].CacheText;
    Exit;
  End;
  SetLength(Chain, 0);
  N := 0;
  C := R;
  Repeat
    If (RL[H].CacheRev = C) And (C <> R) Then Break;
    SetLength(Chain, N + 1);
    Chain[N] := C;
    Inc(N);
    If RL[H].GD Then
    Begin
      If RL[H].Base[C] = C Then Break;
      If (RL[H].Base[C] < 0) Or (RL[H].Base[C] > C) Then Break;
      C := RL[H].Base[C];
    End
    Else
    Begin
      If RL[H].Base[C] = C Then Break;
      Dec(C);
      If C < RL[H].Base[R] Then Break;
    End;
    If N > 100000 Then Break;
  Until False;
  K := N - 1;
  If (RL[H].CacheRev = C) And (C <> Chain[K]) Then T := RL[H].CacheText
  Else
  Begin
    T := RlChunk(H, Chain[K]);
    Dec(K);
  End;
  While K >= 0 Do
  Begin
    T := ApplyPatch(T, RlChunk(H, Chain[K]));
    Dec(K);
  End;
  RL[H].CacheRev := R;
  RL[H].CacheText := T;
  Result := T;
End;

{ longueur de la chaine de deltas de R et taille cumulee }
Procedure RlChainInfo(H, R : LongInt; Var Len, Size : LongInt);
Var C : LongInt;
Begin
  Len := 0;
  Size := 0;
  C := R;
  While (C >= 0) And (C < RL[H].N) Do
  Begin
    Inc(Len);
    Size := Size + RL[H].CLen[C];
    If RL[H].Base[C] = C Then Break;
    If RL[H].GD Then C := RL[H].Base[C] Else Dec(C);
    If Len > 100000 Then Break;
  End;
End;

{ ajoute une revision (si son nodeid n'existe pas deja) ; rend son numero }
Function RlAdd(H : LongInt; Text : AnsiString; Link, P1, P2 : LongInt) : LongInt;
Var Node, Chunk, Prev, Entry : AnsiString; R, Base, CLn, CSz : LongInt; Ofs : Int64;
Begin
  Node := HashRev(Text, RlNode(H, P1), RlNode(H, P2));
  Result := RlFind(H, Node);
  If Result >= 0 Then Exit;
  R := RL[H].N;
  { delta contre la revision precedente, ou texte complet }
  Base := R;
  Chunk := Text;
  If R > 0 Then
  Begin
    RlChainInfo(H, R - 1, CLn, CSz);
    If (CLn < 200) And (CSz < 2 * Length(Text) + 1024) Then
    Begin
      Prev := RlText(H, R - 1);
      Chunk := MakePatch(Prev, Text);
      If Length(Chunk) < Length(Text) Then
      Begin
        If RL[H].GD Then Base := R - 1 Else Base := RL[H].Base[R - 1];
        { sans generaldelta, la base est le debut de la chaine }
        If (Not RL[H].GD) And (Base > R - 1) Then Base := R - 1;
      End
      Else Chunk := Text;
    End;
  End;
  If (Base = R) Then Chunk := Text;
  If (Chunk <> '') And (Chunk[1] <> #0) Then Chunk := 'u' + Chunk;
  { position des donnees }
  If R = 0 Then Ofs := 0
  Else Ofs := RL[H].Off[R - 1] + RL[H].CLen[R - 1];
  If R >= Length(RL[H].CLen) Then
  Begin
    SetLength(RL[H].Off, R * 2 + 16);
    SetLength(RL[H].CLen, R * 2 + 16);
    SetLength(RL[H].ULen, R * 2 + 16);
    SetLength(RL[H].Base, R * 2 + 16);
    SetLength(RL[H].Link, R * 2 + 16);
    SetLength(RL[H].P1, R * 2 + 16);
    SetLength(RL[H].P2, R * 2 + 16);
    SetLength(RL[H].Flg, R * 2 + 16);
    SetLength(RL[H].DPos, R * 2 + 16);
    SetLength(RL[H].Node, R * 2 + 16);
  End;
  RL[H].Off[R] := Ofs;
  RL[H].Flg[R] := 0;
  RL[H].CLen[R] := Length(Chunk);
  RL[H].ULen[R] := Length(Text);
  RL[H].Base[R] := Base;
  RL[H].Link[R] := Link;
  RL[H].P1[R] := P1;
  RL[H].P2[R] := P2;
  RL[H].Node[R] := StrClone(Node);
  { entree d'index }
  { 6 octets de position + 2 de drapeaux : la valeur 64 bits est
    position shl 16 or drapeaux ; l'entree 0 porte l'en-tete }
  If R = 0 Then Entry := BE32(RL[H].Header) + BE32(0)
  Else Entry := BE32(LongInt((Ofs Shr 16) And $FFFFFFFF)) + BE32(LongInt((Ofs And $FFFF) Shl 16));
  Entry := Entry + BE32(Length(Chunk)) + BE32(Length(Text)) + BE32(Base) + BE32(Link) + BE32(P1) + BE32(P2) +
    Node + Zeros(12);
  If RL[H].Inline Then
  Begin
    RL[H].DPos[R] := Length(RL[H].Idx) + 65;
    RL[H].Idx := RL[H].Idx + Entry + Chunk;
  End
  Else
  Begin
    RL[H].DPos[R] := Length(RL[H].Dat) + 1;
    RL[H].Idx := RL[H].Idx + Entry;
    RL[H].Dat := RL[H].Dat + Chunk;
  End;
  RL[H].N := R + 1;
  RL[H].Dirty := True;
  RL[H].CacheRev := R;
  RL[H].CacheText := Text;
  Result := R;
End;

{ ecrit le revlog s'il a change }
Procedure RlSave(H : LongInt);
Begin
  If Not RL[H].Dirty Then Exit;
  MakeDirs(DirName(RL[H].IdxPath));
  If Not FileWrite(RL[H].IdxPath, RL[H].Idx) Then Abort_('could not write ' + RL[H].IdxPath);
  If Not RL[H].Inline Then
    If Not FileWrite(RL[H].DatPath, RL[H].Dat) Then Abort_('could not write ' + RL[H].DatPath);
  RL[H].Dirty := False;
End;

{ revisions sans enfant }
Function RlHeads(H : LongInt) : TIntArr;
Var Child : Array Of Boolean; K, N : LongInt;
Begin
  SetLength(Child, RL[H].N + 1);
  For K := 0 To RL[H].N - 1 Do Child[K] := False;
  For K := 0 To RL[H].N - 1 Do
  Begin
    If RL[H].P1[K] >= 0 Then Child[RL[H].P1[K]] := True;
    If RL[H].P2[K] >= 0 Then Child[RL[H].P2[K]] := True;
  End;
  SetLength(Result, 0);
  N := 0;
  For K := RL[H].N - 1 DownTo 0 Do
    If Not Child[K] Then
    Begin
      SetLength(Result, N + 1);
      Result[N] := K;
      Inc(N);
    End;
End;

{ ==================================================================== }
{ Partie 9 - Depot : .hg, requires, store, changelog, manifest          }
{ ==================================================================== }

Type
  TChange = Record
    Manifest, User, Extra, Branch, Desc : AnsiString;
    Time : Int64;
    Tz : LongInt;
    Files : TStrArr;
    Closed : Boolean;
  End;

  TManifest = Record
    Paths, Nodes, Flags : TStrArr;
  End;

Var
  RepoRoot : AnsiString;          { racine de la copie de travail }
  HgDir, StoreDir : AnsiString;   { .hg et son store }
  Requires : TStrArr;
  UseStore, UseFncache, UseDotencode, UseGD : Boolean;
  CL, MF : LongInt;               { changelog, manifest (poignees) }
  FlName : TStrArr;               { filelogs ouverts }
  FlHandle : TIntArr;
  FnCache : TStrArr;
  FnCacheLoaded, FnCacheDirty : Boolean;
  StoreLocked : Boolean;

Function NodeOfHex(S : AnsiString) : AnsiString;
Begin
  Result := UnHex(S);
  If Length(Result) <> 20 Then Result := NullId;
End;

Function IsNull(N : AnsiString) : Boolean;
Begin
  Result := (N = '') Or BytesEq(N, NullId);
End;

{ ---- encodage des noms du store (store.py : _hybridencode) ---- }

Function HexByte(B : LongInt) : AnsiString;
Var T : AnsiString;
Begin
  T := '0123456789abcdef';
  Result := '~' + T[(B Shr 4) + 1] + T[(B And 15) + 1];
End;

Function EncodeDirs(P : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(P, '.hg/', '.hg.hg/');
  Result := ReplaceAll(Result, '.i/', '.i.hg/');
  Result := ReplaceAll(Result, '.d/', '.d.hg/');
End;

Function EncodeChars(P : AnsiString) : AnsiString;
Var K, C : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := 1 To Length(P) Do
  Begin
    C := Ord(P[K]);
    If (C >= 65) And (C <= 90) Then SBAdd(B, '_' + Chr(C + 32))
    Else If P[K] = '_' Then SBAdd(B, '__')
    Else If (C < 32) Or (C >= 126) Or (Pos(P[K], '\:*?"<>|') > 0) Then SBAdd(B, HexByte(C))
    Else SBAddC(B, P[K]);
  End;
  Result := SBText(B);
End;

Function AuxEncode(P : AnsiString) : AnsiString;
Var L : TStrArr; K, D : LongInt; N, Stem : AnsiString;
Begin
  L := SplitStr(P, '/');
  For K := 0 To High(L) Do
  Begin
    N := L[K];
    If N = '' Then Continue;
    If UseDotencode And ((N[1] = '.') Or (N[1] = ' ')) Then
      N := HexByte(Ord(N[1])) + Copy(N, 2, Length(N))
    Else
    Begin
      D := Pos('.', N);
      If D = 0 Then D := Length(N) + 1;
      Stem := Copy(N, 1, 3);
      If ((D = 4) And ((Stem = 'aux') Or (Stem = 'con') Or (Stem = 'prn') Or (Stem = 'nul'))) Or
         ((D = 5) And (N[4] >= '1') And (N[4] <= '9') And ((Stem = 'com') Or (Stem = 'lpt'))) Then
        N := Copy(N, 1, 2) + HexByte(Ord(N[3])) + Copy(N, 4, Length(N));
    End;
    If (N[Length(N)] = '.') Or (N[Length(N)] = ' ') Then
      N := Copy(N, 1, Length(N) - 1) + HexByte(Ord(N[Length(N)]));
    L[K] := N;
  End;
  Result := JoinStr(L, '/');
End;

{ chemin dans le store d'un fichier "data/xxx.i" }
Function StoreName(P : AnsiString) : AnsiString;
Begin
  If Not UseStore Then
  Begin
    Result := P;
    Exit;
  End;
  If UseFncache Then
  Begin
    Result := AuxEncode(EncodeChars(EncodeDirs(P)));
    If Length(Result) > 120 Then
      Abort_('path too long for the store (hashed encoding not supported): ' + P);
  End
  Else Result := EncodeChars(EncodeDirs(P));
End;

Function StorePath(P : AnsiString) : AnsiString;
Begin
  Result := PathJoin(StoreDir, ToNative(StoreName(P)));
End;

Procedure LoadFnCache;
Var D : AnsiString; L : TStrArr; K : LongInt;
Begin
  If FnCacheLoaded Then Exit;
  FnCacheLoaded := True;
  SetLength(FnCache, 0);
  If Not FileRead(PathJoin(StoreDir, 'fncache'), D) Then Exit;
  L := SplitStr(D, #10);
  For K := 0 To High(L) Do
    If L[K] <> '' Then AddStr(FnCache, L[K]);
End;

Procedure FnCacheAdd(P : AnsiString);
Begin
  If Not UseFncache Then Exit;
  LoadFnCache;
  If IndexStr(FnCache, P) >= 0 Then Exit;
  AddStr(FnCache, P);
  FnCacheDirty := True;
End;

Procedure SaveFnCache;
Var B : TSBuf; K : LongInt;
Begin
  If Not FnCacheDirty Then Exit;
  SBInit(B);
  For K := 0 To High(FnCache) Do SBAdd(B, FnCache[K] + #10);
  FileWrite(PathJoin(StoreDir, 'fncache'), SBText(B));
  FnCacheDirty := False;
End;

{ ---- ouverture du depot ---- }

Function FindRoot(Start : AnsiString) : AnsiString;
Var D, P : AnsiString;
Begin
  D := Start;
  Repeat
    If DirExists(PathJoin(D, '.hg')) Then
    Begin
      Result := D;
      Exit;
    End;
    P := DirName(D);
    If (P = D) Or (P = '') Then Break;
    D := P;
  Until False;
  Result := '';
End;

Function HasReq(R : AnsiString) : Boolean;
Begin
  Result := IndexStr(Requires, R) >= 0;
End;

Procedure ReadRequires(Path : AnsiString);
Var D : AnsiString; L : TStrArr; K : LongInt;
Begin
  If Not FileRead(Path, D) Then Exit;
  L := SplitStr(ReplaceAll(D, #13, ''), #10);
  For K := 0 To High(L) Do
    If L[K] <> '' Then AddUnique(Requires, L[K]);
End;

Procedure OpenStore;
Var K : LongInt; R : AnsiString;
Begin
  SetLength(Requires, 0);
  ReadRequires(PathJoin(HgDir, 'requires'));
  UseStore := HasReq('store');
  If UseStore Then StoreDir := PathJoin(HgDir, 'store') Else StoreDir := HgDir;
  If HasReq('share-safe') Then ReadRequires(PathJoin(StoreDir, 'requires'));
  If HasReq('shared') Or HasReq('relshared') Then
    Abort_('shared repositories are not supported by Zero Hg');
  For K := 0 To High(Requires) Do
  Begin
    R := Requires[K];
    If (R <> 'revlogv1') And (R <> 'store') And (R <> 'fncache') And (R <> 'dotencode') And
       (R <> 'generaldelta') And (R <> 'sparserevlog') And (R <> 'share-safe') And
       (R <> 'revlog-compression-zstd') And (R <> 'persistent-nodemap') And
       (R <> 'internal-phase') And (R <> 'bookmarksinstore') And (R <> 'exp-sharesafe') And
       (R <> 'treemanifest-not') Then
      AbortHint('repository requires features unknown to this Mercurial: ' + R,
        'see https://mercurial-scm.org/wiki/MissingRequirement for more information');
  End;
  UseFncache := UseStore And HasReq('fncache');
  UseDotencode := UseFncache And HasReq('dotencode');
  UseGD := HasReq('generaldelta');
  FnCacheLoaded := False;
  FnCacheDirty := False;
  SetLength(RL, 0);
  SetLength(FlName, 0);
  SetLength(FlHandle, 0);
  CL := RlOpen(PathJoin(StoreDir, '00changelog.i'));
  { un changelog neuf : sans generaldelta, comme Mercurial }
  If RL[CL].N = 0 Then RL[CL].Header := 1 Or RL_INLINE;
  MF := RlOpen(PathJoin(StoreDir, '00manifest.i'));
  If (RL[MF].N = 0) And Not UseGD Then RL[MF].Header := 1 Or RL_INLINE;
  If RL[MF].N = 0 Then
  Begin
    RL[MF].GD := UseGD;
    If UseGD Then RL[MF].Header := 1 Or RL_INLINE Or RL_GD;
  End;
  RL[CL].GD := (RL[CL].Header And RL_GD) <> 0;
End;

Procedure OpenRepoAt(Root : AnsiString);
Begin
  RepoRoot := Root;
  HgDir := PathJoin(Root, '.hg');
  If Not DirExists(HgDir) Then Abort_('repository ' + Root + ' not found');
  CfgLoad(PathJoin(HgDir, 'hgrc'));
  OpenStore;
End;

{ filelog d'un fichier suivi (chemin '/' relatif a la racine) }
Function Filelog(Path : AnsiString) : LongInt;
Var K, H : LongInt;
Begin
  K := IndexStr(FlName, Path);
  If K >= 0 Then
  Begin
    Result := FlHandle[K];
    Exit;
  End;
  H := RlOpen(StorePath('data/' + Path + '.i'));
  If RL[H].N = 0 Then
  Begin
    RL[H].GD := UseGD;
    If UseGD Then RL[H].Header := 1 Or RL_INLINE Or RL_GD Else RL[H].Header := 1 Or RL_INLINE;
  End;
  AddStr(FlName, Path);
  SetLength(FlHandle, Length(FlName));
  FlHandle[High(FlHandle)] := H;
  Result := H;
End;

{ enregistre tous les revlogs modifies (filelogs, manifest, changelog en
  dernier : un changelog ne reference que des donnees deja ecrites) }
Procedure SaveAll;
Var K : LongInt;
Begin
  For K := 0 To High(FlName) Do
    If RL[FlHandle[K]].Dirty Then
    Begin
      If RL[FlHandle[K]].N > 0 Then
      Begin
        FnCacheAdd('data/' + FlName[K] + '.i');
        If Not RL[FlHandle[K]].Inline Then FnCacheAdd('data/' + FlName[K] + '.d');
      End;
      RlSave(FlHandle[K]);
    End;
  SaveFnCache;
  RlSave(MF);
  RlSave(CL);
  { index persistants de Mercurial : perimes, Mercurial les refait }
  If FileExists(PathJoin(StoreDir, '00changelog.n')) Then RemoveFile(PathJoin(StoreDir, '00changelog.n'));
  If FileExists(PathJoin(StoreDir, '00manifest.n')) Then RemoveFile(PathJoin(StoreDir, '00manifest.n'));
  If DirExists(PathJoin(HgDir, 'cache')) Then RemoveTree(PathJoin(HgDir, 'cache'));
End;

{ ---- changesets ---- }

Function UnescapeExtra(S : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  SBInit(B);
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        '0' : SBAdd(B, ChrS(0));
        'n' : SBAddC(B, #10);
        'r' : SBAddC(B, #13);
        '\' : SBAddC(B, '\');
      Else
        SBAddC(B, '\');
        SBAddC(B, S[K]);
      End;
    End
    Else SBAddC(B, S[K]);
    Inc(K);
  End;
  Result := SBText(B);
End;

Function EscapeExtra(S : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := 1 To Length(S) Do
    Case S[K] Of
      #0 : SBAdd(B, '\0');
      #10 : SBAdd(B, '\n');
      #13 : SBAdd(B, '\r');
      '\' : SBAdd(B, '\\');
    Else
      SBAddC(B, S[K]);
    End;
  Result := SBText(B);
End;

{ valeur d'une cle des "extra" (separes par #0) }
Function ExtraGet(Extra, Key : AnsiString) : AnsiString;
Var K, St : LongInt; Item : AnsiString;
Begin
  Result := '';
  St := 1;
  For K := 1 To Length(Extra) + 1 Do
    If (K > Length(Extra)) Or (Extra[K] = #0) Then
    Begin
      Item := UnescapeExtra(Copy(Extra, St, K - St));
      If StartsWith(Item, Key + ':') Then Result := Copy(Item, Length(Key) + 2, Length(Item));
      St := K + 1;
    End;
End;

Function ParseChange(T : AnsiString) : TChange;
Var P, Q, K : LongInt; L, W : TStrArr; Head : AnsiString; V : Int64;
Begin
  Result.Manifest := NullId;
  Result.User := '';
  Result.Time := 0;
  Result.Tz := 0;
  Result.Extra := '';
  Result.Branch := 'default';
  Result.Desc := '';
  Result.Closed := False;
  SetLength(Result.Files, 0);
  If T = '' Then Exit;
  P := Pos(#10#10, T);
  If P = 0 Then
  Begin
    Head := T;
    Result.Desc := '';
  End
  Else
  Begin
    Head := Copy(T, 1, P - 1);
    Result.Desc := Copy(T, P + 2, Length(T));
  End;
  L := SplitStr(Head, #10);
  If Length(L) > 0 Then Result.Manifest := NodeOfHex(L[0]);
  If Length(L) > 1 Then Result.User := L[1];
  If Length(L) > 2 Then
  Begin
    Q := Pos(' ', L[2]);
    If Q > 0 Then
    Begin
      ParseInt(Copy(L[2], 1, Q - 1), Result.Time);
      W := SplitStr(Copy(L[2], Q + 1, Length(L[2])), ' ');
      If (Length(W) > 0) And ParseInt(W[0], V) Then Result.Tz := LongInt(V);
      If Length(W) > 1 Then
      Begin
        Result.Extra := Copy(L[2], Q + 1 + Length(W[0]) + 1, Length(L[2]));
        Result.Branch := ExtraGet(Result.Extra, 'branch');
        If Result.Branch = '' Then Result.Branch := 'default';
        Result.Closed := ExtraGet(Result.Extra, 'close') <> '';
      End;
    End
    Else ParseInt(L[2], Result.Time);
  End;
  For K := 3 To High(L) Do AddStr(Result.Files, L[K]);
End;

Function GetChange(R : LongInt) : TChange;
Begin
  Result := ParseChange(RlText(CL, R));
End;

Function ChangeText(Mf, User : AnsiString; Time : Int64; Tz : LongInt; Extra : AnsiString;
  Const Files : TStrArr; Desc : AnsiString) : AnsiString;
Var B : TSBuf; K : LongInt;
Begin
  SBInit(B);
  SBAdd(B, HexNode(Mf) + #10 + User + #10 + IStr(Time) + ' ' + IStr(Tz));
  If Extra <> '' Then SBAdd(B, ' ' + Extra);
  SBAddC(B, #10);
  For K := 0 To High(Files) Do SBAdd(B, Files[K] + #10);
  SBAddC(B, #10);
  SBAdd(B, Desc);
  Result := SBText(B);
End;

{ ---- manifests ---- }

Function ParseManifest(T : AnsiString) : TManifest;
Var P, E, Z, N : LongInt; Line : AnsiString;
Begin
  SetLength(Result.Paths, 0);
  SetLength(Result.Nodes, 0);
  SetLength(Result.Flags, 0);
  N := 0;
  P := 1;
  While P <= Length(T) Do
  Begin
    E := PosFrom(#10, T, P);
    If E = 0 Then E := Length(T) + 1;
    Line := Copy(T, P, E - P);
    P := E + 1;
    Z := Pos(ChrS(0), Line);
    If Z = 0 Then Continue;
    If N >= Length(Result.Paths) Then
    Begin
      SetLength(Result.Paths, N * 2 + 16);
      SetLength(Result.Nodes, N * 2 + 16);
      SetLength(Result.Flags, N * 2 + 16);
    End;
    Result.Paths[N] := Copy(Line, 1, Z - 1);
    Result.Nodes[N] := UnHex(Copy(Line, Z + 1, 40));
    Result.Flags[N] := Copy(Line, Z + 41, Length(Line));
    Inc(N);
  End;
  SetLength(Result.Paths, N);
  SetLength(Result.Nodes, N);
  SetLength(Result.Flags, N);
End;

Function ManifestText(Const M : TManifest) : AnsiString;
Var B : TSBuf; K : LongInt; Z : AnsiString;
Begin
  SBInit(B);
  Z := ChrS(0);
  For K := 0 To High(M.Paths) Do
    SBAdd(B, M.Paths[K] + Z + HexNode(M.Nodes[K]) + M.Flags[K] + #10);
  Result := SBText(B);
End;

{ comparaison des chemins comme Mercurial (octets) }
Function MfFind(Const M : TManifest; P : AnsiString) : LongInt;
Var Lo, Hi, Mi : LongInt;
Begin
  Lo := 0;
  Hi := High(M.Paths);
  While Lo <= Hi Do
  Begin
    Mi := (Lo + Hi) Div 2;
    If M.Paths[Mi] = P Then
    Begin
      Result := Mi;
      Exit;
    End;
    If BytesLess(M.Paths[Mi], P) Then Lo := Mi + 1 Else Hi := Mi - 1;
  End;
  Result := -1;
End;

Procedure MfSet(Var M : TManifest; P, Node, Flag : AnsiString);
Var K, I, N : LongInt;
Begin
  K := MfFind(M, P);
  If K >= 0 Then
  Begin
    M.Nodes[K] := Node;
    M.Flags[K] := Flag;
    Exit;
  End;
  N := Length(M.Paths);
  I := 0;
  While (I < N) And BytesLess(M.Paths[I], P) Do Inc(I);
  SetLength(M.Paths, N + 1);
  SetLength(M.Nodes, N + 1);
  SetLength(M.Flags, N + 1);
  For K := N DownTo I + 1 Do
  Begin
    M.Paths[K] := M.Paths[K - 1];
    M.Nodes[K] := M.Nodes[K - 1];
    M.Flags[K] := M.Flags[K - 1];
  End;
  M.Paths[I] := P;
  M.Nodes[I] := Node;
  M.Flags[I] := Flag;
End;

Procedure MfDel(Var M : TManifest; P : AnsiString);
Var K, I : LongInt;
Begin
  K := MfFind(M, P);
  If K < 0 Then Exit;
  For I := K To High(M.Paths) - 1 Do
  Begin
    M.Paths[I] := M.Paths[I + 1];
    M.Nodes[I] := M.Nodes[I + 1];
    M.Flags[I] := M.Flags[I + 1];
  End;
  SetLength(M.Paths, Length(M.Paths) - 1);
  SetLength(M.Nodes, Length(M.Nodes) - 1);
  SetLength(M.Flags, Length(M.Flags) - 1);
End;

{ manifest du changeset R (-1 : vide) }
Function ManifestOf(R : LongInt) : TManifest;
Var C : TChange; M : LongInt;
Begin
  SetLength(Result.Paths, 0);
  SetLength(Result.Nodes, 0);
  SetLength(Result.Flags, 0);
  If R < 0 Then Exit;
  C := GetChange(R);
  If IsNull(C.Manifest) Then Exit;
  M := RlFind(MF, C.Manifest);
  If M < 0 Then Abort_('manifest of changeset ' + IStr(R) + ' not found (repository corrupted?)');
  Result := ParseManifest(RlText(MF, M));
End;

Function ManifestRev(R : LongInt) : LongInt;
Var C : TChange;
Begin
  Result := -1;
  If R < 0 Then Exit;
  C := GetChange(R);
  Result := RlFind(MF, C.Manifest);
End;

{ texte d'un fichier (sans les metadonnees de copie #1#10...#1#10) }
Function StripMeta(T : AnsiString) : AnsiString;
Var P : LongInt;
Begin
  Result := T;
  If (Length(T) >= 2) And (T[1] = #1) And (T[2] = #10) Then
  Begin
    P := PosFrom(#1#10, T, 3);
    If P > 0 Then Result := Copy(T, P + 2, Length(T));
  End;
End;

Function FileText(Path, Node : AnsiString) : AnsiString;
Var H, R : LongInt;
Begin
  Result := '';
  If IsNull(Node) Then Exit;
  H := Filelog(Path);
  R := RlFind(H, Node);
  If R < 0 Then Abort_(Path + '@' + ShortHex(Node) + ': no node');
  Result := StripMeta(RlText(H, R));
End;

{ texte stocke : un fichier qui commence par #1#10 est protege }
Function StoreText(T : AnsiString) : AnsiString;
Begin
  If (Length(T) >= 2) And (T[1] = #1) And (T[2] = #10) Then Result := #1#10#1#10 + T
  Else Result := T;
End;

Function FileAtRev(R : LongInt; Path : AnsiString; Var Found : Boolean) : AnsiString;
Var M : TManifest; K : LongInt;
Begin
  Result := '';
  M := ManifestOf(R);
  K := MfFind(M, Path);
  Found := K >= 0;
  If Found Then Result := FileText(Path, M.Nodes[K]);
End;

{ ---- graphe ---- }

Function Tip : LongInt;
Begin
  Result := RL[CL].N - 1;
End;

Function ParentRevs(R : LongInt; Var P1, P2 : LongInt) : Boolean;
Begin
  Result := (R >= 0) And (R < RL[CL].N);
  If Result Then
  Begin
    P1 := RL[CL].P1[R];
    P2 := RL[CL].P2[R];
  End
  Else
  Begin
    P1 := -1;
    P2 := -1;
  End;
End;

{ ancetres de R (R compris) : tableau de booleens sur tout le changelog }
Procedure Ancestors(R : LongInt; Var A : Array Of Boolean);
Var K : LongInt;
Begin
  For K := 0 To High(A) Do A[K] := False;
  If R < 0 Then Exit;
  A[R] := True;
  For K := R DownTo 0 Do
    If A[K] Then
    Begin
      If RL[CL].P1[K] >= 0 Then A[RL[CL].P1[K]] := True;
      If RL[CL].P2[K] >= 0 Then A[RL[CL].P2[K]] := True;
    End;
End;

Function IsAncestor(A, D : LongInt) : Boolean;
Var Anc : Array Of Boolean;
Begin
  If A < 0 Then
  Begin
    Result := True;
    Exit;
  End;
  If D < A Then
  Begin
    Result := False;
    Exit;
  End;
  SetLength(Anc, RL[CL].N + 1);
  Ancestors(D, Anc);
  Result := Anc[A];
End;

{ ancetre commun le plus recent }
Function CommonAncestor(A, B : LongInt) : LongInt;
Var AA, AB : Array Of Boolean; K : LongInt;
Begin
  Result := -1;
  If (A < 0) Or (B < 0) Then Exit;
  SetLength(AA, RL[CL].N + 1);
  SetLength(AB, RL[CL].N + 1);
  Ancestors(A, AA);
  Ancestors(B, AB);
  For K := RL[CL].N - 1 DownTo 0 Do
    If AA[K] And AB[K] Then
    Begin
      Result := K;
      Exit;
    End;
End;

Var
  BrCacheN : LongInt;
  BrCache : TStrArr;              { branche de chaque changeset }
  ClCacheN : TIntArr;

Function BranchOf(R : LongInt) : AnsiString;
Var K : LongInt; C : TChange;
Begin
  If R < 0 Then
  Begin
    Result := 'default';
    Exit;
  End;
  If BrCacheN <> RL[CL].N Then
  Begin
    SetLength(BrCache, RL[CL].N);
    SetLength(ClCacheN, RL[CL].N);
    For K := 0 To RL[CL].N - 1 Do
    Begin
      C := GetChange(K);
      BrCache[K] := C.Branch;
      If C.Closed Then ClCacheN[K] := 1 Else ClCacheN[K] := 0;
    End;
    BrCacheN := RL[CL].N;
  End;
  Result := BrCache[R];
End;

Function IsClosed(R : LongInt) : Boolean;
Begin
  BranchOf(R);
  Result := (R >= 0) And (ClCacheN[R] <> 0);
End;

{ tetes d'une branche (changesets sans enfant sur cette branche), du plus
  recent au plus ancien ; Closed : garder les tetes fermees }
Function BranchHeads(Br : AnsiString; WithClosed : Boolean) : TIntArr;
Var Child : Array Of Boolean; K, N : LongInt;
Begin
  SetLength(Child, RL[CL].N + 1);
  For K := 0 To RL[CL].N - 1 Do Child[K] := False;
  For K := 0 To RL[CL].N - 1 Do
    If BranchOf(K) = Br Then
    Begin
      If (RL[CL].P1[K] >= 0) And (BranchOf(RL[CL].P1[K]) = Br) Then Child[RL[CL].P1[K]] := True;
      If (RL[CL].P2[K] >= 0) And (BranchOf(RL[CL].P2[K]) = Br) Then Child[RL[CL].P2[K]] := True;
    End;
  SetLength(Result, 0);
  N := 0;
  For K := RL[CL].N - 1 DownTo 0 Do
    If (BranchOf(K) = Br) And Not Child[K] And (WithClosed Or Not IsClosed(K)) Then
    Begin
      SetLength(Result, N + 1);
      Result[N] := K;
      Inc(N);
    End;
End;

Function BranchNames : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := RL[CL].N - 1 DownTo 0 Do AddUnique(Result, BranchOf(K));
End;

{ ---- etiquettes ---- }

Var
  TagNames : TStrArr;
  TagRevs : TIntArr;
  TagLocal : Array Of Boolean;
  TagsLoaded : Boolean;

Procedure TagAdd(Name : AnsiString; R : LongInt; Local : Boolean);
Var K : LongInt;
Begin
  K := IndexStr(TagNames, Name);
  If K < 0 Then
  Begin
    AddStr(TagNames, Name);
    K := High(TagNames);
    SetLength(TagRevs, Length(TagNames));
    SetLength(TagLocal, Length(TagNames));
  End;
  TagRevs[K] := R;
  TagLocal[K] := Local;
End;

Procedure ParseTags(T : AnsiString; Local : Boolean);
Var L : TStrArr; K, P, R : LongInt; Nd : AnsiString;
Begin
  L := SplitStr(ReplaceAll(T, #13, ''), #10);
  For K := 0 To High(L) Do
  Begin
    P := Pos(' ', L[K]);
    If P <> 41 Then Continue;
    Nd := NodeOfHex(Copy(L[K], 1, 40));
    If IsNull(Nd) Then R := -2 Else R := RlFind(CL, Nd);
    If R = -1 Then Continue;
    TagAdd(TrimS(Copy(L[K], 42, Length(L[K]))), R, Local);
  End;
End;

Procedure LoadTags;
Var Hd : TIntArr; K, J : LongInt; T, D : AnsiString; Found : Boolean; NN : TStrArr; NR : TIntArr; NL : Array Of Boolean;
Begin
  If TagsLoaded Then Exit;
  TagsLoaded := True;
  SetLength(TagNames, 0);
  SetLength(TagRevs, 0);
  SetLength(TagLocal, 0);
  { .hgtags de chaque tete, de la plus ancienne a la plus recente }
  Hd := RlHeads(CL);
  For K := High(Hd) DownTo 0 Do
  Begin
    T := FileAtRev(Hd[K], '.hgtags', Found);
    If Found Then ParseTags(T, False);
  End;
  If FileRead(PathJoin(HgDir, 'localtags'), D) Then ParseTags(D, True);
  { retirer les etiquettes supprimees (nodeid nul) }
  SetLength(NN, 0);
  SetLength(NR, 0);
  SetLength(NL, 0);
  For K := 0 To High(TagNames) Do
    If TagRevs[K] >= 0 Then
    Begin
      AddStr(NN, TagNames[K]);
      J := High(NN);
      SetLength(NR, J + 1);
      SetLength(NL, J + 1);
      NR[J] := TagRevs[K];
      NL[J] := TagLocal[K];
    End;
  TagNames := NN;
  TagRevs := NR;
  TagLocal := NL;
End;

{ etiquettes d'un changeset (tip compris), triees }
Function TagsOf(R : LongInt) : TStrArr;
Var K : LongInt;
Begin
  LoadTags;
  SetLength(Result, 0);
  If (R = Tip) And (R >= 0) Then AddStr(Result, 'tip');
  For K := 0 To High(TagNames) Do
    If TagRevs[K] = R Then AddStr(Result, TagNames[K]);
End;

{ ---- designation des revisions ---- }

Var
  WdP1, WdP2 : LongInt;           { parents de la copie de travail }

Function LookupRev(S : AnsiString; Var R : LongInt) : Boolean;
Var V : Int64; K, Found : LongInt; Hx : AnsiString; Hd : TIntArr;
Begin
  Result := True;
  If (S = '.') Or (S = '') Then
  Begin
    R := WdP1;
    Exit;
  End;
  If S = 'null' Then
  Begin
    R := -1;
    Exit;
  End;
  If S = 'tip' Then
  Begin
    R := Tip;
    Exit;
  End;
  If ParseInt(S, V) Then
  Begin
    If V < 0 Then V := RL[CL].N + V;
    If (V >= -1) And (V < RL[CL].N) Then
    Begin
      R := LongInt(V);
      Exit;
    End;
  End;
  LoadTags;
  K := IndexStr(TagNames, S);
  If K >= 0 Then
  Begin
    R := TagRevs[K];
    Exit;
  End;
  { branche : sa tete la plus recente }
  If IndexStr(BranchNames, S) >= 0 Then
  Begin
    Hd := BranchHeads(S, True);
    If Length(Hd) > 0 Then
    Begin
      R := Hd[0];
      Exit;
    End;
  End;
  { prefixe hexadecimal }
  Hx := LowerS(S);
  Found := -1;
  If (Length(Hx) >= 1) And (Length(Hx) <= 40) Then
  Begin
    For K := 1 To Length(Hx) Do
      If Not (Hx[K] In ['0'..'9', 'a'..'f']) Then
      Begin
        Result := False;
        Exit;
      End;
    For K := 0 To RL[CL].N - 1 Do
      If StartsWith(HexNode(RL[CL].Node[K]), Hx) Then
      Begin
        If Found >= 0 Then Abort_('ambiguous identifier ' + Bq(S));
        Found := K;
      End;
    If Found >= 0 Then
    Begin
      R := Found;
      Exit;
    End;
    If StartsWith('0000000000000000000000000000000000000000', Hx) Then
    Begin
      R := -1;
      Exit;
    End;
  End;
  Result := False;
End;

Function RevOf(S : AnsiString) : LongInt;
Begin
  If Not LookupRev(S, Result) Then
    AbortHint('unknown revision ''' + S + '''', 'if ' + S + ' is a file, try `hg files ' + S + '`');
End;

{ liste de revisions : "3", "1:4", "4:1", ":2", "2:", "tip", "a::b" }
Function RevRange(S : AnsiString) : TIntArr;
Var P, A, B, K, N : LongInt; L, R : AnsiString;
Begin
  SetLength(Result, 0);
  P := Pos('::', S);
  If P > 0 Then
  Begin
    L := Copy(S, 1, P - 1);
    R := Copy(S, P + 2, Length(S));
  End
  Else
  Begin
    P := Pos(':', S);
    If P = 0 Then
    Begin
      SetLength(Result, 1);
      Result[0] := RevOf(S);
      Exit;
    End;
    L := Copy(S, 1, P - 1);
    R := Copy(S, P + 1, Length(S));
  End;
  If L = '' Then A := 0 Else A := RevOf(L);
  If R = '' Then B := Tip Else B := RevOf(R);
  N := 0;
  If A <= B Then
    For K := A To B Do
    Begin
      SetLength(Result, N + 1);
      Result[N] := K;
      Inc(N);
    End
  Else
    For K := A DownTo B Do
    Begin
      SetLength(Result, N + 1);
      Result[N] := K;
      Inc(N);
    End;
End;

{ ==================================================================== }
{ Partie 10 - Copie de travail : dirstate, .hgignore, etat des fichiers }
{ ==================================================================== }

{ dirstate (format 1) : parents (2 x 20 octets) puis, par fichier :
  etat ('n' normal, 'a' ajoute, 'r' retire, 'm' fusionne), mode, taille,
  date (entiers 32 bits gros-boutistes ; -1 : a verifier), longueur du
  nom, nom ("nom#0source" pour une copie). }

Var
  DsName : TStrArr;
  DsState : AnsiString;           { un caractere par fichier }
  DsMode, DsSize, DsMtime : TIntArr;
  DsP1, DsP2 : AnsiString;
  DsDirty : Boolean;
  DsCount : LongInt;

Function DsFind(P : AnsiString) : LongInt;
Var Lo, Hi, Mi : LongInt;
Begin
  Lo := 0;
  Hi := DsCount - 1;
  While Lo <= Hi Do
  Begin
    Mi := (Lo + Hi) Div 2;
    If DsName[Mi] = P Then
    Begin
      Result := Mi;
      Exit;
    End;
    If BytesLess(DsName[Mi], P) Then Lo := Mi + 1 Else Hi := Mi - 1;
  End;
  Result := -1;
End;

Procedure DsSet(P : AnsiString; St : Char; Mode, Size, Mtime : LongInt);
Var K, I : LongInt;
Begin
  K := DsFind(P);
  If K < 0 Then
  Begin
    I := 0;
    While (I < DsCount) And BytesLess(DsName[I], P) Do Inc(I);
    If DsCount >= Length(DsName) Then
    Begin
      SetLength(DsName, DsCount * 2 + 16);
      SetLength(DsMode, DsCount * 2 + 16);
      SetLength(DsSize, DsCount * 2 + 16);
      SetLength(DsMtime, DsCount * 2 + 16);
    End;
    SetLength(DsState, DsCount + 1);
    For K := DsCount DownTo I + 1 Do
    Begin
      DsName[K] := DsName[K - 1];
      DsState[K + 1] := DsState[K];
      DsMode[K] := DsMode[K - 1];
      DsSize[K] := DsSize[K - 1];
      DsMtime[K] := DsMtime[K - 1];
    End;
    Inc(DsCount);
    K := I;
    DsName[K] := P;
  End;
  DsState[K + 1] := St;
  DsMode[K] := Mode;
  DsSize[K] := Size;
  DsMtime[K] := Mtime;
  DsDirty := True;
End;

Procedure DsDel(P : AnsiString);
Var K, I : LongInt;
Begin
  K := DsFind(P);
  If K < 0 Then Exit;
  For I := K To DsCount - 2 Do
  Begin
    DsName[I] := DsName[I + 1];
    DsState[I + 1] := DsState[I + 2];
    DsMode[I] := DsMode[I + 1];
    DsSize[I] := DsSize[I + 1];
    DsMtime[I] := DsMtime[I + 1];
  End;
  Dec(DsCount);
  SetLength(DsState, DsCount);
  DsDirty := True;
End;

Function DsStateOf(P : AnsiString) : Char;
Var K : LongInt;
Begin
  K := DsFind(P);
  If K < 0 Then Result := '?' Else Result := DsState[K + 1];
End;

Procedure LoadDirstate;
Var D, Nm : AnsiString; P, L, Z : LongInt; Names : TStrArr; St : AnsiString; M, S, T : TIntArr; N : LongInt;
Begin
  DsCount := 0;
  SetLength(DsName, 0);
  DsState := '';
  DsP1 := NullId;
  DsP2 := NullId;
  DsDirty := False;
  If HasReq('dirstate-v2') Then Abort_('dirstate-v2 is not supported by Zero Hg');
  If Not FileRead(PathJoin(HgDir, 'dirstate'), D) Or (Length(D) < 40) Then Exit;
  DsP1 := Copy(D, 1, 20);
  DsP2 := Copy(D, 21, 20);
  P := 41;
  N := 0;
  SetLength(Names, 0);
  St := '';
  While P + 16 <= Length(D) Do
  Begin
    L := RdBE32(D, P + 13);
    Nm := Copy(D, P + 17, L);
    Z := Pos(ChrS(0), Nm);
    If Z > 0 Then Nm := Copy(Nm, 1, Z - 1);
    If N >= Length(Names) Then
    Begin
      SetLength(Names, N * 2 + 16);
      SetLength(M, N * 2 + 16);
      SetLength(S, N * 2 + 16);
      SetLength(T, N * 2 + 16);
    End;
    Names[N] := Nm;
    St := St + D[P];
    M[N] := RdBE32(D, P + 1);
    S[N] := RdBE32(D, P + 5);
    T[N] := RdBE32(D, P + 9);
    Inc(N);
    P := P + 17 + L;
  End;
  { les entrees peuvent ne pas etre triees : insertion une par une }
  For L := 0 To N - 1 Do DsSet(Names[L], St[L + 1], M[L], S[L], T[L]);
  DsDirty := False;
End;

Procedure SaveDirstate;
Var B : TSBuf; K : LongInt;
Begin
  If Not DsDirty Then Exit;
  SBInit(B);
  SBAdd(B, DsP1);
  SBAdd(B, DsP2);
  For K := 0 To DsCount - 1 Do
  Begin
    SBAddC(B, DsState[K + 1]);
    SBAdd(B, BE32(DsMode[K]) + BE32(DsSize[K]) + BE32(DsMtime[K]) + BE32(Length(DsName[K])));
    SBAdd(B, DsName[K]);
  End;
  If Not FileWrite(PathJoin(HgDir, 'dirstate'), SBText(B)) Then Abort_('could not write dirstate');
  DsDirty := False;
End;

Procedure SetParents(P1, P2 : AnsiString);
Begin
  DsP1 := StrClone(P1);
  DsP2 := StrClone(P2);
  DsDirty := True;
  WdP1 := RlFind(CL, DsP1);
  If IsNull(DsP2) Then WdP2 := -1 Else WdP2 := RlFind(CL, DsP2);
End;

{ ---- branche de la copie de travail ---- }

Function WdBranch : AnsiString;
Var D : AnsiString;
Begin
  If FileRead(PathJoin(HgDir, 'branch'), D) Then Result := TrimS(ReplaceAll(D, #13, ''))
  Else Result := '';
  If Result = '' Then Result := 'default';
End;

Procedure SetWdBranch(B : AnsiString);
Begin
  FileWrite(PathJoin(HgDir, 'branch'), B + #10);
End;

{ ---- expressions rationnelles (pour .hgignore) ---- }

{ petit moteur : machine de Pike sur un programme compile (CHAR, ANY,
  CLASS, SPLIT, JMP, BOL, EOL, MATCH) ; syntaxe : . [] [^] * + ? | ( )
  (?: ) ^ $ \d \w \s \x ; recherche ancree au debut (re.match). }

Const
  RX_CHAR = 1; RX_ANY = 2; RX_CLASS = 3; RX_SPLIT = 4; RX_JMP = 5;
  RX_BOL = 6; RX_EOL = 7; RX_MATCH = 8;
  RN_LIT = 1; RN_ANY = 2; RN_CLASS = 3; RN_BOL = 4; RN_EOL = 5; RN_CAT = 6;
  RN_ALT = 7; RN_STAR = 8; RN_PLUS = 9; RN_QUEST = 10; RN_EMPTY = 11;

Type
  TRxProg = Record
    Op, A, B : TIntArr;
    Cls : AnsiString;             { classes : 256 octets '0'/'1' chacune }
    N : LongInt;
    Ok : Boolean;
  End;

Var
  RnKind, RnA, RnB : TIntArr;
  RnCount : LongInt;
  RxSrc : AnsiString;
  RxPos : LongInt;
  RxCls : AnsiString;
  RxBad : Boolean;
  RxProg : TRxProg;

Function RnNew(K, A, B : LongInt) : LongInt;
Begin
  If RnCount >= Length(RnKind) Then
  Begin
    SetLength(RnKind, RnCount * 2 + 32);
    SetLength(RnA, RnCount * 2 + 32);
    SetLength(RnB, RnCount * 2 + 32);
  End;
  RnKind[RnCount] := K;
  RnA[RnCount] := A;
  RnB[RnCount] := B;
  Result := RnCount;
  Inc(RnCount);
End;

{ nouvelle classe ; rend son numero }
Function ClsNew : LongInt;
Var S : AnsiString;
Begin
  S := RepStr('0', 256);
  Result := Length(RxCls) Div 256;
  RxCls := RxCls + S;
End;

Procedure ClsSet(C, Ch : LongInt);
Begin
  RxCls[C * 256 + Ch + 1] := '1';
End;

Procedure ClsEscape(C : LongInt; E : Char);
Var K : LongInt;
Begin
  Case E Of
    'd' : For K := 48 To 57 Do ClsSet(C, K);
    'w' :
      Begin
        For K := 48 To 57 Do ClsSet(C, K);
        For K := 65 To 90 Do ClsSet(C, K);
        For K := 97 To 122 Do ClsSet(C, K);
        ClsSet(C, 95);
      End;
    's' :
      Begin
        ClsSet(C, 32); ClsSet(C, 9); ClsSet(C, 10); ClsSet(C, 13); ClsSet(C, 12); ClsSet(C, 11);
      End;
  Else
    ClsSet(C, Ord(E));
  End;
End;

Function RxAlt : LongInt; Forward;

Function RxAtom : LongInt;
Var C : Char; Cl, K, Lo, Hi : LongInt; Neg : Boolean;
Begin
  C := RxSrc[RxPos];
  Inc(RxPos);
  Case C Of
    '.' : Result := RnNew(RN_ANY, 0, 0);
    '^' : Result := RnNew(RN_BOL, 0, 0);
    '$' : Result := RnNew(RN_EOL, 0, 0);
    '(' :
      Begin
        If (RxPos + 1 <= Length(RxSrc)) And (RxSrc[RxPos] = '?') Then
        Begin
          Inc(RxPos);
          If (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] In [':', 'i']) Then Inc(RxPos);
        End;
        Result := RxAlt;
        If (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] = ')') Then Inc(RxPos) Else RxBad := True;
      End;
    '[' :
      Begin
        Cl := ClsNew;
        Neg := False;
        If (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] = '^') Then
        Begin
          Neg := True;
          Inc(RxPos);
        End;
        K := 0;
        While (RxPos <= Length(RxSrc)) And ((RxSrc[RxPos] <> ']') Or (K = 0)) Do
        Begin
          Inc(K);
          If (RxSrc[RxPos] = '\') And (RxPos < Length(RxSrc)) Then
          Begin
            ClsEscape(Cl, RxSrc[RxPos + 1]);
            Inc(RxPos, 2);
            Continue;
          End;
          Lo := Ord(RxSrc[RxPos]);
          If (RxPos + 2 <= Length(RxSrc)) And (RxSrc[RxPos + 1] = '-') And (RxSrc[RxPos + 2] <> ']') Then
          Begin
            Hi := Ord(RxSrc[RxPos + 2]);
            For Lo := Lo To Hi Do ClsSet(Cl, Lo);
            Inc(RxPos, 3);
          End
          Else
          Begin
            ClsSet(Cl, Lo);
            Inc(RxPos);
          End;
        End;
        If RxPos <= Length(RxSrc) Then Inc(RxPos) Else RxBad := True;
        If Neg Then
          For K := 0 To 255 Do
            If RxCls[Cl * 256 + K + 1] = '1' Then RxCls[Cl * 256 + K + 1] := '0'
            Else RxCls[Cl * 256 + K + 1] := '1';
        Result := RnNew(RN_CLASS, Cl, 0);
      End;
    '\' :
      Begin
        If RxPos > Length(RxSrc) Then
        Begin
          RxBad := True;
          Result := RnNew(RN_EMPTY, 0, 0);
          Exit;
        End;
        C := RxSrc[RxPos];
        Inc(RxPos);
        If C In ['d', 'w', 's'] Then
        Begin
          Cl := ClsNew;
          ClsEscape(Cl, C);
          Result := RnNew(RN_CLASS, Cl, 0);
        End
        Else If C In ['D', 'W', 'S'] Then
        Begin
          Cl := ClsNew;
          ClsEscape(Cl, Chr(Ord(C) + 32));
          For K := 0 To 255 Do
            If RxCls[Cl * 256 + K + 1] = '1' Then RxCls[Cl * 256 + K + 1] := '0'
            Else RxCls[Cl * 256 + K + 1] := '1';
          Result := RnNew(RN_CLASS, Cl, 0);
        End
        Else If C = 'n' Then Result := RnNew(RN_LIT, 10, 0)
        Else If C = 't' Then Result := RnNew(RN_LIT, 9, 0)
        Else Result := RnNew(RN_LIT, Ord(C), 0);
      End;
  Else
    Result := RnNew(RN_LIT, Ord(C), 0);
  End;
End;

Function RxPiece : LongInt;
Var A : LongInt;
Begin
  A := RxAtom;
  While (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] In ['*', '+', '?']) Do
  Begin
    Case RxSrc[RxPos] Of
      '*' : A := RnNew(RN_STAR, A, 0);
      '+' : A := RnNew(RN_PLUS, A, 0);
      '?' : A := RnNew(RN_QUEST, A, 0);
    End;
    Inc(RxPos);
    { quantificateur paresseux : meme langage reconnu }
    If (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] = '?') Then Inc(RxPos);
  End;
  Result := A;
End;

Function RxSeq : LongInt;
Var A : LongInt;
Begin
  Result := RnNew(RN_EMPTY, 0, 0);
  While (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] <> '|') And (RxSrc[RxPos] <> ')') Do
  Begin
    A := RxPiece;
    Result := RnNew(RN_CAT, Result, A);
  End;
End;

Function RxAlt : LongInt;
Var A : LongInt;
Begin
  Result := RxSeq;
  While (RxPos <= Length(RxSrc)) And (RxSrc[RxPos] = '|') Do
  Begin
    Inc(RxPos);
    A := RxSeq;
    Result := RnNew(RN_ALT, Result, A);
  End;
End;

Function RxEmit(Op, A, B : LongInt) : LongInt;
Begin
  If RxProg.N >= Length(RxProg.Op) Then
  Begin
    SetLength(RxProg.Op, RxProg.N * 2 + 32);
    SetLength(RxProg.A, RxProg.N * 2 + 32);
    SetLength(RxProg.B, RxProg.N * 2 + 32);
  End;
  RxProg.Op[RxProg.N] := Op;
  RxProg.A[RxProg.N] := A;
  RxProg.B[RxProg.N] := B;
  Result := RxProg.N;
  Inc(RxProg.N);
End;

Procedure RxGen(N : LongInt);
Var S, J, L1 : LongInt;
Begin
  Case RnKind[N] Of
    RN_LIT : RxEmit(RX_CHAR, RnA[N], 0);
    RN_ANY : RxEmit(RX_ANY, 0, 0);
    RN_CLASS : RxEmit(RX_CLASS, RnA[N], 0);
    RN_BOL : RxEmit(RX_BOL, 0, 0);
    RN_EOL : RxEmit(RX_EOL, 0, 0);
    RN_EMPTY : ;
    RN_CAT :
      Begin
        RxGen(RnA[N]);
        RxGen(RnB[N]);
      End;
    RN_ALT :
      Begin
        S := RxEmit(RX_SPLIT, 0, 0);
        RxProg.A[S] := RxProg.N;
        RxGen(RnA[N]);
        J := RxEmit(RX_JMP, 0, 0);
        RxProg.B[S] := RxProg.N;
        RxGen(RnB[N]);
        RxProg.A[J] := RxProg.N;
      End;
    RN_STAR :
      Begin
        L1 := RxEmit(RX_SPLIT, 0, 0);
        RxProg.A[L1] := RxProg.N;
        RxGen(RnA[N]);
        RxEmit(RX_JMP, L1, 0);
        RxProg.B[L1] := RxProg.N;
      End;
    RN_PLUS :
      Begin
        L1 := RxProg.N;
        RxGen(RnA[N]);
        S := RxEmit(RX_SPLIT, L1, 0);
        RxProg.B[S] := RxProg.N;
      End;
    RN_QUEST :
      Begin
        S := RxEmit(RX_SPLIT, 0, 0);
        RxProg.A[S] := RxProg.N;
        RxGen(RnA[N]);
        RxProg.B[S] := RxProg.N;
      End;
  End;
End;

Function RxCompile(Pat : AnsiString) : TRxProg;
Var Root : LongInt;
Begin
  RnCount := 0;
  RxSrc := Pat;
  RxPos := 1;
  RxCls := '';
  RxBad := False;
  RxProg.N := 0;
  SetLength(RxProg.Op, 0);
  SetLength(RxProg.A, 0);
  SetLength(RxProg.B, 0);
  Root := RxAlt;
  If RxPos <= Length(RxSrc) Then RxBad := True;
  RxGen(Root);
  RxEmit(RX_MATCH, 0, 0);
  RxProg.Cls := RxCls;
  RxProg.Ok := Not RxBad;
  Result := RxProg;
End;

{ execution : ensembles de fils (Pike) }
Function RxMatch(Const P : TRxProg; S : AnsiString) : Boolean;
Var Cur, Nxt : TIntArr; NC, NN, I, K, Pc : LongInt; Mark : TIntArr; Gen : LongInt; Ch : LongInt;
    Stack : TIntArr; SP : LongInt;

  Procedure AddThread(Var L : TIntArr; Var N : LongInt; Start, PosI : LongInt);
  Begin
    SP := 0;
    Stack[SP] := Start;
    Inc(SP);
    While SP > 0 Do
    Begin
      Dec(SP);
      Pc := Stack[SP];
      If Mark[Pc] = Gen Then Continue;
      Mark[Pc] := Gen;
      Case P.Op[Pc] Of
        RX_JMP :
          Begin
            Stack[SP] := P.A[Pc];
            Inc(SP);
          End;
        RX_SPLIT :
          Begin
            Stack[SP] := P.B[Pc];
            Inc(SP);
            Stack[SP] := P.A[Pc];
            Inc(SP);
          End;
        RX_BOL :
          If PosI = 0 Then
          Begin
            Stack[SP] := Pc + 1;
            Inc(SP);
          End;
        RX_EOL :
          If PosI = Length(S) Then
          Begin
            Stack[SP] := Pc + 1;
            Inc(SP);
          End;
      Else
        L[N] := Pc;
        Inc(N);
      End;
    End;
  End;

Begin
  Result := False;
  If Not P.Ok Then Exit;
  SetLength(Cur, P.N + 1);
  SetLength(Nxt, P.N + 1);
  SetLength(Mark, P.N + 1);
  SetLength(Stack, 2 * P.N + 8);
  For K := 0 To P.N - 1 Do Mark[K] := -1;
  Gen := 0;
  NC := 0;
  AddThread(Cur, NC, 0, 0);
  For I := 0 To Length(S) Do
  Begin
    For K := 0 To NC - 1 Do
      If P.Op[Cur[K]] = RX_MATCH Then
      Begin
        Result := True;
        Exit;
      End;
    If (I = Length(S)) Or (NC = 0) Then Break;
    Ch := Ord(S[I + 1]);
    Inc(Gen);
    NN := 0;
    For K := 0 To NC - 1 Do
    Begin
      Pc := Cur[K];
      Case P.Op[Pc] Of
        RX_CHAR : If P.A[Pc] = Ch Then AddThread(Nxt, NN, Pc + 1, I + 1);
        RX_ANY : If Ch <> 10 Then AddThread(Nxt, NN, Pc + 1, I + 1);
        RX_CLASS : If P.Cls[P.A[Pc] * 256 + Ch + 1] = '1' Then AddThread(Nxt, NN, Pc + 1, I + 1);
      End;
    End;
    For K := 0 To NN - 1 Do Cur[K] := Nxt[K];
    NC := NN;
  End;
End;

{ motif glob -> expression rationnelle }
Function GlobToRe(G : AnsiString) : AnsiString;
Var K, Depth : LongInt; C : Char; B : TSBuf;
Begin
  SBInit(B);
  K := 1;
  Depth := 0;
  While K <= Length(G) Do
  Begin
    C := G[K];
    If C = '*' Then
    Begin
      If (K < Length(G)) And (G[K + 1] = '*') Then
      Begin
        If (K + 1 < Length(G)) And (G[K + 2] = '/') Then
        Begin
          SBAdd(B, '(?:.*/)?');
          Inc(K, 3);
          Continue;
        End;
        SBAdd(B, '.*');
        Inc(K, 2);
        Continue;
      End;
      SBAdd(B, '[^/]*');
    End
    Else If C = '?' Then SBAdd(B, '[^/]')
    Else If C = '[' Then
    Begin
      SBAddC(B, '[');
      Inc(K);
      If (K <= Length(G)) And (G[K] = '!') Then
      Begin
        SBAddC(B, '^');
        Inc(K);
      End;
      While (K <= Length(G)) And (G[K] <> ']') Do
      Begin
        If G[K] = '\' Then SBAdd(B, '\\') Else SBAddC(B, G[K]);
        Inc(K);
      End;
      SBAddC(B, ']');
    End
    Else If C = '{' Then
    Begin
      SBAdd(B, '(?:');
      Inc(Depth);
    End
    Else If (C = '}') And (Depth > 0) Then
    Begin
      SBAddC(B, ')');
      Dec(Depth);
    End
    Else If (C = ',') And (Depth > 0) Then SBAddC(B, '|')
    Else If C = '\' Then
    Begin
      If K < Length(G) Then
      Begin
        Inc(K);
        SBAdd(B, '\' + G[K]);
      End;
    End
    Else If Pos(C, '().+^$|') > 0 Then SBAdd(B, '\' + C)
    Else SBAddC(B, C);
    Inc(K);
  End;
  Result := SBText(B);
End;

Var
  IgnProg : Array Of TRxProg;
  IgnLoaded : Boolean;

Procedure IgnAdd(Re : AnsiString);
Var N : LongInt;
Begin
  N := Length(IgnProg);
  SetLength(IgnProg, N + 1);
  IgnProg[N] := RxCompile(Re);
  If Not IgnProg[N].Ok Then Warn('warning: invalid pattern in .hgignore: ' + Re);
End;

Procedure LoadIgnoreFile(Path : AnsiString);
Var D, Syn, L, Kind : AnsiString; Ls : TStrArr; K, P : LongInt;
Begin
  If Not FileRead(Path, D) Then Exit;
  Ls := SplitStr(ReplaceAll(D, #13, ''), #10);
  Syn := 'relre';
  For K := 0 To High(Ls) Do
  Begin
    L := Ls[K];
    { commentaire : # non protege }
    P := Pos('#', L);
    While P > 0 Do
    Begin
      If (P > 1) And (L[P - 1] = '\') Then
      Begin
        Delete(L, P - 1, 1);
        P := PosFrom('#', L, P);
      End
      Else
      Begin
        L := Copy(L, 1, P - 1);
        Break;
      End;
    End;
    L := TrimRightS(L);
    If TrimS(L) = '' Then Continue;
    If StartsWith(L, 'syntax:') Then
    Begin
      Syn := TrimS(Copy(L, 8, Length(L)));
      If (Syn = 'regexp') Or (Syn = 're') Then Syn := 'relre'
      Else If Syn = 'glob' Then Syn := 'relglob';
      Continue;
    End;
    Kind := Syn;
    P := Pos(':', L);
    If P > 0 Then
    Begin
      If (Copy(L, 1, P - 1) = 're') Or (Copy(L, 1, P - 1) = 'regexp') Then
      Begin
        Kind := 'relre';
        L := Copy(L, P + 1, Length(L));
      End
      Else If (Copy(L, 1, P - 1) = 'glob') Or (Copy(L, 1, P - 1) = 'relglob') Then
      Begin
        Kind := 'relglob';
        L := Copy(L, P + 1, Length(L));
      End
      Else If Copy(L, 1, P - 1) = 'rootglob' Then
      Begin
        Kind := 'rootglob';
        L := Copy(L, P + 1, Length(L));
      End
      Else If Copy(L, 1, P - 1) = 'path' Then
      Begin
        Kind := 'path';
        L := Copy(L, P + 1, Length(L));
      End;
    End;
    If Kind = 'relre' Then
    Begin
      If StartsWith(L, '^') Then IgnAdd(L) Else IgnAdd('.*(?:' + L + ')');
    End
    Else If Kind = 'relglob' Then IgnAdd('(?:|.*/)' + GlobToRe(L) + '(?:/|$)')
    Else If Kind = 'rootglob' Then IgnAdd(GlobToRe(L) + '(?:/|$)')
    Else If Kind = 'path' Then IgnAdd(GlobToRe(ReplaceAll(ReplaceAll(L, '*', '\*'), '?', '\?')) + '(?:/|$)');
  End;
End;

Procedure LoadIgnore;
Begin
  If IgnLoaded Then Exit;
  IgnLoaded := True;
  SetLength(IgnProg, 0);
  LoadIgnoreFile(PathJoin(RepoRoot, '.hgignore'));
  If CfgGet('ui', 'ignore', '') <> '' Then LoadIgnoreFile(CfgGet('ui', 'ignore', ''));
End;

Function IsIgnored(P : AnsiString) : Boolean;
Var K : LongInt;
Begin
  LoadIgnore;
  Result := False;
  For K := 0 To High(IgnProg) Do
    If RxMatch(IgnProg[K], P) Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ ---- fichiers de la copie de travail ---- }

Var
  WkFiles : TStrArr;              { fichiers presents (chemins '/') }
  WkIgnored : TStrArr;
  WkCount : LongInt;

Procedure WalkDir(Dir, Rel : AnsiString; WithIgnored : Boolean);
Var Names, Subs : TStrArr; Kinds : TIntArr; K : LongInt; P, Full : AnsiString;
Begin
  If Not ListDir(Dir, Names, Kinds) Then Exit;
  SetLength(Subs, 0);
  For K := 0 To High(Names) Do
  Begin
    If (Names[K] = '.') Or (Names[K] = '..') Then Continue;
    If Rel = '' Then P := Names[K] Else P := Rel + '/' + Names[K];
    Full := PathJoin(Dir, Names[K]);
    If Kinds[K] = 2 Then
    Begin
      If (Rel = '') And (Names[K] = '.hg') Then Continue;
      If DirExists(PathJoin(Full, '.hg')) Then Continue;
      If IsIgnored(P) And (DsFind(P) < 0) Then
      Begin
        { repertoire ignore : ses fichiers suivis restent visibles }
        Continue;
      End;
      AddStr(Subs, Names[K]);
    End
    Else AddStr(WkFiles, P);
  End;
  For K := 0 To High(Subs) Do
  Begin
    If Rel = '' Then P := Subs[K] Else P := Rel + '/' + Subs[K];
    Full := PathJoin(Dir, Subs[K]);
    WalkDir(Full, P, WithIgnored);
  End;
End;

Function WorkPath(P : AnsiString) : AnsiString;
Begin
  Result := PathJoin(RepoRoot, ToNative(P));
End;

Procedure ScanWork;
Begin
  SetLength(WkFiles, 0);
  WalkDir(RepoRoot, '', False);
  SortPaths(WkFiles);
End;

{ ---- etat ---- }

Const
  ST_CLEAN = 0; ST_MOD = 1; ST_ADD = 2; ST_REM = 3; ST_DEL = 4; ST_UNK = 5; ST_IGN = 6;

Var
  StPath : TStrArr;
  StCode : TIntArr;
  StN : LongInt;
  P1Man : TManifest;
  P1ManLoaded : Boolean;

Function P1Manifest : TManifest;
Begin
  If Not P1ManLoaded Then
  Begin
    P1Man := ManifestOf(WdP1);
    P1ManLoaded := True;
  End;
  Result := P1Man;
End;

Procedure StAdd(P : AnsiString; C : LongInt);
Begin
  If StN >= Length(StPath) Then
  Begin
    SetLength(StPath, StN * 2 + 32);
    SetLength(StCode, StN * 2 + 32);
  End;
  StPath[StN] := P;
  StCode[StN] := C;
  Inc(StN);
End;

{ marque de temps qui ne peut pas servir (fichier modifie dans la meme
  seconde que maintenant) }
Function SafeMtime(Mt : Int64) : LongInt;
Begin
  If Mt >= NowUnix - 1 Then Result := -1 Else Result := LongInt(Mt);
End;

Function FileMode(P : AnsiString) : LongInt;
Begin
  If IsExecutableFile(P) Then Result := $81ED Else Result := $81A4;
End;

{ le fichier P a-t-il le meme contenu que sa version Node ? }
Function SameAsNode(P, Node : AnsiString) : Boolean;
Var D : AnsiString;
Begin
  If Not FileRead(WorkPath(P), D) Then D := '';
  Result := BytesEq(D, FileText(P, Node));
End;

{ etat de toute la copie de travail (ou des seuls chemins Only) }
Procedure ComputeStatus(WithIgnored, WithClean : Boolean);
Var M : TManifest; K, I, J, Mi : LongInt; P : AnsiString; St : Char; Sz, Mt : Int64; Clean : Boolean;
Begin
  StN := 0;
  ScanWork;
  M := P1Manifest;
  I := 0;
  J := 0;
  { fusion de deux listes triees : dirstate et fichiers presents }
  While (I < DsCount) Or (J < Length(WkFiles)) Do
  Begin
    If (J >= Length(WkFiles)) Or ((I < DsCount) And BytesLess(DsName[I], WkFiles[J])) Then
    Begin
      { suivi mais absent }
      P := DsName[I];
      St := DsState[I + 1];
      If St = 'r' Then StAdd(P, ST_REM)
      Else If FileExists(WorkPath(P)) Then
      Begin
        { present mais cache (repertoire ignore) }
        If St = 'a' Then StAdd(P, ST_ADD) Else StAdd(P, ST_CLEAN);
      End
      Else StAdd(P, ST_DEL);
      Inc(I);
      Continue;
    End;
    If (I >= DsCount) Or BytesLess(WkFiles[J], DsName[I]) Then
    Begin
      P := WkFiles[J];
      If IsIgnored(P) Then
      Begin
        If WithIgnored Then StAdd(P, ST_IGN);
      End
      Else StAdd(P, ST_UNK);
      Inc(J);
      Continue;
    End;
    P := DsName[I];
    St := DsState[I + 1];
    K := I;
    Inc(I);
    Inc(J);
    Case St Of
      'a' : StAdd(P, ST_ADD);
      'r' : StAdd(P, ST_REM);
      'm' : StAdd(P, ST_MOD);
    Else
      FileStamp(WorkPath(P), Sz, Mt);
      Mt := FileMTime(WorkPath(P));
      If (DsSize[K] >= 0) And (DsMtime[K] >= 0) And (Sz = DsSize[K]) And (Mt = DsMtime[K]) Then Clean := True
      Else
      Begin
        Mi := MfFind(M, P);
        If Mi < 0 Then Clean := False
        Else Clean := SameAsNode(P, M.Nodes[Mi]);
        If Clean Then
        Begin
          DsSize[K] := LongInt(Sz);
          DsMtime[K] := SafeMtime(Mt);
          If DsMtime[K] >= 0 Then DsDirty := True;
        End;
      End;
      If Clean Then StAdd(P, ST_CLEAN) Else StAdd(P, ST_MOD);
    End;
  End;
End;

{ ---- motifs de fichiers donnes sur la ligne de commande ---- }

Var
  CwdRel : AnsiString;            { repertoire courant relatif a la racine }

{ chemin '/' relatif a la racine d'un argument (relatif au repertoire
  courant) ; '' : la racine ; #1 : hors du depot }
Function RepoRel(A : AnsiString) : AnsiString;
Var Abs_, R : AnsiString;
Begin
  If StartsWith(A, 'path:') Then A := Copy(A, 6, Length(A));
  Abs_ := NormPath(PathResolve(GetCwd, A));
  R := NormPath(RepoRoot);
  If SameNoCase(Abs_, R) Or ((IS_OS2) And SameNoCase(Abs_, R)) Then
  Begin
    Result := '';
    Exit;
  End;
  If (Length(Abs_) > Length(R)) And IsSep(Abs_[Length(R) + 1]) And
     ((Copy(Abs_, 1, Length(R)) = R) Or (IS_OS2 And SameNoCase(Copy(Abs_, 1, Length(R)), R))) Then
    Result := ToSlash(Copy(Abs_, Length(R) + 2, Length(Abs_)))
  Else If (Length(R) > 0) And IsSep(R[Length(R)]) And StartsWith(Abs_, R) Then
    Result := ToSlash(Copy(Abs_, Length(R) + 1, Length(Abs_)))
  Else
    Result := #1;
End;

{ chemin affiche (relatif au repertoire courant, comme hg status) }
Function DispPath(P : AnsiString) : AnsiString;
Var A, B : TStrArr; K, I : LongInt; R : AnsiString;
Begin
  If CwdRel = '' Then
  Begin
    Result := ToNative(P);
    Exit;
  End;
  A := SplitStr(CwdRel, '/');
  B := SplitStr(P, '/');
  K := 0;
  While (K < Length(A)) And (K < Length(B) - 1) And (A[K] = B[K]) Do Inc(K);
  R := '';
  For I := K To High(A) Do R := R + '..' + DIRSEP;
  For I := K To High(B) Do
  Begin
    R := R + B[I];
    If I < High(B) Then R := R + DIRSEP;
  End;
  Result := R;
End;

Var
  Pats : TStrArr;                 { motifs (chemins '/'), vide : tout }

Function MatchPats(P : AnsiString) : Boolean;
Var K : LongInt;
Begin
  If Length(Pats) = 0 Then
  Begin
    Result := True;
    Exit;
  End;
  Result := True;
  For K := 0 To High(Pats) Do
  Begin
    If (Pats[K] = '') Or (P = Pats[K]) Or StartsWith(P, Pats[K] + '/') Then Exit;
    If (Pos('*', Pats[K]) > 0) Or (Pos('?', Pats[K]) > 0) Then
      If RxMatch(RxCompile(GlobToRe(Pats[K]) + '$'), P) Then Exit;
  End;
  Result := False;
End;

Procedure SetPats(Const Args : TStrArr);
Var K : LongInt; R, A : AnsiString;
Begin
  SetLength(Pats, 0);
  For K := 0 To High(Args) Do
  Begin
    A := Args[K];
    If StartsWith(A, 'glob:') Then
    Begin
      If CwdRel = '' Then R := Copy(A, 6, Length(A)) Else R := CwdRel + '/' + Copy(A, 6, Length(A));
    End
    Else
    Begin
      R := RepoRel(A);
      If R = #1 Then Abort_(A + ' not under root ''' + RepoRoot + '''');
    End;
    AddStr(Pats, R);
  End;
End;

{ ==================================================================== }
{ Partie 11 - Options et affichage (log, diff)                           }
{ ==================================================================== }

Var
  OptN, OptV : TStrArr;           { options lues (nom long, valeur) }
  Args : TStrArr;                 { arguments restants }
  CmdSpec : AnsiString;
  ExitCode_ : LongInt;
  RepoOpt, CwdOpt : AnsiString;
  CmdArgv : TStrArr;              { arguments de la sous-commande }

Function HasOpt(N : AnsiString) : Boolean;
Begin
  Result := IndexStr(OptN, N) >= 0;
End;

Function OptVal(N : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(OptN) Do
    If OptN[K] = N Then Result := OptV[K];
End;

Function OptVals(N : AnsiString) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(OptN) Do
    If OptN[K] = N Then AddStr(Result, OptV[K]);
End;

{ Spec : entrees separees par des espaces, "c|long" (drapeau) ou
  "c|long=" (avec valeur) ; c peut etre vide. Les options globales sont
  ajoutees. }
Procedure ParseOpts(Argv : TStrArr; Spec : AnsiString);
Var Ent, W : TStrArr; K, I, J, P : LongInt; A, Nm, Sh, Lg, V : AnsiString; Found, NeedV, EndOpts : Boolean;

  Function FindLong(L : AnsiString; Var NV : Boolean) : Boolean;
  Var Q : LongInt; E : AnsiString;
  Begin
    Result := False;
    For Q := 0 To High(Ent) Do
    Begin
      E := Ent[Q];
      If Pos('|', E) = 0 Then Continue;
      E := Copy(E, Pos('|', E) + 1, Length(E));
      NV := (E <> '') And (E[Length(E)] = '=');
      If NV Then SetLength(E, Length(E) - 1);
      If E = L Then
      Begin
        Result := True;
        Exit;
      End;
    End;
  End;

  Function FindShort(C : Char; Var L : AnsiString; Var NV : Boolean) : Boolean;
  Var Q : LongInt; E : AnsiString;
  Begin
    Result := False;
    For Q := 0 To High(Ent) Do
    Begin
      E := Ent[Q];
      If (Length(E) >= 2) And (E[1] = C) And (E[2] = '|') Then
      Begin
        L := Copy(E, 3, Length(E));
        NV := (L <> '') And (L[Length(L)] = '=');
        If NV Then SetLength(L, Length(L) - 1);
        Result := True;
        Exit;
      End;
    End;
  End;

Begin
  Ent := SplitWords(Spec + ' R|repository= |cwd= q|quiet v|verbose |debug y|noninteractive |config= ' +
    '|traceback |time |profile |pager= |color= h|help |version |hidden');
  SetLength(OptN, 0);
  SetLength(OptV, 0);
  SetLength(Args, 0);
  EndOpts := False;
  K := 0;
  While K <= High(Argv) Do
  Begin
    A := Argv[K];
    Inc(K);
    If EndOpts Or (A = '') Or (A = '-') Or (A[1] <> '-') Then
    Begin
      If (A = '/?') And Not EndOpts Then
      Begin
        AddStr(OptN, 'help');
        AddStr(OptV, '');
        Continue;
      End;
      AddStr(Args, A);
      Continue;
    End;
    If A = '--' Then
    Begin
      EndOpts := True;
      Continue;
    End;
    If StartsWith(A, '--') Then
    Begin
      Nm := Copy(A, 3, Length(A));
      V := '';
      P := Pos('=', Nm);
      If P > 0 Then
      Begin
        V := Copy(Nm, P + 1, Length(Nm));
        Nm := Copy(Nm, 1, P - 1);
      End;
      If Not FindLong(Nm, NeedV) Then
      Begin
        { prefixe non ambigu d'une option longue }
        Found := False;
        Lg := '';
        For I := 0 To High(Ent) Do
        Begin
          W := SplitStr(Ent[I], '|');
          If Length(W) < 2 Then Continue;
          Sh := W[1];
          If (Sh <> '') And (Sh[Length(Sh)] = '=') Then SetLength(Sh, Length(Sh) - 1);
          If StartsWith(Sh, Nm) Then
          Begin
            If Found Then
            Begin
              ErrLn('hg ' + CmdName + ': option --' + Nm + ' is ambiguous');
              Quit(255);
            End;
            Found := True;
            Lg := Sh;
          End;
        End;
        If Not Found Then
        Begin
          ErrLn('hg ' + CmdName + ': option --' + Nm + ' not recognized');
          ErrLn('(use ''hg ' + CmdName + ' -h'' to show more help)');
          Quit(255);
        End;
        Nm := Lg;
        FindLong(Nm, NeedV);
      End;
      If NeedV And (P = 0) Then
      Begin
        If K > High(Argv) Then
        Begin
          ErrLn('hg ' + CmdName + ': option --' + Nm + ' requires argument');
          Quit(255);
        End;
        V := Argv[K];
        Inc(K);
      End;
      AddStr(OptN, Nm);
      AddStr(OptV, V);
      Continue;
    End;
    { options courtes groupees }
    J := 2;
    While J <= Length(A) Do
    Begin
      If (A[J] = '?') Then
      Begin
        AddStr(OptN, 'help');
        AddStr(OptV, '');
        Inc(J);
        Continue;
      End;
      If Not FindShort(A[J], Lg, NeedV) Then
      Begin
        ErrLn('hg ' + CmdName + ': option -' + A[J] + ' not recognized');
        ErrLn('(use ''hg ' + CmdName + ' -h'' to show more help)');
        Quit(255);
      End;
      If NeedV Then
      Begin
        V := Copy(A, J + 1, Length(A));
        If V = '' Then
        Begin
          If K > High(Argv) Then
          Begin
            ErrLn('hg ' + CmdName + ': option -' + A[J] + ' requires argument');
            Quit(255);
          End;
          V := Argv[K];
          Inc(K);
        End;
        AddStr(OptN, Lg);
        AddStr(OptV, V);
        Break;
      End;
      AddStr(OptN, Lg);
      AddStr(OptV, '');
      Inc(J);
    End;
  End;
  If HasOpt('quiet') Then OptQuiet := True;
  If HasOpt('verbose') Then OptVerbose := True;
  If HasOpt('debug') Then
  Begin
    OptDebug := True;
    OptVerbose := True;
  End;
  If HasOpt('noninteractive') Then OptNonInteractive := True;
End;

{ ---- ouverture du depot pour une commande ---- }

Procedure NeedRepo;
Var R : AnsiString;
Begin
  If RepoOpt <> '' Then R := NormPath(PathResolve(GetCwd, RepoOpt))
  Else R := FindRoot(NormPath(GetCwd));
  If R = '' Then
  Begin
    ErrLn('abort: no repository found in ''' + GetCwd + ''' (.hg not found)');
    Quit(255);
  End;
  OpenRepoAt(R);
  LoadDirstate;
  WdP1 := RlFind(CL, DsP1);
  If IsNull(DsP2) Then WdP2 := -1 Else WdP2 := RlFind(CL, DsP2);
  CwdRel := RepoRel(GetCwd);
  If CwdRel = #1 Then CwdRel := '';
  P1ManLoaded := False;
  TagsLoaded := False;
  BrCacheN := -1;
End;

{ ---- affichage d'un changeset ---- }

Function FirstLine(S : AnsiString) : AnsiString;
Var P : LongInt;
Begin
  P := Pos(#10, S);
  If P > 0 Then Result := Copy(S, 1, P - 1) Else Result := S;
End;

Function RevLabel(R : LongInt) : AnsiString;
Begin
  If OptDebug Then Result := IStr(R) + ':' + HexNode(RlNode(CL, R))
  Else Result := IStr(R) + ':' + ShortHex(RlNode(CL, R));
End;

Procedure ShowPatch(R1, R2 : LongInt; Git : Boolean); Forward;

Procedure ShowChange(R : LongInt; Patch : Boolean);
Var C : TChange; T : TStrArr; K, P1, P2 : LongInt; ShowPar : Boolean; L : TStrArr;
Begin
  If OptQuiet Then
  Begin
    WrLn(RevLabel(R));
    Exit;
  End;
  C := GetChange(R);
  ParentRevs(R, P1, P2);
  WrLn('changeset:   ' + RevLabel(R));
  If C.Branch <> 'default' Then WrLn('branch:      ' + C.Branch);
  T := TagsOf(R);
  SortStrArr(T, False);
  For K := 0 To High(T) Do WrLn('tag:         ' + T[K]);
  If OptDebug Then WrLn('phase:       public');
  ShowPar := OptDebug Or (P2 >= 0) Or (P1 <> R - 1);
  If ShowPar Then
  Begin
    If (P1 >= 0) Or OptDebug Then WrLn('parent:      ' + RevLabel(P1));
    If (P2 >= 0) Or OptDebug Then WrLn('parent:      ' + RevLabel(P2));
  End;
  If OptDebug Then WrLn('manifest:    ' + IStr(RlFind(MF, C.Manifest)) + ':' + HexNode(C.Manifest));
  WrLn('user:        ' + C.User);
  WrLn('date:        ' + HgDate(C.Time, C.Tz));
  If OptVerbose Then
  Begin
    If Length(C.Files) > 0 Then WrLn('files:       ' + JoinStr(C.Files, ' '));
    If OptDebug Then
    Begin
      If C.Extra <> '' Then L := SplitStr(C.Extra, #0) Else SetLength(L, 0);
      For K := 0 To High(L) Do L[K] := UnescapeExtra(L[K]);
      If ExtraGet(C.Extra, 'branch') = '' Then AddStr(L, 'branch:default');
      SortStrArr(L, False);
      For K := 0 To High(L) Do
        If Pos(':', L[K]) > 0 Then
          WrLn('extra:       ' + Copy(L[K], 1, Pos(':', L[K]) - 1) + '=' + Copy(L[K], Pos(':', L[K]) + 1, Length(L[K])));
    End;
    If C.Desc <> '' Then
    Begin
      WrLn('description:');
      WrLn(C.Desc);
      WrLn('');
    End;
  End
  Else If C.Desc <> '' Then WrLn('summary:     ' + FirstLine(C.Desc));
  WrLn('');
  If Patch Then
  Begin
    ShowPatch(P1, R, HasOpt('git'));
    WrLn('');
  End;
End;

{ ---- differences ---- }

Function IsBinaryText(S : AnsiString) : Boolean;
Var K, N : LongInt;
Begin
  Result := False;
  N := Length(S);
  If N > 8000 Then N := 8000;
  For K := 1 To N Do
    If S[K] = #0 Then
    Begin
      Result := True;
      Exit;
    End;
End;

Const
  EpochDate = 'Thu Jan 01 00:00:00 1970 +0000';

{ difference d'un fichier ; Has1/Has2 : present de chaque cote }
Procedure DiffFile(Path, Hdr : AnsiString; Has1, Has2 : Boolean; T1, T2, D1, D2 : AnsiString; Git : Boolean);
Var Body : AnsiString;
Begin
  If Has1 And Has2 And BytesEq(T1, T2) Then Exit;
  If Git Then
  Begin
    WrLn('diff --git a/' + Path + ' b/' + Path);
    If Not Has1 Then WrLn('new file mode 100644');
    If Not Has2 Then WrLn('deleted file mode 100644');
  End
  Else WrLn(Hdr + Path);
  If IsBinaryText(T1) Or IsBinaryText(T2) Then
  Begin
    If Git Then WrLn('Binary file ' + Path + ' has changed') Else WrLn('Binary file ' + Path + ' has changed');
    Exit;
  End;
  Body := UnifiedDiffBody(SplitLines(T1), SplitLines(T2), 3, #10);
  If Body = '' Then Exit;
  If Git Then
  Begin
    If Has1 Then WrLn('--- a/' + Path) Else WrLn('--- /dev/null');
    If Has2 Then WrLn('+++ b/' + Path) Else WrLn('+++ /dev/null');
  End
  Else
  Begin
    If Has1 Then WrLn('--- a/' + Path + #9 + D1) Else WrLn('--- /dev/null'#9 + EpochDate);
    If Has2 Then WrLn('+++ b/' + Path + #9 + D2) Else WrLn('+++ /dev/null'#9 + EpochDate);
  End;
  Wr(Body);
End;

{ differences entre deux changesets (R2 = -2 : copie de travail) }
Procedure DiffRevs(R1, R2 : LongInt; Git : Boolean);
Var M1, M2 : TManifest; All : TStrArr; K, I1, I2 : LongInt; P, T1, T2, D1, D2, Hdr : AnsiString; C : TChange;
    Has1, Has2 : Boolean;
Begin
  M1 := ManifestOf(R1);
  If R1 >= 0 Then
  Begin
    C := GetChange(R1);
    D1 := HgDate(C.Time, C.Tz);
  End
  Else D1 := EpochDate;
  SetLength(All, 0);
  If R2 = -2 Then
  Begin
    { copie de travail : fichiers modifies, ajoutes, retires }
    ComputeStatus(False, False);
    For K := 0 To StN - 1 Do
      If (StCode[K] In [ST_MOD, ST_ADD, ST_REM, ST_DEL]) And MatchPats(StPath[K]) Then AddStr(All, StPath[K]);
    If R1 = WdP1 Then Hdr := 'diff -r ' + ShortHex(RlNode(CL, R1)) + ' '
    Else Hdr := 'diff -r ' + ShortHex(RlNode(CL, R1)) + ' ';
    For K := 0 To High(All) Do
    Begin
      P := All[K];
      I1 := MfFind(M1, P);
      Has1 := I1 >= 0;
      If Has1 Then T1 := FileText(P, M1.Nodes[I1]) Else T1 := '';
      Has2 := (DsStateOf(P) <> 'r') And FileExists(WorkPath(P));
      If Has2 Then
      Begin
        If Not FileRead(WorkPath(P), T2) Then T2 := '';
        D2 := HgDate(NowUnix, LocalTz);
      End
      Else T2 := '';
      If (Not Has1) And (Not Has2) Then Continue;
      DiffFile(P, Hdr, Has1, Has2, T1, T2, D1, D2, Git);
    End;
    Exit;
  End;
  M2 := ManifestOf(R2);
  C := GetChange(R2);
  D2 := HgDate(C.Time, C.Tz);
  Hdr := 'diff -r ' + ShortHex(RlNode(CL, R1)) + ' -r ' + ShortHex(RlNode(CL, R2)) + ' ';
  For K := 0 To High(M1.Paths) Do AddStr(All, M1.Paths[K]);
  For K := 0 To High(M2.Paths) Do
    If MfFind(M1, M2.Paths[K]) < 0 Then AddStr(All, M2.Paths[K]);
  SortPaths(All);
  For K := 0 To High(All) Do
  Begin
    P := All[K];
    If Not MatchPats(P) Then Continue;
    I1 := MfFind(M1, P);
    I2 := MfFind(M2, P);
    If (I1 >= 0) And (I2 >= 0) And BytesEq(M1.Nodes[I1], M2.Nodes[I2]) Then Continue;
    Has1 := I1 >= 0;
    Has2 := I2 >= 0;
    If Has1 Then T1 := FileText(P, M1.Nodes[I1]) Else T1 := '';
    If Has2 Then T2 := FileText(P, M2.Nodes[I2]) Else T2 := '';
    DiffFile(P, Hdr, Has1, Has2, T1, T2, D1, D2, Git);
  End;
End;

Procedure ShowPatch(R1, R2 : LongInt; Git : Boolean);
Begin
  DiffRevs(R1, R2, Git);
End;

{ ---- message de validation ---- }

Function EditorName : AnsiString;
Begin
  Result := GetEnvVar('HGEDITOR');
  If Result = '' Then Result := CfgGet('ui', 'editor', '');
  If Result = '' Then Result := GetEnvVar('VISUAL');
  If Result = '' Then Result := GetEnvVar('EDITOR');
  If Result = '' Then
  Begin
    If IS_OS2 Then Result := 'C:\TEDIT.EXE' Else Result := 'vi';
  End;
End;

Function TempDir : AnsiString;
Begin
  Result := GetEnvVar('TMPDIR');
  If Result = '' Then Result := GetEnvVar('TEMP');
  If Result = '' Then Result := GetEnvVar('TMP');
  If (Result = '') Or Not DirExists(Result) Then
  Begin
    If IS_OS2 Then Result := 'C:\' Else Result := '/tmp';
  End;
End;

Function EditMessage(Const Lines : TStrArr) : AnsiString;
Var T, Ed, D : AnsiString; L, A : TStrArr; K : LongInt; B : TSBuf;
Begin
  T := PathJoin(TempDir, 'hg-editor-' + IStr(ProcessId) + '.txt');
  SBInit(B);
  SBAdd(B, #10'HG: Enter commit message.  Lines beginning with ''HG:'' are removed.'#10);
  SBAdd(B, 'HG: Leave message empty to abort commit.'#10'HG: --'#10);
  For K := 0 To High(Lines) Do SBAdd(B, 'HG: ' + Lines[K] + #10);
  FileWrite(T, SBText(B));
  Ed := EditorName;
  FlushOut;
  SetLength(A, 1);
  A[0] := T;
  If IS_OS2 Then RunProg(Ed, A, '', '') Else RunShell('sh', Ed + ' ' + QuoteArg(T), '');
  D := '';
  FileRead(T, D);
  RemoveFile(T);
  L := SplitStr(ReplaceAll(D, #13, ''), #10);
  SBInit(B);
  For K := 0 To High(L) Do
    If Not StartsWith(L[K], 'HG:') Then SBAdd(B, L[K] + #10);
  Result := TrimS(SBText(B));
End;

{ ==================================================================== }
{ Partie 12 - Commandes locales                                         }
{ ==================================================================== }

{ cree un depot vide (format lu par Mercurial 4.x a 7.x) }
Procedure CreateRepo(Dir : AnsiString);
Var H : AnsiString;
Begin
  If Not DirExists(Dir) Then
    If Not MakeDirs(Dir) Then Abort_('could not create directory ' + Dir);
  H := PathJoin(Dir, '.hg');
  If DirExists(H) Then Abort_('repository ' + Dir + ' already exists!');
  If Not MakeDir(H) Then Abort_('could not create ' + H);
  MakeDir(PathJoin(H, 'store'));
  FileWrite(PathJoin(H, 'requires'), 'dotencode'#10'fncache'#10'generaldelta'#10'revlogv1'#10'store'#10);
  { ancien changelog factice : empeche un vieux Mercurial de lire le depot }
  FileWrite(PathJoin(H, '00changelog.i'), ChrS(0) + ChrS(0) + ChrS(255) + ChrS(255) +
    ' dummy changelog to prevent using the old repo layout');
End;

Procedure CmdInit;
Var D : AnsiString;
Begin
  ParseOpts(CmdArgv, '');
  If Length(Args) > 0 Then D := NormPath(PathResolve(GetCwd, Args[0])) Else D := NormPath(GetCwd);
  CreateRepo(D);
End;

{ ---- add, forget, remove, addremove ---- }

Function WorkInfo(P : AnsiString; Var Mode, Size, Mtime : LongInt) : Boolean;
Var Sz, Mt : Int64;
Begin
  Result := FileStamp(WorkPath(P), Sz, Mt);
  Mode := FileMode(WorkPath(P));
  Size := LongInt(Sz);
  Mtime := SafeMtime(FileMTime(WorkPath(P)));
End;

Procedure CmdAdd;
Var K, M, S, T : LongInt; P : AnsiString; Any : Boolean;
Begin
  ParseOpts(CmdArgv, 'n|dry-run I|include= X|exclude= S|subrepos');
  NeedRepo;
  SetPats(Args);
  ComputeStatus(False, False);
  Any := False;
  For K := 0 To StN - 1 Do
  Begin
    P := StPath[K];
    If StCode[K] = ST_UNK Then
    Begin
      If Not MatchPats(P) Then Continue;
      If (Length(Args) = 0) Or (IndexStr(Pats, P) < 0) Then Status_('adding ' + DispPath(P))
      Else If OptVerbose Then WrLn('adding ' + DispPath(P));
      If Not HasOpt('dry-run') Then
      Begin
        WorkInfo(P, M, S, T);
        DsSet(P, 'a', M, -1, -1);
      End;
      Any := True;
    End
    Else If (StCode[K] = ST_REM) And (IndexStr(Pats, P) >= 0) And FileExists(WorkPath(P)) Then
    Begin
      { hg add d'un fichier retire : il redevient suivi }
      If Not HasOpt('dry-run') Then DsSet(P, 'n', FileMode(WorkPath(P)), -1, -1);
    End;
  End;
  For K := 0 To High(Pats) Do
    If (Pats[K] <> '') And Not FileExists(WorkPath(Pats[K])) And Not DirExists(WorkPath(Pats[K])) Then
    Begin
      Warn(DispPath(Pats[K]) + ': No such file or directory');
      ExitCode_ := 1;
    End
    Else If FileExists(WorkPath(Pats[K])) And (DsFind(Pats[K]) >= 0) And (DsStateOf(Pats[K]) <> 'r') And Not Any Then
    Begin
      Warn(DispPath(Pats[K]) + ' already tracked!');
    End;
  SaveDirstate;
End;

Procedure CmdForget;
Var K : LongInt; P : AnsiString;
Begin
  ParseOpts(CmdArgv, 'I|include= X|exclude= n|dry-run i|interactive');
  NeedRepo;
  If Length(Args) = 0 Then Abort_('no files specified');
  SetPats(Args);
  For K := DsCount - 1 DownTo 0 Do
  Begin
    P := DsName[K];
    If Not MatchPats(P) Then Continue;
    If DsState[K + 1] = 'r' Then Continue;
    If (Length(Args) > 0) And (IndexStr(Pats, P) < 0) Then Status_('removing ' + DispPath(P))
    Else If OptVerbose Then WrLn('removing ' + DispPath(P));
    If HasOpt('dry-run') Then Continue;
    If DsState[K + 1] = 'a' Then DsDel(P) Else DsSet(P, 'r', 0, 0, 0);
  End;
  SaveDirstate;
End;

Procedure CmdRemove;
Var K : LongInt; P : AnsiString; Force, After : Boolean; C : LongInt;
Begin
  ParseOpts(CmdArgv, 'A|after f|force I|include= X|exclude= n|dry-run');
  NeedRepo;
  Force := HasOpt('force');
  After := HasOpt('after');
  If (Length(Args) = 0) And Not After Then Abort_('no files specified');
  SetPats(Args);
  ComputeStatus(False, True);
  For K := 0 To StN - 1 Do
  Begin
    P := StPath[K];
    C := StCode[K];
    If Not MatchPats(P) Then Continue;
    If C In [ST_UNK, ST_IGN, ST_REM] Then
    Begin
      If (C = ST_UNK) And (IndexStr(Pats, P) >= 0) Then
      Begin
        Warn('not removing ' + DispPath(P) + ': file is untracked');
        ExitCode_ := 1;
      End;
      Continue;
    End;
    If After And (C <> ST_DEL) Then
    Begin
      If IndexStr(Pats, P) >= 0 Then Warn('not removing ' + DispPath(P) + ': file still exists');
      ExitCode_ := 1;
      Continue;
    End;
    If (C = ST_MOD) And Not Force Then
    Begin
      Warn('not removing ' + DispPath(P) + ': file is modified (use -f to force removal)');
      ExitCode_ := 1;
      Continue;
    End;
    If (C = ST_ADD) And Not Force Then
    Begin
      Warn('not removing ' + DispPath(P) + ': file has been marked for add (use ''hg forget'' to undo add)');
      ExitCode_ := 1;
      Continue;
    End;
    If (Length(Args) = 0) Or (IndexStr(Pats, P) < 0) Then Status_('removing ' + DispPath(P))
    Else If OptVerbose Then WrLn('removing ' + DispPath(P));
    If HasOpt('dry-run') Then Continue;
    If C = ST_ADD Then DsDel(P) Else DsSet(P, 'r', 0, 0, 0);
    If FileExists(WorkPath(P)) Then RemoveFile(WorkPath(P));
  End;
  SaveDirstate;
End;

Procedure CmdAddremove;
Var K, M, S, T : LongInt; P : AnsiString;
Begin
  ParseOpts(CmdArgv, 's|similarity= S|subrepos I|include= X|exclude= n|dry-run');
  NeedRepo;
  SetPats(Args);
  ComputeStatus(False, False);
  For K := 0 To StN - 1 Do
  Begin
    P := StPath[K];
    If Not MatchPats(P) Then Continue;
    If StCode[K] = ST_UNK Then
    Begin
      Status_('adding ' + DispPath(P));
      If Not HasOpt('dry-run') Then
      Begin
        WorkInfo(P, M, S, T);
        DsSet(P, 'a', M, -1, -1);
      End;
    End
    Else If StCode[K] = ST_DEL Then
    Begin
      Status_('removing ' + DispPath(P));
      If Not HasOpt('dry-run') Then
      Begin
        If DsStateOf(P) = 'a' Then DsDel(P) Else DsSet(P, 'r', 0, 0, 0);
      End;
    End;
  End;
  SaveDirstate;
End;

{ ---- status ---- }

Procedure CmdStatus;
Const Letters = 'CMAR!?I';
Var K, J, R1, R2 : LongInt; Show : AnsiString; All, NoStatus, Print0 : Boolean; M1, M2 : TManifest;
    L : TStrArr; P, Ltr : AnsiString; Codes : TIntArr; I1, I2 : LongInt; Revs : TStrArr; LT : AnsiString;
Begin
  ParseOpts(CmdArgv, 'A|all m|modified a|added r|removed d|deleted c|clean u|unknown i|ignored ' +
    'n|no-status C|copies 0|print0 |rev= |change= I|include= X|exclude= S|subrepos T|template=');
  NeedRepo;
  SetPats(Args);
  LT := Letters;
  All := HasOpt('all');
  NoStatus := HasOpt('no-status');
  Print0 := HasOpt('print0');
  Show := '';
  If HasOpt('modified') Then Show := Show + 'M';
  If HasOpt('added') Then Show := Show + 'A';
  If HasOpt('removed') Then Show := Show + 'R';
  If HasOpt('deleted') Then Show := Show + '!';
  If HasOpt('clean') Then Show := Show + 'C';
  If HasOpt('unknown') Then Show := Show + '?';
  If HasOpt('ignored') Then Show := Show + 'I';
  If All Then Show := 'MAR!?IC';
  If Show = '' Then Show := 'MAR!?';
  Revs := OptVals('rev');
  If HasOpt('change') Then
  Begin
    R2 := RevOf(OptVal('change'));
    SetLength(Revs, 2);
    Revs[0] := IStr(RL[CL].P1[R2]);
    Revs[1] := IStr(R2);
  End;
  If Length(Revs) > 0 Then
  Begin
    { etat entre deux changesets (ou un changeset et la copie de travail) }
    R1 := RevOf(Revs[0]);
    M1 := ManifestOf(R1);
    If Length(Revs) > 1 Then
    Begin
      R2 := RevOf(Revs[1]);
      M2 := ManifestOf(R2);
      SetLength(L, 0);
      SetLength(Codes, 0);
      For K := 0 To High(M1.Paths) Do
      Begin
        I2 := MfFind(M2, M1.Paths[K]);
        AddStr(L, M1.Paths[K]);
        SetLength(Codes, Length(L));
        If I2 < 0 Then Codes[High(Codes)] := ST_REM
        Else If BytesEq(M1.Nodes[K], M2.Nodes[I2]) Then Codes[High(Codes)] := ST_CLEAN
        Else If BytesEq(FileText(M1.Paths[K], M1.Nodes[K]), FileText(M1.Paths[K], M2.Nodes[I2])) Then Codes[High(Codes)] := ST_CLEAN
        Else Codes[High(Codes)] := ST_MOD;
      End;
      For K := 0 To High(M2.Paths) Do
        If MfFind(M1, M2.Paths[K]) < 0 Then
        Begin
          AddStr(L, M2.Paths[K]);
          SetLength(Codes, Length(L));
          Codes[High(Codes)] := ST_ADD;
        End;
      For J := 1 To 7 Do
        For K := 0 To High(L) Do
          If (LT[Codes[K] + 1] = Show[1]) Or (Pos(LT[Codes[K] + 1], Show) > 0) Then
            If (Pos(LT[Codes[K] + 1], Copy('MAR!?IC', J, 1)) > 0) And MatchPats(L[K]) Then
            Begin
              If NoStatus Then Wr(DispPath(L[K])) Else Wr(LT[Codes[K] + 1] + ' ' + DispPath(L[K]));
              If Print0 Then Wr(ChrS(0)) Else WrLn('');
            End;
      Exit;
    End;
    { contre la copie de travail : remplacer le manifest de p1 }
    P1Man := M1;
    P1ManLoaded := True;
    WdP1 := R1;
  End;
  ComputeStatus(Pos('I', Show) > 0, Pos('C', Show) > 0);
  { ordre de hg : M A R ! ? I C }
  For J := 1 To 7 Do
  Begin
    Ltr := Copy('MAR!?IC', J, 1);
    If Pos(Ltr, Show) = 0 Then Continue;
    For K := 0 To StN - 1 Do
    Begin
      P := StPath[K];
      If LT[StCode[K] + 1] <> Ltr[1] Then Continue;
      If Not MatchPats(P) Then Continue;
      If NoStatus Then Wr(DispPath(P)) Else Wr(Ltr + ' ' + DispPath(P));
      If Print0 Then Wr(ChrS(0)) Else WrLn('');
    End;
  End;
  If Length(Revs) = 0 Then SaveDirstate;
End;

{ ---- commit ---- }

{ valide les fichiers Files (modifies, ajoutes, retires) ; rend le
  numero du nouveau changeset }
Function DoCommit(Const Files : TStrArr; Msg, User : AnsiString; Time : Int64; Tz : LongInt;
  Close_ : Boolean) : LongInt;
Var M : TManifest; K, I, Link, FL, FP1, FP2, MP1, MP2, NewMf, R : LongInt; P, T, Br, Extra : AnsiString;
    Changed : TStrArr; M2 : TManifest; Md, Sz, Mt : LongInt; Hd : TIntArr; NewHead : Boolean;
Begin
  M := P1Manifest;
  M2 := ManifestOf(WdP2);
  Link := RL[CL].N;
  SetLength(Changed, 0);
  For K := 0 To High(Files) Do
  Begin
    P := Files[K];
    Note(P);
    If (DsStateOf(P) = 'r') Or Not FileExists(WorkPath(P)) Then
    Begin
      If MfFind(M, P) >= 0 Then
      Begin
        MfDel(M, P);
        AddStr(Changed, P);
      End;
      Continue;
    End;
    If Not FileRead(WorkPath(P), T) Then Abort_('cannot read ' + P);
    FL := Filelog(P);
    I := MfFind(M, P);
    If I >= 0 Then FP1 := RlFind(FL, M.Nodes[I]) Else FP1 := -1;
    I := MfFind(M2, P);
    If I >= 0 Then FP2 := RlFind(FL, M2.Nodes[I]) Else FP2 := -1;
    If FP2 = FP1 Then FP2 := -1;
    If (FP1 < 0) And (FP2 >= 0) Then
    Begin
      FP1 := FP2;
      FP2 := -1;
    End;
    R := RlAdd(FL, StoreText(T), Link, FP1, FP2);
    If IsExecutableFile(WorkPath(P)) Then MfSet(M, P, RL[FL].Node[R], 'x') Else MfSet(M, P, RL[FL].Node[R], '');
    AddStr(Changed, P);
  End;
  SortPaths(Changed);
  MP1 := ManifestRev(WdP1);
  MP2 := ManifestRev(WdP2);
  NewMf := RlAdd(MF, ManifestText(M), Link, MP1, MP2);
  Br := WdBranch;
  Extra := '';
  If Br <> 'default' Then Extra := 'branch:' + EscapeExtra(Br);
  If Close_ Then
  Begin
    If Extra <> '' Then Extra := Extra + ChrS(0);
    Extra := Extra + 'close:1';
  End;
  { nouvelle tete ? (le parent avait deja un enfant sur cette branche) }
  NewHead := False;
  If WdP1 >= 0 Then
  Begin
    Hd := BranchHeads(Br, True);
    NewHead := (Length(Hd) > 0);
    For K := 0 To High(Hd) Do
      If Hd[K] = WdP1 Then NewHead := False;
    If BranchOf(WdP1) <> Br Then NewHead := False;
  End;
  T := ChangeText(RL[MF].Node[NewMf], User, Time, Tz, Extra, Changed, Msg);
  R := RlAdd(CL, T, Link, WdP1, WdP2);
  If R <> Link Then Abort_('changeset already exists');
  StoreLocked := True;
  SaveAll;
  { dirstate : nouveaux parents, fichiers valides propres }
  SetParents(RL[CL].Node[R], NullId);
  For K := 0 To High(Files) Do
  Begin
    P := Files[K];
    If (DsStateOf(P) = 'r') Or Not FileExists(WorkPath(P)) Then DsDel(P)
    Else
    Begin
      WorkInfo(P, Md, Sz, Mt);
      DsSet(P, 'n', Md, Sz, Mt);
    End;
  End;
  { apres une fusion, les autres fichiers 'm' redeviennent normaux }
  For K := 0 To DsCount - 1 Do
    If DsState[K + 1] = 'm' Then DsState[K + 1] := 'n';
  SaveDirstate;
  BrCacheN := -1;
  TagsLoaded := False;
  If NewHead Then Status_('created new head');
  If OptVerbose Then WrLn('committed changeset ' + IStr(R) + ':' + HexNode(RL[CL].Node[R]));
  Result := R;
End;

Procedure CmdCommit;
Var K, M_, S_, T_ : LongInt; Files, Lines : TStrArr; Msg, User : AnsiString; Time : Int64; Tz : LongInt;
    D : AnsiString; Br : AnsiString;
Begin
  ParseOpts(CmdArgv, 'A|addremove |close-branch |amend s|secret e|edit i|interactive ' +
    'm|message= l|logfile= d|date= u|user= I|include= X|exclude= S|subrepos');
  NeedRepo;
  If HasOpt('amend') Then Abort_('--amend is not supported by Zero Hg');
  SetPats(Args);
  ComputeStatus(False, False);
  SetLength(Files, 0);
  For K := 0 To StN - 1 Do
  Begin
    If Not MatchPats(StPath[K]) Then Continue;
    Case StCode[K] Of
      ST_MOD, ST_ADD, ST_REM : AddStr(Files, StPath[K]);
      ST_UNK :
        If HasOpt('addremove') Then
        Begin
          Status_('adding ' + DispPath(StPath[K]));
          WorkInfo(StPath[K], M_, S_, T_);
          DsSet(StPath[K], 'a', M_, -1, -1);
          AddStr(Files, StPath[K]);
        End;
      ST_DEL :
        If HasOpt('addremove') Then
        Begin
          Status_('removing ' + DispPath(StPath[K]));
          DsSet(StPath[K], 'r', 0, 0, 0);
          AddStr(Files, StPath[K]);
        End
        Else
        Begin
          If (Length(Args) > 0) Then Abort_('cannot commit missing file: ' + DispPath(StPath[K]));
        End;
    End;
  End;
  { les fichiers 'm' d'une fusion font partie du changeset }
  If WdP2 >= 0 Then
  Begin
    If Length(Args) > 0 Then Abort_('cannot partially commit a merge (do not specify files or patterns)');
    For K := 0 To DsCount - 1 Do
      If (DsState[K + 1] = 'm') And (IndexStr(Files, DsName[K]) < 0) Then AddStr(Files, DsName[K]);
  End;
  Br := WdBranch;
  If (Length(Files) = 0) And (WdP2 < 0) And Not HasOpt('close-branch') And
     ((WdP1 < 0) And (Br = 'default') Or (WdP1 >= 0) And (BranchOf(WdP1) = Br)) Then
  Begin
    For K := 0 To High(Pats) Do
      If (Pats[K] <> '') And Not FileExists(WorkPath(Pats[K])) And (DsFind(Pats[K]) < 0) Then
        Abort_(DispPath(Pats[K]) + ': file not tracked!');
    Status_('nothing changed');
    ExitCode_ := 1;
    Exit;
  End;
  If FileExists(PathJoin(HgDir, 'merge' + DIRSEP + 'unresolved')) Then
    Abort_('unresolved merge conflicts (see ''hg help resolve'')');
  If HasOpt('user') Then User := OptVal('user') Else User := HgUser;
  If HasOpt('date') Then
  Begin
    If Not ParseHgDate(OptVal('date'), Time, Tz) Then Abort_('invalid date: ' + Bq(OptVal('date')));
  End
  Else
  Begin
    Time := NowUnix;
    Tz := LocalTz;
  End;
  If HasOpt('message') Then Msg := OptVal('message')
  Else If HasOpt('logfile') Then
  Begin
    If OptVal('logfile') = '-' Then
    Begin
      Msg := '';
      While ReadStdLine(D) Do Msg := Msg + D + #10;
    End
    Else If Not FileRead(OptVal('logfile'), Msg) Then Abort_('can''t read commit message ''' + OptVal('logfile') + '''');
  End
  Else
  Begin
    SetLength(Lines, 0);
    AddStr(Lines, 'user: ' + User);
    If Br <> 'default' Then AddStr(Lines, 'branch ''' + Br + '''') Else AddStr(Lines, 'branch ''default''');
    For K := 0 To High(Files) Do
      If DsStateOf(Files[K]) = 'a' Then AddStr(Lines, 'added ' + Files[K])
      Else If DsStateOf(Files[K]) = 'r' Then AddStr(Lines, 'removed ' + Files[K])
      Else AddStr(Lines, 'changed ' + Files[K]);
    Msg := EditMessage(Lines);
  End;
  Msg := TrimRightS(ReplaceAll(Msg, #13, ''));
  While (Msg <> '') And (Msg[1] = #10) Do Delete(Msg, 1, 1);
  If Msg = '' Then Abort_('empty commit message');
  If OptVerbose Then
  Begin
    WrLn('committing files:');
  End;
  If OptVerbose Then Note('committing manifest');
  DoCommit(Files, Msg, User, Time, Tz, HasOpt('close-branch'));
End;

{ ---- log ---- }

Function TouchesPats(R : LongInt) : Boolean;
Var C : TChange; K : LongInt;
Begin
  If Length(Pats) = 0 Then
  Begin
    Result := True;
    Exit;
  End;
  C := GetChange(R);
  Result := True;
  For K := 0 To High(C.Files) Do
    If MatchPats(C.Files[K]) Then Exit;
  Result := False;
End;

{ graphe de hg log -G : une colonne par ligne de descendance attendue
  (simplification de l'algorithme de Mercurial : exact pour un historique
  lineaire et les branches simples) }
Procedure GraphShow(R : LongInt; Var Lanes : TIntArr);
Var Col, K, P1, P2, NBefore, Collapse, Added, W : LongInt; T, Pre, Edge : AnsiString; L : TStrArr;
    Node : Char;

  Function LaneOf(X : LongInt) : LongInt;
  Var I : LongInt;
  Begin
    Result := -1;
    For I := 0 To High(Lanes) Do
      If Lanes[I] = X Then
      Begin
        Result := I;
        Exit;
      End;
  End;

  Function Bars(N : LongInt) : AnsiString;
  Var I : LongInt;
  Begin
    Result := '';
    For I := 0 To N - 1 Do
    Begin
      If I > 0 Then Result := Result + ' ';
      Result := Result + '|';
    End;
  End;

Begin
  Col := LaneOf(R);
  If Col < 0 Then
  Begin
    SetLength(Lanes, Length(Lanes) + 1);
    Lanes[High(Lanes)] := R;
    Col := High(Lanes);
  End;
  NBefore := Length(Lanes);
  If R = WdP1 Then Node := '@' Else Node := 'o';
  Pre := '';
  For K := 0 To NBefore - 1 Do
  Begin
    If K > 0 Then Pre := Pre + ' ';
    If K = Col Then Pre := Pre + Node Else Pre := Pre + '|';
  End;
  { remplacer la colonne par les parents }
  ParentRevs(R, P1, P2);
  Collapse := -1;
  Added := 0;
  If (P1 >= 0) And (LaneOf(P1) < 0) Then Lanes[Col] := P1
  Else
  Begin
    If P1 >= 0 Then Collapse := Col;
    For K := Col To High(Lanes) - 1 Do Lanes[K] := Lanes[K + 1];
    SetLength(Lanes, Length(Lanes) - 1);
  End;
  If (P2 >= 0) And (LaneOf(P2) < 0) Then
  Begin
    SetLength(Lanes, Length(Lanes) + 1);
    Lanes[High(Lanes)] := P2;
    Added := 1;
  End
  Else If (P2 >= 0) And (Collapse < 0) Then Added := 2;
  W := 2 * NBefore - 1;
  If 2 * Length(Lanes) - 1 > W Then W := 2 * Length(Lanes) - 1;
  W := W + 2;
  { ligne de raccord : '/' (fusion de deux colonnes) ou '\' (fusion) }
  Edge := '';
  If Collapse >= 0 Then
  Begin
    If Collapse < 1 Then Collapse := 1;
    Edge := Bars(Collapse) + '/';
    For K := Collapse + 1 To NBefore - 1 Do Edge := Edge + ' /';
  End
  Else If Added = 1 Then Edge := Bars(Length(Lanes) - 1) + '\'
  Else If Added = 2 Then Edge := Bars(Col + 1) + '\' + Bars(Length(Lanes) - Col - 1);
  FlushOut;
  OutCapture := True;
  ShowChange(R, HasOpt('patch'));
  T := SBText(OutBuf);
  SBInit(OutBuf);
  OutCapture := False;
  If (T <> '') And (T[Length(T)] = #10) Then SetLength(T, Length(T) - 1);
  L := SplitStr(T, #10);
  If Length(L) = 1 Then AddStr(L, '');
  For K := 0 To High(L) Do
  Begin
    If K = 0 Then T := Pre
    Else If (K = 1) And (Edge <> '') Then T := Edge
    Else T := Bars(Length(Lanes));
    If L[K] = '' Then WrLn(TrimRightS(T))
    Else WrLn(PadR(T, W) + L[K]);
  End;
End;

Procedure CmdLog;
Var Revs, L : TIntArr; RS, Brs, Users, Kw : TStrArr; K, J, N, Lim, Cnt : LongInt; Ok : Boolean; C : TChange;
    Seen : Array Of Boolean;
    Lanes : TIntArr;
Begin
  ParseOpts(CmdArgv, 'f|follow |follow-first d|date= C|copies k|keyword= r|rev= L|line-range= ' +
    '|removed m|only-merges u|user= |only-branch= b|branch= |prune= P|prune p|patch g|git l|limit= ' +
    'M|no-merges |stat G|graph T|template= |style= I|include= X|exclude=');
  NeedRepo;
  SetPats(Args);
  RS := OptVals('rev');
  SetLength(Revs, 0);
  If Length(RS) = 0 Then
  Begin
    SetLength(Revs, RL[CL].N);
    For K := 0 To RL[CL].N - 1 Do Revs[K] := RL[CL].N - 1 - K;
    If HasOpt('follow') Or HasOpt('follow-first') Then
    Begin
      SetLength(Seen, RL[CL].N + 1);
      Ancestors(WdP1, Seen);
      N := 0;
      For K := 0 To High(Revs) Do
        If Seen[Revs[K]] Then
        Begin
          Revs[N] := Revs[K];
          Inc(N);
        End;
      SetLength(Revs, N);
    End;
  End
  Else
    For K := 0 To High(RS) Do
    Begin
      L := RevRange(RS[K]);
      For J := 0 To High(L) Do
      Begin
        SetLength(Revs, Length(Revs) + 1);
        Revs[High(Revs)] := L[J];
      End;
    End;
  Lim := -1;
  If HasOpt('limit') Then Lim := LongInt(StrToIntDef(OptVal('limit'), -1));
  Brs := OptVals('branch');
  For K := 0 To High(OptVals('only-branch')) Do AddStr(Brs, OptVals('only-branch')[K]);
  Users := OptVals('user');
  Kw := OptVals('keyword');
  Cnt := 0;
  For K := 0 To High(Revs) Do
  Begin
    If (Lim >= 0) And (Cnt >= Lim) Then Break;
    If Revs[K] < 0 Then Continue;
    Ok := TouchesPats(Revs[K]);
    If Ok And (HasOpt('no-merges') Or HasOpt('only-merges')) Then
    Begin
      If HasOpt('no-merges') And (RL[CL].P2[Revs[K]] >= 0) Then Ok := False;
      If HasOpt('only-merges') And (RL[CL].P2[Revs[K]] < 0) Then Ok := False;
    End;
    If Ok And ((Length(Brs) > 0) Or (Length(Users) > 0) Or (Length(Kw) > 0)) Then
    Begin
      C := GetChange(Revs[K]);
      If (Length(Brs) > 0) And (IndexStr(Brs, C.Branch) < 0) Then Ok := False;
      If Ok And (Length(Users) > 0) Then
      Begin
        Ok := False;
        For J := 0 To High(Users) Do
          If Pos(LowerS(Users[J]), LowerS(C.User)) > 0 Then Ok := True;
      End;
      If Ok And (Length(Kw) > 0) Then
      Begin
        Ok := False;
        For J := 0 To High(Kw) Do
          If (Pos(LowerS(Kw[J]), LowerS(C.User + ' ' + C.Desc + ' ' + JoinStr(C.Files, ' '))) > 0) Then Ok := True;
      End;
    End;
    If Not Ok Then Continue;
    If HasOpt('graph') Then GraphShow(Revs[K], Lanes)
    Else ShowChange(Revs[K], HasOpt('patch'));
    Inc(Cnt);
  End;
End;

{ ---- diff ---- }

Procedure CmdDiff;
Var RS : TStrArr; R1, R2 : LongInt;
Begin
  ParseOpts(CmdArgv, 'r|rev= |from= |to= c|change= a|text g|git |binary |nodates |noprefix ' +
    'p|show-function |reverse w|ignore-all-space b|ignore-space-change B|ignore-blank-lines ' +
    'Z|ignore-space-at-eol U|unified= |stat |root= I|include= X|exclude= S|subrepos');
  NeedRepo;
  SetPats(Args);
  If HasOpt('ignore-all-space') Then DfIgnoreSpace := 2
  Else If HasOpt('ignore-space-change') Then DfIgnoreSpace := 1;
  RS := OptVals('rev');
  If HasOpt('from') Then AddStr(RS, OptVal('from'));
  If HasOpt('to') Then
  Begin
    If Length(RS) = 0 Then AddStr(RS, '.');
    AddStr(RS, OptVal('to'));
  End;
  If HasOpt('change') Then
  Begin
    R2 := RevOf(OptVal('change'));
    R1 := RL[CL].P1[R2];
  End
  Else If Length(RS) = 0 Then
  Begin
    R1 := WdP1;
    R2 := -2;
  End
  Else If Length(RS) = 1 Then
  Begin
    If Pos(':', RS[0]) > 0 Then
    Begin
      R1 := RevRange(RS[0])[0];
      R2 := RevRange(RS[0])[High(RevRange(RS[0]))];
    End
    Else
    Begin
      R1 := RevOf(RS[0]);
      R2 := -2;
    End;
  End
  Else
  Begin
    R1 := RevOf(RS[0]);
    R2 := RevOf(RS[1]);
  End;
  If HasOpt('reverse') And (R2 >= 0) Then
  Begin
    DiffRevs(R2, R1, HasOpt('git'));
    Exit;
  End;
  DiffRevs(R1, R2, HasOpt('git'));
  If R2 = -2 Then SaveDirstate;
End;

{ ---- update ---- }

Var
  UpdUpdated, UpdMerged, UpdRemoved, UpdUnresolved : LongInt;

Procedure WriteWork(P, T : AnsiString; Exec : Boolean);
Var W : AnsiString;
Begin
  W := WorkPath(P);
  If DirExists(W) Then RemoveTree(W);
  MakeDirs(DirName(W));
  If FileExists(W) Then RemoveFile(W);
  If Not FileWrite(W, T) Then Abort_('could not write ' + P);
  If Exec Then MakeExecutable(W);
End;

{ supprime les repertoires devenus vides apres la suppression de P }
Procedure PruneDirs(P : AnsiString);
Var D : AnsiString; Names : TStrArr; Kinds : TIntArr;
Begin
  D := DirName(WorkPath(P));
  While (Length(D) > Length(RepoRoot)) Do
  Begin
    If Not ListDir(D, Names, Kinds) Then Break;
    If Length(Names) > 0 Then
      If Not ((Length(Names) <= 2) And ((Names[0] = '.') Or (Names[0] = '..'))) Then Break;
    If Not RemoveDir(D) Then Break;
    D := DirName(D);
  End;
End;

{ met la copie de travail a la revision Target ; Clean : abandonner les
  modifications ; Merge : fusionner les modifications locales }
Procedure DoUpdate(Target : LongInt; Clean : Boolean);
Var MTg, MP, MB : TManifest; All : TStrArr; K, IT, IP, Md, Sz, Mt : LongInt; P, TT, TP, TW, Res : AnsiString;
    Dirty : Boolean; Codes : TIntArr; Idx : LongInt; Base : LongInt; Unres : TStrArr; Br : AnsiString;
    C : TChange;
Begin
  UpdUpdated := 0; UpdMerged := 0; UpdRemoved := 0; UpdUnresolved := 0;
  ComputeStatus(False, False);
  MTg := ManifestOf(Target);
  MP := P1Manifest;
  Dirty := False;
  SetLength(Codes, 0);
  SetLength(All, 0);
  For K := 0 To StN - 1 Do
  Begin
    AddStr(All, StPath[K]);
    SetLength(Codes, Length(All));
    Codes[High(Codes)] := StCode[K];
    If StCode[K] In [ST_MOD, ST_ADD, ST_REM, ST_DEL] Then Dirty := True;
  End;
  If Dirty And Not Clean Then
  Begin
    If (WdP1 >= 0) And (Target >= 0) And Not IsAncestor(WdP1, Target) And Not IsAncestor(Target, WdP1) Then
      AbortHint('uncommitted changes', 'commit or update --clean to discard changes');
  End;
  If WdP2 >= 0 Then
    If Not Clean Then AbortHint('outstanding uncommitted merge', 'use ''hg update --clean'' to discard the merge');
  SetLength(Unres, 0);
  { fichiers de la cible }
  For K := 0 To High(MTg.Paths) Do
  Begin
    P := MTg.Paths[K];
    IP := MfFind(MP, P);
    Idx := IndexStr(All, P);
    If Clean Or (Idx < 0) Or (Codes[Idx] = ST_CLEAN) Or (Codes[Idx] = ST_DEL) Or (Codes[Idx] = ST_UNK) Then
    Begin
      { fichier propre : le remplacer s'il change }
      If (Not Clean) And (IP >= 0) And BytesEq(MP.Nodes[IP], MTg.Nodes[K]) And (Idx >= 0) And (Codes[Idx] = ST_CLEAN) Then
        Continue;
      If (Idx >= 0) And (Codes[Idx] = ST_UNK) And Not Clean Then
      Begin
        If Not FileRead(WorkPath(P), TW) Then TW := '';
        If Not BytesEq(TW, FileText(P, MTg.Nodes[K])) Then
          Abort_(P + ': untracked file differs');
      End;
      TT := FileText(P, MTg.Nodes[K]);
      If Clean And (Idx >= 0) And (Codes[Idx] = ST_CLEAN) And (IP >= 0) And BytesEq(MP.Nodes[IP], MTg.Nodes[K]) Then
        Continue;
      WriteWork(P, TT, MTg.Flags[K] = 'x');
      Inc(UpdUpdated);
      Continue;
    End;
    { fichier modifie localement }
    If (IP >= 0) And BytesEq(MP.Nodes[IP], MTg.Nodes[K]) Then Continue;
    If Codes[Idx] = ST_REM Then Continue;
    If Not FileRead(WorkPath(P), TW) Then TW := '';
    TT := FileText(P, MTg.Nodes[K]);
    If IP >= 0 Then TP := FileText(P, MP.Nodes[IP]) Else TP := '';
    If BytesEq(TW, TT) Then Continue;
    M3Conflicts := 0;
    Res := Merge3(TP, TW, TT, 'working copy', 'base', 'destination', False);
    FileWrite(WorkPath(P), Res);
    If M3Conflicts > 0 Then
    Begin
      Warn('merging ' + P);
      Warn('warning: conflicts while merging ' + P + '! (edit, then use ''hg resolve --mark'')');
      Inc(UpdUnresolved);
      AddStr(Unres, P);
    End
    Else
    Begin
      Status_('merging ' + P);
      Inc(UpdMerged);
    End;
  End;
  { fichiers absents de la cible }
  For K := 0 To High(MP.Paths) Do
  Begin
    P := MP.Paths[K];
    If MfFind(MTg, P) >= 0 Then Continue;
    Idx := IndexStr(All, P);
    If (Not Clean) And (Idx >= 0) And (Codes[Idx] = ST_MOD) Then
    Begin
      Warn('file ' + P + ' was deleted in other [destination] but was modified in local [working copy].');
      Continue;
    End;
    If FileExists(WorkPath(P)) Then
    Begin
      RemoveFile(WorkPath(P));
      PruneDirs(P);
    End;
    Inc(UpdRemoved);
  End;
  If Clean Then
    For K := 0 To StN - 1 Do
      If (StCode[K] = ST_ADD) And (MfFind(MTg, StPath[K]) < 0) Then DsDel(StPath[K]);
  { nouveau dirstate }
  For K := 0 To High(MP.Paths) Do
    If MfFind(MTg, MP.Paths[K]) < 0 Then
    Begin
      Idx := IndexStr(All, MP.Paths[K]);
      If Clean Or (Idx < 0) Or (Codes[Idx] <> ST_MOD) Then DsDel(MP.Paths[K]);
    End;
  For K := 0 To High(MTg.Paths) Do
  Begin
    P := MTg.Paths[K];
    Idx := IndexStr(All, P);
    If (Not Clean) And (Idx >= 0) And (Codes[Idx] = ST_REM) Then Continue;
    If IndexStr(Unres, P) >= 0 Then
    Begin
      DsSet(P, 'n', FileMode(WorkPath(P)), -1, -1);
      Continue;
    End;
    If (Not Clean) And (Idx >= 0) And (Codes[Idx] = ST_MOD) Then
    Begin
      DsSet(P, 'n', FileMode(WorkPath(P)), -1, -1);
      Continue;
    End;
    If WorkInfo(P, Md, Sz, Mt) Then DsSet(P, 'n', Md, Sz, Mt);
  End;
  If Target >= 0 Then SetParents(RL[CL].Node[Target], NullId) Else SetParents(NullId, NullId);
  SaveDirstate;
  If Target >= 0 Then
  Begin
    C := GetChange(Target);
    Br := C.Branch;
  End
  Else Br := 'default';
  SetWdBranch(Br);
  P1ManLoaded := False;
  If Length(Unres) > 0 Then
  Begin
    MakeDirs(PathJoin(HgDir, 'merge'));
    FileWrite(PathJoin(HgDir, 'merge' + DIRSEP + 'unresolved'), JoinStr(Unres, #10) + #10);
  End;
  Status_(IStr(UpdUpdated) + ' files updated, ' + IStr(UpdMerged) + ' files merged, ' + IStr(UpdRemoved) +
    ' files removed, ' + IStr(UpdUnresolved) + ' files unresolved');
  If UpdUnresolved > 0 Then
  Begin
    Status_('use ''hg resolve'' to retry unresolved file merges');
    ExitCode_ := 1;
  End;
End;

{ revision par defaut d'update : la tete la plus recente de la branche }
Function DefaultUpdateRev : LongInt;
Var Hd : TIntArr; Br : AnsiString;
Begin
  Br := WdBranch;
  If WdP1 >= 0 Then Br := BranchOf(WdP1);
  Hd := BranchHeads(Br, True);
  If Length(Hd) > 0 Then Result := Hd[0] Else Result := Tip;
  If (WdP1 >= 0) And Not IsAncestor(WdP1, Result) Then
  Begin
    { rester sur la meme ligne : le descendant le plus recent }
    Result := WdP1;
  End;
End;

Procedure CmdUpdate;
Var R : LongInt; S : AnsiString;
Begin
  ParseOpts(CmdArgv, 'C|clean c|check |merge d|date= r|rev= t|tool=');
  NeedRepo;
  S := OptVal('rev');
  If (S = '') And (Length(Args) > 0) Then S := Args[0];
  If S = '' Then R := DefaultUpdateRev Else R := RevOf(S);
  If HasOpt('check') Then
  Begin
    ComputeStatus(False, False);
    For R := 0 To StN - 1 Do
      If StCode[R] In [ST_MOD, ST_ADD, ST_REM, ST_DEL] Then Abort_('uncommitted changes');
    If S = '' Then R := DefaultUpdateRev Else R := RevOf(S);
  End;
  DoUpdate(R, HasOpt('clean'));
  If (S = '') And (Length(BranchHeads(BranchOf(R), False)) > 1) And Not OptQuiet Then
    WrLn('updated to "' + ShortHex(RlNode(CL, R)) + ': ' + FirstLine(GetChange(R).Desc) + '"');
End;

{ ---- merge, resolve ---- }

Procedure CmdMerge;
Var Other, Base, K, IB, IL, IO : LongInt; ML, MO, MB : TManifest; All : TStrArr; P, TB, TL, TO_, Res : AnsiString;
    Hd : TIntArr; Unres : TStrArr; Md, Sz, Mt : LongInt;
Begin
  ParseOpts(CmdArgv, 'f|force r|rev= P|preview t|tool= |abort');
  NeedRepo;
  If WdP2 >= 0 Then AbortHint('outstanding uncommitted merge', 'use ''hg commit'' or ''hg merge --abort''');
  If HasOpt('rev') Then Other := RevOf(OptVal('rev'))
  Else If Length(Args) > 0 Then Other := RevOf(Args[0])
  Else
  Begin
    Hd := BranchHeads(BranchOf(WdP1), False);
    If Length(Hd) < 2 Then AbortHint('nothing to merge', 'use ''hg update'' instead');
    If Length(Hd) > 2 Then Abort_('branch ''' + BranchOf(WdP1) + ''' has ' + IStr(Length(Hd)) + ' heads - please merge with an explicit rev');
    If Hd[0] = WdP1 Then Other := Hd[1] Else Other := Hd[0];
  End;
  If Other = WdP1 Then Abort_('merging with a working directory ancestor has no effect');
  If IsAncestor(Other, WdP1) Then Abort_('merging with a working directory ancestor has no effect');
  ComputeStatus(False, False);
  For K := 0 To StN - 1 Do
    If StCode[K] In [ST_MOD, ST_ADD, ST_REM, ST_DEL] Then
      AbortHint('uncommitted changes', 'use ''hg status'' to list changes');
  Base := CommonAncestor(WdP1, Other);
  ML := P1Manifest;
  MO := ManifestOf(Other);
  MB := ManifestOf(Base);
  UpdUpdated := 0; UpdMerged := 0; UpdRemoved := 0; UpdUnresolved := 0;
  SetLength(All, 0);
  SetLength(Unres, 0);
  For K := 0 To High(ML.Paths) Do AddStr(All, ML.Paths[K]);
  For K := 0 To High(MO.Paths) Do
    If MfFind(ML, MO.Paths[K]) < 0 Then AddStr(All, MO.Paths[K]);
  SortPaths(All);
  For K := 0 To High(All) Do
  Begin
    P := All[K];
    IL := MfFind(ML, P);
    IO := MfFind(MO, P);
    IB := MfFind(MB, P);
    If (IL >= 0) And (IO >= 0) And BytesEq(ML.Nodes[IL], MO.Nodes[IO]) Then Continue;
    If IO < 0 Then
    Begin
      { supprime de l'autre cote }
      If (IB >= 0) And (IL >= 0) And BytesEq(MB.Nodes[IB], ML.Nodes[IL]) Then
      Begin
        RemoveFile(WorkPath(P));
        DsSet(P, 'r', 0, 0, 0);
        Inc(UpdRemoved);
      End;
      Continue;
    End;
    If IL < 0 Then
    Begin
      If (IB >= 0) And BytesEq(MB.Nodes[IB], MO.Nodes[IO]) Then Continue;
      WriteWork(P, FileText(P, MO.Nodes[IO]), MO.Flags[IO] = 'x');
      DsSet(P, 'm', FileMode(WorkPath(P)), -1, -1);
      Inc(UpdUpdated);
      Continue;
    End;
    If (IB >= 0) And BytesEq(MB.Nodes[IB], MO.Nodes[IO]) Then Continue;
    If (IB >= 0) And BytesEq(MB.Nodes[IB], ML.Nodes[IL]) Then
    Begin
      WriteWork(P, FileText(P, MO.Nodes[IO]), MO.Flags[IO] = 'x');
      DsSet(P, 'm', FileMode(WorkPath(P)), -1, -1);
      Inc(UpdUpdated);
      Continue;
    End;
    If IB >= 0 Then TB := FileText(P, MB.Nodes[IB]) Else TB := '';
    TL := FileText(P, ML.Nodes[IL]);
    TO_ := FileText(P, MO.Nodes[IO]);
    M3Conflicts := 0;
    Res := Merge3(TB, TL, TO_, 'working copy', 'base', 'merge rev', False);
    Status_('merging ' + P);
    FileWrite(WorkPath(P), Res);
    DsSet(P, 'm', FileMode(WorkPath(P)), -1, -1);
    If M3Conflicts > 0 Then
    Begin
      Warn('warning: conflicts while merging ' + P + '! (edit, then use ''hg resolve --mark'')');
      Inc(UpdUnresolved);
      AddStr(Unres, P);
    End
    Else Inc(UpdMerged);
  End;
  SetParents(RL[CL].Node[WdP1], RL[CL].Node[Other]);
  SaveDirstate;
  If Length(Unres) > 0 Then
  Begin
    MakeDirs(PathJoin(HgDir, 'merge'));
    FileWrite(PathJoin(HgDir, 'merge' + DIRSEP + 'unresolved'), JoinStr(Unres, #10) + #10);
  End;
  Status_(IStr(UpdUpdated) + ' files updated, ' + IStr(UpdMerged) + ' files merged, ' + IStr(UpdRemoved) +
    ' files removed, ' + IStr(UpdUnresolved) + ' files unresolved');
  If UpdUnresolved > 0 Then
  Begin
    Status_('use ''hg resolve'' to retry unresolved file merges or ''hg merge --abort'' to abandon');
    ExitCode_ := 1;
  End
  Else Status_('(branch merge, don''t forget to commit)');
  If Md = 0 Then ;
  If Sz = 0 Then ;
  If Mt = 0 Then ;
End;

Procedure CmdResolve;
Var D : AnsiString; L : TStrArr; K : LongInt; F : AnsiString;
Begin
  ParseOpts(CmdArgv, 'a|all l|list m|mark u|unmark n|no-status t|tool= I|include= X|exclude=');
  NeedRepo;
  F := PathJoin(HgDir, 'merge' + DIRSEP + 'unresolved');
  D := '';
  FileRead(F, D);
  L := SplitStr(TrimS(D), #10);
  If (Length(L) = 1) And (L[0] = '') Then SetLength(L, 0);
  SetPats(Args);
  If HasOpt('list') Or ((Not HasOpt('mark')) And (Not HasOpt('unmark'))) Then
  Begin
    For K := 0 To High(L) Do
      If MatchPats(L[K]) Then WrLn('U ' + DispPath(L[K]));
    Exit;
  End;
  If HasOpt('mark') Then
  Begin
    If (Length(Args) = 0) And Not HasOpt('all') Then AbortHint('no files or directories specified', 'use --all to re-merge all unresolved files');
    For K := High(L) DownTo 0 Do
      If MatchPats(L[K]) Or HasOpt('all') Then DelStr(L, K);
    If Length(L) = 0 Then
    Begin
      If FileExists(F) Then RemoveFile(F);
      Status_('(no more unresolved files)');
    End
    Else FileWrite(F, JoinStr(L, #10) + #10);
  End;
End;

{ ---- cat, manifest, files ---- }

Procedure CmdCat;
Var R, K, I : LongInt; M : TManifest; T, O : AnsiString; Any, Found : Boolean; One : TStrArr;
Begin
  ParseOpts(CmdArgv, 'o|output= r|rev= |decode T|template= I|include= X|exclude=');
  NeedRepo;
  If Length(Args) = 0 Then
  Begin
    ErrLn('hg cat: invalid arguments');
    Quit(255);
  End;
  If HasOpt('rev') Then R := RevOf(OptVal('rev')) Else R := WdP1;
  M := ManifestOf(R);
  SetPats(Args);
  Any := False;
  For K := 0 To High(M.Paths) Do
    If MatchPats(M.Paths[K]) Then
    Begin
      T := FileText(M.Paths[K], M.Nodes[K]);
      Any := True;
      If HasOpt('output') Then
      Begin
        O := OptVal('output');
        O := ReplaceAll(O, '%s', BaseName(ToNative(M.Paths[K])));
        O := ReplaceAll(O, '%p', ToNative(M.Paths[K]));
        O := ReplaceAll(O, '%r', IStr(R));
        O := ReplaceAll(O, '%h', ShortHex(RlNode(CL, R)));
        O := ReplaceAll(O, '%H', HexNode(RlNode(CL, R)));
        FileWrite(O, T);
      End
      Else Wr(T);
    End;
  For I := 0 To High(Args) Do
  Begin
    SetLength(One, 1);
    One[0] := Args[I];
    SetPats(One);
    Found := False;
    For K := 0 To High(M.Paths) Do
      If MatchPats(M.Paths[K]) Then Found := True;
    If Not Found Then Warn(Args[I] + ': no such file in rev ' + ShortHex(RlNode(CL, R)));
  End;
  If Not Any Then ExitCode_ := 1;
End;

Procedure CmdManifest;
Var R, K : LongInt; M : TManifest; Dec_ : AnsiString;
Begin
  ParseOpts(CmdArgv, 'r|rev= |all T|template=');
  NeedRepo;
  If HasOpt('rev') Then R := RevOf(OptVal('rev'))
  Else If Length(Args) > 0 Then R := RevOf(Args[0])
  Else R := WdP1;
  M := ManifestOf(R);
  For K := 0 To High(M.Paths) Do
  Begin
    If OptDebug Then Wr(HexNode(M.Nodes[K]) + ' ');
    If OptVerbose Then
    Begin
      If M.Flags[K] = 'x' Then Dec_ := '755 * '
      Else If M.Flags[K] = 'l' Then Dec_ := '644 @ '
      Else Dec_ := '644   ';
      Wr(Dec_);
    End;
    WrLn(M.Paths[K]);
  End;
End;

Procedure CmdFiles;
Var R, K : LongInt; M : TManifest;
Begin
  ParseOpts(CmdArgv, 'r|rev= 0|print0 I|include= X|exclude= T|template= S|subrepos');
  NeedRepo;
  SetPats(Args);
  If HasOpt('rev') Then
  Begin
    R := RevOf(OptVal('rev'));
    M := ManifestOf(R);
    For K := 0 To High(M.Paths) Do
      If MatchPats(M.Paths[K]) Then WrLn(DispPath(M.Paths[K]));
    Exit;
  End;
  For K := 0 To DsCount - 1 Do
    If (DsState[K + 1] <> 'r') And MatchPats(DsName[K]) Then WrLn(DispPath(DsName[K]));
End;

{ ---- branches et etiquettes ---- }

Procedure CmdBranch;
Var B : AnsiString;
Begin
  ParseOpts(CmdArgv, 'f|force C|clean r|rev=');
  NeedRepo;
  If HasOpt('clean') Then
  Begin
    If WdP1 >= 0 Then B := BranchOf(WdP1) Else B := 'default';
    SetWdBranch(B);
    Status_('reset working directory to branch ' + B);
    Exit;
  End;
  If Length(Args) = 0 Then
  Begin
    WrLn(WdBranch);
    Exit;
  End;
  B := TrimS(Args[0]);
  If (B = '') Or (B = '.') Or (B = 'tip') Or (B = 'null') Or (Pos(':', B) > 0) Then
    Abort_('the name ''' + B + ''' is reserved');
  If (Not HasOpt('force')) And (IndexStr(BranchNames, B) >= 0) And ((WdP1 < 0) Or (BranchOf(WdP1) <> B)) Then
    AbortHint('a branch of the same name already exists', 'use ''hg update'' to switch to it');
  SetWdBranch(B);
  Status_('marked working directory as branch ' + B);
  If IndexStr(BranchNames, B) < 0 Then Status_('(branches are permanent and global, did you want a bookmark?)');
End;

Procedure CmdBranches;
Var Names : TStrArr; Tops : TIntArr; K, J, T, N : LongInt; Hd, AllHd : TIntArr; Act, Cls : Boolean; Line : AnsiString;
    IsTopo : Boolean;
Begin
  ParseOpts(CmdArgv, 'a|active c|closed r|rev= T|template=');
  NeedRepo;
  Names := BranchNames;
  SetLength(Tops, Length(Names));
  AllHd := RlHeads(CL);
  For K := 0 To High(Names) Do
  Begin
    Hd := BranchHeads(Names[K], True);
    If Length(Hd) > 0 Then Tops[K] := Hd[0] Else Tops[K] := -1;
  End;
  { tri par revision de tete decroissante }
  For K := 0 To High(Names) - 1 Do
    For J := K + 1 To High(Names) Do
      If Tops[J] > Tops[K] Then
      Begin
        T := Tops[K]; Tops[K] := Tops[J]; Tops[J] := T;
        Line := Names[K]; Names[K] := Names[J]; Names[J] := Line;
      End;
  For K := 0 To High(Names) Do
  Begin
    Hd := BranchHeads(Names[K], False);
    Cls := Length(Hd) = 0;
    If Cls And Not HasOpt('closed') Then Continue;
    { active : une de ses tetes est une tete du depot }
    Act := False;
    For J := 0 To High(Hd) Do
      For N := 0 To High(AllHd) Do
        If Hd[J] = AllHd[N] Then Act := True;
    If HasOpt('active') And Not Act Then Continue;
    If OptQuiet Then
    Begin
      WrLn(Names[K]);
      Continue;
    End;
    T := 31 - Length(Names[K]);
    If T < 1 Then T := 1;
    Line := Names[K] + ' ' + PadL(IStr(Tops[K]), T) + ':' + ShortHex(RlNode(CL, Tops[K]));
    If Cls Then Line := Line + ' (closed)'
    Else If Not Act Then Line := Line + ' (inactive)';
    WrLn(Line);
  End;
  If IsTopo Then ;
End;

Procedure CmdTags;
Var K, J, T, W : LongInt; N : TStrArr; R : TIntArr; L : Array Of Boolean; S : AnsiString; B : Boolean;
Begin
  ParseOpts(CmdArgv, 'T|template=');
  NeedRepo;
  LoadTags;
  SetLength(N, 0);
  SetLength(R, 0);
  SetLength(L, 0);
  If Tip >= 0 Then
  Begin
    AddStr(N, 'tip');
    SetLength(R, 1);
    SetLength(L, 1);
    R[0] := Tip;
    L[0] := False;
  End;
  For K := 0 To High(TagNames) Do
  Begin
    AddStr(N, TagNames[K]);
    SetLength(R, Length(N));
    SetLength(L, Length(N));
    R[High(R)] := TagRevs[K];
    L[High(L)] := TagLocal[K];
  End;
  { tri : revision decroissante, puis nom }
  For K := 0 To High(N) - 1 Do
    For J := K + 1 To High(N) Do
      If (R[J] > R[K]) Or ((R[J] = R[K]) And (N[J] < N[K]) And (N[K] <> 'tip')) Then
      Begin
        T := R[K]; R[K] := R[J]; R[J] := T;
        S := N[K]; N[K] := N[J]; N[J] := S;
        B := L[K]; L[K] := L[J]; L[J] := B;
      End;
  For K := 0 To High(N) Do
  Begin
    If OptQuiet Then
    Begin
      WrLn(N[K]);
      Continue;
    End;
    W := 30 - Length(N[K]);
    If W < 0 Then W := 0;
    S := N[K] + RepStr(' ', W) + ' ' + PadL(IStr(R[K]), 5) + ':' + ShortHex(RlNode(CL, R[K]));
    If L[K] And OptVerbose Then S := S + ' local';
    WrLn(S);
  End;
End;

Procedure CmdTag;
Var R, K, Md, Sz, Mt : LongInt; Names : TStrArr; Msg, T, User, Nd, Existing : AnsiString; Local, Rem : Boolean;
    Files : TStrArr; Time : Int64; Tz : LongInt; Hd : TIntArr; AtHead : Boolean;
Begin
  ParseOpts(CmdArgv, 'f|force l|local r|rev= |remove e|edit m|message= d|date= u|user=');
  NeedRepo;
  Names := Args;
  If Length(Names) = 0 Then
  Begin
    ErrLn('hg tag: invalid arguments');
    Quit(255);
  End;
  Local := HasOpt('local');
  Rem := HasOpt('remove');
  If HasOpt('rev') Then R := RevOf(OptVal('rev')) Else R := WdP1;
  If R < 0 Then Abort_('cannot tag null revision');
  LoadTags;
  For K := 0 To High(Names) Do
  Begin
    Names[K] := TrimS(Names[K]);
    If (Names[K] = 'tip') Or (Names[K] = '.') Or (Names[K] = 'null') Then Abort_('the name ''' + Names[K] + ''' is reserved');
    If Rem Then
    Begin
      If IndexStr(TagNames, Names[K]) < 0 Then Abort_('tag ''' + Names[K] + ''' does not exist');
    End
    Else If (IndexStr(TagNames, Names[K]) >= 0) And Not HasOpt('force') Then
      AbortHint('tag ''' + Names[K] + ''' already exists', 'use -f to force');
  End;
  If Rem Then Nd := HexNode(NullId) Else Nd := HexNode(RlNode(CL, R));
  If Local Then
  Begin
    T := '';
    FileRead(PathJoin(HgDir, 'localtags'), T);
    For K := 0 To High(Names) Do T := T + Nd + ' ' + Names[K] + #10;
    FileWrite(PathJoin(HgDir, 'localtags'), T);
    Exit;
  End;
  If Not HasOpt('force') And Not HasOpt('rev') Then
  Begin
    Hd := BranchHeads(BranchOf(WdP1), True);
    AtHead := False;
    For K := 0 To High(Hd) Do
      If Hd[K] = WdP1 Then AtHead := True;
    If Not AtHead Then AbortHint('working directory is not at a branch head', 'use -f to force');
  End;
  ComputeStatus(False, False);
  For K := 0 To StN - 1 Do
    If (StPath[K] = '.hgtags') And (StCode[K] In [ST_MOD, ST_ADD, ST_REM]) Then
      Abort_('working copy of .hgtags is changed');
  T := '';
  FileRead(WorkPath('.hgtags'), T);
  If (T <> '') And (T[Length(T)] <> #10) Then T := T + #10;
  For K := 0 To High(Names) Do
  Begin
    If Rem Then T := T + HexNode(RlNode(CL, TagRevs[IndexStr(TagNames, Names[K])])) + ' ' + Names[K] + #10;
    T := T + Nd + ' ' + Names[K] + #10;
  End;
  FileWrite(WorkPath('.hgtags'), T);
  If DsFind('.hgtags') < 0 Then
  Begin
    WorkInfo('.hgtags', Md, Sz, Mt);
    DsSet('.hgtags', 'a', Md, -1, -1);
  End;
  If HasOpt('message') Then Msg := OptVal('message')
  Else If Rem Then Msg := 'Removed tag ' + JoinStr(Names, ', ')
  Else Msg := 'Added tag ' + JoinStr(Names, ', ') + ' for changeset ' + ShortHex(RlNode(CL, R));
  If HasOpt('user') Then User := OptVal('user') Else User := HgUser;
  If HasOpt('date') Then
  Begin
    If Not ParseHgDate(OptVal('date'), Time, Tz) Then Abort_('invalid date');
  End
  Else
  Begin
    Time := NowUnix;
    Tz := LocalTz;
  End;
  SetLength(Files, 1);
  Files[0] := '.hgtags';
  DoCommit(Files, Msg, User, Time, Tz, False);
End;

Procedure CmdHeads;
Var Names : TStrArr; K, J, N : LongInt; Hd, All : TIntArr; T : LongInt;
Begin
  ParseOpts(CmdArgv, 'r|rev= t|topo a|active c|closed |style= T|template=');
  NeedRepo;
  SetLength(All, 0);
  N := 0;
  If HasOpt('topo') Then
  Begin
    All := RlHeads(CL);
    N := Length(All);
  End
  Else
  Begin
    Names := BranchNames;
    If Length(Args) > 0 Then
    Begin
      SetLength(Names, 0);
      For K := 0 To High(Args) Do AddStr(Names, BranchOf(RevOf(Args[K])));
    End;
    For K := 0 To High(Names) Do
    Begin
      Hd := BranchHeads(Names[K], HasOpt('closed'));
      For J := 0 To High(Hd) Do
      Begin
        SetLength(All, N + 1);
        All[N] := Hd[J];
        Inc(N);
      End;
    End;
  End;
  For K := 0 To N - 2 Do
    For J := K + 1 To N - 1 Do
      If All[J] > All[K] Then
      Begin
        T := All[K]; All[K] := All[J]; All[J] := T;
      End;
  If N = 0 Then
  Begin
    ExitCode_ := 1;
    Exit;
  End;
  For K := 0 To N - 1 Do ShowChange(All[K], False);
End;

Procedure CmdParents;
Var R : LongInt;
Begin
  ParseOpts(CmdArgv, 'r|rev= |style= T|template=');
  NeedRepo;
  If HasOpt('rev') Then
  Begin
    R := RevOf(OptVal('rev'));
    If RL[CL].P1[R] >= 0 Then ShowChange(RL[CL].P1[R], False);
    If RL[CL].P2[R] >= 0 Then ShowChange(RL[CL].P2[R], False);
    Exit;
  End;
  If WdP1 >= 0 Then ShowChange(WdP1, False);
  If WdP2 >= 0 Then ShowChange(WdP2, False);
End;

Function WorkDirty : Boolean;
Var K : LongInt;
Begin
  ComputeStatus(False, False);
  Result := False;
  For K := 0 To StN - 1 Do
    If StCode[K] In [ST_MOD, ST_ADD, ST_REM, ST_DEL] Then Result := True;
  If WdP2 >= 0 Then Result := True;
End;

Procedure CmdIdentify;
Var R : LongInt; Parts, T : TStrArr; S, Br : AnsiString; Dirty, Def : Boolean; Plus : AnsiString;
Begin
  ParseOpts(CmdArgv, 'r|rev= n|num i|id b|branch t|tags B|bookmarks e|ssh= |remotecmd= |insecure T|template=');
  If (Length(Args) > 0) Then
  Begin
    NeedRepo;
  End
  Else NeedRepo;
  Dirty := False;
  If HasOpt('rev') Then R := RevOf(OptVal('rev'))
  Else
  Begin
    R := WdP1;
    Dirty := WorkDirty;
    SaveDirstate;
  End;
  If Dirty Then Plus := '+' Else Plus := '';
  SetLength(Parts, 0);
  Def := Not (HasOpt('num') Or HasOpt('id') Or HasOpt('branch') Or HasOpt('tags') Or HasOpt('bookmarks'));
  If Def Or HasOpt('id') Then
  Begin
    S := ShortHex(RlNode(CL, R));
    If OptDebug Then S := HexNode(RlNode(CL, R));
    If (WdP2 >= 0) And Not HasOpt('rev') Then S := S + '+' + ShortHex(RlNode(CL, WdP2));
    AddStr(Parts, S + Plus);
  End;
  If HasOpt('num') Then
  Begin
    S := IStr(R);
    If (WdP2 >= 0) And Not HasOpt('rev') Then S := S + '+' + IStr(WdP2);
    AddStr(Parts, S + Plus);
  End;
  If R >= 0 Then Br := BranchOf(R) Else Br := WdBranch;
  If (Not HasOpt('rev')) Then Br := WdBranch;
  If HasOpt('branch') Then AddStr(Parts, Br)
  Else If Def And (Br <> 'default') Then AddStr(Parts, '(' + Br + ')');
  If Def Or HasOpt('tags') Then
  Begin
    T := TagsOf(R);
    SortStrArr(T, False);
    If Length(T) > 0 Then AddStr(Parts, JoinStr(T, '/'));
  End;
  WrLn(JoinStr(Parts, ' '));
End;

Procedure CmdRoot;
Begin
  ParseOpts(CmdArgv, 'T|template=');
  NeedRepo;
  WrLn(RepoRoot);
End;

Procedure CmdPaths;
Var K : LongInt; Any : Boolean;
Begin
  ParseOpts(CmdArgv, 'T|template=');
  NeedRepo;
  Any := False;
  For K := 0 To High(CfgSec) Do
    If CfgSec[K] = 'paths' Then
    Begin
      If (Length(Args) > 0) Then
      Begin
        If CfgKey[K] = Args[0] Then
        Begin
          WrLn(CfgVal[K]);
          Any := True;
        End;
      End
      Else
      Begin
        If OptQuiet Then WrLn(CfgKey[K]) Else WrLn(CfgKey[K] + ' = ' + CfgVal[K]);
        Any := True;
      End;
    End;
  If (Length(Args) > 0) And Not Any Then
  Begin
    Warn('not found!');
    ExitCode_ := 1;
  End;
End;

Procedure CmdRevert;
Var R, K, I, Md, Sz, Mt : LongInt; M : TManifest; P, T : AnsiString; Explicit, NoBackup : Boolean; C : LongInt;
Begin
  ParseOpts(CmdArgv, 'a|all d|date= r|rev= C|no-backup i|interactive I|include= X|exclude= n|dry-run');
  NeedRepo;
  If (Length(Args) = 0) And Not HasOpt('all') Then
    AbortHint('no files or directories specified', 'use --all to revert all files');
  If HasOpt('rev') Then R := RevOf(OptVal('rev')) Else R := WdP1;
  M := ManifestOf(R);
  NoBackup := HasOpt('no-backup');
  SetPats(Args);
  ComputeStatus(False, True);
  For K := 0 To StN - 1 Do
  Begin
    P := StPath[K];
    C := StCode[K];
    If Not MatchPats(P) Then Continue;
    If C In [ST_UNK, ST_IGN] Then Continue;
    Explicit := IndexStr(Pats, P) >= 0;
    I := MfFind(M, P);
    If I < 0 Then
    Begin
      If C = ST_ADD Then
      Begin
        If (Not Explicit) Or OptVerbose Then Status_('forgetting ' + DispPath(P));
        If Not HasOpt('dry-run') Then DsDel(P);
      End
      Else If C In [ST_CLEAN, ST_MOD] Then
      Begin
        If (Not Explicit) Or OptVerbose Then Status_('removing ' + DispPath(P));
        If Not HasOpt('dry-run') Then
        Begin
          RemoveFile(WorkPath(P));
          DsSet(P, 'r', 0, 0, 0);
        End;
      End;
      Continue;
    End;
    T := FileText(P, M.Nodes[I]);
    If (C = ST_CLEAN) And (R = WdP1) Then Continue;
    If C = ST_CLEAN Then
      If SameAsNode(P, M.Nodes[I]) Then Continue;
    If (C = ST_REM) Or (C = ST_DEL) Then
    Begin
      If (Not Explicit) Or OptVerbose Then Status_('undeleting ' + DispPath(P));
    End
    Else If (Not Explicit) Or OptVerbose Then Status_('reverting ' + DispPath(P));
    If HasOpt('dry-run') Then Continue;
    If (C = ST_MOD) And Not NoBackup And FileExists(WorkPath(P)) Then
    Begin
      If FileExists(WorkPath(P) + '.orig') Then RemoveFile(WorkPath(P) + '.orig');
      CopyFile(WorkPath(P), WorkPath(P) + '.orig');
    End;
    WriteWork(P, T, M.Flags[I] = 'x');
    If R = WdP1 Then
    Begin
      WorkInfo(P, Md, Sz, Mt);
      DsSet(P, 'n', Md, Sz, Mt);
    End
    Else If DsFind(P) < 0 Then DsSet(P, 'a', FileMode(WorkPath(P)), -1, -1)
    Else DsSet(P, 'n', FileMode(WorkPath(P)), -1, -1);
  End;
  { fichiers de la revision absents de la copie de travail (rev) }
  For K := 0 To High(M.Paths) Do
  Begin
    P := M.Paths[K];
    If (DsFind(P) >= 0) Or Not MatchPats(P) Then Continue;
    If (Not (IndexStr(Pats, P) >= 0)) Or OptVerbose Then Status_('adding ' + DispPath(P));
    If HasOpt('dry-run') Then Continue;
    WriteWork(P, FileText(P, M.Nodes[K]), M.Flags[K] = 'x');
    DsSet(P, 'a', FileMode(WorkPath(P)), -1, -1);
  End;
  SaveDirstate;
End;

{ ---- summary ---- }

Procedure CmdSummary;
Var C : TChange; T : TStrArr; S : AnsiString; Cnt : Array[0..6] Of LongInt; K, NewCs : LongInt;
    Hd : TIntArr; Anc, AncH : Array Of Boolean; J : LongInt; InHeads : Boolean; Parts : TStrArr;
    IsHead : Boolean;
Begin
  ParseOpts(CmdArgv, '|remote');
  NeedRepo;
  If WdP1 >= 0 Then
  Begin
    C := GetChange(WdP1);
    T := TagsOf(WdP1);
    SortStrArr(T, False);
    WrLn('parent: ' + IStr(WdP1) + ':' + ShortHex(RlNode(CL, WdP1)) + ' ' + JoinStr(T, ' '));
    WrLn(' ' + FirstLine(C.Desc));
  End
  Else
  Begin
    WrLn('parent: -1:000000000000  (no revision checked out)');
  End;
  If WdP2 >= 0 Then
  Begin
    C := GetChange(WdP2);
    WrLn('parent: ' + IStr(WdP2) + ':' + ShortHex(RlNode(CL, WdP2)) + ' ');
    WrLn(' ' + FirstLine(C.Desc));
  End;
  WrLn('branch: ' + WdBranch);
  ComputeStatus(False, False);
  For K := 0 To 6 Do Cnt[K] := 0;
  For K := 0 To StN - 1 Do Inc(Cnt[StCode[K]]);
  SetLength(Parts, 0);
  If Cnt[ST_MOD] > 0 Then AddStr(Parts, IStr(Cnt[ST_MOD]) + ' modified');
  If Cnt[ST_ADD] > 0 Then AddStr(Parts, IStr(Cnt[ST_ADD]) + ' added');
  If Cnt[ST_REM] > 0 Then AddStr(Parts, IStr(Cnt[ST_REM]) + ' removed');
  If Cnt[ST_DEL] > 0 Then AddStr(Parts, IStr(Cnt[ST_DEL]) + ' deleted');
  If Cnt[ST_UNK] > 0 Then AddStr(Parts, IStr(Cnt[ST_UNK]) + ' unknown');
  S := JoinStr(Parts, ', ');
  If WdP2 >= 0 Then S := S + ' (merge)'
  Else If (Cnt[ST_MOD] + Cnt[ST_ADD] + Cnt[ST_REM] + Cnt[ST_DEL] = 0) Then
  Begin
    If S = '' Then S := '(clean)' Else S := S + ' (clean)';
  End;
  If (WdP1 >= 0) And (BranchOf(WdP1) <> WdBranch) Then S := S + ' (new branch)'
  Else If (WdP1 >= 0) And (WdP2 < 0) And (Cnt[ST_MOD] + Cnt[ST_ADD] + Cnt[ST_REM] + Cnt[ST_DEL] > 0) Then
  Begin
    Hd := BranchHeads(WdBranch, False);
    IsHead := False;
    For K := 0 To High(Hd) Do
      If Hd[K] = WdP1 Then IsHead := True;
    If Not IsHead Then S := S + ' (new branch head)';
  End;
  WrLn('commit: ' + S);
  { changesets plus recents sur la branche }
  Hd := BranchHeads(WdBranch, False);
  SetLength(Anc, RL[CL].N + 1);
  SetLength(AncH, RL[CL].N + 1);
  Ancestors(WdP1, Anc);
  If WdP2 >= 0 Then
  Begin
    Ancestors(WdP2, AncH);
    For K := 0 To RL[CL].N - 1 Do
      If AncH[K] Then Anc[K] := True;
  End;
  NewCs := 0;
  For K := 0 To RL[CL].N Do AncH[K] := False;
  For J := 0 To High(Hd) Do
  Begin
    SetLength(T, 0);
    Ancestors(Hd[J], AncH);
    For K := 0 To RL[CL].N - 1 Do
      If AncH[K] And Not Anc[K] Then
      Begin
        Anc[K] := True;
        Inc(NewCs);
      End;
  End;
  InHeads := False;
  For J := 0 To High(Hd) Do
    If Hd[J] = WdP1 Then InHeads := True;
  If NewCs = 0 Then WrLn('update: (current)')
  Else If Not InHeads Then WrLn('update: ' + IStr(NewCs) + ' new changesets (update)')
  Else WrLn('update: ' + IStr(NewCs) + ' new changesets, ' + IStr(Length(Hd)) + ' branch heads (merge)');
  SaveDirstate;
End;

{ ---- annotate ---- }

Procedure CmdAnnotate;
Var R, K, I, J, FL, FR, Cnt : LongInt; M : TManifest; Revs : TIntArr; Lines, Prev : TLines; Own, PrevOwn : TIntArr;
    MA, MB : TIntArr; Chain : TIntArr; P, Pre : AnsiString; C : TChange; Users : TStrArr; LinkR : LongInt;
    Cols : TStrArr; Wid : Array[0..4] Of LongInt;
Begin
  ParseOpts(CmdArgv, 'r|rev= |follow |no-follow a|text u|user f|file d|date n|number c|changeset ' +
    'l|line-number w|ignore-all-space b|ignore-space-change B|ignore-blank-lines Z|ignore-space-at-eol ' +
    'I|include= X|exclude= T|template=');
  NeedRepo;
  If Length(Args) = 0 Then Abort_('at least one filename or pattern is required');
  If HasOpt('rev') Then R := RevOf(OptVal('rev')) Else R := WdP1;
  M := ManifestOf(R);
  SetPats(Args);
  For K := 0 To High(M.Paths) Do
  Begin
    P := M.Paths[K];
    If Not MatchPats(P) Then Continue;
    FL := Filelog(P);
    FR := RlFind(FL, M.Nodes[K]);
    { chaine des premiers parents du filelog }
    SetLength(Chain, 0);
    Cnt := 0;
    While FR >= 0 Do
    Begin
      SetLength(Chain, Cnt + 1);
      Chain[Cnt] := FR;
      Inc(Cnt);
      FR := RL[FL].P1[FR];
    End;
    SetLength(Prev, 0);
    SetLength(PrevOwn, 0);
    For I := Cnt - 1 DownTo 0 Do
    Begin
      Lines := SplitLines(StripMeta(RlText(FL, Chain[I])));
      SetLength(Own, Length(Lines));
      DiffMatch(Prev, Lines, MA, MB);
      LinkR := RL[FL].Link[Chain[I]];
      For J := 0 To High(Lines) Do
        If MB[J] >= 0 Then Own[J] := PrevOwn[MB[J]] Else Own[J] := LinkR;
      Prev := Lines;
      PrevOwn := Own;
    End;
    If IsBinaryText(StripMeta(RlText(FL, RlFind(FL, M.Nodes[K])))) And Not HasOpt('text') Then
    Begin
      WrLn(DispPath(P) + ': binary file');
      Continue;
    End;
    { colonnes alignees a droite sur la plus large, comme hg }
    SetLength(Cols, 5 * Length(Prev));
    For I := 0 To 4 Do Wid[I] := 0;
    For J := 0 To High(Prev) Do
    Begin
      C := GetChange(PrevOwn[J]);
      For I := 0 To 4 Do Cols[J * 5 + I] := '';
      If HasOpt('user') Then Cols[J * 5] := ShortUser(C.User);
      If HasOpt('number') Or Not (HasOpt('user') Or HasOpt('changeset') Or HasOpt('date') Or HasOpt('file')) Then
        Cols[J * 5 + 1] := IStr(PrevOwn[J]);
      If HasOpt('changeset') Then Cols[J * 5 + 2] := ShortHex(RlNode(CL, PrevOwn[J]));
      If HasOpt('date') Then Cols[J * 5 + 3] := HgDate(C.Time, C.Tz);
      If HasOpt('file') Then Cols[J * 5 + 4] := P;
      For I := 0 To 4 Do
        If Length(Cols[J * 5 + I]) > Wid[I] Then Wid[I] := Length(Cols[J * 5 + I]);
    End;
    For J := 0 To High(Prev) Do
    Begin
      Pre := '';
      For I := 0 To 4 Do
        If Wid[I] > 0 Then
        Begin
          If Pre <> '' Then Pre := Pre + ' ';
          Pre := Pre + PadL(Cols[J * 5 + I], Wid[I]);
        End;
      If HasOpt('line-number') Then Pre := Pre + ':' + IStr(J + 1);
      Wr(Pre + ': ' + LineBody(Prev[J]) + #10);
    End;
  End;
  If Length(Users) = 0 Then ;
  If Length(Revs) = 0 Then ;
End;

{ ==================================================================== }
{ Partie 13 - Echanges : clone, pull, push (local et HTTP), serve       }
{ ==================================================================== }

Type
  TRepoCtx = Record
    Root, Hg, Store : AnsiString;
    Req : TStrArr;
    St, Fn, Dot, Gd : Boolean;
    C, M : LongInt;
    FN_ : TStrArr;
    FH : TIntArr;
    Fc : TStrArr;
    FcL, FcD : Boolean;
  End;

Procedure CtxSave(Var X : TRepoCtx);
Begin
  X.Root := RepoRoot; X.Hg := HgDir; X.Store := StoreDir; X.Req := Requires;
  X.St := UseStore; X.Fn := UseFncache; X.Dot := UseDotencode; X.Gd := UseGD;
  X.C := CL; X.M := MF; X.FN_ := FlName; X.FH := FlHandle; X.Fc := FnCache;
  X.FcL := FnCacheLoaded; X.FcD := FnCacheDirty;
End;

Procedure CtxLoad(Const X : TRepoCtx);
Begin
  RepoRoot := X.Root; HgDir := X.Hg; StoreDir := X.Store; Requires := X.Req;
  UseStore := X.St; UseFncache := X.Fn; UseDotencode := X.Dot; UseGD := X.Gd;
  CL := X.C; MF := X.M; FlName := X.FN_; FlHandle := X.FH; FnCache := X.Fc;
  FnCacheLoaded := X.FcL; FnCacheDirty := X.FcD;
  BrCacheN := -1;
  TagsLoaded := False;
End;

{ ouvre un second depot (source ou destination) sans toucher au premier }
Procedure OpenOther(Root : AnsiString; Var X : TRepoCtx);
Begin
  RepoRoot := Root;
  HgDir := PathJoin(Root, '.hg');
  If Not DirExists(HgDir) Then Abort_('repository ' + Root + ' not found');
  SetLength(FlName, 0);
  SetLength(FlHandle, 0);
  { OpenStore remet RL a zero : on le garde et on ajoute }
  SetLength(Requires, 0);
  ReadRequires(PathJoin(HgDir, 'requires'));
  UseStore := HasReq('store');
  If UseStore Then StoreDir := PathJoin(HgDir, 'store') Else StoreDir := HgDir;
  If HasReq('share-safe') Then ReadRequires(PathJoin(StoreDir, 'requires'));
  UseFncache := UseStore And HasReq('fncache');
  UseDotencode := UseFncache And HasReq('dotencode');
  UseGD := HasReq('generaldelta');
  FnCacheLoaded := False;
  FnCacheDirty := False;
  CL := RlOpen(PathJoin(StoreDir, '00changelog.i'));
  If RL[CL].N = 0 Then
  Begin
    RL[CL].Header := 1 Or RL_INLINE;
    RL[CL].GD := False;
  End;
  MF := RlOpen(PathJoin(StoreDir, '00manifest.i'));
  If RL[MF].N = 0 Then
  Begin
    RL[MF].GD := UseGD;
    If UseGD Then RL[MF].Header := 1 Or RL_INLINE Or RL_GD Else RL[MF].Header := 1 Or RL_INLINE;
  End;
  CtxSave(X);
End;

{ chemin d'un depot donne en argument (ou [paths]) }
Function ResolvePath(S, Def : AnsiString) : AnsiString;
Begin
  If S = '' Then S := Def;
  If CfgGet('paths', S, '') <> '' Then S := CfgGet('paths', S, '');
  Result := S;
End;

Function IsHttp(S : AnsiString) : Boolean;
Begin
  Result := StartsWith(LowerS(S), 'http://') Or StartsWith(LowerS(S), 'https://');
End;

Function LocalRepoPath(S : AnsiString) : AnsiString;
Begin
  If StartsWith(LowerS(S), 'file://') Then S := Copy(S, 8, Length(S));
  Result := NormPath(PathResolve(GetCwd, S));
End;

Var
  XferCs, XferChanges : LongInt;
  XferFiles : TStrArr;
  XferFirst, XferLast : AnsiString;

{ copie dans D les changesets de S absents de D ; Only : limite aux
  ancetres de ces revisions de S (vide : tout) }
Function Transfer(Var S, D : TRepoCtx; Const Heads : TIntArr; DryRun : Boolean) : TIntArr;
Var Want, Miss : Array Of Boolean; K, J, N, R, Base, FSrc, FDst, P1, P2 : LongInt; Missing, Map : TIntArr;
    Files : TStrArr; C : TChange; T : AnsiString; Linked : LongInt;
Begin
  N := RL[S.C].N;
  SetLength(Want, N + 1);
  SetLength(Miss, N + 1);
  If Length(Heads) = 0 Then
    For K := 0 To N - 1 Do Want[K] := True
  Else
  Begin
    For K := 0 To N - 1 Do Want[K] := False;
    For J := 0 To High(Heads) Do
      If Heads[J] >= 0 Then
      Begin
        Want[Heads[J]] := True;
      End;
    For K := N - 1 DownTo 0 Do
      If Want[K] Then
      Begin
        If RL[S.C].P1[K] >= 0 Then Want[RL[S.C].P1[K]] := True;
        If RL[S.C].P2[K] >= 0 Then Want[RL[S.C].P2[K]] := True;
      End;
  End;
  SetLength(Missing, 0);
  SetLength(Map, N + 1);
  Base := RL[D.C].N;
  For K := 0 To N - 1 Do
  Begin
    Miss[K] := False;
    Map[K] := RlFind(D.C, RL[S.C].Node[K]);
    If Want[K] And (Map[K] < 0) Then
    Begin
      Miss[K] := True;
      Map[K] := Base + Length(Missing);
      SetLength(Missing, Length(Missing) + 1);
      Missing[High(Missing)] := K;
    End;
  End;
  Result := Missing;
  XferCs := Length(Missing);
  XferChanges := 0;
  SetLength(XferFiles, 0);
  If (Length(Missing) = 0) Or DryRun Then Exit;
  XferFirst := ShortHex(RL[S.C].Node[Missing[0]]);
  XferLast := ShortHex(RL[S.C].Node[Missing[High(Missing)]]);
  { fichiers touches }
  CtxLoad(S);
  SetLength(Files, 0);
  For K := 0 To High(Missing) Do
  Begin
    C := GetChange(Missing[K]);
    For J := 0 To High(C.Files) Do AddUnique(Files, C.Files[J]);
  End;
  SortPaths(Files);
  { manifests }
  For K := 0 To RL[S.M].N - 1 Do
  Begin
    Linked := RL[S.M].Link[K];
    If (Linked < 0) Or (Linked >= N) Or Not Miss[Linked] Then Continue;
    If RlFind(D.M, RL[S.M].Node[K]) >= 0 Then Continue;
    T := RlText(S.M, K);
    If RL[S.M].P1[K] >= 0 Then P1 := RlFind(D.M, RL[S.M].Node[RL[S.M].P1[K]]) Else P1 := -1;
    If RL[S.M].P2[K] >= 0 Then P2 := RlFind(D.M, RL[S.M].Node[RL[S.M].P2[K]]) Else P2 := -1;
    RlAdd(D.M, T, Map[Linked], P1, P2);
  End;
  { fichiers }
  For J := 0 To High(Files) Do
  Begin
    CtxLoad(S);
    FSrc := Filelog(Files[J]);
    CtxSave(S);
    CtxLoad(D);
    FDst := Filelog(Files[J]);
    CtxSave(D);
    For K := 0 To RL[FSrc].N - 1 Do
    Begin
      Linked := RL[FSrc].Link[K];
      If (Linked < 0) Or (Linked >= N) Or Not Miss[Linked] Then Continue;
      If RlFind(FDst, RL[FSrc].Node[K]) >= 0 Then Continue;
      T := RlText(FSrc, K);
      If RL[FSrc].P1[K] >= 0 Then P1 := RlFind(FDst, RL[FSrc].Node[RL[FSrc].P1[K]]) Else P1 := -1;
      If RL[FSrc].P2[K] >= 0 Then P2 := RlFind(FDst, RL[FSrc].Node[RL[FSrc].P2[K]]) Else P2 := -1;
      RlAdd(FDst, T, Map[Linked], P1, P2);
      Inc(XferChanges);
      AddUnique(XferFiles, Files[J]);
    End;
  End;
  { changelog }
  For K := 0 To High(Missing) Do
  Begin
    R := Missing[K];
    T := RlText(S.C, R);
    If RL[S.C].P1[R] >= 0 Then P1 := Map[RL[S.C].P1[R]] Else P1 := -1;
    If RL[S.C].P2[R] >= 0 Then P2 := Map[RL[S.C].P2[R]] Else P2 := -1;
    If RlAdd(D.C, T, Map[R], P1, P2) <> Map[R] Then Abort_('consistency error while adding changesets');
  End;
  CtxLoad(D);
  SaveAll;
  CtxSave(D);
End;

Procedure XferReport(NewCs : Boolean);
Begin
  Status_('adding changesets');
  Status_('adding manifests');
  Status_('adding file changes');
  Status_('added ' + IStr(XferCs) + ' changesets with ' + IStr(XferChanges) + ' changes to ' +
    IStr(Length(XferFiles)) + ' files');
  If Not NewCs Then Exit;
  If XferCs = 1 Then Status_('new changesets ' + XferFirst)
  Else Status_('new changesets ' + XferFirst + ':' + XferLast);
End;

{ ---- client HTTP (protocole de Mercurial, version 1) ---- }

Var
  HttpStatus : LongInt;
  HttpCType : AnsiString;

Function HttpGet(Url : AnsiString) : AnsiString;
Var U : TUrl; Path, L, Key, Val, Te : AnsiString; Len : Int64; P, Hops : LongInt; Chunk : AnsiString; B : TSBuf;
    V : Int64;
Begin
  Result := '';
  Hops := 0;
  Repeat
    { schema://hote[:port] puis le chemin et la requete tels quels }
    P := Pos('://', Url);
    If P = 0 Then Abort_('invalid URL: ' + Url);
    Path := Copy(Url, P + 3, Length(Url));
    Key := Path;
    P := 1;
    While (P <= Length(Key)) And (Key[P] <> '/') And (Key[P] <> '?') Do Inc(P);
    Path := Copy(Key, P, Length(Key));
    If Not ParseUrl(Copy(Url, 1, Pos('://', Url) + 2) + Copy(Key, 1, P - 1) + '/', U) Then Abort_('invalid URL: ' + Url);
    If Path = '' Then Path := '/';
    If Path[1] = '?' Then Path := '/' + Path;
    If Not NetConnect(U.Host, U.Port, U.Scheme = 'https') Then
      Abort_('error: ' + NetErr + ' (' + U.Host + ')');
    NetSend('GET ' + Path + ' HTTP/1.1'#13#10'Host: ' + U.Host + #13#10 +
      'User-Agent: mercurial/proto-1.0 (Mercurial ' + HG_VERSION + ')'#13#10 +
      'Accept: application/mercurial-0.1'#13#10'Accept-Encoding: identity'#13#10 +
      'Connection: close'#13#10#13#10);
    If Not NetLine(L) Then Abort_('HTTP error: no answer from ' + U.Host);
    HttpStatus := 0;
    P := Pos(' ', L);
    If P > 0 Then HttpStatus := LongInt(StrToIntDef(Copy(L, P + 1, 3), 0));
    Len := -1;
    Te := '';
    HttpCType := '';
    Key := '';
    Repeat
      If Not NetLine(L) Then Break;
      L := TrimRightS(L);
      If L = '' Then Break;
      P := Pos(':', L);
      If P = 0 Then Continue;
      Key := LowerS(TrimS(Copy(L, 1, P - 1)));
      Val := TrimS(Copy(L, P + 1, Length(L)));
      If Key = 'content-length' Then Len := StrToIntDef(Val, -1)
      Else If Key = 'transfer-encoding' Then Te := LowerS(Val)
      Else If Key = 'content-type' Then HttpCType := LowerS(Val)
      Else If Key = 'location' Then Url := UrlJoin(Url, Val);
    Until False;
    SBInit(B);
    If Te = 'chunked' Then
    Begin
      Repeat
        If Not NetLine(L) Then Break;
        L := TrimS(L);
        P := Pos(';', L);
        If P > 0 Then L := Copy(L, 1, P - 1);
        V := 0;
        For P := 1 To Length(L) Do V := V * 16 + HexVal(L[P]);
        If V = 0 Then Break;
        If Not NetBytes(LongInt(V), Chunk) Then Break;
        SBAdd(B, Chunk);
        NetLine(L);
      Until False;
    End
    Else If Len >= 0 Then
    Begin
      If (Len > 0) And NetBytes(LongInt(Len), Chunk) Then SBAdd(B, Chunk);
    End
    Else
    Begin
      While NetBytes(1, Chunk) Do SBAdd(B, Chunk);
    End;
    NetClose;
    Result := SBText(B);
    If (HttpStatus >= 300) And (HttpStatus < 400) And (Hops < 5) Then
    Begin
      Inc(Hops);
      Continue;
    End;
    Break;
  Until False;
End;

Function WireCmd(Base, Cmd, Params : AnsiString) : AnsiString;
Var U : AnsiString;
Begin
  U := Base;
  While (U <> '') And (U[Length(U)] = '/') Do SetLength(U, Length(U) - 1);
  U := U + '/?cmd=' + Cmd;
  If Params <> '' Then U := U + '&' + Params;
  Result := HttpGet(U);
  If HttpStatus = 401 Then Abort_('authorization failed');
  If HttpStatus = 404 Then Abort_('HTTP Error 404: Not Found');
  If (HttpStatus < 200) Or (HttpStatus >= 300) Then Abort_('HTTP Error ' + IStr(HttpStatus));
  If Pos('mercurial', HttpCType) = 0 Then
    Abort_('''' + Base + ''' does not appear to be an hg repository');
End;

{ applique un changegroup (version 1) ; rend le nombre de changesets }
Function ApplyCg(Cg : AnsiString) : LongInt;
Var P, Len, Group, K, R, Link, P1, P2, H : LongInt; Node, N1, N2, Cs, Delta, PrevNode, PrevText, T, Fname : AnsiString;
    FileH : LongInt; First : Boolean; NewCl : TIntArr;

  Function NextChunk(Var D : AnsiString) : Boolean;
  Begin
    Result := False;
    If P + 3 > Length(Cg) Then Exit;
    Len := RdBE32(Cg, P);
    If Len <= 4 Then
    Begin
      P := P + 4;
      Exit;
    End;
    D := Copy(Cg, P + 4, Len - 4);
    P := P + Len;
    Result := True;
  End;

  Procedure AddGroup(G : LongInt);
  Var D : AnsiString; Rev : LongInt;
  Begin
    PrevNode := '';
    PrevText := '';
    First := True;
    While NextChunk(D) Do
    Begin
      Node := Copy(D, 1, 20);
      N1 := Copy(D, 21, 20);
      N2 := Copy(D, 41, 20);
      Cs := Copy(D, 61, 20);
      Delta := Copy(D, 81, Length(D));
      If First Then
      Begin
        If IsNull(N1) Then PrevText := ''
        Else
        Begin
          Rev := RlFind(G, N1);
          If Rev < 0 Then Abort_('unknown parent in changegroup');
          PrevText := RlText(G, Rev);
        End;
        First := False;
      End;
      T := ApplyPatch(PrevText, Delta);
      If IsNull(N1) Then P1 := -1 Else P1 := RlFind(G, N1);
      If IsNull(N2) Then P2 := -1 Else P2 := RlFind(G, N2);
      If G = CL Then Link := RL[CL].N Else Link := RlFind(CL, Cs);
      If Link < 0 Then Link := RL[CL].N - 1;
      If (G = CL) And (RlFind(CL, Node) < 0) Then
      Begin
        SetLength(NewCl, Length(NewCl) + 1);
        NewCl[High(NewCl)] := RL[CL].N;
      End;
      Rev := RlAdd(G, T, Link, P1, P2);
      If Not BytesEq(RL[G].Node[Rev], Node) Then Abort_('integrity check failed on ' + RL[G].IdxPath);
      If (G <> CL) And (G <> MF) Then
      Begin
        Inc(XferChanges);
        AddUnique(XferFiles, Fname);
      End;
      PrevText := T;
    End;
  End;

Begin
  P := 1;
  XferChanges := 0;
  SetLength(XferFiles, 0);
  SetLength(NewCl, 0);
  Fname := '';
  AddGroup(CL);
  AddGroup(MF);
  Repeat
    If Not NextChunk(Fname) Then Break;
    FileH := Filelog(Fname);
    AddGroup(FileH);
  Until False;
  Result := Length(NewCl);
  XferCs := Result;
  If Result > 0 Then
  Begin
    XferFirst := ShortHex(RL[CL].Node[NewCl[0]]);
    XferLast := ShortHex(RL[CL].Node[NewCl[High(NewCl)]]);
  End;
  SaveAll;
  If (H = 0) And (K = 0) And (R = 0) And (Group = 0) And (N2 = '') And (Cs = '') Then ;
End;

{ pull HTTP dans le depot ouvert ; rend le nombre de changesets }
Function HttpPull(Url : AnsiString; Clone_ : Boolean) : LongInt;
Var Caps, HeadsS, Known, Common, Cg, Q : AnsiString; Hd, L : TStrArr; K : LongInt; Loc : TIntArr; AllKnown : Boolean;
Begin
  Result := 0;
  Caps := WireCmd(Url, 'capabilities', '');
  If (Pos('getbundle', Caps) = 0) And (Pos('changegroupsubset', Caps) = 0) Then
    Abort_('the remote server does not offer getbundle');
  HeadsS := TrimS(WireCmd(Url, 'heads', ''));
  Hd := SplitWords(HeadsS);
  AllKnown := True;
  For K := 0 To High(Hd) Do
    If RlFind(CL, NodeOfHex(Hd[K])) < 0 Then AllKnown := False;
  If Not Clone_ Then Status_('searching for changes');
  If AllKnown Or (Length(Hd) = 0) Then
  Begin
    Status_('no changes found');
    Exit;
  End;
  { noeuds communs : nos tetes connues du serveur }
  Common := '';
  If RL[CL].N > 0 Then
  Begin
    Loc := RlHeads(CL);
    Q := '';
    For K := 0 To High(Loc) Do
    Begin
      If Q <> '' Then Q := Q + '+';
      Q := Q + HexNode(RL[CL].Node[Loc[K]]);
    End;
    Known := TrimS(WireCmd(Url, 'known', 'nodes=' + Q));
    For K := 0 To High(Loc) Do
      If (K < Length(Known)) And (Known[K + 1] = '1') Then
      Begin
        If Common <> '' Then Common := Common + '+';
        Common := Common + HexNode(RL[CL].Node[Loc[K]]);
      End;
  End;
  If Clone_ Then Status_('requesting all changes');
  Q := 'heads=' + JoinStr(Hd, '+');
  If Common <> '' Then Q := Q + '&common=' + Common;
  Cg := WireCmd(Url, 'getbundle', Q);
  If Pos('application/mercurial-0.2', HttpCType) > 0 Then
    Abort_('the server answered with the protocol 0.2 (not supported)');
  If Pos('application/mercurial-0.1', HttpCType) > 0 Then Cg := InflateAny(Cg);
  If StartsWith(Cg, 'HG10UN') Then Cg := Copy(Cg, 7, Length(Cg))
  Else If StartsWith(Cg, 'HG20') Then Abort_('bundle2 is not supported by Zero Hg');
  Result := ApplyCg(Cg);
  XferReport(True);
  If L = Nil Then ;
End;

{ ---- commandes ---- }

Procedure WriteDefaultPath(Root, Src : AnsiString);
Begin
  FileWrite(PathJoin(PathJoin(Root, '.hg'), 'hgrc'), '# example repository config (see ''hg help config'' for more info)'#10 +
    '[paths]'#10'default = ' + Src + #10);
End;

Procedure CmdClone;
Var Src, Dst : AnsiString; S, D : TRepoCtx; NoHd : TIntArr; R : LongInt; Hd : TIntArr; Br : AnsiString;
Begin
  ParseOpts(CmdArgv, 'U|noupdate u|updaterev= r|rev= b|branch= |pull |uncompressed |stream ' +
    'e|ssh= |remotecmd= |insecure');
  If Length(Args) = 0 Then
  Begin
    ErrLn('hg clone: invalid arguments');
    Quit(255);
  End;
  Src := Args[0];
  If Length(Args) > 1 Then Dst := Args[1]
  Else
  Begin
    Dst := Src;
    While (Dst <> '') And ((Dst[Length(Dst)] = '/') Or (Dst[Length(Dst)] = '\')) Do SetLength(Dst, Length(Dst) - 1);
    If IsHttp(Dst) Then Dst := UrlBaseName(Dst) Else Dst := BaseName(Dst);
  End;
  Dst := NormPath(PathResolve(GetCwd, Dst));
  If DirExists(Dst) Then
  Begin
    If DirExists(PathJoin(Dst, '.hg')) Or (FindRoot(Dst) = Dst) Then Abort_('destination ''' + Args[Length(Args) - 1] + ''' is not empty');
  End;
  SetLength(NoHd, 0);
  If IsHttp(Src) Then
  Begin
    CreateRepo(Dst);
    OpenRepoAt(Dst);
    HttpPull(Src, True);
  End
  Else
  Begin
    Src := LocalRepoPath(Src);
    If Not DirExists(PathJoin(Src, '.hg')) Then Abort_('repository ' + Args[0] + ' not found');
    CreateRepo(Dst);
    SetLength(RL, 0);
    OpenOther(Src, S);
    OpenOther(Dst, D);
    CtxLoad(S);
    If HasOpt('rev') Then
    Begin
      SetLength(Hd, 1);
      Hd[0] := RevOf(OptVal('rev'));
    End
    Else SetLength(Hd, 0);
    Transfer(S, D, Hd, False);
    CtxLoad(D);
  End;
  WriteDefaultPath(Dst, Src);
  OpenRepoAt(Dst);
  LoadDirstate;
  WdP1 := -1;
  WdP2 := -1;
  P1ManLoaded := False;
  BrCacheN := -1;
  TagsLoaded := False;
  If HasOpt('noupdate') Then Exit;
  If RL[CL].N = 0 Then Exit;
  If HasOpt('updaterev') Then R := RevOf(OptVal('updaterev'))
  Else If HasOpt('branch') Then R := RevOf(OptVal('branch'))
  Else
  Begin
    Hd := BranchHeads('default', False);
    If Length(Hd) > 0 Then R := Hd[0] Else R := Tip;
  End;
  Br := BranchOf(R);
  Status_('updating to branch ' + Br);
  RepoRoot := Dst;
  DoUpdate(R, True);
End;

Procedure CmdPull;
Var Src : AnsiString; Me, S : TRepoCtx; Hd : TIntArr; K, N : LongInt; RS : TStrArr;
Begin
  ParseOpts(CmdArgv, 'u|update f|force r|rev= B|bookmark= b|branch= e|ssh= |remotecmd= |insecure');
  NeedRepo;
  If Length(Args) > 0 Then Src := ResolvePath(Args[0], '') Else Src := CfgGet('paths', 'default', '');
  If Src = '' Then AbortHint('default repository not configured!', 'see ''hg help config.paths''');
  If Not IsHttp(Src) Then Src := LocalRepoPath(Src);
  Status_('pulling from ' + Src);
  If IsHttp(Src) Then N := HttpPull(Src, False)
  Else
  Begin
    If Not DirExists(PathJoin(Src, '.hg')) Then Abort_('repository ' + Src + ' not found');
    CtxSave(Me);
    OpenOther(Src, S);
    RS := OptVals('rev');
    SetLength(Hd, 0);
    For K := 0 To High(RS) Do
    Begin
      SetLength(Hd, Length(Hd) + 1);
      Hd[High(Hd)] := RevOf(RS[K]);
    End;
    If RL[Me.C].N = 0 Then Status_('requesting all changes') Else Status_('searching for changes');
    Transfer(S, Me, Hd, True);
    If XferCs = 0 Then
    Begin
      CtxLoad(Me);
      Status_('no changes found');
      Exit;
    End;
    Transfer(S, Me, Hd, False);
    CtxLoad(Me);
    N := XferCs;
    XferReport(True);
  End;
  If N = 0 Then Exit;
  BrCacheN := -1;
  TagsLoaded := False;
  If HasOpt('update') Then DoUpdate(DefaultUpdateRev, False)
  Else Status_('(run ''hg update'' to get a working copy)');
End;

{ nombre de tetes par branche dans le depot ouvert }
Function HeadCount(Br : AnsiString) : LongInt;
Begin
  Result := Length(BranchHeads(Br, False));
End;

Procedure CmdPush;
Var Dst : AnsiString; Me, D : TRepoCtx; Hd, Miss, RHd : TIntArr; K, J : LongInt; RS, Brs : TStrArr; Before : TIntArr;
Begin
  ParseOpts(CmdArgv, 'f|force r|rev= B|bookmark= b|branch= |new-branch |all-bookmarks e|ssh= |remotecmd= |insecure');
  NeedRepo;
  If Length(Args) > 0 Then Dst := ResolvePath(Args[0], '') Else Dst := CfgGet('paths', 'default-push', '');
  If Dst = '' Then Dst := CfgGet('paths', 'default', '');
  If Dst = '' Then AbortHint('default repository not configured!', 'see ''hg help config.paths''');
  If IsHttp(Dst) Then Abort_('push over HTTP is not supported by Zero Hg (push to a local path)');
  Dst := LocalRepoPath(Dst);
  If Not DirExists(PathJoin(Dst, '.hg')) Then Abort_('repository ' + Dst + ' not found');
  Status_('pushing to ' + Dst);
  CtxSave(Me);
  RS := OptVals('rev');
  SetLength(Hd, 0);
  For K := 0 To High(RS) Do
  Begin
    SetLength(Hd, Length(Hd) + 1);
    Hd[High(Hd)] := RevOf(RS[K]);
  End;
  OpenOther(Dst, D);
  CtxLoad(Me);
  Status_('searching for changes');
  Miss := Transfer(Me, D, Hd, True);
  If Length(Miss) = 0 Then
  Begin
    Status_('no changes found');
    ExitCode_ := 1;
    Exit;
  End;
  { nouvelles branches ou nouvelles tetes chez la destination ? }
  If Not HasOpt('force') Then
  Begin
    SetLength(Brs, 0);
    For K := 0 To High(Miss) Do AddUnique(Brs, BranchOf(Miss[K]));
    CtxLoad(D);
    SetLength(Before, Length(Brs));
    For K := 0 To High(Brs) Do
    Begin
      If IndexStr(BranchNames, Brs[K]) < 0 Then
      Begin
        If Not HasOpt('new-branch') Then
          AbortHint('push creates new remote branches: ' + Brs[K] + '!', 'use ''hg push --new-branch'' to create new remote branches');
        Before[K] := -1;
      End
      Else Before[K] := HeadCount(Brs[K]);
    End;
    { tetes apres l'envoi : celles de la source qui contiennent les manquants }
    CtxLoad(Me);
    For K := 0 To High(Brs) Do
    Begin
      If Before[K] < 0 Then Continue;
      J := 0;
      { une tete distante non ancetre d'une tete locale envoyee = tete en plus }
      CtxLoad(D);
      RHd := BranchHeads(Brs[K], False);
      CtxLoad(Me);
      For J := 0 To High(RHd) Do
        If RlFind(Me.C, RL[D.C].Node[RHd[J]]) < 0 Then
          AbortHint('push creates new remote head ' + ShortHex(RL[Me.C].Node[Miss[High(Miss)]]) + '!',
            'pull and merge or see ''hg help push'' for details about pushing new heads');
      For J := 0 To High(RHd) Do
        If Not IsAncestor(RlFind(Me.C, RL[D.C].Node[RHd[J]]), Miss[High(Miss)]) Then
            AbortHint('push creates new remote head ' + ShortHex(RL[Me.C].Node[Miss[High(Miss)]]) + '!',
              'merge or see ''hg help push'' for details about pushing new heads');
    End;
  End;
  CtxLoad(Me);
  Transfer(Me, D, Hd, False);
  XferReport(False);
  CtxLoad(Me);
End;

Procedure CmdIncoming(Outgoing : Boolean);
Var Other : AnsiString; Me, O : TRepoCtx; Miss, Hd : TIntArr; K : LongInt;
Begin
  ParseOpts(CmdArgv, 'f|force n|newest-first |bundle= r|rev= B|bookmarks b|branch= p|patch g|git ' +
    'l|limit= M|no-merges |stat G|graph |style= T|template= e|ssh= |remotecmd= |insecure S|subrepos');
  NeedRepo;
  If Length(Args) > 0 Then Other := ResolvePath(Args[0], '') Else Other := CfgGet('paths', 'default', '');
  If Other = '' Then AbortHint('default repository not configured!', 'see ''hg help config.paths''');
  If IsHttp(Other) Then Abort_('incoming/outgoing over HTTP is not supported by Zero Hg');
  Other := LocalRepoPath(Other);
  If Not DirExists(PathJoin(Other, '.hg')) Then Abort_('repository ' + Other + ' not found');
  Status_('comparing with ' + Other);
  CtxSave(Me);
  OpenOther(Other, O);
  SetLength(Hd, 0);
  Status_('searching for changes');
  If Outgoing Then
  Begin
    CtxLoad(Me);
    Miss := Transfer(Me, O, Hd, True);
    CtxLoad(Me);
  End
  Else
  Begin
    CtxLoad(O);
    Miss := Transfer(O, Me, Hd, True);
  End;
  If Length(Miss) = 0 Then
  Begin
    Status_('no changes found');
    ExitCode_ := 1;
    CtxLoad(Me);
    Exit;
  End;
  For K := 0 To High(Miss) Do ShowChange(Miss[K], HasOpt('patch'));
  CtxLoad(Me);
End;

{ ---- serveur HTTP minimal (hg serve) ---- }

{ zlib "stocke" (sans compression) : en-tete, blocs de 65535 octets au
  plus, Adler-32 }
Function ZlibStored(D : AnsiString) : AnsiString;
Var B : TSBuf; P, N : LongInt; A, S1, S2 : LongWord; K : LongInt;
Begin
  SBInit(B);
  SBAdd(B, ChrS($78) + ChrS($01));
  P := 1;
  Repeat
    N := Length(D) - P + 1;
    If N > 65535 Then N := 65535;
    If P + N > Length(D) Then SBAdd(B, ChrS(1)) Else SBAdd(B, ChrS(0));
    SBAdd(B, ChrS(N And 255) + ChrS(N Shr 8) + ChrS((Not N) And 255) + ChrS(((Not N) Shr 8) And 255));
    If N > 0 Then SBAdd(B, Copy(D, P, N));
    P := P + N;
  Until P > Length(D);
  S1 := 1;
  S2 := 0;
  For K := 1 To Length(D) Do
  Begin
    S1 := (S1 + Ord(D[K])) Mod 65521;
    S2 := (S2 + S1) Mod 65521;
  End;
  A := (S2 Shl 16) Or S1;
  SBAdd(B, BE32(LongInt(A)));
  Result := SBText(B);
End;

{ changegroup version 1 des changesets absents de Common, ancetres de Heads }
Function MakeCg(Const HeadsN, CommonN : TStrArr) : AnsiString;
Var Want, Has : Array Of Boolean; K, J, R, N, FL : LongInt; Out_ : TSBuf; Sel : TIntArr; Files : TStrArr; C : TChange;
    Mrevs : TIntArr;

  Procedure Chunk(D : AnsiString);
  Begin
    SBAdd(Out_, BE32(Length(D) + 4));
    SBAdd(Out_, D);
  End;

  Procedure Group(H : LongInt; Const Revs : TIntArr);
  Var I : LongInt; Prev, T : AnsiString;
  Begin
    Prev := '';
    For I := 0 To High(Revs) Do
    Begin
      T := RlText(H, Revs[I]);
      If I = 0 Then
      Begin
        If RL[H].P1[Revs[I]] >= 0 Then Prev := RlText(H, RL[H].P1[Revs[I]]) Else Prev := '';
      End;
      Chunk(RL[H].Node[Revs[I]] + RlNode(H, RL[H].P1[Revs[I]]) + RlNode(H, RL[H].P2[Revs[I]]) +
        RL[CL].Node[RL[H].Link[Revs[I]]] + BE32(0) + BE32(Length(Prev)) + BE32(Length(T)) + T);
      Prev := T;
    End;
    SBAdd(Out_, BE32(0));
  End;

Begin
  N := RL[CL].N;
  SetLength(Want, N + 1);
  SetLength(Has, N + 1);
  For K := 0 To N - 1 Do
  Begin
    Want[K] := False;
    Has[K] := False;
  End;
  For K := 0 To High(HeadsN) Do
  Begin
    R := RlFind(CL, NodeOfHex(HeadsN[K]));
    If R >= 0 Then Want[R] := True;
  End;
  For K := 0 To High(CommonN) Do
  Begin
    R := RlFind(CL, NodeOfHex(CommonN[K]));
    If R >= 0 Then Has[R] := True;
  End;
  For K := N - 1 DownTo 0 Do
  Begin
    If Want[K] Then
    Begin
      If RL[CL].P1[K] >= 0 Then Want[RL[CL].P1[K]] := True;
      If RL[CL].P2[K] >= 0 Then Want[RL[CL].P2[K]] := True;
    End;
    If Has[K] Then
    Begin
      If RL[CL].P1[K] >= 0 Then Has[RL[CL].P1[K]] := True;
      If RL[CL].P2[K] >= 0 Then Has[RL[CL].P2[K]] := True;
    End;
  End;
  SetLength(Sel, 0);
  For K := 0 To N - 1 Do
    If Want[K] And Not Has[K] Then
    Begin
      SetLength(Sel, Length(Sel) + 1);
      Sel[High(Sel)] := K;
    End;
  SBInit(Out_);
  Group(CL, Sel);
  SetLength(Mrevs, 0);
  For K := 0 To RL[MF].N - 1 Do
    If (RL[MF].Link[K] >= 0) And (RL[MF].Link[K] < N) And Want[RL[MF].Link[K]] And Not Has[RL[MF].Link[K]] Then
    Begin
      SetLength(Mrevs, Length(Mrevs) + 1);
      Mrevs[High(Mrevs)] := K;
    End;
  Group(MF, Mrevs);
  SetLength(Files, 0);
  For K := 0 To High(Sel) Do
  Begin
    C := GetChange(Sel[K]);
    For J := 0 To High(C.Files) Do AddUnique(Files, C.Files[J]);
  End;
  SortPaths(Files);
  For J := 0 To High(Files) Do
  Begin
    FL := Filelog(Files[J]);
    SetLength(Mrevs, 0);
    For K := 0 To RL[FL].N - 1 Do
      If (RL[FL].Link[K] >= 0) And (RL[FL].Link[K] < N) And Want[RL[FL].Link[K]] And Not Has[RL[FL].Link[K]] Then
      Begin
        SetLength(Mrevs, Length(Mrevs) + 1);
        Mrevs[High(Mrevs)] := K;
      End;
    If Length(Mrevs) = 0 Then Continue;
    Chunk(Files[J]);
    Group(FL, Mrevs);
  End;
  SBAdd(Out_, BE32(0));
  Result := SBText(Out_);
End;

Function QueryArg(Q, Name : AnsiString) : AnsiString;
Var L : TStrArr; K : LongInt;
Begin
  Result := '';
  L := SplitStr(Q, '&');
  For K := 0 To High(L) Do
    If StartsWith(L[K], Name + '=') Then Result := UrlDecode(ReplaceChar(Copy(L[K], Length(Name) + 2, Length(L[K])), '+', ' '));
End;

{$IFDEF OS2PC}
Function TcpBind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function TcpListen(S, N : LongInt) : LongInt; External 'TCPIP32' Name 'listen';
Function TcpAccept(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'accept';
{$ENDIF}

Var
  SrvSock, CliSock : LongInt;

Function SrvOpen(Port : LongInt) : Boolean;
Var A : Array[0..15] Of Byte;
{$IFNDEF OS2PC}
    Addr : TInetSockAddr; One : LongInt;
{$ENDIF}
Begin
  Result := False;
{$IFDEF OS2PC}
  TcpSockInit;
  SrvSock := TcpSocket(2, 1, 0);
  If SrvSock < 0 Then Exit;
  FillChar(A, SizeOf(A), 0);
  A[0] := 16; A[1] := 2;
  A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  If TcpBind(SrvSock, LongInt(@A), 16) < 0 Then Exit;
  If TcpListen(SrvSock, 4) < 0 Then Exit;
{$ELSE}
  SrvSock := fpSocket(AF_INET, SOCK_STREAM, 0);
  If SrvSock < 0 Then Exit;
  One := 1;
  fpSetSockOpt(SrvSock, SOL_SOCKET, SO_REUSEADDR, @One, SizeOf(One));
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(Port);
  Addr.sin_addr.s_addr := 0;
  If fpBind(SrvSock, @Addr, SizeOf(Addr)) < 0 Then Exit;
  If fpListen(SrvSock, 4) < 0 Then Exit;
  If A[0] = 0 Then ;
{$ENDIF}
  Result := True;
End;

{$IFDEF OS2PC}
Function TcpSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SrvKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function SrvKbdCharIn(P, Wait, H : LongInt) : LongInt; External 'KBDCALLS' Name 'KbdCharIn';
{$ENDIF}

{ attend une connexion ; Ctrl+C ou Ctrl+Break (note par le noyau pour la
  session, KrnKbdCtl 11) arrete le serveur }
Function SrvAccept : Boolean;
Var A : Array[0..15] Of Byte; L, K : LongInt; M : Array[0..31] Of LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt; Ki : Array[0..15] Of Byte;
{$ENDIF}
Begin
  Result := False;
{$IFDEF OS2PC}
  Repeat
    { plein ecran : Ctrl+C note par le noyau ; fenetre OS/2 : la touche
      arrive dans le tampon du clavier de la session (caractere 3) }
    FillChar(Ki, SizeOf(Ki), 0);
    SrvKbdCharIn(LongInt(@Ki), 1, 0);
    If (SrvKbdCtl(11, 0) <> 0) Or (((Ki[2] And $40) <> 0) And (Ki[0] = 3)) Then
    Begin
      SrvKbdCtl(3, 0);
      ErrLn('interrupted!');
      Exit;
    End;
    If (SrvSock < 0) Or (SrvSock >= 1024) Then Break;
    For K := 0 To 31 Do M[K] := 0;
    M[SrvSock Shr 5] := 1 Shl (SrvSock And 31);
    Tv[0] := 0;
    Tv[1] := 250000;
    K := TcpSelect(SrvSock + 1, LongInt(@M), 0, 0, LongInt(@Tv));
  Until K > 0;
  L := 16;
  CliSock := TcpAccept(SrvSock, LongInt(@A), LongInt(@L));
{$ELSE}
  L := 16;
  If M[0] = 0 Then ;
  K := 0;
  CliSock := fpAccept(SrvSock, @A, @L);
{$ENDIF}
  Result := CliSock >= 0;
End;

Procedure CliSend(D : AnsiString);
Var P, N : LongInt;
Begin
  P := 1;
  While P <= Length(D) Do
  Begin
{$IFDEF OS2PC}
    N := TcpSend(CliSock, LongInt(@D[P]), Length(D) - P + 1, 0);
{$ELSE}
    N := fpSend(CliSock, @D[P], Length(D) - P + 1, 0);
{$ENDIF}
    If N <= 0 Then Exit;
    P := P + N;
  End;
End;

Function CliRecvHead : AnsiString;
Var Buf : Array[0..2047] Of Char; N, K : LongInt;
Begin
  Result := '';
  Repeat
{$IFDEF OS2PC}
    N := TcpRecv(CliSock, LongInt(@Buf[0]), 2048, 0);
{$ELSE}
    N := fpRecv(CliSock, @Buf[0], 2048, 0);
{$ENDIF}
    If N <= 0 Then Break;
    For K := 0 To N - 1 Do Result := Result + Buf[K];
  Until (Pos(#13#10#13#10, Result) > 0) Or (Length(Result) > 65536);
End;

Procedure CliClose;
Begin
{$IFDEF OS2PC}
  TcpClose(CliSock);
{$ELSE}
  fpShutdown(CliSock, 2);
  CloseSocket(CliSock);
{$ENDIF}
End;

Procedure Reply(Code : LongInt; CType, Body : AnsiString);
Var Msg : AnsiString;
Begin
  Case Code Of
    200 : Msg := 'Script output follows';
    404 : Msg := 'Not Found';
  Else
    Msg := 'Error';
  End;
  CliSend('HTTP/1.1 ' + IStr(Code) + ' ' + Msg + #13#10'Server: Zero Hg/' + ZERO_VERSION + #13#10 +
    'Content-Type: ' + CType + #13#10'Content-Length: ' + IStr(Length(Body)) + #13#10 +
    'Connection: close'#13#10#13#10 + Body);
End;

{ arguments d'une commande du protocole (requete ou batch) }
Var
  WaName, WaVal : TStrArr;

Function WArg(N : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(WaName) Do
    If WaName[K] = N Then Result := WaVal[K];
End;

Function BatchUnescape(S : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(ReplaceAll(ReplaceAll(ReplaceAll(S, ':e', '='), ':s', ';'), ':o', ','), ':c', ':');
End;

Function BatchEscape(S : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(ReplaceAll(ReplaceAll(ReplaceAll(S, ':', ':c'), ',', ':o'), ';', ':s'), '=', ':e');
End;

{ execute une commande du protocole ; rend le corps de la reponse }
Function WireRun(Cmd : AnsiString) : AnsiString;
Var Hd : TIntArr; L, Nodes, Names, Heads, Common : TStrArr; K, J, R : LongInt; B : TSBuf;
Begin
  Result := '';
  If Cmd = 'capabilities' Then
    Result := 'lookup branchmap known getbundle changegroupsubset batch'
  Else If Cmd = 'heads' Then
  Begin
    Hd := RlHeads(CL);
    SetLength(L, 0);
    For K := 0 To High(Hd) Do AddStr(L, HexNode(RL[CL].Node[Hd[K]]));
    If Length(L) = 0 Then AddStr(L, HexNode(NullId));
    Result := JoinStr(L, ' ') + #10;
  End
  Else If Cmd = 'known' Then
  Begin
    Nodes := SplitWords(WArg('nodes'));
    For K := 0 To High(Nodes) Do
      If RlFind(CL, NodeOfHex(Nodes[K])) >= 0 Then Result := Result + '1' Else Result := Result + '0';
  End
  Else If Cmd = 'lookup' Then
  Begin
    If LookupRev(WArg('key'), R) And (R >= 0) Then Result := '1 ' + HexNode(RL[CL].Node[R]) + #10
    Else Result := '0 unknown revision ''' + WArg('key') + '''' + #10;
  End
  Else If Cmd = 'branchmap' Then
  Begin
    Names := BranchNames;
    SBInit(B);
    For K := 0 To High(Names) Do
    Begin
      Hd := BranchHeads(Names[K], True);
      SBAdd(B, UrlEncode(Names[K]));
      For J := High(Hd) DownTo 0 Do SBAdd(B, ' ' + HexNode(RL[CL].Node[Hd[J]]));
      SBAdd(B, #10);
    End;
    Result := SBText(B);
  End
  Else If Cmd = 'getbundle' Then
  Begin
    Heads := SplitWords(WArg('heads'));
    Common := SplitWords(WArg('common'));
    Result := ZlibStored(MakeCg(Heads, Common));
  End
  Else If Cmd = 'batch' Then
  Begin
    L := SplitStr(WArg('cmds'), ';');
    SetLength(Nodes, 0);
    For K := 0 To High(L) Do
    Begin
      Names := SplitStr(TrimS(L[K]), ' ');
      SetLength(WaName, 0);
      SetLength(WaVal, 0);
      If Length(Names) > 1 Then
      Begin
        Heads := SplitStr(Copy(TrimS(L[K]), Length(Names[0]) + 2, Length(L[K])), ',');
        For J := 0 To High(Heads) Do
          If Pos('=', Heads[J]) > 0 Then
          Begin
            AddStr(WaName, BatchUnescape(Copy(Heads[J], 1, Pos('=', Heads[J]) - 1)));
            AddStr(WaVal, BatchUnescape(Copy(Heads[J], Pos('=', Heads[J]) + 1, Length(Heads[J]))));
          End;
      End;
      AddStr(Nodes, BatchEscape(WireRun(Names[0])));
    End;
    Result := JoinStr(Nodes, ';');
  End;
End;

Procedure CmdServe;
Var Port : LongInt; Req, Line, Meth, Path, Q, Cmd, Ag : AnsiString; L, Parts : TStrArr; K, P : LongInt; B : TSBuf;
Begin
  ParseOpts(CmdArgv, 'A|accesslog= d|daemon |daemon-postexec= E|errorlog= p|port= a|address= ' +
    '|prefix= n|name= |web-conf= |webdir-conf= |pid-file= |stdio |cmdserver= t|templates= |style= 6|ipv6 ' +
    '|certificate= |print-url');
  NeedRepo;
  Port := LongInt(StrToIntDef(OptVal('port'), 8000));
  If HasOpt('stdio') Then Abort_('--stdio is not supported by Zero Hg');
  If Not SrvOpen(Port) Then Abort_('cannot start server at '':' + IStr(Port) + ''': address in use');
  WrLn('listening at http://localhost:' + IStr(Port) + '/ (bound to *:' + IStr(Port) + ')');
  FlushOut;
  Repeat
    If Not SrvAccept Then Break;
    Req := CliRecvHead;
    Line := Copy(Req, 1, Pos(#13#10, Req) - 1);
    L := SplitWords(Line);
    If Length(L) < 2 Then
    Begin
      CliClose;
      Continue;
    End;
    Meth := L[0];
    Path := L[1];
    Q := '';
    P := Pos('?', Path);
    If P > 0 Then
    Begin
      Q := Copy(Path, P + 1, Length(Path));
      Path := Copy(Path, 1, P - 1);
    End;
    { arguments passes dans les en-tetes X-HgArg-n }
    Ag := '';
    For K := 1 To 99 Do
    Begin
      P := Pos(#10'X-HgArg-' + IStr(K) + ':', Req);
      If P = 0 Then P := Pos(#10'x-hgarg-' + IStr(K) + ':', Req);
      If P = 0 Then Break;
      Line := Copy(Req, P + Length('X-HgArg-' + IStr(K)) + 2, Length(Req));
      Line := TrimS(Copy(Line, 1, Pos(#13#10, Line) - 1));
      Ag := Ag + Line;
    End;
    If Ag <> '' Then Q := Q + '&' + Ag;
    { arguments de la requete }
    SetLength(WaName, 0);
    SetLength(WaVal, 0);
    Parts := SplitStr(Q, '&');
    For K := 0 To High(Parts) Do
      If Pos('=', Parts[K]) > 0 Then
      Begin
        AddStr(WaName, UrlDecode(ReplaceChar(Copy(Parts[K], 1, Pos('=', Parts[K]) - 1), '+', ' ')));
        AddStr(WaVal, UrlDecode(ReplaceChar(Copy(Parts[K], Pos('=', Parts[K]) + 1, Length(Parts[K])), '+', ' ')));
      End;
    Cmd := WArg('cmd');
    { relire le depot : il a pu changer depuis la requete precedente }
    SetLength(RL, 0);
    SetLength(FlName, 0);
    SetLength(FlHandle, 0);
    OpenStore;
    BrCacheN := -1;
    TagsLoaded := False;
    If OptVerbose Then WrLn(Meth + ' ' + L[1]);
    FlushOut;
    If Cmd = '' Then
    Begin
      SBInit(B);
      SBAdd(B, '<!DOCTYPE html><html><head><title>' + BaseName(RepoRoot) + '</title></head><body>');
      SBAdd(B, '<h1>' + BaseName(RepoRoot) + ' (Zero Hg)</h1><pre>');
      For K := Tip DownTo 0 Do
        SBAdd(B, IStr(K) + ':' + ShortHex(RL[CL].Node[K]) + '  ' + FirstLine(GetChange(K).Desc) + #10);
      SBAdd(B, '</pre></body></html>'#10);
      Reply(200, 'text/html; charset=ascii', SBText(B));
    End
    Else Reply(200, 'application/mercurial-0.1', WireRun(Cmd));
    CliClose;
  Until False;
  ExitCode_ := 255;
End;

{ ==================================================================== }
{ Partie 14 - Aide (en francais)                                        }
{ ==================================================================== }

Procedure H(S : AnsiString);
Begin
  WrLn(S);
End;

Procedure HelpMain;
Begin
  H('Zero Hg ' + ZERO_VERSION + ' - Mercurial pour OS2-Zero (compatible Mercurial ' + HG_VERSION + ')');
  H('');
  H('Usage : hg [options] commande [arguments]');
  H('');
  H('Commandes de base :');
  H('');
  H(' init        cr'#130'e un d'#130'p'#147't vide');
  H(' clone       copie un d'#130'p'#147't (chemin local ou http://)');
  H(' add         ajoute des fichiers au prochain changeset');
  H(' addremove   ajoute les nouveaux fichiers, retire les fichiers disparus');
  H(' annotate    montre le changeset de chaque ligne (alias : blame)');
  H(' branch      montre ou fixe le nom de la branche de travail');
  H(' branches    liste les branches');
  H(' cat         affiche un fichier tel qu''il '#130'tait '#133' une r'#130'vision');
  H(' commit      enregistre les modifications (alias : ci)');
  H(' diff        diff'#130'rences (copie de travail ou r'#130'visions)');
  H(' files       liste les fichiers suivis');
  H(' forget      cesse de suivre des fichiers (sans les effacer)');
  H(' heads       montre les t'#136'tes des branches');
  H(' identify    identifie la copie de travail (alias : id)');
  H(' incoming    changesets qu''apporterait un pull (alias : in)');
  H(' log         historique (alias : history)');
  H(' manifest    liste des fichiers d''une r'#130'vision');
  H(' merge       fusionne une autre t'#136'te dans la copie de travail');
  H(' outgoing    changesets qu''enverrait un push (alias : out)');
  H(' parents     parents de la copie de travail');
  H(' paths       d'#130'p'#147'ts distants connus ([paths] de .hg\hgrc)');
  H(' pull        r'#130'cup'#138're des changesets (local ou http://)');
  H(' push        envoie des changesets (d'#130'p'#147't local)');
  H(' remove      retire des fichiers (alias : rm)');
  H(' resolve     marque les conflits r'#130'solus');
  H(' revert      remet des fichiers dans l'''#130'tat d''une r'#130'vision');
  H(' root        racine du d'#130'p'#147't');
  H(' serve       serveur HTTP (protocole de Mercurial, lecture)');
  H(' status      '#130'tat des fichiers (alias : st)');
  H(' summary     r'#130'sum'#130' de la copie de travail (alias : sum)');
  H(' tag         ajoute une '#130'tiquette');
  H(' tags        liste les '#130'tiquettes');
  H(' update      met la copie de travail '#133' jour (alias : up, checkout, co)');
  H(' version     version');
  H('');
  H('Options globales : -R d'#130'p'#147't, --cwd r'#130'p, -q, -v, --debug, -y,');
  H('                   --config section.cl'#130'=valeur');
  H('');
  H('"hg help commande" ou "hg commande /?" : aide d''une commande.');
  H('Auteur des changesets : HGUSER, sinon [ui] username de .hg\hgrc ou de');
  H('C:\MERCURIAL.INI (OS2-Zero), ~/.hgrc, sinon EMAIL.');
End;

Procedure CmdHelpOf(C : AnsiString);
Begin
  If C = 'init' Then
  Begin
    H('hg init [REP]');
    H('');
    H('Cr'#130'e un d'#130'p'#147't vide dans REP (le r'#130'pertoire courant par d'#130'faut) :');
    H('.hg\requires (dotencode fncache generaldelta revlogv1 store), .hg\store.');
  End
  Else If C = 'clone' Then
  Begin
    H('hg clone [-U] [-r REV] [-u REV] SOURCE [DEST]');
    H('');
    H('Copie le d'#130'p'#147't SOURCE (chemin local, file:// ou http://) dans DEST et met la');
    H('copie de travail sur la t'#136'te de la branche default. [paths] default = SOURCE.');
    H(' -U, --noupdate      pas de copie de travail');
    H(' -r, --rev REV       seulement les anc'#136'tres de REV');
    H(' -u, --updaterev REV r'#130'vision de la copie de travail');
  End
  Else If (C = 'add') Or (C = 'addremove') Or (C = 'forget') Or (C = 'remove') Then
  Begin
    H('hg add [FICHIER]...         ajoute (sans argument : tous les fichiers inconnus)');
    H('hg addremove [FICHIER]...   ajoute les inconnus, retire les disparus');
    H('hg forget FICHIER...        cesse de suivre (le fichier reste)');
    H('hg remove [-f] [-A] FICHIER...  retire et efface (-f : m'#136'me modifi'#130' ;');
    H('                                -A : seulement les fichiers d'#130'j'#133' effac'#130's)');
    H(' -n, --dry-run   montre sans rien faire');
  End
  Else If (C = 'status') Then
  Begin
    H('hg status [-A] [-m -a -r -d -c -u -i] [-n] [--rev REV [--rev REV]] [FICHIER]...');
    H('');
    H('Lettres : M modifi'#130', A ajout'#130', R retir'#130', C propre, ! disparu,');
    H('? inconnu, I ignor'#130' (.hgignore : syntax: regexp ou glob).');
  End
  Else If (C = 'commit') Then
  Begin
    H('hg commit [-A] [-m TEXTE] [-l FICHIER] [-u AUTEUR] [-d DATE] [FICHIER]...');
    H('          [--close-branch] (ferme la branche)');
    H('');
    H('Enregistre les modifications. Sans -m ni -l, l'''#130'diteur (HGEDITOR, [ui] editor,');
    H('EDITOR ; C:\TEDIT.EXE sur OS2-Zero) est lanc'#130'. -A : addremove avant.');
    H('Code de retour 1 : rien '#133' valider ("nothing changed").');
  End
  Else If (C = 'log') Then
  Begin
    H('hg log [-r REV] [-l N] [-v] [-p] [-G] [-b BRANCHE] [-u AUTEUR] [-k MOT]');
    H('       [-f] [-M] [FICHIER]...');
    H('');
    H('Historique, du plus r'#130'cent au plus ancien. REV : num'#130'ro, '#130'tiquette, branche,');
    H('pr'#130'fixe hexad'#130'cimal, tip, ., null, ou intervalle A:B. -p : avec le diff.');
  End
  Else If (C = 'diff') Then
  Begin
    H('hg diff [-r REV1 [-r REV2]] [-c REV] [-g] [-w] [-b] [FICHIER]...');
    H('');
    H('Diff'#130'rences unifi'#130'es ; -g (--git) : format de git.');
  End
  Else If (C = 'update') Then
  Begin
    H('hg update [-C] [-c] [REV]');
    H('');
    H('Met la copie de travail '#133' la r'#130'vision REV (par d'#130'faut : la t'#136'te de la');
    H('branche). Les modifications locales sont fusionn'#130'es ; -C les abandonne.');
  End
  Else If (C = 'cat') Or (C = 'manifest') Or (C = 'files') Then
  Begin
    H('hg cat [-r REV] [-o MODELE] FICHIER...   contenu '#133' une r'#130'vision (%s %p %r %h)');
    H('hg manifest [-r REV] [-v] [--debug]      fichiers d''une r'#130'vision');
    H('hg files [-r REV] [FICHIER]...           fichiers suivis');
  End
  Else If (C = 'branch') Or (C = 'branches') Or (C = 'heads') Then
  Begin
    H('hg branch [-f] [-C] [NOM]   branche de la copie de travail (prochain commit)');
    H('hg branches [-a] [-c]       branches et leur t'#136'te la plus r'#130'cente');
    H('hg heads [-t] [-c] [REV]    t'#136'tes des branches');
  End
  Else If (C = 'tag') Or (C = 'tags') Then
  Begin
    H('hg tag [-f] [-l] [-r REV] [--remove] [-m TEXTE] NOM...');
    H('');
    H('Ajoute la ligne "nodeid NOM" '#133' .hgtags et valide ("Added tag NOM for');
    H('changeset ..."). -l : '#130'tiquette locale (.hg\localtags). hg tags : liste.');
  End
  Else If (C = 'pull') Or (C = 'push') Or (C = 'incoming') Or (C = 'outgoing') Then
  Begin
    H('hg pull [-u] [-r REV] [SOURCE]    re'#135'oit (local ou http://)');
    H('hg push [-f] [-r REV] [--new-branch] [DEST]   envoie (d'#130'p'#147't local)');
    H('hg incoming / outgoing [-p] [DEPOT]           ce qui serait re'#135'u / envoy'#130);
    H('');
    H('Par d'#130'faut : [paths] default de .hg\hgrc. Code 1 si rien '#133' envoyer.');
  End
  Else If (C = 'serve') Then
  Begin
    H('hg serve [-p PORT]');
    H('');
    H('Serveur HTTP (port 8000) : protocole de Mercurial (capabilities, heads, known,');
    H('lookup, branchmap, getbundle) pour hg clone/pull http://h'#147'te:port/, et une');
    H('page HTML de l''historique. Lecture seule (pas de push).');
  End
  Else If (C = 'merge') Or (C = 'resolve') Then
  Begin
    H('hg merge [-r REV]       fusionne l''autre t'#136'te de la branche');
    H('hg resolve -l | -m [--all] [FICHIER]...   conflits non r'#130'solus / les marquer');
  End
  Else If (C = 'revert') Then
  Begin
    H('hg revert [-a] [-r REV] [-C] [FICHIER]...');
    H('');
    H('Remet les fichiers dans l'''#130'tat de REV (copie de travail : parent).');
    H('Une copie FICHIER.orig est gard'#130'e (sauf -C).');
  End
  Else If (C = 'annotate') Then
  Begin
    H('hg annotate [-r REV] [-u] [-n] [-c] [-d] [-l] FICHIER...');
  End
  Else If (C = 'summary') Or (C = 'identify') Or (C = 'parents') Or (C = 'root') Or (C = 'paths') Then
  Begin
    H('hg summary              parent, branche, '#130'tat, mise '#133' jour possible');
    H('hg identify [-n -i -b -t] [-r REV]   identifiant ("+" : modifi'#130')');
    H('hg parents [-r REV]     parents');
    H('hg root                 racine du d'#130'p'#147't');
    H('hg paths [NOM]          d'#130'p'#147'ts distants');
  End
  Else HelpMain;
End;

{ ==================================================================== }
{ Partie 15 - Programme principal                                       }
{ ==================================================================== }

Function CanonCmd(C : AnsiString) : AnsiString;
Var Names : TStrArr; K, Found : LongInt; All : AnsiString;
Begin
  Result := C;
  If (C = 'st') Or (C = 'stat') Then Result := 'status'
  Else If C = 'ci' Then Result := 'commit'
  Else If (C = 'up') Or (C = 'checkout') Or (C = 'co') Then Result := 'update'
  Else If (C = 'rm') Then Result := 'remove'
  Else If (C = 'id') Then Result := 'identify'
  Else If (C = 'sum') Then Result := 'summary'
  Else If (C = 'blame') Then Result := 'annotate'
  Else If (C = 'history') Then Result := 'log'
  Else If (C = 'in') Then Result := 'incoming'
  Else If (C = 'out') Then Result := 'outgoing'
  Else If (C = 'showconfig') Or (C = 'debugconfig') Then Result := 'config';
  If Result <> C Then Exit;
  { prefixe non ambigu }
  All := 'add addremove annotate branch branches cat clone commit config diff files forget heads help ' +
    'identify incoming init log manifest merge outgoing parents paths pull push remove resolve revert root ' +
    'serve status summary tag tags update version';
  Names := SplitWords(All);
  If IndexStr(Names, C) >= 0 Then Exit;
  Found := -1;
  For K := 0 To High(Names) Do
    If StartsWith(Names[K], C) Then
    Begin
      If Found >= 0 Then
      Begin
        ErrLn('hg: command ''' + C + ''' is ambiguous:');
        Quit(255);
      End;
      Found := K;
    End;
  If Found >= 0 Then Result := Names[Found];
End;

Procedure CmdConfig;
Var K : LongInt; N : AnsiString;
Begin
  ParseOpts(CmdArgv, 'u|untrusted e|edit l|local g|global T|template=');
  If FindRoot(NormPath(GetCwd)) <> '' Then CfgLoad(PathJoin(PathJoin(FindRoot(NormPath(GetCwd)), '.hg'), 'hgrc'));
  For K := 0 To High(CfgSec) Do
  Begin
    N := CfgSec[K] + '.' + CfgKey[K];
    If (Length(Args) = 0) Or (Args[0] = N) Or (Args[0] = CfgSec[K]) Then
    Begin
      If (Length(Args) > 0) And (Args[0] = N) Then WrLn(CfgVal[K]) Else WrLn(N + '=' + CfgVal[K]);
    End;
  End;
End;

Procedure CmdVersion;
Begin
  ParseOpts(CmdArgv, '');
  If OptQuiet Then
  Begin
    WrLn(HG_VERSION);
    Exit;
  End;
  WrLn('Mercurial Distributed SCM (version ' + HG_VERSION + ')');
  WrLn('(Zero Hg ' + ZERO_VERSION + ' pour OS2-Zero, see https://mercurial-scm.org for more information)');
  WrLn('');
  WrLn('Copyright (C) 2005-2026 Olivia Mackall and others (Mercurial)');
  WrLn('Zero Hg : r'#130'impl'#130'mentation en Pascal pour OS2-Zero (formats revlog et dirstate');
  WrLn('de Mercurial). This is free software; see the source for copying conditions.');
End;

Var
  MainArgs : TStrArr;

Procedure HgMain;
Var A : TStrArr; K : LongInt; Cmd, V : AnsiString; Ka : LongInt; Cfg : TStrArr; P, Q : LongInt; Rest : TStrArr;
Begin
  A := ProgramArgs;
  MainArgs := A;
  CfgLoadUser;
  OptQuiet := False;
  OptVerbose := False;
  OptDebug := False;
  ExitCode_ := 0;
  RepoOpt := '';
  CwdOpt := '';
  NullId := Zeros(20);
  DfFullRange := True;
  BrCacheN := -1;
  { options globales avant la commande }
  K := 0;
  Cmd := '';
  SetLength(Cfg, 0);
  While K <= High(A) Do
  Begin
    V := A[K];
    If (V = '-R') Or (V = '--repository') Or (V = '--repo') Then
    Begin
      If K < High(A) Then RepoOpt := A[K + 1];
      Inc(K, 2);
      Continue;
    End;
    If StartsWith(V, '-R') And (Length(V) > 2) Then
    Begin
      RepoOpt := Copy(V, 3, Length(V));
      Inc(K);
      Continue;
    End;
    If V = '--cwd' Then
    Begin
      If K < High(A) Then CwdOpt := A[K + 1];
      Inc(K, 2);
      Continue;
    End;
    If V = '--config' Then
    Begin
      If K < High(A) Then AddStr(Cfg, A[K + 1]);
      Inc(K, 2);
      Continue;
    End;
    If (V = '-q') Or (V = '--quiet') Then OptQuiet := True
    Else If (V = '-v') Or (V = '--verbose') Then OptVerbose := True
    Else If V = '--debug' Then
    Begin
      OptDebug := True;
      OptVerbose := True;
    End
    Else If (V = '-y') Or (V = '--noninteractive') Then OptNonInteractive := True
    Else If (V = '--traceback') Or (V = '--time') Or (V = '--profile') Then
    Else If (V = '--version') Then
    Begin
      Cmd := 'version';
      Inc(K);
      Break;
    End
    Else If (V = '-h') Or (V = '--help') Or (V = '/?') Or (V = '-?') Then
    Begin
      Cmd := 'help';
      Inc(K);
      Break;
    End
    Else
    Begin
      Cmd := V;
      Inc(K);
      Break;
    End;
    Inc(K);
  End;
  { options --config (section.cle=valeur) }
  For Ka := 0 To High(Cfg) Do
  Begin
    P := Pos('=', Cfg[Ka]);
    Q := Pos('.', Cfg[Ka]);
    If (P > 0) And (Q > 0) And (Q < P) Then
      CfgSet(Copy(Cfg[Ka], 1, Q - 1), Copy(Cfg[Ka], Q + 1, P - Q - 1), Copy(Cfg[Ka], P + 1, Length(Cfg[Ka])));
  End;
  If CwdOpt <> '' Then
    If Not SetCwd(CwdOpt) Then Abort_('cannot change directory to ' + CwdOpt);
  If Cmd = '' Then
  Begin
    HelpMain;
    Exit;
  End;
  { arguments de la commande (sans les options globales deja lues) }
  SetLength(Rest, 0);
  While K <= High(A) Do
  Begin
    AddStr(Rest, A[K]);
    Inc(K);
  End;
  CmdArgv := Rest;
  Cmd := CanonCmd(Cmd);
  CmdName := Cmd;
  If Cmd = 'help' Then
  Begin
    ParseOpts(CmdArgv, 'e|extension c|command k|keyword s|system=');
    If Length(Args) > 0 Then CmdHelpOf(CanonCmd(Args[0])) Else HelpMain;
    Exit;
  End;
  { aide d'une commande : hg commande --help, -h, /? }
  For K := 0 To High(Rest) Do
    If (Rest[K] = '--help') Or (Rest[K] = '-h') Or (Rest[K] = '/?') Or (Rest[K] = '-?') Then
    Begin
      CmdHelpOf(Cmd);
      Exit;
    End;
  If Cmd = 'init' Then CmdInit
  Else If Cmd = 'add' Then CmdAdd
  Else If Cmd = 'addremove' Then CmdAddremove
  Else If Cmd = 'forget' Then CmdForget
  Else If Cmd = 'remove' Then CmdRemove
  Else If Cmd = 'status' Then CmdStatus
  Else If Cmd = 'commit' Then CmdCommit
  Else If Cmd = 'log' Then CmdLog
  Else If Cmd = 'diff' Then CmdDiff
  Else If Cmd = 'update' Then CmdUpdate
  Else If Cmd = 'merge' Then CmdMerge
  Else If Cmd = 'resolve' Then CmdResolve
  Else If Cmd = 'cat' Then CmdCat
  Else If Cmd = 'manifest' Then CmdManifest
  Else If Cmd = 'files' Then CmdFiles
  Else If Cmd = 'branch' Then CmdBranch
  Else If Cmd = 'branches' Then CmdBranches
  Else If Cmd = 'tag' Then CmdTag
  Else If Cmd = 'tags' Then CmdTags
  Else If Cmd = 'heads' Then CmdHeads
  Else If Cmd = 'parents' Then CmdParents
  Else If Cmd = 'identify' Then CmdIdentify
  Else If Cmd = 'root' Then CmdRoot
  Else If Cmd = 'paths' Then CmdPaths
  Else If Cmd = 'revert' Then CmdRevert
  Else If Cmd = 'summary' Then CmdSummary
  Else If Cmd = 'annotate' Then CmdAnnotate
  Else If Cmd = 'clone' Then CmdClone
  Else If Cmd = 'pull' Then CmdPull
  Else If Cmd = 'push' Then CmdPush
  Else If Cmd = 'incoming' Then CmdIncoming(False)
  Else If Cmd = 'outgoing' Then CmdIncoming(True)
  Else If Cmd = 'serve' Then CmdServe
  Else If Cmd = 'config' Then CmdConfig
  Else If Cmd = 'version' Then CmdVersion
  Else
  Begin
    ErrLn('hg: unknown command ''' + Cmd + '''');
    ErrLn('(use ''hg help'' for a list of commands)');
    Quit(255);
  End;
End;

Begin
  InitPlatform;
  SBInit(OutBuf);
  NetIn := '';
  NetPos := 1;
  HgMain;
  FlushOut;
  Quit(ExitCode_);
End.
