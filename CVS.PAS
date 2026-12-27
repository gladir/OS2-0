{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: CVS - Zero CVS, la commande cvs d'OS2-Zero : clone de
  Concurrent Versions System 1.12 (init, import, checkout, update, commit,
  add, remove, status, log, diff, annotate, tag, rtag, export, history...).
}

{ CVS.EXE est un programme console (CMD.EXE, Bash, Fenetre OS/2, plein
  ecran, session SSH) qui reprend la commande cvs : memes sous-commandes,
  memes options principales, memes sorties (en anglais, comme cvs, pour les
  scripts : lettres U, P, M, C, A, R, ?, en-tetes de cvs diff, cvs log et
  cvs status) et memes codes de retour (0, 1). L'aide (cvs --help, cvs -H
  commande, et cvs /? ou cvs commande /? comme les autres commandes
  d'OS2-Zero) est propre a Zero CVS et entierement en francais.

  Demande 301 : "creer les deux commandes cvs (CVS.PAS) et hg (HG.PAS)
  etant des clones des commandes cvs et Mercurial", en lien avec
  l'application Migration de VCS (demande 300).

  Organisation du source (un seul fichier, sans unite ni inclusion)
  -----------------------------------------------------------------
    Partie 1  plate-forme : appels du noyau d'OS2-Zero (noms Win32 exportes
              par DOSCALLS.DLL) ou de Linux (Free Pascal, pour les essais
              contre le vrai cvs) ; reprise de SVN.PAS (Zero SVN) ;
    Partie 2  outils : chaines, chemins, hexadecimal, UTF-8, page 850 ;
    Partie 3  empreintes (MD5, SHA-1) ; Partie 4 inflate (zlib) ;
    Partie 5  reseau : TCP (TCPIP32.DLL / sockets de Linux) ;
    Partie 6  differences (Myers), diff unifie, fusion a trois voies
              (reprises de SVN.PAS) ;
    Partie 7  dates (RCS, CVS/Entries, cvs log, cvs diff), messages ;
    Partie 8  fichiers RCS (,v) : lecture, ecriture, deltas inverses du
              tronc et deltas directs des branches (scripts d'ed "dL N" et
              "aL N"), numeros de revision, branches (numeros magiques
              1.2.0.2), etiquettes, mots-cles ($Id$, $Revision$...) ;
    Partie 9  depot (CVSROOT, modules, history, val-tags) et copie de
              travail (CVS/Root, CVS/Repository, CVS/Entries, CVS/Tag),
              fichiers ignores (.cvsignore) ;
    Partie 10 etat d'un fichier (Up-to-date, Locally Modified, Needs
              Patch, Needs Merge...) ;
    Partie 11 commandes sur la copie de travail ;
    Partie 12 options et sous-commandes ;
    Partie 13 client du protocole de CVS (:pserver:, port 2401 ; login et
              logout avec le mot de passe brouille "A" de .cvspass, comme
              cvs ; le mot de passe n'est jamais ecrit en clair) ;
    Partie 14 aide ; Partie 15 programme principal.

  Format du depot
  ---------------
  Le depot est celui de cvs : un repertoire (C:\CVSROOT par exemple) qui
  contient CVSROOT (modules, config, loginfo... et leurs fichiers ,v,
  history, val-tags, Emptydir) et un fichier RCS ",v" par fichier
  suivi ; un fichier retire du tronc va dans le repertoire Attic. Le
  fichier ,v est ecrit comme cvs 1.12 l'ecrit (head, branch, access,
  symbols, locks; strict;, comment, expand, puis les revisions avec date,
  author, state, branches, next, commitid, puis desc, log et text) : le
  cvs d'origine lit un depot de Zero CVS et inversement (essai sous
  Linux : rlog, cvs co, cvs log de part et d'autre).
  cvs import cree 1.1 et 1.1.1.1 (branche du fournisseur 1.1.1, en-tete
  "branch") ; le premier commit sur le tronc donne 1.2 et retire la
  branche par defaut, comme cvs.

  Copie de travail : CVS/Root (racine), CVS/Repository (chemin dans le
  depot), CVS/Entries ("/nom/rev/date/options/etiquette", "D/rep////"),
  CVS/Tag (etiquette collante). L'etat d'un fichier est decide en
  comparant son contenu a la revision de base (depot local) : la date de
  modification sert seulement en client pserver.

  Acces : chemin local (C:\CVSROOT), :local:chemin, ou
  :pserver:utilisateur[:mot]@hote[:port]/chemin. Le mot de passe de
  pserver est garde brouille dans .cvspass (HOME, sinon C:\).

  Limites
  -------
  Pas de :ext: ni de :gserver:, pas de cvs admin, edit, watch, rdiff, ls,
  pas de fusion -j, pas de mot-cle $Log$ (laisse tel quel), pas de
  compression -z (acceptee sans effet), pas de mode serveur ; les
  programmes de CVSROOT (loginfo, commitinfo...) ne sont pas lances. Les
  fins de ligne des fichiers suivis sont gardees telles quelles (pas de
  conversion CR LF comme CVSNT) ; les fichiers CVS/ sont ecrits en CR LF
  sous OS2-Zero (comme le CVS d'OS/2), en LF sous Linux, et relus dans
  les deux formes.

  Se compile avec OS2PC (os2pc -Q CVS.PAS CVS.EXE) et avec Free Pascal sous
  Linux (fpc -Mobjfpc CVS.PAS), ou il se compare directement au vrai cvs.
}

Program Cvs;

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
{ Partie 7 - Dates, messages et sorties de cvs                          }
{ ==================================================================== }

Const
  CVS_VERSION = '1.12.13';
  ZERO_VERSION = '1.0';
  MonNames = 'JanFebMarAprMayJunJulAugSepOctNovDec';
  DayNames = 'ThuFriSatSunMonTueWed';

Var
  CmdName : AnsiString;        { sous-commande en cours (messages "cvs xxx:") }
  OptQuiet, OptVeryQuiet, OptNoAct, OptNoHistory, OptTrace : Boolean;
  OptReadOnly : Boolean;
  ErrCount : LongInt;

Function Two(V : LongInt) : AnsiString;
Begin
  Result := IStr(V);
  If Length(Result) < 2 Then Result := '0' + Result;
End;

{ temps Unix (secondes) -> date civile (UTC) ; Wd : 0 = jeudi }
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

{ 2026.12.27.15.50.42 (date d'une revision RCS) }
Function RcsDateOf(T : Int64) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T, Y, Mo, D, H, Mi, S, Wd);
  Result := IStr(Y) + '.' + Two(Mo) + '.' + Two(D) + '.' + Two(H) + '.' + Two(Mi) + '.' + Two(S);
End;

{ date RCS -> temps Unix ; les annees a deux chiffres sont du XXe siecle }
Function RcsDateParse(S : AnsiString) : Int64;
Var P : TStrArr; V : Array[0..5] Of Int64; K : LongInt; X : Int64;
Begin
  Result := 0;
  P := SplitStr(S, '.');
  If Length(P) < 6 Then Exit;
  For K := 0 To 5 Do
  Begin
    If Not ParseInt(P[K], X) Then X := 0;
    V[K] := X;
  End;
  If V[0] < 100 Then V[0] := V[0] + 1900;
  Result := Int64(DaysFromCivil(V[0], V[1], V[2])) * 86400 + V[3] * 3600 + V[4] * 60 + V[5];
End;

{ 2026-12-27 15:50:42 +0000 (cvs log, cvs status) }
Function LogDate(T : Int64) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T, Y, Mo, D, H, Mi, S, Wd);
  Result := IStr(Y) + '-' + Two(Mo) + '-' + Two(D) + ' ' + Two(H) + ':' + Two(Mi) + ':' + Two(S) + ' +0000';
End;

{ Sun Dec 27 15:50:42 2026 (horodatage de CVS/Entries) }
Function EntryDate(T : Int64) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt; Ds : AnsiString;
Begin
  UnixToCivil(T, Y, Mo, D, H, Mi, S, Wd);
  Ds := IStr(D);
  If Length(Ds) < 2 Then Ds := ' ' + Ds;
  Result := DayName(Wd) + ' ' + MonName(Mo) + ' ' + Ds + ' ' + Two(H) + ':' + Two(Mi) + ':' + Two(S) + ' ' + IStr(Y);
End;

{ temps Unix d'un horodatage de CVS/Entries ; -1 si illisible }
Function EntryDateParse(S : AnsiString) : Int64;
Var W : TStrArr; M, K : LongInt; D, Y, H, Mi, Se : Int64; T : AnsiString;
Begin
  Result := -1;
  W := SplitWords(S);
  If Length(W) <> 5 Then Exit;
  M := 0;
  For K := 1 To 12 Do If MonName(K) = W[1] Then M := K;
  If M = 0 Then Exit;
  If Not ParseInt(W[2], D) Or Not ParseInt(W[4], Y) Then Exit;
  T := W[3];
  If Length(T) <> 8 Then Exit;
  If Not ParseInt(Copy(T, 1, 2), H) Or Not ParseInt(Copy(T, 4, 2), Mi) Or Not ParseInt(Copy(T, 7, 2), Se) Then Exit;
  Result := Int64(DaysFromCivil(Y, M, D)) * 86400 + H * 3600 + Mi * 60 + Se;
End;

{ 27 Dec 2026 15:50:41 -0000 (en-tetes de cvs diff) }
Function DiffDate(T : Int64) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T, Y, Mo, D, H, Mi, S, Wd);
  Result := IStr(D) + ' ' + MonName(Mo) + ' ' + IStr(Y) + ' ' + Two(H) + ':' + Two(Mi) + ':' + Two(S) + ' -0000';
End;

{ 27-Dec-26 (cvs annotate) }
Function AnnDate(T : Int64) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T, Y, Mo, D, H, Mi, S, Wd);
  Result := Two(D) + '-' + MonName(Mo) + '-' + Two(Y Mod 100);
End;

{ 2026/12/27 15:50:42 (mots-cles $Id$, $Date$) }
Function KwDate(T : Int64) : AnsiString;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixToCivil(T, Y, Mo, D, H, Mi, S, Wd);
  Result := IStr(Y) + '/' + Two(Mo) + '/' + Two(D) + ' ' + Two(H) + ':' + Two(Mi) + ':' + Two(S);
End;

{ date de cvs -D : AAAA-MM-JJ [HH:MM[:SS]], AAAA/MM/JJ, "now", "today",
  "yesterday", "N days ago" ; -1 si illisible }
Function ParseUserDate(S0 : AnsiString) : Int64;
Var S, Dt, Tm : AnsiString; W : TStrArr; Y, Mo, D, H, Mi, Se, N : Int64; P : LongInt;
Begin
  Result := -1;
  S := LowerS(TrimS(S0));
  If S = '' Then Exit;
  If S = 'now' Then
  Begin
    Result := NowUnix;
    Exit;
  End;
  If S = 'today' Then
  Begin
    Result := (NowUnix Div 86400) * 86400;
    Exit;
  End;
  If S = 'yesterday' Then
  Begin
    Result := (NowUnix Div 86400) * 86400 - 86400;
    Exit;
  End;
  W := SplitWords(S);
  If (Length(W) = 3) And (W[2] = 'ago') And ParseInt(W[0], N) Then
  Begin
    If Copy(W[1], 1, 3) = 'day' Then Result := NowUnix - N * 86400
    Else If Copy(W[1], 1, 4) = 'hour' Then Result := NowUnix - N * 3600
    Else If Copy(W[1], 1, 3) = 'min' Then Result := NowUnix - N * 60
    Else If Copy(W[1], 1, 4) = 'week' Then Result := NowUnix - N * 7 * 86400;
    Exit;
  End;
  Dt := W[0];
  Tm := '';
  If Length(W) > 1 Then Tm := W[1];
  Dt := ReplaceChar(ReplaceChar(Dt, '/', '-'), '.', '-');
  P := Pos('t', Dt);
  If (P > 0) And (Tm = '') Then
  Begin
    Tm := Copy(Dt, P + 1, Length(Dt));
    Dt := Copy(Dt, 1, P - 1);
  End;
  W := SplitStr(Dt, '-');
  If Length(W) <> 3 Then Exit;
  If Not ParseInt(W[0], Y) Or Not ParseInt(W[1], Mo) Or Not ParseInt(W[2], D) Then Exit;
  H := 23; Mi := 59; Se := 59;
  If Tm <> '' Then
  Begin
    W := SplitStr(Tm, ':');
    H := 0; Mi := 0; Se := 0;
    If Length(W) >= 1 Then ParseInt(W[0], H);
    If Length(W) >= 2 Then ParseInt(W[1], Mi);
    If Length(W) >= 3 Then ParseInt(Copy(W[2], 1, 2), Se);
  End;
  Result := Int64(DaysFromCivil(Y, Mo, D)) * 86400 + H * 3600 + Mi * 60 + Se;
End;

{ date de modification d'un fichier (temps Unix, secondes ; 0 : inconnue).
  OS2-Zero rend un FILETIME (centaines de nanosecondes depuis 1601). }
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

{ ---- messages ---- }

Procedure Msg(S : AnsiString);
Begin
  ErrLn('cvs ' + CmdName + ': ' + S);
End;

Procedure Note(S : AnsiString);
Begin
  If Not OptQuiet Then Msg(S);
End;

Procedure Die(S : AnsiString);
Begin
  FlushOut;
  If CmdName = '' Then ErrLn('cvs: ' + S)
  Else ErrLn('cvs [' + CmdName + ' aborted]: ' + S);
  NetClose;
  Halt(1);
End;

