{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: SVN - Zero SVN, la commande svn d'OS2-Zero : clone du
  client en ligne de commande de Subversion 1.14 (svn checkout, update,
  commit, status, diff, log...).
}

{ SVN.EXE est un programme console (CMD.EXE, Bash, Fenetre OS/2) qui offre
  les commandes du client svn de Subversion 1.14, avec les memes options
  principales, les memes lettres d'etat et les memes sorties. Les messages
  sont ceux de la traduction francaise officielle de Subversion (fr.po) ;
  un message que fr.po ne traduit pas reste en anglais, comme dans svn.
  L'aide (svn help, ou svn /? comme les autres commandes d'OS2-Zero ;
  svn checkout /? = svn help checkout) est propre a Zero SVN et
  entierement en francais.
  Sous OS2-Zero, le francais est la langue par defaut ; LANG=C, LANG=en...
  ou LC_ALL=C donnent les messages anglais d'origine (pour les scripts).
  Sous Linux (essais), le francais demande LANG=fr..., comme svn. Les sorties lisibles par une machine (--xml, lettres
  d'etat, en-tetes de diff "Index:", "@@") sont identiques a celles de svn.

  Organisation du source (un seul fichier, sans unite ni inclusion)
  -----------------------------------------------------------------
    Partie 1  plate-forme : appels du noyau d'OS2-Zero (noms Win32 exportes
              par DOSCALLS.DLL) ou de Linux (Free Pascal, pour les essais
              contre un vrai serveur Subversion) : fichiers, repertoires,
              environnement, processus, console ;
    Partie 2  outils : chaines, chemins, hexadecimal, base64, URL, UTF-8 et
              page de code 850, dates ;
    Partie 3  messages : table anglais -> francais (reprise de fr.po) ;
    Partie 4  empreintes : MD5, HMAC-MD5 (authentification CRAM-MD5) ;
    Partie 5  inflate (zlib) et svndiff : lecture des formats svndiff0 et
              svndiff1 (zlib ; le client n'annonce pas svndiff2, en LZ4,
              que le serveur n'envoie donc jamais) ; ecriture en svndiff0 ;
    Partie 6  reseau : TCP (TCPIP32.DLL / sockets de Linux) et TLS
              (TLS32.DLL, https:// sous OS2-Zero) ;
    Partie 7  ra_svn : protocole de svnserve (svn://) : elements, listes,
              accueil, ANONYMOUS et CRAM-MD5, commandes ;
    Partie 8  ra_dav : HTTP/1.1 et WebDAV/DeltaV de mod_dav_svn (http://,
              https://), protocole "HTTP v2" de Subversion 1.7 et plus :
              OPTIONS, PROPFIND, REPORT (update-report send-all,
              log-report, get-locks), GET, POST create-txn-with-props, PUT
              (svndiff0), MKCOL, DELETE, COPY, PROPPATCH, MERGE, LOCK ;
    Partie 9  couche d'acces commune (RA) : derniere revision, revision a
              une date, type d'un chemin, fichier, repertoire, historique,
              rapport et editeur de mise a jour, validation, verrous ;
    Partie 10 copie de travail : lecture et ecriture du repertoire .svn ;
    Partie 11 traduction des fins de ligne (svn:eol-style) et des mots-cles
              (svn:keywords), detection des fichiers binaires ;
    Partie 12 differences (plus longue sous-suite commune), diff unifie,
              fusion a trois voies (conflits <<<<<<< ======= >>>>>>>) ;
    Partie 13 editeur de mise a jour : checkout, update, switch, export,
              status -u, diff et merge entre revisions ;
    Partie 14 commandes ; Partie 15 aide ; Partie 16 programme principal.

  Copie de travail (format de Zero SVN)
  -------------------------------------
  Subversion 1.7 et plus garde l'etat d'une copie de travail dans une base
  SQLite (.svn/wc.db). Zero SVN n'a pas de moteur SQLite : il garde le
  meme modele (une seule racine .svn, couches BASE / WORKING / ACTUAL,
  textes de base) dans un fichier texte :
    .svn/format          "Zero SVN 1" (le svn d'origine ne lit pas cette
                         copie de travail, et Zero SVN ne lit pas une
                         copie de svn : refaire un checkout) ;
    .svn/entries         une ligne par noeud, champs separes par des
                         tabulations, caracteres speciaux en %XX :
                         chemin (UTF-8, '/'), type, revision de base,
                         chemin dans le depot, revision, date et auteur de
                         la derniere modification, MD5 du texte de base,
                         profondeur, presence, operation locale (ajout,
                         suppression, remplacement), copie (source, rev,
                         MD5, proprietes), proprietes de base et de travail
                         (format "hash dump" de svn), conflits, verrou,
                         liste de modifications, taille et date du
                         fichier de travail quand il est egal a la base,
                         deplacement (moved-from / moved-to) ;
    .svn/pristine/XX/<md5>.svn-base   textes de base (forme du depot) ;
    .svn/tmp/            fichiers temporaires (et, pour un conflit de
                         proprietes, les proprietes de l'ancienne base,
                         lues par resolve --accept base).
  La premiere ligne de .svn/entries donne l'URL de la racine du depot,
  l'UUID et le chemin de la racine de la copie.

  Acces aux depots
  ----------------
  svn://hote[:port]/chemin (svnserve, protocole ra_svn, ANONYMOUS ou
  CRAM-MD5), http:// et https:// (Apache et mod_dav_svn 1.7 ou plus,
  authentification Basic). file:// n'est pas pris en charge (le format
  FSFS des depots locaux demande un moteur de base de donnees) : utiliser
  svnserve.
  Identifiants : --username, --password, sinon le cache
  (C:\SVN\AUTH sous OS2-Zero, ~/.subversion/auth sous Linux, meme format
  que svn), sinon une question a la console (mot de passe non affiche) ;
  --non-interactive l'interdit, --no-auth-cache n'ecrit rien.
  Les noms de fichiers sont gardes en UTF-8 (comme Subversion) et convertis
  en page de code 850 sur le disque et a l'ecran d'OS2-Zero.

  Limites
  -------
  Pas de file://, pas de svn:externals (ignores), pas de svn patch ni
  svn auth, pas de fusion ni de diff entre deux URL differentes ; la
  resolution interactive des conflits se limite a reporter (p), garder
  sa version (mf), prendre celle du depot (tf) ou marquer resolu (r) ;
  https:// seulement sous OS2-Zero (TLS32.DLL), pas dans l'essai Linux.
  L'ordre des attributs XML et des lignes de status -u depend chez svn
  d'une table de hachage (il change d'une execution a l'autre) : Zero SVN
  garde un ordre fixe.

  Se compile avec OS2PC (os2pc -Q SVN.PAS SVN.EXE) et avec Free Pascal sous
  Linux (fpc -Mobjfpc SVN.PAS), ou il se compare directement au vrai svn.
}

Program Svn;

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
  SVN_VERSION = '1.14.3';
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

{ egalite sans tenir compte de la casse (ASCII) }
Function SameNoCase(Const A, B : AnsiString) : Boolean;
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
Function TrueName(Const P : AnsiString) : AnsiString;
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

{$IFDEF OS2PC}
Function KbdCharIn(PKey, Wait, H : LongInt) : LongInt; External 'KBDCALLS';
{$ENDIF}

{ taille et date de modification d'un fichier (secondes ; 0 : inconnu) }
Function FileStamp(Const Path : AnsiString; Var Size, MTime : Int64) : Boolean;
{$IFDEF OS2PC}
Var Fd : TFindData; H : LongInt;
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

Function Utf8ToCon(Const S : AnsiString) : AnsiString;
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

{ chaine d'un octet : sous OS2PC, Chr(0) converti en chaine donne une
  chaine vide ; les donnees binaires passent par ici }
Function ChrS(B : LongInt) : AnsiString;
Begin
  SetLength(Result, 1);
  Result[1] := Chr(B And 255);
End;

{ ---- page de code 850 -> UTF-8 ---- }

Function Cp850ToUtf8(Const S : AnsiString) : AnsiString;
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

Function IsUtf8(Const S : AnsiString) : Boolean;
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
Function U2N(Const S : AnsiString) : AnsiString;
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
Function N2U(Const S : AnsiString) : AnsiString;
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

Procedure FlushOut;
Begin
  If OutBuf.L > 0 Then OutRaw(1, SBText(OutBuf));
  SBInit(OutBuf);
End;

Procedure Wr(Const S : AnsiString);
Begin
  SBAdd(OutBuf, S);
  If OutBuf.L > 8192 Then FlushOut;
End;

Procedure WrLn(Const S : AnsiString);
Begin
  Wr(S);
  Wr(#10);
End;

Procedure ErrOut(Const S : AnsiString);
Begin
  FlushOut;
  OutRaw(2, S);
End;

Procedure ErrLn(Const S : AnsiString);
Begin
  ErrOut(S + #10);
End;

{ copie neuve d'une chaine (sous OS2PC, une chaine rendue par une chaine
  de fonctions peut avoir un compte de references trop bas : on garde une
  copie a soi quand le texte doit vivre longtemps) }
Function StrClone(Const S : AnsiString) : AnsiString;
Begin
  Result := '';
  SetLength(Result, Length(S));
  If Length(S) > 0 Then Move(S[1], Result[1], Length(S));
End;

{ "%s" remplaces dans l'ordre }
Function FmtA(Const F : AnsiString; Const A : TStrArr) : AnsiString;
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

Function Fmt1(Const F, A : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 1);
  V[0] := A;
  Result := FmtA(F, V);
End;

Function Fmt2(Const F, A, B : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 2);
  V[0] := A; V[1] := B;
  Result := FmtA(F, V);
End;

Function Fmt3(Const F, A, B, C : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 3);
  V[0] := A; V[1] := B; V[2] := C;
  Result := FmtA(F, V);
End;

Function Fmt4(Const F, A, B, C, D : AnsiString) : AnsiString;
Var V : TStrArr;
Begin
  SetLength(V, 4);
  V[0] := A; V[1] := B; V[2] := C; V[3] := D;
  Result := FmtA(F, V);
End;

Function PadLeft(Const S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := ' ' + Result;
End;

Function PadRight(Const S : AnsiString; N : LongInt) : AnsiString;
Begin
  Result := S;
  While Length(Result) < N Do Result := Result + ' ';
End;

{ position de Sub dans S a partir de From }
Function PosFrom(Const Sub, S : AnsiString; From : LongInt) : LongInt;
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
Function UriEncode(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '!', '$', '&', '''', '(', ')', '*', '+', ',',
       '-', '.', '/', ':', '=', '@', '_', '~'] Then Result := Result + S[K]
    Else Result := Result + '%' + UpperS(HexStr(S[K]));
End;

{ a/b + c -> a/b/c ; '' + c -> c }
Function RJoin(Const A, B : AnsiString) : AnsiString;
Begin
  If A = '' Then Result := B
  Else If B = '' Then Result := A
  Else If A[Length(A)] = '/' Then Result := A + B
  Else Result := A + '/' + B;
End;

Function RDir(Const P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '/') Do Dec(K);
  If K = 0 Then Result := '' Else Result := Copy(P, 1, K - 1);
End;

Function RBase(Const P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '/') Do Dec(K);
  Result := Copy(P, K + 1, Length(P));
End;

{ P est-il Anc ou sous Anc ? }
Function RIsAncestor(Const Anc, P : AnsiString) : Boolean;
Begin
  If Anc = '' Then Result := True
  Else Result := (P = Anc) Or ((Length(P) > Length(Anc)) And (Copy(P, 1, Length(Anc)) = Anc) And (P[Length(Anc) + 1] = '/'));
End;

{ chemin de P relatif a Anc ('' si egal) }
Function RSkip(Const Anc, P : AnsiString) : AnsiString;
Begin
  If Anc = '' Then Result := P
  Else If P = Anc Then Result := ''
  Else Result := Copy(P, Length(Anc) + 2, Length(P));
End;

Function RCanon(Const P : AnsiString) : AnsiString;
Var Parts : TStrArr; K : LongInt;
Begin
  Parts := SplitStr(ReplaceChar(P, '\', '/'), '/');
  Result := '';
  For K := 0 To High(Parts) Do
    If (Parts[K] <> '') And (Parts[K] <> '.') Then Result := RJoin(Result, Parts[K]);
End;

{ comparaison des chemins de svn : '/' avant les autres caracteres }
Function PathCmp(Const A, B : AnsiString) : LongInt;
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

Function IsUrl(Const S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  K := Pos('://', S);
  Result := (K > 1);
  If Result Then
    For K := 1 To K - 1 Do
      If Not (S[K] In ['a'..'z', 'A'..'Z', '+', '0'..'9']) Then Result := False;
End;

Function ParseUrl(Const S : AnsiString; Var U : TUrl) : Boolean;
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
Function CanonUrl(Const S : AnsiString) : AnsiString;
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
Function UrlJoin(Const Url, Rel : AnsiString) : AnsiString;
Begin
  If Rel = '' Then Result := Url
  Else Result := Url + '/' + UriEncode(Rel);
End;

{ chemin (decode) de Url sous Root ; '' si egal ; #1 si Url n'est pas
  sous Root }
Function UrlSkip(Const Root, Url : AnsiString) : AnsiString;
Var A, B : TUrl;
Begin
  Result := #1;
  If Not ParseUrl(Root, A) Or Not ParseUrl(Url, B) Then Exit;
  If (A.Scheme <> B.Scheme) Or (A.Host <> B.Host) Then Exit;
  If Not RIsAncestor(A.Path, B.Path) Then Exit;
  Result := RSkip(A.Path, B.Path);
End;

Function UrlPathPart(Const Url : AnsiString) : AnsiString;
Var U : TUrl;
Begin
  If ParseUrl(Url, U) Then Result := U.Path Else Result := '';
End;

Function UrlDirName(Const Url : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := Length(Url);
  While (K > 0) And (Url[K] <> '/') Do Dec(K);
  If (K > 0) And (K > Pos('://', Url) + 2) Then Result := Copy(Url, 1, K - 1) Else Result := Url;
End;

Function UrlBaseName(Const Url : AnsiString) : AnsiString;
Begin
  Result := RBase(UrlPathPart(Url));
End;

{ ==================================================================== }
{ Partie 3 - Messages : francais (traduction officielle de Subversion,   }
{            fr.po) ou anglais (LANG=C, LANG=en..., LC_ALL=C)            }
{ ==================================================================== }

Var
  LangFr : Boolean;
  TrEn, TrFr : TStrArr;
  TrHash : Array[0..1023] Of LongInt;
  TrNext : TIntArr;

Function TrKey(Const S : AnsiString) : LongInt;
Var K : LongInt; H : LongWord;
Begin
  H := 5381;
  For K := 1 To Length(S) Do H := (H * 33) Xor Ord(S[K]);
  Result := H And 1023;
End;

Procedure TrAdd(Const En, Fr : AnsiString);
Var N, H : LongInt;
Begin
  N := Length(TrEn);
  SetLength(TrEn, N + 1);
  SetLength(TrFr, N + 1);
  SetLength(TrNext, N + 1);
  TrEn[N] := En;
{$IFDEF OS2PC}
  { la police de PM n'a pas le A accent grave majuscule : A simple }
  TrFr[N] := ReplaceAll(Fr, #183, 'A');
{$ELSE}
  TrFr[N] := Cp850ToUtf8(Fr);
  { la page 850 n'a pas le "oe" lie de "noeud" }
  TrFr[N] := ReplaceAll(ReplaceAll(TrFr[N], 'noeud', 'n'#197#147'ud'), 'Noeud', 'N'#197#147'ud');
{$ENDIF}
  H := TrKey(En);
  TrNext[N] := TrHash[H];
  TrHash[H] := N;
End;

{ texte traduit (les %s restent a remplacer) }
Function Tr(Const S : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := S;
  If Not LangFr Then Exit;
  K := TrHash[TrKey(S)];
  While K >= 0 Do
  Begin
    If TrEn[K] = S Then
    Begin
      Result := TrFr[K];
      Exit;
    End;
    K := TrNext[K];
  End;
End;

Procedure InitTrTable; Forward;

Procedure InitLang;
Var L : AnsiString; K : LongInt;
Begin
  For K := 0 To 1023 Do TrHash[K] := -1;
  L := GetEnvVar('LC_ALL');
  If L = '' Then L := GetEnvVar('LC_MESSAGES');
  If L = '' Then L := GetEnvVar('LANG');
  L := LowerS(L);
  LangFr := Not ((L = 'c') Or (L = 'posix') Or StartsWith(L, 'c.') Or StartsWith(L, 'en'));
{$IFNDEF OS2PC}
  { Linux : comme svn, francais seulement si la langue le demande }
  LangFr := StartsWith(L, 'fr');
{$ENDIF}
  If LangFr Then InitTrTable;
End;

{ ---- erreurs ---- }

Var
  ErrChain : TStrArr;          { "E170013: ..." du plus general au detail }
  FatalHook : Boolean;         { une copie de travail est a enregistrer }
  WarnCount : LongInt;

Procedure SaveWcOnFatal; Forward;

Function ECode(Code : LongInt) : AnsiString;
Begin
  Result := IStr(Code);
  While Length(Result) < 6 Do Result := '0' + Result;
  Result := 'E' + Result;
End;

{ ajoute une erreur a la chaine en cours }
Procedure ErrPush(Code : LongInt; Const Msg : AnsiString);
Begin
  AddStr(ErrChain, ECode(Code) + ': ' + Msg);
End;

{ affiche les erreurs et quitte (code 1) }
Var
  ErrHead : AnsiString;        { "Commit failed (details follow):" }

Procedure FatalChain;
Var K : LongInt;
Begin
  If FatalHook Then SaveWcOnFatal;
  FlushOut;
  If (ErrHead <> '') And (Length(ErrChain) > 0) Then
    ErrLn('svn: ' + Copy(ErrChain[0], 1, 7) + ': ' + ErrHead);
  For K := 0 To High(ErrChain) Do ErrLn('svn: ' + ErrChain[K]);
  Halt(1);
End;

Procedure Fatal(Code : LongInt; Const Msg : AnsiString);
Begin
  ErrPush(Code, Msg);
  FatalChain;
End;

{ avertissement (svn: warning: W155010: ...) }
Procedure Warn(Code : LongInt; Const Msg : AnsiString);
Var S : AnsiString;
Begin
  S := IStr(Code);
  While Length(S) < 6 Do S := '0' + S;
  ErrLn(Fmt3(Tr('%swarning: W%s: %s'), 'svn: ', S, Msg));
  Inc(WarnCount);
End;

{ "'chemin'" pour les messages }
Function Q(Const S : AnsiString) : AnsiString;
Begin
  Result := '''' + S + '''';
End;
{ ==================================================================== }
{ 03z : traductions francaises (tirees du fr.po de Subversion 1.14,     }
{       completees pour les messages propres a Zero SVN)                }
{ ==================================================================== }

Procedure InitTrTable;
Begin
  TrAdd('   compiled for OS2-Zero with OS2PC',
    '   compil'#130' pour OS2-Zero avec OS2PC');
  TrAdd('   compiled with Free Pascal (test build for Linux)',
    '   compil'#130' avec Free Pascal (version d''essai pour Linux)');
  TrAdd('  Property conflicts: %s',
    '  Conflits de propri'#130't'#130's'#255': %s');
  TrAdd('  Skipped paths: %s',
    '  Chemins omis'#255': %s');
  TrAdd('  Text conflicts: %s',
    '  Conflits textuels'#255': %s');
  TrAdd('  Tree conflicts: %s',
    '  Arborescences en conflit'#255': %s');
  TrAdd('  Updated ''%s'' to r%s.',
    '''%s'' actualis'#130' '#133' la r'#130'vision %s.');
  TrAdd(' (Zero SVN: file:// is not supported, use svnserve and svn://)',
    ' (Zero SVN : file:// n''est pas pris en charge, utilisez svnserve et svn://)');
  TrAdd(' (from %s:%s)',
    ' (de %s:%s)');
  TrAdd('%s line',
    '%s ligne');
  TrAdd('%s lines',
    '%s lignes');
  TrAdd('%swarning: W%s: %s',
    '%savertissement W%s'#255': %s');
  TrAdd('''%s'' already exists and is not a directory',
    '''%s'' existe d'#130'j'#133' et n''est pas un r'#130'pertoire');
  TrAdd('''%s'' does not appear to be a URL',
    '''%s'' ne semble pas '#136'tre une URL');
  TrAdd('''%s'' does not exist in revision %s',
    '''%s'' n''existe pas '#133' la r'#130'vision %s');
  TrAdd('''%s'' has local modifications -- commit or revert them first',
    '''%s'' a des modifications locales -- les confirmer (commit) ou les annuler (revert) d''abord');
  TrAdd('''%s'' has no base revision until it is committed',
    '''%s'' n''a pas de r'#130'vision de base jusqu'''#133' sa propagation (commit)');
  TrAdd('''%s'' is already a working copy for a different URL',
    '''%s'' est d'#130'j'#133' une copie de travail pour une autre URL');
  TrAdd('''%s'' is already under version control',
    '''%s'' est d'#130'j'#133' sous gestionnaire de version');
  TrAdd('''%s'' is not a file',
    '''%s'' n''est pas un fichier');
  TrAdd('''%s'' is not a local path',
    '''%s'' n''est pas chemin local');
  TrAdd('''%s'' is not a valid --accept value',
    '''%s'' n''est pas valide pour --accept');
  TrAdd('''%s'' is not a valid depth; try ''empty'', ''files'', ''immediates'', or ''infinity''',
    '''%s'' n''est pas un profondeur valide'#255'; essayer ''empty'' (vide), ''files'' (fichiers), ''immediates'' (imm'#130'diat) ou ''infinity'' (infini)');
  TrAdd('''%s'' is not a working copy',
    '''%s'' n''est pas une copie de travail');
  TrAdd('''%s'' is not locked in the repository',
    '''%s'' n''est pas verrouill'#130' dans le d'#130'p'#147't');
  TrAdd('''%s'' is not locked in this working copy',
    '''%s'' n''est pas verrouill'#130' dans cette copie de travail');
  TrAdd('''%s'' is not under version control',
    '''%s'' n''est pas versionn'#130);
  TrAdd('''%s'' is scheduled for addition, but is missing',
    '''%s'' doit '#136'tre ajout'#130', mais n''existe pas');
  TrAdd('''%s'' locked by user ''%s''.',
    '''%s'' verrouill'#130' par l''utilisateur ''%s''.');
  TrAdd('''%s'' not found',
    '''%s'' pas trouv'#130);
  TrAdd('''%s'' refers to a directory',
    '''%s'' r'#130'f'#130'rence un r'#130'pertoire');
  TrAdd('''%s'' shares no common ancestry with ''%s''',
    '''%s'' n''a pas d''anc'#136'tre commun avec ''%s''');
  TrAdd('''%s'' unlocked.',
    '''%s'' d'#130'verrouill'#130'.');
  TrAdd('(no author)',
    '(pas d''auteur)');
  TrAdd('(no date)',
    '(pas de date)');
  TrAdd('(revision %s)',
    '(r'#130'vision %s)');
  TrAdd('(working copy)',
    '(copie de travail)');
  TrAdd('--- Merging r%s into ''%s'':',
    '--- Fusion de r%s dans ''%s'':');
  TrAdd('--- Merging r%s through r%s into ''%s'':',
    '--- Fusion de r%s '#133' r%s dans ''%s'':');
  TrAdd('--- Recording mergeinfo for merge of r%s into ''%s'':',
    '--- Stockage des informations de fusion (mergeinfo) de r%s dans ''%s'''#255':b');
  TrAdd('--- Recording mergeinfo for merge of r%s through r%s into ''%s'':',
    '--- Stockage des informations de fusion (mergeinfo) de r%s '#133' r%s dans ''%s'''#255':');
  TrAdd('--- Recording mergeinfo for reverse merge of r%s into ''%s'':',
    '--- Stockage des informations de fusion (mergeinfo) inverse de r%s vers ''%s'''#255':');
  TrAdd('--- Recording mergeinfo for reverse merge of r%s through r%s into ''%s'':',
    '--- Stockage des informations de fusion (mergeinfo) inverse de r%s '#133' r%s dans ''%s'''#255':');
  TrAdd('--- Reverse-merging r%s into ''%s'':',
    '--- Fusion inverse de r%s dans ''%s'''#255':');
  TrAdd('--- Reverse-merging r%s through r%s into ''%s'':',
    '--- Fusion inverse de r%s '#133' r%s dans ''%s'''#255':');
  TrAdd('Aborting commit: ''%s'' remains in conflict',
    'Arr'#136't de la propagation'#255': ''%s'' demeure en conflit');
  TrAdd('Access to ''%s'' forbidden',
    'Acc'#138's '#133' ''%s'' interdit');
  TrAdd('Adding         %s',
    'Ajout          %s');
  TrAdd('Adding  (bin)  %s',
    'Ajout   (bin)  %s');
  TrAdd('At revision %s.',
    #183' la r'#130'vision %s.');
  TrAdd('Attempting to delete nonexistent property ''%s'' on ''%s''',
    'Tentative d''effacer une propri'#130't'#130' inconnue ''%s'' sur ''%s''');
  TrAdd('Authentication realm: %s',
    'Domaine d''authentification'#255': %s');
  TrAdd('Can''t connect to host ''%s''',
    'Impossible de se connecter '#133' l''h'#147'te ''%s''');
  TrAdd('Can''t get password',
    'Impossible d''obtenir le mot de passe');
  TrAdd('Can''t open file ''%s''',
    'Impossible d''ouvrir le fichier ''%s''');
  TrAdd('Can''t stat ''%s''',
    '''%s'' n''est pas consultable (stat)');
  TrAdd('Cannot calculate blame information for binary file ''%s''',
    'Blame non calculable sur le fichier binaire ''%s''');
  TrAdd('Cannot copy path ''%s'' into its own child ''%s''',
    'Le chemin ''%s'' ne peut '#136'tre copi'#130' dans son propre descendant ''%s''');
  TrAdd('Cannot merge into mixed-revision working copy [%s:%s]; try updating first',
    'Impossible de fusionner (merge) dans un copie de travail avec des r'#130'visions multiples [%s:%s]'#255'; Faire une mise '#133' jour (update) d''abord');
  TrAdd('Cannot mix repository and working copy targets',
    'Impossible de m'#130'langer des cibles de d'#130'p'#147't et de copie de travail');
  TrAdd('Cannot negotiate authentication mechanism',
    'Impossible de n'#130'gocier de m'#130'canisme d''authentification');
  TrAdd('Cannot set ''%s'' on a directory (''%s'')',
    'D'#130'finition de ''%s'' sur un r'#130'pertoire (''%s'') impossible');
  TrAdd('Cannot set ''%s'' on a file (''%s'')',
    'D'#130'finition de ''%s'' sur un fichier (''%s'') impossible');
  TrAdd('Changed paths:',
    'Chemins modifi'#130's'#255':');
  TrAdd('Changelist: %s',
    'Liste de changements'#255': %s');
  TrAdd('Checked out revision %s.',
    'R'#130'vision %s extraite.');
  TrAdd('Checksum: %s',
    'Somme de contr'#147'le'#255': %s');
  TrAdd('Commit failed (details follow):',
    #144'chec de la propagation (commit), d'#130'tails'#255': ');
  TrAdd('Committed revision %s.',
    'R'#130'vision %s propag'#130'e.');
  TrAdd('Committing transaction...',
    'Transaction de propagation...');
  TrAdd('Conflict Current Base File: %s',
    'Fichier de base courant du conflit'#255': %s');
  TrAdd('Conflict Previous Base File: %s',
    'Fichier de base pr'#130'c'#130'dent du conflit'#255': %s');
  TrAdd('Conflict Previous Working File: %s',
    'Fichier de travail pr'#130'c'#130'dent du conflit'#255': %s');
  TrAdd('Conflict Properties File: %s',
    'Fichier de propri'#130't'#130's du conflit'#255': %s');
  TrAdd('Connection refused',
    'Connexion refus'#130'e');
  TrAdd('Connection timed out',
    'Connection expir'#130'e');
  TrAdd('Copied From Rev: %s',
    'Copi'#130' '#133' partir de la r'#130'vision'#255': %s');
  TrAdd('Copied From URL: %s',
    'Copi'#130' '#133' partir de l''URL'#255': %s');
  TrAdd('Could not add all targets because some targets are already versioned',
    'Impossible d''ajouter toutes les cibles car certaines sont d'#130'j'#133' versionn'#130'es');
  TrAdd('Could not add all targets because some targets don''t exist',
    'Impossible d''ajouter toutes les cibles car certaines n''existent pas');
  TrAdd('Could not cat all targets because some targets are directories',
    'Impossible d''afficher (cat) toutes les cibles car certaines sont des r'#130'pertoires');
  TrAdd('Could not cat all targets because some targets are not versioned',
    'Impossible d''afficher (cat) toutes les cibles car certaines n''existent pas');
  TrAdd('Could not display info for all targets because some targets don''t exist',
    'Impossible d''afficher les information (info) sur toutes les cibles car certaines n''existent pas');
  TrAdd('Could not list all targets because some targets don''t exist',
    'Impossible de lister (list) toutes les cibles car certaines n''existent pas');
  TrAdd('Could not use external editor to fetch log message; consider setting the $SVN_EDITOR environment variable or using the --message (-m) or --file (-F) options',
    'Pas d'''#130'diteur externe pour d'#130'finir l''entr'#130'e du journal; d'#130'finir la variable d''environnement SVN_EDITOR ou utiliser --message (-m) ou --file (-F)');
  TrAdd('Deleting       %s',
    'Suppression    %s');
  TrAdd('Depth: empty',
    'Profondeur'#255': vide');
  TrAdd('Depth: files',
    'Profondeur'#255': fichiers');
  TrAdd('Depth: immediates',
    'Profondeur'#255': imm'#130'diates');
  TrAdd('Destination directory exists; please remove the directory or use --force to overwrite',
    'Le r'#130'pertoire de destination existe'#255'; Enlever le r'#130'pertoire ou utiliser --force pour l'''#130'craser');
  TrAdd('Explicit target argument required',
    'Argument cible explicite requis');
  TrAdd('Export complete.',
    'Fin d''exportation.');
  TrAdd('Exported revision %s.',
    'Export'#130' '#133' la r'#130'vision %s.');
  TrAdd('File not found: revision %s, path ''%s''',
    'Fichier non trouv'#130#255': r'#130'vision %s, chemin ''%s''');
  TrAdd('Illegal repository URL ''%s''',
    'URL de d'#130'p'#147't svn ill'#130'gale ''%s''');
  TrAdd('Illegal target for the requested operation',
    'Cible ill'#130'gale pour l''op'#130'ration demand'#130'e');
  TrAdd('Invalid URL ''%s''',
    'URL invalide ''%s''');
  TrAdd('Invalid source URL prefix: ''%s'' (does not overlap target''s URL ''%s'')',
    'Pr'#130'fix de l''URL source invalide : ''%s'' (pas de partie commune avec l''URL cible ''%s'')');
  TrAdd('Last Changed Author: %s',
    'Auteur de la derni'#138're modification'#255': %s');
  TrAdd('Last Changed Date: %s',
    'Date de la derni'#138're modification: %s');
  TrAdd('Last Changed Rev: %s',
    'R'#130'vision de la derni'#138're modification'#255': %s');
  TrAdd('Lock Created: %s',
    'Verrou cr'#130#130': %s');
  TrAdd('Lock Owner: %s',
    'Propri'#130'taire du verrou'#255': %s');
  TrAdd('Lock Token: %s',
    'Nom de verrou'#255': %s');
  TrAdd('Lock request failed: %s %s',
    #144'chec de la demande de verrouillage: %s %s');
  TrAdd('Malformed network data',
    'Donn'#130'e du r'#130'seau malform'#130'e');
  TrAdd('Moves between the working copy and the repository are not supported',
    'Les d'#130'placements (move) entre copie de travail et d'#130'p'#147't ne sont pas support'#130's');
  TrAdd('Multiple revision arguments encountered; can''t specify -c twice, or both -c and -r',
    'Arguments de r'#130'vision multiples'#255': ne pas r'#130'p'#130'ter -c, ou utiliser '#133' la fois -c et -r');
  TrAdd('Must specify the revision as a number, a date or ''HEAD'' when operating on a revision property',
    'Pr'#130'ciser explicitement la r'#130'vision par un num'#130'ro, une date ou ''HEAD'' pour acc'#130'der '#133' une propri'#130't'#130' de r'#130'vision');
  TrAdd('Name: %s',
    'Nom'#255': %s');
  TrAdd('Network connection closed unexpectedly',
    'La connexion r'#130'seau a '#130't'#130' ferm'#130'e de fa'#135'on inattendue');
  TrAdd('No changes to property ''%s'' on ''%s''',
    'Pas de modification de la propri'#130't'#130' ''%s'' sur ''%s''');
  TrAdd('No changes to property ''%s'' on revision %s',
    'Pas de modification de la propri'#130't'#130' ''%s'' '#133' la r'#130'vision %s');
  TrAdd('No such revision %s',
    'Pas de r'#130'vision %s');
  TrAdd('Node Kind: directory',
    'Type de noeud'#255': r'#130'pertoire');
  TrAdd('Node Kind: file',
    'Type de noeud'#255': fichier');
  TrAdd('Node Kind: none',
    'Type de noeud'#255': aucun');
  TrAdd('Non-numeric change argument (%s) given to -c',
    'Argument non num'#130'rique (%s) donn'#130' '#133' l''option -c');
  TrAdd('Non-string as part of file contents',
    'Partie non cha'#140'ne comme contenu de fichier');
  TrAdd('None of the environment variables SVN_EDITOR, VISUAL or EDITOR are set, and no ''editor-cmd'' run-time configuration option was found',
    'Aucune variable d''environnement (SVN_EDITOR, VISUAL ou EDITOR) ni d''option de configuration ''editor-cmd'' n''a '#130't'#130' trouv'#130'e');
  TrAdd('Not all required revisions are specified',
    'Toutes les r'#130'visions requises ne sont pas pr'#130'cis'#130'es');
  TrAdd('Not enough arguments provided',
    'Nombre d''arguments insuffisant');
  TrAdd('POST request did not return transaction information',
    'La requ'#136'te POST n''a pas retourn'#130' d''information de transaction');
  TrAdd('Password for ''%s'': ',
    'Mot de passe pour ''%s'''#255': ');
  TrAdd('Path ''%s'' already exists',
    'Le chemin ''%s'' existe d'#130'j'#133);
  TrAdd('Path ''%s'' does not exist',
    'Le chemin ''%s'' n''existe pas');
  TrAdd('Path ''%s'' does not exist in revision %s',
    'Le chemin ''%s'' n''existe pas '#133' la r'#130'vision %s');
  TrAdd('Path ''%s'' does not share common version control ancestry with the requested switch location.  Use --ignore-ancestry to disable this check.',
    'Le chemin ''%s'' ne partage pas d''anc'#136'tre commun avec la destination de bascule'#10'(switch).  Utiliser --ignore-ancestry pour d'#130'sactiver cette v'#130'rification.');
  TrAdd('Path ''%s'' has no committed revision',
    'Chemin ''%s'' sans r'#130'vision propag'#130'e');
  TrAdd('Path ''%s'' is not a directory',
    'Le chemin ''%s'' n''est pas un r'#130'pertoire');
  TrAdd('Path ''%s'' not found in revision %s',
    'Chemin ''%s'' non trouv'#130' '#133' la r'#130'vision %s');
  TrAdd('Path ''%s'' not present',
    'Le chemin ''%s'' n''existe pas');
  TrAdd('Path: %s',
    'Chemin'#255': %s');
  TrAdd('Properties on ''%s'':',
    'Propri'#130't'#130's sur ''%s''');
  TrAdd('Property ''%s'' not found on revision %s',
    'Propri'#130't'#130' ''%s'' absente '#133' la r'#130'vision %s');
  TrAdd('Replacing      %s',
    'Remplacement   %s');
  TrAdd('Repository Root: %s',
    'Racine du d'#130'p'#147't'#255': %s');
  TrAdd('Repository UUID ''%s'' doesn''t match expected UUID ''%s''',
    'UUID du d'#130'p'#147't source ''%s'' diff'#130'rent de celui attendu ''%s''');
  TrAdd('Repository UUID: %s',
    'UUID du d'#130'p'#147't'#255': %s');
  TrAdd('Resolved conflicted state of ''%s''',
    'Conflit sur ''%s'' r'#130'solu');
  TrAdd('Restored ''%s''',
    '''%s'' restaur'#130);
  TrAdd('Reverted ''%s''',
    '''%s'' r'#130'initialis'#130);
  TrAdd('Revision: %s',
    'R'#130'vision'#255': %s');
  TrAdd('Schedule: add',
    'T'#131'che programm'#130'e'#255': ajout');
  TrAdd('Schedule: delete',
    'T'#131'che programm'#130'e'#255': suppression');
  TrAdd('Schedule: normal',
    'T'#131'che programm'#130'e'#255': normale');
  TrAdd('Schedule: replace',
    'T'#131'che programm'#130'e'#255': remplacement');
  TrAdd('Sending        %s',
    'Envoi          %s');
  TrAdd('Set new value for property ''%s'' on ''%s''',
    'Nouvelle valeur d'#130'finie pour la propri'#130't'#130' ''%s'' sur ''%s''');
  TrAdd('Set new value for property ''%s'' on revision %s',
    'Nouvelle valeur de la propri'#130't'#130' ''%s'' d'#130'finie '#133' la r'#130'vision %s');
  TrAdd('Skipped ''%s''',
    '''%s'' omis');
  TrAdd('Skipped missing target: ''%s''',
    'Cible manquante omise'#255': ''%s''');
  TrAdd('Status against revision: ',
    #144'tat par rapport '#133' la r'#130'vision ');
  TrAdd('Store password unencrypted (yes/no)? ',
    'Stockage en clair du mot de passe (oui/non)'#255'?');
  TrAdd('Summary of conflicts:',
    'R'#130'sum'#130' des conflits'#255':');
  TrAdd('Summary of updates:',
    'R'#130'sum'#130' des mises '#133' jour'#255':');
  TrAdd('Syntax error in revision argument ''%s''',
    'Erreur de syntaxe '#133' l''argument de r'#130'vision ''%s''');
  TrAdd('Syntax error parsing peg revision ''%s''',
    'Erreur de syntaxe sur la r'#130'vision fix'#130'e ''%s''');
  TrAdd('Text Last Updated: %s',
    'Texte mis '#133' jour: %s');
  TrAdd('The node ''%s'' was not found.',
    'Noeud ''%s'' non trouv'#130'.');
  TrAdd('The repository at ''%s'' has uuid ''%s'', but the WC has ''%s''',
    'Le d'#130'p'#147't ''%s'' a pour uuid ''%s'', mais la copie de travail a ''%s''');
  TrAdd('The working copy at ''%s'' is not a Zero SVN working copy',
    'La copie de travail ''%s'' n''est pas une copie de travail de Zero SVN');
  TrAdd('There is no change 0',
    'Il n''y a pas de changement (option -c) 0');
  TrAdd('Too many arguments given',
    'Trop d''arguments donn'#130's');
  TrAdd('Transmitting file data ',
    'Transmission des donn'#130'es ');
  TrAdd('Type ''%s help'' for usage.',
    'Entrer ''%s help'' pour l''aide.');
  TrAdd('URL ''%s'' doesn''t exist',
    'L''URL ''%s'' n''existe pas');
  TrAdd('URL ''%s'' refers to a directory',
    'L''URL ''%s'' r'#130'f'#130'rence un r'#130'pertoire');
  TrAdd('URL ''%s'' refers to a file, not a directory',
    'L''URL ''%s'' d'#130'signe un fichier et non un r'#130'pertoire');
  TrAdd('URL: %s',
    'URL'#255': %s');
  TrAdd('Unable to open an ra_local session to URL',
    'Impossible d''ouvrir une session ra_local pour l''URL');
  TrAdd('Unknown hostname ''%s''',
    'Nom d''h'#147'te inconnu ''%s''');
  TrAdd('Unlock request failed: %s %s',
    #144'chec de la demande de d'#130'verrouillage: %s %s');
  TrAdd('Unrecognized URL scheme for ''%s''',
    'Sch'#130'ma d''URL non reconnu pour ''%s''');
  TrAdd('Unversioned properties on revision %s:',
    'Propri'#130't'#130's non versionn'#130'es de la r'#130'vision %s'#255':');
  TrAdd('Updated to revision %s.',
    'Actualis'#130' '#133' la r'#130'vision %s.');
  TrAdd('Updating ''%s'':',
    'Mise '#133' jour de ''%s'' :');
  TrAdd('Use --force to override this restriction (local modifications may be lost)',
    'Utiliser --force pour passer cette restriction (les modifications locales peuvent '#136'tre perdues)');
  TrAdd('Username: ',
    'Nom d''utilisateur'#255': ');
  TrAdd('Working Copy Root Path: %s',
    'Chemin racine de la copie de travail : %s');
  TrAdd('Working copy ''%s'' was created by the original Subversion client; check it out again with Zero SVN',
    'La copie de travail ''%s'' a '#130't'#130' cr'#130#130'e par le client Subversion d''origine ; extrayez-la de nouveau avec Zero SVN');
  TrAdd('Zero SVN: comparing two different URLs is not supported; use -r N:M URL',
    'Zero SVN : la comparaison de deux URL diff'#130'rentes n''est pas prise en charge ; utilisez -r N:M URL');
  TrAdd('Zero SVN: two-URL merges are not supported; use merge -r N:M SOURCE',
    'Zero SVN : la fusion entre deux URL n''est pas prise en charge ; utilisez merge -r N:M SOURCE');
  TrAdd('file',
    'fichier');
  TrAdd('missing --accept option',
    'option ''--accept'' requise');
  TrAdd('moved from %s',
    'd'#130'plac'#130' de %s');
  TrAdd('moved to %s',
    'd'#130'plac'#130' vers %s');
  TrAdd('none',
    'aucun');
  TrAdd('property ''%s'' deleted from ''%s''.',
    'Propri'#130't'#130' ''%s'' supprim'#130'e de ''%s''.');
  TrAdd('property ''%s'' deleted from repository revision %s',
    'Propri'#130't'#130' ''%s'' supprim'#130'e de la r'#130'vision %s du d'#130'p'#147't');
  TrAdd('property ''%s'' set on ''%s''',
    'Propri'#130't'#130' ''%s'' d'#130'finie sur ''%s''');
  TrAdd('property ''%s'' set on repository revision %s',
    'Propri'#130't'#130' ''%s'' d'#130'finie '#133' la r'#130'vision du d'#130'p'#147't %s');
  TrAdd('system(''%s'') returned %s',
    'system(''%s'') a retourn'#130' %s');
End;

{ ==================================================================== }
{ Partie 4 - Empreintes : MD5 (RFC 1321), HMAC-MD5 (RFC 2104)           }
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
Function Md5Bin(Const S : AnsiString) : AnsiString;
Var C : TMd5;
Begin
  Md5Init(C);
  If S <> '' Then Md5Update(C, @S[1], Length(S));
  Result := Md5Final(C);
End;

{ MD5 en hexadecimal (32 caracteres), comme les sommes de controle de svn }
Function Md5Hex(Const S : AnsiString) : AnsiString;
Begin
  Result := LowerS(HexStr(Md5Bin(S)));
End;

Function HmacMd5Hex(Const Key, Msg : AnsiString) : AnsiString;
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


Function Sha1Of(Const S : AnsiString) : AnsiString;
Var C : TSha1;
Begin
  Sha1Init(C);
  If S <> '' Then Sha1Update(C, @S[1], Length(S));
  Result := Sha1Final(C);
End;

{ ==================================================================== }
{ Partie 5 - Inflate (zlib) et svndiff                                   }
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
Function ZlibInflate(Const Data : AnsiString; OrigLen : LongInt; Var Ok : Boolean) : AnsiString;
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

{ ---- svndiff ---- }

Function SdVarInt(Const S : AnsiString; Var P : LongInt; Var V : Int64) : Boolean;
Var C : LongInt;
Begin
  Result := False;
  V := 0;
  Repeat
    If P > Length(S) Then Exit;
    C := Ord(S[P]);
    Inc(P);
    V := (V Shl 7) Or (C And $7F);
  Until (C And $80) = 0;
  Result := True;
End;

Procedure SdPutVarInt(Var B : TSBuf; V : Int64);
Var T : Array[0..9] Of Byte; N, K : LongInt;
Begin
  N := 0;
  Repeat
    T[N] := V And $7F;
    V := V Shr 7;
    Inc(N);
  Until V = 0;
  For K := N - 1 DownTo 0 Do
    If K > 0 Then SBAddC(B, Chr(T[K] Or $80)) Else SBAddC(B, Chr(T[K]));
End;

{ section d'une fenetre svndiff1 : longueur d'origine puis zlib ou brut }
Function SdSection(Const S : AnsiString; Ver : LongInt; Var Ok : Boolean) : AnsiString;
Var P : LongInt; L : Int64;
Begin
  Ok := True;
  If Ver = 0 Then
  Begin
    Result := S;
    Exit;
  End;
  P := 1;
  Ok := SdVarInt(S, P, L);
  If Not Ok Then Exit;
  If Length(S) - P + 1 = L Then Result := Copy(S, P, Length(S))
  Else Result := ZlibInflate(Copy(S, P, Length(S)), L, Ok);
End;

Var
  SdErr : AnsiString;

{ applique le delta svndiff Delta au texte Src ; rend False si le delta
  est invalide (SdErr) }
Function SvnDiffApply(Const Src, Delta : AnsiString; Var Outp : AnsiString) : Boolean;
Var P, Ver, K, Op, IP, TStart : LongInt; SOff, SLen, TLen, ILen, NLen, Len, Ofs : Int64;
    Ins, NewD : AnsiString; B : TSBuf; Ok : Boolean; NP : LongInt;
Begin
  Result := False;
  SdErr := '';
  Outp := '';
  If Delta = '' Then
  Begin
    { delta vide : texte vide }
    Result := True;
    Exit;
  End;
  If (Length(Delta) < 4) Or (Copy(Delta, 1, 3) <> 'SVN') Then
  Begin
    SdErr := 'Svndiff has invalid header';
    Exit;
  End;
  Ver := Ord(Delta[4]);
  If Ver > 1 Then
  Begin
    SdErr := 'Unsupported svndiff version ' + IStr(Ver);
    Exit;
  End;
  SBInit(B);
  P := 5;
  While P <= Length(Delta) Do
  Begin
    If Not SdVarInt(Delta, P, SOff) Or Not SdVarInt(Delta, P, SLen) Or Not SdVarInt(Delta, P, TLen) Or
       Not SdVarInt(Delta, P, ILen) Or Not SdVarInt(Delta, P, NLen) Then
    Begin
      SdErr := 'Svndiff data ends unexpectedly';
      Exit;
    End;
    If P + ILen + NLen - 1 > Length(Delta) Then
    Begin
      SdErr := 'Svndiff data ends unexpectedly';
      Exit;
    End;
    Ins := SdSection(Copy(Delta, P, ILen), Ver, Ok);
    If Not Ok Then
    Begin
      SdErr := 'Decompression of svndiff data failed';
      Exit;
    End;
    NewD := SdSection(Copy(Delta, P + ILen, NLen), Ver, Ok);
    If Not Ok Then
    Begin
      SdErr := 'Decompression of svndiff data failed';
      Exit;
    End;
    P := P + ILen + NLen;
    TStart := B.L;
    IP := 1;
    NP := 1;
    While IP <= Length(Ins) Do
    Begin
      K := Ord(Ins[IP]);
      Inc(IP);
      Op := K Shr 6;
      Len := K And $3F;
      If Len = 0 Then
        If Not SdVarInt(Ins, IP, Len) Then Break;
      Ofs := 0;
      If Op < 2 Then
        If Not SdVarInt(Ins, IP, Ofs) Then Break;
      Case Op Of
        0 :
          Begin
            If SOff + Ofs + Len > Length(Src) Then
            Begin
              SdErr := 'Invalid diff stream: [src] insn ' + IStr(IP) + ' overflows the source view';
              Exit;
            End;
            SBAdd(B, Copy(Src, SOff + Ofs + 1, Len));
          End;
        1 :
          Begin
            { copie depuis la cible (peut se recouvrir) }
            For K := 0 To Len - 1 Do SBAddC(B, B.D[TStart + Ofs + K + 1]);
          End;
        2 :
          Begin
            SBAdd(B, Copy(NewD, NP, Len));
            NP := NP + Len;
          End;
      Else
        Begin
          SdErr := 'Invalid diff stream: insn has invalid opcode';
          Exit;
        End;
      End;
    End;
    If B.L - TStart <> TLen Then
    Begin
      SdErr := 'Delta does not fill the target window';
      Exit;
    End;
  End;
  Outp := SBText(B);
  Result := True;
End;

{ svndiff0 d'un texte complet (sans source) }
Function SvnDiffFull(Const Txt : AnsiString) : AnsiString;
Var B, I : TSBuf; P, N : LongInt;
Begin
  SBInit(B);
  SBAdd(B, 'SVN');
  SBAddC(B, #0);
  P := 1;
  While P <= Length(Txt) Do
  Begin
    N := Length(Txt) - P + 1;
    If N > 102400 Then N := 102400;
    SBInit(I);
    If N < 64 Then SBAddC(I, Chr($80 Or N))
    Else
    Begin
      SBAddC(I, Chr($80));
      SdPutVarInt(I, N);
    End;
    SdPutVarInt(B, 0);
    SdPutVarInt(B, 0);
    SdPutVarInt(B, N);
    SdPutVarInt(B, I.L);
    SdPutVarInt(B, N);
    SBAdd(B, SBText(I));
    SBAdd(B, Copy(Txt, P, N));
    P := P + N;
  End;
  Result := SBText(B);
End;

{ ==================================================================== }
{ Partie 6 - Reseau : TCP (OS2-Zero : TCPIP32.DLL ; Linux : sockets) et  }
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
  NetErrCode : LongInt;        { code d'erreur de svn pour NetErr }
  NetTrace : AnsiString;       { SVN_ZERO_TRACE : fichier de trace }

Procedure NetLog(Const Dir, S : AnsiString);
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

Function NetConnect(Const Host : AnsiString; Port : LongInt; UseTls : Boolean) : Boolean;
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

Function NetSend(Const S : AnsiString) : Boolean;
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
{ Types communs : proprietes, entrees, historique, editeur, validation   }
{ ==================================================================== }

Const
  NK_NONE = 0;
  NK_FILE = 1;
  NK_DIR = 2;
  NK_UNKNOWN = 3;

  { profondeurs }
  DP_UNKNOWN = -2;
  DP_EXCLUDE = -1;
  DP_EMPTY = 0;
  DP_FILES = 1;
  DP_IMMEDIATES = 2;
  DP_INFINITY = 3;

Type
  TProp = Record
    Name, Value : AnsiString;
  End;
  TProps = Array Of TProp;

  TDirent = Record
    Name : AnsiString;
    Kind : LongInt;
    Size : Int64;
    HasProps : Boolean;
    CRev : LongInt;
    CDate, CAuthor : AnsiString;
  End;
  TDirents = Array Of TDirent;

  TLogPath = Record
    Path : AnsiString;
    Action : Char;
    CopyPath : AnsiString;
    CopyRev : LongInt;
    Kind : LongInt;
    TextMods, PropMods : AnsiString;   { 'true', 'false' ou '' (inconnu) }
  End;
  TLogPaths = Array Of TLogPath;

  TLogEntry = Record
    Rev : LongInt;
    Author, Date, Msg : AnsiString;
    HasAuthor, HasDate, HasMsg : Boolean;
    Paths : TLogPaths;
    RevProps : TProps;
  End;
  TLogEntries = Array Of TLogEntry;

  TLock = Record
    Path, Token, Owner, Comment, Created, Expires : AnsiString;
  End;
  TLocks = Array Of TLock;

  { operation d'editeur (mise a jour venue du serveur) }
  TEdOp = Record
    Cmd : LongInt;
    Path : AnsiString;         { relatif a l'ancre, UTF-8 }
    Rev : LongInt;
    CopyPath : AnsiString;
    CopyRev : LongInt;
    Name, Value : AnsiString;  { propriete }
    Del : Boolean;             { propriete supprimee }
    Data : AnsiString;         { svndiff complet }
    Md5 : AnsiString;          { somme de base ou du resultat }
  End;

  { element d'une validation }
  TCommitItem = Record
    Path : AnsiString;         { relatif a la racine du depot }
    WcPath : AnsiString;       { chemin affiche }
    Kind : LongInt;
    Action : Char;             { A ajout, D suppression, M modification, R remplacement }
    CopyPath : AnsiString;     { relatif a la racine ('' : pas de copie) }
    CopyRev : LongInt;
    BaseRev : LongInt;         { revision de base (modification, suppression) }
    TextMod : Boolean;
    Text : AnsiString;         { texte complet (forme du depot) }
    BaseMd5, ResMd5 : AnsiString;
    PNames, PValues : TStrArr; { proprietes modifiees }
    PDels : TBoolArr;
    LockToken : AnsiString;
  End;
  TCommitItems = Array Of TCommitItem;

  { entree du rapport de l'etat de la copie de travail }
  TReport = Record
    Path : AnsiString;         { relatif a la cible }
    Kind : LongInt;            { 0 set-path, 1 delete-path, 2 link-path }
    Rev : LongInt;
    StartEmpty : Boolean;
    Depth : LongInt;
    Url : AnsiString;          { link-path }
    LockToken : AnsiString;
  End;
  TReports = Array Of TReport;

Const
  ED_TARGET_REV = 1;
  ED_OPEN_ROOT = 2;
  ED_ADD_DIR = 3;
  ED_OPEN_DIR = 4;
  ED_CLOSE_DIR = 5;
  ED_ADD_FILE = 6;
  ED_OPEN_FILE = 7;
  ED_CLOSE_FILE = 8;
  ED_DELETE = 9;
  ED_DIR_PROP = 10;
  ED_FILE_PROP = 11;
  ED_TEXT_DELTA = 12;
  ED_ABSENT_DIR = 13;
  ED_ABSENT_FILE = 14;
  ED_CLOSE_EDIT = 15;

{ ---- listes de proprietes ---- }

Function PropIdx(Const P : TProps; Const Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(P) Do
    If P[K].Name = Name Then
    Begin
      Result := K;
      Exit;
    End;
End;

Function PropHas(Const P : TProps; Const Name : AnsiString) : Boolean;
Begin
  Result := PropIdx(P, Name) >= 0;
End;

Function PropVal(Const P : TProps; Const Name : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := PropIdx(P, Name);
  If K >= 0 Then Result := P[K].Value Else Result := '';
End;

Procedure PropPut(Var P : TProps; Const Name, Value : AnsiString);
Var K, J, N : LongInt;
Begin
  K := PropIdx(P, Name);
  If K >= 0 Then
  Begin
    P[K].Value := Value;
    Exit;
  End;
  { insertion triee par nom }
  N := Length(P);
  SetLength(P, N + 1);
  J := N;
  While (J > 0) And (P[J - 1].Name > Name) Do
  Begin
    P[J] := P[J - 1];
    Dec(J);
  End;
  P[J].Name := Name;
  P[J].Value := Value;
End;

Procedure PropRemove(Var P : TProps; Const Name : AnsiString);
Var K, J : LongInt;
Begin
  K := PropIdx(P, Name);
  If K < 0 Then Exit;
  For J := K To High(P) - 1 Do P[J] := P[J + 1];
  SetLength(P, Length(P) - 1);
End;

Function PropsEqual(Const A, B : TProps) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  If Length(A) <> Length(B) Then Exit;
  For K := 0 To High(A) Do
    If (PropIdx(B, A[K].Name) < 0) Or (PropVal(B, A[K].Name) <> A[K].Value) Then Exit;
  Result := True;
End;

Function PropsCopy(Const A : TProps) : TProps;
Var K : LongInt;
Begin
  SetLength(Result, Length(A));
  For K := 0 To High(A) Do
  Begin
    Result[K].Name := A[K].Name;
    Result[K].Value := A[K].Value;
  End;
End;

{ proprietes "normales" (sans svn:entry:*, svn:wc:*) }
Function IsRegularProp(Const N : AnsiString) : Boolean;
Begin
  Result := Not StartsWith(N, 'svn:entry:') And Not StartsWith(N, 'svn:wc:');
End;

{ format "hash dump" de svn : K n / nom / V n / valeur / ... END }
Function HashDump(Const P : TProps) : AnsiString;
Var B : TSBuf; K : LongInt;
Begin
  SBInit(B);
  For K := 0 To High(P) Do
  Begin
    SBAdd(B, 'K ' + IStr(Length(P[K].Name)) + #10 + P[K].Name + #10);
    SBAdd(B, 'V ' + IStr(Length(P[K].Value)) + #10 + P[K].Value + #10);
  End;
  SBAdd(B, 'END'#10);
  Result := SBText(B);
End;

Function HashParse(Const S : AnsiString; Var P : TProps) : Boolean;
Var Pos_, E, N : LongInt; L, Nm : AnsiString;
Begin
  SetLength(P, 0);
  Result := False;
  Pos_ := 1;
  While Pos_ <= Length(S) Do
  Begin
    E := PosFrom(#10, S, Pos_);
    If E = 0 Then Exit;
    L := Copy(S, Pos_, E - Pos_);
    Pos_ := E + 1;
    If L = 'END' Then
    Begin
      Result := True;
      Exit;
    End;
    If Copy(L, 1, 2) <> 'K ' Then Exit;
    N := StrToIntDef(Copy(L, 3, 20), -1);
    If N < 0 Then Exit;
    Nm := Copy(S, Pos_, N);
    Pos_ := Pos_ + N + 1;
    E := PosFrom(#10, S, Pos_);
    If E = 0 Then Exit;
    L := Copy(S, Pos_, E - Pos_);
    Pos_ := E + 1;
    If Copy(L, 1, 2) <> 'V ' Then Exit;
    N := StrToIntDef(Copy(L, 3, 20), -1);
    If N < 0 Then Exit;
    PropPut(P, Nm, Copy(S, Pos_, N));
    Pos_ := Pos_ + N + 1;
  End;
  Result := True;
End;

Function DepthName(D : LongInt) : AnsiString;
Begin
  Case D Of
    DP_EXCLUDE : Result := 'exclude';
    DP_EMPTY : Result := 'empty';
    DP_FILES : Result := 'files';
    DP_IMMEDIATES : Result := 'immediates';
    DP_INFINITY : Result := 'infinity';
  Else
    Result := 'unknown';
  End;
End;

Function DepthParse(Const S : AnsiString) : LongInt;
Begin
  If S = 'exclude' Then Result := DP_EXCLUDE
  Else If S = 'empty' Then Result := DP_EMPTY
  Else If S = 'files' Then Result := DP_FILES
  Else If S = 'immediates' Then Result := DP_IMMEDIATES
  Else If S = 'infinity' Then Result := DP_INFINITY
  Else Result := DP_UNKNOWN;
End;

Function KindName(K : LongInt) : AnsiString;
Begin
  Case K Of
    NK_FILE : Result := 'file';
    NK_DIR : Result := 'dir';
    NK_NONE : Result := 'none';
  Else
    Result := 'unknown';
  End;
End;

Procedure CiInit(Var C : TCommitItem);
Begin
  C.Path := ''; C.WcPath := ''; C.Kind := NK_FILE; C.Action := 'M';
  C.CopyPath := ''; C.CopyRev := -1; C.BaseRev := -1; C.TextMod := False;
  C.Text := ''; C.BaseMd5 := ''; C.ResMd5 := '';
  SetLength(C.PNames, 0); SetLength(C.PValues, 0); SetLength(C.PDels, 0);
  C.LockToken := '';
End;

Procedure CiProp(Var C : TCommitItem; Const N, V : AnsiString; Del : Boolean);
Var K : LongInt;
Begin
  K := Length(C.PNames);
  SetLength(C.PNames, K + 1);
  SetLength(C.PValues, K + 1);
  SetLength(C.PDels, K + 1);
  C.PNames[K] := N;
  C.PValues[K] := V;
  C.PDels[K] := Del;
End;

Procedure EdInit(Var E : TEdOp);
Begin
  E.Cmd := 0; E.Path := ''; E.Rev := -1; E.CopyPath := ''; E.CopyRev := -1;
  E.Name := ''; E.Value := ''; E.Del := False; E.Data := ''; E.Md5 := '';
End;

{ consommateur des operations d'editeur (partie 13) }
Procedure EdHandle(Var E : TEdOp); Forward;

{ validation acceptee par le serveur : notifications (partie 14) }
Procedure CommitStarted; Forward;

{ ==================================================================== }
{ Identifiants : options, cache (auth/svn.simple, format de svn),        }
{ questions a la console                                                }
{ ==================================================================== }

Var
  OptUser, OptPass : AnsiString;
  OptUserSet, OptPassSet : Boolean;
  OptNonInteractive, OptNoAuthCache : Boolean;
  OptConfigDir : AnsiString;
  AuthUser, AuthPass : AnsiString;     { identifiants retenus pour la session }
  AuthRealm : AnsiString;
  AuthFromCache : Boolean;
  AuthPrompted : Boolean;

Function ConfigDir : AnsiString;
Var H : AnsiString;
Begin
  If OptConfigDir <> '' Then
  Begin
    Result := OptConfigDir;
    Exit;
  End;
{$IFDEF OS2PC}
  Result := 'C:\SVN';
  H := '';
{$ELSE}
  H := GetEnvVar('HOME');
  If H = '' Then H := '/tmp';
  Result := H + '/.subversion';
{$ENDIF}
End;

{ option d'un fichier de configuration de svn (config, servers) :
  [section] nom = valeur }
Function CfgFileGet(Const FileName, Section, Name : AnsiString) : AnsiString;
Var T, L, Sec : AnsiString; Lines : TStrArr; K, P : LongInt;
Begin
  Result := '';
  If Not FileRead(ConfigDir + DIRSEP + FileName, T) Then Exit;
  Lines := SplitStr(ReplaceAll(T, #13, ''), #10);
  Sec := '';
  For K := 0 To High(Lines) Do
  Begin
    L := TrimS(Lines[K]);
    If (L = '') Or (L[1] = '#') Or (L[1] = ';') Then Continue;
    If L[1] = '[' Then
    Begin
      Sec := LowerS(Copy(L, 2, Pos(']', L) - 2));
      Continue;
    End;
    P := Pos('=', L);
    If P = 0 Then P := Pos(':', L);
    If (P > 0) And (Sec = LowerS(Section)) And (LowerS(TrimS(Copy(L, 1, P - 1))) = LowerS(Name)) Then
      Result := TrimS(Copy(L, P + 1, Length(L)));
  End;
End;

Function AuthCacheFile(Const Realm : AnsiString) : AnsiString;
Begin
  Result := ConfigDir + DIRSEP + 'auth' + DIRSEP + 'svn.simple' + DIRSEP + Md5Hex(Realm);
End;

Function AuthCacheRead(Const Realm : AnsiString; Var U, P : AnsiString) : Boolean;
Var T : AnsiString; Pr : TProps;
Begin
  Result := False;
  If OptNoAuthCache Then Exit;
  If Not FileRead(AuthCacheFile(Realm), T) Then Exit;
  If Not HashParse(T, Pr) Then Exit;
  U := PropVal(Pr, 'username');
  P := PropVal(Pr, 'password');
  Result := U <> '';
End;

Procedure AuthCacheWrite(Const Realm, U, P : AnsiString; WithPass : Boolean);
Var Pr : TProps; F : AnsiString;
Begin
  If OptNoAuthCache Then Exit;
  SetLength(Pr, 0);
  If WithPass Then
  Begin
    PropPut(Pr, 'passtype', 'simple');
    PropPut(Pr, 'password', P);
  End;
  PropPut(Pr, 'svn:realmstring', Realm);
  PropPut(Pr, 'username', U);
  F := AuthCacheFile(Realm);
  MakeDirs(DirName(F));
  FileWrite(F, HashDump(Pr));
End;

Function AskLine(Const Prompt : AnsiString; Var S : AnsiString) : Boolean;
Begin
  ErrOut(Prompt);
  Result := ReadStdLine(S);
End;

{ identifiants pour le domaine Realm ; Attempt 0 : premier essai (options
  ou cache), puis questions ; False : abandon }
Function GetCreds(Const Realm : AnsiString; Attempt : LongInt; Var U, P : AnsiString) : Boolean;
Var Cu, Cp : AnsiString;
Begin
  Result := False;
  AuthRealm := Realm;
  AuthFromCache := False;
  AuthPrompted := False;
  If Attempt = 0 Then
  Begin
    If OptUserSet And OptPassSet Then
    Begin
      U := OptUser; P := OptPass;
      Result := True;
      Exit;
    End;
    If AuthCacheRead(Realm, Cu, Cp) Then
      If (Not OptUserSet Or (Cu = OptUser)) And (Cp <> '') Then
      Begin
        U := Cu;
        If OptPassSet Then P := OptPass Else P := Cp;
        AuthFromCache := True;
        Result := True;
        Exit;
      End;
  End;
  If OptNonInteractive Then
  Begin
    If (Attempt = 0) And OptUserSet Then
    Begin
      U := OptUser; P := OptPass;
      Result := True;
    End;
    Exit;
  End;
  ErrLn(Fmt1(Tr('Authentication realm: %s'), U2N(Realm)));
  If OptUserSet And (Attempt = 0) Then U := OptUser
  Else
  Begin
    Cu := '';
    If AuthCacheRead(Realm, Cu, Cp) And (Attempt = 0) Then U := Cu
    Else
    Begin
      If Not AskLine(Tr('Username: '), U) Then Exit;
      U := N2U(U);
    End;
  End;
  If OptPassSet And (Attempt = 0) Then P := OptPass
  Else
  Begin
    ErrOut(Fmt1(Tr('Password for ''%s'': '), U2N(U)));
    If Not ReadSecretLine(P) Then Exit;
    P := N2U(P);
  End;
  AuthPrompted := True;
  Result := True;
End;

{ identifiants acceptes par le serveur : cache }
Procedure CredsAccepted(Const U, P : AnsiString);
Var St, Ans : AnsiString; WithPass : Boolean;
Begin
  AuthUser := U;
  AuthPass := P;
  If OptNoAuthCache Or AuthFromCache Then Exit;
  St := LowerS(CfgFileGet('servers', 'global', 'store-plaintext-passwords'));
  If CfgFileGet('config', 'auth', 'store-passwords') = 'no' Then St := 'no';
  WithPass := St = 'yes';
  If (St <> 'yes') And (St <> 'no') And Not OptNonInteractive And AuthPrompted Then
  Begin
    ErrLn('-----------------------------------------------------------------------');
    ErrLn(Tr('ATTENTION!  Your password for authentication realm:'));
    ErrLn('');
    ErrLn('   ' + U2N(AuthRealm));
    ErrLn('');
    ErrLn(Tr('can only be stored to disk unencrypted!'));
    ErrLn('-----------------------------------------------------------------------');
    If AskLine(Tr('Store password unencrypted (yes/no)? '), Ans) Then
      WithPass := (LowerS(TrimS(Ans)) = 'yes') Or (LowerS(TrimS(Ans)) = 'oui');
  End;
  AuthCacheWrite(AuthRealm, U, P, WithPass);
End;

{ ==================================================================== }
{ Partie 7 - ra_svn : protocole de svnserve (svn://)                    }
{ ==================================================================== }

Var
  RsSessUrl : AnsiString;      { URL de la session cote serveur (reparent) }

Const
  IK_NUM = 0;
  IK_STR = 1;
  IK_WORD = 2;
  IK_LIST = 3;

Type
  PItem = ^TItem;
  TItemArr = Array Of PItem;
  TItem = Record
    K : LongInt;
    N : Int64;
    S : AnsiString;
    L : TItemArr;
  End;

Const
  RA_SVN = 1;
  RA_DAV = 2;

Var
  RaKind : LongInt;
  RaUrl : AnsiString;           { URL de la session }
  RaRoot : AnsiString;          { racine du depot }
  RaUuid : AnsiString;
  RaHost, RaScheme : AnsiString;
  RaPort : LongInt;
  RaOpenUrl : AnsiString;       { URL donnee a l'ouverture }
  RsCaps : TStrArr;

Function ItNew(K : LongInt) : PItem;
Begin
  New(Result);
  Result^.K := K;
  Result^.N := 0;
  Result^.S := '';
  SetLength(Result^.L, 0);
End;

Procedure ItFree(P : PItem);
Var K : LongInt;
Begin
  If P = Nil Then Exit;
  For K := 0 To High(P^.L) Do ItFree(P^.L[K]);
  SetLength(P^.L, 0);
  P^.S := '';
  Dispose(P);
End;

Function ItCount(P : PItem) : LongInt;
Begin
  If (P = Nil) Or (P^.K <> IK_LIST) Then Result := 0 Else Result := Length(P^.L);
End;

Function ItAt(P : PItem; I : LongInt) : PItem;
Begin
  Result := Nil;
  If (P = Nil) Or (P^.K <> IK_LIST) Then Exit;
  If (I >= 0) And (I <= High(P^.L)) Then Result := P^.L[I];
End;

Function ItStr(P : PItem; I : LongInt) : AnsiString;
Var X : PItem;
Begin
  X := ItAt(P, I);
  If (X <> Nil) And ((X^.K = IK_STR) Or (X^.K = IK_WORD)) Then Result := X^.S Else Result := '';
End;

Function ItNum(P : PItem; I : LongInt) : Int64;
Var X : PItem;
Begin
  X := ItAt(P, I);
  If (X <> Nil) And (X^.K = IK_NUM) Then Result := X^.N Else Result := -1;
End;

{ ( ?x ) : valeur facultative dans une liste }
Function ItOptStr(P : PItem; I : LongInt) : AnsiString;
Begin
  Result := ItStr(ItAt(P, I), 0);
End;

Function ItOptNum(P : PItem; I : LongInt) : Int64;
Begin
  Result := ItNum(ItAt(P, I), 0);
End;

Function ItBool(P : PItem; I : LongInt) : Boolean;
Begin
  Result := ItStr(P, I) = 'true';
End;

Procedure RsConnLost;
Begin
  NetClose;
  Fatal(210002, Tr('Network connection closed unexpectedly'));
End;

{ lit un element du flux }
Function RsReadItemL(Lev : LongInt) : PItem;
Var C : LongInt; V : Int64; S : AnsiString; B : TSBuf; X : PItem; N : LongInt;
Begin
  Repeat
    C := NetByte;
    If C < 0 Then RsConnLost;
  Until (C <> 32) And (C <> 10) And (C <> 13) And (C <> 9);
  If C = Ord('(') Then
  Begin
    Result := ItNew(IK_LIST);
    Repeat
      Repeat
        C := NetByte;
        If C < 0 Then RsConnLost;
      Until (C <> 32) And (C <> 10) And (C <> 13) And (C <> 9);
      If C = Ord(')') Then Break;
      Dec(NetPos);
      X := RsReadItemL(Lev + 1);
      N := Length(Result^.L);
      SetLength(Result^.L, N + 1);
      Result^.L[N] := X;
    Until False;
    Exit;
  End;
  If (C >= Ord('0')) And (C <= Ord('9')) Then
  Begin
    V := 0;
    While (C >= Ord('0')) And (C <= Ord('9')) Do
    Begin
      If V < 922337203685477580 Then V := V * 10 + (C - Ord('0'))
      Else V := -1;
      C := NetByte;
      If C < 0 Then RsConnLost;
    End;
    If C = Ord(':') Then
    Begin
      If (V < 0) Or (V > 400000000) Then Fatal(210004, 'String length larger than maximum');
      If Not NetBytes(V, S) Then RsConnLost;
      Result := ItNew(IK_STR);
      Result^.S := S;
      Exit;
    End;
    Result := ItNew(IK_NUM);
    If V > 2147483647 Then V := -1;
    Result^.N := V;
    Exit;
  End;
  If ((C >= Ord('a')) And (C <= Ord('z'))) Or ((C >= Ord('A')) And (C <= Ord('Z'))) Then
  Begin
    SBInit(B);
    While ((C >= Ord('a')) And (C <= Ord('z'))) Or ((C >= Ord('A')) And (C <= Ord('Z'))) Or
          ((C >= Ord('0')) And (C <= Ord('9'))) Or (C = Ord('-')) Do
    Begin
      SBAddC(B, Chr(C));
      C := NetByte;
      If C < 0 Then RsConnLost;
    End;
    Result := ItNew(IK_WORD);
    Result^.S := SBText(B);
    Exit;
  End;
  Fatal(210004, Tr('Malformed network data'));
  Result := Nil;
End;

{ dans une fonction sans parametre, son nom designe son resultat
  (mode OBJFPC) : la recursion passe par RsReadItemL }
Function RsReadItem : PItem;
Begin
  Result := RsReadItemL(0);
End;

{ ---- ecriture ---- }

Function RsS(Const S : AnsiString) : AnsiString;
Begin
  Result := IStr(Length(S)) + ':' + S + ' ';
End;

Function RsN(N : Int64) : AnsiString;
Begin
  Result := IStr(N) + ' ';
End;

{ ( ?rev ) }
Function RsOptRev(R : LongInt) : AnsiString;
Begin
  If R >= 0 Then Result := '( ' + RsN(R) + ') ' Else Result := '( ) ';
End;

Function RsB(B : Boolean) : AnsiString;
Begin
  If B Then Result := 'true ' Else Result := 'false ';
End;

Procedure RsSend(Const S : AnsiString);
Begin
  If Not NetSend(S) Then RsConnLost;
End;

{ erreur renvoyee par le serveur : ( failure ( ( code msg file line ) ... ) ) }
Var RsOpenUrl : AnsiString;   { non vide pendant l'ouverture de la session }

Procedure RsFailure(P : PItem);
Var L, E : PItem; K : LongInt; Msg : AnsiString;
Begin
  If RsOpenUrl <> '' Then ErrPush(170013, Fmt1(Tr('Unable to connect to a repository at URL ''%s'''), U2N(RsOpenUrl)));
  RsOpenUrl := '';
  L := ItAt(P, 1);
  For K := 0 To ItCount(L) - 1 Do
  Begin
    E := ItAt(L, K);
    Msg := ItStr(E, 1);
    If Msg = '' Then Continue;
    ErrPush(ItNum(E, 0), U2N(Msg));
  End;
  If Length(ErrChain) = 0 Then ErrPush(210004, 'Unknown error');
  FatalChain;
End;

{ lit une reponse ; rend la liste des parametres (a liberer) }
Function RsReadResp : PItem;
Var P : PItem;
Begin
  P := RsReadItem;
  If ItStr(P, 0) = 'failure' Then RsFailure(P);
  If ItStr(P, 0) <> 'success' Then Fatal(210004, Tr('Unknown status in response'));
  Result := ItAt(P, 1);
  If Result = Nil Then Result := ItNew(IK_LIST)
  Else P^.L[1] := Nil;
  ItFree(P);
End;

{ chaine du domaine d'authentification (comme svn) }
Function RsRealmString(Const Realm : AnsiString) : AnsiString;
Begin
  Result := '<svn://' + RaHost + ':' + IStr(RaPort) + '> ' + Realm;
End;

{ demande d'authentification ( ( mecanismes ) domaine ) }
Procedure RsAuth(P : PItem);
Var Mechs : PItem; K, Attempt : LongInt; HasAnon, HasCram : Boolean; Realm, U, Pw, Ch : AnsiString;
    R : PItem;
Begin
  Mechs := ItAt(P, 0);
  If ItCount(Mechs) = 0 Then Exit;
  HasAnon := False; HasCram := False;
  For K := 0 To ItCount(Mechs) - 1 Do
  Begin
    If ItStr(Mechs, K) = 'ANONYMOUS' Then HasAnon := True;
    If ItStr(Mechs, K) = 'CRAM-MD5' Then HasCram := True;
  End;
  Realm := RsRealmString(ItStr(P, 1));
  If HasAnon And Not OptUserSet Then
  Begin
    RsSend('( ANONYMOUS ( 0: ) ) ');
    R := RsReadItem;
    If ItStr(R, 0) = 'success' Then
    Begin
      ItFree(R);
      Exit;
    End;
    ItFree(R);
  End;
  If Not HasCram Then
    Fatal(170001, Tr('Cannot negotiate authentication mechanism'));
  Attempt := 0;
  Repeat
    If Not GetCreds(Realm, Attempt, U, Pw) Then
    Begin
      If Attempt = 0 Then ErrPush(170001, Tr('Can''t get password'))
      Else ErrPush(170001, Tr('Authentication error from server: Password incorrect'));
      FatalChain;
    End;
    RsSend('( CRAM-MD5 ( ) ) ');
    R := RsReadItem;
    If ItStr(R, 0) = 'step' Then
    Begin
      Ch := ItStr(ItAt(R, 1), 0);
      ItFree(R);
      RsSend(RsS(U + ' ' + HmacMd5Hex(Pw, Ch)));
      R := RsReadItem;
    End;
    If ItStr(R, 0) = 'success' Then
    Begin
      ItFree(R);
      CredsAccepted(U, Pw);
      Exit;
    End;
    ItFree(R);
    Inc(Attempt);
    If OptNonInteractive Or (Attempt > 3) Then
    Begin
      ErrPush(170001, Tr('Authentication error from server: Password incorrect'));
      FatalChain;
    End;
  Until False;
End;

{ demande d'authentification qui precede chaque reponse }
Procedure RsAuthReq;
Var P, L : PItem;
Begin
  P := RsReadItem;
  If ItStr(P, 0) = 'failure' Then RsFailure(P);
  L := ItAt(P, 1);
  RsAuth(L);
  ItFree(P);
End;

{ commande : envoi, demande d'authentification, reponse }
Function RsCmd(Const Cmd, Args : AnsiString) : PItem;
Begin
  RsSend('( ' + Cmd + ' ( ' + Args + ') ) ');
  RsAuthReq;
  Result := RsReadResp;
End;

Procedure RsCmdNoResult(Const Cmd, Args : AnsiString);
Begin
  ItFree(RsCmd(Cmd, Args));
End;

Function RsOpen(Const Url : AnsiString) : Boolean;
Var U : TUrl; P, Caps : PItem; K : LongInt;
Begin
  Result := False;
  ParseUrl(Url, U);
  RaHost := U.Host;
  RaPort := U.Port;
  RaScheme := 'svn';
  If U.User <> '' Then
  Begin
    OptUser := U.User;
    OptUserSet := True;
  End;
  If Not NetConnect(U.Host, U.Port, False) Then
  Begin
    ErrPush(170013, Fmt1(Tr('Unable to connect to a repository at URL ''%s'''), U2N(Url)));
    ErrPush(NetErrCode, NetErr);
    FatalChain;
  End;
  { accueil : ( success ( minver maxver ( mecs ) ( caps ) ) ) }
  P := RsReadResp;
  SetLength(RsCaps, 0);
  Caps := ItAt(P, 3);
  For K := 0 To ItCount(Caps) - 1 Do AddStr(RsCaps, ItStr(Caps, K));
  ItFree(P);
  RsSend('( 2 ( edit-pipeline svndiff1 absent-entries depth mergeinfo log-revprops ) ' +
    RsS(Url) + RsS('SVN/' + SVN_VERSION + ' (Zero SVN ' + ZERO_VERSION + ', OS2-Zero)') + '( ) ) ');
  RsOpenUrl := Url;
  RsAuthReq;
  P := RsReadResp;
  RsOpenUrl := '';
  RaUuid := ItStr(P, 0);
  RaRoot := ItStr(P, 1);
  ItFree(P);
  RaUrl := Url;
  RsSessUrl := Url;
  Result := True;
End;

Procedure RsReparent(Const Url : AnsiString);
Begin
  If Url = RsSessUrl Then Exit;
  RsCmdNoResult('reparent', RsS(Url));
  RsSessUrl := Url;
End;

{ chemin relatif a la session (racine) }
Function RsPath(Const Rel : AnsiString) : AnsiString;
Begin
  Result := RsS(Rel);
End;

Function KindFromWord(Const W : AnsiString) : LongInt;
Begin
  If W = 'file' Then Result := NK_FILE
  Else If W = 'dir' Then Result := NK_DIR
  Else If W = 'none' Then Result := NK_NONE
  Else Result := NK_UNKNOWN;
End;

Procedure RsPropList(L : PItem; Var Pr : TProps);
Var K : LongInt; E : PItem;
Begin
  SetLength(Pr, 0);
  For K := 0 To ItCount(L) - 1 Do
  Begin
    E := ItAt(L, K);
    PropPut(Pr, ItStr(E, 0), ItStr(E, 1));
  End;
End;

Function RsLatest : LongInt;
Var P : PItem;
Begin
  P := RsCmd('get-latest-rev', '');
  Result := ItNum(P, 0);
  ItFree(P);
End;

Function RsDatedRev(Const Date : AnsiString) : LongInt;
Var P : PItem;
Begin
  P := RsCmd('get-dated-rev', RsS(Date));
  Result := ItNum(P, 0);
  ItFree(P);
End;

Function RsCheckPath(Const Rel : AnsiString; Rev : LongInt) : LongInt;
Var P : PItem;
Begin
  P := RsCmd('check-path', RsPath(Rel) + RsOptRev(Rev));
  Result := KindFromWord(ItStr(P, 0));
  ItFree(P);
End;

Function RsStat(Const Rel : AnsiString; Rev : LongInt; Var D : TDirent) : Boolean;
Var P, E : PItem;
Begin
  P := RsCmd('stat', RsPath(Rel) + RsOptRev(Rev));
  E := ItAt(ItAt(P, 0), 0);
  Result := E <> Nil;
  If Result Then
  Begin
    D.Name := RBase(Rel);
    D.Kind := KindFromWord(ItStr(E, 0));
    D.Size := ItNum(E, 1);
    D.HasProps := ItBool(E, 2);
    D.CRev := ItNum(E, 3);
    D.CDate := ItOptStr(E, 4);
    D.CAuthor := ItOptStr(E, 5);
  End;
  ItFree(P);
End;

Function RsGetFile(Const Rel : AnsiString; Rev : LongInt; WantText, WantProps : Boolean;
  Var Text : AnsiString; Var Props : TProps; Var FRev : LongInt; Var Md5 : AnsiString) : Boolean;
Var P, X : PItem; B : TSBuf;
Begin
  P := RsCmd('get-file', RsPath(Rel) + RsOptRev(Rev) + RsB(WantProps) + RsB(WantText) + 'false ');
  Md5 := ItOptStr(P, 0);
  FRev := ItNum(P, 1);
  RsPropList(ItAt(P, 2), Props);
  ItFree(P);
  Text := '';
  If WantText Then
  Begin
    SBInit(B);
    Repeat
      X := RsReadItem;
      If (X^.K <> IK_STR) Then
      Begin
        ItFree(X);
        Fatal(210004, Tr('Non-string as part of file contents'));
      End;
      If X^.S = '' Then
      Begin
        ItFree(X);
        Break;
      End;
      SBAdd(B, X^.S);
      ItFree(X);
    Until False;
    Text := SBText(B);
    ItFree(RsReadResp);
  End;
  Result := True;
End;

Function RsGetDir(Const Rel : AnsiString; Rev : LongInt; WantProps : Boolean;
  Var Ents : TDirents; Var Props : TProps; Var FRev : LongInt) : Boolean;
Var P, L, E : PItem; K, N : LongInt;
Begin
  P := RsCmd('get-dir', RsPath(Rel) + RsOptRev(Rev) + RsB(WantProps) +
    'true ( kind size has-props created-rev time last-author ) ');
  FRev := ItNum(P, 0);
  RsPropList(ItAt(P, 1), Props);
  L := ItAt(P, 2);
  SetLength(Ents, ItCount(L));
  N := 0;
  For K := 0 To ItCount(L) - 1 Do
  Begin
    E := ItAt(L, K);
    Ents[N].Name := ItStr(E, 0);
    Ents[N].Kind := KindFromWord(ItStr(E, 1));
    Ents[N].Size := ItNum(E, 2);
    Ents[N].HasProps := ItBool(E, 3);
    Ents[N].CRev := ItNum(E, 4);
    Ents[N].CDate := ItOptStr(E, 5);
    Ents[N].CAuthor := ItOptStr(E, 6);
    Inc(N);
  End;
  ItFree(P);
  Result := True;
End;

Procedure RsLog(Const Paths : TStrArr; StartRev, EndRev, Limit : LongInt; Changed, Strict, AllProps : Boolean;
  Const RevProps : TStrArr; Var Ents : TLogEntries);
Var A : AnsiString; K, J, N : LongInt; X, CL, C, CI, RP : PItem; E : TLogEntry; Pr : TProps;
Begin
  A := '( ';
  For K := 0 To High(Paths) Do A := A + RsS(Paths[K]);
  A := A + ') ' + RsOptRev(StartRev) + RsOptRev(EndRev) + RsB(Changed) + RsB(Strict) + RsN(Limit) + 'false ';
  If AllProps Then A := A + 'all-revprops ( ) '
  Else
  Begin
    A := A + 'revprops ( ';
    For K := 0 To High(RevProps) Do A := A + RsS(RevProps[K]);
    A := A + ') ';
  End;
  RsSend('( log ( ' + A + ') ) ');
  RsAuthReq;
  SetLength(Ents, 0);
  N := 0;
  Repeat
    X := RsReadItem;
    If (X^.K = IK_WORD) And (X^.S = 'done') Then
    Begin
      ItFree(X);
      Break;
    End;
    If ItStr(X, 0) = 'failure' Then RsFailure(X);
    E.Rev := ItNum(X, 1);
    E.HasAuthor := ItCount(ItAt(X, 2)) > 0;
    E.Author := ItOptStr(X, 2);
    E.HasDate := ItCount(ItAt(X, 3)) > 0;
    E.Date := ItOptStr(X, 3);
    E.HasMsg := ItCount(ItAt(X, 4)) > 0;
    E.Msg := ItOptStr(X, 4);
    SetLength(E.Paths, 0);
    SetLength(E.RevProps, 0);
    CL := ItAt(X, 0);
    SetLength(E.Paths, ItCount(CL));
    For J := 0 To ItCount(CL) - 1 Do
    Begin
      C := ItAt(CL, J);
      E.Paths[J].Path := ItStr(C, 0);
      A := ItStr(C, 1);
      If A <> '' Then E.Paths[J].Action := A[1] Else E.Paths[J].Action := '?';
      CI := ItAt(C, 2);
      E.Paths[J].CopyPath := ItStr(CI, 0);
      E.Paths[J].CopyRev := ItNum(CI, 1);
      E.Paths[J].Kind := KindFromWord(ItStr(ItAt(C, 3), 0));
      E.Paths[J].TextMods := ItStr(ItAt(C, 3), 1);
      E.Paths[J].PropMods := ItStr(ItAt(C, 3), 2);
    End;
    RP := ItAt(X, 8);
    If ItCount(RP) > 0 Then
    Begin
      RsPropList(RP, Pr);
      E.RevProps := Pr;
      If PropHas(Pr, 'svn:author') Then
      Begin
        E.Author := PropVal(Pr, 'svn:author'); E.HasAuthor := True;
      End;
      If PropHas(Pr, 'svn:date') Then
      Begin
        E.Date := PropVal(Pr, 'svn:date'); E.HasDate := True;
      End;
      If PropHas(Pr, 'svn:log') Then
      Begin
        E.Msg := PropVal(Pr, 'svn:log'); E.HasMsg := True;
      End;
    End;
    ItFree(X);
    SetLength(Ents, N + 1);
    Ents[N] := E;
    Inc(N);
  Until False;
  ItFree(RsReadResp);
End;

{ ---- rapport et editeur venu du serveur ---- }

Var
  RsTokPath : TStrArr;          { jeton -> chemin }
  RsTokName : TStrArr;

Procedure RsTokSet(Const Tok, Path : AnsiString);
Var K : LongInt;
Begin
  For K := 0 To High(RsTokName) Do
    If RsTokName[K] = Tok Then
    Begin
      RsTokPath[K] := Path;
      Exit;
    End;
  AddStr(RsTokName, Tok);
  AddStr(RsTokPath, Path);
End;

Function RsTokGet(Const Tok : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := High(RsTokName) DownTo 0 Do
    If RsTokName[K] = Tok Then
    Begin
      Result := RsTokPath[K];
      Exit;
    End;
End;

Procedure RsSendReport(Const Reps : TReports);
Var K : LongInt; S, Lt : AnsiString;
Begin
  S := '';
  For K := 0 To High(Reps) Do
  Begin
    If Reps[K].LockToken <> '' Then Lt := '( ' + RsS(Reps[K].LockToken) + ') ' Else Lt := '( ) ';
    Case Reps[K].Kind Of
      0 : S := S + '( set-path ( ' + RsS(Reps[K].Path) + RsN(Reps[K].Rev) + RsB(Reps[K].StartEmpty) + Lt +
             DepthName(Reps[K].Depth) + ' ) ) ';
      1 : S := S + '( delete-path ( ' + RsS(Reps[K].Path) + ') ) ';
      2 : S := S + '( link-path ( ' + RsS(Reps[K].Path) + RsS(Reps[K].Url) + RsN(Reps[K].Rev) +
             RsB(Reps[K].StartEmpty) + Lt + DepthName(Reps[K].Depth) + ' ) ) ';
    End;
    If Length(S) > 32768 Then
    Begin
      RsSend(S);
      S := '';
    End;
  End;
  RsSend(S + '( finish-report ( ) ) ');
End;

{ recoit les commandes d'editeur jusqu'a close-edit }
Procedure RsDriveEditor;
Var X, A : PItem; Cmd : AnsiString; E : TEdOp; Deltas, DTok : TStrArr; K : LongInt;
Begin
  SetLength(RsTokName, 0);
  SetLength(RsTokPath, 0);
  SetLength(Deltas, 0);
  SetLength(DTok, 0);
  Repeat
    X := RsReadItem;
    Cmd := ItStr(X, 0);
    A := ItAt(X, 1);
    EdInit(E);
    If Cmd = 'failure' Then RsFailure(X);
    If Cmd = 'target-rev' Then
    Begin
      E.Cmd := ED_TARGET_REV;
      E.Rev := ItNum(A, 0);
      EdHandle(E);
    End
    Else If Cmd = 'open-root' Then
    Begin
      RsTokSet(ItStr(A, 1), '');
      E.Cmd := ED_OPEN_ROOT;
      E.Rev := ItOptNum(A, 0);
      EdHandle(E);
    End
    Else If (Cmd = 'add-dir') Or (Cmd = 'add-file') Then
    Begin
      RsTokSet(ItStr(A, 2), ItStr(A, 0));
      If Cmd = 'add-dir' Then E.Cmd := ED_ADD_DIR Else E.Cmd := ED_ADD_FILE;
      E.Path := ItStr(A, 0);
      E.CopyPath := ItStr(ItAt(A, 3), 0);
      E.CopyRev := ItNum(ItAt(A, 3), 1);
      EdHandle(E);
    End
    Else If (Cmd = 'open-dir') Or (Cmd = 'open-file') Then
    Begin
      RsTokSet(ItStr(A, 2), ItStr(A, 0));
      If Cmd = 'open-dir' Then E.Cmd := ED_OPEN_DIR Else E.Cmd := ED_OPEN_FILE;
      E.Path := ItStr(A, 0);
      E.Rev := ItOptNum(A, 3);
      EdHandle(E);
    End
    Else If Cmd = 'delete-entry' Then
    Begin
      E.Cmd := ED_DELETE;
      E.Path := ItStr(A, 0);
      E.Rev := ItOptNum(A, 1);
      EdHandle(E);
    End
    Else If (Cmd = 'change-dir-prop') Or (Cmd = 'change-file-prop') Then
    Begin
      If Cmd = 'change-dir-prop' Then E.Cmd := ED_DIR_PROP Else E.Cmd := ED_FILE_PROP;
      E.Path := RsTokGet(ItStr(A, 0));
      E.Name := ItStr(A, 1);
      E.Del := ItCount(ItAt(A, 2)) = 0;
      E.Value := ItOptStr(A, 2);
      EdHandle(E);
    End
    Else If Cmd = 'close-dir' Then
    Begin
      E.Cmd := ED_CLOSE_DIR;
      E.Path := RsTokGet(ItStr(A, 0));
      EdHandle(E);
    End
    Else If Cmd = 'apply-textdelta' Then
    Begin
      AddStr(DTok, ItStr(A, 0));
      AddStr(Deltas, '');
      { la somme de base est verifiee par le consommateur a la fin }
      E.Md5 := ItOptStr(A, 1);
    End
    Else If Cmd = 'textdelta-chunk' Then
    Begin
      For K := High(DTok) DownTo 0 Do
        If DTok[K] = ItStr(A, 0) Then
        Begin
          Deltas[K] := Deltas[K] + ItStr(A, 1);
          Break;
        End;
    End
    Else If Cmd = 'textdelta-end' Then
    Begin
      For K := High(DTok) DownTo 0 Do
        If DTok[K] = ItStr(A, 0) Then
        Begin
          E.Cmd := ED_TEXT_DELTA;
          E.Path := RsTokGet(DTok[K]);
          E.Data := Deltas[K];
          DelStr(Deltas, K);
          DelStr(DTok, K);
          EdHandle(E);
          Break;
        End;
    End
    Else If Cmd = 'close-file' Then
    Begin
      E.Cmd := ED_CLOSE_FILE;
      E.Path := RsTokGet(ItStr(A, 0));
      E.Md5 := ItOptStr(A, 1);
      EdHandle(E);
    End
    Else If (Cmd = 'absent-dir') Or (Cmd = 'absent-file') Then
    Begin
      If Cmd = 'absent-dir' Then E.Cmd := ED_ABSENT_DIR Else E.Cmd := ED_ABSENT_FILE;
      E.Path := ItStr(A, 0);
      EdHandle(E);
    End
    Else If Cmd = 'close-edit' Then
    Begin
      ItFree(X);
      RsSend('( success ( ) ) ');
      E.Cmd := ED_CLOSE_EDIT;
      EdHandle(E);
      Break;
    End
    Else If Cmd = 'abort-edit' Then
    Begin
      ItFree(X);
      RsSend('( success ( ) ) ');
      ItFree(RsReadResp);
      Fatal(200015, 'Edit aborted by the server');
    End;
    ItFree(X);
  Until False;
End;

{ update / switch / status / diff : Mode 'update', 'switch', 'status', 'diff' }
Procedure RsUpdate(Const Mode, AnchorUrl, Target : AnsiString; Rev, Depth : LongInt;
  Const SwUrl : AnsiString; IgnoreAncestry, TextDeltas : Boolean; Const Reps : TReports);
Var A : AnsiString;
Begin
  RsReparent(AnchorUrl);
  If Mode = 'update' Then
    A := RsOptRev(Rev) + RsS(Target) + RsB(Depth = DP_INFINITY) + DepthName(Depth) + ' false ' + RsB(IgnoreAncestry)
  Else If Mode = 'switch' Then
    A := RsOptRev(Rev) + RsS(Target) + RsB(Depth = DP_INFINITY) + RsS(SwUrl) + DepthName(Depth) + ' false ' + RsB(IgnoreAncestry)
  Else If Mode = 'status' Then
    A := RsS(Target) + RsB(Depth = DP_INFINITY) + RsOptRev(Rev) + DepthName(Depth) + ' '
  Else
    A := RsOptRev(Rev) + RsS(Target) + RsB(Depth = DP_INFINITY) + RsB(IgnoreAncestry) + RsS(SwUrl) +
      RsB(TextDeltas) + DepthName(Depth) + ' ';
  RsSend('( ' + Mode + ' ( ' + A + ') ) ');
  RsAuthReq;
  RsSendReport(Reps);
  RsAuthReq;
  RsDriveEditor;
  ItFree(RsReadResp);
  RsReparent(RaRoot);
End;

{ ---- validation : le client pilote l'editeur du serveur ---- }

Var
  RsTokN : LongInt;

Function RsNewTok(Const P : AnsiString) : AnsiString;
Begin
  Inc(RsTokN);
  Result := P + IStr(RsTokN);
End;

Procedure RsCommit(Const LogMsg : AnsiString; Const RevProps : TProps; Var Items : TCommitItems;
  Const LockPaths, LockToks : TStrArr; KeepLocks : Boolean; Var NewRev : LongInt; Var NDate, NAuthor, PostErr : AnsiString);
Var A, Cur, Tok, CTok, D, Base : AnsiString; K, J, N : LongInt; Dirs, DToks : TStrArr; P : PItem;
    Order : TIntArr; T : LongInt;
  Procedure OpenTo(Const Dir : AnsiString);
  Var Parts : TStrArr; I : LongInt; Sub : AnsiString;
  Begin
    { fermer les repertoires qui ne sont pas des ancetres de Dir }
    While (Length(Dirs) > 1) And Not RIsAncestor(Dirs[High(Dirs)], Dir) Do
    Begin
      RsSend('( close-dir ( ' + RsS(DToks[High(DToks)]) + ') ) ');
      SetLength(Dirs, Length(Dirs) - 1);
      SetLength(DToks, Length(DToks) - 1);
    End;
    { ouvrir les repertoires intermediaires }
    Sub := RSkip(Dirs[High(Dirs)], Dir);
    If Sub = '' Then Exit;
    Parts := SplitStr(Sub, '/');
    For I := 0 To High(Parts) Do
    Begin
      Sub := RJoin(Dirs[High(Dirs)], Parts[I]);
      Tok := RsNewTok('d');
      RsSend('( open-dir ( ' + RsS(RSkip(Base, Sub)) + RsS(DToks[High(DToks)]) + RsS(Tok) + '( ) ) ) ');
      AddStr(Dirs, Sub);
      AddStr(DToks, Tok);
    End;
  End;
Begin
  A := RsS(LogMsg) + '( ';
  For K := 0 To High(LockPaths) Do A := A + '( ' + RsS(LockPaths[K]) + RsS(LockToks[K]) + ') ';
  A := A + ') ' + RsB(KeepLocks) + '( ';
  { svnserve ne lit le message que dans la liste des proprietes }
  If Not PropHas(RevProps, 'svn:log') Then A := A + '( ' + RsS('svn:log') + RsS(LogMsg) + ') ';
  For K := 0 To High(RevProps) Do A := A + '( ' + RsS(RevProps[K].Name) + RsS(RevProps[K].Value) + ') ';
  A := A + ') ';
  RsSend('( commit ( ' + A + ') ) ');
  RsAuthReq;
  ItFree(RsReadResp);
  CommitStarted;
  { la session est a la racine : chemins relatifs a la racine }
  Base := '';
  { ordre des chemins }
  N := Length(Items);
  SetLength(Order, N);
  For K := 0 To N - 1 Do Order[K] := K;
  For K := 1 To N - 1 Do
  Begin
    T := Order[K];
    J := K - 1;
    While (J >= 0) And (PathCmp(Items[Order[J]].Path, Items[T].Path) > 0) Do
    Begin
      Order[J + 1] := Order[J];
      Dec(J);
    End;
    Order[J + 1] := T;
  End;
  RsTokN := 0;
  SetLength(Dirs, 1);
  SetLength(DToks, 1);
  Dirs[0] := '';
  DToks[0] := RsNewTok('d');
  RsSend('( open-root ( ( ) ' + RsS(DToks[0]) + ') ) ');
  For J := 0 To N - 1 Do
  Begin
    K := Order[J];
    D := RDir(Items[K].Path);
    OpenTo(D);
    Cur := DToks[High(DToks)];
    If (Items[K].Action = 'D') Or (Items[K].Action = 'R') Then
      RsSend('( delete-entry ( ' + RsS(Items[K].Path) + RsOptRev(Items[K].BaseRev) + RsS(Cur) + ') ) ');
    If Items[K].Action = 'D' Then Continue;
    If Items[K].Kind = NK_DIR Then
    Begin
      Tok := RsNewTok('d');
      If (Items[K].Action = 'A') Or (Items[K].Action = 'R') Then
      Begin
        If Items[K].CopyPath <> '' Then
          RsSend('( add-dir ( ' + RsS(Items[K].Path) + RsS(Cur) + RsS(Tok) + '( ' +
            RsS(UrlJoin(RaRoot, Items[K].CopyPath)) + RsN(Items[K].CopyRev) + ') ) ) ')
        Else
          RsSend('( add-dir ( ' + RsS(Items[K].Path) + RsS(Cur) + RsS(Tok) + '( ) ) ) ');
      End
      Else
        RsSend('( open-dir ( ' + RsS(Items[K].Path) + RsS(Cur) + RsS(Tok) + RsOptRev(Items[K].BaseRev) + ') ) ');
      AddStr(Dirs, Items[K].Path);
      AddStr(DToks, Tok);
      For T := 0 To High(Items[K].PNames) Do
        If Items[K].PDels[T] Then
          RsSend('( change-dir-prop ( ' + RsS(Tok) + RsS(Items[K].PNames[T]) + '( ) ) ) ')
        Else
          RsSend('( change-dir-prop ( ' + RsS(Tok) + RsS(Items[K].PNames[T]) + '( ' + RsS(Items[K].PValues[T]) + ') ) ) ');
    End
    Else
    Begin
      CTok := RsNewTok('c');
      If (Items[K].Action = 'A') Or (Items[K].Action = 'R') Then
      Begin
        If Items[K].CopyPath <> '' Then
          RsSend('( add-file ( ' + RsS(Items[K].Path) + RsS(Cur) + RsS(CTok) + '( ' +
            RsS(UrlJoin(RaRoot, Items[K].CopyPath)) + RsN(Items[K].CopyRev) + ') ) ) ')
        Else
          RsSend('( add-file ( ' + RsS(Items[K].Path) + RsS(Cur) + RsS(CTok) + '( ) ) ) ');
      End
      Else
        RsSend('( open-file ( ' + RsS(Items[K].Path) + RsS(Cur) + RsS(CTok) + RsOptRev(Items[K].BaseRev) + ') ) ');
      For T := 0 To High(Items[K].PNames) Do
        If Items[K].PDels[T] Then
          RsSend('( change-file-prop ( ' + RsS(CTok) + RsS(Items[K].PNames[T]) + '( ) ) ) ')
        Else
          RsSend('( change-file-prop ( ' + RsS(CTok) + RsS(Items[K].PNames[T]) + '( ' + RsS(Items[K].PValues[T]) + ') ) ) ');
      If Items[K].TextMod Then
      Begin
        If Items[K].BaseMd5 <> '' Then
          RsSend('( apply-textdelta ( ' + RsS(CTok) + '( ' + RsS(Items[K].BaseMd5) + ') ) ) ')
        Else
          RsSend('( apply-textdelta ( ' + RsS(CTok) + '( ) ) ) ');
        A := SvnDiffFull(Items[K].Text);
        T := 1;
        While T <= Length(A) Do
        Begin
          RsSend('( textdelta-chunk ( ' + RsS(CTok) + RsS(Copy(A, T, 65536)) + ') ) ');
          T := T + 65536;
        End;
        RsSend('( textdelta-end ( ' + RsS(CTok) + ') ) ');
        RsSend('( close-file ( ' + RsS(CTok) + '( ' + RsS(Items[K].ResMd5) + ') ) ) ');
      End
      Else
        RsSend('( close-file ( ' + RsS(CTok) + '( ) ) ) ');
    End;
  End;
  While Length(DToks) > 0 Do
  Begin
    RsSend('( close-dir ( ' + RsS(DToks[High(DToks)]) + ') ) ');
    SetLength(DToks, Length(DToks) - 1);
  End;
  RsSend('( close-edit ( ) ) ');
  ItFree(RsReadResp);
  RsAuthReq;
  P := RsReadItem;
  If ItStr(P, 0) = 'failure' Then RsFailure(P);
  NewRev := ItNum(P, 0);
  NDate := ItOptStr(P, 1);
  NAuthor := ItOptStr(P, 2);
  PostErr := ItOptStr(P, 3);
  ItFree(P);
End;

{ ---- verrous ---- }

Procedure RsParseLock(L : PItem; Var Lk : TLock);
Begin
  Lk.Path := ItStr(L, 0);
  Lk.Token := ItStr(L, 1);
  Lk.Owner := ItStr(L, 2);
  Lk.Comment := ItOptStr(L, 3);
  Lk.Created := ItStr(L, 4);
  Lk.Expires := ItOptStr(L, 5);
End;

{ False : erreur (ErrChain rempli, pas fatal) }
Function RsLock(Const Rel, Comment : AnsiString; Steal : Boolean; CurRev : LongInt; Var Lk : TLock) : Boolean;
Var P, X : PItem; A : AnsiString; K : LongInt;
Begin
  A := RsS(Rel);
  If Comment <> '' Then A := A + '( ' + RsS(Comment) + ') ' Else A := A + '( ) ';
  A := A + RsB(Steal) + RsOptRev(CurRev);
  RsSend('( lock ( ' + A + ') ) ');
  RsAuthReq;
  P := RsReadItem;
  If ItStr(P, 0) = 'failure' Then
  Begin
    X := ItAt(P, 1);
    For K := 0 To ItCount(X) - 1 Do
      If ItStr(ItAt(X, K), 1) <> '' Then ErrPush(ItNum(ItAt(X, K), 0), U2N(ItStr(ItAt(X, K), 1)));
    ItFree(P);
    Result := False;
    Exit;
  End;
  RsParseLock(ItAt(ItAt(P, 1), 0), Lk);
  ItFree(P);
  Result := True;
End;

Function RsUnlock(Const Rel, Token : AnsiString; Force : Boolean) : Boolean;
Var P, X : PItem; A : AnsiString; K : LongInt;
Begin
  A := RsS(Rel);
  If Token <> '' Then A := A + '( ' + RsS(Token) + ') ' Else A := A + '( ) ';
  A := A + RsB(Force);
  RsSend('( unlock ( ' + A + ') ) ');
  RsAuthReq;
  P := RsReadItem;
  If ItStr(P, 0) = 'failure' Then
  Begin
    X := ItAt(P, 1);
    For K := 0 To ItCount(X) - 1 Do
      If ItStr(ItAt(X, K), 1) <> '' Then ErrPush(ItNum(ItAt(X, K), 0), U2N(ItStr(ItAt(X, K), 1)));
    ItFree(P);
    Result := False;
    Exit;
  End;
  ItFree(P);
  Result := True;
End;

Procedure RsGetLocks(Const Rel : AnsiString; Depth : LongInt; Var Lks : TLocks);
Var P, L : PItem; K : LongInt;
Begin
  P := RsCmd('get-locks', RsS(Rel) + '( ' + DepthName(Depth) + ' ) ');
  L := ItAt(P, 0);
  SetLength(Lks, ItCount(L));
  For K := 0 To ItCount(L) - 1 Do RsParseLock(ItAt(L, K), Lks[K]);
  ItFree(P);
End;

{ ---- proprietes de revision ---- }

Procedure RsRevPropList(Rev : LongInt; Var Pr : TProps);
Var P : PItem;
Begin
  P := RsCmd('rev-proplist', RsN(Rev));
  RsPropList(ItAt(P, 0), Pr);
  ItFree(P);
End;

Procedure RsRevPropSet(Rev : LongInt; Const Name, Value : AnsiString; Del : Boolean);
Begin
  If Del Then RsCmdNoResult('change-rev-prop', RsN(Rev) + RsS(Name) + '( ) ')
  Else RsCmdNoResult('change-rev-prop', RsN(Rev) + RsS(Name) + '( ' + RsS(Value) + ') ');
End;

{ emplacement de Rel@Peg a la revision Rev ('' : inexistant) }
Function RsLocation(Const Rel : AnsiString; Peg, Rev : LongInt) : AnsiString;
Var X : PItem;
Begin
  Result := '';
  RsSend('( get-locations ( ' + RsS(Rel) + RsN(Peg) + '( ' + RsN(Rev) + ') ) ) ');
  RsAuthReq;
  Repeat
    X := RsReadItem;
    If (X^.K = IK_WORD) And (X^.S = 'done') Then
    Begin
      ItFree(X);
      Break;
    End;
    If ItStr(X, 0) = 'failure' Then RsFailure(X);
    If ItNum(X, 0) = Rev Then Result := RCanon(ItStr(X, 1));
    ItFree(X);
  Until False;
  ItFree(RsReadResp);
End;

{ ==================================================================== }
{ Partie 8 - ra_dav : XML, HTTP/1.1, WebDAV/DeltaV (mod_dav_svn)        }
{ ==================================================================== }

{ ---- XML : arbre simple ; les noms des elements sont "espace|nom" ---- }

Const
  NS_DAV = 'DAV:';
  NS_SVN = 'svn:';
  NS_V = 'http://subversion.tigris.org/xmlns/dav/';
  NS_PSVN = 'http://subversion.tigris.org/xmlns/svn/';
  NS_PCUST = 'http://subversion.tigris.org/xmlns/custom/';

Type
  PXml = ^TXml;
  TXmlArr = Array Of PXml;
  TXml = Record
    Name : AnsiString;         { "espace|nom" }
    ANames, AVals : TStrArr;   { attributs (nom local, ou "espace|nom") }
    Text : AnsiString;
    Kids : TXmlArr;
  End;

Function XNew : PXml;
Begin
  New(Result);
  Result^.Name := '';
  SetLength(Result^.ANames, 0);
  SetLength(Result^.AVals, 0);
  Result^.Text := '';
  SetLength(Result^.Kids, 0);
End;

Procedure XFree(P : PXml);
Var K : LongInt;
Begin
  If P = Nil Then Exit;
  For K := 0 To High(P^.Kids) Do XFree(P^.Kids[K]);
  SetLength(P^.Kids, 0);
  SetLength(P^.ANames, 0);
  SetLength(P^.AVals, 0);
  P^.Text := '';
  P^.Name := '';
  Dispose(P);
End;

Function XmlUnescape(Const S : AnsiString) : AnsiString;
Var K, E, C : LongInt; Ent : AnsiString; B : TSBuf;
Begin
  If Pos('&', S) = 0 Then
  Begin
    Result := S;
    Exit;
  End;
  SBInit(B);
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '&' Then
    Begin
      E := PosFrom(';', S, K);
      If E > 0 Then
      Begin
        Ent := Copy(S, K + 1, E - K - 1);
        C := -1;
        If Ent = 'lt' Then C := 60
        Else If Ent = 'gt' Then C := 62
        Else If Ent = 'amp' Then C := 38
        Else If Ent = 'quot' Then C := 34
        Else If Ent = 'apos' Then C := 39
        Else If (Ent <> '') And (Ent[1] = '#') Then
        Begin
          If (Length(Ent) > 1) And ((Ent[2] = 'x') Or (Ent[2] = 'X')) Then
          Begin
            C := 0;
            For E := 3 To Length(Ent) Do C := C * 16 + HexVal(Ent[E]);
          End
          Else C := StrToIntDef(Copy(Ent, 2, 10), -1);
          E := PosFrom(';', S, K);
        End;
        If C >= 0 Then
        Begin
          If C < 128 Then SBAddC(B, Chr(C))
          Else If C < $800 Then
          Begin
            SBAddC(B, Chr($C0 Or (C Shr 6)));
            SBAddC(B, Chr($80 Or (C And $3F)));
          End
          Else
          Begin
            SBAddC(B, Chr($E0 Or (C Shr 12)));
            SBAddC(B, Chr($80 Or ((C Shr 6) And $3F)));
            SBAddC(B, Chr($80 Or (C And $3F)));
          End;
          K := E + 1;
          Continue;
        End;
      End;
    End;
    SBAddC(B, S[K]);
    Inc(K);
  End;
  Result := SBText(B);
End;

Function XmlEscape(Const S : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := 1 To Length(S) Do
    Case S[K] Of
      '<' : SBAdd(B, '&lt;');
      '>' : SBAdd(B, '&gt;');
      '&' : SBAdd(B, '&amp;');
      '"' : SBAdd(B, '&quot;');
    Else
      SBAddC(B, S[K]);
    End;
  Result := SBText(B);
End;

{ caracteres permis dans un texte XML 1.0 }
Function XmlSafe(Const S : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 1 To Length(S) Do
    If (Ord(S[K]) < 32) And Not (S[K] In [#9, #10, #13]) Then Exit;
  If Pos(#13, S) > 0 Then Exit;
  Result := IsUtf8(S);
End;

Type
  TNsMap = Record
    Pfx, Uri : TStrArr;
  End;

Function NsResolve(Const M : TNsMap; Const QName : AnsiString; IsAttr : Boolean) : AnsiString;
Var K : LongInt; P, L : AnsiString;
Begin
  K := Pos(':', QName);
  If K > 0 Then
  Begin
    P := Copy(QName, 1, K - 1);
    L := Copy(QName, K + 1, Length(QName));
  End
  Else
  Begin
    If IsAttr Then
    Begin
      Result := QName;
      Exit;
    End;
    P := '';
    L := QName;
  End;
  For K := High(M.Pfx) DownTo 0 Do
    If M.Pfx[K] = P Then
    Begin
      Result := M.Uri[K] + '|' + L;
      Exit;
    End;
  Result := '|' + L;
End;

{ analyse un document ; Nil si mal forme }
Function XmlParse(Const T : AnsiString) : PXml;
Var P, N, E, K, Depth, Mark : LongInt; Stack : TXmlArr; Marks : TIntArr; M : TNsMap;
    Cur, X : PXml; Tag, Nm, An, Av : AnsiString; Closing, SelfClose : Boolean; Q : Char;
    RawN, RawV : TStrArr;
Begin
  Result := Nil;
  N := Length(T);
  P := 1;
  SetLength(Stack, 0);
  SetLength(Marks, 0);
  SetLength(M.Pfx, 1); SetLength(M.Uri, 1);
  M.Pfx[0] := 'xml'; M.Uri[0] := 'http://www.w3.org/XML/1998/namespace';
  Cur := Nil;
  While P <= N Do
  Begin
    If T[P] <> '<' Then
    Begin
      E := PosFrom('<', T, P);
      If E = 0 Then E := N + 1;
      If Cur <> Nil Then Cur^.Text := Cur^.Text + XmlUnescape(Copy(T, P, E - P));
      P := E;
      Continue;
    End;
    If Copy(T, P, 4) = '<!--' Then
    Begin
      E := PosFrom('-->', T, P);
      If E = 0 Then Break;
      P := E + 3;
      Continue;
    End;
    If Copy(T, P, 9) = '<![CDATA[' Then
    Begin
      E := PosFrom(']]>', T, P);
      If E = 0 Then Break;
      If Cur <> Nil Then Cur^.Text := Cur^.Text + Copy(T, P + 9, E - P - 9);
      P := E + 3;
      Continue;
    End;
    If (Copy(T, P, 2) = '<?') Or (Copy(T, P, 2) = '<!') Then
    Begin
      E := PosFrom('>', T, P);
      If E = 0 Then Break;
      P := E + 1;
      Continue;
    End;
    { balise }
    E := P + 1;
    Q := #0;
    While E <= N Do
    Begin
      If Q <> #0 Then
      Begin
        If T[E] = Q Then Q := #0;
      End
      Else If (T[E] = '"') Or (T[E] = '''') Then Q := T[E]
      Else If T[E] = '>' Then Break;
      Inc(E);
    End;
    If E > N Then Break;
    Tag := Copy(T, P + 1, E - P - 1);
    P := E + 1;
    Closing := (Tag <> '') And (Tag[1] = '/');
    If Closing Then
    Begin
      If Length(Stack) = 0 Then Break;
      Depth := High(Stack);
      SetLength(M.Pfx, Marks[Depth]);
      SetLength(M.Uri, Marks[Depth]);
      SetLength(Stack, Depth);
      SetLength(Marks, Depth);
      If Depth > 0 Then Cur := Stack[Depth - 1] Else Cur := Nil;
      Continue;
    End;
    SelfClose := (Tag <> '') And (Tag[Length(Tag)] = '/');
    If SelfClose Then SetLength(Tag, Length(Tag) - 1);
    { nom et attributs }
    K := 1;
    While (K <= Length(Tag)) And Not (Tag[K] In [' ', #9, #10, #13]) Do Inc(K);
    Nm := Copy(Tag, 1, K - 1);
    SetLength(RawN, 0);
    SetLength(RawV, 0);
    Mark := Length(M.Pfx);
    While K <= Length(Tag) Do
    Begin
      While (K <= Length(Tag)) And (Tag[K] In [' ', #9, #10, #13]) Do Inc(K);
      If K > Length(Tag) Then Break;
      E := K;
      While (E <= Length(Tag)) And (Tag[E] <> '=') And Not (Tag[E] In [' ', #9, #10, #13]) Do Inc(E);
      An := Copy(Tag, K, E - K);
      While (E <= Length(Tag)) And (Tag[E] <> '=') Do Inc(E);
      Inc(E);
      While (E <= Length(Tag)) And (Tag[E] In [' ', #9, #10, #13]) Do Inc(E);
      Av := '';
      If (E <= Length(Tag)) And ((Tag[E] = '"') Or (Tag[E] = '''')) Then
      Begin
        Q := Tag[E];
        K := E + 1;
        E := K;
        While (E <= Length(Tag)) And (Tag[E] <> Q) Do Inc(E);
        Av := XmlUnescape(Copy(Tag, K, E - K));
        K := E + 1;
      End
      Else K := E;
      If An = 'xmlns' Then
      Begin
        AddStr(M.Pfx, '');
        AddStr(M.Uri, Av);
      End
      Else If StartsWith(An, 'xmlns:') Then
      Begin
        AddStr(M.Pfx, Copy(An, 7, Length(An)));
        AddStr(M.Uri, Av);
      End
      Else
      Begin
        AddStr(RawN, An);
        AddStr(RawV, Av);
      End;
    End;
    X := XNew;
    X^.Name := NsResolve(M, Nm, False);
    For K := 0 To High(RawN) Do
    Begin
      AddStr(X^.ANames, NsResolve(M, RawN[K], True));
      AddStr(X^.AVals, RawV[K]);
    End;
    If Cur <> Nil Then
    Begin
      K := Length(Cur^.Kids);
      SetLength(Cur^.Kids, K + 1);
      Cur^.Kids[K] := X;
    End
    Else If Result = Nil Then Result := X;
    If SelfClose Then
    Begin
      SetLength(M.Pfx, Mark);
      SetLength(M.Uri, Mark);
      If (Cur = Nil) And (Result <> X) Then XFree(X);
    End
    Else
    Begin
      K := Length(Stack);
      SetLength(Stack, K + 1);
      SetLength(Marks, K + 1);
      Stack[K] := X;
      Marks[K] := Mark;
      Cur := X;
    End;
  End;
End;

{ attribut (nom local sans prefixe, ou "espace|nom") }
Function XAttr(P : PXml; Const Name : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  If P = Nil Then Exit;
  For K := 0 To High(P^.ANames) Do
    If (P^.ANames[K] = Name) Or EndsWith(P^.ANames[K], '|' + Name) Then
    Begin
      Result := P^.AVals[K];
      Exit;
    End;
End;

Function XHasAttr(P : PXml; Const Name : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  If P = Nil Then Exit;
  For K := 0 To High(P^.ANames) Do
    If (P^.ANames[K] = Name) Or EndsWith(P^.ANames[K], '|' + Name) Then Result := True;
End;

Function XLocal(P : PXml) : AnsiString;
Var K : LongInt;
Begin
  K := Pos('|', P^.Name);
  Result := Copy(P^.Name, K + 1, Length(P^.Name));
End;

Function XNs(P : PXml) : AnsiString;
Begin
  Result := Copy(P^.Name, 1, Pos('|', P^.Name) - 1);
End;

{ premier enfant de nom "espace|nom" ; recherche en profondeur si Deep }
Function XFind(P : PXml; Const Name : AnsiString; Deep : Boolean) : PXml;
Var K : LongInt;
Begin
  Result := Nil;
  If P = Nil Then Exit;
  For K := 0 To High(P^.Kids) Do
    If P^.Kids[K]^.Name = Name Then
    Begin
      Result := P^.Kids[K];
      Exit;
    End;
  If Deep Then
    For K := 0 To High(P^.Kids) Do
    Begin
      Result := XFind(P^.Kids[K], Name, True);
      If Result <> Nil Then Exit;
    End;
End;

Function XText(P : PXml; Const Name : AnsiString; Deep : Boolean) : AnsiString;
Var X : PXml;
Begin
  X := XFind(P, Name, Deep);
  If X <> Nil Then Result := X^.Text Else Result := '';
End;

{ texte d'un element, decode si encoding="base64" }
Function XValue(P : PXml) : AnsiString;
Begin
  If XAttr(P, 'encoding') = 'base64' Then Result := Base64Dec(P^.Text) Else Result := P^.Text;
End;

{ ---- HTTP/1.1 ---- }

Type
  THResp = Record
    Status : LongInt;
    HNames, HVals : TStrArr;
    Body : AnsiString;
  End;

Var
  HttpAuth : AnsiString;        { en-tete Authorization retenu }
  HttpConnected : Boolean;
  DavRootPath : AnsiString;     { chemin de la racine du depot (encode) }
  DavMe, DavRvr, DavTxr, DavTxn, DavRevStub : AnsiString;
  DavYoungest : LongInt;
  DavHostPort : AnsiString;     { schema://hote[:port] }

Function HGet(Const R : THResp; Const Name : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(R.HNames) Do
    If R.HNames[K] = LowerS(Name) Then
    Begin
      Result := R.HVals[K];
      Exit;
    End;
End;

Function HttpOpenConn : Boolean;
Begin
  Result := NetConnect(RaHost, RaPort, RaScheme = 'https');
  HttpConnected := Result;
  If Not Result Then
  Begin
    ErrPush(170013, Fmt1(Tr('Unable to connect to a repository at URL ''%s'''), U2N(RaOpenUrl)));
    ErrPush(NetErrCode, NetErr);
    FatalChain;
  End;
End;

{ une requete ; False si la connexion est tombee avant la reponse }
Function HttpOnce(Const Method, Path, Hdrs, Body : AnsiString; Var R : THResp) : Boolean;
Var Req, L, Te : AnsiString; K, N, C : LongInt; Cl : Int64; B : TSBuf; Chunk : AnsiString; Close : Boolean;
Begin
  Result := False;
  R.Status := 0;
  SetLength(R.HNames, 0);
  SetLength(R.HVals, 0);
  R.Body := '';
  If Not HttpConnected Then HttpOpenConn;
  Req := Method + ' ' + Path + ' HTTP/1.1'#13#10;
  If ((RaScheme = 'http') And (RaPort = 80)) Or ((RaScheme = 'https') And (RaPort = 443)) Then
    Req := Req + 'Host: ' + RaHost + #13#10
  Else Req := Req + 'Host: ' + RaHost + ':' + IStr(RaPort) + #13#10;
  Req := Req + 'User-Agent: SVN/' + SVN_VERSION + ' (Zero SVN ' + ZERO_VERSION + ', OS2-Zero)'#13#10;
  Req := Req + 'Connection: keep-alive'#13#10;
  Req := Req + 'DAV: http://subversion.tigris.org/xmlns/dav/svn/depth'#13#10;
  Req := Req + 'DAV: http://subversion.tigris.org/xmlns/dav/svn/mergeinfo'#13#10;
  Req := Req + 'DAV: http://subversion.tigris.org/xmlns/dav/svn/log-revprops'#13#10;
  If HttpAuth <> '' Then Req := Req + 'Authorization: ' + HttpAuth + #13#10;
  Req := Req + Hdrs;
  If (Body <> '') Or (Method = 'PUT') Or (Method = 'POST') Or (Method = 'PROPFIND') Or (Method = 'REPORT') Then
    Req := Req + 'Content-Length: ' + IStr(Length(Body)) + #13#10;
  Req := Req + #13#10;
  If Not NetSend(Req + Body) Then
  Begin
    NetClose;
    HttpConnected := False;
    Exit;
  End;
  If Not NetLine(L) Then
  Begin
    NetClose;
    HttpConnected := False;
    Exit;
  End;
  K := Pos(' ', L);
  R.Status := StrToIntDef(Copy(L, K + 1, 3), 0);
  While NetLine(L) And (L <> '') Do
  Begin
    K := Pos(':', L);
    If K > 0 Then
    Begin
      AddStr(R.HNames, LowerS(TrimS(Copy(L, 1, K - 1))));
      AddStr(R.HVals, TrimS(Copy(L, K + 1, Length(L))));
    End;
  End;
  If R.Status = 100 Then
  Begin
    SetLength(R.HNames, 0);
    SetLength(R.HVals, 0);
    If Not NetLine(L) Then Exit;
    K := Pos(' ', L);
    R.Status := StrToIntDef(Copy(L, K + 1, 3), 0);
    While NetLine(L) And (L <> '') Do
    Begin
      K := Pos(':', L);
      If K > 0 Then
      Begin
        AddStr(R.HNames, LowerS(TrimS(Copy(L, 1, K - 1))));
        AddStr(R.HVals, TrimS(Copy(L, K + 1, Length(L))));
      End;
    End;
  End;
  Close := LowerS(HGet(R, 'connection')) = 'close';
  Te := LowerS(HGet(R, 'transfer-encoding'));
  SBInit(B);
  If (Method = 'HEAD') Or (R.Status = 204) Or (R.Status = 304) Then
  Else If Pos('chunked', Te) > 0 Then
  Begin
    Repeat
      If Not NetLine(L) Then Break;
      K := Pos(';', L);
      If K > 0 Then L := Copy(L, 1, K - 1);
      L := TrimS(L);
      N := 0;
      For C := 1 To Length(L) Do N := N * 16 + HexVal(L[C]);
      If N = 0 Then
      Begin
        While NetLine(L) And (L <> '') Do ;
        Break;
      End;
      If Not NetBytes(N, Chunk) Then Break;
      SBAdd(B, Chunk);
      NetLine(L);
    Until False;
  End
  Else If HGet(R, 'content-length') <> '' Then
  Begin
    Cl := StrToIntDef(HGet(R, 'content-length'), 0);
    If NetBytes(Cl, Chunk) Then SBAdd(B, Chunk);
  End
  Else
  Begin
    While NetAvail > 0 Do
    Begin
      SBAdd(B, Copy(NetIn, NetPos, NetAvail));
      NetPos := Length(NetIn) + 1;
      If Not NetFill Then Break;
    End;
    Close := True;
  End;
  R.Body := SBText(B);
  If Close Then
  Begin
    NetClose;
    HttpConnected := False;
  End;
  Result := True;
End;

{ erreur de mod_dav_svn (corps <D:error>) }
Procedure DavErrPush(Const R : THResp);
Var X, H : PXml; Code : LongInt; Msg : AnsiString;
Begin
  X := XmlParse(R.Body);
  H := XFind(X, 'http://apache.org/dav/xmlns|human-readable', True);
  If H <> Nil Then
  Begin
    Code := StrToIntDef(XAttr(H, 'errcode'), 175002);
    Msg := TrimS(ReplaceAll(H^.Text, #10, ' '));
    ErrPush(Code, U2N(Msg));
  End;
  XFree(X);
End;

Procedure DavHttpFail(Const Method, Path : AnsiString; Const R : THResp);
Var K : LongInt;
Begin
  K := Length(ErrChain);
  DavErrPush(R);
  If Length(ErrChain) = K Then
  Begin
    If R.Status = 404 Then ErrPush(170000, Fmt1(Tr('URL ''%s'' doesn''t exist'), U2N(DavHostPort + UrlDecode(Path))))
    Else If R.Status = 403 Then ErrPush(175013, Fmt2(Tr('Access to ''%s'' forbidden'), U2N(UrlDecode(Path)), ''))
    Else ErrPush(175002, Fmt3(Tr('Unexpected HTTP status %s ''%s'' on ''%s'''), IStr(R.Status), '', U2N(UrlDecode(Path))));
  End;
  FatalChain;
End;

{ requete avec reprise de la connexion et authentification Basic }
Function HttpReq(Const Method, Path, Hdrs, Body : AnsiString) : THResp;
Var Attempt, K : LongInt; Wa, Realm, U, P : AnsiString; Got : Boolean;
Begin
  Attempt := 0;
  Got := False;
  Repeat
    If Not HttpOnce(Method, Path, Hdrs, Body, Result) Then
      If Not HttpOnce(Method, Path, Hdrs, Body, Result) Then
      Begin
        ErrPush(175012, Tr('Connection timed out'));
        ErrPush(210002, Tr('Network connection closed unexpectedly'));
        FatalChain;
      End;
    If Result.Status <> 401 Then
    Begin
      If Got Then CredsAccepted(U, P);
      Exit;
    End;
    Wa := HGet(Result, 'www-authenticate');
    Realm := '';
    K := Pos('realm="', Wa);
    If K > 0 Then
    Begin
      Realm := Copy(Wa, K + 7, Length(Wa));
      Realm := Copy(Realm, 1, Pos('"', Realm) - 1);
    End;
    Realm := '<' + DavHostPort + '> ' + Realm;
    If Not GetCreds(Realm, Attempt, U, P) Then
    Begin
      ErrPush(170001, Fmt1(Tr('%s: Authorization failed'), Method));
      FatalChain;
    End;
    Got := True;
    HttpAuth := 'Basic ' + Base64Enc(U + ':' + P);
    Inc(Attempt);
    If (Attempt > 3) Or (OptNonInteractive And (Attempt > 1)) Then
    Begin
      ErrPush(170001, Fmt1(Tr('%s: Authorization failed'), Method));
      FatalChain;
    End;
  Until False;
End;

Const
  XHDR = '<?xml version="1.0" encoding="utf-8"?>';

{ ---- WebDAV ---- }

Function DavPath(Const Rel : AnsiString) : AnsiString;
Begin
  If Rel = '' Then Result := DavRootPath Else Result := DavRootPath + '/' + UriEncode(Rel);
End;

Function DavRvrPath(Rev : LongInt; Const Rel : AnsiString) : AnsiString;
Begin
  Result := DavRvr + '/' + IStr(Rev);
  If Rel <> '' Then Result := Result + '/' + UriEncode(Rel);
End;

Function DavOptions(Const Path : AnsiString) : THResp;
Begin
  Result := HttpReq('OPTIONS', Path, 'Content-Type: text/xml'#13#10,
    XHDR + '<D:options xmlns:D="DAV:"><D:activity-collection-set></D:activity-collection-set></D:options>');
End;

Function DavOpen(Const Url : AnsiString) : Boolean;
Var U : TUrl; R : THResp; Hp, Loc : AnsiString;
Begin
  ParseUrl(Url, U);
  RaHost := U.Host;
  RaPort := U.Port;
  RaScheme := U.Scheme;
  If U.User <> '' Then
  Begin
    OptUser := U.User;
    OptUserSet := True;
  End;
  Hp := U.Host;
  If ((U.Scheme = 'http') And (U.Port <> 80)) Or ((U.Scheme = 'https') And (U.Port <> 443)) Then Hp := Hp + ':' + IStr(U.Port);
  DavHostPort := U.Scheme + '://' + Hp;
  HttpConnected := False;
  If U.Path = '' Then R := DavOptions('/') Else R := DavOptions('/' + UriEncode(U.Path));
  If (R.Status = 301) Or (R.Status = 302) Or (R.Status = 307) Or (R.Status = 308) Then
  Begin
    Loc := HGet(R, 'location');
    ErrPush(175011, Fmt1(Tr('Repository moved permanently to ''%s'''), Loc));
    FatalChain;
  End;
  If R.Status <> 200 Then DavHttpFail('OPTIONS', '/' + UriEncode(U.Path), R);
  DavMe := HGet(R, 'svn-me-resource');
  If DavMe = '' Then
  Begin
    ErrPush(170013, Fmt1(Tr('Unable to connect to a repository at URL ''%s'''), U2N(Url)));
    ErrPush(175003, Tr('The server does not support the HTTP/DAV protocol version 2 of Subversion (Subversion 1.7 or later is needed)'));
    FatalChain;
  End;
  DavRootPath := HGet(R, 'svn-repository-root');
  If (DavRootPath <> '') And (DavRootPath[Length(DavRootPath)] = '/') Then SetLength(DavRootPath, Length(DavRootPath) - 1);
  DavRvr := HGet(R, 'svn-rev-root-stub');
  DavTxr := HGet(R, 'svn-txn-root-stub');
  DavTxn := HGet(R, 'svn-txn-stub');
  DavRevStub := HGet(R, 'svn-rev-stub');
  RaUuid := HGet(R, 'svn-repository-uuid');
  DavYoungest := StrToIntDef(HGet(R, 'svn-youngest-rev'), -1);
  RaRoot := DavHostPort + DavRootPath;
  RaUrl := Url;
  Result := True;
End;

Function DavLatest : LongInt;
Var R : THResp;
Begin
  R := DavOptions(DavRootPath);
  If R.Status <> 200 Then DavHttpFail('OPTIONS', DavRootPath, R);
  Result := StrToIntDef(HGet(R, 'svn-youngest-rev'), -1);
  DavYoungest := Result;
End;

Function DavRev(Rev : LongInt) : LongInt;
Begin
  If Rev < 0 Then Result := DavLatest Else Result := Rev;
End;

Function DavDatedRev(Const Date : AnsiString) : LongInt;
Var R : THResp; X : PXml;
Begin
  R := HttpReq('REPORT', DavMe, 'Content-Type: text/xml'#13#10,
    XHDR + '<S:dated-rev-report xmlns:S="svn:" xmlns:D="DAV:"><D:creationdate>' + Date +
    '</D:creationdate></S:dated-rev-report>');
  If R.Status <> 200 Then DavHttpFail('REPORT', DavMe, R);
  X := XmlParse(R.Body);
  Result := StrToIntDef(TrimS(XText(X, NS_DAV + '|version-name', True)), -1);
  XFree(X);
End;

Const
  DavStatProps = '<prop><resourcetype/><getcontentlength/><version-name/><creationdate/>' +
    '<creator-displayname/><deadprop-count xmlns="http://subversion.tigris.org/xmlns/dav/"/></prop>';

{ remplit un TDirent depuis un <D:response> }
Procedure DavDirent(Resp : PXml; Var D : TDirent);
Var Pr, Rt : PXml; H : AnsiString;
Begin
  H := UrlDecode(TrimS(XText(Resp, NS_DAV + '|href', False)));
  If (H <> '') And (H[Length(H)] = '/') Then SetLength(H, Length(H) - 1);
  D.Name := RBase(H);
  Pr := XFind(Resp, NS_DAV + '|prop', True);
  Rt := XFind(Pr, NS_DAV + '|resourcetype', False);
  If (Rt <> Nil) And (XFind(Rt, NS_DAV + '|collection', False) <> Nil) Then D.Kind := NK_DIR Else D.Kind := NK_FILE;
  D.Size := StrToIntDef(TrimS(XText(Pr, NS_DAV + '|getcontentlength', False)), 0);
  D.HasProps := StrToIntDef(TrimS(XText(Pr, NS_V + '|deadprop-count', False)), 0) > 0;
  D.CRev := StrToIntDef(TrimS(XText(Pr, NS_DAV + '|version-name', False)), -1);
  D.CDate := TrimS(XText(Pr, NS_DAV + '|creationdate', False));
  D.CAuthor := XText(Pr, NS_DAV + '|creator-displayname', False);
End;

Function DavCheckPath(Const Rel : AnsiString; Rev : LongInt) : LongInt;
Var R : THResp; X : PXml; Rt : PXml;
Begin
  Rev := DavRev(Rev);
  R := HttpReq('PROPFIND', DavRvrPath(Rev, Rel), 'Content-Type: text/xml'#13#10'Depth: 0'#13#10,
    XHDR + '<propfind xmlns="DAV:"><prop><resourcetype/></prop></propfind>');
  If R.Status = 404 Then
  Begin
    Result := NK_NONE;
    Exit;
  End;
  If R.Status <> 207 Then DavHttpFail('PROPFIND', DavRvrPath(Rev, Rel), R);
  X := XmlParse(R.Body);
  Rt := XFind(X, NS_DAV + '|resourcetype', True);
  If (Rt <> Nil) And (XFind(Rt, NS_DAV + '|collection', False) <> Nil) Then Result := NK_DIR Else Result := NK_FILE;
  XFree(X);
End;

Function DavStat(Const Rel : AnsiString; Rev : LongInt; Var D : TDirent) : Boolean;
Var R : THResp; X : PXml;
Begin
  Rev := DavRev(Rev);
  R := HttpReq('PROPFIND', DavRvrPath(Rev, Rel), 'Content-Type: text/xml'#13#10'Depth: 0'#13#10,
    XHDR + '<propfind xmlns="DAV:">' + DavStatProps + '</propfind>');
  If R.Status = 404 Then
  Begin
    Result := False;
    Exit;
  End;
  If R.Status <> 207 Then DavHttpFail('PROPFIND', DavRvrPath(Rev, Rel), R);
  X := XmlParse(R.Body);
  DavDirent(XFind(X, NS_DAV + '|response', True), D);
  D.Name := RBase(Rel);
  XFree(X);
  Result := True;
End;

{ proprietes de noeud d'un <D:prop> (allprop) }
Procedure DavNodeProps(Pr : PXml; Var Props : TProps);
Var K : LongInt; C : PXml; Ns, Nm : AnsiString;
Begin
  SetLength(Props, 0);
  If Pr = Nil Then Exit;
  For K := 0 To High(Pr^.Kids) Do
  Begin
    C := Pr^.Kids[K];
    Ns := XNs(C);
    Nm := XLocal(C);
    If Ns = NS_PSVN Then PropPut(Props, 'svn:' + Nm, XValue(C))
    Else If Ns = NS_PCUST Then PropPut(Props, Nm, XValue(C));
  End;
End;

Function DavAllProps(Const Path : AnsiString; Var Props : TProps; Var Md5 : AnsiString) : Boolean;
Var R : THResp; X, Pr : PXml;
Begin
  R := HttpReq('PROPFIND', Path, 'Content-Type: text/xml'#13#10'Depth: 0'#13#10,
    XHDR + '<propfind xmlns="DAV:"><allprop/></propfind>');
  Result := R.Status = 207;
  If R.Status = 404 Then Exit;
  If R.Status <> 207 Then DavHttpFail('PROPFIND', Path, R);
  X := XmlParse(R.Body);
  Pr := XFind(X, NS_DAV + '|prop', True);
  DavNodeProps(Pr, Props);
  Md5 := TrimS(XText(Pr, NS_V + '|md5-checksum', False));
  XFree(X);
End;

Function DavGetFile(Const Rel : AnsiString; Rev : LongInt; WantText, WantProps : Boolean;
  Var Text : AnsiString; Var Props : TProps; Var FRev : LongInt; Var Md5 : AnsiString) : Boolean;
Var R : THResp; D : TDirent;
Begin
  Rev := DavRev(Rev);
  FRev := Rev;
  Text := '';
  Md5 := '';
  SetLength(Props, 0);
  If WantProps Then
  Begin
    If Not DavAllProps(DavRvrPath(Rev, Rel), Props, Md5) Then
    Begin
      ErrPush(160013, Fmt2(Tr('File not found: revision %s, path ''%s'''), IStr(Rev), U2N('/' + Rel)));
      FatalChain;
    End;
    If DavStat(Rel, Rev, D) Then
    Begin
      PropPut(Props, 'svn:entry:committed-rev', IStr(D.CRev));
      PropPut(Props, 'svn:entry:committed-date', D.CDate);
      PropPut(Props, 'svn:entry:last-author', D.CAuthor);
    End;
  End;
  If WantText Then
  Begin
    R := HttpReq('GET', DavRvrPath(Rev, Rel), '', '');
    If R.Status = 404 Then
    Begin
      ErrPush(160013, Fmt2(Tr('File not found: revision %s, path ''%s'''), IStr(Rev), U2N('/' + Rel)));
      FatalChain;
    End;
    If R.Status <> 200 Then DavHttpFail('GET', DavRvrPath(Rev, Rel), R);
    Text := R.Body;
    If Md5 = '' Then Md5 := Md5Hex(Text);
  End;
  Result := True;
End;

Function DavGetDir(Const Rel : AnsiString; Rev : LongInt; WantProps : Boolean;
  Var Ents : TDirents; Var Props : TProps; Var FRev : LongInt) : Boolean;
Var R : THResp; X, Ms : PXml; K, N : LongInt; D : TDirent; Base, H, Md : AnsiString;
Begin
  Rev := DavRev(Rev);
  FRev := Rev;
  SetLength(Ents, 0);
  SetLength(Props, 0);
  Base := DavRvrPath(Rev, Rel);
  R := HttpReq('PROPFIND', Base, 'Content-Type: text/xml'#13#10'Depth: 1'#13#10,
    XHDR + '<propfind xmlns="DAV:">' + DavStatProps + '</propfind>');
  If R.Status = 404 Then
  Begin
    ErrPush(160013, Fmt2(Tr('Path ''%s'' not found in revision %s'), U2N('/' + Rel), IStr(Rev)));
    FatalChain;
  End;
  If R.Status <> 207 Then DavHttpFail('PROPFIND', Base, R);
  X := XmlParse(R.Body);
  Ms := X;
  N := 0;
  For K := 0 To High(Ms^.Kids) Do
  Begin
    If Ms^.Kids[K]^.Name <> NS_DAV + '|response' Then Continue;
    H := TrimS(XText(Ms^.Kids[K], NS_DAV + '|href', False));
    If (H <> '') And (H[Length(H)] = '/') Then SetLength(H, Length(H) - 1);
    If UrlDecode(H) = UrlDecode(Base) Then Continue;
    DavDirent(Ms^.Kids[K], D);
    D.Name := UrlDecode(D.Name);
    SetLength(Ents, N + 1);
    Ents[N] := D;
    Inc(N);
  End;
  XFree(X);
  If WantProps Then DavAllProps(Base, Props, Md);
  Result := True;
End;

Procedure DavLog(Const Paths : TStrArr; StartRev, EndRev, Limit : LongInt; Changed, Strict, AllProps : Boolean;
  Const RevProps : TStrArr; Var Ents : TLogEntries);
Var B, Ln : AnsiString; K, J, N, N2, Peg : LongInt; R : THResp; X, It, C : PXml; E : TLogEntry; Nm : AnsiString;
Begin
  If StartRev < 0 Then StartRev := DavLatest;
  If EndRev < 0 Then EndRev := DavLatest;
  Peg := StartRev;
  If EndRev > Peg Then Peg := EndRev;
  B := XHDR + '<S:log-report xmlns:S="svn:"><S:start-revision>' + IStr(StartRev) + '</S:start-revision>' +
    '<S:end-revision>' + IStr(EndRev) + '</S:end-revision>';
  If Limit > 0 Then B := B + '<S:limit>' + IStr(Limit) + '</S:limit>';
  If Changed Then B := B + '<S:discover-changed-paths/>';
  If Strict Then B := B + '<S:strict-node-history/>';
  If AllProps Then B := B + '<S:all-revprops/>'
  Else
  Begin
    For K := 0 To High(RevProps) Do B := B + '<S:revprop>' + XmlEscape(RevProps[K]) + '</S:revprop>';
    If Length(RevProps) = 0 Then B := B + '<S:no-revprops/>';
  End;
  For K := 0 To High(Paths) Do B := B + '<S:path>' + XmlEscape(Paths[K]) + '</S:path>';
  B := B + '<S:encode-binary-props/></S:log-report>';
  R := HttpReq('REPORT', DavRvrPath(Peg, ''), 'Content-Type: text/xml'#13#10, B);
  If R.Status <> 200 Then DavHttpFail('REPORT', DavRvrPath(Peg, ''), R);
  X := XmlParse(R.Body);
  SetLength(Ents, 0);
  N := 0;
  If X <> Nil Then
    For K := 0 To High(X^.Kids) Do
    Begin
      It := X^.Kids[K];
      If XLocal(It) <> 'log-item' Then Continue;
      E.Rev := -1; E.Author := ''; E.Date := ''; E.Msg := '';
      E.HasAuthor := False; E.HasDate := False; E.HasMsg := False;
      SetLength(E.Paths, 0);
      SetLength(E.RevProps, 0);
      For J := 0 To High(It^.Kids) Do
      Begin
        C := It^.Kids[J];
        Ln := XLocal(C);
        If Ln = 'version-name' Then E.Rev := StrToIntDef(TrimS(C^.Text), -1)
        Else If Ln = 'creator-displayname' Then
        Begin
          E.Author := XValue(C); E.HasAuthor := True;
        End
        Else If Ln = 'date' Then
        Begin
          E.Date := TrimS(XValue(C)); E.HasDate := True;
        End
        Else If Ln = 'comment' Then
        Begin
          E.Msg := XValue(C); E.HasMsg := True;
        End
        Else If Ln = 'revprop' Then
        Begin
          Nm := XAttr(C, 'name');
          PropPut(E.RevProps, Nm, XValue(C));
          If Nm = 'svn:author' Then
          Begin
            E.Author := XValue(C); E.HasAuthor := True;
          End;
          If Nm = 'svn:date' Then
          Begin
            E.Date := XValue(C); E.HasDate := True;
          End;
          If Nm = 'svn:log' Then
          Begin
            E.Msg := XValue(C); E.HasMsg := True;
          End;
        End
        Else If (Ln = 'added-path') Or (Ln = 'replaced-path') Or (Ln = 'deleted-path') Or (Ln = 'modified-path') Then
        Begin
          N2 := Length(E.Paths);
          SetLength(E.Paths, N2 + 1);
          E.Paths[N2].Path := C^.Text;
          E.Paths[N2].Action := UpCase(Ln[1]);
          E.Paths[N2].CopyPath := XAttr(C, 'copyfrom-path');
          E.Paths[N2].CopyRev := StrToIntDef(XAttr(C, 'copyfrom-rev'), -1);
          E.Paths[N2].Kind := KindFromWord(XAttr(C, 'node-kind'));
          E.Paths[N2].TextMods := XAttr(C, 'text-mods');
          E.Paths[N2].PropMods := XAttr(C, 'prop-mods');
        End;
      End;
      If AllProps Then
      Begin
        If E.HasAuthor Then PropPut(E.RevProps, 'svn:author', E.Author);
        If E.HasDate Then PropPut(E.RevProps, 'svn:date', E.Date);
        If E.HasMsg Then PropPut(E.RevProps, 'svn:log', E.Msg);
      End;
      SetLength(Ents, N + 1);
      Ents[N] := E;
      Inc(N);
    End;
  XFree(X);
End;

{ ---- update-report (send-all) -> operations d'editeur ---- }

Procedure DavWalkEdit(P : PXml; Const Path : AnsiString);
Var K : LongInt; C : PXml; Ln, Sub : AnsiString; E : TEdOp; IsFile : Boolean;
Begin
  For K := 0 To High(P^.Kids) Do
  Begin
    C := P^.Kids[K];
    If XNs(C) <> NS_SVN Then Continue;
    Ln := XLocal(C);
    EdInit(E);
    If Ln = 'target-revision' Then
    Begin
      E.Cmd := ED_TARGET_REV;
      E.Rev := StrToIntDef(XAttr(C, 'rev'), -1);
      EdHandle(E);
    End
    Else If (Ln = 'open-directory') Or (Ln = 'add-directory') Or (Ln = 'open-file') Or (Ln = 'add-file') Then
    Begin
      IsFile := (Ln = 'open-file') Or (Ln = 'add-file');
      If XHasAttr(C, 'name') Then Sub := RJoin(Path, XAttr(C, 'name')) Else Sub := Path;
      E.Path := Sub;
      E.Rev := StrToIntDef(XAttr(C, 'rev'), -1);
      E.CopyPath := XAttr(C, 'copyfrom-path');
      E.CopyRev := StrToIntDef(XAttr(C, 'copyfrom-rev'), -1);
      If (Ln = 'open-directory') And Not XHasAttr(C, 'name') Then E.Cmd := ED_OPEN_ROOT
      Else If Ln = 'open-directory' Then E.Cmd := ED_OPEN_DIR
      Else If Ln = 'add-directory' Then E.Cmd := ED_ADD_DIR
      Else If Ln = 'open-file' Then E.Cmd := ED_OPEN_FILE
      Else E.Cmd := ED_ADD_FILE;
      If (Ln = 'add-directory') And Not XHasAttr(C, 'name') Then E.Cmd := ED_OPEN_ROOT;
      EdHandle(E);
      DavWalkEdit(C, Sub);
      EdInit(E);
      E.Path := Sub;
      If IsFile Then
      Begin
        E.Cmd := ED_CLOSE_FILE;
        E.Md5 := TrimS(XText(C, NS_V + '|md5-checksum', True));
      End
      Else E.Cmd := ED_CLOSE_DIR;
      EdHandle(E);
    End
    Else If Ln = 'delete-entry' Then
    Begin
      E.Cmd := ED_DELETE;
      E.Path := RJoin(Path, XAttr(C, 'name'));
      E.Rev := StrToIntDef(XAttr(C, 'rev'), -1);
      EdHandle(E);
    End
    Else If (Ln = 'absent-directory') Or (Ln = 'absent-file') Then
    Begin
      If Ln = 'absent-directory' Then E.Cmd := ED_ABSENT_DIR Else E.Cmd := ED_ABSENT_FILE;
      E.Path := RJoin(Path, XAttr(C, 'name'));
      EdHandle(E);
    End
    Else If (Ln = 'set-prop') Or (Ln = 'remove-prop') Then
    Begin
      If (P^.Name = NS_SVN + '|open-file') Or (P^.Name = NS_SVN + '|add-file') Then E.Cmd := ED_FILE_PROP
      Else E.Cmd := ED_DIR_PROP;
      E.Path := Path;
      E.Name := XAttr(C, 'name');
      E.Del := Ln = 'remove-prop';
      E.Value := XValue(C);
      EdHandle(E);
    End
    Else If Ln = 'txdelta' Then
    Begin
      E.Cmd := ED_TEXT_DELTA;
      E.Path := Path;
      E.Data := Base64Dec(C^.Text);
      E.Md5 := XAttr(C, 'base-checksum');
      EdHandle(E);
    End;
  End;
End;

Procedure DavUpdate(Const Mode, AnchorUrl, Target : AnsiString; Rev, Depth : LongInt;
  Const SwUrl : AnsiString; IgnoreAncestry, TextDeltas : Boolean; Const Reps : TReports);
Var B, Attrs : AnsiString; K : LongInt; R : THResp; X : PXml; E : TEdOp;
Begin
  B := '<S:update-report send-all="true" xmlns:S="svn:">' +
    '<S:src-path>' + XmlEscape(AnchorUrl) + '</S:src-path>';
  If Rev >= 0 Then B := B + '<S:target-revision>' + IStr(Rev) + '</S:target-revision>';
  If Target <> '' Then B := B + '<S:update-target>' + XmlEscape(Target) + '</S:update-target>';
  If SwUrl <> '' Then B := B + '<S:dst-path>' + XmlEscape(SwUrl) + '</S:dst-path>';
  B := B + '<S:depth>' + DepthName(Depth) + '</S:depth>';
  If IgnoreAncestry Then B := B + '<S:ignore-ancestry>yes</S:ignore-ancestry>';
  If Not TextDeltas Then B := B + '<S:text-deltas>no</S:text-deltas>';
  If Mode = 'switch' Then B := B + '<S:send-copyfrom-args>no</S:send-copyfrom-args>';
  For K := 0 To High(Reps) Do
  Begin
    If Reps[K].Kind = 1 Then
    Begin
      B := B + '<S:missing>' + XmlEscape(Reps[K].Path) + '</S:missing>';
      Continue;
    End;
    Attrs := ' rev="' + IStr(Reps[K].Rev) + '" depth="' + DepthName(Reps[K].Depth) + '"';
    If Reps[K].StartEmpty Then Attrs := Attrs + ' start-empty="true"';
    If Reps[K].LockToken <> '' Then Attrs := Attrs + ' lock-token="' + XmlEscape(Reps[K].LockToken) + '"';
    If Reps[K].Kind = 2 Then Attrs := Attrs + ' linkpath="' + XmlEscape('/' + UrlSkip(RaRoot, Reps[K].Url)) + '"';
    B := B + '<S:entry' + Attrs + '>' + XmlEscape(Reps[K].Path) + '</S:entry>';
  End;
  B := B + '</S:update-report>';
  R := HttpReq('REPORT', DavMe, 'Content-Type: text/xml'#13#10, B);
  If R.Status <> 200 Then DavHttpFail('REPORT', DavMe, R);
  X := XmlParse(R.Body);
  If X = Nil Then Fatal(175009, Tr('The XML response contains invalid XML'));
  DavWalkEdit(X, '');
  XFree(X);
  EdInit(E);
  E.Cmd := ED_CLOSE_EDIT;
  EdHandle(E);
End;

{ ---- validation (HTTP v2) ---- }

Function SkelAtom(Const S : AnsiString) : AnsiString;
Begin
  Result := IStr(Length(S)) + ' ' + S;
End;

Function DavPropXml(Const N, V : AnsiString; Del : Boolean) : AnsiString;
Var Tag, Ns : AnsiString;
Begin
  If StartsWith(N, 'svn:') Then
  Begin
    Tag := 'S:' + Copy(N, 5, Length(N));
    Ns := '';
  End
  Else
  Begin
    Tag := 'C:' + N;
    Ns := '';
  End;
  If Del Then Result := '<' + Tag + '/>'
  Else If XmlSafe(V) Then Result := '<' + Tag + '>' + XmlEscape(V) + '</' + Tag + '>'
  Else Result := '<' + Tag + ' V:encoding="base64">' + Base64Enc(V) + '</' + Tag + '>';
End;

Procedure DavPropPatch(Const Path, Hdrs : AnsiString; Const It : TCommitItem);
Var B, S, D : AnsiString; K : LongInt; R : THResp;
Begin
  S := ''; D := '';
  For K := 0 To High(It.PNames) Do
    If It.PDels[K] Then D := D + DavPropXml(It.PNames[K], '', True)
    Else S := S + DavPropXml(It.PNames[K], It.PValues[K], False);
  B := XHDR + '<D:propertyupdate xmlns:D="DAV:" xmlns:V="http://subversion.tigris.org/xmlns/dav/" ' +
    'xmlns:C="http://subversion.tigris.org/xmlns/custom/" xmlns:S="http://subversion.tigris.org/xmlns/svn/">';
  If S <> '' Then B := B + '<D:set><D:prop>' + S + '</D:prop></D:set>';
  If D <> '' Then B := B + '<D:remove><D:prop>' + D + '</D:prop></D:remove>';
  B := B + '</D:propertyupdate>';
  R := HttpReq('PROPPATCH', Path, 'Content-Type: text/xml'#13#10 + Hdrs, B);
  If (R.Status <> 207) And (R.Status <> 200) Then DavHttpFail('PROPPATCH', Path, R);
End;

Procedure DavCommit(Const LogMsg : AnsiString; Const RevProps : TProps; Var Items : TCommitItems;
  Const LockPaths, LockToks : TStrArr; KeepLocks : Boolean; Var NewRev : LongInt; Var NDate, NAuthor, PostErr : AnsiString);
Var Sk, Txn, TxPath, Hdrs, B, LockHdr : AnsiString; K, J, T, N : LongInt; R : THResp; Order : TIntArr; X : PXml;
  Procedure Abort_;
  Var R2 : THResp;
  Begin
    R2 := HttpReq('DELETE', DavTxn + '/' + Txn, '', '');
  End;
  Procedure Need(Const Method, Path : AnsiString; Const Rr : THResp; Ok1, Ok2 : LongInt);
  Begin
    If (Rr.Status <> Ok1) And (Rr.Status <> Ok2) Then
    Begin
      Abort_;
      DavHttpFail(Method, Path, Rr);
    End;
  End;
Begin
  Sk := '(create-txn-with-props (' + SkelAtom('svn:log') + ' ' + SkelAtom(LogMsg);
  For K := 0 To High(RevProps) Do Sk := Sk + ' ' + SkelAtom(RevProps[K].Name) + ' ' + SkelAtom(RevProps[K].Value);
  Sk := Sk + '))';
  R := HttpReq('POST', DavMe, 'Content-Type: application/vnd.svn-skel'#13#10, Sk);
  If (R.Status <> 201) And (R.Status <> 200) Then DavHttpFail('POST', DavMe, R);
  Txn := HGet(R, 'svn-txn-name');
  If Txn = '' Then Fatal(175002, Tr('POST request did not return transaction information'));
  CommitStarted;
  N := Length(Items);
  SetLength(Order, N);
  For K := 0 To N - 1 Do Order[K] := K;
  For K := 1 To N - 1 Do
  Begin
    T := Order[K];
    J := K - 1;
    While (J >= 0) And (PathCmp(Items[Order[J]].Path, Items[T].Path) > 0) Do
    Begin
      Order[J + 1] := Order[J];
      Dec(J);
    End;
    Order[J + 1] := T;
  End;
  For J := 0 To N - 1 Do
  Begin
    K := Order[J];
    TxPath := DavTxr + '/' + Txn;
    If Items[K].Path <> '' Then TxPath := TxPath + '/' + UriEncode(Items[K].Path);
    LockHdr := '';
    If Items[K].LockToken <> '' Then
      LockHdr := 'If: <' + RaRoot + '/' + UriEncode(Items[K].Path) + '> (<' + Items[K].LockToken + '>)'#13#10;
    If (Items[K].Action = 'D') Or (Items[K].Action = 'R') Then
    Begin
      R := HttpReq('DELETE', TxPath, 'X-SVN-Version-Name: ' + IStr(Items[K].BaseRev) + #13#10 + LockHdr, '');
      Need('DELETE', TxPath, R, 204, 200);
    End;
    If Items[K].Action = 'D' Then Continue;
    If ((Items[K].Action = 'A') Or (Items[K].Action = 'R')) And (Items[K].CopyPath <> '') Then
    Begin
      R := HttpReq('COPY', DavRvrPath(Items[K].CopyRev, Items[K].CopyPath),
        'Destination: ' + DavHostPort + TxPath + #13#10'Depth: infinity'#13#10'Overwrite: F'#13#10, '');
      Need('COPY', DavRvrPath(Items[K].CopyRev, Items[K].CopyPath), R, 201, 204);
    End
    Else If ((Items[K].Action = 'A') Or (Items[K].Action = 'R')) And (Items[K].Kind = NK_DIR) Then
    Begin
      R := HttpReq('MKCOL', TxPath, '', '');
      Need('MKCOL', TxPath, R, 201, 201);
    End;
    If (Items[K].Kind = NK_FILE) And (Items[K].TextMod Or ((Items[K].Action <> 'M') And (Items[K].CopyPath = ''))) Then
    Begin
      Hdrs := 'Content-Type: application/vnd.svn-svndiff'#13#10;
      If (Items[K].Action = 'M') Or (Items[K].CopyPath <> '') Then
      Begin
        If Items[K].Action = 'M' Then Hdrs := Hdrs + 'X-SVN-Version-Name: ' + IStr(Items[K].BaseRev) + #13#10;
        If Items[K].BaseMd5 <> '' Then Hdrs := Hdrs + 'X-SVN-Base-Fulltext-MD5: ' + Items[K].BaseMd5 + #13#10;
      End;
      Hdrs := Hdrs + 'X-SVN-Result-Fulltext-MD5: ' + Items[K].ResMd5 + #13#10;
      R := HttpReq('PUT', TxPath, Hdrs + LockHdr, SvnDiffFull(Items[K].Text));
      Need('PUT', TxPath, R, 201, 204);
    End;
    If Length(Items[K].PNames) > 0 Then
    Begin
      If Items[K].Action = 'M' Then Hdrs := 'X-SVN-Version-Name: ' + IStr(Items[K].BaseRev) + #13#10 Else Hdrs := '';
      DavPropPatch(TxPath, Hdrs + LockHdr, Items[K]);
    End;
  End;
  B := XHDR + '<D:merge xmlns:D="DAV:"><D:source><D:href>' + XmlEscape(DavTxn + '/' + Txn) +
    '</D:href></D:source><D:no-auto-merge/><D:no-checkout/><D:prop><D:checked-in/><D:version-name/>' +
    '<D:resourcetype/><D:creationdate/><D:creator-displayname/></D:prop>';
  If Length(LockPaths) > 0 Then
  Begin
    B := B + '<S:lock-token-list xmlns:S="svn:">';
    For K := 0 To High(LockPaths) Do
      B := B + '<S:lock><S:lock-path>' + XmlEscape(LockPaths[K]) + '</S:lock-path><S:lock-token>' +
        XmlEscape(LockToks[K]) + '</S:lock-token></S:lock>';
    B := B + '</S:lock-token-list>';
  End;
  B := B + '</D:merge>';
  If KeepLocks Then Hdrs := 'X-SVN-Options: no-merge-response'#13#10
  Else Hdrs := 'X-SVN-Options: release-locks no-merge-response'#13#10;
  R := HttpReq('MERGE', DavRootPath, 'Content-Type: text/xml'#13#10 + Hdrs, B);
  If R.Status <> 200 Then
  Begin
    Abort_;
    DavHttpFail('MERGE', DavRootPath, R);
  End;
  X := XmlParse(R.Body);
  NewRev := StrToIntDef(TrimS(XText(X, NS_DAV + '|version-name', True)), -1);
  NDate := TrimS(XText(X, NS_DAV + '|creationdate', True));
  NAuthor := XText(X, NS_DAV + '|creator-displayname', True);
  PostErr := XText(X, NS_SVN + '|post-commit-err', True);
  XFree(X);
End;

{ ---- verrous ---- }

Function DavLock(Const Rel, Comment : AnsiString; Steal : Boolean; CurRev : LongInt; Var Lk : TLock) : Boolean;
Var R : THResp; B, H : AnsiString; X : PXml;
Begin
  B := XHDR + '<D:lockinfo xmlns:D="DAV:"><D:lockscope><D:exclusive/></D:lockscope><D:locktype><D:write/></D:locktype>';
  If Comment <> '' Then B := B + '<D:owner>' + XmlEscape(Comment) + '</D:owner>';
  B := B + '</D:lockinfo>';
  H := 'Content-Type: text/xml'#13#10'Depth: 0'#13#10;
  If CurRev >= 0 Then H := H + 'X-SVN-Version-Name: ' + IStr(CurRev) + #13#10;
  If Steal Then H := H + 'X-SVN-Options: lock-steal'#13#10;
  R := HttpReq('LOCK', DavPath(Rel), H, B);
  If R.Status <> 200 Then
  Begin
    DavErrPush(R);
    If R.Status = 423 Then ErrPush(160035, Fmt1(Tr('Path ''%s'' is already locked'), U2N('/' + Rel)))
    Else ErrPush(175002, Fmt2(Tr('Lock request failed: %s %s'), IStr(R.Status), ''));
    Result := False;
    Exit;
  End;
  X := XmlParse(R.Body);
  Lk.Path := '/' + Rel;
  Lk.Token := TrimS(XText(XFind(X, NS_DAV + '|locktoken', True), NS_DAV + '|href', True));
  Lk.Owner := HGet(R, 'x-svn-lock-owner');
  Lk.Comment := XText(X, NS_DAV + '|owner', True);
  Lk.Created := HGet(R, 'x-svn-creation-date');
  Lk.Expires := '';
  XFree(X);
  Result := True;
End;

Function DavGetLockToken(Const Rel : AnsiString) : AnsiString;
Var R : THResp; X : PXml;
Begin
  Result := '';
  R := HttpReq('PROPFIND', DavPath(Rel), 'Content-Type: text/xml'#13#10'Depth: 0'#13#10,
    XHDR + '<propfind xmlns="DAV:"><prop><lockdiscovery/></prop></propfind>');
  If R.Status <> 207 Then Exit;
  X := XmlParse(R.Body);
  Result := TrimS(XText(XFind(X, NS_DAV + '|locktoken', True), NS_DAV + '|href', True));
  XFree(X);
End;

Function DavUnlock(Const Rel, Token : AnsiString; Force : Boolean) : Boolean;
Var R : THResp; H, Tk : AnsiString;
Begin
  Tk := Token;
  If Tk = '' Then Tk := DavGetLockToken(Rel);
  If Tk = '' Then
  Begin
    ErrPush(160040, Fmt1(Tr('''%s'' is not locked in the repository'), U2N('/' + Rel)));
    Result := False;
    Exit;
  End;
  H := 'Lock-Token: <' + Tk + '>'#13#10;
  If Force Then H := H + 'X-SVN-Options: lock-break'#13#10;
  R := HttpReq('UNLOCK', DavPath(Rel), H, '');
  Result := (R.Status = 204) Or (R.Status = 200);
  If Not Result Then
  Begin
    DavErrPush(R);
    ErrPush(175002, Fmt2(Tr('Unlock request failed: %s %s'), IStr(R.Status), ''));
  End;
End;

Procedure DavGetLocks(Const Rel : AnsiString; Depth : LongInt; Var Lks : TLocks);
Var R : THResp; X, L : PXml; K, N : LongInt;
Begin
  SetLength(Lks, 0);
  R := HttpReq('REPORT', DavPath(Rel), 'Content-Type: text/xml'#13#10,
    XHDR + '<S:get-locks-report xmlns:S="svn:" depth="' + DepthName(Depth) + '"></S:get-locks-report>');
  If R.Status <> 200 Then Exit;
  X := XmlParse(R.Body);
  N := 0;
  If X <> Nil Then
    For K := 0 To High(X^.Kids) Do
    Begin
      L := X^.Kids[K];
      If XLocal(L) <> 'lock' Then Continue;
      SetLength(Lks, N + 1);
      Lks[N].Path := XText(L, NS_SVN + '|path', False);
      Lks[N].Token := XText(L, NS_SVN + '|token', False);
      Lks[N].Owner := XValue(XFind(L, NS_SVN + '|owner', False));
      If XFind(L, NS_SVN + '|comment', False) <> Nil Then Lks[N].Comment := XValue(XFind(L, NS_SVN + '|comment', False))
      Else Lks[N].Comment := '';
      Lks[N].Created := XText(L, NS_SVN + '|creationdate', False);
      Lks[N].Expires := XText(L, NS_SVN + '|expirationdate', False);
      Inc(N);
    End;
  XFree(X);
End;

{ ---- proprietes de revision ---- }

Procedure DavRevPropList(Rev : LongInt; Var Pr : TProps);
Var Md : AnsiString;
Begin
  If Not DavAllProps(DavRevStub + '/' + IStr(Rev), Pr, Md) Then
    Fatal(160006, Fmt1(Tr('No such revision %s'), IStr(Rev)));
End;

Procedure DavRevPropSet(Rev : LongInt; Const Name, Value : AnsiString; Del : Boolean);
Var It : TCommitItem;
Begin
  CiInit(It);
  CiProp(It, Name, Value, Del);
  DavPropPatch(DavRevStub + '/' + IStr(Rev), '', It);
End;

{ ==================================================================== }
{ Partie 9 - Couche d'acces commune (RA) : svn:// ou http(s)://          }
{ Les chemins sont relatifs a la racine du depot (UTF-8, sans '/').      }
{ ==================================================================== }

Var
  RaIsOpen : Boolean;

{ ouvre une session pour Url (garde la session si meme depot) }
Procedure RaOpen(Const Url0 : AnsiString);
Var U : TUrl; Url : AnsiString;
Begin
  Url := CanonUrl(Url0);
  If RaIsOpen And (UrlSkip(RaRoot, Url) <> #1) Then
  Begin
    RaUrl := Url;
    Exit;
  End;
  If RaIsOpen Then NetClose;
  RaIsOpen := False;
  RaOpenUrl := Url;
  If Not ParseUrl(Url, U) Then
    Fatal(170000, Fmt1(Tr('Illegal repository URL ''%s'''), U2N(Url)));
  If U.Scheme = 'svn' Then
  Begin
    RaKind := RA_SVN;
    RsOpen(Url);
    RsReparent(RaRoot);
  End
  Else If (U.Scheme = 'http') Or (U.Scheme = 'https') Then
  Begin
    RaKind := RA_DAV;
    DavOpen(Url);
  End
  Else If U.Scheme = 'file' Then
  Begin
    ErrPush(170000, Fmt1(Tr('Unable to open an ra_local session to URL'), ''));
    ErrPush(170000, Fmt1(Tr('Unrecognized URL scheme for ''%s'''), U2N(Url)) +
      Tr(' (Zero SVN: file:// is not supported, use svnserve and svn://)'));
    FatalChain;
  End
  Else
    Fatal(170000, Fmt1(Tr('Unrecognized URL scheme for ''%s'''), U2N(Url)));
  RaIsOpen := True;
End;

{ chemin d'une URL relatif a la racine du depot }
Function RaRel(Const Url : AnsiString) : AnsiString;
Begin
  Result := UrlSkip(RaRoot, CanonUrl(Url));
  If Result = #1 Then
    Fatal(170000, Fmt2(Tr('URL ''%s'' is not a child of repository root URL ''%s'''), U2N(Url), U2N(RaRoot)));
End;

Function RaLatest : LongInt;
Begin
  If RaKind = RA_SVN Then Result := RsLatest Else Result := DavLatest;
End;

Function RaDatedRev(Const IsoDate : AnsiString) : LongInt;
Begin
  If RaKind = RA_SVN Then Result := RsDatedRev(IsoDate) Else Result := DavDatedRev(IsoDate);
End;

Function RaCheckPath(Const Rel : AnsiString; Rev : LongInt) : LongInt;
Begin
  If RaKind = RA_SVN Then Result := RsCheckPath(Rel, Rev) Else Result := DavCheckPath(Rel, Rev);
End;

Function RaStat(Const Rel : AnsiString; Rev : LongInt; Var D : TDirent) : Boolean;
Begin
  If RaKind = RA_SVN Then Result := RsStat(Rel, Rev, D) Else Result := DavStat(Rel, Rev, D);
End;

Function RaGetFile(Const Rel : AnsiString; Rev : LongInt; WantText, WantProps : Boolean;
  Var Text : AnsiString; Var Props : TProps; Var FRev : LongInt; Var Md5 : AnsiString) : Boolean;
Begin
  If RaKind = RA_SVN Then Result := RsGetFile(Rel, Rev, WantText, WantProps, Text, Props, FRev, Md5)
  Else Result := DavGetFile(Rel, Rev, WantText, WantProps, Text, Props, FRev, Md5);
End;

Function RaGetDir(Const Rel : AnsiString; Rev : LongInt; WantProps : Boolean;
  Var Ents : TDirents; Var Props : TProps; Var FRev : LongInt) : Boolean;
Var K, J : LongInt; T : TDirent;
Begin
  If RaKind = RA_SVN Then Result := RsGetDir(Rel, Rev, WantProps, Ents, Props, FRev)
  Else Result := DavGetDir(Rel, Rev, WantProps, Ents, Props, FRev);
  { ordre alphabetique (octets), comme svn ls }
  For K := 1 To High(Ents) Do
  Begin
    T := Ents[K];
    J := K - 1;
    While (J >= 0) And (Ents[J].Name > T.Name) Do
    Begin
      Ents[J + 1] := Ents[J];
      Dec(J);
    End;
    Ents[J + 1] := T;
  End;
End;

Procedure RaLog(Const Paths : TStrArr; StartRev, EndRev, Limit : LongInt; Changed, Strict, AllProps : Boolean;
  Const RevProps : TStrArr; Var Ents : TLogEntries);
Begin
  If RaKind = RA_SVN Then RsLog(Paths, StartRev, EndRev, Limit, Changed, Strict, AllProps, RevProps, Ents)
  Else DavLog(Paths, StartRev, EndRev, Limit, Changed, Strict, AllProps, RevProps, Ents);
End;

Procedure RaUpdate(Const Mode, AnchorUrl, Target : AnsiString; Rev, Depth : LongInt;
  Const SwUrl : AnsiString; IgnoreAncestry, TextDeltas : Boolean; Const Reps : TReports);
Begin
  If RaKind = RA_SVN Then RsUpdate(Mode, AnchorUrl, Target, Rev, Depth, SwUrl, IgnoreAncestry, TextDeltas, Reps)
  Else DavUpdate(Mode, AnchorUrl, Target, Rev, Depth, SwUrl, IgnoreAncestry, TextDeltas, Reps);
End;

Procedure RaCommit(Const LogMsg : AnsiString; Const RevProps : TProps; Var Items : TCommitItems;
  Const LockPaths, LockToks : TStrArr; KeepLocks : Boolean; Var NewRev : LongInt; Var NDate, NAuthor, PostErr : AnsiString);
Begin
  If RaKind = RA_SVN Then RsCommit(LogMsg, RevProps, Items, LockPaths, LockToks, KeepLocks, NewRev, NDate, NAuthor, PostErr)
  Else DavCommit(LogMsg, RevProps, Items, LockPaths, LockToks, KeepLocks, NewRev, NDate, NAuthor, PostErr);
End;

Function RaLock(Const Rel, Comment : AnsiString; Steal : Boolean; CurRev : LongInt; Var Lk : TLock) : Boolean;
Begin
  If RaKind = RA_SVN Then Result := RsLock(Rel, Comment, Steal, CurRev, Lk)
  Else Result := DavLock(Rel, Comment, Steal, CurRev, Lk);
End;

Function RaUnlock(Const Rel, Token : AnsiString; Force : Boolean) : Boolean;
Begin
  If RaKind = RA_SVN Then Result := RsUnlock(Rel, Token, Force)
  Else Result := DavUnlock(Rel, Token, Force);
End;

Procedure RaGetLocks(Const Rel : AnsiString; Depth : LongInt; Var Lks : TLocks);
Begin
  If RaKind = RA_SVN Then RsGetLocks(Rel, Depth, Lks) Else DavGetLocks(Rel, Depth, Lks);
End;

Procedure RaRevPropList(Rev : LongInt; Var Pr : TProps);
Begin
  If RaKind = RA_SVN Then RsRevPropList(Rev, Pr) Else DavRevPropList(Rev, Pr);
End;

Procedure RaRevPropSet(Rev : LongInt; Const Name, Value : AnsiString; Del : Boolean);
Begin
  If RaKind = RA_SVN Then RsRevPropSet(Rev, Name, Value, Del) Else DavRevPropSet(Rev, Name, Value, Del);
End;

{ chemin de Rel@Peg a la revision Rev (suivi des copies) ; '' si absent }
Function RaLocation(Const Rel : AnsiString; Peg, Rev : LongInt) : AnsiString;
Begin
  If (Peg = Rev) Or (RaKind <> RA_SVN) Then Result := Rel
  Else Result := RsLocation(Rel, Peg, Rev);
End;

{ ==================================================================== }
{ Partie 10 - Copie de travail : .svn/entries, textes de base            }
{ ==================================================================== }

Const
  WC_FORMAT = 'SVNZERO 1';
  WCDIR = '.svn';

  PR_NORMAL = 0;
  PR_NOTPRESENT = 1;
  PR_EXCLUDED = 2;
  PR_ABSENT = 3;

  OP_NONE = 0;
  OP_ADD = 1;
  OP_DELETE = 2;
  OP_REPLACE = 3;

Type
  TNode = Record
    Path : AnsiString;         { relatif a la racine de la copie, UTF-8 }
    HasBase : Boolean;
    BKind, BRev : LongInt;
    BPath : AnsiString;        { chemin dans le depot }
    BCRev : LongInt;
    BCDate, BCAuthor : AnsiString;
    BMd5 : AnsiString;
    BProps : TProps;
    BPresence : LongInt;
    Depth : LongInt;
    WOp : LongInt;
    WKind : LongInt;
    CopyPath : AnsiString;
    CopyRev : LongInt;
    WCopied, WOpRoot : Boolean;
    WMd5 : AnsiString;
    WProps : TProps;
    HasAProps : Boolean;
    AProps : TProps;
    CfOld, CfNew, CfWrk, PropRej, TreeCf : AnsiString;
    Changelist : AnsiString;
    LockToken, LockOwner, LockComment, LockDate : AnsiString;
    TSize, TMTime : Int64;
    MovedFrom, MovedTo : AnsiString;   { deplacement (racines seulement) }
  End;
  TNodes = Array Of TNode;

Var
  WcRoot : AnsiString;          { chemin local absolu de la racine }
  WcRepos : AnsiString;         { URL de la racine du depot }
  WcUuid : AnsiString;
  WcNodes : TNodes;
  WcCount : LongInt;
  WcLoaded, WcDirty : Boolean;

Procedure NodeInit(Var N : TNode);
Begin
  N.Path := ''; N.HasBase := False; N.BKind := NK_NONE; N.BRev := -1; N.BPath := '';
  N.BCRev := -1; N.BCDate := ''; N.BCAuthor := ''; N.BMd5 := ''; SetLength(N.BProps, 0);
  N.BPresence := PR_NORMAL; N.Depth := DP_INFINITY; N.WOp := OP_NONE; N.WKind := NK_NONE;
  N.CopyPath := ''; N.CopyRev := -1; N.WCopied := False; N.WOpRoot := False; N.WMd5 := '';
  SetLength(N.WProps, 0); N.HasAProps := False; SetLength(N.AProps, 0);
  N.CfOld := ''; N.CfNew := ''; N.CfWrk := ''; N.PropRej := ''; N.TreeCf := '';
  N.Changelist := ''; N.LockToken := ''; N.LockOwner := ''; N.LockComment := ''; N.LockDate := '';
  N.TSize := -1; N.TMTime := 0; N.MovedFrom := ''; N.MovedTo := '';
End;

{ ---- echappement des champs ---- }

Function FEsc(Const S : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := 1 To Length(S) Do
    If (Ord(S[K]) < 32) Or (S[K] = '%') Then SBAdd(B, '%' + UpperS(HexStr(ChrS(Ord(S[K])))))
    Else SBAddC(B, S[K]);
  Result := SBText(B);
End;

Function FUnesc(Const S : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  If Pos('%', S) = 0 Then
  Begin
    Result := S;
    Exit;
  End;
  SBInit(B);
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) Then
    Begin
      SBAddC(B, Chr(HexVal(S[K + 1]) * 16 + HexVal(S[K + 2])));
      K := K + 3;
    End
    Else
    Begin
      SBAddC(B, S[K]);
      Inc(K);
    End;
  End;
  Result := SBText(B);
End;

Function BoolS(B : Boolean) : AnsiString;
Begin
  If B Then Result := '1' Else Result := '0';
End;

Function PropsField(Const P : TProps) : AnsiString;
Begin
  If Length(P) = 0 Then Result := '' Else Result := FEsc(HashDump(P));
End;

Procedure ParsePropsField(Const S : AnsiString; Var P : TProps);
Begin
  SetLength(P, 0);
  If S <> '' Then HashParse(FUnesc(S), P);
End;

Function NodeLine(Const N : TNode) : AnsiString;
Var T : AnsiString;
Begin
  T := #9;
  Result := FEsc(N.Path) + T + BoolS(N.HasBase) + T + IStr(N.BKind) + T + IStr(N.BRev) + T + FEsc(N.BPath) + T +
    IStr(N.BCRev) + T + FEsc(N.BCDate) + T + FEsc(N.BCAuthor) + T + N.BMd5 + T + PropsField(N.BProps) + T +
    IStr(N.BPresence) + T + IStr(N.Depth) + T + IStr(N.WOp) + T + IStr(N.WKind) + T + FEsc(N.CopyPath) + T +
    IStr(N.CopyRev) + T + BoolS(N.WCopied) + T + BoolS(N.WOpRoot) + T + N.WMd5 + T + PropsField(N.WProps) + T +
    BoolS(N.HasAProps) + T + PropsField(N.AProps) + T + FEsc(N.CfOld) + T + FEsc(N.CfNew) + T + FEsc(N.CfWrk) + T +
    FEsc(N.PropRej) + T + FEsc(N.TreeCf) + T + FEsc(N.Changelist) + T + FEsc(N.LockToken) + T +
    FEsc(N.LockOwner) + T + FEsc(N.LockComment) + T + FEsc(N.LockDate) + T + IStr(N.TSize) + T + IStr(N.TMTime) +
    T + FEsc(N.MovedFrom) + T + FEsc(N.MovedTo);
End;

Function ParseNodeLine(Const L : AnsiString; Var N : TNode) : Boolean;
Var F : TStrArr;
Begin
  F := SplitStr(L, #9);
  Result := Length(F) >= 34;
  If Not Result Then Exit;
  NodeInit(N);
  N.Path := FUnesc(F[0]); N.HasBase := F[1] = '1'; N.BKind := StrToIntDef(F[2], 0);
  N.BRev := StrToIntDef(F[3], -1); N.BPath := FUnesc(F[4]); N.BCRev := StrToIntDef(F[5], -1);
  N.BCDate := FUnesc(F[6]); N.BCAuthor := FUnesc(F[7]); N.BMd5 := F[8]; ParsePropsField(F[9], N.BProps);
  N.BPresence := StrToIntDef(F[10], 0); N.Depth := StrToIntDef(F[11], DP_INFINITY); N.WOp := StrToIntDef(F[12], 0);
  N.WKind := StrToIntDef(F[13], 0); N.CopyPath := FUnesc(F[14]); N.CopyRev := StrToIntDef(F[15], -1);
  N.WCopied := F[16] = '1'; N.WOpRoot := F[17] = '1'; N.WMd5 := F[18]; ParsePropsField(F[19], N.WProps);
  N.HasAProps := F[20] = '1'; ParsePropsField(F[21], N.AProps); N.CfOld := FUnesc(F[22]);
  N.CfNew := FUnesc(F[23]); N.CfWrk := FUnesc(F[24]); N.PropRej := FUnesc(F[25]); N.TreeCf := FUnesc(F[26]);
  N.Changelist := FUnesc(F[27]); N.LockToken := FUnesc(F[28]); N.LockOwner := FUnesc(F[29]);
  N.LockComment := FUnesc(F[30]); N.LockDate := FUnesc(F[31]); N.TSize := StrToIntDef(F[32], -1);
  N.TMTime := StrToIntDef(F[33], 0);
  If Length(F) >= 36 Then
  Begin
    N.MovedFrom := FUnesc(F[34]);
    N.MovedTo := FUnesc(F[35]);
  End;
End;

{ ---- chemins locaux ---- }

Function WcAdm(Const Sub : AnsiString) : AnsiString;
Begin
  Result := WcRoot + DIRSEP + WCDIR;
  If Sub <> '' Then Result := Result + DIRSEP + Sub;
End;

{ chemin local d'un noeud }
Function WcLocal(Const Rel : AnsiString) : AnsiString;
Begin
  If Rel = '' Then Result := WcRoot
  Else Result := WcRoot + DIRSEP + U2N(ReplaceChar(Rel, '/', DIRSEP));
End;

Function PristinePath(Const Md5 : AnsiString) : AnsiString;
Begin
  Result := WcAdm('pristine') + DIRSEP + Copy(Md5, 1, 2) + DIRSEP + Md5 + '.svn-base';
End;

Function PristineRead(Const Md5 : AnsiString) : AnsiString;
Begin
  Result := '';
  If Md5 = '' Then Exit;
  If Not FileRead(PristinePath(Md5), Result) Then
    Fatal(155010, Fmt1(Tr('Pristine text with checksum ''%s'' was not found'), Md5));
End;

{ enregistre un texte de base ; rend son MD5 }
Function PristineStore(Const Text : AnsiString) : AnsiString;
Var P : AnsiString;
Begin
  Result := Md5Hex(Text);
  P := PristinePath(Result);
  If FileExists(P) Then Exit;
  MakeDirs(DirName(P));
  If Not FileWrite(P, Text) Then
    Fatal(155010, Fmt1(Tr('Can''t write pristine text ''%s'''), P));
End;

{ ---- table des noeuds (triee par PathCmp) ---- }

Function WcFind(Const Path : AnsiString) : LongInt;
Var Lo, Hi, Mid, C : LongInt;
Begin
  Lo := 0;
  Hi := WcCount - 1;
  While Lo <= Hi Do
  Begin
    Mid := (Lo + Hi) Div 2;
    C := PathCmp(WcNodes[Mid].Path, Path);
    If C = 0 Then
    Begin
      Result := Mid;
      Exit;
    End;
    If C < 0 Then Lo := Mid + 1 Else Hi := Mid - 1;
  End;
  Result := -(Lo + 1);
End;

Function WcHas(Const Path : AnsiString) : Boolean;
Begin
  Result := WcFind(Path) >= 0;
End;

{ ajoute (ou remplace) un noeud ; rend son indice }
Function WcPut(Const N : TNode) : LongInt;
Var K, J : LongInt;
Begin
  K := WcFind(N.Path);
  WcDirty := True;
  If K >= 0 Then
  Begin
    WcNodes[K] := N;
    Result := K;
    Exit;
  End;
  K := -K - 1;
  If WcCount >= Length(WcNodes) Then SetLength(WcNodes, WcCount * 2 + 16);
  For J := WcCount DownTo K + 1 Do WcNodes[J] := WcNodes[J - 1];
  WcNodes[K] := N;
  Inc(WcCount);
  Result := K;
End;

Procedure WcDel(Const Path : AnsiString);
Var K, J : LongInt;
Begin
  K := WcFind(Path);
  If K < 0 Then Exit;
  For J := K To WcCount - 2 Do WcNodes[J] := WcNodes[J + 1];
  Dec(WcCount);
  NodeInit(WcNodes[WcCount]);
  WcDirty := True;
End;

{ supprime le noeud et tout ce qu'il contient }
Procedure WcDelTree(Const Path : AnsiString);
Var K, Cnt, J : LongInt;
Begin
  K := WcFind(Path);
  If K < 0 Then K := -K - 1;
  Cnt := 0;
  While (K + Cnt < WcCount) And RIsAncestor(Path, WcNodes[K + Cnt].Path) Do Inc(Cnt);
  If Cnt = 0 Then Exit;
  For J := K To WcCount - Cnt - 1 Do WcNodes[J] := WcNodes[J + Cnt];
  For J := WcCount - Cnt To WcCount - 1 Do NodeInit(WcNodes[J]);
  WcCount := WcCount - Cnt;
  WcDirty := True;
End;

{ indices [K..Fin[ des noeuds sous Path (Path compris) }
Procedure WcRange(Const Path : AnsiString; Var First, Last : LongInt);
Begin
  First := WcFind(Path);
  If First < 0 Then First := -First - 1;
  Last := First;
  While (Last < WcCount) And RIsAncestor(Path, WcNodes[Last].Path) Do Inc(Last);
End;

{ ---- etat derive d'un noeud ---- }

{ le noeud existe-t-il dans la copie de travail (ni supprime ni absent) ? }
Function NExists(Const N : TNode) : Boolean;
Begin
  If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then Result := True
  Else If N.WOp = OP_DELETE Then Result := False
  Else Result := N.HasBase And (N.BPresence = PR_NORMAL);
End;

Function NKind(Const N : TNode) : LongInt;
Begin
  If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then Result := N.WKind Else Result := N.BKind;
End;

{ texte de base sur lequel repose le fichier de travail }
Function NPristineMd5(Const N : TNode) : AnsiString;
Begin
  If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then
  Begin
    If N.WCopied Then Result := N.WMd5 Else Result := '';
  End
  Else Result := N.BMd5;
End;

Function NPristineProps(Const N : TNode) : TProps;
Begin
  If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then
  Begin
    If N.WCopied Then Result := PropsCopy(N.WProps) Else SetLength(Result, 0);
  End
  Else Result := PropsCopy(N.BProps);
End;

Function NActualProps(Const N : TNode) : TProps;
Begin
  If N.HasAProps Then Result := PropsCopy(N.AProps) Else Result := NPristineProps(N);
End;

Function NPropsModified(Const N : TNode) : Boolean;
Begin
  Result := N.HasAProps And Not PropsEqual(N.AProps, NPristineProps(N));
End;

Procedure NSetActualProps(Var N : TNode; Const P : TProps);
Begin
  If PropsEqual(P, NPristineProps(N)) Then
  Begin
    N.HasAProps := False;
    SetLength(N.AProps, 0);
  End
  Else
  Begin
    N.HasAProps := True;
    N.AProps := PropsCopy(P);
  End;
  WcDirty := True;
End;

Function NHasConflict(Const N : TNode) : Boolean;
Begin
  Result := (N.CfWrk <> '') Or (N.CfOld <> '') Or (N.CfNew <> '') Or (N.PropRej <> '') Or (N.TreeCf <> '');
End;

{ revision de travail affichee }
Function NRev(Const N : TNode) : LongInt;
Begin
  If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then Result := -1 Else Result := N.BRev;
End;

{ chemin dans le depot (calcule depuis le parent pour les ajouts) }
Function NReposPath(Const Path : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  K := WcFind(Path);
  If (K >= 0) And WcNodes[K].HasBase And (WcNodes[K].WOp <> OP_ADD) Then
  Begin
    Result := WcNodes[K].BPath;
    Exit;
  End;
  If Path = '' Then
  Begin
    If K >= 0 Then Result := WcNodes[K].BPath Else Result := '';
    Exit;
  End;
  Result := RJoin(NReposPath(RDir(Path)), RBase(Path));
End;

Function NUrl(Const Path : AnsiString) : AnsiString;
Begin
  Result := UrlJoin(WcRepos, NReposPath(Path));
End;

{ noeud commute (switch) : son chemin n'est pas celui du parent + nom }
Function NSwitched(Const N : TNode) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  If (N.Path = '') Or Not N.HasBase Then Exit;
  K := WcFind(RDir(N.Path));
  If (K < 0) Or Not WcNodes[K].HasBase Then Exit;
  Result := N.BPath <> RJoin(WcNodes[K].BPath, RBase(N.Path));
End;

{ ---- lecture et ecriture ---- }

Procedure WcSave;
Var B : TSBuf; K : LongInt;
Begin
  If Not WcLoaded Then Exit;
  SBInit(B);
  SBAdd(B, WC_FORMAT + #10);
  SBAdd(B, FEsc(WcRepos) + #9 + FEsc(WcUuid) + #10);
  For K := 0 To WcCount - 1 Do SBAdd(B, NodeLine(WcNodes[K]) + #10);
  If Not FileWrite(WcAdm('entries.tmp'), SBText(B)) Then
    Fatal(155004, Fmt1(Tr('Can''t write ''%s'''), WcAdm('entries')));
  RemoveFile(WcAdm('entries'));
  RenamePath(WcAdm('entries.tmp'), WcAdm('entries'));
  WcDirty := False;
End;

Procedure SaveWcOnFatal;
Begin
  If WcLoaded And WcDirty Then WcSave;
End;

{ chemin absolu (local) }
Function AbsPath(Const P : AnsiString) : AnsiString;
Var C : AnsiString;
Begin
  C := GetCwd;
  If P = '' Then Result := C
  Else If IsAbsPath(P) Then Result := NormPath(P)
  Else Result := NormPath(PathJoin(C, P));
  If IS_OS2 And (Length(Result) = 2) And (Result[2] = ':') Then Result := Result + '\';
  Result := TrueName(Result);
End;

{ racine de la copie de travail qui contient P ('' si aucune) }
Function FindWcRoot(Const P : AnsiString) : AnsiString;
Var D, Par : AnsiString;
Begin
  Result := '';
  D := AbsPath(P);
  If Not DirExists(D) Then D := DirName(D);
  Repeat
    If FileExists(PathJoin(PathJoin(D, WCDIR), 'entries')) Then
    Begin
      Result := D;
      Exit;
    End;
    Par := DirName(D);
    If (Par = D) Or (Par = '') Then Exit;
    D := Par;
  Until False;
End;

Function WcLoadRoot(Const Root : AnsiString) : Boolean;
Var T : AnsiString; Lines, F : TStrArr; K : LongInt; N : TNode;
Begin
  Result := False;
  If WcLoaded And (WcRoot = Root) Then
  Begin
    Result := True;
    Exit;
  End;
  If WcLoaded And WcDirty Then WcSave;
  WcLoaded := False;
  If Not FileRead(PathJoin(PathJoin(Root, WCDIR), 'entries'), T) Then Exit;
  Lines := SplitStr(T, #10);
  If (Length(Lines) < 2) Or (Lines[0] <> WC_FORMAT) Then
    Fatal(155021, Fmt1(Tr('The working copy at ''%s'' is not a Zero SVN working copy'), Root));
  F := SplitStr(Lines[1], #9);
  WcRoot := Root;
  WcRepos := FUnesc(F[0]);
  If Length(F) > 1 Then WcUuid := FUnesc(F[1]) Else WcUuid := '';
  WcCount := 0;
  SetLength(WcNodes, Length(Lines));
  For K := 2 To High(Lines) Do
    If Lines[K] <> '' Then
      If ParseNodeLine(Lines[K], N) Then
      Begin
        WcNodes[WcCount] := N;
        Inc(WcCount);
      End;
  WcLoaded := True;
  WcDirty := False;
  FatalHook := True;
  Result := True;
End;

{ nouvelle copie de travail vide }
Procedure WcCreate(Const Root, Repos, Uuid : AnsiString);
Begin
  If WcLoaded And WcDirty Then WcSave;
  MakeDirs(Root);
  MakeDirs(PathJoin(Root, WCDIR));
  MakeDir(PathJoin(PathJoin(Root, WCDIR), 'pristine'));
  MakeDir(PathJoin(PathJoin(Root, WCDIR), 'tmp'));
  FileWrite(PathJoin(PathJoin(Root, WCDIR), 'format'), 'Zero SVN 1 (OS2-Zero)'#10);
  WcRoot := Root;
  WcRepos := Repos;
  WcUuid := Uuid;
  WcCount := 0;
  SetLength(WcNodes, 16);
  WcLoaded := True;
  WcDirty := True;
  FatalHook := True;
End;

{ ---- cibles des commandes ---- }

Type
  TTarget = Record
    Arg : AnsiString;          { tel que donne (local) }
    Disp : AnsiString;         { forme affichee }
    AbsP : AnsiString;         { chemin local absolu }
    Rel : AnsiString;          { chemin dans la copie (UTF-8) }
    IsUrl : Boolean;
    Url : AnsiString;
    Peg : AnsiString;          { revision d'ancrage "@REV" ('' : aucune) }
  End;

{ forme affichee d'un chemin local (separateurs natifs, sans ./) }
Function DispPath(Const P : AnsiString) : AnsiString;
Var S : AnsiString;
Begin
  S := ReplaceChar(P, '/', DIRSEP);
  If IS_OS2 Then S := ReplaceChar(S, '/', '\');
  While (Length(S) > 1) And (S[Length(S)] = DIRSEP) And Not (IS_OS2 And (Length(S) = 3) And (S[2] = ':')) Do
    SetLength(S, Length(S) - 1);
  While StartsWith(S, '.' + DIRSEP) And (Length(S) > 2) Do S := Copy(S, 3, Length(S));
  If S = '' Then S := '.';
  Result := S;
End;

{ affichage d'un noeud Rel relatif a une cible }
Function DispOf(Const T : TTarget; Const Rel : AnsiString) : AnsiString;
Var Sub : AnsiString;
Begin
  Sub := RSkip(T.Rel, Rel);
  If Sub = '' Then Result := T.Disp
  Else If T.Disp = '.' Then Result := U2N(ReplaceChar(Sub, '/', DIRSEP))
  Else If (T.Disp <> '') And (T.Disp[Length(T.Disp)] = DIRSEP) Then Result := T.Disp + U2N(ReplaceChar(Sub, '/', DIRSEP))
  Else Result := T.Disp + DIRSEP + U2N(ReplaceChar(Sub, '/', DIRSEP));
End;

{ separe "chemin@REV" }
Procedure SplitPeg(Const A : AnsiString; Var P, Peg : AnsiString);
Var K : LongInt;
Begin
  P := A;
  Peg := '';
  K := Length(A);
  While (K > 0) And (A[K] <> '@') Do Dec(K);
  If K = 0 Then Exit;
  If IsUrl(A) And (K < Pos('://', A)) Then Exit;
  If Not IsUrl(A) And (Pos('/', Copy(A, K, Length(A))) > 0) Then Exit;
  P := Copy(A, 1, K - 1);
  Peg := Copy(A, K + 1, Length(A));
End;

{ prepare une cible ; charge la copie de travail pour un chemin local }
Function MakeTarget(Const A : AnsiString; NeedWc : Boolean; Var T : TTarget) : Boolean;
Var P, Peg, Root : AnsiString;
Begin
  Result := False;
  SplitPeg(A, P, Peg);
  T.Arg := P;
  T.Peg := Peg;
  T.IsUrl := IsUrl(P);
  T.Rel := '';
  T.Url := '';
  T.AbsP := '';
  If T.IsUrl Then
  Begin
    T.Url := CanonUrl(P);
    T.Disp := T.Url;
    Result := True;
    Exit;
  End;
  T.Disp := DispPath(P);
  T.AbsP := AbsPath(P);
  Root := FindWcRoot(T.AbsP);
  If Root = '' Then
  Begin
    If NeedWc Then
    Begin
      If PathExists(T.AbsP) Then
        Fatal(155007, Fmt1(Tr('''%s'' is not a working copy'), T.AbsP))
      Else
        Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    End;
    Exit;
  End;
  WcLoadRoot(Root);
  If Length(T.AbsP) > Length(Root) Then
    T.Rel := N2U(ReplaceChar(Copy(T.AbsP, Length(Root) + 2, Length(T.AbsP)), DIRSEP, '/'))
  Else T.Rel := '';
  T.Url := NUrl(T.Rel);
  Result := True;
End;

{ ==================================================================== }
{ Partie 11 - Fins de ligne (svn:eol-style), mots-cles (svn:keywords),   }
{             fichiers binaires, dates                                  }
{ ==================================================================== }

Const
{$IFDEF OS2PC}
  NATIVE_EOL = #13#10;
{$ELSE}
  NATIVE_EOL = #10;
{$ENDIF}

Var
  OptNativeEol : AnsiString;    { --native-eol }

{ fin de ligne voulue par svn:eol-style dans la copie de travail ('' :
  aucune conversion) ; Repo : forme du depot }
Procedure EolStyle(Const Props : TProps; Var Work, Repo : AnsiString);
Var V : AnsiString;
Begin
  Work := '';
  Repo := '';
  If Not PropHas(Props, 'svn:eol-style') Then Exit;
  V := LowerS(TrimS(PropVal(Props, 'svn:eol-style')));
  If V = 'native' Then
  Begin
    If OptNativeEol <> '' Then Work := OptNativeEol Else Work := NATIVE_EOL;
    Repo := #10;
  End
  Else If V = 'crlf' Then
  Begin
    Work := #13#10; Repo := #13#10;
  End
  Else If V = 'lf' Then
  Begin
    Work := #10; Repo := #10;
  End
  Else If V = 'cr' Then
  Begin
    Work := #13; Repo := #13;
  End;
End;

{ remplace toutes les fins de ligne (CRLF, LF, CR) par Eol }
Function ConvertEol(Const S, Eol : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  If Eol = '' Then
  Begin
    Result := S;
    Exit;
  End;
  SBInit(B);
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = #13 Then
    Begin
      SBAdd(B, Eol);
      If (K < Length(S)) And (S[K + 1] = #10) Then Inc(K);
    End
    Else If S[K] = #10 Then SBAdd(B, Eol)
    Else SBAddC(B, S[K]);
    Inc(K);
  End;
  Result := SBText(B);
End;

{ ---- dates ---- }

Var
  TzOffsetMin : LongInt;        { decalage horaire local (minutes) }

Function Two(V : LongInt) : AnsiString;
Begin
  Result := IStr(V);
  If Length(Result) < 2 Then Result := '0' + Result;
End;

{ jour de la semaine (0 = dimanche) }
Function WeekDay(Days : Int64) : LongInt;
Begin
  Result := (Days + 4) Mod 7;
  If Result < 0 Then Result := Result + 7;
End;

Procedure CivilFromDays(Days : Int64; Var Y, M, D : LongInt);
Var Z, Era, Doe, Yoe, Doy, Mp : Int64;
Begin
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
End;

Function DayName(W : LongInt; Fr : Boolean) : AnsiString;
Begin
  If Fr Then
    Case W Of
      0 : Result := 'dim.'; 1 : Result := 'lun.'; 2 : Result := 'mar.'; 3 : Result := 'mer.';
      4 : Result := 'jeu.'; 5 : Result := 'ven.';
    Else Result := 'sam.';
    End
  Else
    Case W Of
      0 : Result := 'Sun'; 1 : Result := 'Mon'; 2 : Result := 'Tue'; 3 : Result := 'Wed';
      4 : Result := 'Thu'; 5 : Result := 'Fri';
    Else Result := 'Sat';
    End;
End;

Function MonthName(M : LongInt; Fr : Boolean) : AnsiString;
Begin
  If Fr Then
  Begin
    Case M Of
      1 : Result := 'janv.'; 2 : Result := 'f'#130'vr.'; 3 : Result := 'mars'; 4 : Result := 'avr.';
      5 : Result := 'mai'; 6 : Result := 'juin'; 7 : Result := 'juil.'; 8 : Result := 'ao'#150't';
      9 : Result := 'sept.'; 10 : Result := 'oct.'; 11 : Result := 'nov.';
    Else Result := 'd'#130'c.';
    End;
{$IFNDEF OS2PC}
    Result := Cp850ToUtf8(Result);
{$ENDIF}
  End
  Else
    Case M Of
      1 : Result := 'Jan'; 2 : Result := 'Feb'; 3 : Result := 'Mar'; 4 : Result := 'Apr';
      5 : Result := 'May'; 6 : Result := 'Jun'; 7 : Result := 'Jul'; 8 : Result := 'Aug';
      9 : Result := 'Sep'; 10 : Result := 'Oct'; 11 : Result := 'Nov';
    Else Result := 'Dec';
    End;
End;

{ secondes Unix d'une date de svn (2026-12-20T19:42:31.246725Z) }
Function SvnDateSecs(Const S : AnsiString; Var Secs : Int64) : Boolean;
Var Ms : Int64;
Begin
  Ms := ParseIsoDate(S);
  Result := Ms >= 0;
  Secs := Ms Div 1000;
End;

Function TzString : AnsiString;
Var A : LongInt;
Begin
  If TzOffsetMin < 0 Then Result := '-' Else Result := '+';
  A := Abs(TzOffsetMin);
  Result := Result + Two(A Div 60) + Two(A Mod 60);
End;

{ "2026-12-20 19:42:31 +0000 (Sun, 20 Dec 2026)" ; Fr : noms francais }
Function HumanDateL(Const S : AnsiString; Fr : Boolean) : AnsiString;
Var Secs, Days, R : Int64; Y, M, D : LongInt;
Begin
  If Not SvnDateSecs(S, Secs) Then
  Begin
    Result := S;
    Exit;
  End;
  Secs := Secs + TzOffsetMin * 60;
  Days := Secs Div 86400;
  R := Secs Mod 86400;
  If R < 0 Then
  Begin
    R := R + 86400;
    Dec(Days);
  End;
  CivilFromDays(Days, Y, M, D);
  Result := IStr(Y) + '-' + Two(M) + '-' + Two(D) + ' ' + Two(R Div 3600) + ':' + Two((R Div 60) Mod 60) + ':' +
    Two(R Mod 60) + ' ' + TzString + ' (';
  If Fr Then Result := Result + DayName(WeekDay(Days), True) + ' ' + Two(D) + ' ' + MonthName(M, True) + ' ' + IStr(Y) + ')'
  Else Result := Result + DayName(WeekDay(Days), False) + ', ' + Two(D) + ' ' + MonthName(M, False) + ' ' + IStr(Y) + ')';
End;

Function HumanDate(Const S : AnsiString) : AnsiString;
Begin
  Result := HumanDateL(S, LangFr);
End;

{ "2026-12-20 19:42:31Z" (mot-cle $Id$) }
Function ShortUtcDate(Const S : AnsiString) : AnsiString;
Begin
  Result := Copy(S, 1, 10) + ' ' + Copy(S, 12, 8) + 'Z';
End;

{ date de svn ls -v : "Dec 20 19:45" ou "Dec 20  2024" }
Function LsDate(Const S : AnsiString) : AnsiString;
Var Secs, Now_, Days : Int64; Y, M, D : LongInt; R : Int64;
Begin
  Result := '';
  If Not SvnDateSecs(S, Secs) Then Exit;
  Now_ := UnixMs Div 1000;
  Secs := Secs + TzOffsetMin * 60;
  Days := Secs Div 86400;
  R := Secs Mod 86400;
  CivilFromDays(Days, Y, M, D);
  If (Secs - TzOffsetMin * 60 > Now_ - 365 * 86400 Div 2) And (Secs - TzOffsetMin * 60 <= Now_ + 86400) Then
  Begin
    { "%b %d %H:%M" (en francais "%d %b, %H:%M") }
    If LangFr Then Result := Two(D) + ' ' + MonthName(M, True) + ', ' + Two(R Div 3600) + ':' + Two((R Div 60) Mod 60)
    Else Result := MonthName(M, False) + ' ' + Two(D) + ' ' + Two(R Div 3600) + ':' + Two((R Div 60) Mod 60);
  End
  Else
  Begin
    { "%b %d  %Y" (en francais "%d %b %Y") }
    If LangFr Then Result := Two(D) + ' ' + MonthName(M, True) + ' ' + IStr(Y)
    Else Result := MonthName(M, False) + ' ' + Two(D) + '  ' + IStr(Y);
  End;
End;

{ date de maintenant au format de svn }
Function NowSvnDate : AnsiString;
Begin
  Result := IsoDate(UnixMs);
  Result := Copy(Result, 1, Length(Result) - 1) + '000Z';
End;

Procedure InitTz;
Var T : AnsiString; K, Sign, H : LongInt;
Begin
  TzOffsetMin := 0;
{$IFDEF OS2PC}
  { TZ d'OS/2 : "EST5EDT" (heures a l'ouest de Greenwich) }
  T := GetEnvVar('TZ');
  K := 1;
  While (K <= Length(T)) And (UpCase(T[K]) In ['A'..'Z']) Do Inc(K);
  Sign := 1;
  If (K <= Length(T)) And (T[K] = '-') Then
  Begin
    Sign := -1;
    Inc(K);
  End
  Else If (K <= Length(T)) And (T[K] = '+') Then Inc(K);
  H := 0;
  While (K <= Length(T)) And (T[K] In ['0'..'9']) Do
  Begin
    H := H * 10 + Ord(T[K]) - 48;
    Inc(K);
  End;
  TzOffsetMin := -Sign * H * 60;
{$ELSE}
  TzOffsetMin := TZSeconds Div 60;
  T := ''; K := 0; Sign := 0; H := 0;
{$ENDIF}
End;

{ ---- mots-cles ---- }

{ valeur d'un mot-cle ('' : inconnu) }
Function KwValue(Const Kw : AnsiString; Const Url : AnsiString; Rev : LongInt; Const Date, Author : AnsiString; Const Kws : AnsiString) : AnsiString;
Var L : AnsiString;
Begin
  Result := #1;
  L := LowerS(Kw);
  If (L = 'rev') Or (L = 'revision') Or (L = 'lastchangedrevision') Then
  Begin
    If Rev >= 0 Then Result := IStr(Rev) Else Result := '';
  End
  Else If (L = 'author') Or (L = 'lastchangedby') Then Result := Author
  Else If (L = 'date') Or (L = 'lastchangeddate') Then
  Begin
    If Date <> '' Then Result := HumanDateL(Date, False) Else Result := '';
  End
  Else If (L = 'headurl') Or (L = 'url') Then Result := Url
  Else If L = 'id' Then
  Begin
    If Rev >= 0 Then Result := UrlBaseName(Url) + ' ' + IStr(Rev) + ' ' + ShortUtcDate(Date) + ' ' + Author
    Else Result := '';
  End
  Else If L = 'header' Then
  Begin
    If Rev >= 0 Then Result := Url + ' ' + IStr(Rev) + ' ' + ShortUtcDate(Date) + ' ' + Author
    Else Result := '';
  End;
End;

{ le mot-cle Kw est-il demande par svn:keywords ? }
Function KwWanted(Const Kws, Kw : AnsiString) : Boolean;
Var L : TStrArr; K : LongInt; A, B : AnsiString;
Begin
  Result := False;
  L := SplitWords(ReplaceChar(ReplaceChar(Kws, ',', ' '), ';', ' '));
  B := LowerS(Kw);
  For K := 0 To High(L) Do
  Begin
    A := LowerS(L[K]);
    If A = B Then Result := True
    Else If ((A = 'rev') Or (A = 'revision') Or (A = 'lastchangedrevision')) And
            ((B = 'rev') Or (B = 'revision') Or (B = 'lastchangedrevision')) Then Result := True
    Else If ((A = 'author') Or (A = 'lastchangedby')) And ((B = 'author') Or (B = 'lastchangedby')) Then Result := True
    Else If ((A = 'date') Or (A = 'lastchangeddate')) And ((B = 'date') Or (B = 'lastchangeddate')) Then Result := True
    Else If ((A = 'headurl') Or (A = 'url')) And ((B = 'headurl') Or (B = 'url')) Then Result := True;
  End;
End;

{ developpe (Expand) ou contracte les mots-cles $Nom$ / $Nom: valeur $ }
Function SubstKeywords(Const S, Kws : AnsiString; Expand : Boolean; Const Url : AnsiString; Rev : LongInt;
  Const Date, Author : AnsiString) : AnsiString;
Var B : TSBuf; K, E, C : LongInt; Inner, Nm, V : AnsiString;
Begin
  If (Kws = '') Or (Pos('$', S) = 0) Then
  Begin
    Result := S;
    Exit;
  End;
  SBInit(B);
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '$' Then
    Begin
      E := K + 1;
      While (E <= Length(S)) And (E - K < 255) And (S[E] <> '$') And (S[E] <> #10) And (S[E] <> #13) Do Inc(E);
      If (E <= Length(S)) And (S[E] = '$') Then
      Begin
        Inner := Copy(S, K + 1, E - K - 1);
        C := Pos(':', Inner);
        If C > 0 Then Nm := Copy(Inner, 1, C - 1) Else Nm := Inner;
        If (Nm <> '') And (Pos(' ', Nm) = 0) And KwWanted(Kws, Nm) And
           ((C = 0) Or ((C = Length(Inner)) Or (Copy(Inner, C, 2) = ': '))) Then
        Begin
          If Expand Then
          Begin
            V := KwValue(Nm, Url, Rev, Date, Author, Kws);
            If V = #1 Then V := '';
            If V = '' Then SBAdd(B, '$' + Nm + '$')
            Else SBAdd(B, '$' + Nm + ': ' + V + ' $');
          End
          Else SBAdd(B, '$' + Nm + '$');
          K := E + 1;
          Continue;
        End;
      End;
    End;
    SBAddC(B, S[K]);
    Inc(K);
  End;
  Result := SBText(B);
End;

{ ---- fichiers binaires ---- }

Function MimeIsBinary(Const Props : TProps) : Boolean;
Var M : AnsiString;
Begin
  Result := False;
  If Not PropHas(Props, 'svn:mime-type') Then Exit;
  M := LowerS(PropVal(Props, 'svn:mime-type'));
  Result := Not StartsWith(M, 'text/') And (M <> 'image/x-xbitmap') And (M <> 'image/x-xpixmap');
End;

{ comme svn : NUL dans les 1024 premiers octets, ou plus de 15 % de
  caracteres de controle }
Function LooksBinary(Const S : AnsiString) : Boolean;
Var K, N, Bad : LongInt;
Begin
  Result := False;
  N := Length(S);
  If N > 1024 Then N := 1024;
  If N = 0 Then Exit;
  Bad := 0;
  For K := 1 To N Do
  Begin
    If S[K] = #0 Then
    Begin
      Result := True;
      Exit;
    End;
    If (Ord(S[K]) < 32) And Not (S[K] In [#9, #10, #13, #12, #8, #27]) Then Inc(Bad);
  End;
  Result := Bad * 100 > N * 15;
End;

{ ---- traductions entre le depot et la copie de travail ---- }

Var
  TrUrl, TrDate, TrAuthor : AnsiString;   { valeurs des mots-cles du fichier traduit }
  TrRev : LongInt;

{ forme du depot -> forme de travail }
Function ToWorking(Const S : AnsiString; Const Props : TProps) : AnsiString;
Var W, R : AnsiString;
Begin
  Result := S;
  If PropHas(Props, 'svn:special') Then Exit;
  If PropHas(Props, 'svn:keywords') Then
    Result := SubstKeywords(Result, PropVal(Props, 'svn:keywords'), True, TrUrl, TrRev, TrDate, TrAuthor);
  EolStyle(Props, W, R);
  If W <> '' Then Result := ConvertEol(Result, W);
End;

{ forme de travail -> forme du depot }
Function ToRepo(Const S : AnsiString; Const Props : TProps) : AnsiString;
Var W, R : AnsiString;
Begin
  Result := S;
  If PropHas(Props, 'svn:special') Then Exit;
  EolStyle(Props, W, R);
  If R <> '' Then Result := ConvertEol(Result, R);
  If PropHas(Props, 'svn:keywords') Then
    Result := SubstKeywords(Result, PropVal(Props, 'svn:keywords'), False, '', -1, '', '');
End;

{ ==================================================================== }
{ Partie 12 - Differences (Myers), diff unifie, fusion a trois voies     }
{ ==================================================================== }

Type
  TLines = Array Of AnsiString;

{ decoupe en lignes (fins de ligne gardees) }
Function SplitLines(Const S : AnsiString) : TLines;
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
Function LineBody(Const L : AnsiString) : AnsiString;
Var N : LongInt;
Begin
  N := Length(L);
  While (N > 0) And ((L[N] = #10) Or (L[N] = #13)) Do Dec(N);
  Result := Copy(L, 1, N);
End;

Function HasEol(Const L : AnsiString) : Boolean;
Begin
  Result := (L <> '') And ((L[Length(L)] = #10) Or (L[Length(L)] = #13));
End;

Var
  DfIgnoreSpace : LongInt;      { -x -b : 1 ; -x -w : 2 }
  DfIgnoreEol : Boolean;        { -x --ignore-eol-style }

Function LineKey(Const L : AnsiString) : AnsiString;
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
  Function Hs(Const S : AnsiString) : LongInt;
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

Function DiffRange(St, Cnt : LongInt) : AnsiString;
Begin
  If Cnt = 1 Then Result := IStr(St)
  Else If Cnt = 0 Then Result := IStr(St) + ',0'
  Else Result := IStr(St) + ',' + IStr(Cnt);
End;

{ diff unifie ; '' si identiques. Ctx : lignes de contexte }
Function UnifiedDiffBody(Const A, B : TLines; Ctx : LongInt; Const Eol : AnsiString) : AnsiString;
Var MA, MB : TIntArr; Out_ : TSBuf; I, J, N, M, HS, HE, AI, BI, AE, BE, HA0, HB0, CA, CB, K : LongInt;
    Ops : TIntArr; OA, OB : TIntArr; NOps, P, Q, Last : LongInt;
  Procedure EmitLine(Const Pfx : AnsiString; Const L : AnsiString);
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
Function Merge3(Const Base, Mine, Theirs : AnsiString; Const LMine, LBase, LTheirs : AnsiString; ShowBase : Boolean) : AnsiString;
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
{ Partie 13 - Editeur de mise a jour : checkout, update, switch, export, }
{             status -u, diff et merge entre revisions                  }
{ ==================================================================== }

Const
  EM_UPDATE = 1;
  EM_EXPORT = 2;
  EM_STATUS = 3;
  EM_DIFF = 4;

Var
  OptQuiet : Boolean;
  OptAccept : AnsiString;       { --accept }
  OptForce : Boolean;

  EdMode : LongInt;
  EdCheckout : Boolean;
  EdAnchor : AnsiString;        { chemin de l'ancre dans la copie (UTF-8) }
  EdAnchorRepos : AnsiString;   { chemin de l'ancre dans le depot }
  EdExportDir : AnsiString;     { export : dossier local de l'ancre }
  EdDisp : TTarget;             { pour l'affichage des chemins }
  EdTargetRev : LongInt;
  EdChanged : Boolean;
  EdTextConflicts, EdPropConflicts, EdTreeConflicts : LongInt;
  EdSkip : TStrArr;             { sous-arbres ignores (conflits d'arborescence) }
  EdAdded : TStrArr;            { repertoires ajoutes pendant l'edition }
  EdTouched : TStrArr;          { noeuds recus (pour le nettoyage) }
  EdDepth : LongInt;            { profondeur demandee (DP_UNKNOWN : celle de la copie) }
  EdNative : Boolean;           { export --native-eol }
  EdIgnoreKeywords : Boolean;

  { fichier ouvert }
  EfPath : AnsiString;
  EfAdd : Boolean;
  EfBase : AnsiString;          { texte de base (forme du depot) }
  EfText : AnsiString;
  EfHaveText : Boolean;
  EfPN, EfPV : TStrArr;
  EfPD : TBoolArr;
  EfCRev : LongInt;
  EfCDate, EfCAuthor : AnsiString;
  EfLockRemoved : Boolean;
  { repertoires ouverts : proprietes en attente }
  EdDirPath : TStrArr;
  EdDirPN, EdDirPV : Array Of TStrArr;
  EdDirPD : Array Of TBoolArr;

  { status -u et diff : changements collectes }
  DcPath : TStrArr;
  DcKind : TIntArr;
  DcAction : AnsiString;        { A, D, M (un caractere par chemin) }
  DcText, DcProps : TBoolArr;

Function Ed2Wc(Const P : AnsiString) : AnsiString;
Begin
  Result := RJoin(EdAnchor, P);
End;

Function EdIsSkipped(Const WcRel : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To High(EdSkip) Do
    If RIsAncestor(EdSkip[K], WcRel) Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ ---- notifications ---- }

Procedure Notify(Const Code : AnsiString; Const WcRel : AnsiString);
Begin
  EdChanged := True;
  If OptQuiet Then Exit;
  WrLn(Code + ' ' + DispOf(EdDisp, WcRel));
End;

{ comme svn avec http:// (serf), les fichiers sont annonces apres les
  repertoires, a la fin de leur telechargement }
Var
  EdDefer : Boolean;
  EdDeferred : TStrArr;

Procedure NotifyFile(Const Code : AnsiString; Const WcRel : AnsiString);
Begin
  { mise a jour : le contenu d'un repertoire ajoute arrive avec lui }
  If EdDefer And Not EdCheckout And (IndexStr(EdAdded, RDir(WcRel)) >= 0) Then
  Begin
    Notify(Code, WcRel);
    Exit;
  End;
  If Not EdDefer Then
  Begin
    Notify(Code, WcRel);
    Exit;
  End;
  EdChanged := True;
  If OptQuiet Then Exit;
  AddStr(EdDeferred, Code + ' ' + DispOf(EdDisp, WcRel));
End;

Procedure EdFlushDeferred;
Var K : LongInt;
Begin
  For K := 0 To High(EdDeferred) Do WrLn(EdDeferred[K]);
  SetLength(EdDeferred, 0);
End;

{ ---- fichiers de travail ---- }

Procedure SetTrFromNode(Const N : TNode);
Begin
  TrUrl := NUrl(N.Path);
  TrRev := N.BCRev;
  TrDate := N.BCDate;
  TrAuthor := N.BCAuthor;
  If N.WCopied Or (N.WOp = OP_ADD) Then
  Begin
    If Not N.HasBase Then TrRev := -1;
  End;
End;

{ ecrit le fichier de travail d'un noeud depuis un texte du depot }
Procedure WriteWorking(Var N : TNode; Const RepoText : AnsiString; Const Props : TProps);
Var L : AnsiString; Sz, Mt : Int64;
Begin
  SetTrFromNode(N);
  L := WcLocal(N.Path);
  MakeDirs(DirName(L));
  If Not FileWrite(L, ToWorking(RepoText, Props)) Then
    Fatal(155004, Fmt1(Tr('Can''t open file ''%s'''), L));
  If FileStamp(L, Sz, Mt) Then
  Begin
    N.TSize := Sz;
    N.TMTime := Mt;
  End;
  WcDirty := True;
End;

{ texte de travail ramene a la forme du depot }
Function WorkingRepoText(Const N : TNode; Var Ok : Boolean) : AnsiString;
Var T : AnsiString;
Begin
  Ok := FileRead(WcLocal(N.Path), T);
  If Ok Then Result := ToRepo(T, NActualProps(N)) Else Result := '';
End;

{ date de fichier vraisemblable ? (le disque virtuel D: d'OS2-Zero ne
  garde pas les dates : on ne se fie alors pas a la date) }
Function StampPlausible(Mt : Int64) : Boolean;
Var U : Int64;
Begin
{$IFDEF OS2PC}
  U := Mt - 11644473600;
{$ELSE}
  U := Mt;
{$ENDIF}
  Result := (U > 315532800) And (U <= UnixMs Div 1000 + 86400);
End;

{ le fichier de travail differe-t-il de sa base ? }
Function NTextModified(Var N : TNode) : Boolean;
Var Sz, Mt : Int64; T, Pm : AnsiString; Ok : Boolean;
Begin
  Result := False;
  If NKind(N) <> NK_FILE Then Exit;
  If Not FileStamp(WcLocal(N.Path), Sz, Mt) Then Exit;
  Pm := NPristineMd5(N);
  If Pm = '' Then
  Begin
    Result := True;
    Exit;
  End;
  If (N.TSize >= 0) And (N.TSize = Sz) And (N.TMTime = Mt) And StampPlausible(Mt) Then Exit;
  T := WorkingRepoText(N, Ok);
  If Not Ok Then Exit;
  Result := Md5Hex(T) <> Pm;
  If Not Result Then
  Begin
    N.TSize := Sz;
    N.TMTime := Mt;
    WcDirty := True;
  End;
End;

{ le sous-arbre contient-il des modifications locales ? }
Function TreeModified(Const Path : AnsiString) : Boolean;
Var F, L, K : LongInt;
Begin
  Result := False;
  WcRange(Path, F, L);
  For K := F To L - 1 Do
  Begin
    If (WcNodes[K].WOp <> OP_NONE) Or NPropsModified(WcNodes[K]) Then
    Begin
      Result := True;
      Exit;
    End;
    If NTextModified(WcNodes[K]) Then
    Begin
      Result := True;
      Exit;
    End;
  End;
End;

{ ---- proprietes en attente ---- }

Function EdDirIdx(Const P : AnsiString) : LongInt;
Var K : LongInt;
Begin
  For K := High(EdDirPath) DownTo 0 Do
    If EdDirPath[K] = P Then
    Begin
      Result := K;
      Exit;
    End;
  K := Length(EdDirPath);
  SetLength(EdDirPath, K + 1);
  SetLength(EdDirPN, K + 1);
  SetLength(EdDirPV, K + 1);
  SetLength(EdDirPD, K + 1);
  EdDirPath[K] := P;
  SetLength(EdDirPN[K], 0);
  SetLength(EdDirPV[K], 0);
  SetLength(EdDirPD[K], 0);
  Result := K;
End;

Procedure EdDirDrop(Const P : AnsiString);
Var K, J : LongInt;
Begin
  For K := High(EdDirPath) DownTo 0 Do
    If EdDirPath[K] = P Then
    Begin
      For J := K To High(EdDirPath) - 1 Do
      Begin
        EdDirPath[J] := EdDirPath[J + 1];
        EdDirPN[J] := EdDirPN[J + 1];
        EdDirPV[J] := EdDirPV[J + 1];
        EdDirPD[J] := EdDirPD[J + 1];
      End;
      SetLength(EdDirPath, Length(EdDirPath) - 1);
      SetLength(EdDirPN, Length(EdDirPN) - 1);
      SetLength(EdDirPV, Length(EdDirPV) - 1);
      SetLength(EdDirPD, Length(EdDirPD) - 1);
      Exit;
    End;
End;

{ applique des changements de proprietes a la base et a la copie ; rend
  0 rien, 1 change, 2 conflit }
Function MergeProps(Var N : TNode; Const PN, PV : TStrArr; Const PD : TBoolArr) : LongInt;
Var OldBase, NewBase, Act : TProps; K : LongInt; Ov, Lv, Prej : AnsiString; HadLocal, OHas, LHas : Boolean;
Begin
  Result := 0;
  If Length(PN) = 0 Then Exit;
  OldBase := PropsCopy(N.BProps);
  NewBase := PropsCopy(N.BProps);
  HadLocal := N.HasAProps;
  Act := NActualProps(N);
  Prej := '';
  For K := 0 To High(PN) Do
  Begin
    If PD[K] Then PropRemove(NewBase, PN[K]) Else PropPut(NewBase, PN[K], PV[K]);
    Result := 1;
    OHas := PropHas(OldBase, PN[K]);
    Ov := PropVal(OldBase, PN[K]);
    LHas := PropHas(Act, PN[K]);
    Lv := PropVal(Act, PN[K]);
    If (LHas = OHas) And (Lv = Ov) Then
    Begin
      If PD[K] Then PropRemove(Act, PN[K]) Else PropPut(Act, PN[K], PV[K]);
    End
    Else If (PD[K] And Not LHas) Or (Not PD[K] And LHas And (Lv = PV[K])) Then
    Else
    Begin
      Prej := Prej + Fmt1(Tr('Trying to change property ''%s'''), PN[K]) + #10 +
        Tr('but the local property value conflicts with the incoming change.') + #10;
    End;
  End;
  N.BProps := NewBase;
  If (N.WOp = OP_NONE) Then
  Begin
    If HadLocal Or (Prej <> '') Then NSetActualProps(N, Act)
    Else
    Begin
      N.HasAProps := False;
      SetLength(N.AProps, 0);
    End;
  End;
  If Prej <> '' Then
  Begin
    If NKind(N) = NK_DIR Then N.PropRej := RJoin(N.Path, 'dir_conflicts.prej')
    Else N.PropRej := N.Path + '.prej';
    FileWrite(WcLocal(N.PropRej), Prej);
    { proprietes de l'ancienne base, pour resolve --accept base }
    FileWrite(WcAdm('tmp') + DIRSEP + Md5Hex(N.Path) + '.pold', PropsField(OldBase));
    Result := 2;
    Inc(EdPropConflicts);
  End;
  WcDirty := True;
End;

{ ---- conflits de texte ---- }

Procedure TextConflict(Var N : TNode; Const OldBase, NewBase, Mine, Merged : AnsiString; OldRev, NewRev : LongInt; Const Props : TProps);
Var L, Nm : AnsiString;
Begin
  L := WcLocal(N.Path);
  Nm := N.Path;
  SetTrFromNode(N);
  FileWrite(WcLocal(Nm + '.mine'), Mine);
  FileWrite(WcLocal(Nm + '.r' + IStr(OldRev)), ToWorking(OldBase, Props));
  FileWrite(WcLocal(Nm + '.r' + IStr(NewRev)), ToWorking(NewBase, Props));
  If Merged <> #1 Then FileWrite(L, ToWorking(Merged, Props));
  N.CfWrk := Nm + '.mine';
  N.CfOld := Nm + '.r' + IStr(OldRev);
  N.CfNew := Nm + '.r' + IStr(NewRev);
  N.TSize := -1;
  Inc(EdTextConflicts);
  WcDirty := True;
End;

{ ---- operations de l'editeur ---- }

Procedure EdCollect(Const P : AnsiString; Kind : LongInt; Act : Char; TextCh, PropCh : Boolean);
Var K, N : LongInt;
Begin
  For K := 0 To High(DcPath) Do
    If DcPath[K] = P Then
    Begin
      If TextCh Then DcText[K] := True;
      If PropCh Then DcProps[K] := True;
      If (Act <> 'M') Then DcAction[K + 1] := Act;
      Exit;
    End;
  N := Length(DcPath);
  SetLength(DcPath, N + 1);
  SetLength(DcKind, N + 1);
  SetLength(DcText, N + 1);
  SetLength(DcProps, N + 1);
  DcPath[N] := P;
  DcKind[N] := Kind;
  DcText[N] := TextCh;
  DcProps[N] := PropCh;
  DcAction := DcAction + Act;
End;

Procedure EdAddDir(Const E : TEdOp);
Var W, L : AnsiString; K : LongInt; N : TNode; Existed : Boolean;
Begin
  W := Ed2Wc(E.Path);
  If EdMode = EM_EXPORT Then
  Begin
    L := PathJoin(EdExportDir, U2N(ReplaceChar(E.Path, '/', DIRSEP)));
    MakeDirs(L);
    Notify('A   ', W);
    Exit;
  End;
  If EdMode <> EM_UPDATE Then Exit;
  If EdIsSkipped(W) Then Exit;
  AddStr(EdTouched, W);
  K := WcFind(W);
  If (K >= 0) And NExists(WcNodes[K]) And (WcNodes[K].WOp <> OP_NONE) Then
  Begin
    WcNodes[K].TreeCf := 'local dir add, incoming dir add upon update';
    Inc(EdTreeConflicts);
    AddStr(EdSkip, W);
    Notify('   C', W);
    WcDirty := True;
    Exit;
  End;
  L := WcLocal(W);
  Existed := DirExists(L);
  If FileExists(L) And ((K < 0) Or Not NExists(WcNodes[K])) Then
  Begin
    { obstruction : un fichier non versionne }
    NodeInit(N);
    N.Path := W;
    N.TreeCf := 'local file unversioned, incoming dir add upon update';
    Inc(EdTreeConflicts);
    AddStr(EdSkip, W);
    Notify('   C', W);
    Exit;
  End;
  If K >= 0 Then N := WcNodes[K] Else NodeInit(N);
  N.Path := W;
  N.HasBase := True;
  N.BKind := NK_DIR;
  N.BRev := EdTargetRev;
  N.BPath := RJoin(EdAnchorRepos, E.Path);
  N.BPresence := PR_NORMAL;
  N.BMd5 := '';
  SetLength(N.BProps, 0);
  If (EdDepth = DP_IMMEDIATES) Or (EdDepth = DP_FILES) Or (EdDepth = DP_EMPTY) Then N.Depth := DP_EMPTY
  Else N.Depth := DP_INFINITY;
  WcPut(N);
  MakeDirs(L);
  AddStr(EdAdded, W);
  If Existed And Not EdCheckout Then Notify('E   ', W) Else Notify('A   ', W);
End;

Procedure EdDelete(Const E : TEdOp);
Var W : AnsiString; K, F, L, J : LongInt; N : TNode;
Begin
  W := Ed2Wc(E.Path);
  If (EdMode = EM_STATUS) Or (EdMode = EM_DIFF) Then
  Begin
    EdCollect(W, NK_UNKNOWN, 'D', False, False);
    Exit;
  End;
  If EdMode <> EM_UPDATE Then Exit;
  If EdIsSkipped(W) Then Exit;
  K := WcFind(W);
  If K < 0 Then Exit;
  N := WcNodes[K];
  If Not N.HasBase Then Exit;
  If (N.BPresence <> PR_NORMAL) Then
  Begin
    WcDelTree(W);
    Exit;
  End;
  If TreeModified(W) Then
  Begin
    { modifie localement : garde comme ajout avec historique }
    WcRange(W, F, L);
    For J := F To L - 1 Do
    Begin
      N := WcNodes[J];
      If N.HasBase And (N.WOp = OP_NONE) Then
      Begin
        N.WOp := OP_ADD;
        N.WKind := N.BKind;
        N.WCopied := True;
        N.WOpRoot := J = F;
        N.CopyPath := N.BPath;
        N.CopyRev := N.BRev;
        N.WMd5 := N.BMd5;
        N.WProps := PropsCopy(N.BProps);
      End;
      N.HasBase := False;
      If J = F Then N.TreeCf := 'local edit, incoming delete upon update';
      WcNodes[J] := N;
    End;
    WcDirty := True;
    Inc(EdTreeConflicts);
    Notify('   C', W);
    Exit;
  End;
  { supprimer les fichiers versionnes, puis les dossiers vides }
  WcRange(W, F, L);
  For J := L - 1 DownTo F Do
  Begin
    If NKind(WcNodes[J]) = NK_FILE Then RemoveFile(WcLocal(WcNodes[J].Path))
    Else RemoveDir(WcLocal(WcNodes[J].Path));
  End;
  WcDelTree(W);
  Notify('D   ', W);
End;

Procedure EdOpenFile(Const E : TEdOp; IsAdd : Boolean);
Var K : LongInt; W : AnsiString;
Begin
  EfPath := E.Path;
  EfAdd := IsAdd;
  EfHaveText := False;
  EfText := '';
  EfBase := '';
  SetLength(EfPN, 0);
  SetLength(EfPV, 0);
  SetLength(EfPD, 0);
  EfCRev := -1;
  EfCDate := '';
  EfCAuthor := '';
  EfLockRemoved := False;
  W := Ed2Wc(E.Path);
  If (EdMode = EM_STATUS) Or (EdMode = EM_DIFF) Then
  Begin
    If IsAdd Then EdCollect(W, NK_FILE, 'A', True, False);
    Exit;
  End;
  If (EdMode = EM_UPDATE) And Not IsAdd Then
  Begin
    K := WcFind(W);
    If (K >= 0) And WcNodes[K].HasBase Then EfBase := PristineRead(WcNodes[K].BMd5);
  End;
End;

Procedure EdPropChange(Const E : TEdOp; IsDir : Boolean);
Var K, J : LongInt; W : AnsiString;
Begin
  W := Ed2Wc(E.Path);
  If StartsWith(E.Name, 'svn:entry:') Then
  Begin
    If IsDir Then
    Begin
      If EdMode <> EM_UPDATE Then Exit;
      K := WcFind(W);
      If (K < 0) Or EdIsSkipped(W) Then Exit;
      If E.Name = 'svn:entry:committed-rev' Then WcNodes[K].BCRev := StrToIntDef(E.Value, -1)
      Else If E.Name = 'svn:entry:committed-date' Then WcNodes[K].BCDate := E.Value
      Else If E.Name = 'svn:entry:last-author' Then WcNodes[K].BCAuthor := E.Value;
      WcDirty := True;
    End
    Else
    Begin
      If E.Name = 'svn:entry:committed-rev' Then EfCRev := StrToIntDef(E.Value, -1)
      Else If E.Name = 'svn:entry:committed-date' Then EfCDate := E.Value
      Else If E.Name = 'svn:entry:last-author' Then EfCAuthor := E.Value
      Else If (E.Name = 'svn:entry:lock-token') And E.Del Then EfLockRemoved := True;
    End;
    Exit;
  End;
  If StartsWith(E.Name, 'svn:wc:') Then Exit;
  If (EdMode = EM_STATUS) Or (EdMode = EM_DIFF) Then
  Begin
    If IsDir Then EdCollect(W, NK_DIR, 'M', False, True) Else EdCollect(W, NK_FILE, 'M', False, True);
    Exit;
  End;
  If IsDir Then
  Begin
    K := EdDirIdx(E.Path);
    J := Length(EdDirPN[K]);
    SetLength(EdDirPN[K], J + 1);
    SetLength(EdDirPV[K], J + 1);
    SetLength(EdDirPD[K], J + 1);
    EdDirPN[K][J] := E.Name;
    EdDirPV[K][J] := E.Value;
    EdDirPD[K][J] := E.Del;
  End
  Else
  Begin
    J := Length(EfPN);
    SetLength(EfPN, J + 1);
    SetLength(EfPV, J + 1);
    SetLength(EfPD, J + 1);
    EfPN[J] := E.Name;
    EfPV[J] := E.Value;
    EfPD[J] := E.Del;
  End;
End;

Procedure EdTextDelta(Const E : TEdOp);
Var T : AnsiString;
Begin
  If (EdMode = EM_STATUS) Or (EdMode = EM_DIFF) Then
  Begin
    EdCollect(Ed2Wc(E.Path), NK_FILE, 'M', True, False);
    Exit;
  End;
  If (E.Md5 <> '') And (EdMode = EM_UPDATE) And (Md5Hex(EfBase) <> E.Md5) Then
    Fatal(200014, Fmt3(Tr('Checksum mismatch for ''%s'':%s   expected:  %s'), U2N(E.Path), #10, E.Md5));
  If Not SvnDiffApply(EfBase, E.Data, T) Then
    Fatal(185001, SdErr);
  EfText := T;
  EfHaveText := True;
End;

{ fin d'un fichier : base, fichier de travail, notification }
Procedure EdCloseFile(Const E : TEdOp);
Var W, L, Code, NewText, OldText, Mine, Merged, Pm : AnsiString; K, PS, OldRev : LongInt; N : TNode;
    Props, OldProps : TProps; Modified, Exists, Ok, TextCh : Boolean; Sz, Mt : Int64;
Begin
  W := Ed2Wc(E.Path);
  If (EdMode = EM_STATUS) Or (EdMode = EM_DIFF) Then Exit;
  If EdMode = EM_EXPORT Then
  Begin
    SetLength(Props, 0);
    For K := 0 To High(EfPN) Do
      If Not EfPD[K] Then PropPut(Props, EfPN[K], EfPV[K]);
    L := PathJoin(EdExportDir, U2N(ReplaceChar(E.Path, '/', DIRSEP)));
    TrUrl := UrlJoin(RaRoot, RJoin(EdAnchorRepos, E.Path));
    TrRev := EfCRev;
    TrDate := EfCDate;
    TrAuthor := EfCAuthor;
    If EdIgnoreKeywords Then PropRemove(Props, 'svn:keywords');
    MakeDirs(DirName(L));
    If Not FileWrite(L, ToWorking(EfText, Props)) Then
      Fatal(155004, Fmt1(Tr('Can''t open file ''%s'''), L));
    NotifyFile('A   ', W);
    Exit;
  End;
  If EdIsSkipped(W) Then Exit;
  AddStr(EdTouched, W);
  If (E.Md5 <> '') And EfHaveText And (Md5Hex(EfText) <> E.Md5) Then
    Fatal(200014, Fmt3(Tr('Checksum mismatch for ''%s'':%s   expected:  %s'), U2N(W), #10, E.Md5));
  K := WcFind(W);
  L := WcLocal(W);
  Exists := FileExists(L);
  If EfAdd Then
  Begin
    { obstruction locale ? }
    If (K >= 0) And NExists(WcNodes[K]) And (WcNodes[K].WOp <> OP_NONE) Then
    Begin
      WcNodes[K].TreeCf := 'local file add, incoming file add upon update';
      Inc(EdTreeConflicts);
      Notify('   C', W);
      WcDirty := True;
      Exit;
    End;
    If DirExists(L) Then
    Begin
      Inc(EdTreeConflicts);
      Notify('   C', W);
      Exit;
    End;
    If K >= 0 Then N := WcNodes[K] Else NodeInit(N);
    N.Path := W;
    N.HasBase := True;
    N.BKind := NK_FILE;
    N.BPresence := PR_NORMAL;
    N.BPath := RJoin(EdAnchorRepos, E.Path);
    SetLength(N.BProps, 0);
    N.BMd5 := '';
    OldText := '';
  End
  Else
  Begin
    If K < 0 Then Exit;
    N := WcNodes[K];
    OldText := EfBase;
  End;
  OldRev := N.BRev;
  OldProps := PropsCopy(N.BProps);
  If EfCRev >= 0 Then N.BCRev := EfCRev;
  If EfCDate <> '' Then N.BCDate := EfCDate;
  If EfCAuthor <> '' Then N.BCAuthor := EfCAuthor;
  If EfLockRemoved And (N.LockToken <> '') Then
  Begin
    N.LockToken := ''; N.LockOwner := ''; N.LockComment := ''; N.LockDate := '';
  End;
  { texte }
  If EfHaveText Then NewText := EfText Else NewText := OldText;
  TextCh := EfHaveText And (NewText <> OldText);
  Pm := PristineStore(NewText);
  { modifications locales (avant de toucher aux proprietes) }
  Modified := False;
  If Not EfAdd And Exists And (N.WOp = OP_NONE) Then Modified := NTextModified(N);
  If EfAdd And Exists Then
  Begin
    Mine := '';
    FileRead(L, Mine);
    Modified := ToRepo(Mine, OldProps) <> NewText;
  End;
  N.BMd5 := Pm;
  N.BRev := EdTargetRev;
  PS := MergeProps(N, EfPN, EfPV, EfPD);
  Props := NActualProps(N);
  Code := ' ';
  If (N.WOp = OP_DELETE) Or (N.WOp = OP_REPLACE) Then
  Begin
    { supprime localement : seule la base change }
    If TextCh Then Code := 'U';
  End
  Else If EfAdd Then
  Begin
    If Exists Then
    Begin
      Code := 'E';
      If Not Modified Then WriteWorking(N, NewText, Props);
    End
    Else
    Begin
      Code := 'A';
      WriteWorking(N, NewText, Props);
    End;
  End
  Else If Not Exists Then
  Begin
    WriteWorking(N, NewText, Props);
    If TextCh Then Code := 'U';
  End
  Else If Not Modified Then
  Begin
    If TextCh Or (PS > 0) Or (EfCRev >= 0) Then
    Begin
      Mine := '';
      FileRead(L, Mine);
      SetTrFromNode(N);
      If TextCh Or (ToWorking(NewText, Props) <> Mine) Then WriteWorking(N, NewText, Props)
      Else If FileStamp(L, Sz, Mt) Then
      Begin
        N.TSize := Sz;
        N.TMTime := Mt;
      End;
    End;
    If TextCh Then Code := 'U';
  End
  Else If TextCh Then
  Begin
    { fusion avec les modifications locales }
    FileRead(L, Mine);
    If MimeIsBinary(Props) Or LooksBinary(OldText) Or LooksBinary(NewText) Then
    Begin
      If OptAccept = 'theirs-full' Then
      Begin
        WriteWorking(N, NewText, Props);
        Code := 'U';
      End
      Else If OptAccept = 'mine-full' Then Code := 'G'
      Else
      Begin
        TextConflict(N, OldText, NewText, Mine, #1, OldRev, EdTargetRev, Props);
        Code := 'C';
      End;
    End
    Else
    Begin
      Merged := Merge3(OldText, ToRepo(Mine, Props), NewText, '.mine', '.r' + IStr(OldRev), '.r' + IStr(EdTargetRev), True);
      If M3Conflicts = 0 Then
      Begin
        SetTrFromNode(N);
        FileWrite(L, ToWorking(Merged, Props));
        N.TSize := -1;
        Code := 'G';
      End
      Else If OptAccept = 'theirs-full' Then
      Begin
        WriteWorking(N, NewText, Props);
        Code := 'U';
      End
      Else If OptAccept = 'mine-full' Then Code := 'G'
      Else If (OptAccept = 'theirs-conflict') Or (OptAccept = 'mine-conflict') Then
      Begin
        If OptAccept = 'theirs-conflict' Then Merged := Merge3(OldText, ToRepo(Mine, Props), NewText, #1, '', #2, False)
        Else Merged := Merge3(OldText, ToRepo(Mine, Props), NewText, #2, '', #1, False);
        SetTrFromNode(N);
        FileWrite(L, ToWorking(Merged, Props));
        N.TSize := -1;
        Code := 'G';
      End
      Else
      Begin
        TextConflict(N, OldText, NewText, Mine, Merged, OldRev, EdTargetRev, Props);
        Code := 'C';
      End;
    End;
  End;
  If PS = 2 Then Code := Code + 'C'
  Else If (PS = 1) And Not EfAdd Then Code := Code + 'U'
  Else Code := Code + ' ';
  WcPut(N);
  If (Code[1] <> ' ') Or (Code[2] <> ' ') Then NotifyFile(Code + '  ', W);
End;

Procedure EdCloseDir(Const E : TEdOp);
Var W : AnsiString; K, I, PS : LongInt;
Begin
  W := Ed2Wc(E.Path);
  If EdMode <> EM_UPDATE Then Exit;
  I := -1;
  For K := High(EdDirPath) DownTo 0 Do
    If EdDirPath[K] = E.Path Then I := K;
  If I < 0 Then Exit;
  K := WcFind(W);
  If (K >= 0) And Not EdIsSkipped(W) Then
  Begin
    PS := MergeProps(WcNodes[K], EdDirPN[I], EdDirPV[I], EdDirPD[I]);
    If (IndexStr(EdAdded, W) < 0) Then
    Begin
      If PS = 2 Then NotifyFile(' C  ', W)
      Else If PS = 1 Then NotifyFile(' U  ', W);
    End;
  End;
  EdDirDrop(E.Path);
End;

Procedure EdHandle(Var E : TEdOp);
Begin
  Case E.Cmd Of
    ED_TARGET_REV : EdTargetRev := E.Rev;
    ED_OPEN_ROOT, ED_OPEN_DIR : ;
    ED_ADD_DIR :
      Begin
        If (EdMode = EM_STATUS) Or (EdMode = EM_DIFF) Then EdCollect(Ed2Wc(E.Path), NK_DIR, 'A', False, False)
        Else EdAddDir(E);
      End;
    ED_DELETE : EdDelete(E);
    ED_ADD_FILE : EdOpenFile(E, True);
    ED_OPEN_FILE : EdOpenFile(E, False);
    ED_DIR_PROP : EdPropChange(E, True);
    ED_FILE_PROP : EdPropChange(E, False);
    ED_TEXT_DELTA : EdTextDelta(E);
    ED_CLOSE_FILE : EdCloseFile(E);
    ED_CLOSE_DIR : EdCloseDir(E);
    ED_CLOSE_EDIT : ;
  End;
End;

Procedure EdReset(Mode : LongInt);
Begin
  EdMode := Mode;
  EdDefer := RaKind = RA_DAV;
  SetLength(EdDeferred, 0);
  EdChanged := False;
  EdTextConflicts := 0;
  EdPropConflicts := 0;
  EdTreeConflicts := 0;
  SetLength(EdSkip, 0);
  SetLength(EdAdded, 0);
  SetLength(EdTouched, 0);
  SetLength(EdDirPath, 0);
  SetLength(EdDirPN, 0);
  SetLength(EdDirPV, 0);
  SetLength(EdDirPD, 0);
  SetLength(DcPath, 0);
  SetLength(DcKind, 0);
  SetLength(DcText, 0);
  SetLength(DcProps, 0);
  DcAction := '';
  EdTargetRev := -1;
  EdCheckout := False;
  EdDepth := DP_UNKNOWN;
End;

Procedure ConflictSummary(Txt, Prp, Tree : LongInt);
Begin
  If Txt + Prp + Tree = 0 Then Exit;
  WrLn(Tr('Summary of conflicts:'));
  If Txt > 0 Then WrLn(Fmt1(Tr('  Text conflicts: %s'), IStr(Txt)));
  If Prp > 0 Then WrLn(Fmt1(Tr('  Property conflicts: %s'), IStr(Prp)));
  If Tree > 0 Then WrLn(Fmt1(Tr('  Tree conflicts: %s'), IStr(Tree)));
End;

{ ==================================================================== }
{ Partie 14 - Commandes                                                 }
{ 14a : options, revisions, ignores, rapport de mise a jour, etat        }
{ ==================================================================== }

Const
  RV_NONE = 0;
  RV_NUM = 1;
  RV_HEAD = 2;
  RV_BASE = 3;
  RV_COMMITTED = 4;
  RV_PREV = 5;
  RV_DATE = 6;
  RV_WORKING = 7;

Type
  TRevSpec = Record
    Kind : LongInt;
    Num : LongInt;
    Date : AnsiString;         { date ISO (UTC) }
  End;

Var
  { options de la ligne de commande }
  OptRev1, OptRev2 : TRevSpec;  { -r A[:B] }
  OptRevCount : LongInt;
  OptChanges : TIntArr;         { -c N (negatif : -c -N) }
  OptMsg : AnsiString;
  OptMsgGiven : Boolean;
  OptFile : AnsiString;
  OptVerbose : Boolean;
  OptDepth : LongInt;
  OptSetDepth : LongInt;
  OptXml : Boolean;
  OptLimit : LongInt;
  OptStopOnCopy : Boolean;
  OptShowUpdates : Boolean;
  OptNoIgnore : Boolean;
  OptRecursive : Boolean;
  OptRevprop : Boolean;
  OptParents : Boolean;
  OptKeepLocal : Boolean;
  OptIncremental : Boolean;
  OptSummarize : Boolean;
  OptIgnoreAncestry : Boolean;
  OptChangelists : TStrArr;
  OptKeepChangelists : Boolean;
  OptNoUnlock : Boolean;
  OptIgnoreExternals : Boolean;
  OptDryRun : Boolean;
  OptRecordOnly : Boolean;
  OptRemove : Boolean;
  OptShowItem : AnsiString;
  OptNoNewline : Boolean;
  OptStrict : Boolean;
  OptWithAllRevprops : Boolean;
  OptWithRevprops : TStrArr;
  OptExtensions : TStrArr;
  OptTargetsFile : AnsiString;
  OptEncoding : AnsiString;
  OptRelocate : Boolean;
  OptIgnoreAncestrySw : Boolean;
  OptNoAutoProps : Boolean;
  OptAutoProps : Boolean;
  OptForceLog : Boolean;
  OptEditorCmd : AnsiString;
  OptOld, OptNew : AnsiString;
  OptRemoveUnversioned, OptRemoveIgnored, OptVacuum : Boolean;
  OptIncludeExternals : Boolean;
  OptGitFormat : Boolean;
  OptNoDiffAdded, OptNoDiffDeleted : Boolean;
  OptShowCopiesAsAdds : Boolean;
  OptPropsOnly : Boolean;
  OptUseMergeHistory : Boolean;
  OptReintegrate : Boolean;
  OptAllowMixed : Boolean;
  OptSearch : TStrArr;
  OptIgnoreKeywords : Boolean;
  OptQuietGiven : Boolean;
  Args : TStrArr;               { arguments (hors options) }

{ ---- revisions ---- }

Procedure RevInit(Var R : TRevSpec);
Begin
  R.Kind := RV_NONE;
  R.Num := -1;
  R.Date := '';
End;

{ "{2026-12-20}", "{2026-12-20 10:30}", "{2026-12-20T10:30:00Z}" -> ISO UTC }
Function ParseDateSpec(Const S0 : AnsiString; Var Iso : AnsiString) : Boolean;
Var S : AnsiString; Y, Mo, D, H, Mi, Se : Int64; Utc : Boolean; Ms, Days : Int64;
  Function Num(Var P : LongInt; N : LongInt; Var V : Int64) : Boolean;
  Var Z : LongInt;
  Begin
    Result := False;
    V := 0;
    For Z := 1 To N Do
    Begin
      If (P > Length(S)) Or Not (S[P] In ['0'..'9']) Then Exit;
      V := V * 10 + Ord(S[P]) - 48;
      Inc(P);
    End;
    Result := True;
  End;
Var P : LongInt;
Begin
  Result := False;
  S := TrimS(S0);
  P := 1;
  If Not Num(P, 4, Y) Then Exit;
  If (P <= Length(S)) And (S[P] = '-') Then Inc(P);
  If Not Num(P, 2, Mo) Then Exit;
  If (P <= Length(S)) And (S[P] = '-') Then Inc(P);
  If Not Num(P, 2, D) Then Exit;
  H := 0; Mi := 0; Se := 0;
  If (P <= Length(S)) And ((S[P] = 'T') Or (S[P] = ' ')) Then
  Begin
    Inc(P);
    If Not Num(P, 2, H) Then Exit;
    If (P <= Length(S)) And (S[P] = ':') Then Inc(P);
    If Not Num(P, 2, Mi) Then Exit;
    If (P <= Length(S)) And (S[P] = ':') Then
    Begin
      Inc(P);
      If Not Num(P, 2, Se) Then Exit;
    End;
    While (P <= Length(S)) And (S[P] In ['.', '0'..'9']) Do Inc(P);
  End;
  Utc := (P <= Length(S)) And (UpCase(S[P]) = 'Z');
  If (Mo < 1) Or (Mo > 12) Or (D < 1) Or (D > 31) Or (H > 23) Or (Mi > 59) Or (Se > 60) Then Exit;
  Days := DaysFromCivil(Y, Mo, D);
  Ms := ((Days * 86400) + H * 3600 + Mi * 60 + Se) * 1000;
  { sans heure : fin de journee ? svn prend minuit }
  If Not Utc Then Ms := Ms - Int64(TzOffsetMin) * 60000;
  Iso := IsoDate(Ms);
  Result := True;
End;

Function ParseOneRev(Const S : AnsiString; Var R : TRevSpec) : Boolean;
Var U : AnsiString; V : Int64;
Begin
  Result := True;
  RevInit(R);
  U := UpperS(S);
  If U = 'HEAD' Then R.Kind := RV_HEAD
  Else If U = 'BASE' Then R.Kind := RV_BASE
  Else If U = 'COMMITTED' Then R.Kind := RV_COMMITTED
  Else If U = 'PREV' Then R.Kind := RV_PREV
  Else If (Length(S) > 2) And (S[1] = '{') And (S[Length(S)] = '}') Then
  Begin
    R.Kind := RV_DATE;
    Result := ParseDateSpec(Copy(S, 2, Length(S) - 2), R.Date);
  End
  Else
  Begin
    U := S;
    If (U <> '') And (UpCase(U[1]) = 'R') Then U := Copy(U, 2, Length(U));
    If ParseInt(U, V) And (V >= 0) Then
    Begin
      R.Kind := RV_NUM;
      R.Num := V;
    End
    Else Result := False;
  End;
End;

{ -r A ou -r A:B (les dates entre accolades peuvent contenir ':') }
Procedure ParseRevOption(Const S : AnsiString);
Var K, Depth : LongInt; A, B : AnsiString;
Begin
  Depth := 0;
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '{' Then Inc(Depth)
    Else If S[K] = '}' Then Dec(Depth)
    Else If (S[K] = ':') And (Depth = 0) Then Break;
    Inc(K);
  End;
  If K <= Length(S) Then
  Begin
    A := Copy(S, 1, K - 1);
    B := Copy(S, K + 1, Length(S));
  End
  Else
  Begin
    A := S;
    B := '';
  End;
  If Not ParseOneRev(A, OptRev1) Or ((B <> '') And Not ParseOneRev(B, OptRev2)) Then
    Fatal(205000, Fmt1(Tr('Syntax error in revision argument ''%s'''), S));
  If B <> '' Then OptRevCount := 2 Else OptRevCount := 1;
End;

{ numero d'une revision pour un noeud de la copie de travail (K : indice,
  -1 pour une URL) ; RA doit etre ouvert pour HEAD et les dates }
Function RevOf(Const R : TRevSpec; K : LongInt) : LongInt;
Begin
  Result := -1;
  Case R.Kind Of
    RV_NUM : Result := R.Num;
    RV_HEAD : Result := RaLatest;
    RV_DATE : Result := RaDatedRev(R.Date);
    RV_BASE, RV_COMMITTED, RV_PREV :
      Begin
        If K < 0 Then
          Fatal(195002, Tr('Revision type requires a working copy path, not a URL'));
        If R.Kind = RV_BASE Then Result := WcNodes[K].BRev
        Else If R.Kind = RV_COMMITTED Then Result := WcNodes[K].BCRev
        Else Result := WcNodes[K].BCRev - 1;
        If (WcNodes[K].WOp = OP_ADD) And Not WcNodes[K].HasBase Then
          Fatal(195002, Fmt1(Tr('Path ''%s'' has no committed revision'), WcLocal(WcNodes[K].Path)));
      End;
    RV_WORKING : Result := -2;
  End;
End;

{ revision d'ancrage "@REV" d'une cible }
Function PegSpec(Const T : TTarget; Var R : TRevSpec) : Boolean;
Begin
  RevInit(R);
  Result := T.Peg <> '';
  If Result Then
    If Not ParseOneRev(T.Peg, R) Then
      Fatal(205000, Fmt1(Tr('Syntax error parsing peg revision ''%s'''), T.Peg));
End;

{ ---- motifs d'exclusion (svn:ignore, global-ignores) ---- }

Function GlobMatchAt(Const P : AnsiString; PI : LongInt; Const S : AnsiString; SI : LongInt) : Boolean;
Var Neg, Ok : Boolean; C, Lo, Hi : Char;
Begin
  Result := False;
  While PI <= Length(P) Do
  Begin
    C := P[PI];
    If C = '*' Then
    Begin
      While (PI <= Length(P)) And (P[PI] = '*') Do Inc(PI);
      If PI > Length(P) Then
      Begin
        Result := True;
        Exit;
      End;
      While SI <= Length(S) + 1 Do
      Begin
        If GlobMatchAt(P, PI, S, SI) Then
        Begin
          Result := True;
          Exit;
        End;
        Inc(SI);
      End;
      Exit;
    End;
    If SI > Length(S) Then Exit;
    If C = '?' Then
    Begin
      Inc(PI);
      Inc(SI);
    End
    Else If C = '[' Then
    Begin
      Inc(PI);
      Neg := (PI <= Length(P)) And ((P[PI] = '!') Or (P[PI] = '^'));
      If Neg Then Inc(PI);
      Ok := False;
      While (PI <= Length(P)) And (P[PI] <> ']') Do
      Begin
        Lo := P[PI];
        Hi := Lo;
        If (PI + 2 <= Length(P)) And (P[PI + 1] = '-') And (P[PI + 2] <> ']') Then
        Begin
          Hi := P[PI + 2];
          Inc(PI, 2);
        End;
        If (S[SI] >= Lo) And (S[SI] <= Hi) Then Ok := True;
        Inc(PI);
      End;
      Inc(PI);
      If Ok = Neg Then Exit;
      Inc(SI);
    End
    Else
    Begin
      If C = '\' Then
        If PI < Length(P) Then
        Begin
          Inc(PI);
          C := P[PI];
        End;
      If S[SI] <> C Then Exit;
      Inc(PI);
      Inc(SI);
    End;
  End;
  Result := SI > Length(S);
End;

Function GlobMatch(Const P, S : AnsiString) : Boolean;
Begin
  Result := GlobMatchAt(P, 1, S, 1);
End;

Const
  DEF_GLOBAL_IGNORES = '*.o *.lo *.la *.al .libs *.so *.so.[0-9]* *.a *.pyc *.pyo __pycache__ *.rej *~ #*# .#* .*.swp .DS_Store [Tt]humbs.db';

Var
  GlobalIgn : TStrArr;
  GlobalIgnLoaded : Boolean;

Function GlobalIgnores : TStrArr;
Var S : AnsiString;
Begin
  If Not GlobalIgnLoaded Then
  Begin
    S := CfgFileGet('config', 'miscellany', 'global-ignores');
    If S = '' Then S := DEF_GLOBAL_IGNORES;
    GlobalIgn := SplitWords(S);
    GlobalIgnLoaded := True;
  End;
  Result := GlobalIgn;
End;

{ le nom est-il exclu dans le repertoire DirRel de la copie ? }
Function IsIgnored(Const DirRel, Name : AnsiString) : Boolean;
Var G, L : TStrArr; K : LongInt; Ig : AnsiString;
Begin
  Result := False;
  G := GlobalIgnores;
  For K := 0 To High(G) Do
    If GlobMatch(G[K], Name) Then
    Begin
      Result := True;
      Exit;
    End;
  K := WcFind(DirRel);
  If K < 0 Then Exit;
  Ig := PropVal(NActualProps(WcNodes[K]), 'svn:ignore') + #10 + PropVal(NActualProps(WcNodes[K]), 'svn:global-ignores');
  Ig := ReplaceChar(Ig, #13, #10);
  L := SplitStr(Ig, #10);
  For K := 0 To High(L) Do
    If (TrimS(L[K]) <> '') And GlobMatch(TrimS(L[K]), Name) Then
    Begin
      Result := True;
      Exit;
    End;
End;

{ ---- rapport de l'etat de la copie (update, switch, status -u, diff) ---- }

Procedure RepAdd(Var Reps : TReports; Kind : LongInt; Const Path : AnsiString; Rev, Depth : LongInt;
  StartEmpty : Boolean; Const Url, Lock : AnsiString);
Var N : LongInt;
Begin
  N := Length(Reps);
  SetLength(Reps, N + 1);
  Reps[N].Kind := Kind;
  Reps[N].Path := Path;
  Reps[N].Rev := Rev;
  Reps[N].Depth := Depth;
  Reps[N].StartEmpty := StartEmpty;
  Reps[N].Url := Url;
  Reps[N].LockToken := Lock;
End;

{ remet un fichier manquant depuis son texte de base }
Procedure RestoreFile(K : LongInt; Notify_ : Boolean);
Var N : TNode;
Begin
  N := WcNodes[K];
  If NPristineMd5(N) = '' Then Exit;
  WriteWorking(N, PristineRead(NPristineMd5(N)), NActualProps(N));
  WcNodes[K] := N;
  If Notify_ And Not OptQuiet Then WrLn(Fmt1(Tr('Restored ''%s'''), DispOf(EdDisp, N.Path)));
End;

{ construit le rapport de la cible TRel ; Restore : remettre les fichiers
  manquants }
Procedure BuildReport(Const TRel : AnsiString; Var Reps : TReports; Restore : Boolean);
Var K, F, L, J, PK : LongInt; N : TNode; Skip, Drop : TStrArr; Sub, Lk : AnsiString; Skipped : Boolean;
    TD : LongInt;
Begin
  SetLength(Reps, 0);
  SetLength(Skip, 0);
  SetLength(Drop, 0);
  K := WcFind(TRel);
  N := WcNodes[K];
  If N.BKind = NK_DIR Then TD := N.Depth Else TD := DP_INFINITY;
  RepAdd(Reps, 0, '', N.BRev, TD, False, '', N.LockToken);
  If N.BKind <> NK_DIR Then
  Begin
    If Restore And (N.WOp = OP_NONE) And Not PathExists(WcLocal(N.Path)) Then RestoreFile(K, True);
    Exit;
  End;
  WcRange(TRel, F, L);
  For J := F + 1 To L - 1 Do
  Begin
    N := WcNodes[J];
    Skipped := False;
    For PK := 0 To High(Skip) Do
      If RIsAncestor(Skip[PK], N.Path) Then Skipped := True;
    If Skipped Then Continue;
    Sub := RSkip(TRel, N.Path);
    If Not N.HasBase Then
    Begin
      AddStr(Skip, N.Path);
      Continue;
    End;
    If N.BPresence = PR_NOTPRESENT Then
    Begin
      RepAdd(Reps, 1, Sub, -1, DP_INFINITY, False, '', '');
      AddStr(Skip, N.Path);
      Continue;
    End;
    If N.BPresence = PR_EXCLUDED Then
    Begin
      RepAdd(Reps, 0, Sub, N.BRev, DP_EXCLUDE, False, '', '');
      AddStr(Skip, N.Path);
      Continue;
    End;
    If (N.BKind = NK_DIR) And (N.WOp = OP_NONE) And Not DirExists(WcLocal(N.Path)) And Restore Then
    Begin
      { repertoire manquant : le serveur le renverra en entier }
      RepAdd(Reps, 1, Sub, -1, DP_INFINITY, False, '', '');
      AddStr(Skip, N.Path);
      AddStr(Drop, N.Path);
      Continue;
    End;
    If (N.BKind = NK_FILE) And (N.WOp = OP_NONE) And Restore And Not PathExists(WcLocal(N.Path)) Then
      RestoreFile(J, True);
    PK := WcFind(RDir(N.Path));
    Lk := N.LockToken;
    If N.BKind = NK_DIR Then TD := N.Depth Else TD := DP_INFINITY;
    If NSwitched(N) Then
      RepAdd(Reps, 2, Sub, N.BRev, TD, False, UrlJoin(WcRepos, N.BPath), Lk)
    Else If ((PK >= 0) And (WcNodes[PK].BRev <> N.BRev)) Or (Lk <> '') Or
      ((N.BKind = NK_DIR) And (N.Depth <> DP_INFINITY)) Then
      RepAdd(Reps, 0, Sub, N.BRev, TD, False, '', Lk);
  End;
  For J := 0 To High(Drop) Do WcDelTree(Drop[J]);
End;

{ niveau d'un noeud sous la cible respecte-t-il la profondeur ? }
Function WithinDepth(Const TRel, P : AnsiString; Kind, Depth : LongInt) : Boolean;
Var Sub : AnsiString; Lev : LongInt;
Begin
  Result := True;
  If (Depth = DP_INFINITY) Or (Depth = DP_UNKNOWN) Then Exit;
  Sub := RSkip(TRel, P);
  If Sub = '' Then Exit;
  Lev := Length(SplitStr(Sub, '/'));
  If Depth = DP_EMPTY Then Result := False
  Else If Depth = DP_FILES Then Result := (Lev = 1) And (Kind = NK_FILE)
  Else Result := Lev = 1;
End;

{ ---- mise a jour d'une cible (update, switch) ---- }

Var
  UpdTotalText, UpdTotalProp, UpdTotalTree, UpdSkipped : LongInt;

Procedure EdUpdateTarget(Const T : TTarget; Const Mode, SwUrl : AnsiString; Var NewRev : LongInt);
Var K, F, L, J, Rev, Depth : LongInt; Reps : TReports; AnchorRel, Target, NewBase, OldBase : AnsiString;
    N : TNode; IsDir : Boolean;
Begin
  NewRev := -1;
  K := WcFind(T.Rel);
  If (K < 0) Or Not T.IsUrl And (K >= 0) And Not WcNodes[K].HasBase Then
  Begin
    If Not OptQuiet Then WrLn(Fmt1(Tr('Skipped ''%s'''), T.Disp));
    Inc(UpdSkipped);
    Exit;
  End;
  IsDir := WcNodes[K].BKind = NK_DIR;
  If IsDir Then
  Begin
    AnchorRel := T.Rel;
    Target := '';
  End
  Else
  Begin
    AnchorRel := RDir(T.Rel);
    Target := RBase(T.Rel);
  End;
  RaOpen(UrlJoin(WcRepos, NReposPath(AnchorRel)));
  If RaUuid <> WcUuid Then
    Fatal(170009, Fmt2(Tr('Repository UUID ''%s'' doesn''t match expected UUID ''%s'''), RaUuid, WcUuid));
  If OptRevCount > 0 Then Rev := RevOf(OptRev1, K) Else Rev := -1;
  EdReset(EM_UPDATE);
  EdAnchor := AnchorRel;
  EdDisp := T;
  If Mode = 'switch' Then
  Begin
    NewBase := RaRel(SwUrl);
    If IsDir Then EdAnchorRepos := NewBase Else EdAnchorRepos := RDir(NewBase);
  End
  Else EdAnchorRepos := NReposPath(AnchorRel);
  If OptSetDepth <> DP_UNKNOWN Then Depth := OptSetDepth Else Depth := OptDepth;
  EdDepth := Depth;
  BuildReport(T.Rel, Reps, True);
  If (OptSetDepth <> DP_UNKNOWN) And IsDir Then
  Begin
    Reps[0].Depth := OptSetDepth;
    If OptSetDepth > WcNodes[WcFind(T.Rel)].Depth Then Reps[0].StartEmpty := False;
  End;
  If Rev < 0 Then Rev := RaLatest;
  If Mode = 'switch' Then
  Begin
    If RaCheckPath(RaRel(SwUrl), Rev) = NK_NONE Then
      Fatal(160013, Fmt2(Tr('Path ''%s'' does not exist in revision %s'), U2N(SwUrl), IStr(Rev)));
    RaUpdate('switch', UrlJoin(WcRepos, NReposPath(AnchorRel)), Target, Rev, Depth, SwUrl, OptIgnoreAncestrySw, True, Reps);
  End
  Else
    RaUpdate('update', UrlJoin(WcRepos, NReposPath(AnchorRel)), Target, Rev, Depth, '', False, True, Reps);
  EdFlushDeferred;
  If EdTargetRev < 0 Then EdTargetRev := Rev;
  NewRev := EdTargetRev;
  { revisions et chemins des noeuds couverts }
  OldBase := '';
  K := WcFind(T.Rel);
  If K >= 0 Then OldBase := WcNodes[K].BPath;
  WcRange(T.Rel, F, L);
  J := F;
  While J < L Do
  Begin
    N := WcNodes[J];
    If N.HasBase And Not EdIsSkipped(N.Path) And WithinDepth(T.Rel, N.Path, N.BKind, Depth) Then
    Begin
      If N.BPresence = PR_NOTPRESENT Then
      Begin
        WcDel(N.Path);
        Dec(L);
        Continue;
      End;
      If (Mode = 'switch') Then
        N.BPath := RJoin(NewBase, RSkip(T.Rel, N.Path))
      Else If (Mode = 'update') And Not NSwitched(N) And (N.Path <> T.Rel) Then
      Begin
      End;
      If N.BRev <> EdTargetRev Then
      Begin
        N.BRev := EdTargetRev;
        WcDirty := True;
      End;
      If (J = F) And (OptSetDepth <> DP_UNKNOWN) And (N.BKind = NK_DIR) Then N.Depth := OptSetDepth;
      WcNodes[J] := N;
    End;
    Inc(J);
  End;
  { --set-depth plus petit : retirer ce qui depasse }
  If (OptSetDepth <> DP_UNKNOWN) And (OptSetDepth <> DP_INFINITY) And IsDir Then
  Begin
    WcRange(T.Rel, F, L);
    For J := L - 1 DownTo F + 1 Do
      If Not WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), OptSetDepth) And (WcNodes[J].WOp = OP_NONE) Then
      Begin
        If NKind(WcNodes[J]) = NK_FILE Then RemoveFile(WcLocal(WcNodes[J].Path))
        Else RemoveDir(WcLocal(WcNodes[J].Path));
        If Not OptQuiet And (RDir(WcNodes[J].Path) = T.Rel) Then WrLn('D    ' + DispOf(T, WcNodes[J].Path));
        WcDel(WcNodes[J].Path);
      End;
  End;
  If OldBase = '' Then OldBase := '';
  WcSave;
  Inc(UpdTotalText, EdTextConflicts);
  Inc(UpdTotalProp, EdPropConflicts);
  Inc(UpdTotalTree, EdTreeConflicts);
End;

{ ==================================================================== }
{ 14b : etat des noeuds (status, commit, revert...)                      }
{ ==================================================================== }

Type
  TStat = Record
    Path : AnsiString;          { relatif a la racine de la copie }
    C : Array[1..7] Of Char;
    Ood : Char;
    Idx : LongInt;              { indice du noeud (-1 : non versionne) }
    Kind : LongInt;
    Item, Props : AnsiString;   { pour --xml }
    ReposItem : AnsiString;
  End;
  TStats = Array Of TStat;

Procedure StInit(Var S : TStat);
Var K : LongInt;
Begin
  S.Path := '';
  For K := 1 To 7 Do S.C[K] := ' ';
  S.Ood := ' ';
  S.Idx := -1;
  S.Kind := NK_NONE;
  S.Item := 'normal';
  S.Props := 'none';
  S.ReposItem := '';
End;

{ etat d'un noeud versionne }
Function NodeStatus(K : LongInt; Var S : TStat) : Boolean;
Var N : TNode; DK : LongInt; L : AnsiString;
Begin
  StInit(S);
  N := WcNodes[K];
  S.Path := N.Path;
  S.Idx := K;
  S.Kind := NKind(N);
  Result := True;
  If (N.WOp = OP_NONE) And (Not N.HasBase Or (N.BPresence <> PR_NORMAL)) Then
  Begin
    Result := N.TreeCf <> '';
    If Result Then
    Begin
      S.C[7] := 'C';
      S.Item := 'missing';
      S.C[1] := '!';
    End;
    Exit;
  End;
  L := WcLocal(N.Path);
  DK := PathKind(L);
  If N.WOp = OP_ADD Then
  Begin
    S.C[1] := 'A';
    S.Item := 'added';
  End
  Else If N.WOp = OP_REPLACE Then
  Begin
    S.C[1] := 'R';
    S.Item := 'replaced';
  End
  Else If N.WOp = OP_DELETE Then
  Begin
    S.C[1] := 'D';
    S.Item := 'deleted';
  End;
  If N.WOp <> OP_DELETE Then
  Begin
    If DK = 0 Then
    Begin
      S.C[1] := '!';
      S.Item := 'missing';
    End
    Else If ((DK = 2) And (NKind(N) = NK_FILE)) Or ((DK = 1) And (NKind(N) = NK_DIR)) Then
    Begin
      S.C[1] := '~';
      S.Item := 'obstructed';
    End
    Else If (N.CfWrk <> '') Or (N.CfOld <> '') Or (N.CfNew <> '') Then
    Begin
      S.C[1] := 'C';
      S.Item := 'conflicted';
    End
    Else If (N.WOp = OP_NONE) And (NKind(N) = NK_FILE) Then
    Begin
      If NTextModified(WcNodes[K]) Then
      Begin
        S.C[1] := 'M';
        S.Item := 'modified';
      End;
    End
    Else If (N.WOp = OP_ADD) And N.WCopied And (NKind(N) = NK_FILE) And (S.C[1] = 'A') Then
    Begin
      If NTextModified(WcNodes[K]) Then
      Begin
        If Not N.WOpRoot Then
        Begin
          S.C[1] := 'M';
          S.Item := 'modified';
        End;
      End
      Else If Not N.WOpRoot Then
      Begin
        S.C[1] := ' ';
        S.Item := 'normal';
      End;
    End
    Else If (N.WOp = OP_ADD) And N.WCopied And Not N.WOpRoot Then
    Begin
      S.C[1] := ' ';
      S.Item := 'normal';
    End;
  End;
  If N.PropRej <> '' Then
  Begin
    S.C[2] := 'C';
    S.Props := 'conflicted';
  End
  Else If NPropsModified(N) And (N.WOp <> OP_DELETE) Then
  Begin
    If (N.WOp = OP_ADD) And Not N.WCopied Then S.Props := 'normal'
    Else
    Begin
      S.C[2] := 'M';
      S.Props := 'modified';
    End;
  End
  Else If Length(NActualProps(N)) > 0 Then S.Props := 'normal';
  If N.WCopied Then S.C[4] := '+';
  If NSwitched(N) Then S.C[5] := 'S';
  If N.LockToken <> '' Then S.C[6] := 'K';
  If N.TreeCf <> '' Then S.C[7] := 'C';
End;

Function StIsNormal(Const S : TStat) : Boolean;
Var K : LongInt;
Begin
  Result := True;
  For K := 1 To 7 Do
    If S.C[K] <> ' ' Then Result := False;
  If S.Ood <> ' ' Then Result := False;
End;

{ liste des etats sous la cible (noeuds versionnes et, si Unver, fichiers
  non versionnes) ; Depth : profondeur }
Procedure CollectStatus(Const TRel : AnsiString; Depth : LongInt; Unver : Boolean; Var Sts : TStats);
Var F, L, J, I, N, PK : LongInt; S : TStat; Names : TStrArr; Kinds : TIntArr; P, DirRel : AnsiString;
    Dirs : TStrArr;
Begin
  SetLength(Sts, 0);
  N := 0;
  SetLength(Dirs, 0);
  WcRange(TRel, F, L);
  For J := F To L - 1 Do
  Begin
    If Not WithinDepth(TRel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) Then Continue;
    { pas sous un repertoire non versionne ou absent }
    If NodeStatus(J, S) Then
    Begin
      SetLength(Sts, N + 1);
      Sts[N] := S;
      Inc(N);
    End;
    If (NKind(WcNodes[J]) = NK_DIR) And NExists(WcNodes[J]) And DirExists(WcLocal(WcNodes[J].Path)) Then
      If (Depth = DP_INFINITY) Or (Depth = DP_UNKNOWN) Or (WcNodes[J].Path = TRel) Then
        AddStr(Dirs, WcNodes[J].Path);
  End;
  If Not Unver Then Exit;
  For J := 0 To High(Dirs) Do
  Begin
    DirRel := Dirs[J];
    If Not ListDir(WcLocal(DirRel), Names, Kinds) Then Continue;
    For I := 0 To High(Names) Do
    Begin
      If (Names[I] = WCDIR) Or (Names[I] = '.') Or (Names[I] = '..') Then Continue;
      P := RJoin(DirRel, N2U(Names[I]));
      PK := WcFind(P);
      If (PK >= 0) And (NExists(WcNodes[PK]) Or (WcNodes[PK].WOp = OP_DELETE) Or (WcNodes[PK].TreeCf <> '')) Then Continue;
      If (Depth = DP_FILES) And (Kinds[I] = 2) And (DirRel = TRel) Then Continue;
      If (Depth = DP_EMPTY) Then Continue;
      StInit(S);
      S.Path := P;
      If Kinds[I] = 2 Then S.Kind := NK_DIR Else S.Kind := NK_FILE;
      If IsIgnored(DirRel, Names[I]) Then
      Begin
        If Not OptNoIgnore Then Continue;
        S.C[1] := 'I';
        S.Item := 'ignored';
      End
      Else
      Begin
        S.C[1] := '?';
        S.Item := 'unversioned';
      End;
      SetLength(Sts, N + 1);
      Sts[N] := S;
      Inc(N);
    End;
  End;
End;

{ tri des etats par chemin }
Procedure SortStats(Var Sts : TStats);
Var K, J : LongInt; T : TStat;
Begin
  For K := 1 To High(Sts) Do
  Begin
    T := Sts[K];
    J := K - 1;
    While (J >= 0) And (PathCmp(Sts[J].Path, T.Path) > 0) Do
    Begin
      Sts[J + 1] := Sts[J];
      Dec(J);
    End;
    Sts[J + 1] := T;
  End;
End;

{ ==================================================================== }
{ 14c : checkout, update, switch, relocate, status, info, cleanup,       }
{       export, upgrade                                                 }
{ ==================================================================== }

Function TargetArgs : TStrArr;
Begin
  If Length(Args) = 0 Then
  Begin
    SetLength(Result, 1);
    Result[0] := '.';
  End
  Else Result := Args;
End;

Procedure NeedArgs(N : LongInt);
Begin
  If Length(Args) < N Then
    Fatal(205001, Tr('Not enough arguments provided'));
End;

Procedure TooManyArgs(N : LongInt);
Begin
  If Length(Args) > N Then
    Fatal(205000, Tr('Too many arguments given'));
End;

Procedure NoUrls(Const A : TStrArr);
Var K : LongInt;
Begin
  For K := 0 To High(A) Do
    If IsUrl(A[K]) Then
      Fatal(205000, Fmt1(Tr('''%s'' is not a local path'), A[K]));
End;

{ ---- checkout ---- }

Procedure DoCheckout(Const Url0, Dest : AnsiString; Var NewRev : LongInt);
Var T : TTarget; Rel, AbsD : AnsiString; Rev, K, Depth : LongInt; Peg : TRevSpec; N : TNode; Reps : TReports;
Begin
  MakeTarget(Url0, False, T);
  RaOpen(T.Url);
  Rel := RaRel(T.Url);
  Rev := -1;
  If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
  Else If PegSpec(T, Peg) Then Rev := RevOf(Peg, -1);
  If Rev < 0 Then Rev := RaLatest;
  K := RaCheckPath(Rel, Rev);
  If K = NK_NONE Then
    Fatal(170000, Fmt2(Tr('URL ''%s'' doesn''t exist'), U2N(T.Url), ''));
  If K = NK_FILE Then
    Fatal(170000, Fmt1(Tr('URL ''%s'' refers to a file, not a directory'), U2N(T.Url)));
  AbsD := AbsPath(Dest);
  If FileExists(AbsD) Then
    Fatal(155000, Fmt1(Tr('''%s'' already exists and is not a directory'), AbsD));
  If FileExists(PathJoin(PathJoin(AbsD, WCDIR), 'entries')) Then
  Begin
    WcLoadRoot(AbsD);
    If (NUrl('') <> T.Url) Then
      Fatal(155000, Fmt2(Tr('''%s'' is already a working copy for a different URL'), AbsD, ''));
  End
  Else
  Begin
    WcCreate(AbsD, RaRoot, RaUuid);
    NodeInit(N);
    N.Path := '';
    N.HasBase := True;
    N.BKind := NK_DIR;
    N.BRev := Rev;
    N.BPath := Rel;
    If OptDepth <> DP_UNKNOWN Then N.Depth := OptDepth Else N.Depth := DP_INFINITY;
    WcPut(N);
  End;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  EdReset(EM_UPDATE);
  EdCheckout := True;
  EdAnchor := '';
  EdAnchorRepos := Rel;
  EdDepth := Depth;
  EdDisp.Rel := '';
  EdDisp.Disp := DispPath(Dest);
  SetLength(Reps, 0);
  RepAdd(Reps, 0, '', Rev, Depth, True, '', '');
  RaUpdate('update', T.Url, '', Rev, Depth, '', False, True, Reps);
  EdFlushDeferred;
  If EdTargetRev < 0 Then EdTargetRev := Rev;
  K := WcFind('');
  WcNodes[K].BRev := EdTargetRev;
  WcNodes[K].Depth := Depth;
  WcSave;
  NewRev := EdTargetRev;
  Inc(UpdTotalText, EdTextConflicts);
  Inc(UpdTotalProp, EdPropConflicts);
  Inc(UpdTotalTree, EdTreeConflicts);
End;

Procedure CmdCheckout;
Var K, NewRev : LongInt; Dest, P, Pg : AnsiString; Urls : TStrArr;
Begin
  NeedArgs(1);
  SetLength(Urls, 0);
  Dest := '';
  For K := 0 To High(Args) Do
    If IsUrl(Args[K]) Then AddStr(Urls, Args[K])
    Else If K = High(Args) Then Dest := Args[K]
    Else Fatal(205000, Fmt1(Tr('''%s'' does not appear to be a URL'), Args[K]));
  If Length(Urls) = 0 Then Fatal(205000, Tr('Not enough arguments provided'));
  For K := 0 To High(Urls) Do
  Begin
    SplitPeg(Urls[K], P, Pg);
    If (Dest = '') Or (Length(Urls) > 1) Then
    Begin
      If Dest = '' Then Dest := '.';
      If Length(Urls) > 1 Then P := PathJoin(Dest, U2N(UrlDecode(UrlBaseName(CanonUrl(P)))))
      Else P := U2N(UrlDecode(UrlBaseName(CanonUrl(P))));
      If Length(Urls) = 1 Then Dest := P;
    End
    Else P := Dest;
    DoCheckout(Urls[K], P, NewRev);
    If Not OptQuiet Then WrLn(Fmt1(Tr('Checked out revision %s.'), IStr(NewRev)));
  End;
  ConflictSummary(UpdTotalText, UpdTotalProp, UpdTotalTree);
End;

{ ---- update ---- }

Procedure CmdUpdate;
Var A : TStrArr; K, NewRev, Cnt : LongInt; T : TTarget; Revs : TIntArr;
Begin
  A := TargetArgs;
  NoUrls(A);
  Cnt := 0;
  SetLength(Revs, 0);
  For K := 0 To High(A) Do
  Begin
    If Not MakeTarget(A[K], False, T) Then
    Begin
      If Not OptQuiet Then WrLn(Fmt1(Tr('Skipped ''%s'''), T.Disp));
      Inc(UpdSkipped);
      Continue;
    End;
    If Not OptQuiet Then WrLn(Fmt1(Tr('Updating ''%s'':'), T.Disp));
    EdUpdateTarget(T, 'update', '', NewRev);
    If NewRev < 0 Then Continue;
    SetLength(Revs, Cnt + 1);
    Revs[Cnt] := NewRev;
    Inc(Cnt);
    If Not OptQuiet Then
    Begin
      If EdChanged Then WrLn(Fmt1(Tr('Updated to revision %s.'), IStr(NewRev)))
      Else WrLn(Fmt1(Tr('At revision %s.'), IStr(NewRev)));
    End;
  End;
  If (Cnt > 1) And Not OptQuiet Then
  Begin
    WrLn(Tr('Summary of updates:'));
    Cnt := 0;
    For K := 0 To High(A) Do
      If Cnt <= High(Revs) Then
      Begin
        WrLn(Fmt2(Tr('  Updated ''%s'' to r%s.'), DispPath(A[K]), IStr(Revs[Cnt])));
        Inc(Cnt);
      End;
  End;
  If (UpdSkipped > 0) And (UpdTotalText + UpdTotalProp + UpdTotalTree = 0) And Not OptQuiet Then
  Begin
    WrLn(Tr('Summary of conflicts:'));
    WrLn(Fmt1(Tr('  Skipped paths: %s'), IStr(UpdSkipped)));
  End
  Else ConflictSummary(UpdTotalText, UpdTotalProp, UpdTotalTree);
End;

{ ---- switch et relocate ---- }

Procedure DoRelocate(Const FromU, ToU : AnsiString; Const Path : AnsiString);
Var T : TTarget; NewRoot, F, Tt : AnsiString;
Begin
  MakeTarget(Path, True, T);
  F := CanonUrl(FromU);
  Tt := CanonUrl(ToU);
  If Not StartsWith(WcRepos, F) And Not StartsWith(NUrl(T.Rel), F) Then
    Fatal(195009, Fmt2(Tr('Invalid source URL prefix: ''%s'' (does not overlap target''s URL ''%s'')'), U2N(F), U2N(NUrl(T.Rel))));
  If StartsWith(WcRepos, F) Then NewRoot := Tt + Copy(WcRepos, Length(F) + 1, Length(WcRepos))
  Else NewRoot := Copy(Tt, 1, Length(Tt) - (Length(NUrl(T.Rel)) - Length(WcRepos) - (Length(NUrl(T.Rel)) - Length(F)))) ;
  RaOpen(NewRoot);
  If RaRoot <> CanonUrl(NewRoot) Then
    Fatal(195009, Fmt1(Tr('Invalid relocation destination: ''%s'' (not the root of a repository)'), U2N(NewRoot)));
  If RaUuid <> WcUuid Then
    Fatal(195009, Fmt2(Tr('The repository at ''%s'' has uuid ''%s'', but the WC has ''%s'''), U2N(NewRoot), RaUuid) + WcUuid + '''');
  WcRepos := RaRoot;
  WcDirty := True;
  WcSave;
End;

Procedure CmdRelocate;
Var T : TTarget;
Begin
  NeedArgs(1);
  If Length(Args) = 1 Then
  Begin
    MakeTarget('.', True, T);
    RaOpen(Args[0]);
    DoRelocate(WcRepos, RaRoot, '.');
  End
  Else If (Length(Args) = 2) And Not IsUrl(Args[1]) Then
  Begin
    MakeTarget(Args[1], True, T);
    RaOpen(Args[0]);
    DoRelocate(WcRepos, RaRoot, Args[1]);
  End
  Else If Length(Args) = 2 Then DoRelocate(Args[0], Args[1], '.')
  Else DoRelocate(Args[0], Args[1], Args[2]);
End;

{ segments d'histoire d'un chemin (en suivant les copies) }
Procedure HistSegs(Const Rel0 : AnsiString; Rev : LongInt; Var SP : TStrArr; Var SLo, SHi : TIntArr);
Var Ps, Rp : TStrArr; Ents : TLogEntries; K, J, Hi : LongInt; P, Best : AnsiString; BestJ : LongInt; Done : Boolean;
  Procedure AddSeg(Lo : LongInt);
  Begin
    SetLength(SP, Length(SP) + 1); SP[High(SP)] := P;
    SetLength(SLo, Length(SLo) + 1); SLo[High(SLo)] := Lo;
    SetLength(SHi, Length(SHi) + 1); SHi[High(SHi)] := Hi;
  End;
Begin
  SetLength(SP, 0); SetLength(SLo, 0); SetLength(SHi, 0);
  SetLength(Ps, 1); Ps[0] := Rel0;
  SetLength(Rp, 0);
  RaLog(Ps, Rev, 0, 0, True, False, False, Rp, Ents);
  P := '/' + Rel0;
  If P = '/' Then P := '';
  Hi := Rev;
  Done := False;
  For K := 0 To High(Ents) Do
  Begin
    If Done Then Break;
    If Ents[K].Rev > Hi Then Continue;
    { ajout du chemin (ou d'un parent) dans cette revision ? }
    BestJ := -1;
    Best := '';
    For J := 0 To High(Ents[K].Paths) Do
      If (Ents[K].Paths[J].Action In ['A', 'R']) And
         ((Ents[K].Paths[J].Path = P) Or StartsWith(P, Ents[K].Paths[J].Path + '/')) And
         (Length(Ents[K].Paths[J].Path) > Length(Best)) Then
      Begin
        BestJ := J;
        Best := Ents[K].Paths[J].Path;
      End;
    If BestJ < 0 Then Continue;
    AddSeg(Ents[K].Rev);
    If (Ents[K].Paths[BestJ].CopyPath = '') Or (Ents[K].Paths[BestJ].CopyRev < 0) Then
    Begin
      Done := True;
      Break;
    End;
    P := Ents[K].Paths[BestJ].CopyPath + Copy(P, Length(Best) + 1, Length(P));
    Hi := Ents[K].Paths[BestJ].CopyRev;
  End;
  If Not Done Then AddSeg(0);
End;

{ les deux noeuds ont-ils un ancetre commun ? }
Function SharesAncestry(Const R1 : AnsiString; V1 : LongInt; Const R2 : AnsiString; V2 : LongInt) : Boolean;
Var SP1, SP2 : TStrArr; L1, H1, L2, H2 : TIntArr; K, J : LongInt;
Begin
  Result := True;
  HistSegs(R1, V1, SP1, L1, H1);
  HistSegs(R2, V2, SP2, L2, H2);
  For K := 0 To High(SP1) Do
    For J := 0 To High(SP2) Do
      If (SP1[K] = SP2[J]) And (L1[K] <= H2[J]) And (L2[J] <= H1[K]) Then Exit;
  Result := False;
End;

{ revision du plus jeune ancetre commun (-1 : aucun) ; YP recoit son chemin }
Function YcaRev(Const R1 : AnsiString; V1 : LongInt; Const R2 : AnsiString; V2 : LongInt; Var YP : AnsiString) : LongInt;
Var SP1, SP2 : TStrArr; L1, H1, L2, H2 : TIntArr; K, J, C : LongInt;
Begin
  Result := -1;
  YP := '';
  HistSegs(R1, V1, SP1, L1, H1);
  HistSegs(R2, V2, SP2, L2, H2);
  For K := 0 To High(SP1) Do
    For J := 0 To High(SP2) Do
      If (SP1[K] = SP2[J]) And (L1[K] <= H2[J]) And (L2[J] <= H1[K]) Then
      Begin
        C := H1[K];
        If H2[J] < C Then C := H2[J];
        If C > Result Then
        Begin
          Result := C;
          YP := Copy(SP1[K], 2, Length(SP1[K]));
        End;
      End;
End;

Procedure CmdSwitch;
Var T, U : TTarget; NewRev, K, R : LongInt; Path : AnsiString; Peg : TRevSpec;
Begin
  If OptRelocate Then
  Begin
    NeedArgs(2);
    If Length(Args) = 2 Then DoRelocate(Args[0], Args[1], '.') Else DoRelocate(Args[0], Args[1], Args[2]);
    Exit;
  End;
  NeedArgs(1);
  TooManyArgs(2);
  If Length(Args) = 2 Then Path := Args[1] Else Path := '.';
  MakeTarget(Args[0], False, U);
  If Not U.IsUrl Then
  Begin
    { chemin relatif a la racine : ^/branches/x }
    If StartsWith(Args[0], '^/') Then
    Begin
      MakeTarget(Path, True, T);
      MakeTarget(UrlJoin(WcRepos, Copy(Args[0], 3, Length(Args[0]))), False, U);
    End
    Else Fatal(205000, Fmt1(Tr('''%s'' does not appear to be a URL'), Args[0]));
  End;
  MakeTarget(Path, True, T);
  If PegSpec(U, Peg) And (OptRevCount = 0) Then
  Begin
    OptRev1 := Peg;
    OptRevCount := 1;
  End;
  RaOpen(U.Url);
  If RaRoot <> WcRepos Then
    Fatal(170000, Fmt2(Tr('''%s'' is not the same repository as ''%s'''), U2N(U.Url), U2N(WcRepos)));
  If Not OptIgnoreAncestry Then
  Begin
    K := WcFind(T.Rel);
    If (K >= 0) And WcNodes[K].HasBase Then
    Begin
      If OptRevCount > 0 Then R := RevOf(OptRev1, -1) Else R := RaLatest;
      If Not SharesAncestry(RaRel(U.Url), R, WcNodes[K].BPath, WcNodes[K].BRev) Then
      Begin
        ErrHead := Fmt1(Tr('Path ''%s'' does not share common version control ancestry with the requested switch location.  Use --ignore-ancestry to disable this check.'), T.Disp);
        Fatal(195012, Fmt2(Tr('''%s'' shares no common ancestry with ''%s'''), U2N(U.Url), T.AbsP));
      End;
    End;
  End;
  EdUpdateTarget(T, 'switch', U.Url, NewRev);
  If NewRev >= 0 Then
    If Not OptQuiet Then
    Begin
      If EdChanged Then WrLn(Fmt1(Tr('Updated to revision %s.'), IStr(NewRev)))
      Else WrLn(Fmt1(Tr('At revision %s.'), IStr(NewRev)));
    End;
  ConflictSummary(UpdTotalText, UpdTotalProp, UpdTotalTree);
End;

{ ---- status ---- }

Function XmlAttrLine(Const Name, Value : AnsiString) : AnsiString;
Begin
  Result := #10'   ' + Name + '="' + XmlEscape(Value) + '"';
End;

Procedure XmlHeader;
Begin
  WrLn('<?xml version="1.0" encoding="UTF-8"?>');
End;

Function StInteresting(Const S : TStat) : Boolean;
Begin
  Result := (S.C[1] <> ' ') Or (S.C[2] <> ' ') Or (S.C[3] <> ' ') Or (S.C[5] <> ' ') Or (S.C[6] <> ' ') Or
    (S.C[7] <> ' ') Or (S.Ood <> ' ');
  If (Not Result) And (S.Idx >= 0) Then Result := WcNodes[S.Idx].Changelist <> '';
End;

Var StTxtC, StPrpC, StTreeC : LongInt;

{ chemin P vu depuis le repertoire Base (avec des ..) }
Function RelFrom(Const Base, P : AnsiString) : AnsiString;
Var BA, PA : TStrArr; K, J : LongInt;
Begin
  If Base = '' Then SetLength(BA, 0) Else BA := SplitStr(Base, '/');
  If P = '' Then SetLength(PA, 0) Else PA := SplitStr(P, '/');
  K := 0;
  While (K < Length(BA)) And (K < Length(PA)) And (BA[K] = PA[K]) Do Inc(K);
  Result := '';
  For J := K To High(BA) Do
    If Result = '' Then Result := '..' Else Result := Result + DIRSEP + '..';
  For J := K To High(PA) Do
    If Result = '' Then Result := U2N(PA[J]) Else Result := Result + DIRSEP + U2N(PA[J]);
  If Result = '' Then Result := '.';
End;

Procedure StatusTarget(Const A : AnsiString);
Var T : TTarget; Sts : TStats; K, J, Depth, RDepth, Against, F, L, CK : LongInt; S : TStat; N : TNode;
    Line, WRev, CRev, Auth, Cl : AnsiString; Reps : TReports; Found : Boolean; Cls : TStrArr; Path : AnsiString;
  Procedure PrintOne(Const S : TStat);
  Var N2 : TNode;
  Begin
    If S.Idx >= 0 Then N2 := WcNodes[S.Idx] Else NodeInit(N2);
    If OptXml Then
    Begin
      Line := '<entry' + XmlAttrLine('path', U2N(DispOf(T, S.Path))) + '>';
      WrLn(Line);
      Line := '<wc-status';
      Line := Line + XmlAttrLine('item', S.Item);
      If S.Idx >= 0 Then
      Begin
        If N2.WCopied Or (NRev(N2) < 0) Then
        Begin
          If N2.WCopied Then Line := Line + XmlAttrLine('copied', 'true');
          If N2.HasBase And (N2.WOp <> OP_ADD) Then Line := Line + XmlAttrLine('revision', IStr(N2.BRev))
          Else If Not N2.WCopied Then Line := Line + XmlAttrLine('revision', '-1');
        End
        Else Line := Line + XmlAttrLine('revision', IStr(NRev(N2)));
        If S.C[5] = 'S' Then Line := Line + XmlAttrLine('switched', 'true');
        If S.C[7] = 'C' Then Line := Line + XmlAttrLine('tree-conflicted', 'true');
      End;
      Line := Line + XmlAttrLine('props', S.Props) + '>';
      WrLn(Line);
      If (S.Idx >= 0) And N2.HasBase And (N2.BCRev >= 0) And Not ((N2.WOp = OP_ADD) And Not N2.WCopied) Then
      Begin
        WrLn('<commit' + XmlAttrLine('revision', IStr(N2.BCRev)) + '>');
        If N2.BCAuthor <> '' Then WrLn('<author>' + XmlEscape(U2N(N2.BCAuthor)) + '</author>');
        If N2.BCDate <> '' Then WrLn('<date>' + N2.BCDate + '</date>');
        WrLn('</commit>');
      End;
      If N2.LockToken <> '' Then
      Begin
        WrLn('<lock>');
        WrLn('<token>' + XmlEscape(N2.LockToken) + '</token>');
        WrLn('<owner>' + XmlEscape(U2N(N2.LockOwner)) + '</owner>');
        If N2.LockComment <> '' Then WrLn('<comment>' + XmlEscape(U2N(N2.LockComment)) + '</comment>');
        WrLn('<created>' + N2.LockDate + '</created>');
        WrLn('</lock>');
      End;
      WrLn('</wc-status>');
      If S.Ood = '*' Then
        WrLn('<repos-status' + XmlAttrLine('item', S.ReposItem) + XmlAttrLine('props', 'none') + '>' + #10'</repos-status>');
      WrLn('</entry>');
      Exit;
    End;
    Line := S.C[1] + S.C[2] + S.C[3] + S.C[4] + S.C[5] + S.C[6] + S.C[7];
    If OptVerbose Or OptShowUpdates Then
    Begin
      If S.Idx < 0 Then
      Begin
        If S.Ood = '*' Then WRev := '' Else WRev := '';
        CRev := '';
        Auth := '';
      End
      Else
      Begin
        If N2.WCopied Or (NRev(N2) < 0) Then WRev := '-'
        Else WRev := IStr(NRev(N2));
        If N2.WCopied And (N2.BCRev >= 0) Then CRev := IStr(N2.BCRev)
        Else If (N2.WOp = OP_ADD) Or (N2.BCRev < 0) Then CRev := '? '
        Else CRev := IStr(N2.BCRev);
        If (N2.WOp = OP_ADD) Or (N2.BCAuthor = '') Then Auth := ' ?' Else Auth := U2N(N2.BCAuthor);
        If N2.WCopied And (N2.BCAuthor <> '') Then Auth := U2N(N2.BCAuthor);
      End;
      If OptVerbose Then
        WrLn(Line + ' ' + S.Ood + ' ' + PadLeft(WRev, 8) + ' ' + PadLeft(CRev, 8) + ' ' + PadRight(Auth, 12) + ' ' + DispOf(T, S.Path))
      Else
        WrLn(Line + ' ' + S.Ood + ' ' + PadLeft(WRev, 8) + '   ' + DispOf(T, S.Path));
    End
    Else WrLn(Line + ' ' + DispOf(T, S.Path));
    If S.Idx >= 0 Then
    Begin
      If N2.MovedFrom <> '' Then WrLn('        > ' + Fmt1(Tr('moved from %s'), RelFrom(T.Rel, N2.MovedFrom)));
      If N2.MovedTo <> '' Then WrLn('        > ' + Fmt1(Tr('moved to %s'), RelFrom(T.Rel, N2.MovedTo)));
    End;
    { comme svn : un seul genre de conflit compte par chemin }
    If S.C[1] = 'C' Then Inc(StTxtC)
    Else If S.C[2] = 'C' Then Inc(StPrpC)
    Else If S.C[7] = 'C' Then Inc(StTreeC);
  End;
Begin
  MakeTarget(A, False, T);
  If T.IsUrl Then Fatal(205000, Fmt1(Tr('''%s'' is not a local path'), A));
  If Not WcLoaded Or (FindWcRoot(T.AbsP) = '') Then
  Begin
    If PathExists(T.AbsP) Then
      Fatal(155007, Fmt1(Tr('''%s'' is not a working copy'), T.AbsP))
    Else
      Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
  End;
  K := WcFind(T.Rel);
  If OptXml Then WrLn('<target' + XmlAttrLine('path', T.Disp) + '>');
  If (K < 0) Then
  Begin
    { chemin non versionne }
    If PathExists(T.AbsP) Then
    Begin
      StInit(S);
      S.Path := T.Rel;
      If IsIgnored(RDir(T.Rel), N2U(BaseName(T.AbsP))) Then
      Begin
        S.C[1] := 'I';
        S.Item := 'ignored';
      End
      Else
      Begin
        S.C[1] := '?';
        S.Item := 'unversioned';
      End;
      If (S.C[1] = '?') Or OptNoIgnore Then PrintOne(S);
    End
    Else If Not OptXml Then
      Warn(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    If OptXml Then WrLn('</target>');
    Exit;
  End;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  CollectStatus(T.Rel, Depth, Not OptQuiet, Sts);
  Against := -1;
  { comme svn : le serveur ne descend pas plus bas que la profondeur de la copie }
  RDepth := OptDepth;
  If RDepth = DP_INFINITY Then RDepth := DP_UNKNOWN;
  If OptShowUpdates Then
  Begin
    N := WcNodes[WcFind(T.Rel)];
    If N.HasBase Then
    Begin
      If N.BKind = NK_DIR Then
      Begin
        RaOpen(NUrl(T.Rel));
        EdReset(EM_STATUS);
        EdAnchor := T.Rel;
        BuildReport(T.Rel, Reps, False);
        RaUpdate('status', NUrl(T.Rel), '', -1, RDepth, '', False, False, Reps);
      End
      Else
      Begin
        RaOpen(NUrl(RDir(T.Rel)));
        EdReset(EM_STATUS);
        EdAnchor := RDir(T.Rel);
        BuildReport(T.Rel, Reps, False);
        RaUpdate('status', NUrl(RDir(T.Rel)), RBase(T.Rel), -1, RDepth, '', False, False, Reps);
      End;
      Against := EdTargetRev;
      If Against < 0 Then Against := RaLatest;
      { un ajout ou une suppression rend le repertoire parent perime }
      CK := Length(DcPath);
      For J := 0 To CK - 1 Do
        If (DcAction[J + 1] = 'A') Or (DcAction[J + 1] = 'D') Then
        Begin
          Path := RDir(DcPath[J]);
          If (DcPath[J] <> '') And ((Path = T.Rel) Or RIsAncestor(T.Rel, Path)) And (IndexStr(DcPath, Path) < 0) Then
          Begin
            AddStr(DcPath, Path);
            DcAction := DcAction + 'M';
            SetLength(DcKind, Length(DcKind) + 1);
            DcKind[High(DcKind)] := NK_DIR;
          End;
        End;
      For J := 0 To High(DcPath) Do
      Begin
        Found := False;
        For F := 0 To High(Sts) Do
          If Sts[F].Path = DcPath[J] Then
          Begin
            Sts[F].Ood := '*';
            If DcAction[J + 1] = 'D' Then Sts[F].ReposItem := 'deleted'
            Else If DcAction[J + 1] = 'A' Then Sts[F].ReposItem := 'added'
            Else Sts[F].ReposItem := 'modified';
            Found := True;
          End;
        If Not Found Then
        Begin
          StInit(S);
          S.Path := DcPath[J];
          S.Ood := '*';
          S.Kind := DcKind[J];
          S.Item := 'none';
          If DcAction[J + 1] = 'A' Then S.ReposItem := 'added' Else S.ReposItem := 'modified';
          L := Length(Sts);
          SetLength(Sts, L + 1);
          Sts[L] := S;
        End;
      End;
    End;
  End;
  SortStats(Sts);
  { liste de modifications (changelists) a part }
  SetLength(Cls, 0);
  For J := 0 To High(Sts) Do
    If (Sts[J].Idx >= 0) And (WcNodes[Sts[J].Idx].Changelist <> '') Then AddUnique(Cls, WcNodes[Sts[J].Idx].Changelist);
  For J := 0 To High(Sts) Do
  Begin
    If (Sts[J].Idx >= 0) And (WcNodes[Sts[J].Idx].Changelist <> '') Then Continue;
    If (Length(OptChangelists) > 0) Then Continue;
    If OptQuiet And (Sts[J].Idx < 0) Then Continue;
    If OptVerbose Or StInteresting(Sts[J]) Then PrintOne(Sts[J]);
  End;
  For CK := 0 To High(Cls) Do
  Begin
    Cl := Cls[CK];
    If (Length(OptChangelists) > 0) And (IndexStr(OptChangelists, Cl) < 0) Then Continue;
    If OptXml Then WrLn('<changelist' + XmlAttrLine('name', U2N(Cl)) + '>')
    Else
    Begin
      WrLn('');
      WrLn(Fmt1(Tr('--- Changelist ''%s'':'), U2N(Cl)));
    End;
    For J := 0 To High(Sts) Do
      If (Sts[J].Idx >= 0) And (WcNodes[Sts[J].Idx].Changelist = Cl) Then PrintOne(Sts[J]);
    If OptXml Then WrLn('</changelist>');
  End;
  If OptXml Then
  Begin
    If Against >= 0 Then WrLn('<against' + XmlAttrLine('revision', IStr(Against)) + '/>');
    WrLn('</target>');
  End
  Else If Against >= 0 Then WrLn(Tr('Status against revision: ') + PadLeft(IStr(Against), 6));
  WcSave;
  S.Path := ''; N.Path := ''; F := 0; L := 0; K := 0;
End;

Procedure CmdStatus;
Var A : TStrArr; K : LongInt;
Begin
  A := TargetArgs;
  If OptXml Then
  Begin
    If Not OptIncremental Then XmlHeader;
    If Not OptIncremental Then WrLn('<status>');
  End;
  StTxtC := 0; StPrpC := 0; StTreeC := 0;
  For K := 0 To High(A) Do StatusTarget(A[K]);
  If OptXml And Not OptIncremental Then WrLn('</status>');
  If Not OptXml And Not OptQuiet Then ConflictSummary(StTxtC, StPrpC, StTreeC);
End;

{ ---- info ---- }

Function KindWord(K : LongInt) : AnsiString;
Begin
  Case K Of
    NK_FILE : Result := 'file';
    NK_DIR : Result := 'dir';
  Else
    Result := 'none';
  End;
End;

Function KindLabel(K : LongInt) : AnsiString;
Begin
  Case K Of
    NK_FILE : Result := Tr('file');
    NK_DIR : Result := Tr('directory');
  Else
    Result := Tr('none');
  End;
End;

{ date d'un fichier (FileStamp) en millisecondes Unix }
Function StampMs(T : Int64) : Int64;
Begin
{$IFDEF OS2PC}
  Result := (T - 11644473600) * 1000;
{$ELSE}
  Result := T * 1000;
{$ENDIF}
End;

Function RelUrl(Const Url, Root : AnsiString) : AnsiString;
Var S : AnsiString;
Begin
  S := UrlSkip(Root, Url);
  If S = #1 Then Result := Url
  Else If S = '' Then Result := '^/'
  Else Result := '^/' + UriEncode(S);
End;

Function LineCount(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := 1;
  For K := 1 To Length(S) Do
    If S[K] = #10 Then Inc(Result);
  If (S <> '') And (S[Length(S)] = #10) Then Dec(Result);
End;

Procedure InfoItem(Const Disp, Name, Url, Root, Uuid : AnsiString; Rev, Kind : LongInt; Const CAuthor : AnsiString;
  CRev : LongInt; Const CDate : AnsiString; K : LongInt; Const Lk : TLock; HasLock : Boolean);
Var N : TNode; S, Sha : AnsiString; Ok : Boolean; Sz, Mt : Int64;
  Procedure ShowItem;
  Begin
    S := '';
    If OptShowItem = 'kind' Then S := KindWord(Kind)
    Else If OptShowItem = 'url' Then S := U2N(Url)
    Else If OptShowItem = 'relative-url' Then S := U2N(RelUrl(Url, Root))
    Else If OptShowItem = 'repos-root-url' Then S := U2N(Root)
    Else If OptShowItem = 'repos-uuid' Then S := Uuid
    Else If OptShowItem = 'repos-size' Then S := ''
    Else If OptShowItem = 'revision' Then
    Begin
      If Rev >= 0 Then S := IStr(Rev);
    End
    Else If OptShowItem = 'last-changed-revision' Then
    Begin
      If CRev >= 0 Then S := IStr(CRev);
    End
    Else If OptShowItem = 'last-changed-date' Then S := CDate
    Else If OptShowItem = 'last-changed-author' Then S := U2N(CAuthor)
    Else If OptShowItem = 'wc-root' Then
    Begin
      If K >= 0 Then S := WcRoot;
    End
    Else If OptShowItem = 'schedule' Then
    Begin
      S := 'normal';
      If K >= 0 Then
        Case WcNodes[K].WOp Of
          OP_ADD : S := 'add';
          OP_DELETE : S := 'delete';
          OP_REPLACE : S := 'replace';
        End;
    End
    Else If OptShowItem = 'depth' Then
    Begin
      If (K >= 0) And (Kind = NK_DIR) Then S := DepthName(WcNodes[K].Depth) Else If Kind = NK_DIR Then S := 'infinity';
    End
    Else If OptShowItem = 'changelist' Then
    Begin
      If K >= 0 Then S := U2N(WcNodes[K].Changelist);
    End
    Else Fatal(205000, Fmt1(Tr('''%s'' is not a valid value for --show-item'), OptShowItem));
    If OptNoNewline Then Wr(S) Else WrLn(S);
  End;
Begin
  If OptShowItem <> '' Then
  Begin
    ShowItem;
    Exit;
  End;
  If K >= 0 Then N := WcNodes[K] Else NodeInit(N);
  If OptXml Then
  Begin
    WrLn('<entry' + XmlAttrLine('path', U2N(Disp)) + XmlAttrLine('revision', IStr(Rev)) + XmlAttrLine('kind', KindWord(Kind)) + '>');
    WrLn('<url>' + XmlEscape(U2N(Url)) + '</url>');
    WrLn('<relative-url>' + XmlEscape(U2N(RelUrl(Url, Root))) + '</relative-url>');
    WrLn('<repository>');
    WrLn('<root>' + XmlEscape(U2N(Root)) + '</root>');
    WrLn('<uuid>' + Uuid + '</uuid>');
    WrLn('</repository>');
    If K >= 0 Then
    Begin
      WrLn('<wc-info>');
      WrLn('<wcroot-abspath>' + XmlEscape(ToSlash(WcRoot)) + '</wcroot-abspath>');
      Case N.WOp Of
        OP_ADD : S := 'add';
        OP_DELETE : S := 'delete';
        OP_REPLACE : S := 'replace';
      Else
        S := 'normal';
      End;
      WrLn('<schedule>' + S + '</schedule>');
      WrLn('<depth>' + DepthName(N.Depth) + '</depth>');
      If N.WCopied And N.WOpRoot Then
      Begin
        WrLn('<copy-from-url>' + XmlEscape(U2N(UrlJoin(WcRepos, N.CopyPath))) + '</copy-from-url>');
        WrLn('<copy-from-rev>' + IStr(N.CopyRev) + '</copy-from-rev>');
      End;
      If (Kind = NK_FILE) And (NPristineMd5(N) <> '') Then
        WrLn('<checksum>' + HexStr(Sha1Of(PristineRead(NPristineMd5(N)))) + '</checksum>');
      WrLn('</wc-info>');
    End;
    If CRev >= 0 Then
    Begin
      WrLn('<commit' + XmlAttrLine('revision', IStr(CRev)) + '>');
      If CAuthor <> '' Then WrLn('<author>' + XmlEscape(U2N(CAuthor)) + '</author>');
      If CDate <> '' Then WrLn('<date>' + CDate + '</date>');
      WrLn('</commit>');
    End;
    If HasLock Then
    Begin
      WrLn('<lock>');
      WrLn('<token>' + Lk.Token + '</token>');
      WrLn('<owner>' + XmlEscape(U2N(Lk.Owner)) + '</owner>');
      If Lk.Comment <> '' Then WrLn('<comment>' + XmlEscape(U2N(Lk.Comment)) + '</comment>');
      WrLn('<created>' + Lk.Created + '</created>');
      WrLn('</lock>');
    End;
    WrLn('</entry>');
    Exit;
  End;
  WrLn(Fmt1(Tr('Path: %s'), U2N(Disp)));
  If Kind = NK_FILE Then WrLn(Fmt1(Tr('Name: %s'), U2N(Name)));
  If K >= 0 Then WrLn(Fmt1(Tr('Working Copy Root Path: %s'), WcRoot));
  WrLn(Fmt1(Tr('URL: %s'), U2N(Url)));
  WrLn(Fmt1(Tr('Relative URL: %s'), U2N(RelUrl(Url, Root))));
  WrLn(Fmt1(Tr('Repository Root: %s'), U2N(Root)));
  WrLn(Fmt1(Tr('Repository UUID: %s'), Uuid));
  If Rev >= 0 Then WrLn(Fmt1(Tr('Revision: %s'), IStr(Rev)));
  If Kind = NK_FILE Then WrLn(Tr('Node Kind: file'))
  Else If Kind = NK_DIR Then WrLn(Tr('Node Kind: directory'))
  Else WrLn(Tr('Node Kind: none'));
  If K >= 0 Then
  Begin
    Case N.WOp Of
      OP_ADD : WrLn(Tr('Schedule: add'));
      OP_DELETE : WrLn(Tr('Schedule: delete'));
      OP_REPLACE : WrLn(Tr('Schedule: replace'));
    Else
      WrLn(Tr('Schedule: normal'));
    End;
    If N.WCopied And N.WOpRoot Then
    Begin
      WrLn(Fmt1(Tr('Copied From URL: %s'), U2N(UrlJoin(WcRepos, N.CopyPath))));
      WrLn(Fmt1(Tr('Copied From Rev: %s'), IStr(N.CopyRev)));
    End;
    If (Kind = NK_DIR) And (N.Depth <> DP_INFINITY) And (N.Depth <> DP_UNKNOWN) Then
    Begin
      If N.Depth = DP_EMPTY Then WrLn(Tr('Depth: empty'))
      Else If N.Depth = DP_FILES Then WrLn(Tr('Depth: files'))
      Else If N.Depth = DP_IMMEDIATES Then WrLn(Tr('Depth: immediates'));
    End;
  End;
  If CAuthor <> '' Then WrLn(Fmt1(Tr('Last Changed Author: %s'), U2N(CAuthor)));
  If CRev >= 0 Then WrLn(Fmt1(Tr('Last Changed Rev: %s'), IStr(CRev)));
  If CDate <> '' Then WrLn(Fmt1(Tr('Last Changed Date: %s'), HumanDate(CDate)));
  If (K >= 0) And (Kind = NK_FILE) Then
  Begin
    If FileStamp(WcLocal(N.Path), Sz, Mt) And (N.TSize >= 0) And StampPlausible(N.TMTime) Then
      WrLn(Fmt1(Tr('Text Last Updated: %s'), HumanDate(IsoDate(StampMs(N.TMTime)))));
    If NPristineMd5(N) <> '' Then
    Begin
      Sha := HexStr(Sha1Of(PristineRead(NPristineMd5(N))));
      WrLn(Fmt1(Tr('Checksum: %s'), Sha));
    End;
  End;
  If (K >= 0) And (N.Changelist <> '') Then WrLn(Fmt1(Tr('Changelist: %s'), U2N(N.Changelist)));
  If HasLock Then
  Begin
    WrLn(Fmt1(Tr('Lock Token: %s'), Lk.Token));
    WrLn(Fmt1(Tr('Lock Owner: %s'), U2N(Lk.Owner)));
    WrLn(Fmt1(Tr('Lock Created: %s'), HumanDate(Lk.Created)));
    If Lk.Comment <> '' Then
    Begin
      If LineCount(Lk.Comment) = 1 Then WrLn(Fmt1(Tr('Lock Comment (%s line):'), '1'))
      Else WrLn(Fmt1(Tr('Lock Comment (%s lines):'), IStr(LineCount(Lk.Comment))));
      WrLn(U2N(Lk.Comment));
    End;
  End;
  If (K >= 0) And ((N.CfOld <> '') Or (N.CfWrk <> '') Or (N.CfNew <> '')) Then
  Begin
    If N.CfOld <> '' Then WrLn(Fmt1(Tr('Conflict Previous Base File: %s'), U2N(DispOf(EdDisp, N.CfOld))));
    If N.CfWrk <> '' Then WrLn(Fmt1(Tr('Conflict Previous Working File: %s'), U2N(DispOf(EdDisp, N.CfWrk))));
    If N.CfNew <> '' Then WrLn(Fmt1(Tr('Conflict Current Base File: %s'), U2N(DispOf(EdDisp, N.CfNew))));
  End;
  If (K >= 0) And (N.PropRej <> '') Then
    WrLn(Fmt1(Tr('Conflict Properties File: %s'), U2N(DispOf(EdDisp, N.PropRej))));
  If (K >= 0) And (N.TreeCf <> '') Then
    WrLn(Fmt1(Tr('Tree conflict: %s'), N.TreeCf));
  If (K >= 0) And Not Ok Then ;
  WrLn('');
End;

Procedure InfoTarget(Const A : AnsiString);
Var T : TTarget; K, F, L, J, Rev, Kind : LongInt; D : TDirent; Rel, Url, Disp : AnsiString; Lk : TLock; Lks : TLocks;
    Peg : TRevSpec; N : TNode; Ents : TDirents; Pr : TProps; FRev, Depth : LongInt;
  Procedure ShowNode(J : LongInt);
  Var Lk2 : TLock; HL : Boolean; Rv : LongInt;
  Begin
    N := WcNodes[J];
    HL := N.LockToken <> '';
    Lk2.Token := N.LockToken; Lk2.Owner := N.LockOwner; Lk2.Comment := N.LockComment; Lk2.Created := N.LockDate;
    Lk2.Path := ''; Lk2.Expires := '';
    Rv := NRev(N);
    If (N.WOp = OP_ADD) And Not N.HasBase And Not N.WCopied Then Rv := -1;
    If (N.WOp = OP_ADD) And Not N.WCopied Then
      InfoItem(DispOf(T, N.Path), RBase(N.Path), NUrl(N.Path), WcRepos, WcUuid, Rv, NKind(N), '', -1, '', J, Lk2, HL)
    Else
      InfoItem(DispOf(T, N.Path), RBase(N.Path), NUrl(N.Path), WcRepos, WcUuid, Rv, NKind(N), N.BCAuthor, N.BCRev, N.BCDate, J, Lk2, HL);
  End;
Begin
  MakeTarget(A, False, T);
  EdDisp := T;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_EMPTY;
  If T.IsUrl Or (OptRevCount > 0) Or (T.Peg <> '') Then
  Begin
    If T.IsUrl Then Url := T.Url
    Else
    Begin
      K := WcFind(T.Rel);
      If K < 0 Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
      Url := NUrl(T.Rel);
    End;
    RaOpen(Url);
    Rel := RaRel(Url);
    If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
    Else If PegSpec(T, Peg) Then Rev := RevOf(Peg, -1)
    Else Rev := RaLatest;
    If Not RaStat(Rel, Rev, D) Then
      Fatal(160013, Fmt2(Tr('''%s'' non-existent in revision %s'), U2N(Url), IStr(Rev)));
    SetLength(Lks, 0);
    RaGetLocks(Rel, DP_EMPTY, Lks);
    If Rel = '' Then Disp := UrlBaseName(RaRoot) Else Disp := RBase(Rel);
    Disp := UrlDecode(Disp);
    If Length(Lks) > 0 Then Lk := Lks[0];
    InfoItem(Disp, Disp, Url, RaRoot, RaUuid, Rev, D.Kind, D.CAuthor, D.CRev, D.CDate, -1, Lk, Length(Lks) > 0);
    If (D.Kind = NK_DIR) And (Depth <> DP_EMPTY) Then
    Begin
      SetLength(Ents, 0);
      RaGetDir(Rel, Rev, False, Ents, Pr, FRev);
      For J := 0 To High(Ents) Do
        If (Depth >= DP_IMMEDIATES) Or (Ents[J].Kind = NK_FILE) Then
          InfoItem(Ents[J].Name, Ents[J].Name, UrlJoin(RaRoot, RJoin(Rel, Ents[J].Name)), RaRoot, RaUuid, Rev,
            Ents[J].Kind, Ents[J].CAuthor, Ents[J].CRev, Ents[J].CDate, -1, Lk, False);
    End;
    Exit;
  End;
  If Not WcLoaded Or (FindWcRoot(T.AbsP) = '') Then
    Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
  K := WcFind(T.Rel);
  If (K < 0) Or ((WcNodes[K].WOp = OP_NONE) And (Not WcNodes[K].HasBase Or (WcNodes[K].BPresence <> PR_NORMAL)) And (WcNodes[K].TreeCf = '')) Then
  Begin
    ErrLn(Tr('svn: warning: ') + 'W155010: ' + Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    WrLn('');
    ExitCodeVal := 1;
    ErrPush(200009, Tr('Could not display info for all targets because some targets don''t exist'));
    Exit;
  End;
  ShowNode(K);
  If (NKind(WcNodes[K]) = NK_DIR) And (Depth <> DP_EMPTY) Then
  Begin
    WcRange(T.Rel, F, L);
    For J := F + 1 To L - 1 Do
      If WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) And (NExists(WcNodes[J]) Or (WcNodes[J].WOp = OP_DELETE)) Then
        ShowNode(J);
  End;
  Kind := 0; Rev := 0;
End;

Procedure CmdInfo;
Var A : TStrArr; K : LongInt;
Begin
  A := TargetArgs;
  If OptXml Then
  Begin
    If Not OptIncremental Then XmlHeader;
    If Not OptIncremental Then WrLn('<info>');
  End;
  For K := 0 To High(A) Do InfoTarget(A[K]);
  If OptXml And Not OptIncremental Then WrLn('</info>');
  If Length(ErrChain) > 0 Then FatalChain;
End;

{ ---- cleanup et upgrade ---- }

Procedure CmdCleanup;
Var A, Names : TStrArr; K, I, F, L, J : LongInt; T : TTarget; Kinds : TIntArr; Sts : TStats;
Begin
  A := TargetArgs;
  NoUrls(A);
  For K := 0 To High(A) Do
  Begin
    MakeTarget(A[K], True, T);
    { fichiers temporaires }
    If ListDir(WcAdm('tmp'), Names, Kinds) Then
      For I := 0 To High(Names) Do
        If Kinds[I] = 2 Then RemoveTree(PathJoin(WcAdm('tmp'), Names[I]))
        Else RemoveFile(PathJoin(WcAdm('tmp'), Names[I]));
    RemoveFile(WcAdm('entries.tmp'));
    { horodatages : relire les fichiers inchanges }
    WcRange(T.Rel, F, L);
    For J := F To L - 1 Do
      If NKind(WcNodes[J]) = NK_FILE Then
      Begin
        WcNodes[J].TSize := -1;
        NTextModified(WcNodes[J]);
      End;
    If OptRemoveUnversioned Or OptRemoveIgnored Then
    Begin
      OptNoIgnore := True;
      CollectStatus(T.Rel, DP_INFINITY, True, Sts);
      For J := High(Sts) DownTo 0 Do
        If ((Sts[J].C[1] = '?') And OptRemoveUnversioned) Or ((Sts[J].C[1] = 'I') And OptRemoveIgnored) Then
        Begin
          If Not OptQuiet Then WrLn('D         ' + DispOf(T, Sts[J].Path));
          If Sts[J].Kind = NK_DIR Then RemoveTree(WcLocal(Sts[J].Path)) Else RemoveFile(WcLocal(Sts[J].Path));
        End;
    End;
    WcSave;
  End;
End;

Procedure CmdUpgrade;
Var A : TStrArr; K : LongInt; T : TTarget;
Begin
  A := TargetArgs;
  For K := 0 To High(A) Do
  Begin
    If FileExists(PathJoin(PathJoin(AbsPath(A[K]), WCDIR), 'wc.db')) Then
      Fatal(155021, Fmt1(Tr('Working copy ''%s'' was created by the original Subversion client; check it out again with Zero SVN'), AbsPath(A[K])));
    MakeTarget(A[K], True, T);
  End;
End;

{ ---- export ---- }

Procedure CmdExport;
Var T : TTarget; Dest, Rel, AbsD : AnsiString; Rev, K, F, L, J, Depth : LongInt; Peg : TRevSpec; Reps : TReports;
    Txt, Md5 : AnsiString; Pr : TProps; FRev : LongInt; N : TNode; Ok : Boolean;
Begin
  NeedArgs(1);
  TooManyArgs(2);
  MakeTarget(Args[0], False, T);
  If Length(Args) = 2 Then Dest := Args[1]
  Else If T.IsUrl Then Dest := U2N(UrlDecode(UrlBaseName(T.Url)))
  Else Dest := BaseName(T.AbsP);
  AbsD := AbsPath(Dest);
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  EdNative := OptNativeEol <> '';
  If T.IsUrl Or (OptRevCount > 0) Then
  Begin
    If Not T.IsUrl Then T.Url := NUrl(T.Rel);
    RaOpen(T.Url);
    Rel := RaRel(T.Url);
    Rev := -1;
    If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
    Else If PegSpec(T, Peg) Then Rev := RevOf(Peg, -1);
    If Rev < 0 Then Rev := RaLatest;
    K := RaCheckPath(Rel, Rev);
    If K = NK_NONE Then
      Fatal(170000, Fmt1(Tr('URL ''%s'' doesn''t exist'), U2N(T.Url)));
    If K = NK_FILE Then
    Begin
      If DirExists(AbsD) Then AbsD := PathJoin(AbsD, U2N(UrlDecode(UrlBaseName(T.Url))));
      RaGetFile(Rel, Rev, True, True, Txt, Pr, FRev, Md5);
      TrUrl := T.Url;
      TrRev := StrToIntDef(PropVal(Pr, 'svn:entry:committed-rev'), -1);
      TrDate := PropVal(Pr, 'svn:entry:committed-date');
      TrAuthor := PropVal(Pr, 'svn:entry:last-author');
      If OptIgnoreExternals Then ;
      If Not FileWrite(AbsD, ToWorking(Txt, Pr)) Then
        Fatal(155004, Fmt1(Tr('Can''t open file ''%s'''), AbsD));
      If Not OptQuiet Then
      Begin
        WrLn('A    ' + DispPath(Dest));
        WrLn(Fmt1(Tr('Export complete.'), ''));
      End;
      Exit;
    End;
    If DirExists(AbsD) And Not OptForce Then
      Fatal(155000, Fmt1(Tr('Destination directory exists; please remove the directory or use --force to overwrite'), ''));
    MakeDirs(AbsD);
    EdReset(EM_EXPORT);
    EdExportDir := AbsD;
    EdAnchor := '';
    EdAnchorRepos := Rel;
    EdDisp.Rel := '';
    EdDisp.Disp := DispPath(Dest);
    EdIgnoreKeywords := False;
    SetLength(Reps, 0);
    RepAdd(Reps, 0, '', Rev, Depth, True, '', '');
    RaUpdate('update', T.Url, '', Rev, Depth, '', False, True, Reps);
    EdFlushDeferred;
    If EdTargetRev < 0 Then EdTargetRev := Rev;
    If Not OptQuiet Then WrLn(Fmt1(Tr('Exported revision %s.'), IStr(EdTargetRev)));
    Exit;
  End;
  { exportation de la copie de travail (fichiers de travail) }
  If WcFind(T.Rel) < 0 Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
  If DirExists(AbsD) And Not OptForce Then
    Fatal(155000, Fmt1(Tr('Destination directory exists; please remove the directory or use --force to overwrite'), ''));
  MakeDirs(AbsD);
  WcRange(T.Rel, F, L);
  For J := F To L - 1 Do
  Begin
    N := WcNodes[J];
    If Not NExists(N) Then Continue;
    If Not WithinDepth(T.Rel, N.Path, NKind(N), Depth) Then Continue;
    If N.Path = T.Rel Then
    Begin
      If NKind(N) = NK_FILE Then
      Begin
        CopyFile(WcLocal(N.Path), AbsD);
        If Not OptQuiet Then WrLn('A    ' + DispPath(Dest));
      End;
      Continue;
    End;
    Rel := RSkip(T.Rel, N.Path);
    If NKind(N) = NK_DIR Then MakeDirs(PathJoin(AbsD, U2N(ReplaceChar(Rel, '/', DIRSEP))))
    Else
    Begin
      Ok := FileRead(WcLocal(N.Path), Txt);
      If Ok Then FileWrite(PathJoin(AbsD, U2N(ReplaceChar(Rel, '/', DIRSEP))), Txt);
    End;
    If Not OptQuiet Then WrLn('A    ' + DispPath(PathJoin(Dest, U2N(ReplaceChar(Rel, '/', DIRSEP)))));
  End;
  If Not OptQuiet Then WrLn(Tr('Export complete.'));
End;

{ ==================================================================== }
{ 14d : commit, import, add, delete, copy, move, mkdir, revert,          }
{       resolve, changelist, lock, unlock                               }
{ ==================================================================== }

{ chemin affiche relatif au repertoire courant }
Function CwdDisp(Const Rel : AnsiString) : AnsiString;
Var C, L : AnsiString;
Begin
  C := GetCwd;
  L := WcLocal(Rel);
  If L = C Then Result := '.'
  Else If StartsWith(L, C + DIRSEP) Then Result := Copy(L, Length(C) + 2, Length(L))
  Else If (Length(C) > 0) And (C[Length(C)] = DIRSEP) And StartsWith(L, C) Then Result := Copy(L, Length(C) + 1, Length(L))
  Else Result := L;
End;

{ ---- message de journal ---- }

Function FindEditor : AnsiString;
Begin
  Result := OptEditorCmd;
  If Result = '' Then Result := GetEnvVar('SVN_EDITOR');
  If Result = '' Then Result := CfgFileGet('config', 'helpers', 'editor-cmd');
  If Result = '' Then Result := GetEnvVar('VISUAL');
  If Result = '' Then Result := GetEnvVar('EDITOR');
End;

Const
  LOG_MARK = '--This line, and those below, will be ignored--';

{ message de la validation : -m, -F ou editeur ; Lines : liste des
  elements pour le modele }
Function GetLogMessage(Const Lines : TStrArr; Var Msg : AnsiString) : Boolean;
Var Ed, Tmp, T, Mark : AnsiString; K : LongInt;
Begin
  Result := True;
  If OptMsgGiven Then
  Begin
    Msg := OptMsg;
    Exit;
  End;
  If OptFile <> '' Then
  Begin
    If Not FileRead(OptFile, Msg) Then
      Fatal(2, Fmt1(Tr('Can''t open file ''%s'''), OptFile));
    If Not IsUtf8(Msg) Then Msg := N2U(Msg);
    Exit;
  End;
  Ed := FindEditor;
  If (Ed = '') Or OptNonInteractive Then
  Begin
    ErrPush(205007, Tr('Could not use external editor to fetch log message; consider setting the $SVN_EDITOR environment variable or using the --message (-m) or --file (-F) options'));
    If Ed = '' Then
      ErrPush(205007, Tr('None of the environment variables SVN_EDITOR, VISUAL or EDITOR are set, and no ''editor-cmd'' run-time configuration option was found'));
    FatalChain;
  End;
  Tmp := PathJoin(GetCwd, 'svn-commit.tmp');
  K := 2;
  While FileExists(Tmp) Do
  Begin
    Tmp := PathJoin(GetCwd, 'svn-commit.' + IStr(K) + '.tmp');
    Inc(K);
  End;
  Mark := Tr(LOG_MARK);
  T := NATIVE_EOL + Mark + NATIVE_EOL + NATIVE_EOL;
  For K := 0 To High(Lines) Do T := T + Lines[K] + NATIVE_EOL;
  FileWrite(Tmp, T);
  If RunShell('', Ed + ' ' + QuoteArg(Tmp), '') <> 0 Then
  Begin
    RemoveFile(Tmp);
    Fatal(205007, Fmt1(Tr('system(''%s'') returned %s'), Ed + ' ' + Tmp));
  End;
  FileRead(Tmp, T);
  RemoveFile(Tmp);
  K := Pos(Mark, T);
  If K > 0 Then T := Copy(T, 1, K - 1);
  T := ReplaceAll(T, #13#10, #10);
  Msg := N2U(T);
  If TrimS(ReplaceChar(Msg, #10, ' ')) = '' Then
  Begin
    { message vide : svn demande quoi faire }
    Wr(Tr('Log message unchanged or not specified') + #10 + Tr('(a)bort, (c)ontinue, (e)dit:') + #10);
    FlushOut;
    If ReadStdLine(T) And (LowerS(TrimS(T)) = 'c') Then
    Begin
      Msg := '';
      Exit;
    End;
    Result := False;
  End;
  { svn retire les lignes vides de fin et garde une seule fin de ligne }
  While (Length(Msg) > 0) And (Msg[Length(Msg)] In [#10, ' ', #9]) Do SetLength(Msg, Length(Msg) - 1);
End;

{ ---- validation ---- }

Var
  CiIdx : TIntArr;              { noeud de chaque element }
  CiNotes : TStrArr;            { lignes "Sending ..." a afficher }
  CiTexts : LongInt;            { nombre de textes transmis }

Procedure PropDiffItem(Const Old, New_ : TProps; Var C : TCommitItem);
Var K : LongInt;
Begin
  For K := 0 To High(New_) Do
    If Not PropHas(Old, New_[K].Name) Or (PropVal(Old, New_[K].Name) <> New_[K].Value) Then
      CiProp(C, New_[K].Name, New_[K].Value, False);
  For K := 0 To High(Old) Do
    If Not PropHas(New_, Old[K].Name) Then CiProp(C, Old[K].Name, '', True);
End;

Procedure AddItem(Var Items : TCommitItems; Const C : TCommitItem; Idx : LongInt);
Var N, K : LongInt;
Begin
  For K := 0 To High(Items) Do
    If Items[K].Path = C.Path Then Exit;
  N := Length(Items);
  SetLength(Items, N + 1);
  Items[N] := C;
  SetLength(CiIdx, N + 1);
  CiIdx[N] := Idx;
End;

{ elements a valider sous la cible }
Procedure CollectCommit(Const TRel : AnsiString; Depth : LongInt; Var Items : TCommitItems;
  Var LockPaths, LockToks : TStrArr);
Var F, L, J, PK : LongInt; N : TNode; C : TCommitItem; Txt : AnsiString; Ok, TM, PM : Boolean; Pr : TProps;
Begin
  WcRange(TRel, F, L);
  For J := F To L - 1 Do
  Begin
    N := WcNodes[J];
    If Not WithinDepth(TRel, N.Path, NKind(N), Depth) Then Continue;
    If (Length(OptChangelists) > 0) And (IndexStr(OptChangelists, N.Changelist) < 0) Then Continue;
    If NHasConflict(N) Then
    Begin
      ErrHead := Tr('Commit failed (details follow):');
      Fatal(155015, Fmt1(Tr('Aborting commit: ''%s'' remains in conflict'), WcLocal(N.Path)));
    End;
    If (N.LockToken <> '') And N.HasBase Then
    Begin
      AddStr(LockPaths, N.BPath);
      AddStr(LockToks, N.LockToken);
    End;
    CiInit(C);
    C.WcPath := CwdDisp(N.Path);
    C.Kind := NKind(N);
    C.LockToken := N.LockToken;
    If N.WOp = OP_DELETE Then
    Begin
      PK := WcFind(RDir(N.Path));
      If (N.Path <> '') And (PK >= 0) And (WcNodes[PK].WOp = OP_DELETE) Then Continue;
      C.Action := 'D';
      C.Kind := N.BKind;
      C.Path := N.BPath;
      C.BaseRev := N.BRev;
      AddItem(Items, C, J);
      Continue;
    End;
    If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then
    Begin
      C.Path := NReposPath(N.Path);
      If N.WCopied And Not N.WOpRoot Then
      Begin
        TM := (NKind(N) = NK_FILE) And NTextModified(WcNodes[J]);
        PM := NPropsModified(N);
        If Not TM And Not PM Then Continue;
        C.Action := 'M';
        C.BaseRev := N.CopyRev;
      End
      Else
      Begin
        If N.WOp = OP_REPLACE Then C.Action := 'R' Else C.Action := 'A';
        C.BaseRev := N.BRev;
        If N.WCopied Then
        Begin
          C.CopyPath := N.CopyPath;
          C.CopyRev := N.CopyRev;
        End;
        TM := (NKind(N) = NK_FILE) And (Not N.WCopied Or NTextModified(WcNodes[J]));
        PM := True;
      End;
      If (NKind(N) = NK_FILE) And Not FileExists(WcLocal(N.Path)) Then
      Begin
        ErrHead := Tr('Commit failed (details follow):');
        Fatal(155010, Fmt1(Tr('''%s'' is scheduled for addition, but is missing'), WcLocal(N.Path)));
      End;
      If PM Then
      Begin
        If N.WCopied Then Pr := PropsCopy(N.WProps) Else SetLength(Pr, 0);
        PropDiffItem(Pr, NActualProps(N), C);
      End;
      If TM Then
      Begin
        Txt := WorkingRepoText(WcNodes[J], Ok);
        C.TextMod := True;
        C.Text := StrClone(Txt);
        C.ResMd5 := Md5Hex(Txt);
        If N.WCopied Then C.BaseMd5 := N.WMd5;
      End;
      AddItem(Items, C, J);
      Continue;
    End;
    If Not N.HasBase Or (N.BPresence <> PR_NORMAL) Then Continue;
    TM := (N.BKind = NK_FILE) And FileExists(WcLocal(N.Path)) And NTextModified(WcNodes[J]);
    PM := NPropsModified(N);
    If Not TM And Not PM Then Continue;
    C.Action := 'M';
    C.Path := N.BPath;
    C.BaseRev := N.BRev;
    If PM Then PropDiffItem(N.BProps, NActualProps(N), C);
    If TM Then
    Begin
      Txt := WorkingRepoText(WcNodes[J], Ok);
      C.TextMod := True;
      C.Text := StrClone(Txt);
      C.ResMd5 := Md5Hex(Txt);
      C.BaseMd5 := N.BMd5;
    End;
    AddItem(Items, C, J);
  End;
End;

{ notification d'un element de validation }
Procedure CommitNotify(Const C : TCommitItem; Const Props : TProps);
Var S : AnsiString;
Begin
  Case C.Action Of
    'D' : S := Fmt1(Tr('Deleting       %s'), C.WcPath);
    'R' : S := Fmt1(Tr('Replacing      %s'), C.WcPath);
    'A' :
      Begin
        If (C.Kind = NK_FILE) And MimeIsBinary(Props) Then S := Fmt1(Tr('Adding  (bin)  %s'), C.WcPath)
        Else S := Fmt1(Tr('Adding         %s'), C.WcPath);
      End;
  Else
    S := Fmt1(Tr('Sending        %s'), C.WcPath);
  End;
  AddStr(CiNotes, S);
End;

Var CiNoTransmit : Boolean;

Procedure CommitStarted;
Var K : LongInt;
Begin
  If OptQuiet Then Exit;
  For K := 0 To High(CiNotes) Do WrLn(CiNotes[K]);
  If (CiTexts > 0) And Not CiNoTransmit Then
  Begin
    Wr(Tr('Transmitting file data '));
    Wr(RepStr('.', CiTexts));
    WrLn(Tr('done'));
  End;
  WrLn(Tr('Committing transaction...'));
  FlushOut;
End;

{ envoie la validation ; rend la nouvelle revision }
Procedure SendCommit(Const Msg : AnsiString; Var Items : TCommitItems; Const LockPaths, LockToks : TStrArr;
  Var NewRev : LongInt; Var NDate, NAuthor : AnsiString);
Var K, Nt : LongInt; Rp : TProps; PostErr : AnsiString;
Begin
  Nt := 0;
  For K := 0 To High(Items) Do
    If Items[K].TextMod Then Inc(Nt);
  CiTexts := Nt;
  SetLength(Rp, 0);
  ErrHead := Tr('Commit failed (details follow):');
  RaCommit(Msg, Rp, Items, LockPaths, LockToks, OptNoUnlock, NewRev, NDate, NAuthor, PostErr);
  ErrHead := '';
  If Not OptQuiet Then WrLn(Fmt1(Tr('Committed revision %s.'), IStr(NewRev)));
  If PostErr <> '' Then
  Begin
    ErrLn('');
    Warn(165001, Tr('post-commit hook failed') + ': ' + PostErr);
  End;
End;

{ met a jour la copie apres la validation }
Procedure PostCommit(Const Items : TCommitItems; NewRev : LongInt; Const NDate, NAuthor : AnsiString);
Var K, J, F, L, Idx : LongInt; N : TNode; Paths : TStrArr; Root : Boolean;
Begin
  SetLength(Paths, Length(Items));
  For K := 0 To High(Items) Do Paths[K] := WcNodes[CiIdx[K]].Path;
  For K := 0 To High(Items) Do
  Begin
    Idx := WcFind(Paths[K]);
    If Idx < 0 Then Continue;
    If Items[K].Action = 'D' Then
    Begin
      WcDelTree(Paths[K]);
      Continue;
    End;
    WcRange(Paths[K], F, L);
    For J := F To L - 1 Do
    Begin
      N := WcNodes[J];
      Root := J = F;
      If Not Root Then
      Begin
        { seulement les enfants d'un ajout avec historique non valides a part }
        If Not ((Items[K].Action = 'A') Or (Items[K].Action = 'R')) Then Continue;
        If Not (N.WCopied And Not N.WOpRoot) Then Continue;
        If IndexStr(Paths, N.Path) >= 0 Then Continue;
      End;
      If N.WOp = OP_DELETE Then
      Begin
        Continue;
      End;
      If (N.WCopied And Not Root) Then
      Begin
        N.BCRev := N.CopyRev;
        N.BMd5 := N.WMd5;
        N.BProps := PropsCopy(N.WProps);
        If N.HasAProps Then N.BProps := PropsCopy(N.AProps);
      End
      Else
      Begin
        N.BCRev := NewRev;
        N.BCDate := NDate;
        N.BCAuthor := NAuthor;
        N.BProps := NActualProps(N);
        If NKind(N) = NK_FILE Then
        Begin
          If Items[K].TextMod Then N.BMd5 := PristineStore(Items[K].Text)
          Else N.BMd5 := NPristineMd5(N);
        End
        Else N.BMd5 := '';
      End;
      N.BKind := NKind(N);
      N.BPath := NReposPath(N.Path);
      N.HasBase := True;
      N.BRev := NewRev;
      N.BPresence := PR_NORMAL;
      N.WOp := OP_NONE;
      N.WKind := NK_NONE;
      N.WCopied := False;
      N.WOpRoot := False;
      N.CopyPath := '';
      N.CopyRev := -1;
      N.MovedFrom := '';
      N.MovedTo := '';
      N.WMd5 := '';
      SetLength(N.WProps, 0);
      N.HasAProps := False;
      SetLength(N.AProps, 0);
      N.TSize := -1;
      If Not OptNoUnlock Then
      Begin
        N.LockToken := ''; N.LockOwner := ''; N.LockComment := ''; N.LockDate := '';
      End;
      If Not OptKeepChangelists Then N.Changelist := '';
      WcNodes[J] := N;
      NTextModified(WcNodes[J]);
    End;
  End;
  { suppressions dans un remplacement }
  WcDirty := True;
End;

Procedure CmdCommit;
Var A, LockPaths, LockToks, Lines : TStrArr; K, NewRev : LongInt; T : TTarget; Items : TCommitItems; Depth : LongInt;
    Msg, NDate, NAuthor, Url : AnsiString; Pr : TProps;
Begin
  A := TargetArgs;
  NoUrls(A);
  SetLength(Items, 0);
  SetLength(CiIdx, 0);
  SetLength(LockPaths, 0);
  SetLength(LockToks, 0);
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  For K := 0 To High(A) Do
  Begin
    MakeTarget(A[K], True, T);
    If WcFind(T.Rel) < 0 Then
      Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    CollectCommit(T.Rel, Depth, Items, LockPaths, LockToks);
  End;
  If Length(Items) = 0 Then
  Begin
    WcSave;
    Exit;
  End;
  If OptNoUnlock Then
  Begin
    SetLength(LockPaths, 0);
    SetLength(LockToks, 0);
    For K := 0 To High(Items) Do
      If Items[K].LockToken <> '' Then
      Begin
        AddStr(LockPaths, Items[K].Path);
        AddStr(LockToks, Items[K].LockToken);
      End;
  End;
  SetLength(Lines, 0);
  For K := 0 To High(Items) Do
  Begin
    Case Items[K].Action Of
      'A' : Msg := 'A';
      'D' : Msg := 'D';
      'R' : Msg := 'R';
    Else
      Msg := ' ';
    End;
    If (Items[K].Action = 'M') Then
    Begin
      If Items[K].TextMod Then Msg := 'M' Else Msg := ' ';
      If Length(Items[K].PNames) > 0 Then Msg := Msg + 'M' Else Msg := Msg + ' ';
    End
    Else Msg := Msg + ' ';
    If Items[K].CopyPath <> '' Then Msg := Msg + '+' Else Msg := Msg + ' ';
    AddStr(Lines, Msg + '  ' + Items[K].WcPath);
  End;
  If Not GetLogMessage(Lines, Msg) Then
  Begin
    WrLn(Tr('Commit cancelled'));
    Exit;
  End;
  Url := UrlJoin(WcRepos, '');
  RaOpen(Url);
  If RaUuid <> WcUuid Then
    Fatal(170009, Fmt2(Tr('Repository UUID ''%s'' doesn''t match expected UUID ''%s'''), RaUuid, WcUuid));
  For K := 0 To High(Items) Do
  Begin
    Pr := NActualProps(WcNodes[CiIdx[K]]);
    CommitNotify(Items[K], Pr);
  End;
  SendCommit(Msg, Items, LockPaths, LockToks, NewRev, NDate, NAuthor);
  PostCommit(Items, NewRev, NDate, NAuthor);
  If Not OptNoUnlock Then
    For K := 0 To WcCount - 1 Do
      If (WcNodes[K].LockToken <> '') And (IndexStr(LockToks, WcNodes[K].LockToken) >= 0) Then
      Begin
        WcNodes[K].LockToken := ''; WcNodes[K].LockOwner := ''; WcNodes[K].LockComment := ''; WcNodes[K].LockDate := '';
      End;
  WcSave;
End;

{ ---- operations sur des URL (validation immediate) ---- }

Procedure UrlCommit(Var Items : TCommitItems; Const What : TStrArr);
Var Msg, NDate, NAuthor : AnsiString; NewRev : LongInt; LP, LT, Lines : TStrArr; K : LongInt;
Begin
  SetLength(Lines, 0);
  For K := 0 To High(Items) Do AddStr(Lines, Items[K].Action + '    ' + U2N(UrlJoin(RaRoot, Items[K].Path)));
  If Not GetLogMessage(Lines, Msg) Then
  Begin
    WrLn(Tr('Commit cancelled'));
    Exit;
  End;
  SetLength(LP, 0);
  SetLength(LT, 0);
  If What = Nil Then ;
  If OptQuiet Then ;
  SendCommit(Msg, Items, LP, LT, NewRev, NDate, NAuthor);
End;

Procedure NeedUrlParents(Const Rel : AnsiString; Rev : LongInt; Var Items : TCommitItems);
Var D : AnsiString; C : TCommitItem;
Begin
  D := RDir(Rel);
  If (D = '') Or (RaCheckPath(D, Rev) = NK_DIR) Then Exit;
  If Not OptParents Then
    Fatal(160013, Fmt1(Tr('Path ''%s'' not present'), '/' + U2N(D)));
  NeedUrlParents(D, Rev, Items);
  CiInit(C);
  C.Path := D;
  C.Kind := NK_DIR;
  C.Action := 'A';
  AddItem(Items, C, -1);
End;

{ ---- import ---- }

Procedure ImportTree(Const Local, Rel, Disp : AnsiString; Var Items : TCommitItems; Depth : LongInt);
Var Names : TStrArr; Kinds : TIntArr; K : LongInt; C : TCommitItem; Txt, P, D : AnsiString; Pr : TProps;
Begin
  If Not ListDir(Local, Names, Kinds) Then Exit;
  SortStrArr(Names, False);
  ListDir(Local, Names, Kinds);
  For K := 0 To High(Names) Do
  Begin
    If (Names[K] = WCDIR) Or (Names[K] = '.') Or (Names[K] = '..') Then Continue;
    If Not OptNoIgnore And IsIgnored(#1, Names[K]) Then Continue;
    P := PathJoin(Local, Names[K]);
    If Disp = '.' Then D := Names[K] Else D := Disp + DIRSEP + Names[K];
    CiInit(C);
    C.Path := RJoin(Rel, N2U(Names[K]));
    C.WcPath := D;
    C.Action := 'A';
    If Kinds[K] = 2 Then
    Begin
      If Depth < DP_IMMEDIATES Then Continue;
      C.Kind := NK_DIR;
      AddItem(Items, C, -1);
      CommitNotify(C, Pr);
      If Depth = DP_INFINITY Then ImportTree(P, C.Path, D, Items, Depth);
    End
    Else
    Begin
      C.Kind := NK_FILE;
      FileRead(P, Txt);
      SetLength(Pr, 0);
      If LooksBinary(Txt) Then
      Begin
        PropPut(Pr, 'svn:mime-type', 'application/octet-stream');
        CiProp(C, 'svn:mime-type', 'application/octet-stream', False);
      End;
{$IFNDEF OS2PC}
      If IsExecutableFile(P) Then CiProp(C, 'svn:executable', '*', False);
{$ENDIF}
      C.TextMod := True;
      C.Text := StrClone(Txt);
      C.ResMd5 := Md5Hex(Txt);
      AddItem(Items, C, -1);
      CommitNotify(C, Pr);
    End;
  End;
End;

Procedure CmdImport;
Var Path, Url, Rel, Msg, NDate, NAuthor : AnsiString; Items : TCommitItems; C : TCommitItem; Rev, NewRev, Depth : LongInt;
    LP, LT, Lines : TStrArr; Txt : AnsiString; Pr : TProps;
Begin
  NeedArgs(1);
  TooManyArgs(2);
  If Length(Args) = 1 Then
  Begin
    Path := '.';
    Url := Args[0];
  End
  Else
  Begin
    Path := Args[0];
    Url := Args[1];
  End;
  If Not IsUrl(Url) Then Fatal(205000, Fmt1(Tr('Invalid URL ''%s'''), Url));
  If Not PathExists(Path) Then Fatal(2, Fmt1(Tr('Can''t stat ''%s'''), AbsPath(Path)));
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  RaOpen(CanonUrl(Url));
  Rel := RaRel(CanonUrl(Url));
  Rev := RaLatest;
  SetLength(Items, 0);
  SetLength(CiIdx, 0);
  SetLength(Lines, 0);
  If Not GetLogMessage(Lines, Msg) Then
  Begin
    WrLn(Tr('Commit cancelled'));
    Exit;
  End;
  If FileExists(Path) Then
  Begin
    If RaCheckPath(Rel, Rev) <> NK_NONE Then
      Fatal(160020, Fmt1(Tr('Path ''%s'' already exists'), '/' + U2N(Rel)));
    OptParents := True;
    NeedUrlParents(Rel, Rev, Items);
    CiInit(C);
    C.Path := Rel;
    C.WcPath := AbsPath(Path);
    C.Kind := NK_FILE;
    C.Action := 'A';
    FileRead(Path, Txt);
    SetLength(Pr, 0);
    If LooksBinary(Txt) Then
    Begin
      PropPut(Pr, 'svn:mime-type', 'application/octet-stream');
      CiProp(C, 'svn:mime-type', 'application/octet-stream', False);
    End;
    C.TextMod := True;
    C.Text := StrClone(Txt);
    C.ResMd5 := Md5Hex(Txt);
    AddItem(Items, C, -1);
    CommitNotify(C, Pr);
  End
  Else
  Begin
    If RaCheckPath(Rel, Rev) = NK_NONE Then
    Begin
      OptParents := True;
      NeedUrlParents(Rel, Rev, Items);
      CiInit(C);
      C.Path := Rel;
      C.Kind := NK_DIR;
      C.Action := 'A';
      AddItem(Items, C, -1);
    End;
    ImportTree(AbsPath(Path), Rel, AbsPath(Path), Items, Depth);
  End;
  If Length(Items) = 0 Then Exit;
  SetLength(LP, 0);
  SetLength(LT, 0);
  { svn import n'affiche pas la ligne de transmission }
  CiNoTransmit := True;
  SendCommit(Msg, Items, LP, LT, NewRev, NDate, NAuthor);
End;

{ ---- add ---- }

Var
  AddAlready, AddMissing : Boolean;

Procedure NotifyAdd(Const Disp : AnsiString; Bin : Boolean);
Begin
  If OptQuiet Then Exit;
  If Bin Then WrLn('A  (bin)  ' + Disp) Else WrLn('A         ' + Disp);
End;

{ ajoute un noeud (sans les enfants) ; rend son indice }
Function ScheduleAdd(Const Rel : AnsiString; Kind : LongInt; Const Disp : AnsiString) : LongInt;
Var K : LongInt; N : TNode; Txt : AnsiString; Pr : TProps; Bin : Boolean;
Begin
  K := WcFind(Rel);
  If K >= 0 Then N := WcNodes[K] Else NodeInit(N);
  N.Path := Rel;
  If N.HasBase And (N.WOp = OP_DELETE) Then N.WOp := OP_REPLACE Else N.WOp := OP_ADD;
  N.WKind := Kind;
  N.WCopied := False;
  N.WOpRoot := True;
  N.CopyPath := '';
  N.CopyRev := -1;
  N.WMd5 := '';
  SetLength(N.WProps, 0);
  N.HasAProps := False;
  SetLength(N.AProps, 0);
  N.Depth := DP_INFINITY;
  If Not N.HasBase Then N.BPresence := PR_NORMAL;
  Bin := False;
  SetLength(Pr, 0);
  If (Kind = NK_FILE) And Not OptNoAutoProps Then
  Begin
    If FileRead(WcLocal(Rel), Txt) And LooksBinary(Txt) Then
    Begin
      PropPut(Pr, 'svn:mime-type', 'application/octet-stream');
      Bin := True;
    End;
{$IFNDEF OS2PC}
    If IsExecutableFile(WcLocal(Rel)) Then PropPut(Pr, 'svn:executable', '*');
{$ENDIF}
  End;
  If Length(Pr) > 0 Then
  Begin
    N.HasAProps := True;
    N.AProps := Pr;
  End;
  Result := WcPut(N);
  NotifyAdd(Disp, Bin);
End;

Procedure AddRecursive(Const Rel, Disp : AnsiString; Depth : LongInt);
Var Names : TStrArr; Kinds : TIntArr; K, I : LongInt; P, D : AnsiString;
Begin
  If Depth = DP_EMPTY Then Exit;
  If Not ListDir(WcLocal(Rel), Names, Kinds) Then Exit;
  For K := 0 To High(Names) Do
  Begin
    If (Names[K] = WCDIR) Or (Names[K] = '.') Or (Names[K] = '..') Then Continue;
    If Not OptNoIgnore And IsIgnored(Rel, Names[K]) Then Continue;
    P := RJoin(Rel, N2U(Names[K]));
    If Disp = '.' Then D := Names[K] Else D := Disp + DIRSEP + Names[K];
    I := WcFind(P);
    If (Kinds[K] = 2) And (Depth < DP_IMMEDIATES) Then Continue;
    If (I < 0) Or Not NExists(WcNodes[I]) Then
    Begin
      If Kinds[K] = 2 Then ScheduleAdd(P, NK_DIR, D) Else ScheduleAdd(P, NK_FILE, D);
    End;
    If (Kinds[K] = 2) And (Depth = DP_INFINITY) Then AddRecursive(P, D, Depth)
    Else If Kinds[K] = 2 Then
    Begin
      I := WcFind(P);
      If (I >= 0) And (WcNodes[I].WOp = OP_ADD) Then WcNodes[I].Depth := DP_EMPTY;
    End;
  End;
End;

{ rend un repertoire parent versionne (avec --parents, l'ajoute) }
Procedure EnsureParent(Const Rel, Disp : AnsiString; Const AbsP : AnsiString);
Var D : AnsiString; K : LongInt;
Begin
  D := RDir(Rel);
  If Rel = '' Then Exit;
  K := WcFind(D);
  If (K >= 0) And NExists(WcNodes[K]) And (NKind(WcNodes[K]) = NK_DIR) Then Exit;
  If Not OptParents Then
  Begin
    If K >= 0 Then
      Fatal(155010, Fmt1(Tr('''%s'' is not a working copy'), DirName(AbsP)))
    Else
      Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), DirName(AbsP)));
  End;
  EnsureParent(D, DirName(Disp), DirName(AbsP));
  MakeDirs(WcLocal(D));
  ScheduleAdd(D, NK_DIR, DispPath(DirName(Disp)));
  K := WcFind(D);
  WcNodes[K].Depth := DP_EMPTY;
End;

Procedure CmdAdd;
Var K, I, Depth : LongInt; T : TTarget;
Begin
  NeedArgs(1);
  NoUrls(Args);
  AddAlready := False;
  AddMissing := False;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  For K := 0 To High(Args) Do
  Begin
    MakeTarget(Args[K], False, T);
    If FindWcRoot(T.AbsP) = '' Then
      Fatal(155007, Fmt1(Tr('''%s'' is not a working copy'), DirName(T.AbsP)));
    If Not PathExists(T.AbsP) Then
    Begin
      Warn(155010, Fmt1(Tr('''%s'' not found'), T.AbsP));
      AddMissing := True;
      Continue;
    End;
    If T.Rel = '' Then
    Begin
      If Not OptForce Then
      Begin
        Warn(150002, Fmt1(Tr('''%s'' is already under version control'), T.AbsP));
        AddAlready := True;
        Continue;
      End;
    End;
    I := WcFind(T.Rel);
    If (I >= 0) And NExists(WcNodes[I]) Then
    Begin
      If OptForce And (NKind(WcNodes[I]) = NK_DIR) Then
      Begin
        AddRecursive(T.Rel, T.Disp, Depth);
        Continue;
      End;
      If Not OptForce Then
      Begin
        Warn(150002, Fmt1(Tr('''%s'' is already under version control'), T.AbsP));
        AddAlready := True;
      End;
      Continue;
    End;
    EnsureParent(T.Rel, T.Disp, T.AbsP);
    If IsIgnored(RDir(T.Rel), BaseName(T.AbsP)) And Not OptNoIgnore And Not OptForce Then
    Begin
      { svn ajoute quand meme une cible nommee explicitement }
    End;
    If DirExists(T.AbsP) Then
    Begin
      I := ScheduleAdd(T.Rel, NK_DIR, T.Disp);
      If Depth <> DP_INFINITY Then WcNodes[I].Depth := Depth;
      AddRecursive(T.Rel, T.Disp, Depth);
    End
    Else ScheduleAdd(T.Rel, NK_FILE, T.Disp);
  End;
  If WcLoaded Then WcSave;
  If AddAlready Then Fatal(200009, Tr('Could not add all targets because some targets are already versioned'));
  If AddMissing Then Fatal(200009, Tr('Could not add all targets because some targets don''t exist'));
End;

{ ---- delete ---- }

Function HasUnversioned(Const Rel : AnsiString; Var Which : AnsiString) : Boolean;
Var Sts : TStats; K : LongInt; Save : Boolean;
Begin
  Result := False;
  Save := OptNoIgnore;
  OptNoIgnore := False;
  CollectStatus(Rel, DP_INFINITY, True, Sts);
  OptNoIgnore := Save;
  For K := 0 To High(Sts) Do
    If Sts[K].C[1] = '?' Then
    Begin
      Which := Sts[K].Path;
      Result := True;
      Exit;
    End;
End;

Procedure DeleteLocal(Const T : TTarget; Force, Keep : Boolean);
Var K, F, L, J : LongInt; N : TNode; Which : AnsiString; Del : TStrArr;
Begin
  K := WcFind(T.Rel);
  If (K < 0) Or Not (NExists(WcNodes[K]) Or (WcNodes[K].WOp = OP_DELETE)) Then
  Begin
    If Not Force Then ErrPush(200005, Tr('Use --force to override this restriction (local modifications may be lost)'));
    ErrPush(200005, Fmt1(Tr('''%s'' is not under version control'), T.AbsP));
    FatalChain;
  End;
  If T.Rel = '' Then
    Fatal(155035, Fmt1(Tr('Cannot delete the root of a working copy ''%s'''), T.AbsP));
  If WcNodes[K].WOp = OP_DELETE Then Exit;
  If Not Force And Not Keep Then
  Begin
    If TreeModified(T.Rel) Then
    Begin
      ErrPush(195006, Tr('Use --force to override this restriction (local modifications may be lost)'));
      WcRange(T.Rel, F, L);
      Which := T.Rel;
      For J := F To L - 1 Do
        If (WcNodes[J].WOp <> OP_NONE) Or NPropsModified(WcNodes[J]) Or NTextModified(WcNodes[J]) Then
        Begin
          Which := WcNodes[J].Path;
          Break;
        End;
      ErrPush(195006, Fmt1(Tr('''%s'' has local modifications -- commit or revert them first'), WcLocal(Which)));
      FatalChain;
    End;
    If (NKind(WcNodes[K]) = NK_DIR) And HasUnversioned(T.Rel, Which) Then
    Begin
      ErrPush(195006, Tr('Use --force to override this restriction (local modifications may be lost)'));
      ErrPush(200005, Fmt1(Tr('''%s'' is not under version control'), WcLocal(Which)));
      FatalChain;
    End;
  End;
  { noeuds : ajouts retires, base marquee supprimee }
  SetLength(Del, 0);
  WcRange(T.Rel, F, L);
  For J := F To L - 1 Do
  Begin
    N := WcNodes[J];
    If Not N.HasBase Or (N.BPresence <> PR_NORMAL) Then
    Begin
      AddStr(Del, N.Path);
      Continue;
    End;
    N.WOp := OP_DELETE;
    N.WKind := NK_NONE;
    N.WCopied := False;
    N.WOpRoot := J = F;
    N.CopyPath := '';
    N.WMd5 := '';
    SetLength(N.WProps, 0);
    N.HasAProps := False;
    SetLength(N.AProps, 0);
    N.CfOld := ''; N.CfNew := ''; N.CfWrk := ''; N.PropRej := '';
    WcNodes[J] := N;
    WcDirty := True;
  End;
  For J := High(Del) DownTo 0 Do WcDel(Del[J]);
  If Not OptQuiet Then
  Begin
    WcRange(T.Rel, F, L);
    For J := F To L - 1 Do WrLn('D         ' + DispOf(T, WcNodes[J].Path));
    If L = F Then WrLn('D         ' + T.Disp);
  End;
  If Not Keep Then
  Begin
    If DirExists(T.AbsP) Then RemoveTree(T.AbsP) Else RemoveFile(T.AbsP);
  End;
End;

Procedure CmdDelete;
Var K : LongInt; T : TTarget; Items : TCommitItems; C : TCommitItem; Rev : LongInt;
Begin
  NeedArgs(1);
  If IsUrl(Args[0]) Then
  Begin
    SetLength(Items, 0);
    SetLength(CiIdx, 0);
    For K := 0 To High(Args) Do
    Begin
      If Not IsUrl(Args[K]) Then Fatal(205000, Tr('Cannot mix repository and working copy targets'));
      MakeTarget(Args[K], False, T);
      RaOpen(T.Url);
      Rev := RaLatest;
      CiInit(C);
      C.Path := RaRel(T.Url);
      C.Kind := RaCheckPath(C.Path, Rev);
      If C.Kind = NK_NONE Then
        Fatal(160013, Fmt1(Tr('URL ''%s'' does not exist'), U2N(T.Url)));
      C.Action := 'D';
      C.BaseRev := -1;
      AddItem(Items, C, -1);
    End;
    UrlCommit(Items, Args);
    Exit;
  End;
  For K := 0 To High(Args) Do
  Begin
    If IsUrl(Args[K]) Then Fatal(205000, Tr('Cannot mix repository and working copy targets'));
    MakeTarget(Args[K], True, T);
    DeleteLocal(T, OptForce, OptKeepLocal);
  End;
  WcSave;
End;

{ ---- copy, move ---- }

{ copie le sous-arbre SrcRel de la copie vers DstRel (programme l'ajout
  avec historique) }
Procedure CopyNodes(Const SrcRel, DstRel : AnsiString);
Var F, L, J, K : LongInt; N, M : TNode; Src : TNodes; Cnt : LongInt; Sub, D : AnsiString;
Begin
  WcRange(SrcRel, F, L);
  Cnt := 0;
  SetLength(Src, L - F);
  For J := F To L - 1 Do
    If NExists(WcNodes[J]) Then
    Begin
      Src[Cnt] := WcNodes[J];
      Inc(Cnt);
    End;
  For J := 0 To Cnt - 1 Do
  Begin
    N := Src[J];
    Sub := RSkip(SrcRel, N.Path);
    D := RJoin(DstRel, Sub);
    K := WcFind(D);
    If K >= 0 Then M := WcNodes[K] Else NodeInit(M);
    M.Path := D;
    If M.HasBase And (M.WOp = OP_DELETE) Then M.WOp := OP_REPLACE Else M.WOp := OP_ADD;
    M.WKind := NKind(N);
    M.WOpRoot := J = 0;
    M.Depth := N.Depth;
    If (N.WOp = OP_ADD) And Not N.WCopied Then
    Begin
      { source seulement ajoutee : ajout simple }
      M.WCopied := False;
      M.CopyPath := '';
      M.CopyRev := -1;
      M.WMd5 := '';
      SetLength(M.WProps, 0);
      M.WOpRoot := True;
    End
    Else
    Begin
      M.WCopied := True;
      If N.WCopied Then
      Begin
        M.CopyPath := RJoin(N.CopyPath, '');
        M.CopyRev := N.CopyRev;
      End
      Else
      Begin
        M.CopyPath := N.BPath;
        M.CopyRev := N.BRev;
      End;
      M.WMd5 := NPristineMd5(N);
      M.WProps := NPristineProps(N);
      M.BCRev := N.BCRev;
      M.BCDate := N.BCDate;
      M.BCAuthor := N.BCAuthor;
    End;
    M.HasAProps := False;
    SetLength(M.AProps, 0);
    NSetActualProps(M, NActualProps(N));
    M.TSize := -1;
    M.Changelist := '';
    WcPut(M);
  End;
End;

Function UrlTargetDisp(Const U : AnsiString) : AnsiString;
Begin
  Result := U2N(U);
End;

Procedure CopyOne(Const SrcA, DstA : AnsiString; IsMove : Boolean; Var Items : TCommitItems; Many : Boolean);
Var S, D : TTarget; SK, DK, Rev, Kind, FRev : LongInt; DRel, SRel : AnsiString; C : TCommitItem; Peg : TRevSpec;
    Txt, Md5, Dl : AnsiString; Pr, Pr2 : TProps; N : TNode;
  Procedure FetchTree(Const RRel, WRel : AnsiString; Root : Boolean);
  Var Ents : TDirents; Q2 : LongInt; M : TNode; P : TProps; FR : LongInt;
  Begin
    NodeInit(M);
    M.Path := WRel;
    M.WOp := OP_ADD;
    M.WCopied := True;
    M.WOpRoot := Root;
    M.CopyPath := RRel;
    M.CopyRev := Rev;
    If RaCheckPath(RRel, Rev) = NK_DIR Then
    Begin
      M.WKind := NK_DIR;
      RaGetDir(RRel, Rev, True, Ents, P, FR);
      MakeDirs(WcLocal(WRel));
      SetLength(Pr2, 0);
      For Q2 := 0 To High(P) Do
        If IsRegularProp(P[Q2].Name) Then PropPut(Pr2, P[Q2].Name, P[Q2].Value);
      M.WProps := Pr2;
      M.BCRev := StrToIntDef(PropVal(P, 'svn:entry:committed-rev'), -1);
      M.BCDate := PropVal(P, 'svn:entry:committed-date');
      M.BCAuthor := PropVal(P, 'svn:entry:last-author');
      WcPut(M);
      For Q2 := 0 To High(Ents) Do FetchTree(RJoin(RRel, Ents[Q2].Name), RJoin(WRel, Ents[Q2].Name), False);
    End
    Else
    Begin
      M.WKind := NK_FILE;
      RaGetFile(RRel, Rev, True, True, Txt, P, FR, Md5);
      SetLength(Pr2, 0);
      For Q2 := 0 To High(P) Do
        If IsRegularProp(P[Q2].Name) Then PropPut(Pr2, P[Q2].Name, P[Q2].Value);
      M.WProps := Pr2;
      M.WMd5 := PristineStore(Txt);
      M.BCRev := StrToIntDef(PropVal(P, 'svn:entry:committed-rev'), -1);
      M.BCDate := PropVal(P, 'svn:entry:committed-date');
      M.BCAuthor := PropVal(P, 'svn:entry:last-author');
      WriteWorking(M, Txt, Pr2);
      WcPut(M);
    End;
  End;
Begin
  MakeTarget(SrcA, False, S);
  D.IsUrl := IsUrl(DstA);
  If S.IsUrl And D.IsUrl Then
  Begin
    { URL -> URL }
    RaOpen(S.Url);
    MakeTarget(DstA, False, D);
    If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
    Else If PegSpec(S, Peg) Then Rev := RevOf(Peg, -1)
    Else Rev := RaLatest;
    SRel := RaRel(S.Url);
    Kind := RaCheckPath(SRel, Rev);
    If Kind = NK_NONE Then
      Fatal(160013, Fmt2(Tr('Path ''%s'' not found in revision %s'), '/' + U2N(SRel), IStr(Rev)));
    DRel := RaRel(D.Url);
    If RaCheckPath(DRel, RaLatest) = NK_DIR Then DRel := RJoin(DRel, RBase(SRel))
    Else If RaCheckPath(DRel, RaLatest) = NK_FILE Then
      Fatal(160020, Fmt1(Tr('Path ''%s'' already exists'), U2N(DRel)))
    Else If Many Then
      Fatal(160013, Fmt1(Tr('Path ''%s'' not present'), U2N(DRel)));
    NeedUrlParents(DRel, RaLatest, Items);
    CiInit(C);
    C.Path := DRel;
    C.Kind := Kind;
    C.Action := 'A';
    C.CopyPath := SRel;
    C.CopyRev := Rev;
    AddItem(Items, C, -1);
    If IsMove Then
    Begin
      CiInit(C);
      C.Path := SRel;
      C.Kind := Kind;
      C.Action := 'D';
      AddItem(Items, C, -1);
    End;
    Exit;
  End;
  If D.IsUrl Then
  Begin
    { copie de travail -> URL : copie de la base }
    MakeTarget(DstA, False, D);
    SK := WcFind(S.Rel);
    If (SK < 0) Or Not WcNodes[SK].HasBase Then
      Fatal(200005, Fmt1(Tr('''%s'' is not under version control'), S.AbsP));
    RaOpen(D.Url);
    DRel := RaRel(D.Url);
    If RaCheckPath(DRel, RaLatest) = NK_DIR Then DRel := RJoin(DRel, RBase(WcNodes[SK].BPath));
    NeedUrlParents(DRel, RaLatest, Items);
    CiInit(C);
    C.Path := DRel;
    C.Kind := WcNodes[SK].BKind;
    C.Action := 'A';
    C.CopyPath := WcNodes[SK].BPath;
    C.CopyRev := WcNodes[SK].BRev;
    C.WcPath := DispPath(S.Arg);
    AddItem(Items, C, -1);
    Exit;
  End;
  If S.IsUrl Then
  Begin
    { URL -> copie de travail }
    MakeTarget(DstA, False, D);
    If FindWcRoot(D.AbsP) = '' Then Fatal(155007, Fmt1(Tr('''%s'' is not a working copy'), DirName(D.AbsP)));
    RaOpen(S.Url);
    If RaRoot <> WcRepos Then
      Fatal(170000, Fmt2(Tr('''%s'' is not the same repository as ''%s'''), U2N(S.Url), U2N(WcRepos)));
    If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
    Else If PegSpec(S, Peg) Then Rev := RevOf(Peg, -1)
    Else Rev := RaLatest;
    SRel := RaRel(S.Url);
    If RaCheckPath(SRel, Rev) = NK_NONE Then
      Fatal(160013, Fmt2(Tr('Path ''%s'' not found in revision %s'), '/' + U2N(SRel), IStr(Rev)));
    DRel := D.Rel;
    DK := WcFind(DRel);
    If (DK >= 0) And NExists(WcNodes[DK]) And (NKind(WcNodes[DK]) = NK_DIR) Then
    Begin
      DRel := RJoin(DRel, RBase(SRel));
      Dl := DispOf(D, DRel);
    End
    Else Dl := D.Disp;
    If PathExists(WcLocal(DRel)) Then
      Fatal(155000, Fmt1(Tr('Path ''%s'' already exists'), WcLocal(DRel)));
    EnsureParent(DRel, Dl, WcLocal(DRel));
    FetchTree(SRel, DRel, True);
    If Not OptQuiet Then WrLn('A         ' + Dl);
    Exit;
  End;
  { copie de travail -> copie de travail }
  MakeTarget(DstA, False, D);
  SK := WcFind(S.Rel);
  If ((SK < 0) Or Not NExists(WcNodes[SK])) And Not PathExists(S.AbsP) Then
    Fatal(155010, Fmt1(Tr('Path ''%s'' does not exist'), S.AbsP));
  If (SK < 0) Or Not NExists(WcNodes[SK]) Then
    Fatal(200005, Fmt1(Tr('''%s'' is not under version control'), S.AbsP));
  If S.Rel = '' Then Fatal(195007, Tr('Cannot copy the root of a working copy'));
  DRel := D.Rel;
  Dl := D.Disp;
  DK := WcFind(DRel);
  If DirExists(D.AbsP) And (DK >= 0) And NExists(WcNodes[DK]) And (NKind(WcNodes[DK]) = NK_DIR) Then
  Begin
    DRel := RJoin(DRel, RBase(S.Rel));
    If Dl = '.' Then Dl := U2N(RBase(S.Rel)) Else Dl := Dl + DIRSEP + U2N(RBase(S.Rel));
  End
  Else If Many Then
    Fatal(155010, Fmt1(Tr('Path ''%s'' is not a directory'), D.AbsP));
  If RIsAncestor(S.Rel, DRel) Then
    Fatal(200007, Fmt2(Tr('Cannot copy path ''%s'' into its own child ''%s'''), S.Disp, Dl));
  DK := WcFind(DRel);
  If PathExists(WcLocal(DRel)) Or ((DK >= 0) And NExists(WcNodes[DK])) Then
    Fatal(155000, Fmt1(Tr('Path ''%s'' already exists'), WcLocal(DRel)));
  EnsureParent(DRel, Dl, WcLocal(DRel));
  If NKind(WcNodes[SK]) = NK_DIR Then CopyTree(WcLocal(S.Rel), WcLocal(DRel))
  Else If Not CopyFile(WcLocal(S.Rel), WcLocal(DRel)) Then
  Begin
    { fichier manquant : texte de base }
    N := WcNodes[SK];
    FileWrite(WcLocal(DRel), ToWorking(PristineRead(NPristineMd5(N)), NActualProps(N)));
  End;
  CopyNodes(S.Rel, DRel);
  If Not OptQuiet Then WrLn('A         ' + Dl);
  If IsMove Then
  Begin
    DeleteLocal(S, True, False);
    SK := WcFind(S.Rel);
    DK := WcFind(DRel);
    If (SK >= 0) And (DK >= 0) Then
    Begin
      WcNodes[SK].MovedTo := DRel;
      WcNodes[DK].MovedFrom := S.Rel;
      WcDirty := True;
    End;
  End;
  If Pr = Nil Then ;
  FRev := 0; Txt := ''; Md5 := '';
End;

Procedure CmdCopyMove(IsMove : Boolean);
Var K : LongInt; Items : TCommitItems; Dst : AnsiString; Many : Boolean;
Begin
  NeedArgs(2);
  SetLength(Items, 0);
  SetLength(CiIdx, 0);
  Dst := Args[High(Args)];
  Many := Length(Args) > 2;
  If IsMove And (IsUrl(Args[0]) <> IsUrl(Dst)) Then
    Fatal(205000, Tr('Moves between the working copy and the repository are not supported'));
  For K := 0 To High(Args) - 1 Do CopyOne(Args[K], Dst, IsMove, Items, Many);
  If Length(Items) > 0 Then UrlCommit(Items, Args);
  If WcLoaded Then WcSave;
End;

{ ---- mkdir ---- }

Procedure CmdMkdir;
Var K, Rev : LongInt; T : TTarget; Items : TCommitItems; C : TCommitItem;
Begin
  NeedArgs(1);
  If IsUrl(Args[0]) Then
  Begin
    SetLength(Items, 0);
    SetLength(CiIdx, 0);
    For K := 0 To High(Args) Do
    Begin
      If Not IsUrl(Args[K]) Then Fatal(205000, Tr('Cannot mix repository and working copy targets'));
      MakeTarget(Args[K], False, T);
      RaOpen(T.Url);
      Rev := RaLatest;
      CiInit(C);
      C.Path := RaRel(T.Url);
      If RaCheckPath(C.Path, Rev) <> NK_NONE Then
        Fatal(160020, Fmt1(Tr('Path ''%s'' already exists'), '/' + U2N(C.Path)));
      NeedUrlParents(C.Path, Rev, Items);
      C.Kind := NK_DIR;
      C.Action := 'A';
      AddItem(Items, C, -1);
    End;
    UrlCommit(Items, Args);
    Exit;
  End;
  For K := 0 To High(Args) Do
  Begin
    If IsUrl(Args[K]) Then Fatal(205000, Tr('Cannot mix repository and working copy targets'));
    MakeTarget(Args[K], False, T);
    If FindWcRoot(T.AbsP) = '' Then
      Fatal(155007, Fmt1(Tr('''%s'' is not a working copy'), DirName(T.AbsP)));
    If PathExists(T.AbsP) Then
      Fatal(17, Fmt1(Tr('Can''t create directory ''%s'': File exists'), T.AbsP));
    EnsureParent(T.Rel, T.Disp, T.AbsP);
    MakeDirs(T.AbsP);
    ScheduleAdd(T.Rel, NK_DIR, T.Disp);
  End;
  WcSave;
End;

{ ---- revert ---- }

Procedure RemoveConflictFiles(Var N : TNode);
Begin
  If N.CfOld <> '' Then RemoveFile(WcLocal(N.CfOld));
  If N.CfNew <> '' Then RemoveFile(WcLocal(N.CfNew));
  If N.CfWrk <> '' Then RemoveFile(WcLocal(N.CfWrk));
  If N.PropRej <> '' Then RemoveFile(WcLocal(N.PropRej));
  If N.PropRej <> '' Then RemoveFile(WcAdm('tmp') + DIRSEP + Md5Hex(N.Path) + '.pold');
  N.CfOld := ''; N.CfNew := ''; N.CfWrk := ''; N.PropRej := ''; N.TreeCf := '';
End;

Procedure RevertTarget(Const T : TTarget; Depth : LongInt);
Var F, L, J : LongInt; N : TNode; Changed : Boolean; Removed : TStrArr; Paths : TStrArr;
Begin
  If WcFind(T.Rel) < 0 Then
  Begin
    If Not OptQuiet Then WrLn(Fmt1(Tr('Skipped ''%s'''), T.Disp));
    Exit;
  End;
  SetLength(Removed, 0);
  WcRange(T.Rel, F, L);
  SetLength(Paths, 0);
  For J := F To L - 1 Do
    If WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) Then AddStr(Paths, WcNodes[J].Path);
  For J := 0 To High(Paths) Do
  Begin
    If WcFind(Paths[J]) < 0 Then Continue;
    N := WcNodes[WcFind(Paths[J])];
    Changed := False;
    If (Length(OptChangelists) > 0) And (IndexStr(OptChangelists, N.Changelist) < 0) Then Continue;
    If NHasConflict(N) Then
    Begin
      RemoveConflictFiles(N);
      Changed := True;
    End;
    If (N.WOp = OP_ADD) And Not N.HasBase Then
    Begin
      If Not OptQuiet Then WrLn(Fmt1(Tr('Reverted ''%s'''), DispOf(T, N.Path)));
      WcDelTree(N.Path);
      Continue;
    End;
    If (N.WOp <> OP_NONE) Then
    Begin
      N.WOp := OP_NONE;
      N.WKind := NK_NONE;
      N.WCopied := False;
      N.WOpRoot := False;
      N.CopyPath := '';
      N.CopyRev := -1;
      N.WMd5 := '';
      SetLength(N.WProps, 0);
      Changed := True;
    End;
    If N.HasAProps Then
    Begin
      If NPropsModified(N) Then Changed := True;
      N.HasAProps := False;
      SetLength(N.AProps, 0);
    End;
    If Not N.HasBase Or (N.BPresence <> PR_NORMAL) Then
    Begin
      WcNodes[WcFind(N.Path)] := N;
      Continue;
    End;
    If N.BKind = NK_DIR Then
    Begin
      If Not DirExists(WcLocal(N.Path)) Then
      Begin
        MakeDirs(WcLocal(N.Path));
        Changed := True;
      End;
    End
    Else
    Begin
      If Not FileExists(WcLocal(N.Path)) Or NTextModified(N) Or Changed Then
      Begin
        If Not FileExists(WcLocal(N.Path)) Or NTextModified(N) Then Changed := True;
        WriteWorking(N, PristineRead(N.BMd5), N.BProps);
      End;
    End;
    WcNodes[WcFind(N.Path)] := N;
    WcDirty := True;
    If Changed And Not OptQuiet Then WrLn(Fmt1(Tr('Reverted ''%s'''), DispOf(T, N.Path)));
  End;
End;

Procedure CmdRevert;
Var K, Depth : LongInt; T : TTarget;
Begin
  NeedArgs(1);
  NoUrls(Args);
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_EMPTY;
  For K := 0 To High(Args) Do
  Begin
    MakeTarget(Args[K], True, T);
    RevertTarget(T, Depth);
  End;
  WcSave;
End;

{ ---- resolve ---- }

Function ResolveNode(K : LongInt; Const Accept : AnsiString; Const Disp : AnsiString) : Boolean;
Var N : TNode; Mine, Old, Nw, Merged : AnsiString; Pr : TProps;
Begin
  Result := False;
  N := WcNodes[K];
  If Not NHasConflict(N) Then Exit;
  Pr := NActualProps(N);
  If (N.CfWrk <> '') Or (N.CfNew <> '') Then
  Begin
    Mine := ''; Old := ''; Nw := '';
    If N.CfWrk <> '' Then FileRead(WcLocal(N.CfWrk), Mine);
    If N.CfOld <> '' Then FileRead(WcLocal(N.CfOld), Old);
    If N.CfNew <> '' Then FileRead(WcLocal(N.CfNew), Nw);
    If Accept = 'base' Then
    Begin
      If N.CfOld <> '' Then FileWrite(WcLocal(N.Path), Old)
      Else FileWrite(WcLocal(N.Path), ToWorking(PristineRead(NPristineMd5(N)), Pr));
    End
    Else If Accept = 'mine-full' Then FileWrite(WcLocal(N.Path), Mine)
    Else If Accept = 'theirs-full' Then FileWrite(WcLocal(N.Path), Nw)
    Else If (Accept = 'mine-conflict') Or (Accept = 'theirs-conflict') Then
    Begin
      If Accept = 'theirs-conflict' Then Merged := Merge3(ToRepo(Old, Pr), ToRepo(Mine, Pr), ToRepo(Nw, Pr), #1, '', #2, False)
      Else Merged := Merge3(ToRepo(Old, Pr), ToRepo(Mine, Pr), ToRepo(Nw, Pr), #2, '', #1, False);
      FileWrite(WcLocal(N.Path), ToWorking(Merged, Pr));
    End;
  End;
  If (N.PropRej <> '') And (Accept = 'base') And FileRead(WcAdm('tmp') + DIRSEP + Md5Hex(N.Path) + '.pold', Mine) Then
  Begin
    ParsePropsField(Mine, Pr);
    NSetActualProps(N, Pr);
  End
  Else If (N.PropRej <> '') And ((Accept = 'base') Or (Accept = 'theirs-full') Or (Accept = 'theirs-conflict')) Then
  Begin
    N.HasAProps := False;
    SetLength(N.AProps, 0);
  End;
  If (N.CfWrk <> '') Or (N.CfNew <> '') Then
    If Not OptQuiet Then
      WrLn(Fmt1(Tr('Merge conflicts in ''%s'' marked as resolved.'), Disp));
  RemoveConflictFiles(N);
  N.TSize := -1;
  WcNodes[K] := N;
  WcDirty := True;
  Result := True;
  If Not OptQuiet Then WrLn(Fmt1(Tr('Resolved conflicted state of ''%s'''), Disp));
End;

Procedure CmdResolve(Resolved : Boolean);
Var K, F, L, J, Depth : LongInt; T : TTarget; Acc, Ans : AnsiString; Valid : TStrArr;
Begin
  NeedArgs(1);
  NoUrls(Args);
  If Resolved Then Acc := 'working' Else Acc := OptAccept;
  If Acc = 'postpone' Then Exit;
  If Acc = '' Then
  Begin
    If OptNonInteractive Or Not StdInIsTTY Then
      Fatal(205001, Tr('missing --accept option'));
    Wr(Tr('Select: (p) postpone, (mf) my version, (tf) their version, (r) mark resolved: '));
    FlushOut;
    If Not ReadStdLine(Ans) Then Exit;
    Ans := LowerS(TrimS(Ans));
    If Ans = 'mf' Then Acc := 'mine-full'
    Else If Ans = 'tf' Then Acc := 'theirs-full'
    Else If Ans = 'r' Then Acc := 'working'
    Else Exit;
  End;
  SplitStr('', ' ');
  Valid := SplitWords('base working mine-full theirs-full mine-conflict theirs-conflict');
  If IndexStr(Valid, Acc) < 0 Then
    Fatal(205000, Fmt1(Tr('''%s'' is not a valid --accept value'), Acc));
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_EMPTY;
  For K := 0 To High(Args) Do
  Begin
    MakeTarget(Args[K], True, T);
    WcRange(T.Rel, F, L);
    For J := F To L - 1 Do
      If WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) Then
        ResolveNode(J, Acc, DispOf(T, WcNodes[J].Path));
  End;
  WcSave;
End;

{ ---- changelist ---- }

Procedure CmdChangelist;
Var K, F, L, J, Depth, First : LongInt; T : TTarget; Name : AnsiString;
Begin
  If OptRemove Then
  Begin
    NeedArgs(1);
    Name := '';
    First := 0;
  End
  Else
  Begin
    NeedArgs(2);
    Name := N2U(Args[0]);
    First := 1;
  End;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_EMPTY;
  For K := First To High(Args) Do
  Begin
    MakeTarget(Args[K], True, T);
    WcRange(T.Rel, F, L);
    For J := F To L - 1 Do
    Begin
      If Not WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) Then Continue;
      If NKind(WcNodes[J]) <> NK_FILE Then Continue;
      If Not NExists(WcNodes[J]) And (WcNodes[J].WOp <> OP_DELETE) Then Continue;
      If OptRemove Then
      Begin
        If WcNodes[J].Changelist = '' Then Continue;
        If Not OptQuiet Then WrLn(Fmt2(Tr('D [%s] %s'), U2N(WcNodes[J].Changelist), DispOf(T, WcNodes[J].Path)));
        WcNodes[J].Changelist := '';
      End
      Else
      Begin
        If (WcNodes[J].Changelist <> '') And (WcNodes[J].Changelist <> Name) And Not OptQuiet Then
          Warn(155029, Fmt2(Tr('Removing ''%s'' from changelist ''%s''.'), DispOf(T, WcNodes[J].Path), U2N(WcNodes[J].Changelist)));
        WcNodes[J].Changelist := Name;
        If Not OptQuiet Then WrLn(Fmt2(Tr('A [%s] %s'), U2N(Name), DispOf(T, WcNodes[J].Path)));
      End;
      WcDirty := True;
    End;
  End;
  WcSave;
End;

{ ---- lock, unlock ---- }

Procedure CmdLock(Unlock : Boolean);
Var K, I, Z, Fails : LongInt; T : TTarget; Rel, Comment, Tok : AnsiString; Lk : TLock; Lks : TLocks; Ok : Boolean;
Begin
  NeedArgs(1);
  Comment := '';
  If OptMsgGiven Then Comment := OptMsg
  Else If OptFile <> '' Then
  Begin
    FileRead(OptFile, Comment);
    If Not IsUtf8(Comment) Then Comment := N2U(Comment);
  End;
  Fails := 0;
  For K := 0 To High(Args) Do
  Begin
    MakeTarget(Args[K], Not IsUrl(Args[K]), T);
    I := -1;
    If Not T.IsUrl Then
    Begin
      I := WcFind(T.Rel);
      If (I < 0) Or Not WcNodes[I].HasBase Then
        Fatal(200005, Fmt1(Tr('''%s'' is not under version control'), T.AbsP));
      If WcNodes[I].BKind <> NK_FILE Then
        Fatal(195007, Fmt1(Tr('''%s'' is a directory'), T.AbsP));
      T.Url := UrlJoin(WcRepos, WcNodes[I].BPath);
    End;
    RaOpen(T.Url);
    Rel := RaRel(T.Url);
    SetLength(ErrChain, 0);
    If Unlock Then
    Begin
      Tok := '';
      If I >= 0 Then Tok := WcNodes[I].LockToken;
      If Tok = '' Then
      Begin
        SetLength(Lks, 0);
        RaGetLocks(Rel, DP_EMPTY, Lks);
        If Length(Lks) = 0 Then
        Begin
          Warn(160040, Fmt1(Tr('No lock on path ''%s'' (400 Bad Request)'), '/' + U2N(Rel)));
          Inc(Fails);
          Continue;
        End;
        If Not OptForce And (Lks[0].Owner <> AuthUser) And (I >= 0) Then
        Begin
          Fatal(195013, Fmt1(Tr('''%s'' is not locked in this working copy'), T.AbsP));
        End;
        Tok := Lks[0].Token;
      End;
      Ok := RaUnlock(Rel, Tok, OptForce Or (I < 0) Or (WcNodes[I].LockToken = ''));
      If Ok Then
      Begin
        If I >= 0 Then
        Begin
          WcNodes[I].LockToken := ''; WcNodes[I].LockOwner := ''; WcNodes[I].LockComment := ''; WcNodes[I].LockDate := '';
          WcDirty := True;
        End;
        If Not OptQuiet Then WrLn(Fmt1(Tr('''%s'' unlocked.'), T.Disp));
      End
      Else
      Begin
        For Z := 0 To High(ErrChain) Do ErrLn(Tr('svn: warning: ') + 'W' + Copy(ErrChain[Z], 2, Length(ErrChain[Z])));
        SetLength(ErrChain, 0);
        Inc(Fails);
      End;
    End
    Else
    Begin
      If I >= 0 Then Ok := RaLock(Rel, Comment, OptForce, WcNodes[I].BRev, Lk)
      Else Ok := RaLock(Rel, Comment, OptForce, -1, Lk);
      If Ok Then
      Begin
        If I >= 0 Then
        Begin
          WcNodes[I].LockToken := Lk.Token;
          WcNodes[I].LockOwner := Lk.Owner;
          WcNodes[I].LockComment := Lk.Comment;
          WcNodes[I].LockDate := Lk.Created;
          WcDirty := True;
        End;
        If Not OptQuiet Then WrLn(Fmt2(Tr('''%s'' locked by user ''%s''.'), T.Disp, U2N(Lk.Owner)));
      End
      Else
      Begin
        For Z := 0 To High(ErrChain) Do ErrLn(Tr('svn: warning: ') + 'W' + Copy(ErrChain[Z], 2, Length(ErrChain[Z])));
        SetLength(ErrChain, 0);
        Inc(Fails);
      End;
    End;
  End;
  If WcLoaded Then WcSave;
  If Fails > 0 Then
  Begin
    If Unlock Then Fatal(200009, Tr('One or more locks could not be released'))
    Else Fatal(200009, Tr('One or more locks could not be obtained'));
  End;
End;

{ ==================================================================== }
{ 14e : log, list, cat, blame                                           }
{ ==================================================================== }

{ cible distante : URL, chemin relatif a la racine, revision d'ancrage }
Procedure RemoteOf(Const A : AnsiString; Var T : TTarget; Var Rel : AnsiString; Var Peg : LongInt; DefBase : Boolean);
Var K : LongInt; P : TRevSpec;
Begin
  MakeTarget(A, Not IsUrl(A), T);
  Peg := -1;
  If T.IsUrl Then
  Begin
    RaOpen(T.Url);
    If PegSpec(T, P) Then Peg := RevOf(P, -1);
  End
  Else
  Begin
    K := WcFind(T.Rel);
    If (K < 0) Or Not (NExists(WcNodes[K]) Or (WcNodes[K].WOp = OP_DELETE)) Then
      Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    If WcNodes[K].WCopied And (WcNodes[K].WOp <> OP_NONE) And Not WcNodes[K].HasBase Then
    Begin
      T.Url := UrlJoin(WcRepos, WcNodes[K].CopyPath);
      RaOpen(T.Url);
      Peg := WcNodes[K].CopyRev;
    End
    Else
    Begin
      If Not WcNodes[K].HasBase Then
        Fatal(155010, Fmt1(Tr('Path ''%s'' has no committed revision'), T.AbsP));
      T.Url := UrlJoin(WcRepos, WcNodes[K].BPath);
      RaOpen(T.Url);
      If PegSpec(T, P) Then Peg := RevOf(P, K)
      Else If DefBase Then Peg := WcNodes[K].BRev;
    End;
  End;
  Rel := RaRel(T.Url);
End;

{ ---- log ---- }

Function LinesWord(N : LongInt) : AnsiString;
Begin
  If N = 1 Then Result := Fmt1(Tr('%s line'), '1') Else Result := Fmt1(Tr('%s lines'), IStr(N));
End;

Function MsgLines(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := 1;
  For K := 1 To Length(S) Do
    If S[K] = #10 Then Inc(Result);
End;

Const
  LOG_SEP = '------------------------------------------------------------------------';

Procedure CmdLog;
Var T : TTarget; Rel : AnsiString; Peg, StartR, EndR, K, J, I, Lim : LongInt; Paths, Rp : TStrArr; Ents : TLogEntries;
    E : TLogEntry; Line, Au, Dt : AnsiString; Ps : TLogPaths; Tmp : TLogPath; NK : LongInt;
Begin
  If Length(Args) = 0 Then
  Begin
    SetLength(Args, 1);
    Args[0] := '.';
  End;
  RemoteOf(Args[0], T, Rel, Peg, True);
  SetLength(Paths, 0);
  If T.IsUrl And (Length(Args) > 1) Then
    For K := 1 To High(Args) Do AddStr(Paths, RJoin(Rel, N2U(ReplaceChar(Args[K], '\', '/'))))
  Else AddStr(Paths, Rel);
  NK := -1;
  If Not T.IsUrl Then NK := WcFind(T.Rel);
  If Length(OptChanges) > 0 Then
  Begin
    StartR := Abs(OptChanges[0]);
    EndR := StartR;
  End
  Else If OptRevCount > 0 Then
  Begin
    StartR := RevOf(OptRev1, NK);
    If OptRevCount = 2 Then EndR := RevOf(OptRev2, NK) Else EndR := StartR;
  End
  Else
  Begin
    If Peg >= 0 Then StartR := Peg Else StartR := RaLatest;
    EndR := 0;
  End;
  If (Peg < 0) And T.IsUrl Then Peg := RaLatest;
  If OptLimit > 0 Then Lim := OptLimit Else Lim := 0;
  SetLength(Rp, 0);
  If Not OptWithAllRevprops Then
  Begin
    AddStr(Rp, 'svn:author');
    AddStr(Rp, 'svn:date');
    If Not OptQuiet Then AddStr(Rp, 'svn:log');
    For K := 0 To High(OptWithRevprops) Do AddUnique(Rp, OptWithRevprops[K]);
  End;
  RaLog(Paths, StartR, EndR, Lim, OptVerbose, OptStopOnCopy, OptWithAllRevprops, Rp, Ents);
  If OptXml Then
  Begin
    If Not OptIncremental Then
    Begin
      XmlHeader;
      WrLn('<log>');
    End;
  End;
  For K := 0 To High(Ents) Do
  Begin
    E := Ents[K];
    If OptXml Then
    Begin
      WrLn('<logentry' + XmlAttrLine('revision', IStr(E.Rev)) + '>');
      If E.HasAuthor Then WrLn('<author>' + XmlEscape(U2N(E.Author)) + '</author>');
      If E.HasDate Then WrLn('<date>' + E.Date + '</date>');
      If OptVerbose And (Length(E.Paths) > 0) Then
      Begin
        WrLn('<paths>');
        Ps := E.Paths;
        For J := 1 To High(Ps) Do
        Begin
          Tmp := Ps[J];
          I := J - 1;
          While (I >= 0) And (Ps[I].Path > Tmp.Path) Do
          Begin
            Ps[I + 1] := Ps[I];
            Dec(I);
          End;
          Ps[I + 1] := Tmp;
        End;
        For J := 0 To High(Ps) Do
        Begin
          Line := '<path';
          Line := Line + XmlAttrLine('action', Ps[J].Action);
          If Ps[J].PropMods <> '' Then Line := Line + XmlAttrLine('prop-mods', Ps[J].PropMods);
          If Ps[J].TextMods <> '' Then Line := Line + XmlAttrLine('text-mods', Ps[J].TextMods);
          Line := Line + XmlAttrLine('kind', KindWord(Ps[J].Kind));
          If Ps[J].CopyPath <> '' Then
          Begin
            Line := Line + XmlAttrLine('copyfrom-path', U2N(Ps[J].CopyPath));
            Line := Line + XmlAttrLine('copyfrom-rev', IStr(Ps[J].CopyRev));
          End;
          WrLn(Line + '>' + XmlEscape(U2N(Ps[J].Path)) + '</path>');
        End;
        WrLn('</paths>');
      End;
      If E.HasMsg And Not OptQuiet Then WrLn('<msg>' + XmlEscape(U2N(E.Msg)) + '</msg>');
      If (Length(E.RevProps) > 0) Then
      Begin
        WrLn('<revprops>');
        For J := 0 To High(E.RevProps) Do
          WrLn('<property' + XmlAttrLine('name', E.RevProps[J].Name) + '>' + XmlEscape(U2N(E.RevProps[J].Value)) + '</property>');
        WrLn('</revprops>');
      End;
      WrLn('</logentry>');
      Continue;
    End;
    WrLn(LOG_SEP);
    If E.HasAuthor Then Au := U2N(E.Author) Else Au := Tr('(no author)');
    If E.HasDate Then Dt := HumanDate(E.Date) Else Dt := Tr('(no date)');
    Line := 'r' + IStr(E.Rev) + ' | ' + Au + ' | ' + Dt;
    If Not OptQuiet Then
    Begin
      If E.HasMsg Then Line := Line + ' | ' + LinesWord(MsgLines(E.Msg))
      Else Line := Line + ' | ' + LinesWord(1);
    End;
    WrLn(Line);
    If OptVerbose And (Length(E.Paths) > 0) Then
    Begin
      WrLn(Tr('Changed paths:'));
      Ps := E.Paths;
      For J := 1 To High(Ps) Do
      Begin
        Tmp := Ps[J];
        I := J - 1;
        While (I >= 0) And (Ps[I].Path > Tmp.Path) Do
        Begin
          Ps[I + 1] := Ps[I];
          Dec(I);
        End;
        Ps[I + 1] := Tmp;
      End;
      For J := 0 To High(Ps) Do
      Begin
        Line := '   ' + Ps[J].Action + ' ' + U2N(Ps[J].Path);
        If Ps[J].CopyPath <> '' Then
          Line := Line + Fmt2(Tr(' (from %s:%s)'), U2N(Ps[J].CopyPath), IStr(Ps[J].CopyRev));
        WrLn(Line);
      End;
    End;
    If Length(E.RevProps) > 0 Then
    Begin
      WrLn(Tr('Properties:'));
      For J := 0 To High(E.RevProps) Do
      Begin
        WrLn('  ' + E.RevProps[J].Name);
        WrLn('    ' + ReplaceAll(U2N(E.RevProps[J].Value), #10, #10'    '));
      End;
    End;
    If Not OptQuiet Then
    Begin
      WrLn('');
      If E.HasMsg Then WrLn(U2N(E.Msg)) Else WrLn('');
    End;
  End;
  If OptXml Then
  Begin
    If Not OptIncremental Then WrLn('</log>');
  End
  Else If (Length(Ents) > 0) Or Not OptIncremental Then
  Begin
    If Not OptIncremental Then WrLn(LOG_SEP);
  End;
End;

{ ---- list ---- }

Procedure CmdList;
Var A : TStrArr; K : LongInt; T : TTarget; Rel : AnsiString; Peg, Rev, Depth : LongInt; D : TDirent;
    Lks : TLocks; LsMissing : Boolean;
  Function LockedChar(Const P : AnsiString) : AnsiString;
  Var Z : LongInt;
  Begin
    Result := ' ';
    For Z := 0 To High(Lks) Do
      If Lks[Z].Path = P Then Result := 'O';
  End;
  Procedure Show(Const Name : AnsiString; Const E : TDirent; Const Full : AnsiString);
  Var Nm, Sz, Au : AnsiString;
  Begin
    Nm := U2N(Name);
    If OptXml Then
    Begin
      WrLn('<entry' + XmlAttrLine('kind', KindWord(E.Kind)) + '>');
      WrLn('<name>' + XmlEscape(Nm) + '</name>');
      If E.Kind = NK_FILE Then WrLn('<size>' + Int64Str(E.Size) + '</size>');
      WrLn('<commit' + XmlAttrLine('revision', IStr(E.CRev)) + '>');
      If E.CAuthor <> '' Then WrLn('<author>' + XmlEscape(U2N(E.CAuthor)) + '</author>');
      If E.CDate <> '' Then WrLn('<date>' + E.CDate + '</date>');
      WrLn('</commit>');
      WrLn('</entry>');
      Exit;
    End;
    If E.Kind = NK_DIR Then
    Begin
      If Nm = '' Then Nm := '.';
      Nm := Nm + '/';
    End;
    If OptVerbose Then
    Begin
      If E.Kind = NK_DIR Then Sz := '' Else Sz := Int64Str(E.Size);
      Au := U2N(E.CAuthor);
      If Length(Au) > 8 Then Au := Copy(Au, 1, 8);
      WrLn(PadLeft(IStr(E.CRev), 7) + ' ' + PadRight(Au, 8) + ' ' + LockedChar(Full) + ' ' + PadLeft(Sz, 10) + ' ' +
        PadLeft(LsDate(E.CDate), 12) + ' ' + Nm);
    End
    Else WrLn(Nm);
  End;
  Procedure Walk(Const R, Prefix : AnsiString; Level : LongInt);
  Var Ents : TDirents; Pr : TProps; FR, Z : LongInt;
  Begin
    RaGetDir(R, Rev, False, Ents, Pr, FR);
    For Z := 0 To High(Ents) Do
    Begin
      If (Depth = DP_FILES) And (Ents[Z].Kind = NK_DIR) Then Continue;
      Show(RJoin(Prefix, Ents[Z].Name), Ents[Z], '/' + RJoin(R, Ents[Z].Name));
      If (Ents[Z].Kind = NK_DIR) And (Depth = DP_INFINITY) Then
        Walk(RJoin(R, Ents[Z].Name), RJoin(Prefix, Ents[Z].Name), Level + 1);
    End;
  End;
Begin
  A := TargetArgs;
  LsMissing := False;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_IMMEDIATES;
  If OptXml Then
  Begin
    If Not OptIncremental Then XmlHeader;
    If Not OptIncremental Then WrLn('<lists>');
  End;
  For K := 0 To High(A) Do
  Begin
    RemoteOf(A[K], T, Rel, Peg, True);
    If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
    Else If Peg >= 0 Then Rev := Peg
    Else Rev := RaLatest;
    If Not RaStat(Rel, Rev, D) Then
    Begin
      Warn(160013, Fmt1(Tr('Path ''%s'' not found'), '/' + U2N(Rel)));
      LsMissing := True;
      Continue;
    End;
    SetLength(Lks, 0);
    If OptVerbose Then RaGetLocks(Rel, DP_INFINITY, Lks);
    If OptXml Then WrLn('<list' + XmlAttrLine('path', T.Disp) + '>');
    If D.Kind = NK_FILE Then Show(RBase(Rel), D, '/' + Rel)
    Else
    Begin
      If OptVerbose And Not OptXml Then Show('', D, '/' + Rel);
      If Depth <> DP_EMPTY Then Walk(Rel, '', 0);
    End;
    If OptXml Then WrLn('</list>');
  End;
  If OptXml And Not OptIncremental Then WrLn('</lists>');
  If LsMissing Then Fatal(200009, Tr('Could not list all targets because some targets don''t exist'));
End;

{ ---- cat ---- }

Procedure CmdCat;
Var K, Peg, Rev, FRev, NI : LongInt; T : TTarget; Rel, Txt, Md5 : AnsiString; Pr : TProps; CatMissing, CatDirs : Boolean;
Begin
  NeedArgs(1);
  CatMissing := False;
  CatDirs := False;
  For K := 0 To High(Args) Do
  Begin
    If Not IsUrl(Args[K]) And (OptRevCount = 0) Then
    Begin
      { copie de travail : texte de base }
      MakeTarget(Args[K], True, T);
      NI := WcFind(T.Rel);
      If (NI < 0) Or Not NExists(WcNodes[NI]) Then
      Begin
        Warn(200005, Fmt1(Tr('''%s'' is not under version control'), T.AbsP));
        CatMissing := True;
        Continue;
      End;
      If NKind(WcNodes[NI]) = NK_DIR Then
      Begin
        Warn(195007, Fmt1(Tr('''%s'' refers to a directory'), T.AbsP));
        CatDirs := True;
        Continue;
      End;
      If NPristineMd5(WcNodes[NI]) = '' Then
        Fatal(155010, Fmt1(Tr('''%s'' has no pristine version until it is committed'), T.AbsP));
      Txt := PristineRead(NPristineMd5(WcNodes[NI]));
      Pr := NPristineProps(WcNodes[NI]);
      If PropHas(Pr, 'svn:keywords') And Not OptIgnoreKeywords Then
        Txt := SubstKeywords(Txt, PropVal(Pr, 'svn:keywords'), True, NUrl(T.Rel), WcNodes[NI].BCRev, WcNodes[NI].BCDate, WcNodes[NI].BCAuthor);
      FlushOut;
      OutRaw(1, Txt);
      Continue;
    End;
    RemoteOf(Args[K], T, Rel, Peg, False);
    If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
    Else If Peg >= 0 Then Rev := Peg
    Else Rev := RaLatest;
    Case RaCheckPath(Rel, Rev) Of
      NK_NONE : Fatal(160013, Fmt2(Tr('path ''%s'' does not exist in revision %s'), '/' + U2N(Rel), IStr(Rev)));
      NK_DIR : Fatal(195007, Fmt1(Tr('URL ''%s'' refers to a directory'), U2N(T.Url)));
    End;
    RaGetFile(Rel, Rev, True, True, Txt, Pr, FRev, Md5);
    If PropHas(Pr, 'svn:keywords') And Not OptIgnoreKeywords Then
      Txt := SubstKeywords(Txt, PropVal(Pr, 'svn:keywords'), True, T.Url, StrToIntDef(PropVal(Pr, 'svn:entry:committed-rev'), -1),
        PropVal(Pr, 'svn:entry:committed-date'), PropVal(Pr, 'svn:entry:last-author'));
    FlushOut;
    OutRaw(1, Txt);
  End;
  If CatMissing Or CatDirs Then
  Begin
    If CatDirs Then ErrPush(200009, Tr('Could not cat all targets because some targets are directories'));
    If CatMissing Then ErrPush(200009, Tr('Could not cat all targets because some targets are not versioned'));
    ErrPush(200009, Tr('Illegal target for the requested operation'));
    FatalChain;
  End;
End;

{ ---- blame ---- }

Procedure CmdBlame;
Var K, J, I, Peg, StartR, EndR, FRev, W, NK : LongInt; T : TTarget; Rel, Txt, Md5, P, Prev, Line, Au : AnsiString;
    Pr : TProps; Ents : TLogEntries; Paths, Rp : TStrArr; LRev : TIntArr; LAuth, LDate : TStrArr; Old, Nw : TLines;
    MA, MB : TIntArr; NRev_ : TIntArr; NAuth, NDate : TStrArr; RevPath : TStrArr;
Begin
  NeedArgs(1);
  For K := 0 To High(Args) Do
  Begin
    RemoteOf(Args[K], T, Rel, Peg, True);
    NK := -1;
    If Not T.IsUrl Then NK := WcFind(T.Rel);
    StartR := 1;
    If OptRevCount = 2 Then
    Begin
      StartR := RevOf(OptRev1, NK);
      EndR := RevOf(OptRev2, NK);
    End
    Else If OptRevCount = 1 Then EndR := RevOf(OptRev1, NK)
    Else If Peg >= 0 Then EndR := Peg
    Else EndR := RaLatest;
    If RaCheckPath(Rel, EndR) <> NK_FILE Then
      Fatal(195007, Fmt1(Tr('''%s'' is not a file'), T.Disp));
    SetLength(Paths, 1);
    Paths[0] := Rel;
    SetLength(Rp, 3);
    Rp[0] := 'svn:author'; Rp[1] := 'svn:date'; Rp[2] := 'svn:log';
    RaLog(Paths, EndR, StartR, 0, True, False, False, Rp, Ents);
    { chemin du fichier a chaque revision (en remontant les copies) }
    SetLength(RevPath, Length(Ents));
    P := Rel;
    For J := 0 To High(Ents) Do
    Begin
      RevPath[J] := P;
      For I := 0 To High(Ents[J].Paths) Do
        If (Ents[J].Paths[I].CopyPath <> '') And RIsAncestor(RCanon(Ents[J].Paths[I].Path), P) Then
        Begin
          P := RJoin(RCanon(Ents[J].Paths[I].CopyPath), RSkip(RCanon(Ents[J].Paths[I].Path), P));
          Break;
        End;
    End;
    SetLength(LRev, 0);
    SetLength(LAuth, 0);
    SetLength(LDate, 0);
    SetLength(Old, 0);
    Prev := '';
    For J := High(Ents) DownTo 0 Do
    Begin
      RaGetFile(RevPath[J], Ents[J].Rev, True, True, Txt, Pr, FRev, Md5);
      If (MimeIsBinary(Pr) Or LooksBinary(Txt)) And Not OptForce Then
        Fatal(195004, Fmt1(Tr('Cannot calculate blame information for binary file ''%s'''), T.Disp));
      Nw := SplitLines(Txt);
      DiffMatch(Old, Nw, MA, MB);
      SetLength(NRev_, Length(Nw));
      SetLength(NAuth, Length(Nw));
      SetLength(NDate, Length(Nw));
      For I := 0 To High(Nw) Do
        If MB[I] >= 0 Then
        Begin
          NRev_[I] := LRev[MB[I]];
          NAuth[I] := LAuth[MB[I]];
          NDate[I] := LDate[MB[I]];
        End
        Else
        Begin
          NRev_[I] := Ents[J].Rev;
          NAuth[I] := Ents[J].Author;
          NDate[I] := Ents[J].Date;
        End;
      LRev := NRev_;
      LAuth := NAuth;
      LDate := NDate;
      Old := Nw;
      SetLength(NRev_, 0);
      SetLength(NAuth, 0);
      SetLength(NDate, 0);
    End;
    W := 6;
    If Length(IStr(EndR)) > W Then W := Length(IStr(EndR));
    If OptXml Then
    Begin
      XmlHeader;
      WrLn('<blame>');
      WrLn('<target' + XmlAttrLine('path', T.Disp) + '>');
      For I := 0 To High(Old) Do
      Begin
        WrLn('<entry' + XmlAttrLine('line-number', IStr(I + 1)) + '>');
        WrLn('<commit' + XmlAttrLine('revision', IStr(LRev[I])) + '>');
        WrLn('<author>' + XmlEscape(U2N(LAuth[I])) + '</author>');
        WrLn('<date>' + LDate[I] + '</date>');
        WrLn('</commit>');
        WrLn('</entry>');
      End;
      WrLn('</target>');
      WrLn('</blame>');
      Continue;
    End;
    For I := 0 To High(Old) Do
    Begin
      Au := U2N(LAuth[I]);
      If Au = '' Then Au := '         -';
      If OptVerbose Then
        Line := PadLeft(IStr(LRev[I]), W) + ' ' + PadLeft(Au, 10) + ' ' + HumanDate(LDate[I]) + ' '
      Else
      Begin
        If Length(Au) > 10 Then Au := Copy(Au, 1, 10);
        Line := PadLeft(IStr(LRev[I]), W) + ' ' + PadLeft(Au, 10) + ' ';
      End;
      WrLn(Line + LineBody(Old[I]));
    End;
  End;
End;

{ ==================================================================== }
{ 14f : diff, proprietes (propget, propset...), merge, mergeinfo         }
{ ==================================================================== }

Var
  DiffAny : Boolean;

Function PropValDiff(Const Old, New_ : AnsiString; HasOld, HasNew : Boolean) : AnsiString;
Var A, B : TLines; Body : AnsiString;
Begin
  If HasOld Then A := SplitLines(Old) Else SetLength(A, 0);
  If HasNew Then B := SplitLines(New_) Else SetLength(B, 0);
  Body := UnifiedDiffBody(A, B, 1000000, #10);
  Body := ReplaceAll(Body, '\ No newline at end of file', '\ No newline at end of property');
  { "@@ -1 +1 @@" -> "## -1 +1 ##" }
  If StartsWith(Body, '@@') Then
  Begin
    Body := '##' + Copy(Body, 3, Length(Body));
    Body := ReplaceAll(Body, ' @@'#10, ' ##'#10);
  End;
  Result := Body;
End;

{ position du dernier C dans S (0 : absent) }
Function LastPos(C : Char; Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := 0;
  For K := Length(S) DownTo 1 Do
    If S[K] = C Then
    Begin
      Result := K;
      Exit;
    End;
End;

{ svn:mergeinfo : affichage "Merged / Reverse-merged" comme svn }
Function MiBits(Const Spec : AnsiString) : TBoolArr;
Var Parts, AB : TStrArr; K, J, A, B, Mx : LongInt; P : AnsiString;
Begin
  SetLength(Result, 0);
  Parts := SplitStr(Spec, ',');
  Mx := 0;
  For K := 0 To High(Parts) Do
  Begin
    P := ReplaceAll(TrimS(Parts[K]), '*', '');
    If P = '' Then Continue;
    AB := SplitStr(P, '-');
    A := StrToIntDef(AB[0], 0);
    If Length(AB) > 1 Then B := StrToIntDef(AB[1], A) Else B := A;
    If B + 1 > Mx Then
    Begin
      SetLength(Result, B + 1);
      For J := Mx To B Do Result[J] := False;
      Mx := B + 1;
    End;
    For J := A To B Do Result[J] := True;
  End;
End;

Function MiBitsDiff(Const A, B : TBoolArr) : AnsiString;
Var K, F, N : LongInt;
  Function Has(Const X : TBoolArr; I : LongInt) : Boolean;
  Begin
    Result := (I < Length(X)) And X[I];
  End;
Begin
  Result := '';
  N := Length(A);
  K := 0;
  While K < N Do
  Begin
    If Has(A, K) And Not Has(B, K) Then
    Begin
      F := K;
      While (K + 1 < N) And Has(A, K + 1) And Not Has(B, K + 1) Do Inc(K);
      If Result <> '' Then Result := Result + ',';
      If F = K Then Result := Result + IStr(F) Else Result := Result + IStr(F) + '-' + IStr(K);
    End;
    Inc(K);
  End;
End;

Function MergeinfoDiff(Const Old, New_ : AnsiString) : AnsiString;
Var OL, NL, Paths, OS, NS : TStrArr; K, ND, NA : LongInt; P, Dl, Ad, Txt : AnsiString; E : TBoolArr;
  Procedure Split(Const V : AnsiString; Var L : TStrArr);
  Var Q : TStrArr; Z, C : LongInt;
  Begin
    SetLength(L, 0);
    Q := SplitStr(ReplaceAll(V, #13, ''), #10);
    For Z := 0 To High(Q) Do
    Begin
      C := LastPos(':', Q[Z]);
      If C <= 1 Then Continue;
      AddStr(L, Q[Z]);
    End;
  End;
  Function SpecOf(Const L : TStrArr; Const Pa : AnsiString) : AnsiString;
  Var Z, C : LongInt;
  Begin
    Result := '';
    For Z := 0 To High(L) Do
    Begin
      C := LastPos(':', L[Z]);
      If Copy(L[Z], 1, C - 1) = Pa Then Result := Copy(L[Z], C + 1, Length(L[Z]));
    End;
  End;
Begin
  Split(Old, OL);
  Split(New_, NL);
  SetLength(Paths, 0);
  For K := 0 To High(NL) Do AddUnique(Paths, Copy(NL[K], 1, LastPos(':', NL[K]) - 1));
  For K := 0 To High(OL) Do AddUnique(Paths, Copy(OL[K], 1, LastPos(':', OL[K]) - 1));
  Dl := ''; Ad := ''; ND := 0; NA := 0;
  SetLength(E, 0);
  For K := 0 To High(Paths) Do
  Begin
    P := Paths[K];
    Txt := MiBitsDiff(MiBits(SpecOf(OL, P)), MiBits(SpecOf(NL, P)));
    If Txt <> '' Then
    Begin
      Dl := Dl + '   ' + Fmt2(Tr('Reverse-merged %s:r%s'), P, Txt) + #10;
      Inc(ND);
    End;
    Txt := MiBitsDiff(MiBits(SpecOf(NL, P)), MiBits(SpecOf(OL, P)));
    If Txt <> '' Then
    Begin
      Ad := Ad + '   ' + Fmt2(Tr('Merged %s:r%s'), P, Txt) + #10;
      Inc(NA);
    End;
  End;
  SetLength(OS, 0); SetLength(NS, 0);
  Result := '## -0,' + IStr(ND) + ' +0,' + IStr(NA) + ' ##' + #10 + Dl + Ad;
End;

{ en-tete "Index:" d'un fichier }
Procedure DiffHeader(Const Disp, OldLabel, NewLabel : AnsiString; Full : Boolean);
Begin
  WrLn('Index: ' + Disp);
  WrLn('===================================================================');
  If Full Then
  Begin
    WrLn('--- ' + Disp + #9 + OldLabel);
    WrLn('+++ ' + Disp + #9 + NewLabel);
  End;
End;

{ affiche les differences d'un noeud }
Var DiffCopyHdr : Boolean;   { copie sans changement : en-tete seul (comme svn) }

Procedure ShowNodeDiff(Const Disp : AnsiString; Kind : LongInt; Const OldT, NewT : AnsiString; HasOld, HasNew : Boolean;
  Const OldLabel, NewLabel : AnsiString; Const OldP, NewP : TProps);
Var Body, Mime, V, Pn : AnsiString; Bin, Hdr, PChg, TChg : Boolean; K : LongInt; Names : TStrArr; OP, NP : TProps;
Begin
  SetLength(OP, 0);
  SetLength(NP, 0);
  For K := 0 To High(OldP) Do
    If IsRegularProp(OldP[K].Name) Then PropPut(OP, OldP[K].Name, OldP[K].Value);
  For K := 0 To High(NewP) Do
    If IsRegularProp(NewP[K].Name) Then PropPut(NP, NewP[K].Name, NewP[K].Value);
  PChg := Not PropsEqual(OP, NP);
  TChg := (Kind = NK_FILE) And ((HasOld <> HasNew) Or (OldT <> NewT));
  If OptSummarize Then
  Begin
    If Not TChg And Not PChg And HasOld And HasNew Then Exit;
    If Not HasOld Then V := 'A' Else If Not HasNew Then V := 'D' Else If TChg Then V := 'M' Else V := ' ';
    If PChg And HasOld And HasNew Then V := V + 'M' Else V := V + ' ';
    If OptXml Then
    Begin
      Case V[1] Of
        'A' : Pn := 'added';
        'D' : Pn := 'deleted';
        'M' : Pn := 'modified';
      Else
        Pn := 'none';
      End;
      If PChg And HasOld And HasNew Then V := 'modified' Else V := 'none';
      WrLn('<path' + XmlAttrLine('item', Pn) + XmlAttrLine('props', V) + XmlAttrLine('kind', KindWord(Kind)) + '>' +
        XmlEscape(Disp) + '</path>');
    End
    Else WrLn(V + '      ' + Disp);
    Exit;
  End;
  If Not TChg And Not PChg Then
  Begin
    If DiffCopyHdr And (Kind = NK_FILE) And Not OptPropsOnly Then
    Begin
      WrLn('Index: ' + Disp);
      WrLn('===================================================================');
    End;
    Exit;
  End;
  If OptPropsOnly Then TChg := False;
  If Not TChg And Not PChg Then Exit;
  If (Not HasNew) And OptNoDiffDeleted Then
  Begin
    DiffHeader(Disp, OldLabel, NewLabel, False);
    WrLn(Tr('(deleted)'));
    Exit;
  End;
  Hdr := False;
  If TChg Then
  Begin
    Mime := PropVal(NP, 'svn:mime-type');
    If Mime = '' Then Mime := PropVal(OP, 'svn:mime-type');
    Bin := MimeIsBinary(NP) Or MimeIsBinary(OP) Or LooksBinary(OldT) Or LooksBinary(NewT);
    If Bin And Not OptForce Then
    Begin
      DiffHeader(Disp, OldLabel, NewLabel, False);
      WrLn(Tr('Cannot display: file marked as a binary type.'));
      If Mime = '' Then Mime := 'application/octet-stream';
      WrLn('svn:mime-type = ' + Mime);
      Hdr := True;
    End
    Else
    Begin
      Body := UnifiedDiffBody(SplitLines(OldT), SplitLines(NewT), 3, #10);
      If (Body <> '') Or Not HasOld Or Not HasNew Then
      Begin
        DiffHeader(Disp, OldLabel, NewLabel, Body <> '');
        Wr(Body);
        Hdr := True;
      End;
    End;
  End;
  If PChg Then
  Begin
    If Not Hdr Then DiffHeader(Disp, OldLabel, NewLabel, True);
    WrLn('');
    WrLn(Fmt1(Tr('Property changes on: %s'), Disp));
    WrLn('___________________________________________________________________');
    SetLength(Names, 0);
    For K := 0 To High(OP) Do AddUnique(Names, OP[K].Name);
    For K := 0 To High(NP) Do AddUnique(Names, NP[K].Name);
    SortStrArr(Names, False);
    For K := 0 To High(Names) Do
    Begin
      Pn := Names[K];
      If PropHas(OP, Pn) And PropHas(NP, Pn) And (PropVal(OP, Pn) = PropVal(NP, Pn)) Then Continue;
      If Not PropHas(OP, Pn) Then WrLn(Fmt1(Tr('Added: %s'), Pn))
      Else If Not PropHas(NP, Pn) Then WrLn(Fmt1(Tr('Deleted: %s'), Pn))
      Else WrLn(Fmt1(Tr('Modified: %s'), Pn));
      If Pn = 'svn:mergeinfo' Then Wr(U2N(MergeinfoDiff(PropVal(OP, Pn), PropVal(NP, Pn))))
      Else Wr(U2N(PropValDiff(PropVal(OP, Pn), PropVal(NP, Pn), PropHas(OP, Pn), PropHas(NP, Pn))));
    End;
  End;
  DiffAny := True;
End;

Function RevLabel(R : LongInt) : AnsiString;
Begin
  Result := Fmt1(Tr('(revision %s)'), IStr(R));
End;

{ texte du depot d'un noeud de travail }
Function WorkText(K : LongInt; Var Has : Boolean) : AnsiString;
Begin
  Result := WorkingRepoText(WcNodes[K], Has);
End;

{ copie de travail : BASE (ou revision Rev si >= 0) contre le travail }
Procedure DiffWcNode(Const T : TTarget; J, Depth : LongInt);
Var N : TNode; OldT, NewT, OLab, NLab : AnsiString; HO, HN : Boolean; OP, NP : TProps;
Begin
  Repeat
    N := WcNodes[J];
    If Not WithinDepth(T.Rel, N.Path, NKind(N), Depth) Then Break;
    If (Length(OptChangelists) > 0) And (IndexStr(OptChangelists, N.Changelist) < 0) Then Break;
    NLab := Tr('(working copy)');
    If N.WOp = OP_DELETE Then
    Begin
      If (N.BKind <> NK_FILE) Or (N.BPresence <> PR_NORMAL) Then Break;
      OldT := PristineRead(N.BMd5);
      OLab := RevLabel(N.BRev);
      SetLength(NP, 0);
      ShowNodeDiff(CwdDisp(N.Path), NK_FILE, OldT, '', True, False, OLab, Tr('(nonexistent)'), N.BProps, NP);
      Break;
    End;
    If Not NExists(N) Then Break;
    If (NKind(N) = NK_FILE) And Not FileExists(WcLocal(N.Path)) Then Break;
    HO := True;
    If (N.WOp = OP_ADD) Or (N.WOp = OP_REPLACE) Then
    Begin
      If N.WCopied And Not OptShowCopiesAsAdds Then
      Begin
        OLab := RevLabel(N.CopyRev);
        OldT := '';
        If NKind(N) = NK_FILE Then OldT := PristineRead(N.WMd5);
        OP := PropsCopy(N.WProps);
      End
      Else
      Begin
        HO := False;
        OLab := Tr('(nonexistent)');
        OldT := '';
        SetLength(OP, 0);
      End;
    End
    Else
    Begin
      OLab := RevLabel(N.BRev);
      OldT := '';
      If (NKind(N) = NK_FILE) Then
      Begin
        If NTextModified(WcNodes[J]) Then OldT := PristineRead(N.BMd5) Else OldT := #1;
      End;
      OP := PropsCopy(N.BProps);
    End;
    NP := NActualProps(N);
    If NKind(N) = NK_FILE Then
    Begin
      If OldT = #1 Then
      Begin
        OldT := '';
        NewT := '';
      End
      Else NewT := WorkText(J, HN);
    End
    Else NewT := '';
    DiffCopyHdr := N.WCopied And N.WOpRoot And HO;
    ShowNodeDiff(CwdDisp(N.Path), NKind(N), OldT, NewT, HO, True, OLab, NLab, OP, NP);
    DiffCopyHdr := False;
  Until True;
End;

{ copie de travail contre sa base ; un repertoire passe apres son contenu
  (comme svn) }
Procedure DiffWc(Const T : TTarget; Depth : LongInt);
Var F, L, J : LongInt; Stack : TIntArr; N : LongInt;
Begin
  WcRange(T.Rel, F, L);
  SetLength(Stack, 0);
  N := 0;
  For J := F To L - 1 Do
  Begin
    While (N > 0) And Not RIsAncestor(WcNodes[Stack[N - 1]].Path, WcNodes[J].Path) Do
    Begin
      Dec(N);
      DiffWcNode(T, Stack[N], Depth);
    End;
    If NKind(WcNodes[J]) = NK_DIR Then
    Begin
      If N >= Length(Stack) Then SetLength(Stack, N + 8);
      Stack[N] := J;
      Inc(N);
    End
    Else DiffWcNode(T, J, Depth);
  End;
  While N > 0 Do
  Begin
    Dec(N);
    DiffWcNode(T, Stack[N], Depth);
  End;
End;

{ texte et proprietes d'un chemin du depot a une revision ; False si absent }
Function RepoNode(Const Rel : AnsiString; Rev : LongInt; Var Kind : LongInt; Var Txt : AnsiString; Var Pr : TProps) : Boolean;
Var FRev : LongInt; Md5 : AnsiString; Ents : TDirents;
Begin
  Txt := '';
  SetLength(Pr, 0);
  Kind := RaCheckPath(Rel, Rev);
  Result := Kind <> NK_NONE;
  If Kind = NK_FILE Then RaGetFile(Rel, Rev, True, True, Txt, Pr, FRev, Md5)
  Else If Kind = NK_DIR Then RaGetDir(Rel, Rev, True, Ents, Pr, FRev);
End;

{ depot contre depot (ou contre la copie de travail si R2 = -2) }
Procedure DiffRepo(Const T : TTarget; R1, R2 : LongInt; Depth : LongInt);
Var Reps : TReports; K, J, NS : LongInt; BaseRel, AnchorUrl, Target : AnsiString;
    IsFile, VsWc, DirMissing : Boolean; Paths, Stack, Keys : TStrArr; KP, KQ, KT : AnsiString;
  Function NonExist : AnsiString;
  Begin
    Result := Tr('(nonexistent)');
  End;
  Procedure ShowDeletedTree(Const R, D : AnsiString);
  Var Ents : TDirents; Pr, Np : TProps; FR, Z : LongInt; Tx : AnsiString;
  Begin
    RaGetDir(R, R1, False, Ents, Pr, FR);
    For Z := 0 To High(Ents) Do
      If Ents[Z].Kind = NK_DIR Then ShowDeletedTree(RJoin(R, Ents[Z].Name), RJoin(D, Ents[Z].Name))
      Else
      Begin
        RepoNode(RJoin(R, Ents[Z].Name), R1, FR, Tx, Pr);
        SetLength(Np, 0);
        ShowNodeDiff(U2N(RJoin(D, Ents[Z].Name)), NK_FILE, Tx, '', True, False, RevLabel(R1), NonExist, Pr, Np);
      End;
  End;
  Procedure OnePath(Const P : AnsiString);
  Var Rel, Disp, T1, T2, OLab, NLab : AnsiString; P1, P2 : TProps; H1, H2 : Boolean; Kind1, Kind2, NI : LongInt;
  Begin
    If T.IsUrl Then
    Begin
      If IsFile Then Rel := BaseRel Else Rel := RJoin(BaseRel, P);
      Disp := U2N(P);
      If IsFile Then Disp := U2N(Target);
      If Disp = '' Then Disp := '.';
    End
    Else
    Begin
      Rel := RJoin(NReposPath(EdAnchor), RSkip(EdAnchor, P));
      Disp := CwdDisp(P);
    End;
    { repertoire absent d'un cote : svn affiche le chemin sous la cible }
    If DirMissing Then
    Begin
      If T.IsUrl Then Disp := U2N(RSkip(Target, P)) Else Disp := U2N(RSkip(T.Rel, P));
    End;
    H1 := RepoNode(Rel, R1, Kind1, T1, P1);
    NLab := RevLabel(R2);
    { H1 sert ci-dessous pour l'etiquette du cote travail }
    If VsWc Then
    Begin
      NI := WcFind(P);
      H2 := (NI >= 0) And NExists(WcNodes[NI]);
      Kind2 := NK_NONE;
      T2 := '';
      SetLength(P2, 0);
      If H2 Then
      Begin
        Kind2 := NKind(WcNodes[NI]);
        P2 := NActualProps(WcNodes[NI]);
        If Kind2 = NK_FILE Then T2 := WorkText(NI, H2);
        NLab := Tr('(working copy)');
        If Not H1 And (WcNodes[NI].WOp = OP_NONE) And Not NTextModified(WcNodes[NI]) And Not NPropsModified(WcNodes[NI]) Then
          NLab := RevLabel(WcNodes[NI].BRev);
      End;
    End
    Else H2 := RepoNode(Rel, R2, Kind2, T2, P2);
    If H1 Then OLab := RevLabel(R1) Else OLab := NonExist;
    If Not H2 Then NLab := NonExist;
    If (Kind1 = NK_DIR) And Not H2 Then
    Begin
      ShowDeletedTree(Rel, Disp);
      Exit;
    End;
    If H1 And H2 And (Kind1 <> Kind2) Then Exit;
    If H2 Then Kind1 := Kind2;
    If Not H1 And Not H2 Then Exit;
    ShowNodeDiff(Disp, Kind1, T1, T2, H1, H2, OLab, NLab, P1, P2);
  End;
Begin
  VsWc := R2 = -2;
  BaseRel := RaRel(T.Url);
  K := RaCheckPath(BaseRel, R1);
  IsFile := K = NK_FILE;
  DirMissing := False;
  If (K = NK_NONE) And (R2 >= 0) And (RaCheckPath(BaseRel, R2) = NK_DIR) Then DirMissing := True;
  If (K = NK_DIR) And (R2 >= 0) And (RaCheckPath(BaseRel, R2) = NK_NONE) Then DirMissing := True;
  If Not IsFile And (R2 >= 0) Then IsFile := RaCheckPath(BaseRel, R2) = NK_FILE;
  If IsFile Or DirMissing Then
  Begin
    AnchorUrl := UrlDirName(T.Url);
    Target := UrlDecode(UrlBaseName(T.Url));
  End
  Else
  Begin
    AnchorUrl := T.Url;
    Target := '';
  End;
  EdReset(EM_DIFF);
  If T.IsUrl Then EdAnchor := '' Else If IsFile Or DirMissing Then EdAnchor := RDir(T.Rel) Else EdAnchor := T.Rel;
  If DirMissing Then BaseRel := RDir(BaseRel);
  If VsWc Then
  Begin
    BuildReport(T.Rel, Reps, False);
    RaUpdate('diff', AnchorUrl, Target, R1, Depth, T.Url, OptIgnoreAncestry, False, Reps);
  End
  Else
  Begin
    SetLength(Reps, 0);
    RepAdd(Reps, 0, '', R1, Depth, False, '', '');
    RaUpdate('diff', AnchorUrl, Target, R2, Depth, T.Url, OptIgnoreAncestry, False, Reps);
  End;
  { chemins modifies (en ordre) }
  SetLength(Paths, 0);
  For K := 0 To High(DcPath) Do AddStr(Paths, DcPath[K]);
  If VsWc Then
  Begin
    { contenu des repertoires absents de R1, et modifications locales }
    For J := 0 To WcCount - 1 Do
      If RIsAncestor(T.Rel, WcNodes[J].Path) And WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) Then
      Begin
        If (WcNodes[J].WOp <> OP_NONE) Or NPropsModified(WcNodes[J]) Or NTextModified(WcNodes[J]) Then
          AddUnique(Paths, WcNodes[J].Path)
        Else
          For K := 0 To High(DcPath) Do
            If (DcPath[K] <> WcNodes[J].Path) And RIsAncestor(DcPath[K], WcNodes[J].Path) Then
              AddUnique(Paths, WcNodes[J].Path);
      End;
  End;
  SortPaths(Paths);
  { dans un repertoire, les suppressions passent en premier (ordre de svn) ;
    contre la copie de travail, ce qui manque dans R1 passe en dernier }
  SetLength(Keys, Length(Paths));
  For K := 0 To High(Paths) Do
  Begin
    Keys[K] := '';
    KP := Paths[K];
    While KP <> '' Do
    Begin
      J := IndexStr(DcPath, KP);
      If VsWc Then
      Begin
        NS := WcFind(KP);
        If ((J >= 0) And (DcAction[J + 1] = 'D')) Or ((J < 0) And (NS >= 0) And (WcNodes[NS].WOp = OP_ADD)) Then KQ := '1' Else KQ := '0';
      End
      Else If (J >= 0) And (DcAction[J + 1] = 'D') Then KQ := '0' Else KQ := '1';
      If Keys[K] = '' Then Keys[K] := KQ + RBase(KP) Else Keys[K] := KQ + RBase(KP) + '/' + Keys[K];
      KP := RDir(KP);
    End;
  End;
  For K := 1 To High(Paths) Do
  Begin
    KQ := Paths[K];
    KT := Keys[K];
    J := K - 1;
    While (J >= 0) And (PathCmp(Keys[J], KT) > 0) Do
    Begin
      Paths[J + 1] := Paths[J];
      Keys[J + 1] := Keys[J];
      Dec(J);
    End;
    Paths[J + 1] := KQ;
    Keys[J + 1] := KT;
  End;
  { un repertoire passe apres son contenu }
  SetLength(Stack, 0);
  NS := 0;
  For K := 0 To High(Paths) Do
  Begin
    While (NS > 0) And Not ((Stack[NS - 1] <> Paths[K]) And RIsAncestor(Stack[NS - 1], Paths[K])) Do
    Begin
      Dec(NS);
      OnePath(Stack[NS]);
    End;
    If NS >= Length(Stack) Then SetLength(Stack, NS + 8);
    Stack[NS] := Paths[K];
    Inc(NS);
  End;
  While NS > 0 Do
  Begin
    Dec(NS);
    OnePath(Stack[NS]);
  End;
End;

Procedure ParseDiffExtensions;
Var K : LongInt; W : TStrArr;
Begin
  DfIgnoreSpace := 0;
  DfIgnoreEol := False;
  For K := 0 To High(OptExtensions) Do
  Begin
    W := SplitWords(OptExtensions[K]);
    If IndexStr(W, '-b') >= 0 Then DfIgnoreSpace := 1;
    If IndexStr(W, '--ignore-space-change') >= 0 Then DfIgnoreSpace := 1;
    If IndexStr(W, '-w') >= 0 Then DfIgnoreSpace := 2;
    If IndexStr(W, '--ignore-all-space') >= 0 Then DfIgnoreSpace := 2;
    If IndexStr(W, '--ignore-eol-style') >= 0 Then DfIgnoreEol := True;
  End;
End;

Procedure CmdDiff;
Var A : TStrArr; K, R1, R2, Depth, NK : LongInt; T : TTarget; Peg : TRevSpec;
Begin
  ParseDiffExtensions;
  A := TargetArgs;
  If OptOld <> '' Then
  Begin
    SetLength(A, 1);
    A[0] := OptOld;
  End;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth Else Depth := DP_INFINITY;
  If OptSummarize And OptXml Then
  Begin
    XmlHeader;
    WrLn('<diff>');
    WrLn('<paths>');
  End;
  { svn diff URL1[@N] URL2[@M] : comparaison de deux URL }
  If (Length(A) = 2) And IsUrl(A[0]) And IsUrl(A[1]) And (OptRevCount = 0) Then
    Fatal(205000, Tr('Zero SVN: comparing two different URLs is not supported; use -r N:M URL'));
  For K := 0 To High(A) Do
  Begin
    MakeTarget(A[K], Not IsUrl(A[K]), T);
    NK := -1;
    If Not T.IsUrl Then
    Begin
      NK := WcFind(T.Rel);
      If NK < 0 Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    End;
    R1 := -1;
    R2 := -1;
    If Length(OptChanges) > 0 Then
    Begin
      If OptChanges[0] > 0 Then
      Begin
        R1 := OptChanges[0] - 1;
        R2 := OptChanges[0];
      End
      Else
      Begin
        R1 := -OptChanges[0];
        R2 := R1 - 1;
      End;
    End
    Else If OptRevCount = 0 Then
    Begin
      If T.IsUrl Then
        Fatal(195002, Tr('Not all required revisions are specified'));
      DiffWc(T, Depth);
      Continue;
    End;
    If T.IsUrl Then RaOpen(T.Url)
    Else
    Begin
      If Not WcNodes[NK].HasBase Then Fatal(155010, Fmt1(Tr('''%s'' has no base revision until it is committed'), T.AbsP));
      T.Url := NUrl(T.Rel);
      RaOpen(T.Url);
    End;
    If Length(OptChanges) = 0 Then
    Begin
      R1 := RevOf(OptRev1, NK);
      If OptRevCount = 2 Then R2 := RevOf(OptRev2, NK)
      Else If T.IsUrl Then R2 := RaLatest
      Else R2 := -2;
      If (OptRevCount = 1) And (OptRev1.Kind = RV_BASE) And Not T.IsUrl Then
      Begin
        DiffWc(T, Depth);
        Continue;
      End;
    End;
    If PegSpec(T, Peg) Then ;
    DiffRepo(T, R1, R2, Depth);
  End;
  If OptSummarize And OptXml Then
  Begin
    WrLn('</paths>');
    WrLn('</diff>');
  End;
  If WcLoaded Then WcSave;
End;

{ ---- proprietes ---- }

Function CanonProp(Const Name, Value0 : AnsiString; Const Disp : AnsiString; Kind : LongInt) : AnsiString;
Var V : AnsiString;
Begin
  V := Value0;
  If (Name = 'svn:executable') Or (Name = 'svn:needs-lock') Or (Name = 'svn:special') Then V := '*'
  Else If (Name = 'svn:eol-style') Or (Name = 'svn:mime-type') Or (Name = 'svn:keywords') Then
  Begin
    V := TrimS(V);
    If (Name = 'svn:eol-style') And (V <> 'native') And (V <> 'LF') And (V <> 'CR') And (V <> 'CRLF') Then
      Fatal(135000, Fmt1(Tr('Unrecognized line ending style ''%s'''), V) + Fmt1(Tr(' for ''%s'''), Disp));
  End
  Else If (Name = 'svn:ignore') Or (Name = 'svn:global-ignores') Or (Name = 'svn:externals') Or (Name = 'svn:auto-props') Then
  Begin
    V := ReplaceAll(V, #13#10, #10);
    If (V <> '') And (V[Length(V)] <> #10) Then V := V + #10;
  End;
  If (Kind = NK_FILE) And ((Name = 'svn:ignore') Or (Name = 'svn:externals') Or (Name = 'svn:global-ignores') Or
    (Name = 'svn:auto-props')) Then
    Fatal(200009, Fmt2(Tr('Cannot set ''%s'' on a file (''%s'')'), Name, Disp));
  If (Kind = NK_DIR) And ((Name = 'svn:executable') Or (Name = 'svn:eol-style') Or (Name = 'svn:keywords') Or
    (Name = 'svn:mime-type') Or (Name = 'svn:needs-lock')) Then
    Fatal(200009, Fmt2(Tr('Cannot set ''%s'' on a directory (''%s'')'), Name, Disp));
  If StartsWith(Name, 'svn:') And Not OptForce And (Name <> 'svn:executable') And (Name <> 'svn:needs-lock') And
    (Name <> 'svn:special') And (Name <> 'svn:eol-style') And (Name <> 'svn:mime-type') And (Name <> 'svn:keywords') And
    (Name <> 'svn:ignore') And (Name <> 'svn:global-ignores') And (Name <> 'svn:externals') And (Name <> 'svn:auto-props') And
    (Name <> 'svn:mergeinfo') Then
    Fatal(195011, Fmt1(Tr('''%s'' is not a valid svn: property name; use ''--force'' to set it'), Name));
  Result := V;
End;

Function RevpropRev : LongInt;
Begin
  If OptRevCount = 0 Then Fatal(205001, Tr('Must specify the revision as a number, a date or ''HEAD'' when operating on a revision property'));
  Result := RevOf(OptRev1, -1);
End;

Procedure RevpropOpen(Const A : TStrArr; First : LongInt);
Var T : TTarget;
Begin
  If Length(A) > First Then
  Begin
    MakeTarget(A[First], Not IsUrl(A[First]), T);
    If T.IsUrl Then RaOpen(T.Url) Else RaOpen(WcRepos);
  End
  Else
  Begin
    MakeTarget('.', True, T);
    RaOpen(WcRepos);
  End;
End;

Procedure CmdPropset(Del : Boolean);
Var Name, Value, Disp : AnsiString; K, First, F, L, J, Depth, Rev : LongInt; T : TTarget; Pr : TProps; Found : Boolean;
Begin
  If Del Then NeedArgs(1) Else If OptFile <> '' Then NeedArgs(1) Else NeedArgs(2);
  Name := Args[0];
  If Del Then
  Begin
    Value := '';
    First := 1;
  End
  Else If OptFile <> '' Then
  Begin
    If Not FileRead(OptFile, Value) Then Fatal(2, Fmt1(Tr('Can''t open file ''%s'''), OptFile));
    First := 1;
  End
  Else
  Begin
    Value := Args[1];
    If Not IsUtf8(Value) Then Value := N2U(Value);
    First := 2;
  End;
  If OptRevprop Then
  Begin
    RevpropOpen(Args, First);
    Rev := RevpropRev;
    RaRevPropSet(Rev, Name, Value, Del);
    If Not OptQuiet Then
    Begin
      If Del Then WrLn(Fmt2(Tr('property ''%s'' deleted from repository revision %s'), Name, IStr(Rev)))
      Else WrLn(Fmt2(Tr('property ''%s'' set on repository revision %s'), Name, IStr(Rev)));
    End;
    Exit;
  End;
  If Length(Args) <= First Then
    Fatal(205001, Tr('Explicit target argument required'));
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_EMPTY;
  For K := First To High(Args) Do
  Begin
    If IsUrl(Args[K]) Then
      Fatal(200007, Fmt1(Tr('Setting property on non-local targets (''%s'') is not supported'), Args[K]));
    MakeTarget(Args[K], True, T);
    WcRange(T.Rel, F, L);
    If (F >= L) Or Not NExists(WcNodes[F]) Or (WcNodes[F].Path <> T.Rel) Then
      Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    For J := F To L - 1 Do
    Begin
      If Not WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) Then Continue;
      If Not NExists(WcNodes[J]) Then Continue;
      Disp := DispOf(T, WcNodes[J].Path);
      Pr := NActualProps(WcNodes[J]);
      If Del Then
      Begin
        Found := PropHas(Pr, Name);
        If Not Found Then
        Begin
          If J = F Then
            Warn(200017, Fmt2(Tr('Attempting to delete nonexistent property ''%s'' on ''%s'''), Name, Disp));
          Continue;
        End;
        PropRemove(Pr, Name);
        NSetActualProps(WcNodes[J], Pr);
        If Not OptQuiet Then WrLn(Fmt2(Tr('property ''%s'' deleted from ''%s''.'), Name, Disp));
      End
      Else
      Begin
        If (J > F) And (Depth <> DP_EMPTY) And (((Name = 'svn:ignore') And (NKind(WcNodes[J]) = NK_FILE)) Or
          ((Name = 'svn:executable') And (NKind(WcNodes[J]) = NK_DIR)) Or ((Name = 'svn:eol-style') And (NKind(WcNodes[J]) = NK_DIR))) Then Continue;
        PropPut(Pr, Name, CanonProp(Name, Value, Disp, NKind(WcNodes[J])));
        NSetActualProps(WcNodes[J], Pr);
        If Not OptQuiet Then WrLn(Fmt2(Tr('property ''%s'' set on ''%s'''), Name, Disp));
      End;
    End;
  End;
  WcSave;
End;

Procedure CmdPropgetList(IsList : Boolean);
Var Name : AnsiString; K, First, F, L, J, Depth, Rev, Peg, Kind, Z : LongInt; T : TTarget; Pr : TProps;
    Rel, V, Disp, Txt : AnsiString; Multi : Boolean; Ents : TDirents; Many : Boolean;
  Procedure ShowProps(Const Disp_ : AnsiString; Const P : TProps; IsUrl_ : Boolean);
  Var Q2 : LongInt; Reg : TProps;
  Begin
    SetLength(Reg, 0);
    For Q2 := 0 To High(P) Do
      If IsRegularProp(P[Q2].Name) Then PropPut(Reg, P[Q2].Name, P[Q2].Value);
    If IsList Then
    Begin
      If Length(Reg) = 0 Then Exit;
      If OptXml Then
      Begin
        WrLn('<target' + XmlAttrLine('path', Disp_) + '>');
        For Q2 := 0 To High(Reg) Do
          If OptVerbose Then WrLn('<property' + XmlAttrLine('name', Reg[Q2].Name) + '>' + XmlEscape(U2N(Reg[Q2].Value)) + '</property>')
          Else WrLn('<property' + XmlAttrLine('name', Reg[Q2].Name) + '/>');
        WrLn('</target>');
        Exit;
      End;
      If Not OptQuiet Then WrLn(Fmt1(Tr('Properties on ''%s'':'), Disp_));
      For Q2 := 0 To High(Reg) Do
      Begin
        WrLn('  ' + Reg[Q2].Name);
        If OptVerbose Then
          WrLn('    ' + ReplaceAll(U2N(Reg[Q2].Value), #10, #10'    '));
      End;
      Exit;
    End;
    If Not PropHas(Reg, Name) Then Exit;
    V := U2N(PropVal(Reg, Name));
    If OptXml Then
    Begin
      WrLn('<target' + XmlAttrLine('path', Disp_) + '>');
      WrLn('<property' + XmlAttrLine('name', Name) + '>' + XmlEscape(V) + '</property>');
      WrLn('</target>');
      Exit;
    End;
    If OptVerbose Then
    Begin
      WrLn(Fmt1(Tr('Properties on ''%s'':'), Disp_));
      WrLn('  ' + Name);
      WrLn('    ' + ReplaceAll(V, #10, #10'    '));
    End
    Else If Multi Then WrLn(Disp_ + ' - ' + V)
    Else If OptNoNewline Or OptStrict Then Wr(V)
    Else WrLn(V);
  End;
Begin
  If IsList Then
  Begin
    First := 0;
    Name := '';
  End
  Else
  Begin
    NeedArgs(1);
    Name := Args[0];
    First := 1;
  End;
  If OptXml Then
  Begin
    XmlHeader;
    WrLn('<properties>');
  End;
  If OptRevprop Then
  Begin
    RevpropOpen(Args, First);
    Rev := RevpropRev;
    RaRevPropList(Rev, Pr);
    If IsList Then
    Begin
      If OptXml Then WrLn('<revprops' + XmlAttrLine('rev', IStr(Rev)) + '>')
      Else WrLn(Fmt1(Tr('Unversioned properties on revision %s:'), IStr(Rev)));
      For K := 0 To High(Pr) Do
        If OptXml Then
        Begin
          If OptVerbose Then WrLn('<property' + XmlAttrLine('name', Pr[K].Name) + '>' + XmlEscape(U2N(Pr[K].Value)) + '</property>')
          Else WrLn('<property' + XmlAttrLine('name', Pr[K].Name) + '/>');
        End
        Else
        Begin
          WrLn('  ' + Pr[K].Name);
          If OptVerbose Then WrLn('    ' + ReplaceAll(U2N(Pr[K].Value), #10, #10'    '));
        End;
      If OptXml Then WrLn('</revprops>');
    End
    Else If PropHas(Pr, Name) Then
    Begin
      If OptXml Then
        WrLn('<revprops' + XmlAttrLine('rev', IStr(Rev)) + '>'#10'<property' + XmlAttrLine('name', Name) + '>' +
          XmlEscape(U2N(PropVal(Pr, Name))) + '</property>'#10'</revprops>')
      Else If OptNoNewline Or OptStrict Then Wr(U2N(PropVal(Pr, Name)))
      Else WrLn(U2N(PropVal(Pr, Name)));
    End
    Else
      Fatal(200017, Fmt2(Tr('Property ''%s'' not found on revision %s'), Name, IStr(Rev)));
    If OptXml Then WrLn('</properties>');
    Exit;
  End;
  If OptDepth <> DP_UNKNOWN Then Depth := OptDepth
  Else If OptRecursive Then Depth := DP_INFINITY
  Else Depth := DP_EMPTY;
  If Length(Args) <= First Then
  Begin
    SetLength(Args, First + 1);
    Args[First] := '.';
  End;
  Many := (Length(Args) - First > 1) Or (Depth <> DP_EMPTY);
  Multi := Many;
  For K := First To High(Args) Do
  Begin
    If IsUrl(Args[K]) Or (OptRevCount > 0) Then
    Begin
      RemoteOf(Args[K], T, Rel, Peg, False);
      If OptRevCount > 0 Then Rev := RevOf(OptRev1, -1)
      Else If Peg >= 0 Then Rev := Peg
      Else Rev := RaLatest;
      If Not RepoNode(Rel, Rev, Kind, Txt, Pr) Then
        Fatal(160013, Fmt2(Tr('''%s'' does not exist in revision %s'), U2N(T.Url), IStr(Rev)));
      If T.IsUrl Then Disp := U2N(T.Url) Else Disp := T.Disp;
      ShowProps(Disp, Pr, True);
      If (Kind = NK_DIR) And (Depth <> DP_EMPTY) Then
      Begin
        SetLength(Ents, 0);
        RaGetDir(Rel, Rev, False, Ents, Pr, J);
        For Z := 0 To High(Ents) Do
          If (Depth >= DP_IMMEDIATES) Or (Ents[Z].Kind = NK_FILE) Then
          Begin
            RepoNode(RJoin(Rel, Ents[Z].Name), Rev, Kind, Txt, Pr);
            ShowProps(Disp + '/' + U2N(Ents[Z].Name), Pr, True);
          End;
      End;
      Continue;
    End;
    MakeTarget(Args[K], True, T);
    WcRange(T.Rel, F, L);
    If (F >= L) Or (WcNodes[F].Path <> T.Rel) Or Not NExists(WcNodes[F]) Then
      Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
    For J := F To L - 1 Do
      If WithinDepth(T.Rel, WcNodes[J].Path, NKind(WcNodes[J]), Depth) And NExists(WcNodes[J]) Then
        ShowProps(DispOf(T, WcNodes[J].Path), NActualProps(WcNodes[J]), False);
  End;
  If OptXml Then WrLn('</properties>');
  If (Not IsList) And Not OptXml And (Length(Args) - First = 1) And (Depth = DP_EMPTY) Then
  Begin
    { svn pg sans resultat : code 1 avec un avertissement (1.14) }
  End;
End;

Procedure CmdPropedit;
Var Name, Ed, Tmp, Old, New_ : AnsiString; K : LongInt; T : TTarget; Pr : TProps; Rev : LongInt;
Begin
  NeedArgs(1);
  Name := Args[0];
  Ed := FindEditor;
  If OptRevprop Then
  Begin
    RevpropOpen(Args, 1);
    Rev := RevpropRev;
    RaRevPropList(Rev, Pr);
    Old := PropVal(Pr, Name);
  End
  Else
  Begin
    NeedArgs(2);
    Old := '';
  End;
  If (Ed = '') And Not OptMsgGiven And (OptFile = '') Then
    Fatal(205007, Tr('None of the environment variables SVN_EDITOR, VISUAL or EDITOR are set, and no ''editor-cmd'' run-time configuration option was found'));
  For K := 1 To High(Args) + Ord(OptRevprop And (Length(Args) = 1)) Do
  Begin
    If Not OptRevprop Then
    Begin
      MakeTarget(Args[K], True, T);
      If WcFind(T.Rel) < 0 Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
      Pr := NActualProps(WcNodes[WcFind(T.Rel)]);
      Old := PropVal(Pr, Name);
    End;
    Tmp := PathJoin(GetCwd, 'svn-prop.tmp');
    FileWrite(Tmp, U2N(Old));
    If RunShell('', Ed + ' ' + QuoteArg(Tmp), '') <> 0 Then
    Begin
      RemoveFile(Tmp);
      Fatal(205007, Fmt1(Tr('system(''%s'') returned %s'), Ed + ' ' + Tmp));
    End;
    FileRead(Tmp, New_);
    RemoveFile(Tmp);
    If Not IsUtf8(New_) Then New_ := N2U(New_);
    If OptRevprop Then
    Begin
      If New_ <> Old Then
      Begin
        RaRevPropSet(Rev, Name, New_, False);
        WrLn(Fmt2(Tr('Set new value for property ''%s'' on revision %s'), Name, IStr(Rev)));
      End
      Else WrLn(Fmt2(Tr('No changes to property ''%s'' on revision %s'), Name, IStr(Rev)));
      Exit;
    End;
    If New_ <> Old Then
    Begin
      PropPut(Pr, Name, CanonProp(Name, New_, T.Disp, NKind(WcNodes[WcFind(T.Rel)])));
      NSetActualProps(WcNodes[WcFind(T.Rel)], Pr);
      WrLn(Fmt2(Tr('Set new value for property ''%s'' on ''%s'''), Name, T.Disp));
    End
    Else WrLn(Fmt2(Tr('No changes to property ''%s'' on ''%s'''), Name, T.Disp));
  End;
  If WcLoaded Then WcSave;
End;

{ ---- svn:mergeinfo ---- }

Type
  TRange = Record
    S, E : LongInt;            { revisions S..E incluses }
  End;
  TRanges = Array Of TRange;

{ "3-5,7" -> intervalles }
Function ParseRanges(Const S : AnsiString) : TRanges;
Var P : TStrArr; K, N, D : LongInt; X : AnsiString;
Begin
  SetLength(Result, 0);
  P := SplitStr(S, ',');
  N := 0;
  For K := 0 To High(P) Do
  Begin
    X := TrimS(P[K]);
    If (X <> '') And (X[Length(X)] = '*') Then SetLength(X, Length(X) - 1);
    If X = '' Then Continue;
    SetLength(Result, N + 1);
    D := Pos('-', X);
    If D > 0 Then
    Begin
      Result[N].S := StrToIntDef(Copy(X, 1, D - 1), 0);
      Result[N].E := StrToIntDef(Copy(X, D + 1, Length(X)), 0);
    End
    Else
    Begin
      Result[N].S := StrToIntDef(X, 0);
      Result[N].E := Result[N].S;
    End;
    Inc(N);
  End;
End;

Function RangesStr(Const R : TRanges) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 0 To High(R) Do
  Begin
    If K > 0 Then Result := Result + ',';
    If R[K].S = R[K].E Then Result := Result + IStr(R[K].S) Else Result := Result + IStr(R[K].S) + '-' + IStr(R[K].E);
  End;
End;

{ ajoute (Add) ou retire les revisions S..E }
Function RangesEdit(Const R : TRanges; S, E : LongInt; Add : Boolean) : TRanges;
Var Bits : TBoolArr; K, J, Mx, N : LongInt;
Begin
  Mx := E;
  For K := 0 To High(R) Do
    If R[K].E > Mx Then Mx := R[K].E;
  SetLength(Bits, Mx + 2);
  For K := 0 To Mx + 1 Do Bits[K] := False;
  For K := 0 To High(R) Do
    For J := R[K].S To R[K].E Do
      If (J >= 0) And (J <= Mx) Then Bits[J] := True;
  For J := S To E Do
    If (J >= 0) And (J <= Mx) Then Bits[J] := Add;
  SetLength(Result, 0);
  N := 0;
  J := 1;
  While J <= Mx Do
  Begin
    If Bits[J] Then
    Begin
      SetLength(Result, N + 1);
      Result[N].S := J;
      While (J + 1 <= Mx) And Bits[J + 1] Do Inc(J);
      Result[N].E := J;
      Inc(N);
    End;
    Inc(J);
  End;
End;

Function RangesHas(Const R : TRanges; V : LongInt) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 0 To High(R) Do
    If (V >= R[K].S) And (V <= R[K].E) Then Result := True;
End;

{ intervalles d'une source dans une valeur de svn:mergeinfo }
Function MiGet(Const Mi, Src : AnsiString) : TRanges;
Var L : TStrArr; K, C : LongInt;
Begin
  SetLength(Result, 0);
  L := SplitStr(Mi, #10);
  For K := 0 To High(L) Do
  Begin
    C := Length(L[K]);
    While (C > 0) And (L[K][C] <> ':') Do Dec(C);
    If (C > 0) And (Copy(L[K], 1, C - 1) = Src) Then Result := ParseRanges(Copy(L[K], C + 1, Length(L[K])));
  End;
End;

Function MiSet(Const Mi, Src : AnsiString; Const R : TRanges) : AnsiString;
Var L, Outl : TStrArr; K, C : LongInt; Done : Boolean;
Begin
  L := SplitStr(Mi, #10);
  SetLength(Outl, 0);
  Done := False;
  For K := 0 To High(L) Do
  Begin
    If TrimS(L[K]) = '' Then Continue;
    C := Length(L[K]);
    While (C > 0) And (L[K][C] <> ':') Do Dec(C);
    If (C > 0) And (Copy(L[K], 1, C - 1) = Src) Then
    Begin
      If Length(R) > 0 Then AddStr(Outl, Src + ':' + RangesStr(R));
      Done := True;
    End
    Else AddStr(Outl, L[K]);
  End;
  If Not Done And (Length(R) > 0) Then AddStr(Outl, Src + ':' + RangesStr(R));
  SortStrArr(Outl, False);
  Result := JoinStr(Outl, #10);
End;

{ ---- merge ---- }

Var
  MgTextConflicts, MgPropConflicts, MgTreeConflicts : LongInt;

Procedure MergeRange(Const SrcUrl : AnsiString; Const T : TTarget; R1, R2 : LongInt);
Var Reps : TReports; K, NI, Kind1, Kind2, J : LongInt; P, Rel, WRel, Code, Mine, Merged, LMine, LOld, LNew : AnsiString;
    T1, T2 : AnsiString; P1, P2, Act, Np : TProps; H1, H2, Modified, IsFile : Boolean; N : TNode; Paths : TStrArr;
    SrcRel, AnchorUrl, Target : AnsiString;
Begin
  SrcRel := RaRel(SrcUrl);
  IsFile := (RaCheckPath(SrcRel, R1) = NK_FILE) Or (RaCheckPath(SrcRel, R2) = NK_FILE);
  If IsFile Then
  Begin
    AnchorUrl := UrlDirName(SrcUrl);
    Target := UrlDecode(UrlBaseName(SrcUrl));
  End
  Else
  Begin
    AnchorUrl := SrcUrl;
    Target := '';
  End;
  EdReset(EM_DIFF);
  EdAnchor := '';
  SetLength(Reps, 0);
  RepAdd(Reps, 0, '', R1, DP_INFINITY, False, '', '');
  RaUpdate('diff', AnchorUrl, Target, R2, DP_INFINITY, SrcUrl, OptIgnoreAncestry, False, Reps);
  SetLength(Paths, 0);
  For K := 0 To High(DcPath) Do AddStr(Paths, DcPath[K]);
  SortPaths(Paths);
  For K := 0 To High(Paths) Do
  Begin
    P := Paths[K];
    If IsFile Then
    Begin
      Rel := SrcRel;
      WRel := T.Rel;
    End
    Else
    Begin
      Rel := RJoin(SrcRel, P);
      WRel := RJoin(T.Rel, P);
    End;
    H1 := RepoNode(Rel, R1, Kind1, T1, P1);
    H2 := RepoNode(Rel, R2, Kind2, T2, P2);
    NI := WcFind(WRel);
    Code := '';
    If H1 And Not H2 Then
    Begin
      { suppression }
      If (NI < 0) Or Not NExists(WcNodes[NI]) Then
      Begin
        Code := '   C';
        Inc(MgTreeConflicts);
      End
      Else If TreeModified(WRel) Then
      Begin
        Code := '   C';
        WcNodes[NI].TreeCf := 'local edit, incoming delete upon merge';
        Inc(MgTreeConflicts);
      End
      Else
      Begin
        Code := 'D   ';
        If Not OptDryRun And Not OptRecordOnly Then
        Begin
          EdDisp := T;
          WcRange(WRel, NI, Kind1);
          For J := Kind1 - 1 DownTo NI Do
            If WcNodes[J].HasBase Then
            Begin
              WcNodes[J].WOp := OP_DELETE;
              WcNodes[J].WOpRoot := J = NI;
            End;
          WcDirty := True;
          If DirExists(WcLocal(WRel)) Then RemoveTree(WcLocal(WRel)) Else RemoveFile(WcLocal(WRel));
        End;
      End;
    End
    Else If H2 And Not H1 Then
    Begin
      { ajout (avec historique) }
      If (NI >= 0) And NExists(WcNodes[NI]) Then
      Begin
        Code := '   C';
        Inc(MgTreeConflicts);
      End
      Else
      Begin
        Code := 'A   ';
        If Not OptDryRun And Not OptRecordOnly Then
        Begin
          NodeInit(N);
          N.Path := WRel;
          If (NI >= 0) And WcNodes[NI].HasBase Then N := WcNodes[NI];
          If N.HasBase Then N.WOp := OP_REPLACE Else N.WOp := OP_ADD;
          N.WKind := Kind2;
          N.WCopied := True;
          N.WOpRoot := (WcFind(RDir(WRel)) >= 0) And Not WcNodes[WcFind(RDir(WRel))].WCopied;
          N.CopyPath := Rel;
          N.CopyRev := R2;
          SetLength(Np, 0);
          For J := 0 To High(P2) Do
            If IsRegularProp(P2[J].Name) Then PropPut(Np, P2[J].Name, P2[J].Value);
          N.WProps := Np;
          N.HasAProps := False;
          SetLength(N.AProps, 0);
          If Kind2 = NK_DIR Then MakeDirs(WcLocal(WRel))
          Else
          Begin
            N.WMd5 := PristineStore(T2);
            WriteWorking(N, T2, Np);
          End;
          WcPut(N);
        End;
      End;
    End
    Else If H1 And H2 Then
    Begin
      If (NI < 0) Or Not NExists(WcNodes[NI]) Then
      Begin
        If Not OptQuiet Then WrLn(Fmt1(Tr('Skipped missing target: ''%s'''), CwdDisp(WRel)));
        Continue;
      End;
      Code := '    ';
      If (Kind2 = NK_FILE) And (T1 <> T2) Then
      Begin
        Act := NActualProps(WcNodes[NI]);
        FileRead(WcLocal(WRel), Mine);
        Mine := ToRepo(Mine, Act);
        If Mine = T1 Then
        Begin
          If Not OptDryRun And Not OptRecordOnly Then
          Begin
            N := WcNodes[NI];
            SetTrFromNode(N);
            FileWrite(WcLocal(WRel), ToWorking(T2, Act));
            WcNodes[NI].TSize := -1;
          End;
          Code[1] := 'U';
        End
        Else If Mine = T2 Then Code[1] := 'G'
        Else
        Begin
          LMine := '.working';
          LOld := '.merge-left.r' + IStr(R1);
          LNew := '.merge-right.r' + IStr(R2);
          Merged := Merge3(T1, Mine, T2, LMine, LOld, LNew, False);
          If M3Conflicts = 0 Then
          Begin
            If Not OptDryRun And Not OptRecordOnly Then
            Begin
              FileWrite(WcLocal(WRel), ToWorking(Merged, Act));
              WcNodes[NI].TSize := -1;
            End;
            Code[1] := 'G';
          End
          Else
          Begin
            Code[1] := 'C';
            Inc(MgTextConflicts);
            If Not OptDryRun And Not OptRecordOnly Then
            Begin
              N := WcNodes[NI];
              SetTrFromNode(N);
              FileRead(WcLocal(WRel), Mine);
              FileWrite(WcLocal(WRel + LMine), Mine);
              FileWrite(WcLocal(WRel + LOld), ToWorking(T1, Act));
              FileWrite(WcLocal(WRel + LNew), ToWorking(T2, Act));
              FileWrite(WcLocal(WRel), ToWorking(Merged, Act));
              N.CfWrk := WRel + LMine;
              N.CfOld := WRel + LOld;
              N.CfNew := WRel + LNew;
              N.TSize := -1;
              WcNodes[NI] := N;
            End;
          End;
        End;
      End;
      { proprietes }
      If Not PropsEqual(P1, P2) Then
      Begin
        Act := NActualProps(WcNodes[NI]);
        Modified := False;
        For J := 0 To High(P2) Do
          If IsRegularProp(P2[J].Name) And (PropVal(P1, P2[J].Name) <> P2[J].Value) Then
          Begin
            PropPut(Act, P2[J].Name, P2[J].Value);
            Modified := True;
          End;
        For J := 0 To High(P1) Do
          If IsRegularProp(P1[J].Name) And Not PropHas(P2, P1[J].Name) Then
          Begin
            PropRemove(Act, P1[J].Name);
            Modified := True;
          End;
        If Modified Then
        Begin
          If Not OptDryRun And Not OptRecordOnly Then NSetActualProps(WcNodes[NI], Act);
          Code[2] := 'U';
        End;
      End;
      If Code = '    ' Then Continue;
    End
    Else Continue;
    If Not OptQuiet And (Code <> '') Then WrLn(Code + ' ' + CwdDisp(WRel));
  End;
End;

Procedure CmdMerge;
Var Src, Path, SrcRel, Mi, Cur, Hdr : AnsiString; T, S : TTarget; K, R1, R2, Youngest, Oldest, Mn, Mx, F, L, J : LongInt;
    Ranges : TIntArr; Rg, Merged : TRanges; Ents : TLogEntries; Ps, Rp : TStrArr; Pr : TProps; Peg : TRevSpec;
    Eligible : TIntArr;
Begin
  NeedArgs(1);
  If Length(Args) = 3 Then
    Fatal(205000, Tr('Zero SVN: two-URL merges are not supported; use merge -r N:M SOURCE'));
  TooManyArgs(2);
  If Length(Args) = 2 Then Path := Args[1] Else Path := '.';
  MakeTarget(Path, True, T);
  K := WcFind(T.Rel);
  If (K < 0) Or Not NExists(WcNodes[K]) Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
  Src := Args[0];
  If StartsWith(Src, '^/') Then Src := UrlJoin(WcRepos, Copy(Src, 3, Length(Src)));
  MakeTarget(Src, False, S);
  If Not S.IsUrl Then
  Begin
    If WcFind(S.Rel) < 0 Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), S.AbsP));
    S.Url := NUrl(S.Rel);
    MakeTarget(T.Arg, True, T);
  End;
  RaOpen(S.Url);
  If RaRoot <> WcRepos Then
    Fatal(170000, Fmt2(Tr('''%s'' is not the same repository as ''%s'''), U2N(S.Url), U2N(WcRepos)));
  SrcRel := RaRel(S.Url);
  Youngest := RaLatest;
  If PegSpec(S, Peg) Then Youngest := RevOf(Peg, -1);
  { copie de travail a revisions mixtes ? }
  Mn := MaxInt; Mx := -1;
  WcRange(T.Rel, F, L);
  For J := F To L - 1 Do
    If WcNodes[J].HasBase And (WcNodes[J].BPresence = PR_NORMAL) And (WcNodes[J].WOp = OP_NONE) Then
    Begin
      If WcNodes[J].BRev < Mn Then Mn := WcNodes[J].BRev;
      If WcNodes[J].BRev > Mx Then Mx := WcNodes[J].BRev;
    End;
  If (Mx > Mn) And Not OptAllowMixed Then
    Fatal(195020, Fmt2(Tr('Cannot merge into mixed-revision working copy [%s:%s]; try updating first'), IStr(Mn), IStr(Mx)));
  { intervalles demandes }
  SetLength(Ranges, 0);
  If Length(OptChanges) > 0 Then
  Begin
    SetLength(Ranges, 2 * Length(OptChanges));
    For J := 0 To High(OptChanges) Do
      If OptChanges[J] > 0 Then
      Begin
        Ranges[2 * J] := OptChanges[J] - 1;
        Ranges[2 * J + 1] := OptChanges[J];
      End
      Else
      Begin
        Ranges[2 * J] := -OptChanges[J];
        Ranges[2 * J + 1] := -OptChanges[J] - 1;
      End;
  End
  Else If OptRevCount = 2 Then
  Begin
    SetLength(Ranges, 2);
    Ranges[0] := RevOf(OptRev1, -1);
    Ranges[1] := RevOf(OptRev2, -1);
  End
  Else
  Begin
    { fusion automatique : de l'ancetre commun a la source, moins ce qui
      est deja fusionne }
    Mi := PropVal(NActualProps(WcNodes[K]), 'svn:mergeinfo');
    Merged := MiGet(Mi, '/' + SrcRel);
    Oldest := YcaRev(SrcRel, Youngest, WcNodes[K].BPath, WcNodes[K].BRev, Cur);
    If Oldest < 0 Then
      Fatal(195012, Fmt2(Tr('''%s'' must be ancestrally related to ''%s'''), U2N(S.Url) + '@' + IStr(Youngest),
        U2N(NUrl(T.Rel)) + '@' + IStr(WcNodes[K].BRev)));
    SetLength(Ranges, 0);
    J := Oldest + 1;
    While J <= Youngest Do
    Begin
      If RangesHas(Merged, J) Then
      Begin
        Inc(J);
        Continue;
      End;
      F := J;
      While (J + 1 <= Youngest) And Not RangesHas(Merged, J + 1) Do Inc(J);
      SetLength(Ranges, Length(Ranges) + 2);
      Ranges[High(Ranges) - 1] := F - 1;
      Ranges[High(Ranges)] := J;
      Inc(J);
    End;
    If Length(Ranges) = 0 Then
    Begin
      WcSave;
      Exit;
    End;
  End;
  MgTextConflicts := 0;
  MgPropConflicts := 0;
  MgTreeConflicts := 0;
  EdDisp := T;
  J := 0;
  While J < High(Ranges) Do
  Begin
    R1 := Ranges[J];
    R2 := Ranges[J + 1];
    If (RaCheckPath(SrcRel, R1) = NK_NONE) And (RaCheckPath(SrcRel, R2) = NK_NONE) Then
    Begin
      Inc(J, 2);
      Continue;
    End;
    If (R2 < R1) And (RaCheckPath(SrcRel, R2) = NK_NONE) Then
    Begin
      Inc(J, 2);
      Continue;
    End;
    If Not OptQuiet And Not OptRecordOnly Then
    Begin
      If R2 = R1 + 1 Then Hdr := Fmt2(Tr('--- Merging r%s into ''%s'':'), IStr(R2), T.Disp)
      Else If R2 = R1 - 1 Then Hdr := Fmt2(Tr('--- Reverse-merging r%s into ''%s'':'), IStr(R1), T.Disp)
      Else If R2 > R1 Then Hdr := Fmt3(Tr('--- Merging r%s through r%s into ''%s'':'), IStr(R1 + 1), IStr(R2), T.Disp)
      Else Hdr := Fmt3(Tr('--- Reverse-merging r%s through r%s into ''%s'':'), IStr(R1), IStr(R2 + 1), T.Disp);
      WrLn(Hdr);
    End;
    MergeRange(S.Url, T, R1, R2);
    { svn:mergeinfo }
    If Not OptDryRun Then
    Begin
      Pr := NActualProps(WcNodes[WcFind(T.Rel)]);
      Mi := PropVal(Pr, 'svn:mergeinfo');
      Rg := MiGet(Mi, '/' + SrcRel);
      If R2 > R1 Then Rg := RangesEdit(Rg, R1 + 1, R2, True) Else Rg := RangesEdit(Rg, R2 + 1, R1, False);
      Cur := MiSet(Mi, '/' + SrcRel, Rg);
      If Not OptQuiet Then
      Begin
        If R2 = R1 + 1 Then Hdr := Fmt2(Tr('--- Recording mergeinfo for merge of r%s into ''%s'':'), IStr(R2), T.Disp)
        Else If R2 = R1 - 1 Then Hdr := Fmt2(Tr('--- Recording mergeinfo for reverse merge of r%s into ''%s'':'), IStr(R1), T.Disp)
        Else If R2 > R1 Then Hdr := Fmt3(Tr('--- Recording mergeinfo for merge of r%s through r%s into ''%s'':'), IStr(R1 + 1), IStr(R2), T.Disp)
        Else Hdr := Fmt3(Tr('--- Recording mergeinfo for reverse merge of r%s through r%s into ''%s'':'), IStr(R1), IStr(R2 + 1), T.Disp);
        WrLn(Hdr);
        WrLn(' U   ' + T.Disp);
      End;
      If Cur = '' Then PropRemove(Pr, 'svn:mergeinfo') Else PropPut(Pr, 'svn:mergeinfo', Cur);
      NSetActualProps(WcNodes[WcFind(T.Rel)], Pr);
    End;
    Inc(J, 2);
  End;
  ConflictSummary(MgTextConflicts, MgPropConflicts, MgTreeConflicts);
  WcSave;
End;

{ schema de svn mergeinfo (meme dessin que svn) }
Procedure MergeDiagram(Const SrcPath, TgtPath, YPath : AnsiString; Yca, Base, Tip, TgtRev : LongInt; IsWc : Boolean);
Var G : Array[0..7, 0..2] Of AnsiString; W : Array[0..2] Of LongInt; R, C : LongInt; Line : AnsiString;
Begin
  For R := 0 To 7 Do
    For C := 0 To 2 Do G[R, C] := #0;
  G[0, 0] := '  ' + PadRight(IStr(Yca), 8) + '  ';
  G[1, 0] := '  |         ';
  If YPath = SrcPath Then
  Begin
    G[2, 0] := '-------| |--';
    G[3, 0] := '   \        ';
    G[4, 0] := '    \       ';
    G[5, 0] := '     --| |--';
  End
  Else If YPath = TgtPath Then
  Begin
    G[5, 0] := '-------| |--';
    G[4, 0] := '   /        ';
    G[3, 0] := '  /         ';
    G[2, 0] := '     --| |--';
  End
  Else
  Begin
    G[2, 0] := '-------| |--';
    G[5, 0] := '-------| |--';
  End;
  G[2, 1] := '---------';
  G[5, 1] := '---------';
  If Base > Yca Then
  Begin
    G[0, 1] := PadRight(IStr(Base), 8) + ' ';
    G[1, 1] := '|        ';
    G[3, 1] := ' \       ';
    G[4, 1] := '  \      ';
  End;
  G[0, 2] := PadRight(IStr(Tip), 8);
  G[1, 2] := '|       ';
  G[2, 2] := '-       ';
  G[3, 2] := '        ';
  G[4, 2] := '        ';
  G[5, 2] := '-       ';
  If IsWc Then
  Begin
    G[6, 2] := '|       ';
    G[7, 2] := 'WC      ';
  End
  Else
  Begin
    G[6, 2] := '        ';
    G[7, 2] := PadRight(IStr(TgtRev), 8);
  End;
  For C := 0 To 2 Do
  Begin
    W[C] := 0;
    For R := 0 To 7 Do
      If (G[R, C] <> #0) And (Length(G[R, C]) > W[C]) Then W[C] := Length(G[R, C]);
  End;
  WrLn('    ' + Tr('youngest common ancestor'));
  WrLn('    |         ' + Tr('last full merge'));
  WrLn('    |         |        ' + Tr('tip of branch'));
  WrLn('    |         |        |         ' + Tr('repository path'));
  WrLn('');
  For R := 0 To 7 Do
  Begin
    Line := '  ';
    For C := 0 To 2 Do
      If G[R, C] <> #0 Then Line := Line + G[R, C] Else Line := Line + RepStr(' ', W[C]);
    If R = 2 Then Line := Line + '  ' + U2N(SrcPath);
    If R = 5 Then Line := Line + '  ' + U2N(TgtPath);
    WrLn(Line);
  End;
End;

Procedure CmdMergeinfo;
Var Src, Path, SrcRel, Mi, Show, YP : AnsiString; T, S : TTarget; K, J, Yca, Base, Youngest : LongInt; Merged : TRanges;
    Ents : TLogEntries; Ps, Rp : TStrArr; Peg : TRevSpec;
Begin
  NeedArgs(1);
  If Length(Args) = 2 Then Path := Args[1] Else Path := '.';
  MakeTarget(Path, True, T);
  K := WcFind(T.Rel);
  If K < 0 Then Fatal(155010, Fmt1(Tr('The node ''%s'' was not found.'), T.AbsP));
  Src := Args[0];
  If StartsWith(Src, '^/') Then Src := UrlJoin(WcRepos, Copy(Src, 3, Length(Src)));
  MakeTarget(Src, False, S);
  If Not S.IsUrl Then S.Url := NUrl(S.Rel);
  RaOpen(S.Url);
  SrcRel := RaRel(S.Url);
  Youngest := RaLatest;
  If PegSpec(S, Peg) Then Youngest := RevOf(Peg, -1);
  Mi := PropVal(NActualProps(WcNodes[K]), 'svn:mergeinfo');
  Merged := MiGet(Mi, '/' + SrcRel);
  Yca := YcaRev(SrcRel, Youngest, WcNodes[K].BPath, WcNodes[K].BRev, YP);
  If Yca < 0 Then
    Fatal(195012, Fmt2(Tr('''%s'' must be ancestrally related to ''%s'''), U2N(S.Url) + '@' + IStr(Youngest),
      U2N(NUrl(T.Rel)) + '@' + IStr(WcNodes[K].BRev)));
  Show := OptShowItem;
  If Show = '' Then
  Begin
    Base := Yca;
    While RangesHas(Merged, Base + 1) Do Inc(Base);
    MergeDiagram(SrcRel, WcNodes[K].BPath, YP, Yca, Base, Youngest, WcNodes[K].BRev, True);
    Exit;
  End;
  SetLength(Ps, 1);
  Ps[0] := SrcRel;
  SetLength(Rp, 0);
  If Youngest <= Yca Then Exit;
  RaLog(Ps, Youngest, Yca + 1, 0, False, False, False, Rp, Ents);
  For J := High(Ents) DownTo 0 Do
  Begin
    If Ents[J].Rev <= Yca Then Continue;
    If (Show = 'merged') And RangesHas(Merged, Ents[J].Rev) Then WrLn('r' + IStr(Ents[J].Rev));
    If (Show = 'eligible') And Not RangesHas(Merged, Ents[J].Rev) Then WrLn('r' + IStr(Ents[J].Rev));
  End;
End;

{ ==================================================================== }
{ Partie 15 - Aide (svn help) : textes en francais et en anglais        }
{ (engendre par tools/genhelp.py ; accents en page de code 850)         }
{ ==================================================================== }

Procedure HL(Const Fr, En : AnsiString);
Begin
  If LangFr Then
  Begin
{$IFDEF OS2PC}
    WrLn(Fr);
{$ELSE}
    WrLn(Cp850ToUtf8(Fr));
{$ENDIF}
  End
  Else WrLn(En);
End;

Procedure HelpOpt(Const Name, Fr, En : AnsiString);
Var D : AnsiString;
Begin
  If LangFr Then D := Fr Else D := En;
{$IFNDEF OS2PC}
  If LangFr Then D := Cp850ToUtf8(D);
{$ENDIF}
  WrLn('  ' + PadRight(Name, 24) + ' : ' + D);
End;

Procedure HelpOption(Const Key : AnsiString);
Begin
  If Key = 'r' Then HelpOpt('-r [--revision] ARG', 'ARG (certaines commandes prennent aussi un intervalle ARG1:ARG2) : NUM'#144'RO, ''{'' DATE ''}'', ''HEAD'', ''BASE'', ''COMMITTED'' ou ''PREV''', 'ARG (some commands also take ARG1:ARG2 range): NUMBER, ''{'' DATE ''}'', ''HEAD'', ''BASE'', ''COMMITTED'' or ''PREV''')
  Else If Key = 'c' Then HelpOpt('-c [--change] ARG', 'la modification faite '#133' la r'#130'vision ARG (-c N '#130'quivaut '#133' -r N-1:N)', 'the change made by revision ARG (like -r ARG-1:ARG)')
  Else If Key = 'q' Then HelpOpt('-q [--quiet]', 'n''affiche rien, ou seulement un r'#130'sum'#130, 'print nothing, or only summary information')
  Else If Key = 'v' Then HelpOpt('-v [--verbose]', 'affiche des informations suppl'#130'mentaires', 'print extra information')
  Else If Key = 'N' Then HelpOpt('-N [--non-recursive]', 'obsol'#138'te ; comme --depth=files ou --depth=empty', 'obsolete; same as --depth=files or --depth=empty')
  Else If Key = 'R' Then HelpOpt('-R [--recursive]', 'descend r'#130'cursivement', 'descend recursively, same as --depth=infinity')
  Else If Key = 'depth' Then HelpOpt('--depth ARG', 'limite l''op'#130'ration '#133' la profondeur ARG (''empty'', ''files'', ''immediates'' ou ''infinity'')', 'limit operation by depth ARG (''empty'', ''files'', ''immediates'', or ''infinity'')')
  Else If Key = 'setdepth' Then HelpOpt('--set-depth ARG', 'fixe la profondeur de la copie de travail '#133' ARG (''exclude'', ''empty'', ''files'', ''immediates'' ou ''infinity'')', 'set new working copy depth to ARG (''exclude'', ''empty'', ''files'', ''immediates'', or ''infinity'')')
  Else If Key = 'm' Then HelpOpt('-m [--message] ARG', 'message de propagation (journal)', 'specify log message ARG')
  Else If Key = 'F' Then HelpOpt('-F [--file] ARG', 'lit le message (ou la valeur) dans le fichier ARG', 'read log message (or value) from file ARG')
  Else If Key = 'force' Then HelpOpt('--force', 'force l''op'#130'ration', 'force operation to run')
  Else If Key = 'forcelog' Then HelpOpt('--force-log', 'accepte un message de journal douteux', 'force validity of log message source')
  Else If Key = 'editor' Then HelpOpt('--editor-cmd ARG', 'utilise ARG comme '#130'diteur externe', 'use ARG as external editor')
  Else If Key = 'encoding' Then HelpOpt('--encoding ARG', 'le message est dans l''encodage ARG', 'treat value as being in charset encoding ARG')
  Else If Key = 'xml' Then HelpOpt('--xml', 'sortie XML', 'output in XML')
  Else If Key = 'incremental' Then HelpOpt('--incremental', 'produit une sortie concat'#130'nable (avec --xml)', 'give output suitable for concatenation')
  Else If Key = 'u' Then HelpOpt('-u [--show-updates]', 'affiche les mises '#133' jour disponibles sur le serveur', 'display update information')
  Else If Key = 'noignore' Then HelpOpt('--no-ignore', 'ne tient pas compte de svn:ignore ni de global-ignores', 'disregard default and svn:ignore and svn:global-ignores property ignores')
  Else If Key = 'ignext' Then HelpOpt('--ignore-externals', 'ignore les d'#130'finitions externes (svn:externals)', 'ignore externals definitions')
  Else If Key = 'cl' Then HelpOpt('--changelist [--cl] ARG', 'n''agit que sur les membres de la liste de modifications ARG', 'operate only on members of changelist ARG')
  Else If Key = 'keepcl' Then HelpOpt('--keep-changelists', 'garde les listes de modifications apr'#138's la propagation', 'don''t delete changelists after commit')
  Else If Key = 'nounlock' Then HelpOpt('--no-unlock', 'garde les verrous apr'#138's la propagation', 'don''t unlock the targets')
  Else If Key = 'parents' Then HelpOpt('--parents', 'cr'#130'e les r'#130'pertoires interm'#130'diaires', 'make intermediate directories')
  Else If Key = 'keeplocal' Then HelpOpt('--keep-local', 'garde le chemin dans la copie de travail', 'keep path in working copy')
  Else If Key = 'l' Then HelpOpt('-l [--limit] ARG', 'nombre maximal d''entr'#130'es du journal', 'maximum number of log entries')
  Else If Key = 'stoponcopy' Then HelpOpt('--stop-on-copy', 'ne traverse pas les copies en parcourant l''historique', 'do not cross copies while traversing history')
  Else If Key = 'allrevprops' Then HelpOpt('--with-all-revprops', 'r'#130'cup'#138're toutes les propri'#130't'#130's de r'#130'vision', 'retrieve all revision properties')
  Else If Key = 'revprop_w' Then HelpOpt('--with-revprop ARG', 'r'#130'cup'#138're la propri'#130't'#130' de r'#130'vision ARG', 'retrieve revision property ARG')
  Else If Key = 'x' Then HelpOpt('-x [--extensions] ARG', 'options de diff : -u, -b (--ignore-space-change), -w (--ignore-all-space), --ignore-eol-style', 'diff options: -u, -b (--ignore-space-change), -w (--ignore-all-space), --ignore-eol-style')
  Else If Key = 'summarize' Then HelpOpt('--summarize', 'n''affiche qu''un r'#130'sum'#130' des modifications', 'show a summary of the results')
  Else If Key = 'noticeanc' Then HelpOpt('--notice-ancestry', 'tient compte de l''ascendance', 'diff unrelated nodes as delete and add')
  Else If Key = 'ignanc' Then HelpOpt('--ignore-ancestry', 'ne tient pas compte de l''ascendance', 'ignore ancestry when calculating merges')
  Else If Key = 'propsonly' Then HelpOpt('--properties-only', 'n''affiche que les propri'#130't'#130's', 'show only properties during the operation')
  Else If Key = 'nodiffdel' Then HelpOpt('--no-diff-deleted', 'n''affiche pas les diff'#130'rences des fichiers supprim'#130's', 'do not print differences for deleted files')
  Else If Key = 'oldnew' Then HelpOpt('--old ARG / --new ARG', 'compare l''ancien chemin ARG au nouveau', 'use ARG as the older/newer target')
  Else If Key = 'nativeeol' Then HelpOpt('--native-eol ARG', 'fin de ligne des fichiers svn:eol-style=native (''LF'', ''CR'' ou ''CRLF'')', 'use a different EOL marker than the standard system marker for files with the svn:eol-style property set to ''native'' (ARG may be ''LF'', ''CR'', ''CRLF'')')
  Else If Key = 'ignkw' Then HelpOpt('--ignore-keywords', 'ne remplace pas les mots-cl'#130's', 'don''t expand keywords')
  Else If Key = 'revprop' Then HelpOpt('--revprop', 'agit sur une propri'#130't'#130' de r'#130'vision (avec -r)', 'operate on a revision property (use with -r)')
  Else If Key = 'strict' Then HelpOpt('--no-newline', 'n''ajoute pas de fin de ligne', 'do not output the trailing newline')
  Else If Key = 'showitem' Then HelpOpt('--show-item ARG', 'n''affiche que la valeur ARG : ''kind'', ''url'', ''relative-url'', ''repos-root-url'', ''repos-uuid'', ''revision'', ''last-changed-revision'', ''last-changed-date'', ''last-changed-author'', ''wc-root'', ''schedule'', ''depth'', ''changelist''', 'print only the item identified by ARG')
  Else If Key = 'accept' Then HelpOpt('--accept ARG', 'r'#130'solution des conflits : ''postpone'', ''base'', ''working'', ''mine-conflict'', ''theirs-conflict'', ''mine-full'', ''theirs-full''', 'specify automatic conflict resolution action (''postpone'', ''working'', ''base'', ''mine-conflict'', ''theirs-conflict'', ''mine-full'', ''theirs-full'')')
  Else If Key = 'relocate' Then HelpOpt('--relocate', 'change l''URL du d'#130'p'#147't (voir ''svn relocate'')', 'relocate via URL-rewriting')
  Else If Key = 'dryrun' Then HelpOpt('--dry-run', 'essai '#133' blanc, sans modifier la copie', 'try operation but make no changes')
  Else If Key = 'recordonly' Then HelpOpt('--record-only', 'n''enregistre que l''information de fusion', 'merge only mergeinfo differences')
  Else If Key = 'allowmixed' Then HelpOpt('--allow-mixed-revisions', 'permet la fusion dans une copie '#133' r'#130'visions mixtes', 'allow operation on mixed-revision working copy')
  Else If Key = 'remove' Then HelpOpt('--remove', 'retire de la liste de modifications', 'remove changelist association')
  Else If Key = 'removeunv' Then HelpOpt('--remove-unversioned', 'supprime les fichiers non versionn'#130's', 'remove unversioned items')
  Else If Key = 'removeign' Then HelpOpt('--remove-ignored', 'supprime les fichiers ignor'#130's', 'remove ignored items')
  Else If Key = 'noautoprops' Then HelpOpt('--no-auto-props', 'pas de propri'#130't'#130's automatiques', 'disable automatic properties')
  Else If Key = 'showrevs' Then HelpOpt('--show-revs ARG', '''merged'' ou ''eligible''', 'specify which collection of revisions to display (''merged'', ''eligible'')')
  Else If Key = 'targets' Then HelpOpt('--targets ARG', 'lit les arguments dans le fichier ARG', 'pass contents of file ARG as additional args')
  ;
End;

Procedure HelpGlobal;
Begin
  HelpOpt('--username ARG', 'nom d''utilisateur ARG', 'specify a username ARG');
  HelpOpt('--password ARG', 'mot de passe ARG', 'specify a password ARG');
  HelpOpt('--password-from-stdin', 'lit le mot de passe sur l''entr'#130'e standard', 'read password from stdin');
  HelpOpt('--no-auth-cache', 'ne garde pas les identifiants', 'do not cache authentication tokens');
  HelpOpt('--non-interactive', 'ne pose aucune question', 'do no interactive prompting');
  HelpOpt('--trust-server-cert', 'accepte le certificat du serveur', 'accept unknown SSL server certificates');
  HelpOpt('--config-dir ARG', 'lit la configuration dans le r'#130'pertoire ARG', 'read user configuration files from directory ARG');
  HelpOpt('--config-option ARG', 'option de configuration FICHIER:SECTION:OPTION=[VALEUR]', 'set user configuration option in the format FILE:SECTION:OPTION=[VALUE]');
End;

{ nom complet d'une sous-commande ('' : inconnue) }
Function CmdName(Const C : AnsiString) : AnsiString;
Begin
  Result := '';
  If (C = 'add') Then Result := 'add';
  If (C = 'blame') Or (C = 'praise') Or (C = 'annotate') Or (C = 'ann') Then Result := 'blame';
  If (C = 'cat') Then Result := 'cat';
  If (C = 'changelist') Or (C = 'cl') Then Result := 'changelist';
  If (C = 'checkout') Or (C = 'co') Then Result := 'checkout';
  If (C = 'cleanup') Then Result := 'cleanup';
  If (C = 'commit') Or (C = 'ci') Then Result := 'commit';
  If (C = 'copy') Or (C = 'cp') Then Result := 'copy';
  If (C = 'delete') Or (C = 'del') Or (C = 'remove') Or (C = 'rm') Then Result := 'delete';
  If (C = 'diff') Or (C = 'di') Then Result := 'diff';
  If (C = 'export') Then Result := 'export';
  If (C = 'help') Or (C = '?') Or (C = 'h') Then Result := 'help';
  If (C = 'import') Then Result := 'import';
  If (C = 'info') Then Result := 'info';
  If (C = 'list') Or (C = 'ls') Then Result := 'list';
  If (C = 'lock') Then Result := 'lock';
  If (C = 'log') Then Result := 'log';
  If (C = 'merge') Then Result := 'merge';
  If (C = 'mergeinfo') Then Result := 'mergeinfo';
  If (C = 'mkdir') Then Result := 'mkdir';
  If (C = 'move') Or (C = 'mv') Or (C = 'rename') Or (C = 'ren') Then Result := 'move';
  If (C = 'propdel') Or (C = 'pdel') Or (C = 'pd') Then Result := 'propdel';
  If (C = 'propedit') Or (C = 'pedit') Or (C = 'pe') Then Result := 'propedit';
  If (C = 'propget') Or (C = 'pget') Or (C = 'pg') Then Result := 'propget';
  If (C = 'proplist') Or (C = 'plist') Or (C = 'pl') Then Result := 'proplist';
  If (C = 'propset') Or (C = 'pset') Or (C = 'ps') Then Result := 'propset';
  If (C = 'relocate') Then Result := 'relocate';
  If (C = 'resolve') Then Result := 'resolve';
  If (C = 'resolved') Then Result := 'resolved';
  If (C = 'revert') Then Result := 'revert';
  If (C = 'status') Or (C = 'stat') Or (C = 'st') Then Result := 'status';
  If (C = 'switch') Or (C = 'sw') Then Result := 'switch';
  If (C = 'unlock') Then Result := 'unlock';
  If (C = 'update') Or (C = 'up') Then Result := 'update';
  If (C = 'upgrade') Then Result := 'upgrade';
  If (C = 'stat') Or (C = 'st') Then Result := 'status';
End;

Procedure HelpCommand(Const C0 : AnsiString);
Var C : AnsiString; O : TStrArr; K : LongInt;
Begin
  C := CmdName(C0);
  SetLength(O, 0);
  If C = 'add' Then
  Begin
    HL('add : Ajoute des fichiers, des r'#130'pertoires ou des liens symboliques au contr'#147'le de versions.', 'add: Put new files and directories under version control.');
    HL('usage : add PATH...', 'usage: add PATH...');
    WrLn('');
    HL('  Ils seront ajout'#130's au d'#130'p'#147't '#133' la prochaine propagation (svn commit).', '  They will be added to the repository at the next commit.');
    HL('  Les fichiers binaires re'#135'oivent svn:mime-type=application/octet-stream.', '  Binary files receive svn:mime-type=application/octet-stream.');
    O := SplitWords('targets N depth q force noignore noautoprops parents');
  End
  Else
  If C = 'blame' Then
  Begin
    HL('blame (praise, annotate, ann) : Affiche le contenu des fichiers avec, pour chaque ligne, la r'#130'vision et l''auteur', 'blame (praise, annotate, ann): Show when each line of a file was last (or next) changed.');
    HL('usage : blame TARGET[@REV]...', 'usage: blame TARGET[@REV]...');
    WrLn('');
    HL('  de la derni'#138're modification.', '');
    O := SplitWords('r v xml x force');
  End
  Else
  If C = 'cat' Then
  Begin
    HL('cat : Affiche le contenu des fichiers ou des URL (texte de base pour un fichier de', 'cat: Output the content of specified files or URLs.');
    HL('usage : cat TARGET[@REV]...', 'usage: cat TARGET[@REV]...');
    WrLn('');
    HL('  la copie de travail).', '');
    O := SplitWords('r ignkw');
  End
  Else
  If C = 'changelist' Then
  Begin
    HL('changelist (cl) : Associe des fichiers '#133' une liste de modifications (changelist) ou les en retire.', 'changelist (cl): Associate (or dissociate) changelist CLNAME with the named files.');
    HL('usage : changelist CLNAME PATH...', 'usage: changelist CLNAME PATH...');
    WrLn('       changelist --remove PATH...');
    WrLn('');
    O := SplitWords('q R depth remove targets cl');
  End
  Else
  If C = 'checkout' Then
  Begin
    HL('checkout (co) : Extrait une copie de travail d''un d'#130'p'#147't.', 'checkout (co): Check out a working copy from a repository.');
    HL('usage : checkout URL[@REV]... [PATH]', 'usage: checkout URL[@REV]... [PATH]');
    WrLn('');
    HL('  Si PATH est omis, le dernier '#130'l'#130'ment de l''URL sert de nom de r'#130'pertoire.', '  If PATH is omitted, the basename of the URL will be used as the destination.');
    HL('  Une ligne est affich'#130'e pour chaque '#130'l'#130'ment extrait (A : ajout'#130'), puis', '');
    HL('  '#174' R'#130'vision N extraite. '#175'.', '');
    O := SplitWords('r q N depth force ignext');
  End
  Else
  If C = 'cleanup' Then
  Begin
    HL('cleanup : Nettoie la copie de travail : fichiers temporaires, dates des fichiers.', 'cleanup: Either recover from an interrupted operation that left the working copy locked,');
    HL('usage : cleanup [WCPATH...]', 'usage: cleanup [WCPATH...]');
    WrLn('');
    HL('  Avec --remove-unversioned ou --remove-ignored, supprime aussi ces fichiers.', '  or remove unwanted files.');
    O := SplitWords('removeunv removeign noignore q');
  End
  Else
  If C = 'commit' Then
  Begin
    HL('commit (ci) : Envoie les modifications de la copie de travail vers le d'#130'p'#147't.', 'commit (ci): Send changes from your working copy to the repository.');
    HL('usage : commit [PATH...]', 'usage: commit [PATH...]');
    WrLn('');
    HL('  Un message de journal doit '#136'tre donn'#130' (-m ou -F), sinon l'''#130'diteur indiqu'#130, '  A log message must be provided (-m or -F), else an editor is launched.');
    HL('  par SVN_EDITOR, VISUAL ou EDITOR est lanc'#130'.', '');
    HL('  Les '#130'l'#130'ments verrouill'#130's sont d'#130'verrouill'#130's, sauf avec --no-unlock.', '');
    O := SplitWords('q N depth targets nounlock m F forcelog editor encoding cl keepcl');
  End
  Else
  If C = 'copy' Then
  Begin
    HL('copy (cp) : Copie des fichiers et des r'#130'pertoires dans une copie de travail ou dans le d'#130'p'#147't.', 'copy (cp): Copy files and directories in a working copy or repository.');
    HL('usage : copy SRC[@REV]... DST', 'usage: copy SRC[@REV]... DST');
    WrLn('');
    HL('    WC  -> WC  : copie programm'#130'e avec son historique', '    WC  -> WC:   copy and schedule for addition (with history)');
    HL('    WC  -> URL : propagation imm'#130'diate de la copie de la base', '    WC  -> URL:  immediately commit a copy of WC to URL');
    HL('    URL -> WC  : extraction et ajout programm'#130' avec historique', '    URL -> WC:   check out URL into WC, schedule for addition');
    HL('    URL -> URL : copie c'#147't'#130' serveur (branches et '#130'tiquettes)', '    URL -> URL:  complete server-side copy;  used to branch and tag');
    O := SplitWords('r q parents m F forcelog editor encoding');
  End
  Else
  If C = 'delete' Then
  Begin
    HL('delete (del, remove, rm) : Supprime des fichiers et des r'#130'pertoires du contr'#147'le de versions.', 'delete (del, remove, rm): Remove files and directories from version control.');
    HL('usage : delete PATH...', 'usage: delete PATH...');
    WrLn('       delete URL...');
    WrLn('');
    HL('  Pour un chemin local, la suppression est programm'#130'e pour la prochaine propagation', '  Local paths are scheduled for deletion upon the next commit;');
    HL('  (les fichiers modifi'#130's exigent --force). Pour une URL, la suppression est', '  URLs are deleted immediately.');
    HL('  propag'#130'e imm'#130'diatement.', '');
    O := SplitWords('force q targets m F forcelog editor encoding keeplocal');
  End
  Else
  If C = 'diff' Then
  Begin
    HL('diff (di) : Affiche les diff'#130'rences entre deux r'#130'visions ou chemins (format unifi'#130').', 'diff (di): Display local changes or differences between two revisions or paths.');
    HL('usage : diff [-c M | -r N[:M]] [TARGET[@REV]...]', 'usage: diff [-c M | -r N[:M]] [TARGET[@REV]...]');
    WrLn('');
    HL('  Sans -r : diff'#130'rences entre la base et les fichiers de travail.', '');
    HL('  -r N : diff'#130'rences entre la r'#130'vision N et la copie de travail ;', '');
    HL('  -r N:M ou -c M : diff'#130'rences entre deux r'#130'visions du d'#130'p'#147't.', '');
    O := SplitWords('r c oldnew depth x noticeanc ignanc summarize nodiffdel propsonly force xml cl');
  End
  Else
  If C = 'export' Then
  Begin
    HL('export : Cr'#130'e une copie propre d''un arbre (sans r'#130'pertoire .svn).', 'export: Create an unversioned copy of a tree.');
    HL('usage : export [-r REV] URL[@PEGREV] [PATH]', 'usage: export [-r REV] URL[@PEGREV] [PATH]');
    WrLn('       export [-r REV] PATH1[@PEGREV] [PATH2]');
    WrLn('');
    HL('  Depuis une URL : '#174' R'#130'vision N export'#130'e. '#175' ; depuis une copie de travail,', '');
    HL('  ce sont les fichiers de travail qui sont copi'#130's.', '');
    O := SplitWords('r q N depth force nativeeol ignext ignkw');
  End
  Else
  If C = 'help' Then
  Begin
    HL('help (?, h) : D'#130'crit l''utilisation de ce programme ou de ses sous-commandes.', 'help (?, h): Describe the usage of this program or its subcommands.');
    HL('usage : help [SUBCOMMAND...]', 'usage: help [SUBCOMMAND...]');
    WrLn('');
  End
  Else
  If C = 'import' Then
  Begin
    HL('import : Propage une copie non versionn'#130'e de PATH vers URL.', 'import: Commit an unversioned file or tree into the repository.');
    HL('usage : import [PATH] URL', 'usage: import [PATH] URL');
    WrLn('');
    HL('  Les r'#130'pertoires parents absents de l''URL sont cr'#130#130's.', '');
    O := SplitWords('q N depth noignore noautoprops m F forcelog editor encoding force');
  End
  Else
  If C = 'info' Then
  Begin
    HL('info : Affiche les informations d''un '#130'l'#130'ment local ou distant (URL, r'#130'vision,', 'info: Display information about a local or remote item.');
    HL('usage : info [TARGET[@REV]...]', 'usage: info [TARGET[@REV]...]');
    WrLn('');
    HL('  derni'#138're modification, verrou, conflits...).', '');
    O := SplitWords('r R depth targets incremental xml cl showitem strict');
  End
  Else
  If C = 'list' Then
  Begin
    HL('list (ls) : Liste les entr'#130'es des r'#130'pertoires du d'#130'p'#147't (les r'#130'pertoires finissent par /).', 'list (ls): List directory entries in the repository.');
    HL('usage : list [TARGET[@REV]...]', 'usage: list [TARGET[@REV]...]');
    WrLn('');
    HL('  Avec -v : r'#130'vision, auteur, verrou (O), taille, date et nom.', '');
    O := SplitWords('r v R depth incremental xml');
  End
  Else
  If C = 'lock' Then
  Begin
    HL('lock : Verrouille des fichiers de la copie de travail ou du d'#130'p'#147't, pour que personne', 'lock: Lock working copy paths or URLs in the repository, so that no other user can');
    HL('usage : lock TARGET...', 'usage: lock TARGET...');
    WrLn('');
    HL('  d''autre ne puisse les modifier.', '  commit changes to them.');
    O := SplitWords('targets m F forcelog encoding force q');
  End
  Else
  If C = 'log' Then
  Begin
    HL('log : Affiche les messages de journal d''un ensemble de r'#130'visions et/ou de chemins.', 'log: Show the log messages for a set of revision(s) and/or path(s).');
    HL('usage : log [PATH][@REV]', 'usage: log [PATH][@REV]');
    WrLn('       log URL[@REV] [PATH...]');
    WrLn('');
    HL('  Par d'#130'faut, de la r'#130'vision de base (BASE) '#133' la r'#130'vision 1 pour un chemin', '');
    HL('  local, et de HEAD '#133' 1 pour une URL.', '');
    O := SplitWords('r c q v targets stoponcopy incremental xml l allrevprops revprop_w depth');
  End
  Else
  If C = 'merge' Then
  Begin
    HL('merge : Fusionne dans la copie de travail les modifications d''une autre branche.', 'merge: Merge changes into a working copy (automatic, cherry-pick or range merge).');
    HL('usage : merge SOURCE[@REV] [TARGET_WCPATH]', 'usage: merge SOURCE[@REV] [TARGET_WCPATH]');
    WrLn('       merge [-c M[,N...] | -r N:M ...] SOURCE[@REV] [TARGET_WCPATH]');
    WrLn('');
    HL('  Sans -r ni -c : fusion automatique des r'#130'visions pas encore fusionn'#130'es', '  Zero SVN: two-URL merges are not supported.');
    HL('  (d''apr'#138's svn:mergeinfo). -c N : la seule r'#130'vision N (-c -N l''annule) ;', '');
    HL('  -r N:M : les r'#130'visions N+1 '#133' M. La propri'#130't'#130' svn:mergeinfo est mise '#133' jour.', '');
    HL('  Zero SVN : les fusions '#133' deux URL ne sont pas prises en charge.', '');
    O := SplitWords('r c N depth q force dryrun recordonly x ignanc accept allowmixed');
  End
  Else
  If C = 'mergeinfo' Then
  Begin
    HL('mergeinfo : Affiche les r'#130'visions de SOURCE fusionn'#130'es (merged) ou '#133' fusionner (eligible)', 'mergeinfo: Display merge-related information.');
    HL('usage : mergeinfo SOURCE[@REV] [TARGET[@REV]]', 'usage: mergeinfo SOURCE[@REV] [TARGET[@REV]]');
    WrLn('');
    HL('  dans TARGET.', '');
    O := SplitWords('showrevs');
  End
  Else
  If C = 'mkdir' Then
  Begin
    HL('mkdir : Cr'#130'e un nouveau r'#130'pertoire sous contr'#147'le de versions (ajout programm'#130' pour un', 'mkdir: Create a new directory under version control.');
    HL('usage : mkdir PATH...', 'usage: mkdir PATH...');
    WrLn('       mkdir URL...');
    WrLn('');
    HL('  chemin local, propagation imm'#130'diate pour une URL).', '');
    O := SplitWords('q parents m F forcelog editor encoding');
  End
  Else
  If C = 'move' Then
  Begin
    HL('move (mv, rename, ren) : D'#130'place ou renomme des fichiers et des r'#130'pertoires (copie avec historique', 'move (mv, rename, ren): Move (rename) an item in a working copy or repository.');
    HL('usage : move SRC... DST', 'usage: move SRC... DST');
    WrLn('');
    HL('  suivie d''une suppression). WC -> WC ou URL -> URL.', '');
    O := SplitWords('r q force parents m F forcelog editor encoding');
  End
  Else
  If C = 'propdel' Then
  Begin
    HL('propdel (pdel, pd) : Supprime une propri'#130't'#130' de fichiers, de r'#130'pertoires ou de r'#130'visions.', 'propdel (pdel, pd): Remove a property from files, dirs, or revisions.');
    HL('usage : propdel PROPNAME [PATH...]', 'usage: propdel PROPNAME [PATH...]');
    WrLn('       propdel PROPNAME --revprop -r REV [TARGET]');
    WrLn('');
    O := SplitWords('q R depth r revprop cl');
  End
  Else
  If C = 'propedit' Then
  Begin
    HL('propedit (pedit, pe) : Modifie une propri'#130't'#130' avec un '#130'diteur externe.', 'propedit (pedit, pe): Edit a property with an external editor.');
    HL('usage : propedit PROPNAME TARGET...', 'usage: propedit PROPNAME TARGET...');
    WrLn('       propedit PROPNAME --revprop -r REV [TARGET]');
    WrLn('');
    O := SplitWords('r revprop editor encoding force');
  End
  Else
  If C = 'propget' Then
  Begin
    HL('propget (pget, pg) : Affiche la valeur d''une propri'#130't'#130' de fichiers, de r'#130'pertoires ou de r'#130'visions.', 'propget (pget, pg): Print the value of a property on files, dirs, or revisions.');
    HL('usage : propget PROPNAME [TARGET[@REV]...]', 'usage: propget PROPNAME [TARGET[@REV]...]');
    WrLn('       propget PROPNAME --revprop -r REV [TARGET]');
    WrLn('');
    O := SplitWords('v R depth r revprop strict xml cl');
  End
  Else
  If C = 'proplist' Then
  Begin
    HL('proplist (plist, pl) : Liste toutes les propri'#130't'#130's de fichiers, de r'#130'pertoires ou de r'#130'visions.', 'proplist (plist, pl): List all properties on files, dirs, or revisions.');
    HL('usage : proplist [TARGET[@REV]...]', 'usage: proplist [TARGET[@REV]...]');
    WrLn('       proplist --revprop -r REV [TARGET]');
    WrLn('');
    O := SplitWords('v R depth r q revprop xml cl');
  End
  Else
  If C = 'propset' Then
  Begin
    HL('propset (pset, ps) : Fixe la valeur d''une propri'#130't'#130'. Propri'#130't'#130's reconnues : svn:ignore,', 'propset (pset, ps): Set the value of a property on files, dirs, or revisions.');
    HL('usage : propset PROPNAME PROPVAL PATH...', 'usage: propset PROPNAME PROPVAL PATH...');
    WrLn('       propset PROPNAME --revprop -r REV PROPVAL [TARGET]');
    WrLn('');
    HL('  svn:global-ignores, svn:keywords, svn:eol-style, svn:executable,', '');
    HL('  svn:mime-type, svn:needs-lock, svn:externals, svn:auto-props.', '');
    O := SplitWords('F encoding q r targets R depth revprop force cl');
  End
  Else
  If C = 'relocate' Then
  Begin
    HL('relocate : R'#130#130'crit l''URL du d'#130'p'#147't dans la copie de travail (le d'#130'p'#147't a chang'#130' d''adresse).', 'relocate: Rewrite working copy URL metadata to reflect a syntactic change only.');
    HL('usage : relocate FROM-PREFIX TO-PREFIX [PATH...]', 'usage: relocate FROM-PREFIX TO-PREFIX [PATH...]');
    WrLn('       relocate TO-URL [PATH]');
    WrLn('');
    O := SplitWords('ignext');
  End
  Else
  If C = 'resolve' Then
  Begin
    HL('resolve : R'#130'sout les conflits des fichiers et r'#130'pertoires de la copie de travail.', 'resolve: Resolve conflicts on working copy files or directories.');
    HL('usage : resolve [PATH...]', 'usage: resolve [PATH...]');
    WrLn('');
    O := SplitWords('targets R depth q accept');
  End
  Else
  If C = 'resolved' Then
  Begin
    HL('resolved : Obsol'#138'te : retire l'''#130'tat de conflit (comme ''svn resolve --accept working'').', 'resolved: Remove ''conflicted'' state on working copy files or directories.');
    HL('usage : resolved PATH...', 'usage: resolved PATH...');
    WrLn('');
    O := SplitWords('targets R depth q');
  End
  Else
  If C = 'revert' Then
  Begin
    HL('revert : Annule les modifications locales (restaure les fichiers de base).', 'revert: Restore pristine working copy state (undo local changes).');
    HL('usage : revert PATH...', 'usage: revert PATH...');
    WrLn('');
    HL('  Sans -R, seule la cible elle-m'#136'me est r'#130'tablie.', '');
    O := SplitWords('targets R depth q cl');
  End
  Else
  If C = 'status' Then
  Begin
    HL('status (stat, st) : Affiche l'''#130'tat des fichiers et r'#130'pertoires de la copie de travail.', 'status (stat, st): Print the status of working copy files and directories.');
    HL('usage : status [PATH...]', 'usage: status [PATH...]');
    WrLn('');
    HL('  Premi'#138're colonne : '' '' aucune modification, ''A'' ajout'#130', ''C'' en conflit,', '');
    HL('  ''D'' supprim'#130', ''I'' ignor'#130', ''M'' modifi'#130', ''R'' remplac'#130', ''?'' non versionn'#130',', '');
    HL('  ''!'' manquant, ''~'' obstru'#130'. Deuxi'#138'me colonne : propri'#130't'#130's. Quatri'#138'me : ''+''', '');
    HL('  copie avec historique. Cinqui'#138'me : ''S'' commut'#130'. Sixi'#138'me : ''K'' verrouill'#130'.', '');
    HL('  Septi'#138'me : ''C'' conflit d''arborescence. Avec -u, ''*'' signale une version', '');
    HL('  plus r'#130'cente sur le serveur.', '');
    O := SplitWords('u v N depth q noignore incremental xml ignext cl');
  End
  Else
  If C = 'switch' Then
  Begin
    HL('switch (sw) : Met '#133' jour la copie de travail vers une autre URL du m'#136'me d'#130'p'#147't.', 'switch (sw): Update the working copy to a different URL within the same repository.');
    HL('usage : switch URL[@PEGREV] [PATH]', 'usage: switch URL[@PEGREV] [PATH]');
    WrLn('       switch --relocate FROM-PREFIX TO-PREFIX [PATH...]');
    WrLn('');
    O := SplitWords('r N depth setdepth q force ignext accept relocate');
  End
  Else
  If C = 'unlock' Then
  Begin
    HL('unlock : D'#130'verrouille des fichiers de la copie de travail ou du d'#130'p'#147't.', 'unlock: Unlock working copy paths or URLs.');
    HL('usage : unlock TARGET...', 'usage: unlock TARGET...');
    WrLn('');
    O := SplitWords('targets force q');
  End
  Else
  If C = 'update' Then
  Begin
    HL('update (up) : Apporte dans la copie de travail les modifications du d'#130'p'#147't.', 'update (up): Bring changes from the repository into the working copy.');
    HL('usage : update [PATH...]', 'usage: update [PATH...]');
    WrLn('');
    HL('  Sans r'#130'vision, met la copie '#133' jour '#133' HEAD ; sinon '#133' la r'#130'vision donn'#130'e par -r.', '  If no revision is given, bring working copy up-to-date with HEAD rev.');
    HL('  Pour chaque '#130'l'#130'ment, une ligne indique l''action : A ajout'#130', D supprim'#130',', '');
    HL('  U mis '#133' jour, C en conflit, G fusionn'#130', E existait. La deuxi'#138'me colonne', '');
    HL('  concerne les propri'#130't'#130's ; un ''C'' en quatri'#138'me colonne signale un conflit', '');
    HL('  d''arborescence.', '');
    O := SplitWords('r N depth setdepth q force ignext cl editor accept parents');
  End
  Else
  If C = 'upgrade' Then
  Begin
    HL('upgrade : Met '#133' jour le format de la copie de travail (sans effet avec Zero SVN).', 'upgrade: Upgrade the metadata storage format for a working copy.');
    HL('usage : upgrade [WCPATH...]', 'usage: upgrade [WCPATH...]');
    WrLn('');
    O := SplitWords('q');
  End
  Else
  Begin
    If LangFr Then ErrLn(Fmt1(Tr('"%s": unknown command.'), C0))
    Else ErrLn('"' + C0 + '": unknown command.');
    ErrLn('');
    Exit;
  End;
  If Length(O) > 0 Then
  Begin
    WrLn('');
    HL('Options valides :', 'Valid options:');
    For K := 0 To High(O) Do HelpOption(O[K]);
  End;
  WrLn('');
  HL('Options globales :', 'Global options:');
  HelpGlobal;
  WrLn('');
End;

Procedure HelpMain;
Begin
  HL('usage : svn <sous-commande> [options] [param'#138'tres]', 'usage: svn <subcommand> [options] [args]');
  HL('Client Subversion en ligne de commande (Zero SVN, OS2-Zero), version 1.14.3.', 'Subversion command-line client (Zero SVN, OS2-Zero), version 1.14.3.');
  HL('Taper ''svn help <sous-commande>'' pour l''aide sur une sous-commande.', 'Type ''svn help <subcommand>'' for help on a specific subcommand.');
  HL('Sous OS2-Zero, ''svn /?'' et ''svn <sous-commande> /?'' donnent la m'#136'me aide.', 'On OS2-Zero, ''svn /?'' and ''svn <subcommand> /?'' give the same help.');
  HL('Taper ''svn --version'' pour la version du programme et les modules d''acc'#138's,', 'Type ''svn --version'' to see the program version and RA modules,');
  HL('   ''svn --version --quiet'' pour le seul num'#130'ro de version.', '     ''svn --version --quiet'' to see just the version number.');
  HL('', '');
  HL('La plupart des sous-commandes prennent des fichiers ou des r'#130'pertoires en', 'Most subcommands take file and/or directory arguments, recursing');
  HL('param'#138'tres et descendent dans les r'#130'pertoires. Sans param'#138'tre, elles', 'on the directories.  If no arguments are supplied to such a');
  HL('agissent sur le r'#130'pertoire courant (inclus).', 'command, it recurses on the current directory (inclusive) by default.');
  HL('', '');
  HL('Sous-commandes disponibles :', 'Available subcommands:');
  WrLn('   add');
  WrLn('   blame (praise, annotate, ann)');
  WrLn('   cat');
  WrLn('   changelist (cl)');
  WrLn('   checkout (co)');
  WrLn('   cleanup');
  WrLn('   commit (ci)');
  WrLn('   copy (cp)');
  WrLn('   delete (del, remove, rm)');
  WrLn('   diff (di)');
  WrLn('   export');
  WrLn('   help (?, h)');
  WrLn('   import');
  WrLn('   info');
  WrLn('   list (ls)');
  WrLn('   lock');
  WrLn('   log');
  WrLn('   merge');
  WrLn('   mergeinfo');
  WrLn('   mkdir');
  WrLn('   move (mv, rename, ren)');
  WrLn('   propdel (pdel, pd)');
  WrLn('   propedit (pedit, pe)');
  WrLn('   propget (pget, pg)');
  WrLn('   proplist (plist, pl)');
  WrLn('   propset (pset, ps)');
  WrLn('   relocate');
  WrLn('   resolve');
  WrLn('   resolved');
  WrLn('   revert');
  WrLn('   status (stat, st)');
  WrLn('   switch (sw)');
  WrLn('   unlock');
  WrLn('   update (up)');
  WrLn('   upgrade');
  HL('', '');
  HL('Subversion est un outil de gestion de versions.', 'Subversion is a tool for version control.');
  HL('Zero SVN parle aux serveurs svnserve (svn://) et Apache mod_dav_svn', 'Zero SVN talks to svnserve (svn://) and Apache mod_dav_svn (http://, https://)');
  HL('(http://, https://). Pour plus d''informations, voir http://subversion.apache.org/', 'servers. For additional information, see http://subversion.apache.org/');
End;

{ ==================================================================== }
{ Partie 16 - Programme principal : options et sous-commandes            }
{ ==================================================================== }

Procedure ShowVersion;
Begin
  If OptQuiet Then
  Begin
    WrLn(SVN_VERSION);
    Exit;
  End;
  WrLn(Fmt2(Tr('svn, version %s%s'), SVN_VERSION, ' (Zero SVN ' + ZERO_VERSION + ')'));
  If IS_OS2 Then WrLn(Tr('   compiled for OS2-Zero with OS2PC'))
  Else WrLn(Tr('   compiled with Free Pascal (test build for Linux)'));
  WrLn('');
  WrLn('Copyright (C) 2026 Sylvain Maltais (OS2-Zero). Zero SVN is an independent');
  WrLn('reimplementation of the Subversion 1.14 command-line client; Subversion is');
  WrLn('a project of the Apache Software Foundation (http://subversion.apache.org/).');
  WrLn('');
  WrLn(Tr('The following repository access (RA) modules are available:'));
  WrLn('');
  WrLn(Tr('* ra_svn : Module for accessing a repository using the svn network protocol.'));
  WrLn(Tr('  - handles ''svn'' scheme'));
  WrLn(Tr('* ra_serf : Module for accessing a repository via WebDAV protocol using serf.'));
  WrLn(Tr('  - handles ''http'' scheme'));
  If IS_OS2 Then WrLn(Tr('  - handles ''https'' scheme'));
  WrLn('');
End;

Var
  CmdArgs : TStrArr;
  ArgPos : LongInt;

{ valeur d'une option : "--opt=val", "-rVAL" ou l'argument suivant }
Function OptValue(Const A : AnsiString; Var Inline_ : AnsiString; Const Name : AnsiString) : AnsiString;
Begin
  If Inline_ <> #1 Then
  Begin
    Result := Inline_;
    Inline_ := #1;
    Exit;
  End;
  Inc(ArgPos);
  If ArgPos > High(CmdArgs) Then
  Begin
    ErrPush(205001, Tr('Not enough arguments provided'));
    Fatal(205001, Fmt1(Tr('missing argument: %s'), Name));
  End;
  Result := CmdArgs[ArgPos];
  If A = '' Then ;
End;

Procedure AddChange(Const S : AnsiString);
Var P : TStrArr; K, D, A, B, J : LongInt; X : AnsiString;
Begin
  P := SplitStr(ReplaceChar(S, ' ', ','), ',');
  For K := 0 To High(P) Do
  Begin
    X := TrimS(P[K]);
    If X = '' Then Continue;
    If (UpCase(X[1]) = 'R') Then X := Copy(X, 2, Length(X));
    D := Pos('-', Copy(X, 2, Length(X)));
    If D > 0 Then
    Begin
      A := StrToIntDef(Copy(X, 1, D), -1);
      B := StrToIntDef(Copy(X, D + 2, Length(X)), -1);
      If (A < 0) Or (B < 0) Then Fatal(205000, Fmt1(Tr('Non-numeric change argument (%s) given to -c'), S));
      For J := A To B Do
      Begin
        SetLength(OptChanges, Length(OptChanges) + 1);
        OptChanges[High(OptChanges)] := J;
      End;
      Continue;
    End;
    A := StrToIntDef(X, 0);
    If A = 0 Then
    Begin
      If StrToIntDef(X, -999999) = 0 Then
        Fatal(205000, Tr('There is no change 0'));
      Fatal(205000, Fmt1(Tr('Non-numeric change argument (%s) given to -c'), S));
    End;
    SetLength(OptChanges, Length(OptChanges) + 1);
    OptChanges[High(OptChanges)] := A;
  End;
End;

Procedure ParseDepthArg(Const S : AnsiString; Var D : LongInt);
Begin
  D := DepthParse(S);
  If D = DP_UNKNOWN Then
    Fatal(205000, Fmt1(Tr('''%s'' is not a valid depth; try ''empty'', ''files'', ''immediates'', or ''infinity'''), S));
End;

Procedure SvnMain;
Var A, Cmd, Lo, V, Inl, Sh : AnsiString; K, J, NonRec : LongInt; Help, Version, PassStdin, ForceInter : Boolean; L : TStrArr;
    T : AnsiString;
Begin
  InitLang;
  InitTz;
  NetTrace := GetEnvVar('SVN_ZERO_TRACE');
  RevInit(OptRev1);
  RevInit(OptRev2);
  OptRevCount := 0;
  OptDepth := DP_UNKNOWN;
  OptSetDepth := DP_UNKNOWN;
  OptLimit := 0;
  OptNativeEol := '';
  NonRec := 0;
  Help := False;
  Version := False;
  PassStdin := False;
  ForceInter := False;
  SetLength(CiNotes, 0);
  Cmd := '';
  SetLength(Args, 0);
  CmdArgs := ProgramArgs;
  ArgPos := 0;
  While ArgPos <= High(CmdArgs) Do
  Begin
    A := CmdArgs[ArgPos];
    If (A = '--') Then
    Begin
      For K := ArgPos + 1 To High(CmdArgs) Do AddStr(Args, CmdArgs[K]);
      Break;
    End;
    If (Length(A) > 2) And (A[1] = '-') And (A[2] = '-') Then
    Begin
      Inl := #1;
      Lo := A;
      K := Pos('=', A);
      If K > 0 Then
      Begin
        Lo := Copy(A, 1, K - 1);
        Inl := Copy(A, K + 1, Length(A));
      End;
      If Lo = '--revision' Then ParseRevOption(OptValue(A, Inl, Lo))
      Else If Lo = '--change' Then AddChange(OptValue(A, Inl, Lo))
      Else If Lo = '--message' Then
      Begin
        OptMsg := OptValue(A, Inl, Lo);
        If Not IsUtf8(OptMsg) Then OptMsg := N2U(OptMsg);
        OptMsgGiven := True;
      End
      Else If Lo = '--file' Then OptFile := OptValue(A, Inl, Lo)
      Else If Lo = '--verbose' Then OptVerbose := True
      Else If Lo = '--quiet' Then OptQuiet := True
      Else If Lo = '--non-recursive' Then NonRec := 1
      Else If Lo = '--recursive' Then OptRecursive := True
      Else If Lo = '--depth' Then ParseDepthArg(OptValue(A, Inl, Lo), OptDepth)
      Else If Lo = '--set-depth' Then OptSetDepth := DepthParse(OptValue(A, Inl, Lo))
      Else If Lo = '--xml' Then OptXml := True
      Else If Lo = '--limit' Then OptLimit := StrToIntDef(OptValue(A, Inl, Lo), 0)
      Else If Lo = '--stop-on-copy' Then OptStopOnCopy := True
      Else If Lo = '--force' Then OptForce := True
      Else If Lo = '--force-log' Then OptForceLog := True
      Else If Lo = '--username' Then
      Begin
        OptUser := OptValue(A, Inl, Lo);
        OptUserSet := True;
      End
      Else If Lo = '--password' Then
      Begin
        OptPass := OptValue(A, Inl, Lo);
        OptPassSet := True;
      End
      Else If Lo = '--password-from-stdin' Then PassStdin := True
      Else If Lo = '--no-auth-cache' Then OptNoAuthCache := True
      Else If Lo = '--non-interactive' Then OptNonInteractive := True
      Else If Lo = '--force-interactive' Then ForceInter := True
      Else If StartsWith(Lo, '--trust-server-cert') Then
      Begin
        If (Lo = '--trust-server-cert-failures') Then OptValue(A, Inl, Lo);
      End
      Else If Lo = '--config-dir' Then OptConfigDir := OptValue(A, Inl, Lo)
      Else If Lo = '--config-option' Then OptValue(A, Inl, Lo)
      Else If Lo = '--show-updates' Then OptShowUpdates := True
      Else If Lo = '--no-ignore' Then OptNoIgnore := True
      Else If Lo = '--incremental' Then OptIncremental := True
      Else If Lo = '--revprop' Then OptRevprop := True
      Else If Lo = '--parents' Then OptParents := True
      Else If Lo = '--keep-local' Then OptKeepLocal := True
      Else If Lo = '--summarize' Then OptSummarize := True
      Else If Lo = '--ignore-ancestry' Then
      Begin
        OptIgnoreAncestry := True;
        OptIgnoreAncestrySw := True;
      End
      Else If Lo = '--notice-ancestry' Then OptIgnoreAncestry := False
      Else If (Lo = '--changelist') Or (Lo = '--cl') Then AddStr(OptChangelists, N2U(OptValue(A, Inl, Lo)))
      Else If Lo = '--keep-changelists' Then OptKeepChangelists := True
      Else If Lo = '--no-unlock' Then OptNoUnlock := True
      Else If Lo = '--ignore-externals' Then OptIgnoreExternals := True
      Else If Lo = '--include-externals' Then OptIncludeExternals := True
      Else If Lo = '--dry-run' Then OptDryRun := True
      Else If Lo = '--record-only' Then OptRecordOnly := True
      Else If Lo = '--remove' Then OptRemove := True
      Else If Lo = '--show-item' Then OptShowItem := OptValue(A, Inl, Lo)
      Else If Lo = '--show-revs' Then OptShowItem := OptValue(A, Inl, Lo)
      Else If Lo = '--no-newline' Then OptNoNewline := True
      Else If Lo = '--strict' Then OptStrict := True
      Else If Lo = '--with-all-revprops' Then OptWithAllRevprops := True
      Else If Lo = '--with-no-revprops' Then
      Else If Lo = '--with-revprop' Then AddStr(OptWithRevprops, OptValue(A, Inl, Lo))
      Else If Lo = '--extensions' Then AddStr(OptExtensions, OptValue(A, Inl, Lo))
      Else If Lo = '--targets' Then OptTargetsFile := OptValue(A, Inl, Lo)
      Else If Lo = '--encoding' Then OptEncoding := OptValue(A, Inl, Lo)
      Else If Lo = '--relocate' Then OptRelocate := True
      Else If Lo = '--no-auto-props' Then OptNoAutoProps := True
      Else If Lo = '--auto-props' Then OptAutoProps := True
      Else If Lo = '--editor-cmd' Then OptEditorCmd := OptValue(A, Inl, Lo)
      Else If Lo = '--old' Then OptOld := OptValue(A, Inl, Lo)
      Else If Lo = '--new' Then OptNew := OptValue(A, Inl, Lo)
      Else If Lo = '--remove-unversioned' Then OptRemoveUnversioned := True
      Else If Lo = '--remove-ignored' Then OptRemoveIgnored := True
      Else If Lo = '--vacuum-pristines' Then OptVacuum := True
      Else If Lo = '--git' Then OptGitFormat := True
      Else If Lo = '--no-diff-added' Then OptNoDiffAdded := True
      Else If Lo = '--no-diff-deleted' Then OptNoDiffDeleted := True
      Else If Lo = '--show-copies-as-adds' Then OptShowCopiesAsAdds := True
      Else If Lo = '--properties-only' Then OptPropsOnly := True
      Else If Lo = '--use-merge-history' Then OptUseMergeHistory := True
      Else If Lo = '--reintegrate' Then OptReintegrate := True
      Else If Lo = '--allow-mixed-revisions' Then OptAllowMixed := True
      Else If Lo = '--accept' Then
      Begin
        OptAccept := OptValue(A, Inl, Lo);
        If OptAccept = 'p' Then OptAccept := 'postpone'
        Else If OptAccept = 'mf' Then OptAccept := 'mine-full'
        Else If OptAccept = 'tf' Then OptAccept := 'theirs-full'
        Else If OptAccept = 'mc' Then OptAccept := 'mine-conflict'
        Else If OptAccept = 'tc' Then OptAccept := 'theirs-conflict';
      End
      Else If Lo = '--native-eol' Then
      Begin
        V := OptValue(A, Inl, Lo);
        If V = 'LF' Then OptNativeEol := #10
        Else If V = 'CR' Then OptNativeEol := #13
        Else If V = 'CRLF' Then OptNativeEol := #13#10
        Else Fatal(205000, Tr('Syntax error in native-eol argument ''') + V + '''');
      End
      Else If Lo = '--ignore-keywords' Then OptIgnoreKeywords := True
      Else If Lo = '--search' Then AddStr(OptSearch, OptValue(A, Inl, Lo))
      Else If Lo = '--diff' Then
      Else If (Lo = '--internal-diff') Or (Lo = '--ignore-whitespace') Then
      Else If (Lo = '--diff-cmd') Or (Lo = '--diff3-cmd') Then OptValue(A, Inl, Lo)
      Else If Lo = '--version' Then Version := True
      Else If Lo = '--help' Then Help := True
      Else
      Begin
        ErrLn(Fmt1(Tr('svn: invalid option: %s'), A));
        ErrLn(Fmt1(Tr('Type ''%s help'' for usage.'), 'svn'));
        Halt(1);
      End;
    End
    Else If (Length(A) >= 2) And (A[1] = '-') And Not (A[2] In ['0'..'9']) Then
    Begin
      { options courtes, eventuellement groupees (-vq) ou collees (-r5) }
      J := 2;
      While J <= Length(A) Do
      Begin
        Sh := A[J];
        If J < Length(A) Then Inl := Copy(A, J + 1, Length(A)) Else Inl := #1;
        Case A[J] Of
          'r' : Begin ParseRevOption(OptValue(A, Inl, '-r')); Break; End;
          'c' : Begin AddChange(OptValue(A, Inl, '-c')); Break; End;
          'm' :
            Begin
              OptMsg := OptValue(A, Inl, '-m');
              If Not IsUtf8(OptMsg) Then OptMsg := N2U(OptMsg);
              OptMsgGiven := True;
              Break;
            End;
          'F' : Begin OptFile := OptValue(A, Inl, '-F'); Break; End;
          'l' : Begin OptLimit := StrToIntDef(OptValue(A, Inl, '-l'), 0); Break; End;
          'x' : Begin AddStr(OptExtensions, OptValue(A, Inl, '-x')); Break; End;
          'v' : OptVerbose := True;
          'q' : OptQuiet := True;
          'N' : NonRec := 1;
          'R' : OptRecursive := True;
          'u' : OptShowUpdates := True;
          'g' : OptUseMergeHistory := True;
          'h', '?' : Help := True;
        Else
          ErrLn(Fmt1(Tr('svn: invalid option character: %s'), Sh));
          ErrLn(Fmt1(Tr('Type ''%s help'' for usage.'), 'svn'));
          Halt(1);
        End;
        Inc(J);
      End;
    End
    { /? : aide, comme les autres commandes d'OS2-Zero (svn /? = svn help ;
      svn checkout /? = svn help checkout) }
    Else If A = '/?' Then Help := True
    Else If Cmd = '' Then Cmd := A
    Else AddStr(Args, A);
    Inc(ArgPos);
  End;
  If OptTargetsFile <> '' Then
  Begin
    If Not FileRead(OptTargetsFile, T) Then Fatal(2, Fmt1(Tr('Can''t open file ''%s'''), OptTargetsFile));
    L := SplitStr(ReplaceChar(T, #13, #10), #10);
    For K := 0 To High(L) Do
      If TrimS(L[K]) <> '' Then AddStr(Args, TrimS(L[K]));
  End;
  If PassStdin Then
  Begin
    If ReadStdLine(T) Then
    Begin
      OptPass := T;
      OptPassSet := True;
    End;
    OptNonInteractive := True;
  End;
  If Not StdInIsTTY And Not ForceInter Then OptNonInteractive := True;
  OptQuietGiven := OptQuiet;
  If Version And ((Cmd = '') Or (Cmd = 'help')) Then
  Begin
    ShowVersion;
    Exit;
  End;
  If (Cmd = '') And Help Then Cmd := 'help';
  If Cmd = '' Then
  Begin
    ErrLn(Fmt1(Tr('Type ''%s help'' for usage.'), 'svn'));
    ExitCodeVal := 1;
    Exit;
  End;
  Lo := CmdName(Cmd);
  If (Cmd = 'help') Or (Cmd = 'h') Or (Cmd = '?') Or Help Then
  Begin
    If Help And (Lo <> '') And (Lo <> 'help') Then
    Begin
      HelpCommand(Lo);
      Exit;
    End;
    If Length(Args) = 0 Then HelpMain
    Else For K := 0 To High(Args) Do HelpCommand(Args[K]);
    Exit;
  End;
  If Lo = '' Then
  Begin
    ErrLn(Fmt1(Tr('Unknown subcommand: ''%s'''), Cmd));
    ErrLn(Fmt1(Tr('Type ''%s help'' for usage.'), 'svn'));
    ExitCodeVal := 1;
    Exit;
  End;
  { -N : profondeur selon la commande }
  If (NonRec = 1) And (OptDepth = DP_UNKNOWN) Then
  Begin
    If (Lo = 'checkout') Or (Lo = 'update') Or (Lo = 'switch') Or (Lo = 'export') Or (Lo = 'import') Or (Lo = 'diff') Or
      (Lo = 'merge') Then OptDepth := DP_FILES
    Else If Lo = 'status' Then OptDepth := DP_IMMEDIATES
    Else OptDepth := DP_EMPTY;
  End;
  If OptRecursive And (OptDepth = DP_UNKNOWN) Then OptDepth := DP_INFINITY;
  If OptMsgGiven And (OptFile <> '') Then
    Fatal(205000, Tr('The --message (-m) and --file (-F) options are mutually exclusive'));
  If (Length(OptChanges) > 0) And (OptRevCount > 0) Then
    Fatal(205000, Tr('Multiple revision arguments encountered; can''t specify -c twice, or both -c and -r'));
  If (Length(OptChanges) > 0) And (Lo <> 'merge') And (Lo <> 'log') And (Lo <> 'diff') And (Length(OptChanges) = 1) Then
  Begin
    { -c N ailleurs : -r N }
    OptRev1.Kind := RV_NUM;
    OptRev1.Num := Abs(OptChanges[0]);
    OptRevCount := 1;
  End;
  UpdTotalText := 0;
  UpdTotalProp := 0;
  UpdTotalTree := 0;
  UpdSkipped := 0;
  If Lo = 'checkout' Then CmdCheckout
  Else If Lo = 'update' Then CmdUpdate
  Else If Lo = 'commit' Then CmdCommit
  Else If Lo = 'add' Then CmdAdd
  Else If Lo = 'delete' Then CmdDelete
  Else If Lo = 'copy' Then CmdCopyMove(False)
  Else If Lo = 'move' Then CmdCopyMove(True)
  Else If Lo = 'mkdir' Then CmdMkdir
  Else If Lo = 'status' Then CmdStatus
  Else If Lo = 'diff' Then CmdDiff
  Else If Lo = 'log' Then CmdLog
  Else If Lo = 'info' Then CmdInfo
  Else If Lo = 'list' Then CmdList
  Else If Lo = 'cat' Then CmdCat
  Else If Lo = 'revert' Then CmdRevert
  Else If Lo = 'cleanup' Then CmdCleanup
  Else If Lo = 'export' Then CmdExport
  Else If Lo = 'import' Then CmdImport
  Else If Lo = 'blame' Then CmdBlame
  Else If Lo = 'propget' Then CmdPropgetList(False)
  Else If Lo = 'proplist' Then CmdPropgetList(True)
  Else If Lo = 'propset' Then CmdPropset(False)
  Else If Lo = 'propdel' Then CmdPropset(True)
  Else If Lo = 'propedit' Then CmdPropedit
  Else If Lo = 'resolve' Then CmdResolve(False)
  Else If Lo = 'resolved' Then CmdResolve(True)
  Else If Lo = 'switch' Then CmdSwitch
  Else If Lo = 'relocate' Then CmdRelocate
  Else If Lo = 'merge' Then CmdMerge
  Else If Lo = 'mergeinfo' Then CmdMergeinfo
  Else If Lo = 'lock' Then CmdLock(False)
  Else If Lo = 'unlock' Then CmdLock(True)
  Else If Lo = 'changelist' Then CmdChangelist
  Else If Lo = 'upgrade' Then CmdUpgrade;
  If RaIsOpen Then NetClose;
  If WcLoaded And WcDirty Then WcSave;
End;

{ ==================================================================== }
{ Partie 16 - Programme principal                                       }
{ ==================================================================== }

Begin
  InitPlatform;
  SBInit(OutBuf);
  NetIn := '';
  NetPos := 1;
  SvnMain;
  FlushOut;
  Halt(ExitCodeVal);
End.