Function Bq(S : AnsiString) : AnsiString;
Begin
  Result := '`' + S + '''';
End;

{ nom de l'utilisateur (auteur des revisions) }
Function UserName : AnsiString;
Begin
  Result := GetEnvVar('CVS_USER');
  If Result = '' Then Result := GetEnvVar('USER');
  If Result = '' Then Result := GetEnvVar('LOGNAME');
  If Result = '' Then Result := GetEnvVar('USERNAME');
  If Result = '' Then Result := 'os2user';
  Result := ReplaceChar(ReplaceChar(Result, ' ', '_'), ';', '_');
End;

{ ==================================================================== }
{ Partie 8 - Fichiers RCS (,v) : lecture, ecriture, deltas, mots-cles   }
{ ==================================================================== }

Type
  TDelta = Record
    Num, Date, Author, State, Next, CommitId : AnsiString;
    Branches : TStrArr;
    Log, Text : AnsiString;
    HaveText : Boolean;
  End;

  TRcs = Record
    Path : AnsiString;
    Head, Branch, Comment, Expand, Locks : AnsiString;
    Strict, HasComment : Boolean;
    Access : TStrArr;
    SymName, SymRev : TStrArr;
    D : Array Of TDelta;
    Desc : AnsiString;
  End;

Var
  RxS : AnsiString;
  RxP : LongInt;

Procedure RxSkip;
Begin
  While (RxP <= Length(RxS)) And (RxS[RxP] In [' ', #9, #10, #13, #12, #11]) Do Inc(RxP);
End;

{ jeton suivant : ';', ':', '@' (chaine dans RxStr) ou mot ; '' a la fin }
Var
  RxStr : AnsiString;

Function RxTok : AnsiString;
Var St : LongInt; B : TSBuf;
Begin
  RxSkip;
  Result := '';
  If RxP > Length(RxS) Then Exit;
  If RxS[RxP] In [';', ':'] Then
  Begin
    Result := RxS[RxP];
    Inc(RxP);
    Exit;
  End;
  If RxS[RxP] = '@' Then
  Begin
    Inc(RxP);
    SBInit(B);
    St := RxP;
    While RxP <= Length(RxS) Do
    Begin
      If RxS[RxP] = '@' Then
      Begin
        If (RxP < Length(RxS)) And (RxS[RxP + 1] = '@') Then
        Begin
          SBAddBuf(B, @RxS[St], RxP - St + 1);
          RxP := RxP + 2;
          St := RxP;
          Continue;
        End;
        Break;
      End;
      Inc(RxP);
    End;
    If RxP > St Then SBAddBuf(B, @RxS[St], RxP - St);
    Inc(RxP);
    RxStr := SBText(B);
    Result := '@';
    Exit;
  End;
  St := RxP;
  While (RxP <= Length(RxS)) And Not (RxS[RxP] In [' ', #9, #10, #13, #12, #11, ';', ':', '@']) Do Inc(RxP);
  Result := Copy(RxS, St, RxP - St);
End;

Function RxPeek : AnsiString;
Var P : LongInt; S : AnsiString;
Begin
  P := RxP;
  S := RxStr;
  Result := RxTok;
  RxP := P;
  RxStr := S;
End;

Function IsRevNum(S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := S <> '';
  For K := 1 To Length(S) Do If Not (S[K] In ['0'..'9', '.']) Then Result := False;
End;

{ saute une phrase inconnue jusqu'au ';' }
Procedure RxSkipPhrase;
Var T : AnsiString;
Begin
  Repeat
    T := RxTok;
  Until (T = ';') Or (T = '');
End;

Function RcsFind(Const R : TRcs; Num : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(R.D) Do
    If R.D[K].Num = Num Then
    Begin
      Result := K;
      Exit;
    End;
End;

Function RcsParse(Data : AnsiString; Var R : TRcs) : Boolean;
Var T, V : AnsiString; N, K : LongInt;
Begin
  Result := False;
  R.Head := ''; R.Branch := ''; R.Comment := ''; R.Expand := ''; R.Locks := '';
  R.Strict := False; R.HasComment := False;
  SetLength(R.Access, 0); SetLength(R.SymName, 0); SetLength(R.SymRev, 0);
  SetLength(R.D, 0);
  R.Desc := '';
  RxS := Data;
  RxP := 1;
  { en-tete }
  While True Do
  Begin
    T := RxPeek;
    If (T = '') Or (T = 'desc') Or IsRevNum(T) Then Break;
    T := RxTok;
    If T = 'head' Then
    Begin
      V := RxTok;
      If V <> ';' Then
      Begin
        R.Head := V;
        RxTok;
      End;
    End
    Else If T = 'branch' Then
    Begin
      V := RxTok;
      If V <> ';' Then
      Begin
        R.Branch := V;
        RxTok;
      End;
    End
    Else If T = 'access' Then
    Begin
      V := RxTok;
      While (V <> ';') And (V <> '') Do
      Begin
        AddStr(R.Access, V);
        V := RxTok;
      End;
    End
    Else If T = 'symbols' Then
    Begin
      V := RxTok;
      While (V <> ';') And (V <> '') Do
      Begin
        If RxTok <> ':' Then Exit;
        AddStr(R.SymName, V);
        AddStr(R.SymRev, RxTok);
        V := RxTok;
      End;
    End
    Else If T = 'locks' Then
    Begin
      V := RxTok;
      While (V <> ';') And (V <> '') Do
      Begin
        If RxTok <> ':' Then Exit;
        If R.Locks <> '' Then R.Locks := R.Locks + ' ';
        R.Locks := R.Locks + V + ':' + RxTok;
        V := RxTok;
      End;
      If RxPeek = 'strict' Then
      Begin
        RxTok;
        RxTok;
        R.Strict := True;
      End;
    End
    Else If T = 'comment' Then
    Begin
      R.HasComment := True;
      V := RxTok;
      If V = '@' Then
      Begin
        R.Comment := RxStr;
        RxTok;
      End;
    End
    Else If T = 'expand' Then
    Begin
      V := RxTok;
      If V = '@' Then
      Begin
        R.Expand := RxStr;
        RxTok;
      End;
    End
    Else RxSkipPhrase;
  End;
  { arbre des revisions }
  N := 0;
  While IsRevNum(RxPeek) Do
  Begin
    SetLength(R.D, N + 1);
    With R.D[N] Do
    Begin
      Num := RxTok;
      Date := ''; Author := ''; State := ''; Next := ''; CommitId := '';
      SetLength(Branches, 0);
      Log := ''; Text := ''; HaveText := False;
    End;
    While True Do
    Begin
      T := RxPeek;
      If (T = '') Or (T = 'desc') Or IsRevNum(T) Then Break;
      T := RxTok;
      If T = 'date' Then
      Begin
        R.D[N].Date := RxTok;
        RxTok;
      End
      Else If T = 'author' Then
      Begin
        R.D[N].Author := RxTok;
        RxTok;
      End
      Else If T = 'state' Then
      Begin
        V := RxTok;
        If V <> ';' Then
        Begin
          R.D[N].State := V;
          RxTok;
        End;
      End
      Else If T = 'branches' Then
      Begin
        V := RxTok;
        While (V <> ';') And (V <> '') Do
        Begin
          AddStr(R.D[N].Branches, V);
          V := RxTok;
        End;
      End
      Else If T = 'next' Then
      Begin
        V := RxTok;
        If V <> ';' Then
        Begin
          R.D[N].Next := V;
          RxTok;
        End;
      End
      Else If T = 'commitid' Then
      Begin
        R.D[N].CommitId := RxTok;
        RxTok;
      End
      Else RxSkipPhrase;
    End;
    Inc(N);
  End;
  { description }
  If RxTok <> 'desc' Then Exit;
  If RxTok <> '@' Then Exit;
  R.Desc := RxStr;
  { textes }
  While True Do
  Begin
    T := RxTok;
    If T = '' Then Break;
    K := RcsFind(R, T);
    If K < 0 Then Exit;
    While True Do
    Begin
      T := RxTok;
      If T = '' Then Exit;
      If T = 'log' Then
      Begin
        If RxTok <> '@' Then Exit;
        R.D[K].Log := RxStr;
      End
      Else If T = 'text' Then
      Begin
        If RxTok <> '@' Then Exit;
        R.D[K].Text := RxStr;
        R.D[K].HaveText := True;
        Break;
      End
      Else
      Begin
        { phrase inconnue : mot puis valeurs jusqu'a ';' }
        RxSkipPhrase;
      End;
    End;
  End;
  RxS := '';
  Result := True;
End;

Function RcsLoad(Path : AnsiString; Var R : TRcs) : Boolean;
Var Data : AnsiString;
Begin
  Result := False;
  If Not FileRead(Path, Data) Then Exit;
  Result := RcsParse(Data, R);
  R.Path := Path;
End;

Procedure SBAt(Var B : TSBuf; S : AnsiString);
Var K, St : LongInt;
Begin
  SBAddC(B, '@');
  St := 1;
  For K := 1 To Length(S) Do
    If S[K] = '@' Then
    Begin
      SBAddBuf(B, @S[St], K - St + 1);
      SBAddC(B, '@');
      St := K + 1;
    End;
  If St <= Length(S) Then SBAddBuf(B, @S[St], Length(S) - St + 1);
  SBAddC(B, '@');
End;


{ ordre d'ecriture des revisions : le tronc depuis la tete, puis les
  branches de chaque revision (comme RCS) }
Procedure RcsOrder(Const R : TRcs; Num : AnsiString; Var L : TStrArr);
Var K, J, I : LongInt; Cur : AnsiString; Seen : TStrArr;
Begin
  SetLength(Seen, 0);
  Cur := Num;
  While Cur <> '' Do
  Begin
    K := RcsFind(R, Cur);
    If (K < 0) Or (IndexStr(L, Cur) >= 0) Then Break;
    AddStr(L, Cur);
    AddStr(Seen, Cur);
    Cur := R.D[K].Next;
  End;
  For J := 0 To High(Seen) Do
  Begin
    K := RcsFind(R, Seen[J]);
    For I := 0 To High(R.D[K].Branches) Do
      RcsOrder(R, R.D[K].Branches[I], L);
  End;
End;

Function RcsSerialize(Const R : TRcs) : AnsiString;
Var B : TSBuf; L : TStrArr; K, J, I : LongInt;
Begin
  SBInit(B);
  SBAdd(B, 'head'#9 + R.Head + ';'#10);
  If R.Branch <> '' Then SBAdd(B, 'branch'#9 + R.Branch + ';'#10);
  SBAdd(B, 'access');
  For K := 0 To High(R.Access) Do SBAdd(B, #10#9 + R.Access[K]);
  SBAdd(B, ';'#10'symbols');
  For K := 0 To High(R.SymName) Do SBAdd(B, #10#9 + R.SymName[K] + ':' + R.SymRev[K]);
  SBAdd(B, ';'#10'locks');
  If R.Locks <> '' Then
  Begin
    L := SplitWords(R.Locks);
    For K := 0 To High(L) Do SBAdd(B, #10#9 + L[K]);
  End;
  SBAdd(B, ';');
  If R.Strict Then SBAdd(B, ' strict;');
  SBAdd(B, #10);
  If R.HasComment Then
  Begin
    SBAdd(B, 'comment'#9);
    SBAt(B, R.Comment);
    SBAdd(B, ';'#10);
  End;
  If R.Expand <> '' Then
  Begin
    SBAdd(B, 'expand'#9);
    SBAt(B, R.Expand);
    SBAdd(B, ';'#10);
  End;
  SBAdd(B, #10);
  SetLength(L, 0);
  If R.Head <> '' Then RcsOrder(R, R.Head, L);
  { revisions orphelines (ne devrait pas arriver) }
  For K := 0 To High(R.D) Do
    If IndexStr(L, R.D[K].Num) < 0 Then AddStr(L, R.D[K].Num);
  For J := 0 To High(L) Do
  Begin
    K := RcsFind(R, L[J]);
    With R.D[K] Do
    Begin
      SBAdd(B, #10 + Num + #10'date'#9 + Date + ';'#9'author ' + Author + ';'#9'state ');
      If State <> '' Then SBAdd(B, State);
      SBAdd(B, ';'#10'branches');
      For I := 0 To High(Branches) Do SBAdd(B, #10#9 + Branches[I]);
      SBAdd(B, ';'#10'next'#9 + Next + ';'#10);
      If CommitId <> '' Then SBAdd(B, 'commitid'#9 + CommitId + ';'#10);
    End;
  End;
  SBAdd(B, #10#10'desc'#10);
  SBAt(B, R.Desc);
  SBAdd(B, #10);
  For J := 0 To High(L) Do
  Begin
    K := RcsFind(R, L[J]);
    SBAdd(B, #10#10 + R.D[K].Num + #10'log'#10);
    SBAt(B, R.D[K].Log);
    SBAdd(B, #10'text'#10);
    SBAt(B, R.D[K].Text);
    SBAdd(B, #10);
  End;
  Result := SBText(B);
End;

{ ecrit le fichier ,v (par un fichier temporaire, comme cvs) }
Function RcsSave(Var R : TRcs) : Boolean;
Var Tmp, Dir : AnsiString;
Begin
  Result := False;
  If OptNoAct Then
  Begin
    Result := True;
    Exit;
  End;
  Dir := DirName(R.Path);
  Tmp := PathJoin(Dir, ',' + BaseName(R.Path));
  If Not FileWrite(Tmp, RcsSerialize(R)) Then Exit;
  If FileExists(R.Path) Then RemoveFile(R.Path);
  Result := RenamePath(Tmp, R.Path);
End;

{ ---- numeros de revision ---- }

Function RevCount(R : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := 1;
  For K := 1 To Length(R) Do If R[K] = '.' Then Inc(Result);
  If R = '' Then Result := 0;
End;

{ les N premiers champs }
Function RevPrefix(R : AnsiString; N : LongInt) : AnsiString;
Var P : TStrArr; K : LongInt;
Begin
  P := SplitStr(R, '.');
  Result := '';
  For K := 0 To N - 1 Do
  Begin
    If K > High(P) Then Break;
    If K > 0 Then Result := Result + '.';
    Result := Result + P[K];
  End;
End;

Function RevLast(R : AnsiString) : LongInt;
Var P : TStrArr;
Begin
  P := SplitStr(R, '.');
  Result := StrToIntDef(P[High(P)], 0);
End;

{ 1.4 -> 1.5 ; 1.2.2.3 -> 1.2.2.4 }
Function RevInc(R : AnsiString) : AnsiString;
Var N : LongInt;
Begin
  N := RevCount(R);
  Result := RevPrefix(R, N - 1) + '.' + IStr(RevLast(R) + 1);
End;

Function RevCmp(A, B : AnsiString) : LongInt;
Var PA, PB : TStrArr; K, X, Y : LongInt;
Begin
  PA := SplitStr(A, '.');
  PB := SplitStr(B, '.');
  K := 0;
  While (K <= High(PA)) And (K <= High(PB)) Do
  Begin
    X := StrToIntDef(PA[K], 0);
    Y := StrToIntDef(PB[K], 0);
    If X <> Y Then
    Begin
      If X < Y Then Result := -1 Else Result := 1;
      Exit;
    End;
    Inc(K);
  End;
  Result := Length(PA) - Length(PB);
End;

{ numero de branche magique 1.2.0.4 -> 1.2.4 ; sinon inchange }
Function UnMagic(R : AnsiString) : AnsiString;
Var P : TStrArr; N : LongInt;
Begin
  Result := R;
  P := SplitStr(R, '.');
  N := Length(P);
  If (N >= 4) And (N Mod 2 = 0) And (P[N - 2] = '0') Then
    Result := RevPrefix(R, N - 2) + '.' + P[N - 1];
End;

Function IsBranchNum(R : AnsiString) : Boolean;
Begin
  Result := (RevCount(UnMagic(R)) Mod 2) = 1;
End;

Function SymFind(Const R : TRcs; Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(R.SymName) Do
    If R.SymName[K] = Name Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ derniere revision d'une branche (1.2.2 ou 1.1.1) ; '' si elle n'a pas
  de revision (rend alors le point de branchement si WithBase) }
Function BranchTip(Const R : TRcs; Br : AnsiString; WithBase : Boolean) : AnsiString;
Var Bp, Cur, First : AnsiString; K, J : LongInt;
Begin
  Result := '';
  If RevCount(Br) = 1 Then
  Begin
    { tronc "1" : la plus haute revision 1.x }
    Cur := R.Head;
    While Cur <> '' Do
    Begin
      If RevPrefix(Cur, 1) = Br Then
      Begin
        Result := Cur;
        Exit;
      End;
      K := RcsFind(R, Cur);
      If K < 0 Then Exit;
      Cur := R.D[K].Next;
    End;
    Exit;
  End;
  Bp := RevPrefix(Br, RevCount(Br) - 1);
  K := RcsFind(R, Bp);
  If K < 0 Then Exit;
  First := '';
  For J := 0 To High(R.D[K].Branches) Do
    If RevPrefix(R.D[K].Branches[J], RevCount(Br)) = Br Then First := R.D[K].Branches[J];
  If First = '' Then
  Begin
    If WithBase Then Result := Bp;
    Exit;
  End;
  Cur := First;
  While True Do
  Begin
    K := RcsFind(R, Cur);
    If K < 0 Then Break;
    Result := Cur;
    If R.D[K].Next = '' Then Break;
    Cur := R.D[K].Next;
  End;
End;

{ revision de tete par defaut : la branche par defaut (import), sinon la
  tete du tronc }
Function DefaultHead(Const R : TRcs) : AnsiString;
Begin
  Result := R.Head;
  If R.Branch <> '' Then
  Begin
    Result := BranchTip(R, R.Branch, True);
    If Result = '' Then Result := R.Head;
  End;
End;

{ revision designee par Tag (nom, numero, HEAD, branche) ; '' si le
  fichier n'a pas cette etiquette. IsBr : c'est une branche. }
Function ResolveTag(Const R : TRcs; Tag : AnsiString; Var IsBr : Boolean) : AnsiString;
Var K : LongInt; V : AnsiString;
Begin
  Result := '';
  IsBr := False;
  If (Tag = '') Or (Tag = 'HEAD') Then
  Begin
    Result := DefaultHead(R);
    Exit;
  End;
  If IsRevNum(Tag) Then V := Tag
  Else
  Begin
    K := SymFind(R, Tag);
    If K < 0 Then Exit;
    V := R.SymRev[K];
  End;
  V := UnMagic(V);
  If (RevCount(V) Mod 2) = 1 Then
  Begin
    IsBr := True;
    Result := BranchTip(R, V, True);
  End
  Else If RcsFind(R, V) >= 0 Then Result := V;
End;

{ numero de branche d'une etiquette de branche (1.2.0.2 -> 1.2.2) }
Function TagBranch(Const R : TRcs; Tag : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  If IsRevNum(Tag) Then
  Begin
    If (RevCount(Tag) Mod 2) = 1 Then Result := Tag;
    Exit;
  End;
  K := SymFind(R, Tag);
  If K < 0 Then Exit;
  Result := UnMagic(R.SymRev[K]);
  If (RevCount(Result) Mod 2) = 0 Then Result := '';
End;

{ derniere revision (du tronc) dont la date est <= T, sur la branche Br
  ('' : tronc ou branche par defaut) }
Function RevAtDate(Const R : TRcs; T : Int64; Br : AnsiString) : AnsiString;
Var Cur, Best, First, Bp : AnsiString; K, J : LongInt;
Begin
  Result := '';
  Best := '';
  If (Br = '') And (R.Branch = '') Then
  Begin
    Cur := R.Head;
    While Cur <> '' Do
    Begin
      K := RcsFind(R, Cur);
      If K < 0 Then Break;
      If RcsDateParse(R.D[K].Date) <= T Then
      Begin
        Result := Cur;
        Exit;
      End;
      Cur := R.D[K].Next;
    End;
    Exit;
  End;
  Bp := Br;
  If Bp = '' Then Bp := R.Branch;
  Result := RevAtDate(R, T, '1');
  If RevCount(Bp) = 1 Then Exit;
  K := RcsFind(R, RevPrefix(Bp, RevCount(Bp) - 1));
  If K < 0 Then Exit;
  If RcsDateParse(R.D[K].Date) > T Then Exit;
  Result := R.D[K].Num;
  First := '';
  For J := 0 To High(R.D[K].Branches) Do
    If RevPrefix(R.D[K].Branches[J], RevCount(Bp)) = Bp Then First := R.D[K].Branches[J];
  Cur := First;
  While Cur <> '' Do
  Begin
    K := RcsFind(R, Cur);
    If K < 0 Then Break;
    If RcsDateParse(R.D[K].Date) <= T Then Best := Cur;
    Cur := R.D[K].Next;
  End;
  If Best <> '' Then Result := Best;
End;

Function RevIsDead(Const R : TRcs; Rev : AnsiString) : Boolean;
Var K : LongInt;
Begin
  K := RcsFind(R, Rev);
  Result := (K < 0) Or (R.D[K].State = 'dead');
End;

{ ---- deltas (scripts d'ed de RCS : "dL N" et "aL N") ---- }

{ decoupe en lignes terminees par LF (la derniere peut ne pas l'etre) }
Function SplitLF(S : AnsiString) : TLines;
Var K, St, N : LongInt;
Begin
  SetLength(Result, 0);
  N := 0;
  St := 1;
  For K := 1 To Length(S) Do
    If S[K] = #10 Then
    Begin
      If N >= Length(Result) Then SetLength(Result, N * 2 + 16);
      Result[N] := Copy(S, St, K - St + 1);
      Inc(N);
      St := K + 1;
    End;
  If St <= Length(S) Then
  Begin
    If N >= Length(Result) Then SetLength(Result, N + 1);
    Result[N] := Copy(S, St, Length(S));
    Inc(N);
  End;
  SetLength(Result, N);
End;

Var
  DeltaErr : Boolean;

Function ApplyEd(Base, Script : AnsiString) : AnsiString;
Var BL, SL : TLines; B : TSBuf; Cur, I, J, L, N, Sp : LongInt; C : Char; Cmd : AnsiString;
Begin
  If Script = '' Then
  Begin
    Result := Base;
    Exit;
  End;
  BL := SplitLF(Base);
  SL := SplitLF(Script);
  SBInit(B);
  Cur := 0;
  I := 0;
  While I <= High(SL) Do
  Begin
    Cmd := LineBody(SL[I]);
    If Cmd = '' Then
    Begin
      Inc(I);
      Continue;
    End;
    C := Cmd[1];
    Sp := Pos(' ', Cmd);
    L := StrToIntDef(Copy(Cmd, 2, Sp - 2), -1);
    N := StrToIntDef(Copy(Cmd, Sp + 1, Length(Cmd)), -1);
    If (Sp = 0) Or (L < 0) Or (N < 0) Then
    Begin
      DeltaErr := True;
      Break;
    End;
    If C = 'd' Then
    Begin
      For J := Cur To L - 2 Do
        If J <= High(BL) Then SBAdd(B, BL[J]);
      If L - 1 > Cur Then Cur := L - 1;
      Cur := Cur + N;
      Inc(I);
    End
    Else If C = 'a' Then
    Begin
      For J := Cur To L - 1 Do
        If J <= High(BL) Then SBAdd(B, BL[J]);
      If L > Cur Then Cur := L;
      For J := I + 1 To I + N Do
        If J <= High(SL) Then SBAdd(B, SL[J]);
      I := I + N + 1;
    End
    Else
    Begin
      DeltaErr := True;
      Break;
    End;
  End;
  For J := Cur To High(BL) Do SBAdd(B, BL[J]);
  Result := SBText(B);
End;

{ script qui transforme FromT en ToT }
Function MakeEd(FromT, ToT : AnsiString) : AnsiString;
Var A, Bl : TLines; MA, MB : TIntArr; I, J, St, N, M, K : LongInt; B : TSBuf;
Begin
  A := SplitLF(FromT);
  Bl := SplitLF(ToT);
  DiffMatch(A, Bl, MA, MB);
  N := Length(A);
  M := Length(Bl);
  SBInit(B);
  I := 0; J := 0;
  While (I < N) Or (J < M) Do
  Begin
    If (I < N) And (MA[I] < 0) Then
    Begin
      St := I;
      While (I < N) And (MA[I] < 0) Do Inc(I);
      SBAdd(B, 'd' + IStr(St + 1) + ' ' + IStr(I - St) + #10);
    End
    Else If (J < M) And (MB[J] < 0) Then
    Begin
      St := J;
      While (J < M) And (MB[J] < 0) Do Inc(J);
      SBAdd(B, 'a' + IStr(I) + ' ' + IStr(J - St) + #10);
      For K := St To J - 1 Do SBAdd(B, Bl[K]);
    End
    Else
    Begin
      Inc(I);
      Inc(J);
    End;
  End;
  Result := SBText(B);
  { une ligne ajoutee sans fin de ligne doit rester la derniere du script }
  If (Result <> '') And (Result[Length(Result)] <> #10) And (J < M) Then ;
End;

{ lignes ajoutees et retirees par un script (a : ajouts, d : retraits) }
Procedure EdCounts(Script : AnsiString; Var Adds, Dels : LongInt);
Var SL : TLines; I, Sp, N : LongInt; Cmd : AnsiString;
Begin
  Adds := 0; Dels := 0;
  SL := SplitLF(Script);
  I := 0;
  While I <= High(SL) Do
  Begin
    Cmd := LineBody(SL[I]);
    Sp := Pos(' ', Cmd);
    If (Cmd = '') Or (Sp = 0) Then
    Begin
      Inc(I);
      Continue;
    End;
    N := StrToIntDef(Copy(Cmd, Sp + 1, Length(Cmd)), 0);
    If Cmd[1] = 'a' Then
    Begin
      Adds := Adds + N;
      I := I + N + 1;
    End
    Else
    Begin
      Dels := Dels + N;
      Inc(I);
    End;
  End;
End;

{ texte d'une revision (sans les mots-cles developpes) }
Function RcsText(Const R : TRcs; Rev : AnsiString) : AnsiString;
Var Cur, Br, Bp, First : AnsiString; K, J, N : LongInt;
Begin
  Result := '';
  N := RevCount(Rev);
  If N <= 2 Then
  Begin
    K := RcsFind(R, R.Head);
    If K < 0 Then Exit;
    Result := R.D[K].Text;
    Cur := R.Head;
    While (Cur <> Rev) And (Cur <> '') Do
    Begin
      K := RcsFind(R, Cur);
      Cur := R.D[K].Next;
      If Cur = '' Then Break;
      J := RcsFind(R, Cur);
      If J < 0 Then Break;
      Result := ApplyEd(Result, R.D[J].Text);
    End;
    Exit;
  End;
  Bp := RevPrefix(Rev, N - 2);
  Br := RevPrefix(Rev, N - 1);
  Result := RcsText(R, Bp);
  K := RcsFind(R, Bp);
  If K < 0 Then Exit;
  First := '';
  For J := 0 To High(R.D[K].Branches) Do
    If RevPrefix(R.D[K].Branches[J], N - 1) = Br Then First := R.D[K].Branches[J];
  Cur := First;
  While Cur <> '' Do
  Begin
    J := RcsFind(R, Cur);
    If J < 0 Then Break;
    Result := ApplyEd(Result, R.D[J].Text);
    If Cur = Rev Then Break;
    Cur := R.D[J].Next;
  End;
End;

{ revision precedente (pour "lines: +a -d" et annotate) : sur le tronc,
  la suivante dans la chaine ; sur une branche, la precedente ou le point
  de branchement }
Function RevPrev(Const R : TRcs; Rev : AnsiString) : AnsiString;
Var K, J : LongInt; Bp : AnsiString;
Begin
  Result := '';
  K := RcsFind(R, Rev);
  If K < 0 Then Exit;
  If RevCount(Rev) <= 2 Then
  Begin
    Result := R.D[K].Next;
    Exit;
  End;
  For J := 0 To High(R.D) Do
    If R.D[J].Next = Rev Then
    Begin
      Result := R.D[J].Num;
      Exit;
    End;
  Bp := RevPrefix(Rev, RevCount(Rev) - 2);
  Result := Bp;
End;

{ "lines: +a -d" de cvs log ; False pour la premiere revision }
Function RevLines(Const R : TRcs; Rev : AnsiString; Var Adds, Dels : LongInt) : Boolean;
Var K, J : LongInt;
Begin
  Result := False;
  Adds := 0; Dels := 0;
  K := RcsFind(R, Rev);
  If K < 0 Then Exit;
  If RevCount(Rev) <= 2 Then
  Begin
    If R.D[K].Next = '' Then Exit;
    J := RcsFind(R, R.D[K].Next);
    If J < 0 Then Exit;
    { delta inverse : ce qu'il ajoute a ete retire par Rev }
    EdCounts(R.D[J].Text, Dels, Adds);
    Result := True;
    Exit;
  End;
  EdCounts(R.D[K].Text, Adds, Dels);
  Result := True;
End;

{ chemin de l'ancetre le plus ancien jusqu'a Rev (pour annotate) }
Function RevPath(Const R : TRcs; Rev : AnsiString) : TStrArr;
Var Cur : AnsiString; L : TStrArr; K : LongInt;
Begin
  SetLength(L, 0);
  Cur := Rev;
  While Cur <> '' Do
  Begin
    AddStr(L, Cur);
    Cur := RevPrev(R, Cur);
  End;
  SetLength(Result, Length(L));
  For K := 0 To High(L) Do Result[K] := L[High(L) - K];
End;

{ ajoute une revision au tronc (NewText devient la tete) }
Function RcsAddTrunk(Var R : TRcs; NewText, Log, Author, Date, CommitId, State : AnsiString) : AnsiString;
Var NewRev, OldText : AnsiString; K, N : LongInt;
Begin
  K := RcsFind(R, R.Head);
  If K >= 0 Then
  Begin
    NewRev := RevInc(R.Head);
    OldText := R.D[K].Text;
    R.D[K].Text := MakeEd(NewText, OldText);
  End
  Else NewRev := '1.1';
  N := Length(R.D);
  SetLength(R.D, N + 1);
  R.D[N].Num := NewRev;
  R.D[N].Date := Date;
  R.D[N].Author := Author;
  R.D[N].State := State;
  SetLength(R.D[N].Branches, 0);
  R.D[N].Next := R.Head;
  R.D[N].CommitId := CommitId;
  R.D[N].Log := Log;
  R.D[N].Text := NewText;
  R.D[N].HaveText := True;
  R.Head := NewRev;
  R.Branch := '';
  Result := NewRev;
End;

{ ajoute une revision sur la branche Br (1.2.2) }
Function RcsAddBranch(Var R : TRcs; Br, NewText, Log, Author, Date, CommitId, State : AnsiString) : AnsiString;
Var Tip, NewRev, Bp : AnsiString; K, N : LongInt;
Begin
  Tip := BranchTip(R, Br, False);
  Bp := RevPrefix(Br, RevCount(Br) - 1);
  If Tip = '' Then
  Begin
    NewRev := Br + '.1';
    K := RcsFind(R, Bp);
    AddStr(R.D[K].Branches, NewRev);
    Tip := Bp;
  End
  Else
  Begin
    NewRev := RevInc(Tip);
    K := RcsFind(R, Tip);
    R.D[K].Next := NewRev;
  End;
  N := Length(R.D);
  SetLength(R.D, N + 1);
  R.D[N].Num := NewRev;
  R.D[N].Date := Date;
  R.D[N].Author := Author;
  R.D[N].State := State;
  SetLength(R.D[N].Branches, 0);
  R.D[N].Next := '';
  R.D[N].CommitId := CommitId;
  R.D[N].Log := Log;
  R.D[N].Text := MakeEd(RcsText(R, Tip), NewText);
  R.D[N].HaveText := True;
  Result := NewRev;
End;

{ nouveau fichier RCS vide }
Procedure RcsInit(Var R : TRcs; Path : AnsiString);
Begin
  R.Path := Path;
  R.Head := ''; R.Branch := ''; R.Locks := ''; R.Expand := '';
  R.Comment := '# ';
  R.HasComment := True;
  R.Strict := True;
  SetLength(R.Access, 0);
  SetLength(R.SymName, 0);
  SetLength(R.SymRev, 0);
  SetLength(R.D, 0);
  R.Desc := '';
End;

Procedure SymSet(Var R : TRcs; Name, Rev : AnsiString);
Var K, J : LongInt;
Begin
  K := SymFind(R, Name);
  If K >= 0 Then
  Begin
    R.SymRev[K] := Rev;
    Exit;
  End;
  { les nouvelles etiquettes vont en tete, comme cvs }
  AddStr(R.SymName, '');
  AddStr(R.SymRev, '');
  For J := High(R.SymName) DownTo 1 Do
  Begin
    R.SymName[J] := R.SymName[J - 1];
    R.SymRev[J] := R.SymRev[J - 1];
  End;
  R.SymName[0] := Name;
  R.SymRev[0] := Rev;
End;

Procedure SymDel(Var R : TRcs; Name : AnsiString);
Var K : LongInt;
Begin
  K := SymFind(R, Name);
  If K < 0 Then Exit;
  DelStr(R.SymName, K);
  DelStr(R.SymRev, K);
End;

{ numero de branche magique libre pour une branche issue de Rev }
Function NewBranchNum(Const R : TRcs; Rev : AnsiString) : AnsiString;
Var Hi, K, J, V : LongInt; S : AnsiString;
Begin
  Hi := 0;
  K := RcsFind(R, Rev);
  If K >= 0 Then
    For J := 0 To High(R.D[K].Branches) Do
    Begin
      V := StrToIntDef(SplitStr(R.D[K].Branches[J], '.')[RevCount(Rev)], 0);
      If V > Hi Then Hi := V;
    End;
  For K := 0 To High(R.SymRev) Do
  Begin
    S := UnMagic(R.SymRev[K]);
    If (RevCount(S) = RevCount(Rev) + 1) And (RevPrefix(S, RevCount(Rev)) = Rev) Then
    Begin
      V := RevLast(S);
      If V > Hi Then Hi := V;
    End;
  End;
  V := Hi + 1;
  If Odd(V) Then Inc(V);
  If V < 2 Then V := 2;
  Result := Rev + '.0.' + IStr(V);
End;

{ ---- mots-cles ($Id$, $Revision$...) ---- }

Function KwMode(Const R : TRcs; EntryOpt : AnsiString) : AnsiString;
Begin
  Result := '';
  If EntryOpt <> '' Then Result := Copy(EntryOpt, 3, Length(EntryOpt))
  Else Result := R.Expand;
  If Result = '' Then Result := 'kv';
End;

Function KwValue(Const R : TRcs; Kw, Rev, WorkName : AnsiString; Mode : AnsiString) : AnsiString;
Var K : LongInt; T : Int64; Fn : AnsiString;
Begin
  Result := #1'?';
  K := RcsFind(R, Rev);
  If K < 0 Then Exit;
  T := RcsDateParse(R.D[K].Date);
  Fn := BaseName(R.Path);
  If Kw = 'Author' Then Result := R.D[K].Author
  Else If Kw = 'Date' Then Result := KwDate(T)
  Else If (Kw = 'Header') Or (Kw = 'CVSHeader') Then
    Result := ToSlash(R.Path) + ' ' + Rev + ' ' + KwDate(T) + ' ' + R.D[K].Author + ' ' + R.D[K].State
  Else If Kw = 'Id' Then
    Result := Fn + ' ' + Rev + ' ' + KwDate(T) + ' ' + R.D[K].Author + ' ' + R.D[K].State
  Else If Kw = 'Locker' Then Result := ''
  Else If Kw = 'Name' Then Result := ''
  Else If Kw = 'RCSfile' Then Result := Fn
  Else If Kw = 'Revision' Then Result := Rev
  Else If Kw = 'Source' Then Result := ToSlash(R.Path)
  Else If Kw = 'State' Then Result := R.D[K].State;
  If WorkName = '' Then ;
  If Mode = '' Then ;
End;

{ developpe les mots-cles d'un texte selon le mode (kv, kvl, k, v, o, b) }
Function KwExpand(Const R : TRcs; Text, Rev, Mode : AnsiString) : AnsiString;
Var K, J, E, L : LongInt; B : TSBuf; Kw, V : AnsiString;
Begin
  If (Mode = 'o') Or (Mode = 'b') Or (Pos('$', Text) = 0) Then
  Begin
    Result := Text;
    Exit;
  End;
  SBInit(B);
  K := 1;
  L := Length(Text);
  While K <= L Do
  Begin
    If Text[K] <> '$' Then
    Begin
      SBAddC(B, Text[K]);
      Inc(K);
      Continue;
    End;
    J := K + 1;
    While (J <= L) And (Text[J] In ['A'..'Z', 'a'..'z']) Do Inc(J);
    Kw := Copy(Text, K + 1, J - K - 1);
    E := 0;
    If (J <= L) And (Text[J] = '$') Then E := J
    Else If (J <= L) And (Text[J] = ':') Then
    Begin
      E := J + 1;
      While (E <= L) And (Text[E] <> '$') And (Text[E] <> #10) Do Inc(E);
      If (E > L) Or (Text[E] <> '$') Then E := 0;
    End;
    V := #1'?';
    If (Kw <> '') And (E > 0) Then V := KwValue(R, Kw, Rev, '', Mode);
    If V = #1'?' Then
    Begin
      SBAddC(B, '$');
      Inc(K);
      Continue;
    End;
    If Mode = 'k' Then SBAdd(B, '$' + Kw + '$')
    Else If Mode = 'v' Then SBAdd(B, V)
    Else SBAdd(B, '$' + Kw + ': ' + V + ' $');
    K := E + 1;
  End;
  Result := SBText(B);
End;

{ texte d'une revision tel qu'il est extrait dans la copie de travail }
Function RcsCheckout(Const R : TRcs; Rev, EntryOpt : AnsiString) : AnsiString;
Begin
  Result := KwExpand(R, RcsText(R, Rev), Rev, KwMode(R, EntryOpt));
End;

{ ---- fichiers binaires ---- }

Function LooksBinary(S : AnsiString) : Boolean;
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

{ ==================================================================== }
{ Partie 9 - Depot (CVSROOT) et copie de travail (CVS/Entries)           }
{ ==================================================================== }

Var
  RootStr : AnsiString;          { racine telle qu'elle est ecrite dans CVS/Root }
  RootMethod : AnsiString;       { local, pserver }
  RootUser, RootPass, RootHost : AnsiString;
  RootPort : LongInt;
  RootDir : AnsiString;          { chemin du depot (local : chemin du disque) }
  RootFromOpt : Boolean;

{ decoupe une racine CVSROOT ; False si elle est illisible }
Function ParseRoot(S : AnsiString) : Boolean;
Var R, Hp, Rest : AnsiString; K, J : LongInt;
Begin
  Result := False;
  RootStr := S;
  RootMethod := 'local';
  RootUser := ''; RootPass := ''; RootHost := ''; RootPort := 0;
  RootDir := '';
  If S = '' Then Exit;
  R := S;
  If R[1] = ':' Then
  Begin
    K := PosFrom(':', R, 2);
    If K = 0 Then Exit;
    RootMethod := LowerS(Copy(R, 2, K - 2));
    R := Copy(R, K + 1, Length(R));
    If (RootMethod = 'local') Or (RootMethod = 'fork') Then
    Begin
      RootMethod := 'local';
      RootDir := R;
    End
    Else If (RootMethod = 'pserver') Or (RootMethod = 'ext') Or (RootMethod = 'server') Then
    Begin
      K := 0;
      For J := 1 To Length(R) Do If R[J] = '@' Then K := J;
      If K > 0 Then
      Begin
        RootUser := Copy(R, 1, K - 1);
        J := Pos(':', RootUser);
        If J > 0 Then
        Begin
          RootPass := Copy(RootUser, J + 1, Length(RootUser));
          RootUser := Copy(RootUser, 1, J - 1);
        End;
        R := Copy(R, K + 1, Length(R));
      End;
      { hote[:port][:]/chemin }
      K := Pos(':', R);
      J := Pos('/', R);
      If (K > 0) And ((J = 0) Or (K < J)) Then
      Begin
        RootHost := Copy(R, 1, K - 1);
        Rest := Copy(R, K + 1, Length(R));
        Hp := '';
        J := 1;
        While (J <= Length(Rest)) And (Rest[J] In ['0'..'9']) Do Inc(J);
        Hp := Copy(Rest, 1, J - 1);
        If Hp <> '' Then RootPort := StrToIntDef(Hp, 0);
        Rest := Copy(Rest, J, Length(Rest));
        If (Rest <> '') And (Rest[1] = ':') Then Delete(Rest, 1, 1);
        RootDir := Rest;
      End
      Else If J > 0 Then
      Begin
        RootHost := Copy(R, 1, J - 1);
        RootDir := Copy(R, J, Length(R));
      End
      Else Exit;
      If RootPort = 0 Then RootPort := 2401;
      If RootUser = '' Then RootUser := UserName;
    End
    Else Exit;
  End
  Else
  Begin
    { hote:/chemin (methode ext implicite) : refuse ; un chemin local }
    RootDir := R;
  End;
  If RootDir = '' Then Exit;
  If RootMethod = 'local' Then
  Begin
    RootDir := ToNative(RootDir);
    If Not IsAbsPath(RootDir) Then RootDir := PathResolve(GetCwd, RootDir);
    While (Length(RootDir) > 3) And IsSep(RootDir[Length(RootDir)]) Do SetLength(RootDir, Length(RootDir) - 1);
  End;
  Result := True;
End;

Function IsLocal : Boolean;
Begin
  Result := RootMethod = 'local';
End;

{ forme canonique de la racine (pour .cvspass) }
Function RootCanon : AnsiString;
Begin
  If RootMethod = 'pserver' Then
    Result := ':pserver:' + RootUser + '@' + RootHost + ':' + IStr(RootPort) + RootDir
  Else Result := RootStr;
End;

Function RepoPath(Repos : AnsiString) : AnsiString;
Begin
  If Repos = '' Then Result := RootDir
  Else Result := PathJoin(RootDir, ToNative(Repos));
End;

{ ---- CVS/Entries ---- }

Type
  TEntry = Record
    Name, Rev, Stamp, Opts, Tag : AnsiString;
    IsDir : Boolean;
  End;
  TEntries = Array Of TEntry;

Function AdmPath(Dir, F : AnsiString) : AnsiString;
Begin
  Result := PathJoin(PathJoin(Dir, 'CVS'), F);
End;

Function IsWorkDir(Dir : AnsiString) : Boolean;
Begin
  Result := FileExists(AdmPath(Dir, 'Entries')) And FileExists(AdmPath(Dir, 'Repository'));
End;

Function ParseEntry(L : AnsiString; Var E : TEntry) : Boolean;
Var P : TStrArr; S : AnsiString;
Begin
  Result := False;
  S := L;
  E.IsDir := False;
  If (S <> '') And (S[1] = 'D') Then
  Begin
    E.IsDir := True;
    Delete(S, 1, 1);
  End;
  If (S = '') Or (S[1] <> '/') Then Exit;
  P := SplitStr(S, '/');
  If Length(P) < 6 Then Exit;
  E.Name := StrClone(P[1]);
  E.Rev := StrClone(P[2]);
  E.Stamp := StrClone(P[3]);
  E.Opts := StrClone(P[4]);
  E.Tag := StrClone(P[5]);
  Result := E.Name <> '';
End;

Function EntryLine(Const E : TEntry) : AnsiString;
Begin
  If E.IsDir Then Result := 'D/' + E.Name + '////'
  Else Result := '/' + E.Name + '/' + E.Rev + '/' + E.Stamp + '/' + E.Opts + '/' + E.Tag;
End;

Function EntFind(Const Es : TEntries; Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(Es) Do
    If (Es[K].Name = Name) Or (IS_OS2 And SameNoCase(Es[K].Name, Name)) Then
    Begin
      Result := K;
      Exit;
    End;
End;

Procedure EntPut(Var Es : TEntries; Const E : TEntry);
Var K : LongInt;
Begin
  K := EntFind(Es, E.Name);
  If K < 0 Then
  Begin
    K := Length(Es);
    SetLength(Es, K + 1);
  End;
  Es[K].Name := StrClone(E.Name);
  Es[K].Rev := StrClone(E.Rev);
  Es[K].Stamp := StrClone(E.Stamp);
  Es[K].Opts := StrClone(E.Opts);
  Es[K].Tag := StrClone(E.Tag);
  Es[K].IsDir := E.IsDir;
End;

Procedure EntDel(Var Es : TEntries; Name : AnsiString);
Var K, J : LongInt;
Begin
  K := EntFind(Es, Name);
  If K < 0 Then Exit;
  For J := K To High(Es) - 1 Do Es[J] := Es[J + 1];
  SetLength(Es, Length(Es) - 1);
End;

{ fin de ligne des fichiers CVS/ : CR LF sous OS2-Zero (comme le CVS
  d'OS/2 et CVSNT), LF sous Linux ; les deux sont relues }
Function AdmEol : AnsiString;
Begin
  If IS_OS2 Then Result := #13#10 Else Result := #10;
End;

Function ReadEntries(Dir : AnsiString) : TEntries;
Var Data : AnsiString; L : TStrArr; K : LongInt; E : TEntry;
Begin
  SetLength(Result, 0);
  If FileRead(AdmPath(Dir, 'Entries'), Data) Then
  Begin
    L := SplitStr(ReplaceAll(Data, #13, ''), #10);
    For K := 0 To High(L) Do
      If ParseEntry(L[K], E) Then EntPut(Result, E);
  End;
  { CVS/Entries.Log : "A ligne" ou "R ligne" }
  If FileRead(AdmPath(Dir, 'Entries.Log'), Data) Then
  Begin
    L := SplitStr(ReplaceAll(Data, #13, ''), #10);
    For K := 0 To High(L) Do
      If (Length(L[K]) > 2) And ParseEntry(Copy(L[K], 3, Length(L[K])), E) Then
      Begin
        If L[K][1] = 'A' Then EntPut(Result, E)
        Else If L[K][1] = 'R' Then EntDel(Result, E.Name);
      End;
  End;
End;

Procedure WriteEntries(Dir : AnsiString; Const Es : TEntries);
Var B : TSBuf; K : LongInt;
Begin
  If OptNoAct Then Exit;
  SBInit(B);
  For K := 0 To High(Es) Do
    If Not Es[K].IsDir Then SBAdd(B, EntryLine(Es[K]) + AdmEol);
  For K := 0 To High(Es) Do
    If Es[K].IsDir Then SBAdd(B, EntryLine(Es[K]) + AdmEol);
  SBAdd(B, 'D' + AdmEol);
  FileWrite(AdmPath(Dir, 'Entries'), SBText(B));
  If FileExists(AdmPath(Dir, 'Entries.Log')) Then RemoveFile(AdmPath(Dir, 'Entries.Log'));
End;

{ ecrit CVS/Root, CVS/Repository (et CVS/Tag) d'un nouveau repertoire }
Procedure WriteAdmin(Dir, Repos, Tag : AnsiString);
Begin
  If OptNoAct Then Exit;
  MakeDirs(PathJoin(Dir, 'CVS'));
  FileWrite(AdmPath(Dir, 'Root'), RootStr + AdmEol);
  If Repos = '' Then FileWrite(AdmPath(Dir, 'Repository'), '.' + AdmEol)
  Else FileWrite(AdmPath(Dir, 'Repository'), Repos + AdmEol);
  If Not FileExists(AdmPath(Dir, 'Entries')) Then FileWrite(AdmPath(Dir, 'Entries'), 'D' + AdmEol);
  If Tag <> '' Then FileWrite(AdmPath(Dir, 'Tag'), Tag + AdmEol)
  Else If FileExists(AdmPath(Dir, 'Tag')) Then RemoveFile(AdmPath(Dir, 'Tag'));
End;

Function ReadAdmFile(Dir, F : AnsiString) : AnsiString;
Var D : AnsiString; K : LongInt;
Begin
  Result := '';
  If Not FileRead(AdmPath(Dir, F), D) Then Exit;
  K := Pos(#10, D);
  If K > 0 Then D := Copy(D, 1, K - 1);
  Result := TrimRightS(D);
End;

{ chemin du depot d'un repertoire de travail (relatif a la racine, '/') }
Function ReadRepos(Dir : AnsiString) : AnsiString;
Var R, Rd : AnsiString;
Begin
  R := ToSlash(ReadAdmFile(Dir, 'Repository'));
  Rd := ToSlash(RootDir);
  If (Rd <> '') And StartsWith(LowerS(R), LowerS(Rd)) Then
  Begin
    R := Copy(R, Length(Rd) + 1, Length(R));
    While (R <> '') And (R[1] = '/') Do Delete(R, 1, 1);
  End;
  If R = '.' Then R := '';
  Result := R;
End;

{ ---- fichiers a ignorer ---- }

Const
  DefIgnore = 'RCS SCCS CVS CVS.adm RCSLOG cvslog.* tags TAGS .make.state .nse_depinfo *~ #* .#* ,* _$* *$ *.old *.bak *.BAK *.orig *.rej .del-* *.a *.olb *.o *.obj *.so *.exe *.Z *.elc *.ln core';

Var
  IgnList : TStrArr;
  IgnLoaded : Boolean;
  IgnExtra : TStrArr;           { -I de import }

Function WildMatch(P, S : AnsiString; PI, SI : LongInt) : Boolean;
Var A, B : Char;
Begin
  While PI <= Length(P) Do
  Begin
    If P[PI] = '*' Then
    Begin
      While (PI <= Length(P)) And (P[PI] = '*') Do Inc(PI);
      If PI > Length(P) Then
      Begin
        Result := True;
        Exit;
      End;
      While SI <= Length(S) + 1 Do
      Begin
        If WildMatch(P, S, PI, SI) Then
        Begin
          Result := True;
          Exit;
        End;
        Inc(SI);
      End;
      Result := False;
      Exit;
    End;
    If SI > Length(S) Then
    Begin
      Result := False;
      Exit;
    End;
    A := P[PI]; B := S[SI];
    If IS_OS2 Then
    Begin
      A := UpCase(A);
      B := UpCase(B);
    End;
    If (A <> '?') And (A <> B) Then
    Begin
      Result := False;
      Exit;
    End;
    Inc(PI);
    Inc(SI);
  End;
  Result := SI > Length(S);
End;

Procedure AddIgnores(S : AnsiString);
Var W : TStrArr; K : LongInt;
Begin
  W := SplitWords(S);
  For K := 0 To High(W) Do
    If W[K] = '!' Then SetLength(IgnList, 0)
    Else AddStr(IgnList, W[K]);
End;

Procedure LoadIgnores;
Var D, H : AnsiString;
Begin
  If IgnLoaded Then Exit;
  IgnLoaded := True;
  SetLength(IgnList, 0);
  AddIgnores(DefIgnore);
  If IsLocal And FileRead(PathJoin(PathJoin(RootDir, 'CVSROOT'), 'cvsignore'), D) Then AddIgnores(D);
  H := GetEnvVar('HOME');
  If (H <> '') And FileRead(PathJoin(H, '.cvsignore'), D) Then AddIgnores(D);
  AddIgnores(GetEnvVar('CVSIGNORE'));
End;

Function IsIgnored(Dir, Name : AnsiString) : Boolean;
Var K : LongInt; D : AnsiString; L : TStrArr;
Begin
  LoadIgnores;
  Result := True;
  For K := 0 To High(IgnList) Do If WildMatch(IgnList[K], Name, 1, 1) Then Exit;
  For K := 0 To High(IgnExtra) Do If WildMatch(IgnExtra[K], Name, 1, 1) Then Exit;
  If FileRead(PathJoin(Dir, '.cvsignore'), D) Then
  Begin
    L := SplitWords(D);
    For K := 0 To High(L) Do If WildMatch(L[K], Name, 1, 1) Then Exit;
  End;
  Result := False;
End;

{ ---- historique (CVSROOT/history) ---- }

Procedure History(Typ, Repos, Rev, FileN : AnsiString);
Var P, D : AnsiString;
Begin
  If OptNoHistory Or OptNoAct Or Not IsLocal Then Exit;
  P := PathJoin(PathJoin(RootDir, 'CVSROOT'), 'history');
  If Not FileExists(P) Then Exit;
  D := '';
  FileRead(P, D);
  D := D + Typ + LowerS(HexStr(Chr((NowUnix Shr 24) And 255) + Chr((NowUnix Shr 16) And 255) +
    Chr((NowUnix Shr 8) And 255) + Chr(NowUnix And 255))) + '|' + UserName + '|' + ToSlash(GetCwd) + '|' +
    Repos + '|' + Rev + '|' + FileN + #10;
  FileWrite(P, D);
End;

{ identifiant de validation (commitid), comme cvs 1.12 }
Var
  CommitIdV : AnsiString;

Function NewCommitId : AnsiString;
Var T : Int64; S : AnsiString;
Begin
  If CommitIdV = '' Then
  Begin
    T := UnixMs;
    S := Chr(ProcessId And 255) + Chr((T Shr 32) And 255) + Chr((T Shr 24) And 255) +
      Chr((T Shr 16) And 255) + Chr((T Shr 8) And 255) + Chr(T And 255) + Chr(TickMs And 255);
    CommitIdV := '100' + UpperS(HexStr(S));
  End;
  Result := CommitIdV;
End;

{ ==================================================================== }
{ Partie 10 - Etat des fichiers d'un repertoire de travail (depot local) }
{ ==================================================================== }

Const
  ST_UPTODATE = 1; ST_MODIFIED = 2; ST_ADDED = 3; ST_REMOVED = 4;
  ST_NEEDCO = 5; ST_NEEDPATCH = 6; ST_NEEDMERGE = 7; ST_CONFLICT = 8;
  ST_UNKNOWN = 9; ST_LOST = 10; ST_GONE = 11; ST_GONEMOD = 12;
  ST_INWAY = 13; ST_NEWBORNGONE = 14; ST_REMOVEDGONE = 15; ST_ADDEDCONFLICT = 16;
  ST_NONE = 17;

Type
  TFInfo = Record
    Name, WorkPath, Disp : AnsiString;
    HasEnt : Boolean;
    Ent : TEntry;
    WorkExists : Boolean;
    HasRcs : Boolean;
    R : TRcs;
    Tag, Date : AnsiString;     { etiquette ou date collantes effectives }
    IsBranch : Boolean;
    RepoRev : AnsiString;       { '' : pas de revision vivante }
    Modified : Boolean;
    Status : LongInt;
  End;

Var
  { repertoire en cours }
  CurDir, CurDisp, CurRepos, CurRepoDir : AnsiString;
  CurEnt : TEntries;
  CurEntDirty : Boolean;
  CurDirTag : AnsiString;       { CVS/Tag (Tnom, Nnom, Ddate) }
  { options communes }
  OptTag, OptDate : AnsiString;  { -r et -D }
  OptClear : Boolean;            { -A }
  OptKOpt : AnsiString;          { -k }
  OptForceHead : Boolean;        { -f }

Function DispOf(Name : AnsiString) : AnsiString;
Begin
  If CurDisp = '' Then Result := Name Else Result := CurDisp + '/' + Name;
End;

Function DirDisp : AnsiString;
Begin
  If CurDisp = '' Then Result := '.' Else Result := CurDisp;
End;

{ chemin du fichier ,v (dans le repertoire ou dans Attic) ; '' si absent }
Function FindRcs(RepoDir, Name : AnsiString; Var InAttic : Boolean) : AnsiString;
Begin
  InAttic := False;
  Result := PathJoin(RepoDir, Name + ',v');
  If FileExists(Result) Then Exit;
  Result := PathJoin(PathJoin(RepoDir, 'Attic'), Name + ',v');
  If FileExists(Result) Then
  Begin
    InAttic := True;
    Exit;
  End;
  Result := '';
End;

Function HasConflictMarks(S : AnsiString) : Boolean;
Begin
  Result := (Pos(#10'<<<<<<< ', #10 + S) > 0) And (Pos(#10'>>>>>>> ', #10 + S) > 0);
End;

{ classe un fichier du repertoire en cours }
Procedure Classify(Name : AnsiString; Var F : TFInfo; NeedMod : Boolean);
Var K : LongInt; P, Work, Base, T : AnsiString; Attic, Br : Boolean;
Begin
  F.Name := Name;
  F.WorkPath := PathJoin(CurDir, Name);
  F.Disp := DispOf(Name);
  K := EntFind(CurEnt, Name);
  F.HasEnt := (K >= 0) And Not CurEnt[K].IsDir;
  If F.HasEnt Then F.Ent := CurEnt[K]
  Else
  Begin
    F.Ent.Name := Name; F.Ent.Rev := ''; F.Ent.Stamp := ''; F.Ent.Opts := ''; F.Ent.Tag := '';
    F.Ent.IsDir := False;
  End;
  F.WorkExists := FileExists(F.WorkPath);
  P := FindRcs(CurRepoDir, Name, Attic);
  F.HasRcs := (P <> '') And RcsLoad(P, F.R);
  { etiquette effective }
  F.Tag := ''; F.Date := '';
  If OptClear Then
  Begin
  End
  Else If (OptTag <> '') Or (OptDate <> '') Then
  Begin
    F.Tag := OptTag;
    F.Date := OptDate;
  End
  Else If F.HasEnt And (F.Ent.Tag <> '') Then
  Begin
    If F.Ent.Tag[1] = 'D' Then F.Date := Copy(F.Ent.Tag, 2, Length(F.Ent.Tag))
    Else F.Tag := Copy(F.Ent.Tag, 2, Length(F.Ent.Tag));
  End
  Else If CurDirTag <> '' Then
  Begin
    If CurDirTag[1] = 'D' Then F.Date := Copy(CurDirTag, 2, Length(CurDirTag))
    Else F.Tag := Copy(CurDirTag, 2, Length(CurDirTag));
  End;
  F.IsBranch := False;
  F.RepoRev := '';
  Br := False;
  If F.HasRcs Then
  Begin
    If F.Date <> '' Then
    Begin
      T := '';
      If F.Tag <> '' Then T := TagBranch(F.R, F.Tag);
      F.RepoRev := RevAtDate(F.R, ParseUserDate(F.Date), T);
    End
    Else F.RepoRev := ResolveTag(F.R, F.Tag, Br);
    If (F.RepoRev = '') And OptForceHead Then F.RepoRev := DefaultHead(F.R);
    F.IsBranch := Br;
    If (F.RepoRev <> '') And RevIsDead(F.R, F.RepoRev) Then F.RepoRev := '';
  End;
  { modifie ? }
  F.Modified := False;
  If F.HasEnt And F.WorkExists And (F.Ent.Rev <> '') And (F.Ent.Rev[1] <> '-') And (F.Ent.Rev <> '0') Then
  Begin
    If F.HasRcs And (RcsFind(F.R, F.Ent.Rev) >= 0) Then
    Begin
      If NeedMod Or True Then
      Begin
        Work := '';
        FileRead(F.WorkPath, Work);
        Base := RcsCheckout(F.R, F.Ent.Rev, F.Ent.Opts);
        F.Modified := Work <> Base;
      End;
    End
    Else F.Modified := F.Ent.Stamp <> EntryDate(FileMTime(F.WorkPath));
  End;
  { etat }
  If Not F.HasEnt Then
  Begin
    If F.WorkExists Then
    Begin
      If F.RepoRev <> '' Then F.Status := ST_INWAY Else F.Status := ST_UNKNOWN;
    End
    Else If F.RepoRev <> '' Then F.Status := ST_NEEDCO
    Else F.Status := ST_NONE;
  End
  Else If F.Ent.Rev = '0' Then
  Begin
    If Not F.WorkExists Then F.Status := ST_NEWBORNGONE
    Else If F.RepoRev <> '' Then F.Status := ST_ADDEDCONFLICT
    Else F.Status := ST_ADDED;
  End
  Else If (F.Ent.Rev <> '') And (F.Ent.Rev[1] = '-') Then
  Begin
    If F.RepoRev = '' Then F.Status := ST_REMOVEDGONE Else F.Status := ST_REMOVED;
  End
  Else If Not F.WorkExists Then
  Begin
    If F.RepoRev <> '' Then F.Status := ST_LOST Else F.Status := ST_REMOVEDGONE;
  End
  Else If F.RepoRev = '' Then
  Begin
    If F.Modified Then F.Status := ST_GONEMOD Else F.Status := ST_GONE;
  End
  Else If F.Modified Then
  Begin
    Work := '';
    If StartsWith(F.Ent.Stamp, 'Result of merge+') Then FileRead(F.WorkPath, Work);
    If (Work <> '') And HasConflictMarks(Work) Then F.Status := ST_CONFLICT
    Else If F.Ent.Rev = F.RepoRev Then F.Status := ST_MODIFIED
    Else F.Status := ST_NEEDMERGE;
  End
  Else If F.Ent.Rev = F.RepoRev Then F.Status := ST_UPTODATE
  Else F.Status := ST_NEEDPATCH;
End;

{ etiquette collante a ecrire dans CVS/Entries }
Function StickyOf(Const F : TFInfo) : AnsiString;
Begin
  Result := '';
  If F.Date <> '' Then Result := 'D' + F.Date
  Else If (F.Tag <> '') And (F.Tag <> 'HEAD') Then Result := 'T' + F.Tag;
End;

{ entree de CVS/Entries apres l'ecriture du fichier de travail }
Procedure SetEntry(Const F : TFInfo; Rev, Stamp : AnsiString);
Var E : TEntry;
Begin
  E.Name := F.Name;
  E.Rev := Rev;
  If Stamp = '' Then E.Stamp := EntryDate(FileMTime(F.WorkPath)) Else E.Stamp := Stamp;
  If OptKOpt <> '' Then E.Opts := '-k' + OptKOpt Else E.Opts := F.Ent.Opts;
  E.Tag := StickyOf(F);
  E.IsDir := False;
  EntPut(CurEnt, E);
  CurEntDirty := True;
End;

Var
  LastWrite : Int64;           { derniere ecriture d'un fichier de travail }

Procedure WriteWork(Path, Text : AnsiString);
Begin
  If OptNoAct Then Exit;
  LastWrite := NowUnix;
  If FileExists(Path) Then RemoveFile(Path);
  If Not FileWrite(Path, Text) Then Msg('cannot write ' + Bq(Path));
End;

{ noms des fichiers ,v d'un repertoire du depot (sans ",v") }
Function RepoFiles(RepoDir : AnsiString; WithAttic : Boolean) : TStrArr;
Var N : TStrArr; Kd : TIntArr; K : LongInt;
Begin
  SetLength(Result, 0);
  If ListDir(RepoDir, N, Kd) Then
    For K := 0 To High(N) Do
      If (Kd[K] = 1) And EndsWith(N[K], ',v') Then AddUnique(Result, Copy(N[K], 1, Length(N[K]) - 2));
  If WithAttic And ListDir(PathJoin(RepoDir, 'Attic'), N, Kd) Then
    For K := 0 To High(N) Do
      If (Kd[K] = 1) And EndsWith(N[K], ',v') Then AddUnique(Result, Copy(N[K], 1, Length(N[K]) - 2));
End;

Function RepoSubdirs(RepoDir : AnsiString; Top : Boolean) : TStrArr;
Var N : TStrArr; Kd : TIntArr; K : LongInt;
Begin
  SetLength(Result, 0);
  If ListDir(RepoDir, N, Kd) Then
    For K := 0 To High(N) Do
      If (Kd[K] = 2) And (N[K] <> 'CVS') And (N[K] <> 'Attic') And Not (Top And (N[K] = 'CVSROOT')) Then
        AddStr(Result, N[K]);
  SortStrArr(Result, False);
End;

Function LocalFiles(Dir : AnsiString) : TStrArr;
Var N : TStrArr; Kd : TIntArr; K : LongInt;
Begin
  SetLength(Result, 0);
  If ListDir(Dir, N, Kd) Then
    For K := 0 To High(N) Do
      If Kd[K] = 1 Then AddStr(Result, N[K]);
End;

Function LocalDirs(Dir : AnsiString) : TStrArr;
Var N : TStrArr; Kd : TIntArr; K : LongInt;
Begin
  SetLength(Result, 0);
  If ListDir(Dir, N, Kd) Then
    For K := 0 To High(N) Do
      If (Kd[K] = 2) And (N[K] <> 'CVS') Then AddStr(Result, N[K]);
  SortStrArr(Result, False);
End;

{ entre dans un repertoire de travail ; False si ce n'en est pas un }
Function EnterDir(Dir, Disp : AnsiString) : Boolean;
Begin
  Result := False;
  If Not IsWorkDir(Dir) Then Exit;
  CurDir := Dir;
  CurDisp := Disp;
  CurRepos := ReadRepos(Dir);
  CurRepoDir := RepoPath(CurRepos);
  CurEnt := ReadEntries(Dir);
  CurEntDirty := False;
  CurDirTag := ReadAdmFile(Dir, 'Tag');
  Result := True;
End;

Procedure LeaveDir;
Begin
  If CurEntDirty Then WriteEntries(CurDir, CurEnt);
  CurEntDirty := False;
End;

{ ---- liste des cibles (fichiers et repertoires de la ligne de commande) ---- }

Var
  ArgFiles : TStrArr;            { arguments restants }
  OptLocal : Boolean;            { -l : pas de recursion }

{ repertoire et nom d'affichage d'un chemin relatif }
Function JoinDisp(A, B : AnsiString) : AnsiString;
Begin
  If A = '' Then Result := B Else Result := A + '/' + B;
End;

{ ==================================================================== }
{ Partie 11 - Commandes (depot local)                                    }
{ ==================================================================== }

Const
  CM_UPDATE = 1; CM_STATUS = 2; CM_COMMIT = 3; CM_DIFF = 4; CM_LOG = 5;
  CM_ANNOTATE = 6; CM_TAG = 7; CM_ADD = 8; CM_REMOVE = 9; CM_EDITORS = 10;

Var
  CurCmd : LongInt;
  { update / checkout }
  OptCreateDirs, OptPrune, OptPipe, OptOverwrite : Boolean;
  { diff }
  DiffFmt : LongInt;             { 0 normal, 1 unifie, 2 contexte }
  DiffCtx : LongInt;
  DiffNewFiles, DiffBrief : Boolean;
  DiffOptEcho : AnsiString;
  DiffRev1, DiffRev2, DiffDate1, DiffDate2 : AnsiString;
  DiffFound : Boolean;
  { commit }
  CommitMsg : AnsiString;
  CommitForce : Boolean;
  CommitList : TStrArr;          { chemins (repertoire#nom) a valider }
  CommitErr : Boolean;
  { log }
  LogHeaderOnly, LogTextOnly, LogNoTags, LogDefBranch, LogSuppress : Boolean;
  LogRevs, LogStates, LogUsers : AnsiString;
  LogRevGiven : Boolean;
  { tag }
  TagName : AnsiString;
  TagDelete, TagMove, TagBranchF, TagCheck : Boolean;
  { status }
  StatVerbose : Boolean;
  { add / remove }
  AddCount : LongInt;
  AddMsg : AnsiString;
  RmForce : Boolean;
  RmCount, RmExist : LongInt;

{ ---- differences : formats normal, unifie et contexte ---- }

Function NRange(A, B : LongInt) : AnsiString;
Begin
  If B <= A Then Result := IStr(A) Else Result := IStr(A) + ',' + IStr(B);
End;

{ diff normal ("3a4", "< ", "---", "> ") }
Function NormalDiff(Const A, B : TLines) : AnsiString;
Var MA, MB : TIntArr; I, J, N, M, I0, J0, K : LongInt; O : TSBuf;
  Procedure Line(P, L : AnsiString);
  Begin
    SBAdd(O, P + LineBody(L) + #10);
    If Not HasEol(L) Then SBAdd(O, '\ No newline at end of file'#10);
  End;
Begin
  DiffMatch(A, B, MA, MB);
  N := Length(A);
  M := Length(B);
  SBInit(O);
  I := 0; J := 0;
  While (I < N) Or (J < M) Do
  Begin
    If ((I < N) And (MA[I] < 0)) Or ((J < M) And (MB[J] < 0)) Then
    Begin
      I0 := I; J0 := J;
      While (I < N) And (MA[I] < 0) Do Inc(I);
      While (J < M) And (MB[J] < 0) Do Inc(J);
      If (I > I0) And (J > J0) Then SBAdd(O, NRange(I0 + 1, I) + 'c' + NRange(J0 + 1, J) + #10)
      Else If I > I0 Then SBAdd(O, NRange(I0 + 1, I) + 'd' + IStr(J0) + #10)
      Else SBAdd(O, IStr(I0) + 'a' + NRange(J0 + 1, J) + #10);
      For K := I0 To I - 1 Do Line('< ', A[K]);
      If (I > I0) And (J > J0) Then SBAdd(O, '---'#10);
      For K := J0 To J - 1 Do Line('> ', B[K]);
    End
    Else
    Begin
      Inc(I);
      Inc(J);
    End;
  End;
  Result := SBText(O);
End;

{ diff contexte (-c) }
Function ContextDiff(Const A, B : TLines; Ctx : LongInt) : AnsiString;
Var MA, MB : TIntArr; Ops, OA, OB : TIntArr; NOps, I, J, N, M, P, Q, Last, HS, HE, K, A1, A2, B1, B2 : LongInt;
    O : TSBuf; HasA, HasB : Boolean;
  Procedure Line(Pf, L : AnsiString);
  Begin
    SBAdd(O, Pf + LineBody(L) + #10);
    If Not HasEol(L) Then SBAdd(O, '\ No newline at end of file'#10);
  End;
  Function ChangedNear(Idx : LongInt) : Boolean;
  Begin
    Result := Ops[Idx] <> 0;
  End;
Begin
  DiffMatch(A, B, MA, MB);
  N := Length(A);
  M := Length(B);
  SetLength(Ops, N + M); SetLength(OA, N + M); SetLength(OB, N + M);
  NOps := 0; I := 0; J := 0;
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
  SBInit(O);
  P := 0;
  While P < NOps Do
  Begin
    If Ops[P] = 0 Then
    Begin
      Inc(P);
      Continue;
    End;
    HS := P - Ctx;
    If HS < 0 Then HS := 0;
    Q := P; Last := P;
    While Q < NOps Do
    Begin
      If Ops[Q] <> 0 Then Last := Q
      Else If Q - Last > 2 * Ctx Then Break;
      Inc(Q);
    End;
    HE := Last + Ctx;
    If HE >= NOps Then HE := NOps - 1;
    A1 := -1; A2 := -1; B1 := -1; B2 := -1;
    HasA := False; HasB := False;
    For K := HS To HE Do
    Begin
      If Ops[K] <> 2 Then
      Begin
        If A1 < 0 Then A1 := OA[K];
        A2 := OA[K];
      End;
      If Ops[K] <> 1 Then
      Begin
        If B1 < 0 Then B1 := OB[K];
        B2 := OB[K];
      End;
      If Ops[K] = 1 Then HasA := True;
      If Ops[K] = 2 Then HasB := True;
    End;
    SBAdd(O, '***************'#10);
    If A1 < 0 Then SBAdd(O, '*** ' + IStr(OA[HS]) + ' ****'#10)
    Else SBAdd(O, '*** ' + NRange(A1 + 1, A2 + 1) + ' ****'#10);
    If HasA Then
      For K := HS To HE Do
        If Ops[K] = 0 Then Line('  ', A[OA[K]])
        Else If Ops[K] = 1 Then
        Begin
          { "!" si le bloc a aussi des ajouts a cet endroit }
          If HasB Then Line('! ', A[OA[K]]) Else Line('- ', A[OA[K]]);
        End;
    If B1 < 0 Then SBAdd(O, '--- ' + IStr(OB[HS]) + ' ----'#10)
    Else SBAdd(O, '--- ' + NRange(B1 + 1, B2 + 1) + ' ----'#10);
    If HasB Then
      For K := HS To HE Do
        If Ops[K] = 0 Then Line('  ', B[OB[K]])
        Else If Ops[K] = 2 Then
        Begin
          If HasA Then Line('! ', B[OB[K]]) Else Line('+ ', B[OB[K]]);
        End;
    P := HE + 1;
  End;
  Result := SBText(O);
  If ChangedNear(0) Then ;
End;

{ sortie d'un diff entre deux textes (en-tetes de cvs diff) }
Procedure ShowDiff(Disp, RcsP, R1, R2, OldT, NewT, OldDate, NewDate, NameEcho : AnsiString; OldLbl, NewLbl : AnsiString);
Var A, B : TLines; Body : AnsiString;
Begin
  If OldT = NewT Then Exit;
  A := SplitLF(OldT);
  B := SplitLF(NewT);
  Case DiffFmt Of
    1 : Body := UnifiedDiffBody(A, B, DiffCtx, #10);
    2 : Body := ContextDiff(A, B, DiffCtx);
  Else Body := NormalDiff(A, B);
  End;
  If Body = '' Then Exit;
  DiffFound := True;
  WrLn('Index: ' + Disp);
  WrLn('===================================================================');
  If RcsP <> '' Then WrLn('RCS file: ' + ToSlash(RcsP));
  If R1 <> '' Then WrLn('retrieving revision ' + R1);
  If R2 <> '' Then WrLn('retrieving revision ' + R2);
  If DiffBrief Then
  Begin
    WrLn('Files ' + OldLbl + ' and ' + NewLbl + ' differ');
    Exit;
  End;
  Wr('diff' + DiffOptEcho);
  If R1 <> '' Then Wr(' -r' + R1);
  If R2 <> '' Then Wr(' -r' + R2);
  If NameEcho <> '' Then WrLn(' ' + NameEcho) Else WrLn('');
  If DiffFmt = 1 Then
  Begin
    WrLn('--- ' + OldLbl + #9 + OldDate);
    WrLn('+++ ' + NewLbl + #9 + NewDate);
  End
  Else If DiffFmt = 2 Then
  Begin
    WrLn('*** ' + OldLbl + #9 + OldDate);
    WrLn('--- ' + NewLbl + #9 + NewDate);
  End;
  Wr(Body);
End;

Function RevDateStr(Const R : TRcs; Rev : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := RcsFind(R, Rev);
  If K < 0 Then Result := '' Else Result := DiffDate(RcsDateParse(R.D[K].Date));
End;

{ revision d'une option -r / -D pour un fichier }
Function PickRev(Const F : TFInfo; Tag, Date : AnsiString) : AnsiString;
Var Br : Boolean;
Begin
  If Date <> '' Then Result := RevAtDate(F.R, ParseUserDate(Date), '')
  Else If Tag = 'BASE' Then Result := F.Ent.Rev
  Else Result := ResolveTag(F.R, Tag, Br);
End;

Procedure DoDiff(Var F : TFInfo);
Var R1, R2, T1, T2, Work : AnsiString; HaveR1, HaveR2 : Boolean;
Begin
  HaveR1 := (DiffRev1 <> '') Or (DiffDate1 <> '');
  HaveR2 := (DiffRev2 <> '') Or (DiffDate2 <> '');
  If (Not F.HasEnt) And Not (HaveR1 And F.HasRcs) Then
  Begin
    If F.WorkExists And Not IsIgnored(CurDir, F.Name) Then Msg('I know nothing about ' + F.Disp);
    Exit;
  End;
  If F.HasEnt And (F.Ent.Rev = '0') And Not HaveR1 Then
  Begin
    If DiffNewFiles Then
    Begin
      Work := '';
      FileRead(F.WorkPath, Work);
      ShowDiff(F.Disp, '', '', '', '', Work, '1 Jan 1970 00:00:00 -0000', DiffDate(FileMTime(F.WorkPath)), F.Name, '/dev/null', F.Disp);
    End
    Else Msg(F.Disp + ' is a new entry, no comparison available');
    Exit;
  End;
  If F.HasEnt And (F.Ent.Rev <> '') And (F.Ent.Rev[1] = '-') And Not HaveR1 Then
  Begin
    If DiffNewFiles And F.HasRcs Then
      ShowDiff(F.Disp, F.R.Path, Copy(F.Ent.Rev, 2, 99), '', RcsCheckout(F.R, Copy(F.Ent.Rev, 2, 99), F.Ent.Opts), '',
        RevDateStr(F.R, Copy(F.Ent.Rev, 2, 99)), '1 Jan 1970 00:00:00 -0000', F.Name, F.Disp, '/dev/null')
    Else Msg(F.Disp + ' was removed, no comparison available');
    Exit;
  End;
  If Not F.HasRcs Then Exit;
  If HaveR1 Then R1 := PickRev(F, DiffRev1, DiffDate1) Else R1 := F.Ent.Rev;
  If R1 = '' Then
  Begin
    If Not DiffNewFiles Then
    Begin
      Msg('tag ' + DiffRev1 + DiffDate1 + ' is not in file ' + F.Disp);
      Exit;
    End;
  End;
  If HaveR2 Then
  Begin
    R2 := PickRev(F, DiffRev2, DiffDate2);
    If (R2 = '') And Not DiffNewFiles Then
    Begin
      Msg('tag ' + DiffRev2 + DiffDate2 + ' is not in file ' + F.Disp);
      Exit;
    End;
    If R1 <> '' Then T1 := RcsCheckout(F.R, R1, F.Ent.Opts) Else T1 := '';
    If R2 <> '' Then T2 := RcsCheckout(F.R, R2, F.Ent.Opts) Else T2 := '';
    ShowDiff(F.Disp, F.R.Path, R1, R2, T1, T2, RevDateStr(F.R, R1) + #9 + R1, RevDateStr(F.R, R2) + #9 + R2, '', F.Disp, F.Disp);
    Exit;
  End;
  If Not F.WorkExists Then
  Begin
    Msg('cannot find ' + F.Disp);
    Exit;
  End;
  If (Not HaveR1) And Not F.Modified Then Exit;
  If HaveR1 And Not F.Modified And (F.Ent.Rev <> '') And (RcsFind(F.R, F.Ent.Rev) >= 0) Then
  Begin
    { copie non modifiee : comparaison avec sa revision du depot, comme cvs }
    If R1 <> '' Then T1 := RcsCheckout(F.R, R1, F.Ent.Opts) Else T1 := '';
    ShowDiff(F.Disp, F.R.Path, R1, F.Ent.Rev, T1, RcsCheckout(F.R, F.Ent.Rev, F.Ent.Opts),
      RevDateStr(F.R, R1) + #9 + R1, RevDateStr(F.R, F.Ent.Rev) + #9 + F.Ent.Rev, '', F.Disp, F.Disp);
    Exit;
  End;
  Work := '';
  FileRead(F.WorkPath, Work);
  If R1 <> '' Then T1 := RcsCheckout(F.R, R1, F.Ent.Opts) Else T1 := '';
  ShowDiff(F.Disp, F.R.Path, R1, '', T1, Work, RevDateStr(F.R, R1) + #9 + R1, DiffDate(FileMTime(F.WorkPath)), F.Name, F.Disp, F.Disp);
End;

{ ---- status ---- }

Function StatusName(St : LongInt) : AnsiString;
Begin
  Case St Of
    ST_UPTODATE : Result := 'Up-to-date';
    ST_MODIFIED : Result := 'Locally Modified';
    ST_ADDED : Result := 'Locally Added';
    ST_REMOVED : Result := 'Locally Removed';
    ST_NEEDCO, ST_LOST : Result := 'Needs Checkout';
    ST_NEEDPATCH : Result := 'Needs Patch';
    ST_NEEDMERGE : Result := 'Needs Merge';
    ST_CONFLICT : Result := 'File had conflicts on merge';
    ST_UNKNOWN : Result := 'Unknown';
    ST_GONE, ST_GONEMOD : Result := 'Entry Invalid';
    ST_INWAY : Result := 'Unresolved Conflict';
    ST_ADDEDCONFLICT : Result := 'Unresolved Conflict';
  Else Result := 'Unknown';
  End;
End;

Procedure DoStatus(Var F : TFInfo);
Var K, J : LongInt; S, Rv, StickyT : AnsiString; Br : Boolean;
Begin
  If F.Status = ST_NONE Then Exit;
  If (F.Status = ST_UNKNOWN) And IsIgnored(CurDir, F.Name) Then Exit;
  If F.Status = ST_REMOVEDGONE Then Exit;
  WrLn('===================================================================');
  S := 'File: ';
  If Not F.WorkExists Then S := S + 'no file ';
  WrLn(S + PadRight(F.Name, 17) + #9'Status: ' + StatusName(F.Status));
  WrLn('');
  If Not F.HasEnt Then WrLn('   Working revision:'#9'No entry for ' + F.Name)
  Else If F.Ent.Rev = '0' Then WrLn('   Working revision:'#9'New file!')
  Else
  Begin
    S := F.Ent.Stamp;
    If EntryDateParse(S) >= 0 Then S := LogDate(EntryDateParse(S));
    WrLn('   Working revision:'#9 + F.Ent.Rev + #9 + S);
  End;
  If Not F.HasRcs Then WrLn('   Repository revision:'#9'No revision control file')
  Else
  Begin
    Rv := F.RepoRev;
    If Rv = '' Then Rv := 'No revision control file';
    WrLn('   Repository revision:'#9 + Rv + #9 + ToSlash(F.R.Path));
    K := RcsFind(F.R, F.RepoRev);
    If (K >= 0) And (F.R.D[K].CommitId <> '') Then WrLn('   Commit Identifier:'#9 + F.R.D[K].CommitId);
  End;
  StickyT := '(none)';
  If F.HasEnt And (F.Ent.Tag <> '') And (F.Ent.Tag[1] = 'T') Then
  Begin
    S := Copy(F.Ent.Tag, 2, 999);
    If F.HasRcs And (TagBranch(F.R, S) <> '') Then StickyT := S + ' (branch: ' + TagBranch(F.R, S) + ')'
    Else If F.HasRcs Then StickyT := S + ' (revision: ' + ResolveTag(F.R, S, Br) + ')'
    Else StickyT := S;
  End;
  WrLn('   Sticky Tag:'#9#9 + StickyT);
  If F.HasEnt And (F.Ent.Tag <> '') And (F.Ent.Tag[1] = 'D') Then WrLn('   Sticky Date:'#9#9 + Copy(F.Ent.Tag, 2, 999))
  Else WrLn('   Sticky Date:'#9#9'(none)');
  If F.HasEnt And (F.Ent.Opts <> '') Then WrLn('   Sticky Options:'#9 + F.Ent.Opts)
  Else WrLn('   Sticky Options:'#9'(none)');
  WrLn('');
  If StatVerbose And F.HasRcs Then
  Begin
    If Length(F.R.SymName) = 0 Then WrLn('   Existing Tags:'#10#9'No Tags Exist')
    Else
    Begin
      WrLn('   Existing Tags:');
      For J := 0 To High(F.R.SymName) Do
      Begin
        S := UnMagic(F.R.SymRev[J]);
        If (RevCount(S) Mod 2) = 1 Then S := '(branch: ' + S + ')' Else S := '(revision: ' + S + ')';
        WrLn(#9 + PadRight(F.R.SymName[J], 25) + #9 + S);
      End;
    End;
    WrLn('');
  End;
End;

{ ---- log ---- }

{ la revision Rev est-elle choisie par -r (liste "a:b,c,d:") ? }
Function LogSelected(Const R : TRcs; Rev : AnsiString) : Boolean;
Var Specs : TStrArr; K, P : LongInt; A, B, Sp : AnsiString; Br : Boolean;
  Function Res(T : AnsiString) : AnsiString;
  Begin
    If T = '' Then Result := ''
    Else If IsRevNum(T) Then Result := T
    Else
    Begin
      Result := UnMagic(TagBranch(R, T));
      If Result = '' Then Result := ResolveTag(R, T, Br);
    End;
  End;
  Function SameBranch(X, Y : AnsiString) : Boolean;
  Begin
    Result := RevPrefix(X, RevCount(X) - 1) = RevPrefix(Y, RevCount(Y) - 1);
  End;
Begin
  Result := True;
  If Not LogRevGiven Then
  Begin
    If LogDefBranch Then
    Begin
      If R.Branch <> '' Then Result := RevPrefix(Rev, RevCount(R.Branch)) = R.Branch
      Else Result := RevCount(Rev) = 2;
    End;
    Exit;
  End;
  Result := False;
  If LogRevs = '' Then
  Begin
    { -r seul : derniere revision de la branche par defaut }
    Result := Rev = DefaultHead(R);
    Exit;
  End;
  Specs := SplitStr(LogRevs, ',');
  For K := 0 To High(Specs) Do
  Begin
    Sp := Specs[K];
    P := Pos(':', Sp);
    If P = 0 Then
    Begin
      A := Res(Sp);
      If A = '' Then Continue;
      If (RevCount(A) Mod 2) = 1 Then
      Begin
        If (RevCount(Rev) = RevCount(A) + 1) And (RevPrefix(Rev, RevCount(A)) = A) Then Result := True;
      End
      Else If Rev = A Then Result := True;
    End
    Else
    Begin
      A := Res(Copy(Sp, 1, P - 1));
      B := Copy(Sp, P + 1, Length(Sp));
      If (B <> '') And (B[1] = ':') Then Delete(B, 1, 1);
      B := Res(B);
      If (A = '') And (B = '') Then Continue;
      If A = '' Then A := RevPrefix(B, RevCount(B) - 1) + '.1';
      If B = '' Then
      Begin
        If RevCount(A) <= 2 Then B := R.Head Else B := BranchTip(R, RevPrefix(A, RevCount(A) - 1), False);
      End;
      If SameBranch(Rev, A) And (RevCmp(Rev, A) >= 0) And (RevCmp(Rev, B) <= 0) Then Result := True;
    End;
  End;
End;

Procedure LogOne(Const R : TRcs; Rev : AnsiString);
Var K, A, D : LongInt; S, M : AnsiString;
Begin
  K := RcsFind(R, Rev);
  If K < 0 Then Exit;
  WrLn('----------------------------');
  WrLn('revision ' + Rev);
  S := 'date: ' + LogDate(RcsDateParse(R.D[K].Date)) + ';  author: ' + R.D[K].Author + ';  state: ' + R.D[K].State + ';';
  If RevLines(R, Rev, A, D) Then S := S + '  lines: +' + IStr(A) + ' -' + IStr(D) + ';';
  If R.D[K].CommitId <> '' Then S := S + '  commitid: ' + R.D[K].CommitId + ';';
  WrLn(S);
  If Length(R.D[K].Branches) > 0 Then
  Begin
    S := 'branches:';
    For A := 0 To High(R.D[K].Branches) Do
      S := S + '  ' + RevPrefix(R.D[K].Branches[A], RevCount(R.D[K].Branches[A]) - 1) + ';';
    WrLn(S);
  End;
  M := R.D[K].Log;
  If M = '' Then M := '*** empty log message ***'#10;
  If M[Length(M)] <> #10 Then M := M + #10;
  Wr(M);
End;

{ revisions dans l'ordre de rlog : le tronc, puis les branches }
Procedure LogOrder(Const R : TRcs; Var L : TStrArr);
Var Trunk : TStrArr; Cur : AnsiString; K, J, I : LongInt;
  Procedure AddBranch(First : AnsiString);
  Var Chain : TStrArr; C : AnsiString; Q, Z : LongInt;
  Begin
    SetLength(Chain, 0);
    C := First;
    While C <> '' Do
    Begin
      Q := RcsFind(R, C);
      If Q < 0 Then Break;
      AddStr(Chain, C);
      C := R.D[Q].Next;
    End;
    For Z := High(Chain) DownTo 0 Do AddStr(L, Chain[Z]);
  End;
Begin
  SetLength(L, 0);
  SetLength(Trunk, 0);
  Cur := R.Head;
  While Cur <> '' Do
  Begin
    K := RcsFind(R, Cur);
    If K < 0 Then Break;
    AddStr(Trunk, Cur);
    AddStr(L, Cur);
    Cur := R.D[K].Next;
  End;
  For J := High(Trunk) DownTo 0 Do
  Begin
    K := RcsFind(R, Trunk[J]);
    For I := 0 To High(R.D[K].Branches) Do AddBranch(R.D[K].Branches[I]);
  End;
  { revisions de branches de branches : a la fin }
  For K := 0 To High(R.D) Do
    If IndexStr(L, R.D[K].Num) < 0 Then AddStr(L, R.D[K].Num);
End;

Procedure DoLog(Var F : TFInfo; WorkMode : Boolean);
Var L, Sel : TStrArr; K, J : LongInt; Ok : Boolean; W, St : TStrArr;
Begin
  If Not F.HasRcs Then
  Begin
    If F.HasEnt And (F.Ent.Rev = '0') Then Msg(F.Disp + ' has been added, but not committed')
    Else If F.WorkExists And WorkMode And Not IsIgnored(CurDir, F.Name) Then Msg('nothing known about ' + F.Disp);
    Exit;
  End;
  LogOrder(F.R, L);
  SetLength(Sel, 0);
  W := SplitStr(LogUsers, ',');
  St := SplitStr(LogStates, ',');
  For K := 0 To High(L) Do
  Begin
    Ok := LogSelected(F.R, L[K]);
    J := RcsFind(F.R, L[K]);
    If Ok And (LogUsers <> '') And (IndexStr(W, F.R.D[J].Author) < 0) Then Ok := False;
    If Ok And (LogStates <> '') And (IndexStr(St, F.R.D[J].State) < 0) Then Ok := False;
    If Ok Then AddStr(Sel, L[K]);
  End;
  If LogSuppress And (Length(Sel) = 0) Then Exit;
  WrLn('');
  WrLn('RCS file: ' + ToSlash(F.R.Path));
  If WorkMode Then WrLn('Working file: ' + F.Disp);
  WrLn('head: ' + F.R.Head);
  If F.R.Branch <> '' Then WrLn('branch: ' + F.R.Branch) Else WrLn('branch:');
  If F.R.Strict Then WrLn('locks: strict') Else WrLn('locks:');
  If F.R.Locks <> '' Then
  Begin
    L := SplitWords(F.R.Locks);
    For K := 0 To High(L) Do WrLn(#9 + ReplaceAll(L[K], ':', ': '));
  End;
  WrLn('access list:');
  For K := 0 To High(F.R.Access) Do WrLn(#9 + F.R.Access[K]);
  If Not LogNoTags Then
  Begin
    WrLn('symbolic names:');
    For K := 0 To High(F.R.SymName) Do WrLn(#9 + F.R.SymName[K] + ': ' + F.R.SymRev[K]);
  End;
  WrLn('keyword substitution: ' + KwMode(F.R, ''));
  If LogHeaderOnly Then
  Begin
    WrLn('total revisions: ' + IStr(Length(F.R.D)));
    WrLn('=============================================================================');
    Exit;
  End;
  WrLn('total revisions: ' + IStr(Length(F.R.D)) + ';'#9'selected revisions: ' + IStr(Length(Sel)));
  WrLn('description:');
  Wr(F.R.Desc);
  If Not LogTextOnly Then
    For K := 0 To High(Sel) Do LogOne(F.R, Sel[K]);
  WrLn('=============================================================================');
End;

{ ---- annotate ---- }

Procedure DoAnnotate(Var F : TFInfo);
Var Rev : AnsiString; Path : TStrArr; Cur, Nx : TLines; Who, NWho : TStrArr; MA, MB : TIntArr; K, J, I : LongInt;
    Br : Boolean;
Begin
  If Not F.HasRcs Then Exit;
  If (OptTag <> '') Or (OptDate <> '') Then Rev := PickRev(F, OptTag, OptDate)
  Else Rev := DefaultHead(F.R);
  If (Rev = '') And OptForceHead Then Rev := DefaultHead(F.R);
  If (Rev = '') Or RevIsDead(F.R, Rev) Then Exit;
  If KwMode(F.R, F.Ent.Opts) = 'b' Then
  Begin
    Msg('skipping binary file -kb ' + Bq(F.Disp));
    Exit;
  End;
  FlushOut;
  ErrLn('');
  ErrLn('Annotations for ' + F.Disp);
  ErrLn('***************');
  Path := RevPath(F.R, Rev);
  SetLength(Cur, 0);
  SetLength(Who, 0);
  For K := 0 To High(Path) Do
  Begin
    Nx := SplitLF(RcsText(F.R, Path[K]));
    SetLength(NWho, Length(Nx));
    DiffMatch(Cur, Nx, MA, MB);
    For J := 0 To High(Nx) Do
      If MB[J] >= 0 Then NWho[J] := Who[MB[J]] Else NWho[J] := Path[K];
    Cur := Nx;
    Who := Copy(NWho, 0, Length(NWho));
  End;
  For J := 0 To High(Cur) Do
  Begin
    I := RcsFind(F.R, Who[J]);
    Wr(PadRight(Who[J], 12) + ' (' + PadRight(Copy(F.R.D[I].Author, 1, 8), 8) + ' ' +
      AnnDate(RcsDateParse(F.R.D[I].Date)) + '): ' + Cur[J]);
    If Not HasEol(Cur[J]) Then Wr(#10);
  End;
  Br := False;
  If Br Then ;
End;

{ ---- tag ---- }

Var
  TagChecking : Boolean;
  TagErrors : LongInt;

Procedure ValTag(Name : AnsiString);
Var P, D : AnsiString;
Begin
  If (Not IsLocal) Or OptNoAct Then Exit;
  P := PathJoin(PathJoin(RootDir, 'CVSROOT'), 'val-tags');
  D := '';
  FileRead(P, D);
  If Pos(#10 + Name + ' y'#10, #10 + D) > 0 Then Exit;
  FileWrite(P, D + Name + ' y'#10);
End;

{ pose, deplace ou retire l'etiquette TagName sur la revision Rev }
Function TagRcs(Var R : TRcs; Rev, Disp : AnsiString; Quiet : Boolean) : Boolean;
Var K : LongInt; NewV, Old, Kind : AnsiString;
Begin
  Result := False;
  If TagDelete Then
  Begin
    If SymFind(R, TagName) < 0 Then Exit;
    SymDel(R, TagName);
    RcsSave(R);
    If Not Quiet Then WrLn('D ' + Disp);
    Result := True;
    Exit;
  End;
  K := SymFind(R, TagName);
  If TagBranchF Then
  Begin
    If K >= 0 Then
    Begin
      Old := UnMagic(R.SymRev[K]);
      If (RevCount(Old) Mod 2 = 1) And (RevPrefix(Old, RevCount(Old) - 1) = Rev) Then Exit;
    End;
    NewV := NewBranchNum(R, Rev);
  End
  Else NewV := Rev;
  If K >= 0 Then
  Begin
    Old := R.SymRev[K];
    If Old = NewV Then Exit;
    If Not TagMove Then
    Begin
      If (RevCount(UnMagic(Old)) Mod 2) = 1 Then Kind := 'branch ' Else Kind := 'version ';
      If TagBranchF Then NewV := 'branch ' + UnMagic(NewV) Else NewV := 'version ' + NewV;
      WrLn('W ' + Disp + ' : ' + TagName + ' already exists on ' + Kind + UnMagic(Old) + ' : NOT MOVING tag to ' + NewV);
      Exit;
    End;
  End;
  SymSet(R, TagName, NewV);
  RcsSave(R);
  If Not Quiet Then WrLn('T ' + Disp);
  Result := True;
End;

Procedure DoTag(Var F : TFInfo);
Var Rev : AnsiString;
Begin
  If TagChecking Then
  Begin
    If F.Status In [ST_MODIFIED, ST_ADDED, ST_REMOVED, ST_CONFLICT, ST_NEEDMERGE] Then
    Begin
      Msg(F.Disp + ' is locally modified');
      Inc(TagErrors);
    End;
    Exit;
  End;
  If Not F.HasEnt Then Exit;
  If F.Ent.Rev = '0' Then
  Begin
    Msg('couldn''t tag added but un-commited file ' + Bq(F.Disp));
    Exit;
  End;
  If (F.Ent.Rev <> '') And (F.Ent.Rev[1] = '-') Then
  Begin
    Msg('skipping removed but un-commited file ' + Bq(F.Disp));
    Exit;
  End;
  If Not F.HasRcs Then Exit;
  If (OptTag <> '') Or (OptDate <> '') Then Rev := PickRev(F, OptTag, OptDate) Else Rev := F.Ent.Rev;
  If (Rev = '') And OptForceHead Then Rev := DefaultHead(F.R);
  If Rev = '' Then Exit;
  TagRcs(F.R, Rev, F.Disp, False);
End;

{ ---- update ---- }

Procedure DoUpdate(Var F : TFInfo);
Var Text, Work, Base, Merged, Bak : AnsiString; K : LongInt;
  Procedure Checkout(Letter : AnsiString);
  Begin
    Text := RcsCheckout(F.R, F.RepoRev, F.Ent.Opts);
    If OptKOpt <> '' Then Text := KwExpand(F.R, RcsText(F.R, F.RepoRev), F.RepoRev, OptKOpt);
    WriteWork(F.WorkPath, Text);
    SetEntry(F, F.RepoRev, '');
    WrLn(Letter + ' ' + F.Disp);
  End;
Begin
  If OptPipe Then
  Begin
    If (F.RepoRev = '') Or Not F.HasRcs Then Exit;
    FlushOut;
    ErrLn('===================================================================');
    ErrLn('Checking out ' + F.Disp);
    ErrLn('RCS:  ' + ToSlash(F.R.Path));
    ErrLn('VERS: ' + F.RepoRev);
    ErrLn('***************');
    Wr(RcsCheckout(F.R, F.RepoRev, F.Ent.Opts));
    FlushOut;
    Exit;
  End;
  Case F.Status Of
    ST_UPTODATE :
      If F.HasEnt And ((F.Ent.Tag <> StickyOf(F)) Or ((OptKOpt <> '') And (F.Ent.Opts <> '-k' + OptKOpt))) Then
      Begin
        If OptKOpt <> '' Then Checkout('U')
        Else SetEntry(F, F.RepoRev, F.Ent.Stamp);
      End;
    ST_NEEDCO, ST_NEEDPATCH : Checkout('U');
    ST_LOST :
      Begin
        Msg('warning: ' + Bq(F.Disp) + ' was lost');
        Checkout('U');
      End;
    ST_MODIFIED :
      If OptOverwrite Then
      Begin
        Bak := '.#' + F.Name + '.' + F.Ent.Rev;
        If Not OptNoAct Then CopyFile(F.WorkPath, PathJoin(CurDir, Bak));
        WrLn('(Locally modified ' + F.Name + ' moved to ' + Bak + ')');
        Checkout('U');
      End
      Else
      Begin
        If F.HasEnt And (F.Ent.Tag <> StickyOf(F)) Then SetEntry(F, F.Ent.Rev, F.Ent.Stamp);
        WrLn('M ' + F.Disp);
      End;
    ST_NEEDMERGE :
      If OptOverwrite Then
      Begin
        Bak := '.#' + F.Name + '.' + F.Ent.Rev;
        If Not OptNoAct Then CopyFile(F.WorkPath, PathJoin(CurDir, Bak));
        WrLn('(Locally modified ' + F.Name + ' moved to ' + Bak + ')');
        Checkout('U');
      End
      Else
      Begin
        Work := '';
        FileRead(F.WorkPath, Work);
        Base := RcsCheckout(F.R, F.Ent.Rev, F.Ent.Opts);
        Text := RcsCheckout(F.R, F.RepoRev, F.Ent.Opts);
        WrLn('RCS file: ' + ToSlash(F.R.Path));
        WrLn('retrieving revision ' + F.Ent.Rev);
        WrLn('retrieving revision ' + F.RepoRev);
        Merged := Merge3(Base, Work, Text, F.Name, F.Ent.Rev, F.RepoRev, False);
        If Merged = Text Then
        Begin
          WrLn(F.Disp + ' already contains the differences between ' + F.Ent.Rev + ' and ' + F.RepoRev);
          WriteWork(F.WorkPath, Text);
          SetEntry(F, F.RepoRev, '');
          Exit;
        End;
        WrLn('Merging differences between ' + F.Ent.Rev + ' and ' + F.RepoRev + ' into ' + F.Name);
        Bak := '.#' + F.Name + '.' + F.Ent.Rev;
        If Not OptNoAct Then FileWrite(PathJoin(CurDir, Bak), Work);
        WriteWork(F.WorkPath, Merged);
        If M3Conflicts > 0 Then
        Begin
          FlushOut;
          ErrLn('rcsmerge: warning: conflicts during merge');
          Msg('conflicts found in ' + F.Disp);
          SetEntry(F, F.RepoRev, 'Result of merge+' + EntryDate(FileMTime(F.WorkPath)));
          WrLn('C ' + F.Disp);
        End
        Else
        Begin
          SetEntry(F, F.RepoRev, 'Result of merge');
          WrLn('M ' + F.Disp);
        End;
      End;
    ST_CONFLICT : WrLn('C ' + F.Disp);
    ST_ADDED : WrLn('A ' + F.Disp);
    ST_REMOVED : WrLn('R ' + F.Disp);
    ST_UNKNOWN : If Not IsIgnored(CurDir, F.Name) Then WrLn('? ' + F.Disp);
    ST_INWAY :
      Begin
        Msg('move away ' + Bq(F.Disp) + '; it is in the way');
        WrLn('C ' + F.Disp);
      End;
    ST_ADDEDCONFLICT :
      Begin
        Msg('conflict: ' + Bq(F.Disp) + ' created independently by second party');
        WrLn('C ' + F.Disp);
      End;
    ST_GONE :
      Begin
        If (F.Tag <> '') And F.HasRcs Then Msg(Bq(F.Disp) + ' is no longer in the repository')
        Else Msg(Bq(F.Disp) + ' is no longer in the repository');
        If Not OptNoAct Then RemoveFile(F.WorkPath);
        EntDel(CurEnt, F.Name);
        CurEntDirty := True;
      End;
    ST_GONEMOD :
      Begin
        Msg('conflict: ' + Bq(F.Disp) + ' is modified but no longer in the repository');
        WrLn('C ' + F.Disp);
      End;
    ST_NEWBORNGONE :
      Begin
        Msg('warning: new-born ' + Bq(F.Disp) + ' has disappeared');
        EntDel(CurEnt, F.Name);
        CurEntDirty := True;
      End;
    ST_REMOVEDGONE :
      Begin
        If F.HasEnt Then
        Begin
          EntDel(CurEnt, F.Name);
          CurEntDirty := True;
        End;
      End;
  End;
  K := 0;
  If K = 1 Then ;
End;

{ ---- add ---- }

Procedure DoAdd(Var F : TFInfo);
Var E : TEntry; Rev, T : AnsiString;
Begin
  If F.HasEnt And (F.Ent.Rev <> '') And (F.Ent.Rev[1] = '-') Then
  Begin
    Rev := Copy(F.Ent.Rev, 2, 99);
    If Not F.WorkExists And F.HasRcs Then
    Begin
      T := RcsCheckout(F.R, Rev, F.Ent.Opts);
      WriteWork(F.WorkPath, T);
      WrLn('U ' + F.Disp);
    End;
    SetEntry(F, Rev, '');
    Msg(Bq(F.Disp) + ', version ' + Rev + ', resurrected');
    Exit;
  End;
  If F.HasEnt Then
  Begin
    If F.Ent.Rev = '0' Then Msg(Bq(F.Disp) + ' has already been entered')
    Else Msg(Bq(F.Disp) + ' already exists, with version number ' + F.Ent.Rev);
    Exit;
  End;
  If Not F.WorkExists Then
  Begin
    Msg('nothing known about ' + Bq(F.Disp));
    Inc(ErrCount);
    Exit;
  End;
  If F.HasRcs And (F.RepoRev <> '') Then
  Begin
    Msg(Bq(F.Disp) + ' added independently by second party');
    Inc(ErrCount);
    Exit;
  End;
  If F.HasRcs And (Length(F.R.D) > 0) Then
    Msg('Re-adding file ' + Bq(F.Disp) + ' after dead revision ' + DefaultHead(F.R) + '.');
  E.Name := F.Name;
  E.Rev := '0';
  E.Stamp := 'dummy timestamp';
  If OptKOpt <> '' Then E.Opts := '-k' + OptKOpt Else E.Opts := '';
  E.Tag := StickyOf(F);
  E.IsDir := False;
  EntPut(CurEnt, E);
  CurEntDirty := True;
  Msg('scheduling file ' + Bq(F.Disp) + ' for addition');
  Inc(AddCount);
End;

{ ---- remove ---- }

Var
  RmExplicit : Boolean;

Procedure DoRemove(Var F : TFInfo);
Var E : TEntry;
Begin
  If Not F.HasEnt Then
  Begin
    If RmExplicit Then Msg('nothing known about ' + Bq(F.Disp));
    Exit;
  End;
  If F.Ent.Rev = '0' Then
  Begin
    If F.WorkExists And Not RmForce Then
    Begin
      Msg('file ' + Bq(F.Disp) + ' still in working directory');
      Inc(RmExist);
      Exit;
    End;
    If F.WorkExists And Not OptNoAct Then RemoveFile(F.WorkPath);
    EntDel(CurEnt, F.Name);
    CurEntDirty := True;
    Msg('removed ' + Bq(F.Disp));
    Exit;
  End;
  If (F.Ent.Rev <> '') And (F.Ent.Rev[1] = '-') Then
  Begin
    Msg('file ' + Bq(F.Disp) + ' already scheduled for removal');
    Exit;
  End;
  If F.WorkExists Then
  Begin
    If Not RmForce Then
    Begin
      If RmExplicit Then Msg('file ' + Bq(F.Disp) + ' still in working directory');
      Inc(RmExist);
      Exit;
    End;
    If Not OptNoAct Then RemoveFile(F.WorkPath);
  End;
  E := F.Ent;
  E.Rev := '-' + F.Ent.Rev;
  EntPut(CurEnt, E);
  CurEntDirty := True;
  Msg('scheduling ' + Bq(F.Disp) + ' for removal');
  Inc(RmCount);
End;

{ ---- commit : verification ---- }

Procedure DoCommitCheck(Var F : TFInfo);
Var T : AnsiString; K : LongInt;
Begin
  Case F.Status Of
    ST_MODIFIED, ST_ADDED, ST_REMOVED, ST_CONFLICT : ;
    ST_UPTODATE : If Not CommitForce Then Exit;
    ST_NEEDMERGE :
      Begin
        Msg('Up-to-date check failed for ' + Bq(F.Disp));
        CommitErr := True;
        Exit;
      End;
    ST_NEEDPATCH, ST_GONEMOD, ST_ADDEDCONFLICT :
      Begin
        If (F.Status = ST_NEEDPATCH) And Not CommitForce Then Exit;
        Msg('Up-to-date check failed for ' + Bq(F.Disp));
        CommitErr := True;
        Exit;
      End;
  Else Exit;
  End;
  If F.Status = ST_CONFLICT Then
  Begin
    T := Copy(F.Ent.Stamp, 17, 99);
    If T = EntryDate(FileMTime(F.WorkPath)) Then
    Begin
      Msg('file ' + Bq(F.Disp) + ' had a conflict and has not been modified');
      CommitErr := True;
      Exit;
    End;
    Msg('warning: file ' + Bq(F.Disp) + ' seems to still contain conflict indicators');
  End;
  { etiquette collante qui n'est pas une branche }
  If (F.Tag <> '') And (F.Tag <> 'HEAD') And F.HasRcs And (TagBranch(F.R, F.Tag) = '') And (F.Status <> ST_ADDED) Then
  Begin
    Msg('sticky tag ' + Bq(F.Tag) + ' for file ' + Bq(F.Disp) + ' is not a branch');
    CommitErr := True;
    Exit;
  End;
  If F.Date <> '' Then
  Begin
    Msg('cannot commit with sticky date for file ' + Bq(F.Disp));
    CommitErr := True;
    Exit;
  End;
  K := Length(CommitList);
  AddStr(CommitList, CurDir + #9 + CurDisp + #9 + F.Name);
  If K < 0 Then ;
End;

{ ---- commit : ecriture d'une revision ---- }

Procedure DoCommitFile(Var F : TFInfo);
Var Work, Br, NewRev, Prev, Dt, Au, Ci, P, Text, Lg, Attic : AnsiString; R : TRcs; New_, WasDead : Boolean;
Begin
  Dt := RcsDateOf(NowUnix);
  Au := UserName;
  Ci := NewCommitId;
  Lg := CommitMsg;
  Br := '';
  If (F.Tag <> '') And (F.Tag <> 'HEAD') And F.HasRcs Then Br := TagBranch(F.R, F.Tag);
  Work := '';
  If F.Status <> ST_REMOVED Then FileRead(F.WorkPath, Work);
  P := PathJoin(CurRepoDir, F.Name + ',v');
  New_ := Not F.HasRcs;
  If New_ Then
  Begin
    RcsInit(R, P);
    If OptKOpt <> '' Then R.Expand := OptKOpt
    Else If (F.Ent.Opts <> '') Then R.Expand := Copy(F.Ent.Opts, 3, 9);
    If (R.Expand = 'kv') Then R.Expand := '';
    If (F.Tag <> '') And (F.Tag <> 'HEAD') Then
    Begin
      { fichier ajoute sur une branche : 1.1 mort sur le tronc, puis la branche }
      RcsAddTrunk(R, '', 'file ' + F.Name + ' was initially added on branch ' + F.Tag + '.'#10, Au, Dt, Ci, 'dead');
      Br := NewBranchNum(R, '1.1');
      SymSet(R, F.Tag, Br);
      Br := UnMagic(Br);
      NewRev := RcsAddBranch(R, Br, Work, Lg, Au, Dt, Ci, 'Exp');
    End
    Else NewRev := RcsAddTrunk(R, Work, Lg, Au, Dt, Ci, 'Exp');
    If Not OptNoAct Then MakeDirs(CurRepoDir);
    R.Path := P;
    If Not RcsSave(R) Then Die('could not create ' + ToSlash(P));
    WrLn(ToSlash(P) + '  <--  ' + F.Disp);
    WrLn('initial revision: ' + NewRev);
    History('A', CurRepos, NewRev, F.Name);
  End
  Else
  Begin
    R := F.R;
    WasDead := (F.Status = ST_ADDED);
    If WasDead Then Prev := DefaultHead(R)
    Else Prev := F.Ent.Rev;
    If F.Status = ST_REMOVED Then
    Begin
      Prev := Copy(F.Ent.Rev, 2, 99);
      Work := RcsText(R, Prev);
    End;
    If Br <> '' Then
    Begin
      Text := Work;
      If F.Status = ST_REMOVED Then NewRev := RcsAddBranch(R, Br, Text, Lg, Au, Dt, Ci, 'dead')
      Else NewRev := RcsAddBranch(R, Br, Text, Lg, Au, Dt, Ci, 'Exp');
      Prev := RevPrev(R, NewRev);
    End
    Else
    Begin
      If R.Branch <> '' Then Prev := R.Head;
      If F.Status = ST_REMOVED Then NewRev := RcsAddTrunk(R, Work, Lg, Au, Dt, Ci, 'dead')
      Else NewRev := RcsAddTrunk(R, Work, Lg, Au, Dt, Ci, 'Exp');
      Prev := RevPrev(R, NewRev);
    End;
    { Attic : un fichier mort sur le tronc y va, un fichier ressuscite en sort }
    Attic := PathJoin(PathJoin(CurRepoDir, 'Attic'), F.Name + ',v');
    If (Br = '') And (F.Status = ST_REMOVED) Then
    Begin
      If Not OptNoAct Then
      Begin
        MakeDirs(PathJoin(CurRepoDir, 'Attic'));
        RemoveFile(R.Path);
      End;
      R.Path := Attic;
    End
    Else If (Br = '') And (ToSlash(R.Path) = ToSlash(Attic)) Then
    Begin
      If Not OptNoAct Then RemoveFile(R.Path);
      R.Path := P;
    End;
    If Not RcsSave(R) Then Die('could not write ' + ToSlash(R.Path));
    WrLn(ToSlash(R.Path) + '  <--  ' + F.Disp);
    If F.Status = ST_REMOVED Then
    Begin
      WrLn('new revision: delete; previous revision: ' + Prev);
      History('R', CurRepos, NewRev, F.Name);
    End
    Else
    Begin
      WrLn('new revision: ' + NewRev + '; previous revision: ' + Prev);
      History('M', CurRepos, NewRev, F.Name);
    End;
  End;
  { copie de travail }
  If F.Status = ST_REMOVED Then
  Begin
    EntDel(CurEnt, F.Name);
    CurEntDirty := True;
    Exit;
  End;
  F.R := R;
  F.HasRcs := True;
  Text := RcsCheckout(R, NewRev, F.Ent.Opts);
  If Text <> Work Then WriteWork(F.WorkPath, Text);
  SetEntry(F, NewRev, '');
End;

{ ---- parcours des repertoires de travail ---- }

Procedure FileAction(Var F : TFInfo);
Begin
  Case CurCmd Of
    CM_UPDATE : DoUpdate(F);
    CM_STATUS : DoStatus(F);
    CM_COMMIT : DoCommitCheck(F);
    CM_DIFF : DoDiff(F);
    CM_LOG : DoLog(F, True);
    CM_ANNOTATE : DoAnnotate(F);
    CM_TAG : DoTag(F);
    CM_ADD : DoAdd(F);
    CM_REMOVE : DoRemove(F);
  End;
End;

Function DirVerb : AnsiString;
Begin
  Case CurCmd Of
    CM_UPDATE : Result := 'Updating';
    CM_STATUS, CM_COMMIT : Result := 'Examining';
    CM_DIFF : Result := 'Diffing';
    CM_LOG : Result := 'Logging';
    CM_TAG : If TagChecking Then Result := '' Else Result := 'Tagging';
    CM_REMOVE : Result := 'Removing';
  Else Result := '';
  End;
End;

Function WalkDir(Dir, Disp : AnsiString; Const Only : TStrArr; Recurse : Boolean) : Boolean;
Var Names, Subs, L, Unknown : TStrArr; K : LongInt; F : TFInfo; V, Sub, SubDir, SubDisp, MyRepos, MyTag : AnsiString;
    E : TEntry; Es : TEntries; Empty : Boolean;
Begin
  Result := False;
  If Not EnterDir(Dir, Disp) Then Exit;
  Result := True;
  If Length(Only) = 0 Then
  Begin
    V := DirVerb;
    If V <> '' Then Note(V + ' ' + DirDisp);
  End;
  { noms a examiner }
  If Length(Only) > 0 Then Names := Copy(Only, 0, Length(Only))
  Else
  Begin
    SetLength(Names, 0);
    For K := 0 To High(CurEnt) Do
      If Not CurEnt[K].IsDir Then AddUnique(Names, CurEnt[K].Name);
    If CurCmd = CM_LOG Then
    Begin
      L := RepoFiles(CurRepoDir, True);
      For K := 0 To High(L) Do AddUnique(Names, L[K]);
    End;
    If CurCmd In [CM_UPDATE, CM_STATUS] Then
    Begin
      L := RepoFiles(CurRepoDir, (OptTag <> '') Or (OptDate <> '') Or (CurDirTag <> ''));
      If CurCmd = CM_UPDATE Then
        For K := 0 To High(L) Do AddUnique(Names, L[K]);
      L := LocalFiles(Dir);
      For K := 0 To High(L) Do
        If EntFind(CurEnt, L[K]) < 0 Then AddUnique(Names, L[K]);
    End;
    SortStrArr(Names, False);
  End;
  For K := 0 To High(Names) Do
  Begin
    Classify(Names[K], F, True);
    FileAction(F);
  End;
  MyRepos := CurRepos;
  MyTag := CurDirTag;
  If (CurCmd = CM_UPDATE) And (OptClear Or (OptTag <> '') Or (OptDate <> '')) And Not OptPipe Then
  Begin
    If OptClear Then MyTag := ''
    Else If OptDate <> '' Then MyTag := 'D' + OptDate
    Else MyTag := 'T' + OptTag;
    If (MyTag <> CurDirTag) And Not OptNoAct Then
    Begin
      If MyTag = '' Then RemoveFile(AdmPath(Dir, 'Tag'))
      Else FileWrite(AdmPath(Dir, 'Tag'), MyTag + AdmEol);
    End;
  End;
  { repertoires inconnus }
  SetLength(Subs, 0);
  SetLength(Unknown, 0);
  If Length(Only) = 0 Then
  Begin
    L := LocalDirs(Dir);
    For K := 0 To High(L) Do
      If IsWorkDir(PathJoin(Dir, L[K])) Then AddUnique(Subs, L[K])
      Else If (CurCmd = CM_UPDATE) And Not OptPipe Then
      Begin
        If OptCreateDirs And DirExists(PathJoin(RepoPath(JoinDisp(MyRepos, L[K])), '')) Then AddUnique(Subs, L[K])
        Else If Not IsIgnored(Dir, L[K]) Then AddStr(Unknown, L[K]);
      End;
    For K := 0 To High(CurEnt) Do
      If CurEnt[K].IsDir And DirExists(PathJoin(Dir, CurEnt[K].Name)) Then AddUnique(Subs, CurEnt[K].Name);
    If (CurCmd = CM_UPDATE) And OptCreateDirs And Not OptPipe Then
    Begin
      L := RepoSubdirs(CurRepoDir, MyRepos = '');
      For K := 0 To High(L) Do AddUnique(Subs, L[K]);
    End;
  End;
  For K := 0 To High(Unknown) Do WrLn('? ' + JoinDisp(Disp, Unknown[K]));
  LeaveDir;
  If Not Recurse Then Exit;
  SortStrArr(Subs, False);
  For K := 0 To High(Subs) Do
  Begin
    Sub := Subs[K];
    SubDir := PathJoin(Dir, Sub);
    SubDisp := JoinDisp(Disp, Sub);
    If Not IsWorkDir(SubDir) Then
    Begin
      { nouveau repertoire du depot (update -d, checkout) }
      If OptNoAct Then
      Begin
        Continue;
      End;
      MakeDirs(SubDir);
      WriteAdmin(SubDir, JoinDisp(MyRepos, Sub), MyTag);
      Es := ReadEntries(Dir);
      E.Name := Sub; E.Rev := ''; E.Stamp := ''; E.Opts := ''; E.Tag := ''; E.IsDir := True;
      EntPut(Es, E);
      WriteEntries(Dir, Es);
    End
    Else If (CurCmd = CM_UPDATE) And Not OptPipe And (MyTag <> ReadAdmFile(SubDir, 'Tag')) And
      (OptClear Or (OptTag <> '') Or (OptDate <> '')) Then ;
    SetLength(L, 0);
    WalkDir(SubDir, SubDisp, L, True);
    { -P : retire les repertoires vides }
    If (CurCmd = CM_UPDATE) And OptPrune And Not OptPipe And Not OptNoAct Then
    Begin
      Es := ReadEntries(SubDir);
      Empty := Length(Es) = 0;
      If Empty And (Length(LocalFiles(SubDir)) = 0) And (Length(LocalDirs(SubDir)) = 0) Then
      Begin
        RemoveTree(SubDir);
        Es := ReadEntries(Dir);
        EntDel(Es, Sub);
        WriteEntries(Dir, Es);
      End;
    End;
  End;
End;

{ traite les arguments (fichiers et repertoires) de la commande en cours }
Procedure WalkArgs;
Var K, J : LongInt; A, D, N, Disp : AnsiString; Only : TStrArr;
Begin
  SetLength(Only, 0);
  If Length(ArgFiles) = 0 Then
  Begin
    If Not WalkDir('.', '', Only, Not OptLocal) Then
    Begin
      Msg('in directory .:');
      Die('there is no version here; do ''cvs checkout'' first');
    End;
    Exit;
  End;
  K := 0;
  While K <= High(ArgFiles) Do
  Begin
    A := ArgFiles[K];
    While (Length(A) > 1) And IsSep(A[Length(A)]) Do SetLength(A, Length(A) - 1);
    If DirExists(A) And IsWorkDir(A) Then
    Begin
      SetLength(Only, 0);
      Disp := ToSlash(A);
      If (Disp = '.') Then Disp := '';
      WalkDir(ToNative(A), Disp, Only, Not OptLocal);
      Inc(K);
      Continue;
    End;
    If DirExists(A) And (CurCmd = CM_ADD) Then
    Begin
      Inc(K);
      Continue;
    End;
    D := DirName(ToNative(A));
    If (Pos('/', A) = 0) And (Pos('\', A) = 0) Then D := '.';
    N := BaseName(A);
    SetLength(Only, 0);
    AddStr(Only, N);
    J := K + 1;
    While (J <= High(ArgFiles)) And Not DirExists(ArgFiles[J]) And
      (((Pos('/', ArgFiles[J]) = 0) And (Pos('\', ArgFiles[J]) = 0) And (D = '.')) Or
       ((D <> '.') And (DirName(ToNative(ArgFiles[J])) = D))) Do
    Begin
      AddStr(Only, BaseName(ArgFiles[J]));
      Inc(J);
    End;
    Disp := ToSlash(D);
    If Disp = '.' Then Disp := '';
    If Not WalkDir(D, Disp, Only, False) Then
    Begin
      Msg('in directory ' + ToSlash(D) + ':');
      Die('there is no version here; do ''cvs checkout'' first');
    End;
    K := J;
  End;
End;

{ ==================================================================== }
{ Partie 12 - Options et sous-commandes                                  }
{ ==================================================================== }

Var
  CmdArgs : TStrArr;
  ArgPos : LongInt;
  OptL, OptV : TStrArr;

Procedure CmdHelp(C : AnsiString); Forward;

{ options de la sous-commande (comme getopt, Spec : "ABd:f" ) }
Procedure GetOpts(Spec : AnsiString);
Var A : AnsiString; I, P : LongInt; C : Char;
Begin
  SetLength(OptL, 0);
  SetLength(OptV, 0);
  SetLength(ArgFiles, 0);
  While ArgPos <= High(CmdArgs) Do
  Begin
    A := CmdArgs[ArgPos];
    If (A = '--help') Or (A = '/?') Or (A = '-?') Then
    Begin
      CmdHelp(CmdName);
      FlushOut;
      Halt(0);
    End;
    If A = '--' Then
    Begin
      Inc(ArgPos);
      Break;
    End;
    If (Length(A) < 2) Or (A[1] <> '-') Then Break;
    I := 2;
    While I <= Length(A) Do
    Begin
      C := A[I];
      P := Pos(C, Spec);
      If (P = 0) Or (C = ':') Then
      Begin
        ErrLn('cvs ' + CmdName + ': invalid option -- ''' + C + '''');
        CmdHelp(CmdName);
        FlushOut;
        Halt(1);
      End;
      If (P < Length(Spec)) And (Spec[P + 1] = ':') Then
      Begin
        AddStr(OptL, C);
        If I < Length(A) Then AddStr(OptV, Copy(A, I + 1, Length(A)))
        Else
        Begin
          Inc(ArgPos);
          If ArgPos > High(CmdArgs) Then
          Begin
            ErrLn('cvs ' + CmdName + ': option requires an argument -- ''' + C + '''');
            CmdHelp(CmdName);
            FlushOut;
            Halt(1);
          End;
          AddStr(OptV, CmdArgs[ArgPos]);
        End;
        Break;
      End;
      AddStr(OptL, C);
      AddStr(OptV, '');
      Inc(I);
    End;
    Inc(ArgPos);
  End;
  While ArgPos <= High(CmdArgs) Do
  Begin
    AddStr(ArgFiles, CmdArgs[ArgPos]);
    Inc(ArgPos);
  End;
End;

Function HasOpt(C : Char) : Boolean;
Begin
  Result := IndexStr(OptL, C) >= 0;
End;

Function OptVal(C : Char) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(OptL) Do If OptL[K] = C Then Result := OptV[K];
End;

Function OptVals(C : Char) : TStrArr;
Var K : LongInt;
Begin
  SetLength(Result, 0);
  For K := 0 To High(OptL) Do If OptL[K] = C Then AddStr(Result, OptV[K]);
End;

{ racine du depot : -d, sinon CVS/Root du repertoire courant, sinon CVSROOT }
Procedure NeedRoot;
Var S : AnsiString;
Begin
  If RootFromOpt Then Exit;
  S := '';
  If IsWorkDir('.') Then S := ReadAdmFile('.', 'Root');
  If S = '' Then S := GetEnvVar('CVSROOT');
  If S = '' Then
  Begin
    ErrLn('cvs ' + CmdName + ': No CVSROOT specified!  Please use the `-d'' option');
    Die('or set the CVSROOT environment variable.');
  End;
  If Not ParseRoot(S) Then Die('Bad CVSROOT: `' + S + '''.');
End;

Procedure NeedLocalRepo;
Begin
  If Not DirExists(PathJoin(RootDir, 'CVSROOT')) Then
  Begin
    If DirExists(RootDir) Then Die(ToSlash(RootDir) + '/CVSROOT: No such file or directory')
    Else Die(ToSlash(RootDir) + ': No such file or directory');
  End;
End;

Procedure CommonFileOpts;
Begin
  OptLocal := HasOpt('l') And Not HasOpt('R');
  OptTag := OptVal('r');
  OptDate := OptVal('D');
  OptForceHead := HasOpt('f');
  OptKOpt := OptVal('k');
End;

{ ---- message de validation (editeur) ---- }

Function EditorName : AnsiString;
Begin
  Result := GetEnvVar('CVSEDITOR');
  If Result = '' Then Result := GetEnvVar('EDITOR');
  If Result = '' Then Result := GetEnvVar('VISUAL');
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

Function EditMessage(Const Files : TStrArr) : AnsiString;
Var T, Ed, D : AnsiString; L : TStrArr; K : LongInt; B : TSBuf; A : TStrArr;
Begin
  T := PathJoin(TempDir, 'cvs' + IStr(ProcessId) + '.tmp');
  SBInit(B);
  SBAdd(B, #10'CVS: ----------------------------------------------------------------------'#10);
  SBAdd(B, 'CVS: Enter Log.  Lines beginning with `CVS:'' are removed automatically'#10'CVS: '#10);
  SBAdd(B, 'CVS: Committing in .'#10'CVS: '#10'CVS: Files:'#10);
  For K := 0 To High(Files) Do SBAdd(B, 'CVS: '#9 + Files[K] + #10);
  SBAdd(B, 'CVS: ----------------------------------------------------------------------'#10);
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
    If Not StartsWith(L[K], 'CVS:') Then SBAdd(B, L[K] + #10);
  Result := TrimS(SBText(B));
End;

Function NormalizeLog(M : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(M, #13, '');
  If Result = '' Then Result := '*** empty log message ***';
  If Result[Length(Result)] <> #10 Then Result := Result + #10;
End;

{ ---- modules ---- }

Function ModuleLookup(Name : AnsiString; Var Path, Dest : AnsiString; Var Alias : TStrArr) : Boolean;
Var D, Line : AnsiString; L, W : TStrArr; K, I : LongInt;
Begin
  Result := False;
  SetLength(Alias, 0);
  Path := ''; Dest := '';
  If Not FileRead(PathJoin(PathJoin(RootDir, 'CVSROOT'), 'modules'), D) Then Exit;
  D := ReplaceAll(ReplaceAll(D, #13, ''), '\'#10, ' ');
  L := SplitStr(D, #10);
  For K := 0 To High(L) Do
  Begin
    Line := TrimS(L[K]);
    If (Line = '') Or (Line[1] = '#') Then Continue;
    W := SplitWords(Line);
    If W[0] <> Name Then Continue;
    I := 1;
    While (I <= High(W)) And (W[I] <> '') And (W[I][1] = '-') Do
    Begin
      If W[I] = '-a' Then
      Begin
        For I := I + 1 To High(W) Do AddStr(Alias, W[I]);
        Result := True;
        Exit;
      End;
      If (W[I] = '-d') And (I < High(W)) Then
      Begin
        Dest := W[I + 1];
        Inc(I);
      End
      Else If (W[I] = '-o') Or (W[I] = '-e') Or (W[I] = '-i') Or (W[I] = '-t') Or (W[I] = '-u') Then Inc(I);
      Inc(I);
    End;
    If I <= High(W) Then Path := W[I];
    Result := Path <> '';
    Exit;
  End;
End;

{ ---- checkout / export ---- }

Procedure PipeTree(RepoDir, Disp : AnsiString; Recurse : Boolean);
Var L : TStrArr; K : LongInt; F : TFInfo; Attic : Boolean; P : AnsiString; Br : Boolean;
Begin
  L := RepoFiles(RepoDir, OptTag <> '');
  SortStrArr(L, False);
  For K := 0 To High(L) Do
  Begin
    P := FindRcs(RepoDir, L[K], Attic);
    If (P = '') Or Not RcsLoad(P, F.R) Then Continue;
    If OptDate <> '' Then F.RepoRev := RevAtDate(F.R, ParseUserDate(OptDate), '')
    Else F.RepoRev := ResolveTag(F.R, OptTag, Br);
    If (F.RepoRev = '') Or RevIsDead(F.R, F.RepoRev) Then Continue;
    FlushOut;
    ErrLn('===================================================================');
    ErrLn('Checking out ' + JoinDisp(Disp, L[K]));
    ErrLn('RCS:  ' + ToSlash(P));
    ErrLn('VERS: ' + F.RepoRev);
    ErrLn('***************');
    Wr(RcsCheckout(F.R, F.RepoRev, ''));
    FlushOut;
  End;
  If Not Recurse Then Exit;
  L := RepoSubdirs(RepoDir, False);
  For K := 0 To High(L) Do PipeTree(PathJoin(RepoDir, L[K]), JoinDisp(Disp, L[K]), True);
End;

Procedure RemoveAdmin(Dir : AnsiString);
Var L : TStrArr; K : LongInt;
Begin
  RemoveTree(PathJoin(Dir, 'CVS'));
  L := LocalDirs(Dir);
  For K := 0 To High(L) Do RemoveAdmin(PathJoin(Dir, L[K]));
End;

Procedure CheckoutModule(M : AnsiString; IsExport : Boolean; Depth : LongInt);
Var Path, Dest, Leaf, Sub, Tag, Acc, D, Disp, FileOnly : AnsiString; Alias, Parts, Only : TStrArr; K : LongInt;
    Es : TEntries; E : TEntry;
Begin
  If Depth > 10 Then Exit;
  Path := '';
  Dest := '';
  If ModuleLookup(M, Path, Dest, Alias) And (Length(Alias) > 0) Then
  Begin
    For K := 0 To High(Alias) Do CheckoutModule(Alias[K], IsExport, Depth + 1);
    Exit;
  End;
  If Path = '' Then Path := M;
  Path := ToSlash(Path);
  While (Path <> '') And (Path[Length(Path)] = '/') Do SetLength(Path, Length(Path) - 1);
  If Path = '.' Then Path := '';
  FileOnly := '';
  If Not DirExists(RepoPath(Path)) Then
  Begin
    If (Path <> '') And (FileExists(RepoPath(Path) + ',v') Or
       FileExists(PathJoin(PathJoin(RepoPath(RDir(Path)), 'Attic'), RBase(Path) + ',v'))) Then
    Begin
      FileOnly := RBase(Path);
      Path := RDir(Path);
    End
    Else
    Begin
      Msg('cannot find module ' + Bq(M) + ' - ignored');
      Inc(ErrCount);
      Exit;
    End;
  End;
  If OptPipe Then
  Begin
    PipeTree(RepoPath(Path), Path, Not OptLocal);
    Exit;
  End;
  If OptVal('d') <> '' Then Dest := OptVal('d');
  If Dest = '' Then
  Begin
    If Path = '' Then Dest := '.' Else Dest := Path;
  End;
  Dest := ToSlash(Dest);
  If OptTag <> '' Then Tag := 'T' + OptTag
  Else If OptDate <> '' Then Tag := 'D' + OptDate
  Else Tag := '';
  { repertoires intermediaires (cvs co proj/sous : proj/CVS) }
  Parts := SplitStr(Dest, '/');
  Acc := '';
  For K := 0 To High(Parts) - 1 Do
  Begin
    Sub := Parts[K];
    D := JoinDisp(Acc, Sub);
    If Not IsWorkDir(ToNative(D)) And Not IsExport Then
    Begin
      MakeDirs(ToNative(D));
      If OptVal('d') = '' Then WriteAdmin(ToNative(D), D, Tag) Else WriteAdmin(ToNative(D), '', Tag);
      If Acc <> '' Then
      Begin
        Es := ReadEntries(ToNative(Acc));
        E.Name := Sub; E.Rev := ''; E.Stamp := ''; E.Opts := ''; E.Tag := ''; E.IsDir := True;
        EntPut(Es, E);
        WriteEntries(ToNative(Acc), Es);
      End;
    End
    Else If Not IsWorkDir(ToNative(D)) Then MakeDirs(ToNative(D));
    Acc := D;
  End;
  Leaf := ToNative(Dest);
  If Not OptNoAct Then MakeDirs(Leaf);
  If Not IsWorkDir(Leaf) Then WriteAdmin(Leaf, Path, Tag)
  Else If (Tag <> '') And Not OptNoAct Then FileWrite(AdmPath(Leaf, 'Tag'), Tag + AdmEol);
  If (Acc <> '') And IsWorkDir(ToNative(Acc)) Then
  Begin
    Es := ReadEntries(ToNative(Acc));
    E.Name := Parts[High(Parts)]; E.Rev := ''; E.Stamp := ''; E.Opts := ''; E.Tag := ''; E.IsDir := True;
    EntPut(Es, E);
    WriteEntries(ToNative(Acc), Es);
  End;
  CurCmd := CM_UPDATE;
  OptCreateDirs := FileOnly = '';
  SetLength(Only, 0);
  If FileOnly <> '' Then AddStr(Only, FileOnly);
  Disp := Dest;
  If Disp = '.' Then Disp := '';
  If FileOnly <> '' Then
  Begin
    If Not OptQuiet Then Msg('Updating ' + Dest);
  End;
  WalkDir(Leaf, Disp, Only, Not OptLocal);
  If IsExport Then
  Begin
    History('E', Path, '', M);
    If Not OptNoAct Then RemoveAdmin(Leaf);
  End
  Else History('O', Path, '', M);
End;

Procedure CmdCheckout(IsExport : Boolean);
Var K : LongInt; D, Line : AnsiString; L : TStrArr;
Begin
  If IsExport Then GetOpts('NRfklnr:D:d:k:') Else GetOpts('ANPRcflnpsr:D:d:k:j:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  CommonFileOpts;
  OptClear := HasOpt('A');
  OptPrune := HasOpt('P') Or (OptTag <> '') Or (OptDate <> '');
  OptPipe := HasOpt('p');
  If HasOpt('c') Or HasOpt('s') Then
  Begin
    If FileRead(PathJoin(PathJoin(RootDir, 'CVSROOT'), 'modules'), D) Then
    Begin
      L := SplitStr(ReplaceAll(D, #13, ''), #10);
      For K := 0 To High(L) Do
      Begin
        Line := TrimS(L[K]);
        If (Line <> '') And (Line[1] <> '#') Then WrLn(Line);
      End;
    End;
    Exit;
  End;
  If IsExport And (OptTag = '') And (OptDate = '') Then
  Begin
    Die('must specify a tag or date');
  End;
  If Length(ArgFiles) = 0 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  If HasOpt('j') Then Msg('warning: -j is not supported by Zero CVS (ignored)');
  L := Copy(ArgFiles, 0, Length(ArgFiles));
  For K := 0 To High(L) Do CheckoutModule(L[K], IsExport, 0);
End;

{ ---- update ---- }

Procedure CmdUpdate;
Begin
  GetOpts('ACPRdfklpr:D:j:k:I:W:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  CommonFileOpts;
  OptClear := HasOpt('A');
  OptCreateDirs := HasOpt('d');
  OptPrune := HasOpt('P');
  OptPipe := HasOpt('p');
  OptOverwrite := HasOpt('C');
  If HasOpt('j') Then Msg('warning: -j is not supported by Zero CVS (ignored)');
  CurCmd := CM_UPDATE;
  WalkArgs;
End;

{ ---- status ---- }

Procedure CmdStatus;
Begin
  GetOpts('vlR');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptLocal := HasOpt('l') And Not HasOpt('R');
  StatVerbose := HasOpt('v');
  CurCmd := CM_STATUS;
  WalkArgs;
End;

{ ---- commit ---- }

Procedure CmdCommit;
Var K : LongInt; P, Files : TStrArr; LastDir : AnsiString; F : TFInfo; Only : TStrArr; M : AnsiString;
Begin
  GetOpts('cRlfnF:m:r:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptLocal := HasOpt('l') And Not HasOpt('R');
  CommitForce := HasOpt('f');
  If CommitForce And Not HasOpt('l') Then OptLocal := Not HasOpt('R');
  If HasOpt('r') Then
  Begin
    { -r : validation sur une branche (etiquette collante) }
    OptTag := OptVal('r');
  End;
  SetLength(CommitList, 0);
  CommitErr := False;
  CurCmd := CM_COMMIT;
  WalkArgs;
  If CommitErr Then Die('correct above errors first!');
  If Length(CommitList) = 0 Then Exit;
  If HasOpt('m') Then M := OptVal('m')
  Else If HasOpt('F') Then
  Begin
    If Not FileRead(OptVal('F'), M) Then Die('cannot open log file ' + OptVal('F'));
  End
  Else
  Begin
    SetLength(Files, 0);
    For K := 0 To High(CommitList) Do
    Begin
      P := SplitStr(CommitList[K], #9);
      AddStr(Files, JoinDisp(P[1], P[2]));
    End;
    M := EditMessage(Files);
    If M = '' Then
    Begin
      ErrLn('Log message unchanged or not specified');
      Die('aborted by user');
    End;
  End;
  CommitMsg := NormalizeLog(M);
  LastDir := #1;
  For K := 0 To High(CommitList) Do
  Begin
    P := SplitStr(CommitList[K], #9);
    If P[0] <> LastDir Then
    Begin
      If LastDir <> #1 Then LeaveDir;
      EnterDir(P[0], P[1]);
      LastDir := P[0];
    End;
    Classify(P[2], F, True);
    DoCommitFile(F);
  End;
  If LastDir <> #1 Then LeaveDir;
  SetLength(Only, 0);
End;

{ ---- add ---- }

Procedure CmdAdd;
Var K : LongInt; A, D, N, Disp, Repos, NewRepo, Tag : AnsiString; Only : TStrArr; Es : TEntries; E : TEntry;
Begin
  GetOpts('k:m:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptKOpt := OptVal('k');
  AddMsg := OptVal('m');
  If Length(ArgFiles) = 0 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  AddCount := 0;
  CurCmd := CM_ADD;
  For K := 0 To High(ArgFiles) Do
  Begin
    A := ArgFiles[K];
    While (Length(A) > 1) And IsSep(A[Length(A)]) Do SetLength(A, Length(A) - 1);
    D := DirName(ToNative(A));
    If (Pos('/', A) = 0) And (Pos('\', A) = 0) Then D := '.';
    N := BaseName(A);
    Disp := ToSlash(D);
    If Disp = '.' Then Disp := '';
    If (N = 'CVS') Or (N = '.') Or (N = '..') Then
    Begin
      Msg('cannot add special file ' + Bq(N) + '; skipping');
      Continue;
    End;
    If Not IsWorkDir(D) Then
    Begin
      Die('in directory ' + D + ':'#10'cvs [add aborted]: there is no version here; do ''cvs checkout'' first');
    End;
    If DirExists(ToNative(A)) Then
    Begin
      { repertoire : ajoute tout de suite au depot }
      Repos := ReadRepos(D);
      NewRepo := JoinDisp(Repos, N);
      Tag := ReadAdmFile(D, 'Tag');
      If IsWorkDir(ToNative(A)) Then
      Begin
        Msg(ToSlash(A) + '/CVS already exists');
        Continue;
      End;
      If Not OptNoAct Then MakeDirs(RepoPath(NewRepo));
      WriteAdmin(ToNative(A), NewRepo, Tag);
      Es := ReadEntries(D);
      E.Name := N; E.Rev := ''; E.Stamp := ''; E.Opts := ''; E.Tag := ''; E.IsDir := True;
      EntPut(Es, E);
      WriteEntries(D, Es);
      WrLn('Directory ' + ToSlash(RepoPath(NewRepo)) + ' put under version control');
      If (Tag <> '') And (Tag[1] = 'T') Then WrLn('--> Using per-directory sticky tag ' + Bq(Copy(Tag, 2, 999)));
      Continue;
    End;
    SetLength(Only, 1);
    Only[0] := N;
    WalkDir(D, Disp, Only, False);
  End;
  If AddCount = 1 Then Msg('use `cvs commit'' to add this file permanently')
  Else If AddCount > 1 Then Msg('use `cvs commit'' to add these files permanently');
End;

{ ---- remove ---- }

Procedure CmdRemove;
Begin
  GetOpts('flR');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptLocal := HasOpt('l') And Not HasOpt('R');
  RmForce := HasOpt('f');
  RmExplicit := Length(ArgFiles) > 0;
  RmCount := 0;
  RmExist := 0;
  CurCmd := CM_REMOVE;
  WalkArgs;
  If RmExist = 1 Then Msg('1 file exists; remove it first')
  Else If RmExist > 1 Then Msg(IStr(RmExist) + ' files exist; remove them first');
  If RmCount = 1 Then Msg('use `cvs commit'' to remove this file permanently')
  Else If RmCount > 1 Then Msg('use `cvs commit'' to remove these files permanently');
  If RmExist > 0 Then ErrCount := ErrCount + 1;
End;

{ ---- log, diff, annotate ---- }

Procedure CmdLog;
Begin
  GetOpts('bhlNRSttr:d:s:w:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptLocal := HasOpt('l') And Not HasOpt('R');
  LogHeaderOnly := HasOpt('h');
  LogTextOnly := HasOpt('t');
  LogNoTags := HasOpt('N');
  LogDefBranch := HasOpt('b');
  LogSuppress := HasOpt('S');
  LogRevGiven := HasOpt('r');
  LogRevs := OptVal('r');
  LogStates := OptVal('s');
  LogUsers := OptVal('w');
  If HasOpt('w') And (LogUsers = '') Then LogUsers := UserName;
  CurCmd := CM_LOG;
  WalkArgs;
End;

Procedure CmdDiff;
Var K : LongInt; R, D : TStrArr; O : AnsiString;
Begin
  GetOpts('abcdeflinpstuwyBHNRTC:D:F:I:L:U:V:W:k:r:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptLocal := HasOpt('l') And Not HasOpt('R');
  OptKOpt := OptVal('k');
  DiffFmt := 0;
  DiffCtx := 3;
  DiffOptEcho := '';
  For K := 0 To High(OptL) Do
  Begin
    O := OptL[K];
    If (O = 'u') Then
    Begin
      DiffFmt := 1;
      DiffOptEcho := DiffOptEcho + ' -u';
    End
    Else If O = 'U' Then
    Begin
      DiffFmt := 1;
      DiffCtx := StrToIntDef(OptV[K], 3);
      DiffOptEcho := DiffOptEcho + ' -U ' + OptV[K];
    End
    Else If O = 'c' Then
    Begin
      DiffFmt := 2;
      DiffOptEcho := DiffOptEcho + ' -c';
    End
    Else If O = 'C' Then
    Begin
      DiffFmt := 2;
      DiffCtx := StrToIntDef(OptV[K], 3);
      DiffOptEcho := DiffOptEcho + ' -C ' + OptV[K];
    End
    Else If O = 'N' Then
    Begin
      DiffNewFiles := True;
      DiffOptEcho := DiffOptEcho + ' -N';
    End
    Else If O = 'b' Then
    Begin
      DfIgnoreSpace := 1;
      DiffOptEcho := DiffOptEcho + ' -b';
    End
    Else If O = 'w' Then
    Begin
      DfIgnoreSpace := 2;
      DiffOptEcho := DiffOptEcho + ' -w';
    End
    Else If O = 'q' Then DiffBrief := True;
  End;
  R := OptVals('r');
  D := OptVals('D');
  DiffRev1 := ''; DiffRev2 := ''; DiffDate1 := ''; DiffDate2 := '';
  If Length(R) > 0 Then DiffRev1 := R[0];
  If Length(R) > 1 Then DiffRev2 := R[1];
  If Length(D) > 0 Then
  Begin
    If DiffRev1 = '' Then DiffDate1 := D[0] Else DiffDate2 := D[0];
  End;
  If (Length(D) > 1) And (DiffDate2 = '') Then DiffDate2 := D[1];
  DiffFound := False;
  CurCmd := CM_DIFF;
  WalkArgs;
  If DiffFound Then ErrCount := ErrCount + 1;
End;

Procedure CmdAnnotate;
Begin
  GetOpts('flRFr:D:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  CommonFileOpts;
  CurCmd := CM_ANNOTATE;
  WalkArgs;
End;

{ ---- tag, rtag ---- }

Procedure CheckTagName(T : AnsiString);
Var K : LongInt;
Begin
  If T = '' Then Die('tag name required');
  If Not (T[1] In ['A'..'Z', 'a'..'z']) Then Die('tag ' + Bq(T) + ' must start with a letter');
  For K := 1 To Length(T) Do
    If Not (T[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_']) Then
      Die('tag ' + Bq(T) + ' has non-visible graphic characters');
  If (T = 'HEAD') Or (T = 'BASE') Then Die('tag ' + Bq(T) + ' is a reserved word');
End;

Procedure CmdTag;
Begin
  GetOpts('FQRbcdflr:D:B');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  CommonFileOpts;
  If Length(ArgFiles) = 0 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  TagName := ArgFiles[0];
  DelStr(ArgFiles, 0);
  TagDelete := HasOpt('d');
  TagMove := HasOpt('F');
  TagBranchF := HasOpt('b');
  TagCheck := HasOpt('c');
  If Not TagDelete Then CheckTagName(TagName);
  CurCmd := CM_TAG;
  If TagCheck Then
  Begin
    TagChecking := True;
    TagErrors := 0;
    WalkArgs;
    If TagErrors > 0 Then Die('correct the above errors first!');
    TagChecking := False;
  End;
  WalkArgs;
  If Not TagDelete Then ValTag(TagName);
  If Not TagDelete Then History('T', ReadRepos('.'), TagName + ':A', '');
End;

{ parcours d'un repertoire du depot (rtag, rlog, rannotate) }
Const
  RW_TAG = 1; RW_LOG = 2; RW_ANNOTATE = 3;

Procedure RepoWalk(Repos : AnsiString; What : LongInt; Recurse : Boolean; FileOnly : AnsiString);
Var L : TStrArr; K : LongInt; F : TFInfo; P, Rev, V : AnsiString; Attic, Br : Boolean;
Begin
  If FileOnly = '' Then
  Begin
    Case What Of
      RW_TAG : V := 'Tagging';
      RW_LOG : V := 'Logging';
      RW_ANNOTATE : V := 'Annotating';
    End;
    If Repos = '' Then Note(V + ' .') Else Note(V + ' ' + Repos);
  End;
  If FileOnly <> '' Then
  Begin
    SetLength(L, 1);
    L[0] := FileOnly;
  End
  Else L := RepoFiles(RepoPath(Repos), True);
  SortStrArr(L, False);
  CurDir := '.';
  CurDisp := Repos;
  CurRepos := Repos;
  CurRepoDir := RepoPath(Repos);
  SetLength(CurEnt, 0);
  For K := 0 To High(L) Do
  Begin
    P := FindRcs(RepoPath(Repos), L[K], Attic);
    If (P = '') Or Not RcsLoad(P, F.R) Then Continue;
    F.HasRcs := True;
    F.HasEnt := False;
    F.Name := L[K];
    F.Disp := JoinDisp(Repos, L[K]);
    F.Ent.Rev := ''; F.Ent.Opts := ''; F.Ent.Tag := '';
    Case What Of
      RW_TAG :
        Begin
          If (OptTag <> '') Or (OptDate <> '') Then Rev := PickRev(F, OptTag, OptDate) Else Rev := DefaultHead(F.R);
          If (Rev = '') And OptForceHead Then Rev := DefaultHead(F.R);
          If Rev = '' Then
          Begin
            If TagDelete Then TagRcs(F.R, '', F.Disp, True);
            Continue;
          End;
          If RevIsDead(F.R, Rev) And Not TagDelete And Not HasOpt('a') Then Continue;
          TagRcs(F.R, Rev, F.Disp, True);
        End;
      RW_LOG : DoLog(F, False);
      RW_ANNOTATE : DoAnnotate(F);
    End;
  End;
  If Not Recurse Then Exit;
  L := RepoSubdirs(RepoPath(Repos), Repos = '');
  For K := 0 To High(L) Do RepoWalk(JoinDisp(Repos, L[K]), What, True, '');
  Br := False;
  If Br Then ;
End;

Procedure RepoArgs(What : LongInt);
Var K : LongInt; M, Path, Dest : AnsiString; Alias : TStrArr;
Begin
  For K := 0 To High(ArgFiles) Do
  Begin
    M := ArgFiles[K];
    If Not (ModuleLookup(M, Path, Dest, Alias) And (Length(Alias) = 0)) Then Path := M;
    Path := ToSlash(Path);
    While (Path <> '') And (Path[Length(Path)] = '/') Do SetLength(Path, Length(Path) - 1);
    If Path = '.' Then Path := '';
    If DirExists(RepoPath(Path)) Then RepoWalk(Path, What, Not OptLocal, '')
    Else If (Path <> '') And (FileExists(RepoPath(Path) + ',v') Or
       FileExists(PathJoin(PathJoin(RepoPath(RDir(Path)), 'Attic'), RBase(Path) + ',v'))) Then
      RepoWalk(RDir(Path), What, False, RBase(Path))
    Else
    Begin
      Msg('cannot find module ' + Bq(M) + ' - ignored');
      Inc(ErrCount);
    End;
  End;
End;

Procedure CmdRtag;
Begin
  GetOpts('FQRabdflnr:D:B');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  CommonFileOpts;
  If Length(ArgFiles) < 2 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  TagName := ArgFiles[0];
  DelStr(ArgFiles, 0);
  TagDelete := HasOpt('d');
  TagMove := HasOpt('F');
  TagBranchF := HasOpt('b');
  If Not TagDelete Then CheckTagName(TagName);
  RepoArgs(RW_TAG);
  If Not TagDelete Then ValTag(TagName);
  If Not TagDelete Then History('T', ArgFiles[0], TagName + ':A', '');
End;

Procedure CmdRlog;
Begin
  GetOpts('bhlNRSttr:d:s:w:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  OptLocal := HasOpt('l') And Not HasOpt('R');
  LogHeaderOnly := HasOpt('h');
  LogTextOnly := HasOpt('t');
  LogNoTags := HasOpt('N');
  LogDefBranch := HasOpt('b');
  LogSuppress := HasOpt('S');
  LogRevGiven := HasOpt('r');
  LogRevs := OptVal('r');
  LogStates := OptVal('s');
  LogUsers := OptVal('w');
  If Length(ArgFiles) = 0 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  RepoArgs(RW_LOG);
End;

Procedure CmdRannotate;
Begin
  GetOpts('flRFr:D:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  CommonFileOpts;
  If Length(ArgFiles) = 0 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  RepoArgs(RW_ANNOTATE);
End;

{ ---- import ---- }

Var
  ImpConflicts : LongInt;
  ImpMsg, ImpVendor, ImpBranch, ImpRepos : AnsiString;
  ImpTags : TStrArr;

Procedure ImportFile(Local, Repos, Name : AnsiString);
Var P, Data, Dt, Au, Ci, Tip, NewRev, Disp, Lt : AnsiString; R : TRcs; Attic : Boolean; K, N : LongInt;
Begin
  Disp := JoinDisp(Repos, Name);
  If Not FileRead(Local, Data) Then
  Begin
    Msg('cannot read ' + Bq(Local));
    Exit;
  End;
  Dt := RcsDateOf(NowUnix);
  Au := UserName;
  Ci := NewCommitId;
  P := FindRcs(RepoPath(Repos), Name, Attic);
  If (P = '') Or Not RcsLoad(P, R) Then
  Begin
    RcsInit(R, PathJoin(RepoPath(Repos), Name + ',v'));
    If OptKOpt <> '' Then R.Expand := OptKOpt;
    If R.Expand = 'kv' Then R.Expand := '';
    N := 0;
    SetLength(R.D, 2);
    R.D[0].Num := '1.1'; R.D[0].Date := Dt; R.D[0].Author := Au; R.D[0].State := 'Exp';
    SetLength(R.D[0].Branches, 1);
    R.D[0].Branches[0] := ImpBranch + '.1';
    R.D[0].Next := ''; R.D[0].CommitId := Ci; R.D[0].Log := 'Initial revision'#10;
    R.D[0].Text := Data; R.D[0].HaveText := True;
    R.D[1].Num := ImpBranch + '.1'; R.D[1].Date := Dt; R.D[1].Author := Au; R.D[1].State := 'Exp';
    SetLength(R.D[1].Branches, 0);
    R.D[1].Next := ''; R.D[1].CommitId := Ci; R.D[1].Log := ImpMsg;
    R.D[1].Text := ''; R.D[1].HaveText := True;
    R.Head := '1.1';
    R.Branch := ImpBranch;
    SymSet(R, ImpVendor, ImpBranch);
    For K := 0 To High(ImpTags) Do SymSet(R, ImpTags[K], ImpBranch + '.1');
    If Not RcsSave(R) Then Die('could not create ' + ToSlash(R.Path));
    WrLn('N ' + Disp);
    If N = 1 Then ;
    Exit;
  End;
  { fichier deja importe : nouvelle revision sur la branche du fournisseur }
  Tip := BranchTip(R, ImpBranch, False);
  Lt := 'U';
  If (Tip <> '') And (RcsText(R, Tip) = Data) Then NewRev := Tip
  Else
  Begin
    If Tip = '' Then
    Begin
      NewRev := RcsAddBranch(R, ImpBranch, Data, ImpMsg, Au, Dt, Ci, 'Exp');
    End
    Else NewRev := RcsAddBranch(R, ImpBranch, Data, ImpMsg, Au, Dt, Ci, 'Exp');
    If R.Branch <> ImpBranch Then
    Begin
      { le tronc a evolue : fusion a faire a la main }
      If RevCount(R.Head) = 2 Then
      Begin
        Lt := 'C';
        Inc(ImpConflicts);
      End;
    End;
  End;
  SymSet(R, ImpVendor, ImpBranch);
  For K := 0 To High(ImpTags) Do SymSet(R, ImpTags[K], NewRev);
  If Not RcsSave(R) Then Die('could not write ' + ToSlash(R.Path));
  WrLn(Lt + ' ' + Disp);
End;

Procedure ImportDir(Local, Repos : AnsiString; Top : Boolean);
Var L : TStrArr; K : LongInt;
Begin
  If Not Top Then Note('Importing ' + ToSlash(RepoPath(Repos)));
  If Not OptNoAct Then MakeDirs(RepoPath(Repos));
  L := LocalFiles(Local);
  SortStrArr(L, False);
  For K := 0 To High(L) Do
    If IsIgnored(Local, L[K]) Then WrLn('I ' + JoinDisp(Repos, L[K]))
    Else ImportFile(PathJoin(Local, L[K]), Repos, L[K]);
  L := LocalDirs(Local);
  For K := 0 To High(L) Do
    If IsIgnored(Local, L[K]) Then WrLn('I ' + JoinDisp(Repos, L[K]))
    Else ImportDir(PathJoin(Local, L[K]), JoinDisp(Repos, L[K]), False);
End;

Procedure CmdImport;
Var K : LongInt; L : TStrArr; M : AnsiString;
Begin
  GetOpts('Qqdb:m:I:k:W:X');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  If Length(ArgFiles) < 3 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  ImpRepos := ToSlash(ArgFiles[0]);
  While (ImpRepos <> '') And (ImpRepos[Length(ImpRepos)] = '/') Do SetLength(ImpRepos, Length(ImpRepos) - 1);
  If (Pos('..', ImpRepos) > 0) Or IsAbsPath(ImpRepos) Then Die('directory ' + ImpRepos + ' not relative within the repository');
  ImpVendor := ArgFiles[1];
  CheckTagName(ImpVendor);
  SetLength(ImpTags, 0);
  For K := 2 To High(ArgFiles) Do
  Begin
    CheckTagName(ArgFiles[K]);
    AddStr(ImpTags, ArgFiles[K]);
  End;
  ImpBranch := OptVal('b');
  If ImpBranch = '' Then ImpBranch := '1.1.1';
  If (RevCount(ImpBranch) <> 3) Or Not IsRevNum(ImpBranch) Then Die('Only numeric branch specifications with two dots are supported by import, not `' + ImpBranch + '''.');
  OptKOpt := OptVal('k');
  SetLength(IgnExtra, 0);
  L := OptVals('I');
  For K := 0 To High(L) Do
    If L[K] = '!' Then SetLength(IgnList, 0) Else AddStr(IgnExtra, L[K]);
  If HasOpt('m') Then M := OptVal('m')
  Else
  Begin
    SetLength(L, 0);
    AddStr(L, 'import ' + ImpRepos);
    M := EditMessage(L);
  End;
  ImpMsg := NormalizeLog(M);
  ImpConflicts := 0;
  ImportDir('.', ImpRepos, True);
  WrLn('');
  If ImpConflicts = 0 Then WrLn('No conflicts created by this import')
  Else
  Begin
    WrLn(IStr(ImpConflicts) + ' conflicts created by this import.');
    WrLn('Use the following command to help the merge:');
    WrLn('');
    WrLn(#9'cvs checkout -j<prev_rel_tag> -j' + ImpVendor + ' ' + ImpRepos);
  End;
  WrLn('');
  History('I', ImpRepos, ImpVendor, '');
End;

{ ---- init ---- }

Procedure InitAdminFile(Dir, Name, Text : AnsiString);
Var R : TRcs; P : AnsiString;
Begin
  P := PathJoin(Dir, Name);
  If Not FileExists(P) Then FileWrite(P, Text);
  If FileExists(P + ',v') Then Exit;
  RcsInit(R, P + ',v');
  RcsAddTrunk(R, Text, 'initial checkin'#10, UserName, RcsDateOf(NowUnix), NewCommitId, 'Exp');
  RcsSave(R);
End;

Procedure CmdInit;
Var D : AnsiString;
Begin
  GetOpts('');
  NeedRoot;
  If Not IsLocal Then Die('init is only supported on a local repository (use -d dir)');
  If Length(ArgFiles) > 0 Then
  Begin
    CmdHelp(CmdName);
    FlushOut;
    Halt(1);
  End;
  If OptNoAct Then Exit;
  D := PathJoin(RootDir, 'CVSROOT');
  If Not MakeDirs(D) Then Die('cannot make directory ' + ToSlash(D));
  { StrClone('') en tete : OS2PC reunit les constantes en une seule
    chaine de 255 caracteres au plus }
  InitAdminFile(D, 'checkoutlist', StrClone('') +
    '# The "checkoutlist" file is used to support additional version controlled'#10 +
    '# administrative files in $CVSROOT/CVSROOT, such as template files.'#10'#'#10 +
    '# The first entry on a line is a filename which will be checked out from'#10 +
    '# the corresponding RCS file in the $CVSROOT/CVSROOT directory.'#10);
  InitAdminFile(D, 'commitinfo',
    '# The "commitinfo" file is used to control pre-commit checks.'#10 +
    '# Each line: a regular expression, then the program to run (not run by Zero CVS).'#10);
  InitAdminFile(D, 'config',
    '# Set this to "no" if pserver shouldn''t check system users/passwords'#10'#SystemAuth=no'#10'#'#10 +
    '# Set `LogHistory'' to the record types to write to CVSROOT/history.'#10'#LogHistory=TOEFWUPCGMAR'#10);
  InitAdminFile(D, 'cvswrappers',
    '# This file affects handling of files based on their names.'#10'#'#10 +
    '# For example, to treat all *.gif files as binary:'#10'#*.gif -k ''b'''#10);
  InitAdminFile(D, 'loginfo',
    '# The "loginfo" file controls where "cvs commit" log information is sent.'#10 +
    '# (Zero CVS does not run the programs listed here.)'#10);
  InitAdminFile(D, 'modules', StrClone('') +
    '# Three different line formats are valid:'#10'#'#9'key'#9'-a    aliases...'#10 +
    '#'#9'key [options] directory'#10'#'#9'key [options] directory files...'#10'#'#10 +
    '# Where "options" are composed of:'#10'#'#9'-o prog'#9#9'Run "prog" on "cvs checkout" of module.'#10 +
    '#'#9'-e prog'#9#9'Run "prog" on "cvs export" of module.'#10'#'#9'-t prog'#9#9'Run "prog" on "cvs rtag" of module.'#10 +
    '#'#9'-u prog'#9#9'Run "prog" on "cvs update" of module.'#10'#'#9'-d dir'#9#9'Place module in directory "dir" instead of module name.'#10 +
    '#'#9'-l'#9#9'Top-level directory only -- do not recurse.'#10'#'#10 +
    '# And "directory" is a path to a directory relative to $CVSROOT.'#10);
  InitAdminFile(D, 'notify', '# The "notify" file controls where notifications from watches set by'#10'# "cvs watch add" or "cvs edit" are sent.'#10);
  InitAdminFile(D, 'rcsinfo', '# The "rcsinfo" file is used to control templates with which the editor'#10'# is invoked on commit and import.'#10);
  InitAdminFile(D, 'taginfo', '# The "taginfo" file is used to control pre-tag checks.'#10);
  InitAdminFile(D, 'verifymsg', '# The "verifymsg" file is used to allow verification of logging'#10'# information.'#10);
  If Not FileExists(PathJoin(D, 'history')) Then FileWrite(PathJoin(D, 'history'), '');
  If Not FileExists(PathJoin(D, 'val-tags')) Then FileWrite(PathJoin(D, 'val-tags'), '');
  MakeDirs(PathJoin(D, 'Emptydir'));
End;

{ ---- history ---- }

Procedure CmdHistory;
Var D, Types, User, Typ, Dt, Tm, Mod_ : AnsiString; L, P : TStrArr; K, Shown : LongInt; T : Int64; All : Boolean;
    Y, Mo, Dd, H, Mi, S, Wd : LongInt;
Begin
  GetOpts('Tacelow?D:b:f:m:n:p:r:t:u:x:z:');
  NeedRoot;
  If Not IsLocal Then Exit;
  NeedLocalRepo;
  Types := 'O';
  If HasOpt('c') Then Types := 'MAR';
  If HasOpt('T') Then Types := 'T';
  If HasOpt('o') Then Types := 'O';
  If HasOpt('e') Then Types := 'TOEFWUPCGMARI';
  If HasOpt('x') Then Types := OptVal('x');
  All := HasOpt('a') Or HasOpt('e');
  User := OptVal('u');
  If (User = '') And Not All Then User := UserName;
  Mod_ := OptVal('m');
  D := '';
  FileRead(PathJoin(PathJoin(RootDir, 'CVSROOT'), 'history'), D);
  L := SplitStr(ReplaceAll(D, #13, ''), #10);
  Shown := 0;
  For K := 0 To High(L) Do
  Begin
    If Length(L[K]) < 10 Then Continue;
    P := SplitStr(Copy(L[K], 2, Length(L[K])), '|');
    If Length(P) < 6 Then Continue;
    Typ := L[K][1];
    If Pos(Typ, Types) = 0 Then Continue;
    If (User <> '') And (P[1] <> User) Then Continue;
    If (Mod_ <> '') And (P[3] <> Mod_) And Not StartsWith(P[3], Mod_ + '/') Then Continue;
    T := 0;
    D := LowerS(P[0]);
    While D <> '' Do
    Begin
      T := T * 16 + HexVal(D[1]);
      Delete(D, 1, 1);
    End;
    UnixToCivil(T, Y, Mo, Dd, H, Mi, S, Wd);
    Dt := IStr(Y) + '-' + Two(Mo) + '-' + Two(Dd);
    Tm := Two(H) + ':' + Two(Mi) + ' +0000';
    If (Typ = 'O') Or (Typ = 'E') Or (Typ = 'F') Then
      WrLn(Typ + ' ' + Dt + ' ' + Tm + ' ' + P[1] + ' ' + P[5] + ' =' + P[3] + '= ' + P[2] + '/*')
    Else If Typ = 'T' Then
      WrLn(Typ + ' ' + Dt + ' ' + Tm + ' ' + P[1] + ' ' + P[3] + ' [' + P[4] + ']')
    Else
      WrLn(Typ + ' ' + Dt + ' ' + Tm + ' ' + P[1] + ' ' + P[4] + ' ' + P[5] + ' ' + P[3] + ' == ' + P[2]);
    Inc(Shown);
  End;
  If Shown = 0 Then WrLn('No records selected.');
End;

{ ---- release ---- }

Procedure CmdRelease;
Var K, N : LongInt; D, A : AnsiString; Only : TStrArr; F : TFInfo; Names : TStrArr; J : LongInt;
Begin
  GetOpts('dQq');
  NeedRoot;
  If Length(ArgFiles) = 0 Then ArgFiles := SplitStr('.', ',');
  For K := 0 To High(ArgFiles) Do
  Begin
    D := ToNative(ArgFiles[K]);
    If Not IsWorkDir(D) Then
    Begin
      Msg('no repository directory: ' + D);
      Continue;
    End;
    N := 0;
    If IsLocal And EnterDir(D, ToSlash(ArgFiles[K])) Then
    Begin
      SetLength(Names, 0);
      For J := 0 To High(CurEnt) Do If Not CurEnt[J].IsDir Then AddStr(Names, CurEnt[J].Name);
      For J := 0 To High(Names) Do
      Begin
        Classify(Names[J], F, True);
        If F.Status In [ST_MODIFIED, ST_ADDED, ST_REMOVED, ST_CONFLICT, ST_NEEDMERGE] Then
        Begin
          WrLn('M ' + F.Disp);
          Inc(N);
        End;
      End;
    End;
    WrLn('You have [' + IStr(N) + '] altered files in this repository.');
    If HasOpt('d') Then Wr('Are you sure you want to release (and delete) directory ' + Bq(ArgFiles[K]) + ': ')
    Else Wr('Are you sure you want to release directory ' + Bq(ArgFiles[K]) + ': ');
    FlushOut;
    A := '';
    ReadStdLine(A);
    If (A = '') Or Not (A[1] In ['y', 'Y', 'o', 'O']) Then
    Begin
      WrLn('** `release'' aborted by user choice.');
      Continue;
    End;
    History('F', ReadRepos(D), '', ArgFiles[K]);
    If HasOpt('d') And Not OptNoAct Then RemoveTree(D);
  End;
  SetLength(Only, 0);
End;

{ ---- version ---- }

Procedure CmdVersion;
Begin
  If IsLocal Or (RootStr = '') Then
    WrLn('Concurrent Versions System (CVS) ' + CVS_VERSION + ' (client/server) - Zero CVS ' + ZERO_VERSION)
  Else
    WrLn('Client: Concurrent Versions System (CVS) ' + CVS_VERSION + ' (client/server) - Zero CVS ' + ZERO_VERSION);
End;

{ ==================================================================== }
{ Partie 13 - Client du protocole de CVS (:pserver:, port 2401)         }
{ ==================================================================== }

{ table de brouillage des mots de passe de cvs (scramble.c, methode A) }
Const
  CvsShifts : Array[0..255] Of Byte = (
      0,  1,  2,  3,  4,  5,  6,  7,  8,  9, 10, 11, 12, 13, 14, 15,
     16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31,
    114,120, 53, 79, 96,109, 72,108, 70, 64, 76, 67,116, 74, 68, 87,
    111, 52, 75,119, 49, 34, 82, 81, 95, 65,112, 86,118,110,122,105,
     41, 57, 83, 43, 46,102, 40, 89, 38,103, 45, 50, 42,123, 91, 35,
    125, 55, 54, 66,124,126, 59, 47, 92, 71,115, 78, 88,107,106, 56,
     36,121,117,104,101,100, 69, 73, 99, 63, 94, 93, 39, 37, 61, 48,
     58,113, 32, 90, 44, 98, 60, 51, 33, 97, 62, 77, 84, 80, 85,223,
    225,216,187,166,229,189,222,188,141,249,148,200,184,136,248,190,
    199,170,181,204,138,232,218,183,255,234,220,247,213,203,226,193,
    174,172,228,252,217,201,131,230,197,211,145,238,161,179,160,212,
    207,221,254,173,202,146,224,151,140,196,205,130,135,133,143,246,
    192,159,244,239,185,168,215,144,139,165,180,157,147,186,214,176,
    227,231,219,169,175,156,206,198,129,164,150,210,154,177,134,127,
    182,128,158,208,162,132,167,209,149,241,153,251,237,236,171,195,
    243,233,253,240,194,250,191,155,142,137,245,235,163,242,178,152);

Function Scramble(P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := 'A';
  For K := 1 To Length(P) Do Result := Result + Chr(CvsShifts[Ord(P[K])]);
End;

{ fichier .cvspass : HOME, sinon C:\ (OS2-Zero) ; CVS_PASSFILE le remplace }
Function PassFile : AnsiString;
Var H : AnsiString;
Begin
  Result := GetEnvVar('CVS_PASSFILE');
  If Result <> '' Then Exit;
  H := GetEnvVar('HOME');
  If H = '' Then
  Begin
    If IS_OS2 Then H := 'C:\' Else H := '.';
  End;
  Result := PathJoin(H, '.cvspass');
End;

{ mot de passe brouille enregistre pour la racine (ou '' ) }
Function PassLookup(Var Found : Boolean) : AnsiString;
Var D, R : AnsiString; L, W : TStrArr; K : LongInt;
Begin
  Result := 'A';
  Found := False;
  If Not FileRead(PassFile, D) Then Exit;
  R := RootCanon;
  L := SplitStr(ReplaceAll(D, #13, ''), #10);
  For K := 0 To High(L) Do
  Begin
    W := SplitStr(L[K], ' ');
    If (Length(W) >= 3) And (W[0] = '/1') And ((W[1] = R) Or (W[1] = RootStr)) Then
    Begin
      Result := Copy(L[K], Length(W[0]) + Length(W[1]) + 3, Length(L[K]));
      Found := True;
      Exit;
    End;
    If (Length(W) >= 2) And (W[0] <> '/1') And ((W[0] = R) Or (W[0] = RootStr)) Then
    Begin
      Result := Copy(L[K], Length(W[0]) + 2, Length(L[K]));
      Found := True;
      Exit;
    End;
  End;
End;

Procedure PassStore(Scr : AnsiString; Remove : Boolean);
Var D, R : AnsiString; L, W : TStrArr; K : LongInt; B : TSBuf;
Begin
  D := '';
  FileRead(PassFile, D);
  R := RootCanon;
  L := SplitStr(ReplaceAll(D, #13, ''), #10);
  SBInit(B);
  For K := 0 To High(L) Do
  Begin
    If L[K] = '' Then Continue;
    W := SplitStr(L[K], ' ');
    If (Length(W) >= 2) And ((W[1] = R) Or (W[0] = R) Or (W[1] = RootStr) Or (W[0] = RootStr)) Then Continue;
    SBAdd(B, L[K] + #10);
  End;
  If Not Remove Then SBAdd(B, '/1 ' + R + ' ' + Scr + #10);
  FileWrite(PassFile, SBText(B));
End;

Var
  RemoteDone : Boolean;
  SrvValid : AnsiString;

Function SrvSend(S : AnsiString) : Boolean;
Begin
  Result := NetSend(S);
  If Not Result Then Die('lost connection to server');
End;

Function SrvLine : AnsiString;
Begin
  If Not NetLine(Result) Then Die('end of file from server (consult above messages if any)');
End;

{ connexion et authentification pserver ; Verify : seulement le mot de passe }
Procedure SrvOpen(Scr : AnsiString; Verify : Boolean);
Var L, Tr_ : AnsiString;
Begin
  If RootMethod <> 'pserver' Then Die('the :' + RootMethod + ': access method is not supported by Zero CVS (use :pserver: or a local repository)');
  If Not NetConnect(RootHost, RootPort, False) Then
    Die('connect to ' + RootHost + ':' + IStr(RootPort) + ' failed: ' + NetErr);
  If Verify Then SrvSend('BEGIN VERIFICATION REQUEST'#10) Else SrvSend('BEGIN AUTH REQUEST'#10);
  { le mot de passe (brouille) ne va pas dans la trace (CVS_ZERO_TRACE) }
  Tr_ := NetTrace;
  SrvSend(RootDir + #10 + RootUser + #10);
  NetTrace := '';
  SrvSend(Scr + #10);
  NetTrace := Tr_;
  If Verify Then SrvSend('END VERIFICATION REQUEST'#10) Else SrvSend('END AUTH REQUEST'#10);
  Repeat
    L := SrvLine;
    If L = 'I LOVE YOU' Then Break;
    If L = 'I HATE YOU' Then
      Die('authorization failed: server ' + RootHost + ' rejected access to ' + RootDir + ' for user ' + RootUser);
    If StartsWith(L, 'E ') Then ErrLn(Copy(L, 3, Length(L)))
    Else If StartsWith(L, 'error') Then
    Begin
      ErrLn(Copy(L, 7, Length(L)));
      Die('authorization failed: server ' + RootHost + ' rejected access to ' + RootDir + ' for user ' + RootUser);
    End
    Else ErrLn(L);
  Until False;
End;

Procedure SrvStart;
Var Scr, L : AnsiString; Found : Boolean;
Begin
  If RootPass <> '' Then Scr := Scramble(RootPass)
  Else Scr := PassLookup(Found);
  SrvOpen(Scr, False);
  SrvSend('Root ' + RootDir + #10);
  SrvSend(StrClone('') + 'Valid-responses ok error Valid-requests Checked-in New-entry Checksum Copy-file Updated Created ' +
    'Update-existing Merged Mode Mod-time Removed Remove-entry Set-static-directory Clear-static-directory ' +
    'Set-sticky Clear-sticky Template Notified Module-expansion Wrapper-rcsOption M Mbinary E F'#10);
  SrvSend('valid-requests'#10);
  Repeat
    L := SrvLine;
    If StartsWith(L, 'Valid-requests ') Then SrvValid := ' ' + Copy(L, 16, Length(L)) + ' '
    Else If StartsWith(L, 'E ') Then ErrLn(Copy(L, 3, Length(L)))
    Else If StartsWith(L, 'error') Then Die('server error: ' + L);
  Until L = 'ok';
  If Pos(' UseUnchanged ', SrvValid) > 0 Then SrvSend('UseUnchanged'#10);
  If OptVeryQuiet Then SrvSend('Global_option -Q'#10)
  Else If OptQuiet Then SrvSend('Global_option -q'#10);
  If OptNoAct Then SrvSend('Global_option -n'#10);
  If OptNoHistory And Not OptNoAct Then SrvSend('Global_option -l'#10);
End;

{ ---- login / logout ---- }

Procedure CmdLogin;
Var P, Scr : AnsiString;
Begin
  GetOpts('');
  NeedRoot;
  If RootMethod <> 'pserver' Then Die('can only use `login'' command with the ''pserver'' method');
  WrLn('Logging in to ' + RootCanon);
  If RootPass <> '' Then P := RootPass
  Else
  Begin
    Wr('CVS password: ');
    FlushOut;
    If Not ReadSecretLine(P) Then P := '';
  End;
  Scr := Scramble(P);
  P := '';
  SrvOpen(Scr, True);
  NetClose;
  PassStore(Scr, False);
  RemoteDone := True;
End;

Procedure CmdLogout;
Var Found : Boolean;
Begin
  GetOpts('');
  NeedRoot;
  If RootMethod <> 'pserver' Then Die('can only use `logout'' command with the ''pserver'' method');
  WrLn('Logging out of ' + RootCanon);
  PassLookup(Found);
  If Not Found Then Msg('Entry not found.')
  Else PassStore('', True);
  RemoteDone := True;
End;

{ ---- envoi de l'etat de la copie de travail ---- }

Procedure SendArg(S : AnsiString);
Var L : TStrArr; K : LongInt;
Begin
  L := SplitStr(S, #10);
  SrvSend('Argument ' + L[0] + #10);
  For K := 1 To High(L) Do SrvSend('Argumentx ' + L[K] + #10);
End;

Procedure SendFile(Path : AnsiString);
Var D : AnsiString;
Begin
  D := '';
  FileRead(Path, D);
  SrvSend('u=rw,g=rw,o=r'#10 + IStr(Length(D)) + #10);
  If D <> '' Then SrvSend(D);
End;

Procedure SendDir(Dir, Disp : AnsiString; Const Only : TStrArr; Recurse, Contents : Boolean);
Var Es : TEntries; K : LongInt; Repos, Tag, St, W, Nm : AnsiString; Subs, L : TStrArr; E : TEntry;
Begin
  If Not IsWorkDir(Dir) Then Exit;
  Repos := ReadRepos(Dir);
  If Disp = '' Then SrvSend('Directory .'#10) Else SrvSend('Directory ' + Disp + #10);
  SrvSend(ToSlash(RootDir) + '/' + Repos + #10);
  If Repos = '' Then ;
  Tag := ReadAdmFile(Dir, 'Tag');
  If Tag <> '' Then SrvSend('Sticky ' + Tag + #10);
  If FileExists(AdmPath(Dir, 'Entries.Static')) Then SrvSend('Static-directory'#10);
  Es := ReadEntries(Dir);
  For K := 0 To High(Es) Do
  Begin
    E := Es[K];
    If E.IsDir Then Continue;
    If (Length(Only) > 0) And (IndexStr(Only, E.Name) < 0) Then Continue;
    W := PathJoin(Dir, E.Name);
    St := '';
    If StartsWith(E.Stamp, 'Result of merge+') And FileExists(W) And
      (Copy(E.Stamp, 17, 99) = EntryDate(FileMTime(W))) Then St := '+=';
    SrvSend('Entry /' + E.Name + '/' + E.Rev + '/' + St + '/' + E.Opts + '/' + E.Tag + #10);
    If Not FileExists(W) Then Continue;
    If Contents And ((E.Rev = '0') Or (E.Stamp <> EntryDate(FileMTime(W)))) Then
    Begin
      SrvSend('Modified ' + E.Name + #10);
      SendFile(W);
    End
    Else If E.Stamp = EntryDate(FileMTime(W)) Then SrvSend('Unchanged ' + E.Name + #10)
    Else SrvSend('Is-modified ' + E.Name + #10);
  End;
  { fichiers inconnus demandes explicitement (add) ou presents (update) }
  L := LocalFiles(Dir);
  For K := 0 To High(L) Do
  Begin
    Nm := L[K];
    If EntFind(Es, Nm) >= 0 Then Continue;
    If Length(Only) > 0 Then
    Begin
      If IndexStr(Only, Nm) < 0 Then Continue;
      If CmdName = 'add' Then
      Begin
        SrvSend('Is-modified ' + Nm + #10);
        Continue;
      End;
    End
    Else If IsIgnored(Dir, Nm) Then Continue;
    SrvSend('Questionable ' + Nm + #10);
  End;
  If Not Recurse Then Exit;
  SetLength(Subs, 0);
  For K := 0 To High(Es) Do If Es[K].IsDir Then AddUnique(Subs, Es[K].Name);
  L := LocalDirs(Dir);
  For K := 0 To High(L) Do
    If IsWorkDir(PathJoin(Dir, L[K])) Then AddUnique(Subs, L[K])
    Else If Not IsIgnored(Dir, L[K]) And (CmdName = 'update') Then
    Begin
      SrvSend('Questionable ' + L[K] + #10);
    End;
  SortStrArr(Subs, False);
  SetLength(L, 0);
  For K := 0 To High(Subs) Do
    If DirExists(PathJoin(Dir, Subs[K])) Then SendDir(PathJoin(Dir, Subs[K]), JoinDisp(Disp, Subs[K]), L, True, Contents);
End;

Procedure SendWorkArgs(Contents : Boolean);
Var K : LongInt; A, D, Disp : AnsiString; Only : TStrArr;
Begin
  SetLength(Only, 0);
  If Length(ArgFiles) = 0 Then
  Begin
    SendDir('.', '', Only, Not OptLocal, Contents);
    Exit;
  End;
  For K := 0 To High(ArgFiles) Do
  Begin
    A := ArgFiles[K];
    While (Length(A) > 1) And IsSep(A[Length(A)]) Do SetLength(A, Length(A) - 1);
    If DirExists(A) And IsWorkDir(A) Then
    Begin
      SetLength(Only, 0);
      SendDir(ToNative(A), ToSlash(A), Only, Not OptLocal, Contents);
      Continue;
    End;
    If DirExists(A) And (CmdName = 'add') Then
    Begin
      D := DirName(ToNative(A));
      If (Pos('/', A) = 0) And (Pos('\', A) = 0) Then D := '.';
      Disp := ToSlash(A);
      SrvSend('Directory ' + Disp + #10 + ToSlash(RootDir) + '/' + JoinDisp(ReadRepos(D), BaseName(A)) + #10);
      Continue;
    End;
    D := DirName(ToNative(A));
    If (Pos('/', A) = 0) And (Pos('\', A) = 0) Then D := '.';
    Disp := ToSlash(D);
    If Disp = '.' Then Disp := '';
    SetLength(Only, 1);
    Only[0] := BaseName(A);
    SendDir(D, Disp, Only, False, Contents);
  End;
End;

{ arborescence a importer (Directory + Modified) }
Procedure SendImportDir(Local, Disp, Repos : AnsiString);
Var L : TStrArr; K : LongInt;
Begin
  If Disp = '' Then SrvSend('Directory .'#10) Else SrvSend('Directory ' + Disp + #10);
  SrvSend(ToSlash(RootDir) + '/' + Repos + #10);
  L := LocalFiles(Local);
  SortStrArr(L, False);
  For K := 0 To High(L) Do
    If Not IsIgnored(Local, L[K]) Then
    Begin
      SrvSend('Modified ' + L[K] + #10);
      SendFile(PathJoin(Local, L[K]));
    End;
  L := LocalDirs(Local);
  For K := 0 To High(L) Do
    If Not IsIgnored(Local, L[K]) Then SendImportDir(PathJoin(Local, L[K]), JoinDisp(Disp, L[K]), JoinDisp(Repos, L[K]));
End;

{ ---- reponses du serveur ---- }

Function ReadXfer : AnsiString;
Var L : AnsiString; N : Int64;
Begin
  L := SrvLine;
  If (L <> '') And (L[1] = 'z') Then Die('compressed file transfer is not supported');
  If Not ParseInt(L, N) Then Die('protocol error: bad file length ' + Bq(L));
  If Not NetBytes(N, Result) Then Die('end of file from server');
End;

{ repertoire local d'une reponse ("proj/" -> "proj") }
Function RespDir(P : AnsiString) : AnsiString;
Begin
  Result := P;
  While (Length(Result) > 0) And (Result[Length(Result)] = '/') Do SetLength(Result, Length(Result) - 1);
  If (Result = '') Or (Result = '.') Then Result := '.'
  Else Result := ToNative(Result);
  If StartsWith(Result, '.' + DIRSEP) Then Result := Copy(Result, 3, Length(Result));
End;

{ chemin du depot -> chemin relatif a la racine }
Function RelRepos(Full : AnsiString) : AnsiString;
Var R : AnsiString;
Begin
  R := ToSlash(RootDir);
  Result := Full;
  If StartsWith(Result, R) Then Result := Copy(Result, Length(R) + 1, Length(Result));
  While (Result <> '') And (Result[1] = '/') Do Delete(Result, 1, 1);
  While (Result <> '') And (Result[Length(Result)] = '/') Do SetLength(Result, Length(Result) - 1);
End;

{ cree les repertoires de travail manquants jusqu'a Dir }
Procedure EnsureWorkDir(Dir, ReposFull : AnsiString);
Var Parent : AnsiString; Es : TEntries; E : TEntry;
Begin
  If IsWorkDir(Dir) Then Exit;
  If OptNoAct Then Exit;
  MakeDirs(Dir);
  WriteAdmin(Dir, RelRepos(ReposFull), '');
  If Dir = '.' Then Exit;
  Parent := DirName(Dir);
  If (Parent = '') Then Parent := '.';
  If IsWorkDir(Parent) Then
  Begin
    Es := ReadEntries(Parent);
    E.Name := BaseName(Dir); E.Rev := ''; E.Stamp := ''; E.Opts := ''; E.Tag := ''; E.IsDir := True;
    EntPut(Es, E);
    WriteEntries(Parent, Es);
  End;
End;

Procedure SetEnt(Dir, Line, Stamp : AnsiString);
Var Es : TEntries; E : TEntry;
Begin
  If Not ParseEntry(Line, E) Then Exit;
  If Stamp <> #1 Then E.Stamp := Stamp;
  Es := ReadEntries(Dir);
  EntPut(Es, E);
  WriteEntries(Dir, Es);
End;

Procedure DelEnt(Dir, Name : AnsiString);
Var Es : TEntries;
Begin
  Es := ReadEntries(Dir);
  EntDel(Es, Name);
  WriteEntries(Dir, Es);
End;

Function SrvResponses : Boolean;
Var L, Cmd, Arg, Dir, Repo, Ent, Data, Nm, W, St : AnsiString; Sp : LongInt;
Begin
  Result := False;
  Repeat
    L := SrvLine;
    Sp := Pos(' ', L);
    If Sp > 0 Then
    Begin
      Cmd := Copy(L, 1, Sp - 1);
      Arg := Copy(L, Sp + 1, Length(L));
    End
    Else
    Begin
      Cmd := L;
      Arg := '';
    End;
    If Cmd = 'ok' Then
    Begin
      Result := True;
      Exit;
    End
    Else If Cmd = 'error' Then
    Begin
      Sp := Pos(' ', Arg);
      If (Sp > 0) And (Copy(Arg, Sp + 1, 999) <> '') Then ErrLn(Copy(Arg, Sp + 1, Length(Arg)));
      Inc(ErrCount);
      Exit;
    End
    Else If Cmd = 'M' Then WrLn(Arg)
    Else If Cmd = 'E' Then
    Begin
      FlushOut;
      ErrLn(Arg);
    End
    Else If Cmd = 'F' Then FlushOut
    Else If Cmd = 'Mbinary' Then Wr(ReadXfer)
    Else If (Cmd = 'Updated') Or (Cmd = 'Created') Or (Cmd = 'Update-existing') Or (Cmd = 'Merged') Then
    Begin
      Dir := RespDir(Arg);
      Repo := SrvLine;
      Ent := SrvLine;
      SrvLine;  { mode }
      Data := ReadXfer;
      Nm := RBase(Repo);
      EnsureWorkDir(Dir, RDir(Repo));
      W := PathJoin(Dir, Nm);
      If Not OptNoAct Then
      Begin
        If FileExists(W) Then RemoveFile(W);
        FileWrite(W, Data);
        LastWrite := NowUnix;
      End;
      If Cmd = 'Merged' Then St := 'Result of merge' Else St := EntryDate(FileMTime(W));
      If Pos('/+', Ent) > 0 Then St := 'Result of merge+' + EntryDate(FileMTime(W));
      SetEnt(Dir, Ent, St);
    End
    Else If (Cmd = 'Checked-in') Or (Cmd = 'New-entry') Then
    Begin
      Dir := RespDir(Arg);
      Repo := SrvLine;
      Ent := SrvLine;
      W := PathJoin(Dir, RBase(Repo));
      If Cmd = 'Checked-in' Then SetEnt(Dir, Ent, EntryDate(FileMTime(W)))
      Else SetEnt(Dir, Ent, 'dummy timestamp');
    End
    Else If (Cmd = 'Removed') Or (Cmd = 'Remove-entry') Then
    Begin
      Dir := RespDir(Arg);
      Repo := SrvLine;
      Nm := RBase(Repo);
      If (Cmd = 'Removed') And Not OptNoAct Then RemoveFile(PathJoin(Dir, Nm));
      DelEnt(Dir, Nm);
    End
    Else If Cmd = 'Copy-file' Then
    Begin
      Dir := RespDir(Arg);
      Repo := SrvLine;
      Nm := SrvLine;
      If Not OptNoAct Then CopyFile(PathJoin(Dir, RBase(Repo)), PathJoin(Dir, Nm));
    End
    Else If (Cmd = 'Set-static-directory') Or (Cmd = 'Clear-static-directory') Then
    Begin
      Dir := RespDir(Arg);
      Repo := SrvLine;
      EnsureWorkDir(Dir, Repo);
      If Not OptNoAct Then
      Begin
        If Cmd = 'Set-static-directory' Then FileWrite(AdmPath(Dir, 'Entries.Static'), '')
        Else If FileExists(AdmPath(Dir, 'Entries.Static')) Then RemoveFile(AdmPath(Dir, 'Entries.Static'));
      End;
    End
    Else If (Cmd = 'Set-sticky') Or (Cmd = 'Clear-sticky') Then
    Begin
      Dir := RespDir(Arg);
      Repo := SrvLine;
      EnsureWorkDir(Dir, Repo);
      If Cmd = 'Set-sticky' Then
      Begin
        St := SrvLine;
        If Not OptNoAct Then FileWrite(AdmPath(Dir, 'Tag'), St + AdmEol);
      End
      Else If FileExists(AdmPath(Dir, 'Tag')) And Not OptNoAct Then RemoveFile(AdmPath(Dir, 'Tag'));
    End
    Else If Cmd = 'Template' Then
    Begin
      SrvLine;
      ReadXfer;
    End
    Else If (Cmd = 'Mode') Or (Cmd = 'Mod-time') Or (Cmd = 'Checksum') Or (Cmd = 'Valid-requests') Then
    Else If Cmd = 'Notified' Then SrvLine
    Else If Cmd = 'Module-expansion' Then
    Else If Cmd = 'Wrapper-rcsOption' Then
    Else ErrLn('cvs ' + CmdName + ': warning: unrecognized response `' + L + ''' from cvs server');
  Until False;
End;

Function ReqName(Cmd : AnsiString) : AnsiString;
Begin
  If Cmd = 'checkout' Then Result := 'co'
  Else If Cmd = 'commit' Then Result := 'ci'
  Else Result := Cmd;
End;

Procedure RemoteCommand(Cmd : AnsiString);
Var K : LongInt; M, O : AnsiString; Files : TStrArr; WorkCmd : Boolean;
Begin
  RemoteDone := True;
  If (Cmd = 'release') Or (Cmd = 'init') Then
  Begin
    If Cmd = 'init' Then
    Begin
      SrvOpen(PassLookup(WorkCmd), False);
      SrvSend('init ' + RootDir + #10);
      SrvResponses;
    End;
    Exit;
  End;
  { message de validation demande avant la connexion }
  M := '';
  If (Cmd = 'commit') Or (Cmd = 'import') Then
  Begin
    If HasOpt('m') Then M := OptVal('m')
    Else If HasOpt('F') Then
    Begin
      If Not FileRead(OptVal('F'), M) Then Die('cannot open log file ' + OptVal('F'));
    End
    Else
    Begin
      SetLength(Files, 0);
      M := EditMessage(Files);
      If M = '' Then
      Begin
        ErrLn('Log message unchanged or not specified');
        Die('aborted by user');
      End;
    End;
  End;
  { remove : le fichier doit d'abord etre efface (ou -f) }
  If Cmd = 'remove' Then
    For K := 0 To High(ArgFiles) Do
      If FileExists(ArgFiles[K]) Then
      Begin
        If HasOpt('f') Then RemoveFile(ArgFiles[K])
        Else
        Begin
          Msg('file ' + Bq(ArgFiles[K]) + ' still in working directory');
          Inc(ErrCount);
        End;
      End;
  If (Cmd = 'remove') And (ErrCount > 0) Then Exit;
  SrvStart;
  For K := 0 To High(OptL) Do
  Begin
    O := OptL[K];
    If ((Cmd = 'commit') Or (Cmd = 'import')) And ((O = 'm') Or (O = 'F')) Then Continue;
    SendArg('-' + O);
    If OptV[K] <> '' Then SendArg(OptV[K]);
  End;
  If (Cmd = 'commit') Or (Cmd = 'import') Then
  Begin
    SendArg('-m');
    SendArg(NormalizeLog(M));
  End;
  WorkCmd := (Cmd = 'update') Or (Cmd = 'commit') Or (Cmd = 'add') Or (Cmd = 'remove') Or (Cmd = 'status') Or
    (Cmd = 'log') Or (Cmd = 'diff') Or (Cmd = 'annotate') Or (Cmd = 'tag');
  If WorkCmd Then
  Begin
    SendArg('--');
    If (Cmd = 'tag') And (Length(ArgFiles) > 0) Then
    Begin
      SendArg(ArgFiles[0]);
      DelStr(ArgFiles, 0);
    End;
    SendWorkArgs((Cmd = 'commit') Or (Cmd = 'diff') Or (Cmd = 'update') Or (Cmd = 'status') Or (Cmd = 'add'));
    If IsWorkDir('.') Then SrvSend('Directory .'#10 + ToSlash(RootDir) + '/' + ReadRepos('.') + #10)
    Else SrvSend('Directory .'#10 + ToSlash(RootDir) + #10);
    For K := 0 To High(ArgFiles) Do SendArg(ToSlash(ArgFiles[K]));
  End
  Else
  Begin
    For K := 0 To High(ArgFiles) Do SendArg(ToSlash(ArgFiles[K]));
    If Cmd = 'import' Then
    Begin
      SendImportDir('.', '', ToSlash(ArgFiles[0]));
      SrvSend('Directory .'#10 + ToSlash(RootDir) + '/' + ToSlash(ArgFiles[0]) + #10);
    End
    Else SrvSend('Directory .'#10 + ToSlash(RootDir) + #10);
  End;
  If (Cmd = 'checkout') Or (Cmd = 'export') Then
  Begin
    { le serveur doit savoir ou mettre les modules }
  End;
  SrvSend(ReqName(Cmd) + #10);
  If Not SrvResponses Then ErrCount := ErrCount + 1;
  NetClose;
End;

Procedure RemoteVersion;
Var L : AnsiString;
Begin
  RemoteDone := True;
  SrvStart;
  If Pos(' version ', SrvValid) = 0 Then Exit;
  SrvSend('version'#10);
  Repeat
    L := SrvLine;
    If StartsWith(L, 'M ') Then WrLn('Server: ' + Copy(L, 3, Length(L)))
    Else If StartsWith(L, 'E ') Then ErrLn(Copy(L, 3, Length(L)));
  Until (L = 'ok') Or StartsWith(L, 'error');
  NetClose;
End;

{ ==================================================================== }
{ Partie 14 - Aide (en francais, page de code 850)                      }
{ ==================================================================== }

Procedure H(S : AnsiString);
Begin
  WrLn(S);
End;

Procedure HelpMain;
Begin
  H('Zero CVS ' + ZERO_VERSION + ' : clone de la commande cvs (Concurrent Versions System ' + CVS_VERSION + ')');
  H('');
  H('Usage : cvs [options-cvs] commande [options-commande] [arguments]');
  H('        cvs /?   ou   cvs --help         cette aide');
  H('        cvs -H commande   ou   cvs commande /?   aide d''une commande');
  H('        cvs --help-commands | --help-options | --help-synonyms');
  H('');
  H('Commandes principales :');
  H('  init       cr'#130'e un d'#130'p'#147't (cvs -d C:\CVSROOT init)');
  H('  import     importe un projet (cvs import -m msg module fournisseur version)');
  H('  checkout   extrait une copie de travail (co, get)');
  H('  update     met la copie de travail '#133' jour (up, upd)');
  H('  commit     envoie les modifications au d'#130'p'#147't (ci, com)');
  H('  add, remove, status, log, diff, annotate, tag, rtag, export,');
  H('  history, rlog, rannotate, release, login, logout, version');
  H('');
  H('Le d'#130'p'#147't est un r'#130'pertoire de fichiers RCS (,v), lisible par le cvs');
  H('d''origine : -d C:\CVSROOT, -d :local:C:\CVSROOT, ou la variable CVSROOT.');
  H('Acc'#138's r'#130'seau : -d :pserver:utilisateur@h'#147'te[:port]/chemin (cvs login).');
  H('Sous OS2-Zero, ''cvs /?'' et ''cvs commande /?'' donnent la m'#136'me aide.');
End;

Procedure HelpCommands;
Begin
  H('Commandes de Zero CVS :');
  H('        add          Ajoute un fichier ou un r'#130'pertoire');
  H('        annotate     Montre la r'#130'vision et l''auteur de chaque ligne');
  H('        checkout     Extrait une copie de travail');
  H('        commit       Envoie les modifications au d'#130'p'#147't');
  H('        diff         Diff'#130'rences entre r'#130'visions');
  H('        export       Exporte des fichiers (sans r'#130'pertoires CVS)');
  H('        history      Historique des acc'#138's au d'#130'p'#147't');
  H('        import       Importe des fichiers dans le d'#130'p'#147't (branche du fournisseur)');
  H('        init         Cr'#130'e un d'#130'p'#147't CVS');
  H('        log          Historique des fichiers');
  H('        login        Mot de passe d''un serveur pserver');
  H('        logout       Oublie le mot de passe d''un serveur pserver');
  H('        rannotate    annotate sur des modules du d'#130'p'#147't');
  H('        release      Indique qu''un module n''est plus utilis'#130);
  H('        remove       Retire une entr'#130'e du d'#130'p'#147't');
  H('        rlog         log sur des modules du d'#130'p'#147't');
  H('        rtag         Etiquette sur des modules du d'#130'p'#147't');
  H('        status       Etat des fichiers extraits');
  H('        tag          Etiquette sur les fichiers extraits');
  H('        update       Met la copie de travail '#133' jour');
  H('        version      Version de cvs');
End;

Procedure HelpSynonyms;
Begin
  H('Synonymes des commandes :');
  H('        add          ad new');
  H('        annotate     ann');
  H('        checkout     co get');
  H('        commit       ci com');
  H('        diff         di dif');
  H('        export       exp ex');
  H('        history      hi his');
  H('        import       im imp');
  H('        log          lo');
  H('        login        logon lgn');
  H('        rannotate    rann ra');
  H('        release      re rel');
  H('        remove       delete rm');
  H('        rlog         rl');
  H('        rtag         rt rfreeze');
  H('        status       st stat');
  H('        tag          ta freeze');
  H('        update       up upd');
  H('        version      ve ver');
End;

Procedure HelpOptions;
Begin
  H('Options de CVS (plac'#130'es avant la commande) :');
  H('    -H           Aide d''une commande.');
  H('    -Q           Tr'#138's silencieux.');
  H('    -q           Un peu moins bavard.');
  H('    -r           Fichiers extraits en lecture seule (sans effet sous OS2-Zero).');
  H('    -w           Fichiers extraits en lecture et '#130'criture (par d'#130'faut).');
  H('    -n           Ne change rien sur le disque (essai).');
  H('    -t           Montre ce que fait cvs (trace).');
  H('    -v           Version de CVS.');
  H('    -l           N'''#130'crit pas dans CVSROOT/history.');
  H('    -f           Ne lit pas le fichier ~/.cvsrc.');
  H('    -z #         Compression (accept'#130'e, sans effet).');
  H('    -d CVS_root  Racine du d'#130'p'#147't (remplace $CVSROOT).');
  H('    -e editeur   Editeur des messages (remplace $EDITOR).');
  H('    -s VAR=VAL   Variable utilisateur (accept'#130'e).');
  H('    -T tmpdir    R'#130'pertoire temporaire.');
End;

Procedure CmdHelp(C : AnsiString);
Begin
  If (C = 'add') Then
  Begin
    H('Usage : cvs add [-k rcs-kflag] [-m message] fichiers...');
    H('        -k  mode des mots-cl'#130's (-kb : fichier binaire).');
    H('        -m  description du fichier.');
    H('Un r'#130'pertoire est ajout'#130' tout de suite ; un fichier au prochain commit.');
  End
  Else If C = 'annotate' Then
  Begin
    H('Usage : cvs annotate [-flR] [-r r'#130'v] [-D date] [fichiers...]');
    H('        -l  ce r'#130'pertoire seulement ; -R  r'#130'cursif (d'#130'faut)');
    H('        -f  t'#136'te si l'''#130'tiquette ou la date est absente');
    H('        -r  r'#130'vision ou '#130'tiquette ; -D  date');
  End
  Else If C = 'checkout' Then
  Begin
    H('Usage : cvs checkout [-ANPRcflnps] [-r r'#130'v] [-D date] [-d r'#130'p] [-k kopt] modules...');
    H('        -A  efface les '#130'tiquettes et dates collantes');
    H('        -P  retire les r'#130'pertoires vides');
    H('        -R  r'#130'cursif (d'#130'faut) ; -l  ce r'#130'pertoire seulement');
    H('        -c  affiche le fichier des modules ; -s  idem');
    H('        -f  t'#136'te si l'''#130'tiquette ou la date est absente');
    H('        -p  extrait sur la sortie standard');
    H('        -r  r'#130'vision ou '#130'tiquette (collante, implique -P)');
    H('        -D  date (collante, implique -P)');
    H('        -d  extrait dans ce r'#130'pertoire au lieu du nom du module');
    H('        -k  mode des mots-cl'#130's (collant)');
  End
  Else If C = 'commit' Then
  Begin
    H('Usage : cvs commit [-Rlf] [-m message | -F fichier] [-r r'#130'v] fichiers...');
    H('        -R  r'#130'cursif (d'#130'faut) ; -l  ce r'#130'pertoire seulement');
    H('        -f  force une nouvelle r'#130'vision m'#136'me sans modification');
    H('        -m  message ; -F  message lu dans un fichier');
    H('Sans -m ni -F, l'''#130'diteur (CVSEDITOR, EDITOR, sinon C:\TEDIT.EXE) s''ouvre.');
  End
  Else If C = 'diff' Then
  Begin
    H('Usage : cvs diff [-lR] [-k kopt] [[-r r'#130'v1 | -D date1] [-r r'#130'v2 | -D date2]]');
    H('                 [-u | -U n | -c | -C n] [-N] [-b] [-w] [fichiers...]');
    H('        sans -r : copie de travail contre sa r'#130'vision de base');
    H('        -u  format unifi'#130' ; -c  format contexte ; normal par d'#130'faut');
    H('        -N  fichiers ajout'#130's ou retir'#130's ; -b -w  blancs ignor'#130's');
    H('Code de retour : 1 s''il y a des diff'#130'rences.');
  End
  Else If C = 'export' Then
  Begin
    H('Usage : cvs export [-NRfln] [-r r'#130'v | -D date] [-d r'#130'p] [-k kopt] module...');
    H('        comme checkout, sans les r'#130'pertoires CVS ; -r ou -D obligatoire');
  End
  Else If C = 'history' Then
  Begin
    H('Usage : cvs history [-a] [-c | -e | -o | -T | -x types] [-u util] [-m module]');
    H('        -a  tous les utilisateurs ; -c  validations (M A R) ; -o  extractions');
    H('        -T  '#130'tiquettes ; -e  tout ; -x  types (TOEFWUPCGMAR)');
  End
  Else If C = 'import' Then
  Begin
    H('Usage : cvs import [-d] [-k kopt] [-I ign] [-m msg] [-b branche] module fournisseur version...');
    H('        importe le r'#130'pertoire courant dans le module, sur la branche du');
    H('        fournisseur (1.1.1 par d'#130'faut), avec les '#130'tiquettes donn'#130'es');
  End
  Else If C = 'init' Then
  Begin
    H('Usage : cvs -d racine init');
    H('        cr'#130'e le d'#130'p'#147't (r'#130'pertoire CVSROOT et ses fichiers)');
  End
  Else If (C = 'log') Or (C = 'rlog') Then
  Begin
    H('Usage : cvs ' + C + ' [-lRhtNbS] [-r[r'#130'vs]] [-s '#130'tats] [-w[utilisateurs]] [fichiers...]');
    H('        -h  en-t'#136'te seulement ; -t  en-t'#136'te et description');
    H('        -N  sans les '#130'tiquettes ; -b  branche par d'#130'faut seulement');
    H('        -S  rien pour un fichier sans r'#130'vision choisie');
    H('        -r  r'#130'visions (r'#130'v, r'#130'v1:r'#130'v2, r'#130'v:, :r'#130'v, branche) ; -s  '#130'tats');
    H('        -w  auteurs');
  End
  Else If C = 'login' Then H('Usage : cvs -d :pserver:util@h'#147'te[:port]/chemin login')
  Else If C = 'logout' Then H('Usage : cvs -d :pserver:util@h'#147'te[:port]/chemin logout')
  Else If C = 'rannotate' Then H('Usage : cvs rannotate [-flR] [-r r'#130'v] [-D date] modules...')
  Else If C = 'release' Then H('Usage : cvs release [-d] r'#130'pertoires...')
  Else If C = 'remove' Then
  Begin
    H('Usage : cvs remove [-flR] fichiers...');
    H('        -f  efface aussi le fichier ; -l  ce r'#130'pertoire seulement');
  End
  Else If (C = 'rtag') Or (C = 'tag') Then
  Begin
    If C = 'rtag' Then H('Usage : cvs rtag [-abdFflnR] [-r r'#130'v | -D date] '#130'tiquette modules...')
    Else H('Usage : cvs tag [-bcdFflR] [-r r'#130'v | -D date] '#130'tiquette [fichiers...]');
    H('        -b  cr'#130'e une branche ; -d  retire l''t'#130'tiquette ; -F  d'#130'place');
    H('        -f  t'#136'te si l''t'#130'tiquette ou la date est absente');
    If C = 'tag' Then H('        -c  refuse s''il y a des modifications locales');
  End
  Else If C = 'status' Then
  Begin
    H('Usage : cvs status [-vlR] [fichiers...]');
    H('        -v  avec les '#130'tiquettes ; -l  ce r'#130'pertoire seulement');
  End
  Else If C = 'update' Then
  Begin
    H('Usage : cvs update [-APCdflRp] [-k kopt] [-r r'#130'v] [-D date] [fichiers...]');
    H('        -A  efface les '#130'tiquettes et dates collantes');
    H('        -P  retire les r'#130'pertoires vides ; -d  cr'#130'e les nouveaux r'#130'pertoires');
    H('        -C  remplace les modifications locales par la version du d'#130'p'#147't');
    H('        -f  t'#136'te si l''t'#130'tiquette ou la date est absente');
    H('        -p  sur la sortie standard ; -r  r'#130'vision ou '#130'tiquette ; -D  date');
    H('Lettres : U mis '#133' jour, M modifi'#130', C conflit, A ajout'#130', R retir'#130', ? inconnu.');
  End
  Else If C = 'version' Then H('Usage : cvs version')
  Else HelpMain;
End;

{ ==================================================================== }
{ Partie 15 - Programme principal                                        }
{ ==================================================================== }

Function CanonCmd(C : AnsiString) : AnsiString;
Begin
  Result := C;
  If (C = 'co') Or (C = 'get') Then Result := 'checkout'
  Else If (C = 'up') Or (C = 'upd') Then Result := 'update'
  Else If (C = 'ci') Or (C = 'com') Then Result := 'commit'
  Else If (C = 'ad') Or (C = 'new') Then Result := 'add'
  Else If (C = 'rm') Or (C = 'delete') Then Result := 'remove'
  Else If (C = 'st') Or (C = 'stat') Then Result := 'status'
  Else If C = 'lo' Then Result := 'log'
  Else If (C = 'di') Or (C = 'dif') Then Result := 'diff'
  Else If C = 'ann' Then Result := 'annotate'
  Else If (C = 'ta') Or (C = 'freeze') Then Result := 'tag'
  Else If (C = 'rt') Or (C = 'rfreeze') Then Result := 'rtag'
  Else If (C = 'ex') Or (C = 'exp') Then Result := 'export'
  Else If (C = 'hi') Or (C = 'his') Then Result := 'history'
  Else If (C = 've') Or (C = 'ver') Then Result := 'version'
  Else If (C = 'im') Or (C = 'imp') Then Result := 'import'
  Else If (C = 'logon') Or (C = 'lgn') Then Result := 'login'
  Else If (C = 're') Or (C = 'rel') Then Result := 'release'
  Else If C = 'rl' Then Result := 'rlog'
  Else If (C = 'rann') Or (C = 'ra') Then Result := 'rannotate';
End;

Procedure CvsMain;
Var A, V, Cmd : AnsiString; I, P : LongInt; C : Char; HelpCmd : Boolean;
Const
  GSpec = 'HQqrwtnlvfaxb:T:e:d:z:s:';
Begin
  CmdArgs := ProgramArgs;
  ArgPos := 0;
  NetTrace := GetEnvVar('CVS_ZERO_TRACE');
  CmdName := '';
  HelpCmd := False;
  Cmd := '';
  While ArgPos <= High(CmdArgs) Do
  Begin
    A := CmdArgs[ArgPos];
    If (A = '--help') Or (A = '/?') Or (A = '-?') Then
    Begin
      HelpMain;
      Exit;
    End;
    If A = '--help-commands' Then
    Begin
      HelpCommands;
      Exit;
    End;
    If A = '--help-synonyms' Then
    Begin
      HelpSynonyms;
      Exit;
    End;
    If A = '--help-options' Then
    Begin
      HelpOptions;
      Exit;
    End;
    If A = '--version' Then
    Begin
      WrLn('');
      CmdVersion;
      WrLn('');
      WrLn('Copyright (C) 2026 Sylvain Maltais (OS2-Zero). Zero CVS is an independent');
      WrLn('reimplementation of the CVS command-line client; CVS is free software');
      WrLn('(http://www.nongnu.org/cvs/). Repositories are plain RCS files (,v).');
      WrLn('');
      Exit;
    End;
    If StartsWith(A, '--allow-root=') Or (A = '--') Then
    Begin
      Inc(ArgPos);
      Continue;
    End;
    If (Length(A) < 2) Or (A[1] <> '-') Then Break;
    I := 2;
    While I <= Length(A) Do
    Begin
      C := A[I];
      P := Pos(C, GSpec);
      If (P = 0) Or (C = ':') Then
      Begin
        ErrLn('cvs: invalid option -- ''' + C + '''');
        HelpMain;
        FlushOut;
        Halt(1);
      End;
      V := '';
      If (P < Length(GSpec)) And (GSpec[P + 1] = ':') Then
      Begin
        If I < Length(A) Then V := Copy(A, I + 1, Length(A))
        Else
        Begin
          Inc(ArgPos);
          If ArgPos <= High(CmdArgs) Then V := CmdArgs[ArgPos];
        End;
        I := Length(A);
      End;
      Case C Of
        'H' : HelpCmd := True;
        'Q' : Begin OptQuiet := True; OptVeryQuiet := True; End;
        'q' : OptQuiet := True;
        'n' : Begin OptNoAct := True; OptNoHistory := True; End;
        'l' : OptNoHistory := True;
        't' : OptTrace := True;
        'r' : OptReadOnly := True;
        'v' :
          Begin
            WrLn('');
            CmdVersion;
            WrLn('');
            Exit;
          End;
        'd' :
          Begin
            If Not ParseRoot(V) Then
            Begin
              ErrLn('cvs: Bad CVSROOT: `' + V + '''.');
              FlushOut;
              Halt(1);
            End;
            RootFromOpt := True;
          End;
        'e' : SetEnvVar('CVSEDITOR', V);
        'T' : SetEnvVar('TMPDIR', V);
      End;
      Inc(I);
    End;
    Inc(ArgPos);
  End;
  If ArgPos > High(CmdArgs) Then
  Begin
    If HelpCmd Then
    Begin
      HelpMain;
      Exit;
    End;
    HelpMain;
    ExitCodeVal := 1;
    Exit;
  End;
  Cmd := CanonCmd(CmdArgs[ArgPos]);
  Inc(ArgPos);
  CmdName := Cmd;
  If HelpCmd Then
  Begin
    CmdHelp(Cmd);
    Exit;
  End;
  If (Cmd = 'checkout') Then CmdCheckout(False)
  Else If Cmd = 'export' Then CmdCheckout(True)
  Else If Cmd = 'update' Then CmdUpdate
  Else If Cmd = 'commit' Then CmdCommit
  Else If Cmd = 'add' Then CmdAdd
  Else If Cmd = 'remove' Then CmdRemove
  Else If Cmd = 'status' Then CmdStatus
  Else If Cmd = 'log' Then CmdLog
  Else If Cmd = 'rlog' Then CmdRlog
  Else If Cmd = 'diff' Then CmdDiff
  Else If Cmd = 'annotate' Then CmdAnnotate
  Else If Cmd = 'rannotate' Then CmdRannotate
  Else If Cmd = 'tag' Then CmdTag
  Else If Cmd = 'rtag' Then CmdRtag
  Else If Cmd = 'import' Then CmdImport
  Else If Cmd = 'init' Then CmdInit
  Else If Cmd = 'history' Then CmdHistory
  Else If Cmd = 'release' Then CmdRelease
  Else If Cmd = 'login' Then CmdLogin
  Else If Cmd = 'logout' Then CmdLogout
  Else If Cmd = 'version' Then
  Begin
    GetOpts('');
    If Not RootFromOpt And (GetEnvVar('CVSROOT') = '') And Not IsWorkDir('.') Then CmdVersion
    Else
    Begin
      NeedRoot;
      CmdVersion;
      If Not IsLocal Then RemoteVersion;
    End;
  End
  Else
  Begin
    ErrLn('Unknown command: `' + Cmd + '''');
    ErrLn('');
    HelpCommands;
    FlushOut;
    Halt(1);
  End;
  If (Not IsLocal) And (RootStr <> '') And Not RemoteDone And
    ((Cmd <> 'login') And (Cmd <> 'logout') And (Cmd <> 'version')) Then RemoteCommand(Cmd);
  If ErrCount > 0 Then ExitCodeVal := 1;
End;

Var
  T0 : Int64;

Begin
  InitPlatform;
  SBInit(OutBuf);
  NetIn := '';
  NetPos := 1;
  CvsMain;
  FlushOut;
  { comme cvs : attendre la seconde suivante, pour qu'une modification
    faite tout de suite change la date du fichier (CVS/Entries) }
  If LastWrite > 0 Then
  Begin
    T0 := TickMs;
    While (NowUnix <= LastWrite) And (TickMs - T0 < 2500) Do SleepMs(50);
  End;
  NetClose;
  Halt(ExitCodeVal);
End.
