{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PERL - Zero Perl, interpreteur du langage Perl 5 pour OS2-Zero.
}

(* Zero Perl
   =========

   PERL.EXE execute des programmes Perl 5 (syntaxe et comportement de
   perl 5.38) en mode texte, dans une fenetre OS/2 ou sur la console serie.
   Tout l'interpreteur est dans ce fichier : analyse lexicale, analyse
   syntaxique vers un arbre, evaluation de l'arbre, moteur d'expressions
   regulieres, fonctions integrees et modules de base.

   Utilisation (comme perl) :
     PERL [options] [programme.pl] [arguments]
     PERL -e "code" [arguments]
     PERL              lit le programme sur l'entree standard
   Options : -e -E (plusieurs -e se suivent ligne par ligne), -n -p -l[oct]
   -a -F/motif/ -i[ext] -c -w -W -X -v -V -V:nom -h -? -I rep -M module
   -m module -x[rep] -s -0[oct] -C (accepte) -T -t (acceptes) -d (refuse :
   pas de debogueur), -S (cherche le programme dans PATH).

   Organisation de l'interpreteur
   - Valeurs : enregistrement TValue (indefini, entier 64 bits, entier non
     signe, flottant double, chaine, reference, glob, alias, double valeur).
     Les conteneurs (SV scalaire, AV tableau, HV hachage, CV code, GV
     symbole, IO descripteur) sont des objets du tas, beni ou non.
   - Memoire : ramasse-miettes par marquage et balayage (racines : table
     des symboles, cadres d'appel, pile de valeurs, sauvegardes de local,
     plus un balayage prudent de la pile du processeur). Un objet beni dont
     la classe a DESTROY est detruit des qu'il n'est plus accessible : a la
     fin du bloc de ses variables my, ou au plus tard a la fin du programme
     (destruction globale).
   - Analyse : analyseur a descente recursive qui suit la grammaire de Perl
     (operateurs et priorites, listes, contexte, blocs, modificateurs,
     here-docs, q qq qw qr m s tr y, interpolation, prototypes, signatures).
   - Execution : chaque noeud de l'arbre est evalue en contexte scalaire,
     liste ou vide ; next/last/redo/return/die passent par des exceptions.
   - Expressions regulieres : moteur a retour arriere propre (classes,
     quantificateurs gourmands, paresseux et possessifs, groupes nommes,
     references arriere, lookahead et lookbehind, \G, modificateurs imsxgcoe
     et r, @- @+ %+ %-, pos).
   - Modules de base integres : strict, warnings, utf8, feature, vars,
     constant, parent, base, lib, overload, Exporter, Carp, Data::Dumper,
     List::Util, Scalar::Util, POSIX, Cwd, File::Basename, File::Spec,
     File::Spec::Functions, File::Path, File::Copy, File::Find, File::Temp,
     Getopt::Long, Getopt::Std, Time::Local, Time::HiRes, Text::Wrap,
     Text::ParseWords, Term::ANSIColor, Test::More, Test::Simple,
     Digest::MD5, MIME::Base64, JSON::PP, Storable (dclone), Sys::Hostname,
     IO::File, IO::Handle, English, FindBin, Config. Les autres modules se
     cherchent dans @INC (C:\PERL\LIB, C:\PERL\SITE\LIB, ou installes par
     CPAN.EXE) ; les modules XS (code C) ne peuvent pas etre charges.
   - Systeme : system, exec, qx et les tubes d'open passent par CMD.EXE /C
     (une commande simple, sans tube ni redirection, lance directement le
     programme ; la ligne vide que CMD ajoute apres ses commandes internes
     est retiree de qx) ;
     %ENV, @ARGV, $0, $$, exit, stat, opendir, glob, unlink, rename...
     fork, alarm, les signaux autres que __WARN__ et __DIE__, les sockets
     et les formats (format/write) ne sont pas pris en charge.

   Contrat avec Perl Developer (PERLDEV.EXE) : PERL.EXE -c fichier.pl ecrit
   "fichier.pl syntax OK" (ou les erreurs "message at fichier.pl line N.")
   sur la sortie d'erreur ; PERL.EXE fichier.pl args execute le programme,
   les entrees et sorties standard sont redirigeables et le code de sortie
   est celui d'exit ; PERL.EXE -v donne la version.

   OS2-Zero ne dit pas a un processus ou sa sortie standard est redirigee
   (GetStdHandle rend toujours la console) : apres un fils redirige
   (qx, system avec >, open3), PERL.EXE rouvre le fichier que son parent
   Zero Perl ou Zero CPAN lui a donne (variable ZPERL_STDOUT "chemin*tic"),
   sinon il revient a la console. Une redirection faite par CMD.EXE
   (PERL x.pl > f) est donc perdue apres le premier qx ou system.

   Le meme source se compile avec Free Pascal pour des essais sous Linux
   (fpc PERL.PAS) : les sorties se comparent alors a celles de perl.
*)

Program PERL;

{$R-,S-,I-}

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-,Q-}
{$M 16777216}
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
  PERL_VERSION = '5.38.2';
  PERL_VSTR = 'v5.38.2';
  PERL_NUMVER = '5.038002';
  ZPERL_VERSION = '1.0';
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
{ Partie 2 - Grands entiers, conversions nombre <-> chaine exactes     }
{ (repris de NODE.PAS)                                                 }
{ ==================================================================== }

{ Operations sur des magnitudes : tableaux de membres de 32 bits, poids
  faible en tete, longueur explicite (sans zeros de tete). }

Function MagCmp(A : PLWArr; NA : LongInt; B : PLWArr; NB : LongInt) : LongInt;
Var I : LongInt;
Begin
  If NA <> NB Then
  Begin
    If NA < NB Then MagCmp := -1 Else MagCmp := 1;
    Exit;
  End;
  For I := NA - 1 DownTo 0 Do
    If A^[I] <> B^[I] Then
    Begin
      If A^[I] < B^[I] Then MagCmp := -1 Else MagCmp := 1;
      Exit;
    End;
  MagCmp := 0;
End;

{ R := A + B ; R a la place de Max(NA,NB)+1 membres ; renvoie la longueur }
Function MagAdd(A : PLWArr; NA : LongInt; B : PLWArr; NB : LongInt; R : PLWArr) : LongInt;
Var I, N : LongInt; C : QWord; X, Y : LongWord;
Begin
  If NA < NB Then N := NB Else N := NA;
  C := 0;
  For I := 0 To N - 1 Do
  Begin
    If I < NA Then X := A^[I] Else X := 0;
    If I < NB Then Y := B^[I] Else Y := 0;
    C := C + QWord(X) + QWord(Y);
    R^[I] := LongWord(C And $FFFFFFFF);
    C := C Shr 32;
  End;
  If C <> 0 Then Begin R^[N] := LongWord(C); Inc(N); End;
  MagAdd := N;
End;

{ R := A - B (A >= B) ; renvoie la longueur }
Function MagSub(A : PLWArr; NA : LongInt; B : PLWArr; NB : LongInt; R : PLWArr) : LongInt;
Var I, N : LongInt; Br : Int64; T : Int64; Y : LongWord;
Begin
  Br := 0;
  For I := 0 To NA - 1 Do
  Begin
    If I < NB Then Y := B^[I] Else Y := 0;
    T := Int64(A^[I]) - Int64(Y) - Br;
    If T < 0 Then Begin T := T + Int64($100000000); Br := 1; End Else Br := 0;
    R^[I] := LongWord(T);
  End;
  N := NA;
  While (N > 0) And (R^[N - 1] = 0) Do Dec(N);
  MagSub := N;
End;

{ A := A * M + Add (en place) ; renvoie la longueur }
Function MagMulSmall(A : PLWArr; NA : LongInt; M, Add : LongWord) : LongInt;
Var I : LongInt; C : QWord;
Begin
  C := Add;
  For I := 0 To NA - 1 Do
  Begin
    C := QWord(A^[I]) * QWord(M) + C;
    A^[I] := LongWord(C And $FFFFFFFF);
    C := C Shr 32;
  End;
  If C <> 0 Then Begin A^[NA] := LongWord(C); Inc(NA); End;
  While (NA > 0) And (A^[NA - 1] = 0) Do Dec(NA);
  MagMulSmall := NA;
End;

{ A := A div D (en place) ; renvoie le reste }
Function MagDivSmall(A : PLWArr; Var NA : LongInt; D : LongWord) : LongWord;
Var I : LongInt; R : QWord;
Begin
  R := 0;
  For I := NA - 1 DownTo 0 Do
  Begin
    R := (R Shl 32) Or A^[I];
    A^[I] := LongWord(R Div D);
    R := R Mod D;
  End;
  While (NA > 0) And (A^[NA - 1] = 0) Do Dec(NA);
  MagDivSmall := LongWord(R);
End;

{ R := A * B (R distinct, NA+NB membres) }
Function MagMul(A : PLWArr; NA : LongInt; B : PLWArr; NB : LongInt; R : PLWArr) : LongInt;
Var I, J, N : LongInt; C : QWord;
Begin
  For I := 0 To NA + NB Do R^[I] := 0;
  For I := 0 To NA - 1 Do
  Begin
    C := 0;
    If A^[I] = 0 Then Continue;
    For J := 0 To NB - 1 Do
    Begin
      C := QWord(A^[I]) * QWord(B^[J]) + QWord(R^[I + J]) + C;
      R^[I + J] := LongWord(C And $FFFFFFFF);
      C := C Shr 32;
    End;
    R^[I + NB] := LongWord(C);
  End;
  N := NA + NB;
  While (N > 0) And (R^[N - 1] = 0) Do Dec(N);
  MagMul := N;
End;

Function MagBitLen(A : PLWArr; NA : LongInt) : LongInt;
Var X : LongWord; B : LongInt;
Begin
  If NA = 0 Then Begin MagBitLen := 0; Exit; End;
  X := A^[NA - 1]; B := 0;
  While X <> 0 Do Begin Inc(B); X := X Shr 1; End;
  MagBitLen := (NA - 1) * 32 + B;
End;

{ R := A shl S ; renvoie la longueur }
Function MagShl(A : PLWArr; NA : LongInt; S : LongInt; R : PLWArr) : LongInt;
Var W, B, I, N : LongInt;
Begin
  If NA = 0 Then Begin MagShl := 0; Exit; End;
  W := S Div 32; B := S Mod 32;
  N := NA + W + 1;
  R^[N - 1] := 0;
  If B = 0 Then
  Begin
    For I := NA - 1 DownTo 0 Do R^[I + W] := A^[I];
    R^[N - 1] := 0;
  End
  Else
  Begin
    R^[NA + W] := A^[NA - 1] Shr (32 - B);
    For I := NA - 1 DownTo 1 Do
      R^[I + W] := (A^[I] Shl B) Or (A^[I - 1] Shr (32 - B));
    R^[W] := A^[0] Shl B;
  End;
  For I := 0 To W - 1 Do R^[I] := 0;
  While (N > 0) And (R^[N - 1] = 0) Do Dec(N);
  MagShl := N;
End;

{ R := A shr S ; renvoie la longueur ; Lost = des bits non nuls ont ete perdus }
Function MagShr(A : PLWArr; NA : LongInt; S : LongInt; R : PLWArr; Var Lost : Boolean) : LongInt;
Var W, B, I, N : LongInt;
Begin
  W := S Div 32; B := S Mod 32;
  Lost := False;
  For I := 0 To W - 1 Do If (I < NA) And (A^[I] <> 0) Then Lost := True;
  If W >= NA Then Begin MagShr := 0; Exit; End;
  If (B > 0) And ((A^[W] And ((LongWord(1) Shl B) - 1)) <> 0) Then Lost := True;
  N := NA - W;
  For I := 0 To N - 1 Do
  Begin
    If B = 0 Then R^[I] := A^[I + W]
    Else
    Begin
      R^[I] := A^[I + W] Shr B;
      If I + W + 1 < NA Then R^[I] := R^[I] Or (A^[I + W + 1] Shl (32 - B));
    End;
  End;
  While (N > 0) And (R^[N - 1] = 0) Do Dec(N);
  MagShr := N;
End;

{ division de Knuth (algorithme D) : Q := A div B, R := A mod B.
  Q a NA-NB+1 membres, R a NB membres. }
Procedure MagDivMod(A : PLWArr; NA : LongInt; B : PLWArr; NB : LongInt;
  Q : PLWArr; Var NQ : LongInt; R : PLWArr; Var NR : LongInt);
Var S, I, J : LongInt; U, V : PLWArr; Qh, Rh, P, T : QWord; Br, K : Int64; Rem : LongWord; Lost : Boolean;
Begin
  If MagCmp(A, NA, B, NB) < 0 Then
  Begin
    NQ := 0;
    For I := 0 To NA - 1 Do R^[I] := A^[I];
    NR := NA;
    Exit;
  End;
  If NB = 1 Then
  Begin
    For I := 0 To NA - 1 Do Q^[I] := A^[I];
    NQ := NA;
    Rem := MagDivSmall(Q, NQ, B^[0]);
    R^[0] := Rem;
    If Rem = 0 Then NR := 0 Else NR := 1;
    Exit;
  End;
  { normalisation }
  S := 0;
  While (B^[NB - 1] Shl S) And $80000000 = 0 Do Inc(S);
  GetMem(U, (NA + 2) * 4);
  GetMem(V, (NB + 1) * 4);
  FillChar(U^, (NA + 2) * 4, 0);
  FillChar(V^, (NB + 1) * 4, 0);
  If S > 0 Then
  Begin
    For I := NB - 1 DownTo 1 Do V^[I] := (B^[I] Shl S) Or (B^[I - 1] Shr (32 - S));
    V^[0] := B^[0] Shl S;
    U^[NA] := A^[NA - 1] Shr (32 - S);
    For I := NA - 1 DownTo 1 Do U^[I] := (A^[I] Shl S) Or (A^[I - 1] Shr (32 - S));
    U^[0] := A^[0] Shl S;
  End
  Else
  Begin
    For I := 0 To NB - 1 Do V^[I] := B^[I];
    For I := 0 To NA - 1 Do U^[I] := A^[I];
    U^[NA] := 0;
  End;
  For J := NA - NB DownTo 0 Do
  Begin
    T := (QWord(U^[J + NB]) Shl 32) Or U^[J + NB - 1];
    Qh := T Div V^[NB - 1];
    Rh := T Mod V^[NB - 1];
    While (Qh >= QWord($100000000)) Or
          (Qh * V^[NB - 2] > ((Rh Shl 32) Or U^[J + NB - 2])) Do
    Begin
      Dec(Qh);
      Rh := Rh + V^[NB - 1];
      If Rh >= QWord($100000000) Then Break;
    End;
    { U[J..J+NB] -= Qh * V }
    Br := 0;
    For I := 0 To NB - 1 Do
    Begin
      P := Qh * V^[I];
      K := Int64(U^[I + J]) - Br - Int64(P And $FFFFFFFF);
      U^[I + J] := LongWord(K And $FFFFFFFF);
      { emprunt : decalage arithmetique de K (Shr est logique sur Int64) }
      If K < 0 Then Br := Int64(P Shr 32) + ((-K + $FFFFFFFF) Shr 32)
      Else Br := Int64(P Shr 32);
    End;
    K := Int64(U^[J + NB]) - Br;
    U^[J + NB] := LongWord(K And $FFFFFFFF);
    If K < 0 Then
    Begin
      Dec(Qh);
      T := 0;
      For I := 0 To NB - 1 Do
      Begin
        T := QWord(U^[I + J]) + V^[I] + T;
        U^[I + J] := LongWord(T And $FFFFFFFF);
        T := T Shr 32;
      End;
      U^[J + NB] := LongWord((QWord(U^[J + NB]) + T) And $FFFFFFFF);
    End;
    Q^[J] := LongWord(Qh);
  End;
  NQ := NA - NB + 1;
  While (NQ > 0) And (Q^[NQ - 1] = 0) Do Dec(NQ);
  { reste denormalise }
  NR := NB;
  While (NR > 0) And (U^[NR - 1] = 0) Do Dec(NR);
  If NR > 0 Then NR := MagShr(U, NB + 1, S, R, Lost)
  Else NR := 0;
  While (NR > 0) And (R^[NR - 1] = 0) Do Dec(NR);
  FreeMem(U);
  FreeMem(V);
End;

{ ---------------- grand entier de taille fixe (conversions) ---------------- }

Const
  FBMax = 260;

Type
  TFB = Record
    N : LongInt;
    D : Array[0..FBMax] Of LongWord;
  End;

Procedure FBSetU(Var A : TFB; Hi, Lo : LongWord);
Begin
  A.D[0] := Lo; A.D[1] := Hi;
  If Hi <> 0 Then A.N := 2 Else If Lo <> 0 Then A.N := 1 Else A.N := 0;
End;

Procedure FBCopy(Var Dst : TFB; Const Src : TFB);
Var I : LongInt;
Begin
  Dst.N := Src.N;
  For I := 0 To Src.N - 1 Do Dst.D[I] := Src.D[I];
End;

Procedure FBMulSmall(Var A : TFB; M : LongWord);
Begin
  A.N := MagMulSmall(@A.D[0], A.N, M, 0);
End;

Procedure FBMulPow10(Var A : TFB; K : LongInt);
Begin
  While K >= 9 Do Begin FBMulSmall(A, 1000000000); Dec(K, 9); End;
  While K > 0 Do Begin FBMulSmall(A, 10); Dec(K); End;
End;

Procedure FBShl(Var A : TFB; S : LongInt);
Var T : TFB;
Begin
  If (S <= 0) Or (A.N = 0) Then Exit;
  T.N := MagShl(@A.D[0], A.N, S, @T.D[0]);
  FBCopy(A, T);
End;

Function FBCmp(Const A, B : TFB) : LongInt;
Begin
  FBCmp := MagCmp(@A.D[0], A.N, @B.D[0], B.N);
End;

Procedure FBAddTo(Var A : TFB; Const B : TFB);
Begin
  A.N := MagAdd(@A.D[0], A.N, @B.D[0], B.N, @A.D[0]);
End;

Procedure FBSubFrom(Var A : TFB; Const B : TFB);
Begin
  A.N := MagSub(@A.D[0], A.N, @B.D[0], B.N, @A.D[0]);
End;

Function FBIsZero(Const A : TFB) : Boolean;
Begin
  FBIsZero := A.N = 0;
End;

{ ---------------- decomposition d'un double ---------------- }

{ V > 0 fini : V = F * 2^E, F entier (53 bits au plus) }
Procedure DblDecomp(V : Double; Var FHi, FLo : LongWord; Var E : LongInt; Var Denorm : Boolean);
Var W : PLWArr; Ex : LongInt;
Begin
  W := PLWArr(@V);
  FLo := W^[0];
  FHi := W^[1] And $FFFFF;
  Ex := (W^[1] Shr 20) And $7FF;
  If Ex = 0 Then
  Begin
    E := -1074;
    Denorm := True;
  End
  Else
  Begin
    FHi := FHi Or $100000;
    E := Ex - 1075;
    Denorm := False;
  End;
End;

{ construit un double a partir de bits }
Function DblFromBits(Hi, Lo : LongWord) : Double;
Var D : Double; W : PLWArr;
Begin
  W := PLWArr(@D);
  W^[0] := Lo; W^[1] := Hi;
  DblFromBits := D;
End;

{ ---------------- double -> chiffres les plus courts (Steele-White / Dragon4) ---------------- }

{ V > 0 fini. Digits recoit les chiffres, K tel que V = 0.Digits * 10^K }
Procedure DtoaShortest(V : Double; Var Digits : AnsiString; Var K : LongInt);
Var FHi, FLo : LongWord; E, Est, D, I : LongInt; Denorm, Even, LowOk, HighOk, Tc1, Tc2, Unequal : Boolean;
  R, S, MP, MM, T : TFB; Buf : Array[0..40] Of Char; ND : LongInt;
Begin
  DblDecomp(V, FHi, FLo, E, Denorm);
  Even := (FLo And 1) = 0;
  LowOk := Even; HighOk := Even;
  Unequal := (FHi = $100000) And (FLo = 0) And Not Denorm And (E > -1074);
  FBSetU(R, FHi, FLo);
  If E >= 0 Then
  Begin
    FBShl(R, E);
    FBSetU(MP, 0, 1); FBShl(MP, E);
    FBCopy(MM, MP);
    If Unequal Then
    Begin
      FBShl(MP, 1);
      FBShl(R, 2);
      FBSetU(S, 0, 4);
    End
    Else
    Begin
      FBShl(R, 1);
      FBSetU(S, 0, 2);
    End;
  End
  Else
  Begin
    FBSetU(MP, 0, 1);
    FBSetU(MM, 0, 1);
    If Unequal Then
    Begin
      FBSetU(MP, 0, 2);
      FBShl(R, 2);
      FBSetU(S, 0, 1); FBShl(S, 2 - E);
    End
    Else
    Begin
      FBShl(R, 1);
      FBSetU(S, 0, 1); FBShl(S, 1 - E);
    End;
  End;
  { estimation de K = ceil(log10 V) }
  Est := MagBitLen(@R.D[0], R.N) - MagBitLen(@S.D[0], S.N);
  Est := Trunc(Est * 0.30102999566398114 + 0.999999);
  { la correction ci-dessous rattrape une sous-estimation de 1 }
  Dec(Est);
  If Est >= 0 Then FBMulPow10(S, Est)
  Else
  Begin
    FBMulPow10(R, -Est);
    FBMulPow10(MP, -Est);
    FBMulPow10(MM, -Est);
  End;
  { ajustement : tant que R + M+ >= S (ou >), on augmente K }
  While True Do
  Begin
    FBCopy(T, R); FBAddTo(T, MP);
    I := FBCmp(T, S);
    If (I > 0) Or (HighOk And (I = 0)) Then
    Begin
      FBMulSmall(S, 10);
      Inc(Est);
    End
    Else Break;
  End;
  K := Est;
  ND := 0;
  While True Do
  Begin
    FBMulSmall(R, 10);
    FBMulSmall(MP, 10);
    FBMulSmall(MM, 10);
    D := 0;
    While FBCmp(R, S) >= 0 Do Begin FBSubFrom(R, S); Inc(D); End;
    I := FBCmp(R, MM);
    Tc1 := (I < 0) Or (LowOk And (I = 0));
    FBCopy(T, R); FBAddTo(T, MP);
    I := FBCmp(T, S);
    Tc2 := (I > 0) Or (HighOk And (I = 0));
    If Not Tc1 And Not Tc2 Then
    Begin
      Buf[ND] := Chr(48 + D); Inc(ND);
      If ND > 30 Then Break;
      Continue;
    End;
    If Tc1 And Not Tc2 Then
    Begin
      Buf[ND] := Chr(48 + D); Inc(ND);
    End
    Else If Tc2 And Not Tc1 Then
    Begin
      Buf[ND] := Chr(48 + D + 1); Inc(ND);
    End
    Else
    Begin
      FBCopy(T, R); FBShl(T, 1);
      I := FBCmp(T, S);
      If I < 0 Then Buf[ND] := Chr(48 + D)
      Else If I > 0 Then Buf[ND] := Chr(48 + D + 1)
      Else If (D And 1) = 0 Then Buf[ND] := Chr(48 + D)
      Else Buf[ND] := Chr(48 + D + 1);
      Inc(ND);
    End;
    Break;
  End;
  SetLength(Digits, ND);
  Move(Buf[0], Digits[1], ND);
End;

{ entier (en TFB) arrondi au plus proche, moitie vers le haut, de V * 10^P10 (V > 0) }
Procedure ScaledRound(V : Double; P10 : LongInt; Var N : TFB);
Var FHi, FLo : LongWord; E : LongInt; Denorm : Boolean; Num, Den, Q, Rm, One : TFB; NQ, NR, C : LongInt;
Begin
  { arrondi au plus pres, a egalite vers le chiffre pair (comme printf) }
  DblDecomp(V, FHi, FLo, E, Denorm);
  FBSetU(Num, FHi, FLo);
  FBSetU(Den, 0, 1);
  If E > 0 Then FBShl(Num, E) Else If E < 0 Then FBShl(Den, -E);
  If P10 > 0 Then FBMulPow10(Num, P10) Else If P10 < 0 Then FBMulPow10(Den, -P10);
  NQ := 0; NR := 0;
  MagDivMod(@Num.D[0], Num.N, @Den.D[0], Den.N, @Q.D[0], NQ, @Rm.D[0], NR);
  Q.N := NQ;
  Rm.N := NR;
  FBShl(Rm, 1);
  C := FBCmp(Rm, Den);
  If (C > 0) Or ((C = 0) And (Q.N > 0) And ((Q.D[0] And 1) = 1)) Then
  Begin
    FBSetU(One, 0, 1);
    FBAddTo(Q, One);
  End;
  FBCopy(N, Q);
End;

Function FBToDec(Const A : TFB) : AnsiString;
Var T : TFB; S, P : AnsiString; R : LongWord; I : LongInt;
Begin
  FBCopy(T, A);
  If T.N = 0 Then Begin FBToDec := '0'; Exit; End;
  S := '';
  While T.N > 0 Do
  Begin
    R := MagDivSmall(@T.D[0], T.N, 1000000000);
    P := IntToStrA(R);
    If T.N > 0 Then
      For I := Length(P) To 8 Do P := '0' + P;
    S := P + S;
  End;
  FBToDec := S;
End;

Function FBPow10Cmp(Const A : TFB; K : LongInt) : LongInt;
Var T : TFB;
Begin
  FBSetU(T, 0, 1);
  FBMulPow10(T, K);
  FBPow10Cmp := FBCmp(A, T);
End;

{ ---------------- chaine decimale -> double, arrondi correct ---------------- }

Const
  Pow10Tab : Array[0..22] Of Double = (1E0, 1E1, 1E2, 1E3, 1E4, 1E5, 1E6, 1E7, 1E8, 1E9, 1E10,
    1E11, 1E12, 1E13, 1E14, 1E15, 1E16, 1E17, 1E18, 1E19, 1E20, 1E21, 1E22);

{ ldexp exact a partir d'une mantisse entiere Q (TFB) et d'un exposant :
  valeur = Q * 2^E2, avec Sticky = des bits non nuls ont ete perdus sous Q }
Function FBToDoubleScaled(Var Q : TFB; E2 : LongInt; Sticky : Boolean) : Double;
Var BL, Sh, Prec, Ex : LongInt; T : TFB; Lost, Half, RestNZ, Odd : Boolean; Hi, Lo : LongWord;
  MantHi, MantLo : LongWord; Bias : LongInt;
Begin
  BL := MagBitLen(@Q.D[0], Q.N);
  If BL = 0 Then Begin FBToDoubleScaled := 0.0; Exit; End;
  { exposant de la valeur : 2^(BL-1+E2) <= V < 2^(BL+E2) }
  Ex := BL - 1 + E2;
  If Ex > 1023 Then Begin FBToDoubleScaled := PosInf; Exit; End;
  { bits de precision disponibles }
  If Ex >= -1022 Then Prec := 53 Else Prec := 53 - (-1022 - Ex);
  If Prec <= 0 Then
  Begin
    { plus petit que la moitie du plus petit denormal ? }
    If Prec = 0 Then
    Begin
      { V dans [2^-1075, 2^-1074) : arrondi vers 2^-1074 si > moitie }
      Half := True;
      FBToDoubleScaled := 0.0;
      { V >= 2^-1075 : strictement superieur -> plus petit denormal }
      T.N := MagShr(@Q.D[0], Q.N, BL - 1, @T.D[0], RestNZ);
      If RestNZ Or Sticky Then FBToDoubleScaled := DblFromBits(0, 1);
      Exit;
    End;
    FBToDoubleScaled := 0.0;
    Exit;
  End;
  Sh := BL - Prec;
  If Sh > 0 Then
  Begin
    { garder Prec bits, arrondir au pair }
    T.N := MagShr(@Q.D[0], Q.N, Sh - 1, @T.D[0], Lost);
    Lost := Lost Or Sticky;
    Half := (T.D[0] And 1) <> 0;
    T.N := MagShr(@T.D[0], T.N, 1, @T.D[0], RestNZ);
    Odd := (T.N > 0) And ((T.D[0] And 1) <> 0);
    If Half And (Lost Or Odd) Then
    Begin
      T.N := MagMulSmall(@T.D[0], T.N, 1, 1);
      If MagBitLen(@T.D[0], T.N) > Prec Then
      Begin
        T.N := MagShr(@T.D[0], T.N, 1, @T.D[0], RestNZ);
        Inc(Sh);
        Inc(Ex);
        If Ex > 1023 Then Begin FBToDoubleScaled := PosInf; Exit; End;
        If (Ex >= -1022) And (Prec < 53) Then Prec := Prec + 1;
      End;
    End;
  End
  Else
  Begin
    FBCopy(T, Q);
    If Sh < 0 Then FBShl(T, -Sh);
  End;
  { T contient la mantisse (Prec bits) }
  If T.N > 0 Then MantLo := T.D[0] Else MantLo := 0;
  If T.N > 1 Then MantHi := T.D[1] Else MantHi := 0;
  If (MagBitLen(@T.D[0], T.N) = 53) And (Ex >= -1022) Then
  Begin
    Bias := Ex + 1023;
    Hi := (MantHi And $FFFFF) Or (LongWord(Bias) Shl 20);
    Lo := MantLo;
  End
  Else
  Begin
    { denormal (ou devenu normal par arrondi) }
    If MagBitLen(@T.D[0], T.N) >= 53 Then
    Begin
      Hi := (MantHi And $FFFFF) Or (LongWord(1) Shl 20);
      Lo := MantLo;
    End
    Else
    Begin
      Hi := MantHi And $FFFFF;
      Lo := MantLo;
    End;
  End;
  FBToDoubleScaled := DblFromBits(Hi, Lo);
End;

{ Digits : chiffres decimaux significatifs (ASCII), valeur = Digits * 10^E10 }
Function DecToDouble(Const Digits : AnsiString; E10 : LongInt) : Double;
Var I, ND, Sh, NQ, NR : LongInt; M, Den, Q, R, Num : TFB; X : Double; Small : Int64; Sticky : Boolean;
  Dg : AnsiString;
Begin
  Dg := Digits;
  { supprimer les zeros de tete et de queue }
  I := 1;
  While (I <= Length(Dg)) And (Dg[I] = '0') Do Inc(I);
  If I > Length(Dg) Then Begin DecToDouble := 0.0; Exit; End;
  If I > 1 Then Dg := Copy(Dg, I, Length(Dg));
  ND := Length(Dg);
  While Dg[ND] = '0' Do Begin Dec(ND); Inc(E10); End;
  SetLength(Dg, ND);
  Sticky := False;
  If ND > 780 Then
  Begin
    For I := 781 To ND Do If Dg[I] <> '0' Then Sticky := True;
    Inc(E10, ND - 780);
    ND := 780;
    SetLength(Dg, 780);
  End;
  If ND + E10 > 310 Then Begin DecToDouble := PosInf; Exit; End;
  If ND + E10 < -330 Then Begin DecToDouble := 0.0; Exit; End;
  { chemin rapide exact }
  If (ND <= 15) And Not Sticky Then
  Begin
    Small := 0;
    For I := 1 To ND Do Small := Small * 10 + (Ord(Dg[I]) - 48);
    X := Small;
    If E10 = 0 Then Begin DecToDouble := X; Exit; End;
    If (E10 > 0) And (E10 <= 22) Then Begin DecToDouble := X * Pow10Tab[E10]; Exit; End;
    If (E10 < 0) And (E10 >= -22) Then Begin DecToDouble := X / Pow10Tab[-E10]; Exit; End;
    If (E10 > 22) And (E10 <= 22 + 15 - ND) Then
    Begin
      X := X * Pow10Tab[E10 - 22];
      DecToDouble := X * Pow10Tab[22];
      Exit;
    End;
  End;
  { chemin exact par grands entiers }
  M.N := 0;
  For I := 1 To ND Do M.N := MagMulSmall(@M.D[0], M.N, 10, Ord(Dg[I]) - 48);
  If Sticky Then
  Begin
    { un chiffre de plus, non nul, pour la retenue }
    M.N := MagMulSmall(@M.D[0], M.N, 10, 1);
    Dec(E10);
  End;
  If E10 >= 0 Then
  Begin
    FBMulPow10(M, E10);
    DecToDouble := FBToDoubleScaled(M, 0, False);
    Exit;
  End;
  FBSetU(Den, 0, 1);
  FBMulPow10(Den, -E10);
  Sh := MagBitLen(@Den.D[0], Den.N) - MagBitLen(@M.D[0], M.N) + 66;
  If Sh < 0 Then Sh := 0;
  FBCopy(Num, M);
  FBShl(Num, Sh);
  NQ := 0; NR := 0;
  MagDivMod(@Num.D[0], Num.N, @Den.D[0], Den.N, @Q.D[0], NQ, @R.D[0], NR);
  Q.N := NQ;
  DecToDouble := FBToDoubleScaled(Q, -Sh, NR > 0);
End;

{ ---------------- formats des nombres ---------------- }

Function NumToStrA(V : Double) : AnsiString;
Var Digits, S : AnsiString; K, N, I : LongInt; Neg : Boolean; I64 : Int64;
Begin
  If V <> V Then Begin NumToStrA := 'NaN'; Exit; End;
  If V = 0 Then Begin NumToStrA := '0'; Exit; End;
  If IsInf(V) Then
  Begin
    If V > 0 Then NumToStrA := 'Infinity' Else NumToStrA := '-Infinity';
    Exit;
  End;
  Neg := V < 0;
  If Neg Then V := -V;
  If (V < 9007199254740992.0) And (V = Int(V)) Then
  Begin
    I64 := Trunc(V);
    S := IntToStrA(I64);
    If Neg Then S := '-' + S;
    NumToStrA := S;
    Exit;
  End;
  DtoaShortest(V, Digits, N);
  K := Length(Digits);
  If (K <= N) And (N <= 21) Then
  Begin
    S := Digits;
    For I := 1 To N - K Do S := S + '0';
  End
  Else If (0 < N) And (N <= 21) Then
    S := Copy(Digits, 1, N) + '.' + Copy(Digits, N + 1, K)
  Else If (-6 < N) And (N <= 0) Then
  Begin
    S := '0.';
    For I := 1 To -N Do S := S + '0';
    S := S + Digits;
  End
  Else
  Begin
    S := Digits[1];
    If K > 1 Then S := S + '.' + Copy(Digits, 2, K);
    S := S + 'e';
    If N - 1 >= 0 Then S := S + '+' Else S := S + '-';
    S := S + IntToStrA(Abs(N - 1));
  End;
  If Neg Then S := '-' + S;
  NumToStrA := S;
End;

{ Number.prototype.toFixed (0 <= F <= 100, |V| < 1e21) }
Function NumToFixed(V : Double; F : LongInt) : AnsiString;
Var N : TFB; S : AnsiString; Neg : Boolean; I : LongInt;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  If V = 0 Then N.N := 0 Else ScaledRound(V, F, N);
  S := FBToDec(N);
  If F > 0 Then
  Begin
    While Length(S) <= F Do S := '0' + S;
    S := Copy(S, 1, Length(S) - F) + '.' + Copy(S, Length(S) - F + 1, F);
  End;
  If Neg Then
  Begin
    { -0.00 reste "-0.00" ? JS : (-0.001).toFixed(2) -> '-0.00' }
    S := '-' + S;
  End;
  I := 0;
  NumToFixed := S;
End;

{ P chiffres significatifs exacts (arrondi moitie vers le haut) ; renvoie
  les chiffres et E = exposant decimal du premier chiffre }
Procedure NumPrecDigits(V : Double; P : LongInt; Var Digits : AnsiString; Var E : LongInt);
Var D : AnsiString; K : LongInt; N : TFB;
Begin
  If V = 0 Then
  Begin
    Digits := '';
    For K := 1 To P Do Digits := Digits + '0';
    E := 0;
    Exit;
  End;
  DtoaShortest(V, D, K);
  E := K - 1;
  ScaledRound(V, P - 1 - E, N);
  If FBPow10Cmp(N, P) >= 0 Then
  Begin
    Inc(E);
    ScaledRound(V, P - 1 - E, N);
  End
  Else If FBPow10Cmp(N, P - 1) < 0 Then
  Begin
    Dec(E);
    ScaledRound(V, P - 1 - E, N);
  End;
  Digits := FBToDec(N);
End;

Function NumToExponential(V : Double; F : LongInt; FUndef : Boolean) : AnsiString;
Var Neg : Boolean; D, S : AnsiString; E : LongInt;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  If FUndef Then
  Begin
    If V = 0 Then Begin D := '0'; E := 0; End
    Else Begin DtoaShortest(V, D, E); Dec(E); End;
  End
  Else NumPrecDigits(V, F + 1, D, E);
  S := D[1];
  If Length(D) > 1 Then S := S + '.' + Copy(D, 2, Length(D));
  S := S + 'e';
  If E >= 0 Then S := S + '+' Else S := S + '-';
  S := S + IntToStrA(Abs(E));
  If Neg Then S := '-' + S;
  NumToExponential := S;
End;

Function NumToPrecision(V : Double; P : LongInt) : AnsiString;
Var Neg : Boolean; D, S : AnsiString; E, I : LongInt;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  NumPrecDigits(V, P, D, E);
  If (E < -6) Or (E >= P) Then
  Begin
    S := D[1];
    If P > 1 Then S := S + '.' + Copy(D, 2, Length(D));
    S := S + 'e';
    If E >= 0 Then S := S + '+' Else S := S + '-';
    S := S + IntToStrA(Abs(E));
  End
  Else If E = P - 1 Then S := D
  Else If E >= 0 Then S := Copy(D, 1, E + 1) + '.' + Copy(D, E + 2, Length(D))
  Else
  Begin
    S := '0.';
    For I := 1 To -(E + 1) Do S := S + '0';
    S := S + D;
  End;
  If Neg Then S := '-' + S;
  NumToPrecision := S;
End;


{ ---- caracteres ---- }

Function IsWordCh(C : Char) : Boolean;
Begin
  Result := C In ['A'..'Z', 'a'..'z', '0'..'9', '_'];
End;


Function LowerCh(C : Char) : Char;
Begin
  If C In ['A'..'Z'] Then Result := Chr(Ord(C) + 32) Else Result := C;
End;


Function UpperCh(C : Char) : Char;
Begin
  If C In ['a'..'z'] Then Result := Chr(Ord(C) - 32) Else Result := C;
End;


Function HexDig(C : Char) : LongInt;
Begin
  Case C Of
    '0'..'9' : Result := Ord(C) - 48;
    'a'..'f' : Result := Ord(C) - 87;
    'A'..'F' : Result := Ord(C) - 55;
  Else
    Result := -1;
  End;
End;


{ ---- conversions entre chaines et nombres a la facon de Perl ---- }

{ chiffres decimaux "123.45e-6" -> Double exact (DecToDouble) }
Function StrToFloatPerl(Const S : AnsiString) : Double;
Var K, E10, ExpV : LongInt; Digits : AnsiString; Neg, ENeg, SeenDot : Boolean;
Begin
  Digits := '';
  E10 := 0;
  K := 1;
  Neg := False;
  If (K <= Length(S)) And (S[K] In ['+', '-']) Then
  Begin
    Neg := S[K] = '-';
    Inc(K);
  End;
  SeenDot := False;
  While K <= Length(S) Do
  Begin
    If S[K] In ['0'..'9'] Then
    Begin
      If (Digits <> '') Or (S[K] <> '0') Then Digits := Digits + S[K];
      If SeenDot Then Dec(E10)
      Else If (Digits = '') Then ;
    End
    Else If (S[K] = '.') And Not SeenDot Then SeenDot := True
    Else Break;
    Inc(K);
  End;
  { les zeros de tete de la partie entiere ne comptent pas ; ceux apres le
    point si : corriger E10 pour les zeros ignores apres le point }
  If (K <= Length(S)) And (S[K] In ['e', 'E']) Then
  Begin
    Inc(K);
    ENeg := False;
    If (K <= Length(S)) And (S[K] In ['+', '-']) Then
    Begin
      ENeg := S[K] = '-';
      Inc(K);
    End;
    ExpV := 0;
    While (K <= Length(S)) And (S[K] In ['0'..'9']) Do
    Begin
      If ExpV < 100000 Then ExpV := ExpV * 10 + Ord(S[K]) - 48;
      Inc(K);
    End;
    If ENeg Then E10 := E10 - ExpV Else E10 := E10 + ExpV;
  End;
  If Digits = '' Then Result := 0
  Else
  Begin
    { retirer les zeros de fin (DecToDouble les accepte, mais plus court) }
    While (Length(Digits) > 1) And (Digits[Length(Digits)] = '0') Do
    Begin
      SetLength(Digits, Length(Digits) - 1);
      Inc(E10);
    End;
    Result := DecToDouble(Digits, E10);
  End;
  If Neg Then Result := -Result;
End;

{ partie numerique en tete d'une chaine (regles de Perl) : blancs, signe,
  chiffres, point, exposant ; Inf / NaN. IsInt : entier exact dans IV.
  Rend le nombre de caracteres utilises (0 : pas un nombre) }
Function NumPrefix(Const S : AnsiString; Var IV : Int64; Var NV : Double; Var IsInt : Boolean) : LongInt;
Var K, St, DS : LongInt; Neg, Flt : Boolean; Q : QWord; Ovf : Boolean; T : AnsiString;
Begin
  IV := 0; NV := 0; IsInt := True;
  Result := 0;
  K := 1;
  While (K <= Length(S)) And (S[K] In [' ', #9, #10, #13, #12, #11]) Do Inc(K);
  St := K;
  Neg := False;
  If (K <= Length(S)) And (S[K] In ['+', '-']) Then
  Begin
    Neg := S[K] = '-';
    Inc(K);
  End;
  { Inf, Infinity, NaN }
  If (K + 2 <= Length(S)) And (UpperCh(S[K]) = 'I') And (UpperCh(S[K + 1]) = 'N') And (UpperCh(S[K + 2]) = 'F') Then
  Begin
    IsInt := False;
    If Neg Then NV := NegInf Else NV := PosInf;
    Inc(K, 3);
    If (K + 4 <= Length(S)) And (UpperCh(S[K]) = 'I') And (UpperCh(S[K + 1]) = 'N') And (UpperCh(S[K + 2]) = 'I') And
       (UpperCh(S[K + 3]) = 'T') And (UpperCh(S[K + 4]) = 'Y') Then Inc(K, 5);
    Result := K - 1;
    Exit;
  End;
  If (K + 2 <= Length(S)) And (UpperCh(S[K]) = 'N') And (UpperCh(S[K + 1]) = 'A') And (UpperCh(S[K + 2]) = 'N') Then
  Begin
    IsInt := False;
    NV := NaNVal;
    Result := K + 2;
    Exit;
  End;
  DS := K;
  Q := 0;
  Ovf := False;
  While (K <= Length(S)) And (S[K] In ['0'..'9']) Do
  Begin
    If Q > QWord(922337203685477579) Then Ovf := True
    Else Q := Q * 10 + QWord(Ord(S[K]) - 48);
    Inc(K);
  End;
  Flt := False;
  If (K <= Length(S)) And (S[K] = '.') Then
  Begin
    If (K > DS) Or ((K < Length(S)) And (S[K + 1] In ['0'..'9'])) Then
    Begin
      Flt := True;
      Inc(K);
      While (K <= Length(S)) And (S[K] In ['0'..'9']) Do Inc(K);
    End;
  End;
  If K = DS Then
  Begin
    { pas de chiffre }
    Result := 0;
    Exit;
  End;
  If (K <= Length(S)) And (S[K] In ['e', 'E']) Then
  Begin
    If ((K < Length(S)) And (S[K + 1] In ['0'..'9'])) Or
       ((K + 1 < Length(S)) And (S[K + 1] In ['+', '-']) And (S[K + 2] In ['0'..'9'])) Then
    Begin
      Flt := True;
      Inc(K, 2);
      While (K <= Length(S)) And (S[K] In ['0'..'9']) Do Inc(K);
    End;
  End;
  Result := K - 1;
  If Not Flt And Not Ovf And (Q <= QWord(High(Int64))) Then
  Begin
    If Neg Then IV := -Int64(Q) Else IV := Int64(Q);
    NV := IV;
    IsInt := True;
  End
  Else
  Begin
    IsInt := False;
    T := Copy(S, St, K - St);
    NV := StrToFloatPerl(T);
  End;
End;

{ la chaine a-t-elle l'air d'un nombre (looks_like_number) ? }
Function LooksNum(Const S : AnsiString) : Boolean;
Var IV : Int64; NV : Double; II : Boolean; N, K : LongInt;
Begin
  N := NumPrefix(S, IV, NV, II);
  If N = 0 Then
  Begin
    Result := False;
    Exit;
  End;
  K := N + 1;
  While (K <= Length(S)) And (S[K] In [' ', #9, #10, #13, #12, #11]) Do Inc(K);
  Result := K > Length(S);
  { "0x10", "1_000" ne sont pas des nombres ; les blancs de tete oui }
End;

{ %e : exposant d'au moins deux chiffres }
Function ExpStr(E : LongInt; Upper : Boolean) : AnsiString;
Begin
  If Upper Then Result := 'E' Else Result := 'e';
  If E < 0 Then Result := Result + '-' Else Result := Result + '+';
  If Abs(E) < 10 Then Result := Result + '0';
  Result := Result + IntToStr(Abs(E));
End;

Function InfNanStr(V : Double) : AnsiString;
Begin
  If IsNaN(V) Then Result := 'NaN'
  Else If V > 0 Then Result := 'Inf'
  Else Result := '-Inf';
End;

{ %.<P>e sans le signe (V >= 0) }
Function FmtE(V : Double; P : LongInt; Upper, Alt : Boolean) : AnsiString;
Var D : AnsiString; E : LongInt;
Begin
  If P > 60 Then P := 60;
  NumPrecDigits(V, P + 1, D, E);
  Result := D[1];
  If (P > 0) Or Alt Then Result := Result + '.';
  Result := Result + Copy(D, 2, Length(D));
  Result := Result + ExpStr(E, Upper);
End;

{ %.<P>f sans le signe (V >= 0) }
Function FmtF(V : Double; P : LongInt; Alt : Boolean) : AnsiString;
Var N : TFB; S : AnsiString;
Begin
  If P > 100 Then P := 100;
  If V = 0 Then N.N := 0 Else ScaledRound(V, P, N);
  S := FBToDec(N);
  If P > 0 Then
  Begin
    While Length(S) <= P Do S := '0' + S;
    S := Copy(S, 1, Length(S) - P) + '.' + Copy(S, Length(S) - P + 1, P);
  End
  Else If Alt Then S := S + '.';
  Result := S;
End;

{ %.<P>g sans le signe (V >= 0) }
Function FmtG(V : Double; P : LongInt; Upper, Alt : Boolean) : AnsiString;
Var D : AnsiString; E, K : LongInt;
Begin
  If P = 0 Then P := 1;
  If P > 60 Then P := 60;
  If V = 0 Then
  Begin
    E := 0;
    D := '';
    For K := 1 To P Do D := D + '0';
  End
  Else NumPrecDigits(V, P, D, E);
  If (E < -4) Or (E >= P) Then
  Begin
    If Not Alt Then
      While (Length(D) > 1) And (D[Length(D)] = '0') Do SetLength(D, Length(D) - 1);
    Result := D[1];
    If (Length(D) > 1) Or Alt Then Result := Result + '.' + Copy(D, 2, Length(D));
    Result := Result + ExpStr(E, Upper);
  End
  Else
  Begin
    If E >= 0 Then
    Begin
      Result := Copy(D, 1, E + 1);
      D := Copy(D, E + 2, Length(D));
    End
    Else
    Begin
      Result := '0';
      For K := 1 To -E - 1 Do D := '0' + D;
    End;
    If Not Alt Then
      While (Length(D) > 0) And (D[Length(D)] = '0') Do SetLength(D, Length(D) - 1);
    If (D <> '') Or Alt Then Result := Result + '.' + D;
  End;
End;

{ nombre -> chaine comme Perl (%.15g) }
Function NumToStrPerl(V : Double) : AnsiString;
Var I : Int64;
Begin
  If IsNaN(V) Or IsInf(V) Then
  Begin
    Result := InfNanStr(V);
    Exit;
  End;
  If V = 0 Then
  Begin
    Result := '0';
    Exit;
  End;
  If (V = Int(V)) And (Abs(V) < 1E15) Then
  Begin
    I := Trunc(V);
    Result := IntToStr(I);
    Exit;
  End;
  If V < 0 Then Result := '-' + FmtG(-V, 15, False, False)
  Else Result := FmtG(V, 15, False, False);
End;

{ ---- chaines ---- }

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

Function RepStr(Const S : AnsiString; N : LongInt) : AnsiString;
Var K, L : LongInt;
Begin
  Result := '';
  If (N <= 0) Or (S = '') Then Exit;
  L := Length(S);
  SetLength(Result, L * N);
  For K := 0 To N - 1 Do Move(Pointer(S)^, Result[K * L + 1], L);
End;

{ recherche de Sub dans S a partir de From (1..) ; 0 si absent }
Function PosFrom(Const Sub, S : AnsiString; From : LongInt) : LongInt;
Var K, L, M, M2 : LongInt; C : Char;
Begin
  Result := 0;
  L := Length(Sub);
  M := Length(S);
  If From < 1 Then From := 1;
  If L = 0 Then
  Begin
    If From <= M + 1 Then Result := From;
    Exit;
  End;
  C := Sub[1];
  K := From;
  While K <= M - L + 1 Do
  Begin
    If S[K] = C Then
    Begin
      M2 := 2;
      While (M2 <= L) And (S[K + M2 - 1] = Sub[M2]) Do Inc(M2);
      If M2 > L Then
      Begin
        Result := K;
        Exit;
      End;
    End;
    Inc(K);
  End;
End;

Function ReplaceAll(Const S, F, R : AnsiString) : AnsiString;
Var K, P : LongInt;
Begin
  Result := '';
  If F = '' Then Begin Result := S; Exit; End;
  K := 1;
  While True Do
  Begin
    P := PosFrom(F, S, K);
    If P = 0 Then Break;
    Result := Result + Copy(S, K, P - K) + R;
    K := P + Length(F);
  End;
  Result := Result + Copy(S, K, Length(S));
End;

{ tampon de chaine a croissance geometrique }
Type
  TSBuf = Record
    S : AnsiString;
    N : LongInt;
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
    Else SetLength(B.S, B.N + L + 64);
  End;
  { Pointer(S)^ et non S[1] : sous OS2PC, S[1] en position modifiable
    rendrait unique le parametre Const (compteur de references fausse) }
  Move(Pointer(S)^, B.S[B.N + 1], L);
  Inc(B.N, L);
End;

{ S := S + T sans recopie a chaque fois (operateur .=). Free Pascal le
  fait deja sur place. Sous OS2PC, chaque concatenation allouait un
  nouveau bloc de la taille totale et recopiait tout : une boucle de
  $s .= "ab" sur 100000 tours recopiait des Go et epuisait le tas du
  noyau (blocs de 64 Ko et plus, remis a zero a chaque allocation).
  Ici la chaine recoit une reserve (moitie en plus) ; sa capacite est
  retenue dans une petite table (adresse, capacite) et confirmee par une
  signature ecrite au-dela de la reserve, dans le meme bloc : un bloc
  libere puis redonne a la meme adresse n'est pas pris pour l'ancien. }
{$IFDEF OS2PC}
Const
  NAppCache = 8;
  APP_SIG = $5EC0DE11;
Var
  AppP : Array[0..NAppCache - 1] Of PtrInt;
  AppCap : Array[0..NAppCache - 1] Of LongInt;
  AppNext : LongInt;

Procedure StrAppend(Var S : AnsiString; Const T : AnsiString);
Var P, Q : PtrInt; L, LT, K, Cap, NC : LongInt; R : AnsiString;
Begin
  LT := Length(T);
  If LT = 0 Then Exit;
  P := PtrInt(Pointer(S));
  If P = 0 Then
  Begin
    S := T;
    Exit;
  End;
  L := PLongInt(P - 4)^;
  If PLongInt(P - 8)^ = 1 Then
    For K := 0 To NAppCache - 1 Do
      If AppP[K] = P Then
      Begin
        Cap := AppCap[K];
        If (L + LT <= Cap) And (PLongInt(P + Cap + 1)^ = (APP_SIG Xor Cap Xor P)) Then
        Begin
          Move(Pointer(T)^, Pointer(P + L)^, LT);
          PLongInt(P - 4)^ := L + LT;
          PByte(P + L + LT)^ := 0;
          Exit;
        End;
        AppP[K] := 0;
        Break;
      End;
  { nouveau bloc avec une reserve : capacite NC, signature apres }
  NC := (L + LT) + (L + LT) Div 2 + 32;
  SetLength(R, NC + 8);
  Q := PtrInt(Pointer(R));
  Move(Pointer(P)^, Pointer(Q)^, L);
  Move(Pointer(T)^, Pointer(Q + L)^, LT);
  PLongInt(Q - 4)^ := L + LT;
  PByte(Q + L + LT)^ := 0;
  PLongInt(Q + NC + 1)^ := APP_SIG Xor NC Xor Q;
  S := R;
  AppP[AppNext] := Q;
  AppCap[AppNext] := NC;
  AppNext := (AppNext + 1) Mod NAppCache;
End;
{$ELSE}
Procedure StrAppend(Var S : AnsiString; Const T : AnsiString);
Begin
  S := S + T;
End;
{$ENDIF}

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

Function QuoteMeta(Const S : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := 1 To Length(S) Do
  Begin
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '_']) And (Ord(S[K]) < 128) Then SBAddC(B, '\');
    SBAddC(B, S[K]);
  End;
  Result := SBText(B);
End;

{ incrementation magique d'une chaine : "aa9" -> "ab0", "Az" -> "Ba", "zz" -> "aaa" }
Function MagicInc(Const S : AnsiString) : AnsiString;
Var K : LongInt; Carry : Boolean;
Begin
  Result := S;
  K := Length(Result);
  Carry := True;
  While Carry And (K >= 1) Do
  Begin
    Case Result[K] Of
      'z' : Begin Result[K] := 'a'; Carry := True; End;
      'Z' : Begin Result[K] := 'A'; Carry := True; End;
      '9' : Begin Result[K] := '0'; Carry := True; End;
    Else
      Begin
        Result[K] := Chr(Ord(Result[K]) + 1);
        Carry := False;
      End;
    End;
    Dec(K);
  End;
  If Carry Then
    Case Result[1] Of
      'a' : Result := 'a' + Result;
      'A' : Result := 'A' + Result;
      '0' : Result := '1' + Result;
    End;
End;

Function IsMagicIncStr(Const S : AnsiString) : Boolean;
Var K : LongInt; SeenDigit : Boolean;
Begin
  { /^[a-zA-Z]*[0-9]*$/ et non vide }
  Result := False;
  If S = '' Then Exit;
  SeenDigit := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] In ['0'..'9'] Then SeenDigit := True
    Else If S[K] In ['a'..'z', 'A'..'Z'] Then
    Begin
      If SeenDigit Then Exit;
    End
    Else Exit;
  End;
  Result := True;
End;

Function IfStr(B : Boolean; Const A, C : AnsiString) : AnsiString;
Begin
  If B Then Result := A Else Result := C;
End;

Function LastDelimPos(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := 0;
  For K := Length(S) DownTo 2 Do
    If (S[K] = ':') And (S[K - 1] = ':') Then
    Begin
      Result := K;
      Exit;
    End;
End;

Function LastDelimDot(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := Length(S) + 1;
  For K := Length(S) DownTo 1 Do
  Begin
    If S[K] In ['/', '\'] Then Exit;
    If S[K] = '.' Then Begin Result := K; Exit; End;
  End;
End;


{ ==================================================================== }
{ Partie 3 - Valeurs, conteneurs (SV, AV, HV, CV, GV, IO), memoire       }
{ ==================================================================== }

Const
  vkUndef = 0;
  vkInt = 1;
  vkNum = 2;
  vkStr = 3;
  vkRef = 4;      { P : objet designe (SV, AV, HV, CV, GV, IO) }
  vkGlob = 5;     { P : GV (valeur *NOM) }
  vkAlias = 6;    { sur la pile seulement : P = SV (alias d'un conteneur) }
  vkDual = 7;     { S et N valent tous deux (ex. $!) }
  vkUInt = 8;     { entier non signe sur 64 bits (dans I) }

  okSV = 1;
  okAV = 2;
  okHV = 3;
  okCV = 4;
  okGV = 5;
  okIO = 6;

  { drapeaux des objets }
  ofDestroyed = 1;    { DESTROY deja appele }
  ofReadOnly = 2;
  ofFresh = 4;        { variable lexicale pas encore introduite par my }
  ofEnv = 8;          { %ENV : les modifications vont a l'environnement }
  ofWeak = 16;

  { valeurs magiques des scalaires speciaux }
  mgNone = 0;
  mgErrno = 1;        { $! }
  mgMatchN = 2;       { $1, $2... (numero dans Aux) }
  mgAmp = 3;          { $& }
  mgPre = 4;          { $` }
  mgPost = 5;         { $' }
  mgPlus = 6;         { $+ }
  mgEvalErr = 7;      { $@ (ordinaire) }
  mgLastParen = 8;    { $^N }
  mgOsErrX = 9;       { $^E }
  mgDot = 10;         { $. }
  mgAutoFlush = 11;   { $| }
  mgLastSucc = 12;    { $^R (inutilise) }

Type
  PObj = ^TObjHdr;
  TObjHdr = Record
    Kind : Byte;
    Mark : Byte;
    Flags : Word;
    Next : PObj;
    Bless : AnsiString;
  End;

  TValue = Record
    K : LongInt;
    I : Int64;
    N : Double;
    S : AnsiString;
    P : Pointer;
  End;
  TValArr = Array Of TValue;

  PSV = ^TSV;
  TSV = Record
    H : TObjHdr;
    V : TValue;
    Magic : LongInt;
    Aux : LongInt;
  End;
  TSVArr = Array Of PSV;

  PAV = ^TAV;
  TAV = Record
    H : TObjHdr;
    Items : TSVArr;
    Off, Cnt : LongInt;
  End;

  PHV = ^THV;
  THV = Record
    H : TObjHdr;
    Keys : TStrArr;
    Vals : TSVArr;
    Idx : TIntArr;     { table de hachage : position + 1, 0 vide }
    Cnt : LongInt;     { cles vivantes }
    Used : LongInt;    { positions occupees dans Keys/Vals (avec trous) }
    Iter : LongInt;    { position de each }
  End;

  PNode = ^TNode;
  TNodeArr = Array Of PNode;
  PSubInfo = ^TSubInfo;

  PCV = ^TCV;
  TCV = Record
    H : TObjHdr;
    Name, Pkg, Proto, FileName : AnsiString;
    Body : PNode;
    Info : PSubInfo;
    Caps : Array Of PObj;
    Native : LongInt;
    ConstV : TValue;
    IsConst, HasProto, Defined, IsClosure : Boolean;
    ConstList : TValArr;
    Line : LongInt;
  End;

  PIO = ^TIO;
  PGV = ^TGV;
  TGV = Record
    H : TObjHdr;
    Name : AnsiString;     { nom complet Paquet::nom }
    Sv : PSV;
    Av : PAV;
    Hv : PHV;
    Cv : PCV;
    Io : PIO;
  End;

  TIO = Record
    H : TObjHdr;
    Fd : LongInt;
    Mode : LongInt;          { 0 ferme, 1 lecture, 2 ecriture, 3 les deux }
    IsEof, Binary, AutoFlush, IsDir, IsStd, IsTTY, Crlf : Boolean;
    RBuf, WBuf : AnsiString;
    RPos : LongInt;
    Line : Int64;
    Path, Name : AnsiString;
    DirNames : TStrArr;
    DirPos : LongInt;
    MemSv : PSV;             { fichier en memoire : open $fh, '<', \$chaine }
    MemPos : LongInt;
    PipeCmd, TmpFile : AnsiString;
    PipeOut, PipeIn : Boolean;
    UnRead : AnsiString;
  End;

  { informations d'une sous-routine (ou d'un fichier) a la compilation }
  TCapture = Record
    Name : AnsiString;
    Outer, Inner : LongInt;
  End;
  TSubInfo = Record
    NSlots : LongInt;
    SlotKind : AnsiString;      { '$', '@' ou '%' par emplacement }
    SlotName : TStrArr;
    Caps : Array Of TCapture;
    Name : AnsiString;
    Parent : PSubInfo;
    HasExprCtl : Boolean;
  End;

  PFrame = ^TFrame;
  TFrame = Record
    Pad : Array Of PObj;
    CV : PCV;
    Info : PSubInfo;
    Args : PAV;
    Ctx : LongInt;
    Pkg : AnsiString;          { paquet de l'appelant }
    CallLine, CallFile : LongInt;
    SubName : AnsiString;
    IsEval : Boolean;
    HasArgs : Boolean;
  End;

  TNode = Record
    Op : LongInt;
    A, B, C, D : PNode;
    L : Array Of PNode;
    S, S2 : AnsiString;
    V : TValue;
    I, J, Fl : LongInt;
    Line, F : LongInt;
    Strict : LongInt;
    Cache : Pointer;
    CacheS : AnsiString;
    Sl0, Sl1 : LongInt;   { bloc : cases du bloc-note declarees dedans }
  End;

Const
  cxScalar = 0;
  cxList = 1;
  cxVoid = 2;

Var
  AllObjs : PObj;
  NumObjs, AllocSinceGC, GCThreshold : LongInt;
  DestroyPending : Boolean;     { un objet avec DESTROY a peut-etre perdu sa derniere reference }
  NumDestroyable : LongInt;
  StackBottom : PtrUInt;
  GCDisabled : LongInt;
  GCStress : Boolean;           { essais : ramasser a chaque instruction }

  Stk : TValArr;               { pile des valeurs (racine du ramasse-miettes) }
  SP : LongInt;

  UndefV : TValue;

Procedure InitObj(O : PObj; Kind : LongInt);
Begin
  O^.Kind := Kind;
  O^.Mark := 0;
  O^.Flags := 0;
  O^.Next := AllObjs;
  AllObjs := O;
  Inc(NumObjs);
  Inc(AllocSinceGC);
End;

Function NewSV : PSV;
Begin
  GetMem(Result, SizeOf(TSV));
  FillChar(Result^, SizeOf(TSV), 0);
  InitObj(PObj(Result), okSV);
End;

Function NewAV : PAV;
Begin
  GetMem(Result, SizeOf(TAV));
  FillChar(Result^, SizeOf(TAV), 0);
  InitObj(PObj(Result), okAV);
End;

Function NewHV : PHV;
Begin
  GetMem(Result, SizeOf(THV));
  FillChar(Result^, SizeOf(THV), 0);
  InitObj(PObj(Result), okHV);
End;

Function NewCV : PCV;
Begin
  GetMem(Result, SizeOf(TCV));
  FillChar(Result^, SizeOf(TCV), 0);
  InitObj(PObj(Result), okCV);
End;

Function NewGVObj : PGV;
Begin
  GetMem(Result, SizeOf(TGV));
  FillChar(Result^, SizeOf(TGV), 0);
  InitObj(PObj(Result), okGV);
End;

Function NewIO : PIO;
Begin
  GetMem(Result, SizeOf(TIO));
  FillChar(Result^, SizeOf(TIO), 0);
  InitObj(PObj(Result), okIO);
  Result^.Fd := -1;
End;

Procedure FreeObj(O : PObj);
Var I : LongInt;
Begin
  O^.Bless := '';
  Case O^.Kind Of
    okSV : PSV(O)^.V.S := '';
    okAV : SetLength(PAV(O)^.Items, 0);
    okHV :
      Begin
        SetLength(PHV(O)^.Keys, 0);
        SetLength(PHV(O)^.Vals, 0);
        SetLength(PHV(O)^.Idx, 0);
      End;
    okCV :
      Begin
        PCV(O)^.Name := ''; PCV(O)^.Pkg := ''; PCV(O)^.Proto := ''; PCV(O)^.FileName := '';
        SetLength(PCV(O)^.Caps, 0);
        PCV(O)^.ConstV.S := '';
        For I := 0 To High(PCV(O)^.ConstList) Do PCV(O)^.ConstList[I].S := '';
        SetLength(PCV(O)^.ConstList, 0);
      End;
    okGV : PGV(O)^.Name := '';
    okIO :
      Begin
        If (PIO(O)^.Fd >= 0) And Not PIO(O)^.IsStd And (PIO(O)^.Mode <> 0) Then
        Begin
          { fichier jamais ferme : vider le tampon d'ecriture }
          If PIO(O)^.WBuf <> '' Then OsWrite(PIO(O)^.Fd, @PIO(O)^.WBuf[1], Length(PIO(O)^.WBuf));
          OsClose(PIO(O)^.Fd);
        End;
        PIO(O)^.RBuf := ''; PIO(O)^.WBuf := ''; PIO(O)^.Path := ''; PIO(O)^.Name := '';
        PIO(O)^.PipeCmd := ''; PIO(O)^.TmpFile := ''; PIO(O)^.UnRead := '';
        SetLength(PIO(O)^.DirNames, 0);
      End;
  End;
  FreeMem(O);
  Dec(NumObjs);
End;

{ ---- constructeurs de valeurs ---- }

Function MkInt(I : Int64) : TValue;
Begin
  Result.K := vkInt;
  Result.I := I;
  Result.N := 0;
  Result.S := '';
  Result.P := Nil;
End;

Function MkNum(D : Double) : TValue;
Begin
  Result.K := vkNum;
  Result.N := D;
  Result.I := 0;
  Result.S := '';
  Result.P := Nil;
End;

Function MkStr(Const S : AnsiString) : TValue;
Begin
  Result.K := vkStr;
  Result.S := S;
  Result.I := 0;
  Result.N := 0;
  Result.P := Nil;
End;

Function MkRef(O : Pointer) : TValue;
Begin
  Result.K := vkRef;
  Result.P := O;
  Result.I := 0;
  Result.N := 0;
  Result.S := '';
End;

Function MkGlob(G : PGV) : TValue;
Begin
  Result.K := vkGlob;
  Result.P := G;
  Result.I := 0;
  Result.N := 0;
  Result.S := '';
End;

Function MkBool(B : Boolean) : TValue;
Begin
  If B Then Result := MkInt(1) Else Result := MkStr('');
End;

Function MkDual(Const S : AnsiString; N : Double) : TValue;
Begin
  Result.K := vkDual;
  Result.S := S;
  Result.N := N;
  Result.I := 0;
  Result.P := Nil;
End;

{ ---- pile des valeurs ---- }

Procedure Push(Const V : TValue);
Begin
  If SP >= Length(Stk) Then SetLength(Stk, Length(Stk) * 2 + 256);
  Stk[SP] := V;
  Inc(SP);
End;

Procedure PushAlias(S : PSV);
Begin
  If SP >= Length(Stk) Then SetLength(Stk, Length(Stk) * 2 + 256);
  Stk[SP].K := vkAlias;
  Stk[SP].P := S;
  Stk[SP].S := '';
  Inc(SP);
End;

{ abaisse la pile a N (libere les chaines des valeurs retirees) }
Procedure PopTo(N : LongInt);
Begin
  While SP > N Do
  Begin
    Dec(SP);
    If Stk[SP].S <> '' Then Stk[SP].S := '';
    Stk[SP].P := Nil;
  End;
End;

{ ---- tableaux ---- }

Function AvLen(A : PAV) : LongInt;
Begin
  If A = Nil Then Result := 0 Else Result := A^.Cnt;
End;

Procedure AvReserve(A : PAV; N : LongInt);
Var NewCap : LongInt;
Begin
  If A^.Off + N <= Length(A^.Items) Then Exit;
  If (A^.Off > 0) And (N <= Length(A^.Items)) And (A^.Off > Length(A^.Items) Div 4) Then
  Begin
    { recentrer : le debut a ete consomme par shift }
    If A^.Cnt > 0 Then Move(A^.Items[A^.Off], A^.Items[0], A^.Cnt * SizeOf(PSV));
    FillChar(A^.Items[A^.Cnt], (Length(A^.Items) - A^.Cnt) * SizeOf(PSV), 0);
    A^.Off := 0;
    Exit;
  End;
  NewCap := Length(A^.Items) * 2;
  If NewCap < A^.Off + N Then NewCap := A^.Off + N;
  If NewCap < 4 Then NewCap := 4;
  SetLength(A^.Items, NewCap);
End;

Function AvFetch(A : PAV; I : LongInt) : PSV;
Begin
  If (A = Nil) Or (I < 0) Or (I >= A^.Cnt) Then Result := Nil
  Else Result := A^.Items[A^.Off + I];
End;

{ element I (cree au besoin, le tableau s'allonge) }
Function AvFetchLV(A : PAV; I : LongInt) : PSV;
Var K : LongInt;
Begin
  If I >= A^.Cnt Then
  Begin
    AvReserve(A, I + 1);
    For K := A^.Cnt To I Do A^.Items[A^.Off + K] := Nil;
    A^.Cnt := I + 1;
  End;
  Result := A^.Items[A^.Off + I];
  If Result = Nil Then
  Begin
    Result := NewSV;
    A^.Items[A^.Off + I] := Result;
  End;
End;

Procedure AvPushSV(A : PAV; S : PSV);
Begin
  AvReserve(A, A^.Cnt + 1);
  A^.Items[A^.Off + A^.Cnt] := S;
  Inc(A^.Cnt);
End;

Procedure AvPush(A : PAV; Const V : TValue);
Var S : PSV;
Begin
  S := NewSV;
  S^.V := V;
  AvPushSV(A, S);
End;

Function AvShift(A : PAV) : PSV;
Begin
  If A^.Cnt = 0 Then Begin Result := Nil; Exit; End;
  Result := A^.Items[A^.Off];
  A^.Items[A^.Off] := Nil;
  Inc(A^.Off);
  Dec(A^.Cnt);
  If A^.Cnt = 0 Then A^.Off := 0;
End;

Function AvPop(A : PAV) : PSV;
Begin
  If A^.Cnt = 0 Then Begin Result := Nil; Exit; End;
  Result := A^.Items[A^.Off + A^.Cnt - 1];
  A^.Items[A^.Off + A^.Cnt - 1] := Nil;
  Dec(A^.Cnt);
End;

Procedure AvUnshiftN(A : PAV; N : LongInt);
Var K : LongInt;
Begin
  If N <= 0 Then Exit;
  If A^.Off >= N Then
  Begin
    Dec(A^.Off, N);
    For K := 0 To N - 1 Do A^.Items[A^.Off + K] := Nil;
    Inc(A^.Cnt, N);
    Exit;
  End;
  AvReserve(A, A^.Cnt + N);
  If A^.Cnt > 0 Then Move(A^.Items[A^.Off], A^.Items[A^.Off + N], A^.Cnt * SizeOf(PSV));
  For K := 0 To N - 1 Do A^.Items[A^.Off + K] := Nil;
  Inc(A^.Cnt, N);
End;

Procedure AvClear(A : PAV);
Var K : LongInt;
Begin
  For K := 0 To A^.Cnt - 1 Do A^.Items[A^.Off + K] := Nil;
  A^.Cnt := 0;
  A^.Off := 0;
  If Length(A^.Items) > 64 Then SetLength(A^.Items, 0);
End;

Procedure AvSetLen(A : PAV; N : LongInt);
Var K : LongInt;
Begin
  If N < 0 Then N := 0;
  If N > A^.Cnt Then
  Begin
    AvReserve(A, N);
    For K := A^.Cnt To N - 1 Do A^.Items[A^.Off + K] := Nil;
  End
  Else
    For K := N To A^.Cnt - 1 Do A^.Items[A^.Off + K] := Nil;
  A^.Cnt := N;
End;

{ ---- tables de hachage ---- }

Function StrHash(Const S : AnsiString) : LongWord;
Var K : LongInt; H : LongWord;
Begin
  H := 2166136261;
  For K := 1 To Length(S) Do
    H := (H Xor Ord(S[K])) * 16777619;
  Result := H;
End;

Procedure HvRehash(H : PHV);
Var Sz, K, J, M, W : LongInt;
Begin
  { compacter les positions puis reconstruire l'index }
  W := 0;
  For K := 0 To H^.Used - 1 Do
    If H^.Vals[K] <> Nil Then
    Begin
      If W <> K Then
      Begin
        H^.Keys[W] := H^.Keys[K];
        H^.Vals[W] := H^.Vals[K];
        If H^.Iter > K Then ;
      End;
      Inc(W);
    End;
  For K := W To H^.Used - 1 Do
  Begin
    H^.Keys[K] := '';
    H^.Vals[K] := Nil;
  End;
  H^.Used := W;
  H^.Iter := 0;
  Sz := 8;
  While Sz < (W + 1) * 2 Do Sz := Sz * 2;
  SetLength(H^.Idx, 0);
  SetLength(H^.Idx, Sz);
  M := Sz - 1;
  For K := 0 To W - 1 Do
  Begin
    J := StrHash(H^.Keys[K]) And M;
    While H^.Idx[J] <> 0 Do J := (J + 1) And M;
    H^.Idx[J] := K + 1;
  End;
End;

{ position de la cle (ou -1) }
Function HvFind(H : PHV; Const Key : AnsiString) : LongInt;
Var J, M, E : LongInt;
Begin
  Result := -1;
  If (H = Nil) Or (H^.Cnt = 0) Then Exit;
  M := Length(H^.Idx) - 1;
  J := StrHash(Key) And M;
  While True Do
  Begin
    E := H^.Idx[J];
    If E = 0 Then Exit;
    If (H^.Vals[E - 1] <> Nil) And (H^.Keys[E - 1] = Key) Then
    Begin
      Result := E - 1;
      Exit;
    End;
    J := (J + 1) And M;
  End;
End;

Function HvFetch(H : PHV; Const Key : AnsiString) : PSV;
Var P : LongInt;
Begin
  P := HvFind(H, Key);
  If P < 0 Then Result := Nil Else Result := H^.Vals[P];
End;

Procedure EnvChanged(Const Key : AnsiString; S : PSV); Forward;

{ insere (ou remplace) le conteneur S sous Key }
Procedure HvStoreSV(H : PHV; Const Key : AnsiString; S : PSV);
Var P, J, M : LongInt;
Begin
  P := HvFind(H, Key);
  If P >= 0 Then
  Begin
    H^.Vals[P] := S;
    Exit;
  End;
  If H^.Used >= Length(H^.Keys) Then
  Begin
    J := Length(H^.Keys) * 2;
    If J < 8 Then J := 8;
    SetLength(H^.Keys, J);
    SetLength(H^.Vals, J);
  End;
  If (H^.Used + 1) * 2 > Length(H^.Idx) Then
  Begin
    H^.Keys[H^.Used] := Key;
    H^.Vals[H^.Used] := S;
    Inc(H^.Used);
    Inc(H^.Cnt);
    HvRehash(H);
    Exit;
  End;
  H^.Keys[H^.Used] := Key;
  H^.Vals[H^.Used] := S;
  M := Length(H^.Idx) - 1;
  J := StrHash(Key) And M;
  While H^.Idx[J] <> 0 Do J := (J + 1) And M;
  H^.Idx[J] := H^.Used + 1;
  Inc(H^.Used);
  Inc(H^.Cnt);
End;

{ element Key (cree au besoin) }
Function HvFetchLV(H : PHV; Const Key : AnsiString) : PSV;
Begin
  Result := HvFetch(H, Key);
  If Result = Nil Then
  Begin
    Result := NewSV;
    HvStoreSV(H, Key, Result);
  End;
End;

Procedure HvStore(H : PHV; Const Key : AnsiString; Const V : TValue);
Var S : PSV;
Begin
  S := HvFetchLV(H, Key);
  S^.V := V;
  If (H^.H.Flags And ofEnv) <> 0 Then EnvChanged(Key, S);
End;

Function HvDelete(H : PHV; Const Key : AnsiString) : PSV;
Var P : LongInt;
Begin
  Result := Nil;
  P := HvFind(H, Key);
  If P < 0 Then Exit;
  Result := H^.Vals[P];
  H^.Vals[P] := Nil;
  H^.Keys[P] := '';
  Dec(H^.Cnt);
  If (H^.H.Flags And ofEnv) <> 0 Then EnvChanged(Key, Nil);
  If H^.Cnt = 0 Then
  Begin
    { table vide : repartir de zero }
    SetLength(H^.Keys, 0);
    SetLength(H^.Vals, 0);
    SetLength(H^.Idx, 0);
    H^.Used := 0;
    H^.Iter := 0;
  End
  Else If (H^.Used > 32) And (H^.Cnt * 4 < H^.Used) And (H^.Iter = 0) Then HvRehash(H);
End;

Procedure HvClear(H : PHV);
Begin
  SetLength(H^.Keys, 0);
  SetLength(H^.Vals, 0);
  SetLength(H^.Idx, 0);
  H^.Used := 0;
  H^.Cnt := 0;
  H^.Iter := 0;
End;

{ ---- table des symboles : nom complet -> GV ---- }

Var
  SymKeys : TStrArr;
  SymVals : Array Of PGV;
  SymIdx : TIntArr;
  SymCnt : LongInt;

Procedure SymRehash;
Var Sz, K, J, M : LongInt;
Begin
  Sz := 1024;
  While Sz < (SymCnt + 1) * 2 Do Sz := Sz * 2;
  SetLength(SymIdx, 0);
  SetLength(SymIdx, Sz);
  M := Sz - 1;
  For K := 0 To SymCnt - 1 Do
  Begin
    J := StrHash(SymKeys[K]) And M;
    While SymIdx[J] <> 0 Do J := (J + 1) And M;
    SymIdx[J] := K + 1;
  End;
End;

Function SymFind(Const Name : AnsiString) : PGV;
Var J, M, E : LongInt;
Begin
  Result := Nil;
  If Length(SymIdx) = 0 Then Exit;
  M := Length(SymIdx) - 1;
  J := StrHash(Name) And M;
  While True Do
  Begin
    E := SymIdx[J];
    If E = 0 Then Exit;
    If SymKeys[E - 1] = Name Then
    Begin
      Result := SymVals[E - 1];
      Exit;
    End;
    J := (J + 1) And M;
  End;
End;

Function SymGet(Const Name : AnsiString) : PGV;
Var J, M : LongInt;
Begin
  Result := SymFind(Name);
  If Result <> Nil Then Exit;
  Result := NewGVObj;
  Result^.Name := Name;
  If SymCnt >= Length(SymKeys) Then
  Begin
    SetLength(SymKeys, SymCnt * 2 + 1024);
    SetLength(SymVals, SymCnt * 2 + 1024);
  End;
  SymKeys[SymCnt] := Name;
  SymVals[SymCnt] := Result;
  Inc(SymCnt);
  If SymCnt * 2 > Length(SymIdx) Then SymRehash
  Else
  Begin
    M := Length(SymIdx) - 1;
    J := StrHash(Name) And M;
    While SymIdx[J] <> 0 Do J := (J + 1) And M;
    SymIdx[J] := SymCnt;
  End;
End;

Function GvSV(G : PGV) : PSV;
Begin
  If G^.Sv = Nil Then G^.Sv := NewSV;
  Result := G^.Sv;
End;

Function GvAV(G : PGV) : PAV;
Begin
  If G^.Av = Nil Then G^.Av := NewAV;
  Result := G^.Av;
End;

Function GvHV(G : PGV) : PHV;
Begin
  If G^.Hv = Nil Then G^.Hv := NewHV;
  Result := G^.Hv;
End;

Function GvIO(G : PGV) : PIO;
Begin
  If G^.Io = Nil Then
  Begin
    G^.Io := NewIO;
    G^.Io^.Name := G^.Name;
  End;
  Result := G^.Io;
End;

{ ---- cadres d'appel ---- }

Var
  Frames : Array Of PFrame;
  FrameTop : LongInt;          { cadre courant : Frames[FrameTop] }
  CurFrame : PFrame;
  FileFrames : Array Of PFrame; { cadres des fichiers charges (vivent toujours) }

  { pile de sauvegarde de local }
Type
  TSaveRec = Record
    Kind : LongInt;      { 1 scalaire de GV, 2 tableau de GV, 3 hachage de GV,
                           4 element de hachage, 5 element de tableau,
                           6 valeur d'un SV, 7 code de GV, 8 IO de GV,
                           9 suppression d'un element de hachage cree }
    G : PGV;
    O : PObj;            { ancien conteneur ou conteneur concerne }
    Cont : PObj;         { hachage ou tableau }
    Key : AnsiString;
    Idx : LongInt;
    V : TValue;
  End;

Var
  SaveStk : Array Of TSaveRec;
  SaveTop : LongInt;
  RetBuf : TValArr;            { valeurs rendues par return (racines) }
  RetCnt : LongInt;
  DieVal : TValue;             { valeur de die en cours de propagation }
  TmpRoots : TValArr;          { racines temporaires des fonctions natives }
  TmpRootN : LongInt;

Procedure RootTmp(Const V : TValue);
Begin
  If TmpRootN >= Length(TmpRoots) Then SetLength(TmpRoots, TmpRootN * 2 + 16);
  TmpRoots[TmpRootN] := V;
  Inc(TmpRootN);
End;

{ ---- ramasse-miettes : marquage et balayage ---- }

Var
  MarkStack : Array Of PObj;
  MarkTop : LongInt;
  GCSet : Array Of PtrUInt;     { adresses de tous les objets (balayage prudent de la pile Pascal) }
  GCSetMask : PtrUInt;
  DestroyQueue : Array Of PObj;
  DestroyQN : LongInt;
  GCCount : LongInt;

Procedure MarkObj(O : PObj);
Begin
  If (O = Nil) Or (O^.Mark <> 0) Then Exit;
  O^.Mark := 1;
  If MarkTop >= Length(MarkStack) Then SetLength(MarkStack, MarkTop * 2 + 1024);
  MarkStack[MarkTop] := O;
  Inc(MarkTop);
End;

Procedure MarkVal(Const V : TValue);
Begin
  If ((V.K = vkRef) Or (V.K = vkGlob) Or (V.K = vkAlias)) And (V.P <> Nil) Then MarkObj(PObj(V.P));
End;

Procedure MarkNode(N : PNode); Forward;

Procedure MarkChildren(O : PObj);
Var K : LongInt; A : PAV; H : PHV; C : PCV; G : PGV; I : PIO;
Begin
  Case O^.Kind Of
    okSV : MarkVal(PSV(O)^.V);
    okAV :
      Begin
        A := PAV(O);
        For K := A^.Off To A^.Off + A^.Cnt - 1 Do
          If A^.Items[K] <> Nil Then MarkObj(PObj(A^.Items[K]));
      End;
    okHV :
      Begin
        H := PHV(O);
        For K := 0 To H^.Used - 1 Do
          If H^.Vals[K] <> Nil Then MarkObj(PObj(H^.Vals[K]));
      End;
    okCV :
      Begin
        C := PCV(O);
        For K := 0 To High(C^.Caps) Do MarkObj(C^.Caps[K]);
        MarkVal(C^.ConstV);
        For K := 0 To High(C^.ConstList) Do MarkVal(C^.ConstList[K]);
      End;
    okGV :
      Begin
        G := PGV(O);
        MarkObj(PObj(G^.Sv)); MarkObj(PObj(G^.Av)); MarkObj(PObj(G^.Hv));
        MarkObj(PObj(G^.Cv)); MarkObj(PObj(G^.Io));
      End;
    okIO :
      Begin
        I := PIO(O);
        MarkObj(PObj(I^.MemSv));
      End;
  End;
End;

Procedure MarkDrain;
Var O : PObj;
Begin
  While MarkTop > 0 Do
  Begin
    Dec(MarkTop);
    O := MarkStack[MarkTop];
    MarkChildren(O);
  End;
End;

Procedure MarkFrame(F : PFrame);
Var K : LongInt;
Begin
  If F = Nil Then Exit;
  For K := 0 To High(F^.Pad) Do MarkObj(F^.Pad[K]);
  MarkObj(PObj(F^.CV));
  MarkObj(PObj(F^.Args));
End;

Function GCSetHas(A : PtrUInt) : Boolean;
Var J : PtrUInt;
Begin
  Result := False;
  If (A And (SizeOf(Pointer) - 1)) <> 0 Then Exit;
  J := ((A Shr 3) * 2654435761) And GCSetMask;
  While GCSet[J] <> 0 Do
  Begin
    If GCSet[J] = A Then
    Begin
      Result := True;
      Exit;
    End;
    J := (J + 1) And GCSetMask;
  End;
End;

{ balayage prudent de la pile du processeur : toute valeur qui a l'adresse
  exacte d'un objet le garde vivant (valeurs temporaires des routines) }
{$IFNDEF OS2PC}{$ASMMODE INTEL}{$ENDIF}
Procedure ScanMachineStack;
Var Here : PtrUInt; P, Lim : PtrUInt; Sz, K : LongInt; O : PObj; J : PtrUInt;
{$IFNDEF OS2PC}
{$IFDEF CPUX86_64}
    Regs : Array[0..7] Of PtrUInt;
{$ENDIF}
{$ENDIF}
Begin
{$IFNDEF OS2PC}
{$IFDEF CPUX86_64}
  { registres preserves par l'appele : les recopier dans la pile balayee }
  Asm
    lea rax, Regs
    mov [rax], rbx
    mov [rax + 8], rbp
    mov [rax + 16], r12
    mov [rax + 24], r13
    mov [rax + 32], r14
    mov [rax + 40], r15
  End;
{$ENDIF}
{$ENDIF}
  Sz := 1024;
  While Sz < NumObjs * 2 Do Sz := Sz * 2;
  SetLength(GCSet, 0);
  SetLength(GCSet, Sz);
  GCSetMask := Sz - 1;
  O := AllObjs;
  While O <> Nil Do
  Begin
    J := ((PtrUInt(O) Shr 3) * 2654435761) And GCSetMask;
    While GCSet[J] <> 0 Do J := (J + 1) And GCSetMask;
    GCSet[J] := PtrUInt(O);
    O := O^.Next;
  End;
  Here := PtrUInt(@Sz);
{$IFNDEF OS2PC}
{$IFDEF CPUX86_64}
  If PtrUInt(@Regs[0]) < Here Then Here := PtrUInt(@Regs[0]);
{$ENDIF}
{$ENDIF}
  P := Here And Not PtrUInt(SizeOf(Pointer) - 1);
  Lim := StackBottom;
  K := 0;
  While P < Lim Do
  Begin
    J := PPtrUInt(P)^;
    If (J <> 0) And GCSetHas(J) Then MarkObj(PObj(J));
    Inc(P, SizeOf(Pointer));
    Inc(K);
  End;
  SetLength(GCSet, 0);
End;

Procedure MarkExtraRoots; Forward;
Function ClassHasDestroy(Const Pkg : AnsiString) : Boolean; Forward;

Procedure GCCollect;
Var K : LongInt; O, Prev, Nx : PObj;
Begin
  If GCDisabled > 0 Then Exit;
  Inc(GCCount);
  MarkTop := 0;
  { racines }
  For K := 0 To SymCnt - 1 Do MarkObj(PObj(SymVals[K]));
  For K := 0 To FrameTop Do MarkFrame(Frames[K]);
  For K := 0 To High(FileFrames) Do MarkFrame(FileFrames[K]);
  For K := 0 To SP - 1 Do MarkVal(Stk[K]);
  For K := 0 To RetCnt - 1 Do MarkVal(RetBuf[K]);
  For K := 0 To TmpRootN - 1 Do MarkVal(TmpRoots[K]);
  For K := 0 To SaveTop - 1 Do
  Begin
    MarkObj(PObj(SaveStk[K].G));
    MarkObj(SaveStk[K].O);
    MarkObj(SaveStk[K].Cont);
    MarkVal(SaveStk[K].V);
  End;
  For K := 0 To DestroyQN - 1 Do MarkObj(DestroyQueue[K]);
  MarkVal(DieVal);
  MarkExtraRoots;
  ScanMachineStack;
  MarkDrain;
  { objets benis inaccessibles avec DESTROY : les garder pour l'appel }
  O := AllObjs;
  While O <> Nil Do
  Begin
    If (O^.Mark = 0) And (O^.Bless <> '') And ((O^.Flags And ofDestroyed) = 0) Then
      If ClassHasDestroy(O^.Bless) Then
      Begin
        O^.Flags := O^.Flags Or ofDestroyed;
        If DestroyQN >= Length(DestroyQueue) Then SetLength(DestroyQueue, DestroyQN * 2 + 16);
        DestroyQueue[DestroyQN] := O;
        Inc(DestroyQN);
        MarkObj(O);
        MarkDrain;
      End;
    O := O^.Next;
  End;
  { balayage }
  Prev := Nil;
  O := AllObjs;
  While O <> Nil Do
  Begin
    Nx := O^.Next;
    If O^.Mark = 0 Then
    Begin
      If Prev = Nil Then AllObjs := Nx Else Prev^.Next := Nx;
      FreeObj(O);
    End
    Else
    Begin
      O^.Mark := 0;
      Prev := O;
    End;
    O := Nx;
  End;
  AllocSinceGC := 0;
  GCThreshold := NumObjs;
  If GCThreshold < 200000 Then GCThreshold := 200000;
End;

{ ==================================================================== }
{ Partie 3b - Conversions des valeurs                                  }
{ ==================================================================== }

Function MkUInt(Q : QWord) : TValue;
Begin
  If Q <= QWord($7FFFFFFFFFFFFFFF) Then Result := MkInt(Int64(Q))
  Else
  Begin
    Result := MkInt(Int64(Q));
    Result.K := vkUInt;
  End;
End;

Function OverloadStr(Const V : TValue; Var R : AnsiString) : Boolean; Forward;
Function OverloadNum(Const V : TValue; Var R : TValue) : Boolean; Forward;
Function OverloadBool(Const V : TValue; Var R : Boolean) : Boolean; Forward;
Function MagicGet(S : PSV) : TValue; Forward;
Procedure MagicSet(S : PSV; Const V : TValue); Forward;
Procedure DieStr(Const Msg : AnsiString); Forward;
Procedure SetupMagic(G : PGV); Forward;

Var
  OverloadClasses : LongInt;     { nombre de paquets qui utilisent overload }

Function HexAddr(P : Pointer) : AnsiString;
Const H : Array[0..15] Of Char = '0123456789abcdef';
Var Q : PtrUInt; S : AnsiString;
Begin
  Q := PtrUInt(P);
  S := '';
  Repeat
    S := H[Q And 15] + S;
    Q := Q Shr 4;
  Until Q = 0;
  Result := '0x' + S;
End;

Function SvGet(S : PSV) : TValue;
Begin
  If S = Nil Then Result := UndefV
  Else If S^.Magic = mgNone Then Result := S^.V
  Else Result := MagicGet(S);
End;

Function RefTypeName(O : PObj) : AnsiString;
Begin
  Case O^.Kind Of
    okSV :
      Begin
        If PSV(O)^.V.K = vkRef Then Result := 'REF'
        Else If PSV(O)^.V.K = vkGlob Then Result := 'GLOB'
        Else If PSV(O)^.Aux = -7 Then Result := 'Regexp'
        Else Result := 'SCALAR';
      End;
    okAV : Result := 'ARRAY';
    okHV : Result := 'HASH';
    okCV : Result := 'CODE';
    okGV : Result := 'GLOB';
    okIO : Result := 'IO';
  Else
    Result := 'UNKNOWN';
  End;
End;

Function RegexpStr(O : PObj) : AnsiString; Forward;

Function ValStr(Const V : TValue) : AnsiString;
Var O : PObj;
Begin
  Case V.K Of
    vkUndef : Result := '';
    vkInt : Result := IntToStrA(V.I);
    vkUInt : Result := UIntToStr(QWord(V.I));
    vkNum : Result := NumToStrPerl(V.N);
    vkStr, vkDual : Result := V.S;
    vkRef :
      Begin
        O := PObj(V.P);
        If (O^.Bless <> '') And (OverloadClasses > 0) And OverloadStr(V, Result) Then Exit;
        If (O^.Kind = okSV) And (PSV(O)^.Aux = -7) Then
        Begin
          Result := RegexpStr(O);
          Exit;
        End;
        If O^.Bless <> '' Then Result := O^.Bless + '=' + RefTypeName(O) + '(' + HexAddr(O) + ')'
        Else Result := RefTypeName(O) + '(' + HexAddr(O) + ')';
      End;
    vkGlob : Result := '*' + PGV(V.P)^.Name;
    vkAlias : Result := ValStr(SvGet(PSV(V.P)));
  Else
    Result := '';
  End;
End;

Function ValNum(Const V : TValue) : Double;
Var IV : Int64; NV : Double; IsInt : Boolean; R : TValue;
Begin
  Case V.K Of
    vkUndef : Result := 0;
    vkInt : Result := V.I;
    vkUInt : Result := QWord(V.I);
    vkNum, vkDual : Result := V.N;
    vkStr :
      Begin
        NumPrefix(V.S, IV, NV, IsInt);
        If IsInt Then Result := IV Else Result := NV;
      End;
    vkRef :
      Begin
        If (PObj(V.P)^.Bless <> '') And (OverloadClasses > 0) And OverloadNum(V, R) Then Result := ValNum(R)
        Else Result := PtrUInt(V.P);
      End;
    vkAlias : Result := ValNum(SvGet(PSV(V.P)));
  Else
    Result := 0;
  End;
End;

{ valeur numerique : entier (IsInt) ou flottant }
Function NumOf(Const V : TValue; Var I : Int64; Var D : Double) : Boolean;
Var IsInt : Boolean; R : TValue;
Begin
  Case V.K Of
    vkInt : Begin I := V.I; Result := True; End;
    vkNum, vkDual :
      Begin
        D := V.N;
        If (V.K = vkDual) And (Frac(D) = 0) And (Abs(D) < 9.0E15) Then
        Begin
          I := Trunc(D);
          Result := True;
        End
        Else Result := False;
      End;
    vkStr :
      Begin
        NumPrefix(V.S, I, D, IsInt);
        Result := IsInt;
      End;
    vkUndef : Begin I := 0; Result := True; End;
    vkUInt : Begin D := QWord(V.I); Result := False; End;
    vkRef :
      Begin
        If (PObj(V.P)^.Bless <> '') And (OverloadClasses > 0) And OverloadNum(V, R) Then Result := NumOf(R, I, D)
        Else
        Begin
          I := Int64(PtrUInt(V.P));
          Result := True;
        End;
      End;
    vkAlias : Result := NumOf(SvGet(PSV(V.P)), I, D);
  Else
    Begin
      I := 0;
      Result := True;
    End;
  End;
End;

Function DblToInt64(D : Double) : Int64;
Begin
  If D <> D Then Result := 0
  Else If D >= 9.2233720368547758E18 Then Result := High(Int64)
  Else If D <= -9.2233720368547758E18 Then Result := Low(Int64)
  Else Result := Trunc(D);
End;

Function ValInt(Const V : TValue) : Int64;
Var I : Int64; D : Double;
Begin
  If V.K = vkInt Then Result := V.I
  Else If V.K = vkUInt Then Result := V.I
  Else If NumOf(V, I, D) Then Result := I
  Else Result := DblToInt64(D);
End;

Function ValTrue(Const V : TValue) : Boolean;
Var B : Boolean;
Begin
  Case V.K Of
    vkUndef : Result := False;
    vkInt, vkUInt : Result := V.I <> 0;
    vkNum : Result := V.N <> 0;
    vkStr, vkDual : Result := (V.S <> '') And (V.S <> '0');
    vkRef :
      Begin
        If (PObj(V.P)^.Bless <> '') And (OverloadClasses > 0) And OverloadBool(V, B) Then Result := B
        Else Result := True;
      End;
    vkAlias : Result := ValTrue(SvGet(PSV(V.P)));
  Else
    Result := True;
  End;
End;

Function Deref(Const V : TValue) : TValue;
Begin
  If V.K = vkAlias Then Result := SvGet(PSV(V.P)) Else Result := V;
End;

Procedure SvSet(S : PSV; Const V : TValue);
Begin
  If (S^.H.Flags And ofReadOnly) <> 0 Then DieStr('Modification of a read-only value attempted');
  If S^.Magic <> mgNone Then
  Begin
    MagicSet(S, V);
    Exit;
  End;
  If (S^.V.K = vkRef) And (NumDestroyable > 0) And (PObj(S^.V.P)^.Bless <> '') Then DestroyPending := True;
  If V.K = vkAlias Then S^.V := SvGet(PSV(V.P))
  Else S^.V := V;
  If S^.Aux > 0 Then S^.Aux := 0;
End;

Function SvStr(S : PSV) : AnsiString;
Begin
  Result := ValStr(SvGet(S));
End;

{ ==================================================================== }
{ Partie 4 - Expressions regulieres de Perl                            }
{ ==================================================================== }

{ L'expression est analysee en arbre (TRxNode) puis compilee en
  instructions pour une machine a retour arriere dont la pile est
  explicite (pas de recursion Pascal par caractere : .* sur une longue
  chaine ne deborde pas la pile). Les repetitions d'un seul caractere
  (a*, \d+, [^,]*, .*?) ont une instruction propre qui ne pose qu'une
  entree de retour arriere pour toute la repetition. }

Const
  rnChar = 1; rnAny = 2; rnClass = 3; rnSeq = 4; rnAlt = 5; rnGroup = 6;
  rnRepeat = 7; rnBOL = 8; rnEOL = 9; rnSBOL = 10; rnSEOL = 11; rnSEOLNL = 12;
  rnWordB = 13; rnNWordB = 14; rnGPos = 15; rnBackref = 16; rnLook = 17;
  rnAtomic = 18; rnKeep = 19; rnEmpty = 20; rnFail = 21; rnCond = 22;
  rnRecurse = 23;

  riChar = 1; riCharI = 2; riAny = 3; riAnyNL = 4; riClass = 5;
  riBOL = 6; riMBOL = 7; riEOL = 8; riMEOL = 9; riSBOL = 10; riSEOL = 11;
  riSEOLNL = 12; riWordB = 13; riNWordB = 14; riGPos = 15;
  riSplit = 16; riJmp = 17; riSave = 18; riBackref = 19; riLook = 20;
  riAtomic = 21; riSucceed = 22; riMatch = 23; riRepeat = 24; riKeep = 25;
  riMarkPos = 26; riChkProg = 27; riFail = 28; riCond = 29; riSucceedAt = 30;
  riRecurse = 31; riRecRet = 32;

  RX_INF = MaxLongInt;

Type
  TRxClass = Array[0..31] Of Byte;

  PRxNode = ^TRxNode;
  TRxNode = Record
    T : LongInt;
    C : LongInt;           { caractere, numero de classe, de groupe, sorte }
    CI : Boolean;          { insensible a la casse / multiligne / dotall }
    Min, Max : LongInt;
    Greedy, Poss : Boolean;
    Kids : Array Of PRxNode;
    Sub, Sub2 : PRxNode;
  End;

  TRxInst = Record
    Op : LongInt;
    X, Y, Z : LongInt;
  End;

  PRxProg = ^TRxProg;
  TRxProg = Record
    Code : Array Of TRxInst;
    NCode : LongInt;
    Classes : Array Of TRxClass;
    NGroups : LongInt;
    Names : TStrArr;
    NameGrp : TIntArr;
    NSlots : LongInt;
    Anchor : LongInt;         { 0 aucun, 1 debut de chaine (\A ou ^ sans /m), 2 \G }
    FirstSet : TRxClass;      { caracteres possibles au debut d'une reussite }
    HasFirst : Boolean;
    Err : AnsiString;
    ErrPos : LongInt;         { position de l'erreur dans le motif }
    Pat : AnsiString;
    Flags : AnsiString;
    GroupStart : TIntArr;     { adresse du debut de chaque groupe (recursion) }
  End;

Var
  RxSrc : AnsiString;
  RxPos : LongInt;
  RxErr : AnsiString;
  RxProgCur : PRxProg;
  RxNGroups : LongInt;
  RxICase, RxMulti, RxDotAll, RxExt, RxNoCap : Boolean;
  RxNodes : Array Of PRxNode;   { tous les noeuds alloues (liberes apres compilation) }
  RxNodeN : LongInt;

Function RxNew(T : LongInt) : PRxNode;
Begin
  New(Result);
  FillChar(Result^, SizeOf(TRxNode), 0);
  Result^.T := T;
  Result^.Greedy := True;
  If RxNodeN >= Length(RxNodes) Then SetLength(RxNodes, RxNodeN * 2 + 64);
  RxNodes[RxNodeN] := Result;
  Inc(RxNodeN);
End;

Procedure RxFreeNodes;
Var K : LongInt;
Begin
  For K := 0 To RxNodeN - 1 Do
  Begin
    SetLength(RxNodes[K]^.Kids, 0);
    Dispose(RxNodes[K]);
  End;
  RxNodeN := 0;
End;

Procedure ClsSet(Var C : TRxClass; Ch : LongInt);
Begin
  C[Ch Shr 3] := C[Ch Shr 3] Or (1 Shl (Ch And 7));
End;

Function ClsHas(Const C : TRxClass; Ch : LongInt) : Boolean;
Begin
  Result := (C[Ch Shr 3] And (1 Shl (Ch And 7))) <> 0;
End;

Procedure ClsRange(Var C : TRxClass; A, B : LongInt);
Var K : LongInt;
Begin
  For K := A To B Do ClsSet(C, K);
End;

Procedure ClsNot(Var C : TRxClass);
Var K : LongInt;
Begin
  For K := 0 To 31 Do C[K] := Not C[K];
End;

Procedure ClsOr(Var C : TRxClass; Const D : TRxClass);
Var K : LongInt;
Begin
  For K := 0 To 31 Do C[K] := C[K] Or D[K];
End;




{ classes predefinies : d w s h v et leurs contraires (majuscules) }
Procedure ClsEscape(Var C : TRxClass; E : Char);
Var D : TRxClass; Neg : Boolean;
Begin
  FillChar(D, SizeOf(D), 0);
  Neg := E In ['D', 'W', 'S', 'H', 'V', 'N'];
  Case LowerCh(E) Of
    'd' : ClsRange(D, 48, 57);
    'w' :
      Begin
        ClsRange(D, 48, 57); ClsRange(D, 65, 90); ClsRange(D, 97, 122); ClsSet(D, 95);
      End;
    's' :
      Begin
        ClsSet(D, 32); ClsRange(D, 9, 13);
      End;
    'h' :
      Begin
        ClsSet(D, 32); ClsSet(D, 9); ClsSet(D, 160);
      End;
    'v' : ClsRange(D, 10, 13);
    'n' : ClsSet(D, 10);
  End;
  If Neg Then ClsNot(D);
  ClsOr(C, D);
End;

{ classe POSIX [:nom:] ; rend False si le nom est inconnu }
Function ClsPosix(Var C : TRxClass; Const Name : AnsiString; Neg : Boolean) : Boolean;
Var D : TRxClass; K : LongInt;
Begin
  FillChar(D, SizeOf(D), 0);
  Result := True;
  If Name = 'alpha' Then Begin ClsRange(D, 65, 90); ClsRange(D, 97, 122); End
  Else If Name = 'digit' Then ClsRange(D, 48, 57)
  Else If Name = 'alnum' Then Begin ClsRange(D, 48, 57); ClsRange(D, 65, 90); ClsRange(D, 97, 122); End
  Else If Name = 'space' Then Begin ClsSet(D, 32); ClsRange(D, 9, 13); End
  Else If Name = 'upper' Then ClsRange(D, 65, 90)
  Else If Name = 'lower' Then ClsRange(D, 97, 122)
  Else If Name = 'punct' Then
  Begin
    For K := 33 To 126 Do
      If Not (Chr(K) In ['A'..'Z', 'a'..'z', '0'..'9']) Then ClsSet(D, K);
  End
  Else If Name = 'xdigit' Then Begin ClsRange(D, 48, 57); ClsRange(D, 65, 70); ClsRange(D, 97, 102); End
  Else If Name = 'word' Then Begin ClsRange(D, 48, 57); ClsRange(D, 65, 90); ClsRange(D, 97, 122); ClsSet(D, 95); End
  Else If Name = 'cntrl' Then Begin ClsRange(D, 0, 31); ClsSet(D, 127); End
  Else If Name = 'print' Then ClsRange(D, 32, 126)
  Else If Name = 'graph' Then ClsRange(D, 33, 126)
  Else If Name = 'blank' Then Begin ClsSet(D, 32); ClsSet(D, 9); End
  Else If Name = 'ascii' Then ClsRange(D, 0, 127)
  Else Result := False;
  If Neg Then ClsNot(D);
  ClsOr(C, D);
End;

{ \p{...} : proprietes Unicode, ramenees a l'ASCII }
Procedure ClsProp(Var C : TRxClass; Const Name0 : AnsiString; Neg : Boolean);
Var Name : AnsiString; D : TRxClass; K : LongInt;
Begin
  Name := Name0;
  If (Length(Name) > 0) And (Name[1] = '^') Then
  Begin
    Neg := Not Neg;
    Delete(Name, 1, 1);
  End;
  For K := 1 To Length(Name) Do Name[K] := LowerCh(Name[K]);
  If Copy(Name, 1, 2) = 'is' Then Delete(Name, 1, 2);
  If Copy(Name, 1, 5) = 'posix' Then Delete(Name, 1, 5);
  If Copy(Name, 1, 2) = 'xposix' Then Delete(Name, 1, 6);
  FillChar(D, SizeOf(D), 0);
  If (Name = 'l') Or (Name = 'letter') Or (Name = 'alpha') Or (Name = 'alphabetic') Then ClsPosix(D, 'alpha', False)
  Else If (Name = 'lu') Or (Name = 'upper') Or (Name = 'uppercase') Or (Name = 'uppercase_letter') Then ClsPosix(D, 'upper', False)
  Else If (Name = 'll') Or (Name = 'lower') Or (Name = 'lowercase') Or (Name = 'lowercase_letter') Then ClsPosix(D, 'lower', False)
  Else If (Name = 'n') Or (Name = 'nd') Or (Name = 'digit') Or (Name = 'number') Then ClsPosix(D, 'digit', False)
  Else If (Name = 'p') Or (Name = 'punct') Or (Name = 'punctuation') Then ClsPosix(D, 'punct', False)
  Else If (Name = 'space') Or (Name = 'z') Or (Name = 'whitespace') Or (Name = 'xperlspace') Then ClsPosix(D, 'space', False)
  Else If (Name = 'word') Or (Name = 'w') Then ClsPosix(D, 'word', False)
  Else If (Name = 'alnum') Then ClsPosix(D, 'alnum', False)
  Else If (Name = 'xdigit') Or (Name = 'hex') Or (Name = 'hexdigit') Then ClsPosix(D, 'xdigit', False)
  Else If (Name = 'cntrl') Or (Name = 'cc') Then ClsPosix(D, 'cntrl', False)
  Else If (Name = 'print') Then ClsPosix(D, 'print', False)
  Else If (Name = 'graph') Then ClsPosix(D, 'graph', False)
  Else If (Name = 'ascii') Then ClsRange(D, 0, 127)
  Else If (Name = 'any') Or (Name = 'all') Then ClsRange(D, 0, 255)
  Else ClsPosix(D, 'alpha', False);
  If Neg Then ClsNot(D);
  ClsOr(C, D);
End;

Function RxAddClass(Const C : TRxClass) : LongInt;
Var N : LongInt;
Begin
  N := Length(RxProgCur^.Classes);
  SetLength(RxProgCur^.Classes, N + 1);
  RxProgCur^.Classes[N] := C;
  Result := N;
End;

Function RxPeek : Char;
Begin
  If RxPos <= Length(RxSrc) Then Result := RxSrc[RxPos] Else Result := #0;
End;

Function RxAtEnd : Boolean;
Begin
  Result := RxPos > Length(RxSrc);
End;

Procedure RxSkipExt;
Begin
  If Not RxExt Then Exit;
  While Not RxAtEnd Do
  Begin
    If RxSrc[RxPos] In [' ', #9, #10, #13, #12, #11] Then Inc(RxPos)
    Else If RxSrc[RxPos] = '#' Then
    Begin
      While (Not RxAtEnd) And (RxSrc[RxPos] <> #10) Do Inc(RxPos);
    End
    Else Break;
  End;
End;

{ lit un echappement qui designe un caractere (\n, \x41, \x{263A}, \101,
  \cA...) ; RxPos est sur le caractere qui suit la barre oblique inverse ;
  rend -1 si ce n'est pas un caractere simple }
Function RxEscChar(Var Ch : LongInt) : Boolean;
Var C : Char; V, N : LongInt;
Begin
  Result := True;
  C := RxPeek;
  Inc(RxPos);
  Case C Of
    'n' : Ch := 10;
    't' : Ch := 9;
    'r' : Ch := 13;
    'f' : Ch := 12;
    'e' : Ch := 27;
    'a' : Ch := 7;
    '0' :
      Begin
        V := 0; N := 0;
        While (N < 2) And (RxPeek In ['0'..'7']) Do
        Begin
          V := V * 8 + Ord(RxPeek) - 48;
          Inc(RxPos); Inc(N);
        End;
        Ch := V;
      End;
    'o' :
      Begin
        V := 0;
        If RxPeek = '{' Then
        Begin
          Inc(RxPos);
          While RxPeek In ['0'..'7'] Do
          Begin
            V := V * 8 + Ord(RxPeek) - 48;
            Inc(RxPos);
          End;
          If RxPeek = '}' Then Inc(RxPos);
        End;
        Ch := V And 255;
      End;
    'x' :
      Begin
        V := 0;
        If RxPeek = '{' Then
        Begin
          Inc(RxPos);
          While HexDig(RxPeek) >= 0 Do
          Begin
            V := V * 16 + HexDig(RxPeek);
            Inc(RxPos);
          End;
          If RxPeek = '}' Then Inc(RxPos);
        End
        Else
        Begin
          N := 0;
          While (N < 2) And (HexDig(RxPeek) >= 0) Do
          Begin
            V := V * 16 + HexDig(RxPeek);
            Inc(RxPos); Inc(N);
          End;
        End;
        If V > 255 Then V := Ord('?');
        Ch := V;
      End;
    'c' :
      Begin
        Ch := Ord(UpperCh(RxPeek)) Xor 64;
        Inc(RxPos);
      End;
    'N' :
      Begin
        If RxPeek = '{' Then
        Begin
          { \N{U+263A} }
          Inc(RxPos);
          V := 0;
          If (RxPeek = 'U') Then
          Begin
            Inc(RxPos);
            If RxPeek = '+' Then Inc(RxPos);
            While HexDig(RxPeek) >= 0 Do
            Begin
              V := V * 16 + HexDig(RxPeek);
              Inc(RxPos);
            End;
          End;
          While (Not RxAtEnd) And (RxPeek <> '}') Do Inc(RxPos);
          Inc(RxPos);
          If V > 255 Then V := Ord('?');
          Ch := V;
        End
        Else
        Begin
          Dec(RxPos);
          Result := False;
        End;
      End;
  Else
    If C In ['1'..'9', 'd', 'D', 'w', 'W', 's', 'S', 'b', 'B', 'A', 'z', 'Z', 'G', 'h', 'H', 'v', 'V',
             'K', 'k', 'g', 'p', 'P', 'R', 'X', 'Q', 'E'] Then
    Begin
      Dec(RxPos);
      Result := False;
    End
    Else Ch := Ord(C);
  End;
End;

Function StrToIntDef0(Const S : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := 0;
  For K := 1 To Length(S) Do
    If S[K] In ['0'..'9'] Then Result := Result * 10 + Ord(S[K]) - 48 Else Exit;
End;


Function RxParseAlt : PRxNode; Forward;

Function RxCharNode(Ch : LongInt) : PRxNode;
Var C : TRxClass;
Begin
  If RxICase And (Chr(Ch) In ['A'..'Z', 'a'..'z']) Then
  Begin
    Result := RxNew(rnChar);
    Result^.C := Ord(LowerCh(Chr(Ch)));
    Result^.CI := True;
  End
  Else
  Begin
    Result := RxNew(rnChar);
    Result^.C := Ch;
  End;
  If C[0] = 0 Then ;
End;

Function RxClassNode(Var C : TRxClass) : PRxNode;
Var K : LongInt;
Begin
  If RxICase Then
    For K := 65 To 90 Do
      If ClsHas(C, K) Or ClsHas(C, K + 32) Then
      Begin
        ClsSet(C, K);
        ClsSet(C, K + 32);
      End;
  Result := RxNew(rnClass);
  Result^.C := RxAddClass(C);
End;

{ [...] : RxPos est apres le crochet ouvrant }
Function RxParseClass : PRxNode;
Var C : TRxClass; Neg, First : Boolean; Ch, Lo, Hi : LongInt; Nm : AnsiString; PNeg : Boolean; K : LongInt;
    IsSet : Boolean;
Begin
  FillChar(C, SizeOf(C), 0);
  Neg := False;
  If RxPeek = '^' Then
  Begin
    Neg := True;
    Inc(RxPos);
  End;
  First := True;
  While Not RxAtEnd Do
  Begin
    If (RxPeek = ']') And Not First Then Break;
    First := False;
    IsSet := False;
    Lo := -1;
    If (RxPeek = '[') And (RxPos < Length(RxSrc)) And (RxSrc[RxPos + 1] = ':') Then
    Begin
      K := RxPos + 2;
      PNeg := False;
      If (K <= Length(RxSrc)) And (RxSrc[K] = '^') Then
      Begin
        PNeg := True;
        Inc(K);
      End;
      Nm := '';
      While (K <= Length(RxSrc)) And (RxSrc[K] In ['a'..'z']) Do
      Begin
        Nm := Nm + RxSrc[K];
        Inc(K);
      End;
      If (K < Length(RxSrc)) And (RxSrc[K] = ':') And (RxSrc[K + 1] = ']') Then
      Begin
        If ClsPosix(C, Nm, PNeg) Then
        Begin
          RxPos := K + 2;
          Continue;
        End;
      End;
    End;
    If RxPeek = '\' Then
    Begin
      Inc(RxPos);
      If RxPeek In ['d', 'D', 'w', 'W', 's', 'S', 'h', 'H', 'v', 'V'] Then
      Begin
        ClsEscape(C, RxPeek);
        Inc(RxPos);
        IsSet := True;
      End
      Else If RxPeek In ['p', 'P'] Then
      Begin
        PNeg := RxPeek = 'P';
        Inc(RxPos);
        Nm := '';
        If RxPeek = '{' Then
        Begin
          Inc(RxPos);
          While (Not RxAtEnd) And (RxPeek <> '}') Do
          Begin
            Nm := Nm + RxPeek;
            Inc(RxPos);
          End;
          Inc(RxPos);
        End
        Else
        Begin
          Nm := RxPeek;
          Inc(RxPos);
        End;
        ClsProp(C, Nm, PNeg);
        IsSet := True;
      End
      Else If RxPeek = 'b' Then
      Begin
        Lo := 8;
        Inc(RxPos);
      End
      Else If RxPeek In ['1'..'7'] Then
      Begin
        { octal dans une classe }
        Lo := 0; K := 0;
        While (K < 3) And (RxPeek In ['0'..'7']) Do
        Begin
          Lo := Lo * 8 + Ord(RxPeek) - 48;
          Inc(RxPos); Inc(K);
        End;
      End
      Else If RxEscChar(Ch) Then Lo := Ch
      Else
      Begin
        Lo := Ord(RxPeek);
        Inc(RxPos);
      End;
    End
    Else
    Begin
      Lo := Ord(RxPeek);
      Inc(RxPos);
    End;
    If IsSet Then Continue;
    { intervalle a-z }
    If (RxPeek = '-') And (RxPos < Length(RxSrc)) And (RxSrc[RxPos + 1] <> ']') Then
    Begin
      Inc(RxPos);
      If RxPeek = '\' Then
      Begin
        Inc(RxPos);
        If Not RxEscChar(Hi) Then
        Begin
          Hi := Ord(RxPeek);
          Inc(RxPos);
        End;
      End
      Else
      Begin
        Hi := Ord(RxPeek);
        Inc(RxPos);
      End;
      If Hi < Lo Then
      Begin
        RxErr := 'Invalid [] range';
        Hi := Lo;
      End;
      ClsRange(C, Lo, Hi);
    End
    Else ClsSet(C, Lo);
  End;
  If RxAtEnd Then RxErr := 'Unmatched [ in regex'
  Else Inc(RxPos);
  If Neg Then
  Begin
    If RxICase Then
      For K := 65 To 90 Do
        If ClsHas(C, K) Or ClsHas(C, K + 32) Then
        Begin
          ClsSet(C, K);
          ClsSet(C, K + 32);
        End;
    ClsNot(C);
    Result := RxNew(rnClass);
    Result^.C := RxAddClass(C);
  End
  Else Result := RxClassNode(C);
End;

Function RxGroupByName(Const Nm : AnsiString) : LongInt;
Var K : LongInt;
Begin
  Result := -1;
  For K := 0 To High(RxProgCur^.Names) Do
    If RxProgCur^.Names[K] = Nm Then
    Begin
      Result := RxProgCur^.NameGrp[K];
      Exit;
    End;
End;

Procedure RxAddName(Const Nm : AnsiString; G : LongInt);
Var N : LongInt;
Begin
  N := Length(RxProgCur^.Names);
  SetLength(RxProgCur^.Names, N + 1);
  SetLength(RxProgCur^.NameGrp, N + 1);
  RxProgCur^.Names[N] := Nm;
  RxProgCur^.NameGrp[N] := G;
End;

{ atome : caractere, classe, groupe, ancre... }
Function RxParseAtom : PRxNode;
Var C : Char; Ch, G, K : LongInt; Cls : TRxClass; Nm : AnsiString; Sv1, Sv2, Sv3, Sv4, On : Boolean;
    N : PRxNode; Neg : Boolean;
Begin
  Result := Nil;
  C := RxPeek;
  Case C Of
    '.' :
      Begin
        Inc(RxPos);
        Result := RxNew(rnAny);
        Result^.CI := RxDotAll;
      End;
    '^' :
      Begin
        Inc(RxPos);
        Result := RxNew(rnBOL);
        Result^.CI := RxMulti;
      End;
    '$' :
      Begin
        Inc(RxPos);
        Result := RxNew(rnEOL);
        Result^.CI := RxMulti;
      End;
    '[' :
      Begin
        Inc(RxPos);
        Result := RxParseClass;
      End;
    '(' :
      Begin
        Inc(RxPos);
        Sv1 := RxICase; Sv2 := RxMulti; Sv3 := RxDotAll; Sv4 := RxExt;
        If RxPeek = '?' Then
        Begin
          Inc(RxPos);
          C := RxPeek;
          If C = ':' Then
          Begin
            Inc(RxPos);
            Result := RxNew(rnGroup);
            Result^.C := -1;
            Result^.Sub := RxParseAlt;
          End
          Else If C = '#' Then
          Begin
            While (Not RxAtEnd) And (RxPeek <> ')') Do Inc(RxPos);
            Result := RxNew(rnEmpty);
          End
          Else If (C = '=') Or (C = '!') Then
          Begin
            Inc(RxPos);
            Result := RxNew(rnLook);
            If C = '=' Then Result^.C := 0 Else Result^.C := 1;
            Result^.Sub := RxParseAlt;
          End
          Else If (C = '<') And (RxPos < Length(RxSrc)) And (RxSrc[RxPos + 1] In ['=', '!']) Then
          Begin
            Inc(RxPos);
            C := RxPeek;
            Inc(RxPos);
            Result := RxNew(rnLook);
            If C = '=' Then Result^.C := 2 Else Result^.C := 3;
            Result^.Sub := RxParseAlt;
          End
          Else If C = '>' Then
          Begin
            Inc(RxPos);
            Result := RxNew(rnAtomic);
            Result^.Sub := RxParseAlt;
          End
          Else If (C = '<') Or (C = 'P') Or (C = '''') Then
          Begin
            { groupe nomme (?<nom>...) (?'nom'...) (?P<nom>...) ; (?P=nom) (?P>nom) }
            If C = 'P' Then
            Begin
              Inc(RxPos);
              If RxPeek = '=' Then
              Begin
                Inc(RxPos);
                Nm := '';
                While (Not RxAtEnd) And (RxPeek <> ')') Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
                Result := RxNew(rnBackref);
                Result^.C := RxGroupByName(Nm);
                Result^.CI := RxICase;
                If RxPeek = ')' Then Inc(RxPos);
                RxICase := Sv1; RxMulti := Sv2; RxDotAll := Sv3; RxExt := Sv4;
                Exit;
              End;
            End;
            Inc(RxPos);
            Nm := '';
            While (Not RxAtEnd) And (RxPeek <> '>') And (RxPeek <> '''') Do
            Begin
              Nm := Nm + RxPeek;
              Inc(RxPos);
            End;
            Inc(RxPos);
            Inc(RxNGroups);
            G := RxNGroups;
            RxAddName(Nm, G);
            Result := RxNew(rnGroup);
            Result^.C := G;
            Result^.Sub := RxParseAlt;
          End
          Else If C = '|' Then
          Begin
            { remise a zero des numeros de branches : traite comme (?:...) }
            Inc(RxPos);
            Result := RxNew(rnGroup);
            Result^.C := -1;
            Result^.Sub := RxParseAlt;
          End
          Else If C In ['0'..'9', 'R', '+', '-'] Then
          Begin
            { (?R) (?1) (?+1) (?-1) : recursion }
            If (C = '-') And (RxPos < Length(RxSrc)) And Not (RxSrc[RxPos + 1] In ['0'..'9']) Then
            Begin
              { (?-i) : modificateurs }
              On := True;
              While (Not RxAtEnd) And (RxPeek <> ')') And (RxPeek <> ':') Do
              Begin
                Case RxPeek Of
                  '-' : On := False;
                  'i' : RxICase := On;
                  'm' : RxMulti := On;
                  's' : RxDotAll := On;
                  'x' : RxExt := On;
                End;
                Inc(RxPos);
              End;
              If RxPeek = ':' Then
              Begin
                Inc(RxPos);
                Result := RxNew(rnGroup);
                Result^.C := -1;
                Result^.Sub := RxParseAlt;
              End
              Else
              Begin
                Inc(RxPos);
                Result := RxNew(rnEmpty);
                Exit;  { les modificateurs restent jusqu'a la fin du groupe englobant }
              End;
            End
            Else
            Begin
              Nm := '';
              While (Not RxAtEnd) And (RxPeek <> ')') Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
              Result := RxNew(rnRecurse);
              If Nm = 'R' Then Result^.C := 0
              Else If (Nm <> '') And (Nm[1] = '+') Then Result^.C := RxNGroups + StrToIntDef0(Copy(Nm, 2, 10))
              Else If (Nm <> '') And (Nm[1] = '-') Then Result^.C := RxNGroups + 1 - StrToIntDef0(Copy(Nm, 2, 10))
              Else Result^.C := StrToIntDef0(Nm);
            End;
          End
          Else If C = '&' Then
          Begin
            Inc(RxPos);
            Nm := '';
            While (Not RxAtEnd) And (RxPeek <> ')') Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
            Result := RxNew(rnRecurse);
            Result^.C := RxGroupByName(Nm);
          End
          Else If C = '(' Then
          Begin
            { (?(1)oui|non) }
            Inc(RxPos);
            Nm := '';
            While (Not RxAtEnd) And (RxPeek <> ')') Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
            Inc(RxPos);
            Result := RxNew(rnCond);
            If (Nm <> '') And (Nm[1] = '<') Then Result^.C := RxGroupByName(Copy(Nm, 2, Length(Nm) - 2))
            Else If (Nm <> '') And (Nm[1] = '''') Then Result^.C := RxGroupByName(Copy(Nm, 2, Length(Nm) - 2))
            Else Result^.C := StrToIntDef0(Nm);
            N := RxParseAlt;
            If (N <> Nil) And (N^.T = rnAlt) And (Length(N^.Kids) = 2) Then
            Begin
              Result^.Sub := N^.Kids[0];
              Result^.Sub2 := N^.Kids[1];
            End
            Else
            Begin
              Result^.Sub := N;
              Result^.Sub2 := RxNew(rnEmpty);
            End;
          End
          Else
          Begin
            { modificateurs (?imsx-imsx) ou (?imsx-imsx:...) ou (?^...) }
            On := True;
            While (Not RxAtEnd) And (RxPeek <> ')') And (RxPeek <> ':') Do
            Begin
              Case RxPeek Of
                '^' : Begin RxICase := False; RxMulti := False; RxDotAll := False; RxExt := False; End;
                '-' : On := False;
                'i' : RxICase := On;
                'm' : RxMulti := On;
                's' : RxDotAll := On;
                'x' : RxExt := On;
                'n' : RxNoCap := On;
              End;
              Inc(RxPos);
            End;
            If RxPeek = ':' Then
            Begin
              Inc(RxPos);
              Result := RxNew(rnGroup);
              Result^.C := -1;
              Result^.Sub := RxParseAlt;
            End
            Else
            Begin
              Inc(RxPos);
              Result := RxNew(rnEmpty);
              Exit;
            End;
          End;
        End
        Else
        Begin
          Result := RxNew(rnGroup);
          If RxNoCap Then Result^.C := -1
          Else
          Begin
            Inc(RxNGroups);
            Result^.C := RxNGroups;
          End;
          Result^.Sub := RxParseAlt;
        End;
        If RxPeek <> ')' Then RxErr := 'Unmatched ( in regex'
        Else Inc(RxPos);
        RxICase := Sv1; RxMulti := Sv2; RxDotAll := Sv3; RxExt := Sv4;
      End;
    '\' :
      Begin
        Inc(RxPos);
        C := RxPeek;
        Case C Of
          'd', 'D', 'w', 'W', 's', 'S', 'h', 'H', 'v', 'V' :
            Begin
              Inc(RxPos);
              FillChar(Cls, SizeOf(Cls), 0);
              ClsEscape(Cls, C);
              Result := RxNew(rnClass);
              Result^.C := RxAddClass(Cls);
            End;
          'N' :
            Begin
              If (RxPos < Length(RxSrc)) And (RxSrc[RxPos + 1] = '{') Then
              Begin
                If RxEscChar(Ch) Then Result := RxCharNode(Ch);
              End
              Else
              Begin
                Inc(RxPos);
                Result := RxNew(rnAny);
                Result^.CI := False;
              End;
            End;
          'p', 'P' :
            Begin
              Neg := C = 'P';
              Inc(RxPos);
              Nm := '';
              If RxPeek = '{' Then
              Begin
                Inc(RxPos);
                While (Not RxAtEnd) And (RxPeek <> '}') Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
                Inc(RxPos);
              End
              Else
              Begin
                Nm := RxPeek;
                Inc(RxPos);
              End;
              FillChar(Cls, SizeOf(Cls), 0);
              ClsProp(Cls, Nm, Neg);
              Result := RxNew(rnClass);
              Result^.C := RxAddClass(Cls);
            End;
          'R' :
            Begin
              { saut de ligne : (?>\r\n|[\n\x0B\f\r]) }
              Inc(RxPos);
              Result := RxNew(rnAtomic);
              Result^.Sub := RxNew(rnAlt);
              SetLength(Result^.Sub^.Kids, 2);
              N := RxNew(rnSeq);
              SetLength(N^.Kids, 2);
              N^.Kids[0] := RxNew(rnChar); N^.Kids[0]^.C := 13;
              N^.Kids[1] := RxNew(rnChar); N^.Kids[1]^.C := 10;
              Result^.Sub^.Kids[0] := N;
              FillChar(Cls, SizeOf(Cls), 0);
              ClsRange(Cls, 10, 13);
              Result^.Sub^.Kids[1] := RxNew(rnClass);
              Result^.Sub^.Kids[1]^.C := RxAddClass(Cls);
            End;
          'X' :
            Begin
              Inc(RxPos);
              Result := RxNew(rnAny);
              Result^.CI := True;
            End;
          'b' : Begin Inc(RxPos); Result := RxNew(rnWordB); If RxPeek = '{' Then Begin While (Not RxAtEnd) And (RxPeek <> '}') Do Inc(RxPos); Inc(RxPos); End; End;
          'B' : Begin Inc(RxPos); Result := RxNew(rnNWordB); End;
          'A' : Begin Inc(RxPos); Result := RxNew(rnSBOL); End;
          'z' : Begin Inc(RxPos); Result := RxNew(rnSEOL); End;
          'Z' : Begin Inc(RxPos); Result := RxNew(rnSEOLNL); End;
          'G' : Begin Inc(RxPos); Result := RxNew(rnGPos); End;
          'K' : Begin Inc(RxPos); Result := RxNew(rnKeep); End;
          '1'..'9' :
            Begin
              G := 0;
              While RxPeek In ['0'..'9'] Do
              Begin
                G := G * 10 + Ord(RxPeek) - 48;
                Inc(RxPos);
              End;
              Result := RxNew(rnBackref);
              Result^.C := G;
              Result^.CI := RxICase;
            End;
          'g', 'k' :
            Begin
              Inc(RxPos);
              Nm := '';
              If RxPeek In ['{', '<', ''''] Then
              Begin
                Inc(RxPos);
                While (Not RxAtEnd) And Not (RxPeek In ['}', '>', '''']) Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
                Inc(RxPos);
              End
              Else
                While RxPeek In ['0'..'9', '-'] Do Begin Nm := Nm + RxPeek; Inc(RxPos); End;
              Result := RxNew(rnBackref);
              Result^.CI := RxICase;
              If (Nm <> '') And (Nm[1] In ['0'..'9']) Then Result^.C := StrToIntDef0(Nm)
              Else If (Nm <> '') And (Nm[1] = '-') Then Result^.C := RxNGroups + 1 - StrToIntDef0(Copy(Nm, 2, 10))
              Else Result^.C := RxGroupByName(Nm);
            End;
          'Q' :
            Begin
              { \Q...\E : litteral }
              Inc(RxPos);
              Result := RxNew(rnSeq);
              K := 0;
              While (Not RxAtEnd) And Not ((RxPeek = '\') And (RxPos < Length(RxSrc)) And (RxSrc[RxPos + 1] = 'E')) Do
              Begin
                SetLength(Result^.Kids, K + 1);
                Result^.Kids[K] := RxCharNode(Ord(RxPeek));
                Inc(K);
                Inc(RxPos);
              End;
              If Not RxAtEnd Then Inc(RxPos, 2);
            End;
          'E' :
            Begin
              Inc(RxPos);
              Result := RxNew(rnEmpty);
            End;
        Else
          If RxEscChar(Ch) Then Result := RxCharNode(Ch)
          Else
          Begin
            Result := RxCharNode(Ord(RxPeek));
            Inc(RxPos);
          End;
        End;
      End;
  Else
    Inc(RxPos);
    Result := RxCharNode(Ord(C));
  End;
End;

{ atome suivi d'un quantificateur eventuel }
Function RxParsePiece : PRxNode;
Var A, R : PRxNode; Mn, Mx, Save : LongInt; C : Char; Ok : Boolean;
Begin
  A := RxParseAtom;
  Result := A;
  While True Do
  Begin
    RxSkipExt;
    C := RxPeek;
    Mn := -1; Mx := -1;
    If C = '*' Then Begin Mn := 0; Mx := RX_INF; Inc(RxPos); End
    Else If C = '+' Then Begin Mn := 1; Mx := RX_INF; Inc(RxPos); End
    Else If C = '?' Then Begin Mn := 0; Mx := 1; Inc(RxPos); End
    Else If C = '{' Then
    Begin
      Save := RxPos;
      Inc(RxPos);
      Ok := False;
      If RxPeek In ['0'..'9'] Then
      Begin
        Mn := 0;
        While RxPeek In ['0'..'9'] Do Begin Mn := Mn * 10 + Ord(RxPeek) - 48; Inc(RxPos); End;
        If RxPeek = '}' Then Begin Mx := Mn; Inc(RxPos); Ok := True; End
        Else If RxPeek = ',' Then
        Begin
          Inc(RxPos);
          If RxPeek = '}' Then Begin Mx := RX_INF; Inc(RxPos); Ok := True; End
          Else If RxPeek In ['0'..'9'] Then
          Begin
            Mx := 0;
            While RxPeek In ['0'..'9'] Do Begin Mx := Mx * 10 + Ord(RxPeek) - 48; Inc(RxPos); End;
            If RxPeek = '}' Then Begin Inc(RxPos); Ok := True; End;
          End;
        End;
      End
      Else If RxPeek = ',' Then
      Begin
        Inc(RxPos);
        Mn := 0;
        If RxPeek In ['0'..'9'] Then
        Begin
          Mx := 0;
          While RxPeek In ['0'..'9'] Do Begin Mx := Mx * 10 + Ord(RxPeek) - 48; Inc(RxPos); End;
          If RxPeek = '}' Then Begin Inc(RxPos); Ok := True; End;
        End;
      End;
      If Not Ok Then
      Begin
        { accolade litterale }
        RxPos := Save;
        Exit;
      End;
    End
    Else Exit;
    R := RxNew(rnRepeat);
    R^.Sub := Result;
    R^.Min := Mn;
    R^.Max := Mx;
    If RxPeek = '?' Then Begin R^.Greedy := False; Inc(RxPos); End
    Else If RxPeek = '+' Then Begin R^.Poss := True; Inc(RxPos); End;
    Result := R;
  End;
End;

Function RxParseSeq : PRxNode;
Var N : LongInt; P : PRxNode;
Begin
  Result := RxNew(rnSeq);
  N := 0;
  While True Do
  Begin
    RxSkipExt;
    If RxAtEnd Or (RxPeek = '|') Or (RxPeek = ')') Then Break;
    P := RxParsePiece;
    If P = Nil Then Break;
    SetLength(Result^.Kids, N + 1);
    Result^.Kids[N] := P;
    Inc(N);
    If RxErr <> '' Then Break;
  End;
End;

Function RxParseAlt : PRxNode;
Var A : PRxNode; N : LongInt;
Begin
  A := RxParseSeq;
  If RxPeek <> '|' Then
  Begin
    Result := A;
    Exit;
  End;
  Result := RxNew(rnAlt);
  SetLength(Result^.Kids, 1);
  Result^.Kids[0] := A;
  N := 1;
  While RxPeek = '|' Do
  Begin
    Inc(RxPos);
    SetLength(Result^.Kids, N + 1);
    Result^.Kids[N] := RxParseSeq;
    Inc(N);
  End;
End;

{ ---- compilation de l'arbre en instructions ---- }

Function RxEmit(Op, X, Y, Z : LongInt) : LongInt;
Var P : PRxProg;
Begin
  P := RxProgCur;
  If P^.NCode >= Length(P^.Code) Then SetLength(P^.Code, P^.NCode * 2 + 32);
  P^.Code[P^.NCode].Op := Op;
  P^.Code[P^.NCode].X := X;
  P^.Code[P^.NCode].Y := Y;
  P^.Code[P^.NCode].Z := Z;
  Result := P^.NCode;
  Inc(P^.NCode);
End;

Function RxNullable(N : PRxNode) : Boolean;
Var K : LongInt;
Begin
  If N = Nil Then Begin Result := True; Exit; End;
  Case N^.T Of
    rnChar, rnAny, rnClass : Result := False;
    rnSeq :
      Begin
        Result := True;
        For K := 0 To High(N^.Kids) Do
          If Not RxNullable(N^.Kids[K]) Then Begin Result := False; Exit; End;
      End;
    rnAlt :
      Begin
        Result := False;
        For K := 0 To High(N^.Kids) Do
          If RxNullable(N^.Kids[K]) Then Begin Result := True; Exit; End;
      End;
    rnGroup, rnAtomic : Result := RxNullable(N^.Sub);
    rnRepeat : Result := (N^.Min = 0) Or RxNullable(N^.Sub);
  Else
    Result := True;
  End;
End;

{ longueur min et max d'un noeud (pour les assertions arriere) }
Procedure RxLen(N : PRxNode; Var Mn, Mx : LongInt);
Var K, A, B : LongInt;
Begin
  Mn := 0; Mx := 0;
  If N = Nil Then Exit;
  Case N^.T Of
    rnChar, rnAny, rnClass : Begin Mn := 1; Mx := 1; End;
    rnSeq :
      For K := 0 To High(N^.Kids) Do
      Begin
        RxLen(N^.Kids[K], A, B);
        Mn := Mn + A;
        If (Mx = RX_INF) Or (B = RX_INF) Then Mx := RX_INF Else Mx := Mx + B;
      End;
    rnAlt :
      For K := 0 To High(N^.Kids) Do
      Begin
        RxLen(N^.Kids[K], A, B);
        If (K = 0) Or (A < Mn) Then Mn := A;
        If B > Mx Then Mx := B;
      End;
    rnGroup, rnAtomic : RxLen(N^.Sub, Mn, Mx);
    rnRepeat :
      Begin
        RxLen(N^.Sub, A, B);
        Mn := A * N^.Min;
        If (N^.Max = RX_INF) Or (B = RX_INF) Then Mx := RX_INF
        Else Mx := B * N^.Max;
      End;
    rnBackref, rnRecurse : Begin Mn := 0; Mx := RX_INF; End;
  End;
End;

Function RxSingle(N : PRxNode) : Boolean;
Begin
  Result := (N <> Nil) And (N^.T In [rnChar, rnAny, rnClass]);
End;

Procedure RxCompile(N : PRxNode);
Var K, L, J, E, Slot, Mn, Mx : LongInt; Fix : TIntArr; Sub : PRxNode;
Begin
  If N = Nil Then Exit;
  Case N^.T Of
    rnChar :
      If N^.CI Then RxEmit(riCharI, N^.C, 0, 0) Else RxEmit(riChar, N^.C, 0, 0);
    rnAny :
      If N^.CI Then RxEmit(riAnyNL, 0, 0, 0) Else RxEmit(riAny, 0, 0, 0);
    rnClass : RxEmit(riClass, N^.C, 0, 0);
    rnSeq :
      For K := 0 To High(N^.Kids) Do RxCompile(N^.Kids[K]);
    rnAlt :
      Begin
        SetLength(Fix, Length(N^.Kids));
        For K := 0 To High(N^.Kids) Do
        Begin
          If K < High(N^.Kids) Then
          Begin
            L := RxEmit(riSplit, 0, 0, 0);
            RxProgCur^.Code[L].X := RxProgCur^.NCode;
            RxCompile(N^.Kids[K]);
            Fix[K] := RxEmit(riJmp, 0, 0, 0);
            RxProgCur^.Code[L].Y := RxProgCur^.NCode;
          End
          Else
          Begin
            RxCompile(N^.Kids[K]);
            Fix[K] := -1;
          End;
        End;
        For K := 0 To High(Fix) Do
          If Fix[K] >= 0 Then RxProgCur^.Code[Fix[K]].X := RxProgCur^.NCode;
      End;
    rnGroup :
      If N^.C >= 0 Then
      Begin
        If N^.C < Length(RxProgCur^.GroupStart) Then RxProgCur^.GroupStart[N^.C] := RxProgCur^.NCode;
        RxEmit(riSave, 2 * N^.C, 0, 0);
        RxCompile(N^.Sub);
        RxEmit(riSave, 2 * N^.C + 1, 0, 0);
      End
      Else RxCompile(N^.Sub);
    rnRepeat :
      Begin
        Sub := N^.Sub;
        If N^.Poss Then
        Begin
          { possessif : (?>X*) }
          L := RxEmit(riAtomic, 0, 0, 0);
          N^.Poss := False;
          RxCompile(N);
          N^.Poss := True;
          RxEmit(riSucceed, 0, 0, 0);
          RxProgCur^.Code[L].X := RxProgCur^.NCode;
          Exit;
        End;
        If RxSingle(Sub) Then
        Begin
          J := RxEmit(riRepeat, N^.Min, N^.Max, Ord(N^.Greedy));
          RxCompile(Sub);
          Exit;
        End;
        Mn := N^.Min;
        For K := 1 To Mn Do RxCompile(Sub);
        If N^.Max = RX_INF Then
        Begin
          If RxNullable(Sub) Then
          Begin
            Slot := RxProgCur^.NSlots;
            Inc(RxProgCur^.NSlots);
          End
          Else Slot := -1;
          L := RxEmit(riSplit, 0, 0, 0);
          J := RxProgCur^.NCode;
          If Slot >= 0 Then RxEmit(riMarkPos, Slot, 0, 0);
          RxCompile(Sub);
          If Slot >= 0 Then RxEmit(riChkProg, Slot, 0, 0);
          RxEmit(riJmp, L, 0, 0);
          E := RxProgCur^.NCode;
          If N^.Greedy Then
          Begin
            RxProgCur^.Code[L].X := J;
            RxProgCur^.Code[L].Y := E;
          End
          Else
          Begin
            RxProgCur^.Code[L].X := E;
            RxProgCur^.Code[L].Y := J;
          End;
        End
        Else
        Begin
          Mx := N^.Max - Mn;
          SetLength(Fix, Mx);
          For K := 0 To Mx - 1 Do
          Begin
            Fix[K] := RxEmit(riSplit, 0, 0, 0);
            J := RxProgCur^.NCode;
            If N^.Greedy Then RxProgCur^.Code[Fix[K]].X := J
            Else RxProgCur^.Code[Fix[K]].Y := J;
            RxCompile(Sub);
            If RxProgCur^.NCode > 200000 Then
            Begin
              RxErr := 'Quantifier too large';
              Exit;
            End;
          End;
          E := RxProgCur^.NCode;
          For K := 0 To Mx - 1 Do
            If N^.Greedy Then RxProgCur^.Code[Fix[K]].Y := E
            Else RxProgCur^.Code[Fix[K]].X := E;
        End;
      End;
    rnBOL : If N^.CI Then RxEmit(riMBOL, 0, 0, 0) Else RxEmit(riBOL, 0, 0, 0);
    rnEOL : If N^.CI Then RxEmit(riMEOL, 0, 0, 0) Else RxEmit(riEOL, 0, 0, 0);
    rnSBOL : RxEmit(riSBOL, 0, 0, 0);
    rnSEOL : RxEmit(riSEOL, 0, 0, 0);
    rnSEOLNL : RxEmit(riSEOLNL, 0, 0, 0);
    rnWordB : RxEmit(riWordB, 0, 0, 0);
    rnNWordB : RxEmit(riNWordB, 0, 0, 0);
    rnGPos : RxEmit(riGPos, 0, 0, 0);
    rnKeep : RxEmit(riKeep, 0, 0, 0);
    rnFail : RxEmit(riFail, 0, 0, 0);
    rnEmpty : ;
    rnBackref : RxEmit(riBackref, N^.C, Ord(N^.CI), 0);
    rnLook :
      Begin
        RxLen(N^.Sub, Mn, Mx);
        L := RxEmit(riLook, 0, N^.C, Mn);
        RxCompile(N^.Sub);
        If N^.C >= 2 Then RxEmit(riSucceedAt, 0, 0, 0) Else RxEmit(riSucceed, 0, 0, 0);
        RxProgCur^.Code[L].X := RxProgCur^.NCode;
        { longueur maximale (assertion arriere) dans un mot a part }
        RxEmit(riJmp, RxProgCur^.NCode + 1, Mx, 0);
      End;
    rnAtomic :
      Begin
        L := RxEmit(riAtomic, 0, 0, 0);
        RxCompile(N^.Sub);
        RxEmit(riSucceed, 0, 0, 0);
        RxProgCur^.Code[L].X := RxProgCur^.NCode;
      End;
    rnCond :
      Begin
        L := RxEmit(riCond, N^.C, 0, 0);
        RxCompile(N^.Sub);
        J := RxEmit(riJmp, 0, 0, 0);
        RxProgCur^.Code[L].Y := RxProgCur^.NCode;
        RxCompile(N^.Sub2);
        RxProgCur^.Code[J].X := RxProgCur^.NCode;
      End;
    rnRecurse : RxEmit(riRecurse, N^.C, 0, 0);
  End;
End;

{ ensemble des premiers caracteres possibles (False : n'importe lequel) }
Function RxFirst(N : PRxNode; Var C : TRxClass) : Boolean;
Var K : LongInt; D : TRxClass;
Begin
  Result := False;
  If N = Nil Then Exit;
  Case N^.T Of
    rnChar :
      Begin
        ClsSet(C, N^.C);
        If N^.CI Then ClsSet(C, Ord(UpperCh(Chr(N^.C))));
        Result := True;
      End;
    rnClass :
      Begin
        ClsOr(C, RxProgCur^.Classes[N^.C]);
        Result := True;
      End;
    rnSeq :
      Begin
        For K := 0 To High(N^.Kids) Do
        Begin
          If N^.Kids[K]^.T In [rnBOL, rnSBOL, rnWordB, rnNWordB, rnGPos, rnEmpty] Then Continue;
          If (N^.Kids[K]^.T = rnLook) Then Continue;
          Result := RxFirst(N^.Kids[K], C);
          If Not Result Then Exit;
          If RxNullable(N^.Kids[K]) Then Continue;
          Exit;
        End;
        Result := False;
      End;
    rnAlt :
      Begin
        For K := 0 To High(N^.Kids) Do
        Begin
          FillChar(D, SizeOf(D), 0);
          If Not RxFirst(N^.Kids[K], D) Then Exit;
          If RxNullable(N^.Kids[K]) Then Exit;
          ClsOr(C, D);
        End;
        Result := True;
      End;
    rnGroup, rnAtomic : Result := RxFirst(N^.Sub, C) And Not RxNullable(N^.Sub);
    rnRepeat : Result := (N^.Min > 0) And RxFirst(N^.Sub, C);
  End;
End;

Function RxAnchored(N : PRxNode) : LongInt;
Begin
  Result := 0;
  If N = Nil Then Exit;
  If (N^.T = rnSeq) And (Length(N^.Kids) > 0) Then Result := RxAnchored(N^.Kids[0])
  Else If (N^.T = rnGroup) Then Result := RxAnchored(N^.Sub)
  Else If (N^.T = rnSBOL) Or ((N^.T = rnBOL) And Not N^.CI) Then Result := 1
  Else If N^.T = rnGPos Then Result := 2;
End;

{ compile Pat avec les modificateurs Flags (i m s x n) ; Err non vide en cas
  d'erreur }
Function RxCompilePat(Const Pat, Flags : AnsiString) : PRxProg;
Var Root : PRxNode; K : LongInt;
Begin
  New(Result);
  FillChar(Result^, SizeOf(TRxProg), 0);
  Result^.Pat := Pat;
  Result^.Flags := Flags;
  RxProgCur := Result;
  RxSrc := Pat;
  RxPos := 1;
  RxErr := '';
  RxNGroups := 0;
  RxICase := Pos('i', Flags) > 0;
  RxMulti := Pos('m', Flags) > 0;
  RxDotAll := Pos('s', Flags) > 0;
  RxExt := Pos('x', Flags) > 0;
  RxNoCap := Pos('n', Flags) > 0;
  { nombre de groupes pour GroupStart : compte grossier des parentheses }
  K := 0;
  For RxPos := 1 To Length(Pat) Do If Pat[RxPos] = '(' Then Inc(K);
  SetLength(Result^.GroupStart, K + 1);
  RxPos := 1;
  Root := RxParseAlt;
  If (RxErr = '') And Not RxAtEnd Then
  Begin
    If RxPeek = ')' Then RxErr := 'Unmatched ) in regex'
    Else RxErr := 'Syntax error in regex';
  End;
  Result^.NGroups := RxNGroups;
  If RxErr = '' Then
  Begin
    Result^.GroupStart[0] := 0;
    RxEmit(riSave, 0, 0, 0);
    RxCompile(Root);
    RxEmit(riSave, 1, 0, 0);
    RxEmit(riMatch, 0, 0, 0);
    Result^.Anchor := RxAnchored(Root);
    FillChar(Result^.FirstSet, SizeOf(TRxClass), 0);
    Result^.HasFirst := RxFirst(Root, Result^.FirstSet) And Not RxNullable(Root);
  End;
  Result^.Err := RxErr;
  Result^.ErrPos := RxPos;
  If Result^.ErrPos > Length(Pat) + 1 Then Result^.ErrPos := Length(Pat) + 1;
  RxFreeNodes;
End;

Procedure RxFree(P : PRxProg);
Begin
  If P = Nil Then Exit;
  SetLength(P^.Code, 0);
  SetLength(P^.Classes, 0);
  SetLength(P^.Names, 0);
  SetLength(P^.NameGrp, 0);
  SetLength(P^.GroupStart, 0);
  P^.Err := ''; P^.Pat := ''; P^.Flags := '';
  Dispose(P);
End;

{ ---- execution ---- }

Const
  btBranch = 1;
  btCap = 2;
  btRepG = 3;
  btRepL = 4;
  btSlot = 5;
  btBarrier = 6;
  btRecRet = 7;

Type
  TRxBT = Record
    Kind, Pc, Pos, A, B : LongInt;
  End;

Var
  RxBT : Array Of TRxBT;
  RxBTN : LongInt;
  RxCaps : TIntArr;
  RxSlots : TIntArr;
  RxS : AnsiString;
  RxLenS : LongInt;
  RxGPos : LongInt;
  RxNotEmptyAt : LongInt;
  RxStartAt : LongInt;
  RxKeepPos : LongInt;
  RxSteps : LongInt;
  RxRecStack : TIntArr;
  RxRecN : LongInt;
  RxTargets : TIntArr;
  RxTargN : LongInt;

Procedure BTPush(Kind, Pc, Pos, A, B : LongInt);
Begin
  If RxBTN >= Length(RxBT) Then SetLength(RxBT, RxBTN * 2 + 256);
  RxBT[RxBTN].Kind := Kind;
  RxBT[RxBTN].Pc := Pc;
  RxBT[RxBTN].Pos := Pos;
  RxBT[RxBTN].A := A;
  RxBT[RxBTN].B := B;
  Inc(RxBTN);
End;

{ un caractere a la position Pos (0..) satisfait-il l'instruction I ? }
Function RxOne(P : PRxProg; Const I : TRxInst; Pos : LongInt) : Boolean;
Var C : Char;
Begin
  Result := False;
  If Pos >= RxLenS Then Exit;
  C := RxS[Pos + 1];
  Case I.Op Of
    riChar : Result := Ord(C) = I.X;
    riCharI : Result := Ord(LowerCh(C)) = I.X;
    riAny : Result := C <> #10;
    riAnyNL : Result := True;
    riClass : Result := ClsHas(P^.Classes[I.X], Ord(C));
  End;
End;

Function RxRun(P : PRxProg; Pc0, Pos0, Base : LongInt; Var EndPos : LongInt) : Boolean;
Var Pc, Pos, K, N, Mn, Mx, A, B, L, St, Save, BaseN, Tgt : LongInt; Ok, Matched : Boolean; C : Char;
Label Fail;
Begin
  Pc := Pc0;
  Pos := Pos0;
  Result := False;
  While True Do
  Begin
    Inc(RxSteps);
    Case P^.Code[Pc].Op Of
      riChar :
        Begin
          If (Pos < RxLenS) And (Ord(RxS[Pos + 1]) = P^.Code[Pc].X) Then
          Begin
            Inc(Pos); Inc(Pc);
          End
          Else Goto Fail;
        End;
      riCharI :
        Begin
          If (Pos < RxLenS) And (Ord(LowerCh(RxS[Pos + 1])) = P^.Code[Pc].X) Then
          Begin
            Inc(Pos); Inc(Pc);
          End
          Else Goto Fail;
        End;
      riAny :
        Begin
          If (Pos < RxLenS) And (RxS[Pos + 1] <> #10) Then
          Begin
            Inc(Pos); Inc(Pc);
          End
          Else Goto Fail;
        End;
      riAnyNL :
        Begin
          If Pos < RxLenS Then Begin Inc(Pos); Inc(Pc); End Else Goto Fail;
        End;
      riClass :
        Begin
          If (Pos < RxLenS) And ClsHas(P^.Classes[P^.Code[Pc].X], Ord(RxS[Pos + 1])) Then
          Begin
            Inc(Pos); Inc(Pc);
          End
          Else Goto Fail;
        End;
      riBOL : If Pos = 0 Then Inc(Pc) Else Goto Fail;
      riMBOL : If (Pos = 0) Or (RxS[Pos] = #10) Then Inc(Pc) Else Goto Fail;
      riEOL :
        If (Pos = RxLenS) Or ((Pos = RxLenS - 1) And (RxS[Pos + 1] = #10)) Then Inc(Pc) Else Goto Fail;
      riMEOL :
        If (Pos = RxLenS) Or (RxS[Pos + 1] = #10) Then Inc(Pc) Else Goto Fail;
      riSBOL : If Pos = 0 Then Inc(Pc) Else Goto Fail;
      riSEOL : If Pos = RxLenS Then Inc(Pc) Else Goto Fail;
      riSEOLNL :
        If (Pos = RxLenS) Or ((Pos = RxLenS - 1) And (RxS[Pos + 1] = #10)) Then Inc(Pc) Else Goto Fail;
      riWordB, riNWordB :
        Begin
          Ok := ((Pos > 0) And IsWordCh(RxS[Pos])) <> ((Pos < RxLenS) And IsWordCh(RxS[Pos + 1]));
          If Ok = (P^.Code[Pc].Op = riWordB) Then Inc(Pc) Else Goto Fail;
        End;
      riGPos : If Pos = RxGPos Then Inc(Pc) Else Goto Fail;
      riKeep :
        Begin
          BTPush(btCap, 0, 0, 0, RxCaps[0]);
          RxCaps[0] := Pos;
          Inc(Pc);
        End;
      riSplit :
        Begin
          BTPush(btBranch, P^.Code[Pc].Y, Pos, 0, 0);
          Pc := P^.Code[Pc].X;
        End;
      riJmp : Pc := P^.Code[Pc].X;
      riSave :
        Begin
          K := P^.Code[Pc].X;
          BTPush(btCap, 0, 0, K, RxCaps[K]);
          RxCaps[K] := Pos;
          Inc(Pc);
        End;
      riMarkPos :
        Begin
          K := P^.Code[Pc].X;
          BTPush(btSlot, 0, 0, K, RxSlots[K]);
          RxSlots[K] := Pos;
          Inc(Pc);
        End;
      riChkProg :
        If RxSlots[P^.Code[Pc].X] = Pos Then Goto Fail Else Inc(Pc);
      riFail : Goto Fail;
      riBackref :
        Begin
          K := P^.Code[Pc].X;
          If (K < 0) Or (2 * K + 1 >= Length(RxCaps)) Or (RxCaps[2 * K] < 0) Or (RxCaps[2 * K + 1] < 0) Then
          Begin
            { groupe non pris : correspond a la chaine vide (comme Perl, echec) }
            Goto Fail;
          End;
          A := RxCaps[2 * K]; B := RxCaps[2 * K + 1];
          L := B - A;
          If Pos + L > RxLenS Then Goto Fail;
          Ok := True;
          If P^.Code[Pc].Y <> 0 Then
          Begin
            For N := 1 To L Do
              If LowerCh(RxS[A + N]) <> LowerCh(RxS[Pos + N]) Then Begin Ok := False; Break; End;
          End
          Else
            For N := 1 To L Do
              If RxS[A + N] <> RxS[Pos + N] Then Begin Ok := False; Break; End;
          If Not Ok Then Goto Fail;
          Pos := Pos + L;
          Inc(Pc);
        End;
      riCond :
        Begin
          K := P^.Code[Pc].X;
          If (2 * K + 1 < Length(RxCaps)) And (RxCaps[2 * K + 1] >= 0) Then Inc(Pc)
          Else Pc := P^.Code[Pc].Y;
        End;
      riRepeat :
        Begin
          Mn := P^.Code[Pc].X;
          Mx := P^.Code[Pc].Y;
          St := Pos;
          If P^.Code[Pc].Z <> 0 Then
          Begin
            { gourmand : prendre le plus possible }
            N := 0;
            While (N < Mx) And RxOne(P, P^.Code[Pc + 1], Pos) Do
            Begin
              Inc(N); Inc(Pos);
            End;
            If N < Mn Then Goto Fail;
            If N > Mn Then BTPush(btRepG, Pc, St, N, 0);
            Pc := Pc + 2;
          End
          Else
          Begin
            N := 0;
            While (N < Mn) And RxOne(P, P^.Code[Pc + 1], Pos) Do
            Begin
              Inc(N); Inc(Pos);
            End;
            If N < Mn Then Goto Fail;
            If N < Mx Then BTPush(btRepL, Pc, St, N, 0);
            Pc := Pc + 2;
          End;
        End;
      riLook :
        Begin
          { sous-programme : Pc+1 .. ; reprise a Code[Pc].X + 1 }
          BaseN := RxBTN;
          BTPush(btBarrier, 0, 0, 0, 0);
          K := P^.Code[Pc].Y;
          Matched := False;
          If K < 2 Then Matched := RxRun(P, Pc + 1, Pos, RxBTN, A)
          Else
          Begin
            { assertion arriere : essayer les debuts possibles }
            Mn := P^.Code[Pc].Z;
            Mx := P^.Code[P^.Code[Pc].X].Y;
            If RxTargN >= Length(RxTargets) Then SetLength(RxTargets, RxTargN + 16);
            RxTargets[RxTargN] := Pos;
            Inc(RxTargN);
            St := Pos - Mn;
            While (St >= 0) And ((Mx = RX_INF) Or (Pos - St <= Mx)) Do
            Begin
              If RxRun(P, Pc + 1, St, RxBTN, A) Then
              Begin
                Matched := True;
                Break;
              End;
              Dec(St);
            End;
            Dec(RxTargN);
          End;
          If (K = 0) Or (K = 2) Then
          Begin
            If Not Matched Then
            Begin
              { defaire jusqu'a la barriere }
              While RxBTN > BaseN Do
              Begin
                Dec(RxBTN);
                If RxBT[RxBTN].Kind = btCap Then RxCaps[RxBT[RxBTN].A] := RxBT[RxBTN].B
                Else If RxBT[RxBTN].Kind = btSlot Then RxSlots[RxBT[RxBTN].A] := RxBT[RxBTN].B;
              End;
              Goto Fail;
            End;
            { garder les captures, retirer les choix }
            N := BaseN;
            For L := BaseN To RxBTN - 1 Do
              If (RxBT[L].Kind = btCap) Or (RxBT[L].Kind = btSlot) Then
              Begin
                RxBT[N] := RxBT[L];
                Inc(N);
              End;
            RxBTN := N;
          End
          Else
          Begin
            While RxBTN > BaseN Do
            Begin
              Dec(RxBTN);
              If RxBT[RxBTN].Kind = btCap Then RxCaps[RxBT[RxBTN].A] := RxBT[RxBTN].B
              Else If RxBT[RxBTN].Kind = btSlot Then RxSlots[RxBT[RxBTN].A] := RxBT[RxBTN].B;
            End;
            If Matched Then Goto Fail;
          End;
          Pc := P^.Code[Pc].X + 1;
        End;
      riAtomic :
        Begin
          BaseN := RxBTN;
          BTPush(btBarrier, 0, 0, 0, 0);
          If Not RxRun(P, Pc + 1, Pos, RxBTN, A) Then
          Begin
            While RxBTN > BaseN Do
            Begin
              Dec(RxBTN);
              If RxBT[RxBTN].Kind = btCap Then RxCaps[RxBT[RxBTN].A] := RxBT[RxBTN].B
              Else If RxBT[RxBTN].Kind = btSlot Then RxSlots[RxBT[RxBTN].A] := RxBT[RxBTN].B;
            End;
            Goto Fail;
          End;
          N := BaseN;
          For L := BaseN To RxBTN - 1 Do
            If (RxBT[L].Kind = btCap) Or (RxBT[L].Kind = btSlot) Then
            Begin
              RxBT[N] := RxBT[L];
              Inc(N);
            End;
          RxBTN := N;
          Pos := A;
          Pc := P^.Code[Pc].X;
        End;
      riRecurse :
        Begin
          K := P^.Code[Pc].X;
          If (K < 0) Or (K >= Length(P^.GroupStart)) Or (RxRecN > 200) Then Goto Fail;
          { appel : retour a Pc+1 empile ; la fin du groupe se reconnait a
            l'instruction SAVE 2K+1 (ou MATCH pour K = 0) }
          If RxRecN >= Length(RxRecStack) Then SetLength(RxRecStack, RxRecN * 2 + 16);
          BaseN := RxBTN;
          BTPush(btBarrier, 0, 0, 0, 0);
          RxRecStack[RxRecN] := K;
          Inc(RxRecN);
          Save := Length(RxCaps);
          Ok := RxRun(P, P^.GroupStart[K] + Ord(K > 0), Pos, RxBTN, A);
          Dec(RxRecN);
          { les captures faites dans la recursion ne restent pas }
          While RxBTN > BaseN Do
          Begin
            Dec(RxBTN);
            If RxBT[RxBTN].Kind = btCap Then RxCaps[RxBT[RxBTN].A] := RxBT[RxBTN].B
            Else If RxBT[RxBTN].Kind = btSlot Then RxSlots[RxBT[RxBTN].A] := RxBT[RxBTN].B;
          End;
          If Not Ok Then Goto Fail;
          Pos := A;
          Inc(Pc);
          If Save = 0 Then ;
        End;
      riSucceed :
        Begin
          EndPos := Pos;
          Result := True;
          Exit;
        End;
      riSucceedAt :
        Begin
          If (RxTargN > 0) And (Pos = RxTargets[RxTargN - 1]) Then
          Begin
            EndPos := Pos;
            Result := True;
            Exit;
          End;
          Goto Fail;
        End;
      riMatch :
        Begin
          If (RxNotEmptyAt >= 0) And (Pos = RxStartAt) And (RxStartAt = RxNotEmptyAt) Then Goto Fail;
          EndPos := Pos;
          Result := True;
          Exit;
        End;
    End;
    { fin d'un groupe appele par recursion : SAVE 2K+1 }
    If (RxRecN > 0) And (P^.Code[Pc].Op = riSave) And (P^.Code[Pc].X = 2 * RxRecStack[RxRecN - 1] + 1) And (RxRecStack[RxRecN - 1] > 0) Then
    Begin
      EndPos := Pos;
      Result := True;
      Exit;
    End;
    If (RxRecN > 0) And (RxRecStack[RxRecN - 1] = 0) And (P^.Code[Pc].Op = riSave) And (P^.Code[Pc].X = 1) Then
    Begin
      EndPos := Pos;
      Result := True;
      Exit;
    End;
    Continue;
  Fail:
    While True Do
    Begin
      If RxBTN <= Base Then Exit;
      Dec(RxBTN);
      Case RxBT[RxBTN].Kind Of
        btCap : RxCaps[RxBT[RxBTN].A] := RxBT[RxBTN].B;
        btSlot : RxSlots[RxBT[RxBTN].A] := RxBT[RxBTN].B;
        btBranch :
          Begin
            Pc := RxBT[RxBTN].Pc;
            Pos := RxBT[RxBTN].Pos;
            Break;
          End;
        btRepG :
          Begin
            Pc := RxBT[RxBTN].Pc;
            N := RxBT[RxBTN].A - 1;
            St := RxBT[RxBTN].Pos;
            If N > P^.Code[Pc].X Then
            Begin
              RxBT[RxBTN].A := N;
              Inc(RxBTN);
            End;
            Pos := St + N;
            Pc := Pc + 2;
            Break;
          End;
        btRepL :
          Begin
            Pc := RxBT[RxBTN].Pc;
            N := RxBT[RxBTN].A;
            St := RxBT[RxBTN].Pos;
            If RxOne(P, P^.Code[Pc + 1], St + N) Then
            Begin
              Inc(N);
              If N < P^.Code[Pc].Y Then
              Begin
                RxBT[RxBTN].A := N;
                Inc(RxBTN);
              End;
              Pos := St + N;
              Pc := Pc + 2;
              Break;
            End;
          End;
        btBarrier :
          Begin
            Inc(RxBTN);
            Exit;
          End;
      End;
    End;
  End;
  If C = #0 Then ;
  If Tgt = 0 Then ;
End;

{ cherche une correspondance a partir de Start (0..) ; Caps recoit les
  positions (debut, fin) de chaque groupe, -1 si non pris }
Function RxExec(P : PRxProg; Const S : AnsiString; Start, GPos, NotEmptyAt : LongInt; Var Caps : TIntArr) : Boolean;
Var K, EndP, N, Lim : LongInt; C : Char;
Begin
  Result := False;
  If (P = Nil) Or (P^.Err <> '') Then Exit;
  RxS := S;
  RxLenS := Length(S);
  RxGPos := GPos;
  RxNotEmptyAt := NotEmptyAt;
  N := 2 * (P^.NGroups + 1);
  SetLength(RxCaps, N);
  SetLength(RxSlots, P^.NSlots + 1);
  RxRecN := 0;
  RxTargN := 0;
  If Start < 0 Then Start := 0;
  If Start > RxLenS Then
  Begin
    RxS := '';
    Exit;
  End;
  If P^.Anchor = 1 Then Lim := 0
  Else If P^.Anchor = 2 Then
  Begin
    Start := GPos;
    Lim := GPos;
    If Start > RxLenS Then Begin RxS := ''; Exit; End;
  End
  Else Lim := RxLenS;
  If (P^.Anchor = 1) And (Start > 0) Then
  Begin
    RxS := '';
    Exit;
  End;
  K := Start;
  While K <= Lim Do
  Begin
    If P^.HasFirst Then
    Begin
      While (K < RxLenS) And Not ClsHas(P^.FirstSet, Ord(RxS[K + 1])) Do Inc(K);
      If K >= RxLenS Then Break;
    End;
    For EndP := 0 To N - 1 Do RxCaps[EndP] := -1;
    RxBTN := 0;
    RxStartAt := K;
    If RxRun(P, 0, K, 0, EndP) Then
    Begin
      SetLength(Caps, N);
      For EndP := 0 To N - 1 Do Caps[EndP] := RxCaps[EndP];
      Result := True;
      RxS := '';
      Exit;
    End;
    Inc(K);
  End;
  RxS := '';
  If C = #0 Then ;
End;

{ ==================================================================== }
{ Partie 5 - Analyse lexicale                                          }
{ ==================================================================== }

{ Le lexeur de Perl depend du contexte : '/' est une division apres un
  terme et le debut d'une expression reguliere ailleurs ; de meme '<'
  (inferieur ou <FH>), '%' (modulo ou hachage), '&', '*', '-e'...
  L'analyseur demande donc chaque jeton en precisant s'il attend un
  terme (PeekT) ou un operateur (PeekO) ; un jeton lu dans un mode puis
  redemande dans l'autre est relu a la meme position. }

Const
  tkEOF = 0; tkNum = 1; tkStr = 2; tkVar = 3; tkIdent = 4; tkOp = 5;
  tkMatch = 6; tkSubst = 7; tkTrans = 8; tkQr = 9; tkQw = 10;
  tkHeredoc = 11; tkReadLine = 12; tkFileTest = 13; tkSigil = 14;

Type
  TTok = Record
    T : LongInt;
    S, S2, S3 : AnsiString;
    Interp : Boolean;
    Delim : Char;
    NV : TValue;
    Pos, EndPos : LongInt;
    HdNL, HdSkip : LongInt;
    SpaceBefore : Boolean;
  End;

  TSrcFile = Record
    Name : AnsiString;
    Src : AnsiString;
    LineStart : TIntArr;
    NLines : LongInt;
    LineOfs : LongInt;
  End;

Var
  SrcFiles : Array Of TSrcFile;
  NSrcFiles : LongInt;

  LxSrc : AnsiString;
  LxPos : LongInt;
  LxFile : LongInt;
  LxHdNL, LxHdSkip : LongInt;   { saut des corps de here-docs a la fin de la ligne }
  LxDataPos : LongInt;          { debut des donnees apres __END__ / __DATA__ }
  LxErr : AnsiString;
  LxBase : LongInt;             { decalage de LxSrc dans le fichier (interpolation) }

  Tok : TTok;
  TokValid : Boolean;
  TokTerm : Boolean;

Function AddSrcFile(Const Name, Src : AnsiString) : LongInt;
Var K, N : LongInt;
Begin
  If NSrcFiles >= Length(SrcFiles) Then SetLength(SrcFiles, NSrcFiles * 2 + 8);
  SrcFiles[NSrcFiles].Name := Name;
  SrcFiles[NSrcFiles].Src := Src;
  SrcFiles[NSrcFiles].LineOfs := 0;
  N := 1;
  For K := 1 To Length(Src) Do If Src[K] = #10 Then Inc(N);
  SetLength(SrcFiles[NSrcFiles].LineStart, N + 1);
  SrcFiles[NSrcFiles].LineStart[0] := 1;
  N := 1;
  For K := 1 To Length(Src) Do
    If Src[K] = #10 Then
    Begin
      SrcFiles[NSrcFiles].LineStart[N] := K + 1;
      Inc(N);
    End;
  SrcFiles[NSrcFiles].NLines := N;
  Result := NSrcFiles;
  Inc(NSrcFiles);
End;

{ numero de ligne d'une position du fichier F }
Function LineOf(F, P : LongInt) : LongInt;
Var Lo, Hi, Mid : LongInt;
Begin
  If (F < 0) Or (F >= NSrcFiles) Then Begin Result := 0; Exit; End;
  Lo := 0;
  Hi := SrcFiles[F].NLines - 1;
  While Lo < Hi Do
  Begin
    Mid := (Lo + Hi + 1) Div 2;
    If SrcFiles[F].LineStart[Mid] <= P Then Lo := Mid Else Hi := Mid - 1;
  End;
  Result := Lo + 1 + SrcFiles[F].LineOfs;
End;

Function CurLine : LongInt;
Begin
  If TokValid Then Result := LineOf(LxFile, Tok.Pos + LxBase)
  Else Result := LineOf(LxFile, LxPos + LxBase);
End;

Function IsIdStart(C : Char) : Boolean;
Begin
  Result := C In ['A'..'Z', 'a'..'z', '_'];
End;

Function IsIdChar(C : Char) : Boolean;
Begin
  Result := C In ['A'..'Z', 'a'..'z', '_', '0'..'9'];
End;

Function LxCh(P : LongInt) : Char;
Begin
  If (P >= 1) And (P <= Length(LxSrc)) Then Result := LxSrc[P] Else Result := #0;
End;

{ saute blancs, commentaires et POD ; rend True si un blanc a ete saute }
Function LxSkipWS : Boolean;
Var C : Char; K : LongInt;
Begin
  Result := False;
  While LxPos <= Length(LxSrc) Do
  Begin
    C := LxSrc[LxPos];
    If C = #10 Then
    Begin
      Result := True;
      If (LxHdSkip > 0) And (LxPos = LxHdNL) Then
      Begin
        LxPos := LxHdSkip;
        LxHdSkip := 0;
        LxHdNL := 0;
      End
      Else Inc(LxPos);
      { POD : ligne qui commence par =mot }
      If (LxCh(LxPos) = '=') And IsIdStart(LxCh(LxPos + 1)) Then
      Begin
        While LxPos <= Length(LxSrc) Do
        Begin
          If (LxSrc[LxPos] = '=') And ((LxPos = 1) Or (LxSrc[LxPos - 1] = #10)) And
             (Copy(LxSrc, LxPos, 4) = '=cut') And Not IsIdChar(LxCh(LxPos + 4)) Then
          Begin
            While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] <> #10) Do Inc(LxPos);
            Break;
          End;
          Inc(LxPos);
        End;
      End;
    End
    Else If C In [' ', #9, #13, #12, #11] Then
    Begin
      Inc(LxPos);
      Result := True;
    End
    Else If C = '#' Then
    Begin
      While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] <> #10) Do Inc(LxPos);
      Result := True;
    End
    Else If (C = '=') And (LxPos = 1) And IsIdStart(LxCh(2)) And (LxBase = 0) Then
    Begin
      { POD en tete de fichier }
      K := LxPos;
      While LxPos <= Length(LxSrc) Do
      Begin
        If (LxSrc[LxPos] = '=') And ((LxPos = 1) Or (LxSrc[LxPos - 1] = #10)) And
           (Copy(LxSrc, LxPos, 4) = '=cut') And Not IsIdChar(LxCh(LxPos + 4)) Then
        Begin
          While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] <> #10) Do Inc(LxPos);
          Break;
        End;
        Inc(LxPos);
      End;
      If K = 0 Then ;
    End
    Else Break;
  End;
End;

Function ClosingDelim(C : Char) : Char;
Begin
  Case C Of
    '(' : Result := ')';
    '[' : Result := ']';
    '{' : Result := '}';
    '<' : Result := '>';
  Else
    Result := C;
  End;
End;

{ lit une chaine delimitee ; LxPos est sur le delimiteur ouvrant ; rend le
  contenu brut (les echappements restent, sauf \delim pour les
  delimiteurs non parentheses... on les garde aussi, l'interpolation
  s'en charge) }
Function LxDelimited(Var Ok : Boolean) : AnsiString;
Var Open, Close : Char; Depth, Start : LongInt;
Begin
  Ok := True;
  Open := LxSrc[LxPos];
  Close := ClosingDelim(Open);
  Inc(LxPos);
  Start := LxPos;
  Depth := 1;
  While LxPos <= Length(LxSrc) Do
  Begin
    If (LxSrc[LxPos] = '\') And (LxPos < Length(LxSrc)) Then
    Begin
      Inc(LxPos, 2);
      Continue;
    End;
    If (Open <> Close) And (LxSrc[LxPos] = Open) Then Inc(Depth)
    Else If LxSrc[LxPos] = Close Then
    Begin
      Dec(Depth);
      If Depth = 0 Then
      Begin
        Result := Copy(LxSrc, Start, LxPos - Start);
        Inc(LxPos);
        Exit;
      End;
    End;
    Inc(LxPos);
  End;
  Ok := False;
  Result := Copy(LxSrc, Start, LxPos - Start);
End;

{ retire les \delim d'une chaine q() / qw() (\\ -> \ seulement pour q) }
Function UnescapeSingle(Const S : AnsiString; Delim : Char) : AnsiString;
Var K : LongInt; Cl : Char;
Begin
  Result := '';
  Cl := ClosingDelim(Delim);
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) And ((S[K + 1] = '\') Or (S[K + 1] = Delim) Or (S[K + 1] = Cl)) Then
    Begin
      Result := Result + S[K + 1];
      Inc(K, 2);
    End
    Else
    Begin
      Result := Result + S[K];
      Inc(K);
    End;
  End;
End;

Procedure LxSkipWSInQuote;
Begin
  { entre les parties de s{...}{...} : blancs et commentaires permis }
  While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] In [' ', #9, #10, #13]) Do Inc(LxPos);
End;

Function LxFlags : AnsiString;
Begin
  Result := '';
  While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] In ['a'..'z']) Do
  Begin
    Result := Result + LxSrc[LxPos];
    Inc(LxPos);
  End;
End;

{ here-doc : LxPos est apres << ; T recoit le corps }
Function LxHeredoc(Var T : TTok) : Boolean;
Var Indent, Interp : Boolean; Tag, Line, Body, L2 : AnsiString; E, P, Q, K, MinInd, Ind : LongInt;
    Lines : TStrArr; NL : LongInt;
Begin
  Result := False;
  Indent := False;
  If LxCh(LxPos) = '~' Then
  Begin
    Indent := True;
    Inc(LxPos);
  End;
  Interp := True;
  If LxCh(LxPos) = '"' Then
  Begin
    Inc(LxPos);
    P := LxPos;
    While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] <> '"') Do Inc(LxPos);
    Tag := Copy(LxSrc, P, LxPos - P);
    Inc(LxPos);
  End
  Else If LxCh(LxPos) = '''' Then
  Begin
    Interp := False;
    Inc(LxPos);
    P := LxPos;
    While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] <> '''') Do Inc(LxPos);
    Tag := Copy(LxSrc, P, LxPos - P);
    Inc(LxPos);
  End
  Else If IsIdStart(LxCh(LxPos)) Then
  Begin
    P := LxPos;
    While IsIdChar(LxCh(LxPos)) Do Inc(LxPos);
    Tag := Copy(LxSrc, P, LxPos - P);
  End
  Else Exit;
  { fin de la ligne courante }
  E := LxPos;
  While (E <= Length(LxSrc)) And (LxSrc[E] <> #10) Do Inc(E);
  If (LxHdSkip > 0) And (LxHdNL = E) Then P := LxHdSkip Else P := E + 1;
  NL := 0;
  SetLength(Lines, 0);
  While P <= Length(LxSrc) + 1 Do
  Begin
    Q := P;
    While (Q <= Length(LxSrc)) And (LxSrc[Q] <> #10) Do Inc(Q);
    Line := Copy(LxSrc, P, Q - P);
    If (Line <> '') And (Line[Length(Line)] = #13) Then SetLength(Line, Length(Line) - 1);
    L2 := Line;
    If Indent Then
      While (L2 <> '') And (L2[1] In [' ', #9]) Do Delete(L2, 1, 1);
    If L2 = Tag Then
    Begin
      P := Q + 1;
      Break;
    End;
    SetLength(Lines, NL + 1);
    Lines[NL] := Line;
    Inc(NL);
    If Q > Length(LxSrc) Then
    Begin
      LxErr := 'Can''t find string terminator "' + Tag + '" anywhere before EOF';
      P := Q + 1;
      Break;
    End;
    P := Q + 1;
  End;
  If Indent Then
  Begin
    MinInd := MaxLongInt;
    For K := 0 To NL - 1 Do
    Begin
      Ind := 0;
      While (Ind < Length(Lines[K])) And (Lines[K][Ind + 1] In [' ', #9]) Do Inc(Ind);
      If (Ind < Length(Lines[K])) And (Ind < MinInd) Then MinInd := Ind;
    End;
    If MinInd = MaxLongInt Then MinInd := 0;
    For K := 0 To NL - 1 Do Lines[K] := Copy(Lines[K], MinInd + 1, Length(Lines[K]));
  End;
  Body := '';
  For K := 0 To NL - 1 Do Body := Body + Lines[K] + #10;
  LxHdNL := E;
  LxHdSkip := P;
  T.T := tkHeredoc;
  T.S := Body;
  T.Interp := Interp;
  T.Delim := '"';
  If Not Interp Then T.Delim := '''';
  Result := True;
End;

Function IsQuoteOp(Const Id : AnsiString) : Boolean;
Begin
  Result := (Id = 'q') Or (Id = 'qq') Or (Id = 'qw') Or (Id = 'qr') Or (Id = 'm') Or
    (Id = 's') Or (Id = 'tr') Or (Id = 'y') Or (Id = 'qx');
End;

Function IsWordOp(Const Id : AnsiString) : Boolean;
Begin
  Result := (Id = 'lt') Or (Id = 'gt') Or (Id = 'le') Or (Id = 'ge') Or (Id = 'eq') Or
    (Id = 'ne') Or (Id = 'cmp') Or (Id = 'and') Or (Id = 'or') Or (Id = 'xor') Or
    (Id = 'not') Or (Id = 'x') Or (Id = 'isa');
End;

{ lit un nombre ; LxPos sur le premier chiffre (ou le point) }
Procedure LxNumber(Var T : TTok);
Var P : LongInt; S : AnsiString; V : QWord; D : Double; IsFloat : Boolean; Base, Dg : LongInt; Ovf : Boolean;
Begin
  T.T := tkNum;
  P := LxPos;
  If (LxCh(P) = '0') And (LxCh(P + 1) In ['x', 'X', 'b', 'B', 'o', 'O', '0'..'7', '_']) Then
  Begin
    Case LxCh(P + 1) Of
      'x', 'X' : Begin Base := 16; Inc(LxPos, 2); End;
      'b', 'B' : Begin Base := 2; Inc(LxPos, 2); End;
      'o', 'O' : Begin Base := 8; Inc(LxPos, 2); End;
    Else
      Begin Base := 8; Inc(LxPos, 1); End;
    End;
    V := 0;
    D := 0;
    Ovf := False;
    While LxPos <= Length(LxSrc) Do
    Begin
      If LxSrc[LxPos] = '_' Then Begin Inc(LxPos); Continue; End;
      Dg := HexDig(LxSrc[LxPos]);
      If (Dg < 0) Or (Dg >= Base) Then Break;
      If V > (High(QWord) Div QWord(Base)) Then Ovf := True;
      V := V * QWord(Base) + QWord(Dg);
      D := D * Base + Dg;
      Inc(LxPos);
    End;
    If Ovf Then T.NV := MkNum(D) Else T.NV := MkUInt(V);
    Exit;
  End;
  S := '';
  IsFloat := False;
  While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] In ['0'..'9', '_']) Do
  Begin
    If LxSrc[LxPos] <> '_' Then S := S + LxSrc[LxPos];
    Inc(LxPos);
  End;
  If (LxCh(LxPos) = '.') And (LxCh(LxPos + 1) <> '.') And Not IsIdStart(LxCh(LxPos + 1)) Then
  Begin
    IsFloat := True;
    S := S + '.';
    Inc(LxPos);
    While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] In ['0'..'9', '_']) Do
    Begin
      If LxSrc[LxPos] <> '_' Then S := S + LxSrc[LxPos];
      Inc(LxPos);
    End;
  End;
  If (LxCh(LxPos) In ['e', 'E']) And ((LxCh(LxPos + 1) In ['0'..'9']) Or
     ((LxCh(LxPos + 1) In ['+', '-']) And (LxCh(LxPos + 2) In ['0'..'9']))) Then
  Begin
    IsFloat := True;
    S := S + 'e';
    Inc(LxPos);
    If LxCh(LxPos) In ['+', '-'] Then
    Begin
      S := S + LxSrc[LxPos];
      Inc(LxPos);
    End;
    While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] In ['0'..'9', '_']) Do
    Begin
      If LxSrc[LxPos] <> '_' Then S := S + LxSrc[LxPos];
      Inc(LxPos);
    End;
  End;
  T.S := S;
  If S = '' Then S := '0';
  If S[1] = '.' Then S := '0' + S;
  If Not IsFloat And ((Length(S) <= 19) Or ((Length(S) = 20) And (S <= '18446744073709551615'))) Then
  Begin
    V := 0;
    For P := 1 To Length(S) Do V := V * 10 + QWord(Ord(S[P]) - 48);
    T.NV := MkUInt(V);
  End
  Else T.NV := MkNum(StrToFloatPerl(S));
End;

Procedure LxRead(Var T : TTok; Term : Boolean);
Var C, C2 : Char; P, Q : LongInt; Id : AnsiString; Ok : Boolean; Sp : Boolean;
Begin
  Sp := LxSkipWS;
  T.T := tkEOF;
  T.S := ''; T.S2 := ''; T.S3 := '';
  T.Interp := False;
  T.Delim := #0;
  T.SpaceBefore := Sp;
  T.Pos := LxPos;
  If LxPos > Length(LxSrc) Then
  Begin
    T.EndPos := LxPos;
    Exit;
  End;
  C := LxSrc[LxPos];
  C2 := LxCh(LxPos + 1);
  Case C Of
    '0'..'9' : LxNumber(T);
    '$' :
      Begin
        Inc(LxPos);
        C := LxCh(LxPos);
        If C = '#' Then
        Begin
          Inc(LxPos);
          If (LxCh(LxPos) = '{') Or (LxCh(LxPos) = '$') Then
          Begin
            T.T := tkSigil;
            T.S := '$#';
          End
          Else If IsIdStart(LxCh(LxPos)) Or (LxCh(LxPos) = ':') Then
          Begin
            P := LxPos;
            While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Do
              If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
            T.T := tkVar;
            T.S := '$#' + Copy(LxSrc, P, LxPos - P);
          End
          Else
          Begin
            { $# seul (obsolete) }
            T.T := tkVar;
            T.S := '$#';
          End;
        End
        Else If IsIdStart(C) Or ((C = ':') And (LxCh(LxPos + 1) = ':') And IsIdStart(LxCh(LxPos + 2))) Then
        Begin
          P := LxPos;
          While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Or
                ((LxCh(LxPos) = '''') And IsIdStart(LxCh(LxPos + 1)) And (LxPos > P)) Do
            If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
          T.T := tkVar;
          T.S := '$' + Copy(LxSrc, P, LxPos - P);
        End
        Else If C In ['0'..'9'] Then
        Begin
          P := LxPos;
          While LxCh(LxPos) In ['0'..'9'] Do Inc(LxPos);
          T.T := tkVar;
          T.S := '$' + Copy(LxSrc, P, LxPos - P);
        End
        Else If C = '{' Then
        Begin
          { ${nom} ou ${^NOM} ou ${ expression } }
          Q := LxPos + 1;
          While LxCh(Q) In [' ', #9] Do Inc(Q);
          If LxCh(Q) = '^' Then
          Begin
            P := Q + 1;
            While IsIdChar(LxCh(P)) Do Inc(P);
            T.T := tkVar;
            T.S := '$^' + Copy(LxSrc, Q + 1, P - Q - 1);
            LxPos := P;
            While LxCh(LxPos) In [' ', #9] Do Inc(LxPos);
            If LxCh(LxPos) = '}' Then Inc(LxPos);
          End
          Else If IsIdStart(LxCh(Q)) Then
          Begin
            P := Q;
            While IsIdChar(LxCh(P)) Or ((LxCh(P) = ':') And (LxCh(P + 1) = ':')) Do
              If LxCh(P) = ':' Then Inc(P, 2) Else Inc(P);
            Id := Copy(LxSrc, Q, P - Q);
            While LxCh(P) In [' ', #9] Do Inc(P);
            If LxCh(P) = '}' Then
            Begin
              T.T := tkVar;
              T.S := '$' + Id;
              LxPos := P + 1;
            End
            Else
            Begin
              T.T := tkSigil;
              T.S := '$';
            End;
          End
          Else
          Begin
            T.T := tkSigil;
            T.S := '$';
          End;
        End
        Else If C = '$' Then
        Begin
          C2 := LxCh(LxPos + 1);
          If IsIdStart(C2) Or (C2 = '$') Or (C2 = '{') Or (C2 = ':') Or (C2 In ['1'..'9']) Then
          Begin
            T.T := tkSigil;
            T.S := '$';
          End
          Else
          Begin
            Inc(LxPos);
            T.T := tkVar;
            T.S := '$$';
          End;
        End
        Else If C = '^' Then
        Begin
          Inc(LxPos);
          T.T := tkVar;
          If IsIdStart(LxCh(LxPos)) Or (LxCh(LxPos) In ['[', ']', '_']) Then
          Begin
            T.S := '$^' + UpperCh(LxCh(LxPos));
            Inc(LxPos);
          End
          Else T.S := '$^';
        End
        Else If C In ['&', '`', '''', '+', '!', '@', '/', '\', ',', ';', '.', '<', '>', '(', ')',
                      '[', ']', '|', '-', '%', '=', '~', ':', '?', '"', '0', '_'] Then
        Begin
          Inc(LxPos);
          T.T := tkVar;
          T.S := '$' + C;
        End
        Else
        Begin
          T.T := tkSigil;
          T.S := '$';
        End;
      End;
    '@' :
      Begin
        Inc(LxPos);
        C := LxCh(LxPos);
        If IsIdStart(C) Or ((C = ':') And (LxCh(LxPos + 1) = ':')) Then
        Begin
          P := LxPos;
          While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Do
            If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
          T.T := tkVar;
          T.S := '@' + Copy(LxSrc, P, LxPos - P);
        End
        Else If (C = '{') Then
        Begin
          Q := LxPos + 1;
          While LxCh(Q) In [' ', #9] Do Inc(Q);
          If IsIdStart(LxCh(Q)) Then
          Begin
            P := Q;
            While IsIdChar(LxCh(P)) Or ((LxCh(P) = ':') And (LxCh(P + 1) = ':')) Do
              If LxCh(P) = ':' Then Inc(P, 2) Else Inc(P);
            Id := Copy(LxSrc, Q, P - Q);
            While LxCh(P) In [' ', #9] Do Inc(P);
            If LxCh(P) = '}' Then
            Begin
              T.T := tkVar;
              T.S := '@' + Id;
              LxPos := P + 1;
            End
            Else Begin T.T := tkSigil; T.S := '@'; End;
          End
          Else Begin T.T := tkSigil; T.S := '@'; End;
        End
        Else If C = '$' Then
        Begin
          T.T := tkSigil;
          T.S := '@';
        End
        Else If C In ['_', '-', '+'] Then
        Begin
          Inc(LxPos);
          T.T := tkVar;
          T.S := '@' + C;
        End
        Else
        Begin
          T.T := tkOp;
          T.S := '@';
        End;
      End;
    '%' :
      If Term Then
      Begin
        Inc(LxPos);
        C := LxCh(LxPos);
        If IsIdStart(C) Or ((C = ':') And (LxCh(LxPos + 1) = ':')) Then
        Begin
          P := LxPos;
          While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Do
            If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
          T.T := tkVar;
          T.S := '%' + Copy(LxSrc, P, LxPos - P);
        End
        Else If (C = '$') Or (C = '{') Then
        Begin
          T.T := tkSigil;
          T.S := '%';
        End
        Else If C In ['+', '-', '!'] Then
        Begin
          Inc(LxPos);
          T.T := tkVar;
          T.S := '%' + C;
        End
        Else If (C = '^') And (LxCh(LxPos + 1) = 'H') Then
        Begin
          Inc(LxPos, 2);
          T.T := tkVar;
          T.S := '%^H';
        End
        Else
        Begin
          T.T := tkOp;
          T.S := '%';
        End;
      End
      Else
      Begin
        Inc(LxPos);
        T.T := tkOp;
        If LxCh(LxPos) = '=' Then Begin T.S := '%='; Inc(LxPos); End Else T.S := '%';
      End;
    '&' :
      If Term And (C2 <> '&') Then
      Begin
        Inc(LxPos);
        C := LxCh(LxPos);
        If IsIdStart(C) Or ((C = ':') And (LxCh(LxPos + 1) = ':')) Then
        Begin
          P := LxPos;
          While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Do
            If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
          T.T := tkVar;
          T.S := '&' + Copy(LxSrc, P, LxPos - P);
        End
        Else
        Begin
          T.T := tkSigil;
          T.S := '&';
        End;
      End
      Else
      Begin
        T.T := tkOp;
        If C2 = '&' Then
        Begin
          If LxCh(LxPos + 2) = '=' Then Begin T.S := '&&='; Inc(LxPos, 3); End
          Else Begin T.S := '&&'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then Begin T.S := '&='; Inc(LxPos, 2); End
        Else Begin T.S := '&'; Inc(LxPos); End;
      End;
    '*' :
      If Term And (IsIdStart(C2) Or (C2 = '{') Or (C2 = '$') Or ((C2 = ':') And (LxCh(LxPos + 2) = ':'))) Then
      Begin
        Inc(LxPos);
        If IsIdStart(C2) Or (C2 = ':') Then
        Begin
          P := LxPos;
          While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Do
            If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
          T.T := tkVar;
          T.S := '*' + Copy(LxSrc, P, LxPos - P);
        End
        Else
        Begin
          T.T := tkSigil;
          T.S := '*';
        End;
      End
      Else
      Begin
        T.T := tkOp;
        If C2 = '*' Then
        Begin
          If LxCh(LxPos + 2) = '=' Then Begin T.S := '**='; Inc(LxPos, 3); End
          Else Begin T.S := '**'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then Begin T.S := '*='; Inc(LxPos, 2); End
        Else Begin T.S := '*'; Inc(LxPos); End;
      End;
    '/' :
      If Term Then
      Begin
        T.T := tkMatch;
        T.Delim := '/';
        T.S := LxDelimited(Ok);
        If Not Ok Then LxErr := 'Search pattern not terminated';
        T.S3 := LxFlags;
        T.Interp := True;
      End
      Else
      Begin
        T.T := tkOp;
        If C2 = '/' Then
        Begin
          If LxCh(LxPos + 2) = '=' Then Begin T.S := '//='; Inc(LxPos, 3); End
          Else Begin T.S := '//'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then Begin T.S := '/='; Inc(LxPos, 2); End
        Else Begin T.S := '/'; Inc(LxPos); End;
      End;
    '<' :
      Begin
        If Term And (C2 = '<') And (LxCh(LxPos + 2) In ['"', '''', '~', 'A'..'Z', 'a'..'z', '_']) Then
        Begin
          Inc(LxPos, 2);
          If LxHeredoc(T) Then
          Begin
            T.EndPos := LxPos;
            Exit;
          End;
        End;
        If Term And (C2 = '<') And (LxCh(LxPos + 2) = '>') And (LxCh(LxPos + 3) = '>') Then
        Begin
          Inc(LxPos, 4);
          T.T := tkReadLine;
          T.S := '';
          T.EndPos := LxPos;
          Exit;
        End;
        If Term And (C2 <> '<') And (C2 <> '=') Then
        Begin
          { <FH> <$fh> <> <*.c> }
          Q := LxPos + 1;
          While (Q <= Length(LxSrc)) And Not (LxSrc[Q] In ['>', #10, ';']) Do Inc(Q);
          If (Q <= Length(LxSrc)) And (LxSrc[Q] = '>') Then
          Begin
            T.T := tkReadLine;
            T.S := Copy(LxSrc, LxPos + 1, Q - LxPos - 1);
            LxPos := Q + 1;
            T.EndPos := LxPos;
            Exit;
          End;
        End;
        T.T := tkOp;
        If C2 = '<' Then
        Begin
          If LxCh(LxPos + 2) = '=' Then Begin T.S := '<<='; Inc(LxPos, 3); End
          Else Begin T.S := '<<'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then
        Begin
          If LxCh(LxPos + 2) = '>' Then Begin T.S := '<=>'; Inc(LxPos, 3); End
          Else Begin T.S := '<='; Inc(LxPos, 2); End;
        End
        Else Begin T.S := '<'; Inc(LxPos); End;
      End;
    '>' :
      Begin
        T.T := tkOp;
        If C2 = '>' Then
        Begin
          If LxCh(LxPos + 2) = '=' Then Begin T.S := '>>='; Inc(LxPos, 3); End
          Else Begin T.S := '>>'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then Begin T.S := '>='; Inc(LxPos, 2); End
        Else Begin T.S := '>'; Inc(LxPos); End;
      End;
    '-' :
      Begin
        If Term And (C2 In ['e', 'r', 'w', 'x', 'o', 'f', 'd', 'z', 's', 'l', 'p', 'S', 'b', 'c',
                            'u', 'g', 'k', 't', 'T', 'B', 'A', 'M', 'C', 'R', 'W', 'X', 'O']) And
           Not IsIdChar(LxCh(LxPos + 2)) And Not ((LxCh(LxPos + 2) = '=') And (LxCh(LxPos + 3) = '>')) And
           Not ((LxCh(LxPos + 2) In [' ', #9]) And (LxCh(LxPos + 3) = '=') And (LxCh(LxPos + 4) = '>')) Then
        Begin
          T.T := tkFileTest;
          T.S := C2;
          Inc(LxPos, 2);
        End
        Else
        Begin
          T.T := tkOp;
          If C2 = '-' Then Begin T.S := '--'; Inc(LxPos, 2); End
          Else If C2 = '=' Then Begin T.S := '-='; Inc(LxPos, 2); End
          Else If C2 = '>' Then Begin T.S := '->'; Inc(LxPos, 2); End
          Else Begin T.S := '-'; Inc(LxPos); End;
        End;
      End;
    '+' :
      Begin
        T.T := tkOp;
        If C2 = '+' Then Begin T.S := '++'; Inc(LxPos, 2); End
        Else If C2 = '=' Then Begin T.S := '+='; Inc(LxPos, 2); End
        Else Begin T.S := '+'; Inc(LxPos); End;
      End;
    '.' :
      If Term And (C2 In ['0'..'9']) Then LxNumber(T)
      Else
      Begin
        T.T := tkOp;
        If C2 = '.' Then
        Begin
          If LxCh(LxPos + 2) = '.' Then Begin T.S := '...'; Inc(LxPos, 3); End
          Else Begin T.S := '..'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then Begin T.S := '.='; Inc(LxPos, 2); End
        Else Begin T.S := '.'; Inc(LxPos); End;
      End;
    '=' :
      Begin
        T.T := tkOp;
        If C2 = '=' Then Begin T.S := '=='; Inc(LxPos, 2); End
        Else If C2 = '~' Then Begin T.S := '=~'; Inc(LxPos, 2); End
        Else If C2 = '>' Then Begin T.S := '=>'; Inc(LxPos, 2); End
        Else Begin T.S := '='; Inc(LxPos); End;
      End;
    '!' :
      Begin
        T.T := tkOp;
        If C2 = '=' Then Begin T.S := '!='; Inc(LxPos, 2); End
        Else If C2 = '~' Then Begin T.S := '!~'; Inc(LxPos, 2); End
        Else Begin T.S := '!'; Inc(LxPos); End;
      End;
    '|' :
      Begin
        T.T := tkOp;
        If C2 = '|' Then
        Begin
          If LxCh(LxPos + 2) = '=' Then Begin T.S := '||='; Inc(LxPos, 3); End
          Else Begin T.S := '||'; Inc(LxPos, 2); End;
        End
        Else If C2 = '=' Then Begin T.S := '|='; Inc(LxPos, 2); End
        Else Begin T.S := '|'; Inc(LxPos); End;
      End;
    '^' :
      Begin
        T.T := tkOp;
        If C2 = '=' Then Begin T.S := '^='; Inc(LxPos, 2); End
        Else Begin T.S := '^'; Inc(LxPos); End;
      End;
    '~' :
      Begin
        T.T := tkOp;
        If C2 = '~' Then Begin T.S := '~~'; Inc(LxPos, 2); End
        Else Begin T.S := '~'; Inc(LxPos); End;
      End;
    ':' :
      Begin
        T.T := tkOp;
        If C2 = ':' Then Begin T.S := '::'; Inc(LxPos, 2); End
        Else Begin T.S := ':'; Inc(LxPos); End;
      End;
    '''', '"', '`' :
      Begin
        T.T := tkStr;
        T.Delim := C;
        T.S := LxDelimited(Ok);
        If Not Ok Then LxErr := 'Can''t find string terminator ' + C + ' anywhere before EOF';
        T.Interp := C <> '''';
        If C = '''' Then T.S := UnescapeSingle(T.S, '''');
        If C = '`' Then T.S3 := '`';
      End;
    'A'..'Z', 'a'..'z', '_' :
      Begin
        P := LxPos;
        While IsIdChar(LxCh(LxPos)) Or ((LxCh(LxPos) = ':') And (LxCh(LxPos + 1) = ':')) Or
              ((LxCh(LxPos) = '''') And IsIdStart(LxCh(LxPos + 1)) And (LxPos > P) And
               Not IsQuoteOp(Copy(LxSrc, P, LxPos - P))) Do
          If LxCh(LxPos) = ':' Then Inc(LxPos, 2) Else Inc(LxPos);
        Id := Copy(LxSrc, P, LxPos - P);
        { operateur x suivi de chiffres : $s x3 }
        If (Not Term) And (Length(Id) > 1) And (Id[1] = 'x') And (Id[2] In ['0'..'9']) Then
        Begin
          LxPos := P + 1;
          T.T := tkOp;
          T.S := 'x';
          T.EndPos := LxPos;
          Exit;
        End;
        If (Not Term) And IsWordOp(Id) Then
        Begin
          T.T := tkOp;
          T.S := Id;
          If (Id = 'x') And (LxCh(LxPos) = '=') And (LxCh(LxPos + 1) <> '=') And (LxCh(LxPos + 1) <> '~') Then
          Begin
            T.S := 'x=';
            Inc(LxPos);
          End;
          T.EndPos := LxPos;
          Exit;
        End;
        If IsQuoteOp(Id) Then
        Begin
          Q := LxPos;
          While LxCh(Q) In [' ', #9, #10, #13] Do Inc(Q);
          C := LxCh(Q);
          If (C <> #0) And Not IsIdChar(C) And Not (C In [',', ';', ')']) And
             Not ((C = '=') And (LxCh(Q + 1) = '>')) And Not ((C = '#') And (Q > LxPos)) And
             Not ((C = '=') And (Id <> 's') And (Id <> 'y') And (Id <> 'm') And (Id <> 'q')) Then
          Begin
            LxPos := Q;
            T.Delim := C;
            If Id = 'q' Then
            Begin
              T.T := tkStr;
              T.S := UnescapeSingle(LxDelimited(Ok), C);
              T.Interp := False;
            End
            Else If (Id = 'qq') Or (Id = 'qx') Then
            Begin
              T.T := tkStr;
              T.S := LxDelimited(Ok);
              T.Interp := C <> '''';
              If Id = 'qx' Then T.S3 := '`';
            End
            Else If Id = 'qw' Then
            Begin
              T.T := tkQw;
              T.S := UnescapeSingle(LxDelimited(Ok), C);
            End
            Else If (Id = 'm') Or (Id = 'qr') Then
            Begin
              If Id = 'm' Then T.T := tkMatch Else T.T := tkQr;
              T.S := LxDelimited(Ok);
              T.S3 := LxFlags;
              T.Interp := C <> '''';
            End
            Else If Id = 's' Then
            Begin
              T.T := tkSubst;
              T.S := LxDelimited(Ok);
              If ClosingDelim(C) <> C Then
              Begin
                LxSkipWSInQuote;
                T.S2 := LxDelimited(Ok);
              End
              Else
              Begin
                Dec(LxPos);
                T.S2 := LxDelimited(Ok);
              End;
              T.S3 := LxFlags;
              T.Interp := C <> '''';
            End
            Else
            Begin
              { tr ou y }
              T.T := tkTrans;
              T.S := LxDelimited(Ok);
              If ClosingDelim(C) <> C Then
              Begin
                LxSkipWSInQuote;
                T.S2 := LxDelimited(Ok);
              End
              Else
              Begin
                Dec(LxPos);
                T.S2 := LxDelimited(Ok);
              End;
              T.S3 := LxFlags;
            End;
            If Not Ok Then LxErr := 'Can''t find string terminator "' + ClosingDelim(C) + '" anywhere before EOF';
            T.EndPos := LxPos;
            Exit;
          End;
        End;
        If (Id = '__END__') Or (Id = '__DATA__') Then
        Begin
          Q := LxPos;
          While (Q <= Length(LxSrc)) And (LxSrc[Q] <> #10) Do Inc(Q);
          LxDataPos := Q + 1;
          LxPos := Length(LxSrc) + 1;
          T.T := tkEOF;
          T.S := Id;
          T.EndPos := LxPos;
          Exit;
        End;
        T.T := tkIdent;
        T.S := Id;
      End;
  Else
    Begin
      T.T := tkOp;
      T.S := C;
      Inc(LxPos);
    End;
  End;
  T.EndPos := LxPos;
End;

Procedure LexFail; Forward;

{ jeton courant dans le mode demande (relu si le mode change) }
Function PeekX(Term : Boolean) : LongInt;
Var Save, SHN, SHS : LongInt;
Begin
  If TokValid And (TokTerm = Term) Then
  Begin
    Result := Tok.T;
    Exit;
  End;
  Save := LxPos;
  SHN := LxHdNL; SHS := LxHdSkip;
  LxRead(Tok, Term);
  If LxErr <> '' Then LexFail;
  { le jeton est lu mais pas consomme : revenir }
  Tok.EndPos := LxPos;
  Tok.HdNL := LxHdNL;
  Tok.HdSkip := LxHdSkip;
  LxPos := Save;
  LxHdNL := SHN; LxHdSkip := SHS;
  TokValid := True;
  TokTerm := Term;
  Result := Tok.T;
End;

Function PeekT : LongInt;
Begin
  Result := PeekX(True);
End;

Function PeekO : LongInt;
Begin
  Result := PeekX(False);
End;

Procedure Advance;
Begin
  If Not TokValid Then PeekX(True);
  LxPos := Tok.EndPos;
  LxHdNL := Tok.HdNL;
  LxHdSkip := Tok.HdSkip;
  TokValid := False;
End;

{ le jeton (en mode operateur) est-il l'operateur S ? }
Function IsOp(Const S : AnsiString) : Boolean;
Begin
  PeekO;
  Result := (Tok.T = tkOp) And (Tok.S = S);
End;

Function IsOpT(Const S : AnsiString) : Boolean;
Begin
  PeekT;
  Result := (Tok.T = tkOp) And (Tok.S = S);
End;

Function IsIdent(Const S : AnsiString) : Boolean;
Begin
  PeekT;
  Result := (Tok.T = tkIdent) And (Tok.S = S);
End;

{ caractere non blanc qui suit le jeton courant (sans le consommer) }
Function CharAfterTok : Char;
Var P : LongInt;
Begin
  P := Tok.EndPos;
  While (P <= Length(LxSrc)) And (LxSrc[P] In [' ', #9, #10, #13]) Do Inc(P);
  Result := LxCh(P);
End;

Function CharAfterTok2 : Char;
Var P : LongInt;
Begin
  P := Tok.EndPos;
  While (P <= Length(LxSrc)) And (LxSrc[P] In [' ', #9, #10, #13]) Do Inc(P);
  Result := LxCh(P + 1);
End;

{ ==================================================================== }
{ Partie 6 - Analyse syntaxique : arbre du programme                   }
{ ==================================================================== }

Const
  opConst = 1; opInterp = 2; opPadSv = 3; opPadAv = 4; opPadHv = 5;
  opGvSv = 6; opGvAv = 7; opGvHv = 8; opGvCv = 9; opGlob = 10;
  opMy = 11; opMyList = 12; opLocal = 13; opElem = 14; opHElem = 15;
  opSlice = 16; opHSlice = 17; opKVHSlice = 18; opKVASlice = 19; opLastIdx = 20;
  opRv2Sv = 21; opRv2Av = 22; opRv2Hv = 23; opRv2Cv = 24; opRv2Gv = 25;
  opRefGen = 26; opAnonArray = 27; opAnonHash = 28; opAnonSub = 29;
  opCall = 30; opCallRef = 31; opMethod = 32; opFunc = 33;
  opAssign = 34; opListAssign = 35; opBinop = 36; opLogAnd = 37; opLogOr = 38;
  opDefOr = 39; opLogXor = 40; opNot = 41; opNeg = 42; opBitNot = 43;
  opCond = 44; opRange = 45; opList = 46; opPreInc = 47; opPreDec = 48;
  opPostInc = 49; opPostDec = 50; opMatch = 51; opSubst = 52; opTrans = 53;
  opQr = 54; opFileTest = 55; opReadLine = 56; opGlobPat = 57; opBacktick = 58;
  opDoBlock = 59; opDoFile = 60; opEvalBlock = 61; opEvalStr = 62; opBlock = 63;
  opIf = 64; opWhile = 65; opForC = 66; opForeach = 67; opBareBlock = 68;
  opNext = 69; opLast = 70; opRedo = 71; opReturn = 72; opNop = 73;
  opPackage = 74; opRepeat = 75; opBareword = 76; opTry = 77; opListSlice = 78;
  opGlobSlot = 79; opYada = 81; opGoto = 86;

  { operateurs binaires (opBinop / affectations combinees) }
  boAdd = 1; boSub = 2; boMul = 3; boDiv = 4; boMod = 5; boPow = 6;
  boConcat = 7; boRepeat = 8; boNumEq = 9; boNumNe = 10; boNumLt = 11;
  boNumGt = 12; boNumLe = 13; boNumGe = 14; boNumCmp = 15; boStrEq = 16;
  boStrNe = 17; boStrLt = 18; boStrGt = 19; boStrLe = 20; boStrGe = 21;
  boStrCmp = 22; boBitAnd = 23; boBitOr = 24; boBitXor = 25; boShl = 26;
  boShr = 27; boLogAnd = 28; boLogOr = 29; boDefOr = 30; boIsa = 31; boSmart = 32;

  { fonctions integrees }
  biLength = 1; biSubstr = 2; biIndex = 3; biRindex = 4; biUc = 5; biLc = 6;
  biUcfirst = 7; biLcfirst = 8; biSprintf = 9; biJoin = 10; biSplit = 11;
  biReverse = 12; biChomp = 13; biChop = 14; biChr = 15; biOrd = 16; biHex = 17;
  biOct = 18; biAbs = 19; biInt = 20; biSqrt = 21; biSin = 22; biCos = 23;
  biAtan2 = 24; biExp = 25; biLog = 26; biRand = 27; biSrand = 28; biPush = 29;
  biPop = 30; biShift = 31; biUnshift = 32; biSplice = 33; biSort = 34; biMap = 35;
  biGrep = 36; biKeys = 37; biValues = 38; biEach = 39; biDelete = 40; biExists = 41;
  biDefined = 42; biUndef = 43; biScalar = 44; biWantarray = 45; biRef = 46;
  biBless = 47; biDie = 48; biWarn = 49; biPrint = 50; biPrintf = 51; biSay = 52;
  biOpen = 53; biClose = 54; biBinmode = 55; biEof = 56; biReadline = 57;
  biGetc = 58; biRead = 59; biSysread = 60; biSyswrite = 61; biSeek = 62;
  biTell = 63; biOpendir = 64; biReaddir = 65; biClosedir = 66; biRewinddir = 67;
  biMkdir = 68; biRmdir = 69; biUnlink = 70; biRename = 71; biChdir = 72;
  biStat = 73; biLstat = 74; biUtime = 75; biChmod = 76; biChown = 77; biGlob = 78;
  biSystem = 79; biExec = 80; biTime = 81; biLocaltime = 82; biGmtime = 83;
  biSleep = 84; biExit = 85; biPack = 86; biUnpack = 87; biQuotemeta = 88;
  biPos = 89; biCaller = 90; biRequire = 91; biSelect = 92; biFileno = 93;
  biFc = 95; biWait = 97; biWaitpid = 98; biFork = 99;
  biKill = 100; biTimes = 101; biUmask = 102; biVec = 103; biLock = 104;
  biPrototype = 105; biLink = 106; biSymlink = 107; biReadlink = 108;
  biTruncate = 109; biFlock = 110; biSysopen = 111; biPipe = 112; biGetppid = 113;
  biCrypt = 114; biStudy = 116; biDump = 117; biSeekdir = 118;
  biTelldir = 119; biAlarm = 120; biChroot = 121; biGetlogin = 122; biSyscall = 123;
  biSysseek = 124; biFormline = 125; biGetpwnam = 126; biGetpwuid = 127;
  biEvalbytes = 130; biReset = 131; biIoctl = 135; biFcntl = 136; biBreak = 137;
  biGetgrnam = 140;

  { classes d'analyse des arguments }
  pcU = 1;      { operateur unaire nomme, argument facultatif, $_ par defaut }
  pcU0 = 2;     { operateur unaire nomme, argument facultatif sans defaut }
  pcL = 3;      { operateur de liste }
  pcN = 4;      { sans argument }
  pcBlk = 5;    { map / grep / sort : bloc ou expression d'abord }
  pcFH = 6;     { print / printf / say : descripteur facultatif d'abord }

Var
  BiNames : TStrArr;
  BiIds : TIntArr;
  BiCls : TIntArr;
  BiCount : LongInt;

Procedure AddBi(Const Name : AnsiString; Id, Cls : LongInt);
Begin
  If BiCount >= Length(BiNames) Then
  Begin
    SetLength(BiNames, BiCount * 2 + 64);
    SetLength(BiIds, BiCount * 2 + 64);
    SetLength(BiCls, BiCount * 2 + 64);
  End;
  BiNames[BiCount] := Name;
  BiIds[BiCount] := Id;
  BiCls[BiCount] := Cls;
  Inc(BiCount);
End;

Function FindBi(Const Name : AnsiString; Var Cls : LongInt) : LongInt;
Var K : LongInt;
Begin
  Result := 0;
  For K := 0 To BiCount - 1 Do
    If BiNames[K] = Name Then
    Begin
      Result := BiIds[K];
      Cls := BiCls[K];
      Exit;
    End;
End;

Function BiName(Id : LongInt) : AnsiString;
Var K : LongInt;
Begin
  Result := '?';
  For K := 0 To BiCount - 1 Do
    If BiIds[K] = Id Then
    Begin
      Result := BiNames[K];
      Exit;
    End;
End;

Procedure InitBuiltins;
Begin
  AddBi('length', biLength, pcU); AddBi('substr', biSubstr, pcL); AddBi('index', biIndex, pcL);
  AddBi('rindex', biRindex, pcL); AddBi('uc', biUc, pcU); AddBi('lc', biLc, pcU);
  AddBi('ucfirst', biUcfirst, pcU); AddBi('lcfirst', biLcfirst, pcU); AddBi('sprintf', biSprintf, pcL);
  AddBi('join', biJoin, pcL); AddBi('split', biSplit, pcL); AddBi('reverse', biReverse, pcL);
  AddBi('chomp', biChomp, pcU); AddBi('chop', biChop, pcU); AddBi('chr', biChr, pcU);
  AddBi('ord', biOrd, pcU); AddBi('hex', biHex, pcU); AddBi('oct', biOct, pcU);
  AddBi('abs', biAbs, pcU); AddBi('int', biInt, pcU); AddBi('sqrt', biSqrt, pcU);
  AddBi('sin', biSin, pcU); AddBi('cos', biCos, pcU); AddBi('atan2', biAtan2, pcL);
  AddBi('exp', biExp, pcU); AddBi('log', biLog, pcU); AddBi('rand', biRand, pcU0);
  AddBi('srand', biSrand, pcU0); AddBi('push', biPush, pcL); AddBi('pop', biPop, pcU0);
  AddBi('shift', biShift, pcU0); AddBi('unshift', biUnshift, pcL); AddBi('splice', biSplice, pcL);
  AddBi('sort', biSort, pcBlk); AddBi('map', biMap, pcBlk); AddBi('grep', biGrep, pcBlk);
  AddBi('keys', biKeys, pcU0); AddBi('values', biValues, pcU0); AddBi('each', biEach, pcU0);
  AddBi('delete', biDelete, pcU0); AddBi('exists', biExists, pcU0); AddBi('defined', biDefined, pcU);
  AddBi('undef', biUndef, pcU0); AddBi('scalar', biScalar, pcU0); AddBi('wantarray', biWantarray, pcN);
  AddBi('ref', biRef, pcU); AddBi('bless', biBless, pcL); AddBi('die', biDie, pcL);
  AddBi('warn', biWarn, pcL); AddBi('print', biPrint, pcFH); AddBi('printf', biPrintf, pcFH);
  AddBi('say', biSay, pcFH); AddBi('open', biOpen, pcL); AddBi('close', biClose, pcU0);
  AddBi('binmode', biBinmode, pcL); AddBi('eof', biEof, pcU0); AddBi('readline', biReadline, pcU0);
  AddBi('getc', biGetc, pcU0); AddBi('read', biRead, pcL); AddBi('sysread', biSysread, pcL);
  AddBi('syswrite', biSyswrite, pcL); AddBi('seek', biSeek, pcL); AddBi('tell', biTell, pcU0);
  AddBi('opendir', biOpendir, pcL); AddBi('readdir', biReaddir, pcU0); AddBi('closedir', biClosedir, pcU0);
  AddBi('rewinddir', biRewinddir, pcU0); AddBi('mkdir', biMkdir, pcL); AddBi('rmdir', biRmdir, pcU);
  AddBi('unlink', biUnlink, pcL); AddBi('rename', biRename, pcL); AddBi('chdir', biChdir, pcU0);
  AddBi('stat', biStat, pcU); AddBi('lstat', biLstat, pcU); AddBi('utime', biUtime, pcL);
  AddBi('chmod', biChmod, pcL); AddBi('chown', biChown, pcL); AddBi('glob', biGlob, pcU);
  AddBi('system', biSystem, pcL); AddBi('exec', biExec, pcL); AddBi('time', biTime, pcN);
  AddBi('localtime', biLocaltime, pcU0); AddBi('gmtime', biGmtime, pcU0); AddBi('sleep', biSleep, pcU0);
  AddBi('exit', biExit, pcU0); AddBi('pack', biPack, pcL); AddBi('unpack', biUnpack, pcL);
  AddBi('quotemeta', biQuotemeta, pcU); AddBi('pos', biPos, pcU); AddBi('caller', biCaller, pcU0);
  AddBi('require', biRequire, pcU); AddBi('select', biSelect, pcL); AddBi('fileno', biFileno, pcU0);
  AddBi('fc', biFc, pcU); AddBi('wait', biWait, pcN); AddBi('waitpid', biWaitpid, pcL);
  AddBi('fork', biFork, pcN); AddBi('kill', biKill, pcL); AddBi('times', biTimes, pcN);
  AddBi('umask', biUmask, pcU0); AddBi('vec', biVec, pcL); AddBi('lock', biLock, pcU0);
  AddBi('prototype', biPrototype, pcU); AddBi('link', biLink, pcL); AddBi('symlink', biSymlink, pcL);
  AddBi('readlink', biReadlink, pcU); AddBi('truncate', biTruncate, pcL); AddBi('flock', biFlock, pcL);
  AddBi('sysopen', biSysopen, pcL); AddBi('pipe', biPipe, pcL); AddBi('getppid', biGetppid, pcN);
  AddBi('crypt', biCrypt, pcL); AddBi('study', biStudy, pcU0); AddBi('seekdir', biSeekdir, pcL);
  AddBi('telldir', biTelldir, pcU0); AddBi('alarm', biAlarm, pcU0); AddBi('chroot', biChroot, pcU);
  AddBi('getlogin', biGetlogin, pcN); AddBi('sysseek', biSysseek, pcL); AddBi('evalbytes', biEvalbytes, pcU);
  AddBi('reset', biReset, pcU0); AddBi('ioctl', biIoctl, pcL); AddBi('fcntl', biFcntl, pcL);
  AddBi('getpwnam', biGetpwnam, pcU0); AddBi('getpwuid', biGetpwuid, pcU0); AddBi('getgrnam', biGetgrnam, pcU0);
  AddBi('formline', biFormline, pcL); AddBi('dump', biDump, pcU0); AddBi('syscall', biSyscall, pcL);
  AddBi('break', biBreak, pcN);
End;

{ ---- noeuds ---- }

Var
  CurPkg : AnsiString;          { paquet courant (compilation et execution) }
  ParseErr : AnsiString;
  StrictFlags : LongInt;       { 1 vars, 2 refs, 4 subs }
  WarnFlags : LongInt;

Function NewNode(Op : LongInt) : PNode;
Begin
  New(Result);
  FillChar(Result^, SizeOf(TNode), 0);
  Result^.Op := Op;
  Result^.Line := CurLine;
  Result^.F := LxFile;
  Result^.Strict := StrictFlags;
End;

Function NConst(Const V : TValue) : PNode;
Begin
  Result := NewNode(opConst);
  Result^.V := V;
End;

Function NStr(Const S : AnsiString) : PNode;
Begin
  Result := NConst(MkStr(S));
End;

Function N1(Op : LongInt; A : PNode) : PNode;
Begin
  Result := NewNode(Op);
  Result^.A := A;
End;

Function N2(Op : LongInt; A, B : PNode) : PNode;
Begin
  Result := NewNode(Op);
  Result^.A := A;
  Result^.B := B;
End;

Procedure NAdd(N, K : PNode);
Var L : LongInt;
Begin
  L := Length(N^.L);
  SetLength(N^.L, L + 1);
  N^.L[L] := K;
End;

Function NList : PNode;
Begin
  Result := NewNode(opList);
End;

Function NBin(Bo : LongInt; A, B : PNode) : PNode;
Begin
  Result := NewNode(opBinop);
  Result^.I := Bo;
  Result^.A := A;
  Result^.B := B;
End;

Function FileName(F : LongInt) : AnsiString;
Begin
  If (F >= 0) And (F < NSrcFiles) Then Result := SrcFiles[F].Name Else Result := '-';
End;

{ erreur de syntaxe : message au format de Perl }
Procedure SynErr(Const Msg : AnsiString);
Var Near : AnsiString; K, J, L : LongInt;
Begin
  If Msg <> '' Then
    ParseErr := Msg + ' at ' + FileName(LxFile) + ' line ' + IntToStr(CurLine) + '.' + #10
  Else
  Begin
    K := LxPos;
    If TokValid Then K := Tok.Pos;
    Near := Copy(LxSrc, K, 40);
    K := Pos(#10, Near);
    If K > 0 Then Near := Copy(Near, 1, K);
    If TrimS(Copy(LxSrc, LxPos, MaxLongInt)) = '' Then
    Begin
      { fin du source : ligne du dernier caractere utile }
      K := Length(LxSrc);
      While (K > 0) And (LxSrc[K] In [' ', #9, #10, #13]) Do Dec(K);
      If K < 1 Then K := 1;
      L := LineOf(LxFile, K + LxBase);
      ParseErr := 'syntax error at ' + FileName(LxFile) + ' line ' + IntToStr(L) + ', at EOF' + #10;
    End
    Else
      ParseErr := 'syntax error at ' + FileName(LxFile) + ' line ' + IntToStr(CurLine) + ', near "' + Near + '"' + #10;
  End;
  DieStr(ParseErr);
End;

Procedure Expect(Const S : AnsiString);
Begin
  If IsOp(S) Or IsOpT(S) Then Advance
  Else SynErr('');
End;

{ ---- portees lexicales a la compilation ---- }

Type
  TLexEnt = Record
    Name : AnsiString;     { avec le sigil : $x @a %h }
    Slot : LongInt;
    Level : LongInt;
    OurPkg : AnsiString;   { our : nom du paquet ; sinon '' }
    IsState : Boolean;
  End;
  TLexEntArr = Array Of TLexEnt;
  PLexSnap = ^TLexSnap;
  TLexSnap = Record
    Ents : TLexEntArr;
    N : LongInt;
    Pkg : AnsiString;
    Strict : LongInt;
    Level : LongInt;
    Info : PSubInfo;
  End;

Var
  LexEnts : TLexEntArr;
  LexTop : LongInt;
  CompSubs : Array Of PSubInfo;
  CompLevel : LongInt;
  CompFrame : PFrame;
  SubCtlExpr, LoopCtlExpr, CtlStmts : LongInt;

Function NewSubInfo(Parent : PSubInfo; Const Name : AnsiString) : PSubInfo;
Begin
  New(Result);
  FillChar(Result^, SizeOf(TSubInfo), 0);
  Result^.Parent := Parent;
  Result^.Name := Name;
End;

Function AddSlot(Info : PSubInfo; Const Name : AnsiString) : LongInt;
Begin
  Result := Info^.NSlots;
  Inc(Info^.NSlots);
  Info^.SlotKind := Info^.SlotKind + Name[1];
  SetLength(Info^.SlotName, Info^.NSlots);
  Info^.SlotName[Result] := Name;
End;

Procedure LexPush(Const Name : AnsiString; Slot, Level : LongInt; Const OurPkg : AnsiString);
Begin
  If LexTop >= Length(LexEnts) Then SetLength(LexEnts, LexTop * 2 + 32);
  LexEnts[LexTop].Name := Name;
  LexEnts[LexTop].Slot := Slot;
  LexEnts[LexTop].Level := Level;
  LexEnts[LexTop].OurPkg := OurPkg;
  LexEnts[LexTop].IsState := False;
  Inc(LexTop);
End;

Function LexFind(Const Name : AnsiString) : LongInt;
Var K : LongInt;
Begin
  For K := LexTop - 1 DownTo 0 Do
    If LexEnts[K].Name = Name Then
    Begin
      Result := K;
      Exit;
    End;
  Result := -1;
End;

{ conteneur de l'emplacement Slot d'un cadre (cree au besoin) }
Function FramePadSlot(F : PFrame; Slot : LongInt) : PObj;
Var Kd : Char;
Begin
  If Slot >= Length(F^.Pad) Then SetLength(F^.Pad, F^.Info^.NSlots + 8);
  Result := F^.Pad[Slot];
  If Result = Nil Then
  Begin
    If (F^.Info <> Nil) And (Slot < Length(F^.Info^.SlotKind)) Then Kd := F^.Info^.SlotKind[Slot + 1] Else Kd := '$';
    Case Kd Of
      '@' : Result := PObj(NewAV);
      '%' : Result := PObj(NewHV);
    Else
      Result := PObj(NewSV);
    End;
    Result^.Flags := Result^.Flags Or ofFresh;
    F^.Pad[Slot] := Result;
  End;
End;

{ emplacement, dans la sous-routine en cours de compilation, d'une variable
  lexicale visible (ajoute les captures des niveaux intermediaires) }
Function ResolveLex(E : LongInt) : LongInt;
Var Lv, Outer, K, Inner : LongInt; Info : PSubInfo; Found : Boolean; Nm : AnsiString;
Begin
  Lv := LexEnts[E].Level;
  Outer := LexEnts[E].Slot;
  While Lv < CompLevel Do
  Begin
    Nm := LexEnts[E].Name + '#' + IntToStr(Outer);
    Inc(Lv);
    Info := CompSubs[Lv];
    Found := False;
    Inner := -1;
    For K := 0 To High(Info^.Caps) Do
      If Info^.Caps[K].Name = Nm Then
      Begin
        Inner := Info^.Caps[K].Inner;
        Found := True;
        Break;
      End;
    If Not Found Then
    Begin
      Inner := AddSlot(Info, LexEnts[E].Name);
      K := Length(Info^.Caps);
      SetLength(Info^.Caps, K + 1);
      Info^.Caps[K].Name := Nm;
      Info^.Caps[K].Outer := Outer;
      Info^.Caps[K].Inner := Inner;
    End;
    Outer := Inner;
  End;
  Result := Outer;
End;

Function IsSpecialVarName(Const Nm : AnsiString) : Boolean;
Begin
  { variables toujours dans main:: }
  Result := (Nm = 'ENV') Or (Nm = 'INC') Or (Nm = 'ARGV') Or (Nm = 'ARGVOUT') Or (Nm = 'SIG') Or
    (Nm = 'STDIN') Or (Nm = 'STDOUT') Or (Nm = 'STDERR') Or (Nm = '_') Or
    ((Nm <> '') And Not IsIdStart(Nm[1])) Or ((Length(Nm) >= 1) And (Nm[1] = '^'));
End;

{ nom complet d'une variable de paquet }
Function QualifyName(Const Nm : AnsiString) : AnsiString;
Begin
  If Pos('::', Nm) > 0 Then
  Begin
    If Copy(Nm, 1, 2) = '::' Then Result := 'main' + Nm Else Result := Nm;
  End
  Else If IsSpecialVarName(Nm) Then Result := 'main::' + Nm
  Else Result := CurPkg + '::' + Nm;
End;

{ une variable de paquet deja declaree par use vars ou importee ? }
Function GlobalDeclared(Sig : Char; Const Full : AnsiString) : Boolean;
Var G : PGV;
Begin
  Result := False;
  G := SymFind(Full);
  If G = Nil Then Exit;
  { alias pose par use English ou importation }
  If (G^.H.Flags And ofWeak) <> 0 Then
  Begin
    Case Sig Of
      '$' : Result := G^.Sv <> Nil;
      '@' : Result := G^.Av <> Nil;
      '%' : Result := G^.Hv <> Nil;
    End;
    If Result Then Exit;
  End;
  Case Sig Of
    '$' : Result := (G^.Sv <> Nil) And ((G^.Sv^.H.Flags And ofWeak) <> 0);
    '@' : Result := (G^.Av <> Nil) And ((G^.Av^.H.Flags And ofWeak) <> 0);
    '%' : Result := (G^.Hv <> Nil) And ((G^.Hv^.H.Flags And ofWeak) <> 0);
  End;
End;

{ noeud d'acces a une variable : Sig = '$', '@', '%' ; Nm sans sigil }
Function VarNode(Sig : Char; Const Nm : AnsiString) : PNode;
Var E : LongInt; Full : AnsiString;
Begin
  E := -1;
  If Pos('::', Nm) = 0 Then E := LexFind(Sig + Nm);
  If (E >= 0) And (LexEnts[E].OurPkg = '') Then
  Begin
    Case Sig Of
      '@' : Result := NewNode(opPadAv);
      '%' : Result := NewNode(opPadHv);
    Else
      Result := NewNode(opPadSv);
    End;
    Result^.I := ResolveLex(E);
    Result^.S := Sig + Nm;
    Exit;
  End;
  If E >= 0 Then Full := LexEnts[E].OurPkg + '::' + Nm
  Else
  Begin
    Full := QualifyName(Nm);
    If ((StrictFlags And 1) <> 0) And (Pos('::', Nm) = 0) And Not IsSpecialVarName(Nm) And
       Not ((Sig = '$') And ((Nm = 'a') Or (Nm = 'b'))) And Not GlobalDeclared(Sig, Full) Then
      SynErr('Global symbol "' + Sig + Nm + '" requires explicit package name (did you forget to declare "my ' + Sig + Nm + '"?)');
  End;
  Case Sig Of
    '@' : Result := NewNode(opGvAv);
    '%' : Result := NewNode(opGvHv);
  Else
    Result := NewNode(opGvSv);
  End;
  Result^.S := Full;
  Result^.Cache := SymGet(Full);
  If Sig = '$' Then SetupMagic(PGV(Result^.Cache));
End;

{ declaration my / our / state d'une variable (SigNm = '$x') }
Function DeclareVar(Const SigNm, Kind : AnsiString) : PNode;
Var Slot : LongInt;
Begin
  If Kind = 'our' Then
  Begin
    LexPush(SigNm, -1, CompLevel, CurPkg);
    Result := VarNode(SigNm[1], Copy(SigNm, 2, Length(SigNm)));
    Exit;
  End;
  Slot := AddSlot(CompSubs[CompLevel], SigNm);
  Result := NewNode(opMy);
  Result^.I := Slot;
  Result^.S := SigNm;
  If Kind = 'state' Then Result^.J := 1;
  LexPush(SigNm, Slot, CompLevel, '');
  If Kind = 'state' Then LexEnts[LexTop - 1].IsState := True;
End;

{ ---- sauvegarde du lexeur (analyse d'une sous-chaine) ---- }

Type
  TLexState = Record
    Src : AnsiString;
    Pos, HdNL, HdSkip, Base, DataPos : LongInt;
    T : TTok;
    Valid, Term : Boolean;
  End;

Procedure SaveLex(Var S : TLexState);
Begin
  S.Src := LxSrc;
  S.Pos := LxPos;
  S.HdNL := LxHdNL;
  S.HdSkip := LxHdSkip;
  S.Base := LxBase;
  S.DataPos := LxDataPos;
  S.T := Tok;
  S.Valid := TokValid;
  S.Term := TokTerm;
End;

Procedure RestoreLex(Var S : TLexState);
Begin
  LxSrc := S.Src;
  LxPos := S.Pos;
  LxHdNL := S.HdNL;
  LxHdSkip := S.HdSkip;
  LxBase := S.Base;
  LxDataPos := S.DataPos;
  Tok := S.T;
  TokValid := S.Valid;
  TokTerm := S.Term;
End;

Function ParseExpr : PNode; Forward;
Function ParseAssign : PNode; Forward;
Function ParseBlock : PNode; Forward;
Function ParseStatements(Const EndTok : AnsiString) : PNode; Forward;

{ analyse le texte Src comme une expression (interpolation) }
Function ParseSubExpr(Const Src : AnsiString; BasePos : LongInt) : PNode;
Var S : TLexState;
Begin
  SaveLex(S);
  LxSrc := Src;
  LxPos := 1;
  LxHdNL := 0; LxHdSkip := 0;
  LxBase := BasePos;
  TokValid := False;
  Result := ParseExpr;
  PeekO;
  If Tok.T <> tkEOF Then SynErr('');
  RestoreLex(S);
End;

{ ---- interpolation des chaines ---- }

{ traite un echappement d'une chaine entre guillemets ; S[K] = '\' }
Function EscChar(Const S : AnsiString; Var K : LongInt) : AnsiString;
Var C : Char; V, N : LongInt;
Begin
  Inc(K);
  If K > Length(S) Then Begin Result := '\'; Exit; End;
  C := S[K];
  Inc(K);
  Case C Of
    'n' : Result := #10;
    't' : Result := #9;
    'r' : Result := #13;
    'f' : Result := #12;
    'e' : Result := #27;
    'a' : Result := #7;
    'b' : Result := #8;
    '0'..'7' :
      Begin
        V := Ord(C) - 48; N := 1;
        While (N < 3) And (K <= Length(S)) And (S[K] In ['0'..'7']) Do
        Begin
          V := V * 8 + Ord(S[K]) - 48;
          Inc(K); Inc(N);
        End;
        Result := Chr(V And 255);
      End;
    'o' :
      Begin
        V := 0;
        If (K <= Length(S)) And (S[K] = '{') Then
        Begin
          Inc(K);
          While (K <= Length(S)) And (S[K] In ['0'..'7']) Do Begin V := V * 8 + Ord(S[K]) - 48; Inc(K); End;
          If (K <= Length(S)) And (S[K] = '}') Then Inc(K);
        End;
        Result := Chr(V And 255);
      End;
    'x' :
      Begin
        V := 0;
        If (K <= Length(S)) And (S[K] = '{') Then
        Begin
          Inc(K);
          While (K <= Length(S)) And (HexDig(S[K]) >= 0) Do Begin V := V * 16 + HexDig(S[K]); Inc(K); End;
          If (K <= Length(S)) And (S[K] = '}') Then Inc(K);
        End
        Else
        Begin
          N := 0;
          While (N < 2) And (K <= Length(S)) And (HexDig(S[K]) >= 0) Do
          Begin
            V := V * 16 + HexDig(S[K]);
            Inc(K); Inc(N);
          End;
        End;
        If V > 255 Then
        Begin
          { caractere Unicode : en UTF-8 }
          If V < $800 Then Result := Chr($C0 Or (V Shr 6)) + Chr($80 Or (V And $3F))
          Else If V < $10000 Then Result := Chr($E0 Or (V Shr 12)) + Chr($80 Or ((V Shr 6) And $3F)) + Chr($80 Or (V And $3F))
          Else Result := Chr($F0 Or (V Shr 18)) + Chr($80 Or ((V Shr 12) And $3F)) + Chr($80 Or ((V Shr 6) And $3F)) + Chr($80 Or (V And $3F));
        End
        Else Result := Chr(V);
      End;
    'c' :
      Begin
        If K <= Length(S) Then
        Begin
          Result := Chr(Ord(UpperCh(S[K])) Xor 64);
          Inc(K);
        End
        Else Result := '';
      End;
    'N' :
      Begin
        V := 0;
        If (K <= Length(S)) And (S[K] = '{') Then
        Begin
          Inc(K);
          If (K + 1 <= Length(S)) And (S[K] = 'U') And (S[K + 1] = '+') Then
          Begin
            Inc(K, 2);
            While (K <= Length(S)) And (HexDig(S[K]) >= 0) Do Begin V := V * 16 + HexDig(S[K]); Inc(K); End;
          End;
          While (K <= Length(S)) And (S[K] <> '}') Do Inc(K);
          Inc(K);
        End;
        If V < 128 Then Result := Chr(V)
        Else If V < $800 Then Result := Chr($C0 Or (V Shr 6)) + Chr($80 Or (V And $3F))
        Else Result := Chr($E0 Or (V Shr 12)) + Chr($80 Or ((V Shr 6) And $3F)) + Chr($80 Or (V And $3F));
      End;
  Else
    Result := C;
  End;
End;

{ fin d'un groupe equilibre commencant en S[K] (crochet ou accolade) }
Function MatchBracket(Const S : AnsiString; K : LongInt) : LongInt;
Var Open, Close, Q : Char; Depth : LongInt;
Begin
  Open := S[K];
  Close := ClosingDelim(Open);
  Depth := 0;
  While K <= Length(S) Do
  Begin
    If S[K] = '\' Then
    Begin
      Inc(K, 2);
      Continue;
    End;
    If ((S[K] = '"') Or (S[K] = '''')) And (Open = '{') Then
    Begin
      Q := S[K];
      Inc(K);
      While (K <= Length(S)) And (S[K] <> Q) Do
      Begin
        If S[K] = '\' Then Inc(K);
        Inc(K);
      End;
    End
    Else If S[K] = Open Then Inc(Depth)
    Else If S[K] = Close Then
    Begin
      Dec(Depth);
      If Depth = 0 Then
      Begin
        Result := K;
        Exit;
      End;
    End;
    Inc(K);
  End;
  Result := 0;
End;

Function ApplyCase(Kind : Char; N : PNode) : PNode;
Var F : PNode;
Begin
  F := NewNode(opFunc);
  Case Kind Of
    'U' : F^.I := biUc;
    'L' : F^.I := biLc;
    'Q' : F^.I := biQuotemeta;
    'F' : F^.I := biFc;
    'u' : F^.I := biUcfirst;
    'l' : F^.I := biLcfirst;
  End;
  NAdd(F, N);
  F^.J := 1;
  Result := F;
End;

{ l'expression de variable commencant en S[K] ('$' ou '@') : rend sa fin
  (position du dernier caractere) ou 0 si ce n'est pas une variable }
Function ScanVarExpr(Const S : AnsiString; K : LongInt; IsRx : Boolean) : LongInt;
Var P, Q, E, J : LongInt; Sig : Char; Inner : AnsiString; Ok : Boolean;
Begin
  Result := 0;
  Sig := S[K];
  P := K + 1;
  If P > Length(S) Then Exit;
  If (Sig = '$') And (S[P] = '#') And (P + 1 <= Length(S)) And ((S[P + 1] In ['{', '$']) Or IsIdStart(S[P + 1])) Then
  Begin
    { $#tableau, $#{expr}, $#$ref }
    Inc(P);
    If S[P] = '{' Then
    Begin
      Q := MatchBracket(S, P);
      If Q = 0 Then Exit;
      Result := Q;
      Exit;
    End;
    While (P <= Length(S)) And (S[P] = '$') Do Inc(P);
    If (P > Length(S)) Or Not IsIdStart(S[P]) Then Exit;
    While (P <= Length(S)) And (IsIdChar(S[P]) Or ((S[P] = ':') And (P + 2 <= Length(S)) And (S[P + 1] = ':') And IsIdStart(S[P + 2]))) Do
      If S[P] = ':' Then Inc(P, 2) Else Inc(P);
    Result := P - 1;
    Exit;
  End;
  If S[P] = '{' Then
  Begin
    Q := MatchBracket(S, P);
    If Q = 0 Then Exit;
    P := Q;
  End
  Else If (S[P] = '$') And (Sig = '$') And Not ((P + 1 <= Length(S)) And (IsIdStart(S[P + 1]) Or (S[P + 1] In ['{', '$', ':']))) Then
  Begin
    { $$ : numero du processus }
    If IsRx Then Exit;
  End
  Else
  Begin
    While (P <= Length(S)) And (S[P] = '$') Do Inc(P);
    If P > Length(S) Then Exit;
    If S[P] = '{' Then
    Begin
      Q := MatchBracket(S, P);
      If Q = 0 Then Exit;
      P := Q;
    End
    Else If IsIdStart(S[P]) Or ((S[P] = ':') And (P + 2 <= Length(S)) And (S[P + 1] = ':') And IsIdStart(S[P + 2])) Then
    Begin
      While (P <= Length(S)) And (IsIdChar(S[P]) Or ((S[P] = ':') And (P + 2 <= Length(S)) And (S[P + 1] = ':') And IsIdStart(S[P + 2]))) Do
        If S[P] = ':' Then Inc(P, 2) Else Inc(P);
      Dec(P);
    End
    Else If (Sig = '$') And (S[P] In ['0'..'9']) Then
    Begin
      While (P <= Length(S)) And (S[P] In ['0'..'9']) Do Inc(P);
      Dec(P);
    End
    Else If (Sig = '$') And (S[P] In ['&', '`', '''', '+', '!', '@', '/', ',', ';', '.', '0', ']', '\', '$', '<', '>', '(', ')', '[', ':', '?', '|']) And Not IsRx Then
    Begin
    End
    Else If (Sig = '$') And (S[P] = '-') And (P < Length(S)) And (S[P + 1] = '[') And Not IsRx Then
    Begin
    End
    Else If (Sig = '$') And (S[P] In ['&']) And IsRx Then
    Begin
    End
    Else If (Sig = '@') And (S[P] In ['-', '+']) And Not IsRx Then
    Begin
    End
    Else Exit;
  End;
  { indices }
  While P < Length(S) Do
  Begin
    Q := P + 1;
    If (S[Q] = '-') And (Q + 2 <= Length(S)) And (S[Q + 1] = '>') And (S[Q + 2] In ['[', '{']) Then
      Q := Q + 2;
    If S[Q] = '[' Then
    Begin
      E := MatchBracket(S, Q);
      If E = 0 Then Break;
      Inner := Copy(S, Q + 1, E - Q - 1);
      If IsRx Then
      Begin
        { dans une expression reguliere, [...] est une classe sauf pour un indice simple }
        Ok := (Inner <> '') And (Inner[1] In ['0'..'9', '$', '-']);
        If Ok Then
          For J := 1 To Length(Inner) Do
            If Not (Inner[J] In ['0'..'9', '$', '-', '_', 'A'..'Z', 'a'..'z', '#']) Then Ok := False;
        If Ok And (Inner[1] = '-') And (Length(Inner) > 1) And Not (Inner[2] In ['0'..'9']) Then Ok := False;
        If Not Ok Then Break;
      End
      Else If (Inner = '') Or (Inner[1] = ' ') Then Break;
      P := E;
    End
    Else If S[Q] = '{' Then
    Begin
      E := MatchBracket(S, Q);
      If E = 0 Then Break;
      If IsRx Then
      Begin
        Inner := Copy(S, Q + 1, E - Q - 1);
        Ok := True;
        For J := 1 To Length(Inner) Do
          If Not (Inner[J] In ['0'..'9', ',']) Then Ok := False;
        If Ok Then Break;
      End;
      P := E;
    End
    Else Break;
  End;
  Result := P;
End;

{ construit le noeud d'une chaine interpolee }
Function ParseInterp(Const S : AnsiString; IsRx : Boolean; BasePos : LongInt) : PNode;
Var K, E, NParts : LongInt; Lit : AnsiString; Parts : Array Of PNode; Expr : AnsiString;
    N, V : PNode; CaseStack : AnsiString; CaseStart : TIntArr; NextCase : Char; C : Char;
    K2 : LongInt;

  Procedure AddPart(P : PNode);
  Begin
    If NextCase <> #0 Then
    Begin
      P := ApplyCase(NextCase, P);
      NextCase := #0;
    End;
    SetLength(Parts, NParts + 1);
    Parts[NParts] := P;
    Inc(NParts);
  End;

  Procedure FlushLit;
  Begin
    If Lit = '' Then Exit;
    If NextCase <> #0 Then
    Begin
      If NextCase = 'u' Then Lit[1] := UpperCh(Lit[1])
      Else If NextCase = 'l' Then Lit[1] := LowerCh(Lit[1]);
      NextCase := #0;
    End;
    SetLength(Parts, NParts + 1);
    Parts[NParts] := NStr(Lit);
    Inc(NParts);
    Lit := '';
  End;

  Procedure CloseCase;
  Var St, J : LongInt; G : PNode; Kd : Char;
  Begin
    If CaseStack = '' Then Exit;
    FlushLit;
    Kd := CaseStack[Length(CaseStack)];
    St := CaseStart[Length(CaseStack) - 1];
    SetLength(CaseStack, Length(CaseStack) - 1);
    G := NewNode(opInterp);
    For J := St To NParts - 1 Do NAdd(G, Parts[J]);
    NParts := St;
    SetLength(Parts, NParts);
    G := ApplyCase(Kd, G);
    SetLength(Parts, NParts + 1);
    Parts[NParts] := G;
    Inc(NParts);
  End;

Begin
  NParts := 0;
  Lit := '';
  CaseStack := '';
  NextCase := #0;
  K := 1;
  While K <= Length(S) Do
  Begin
    C := S[K];
    If C = '\' Then
    Begin
      If K < Length(S) Then
      Begin
        Case S[K + 1] Of
          'U', 'L', 'Q', 'F' :
            Begin
              FlushLit;
              If (CaseStack <> '') And (S[K + 1] <> 'Q') And (CaseStack[Length(CaseStack)] In ['U', 'L']) Then CloseCase;
              CaseStack := CaseStack + S[K + 1];
              SetLength(CaseStart, Length(CaseStack));
              CaseStart[Length(CaseStack) - 1] := NParts;
              Inc(K, 2);
              Continue;
            End;
          'E' :
            Begin
              CloseCase;
              Inc(K, 2);
              Continue;
            End;
          'u', 'l' :
            Begin
              FlushLit;
              NextCase := S[K + 1];
              Inc(K, 2);
              Continue;
            End;
        End;
      End;
      If IsRx Then
      Begin
        { garder l'echappement tel quel pour le moteur d'expressions }
        Lit := Lit + C;
        If K < Length(S) Then Lit := Lit + S[K + 1];
        Inc(K, 2);
      End
      Else Lit := Lit + EscChar(S, K);
      Continue;
    End;
    If ((C = '$') Or (C = '@')) And (K < Length(S)) Then
    Begin
      E := ScanVarExpr(S, K, IsRx);
      If (E > K) Or ((E = K) And Not IsRx) Then
      Begin
        If E = K Then E := K + 1;
        Expr := Copy(S, K, E - K + 1);
        FlushLit;
        V := ParseSubExpr(Expr, BasePos);
        If C = '@' Then
        Begin
          N := NewNode(opFunc);
          N^.I := biJoin;
          NAdd(N, VarNode('$', '"'));
          NAdd(N, V);
          N^.J := 1;
          V := N;
        End;
        AddPart(V);
        K := E + 1;
        Continue;
      End;
    End;
    Lit := Lit + C;
    Inc(K);
  End;
  FlushLit;
  While CaseStack <> '' Do CloseCase;
  If NParts = 0 Then Result := NStr('')
  Else If (NParts = 1) And (Parts[0]^.Op = opConst) Then Result := Parts[0]
  Else
  Begin
    Result := NewNode(opInterp);
    For K2 := 0 To NParts - 1 Do NAdd(Result, Parts[K2]);
  End;
End;

{ ---- expressions ---- }

Var
  EndBlocks : Array Of PCV;
  InitBlocks : Array Of PCV;
  CompileDepth : LongInt;

Function RunCompileTimeCV(C : PCV; Const What : AnsiString) : Boolean; Forward;
Procedure CompileUse(Const Module : AnsiString; Args : PNode; NoImport, IsNo : Boolean; Const Ver : AnsiString); Forward;
Function ParseSubBody(Const Name : AnsiString; IsAnon : Boolean) : PCV; Forward;
Function ParseUnary : PNode; Forward;
Function ParseTernary : PNode; Forward;
Function ParseShift : PNode; Forward;
Function ParsePrimary : PNode; Forward;
Function ParseStatement : PNode; Forward;
Function ParseHashKey : PNode; Forward;
Function FindBiSimple(Const Name : AnsiString) : LongInt; Forward;
Function ParseSubExprBlock(Const Src : AnsiString; BasePos : LongInt) : PNode; Forward;
Function SnapLex : PLexSnap; Forward;
Function ParseSubscriptsOnList(N : PNode) : PNode; Forward;

{ le jeton courant (en mode terme) peut-il commencer un terme ? }
Function TermStarts : Boolean;
Begin
  PeekT;
  Case Tok.T Of
    tkNum, tkStr, tkVar, tkSigil, tkMatch, tkSubst, tkTrans, tkQr, tkQw, tkHeredoc, tkReadLine, tkFileTest :
      Result := True;
    tkIdent :
      Result := Not ((Tok.S = 'if') Or (Tok.S = 'unless') Or (Tok.S = 'while') Or (Tok.S = 'until') Or
        (Tok.S = 'for') Or (Tok.S = 'foreach') Or (Tok.S = 'or') Or (Tok.S = 'and') Or (Tok.S = 'xor') Or
        (Tok.S = 'x') Or (Tok.S = 'lt') Or (Tok.S = 'gt') Or (Tok.S = 'le') Or (Tok.S = 'ge') Or
        (Tok.S = 'eq') Or (Tok.S = 'ne') Or (Tok.S = 'cmp') Or (Tok.S = 'isa'));
    tkOp :
      Result := (Tok.S = '(') Or (Tok.S = '[') Or (Tok.S = '\') Or (Tok.S = '!') Or (Tok.S = '~') Or
        (Tok.S = '++') Or (Tok.S = '--') Or (Tok.S = '+') Or (Tok.S = '-') Or (Tok.S = '{') Or (Tok.S = '<');
  Else
    Result := False;
  End;
End;

{ le noeud est-il une liste (affectation de liste) ? }
Function IsListLHS(N : PNode) : Boolean;
Begin
  Result := False;
  If N = Nil Then Exit;
  Case N^.Op Of
    opList, opMyList, opPadAv, opPadHv, opGvAv, opGvHv, opRv2Av, opRv2Hv, opSlice, opHSlice,
    opKVHSlice, opKVASlice : Result := True;
    opMy : Result := N^.S[1] In ['@', '%'];
    opLocal : Result := IsListLHS(N^.A);
  End;
End;

Function MkFunc(Id : LongInt) : PNode;
Begin
  Result := NewNode(opFunc);
  Result^.I := Id;
  Result^.S2 := CurPkg;
End;

Function DefaultUnder : PNode;
Begin
  Result := VarNode('$', '_');
End;

{ handle nu : STDIN STDOUT STDERR et autres -> globe }
Function GlobNode(Const Name : AnsiString) : PNode;
Var Full : AnsiString;
Begin
  Result := NewNode(opGlob);
  If Name = 'DATA' Then Full := CurPkg + '::DATA'
  Else Full := QualifyName(Name);
  Result^.S := Full;
  Result^.Cache := SymGet(Full);
End;

Function IsFHFunc(Id : LongInt) : Boolean;
Begin
  Result := Id In [biOpen, biClose, biBinmode, biEof, biSeek, biTell, biRead, biSysread, biSyswrite,
    biOpendir, biReaddir, biClosedir, biRewinddir, biFileno, biFlock, biTruncate, biGetc, biSelect,
    biReadline, biSysopen, biSeekdir, biTelldir, biSysseek, biPipe, biStat, biLstat];
End;

{ arguments d'une fonction entre parentheses ou en operateur de liste }
Procedure ParseArgList(F : PNode; Paren : Boolean);
Var E : PNode; K : LongInt;
Begin
  If Paren Then
  Begin
    Advance;   { ( }
    If IsOpT(')') Then
    Begin
      Advance;
      Exit;
    End;
    E := ParseExpr;
    Expect(')');
  End
  Else
  Begin
    If Not TermStarts Then Exit;
    E := ParseExpr;
  End;
  If (E^.Op = opList) Then
  Begin
    For K := 0 To High(E^.L) Do NAdd(F, E^.L[K]);
  End
  Else NAdd(F, E);
End;

{ premier argument handle nu (open FH, close FH...) }
Procedure FixFHArg(F : PNode);
Begin
  If Length(F^.L) = 0 Then Exit;
  If F^.L[0]^.Op = opBareword Then F^.L[0] := GlobNode(F^.L[0]^.S)
  Else If (F^.L[0]^.Op = opCall) And (Length(F^.L[0]^.L) = 0) And (F^.L[0]^.I And 1 = 0) Then
    F^.L[0] := GlobNode(F^.L[0]^.S2);
End;

Function ParseBlockOrHashArg : PNode;
Begin
  Result := ParseBlock;
End;

{ print / printf / say : descripteur facultatif }
{ print MOT ... : le mot qui suit le jeton est-il le debut d'un terme
  (q qq qw qx suivis d'un delimiteur, ou une fonction / un mot qui n'est
  pas un operateur) ? }
Function TermWordAfterTok : Boolean;
Var P, Q : LongInt; W : AnsiString;
Begin
  Result := False;
  P := Tok.EndPos;
  While (P <= Length(LxSrc)) And (LxSrc[P] In [' ', #9, #10, #13]) Do Inc(P);
  If P = Tok.EndPos Then Exit;
  Q := P;
  While (Q <= Length(LxSrc)) And (LxSrc[Q] In ['A'..'Z', 'a'..'z', '0'..'9', '_']) Do Inc(Q);
  If Q = P Then Exit;
  If Not (LxSrc[P] In ['A'..'Z', 'a'..'z', '_']) Then Exit;
  W := Copy(LxSrc, P, Q - P);
  If (W = 'q') Or (W = 'qq') Or (W = 'qw') Or (W = 'qx') Then
  Begin
    Result := (Q <= Length(LxSrc)) And Not (LxSrc[Q] In ['=', ',', ';', ')']) ;
    Exit;
  End;
  If (W = 'x') Or (W = 'eq') Or (W = 'ne') Or (W = 'lt') Or (W = 'gt') Or (W = 'le') Or (W = 'ge') Or
     (W = 'cmp') Or (W = 'and') Or (W = 'or') Or (W = 'not') Or (W = 'xor') Or (W = 'if') Or
     (W = 'unless') Or (W = 'while') Or (W = 'until') Or (W = 'for') Or (W = 'foreach') Or (W = 'isa') Then Exit;
  Result := FindBiSimple(W) <> 0;
End;

Function SubKnown(Const Nm : AnsiString) : Boolean;
Var G : PGV;
Begin
  G := SymFind(QualifyName(Nm));
  Result := (G <> Nil) And (G^.Cv <> Nil);
End;

Function ParsePrintArgs(F : PNode) : PNode;
Var Paren : Boolean; C : Char; Save : TLexState; E : PNode;
Begin
  Result := F;
  Paren := IsOpT('(') And Not Tok.SpaceBefore Or (IsOpT('(') And True);
  Paren := IsOpT('(');
  If Paren Then Advance;
  PeekT;
  If (Tok.T = tkOp) And (Tok.S = '{') Then
  Begin
    { print {$fh} LISTE }
    Advance;
    F^.A := ParseExpr;
    Expect('}');
  End
  Else If (Tok.T = tkIdent) And ((Tok.S = 'STDOUT') Or (Tok.S = 'STDERR') Or (Tok.S = 'STDIN') Or
          ((UpperS(Tok.S) = Tok.S) And IsIdStart(Tok.S[1]) And (Pos('::', Tok.S) = 0) And
           (SymFind(QualifyName(Tok.S)) <> Nil) And (SymFind(QualifyName(Tok.S))^.Io <> Nil))) Then
  Begin
    C := CharAfterTok;
    If (C <> ',') And (C <> '(') And Not ((C = '-') And (CharAfterTok2 = '>')) And (C <> '=') Then
    Begin
      F^.A := GlobNode(Tok.S);
      Advance;
    End;
  End
  Else If (Tok.T = tkIdent) And (UpperS(Tok.S) = Tok.S) And IsIdStart(Tok.S[1]) And (Pos('::', Tok.S) = 0) And
          (FindBiSimple(Tok.S) = 0) And Not SubKnown(Tok.S) Then
  Begin
    C := CharAfterTok;
    If (C In ['"', '''', '$', '@', '0'..'9', '\']) Or ((C = '<') And (CharAfterTok2 = '<')) Or TermWordAfterTok Then
    Begin
      F^.A := GlobNode(Tok.S);
      Advance;
    End;
  End
  Else If (Tok.T = tkVar) And (Tok.S[1] = '$') And (Pos('::', Tok.S) = 0) Then
  Begin
    { print $fh LISTE : la variable est suivie d'un terme sans virgule }
    SaveLex(Save);
    Advance;
    PeekO;
    If (Tok.T In [tkStr, tkVar, tkNum, tkHeredoc, tkQw]) Or ((Tok.T = tkIdent) And Not IsWordOp(Tok.S) And
       (Tok.S <> 'if') And (Tok.S <> 'unless') And (Tok.S <> 'for') And (Tok.S <> 'foreach') And
       (Tok.S <> 'while') And (Tok.S <> 'until')) Then
    Begin
      RestoreLex(Save);
      PeekT;
      F^.A := VarNode('$', Copy(Tok.S, 2, Length(Tok.S)));
      Advance;
    End
    Else RestoreLex(Save);
  End;
  If Paren Then
  Begin
    If Not IsOpT(')') Then
    Begin
      E := ParseExpr;
      If E^.Op = opList Then F^.L := E^.L Else NAdd(F, E);
    End;
    Expect(')');
  End
  Else If TermStarts Then
  Begin
    E := ParseExpr;
    If E^.Op = opList Then F^.L := E^.L Else NAdd(F, E);
  End;
End;

Function FindBiSimple(Const Name : AnsiString) : LongInt;
Var C : LongInt;
Begin
  Result := FindBi(Name, C);
End;

{ compte une instruction de controle a sa place d'instruction }
Procedure MarkStmtCtl(N : PNode);
Begin
  If N = Nil Then Exit;
  If N^.Op = opReturn Then
  Begin
    Dec(SubCtlExpr);
    Inc(CtlStmts);
  End
  Else If (N^.Op = opNext) Or (N^.Op = opLast) Or (N^.Op = opRedo) Then
  Begin
    Dec(LoopCtlExpr);
    Inc(CtlStmts);
  End;
End;

Function IsCtlNode(N : PNode) : Boolean;
Begin
  Result := (N <> Nil) And (N^.Op In [opReturn, opNext, opLast, opRedo]);
End;

Function NegateNode(N : PNode) : PNode;
Begin
  Result := N1(opNot, N);
End;

Function StmtBlock(N : PNode) : PNode;
Begin
  Result := NewNode(opBlock);
  NAdd(Result, N);
End;

{ A or next  ->  unless (A) { next } }
Function ConvertCtl(E : PNode) : PNode;
Var Cond : PNode;
Begin
  Result := E;
  If E = Nil Then Exit;
  If (E^.Op In [opLogOr, opLogAnd, opDefOr]) And IsCtlNode(E^.B) Then
  Begin
    MarkStmtCtl(E^.B);
    Result := NewNode(opIf);
    Result^.Line := E^.Line;
    Cond := E^.A;
    If E^.Op = opLogOr Then Cond := NegateNode(Cond)
    Else If E^.Op = opDefOr Then
    Begin
      Cond := MkFunc(biDefined);
      NAdd(Cond, E^.A);
      Cond := NegateNode(Cond);
    End;
    NAdd(Result, Cond);
    NAdd(Result, StmtBlock(E^.B));
  End
  Else If IsCtlNode(E) Then MarkStmtCtl(E);
End;

{ bloc d'expression (do, eval, map, grep, sort) : les instructions de
  controle qu'il contient sortent par exception }
Procedure BlockCtlCheck(Before : LongInt; IsEval : Boolean);
Begin
  If CtlStmts > Before Then
  Begin
    Inc(LoopCtlExpr);
    If Not IsEval Then Inc(SubCtlExpr);
  End;
End;

{ sous-routine anonyme : noeud qui cree la fermeture a l'execution }
Function AnonSubNode : PNode;
Var C : PCV;
Begin
  Result := NewNode(opAnonSub);
  C := ParseSubBody('__ANON__', True);
  Result^.Cache := C;
End;

{ map / grep / sort }
Function ParseBlkFunc(Id : LongInt) : PNode;
Var F, E, B : PNode; Paren : Boolean; Before : LongInt; C : PCV;
Begin
  F := MkFunc(Id);
  Paren := IsOpT('(');
  If Paren Then Advance;
  PeekT;
  If (Tok.T = tkOp) And (Tok.S = '{') Then
  Begin
    Before := CtlStmts;
    B := ParseBlock;
    BlockCtlCheck(Before, False);
    F^.A := B;
    If IsOp(',') Then Advance;
  End
  Else If (Id = biSort) And (Tok.T = tkIdent) And (CharAfterTok <> '(') And (CharAfterTok <> ',') And
          Not ((Tok.S = 'keys') Or (Tok.S = 'values') Or (Tok.S = 'map') Or (Tok.S = 'grep') Or (Tok.S = 'reverse') Or
               (Tok.S = 'split') Or (Tok.S = 'uniq') Or (FindBiSimple(Tok.S) <> 0)) Then
  Begin
    { sort NOM LISTE }
    E := NewNode(opConst);
    If Pos('::', Tok.S) > 0 Then E^.V := MkStr(Tok.S) Else E^.V := MkStr(CurPkg + '::' + Tok.S);
    F^.B := E;
    Advance;
  End
  Else If (Id = biSort) And (Tok.T = tkVar) And (Tok.S[1] = '$') Then
  Begin
    { sort $sub LISTE (sans virgule) }
    E := VarNode('$', Copy(Tok.S, 2, Length(Tok.S)));
    Advance;
    PeekT;
    If (Tok.T In [tkVar, tkSigil]) Or ((Tok.T = tkIdent)) Or ((Tok.T = tkOp) And (Tok.S = '(')) Then
      F^.B := E
    Else
    Begin
      { c'etait le premier element de la liste }
      NAdd(F, E);
      If IsOp(',') Then
      Begin
        Advance;
        E := ParseExpr;
        If E^.Op = opList Then F^.L := E^.L Else NAdd(F, E);
      End;
      If Paren Then Expect(')');
      Result := F;
      Exit;
    End;
  End
  Else If Id <> biSort Then
  Begin
    { map EXPR, LISTE }
    E := ParseAssign();
    B := NewNode(opBlock);
    NAdd(B, E);
    F^.A := B;
    Expect(',');
  End;
  If Paren Then
  Begin
    If Not IsOpT(')') Then
    Begin
      E := ParseExpr;
      If E^.Op = opList Then F^.L := E^.L Else NAdd(F, E);
    End;
    Expect(')');
  End
  Else If TermStarts Then
  Begin
    E := ParseExpr;
    If E^.Op = opList Then F^.L := E^.L Else NAdd(F, E);
  End;
  Result := F;
  If C = Nil Then ;
End;

{ argument d'un operateur unaire nomme }
Function ParseUnaryArg(Cls : LongInt; Var Paren : Boolean) : PNode;
Begin
  Result := Nil;
  Paren := False;
  If IsOpT('(') Then
  Begin
    Paren := True;
    Advance;
    If IsOpT(')') Then
    Begin
      Advance;
      Exit;
    End;
    Result := ParseExpr;
    Expect(')');
    Exit;
  End;
  PeekT;
  If (Tok.T = tkMatch) And (Tok.Delim = '/') Then Exit;   { shift // 0 }
  If (Tok.T = tkOp) And ((Tok.S = '-') Or (Tok.S = '+') Or (Tok.S = '<') Or (Tok.S = '{')) Then
  Begin
    { 'shift - 1' : operateur ; 'abs -5' : argument }
    If (Tok.S = '-') And (Tok.EndPos <= Length(LxSrc)) And Not (LxSrc[Tok.EndPos] In [' ', #9]) And (Cls = pcU) Then
      Result := ParseShift;
    Exit;
  End;
  If Not TermStarts Then Exit;
  Result := ParseShift;
End;

{ appel d'une fonction integree }
Function ParseBuiltin(Const Name : AnsiString; Id, Cls : LongInt) : PNode;
Var F, A : PNode; Paren : Boolean; K : LongInt;
Begin
  F := MkFunc(Id);
  F^.S := Name;
  Result := F;
  Case Cls Of
    pcN :
      Begin
        If IsOpT('(') Then
        Begin
          Advance;
          If Not IsOpT(')') Then NAdd(F, ParseExpr);
          Expect(')');
        End;
      End;
    pcU, pcU0 :
      Begin
        A := ParseUnaryArg(Cls, Paren);
        If Paren Then F^.J := 1;
        If A <> Nil Then
        Begin
          If (A^.Op = opList) And (A^.I = 0) Then
          Begin
            For K := 0 To High(A^.L) Do NAdd(F, A^.L[K]);
          End
          Else NAdd(F, A);
        End;
        If (Length(F^.L) = 0) And (Cls = pcU) And (Id <> biChdir) Then NAdd(F, DefaultUnder);
        If IsFHFunc(Id) Then FixFHArg(F);
      End;
    pcL :
      Begin
        Paren := IsOpT('(');
        If Paren Then F^.J := 1;
        ParseArgList(F, Paren);
        If IsFHFunc(Id) Then FixFHArg(F);
      End;
    pcFH : ParsePrintArgs(F);
    pcBlk : Result := ParseBlkFunc(Id);
  End;
End;

{ split : le premier argument peut etre un motif }
Function ParseSplit : PNode;
Var F, E : PNode; Paren : Boolean; K : LongInt;
Begin
  F := MkFunc(biSplit);
  Paren := IsOpT('(');
  If Paren Then Advance;
  If Not (Paren And IsOpT(')')) And TermStarts Then
  Begin
    E := ParseExpr;
    If E^.Op = opList Then
    Begin
      For K := 0 To High(E^.L) Do NAdd(F, E^.L[K]);
    End
    Else NAdd(F, E);
  End;
  If Paren Then Expect(')');
  Result := F;
End;

{ variable (apres un sigil) sans indice : $$x, ${...}, @$x ... }
Function ParseDerefInner : PNode;
Begin
  PeekT;
  If (Tok.T = tkOp) And (Tok.S = '{') Then
  Begin
    Advance;
    Result := ParseStatements('}');
    If Length(Result^.L) = 1 Then Result := Result^.L[0]
    Else Result := N1(opDoBlock, Result);
    Expect('}');
  End
  Else If Tok.T = tkVar Then
  Begin
    Result := VarNode('$', Copy(Tok.S, 2, Length(Tok.S)));
    If Tok.S[1] <> '$' Then SynErr('');
    Advance;
  End
  Else If (Tok.T = tkSigil) And (Tok.S = '$') Then
  Begin
    Advance;
    Result := N1(opRv2Sv, ParseDerefInner());
  End
  Else
  Begin
    SynErr('');
    Result := Nil;
  End;
End;

{ indices apres un terme : [..] {..} -> ( ) ... }
Function ParseSubscripts(E : PNode; Subscripted : Boolean) : PNode;
Var N, K : PNode; Nm : AnsiString;
Begin
  Result := E;
  While True Do
  Begin
    PeekO;
    If (Tok.T = tkOp) And (Tok.S = '->') Then
    Begin
      Advance;
      PeekT;
      If (Tok.T = tkOp) And (Tok.S = '[') Then
      Begin
        Advance;
        N := NewNode(opElem);
        N^.A := N1(opRv2Av, Result);
        N^.B := ParseExpr;
        Expect(']');
        Result := N;
        Subscripted := True;
      End
      Else If (Tok.T = tkOp) And (Tok.S = '{') Then
      Begin
        Advance;
        N := NewNode(opHElem);
        N^.A := N1(opRv2Hv, Result);
        N^.B := ParseHashKey;
        Expect('}');
        Result := N;
        Subscripted := True;
      End
      Else If (Tok.T = tkOp) And (Tok.S = '(') Then
      Begin
        N := NewNode(opCallRef);
        N^.A := Result;
        ParseArgList(N, True);
        Result := N;
        Subscripted := True;
      End
      Else If (Tok.T = tkSigil) And (Tok.S = '@') Or ((Tok.T = tkOp) And (Tok.S = '@')) Then
      Begin
        { ->@* ou ->@[...] ->@{...} }
        Advance;
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '*') Then
        Begin
          Advance;
          Result := N1(opRv2Av, Result);
        End
        Else If (Tok.T = tkOp) And (Tok.S = '[') Then
        Begin
          Advance;
          N := NewNode(opSlice);
          N^.A := N1(opRv2Av, Result);
          N^.B := ParseExpr;
          Expect(']');
          Result := N;
        End
        Else If (Tok.T = tkOp) And (Tok.S = '{') Then
        Begin
          Advance;
          N := NewNode(opHSlice);
          N^.A := N1(opRv2Hv, Result);
          N^.B := ParseExpr;
          Expect('}');
          Result := N;
        End;
      End
      Else If (Tok.T = tkOp) And (Tok.S = '%') Or ((Tok.T = tkSigil) And (Tok.S = '%')) Then
      Begin
        Advance;
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '*') Then Advance;
        Result := N1(opRv2Hv, Result);
      End
      Else If (Tok.T = tkSigil) And (Tok.S = '$') Then
      Begin
        Advance;
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '*') Then Advance;
        Result := N1(opRv2Sv, Result);
      End
      Else If (Tok.T = tkVar) And (Tok.S = '$#') Or ((Tok.T = tkSigil) And (Tok.S = '$#')) Then
      Begin
        Advance;
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '*') Then Advance;
        Result := N1(opLastIdx, N1(opRv2Av, Result));
      End
      Else If ((Tok.T = tkOp) Or (Tok.T = tkSigil)) And (Tok.S = '&') Then
      Begin
        Advance;
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '*') Then Advance;
        Result := N1(opRv2Cv, Result);
      End
      Else If (Tok.T = tkIdent) Or ((Tok.T = tkVar) And (Tok.S[1] = '$')) Then
      Begin
        { appel de methode }
        N := NewNode(opMethod);
        N^.A := Result;
        N^.S2 := CurPkg;
        If Tok.T = tkIdent Then
        Begin
          N^.S := Tok.S;
          Advance;
        End
        Else
        Begin
          N^.B := VarNode('$', Copy(Tok.S, 2, Length(Tok.S)));
          Advance;
        End;
        If IsOp('(') Then ParseArgList(N, True);
        Result := N;
        Subscripted := True;
      End
      Else SynErr('');
    End
    Else If Subscripted And (Tok.T = tkOp) And (Tok.S = '[') Then
    Begin
      Advance;
      N := NewNode(opElem);
      N^.A := N1(opRv2Av, Result);
      N^.B := ParseExpr;
      Expect(']');
      Result := N;
    End
    Else If Subscripted And (Tok.T = tkOp) And (Tok.S = '{') Then
    Begin
      Advance;
      N := NewNode(opHElem);
      N^.A := N1(opRv2Hv, Result);
      N^.B := ParseHashKey;
      Expect('}');
      Result := N;
    End
    Else If Subscripted And (Tok.T = tkOp) And (Tok.S = '(') And (Result^.Op In [opElem, opHElem, opCallRef]) Then
    Begin
      { $h{code}(...) : appel implicite }
      N := NewNode(opCallRef);
      N^.A := Result;
      ParseArgList(N, True);
      Result := N;
    End
    Else Break;
  End;
  If (K = Nil) And (Nm = '') Then ;
End;

{ cle de hachage : mot nu ou -mot -> chaine ; sinon expression }
Function ParseHashKey : PNode;
Var Id : AnsiString; Neg : Boolean; P, Q, R : LongInt;
Begin
  { mot nu suivi dune accolade fermante : cle litterale (y, s, q... ne
    sont pas des operateurs ici) }
  If Not TokValid Or (Tok.Pos >= LxPos) Then
  Begin
    P := LxPos;
    While LxCh(P) In [' ', #9, #10, #13] Do Inc(P);
    Q := P;
    If LxCh(Q) = '-' Then Inc(Q);
    If IsIdStart(LxCh(Q)) Then
    Begin
      While IsIdChar(LxCh(Q)) Do Inc(Q);
      R := Q;
      While LxCh(R) In [' ', #9, #10, #13] Do Inc(R);
      If LxCh(R) = '}' Then
      Begin
        Id := Copy(LxSrc, P, Q - P);
        LxPos := R;
        TokValid := False;
        Result := NStr(Id);
        Exit;
      End;
    End;
  End;
  PeekT;
  Neg := False;
  If (Tok.T = tkOp) And (Tok.S = '-') And IsIdStart(LxCh(Tok.EndPos)) Then
  Begin
    Advance;
    PeekT;
    Neg := True;
  End;
  If (Tok.T = tkIdent) And (CharAfterTok = '}') Then
  Begin
    Id := Tok.S;
    Advance;
    If Neg Then Id := '-' + Id;
    Result := NStr(Id);
    Exit;
  End;
  If Neg Then Result := N1(opNeg, ParseExpr)
  Else Result := ParseExpr;
End;

{ elements de tableau / tranches apres une variable }
Function ParseVarTok : PNode;
Var S, Nm : AnsiString; N : PNode; Sig : Char; C : Char;
Begin
  S := Tok.S;
  Advance;
  Sig := S[1];
  If Copy(S, 1, 2) = '$#' Then
  Begin
    Nm := Copy(S, 3, Length(S));
    If Nm = '' Then Begin Result := NStr(''); Exit; End;
    Result := N1(opLastIdx, VarNode('@', Nm));
    Exit;
  End;
  Nm := Copy(S, 2, Length(S));
  Case Sig Of
    '$' :
      Begin
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '[') And (Nm <> '#') Then
        Begin
          Advance;
          N := NewNode(opElem);
          N^.A := VarNode('@', Nm);
          N^.B := ParseExpr;
          Expect(']');
          Result := ParseSubscripts(N, True);
        End
        Else If (Tok.T = tkOp) And (Tok.S = '{') Then
        Begin
          Advance;
          N := NewNode(opHElem);
          N^.A := VarNode('%', Nm);
          N^.B := ParseHashKey;
          Expect('}');
          Result := ParseSubscripts(N, True);
        End
        Else Result := ParseSubscripts(VarNode('$', Nm), False);
      End;
    '@' :
      Begin
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '[') Then
        Begin
          Advance;
          N := NewNode(opSlice);
          N^.A := VarNode('@', Nm);
          N^.B := ParseExpr;
          Expect(']');
          Result := N;
        End
        Else If (Tok.T = tkOp) And (Tok.S = '{') Then
        Begin
          Advance;
          N := NewNode(opHSlice);
          N^.A := VarNode('%', Nm);
          N^.B := ParseExpr;
          Expect('}');
          Result := N;
        End
        Else Result := VarNode('@', Nm);
      End;
    '%' :
      Begin
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '{') And Not Tok.SpaceBefore Then
        Begin
          Advance;
          N := NewNode(opKVHSlice);
          N^.A := VarNode('%', Nm);
          N^.B := ParseExpr;
          Expect('}');
          Result := N;
        End
        Else If (Tok.T = tkOp) And (Tok.S = '[') And Not Tok.SpaceBefore Then
        Begin
          Advance;
          N := NewNode(opKVASlice);
          N^.A := VarNode('@', Nm);
          N^.B := ParseExpr;
          Expect(']');
          Result := N;
        End
        Else Result := VarNode('%', Nm);
      End;
    '&' :
      Begin
        N := NewNode(opCall);
        If Pos('::', Nm) > 0 Then N^.S := Nm Else N^.S := CurPkg + '::' + Nm;
        If Copy(N^.S, 1, 2) = '::' Then N^.S := 'main' + N^.S;
        N^.S2 := Nm;
        N^.Cache := SymGet(N^.S);
        If IsOp('(') Then
        Begin
          ParseArgList(N, True);
          N^.I := 1 Or 4;
          Result := ParseSubscripts(N, True);
        End
        Else
        Begin
          N^.I := 2;
          Result := N;
        End;
      End;
    '*' :
      Begin
        Result := GlobNode(Nm);
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '{') Then
        Begin
          Advance;
          N := NewNode(opGlobSlot);
          N^.A := Result;
          N^.B := ParseHashKey;
          Expect('}');
          Result := N;
        End;
      End;
  Else
    Result := NStr('');
  End;
  If C = #0 Then ;
End;

{ $ @ % & * $# suivis d'une accolade ou d'une variable }
Function ParseSigilDeref : PNode;
Var Sig : AnsiString; Inner, N : PNode;
Begin
  Sig := Tok.S;
  Advance;
  Inner := ParseDerefInner;
  If Sig = '$' Then
  Begin
    PeekO;
    If (Tok.T = tkOp) And (Tok.S = '[') Then
    Begin
      Advance;
      N := NewNode(opElem);
      N^.A := N1(opRv2Av, Inner);
      N^.B := ParseExpr;
      Expect(']');
      Result := ParseSubscripts(N, True);
    End
    Else If (Tok.T = tkOp) And (Tok.S = '{') Then
    Begin
      Advance;
      N := NewNode(opHElem);
      N^.A := N1(opRv2Hv, Inner);
      N^.B := ParseHashKey;
      Expect('}');
      Result := ParseSubscripts(N, True);
    End
    Else Result := ParseSubscripts(N1(opRv2Sv, Inner), False);
  End
  Else If Sig = '@' Then
  Begin
    PeekO;
    If (Tok.T = tkOp) And (Tok.S = '[') Then
    Begin
      Advance;
      N := NewNode(opSlice);
      N^.A := N1(opRv2Av, Inner);
      N^.B := ParseExpr;
      Expect(']');
      Result := N;
    End
    Else If (Tok.T = tkOp) And (Tok.S = '{') Then
    Begin
      Advance;
      N := NewNode(opHSlice);
      N^.A := N1(opRv2Hv, Inner);
      N^.B := ParseExpr;
      Expect('}');
      Result := N;
    End
    Else Result := N1(opRv2Av, Inner);
  End
  Else If Sig = '%' Then Result := N1(opRv2Hv, Inner)
  Else If Sig = '$#' Then Result := N1(opLastIdx, N1(opRv2Av, Inner))
  Else If Sig = '*' Then Result := N1(opRv2Gv, Inner)
  Else
  Begin
    { & }
    N := NewNode(opCallRef);
    N^.A := Inner;
    If IsOp('(') Then ParseArgList(N, True)
    Else N^.I := 2;
    Result := N;
  End;
End;

{ my / our / local / state }
Function ParseDecl(Const Kind : AnsiString) : PNode;
Var N, L : PNode; S : AnsiString;
Begin
  If Kind = 'local' Then
  Begin
    N := NewNode(opLocal);
    N^.A := ParseTernary;
    Result := N;
    Exit;
  End;
  PeekT;
  { my Foo $x : type ignore }
  If Tok.T = tkIdent Then Advance;
  PeekT;
  If (Tok.T = tkOp) And (Tok.S = '(') Then
  Begin
    Advance;
    L := NewNode(opMyList);
    L^.I := 1;
    While Not IsOpT(')') Do
    Begin
      PeekT;
      If Tok.T = tkVar Then
      Begin
        S := Tok.S;
        Advance;
        NAdd(L, DeclareVar(S, Kind));
      End
      Else If (Tok.T = tkIdent) And (Tok.S = 'undef') Then
      Begin
        Advance;
        NAdd(L, MkFunc(biUndef));
      End
      Else SynErr('');
      If IsOpT(',') Then Advance;
    End;
    Advance;
    If Kind = 'our' Then L^.Op := opList;
    Result := L;
    Exit;
  End;
  If Tok.T <> tkVar Then SynErr('');
  S := Tok.S;
  Advance;
  Result := DeclareVar(S, Kind);
End;

{ noeud de motif : constante ou interpolation (ou expression dynamique) }
Function PatNode(Const Raw : AnsiString; Interp : Boolean) : PNode;
Begin
  If Interp Then Result := ParseInterp(Raw, True, Tok.Pos)
  Else Result := NStr(Raw);
End;

{ tr/// : listes de caracteres developpees }
Function TrExpand(Const S : AnsiString) : AnsiString;
Var K, J, A, B : LongInt; T : AnsiString; Ch : AnsiString;
Begin
  T := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '\' Then
    Begin
      If (K < Length(S)) And (S[K + 1] = '-') Then
      Begin
        Ch := '-';
        Inc(K, 2);
      End
      Else If (K < Length(S)) And (S[K + 1] = '\') Then
      Begin
        Ch := '\';
        Inc(K, 2);
      End
      Else Ch := EscChar(S, K);
    End
    Else
    Begin
      Ch := S[K];
      Inc(K);
    End;
    If (K <= Length(S) - 1) And (S[K] = '-') And (Ch <> '') Then
    Begin
      Inc(K);
      A := Ord(Ch[1]);
      If S[K] = '\' Then Ch := EscChar(S, K) Else Begin Ch := S[K]; Inc(K); End;
      B := Ord(Ch[1]);
      For J := A To B Do T := T + Chr(J);
    End
    Else T := T + Ch;
  End;
  Result := T;
End;

Function ParseReadLine(Const Inner : AnsiString) : PNode;
Var N : PNode; S : AnsiString;
Begin
  S := TrimS(Inner);
  If (S = '') Or (S = 'STDIN') Or (S = 'ARGV') Or ((S <> '') And IsIdStart(S[1]) And (Pos('.', S) = 0) And (Pos('*', S) = 0) And (Pos('/', S) = 0)) Then
  Begin
    N := NewNode(opReadLine);
    If S = '' Then S := 'ARGV';
    N^.S := S;
    N^.A := GlobNode(S);
  End
  Else If (S[1] = '$') And (Pos(' ', S) = 0) And (Length(S) > 1) And IsIdStart(S[2]) Then
  Begin
    N := NewNode(opReadLine);
    N^.A := VarNode('$', Copy(S, 2, Length(S)));
  End
  Else
  Begin
    N := NewNode(opGlobPat);
    N^.B := ParseInterp(S, False, Tok.Pos);
  End;
  Result := N;
End;

{ appel d'une sous-routine definie par l'utilisateur (ou mot nu) }
Function ParseUserCall(Const Id : AnsiString) : PNode;
Var Full : AnsiString; G : PGV; N, E : PNode; Proto : AnsiString; HasProto : Boolean; C : Char; K : LongInt;
    Paren : Boolean;
Begin
  If Pos('::', Id) > 0 Then Full := Id Else Full := CurPkg + '::' + Id;
  If Copy(Full, 1, 2) = '::' Then Full := 'main' + Full;
  G := SymFind(Full);
  If (G = Nil) And (Pos('::', Id) = 0) And (CurPkg <> 'main') Then
  Begin
    { fonctions de CORE::GLOBAL / importees dans main ? non : seulement le paquet }
  End;
  HasProto := (G <> Nil) And (G^.Cv <> Nil) And G^.Cv^.HasProto;
  If HasProto Then Proto := G^.Cv^.Proto Else Proto := '';
  N := NewNode(opCall);
  N^.S := Full;
  N^.S2 := Id;
  N^.Cache := SymGet(Full);
  PeekO;
  Paren := (Tok.T = tkOp) And (Tok.S = '(');
  If Paren Then
  Begin
    N^.I := 1;
    ParseArgList(N, True);
    Result := ParseSubscripts(N, True);
    Exit;
  End;
  If HasProto And (Proto = '') Then
  Begin
    { constante }
    Result := N;
    Exit;
  End;
  If HasProto And (Proto <> '') And (Proto[1] = '&') Then
  Begin
    PeekT;
    If (Tok.T = tkOp) And (Tok.S = '{') Then
    Begin
      { try { ... } catch { ... } ; first { ... } @liste }
      E := NewNode(opAnonSub);
      E^.Cache := ParseSubBody('__ANON__', True);
      NAdd(N, E);
      If (Proto = '&') Or (Proto = '&;') Then
      Begin
        Result := N;
        Exit;
      End;
      { f { ... } , 2 : la virgule termine l'appel (comme perl) }
      If IsOp(',') Then
      Begin
        Result := N;
        Exit;
      End;
      If TermStarts Then
      Begin
        E := ParseExpr;
        If E^.Op = opList Then
        Begin
          For K := 0 To High(E^.L) Do NAdd(N, E^.L[K]);
        End
        Else NAdd(N, E);
      End;
      Result := N;
      Exit;
    End;
  End;
  If HasProto And ((Proto = '$') Or (Proto = ';$') Or (Proto = '_')) Then
  Begin
    E := ParseUnaryArg(pcU0, Paren);
    If E <> Nil Then NAdd(N, E);
    Result := N;
    Exit;
  End;
  PeekT;
  { mot nu suivi de => ou utilise comme nom de classe }
  If (G <> Nil) And (G^.Cv <> Nil) Then
  Begin
    C := #0;
    If TermStarts And Not ((Tok.T = tkOp) And ((Tok.S = '-') Or (Tok.S = '+') Or (Tok.S = '<') Or (Tok.S = '{') Or (Tok.S = '['))) Then
    Begin
      ParseArgList(N, False);
    End;
    Result := N;
    Exit;
  End;
  { sous-routine inconnue a la compilation }
  If (Tok.T In [tkStr, tkNum, tkVar, tkHeredoc, tkQw]) And Not ((Tok.T = tkVar) And (Tok.S[1] = '%')) Then
  Begin
    ParseArgList(N, False);
    Result := N;
    Exit;
  End;
  Result := NewNode(opBareword);
  Result^.S := Id;
  Result^.S2 := Full;
  Result^.Cache := N^.Cache;
End;

Function ParsePrimary : PNode;
Var N, E, B : PNode; Id, S : AnsiString; Cls, BId, K : LongInt; Paren : Boolean; Save : TLexState;
    Before : LongInt; V : TValue; C : Char;
Begin
  PeekT;
  Case Tok.T Of
    tkNum :
      Begin
        Result := NConst(Tok.NV);
        Advance;
      End;
    tkStr, tkHeredoc :
      Begin
        If Tok.Interp Then Result := ParseInterp(Tok.S, False, Tok.Pos)
        Else Result := NStr(Tok.S);
        If Tok.S3 = '`' Then Result := N1(opBacktick, Result);
        Advance;
      End;
    tkQw :
      Begin
        N := NList;
        N^.I := 1;
        S := Tok.S;
        K := 1;
        While K <= Length(S) Do
        Begin
          While (K <= Length(S)) And (S[K] In [' ', #9, #10, #13]) Do Inc(K);
          If K > Length(S) Then Break;
          Id := '';
          While (K <= Length(S)) And Not (S[K] In [' ', #9, #10, #13]) Do
          Begin
            Id := Id + S[K];
            Inc(K);
          End;
          NAdd(N, NStr(Id));
        End;
        Advance;
        Result := N;
        PeekO;
        If (Tok.T = tkOp) And (Tok.S = '[') Then
        Begin
          Advance;
          E := NewNode(opListSlice);
          E^.A := Result;
          E^.B := ParseExpr;
          Expect(']');
          Result := E;
        End;
      End;
    tkMatch :
      Begin
        N := NewNode(opMatch);
        N^.B := PatNode(Tok.S, Tok.Interp);
        N^.S := Tok.S3;
        Advance;
        Result := N;
      End;
    tkQr :
      Begin
        N := NewNode(opQr);
        N^.B := PatNode(Tok.S, Tok.Interp);
        N^.S := Tok.S3;
        Advance;
        Result := N;
      End;
    tkSubst :
      Begin
        N := NewNode(opSubst);
        N^.B := PatNode(Tok.S, Tok.Interp);
        N^.S := Tok.S3;
        If Pos('e', Tok.S3) > 0 Then
        Begin
          S := Tok.S2;
          Advance;
          N^.C := ParseSubExprBlock(S, Tok.Pos);
          If Pos('ee', N^.S) > 0 Then
          Begin
            E := NewNode(opEvalStr);
            E^.A := N^.C;
            E^.Cache := SnapLex;
            N^.C := E;
          End;
        End
        Else
        Begin
          If Tok.Delim = '''' Then N^.C := NStr(Tok.S2)
          Else N^.C := ParseInterp(Tok.S2, False, Tok.Pos);
          Advance;
        End;
        Result := N;
      End;
    tkTrans :
      Begin
        N := NewNode(opTrans);
        N^.S := TrExpand(Tok.S);
        N^.S2 := TrExpand(Tok.S2);
        N^.CacheS := Tok.S3;
        Advance;
        Result := N;
      End;
    tkReadLine :
      Begin
        Result := ParseReadLine(Tok.S);
        Advance;
      End;
    tkFileTest :
      Begin
        N := NewNode(opFileTest);
        N^.S := Tok.S;
        Advance;
        PeekT;
        If (Tok.T = tkIdent) And (UpperS(Tok.S) = Tok.S) And (Tok.S <> 'STDIN') And (CharAfterTok <> '(') And
           (FindBiSimple(Tok.S) = 0) Then
        Begin
          N^.A := GlobNode(Tok.S);
          Advance;
        End
        Else If (Tok.T = tkIdent) And ((Tok.S = 'STDIN') Or (Tok.S = 'STDOUT') Or (Tok.S = 'STDERR')) Then
        Begin
          N^.A := GlobNode(Tok.S);
          Advance;
        End
        Else If TermStarts And Not ((Tok.T = tkOp) And ((Tok.S = '-') Or (Tok.S = '+') Or (Tok.S = '<'))) Then
          N^.A := ParseUnary
        Else N^.A := DefaultUnder;
        Result := N;
      End;
    tkVar : Result := ParseVarTok;
    tkSigil : Result := ParseSigilDeref;
    tkOp :
      Begin
        If Tok.S = '(' Then
        Begin
          Advance;
          If IsOpT(')') Then
          Begin
            Advance;
            N := NList;
            N^.I := 1;
          End
          Else
          Begin
            E := ParseExpr;
            Expect(')');
            If E^.Op = opList Then N := E
            Else
            Begin
              N := NList;
              NAdd(N, E);
            End;
            N^.I := 1;
          End;
          PeekO;
          If (Tok.T = tkOp) And (Tok.S = '[') Then
          Begin
            Advance;
            E := NewNode(opListSlice);
            E^.A := N;
            E^.B := ParseExpr;
            Expect(']');
            Result := E;
          End
          Else If (Length(N^.L) = 1) And (Tok.T = tkOp) And (Tok.S = '->') Then
            Result := ParseSubscripts(N^.L[0], True)
          Else If (Length(N^.L) = 1) And Not IsListLHS(N^.L[0]) And Not (N^.L[0]^.Op In [opMy, opLocal]) Then
          Begin
            { (expr) garde la marque de parentheses pour x et = }
            Result := N;
          End
          Else Result := N;
        End
        Else If Tok.S = '[' Then
        Begin
          Advance;
          N := NewNode(opAnonArray);
          If Not IsOpT(']') Then N^.A := ParseExpr;
          Expect(']');
          Result := ParseSubscripts(N, False);
        End
        Else If Tok.S = '{' Then
        Begin
          Advance;
          N := NewNode(opAnonHash);
          If Not IsOpT('}') Then N^.A := ParseExpr;
          Expect('}');
          Result := ParseSubscripts(N, False);
        End
        Else If Tok.S = '<' Then
        Begin
          SynErr('');
          Result := Nil;
        End
        Else If Tok.S = '...' Then
        Begin
          Advance;
          Result := NewNode(opYada);
        End
        Else
        Begin
          SynErr('');
          Result := Nil;
        End;
      End;
    tkIdent :
      Begin
        Id := Tok.S;
        { mot nu suivi de => : chaine }
        If (CharAfterTok = '=') And (CharAfterTok2 = '>') Then
        Begin
          Advance;
          Result := NStr(Id);
          Exit;
        End;
        { Classe->methode, Classe:: }
        If (CharAfterTok = '-') And (CharAfterTok2 = '>') And (FindBiSimple(Id) = 0) Then
        Begin
          Advance;
          If (Id = '__PACKAGE__') Then Result := NStr(CurPkg)
          Else If (Id = 'SUPER') Then Result := NStr(CurPkg)
          Else Result := NStr(Id);
          Result := ParseSubscripts(Result, False);
          Exit;
        End;
        If (Length(Id) > 2) And (Copy(Id, Length(Id) - 1, 2) = '::') Then
        Begin
          Advance;
          Result := NStr(Copy(Id, 1, Length(Id) - 2));
          Exit;
        End;
        If Id = '__PACKAGE__' Then Begin Advance; Result := NStr(CurPkg); Exit; End;
        If Id = 'not' Then
        Begin
          { not en position de terme : my $f = not eval {...}; f(not $x) }
          Advance;
          If IsOpT('(') And (CharAfterTok = ')') Then
          Begin
            Advance; Advance;
            Result := N1(opNot, NConst(UndefV));
            Exit;
          End;
          Result := N1(opNot, ParseAssign());
          Exit;
        End;
        If Id = '__FILE__' Then Begin Advance; Result := NStr(FileName(LxFile)); Exit; End;
        If Id = '__LINE__' Then Begin Result := NConst(MkInt(CurLine)); Advance; Exit; End;
        If Id = '__SUB__' Then Begin Advance; Result := MkFunc(biCaller); Result^.J := 99; Exit; End;
        If (Id = 'my') Or (Id = 'our') Or (Id = 'local') Or (Id = 'state') Then
        Begin
          Advance;
          Result := ParseDecl(Id);
          Exit;
        End;
        If Id = 'sub' Then
        Begin
          Advance;
          Result := AnonSubNode;
          Result := ParseSubscripts(Result, False);
          Exit;
        End;
        If Id = 'do' Then
        Begin
          Advance;
          If IsOpT('{') Then
          Begin
            Before := CtlStmts;
            B := ParseBlock;
            BlockCtlCheck(Before, False);
            Result := N1(opDoBlock, B);
          End
          Else
          Begin
            Result := N1(opDoFile, ParseUnary());
          End;
          Exit;
        End;
        If Id = 'eval' Then
        Begin
          Advance;
          If IsOpT('{') Then
          Begin
            Before := CtlStmts;
            B := ParseBlock;
            BlockCtlCheck(Before, True);
            Result := N1(opEvalBlock, B);
          End
          Else
          Begin
            N := NewNode(opEvalStr);
            E := ParseUnaryArg(pcU, Paren);
            If E = Nil Then E := DefaultUnder;
            N^.A := E;
            N^.Cache := SnapLex;
            Result := N;
          End;
          Exit;
        End;
        If Id = 'return' Then
        Begin
          Advance;
          N := NewNode(opReturn);
          If TermStarts Then N^.A := ParseExpr;
          Inc(SubCtlExpr);
          Result := N;
          Exit;
        End;
        If (Id = 'next') Or (Id = 'last') Or (Id = 'redo') Then
        Begin
          Advance;
          If Id = 'next' Then N := NewNode(opNext)
          Else If Id = 'last' Then N := NewNode(opLast)
          Else N := NewNode(opRedo);
          PeekT;
          If (Tok.T = tkIdent) And (UpperS(Tok.S) = Tok.S) And Not IsWordOp(Tok.S) And (Tok.S <> 'if') Then
          Begin
            N^.S := Tok.S;
            Advance;
          End;
          Inc(LoopCtlExpr);
          Result := N;
          Exit;
        End;
        If Id = 'goto' Then
        Begin
          Advance;
          N := NewNode(opGoto);
          N^.A := ParseUnary;
          Inc(SubCtlExpr);
          Result := N;
          Exit;
        End;
        If (Id = 'split') Then
        Begin
          Advance;
          Result := ParseSplit;
          Exit;
        End;
        If (Id = 'new') And Not ((SymFind(QualifyName('new')) <> Nil) And (SymFind(QualifyName('new'))^.Cv <> Nil)) Then
        Begin
          { new Classe(args) : syntaxe indirecte }
          SaveLex(Save);
          Advance;
          PeekT;
          If (Tok.T = tkIdent) And (IsIdStart(Tok.S[1])) And ((UpCase(Tok.S[1]) = Tok.S[1]) Or (Pos('::', Tok.S) > 0)) Then
          Begin
            N := NewNode(opMethod);
            N^.A := NStr(Tok.S);
            N^.S := 'new';
            N^.S2 := CurPkg;
            Advance;
            If IsOp('(') Then ParseArgList(N, True);
            Result := N;
            Exit;
          End;
          RestoreLex(Save);
        End;
        If (Id = 'CORE') Or (Copy(Id, 1, 6) = 'CORE::') Then
        Begin
          If Copy(Id, 1, 6) = 'CORE::' Then Id := Copy(Id, 7, Length(Id));
          If Copy(Id, 1, 8) = 'GLOBAL::' Then Id := Copy(Id, 9, Length(Id));
        End;
        BId := FindBi(Id, Cls);
        If (BId <> 0) And Not ((SymFind(CurPkg + '::' + Id) <> Nil) And (SymFind(CurPkg + '::' + Id)^.Cv <> Nil) And
            (SymFind(CurPkg + '::' + Id)^.Cv^.Defined) And (Id <> 'print') And (Id <> 'push') And (Id <> 'die')) Then
        Begin
          Advance;
          Result := ParseBuiltin(Id, BId, Cls);
          If Not (Cls In [pcBlk, pcFH]) Then Result := ParseSubscriptsOnList(Result);
          Exit;
        End;
        If (Id = 'qw') Then SynErr('');
        Advance;
        Result := ParseUserCall(Id);
      End;
  Else
    Begin
      SynErr('');
      Result := Nil;
    End;
  End;
  If (V.K = 0) And (C = #0) Then ;
End;

{ (fonction(...))[...] n'existe pas sans parentheses ; garde le noeud }
Function ParseSubscriptsOnList(N : PNode) : PNode;
Begin
  Result := N;
  If (N^.J = 1) Then
  Begin
    PeekO;
    If (Tok.T = tkOp) And (Tok.S = '->') Then Result := ParseSubscripts(N, True);
  End;
End;

{ s///e : remplacement analyse comme du code }
Function ParseSubExprBlock(Const Src : AnsiString; BasePos : LongInt) : PNode;
Var S : TLexState;
Begin
  SaveLex(S);
  LxSrc := Src;
  LxPos := 1;
  LxHdNL := 0; LxHdSkip := 0;
  LxBase := BasePos;
  TokValid := False;
  Result := ParseStatements('');
  RestoreLex(S);
  Result := N1(opDoBlock, Result);
End;

{ copie de la portee lexicale (eval CHAINE) }
Function SnapLex : PLexSnap;
Var K : LongInt;
Begin
  New(Result);
  FillChar(Result^, SizeOf(TLexSnap), 0);
  SetLength(Result^.Ents, LexTop);
  For K := 0 To LexTop - 1 Do Result^.Ents[K] := LexEnts[K];
  Result^.N := LexTop;
  Result^.Pkg := CurPkg;
  Result^.Strict := StrictFlags;
  Result^.Level := CompLevel;
  Result^.Info := CompSubs[CompLevel];
End;

Function ParsePostfixOps : PNode;
Var E : PNode;
Begin
  E := ParsePrimary;
  PeekO;
  If (Tok.T = tkOp) And (Tok.S = '++') Then
  Begin
    Advance;
    E := N1(opPostInc, E);
  End
  Else If (Tok.T = tkOp) And (Tok.S = '--') Then
  Begin
    Advance;
    E := N1(opPostDec, E);
  End;
  Result := E;
End;

Function ParseIncDec : PNode;
Begin
  PeekT;
  If (Tok.T = tkOp) And (Tok.S = '++') Then
  Begin
    Advance;
    Result := N1(opPreInc, ParseIncDec());
  End
  Else If (Tok.T = tkOp) And (Tok.S = '--') Then
  Begin
    Advance;
    Result := N1(opPreDec, ParseIncDec());
  End
  Else Result := ParsePostfixOps;
End;

Function ParsePow : PNode;
Var L : PNode;
Begin
  L := ParseIncDec;
  If IsOp('**') Then
  Begin
    Advance;
    Result := NBin(boPow, L, ParseUnary);
  End
  Else Result := L;
End;

Function ParseUnary : PNode;
Var E : PNode; Id : AnsiString;
Begin
  PeekT;
  If Tok.T = tkOp Then
  Begin
    If Tok.S = '!' Then
    Begin
      Advance;
      Result := N1(opNot, ParseUnary());
      Exit;
    End;
    If Tok.S = '~' Then
    Begin
      Advance;
      Result := N1(opBitNot, ParseUnary());
      Exit;
    End;
    If Tok.S = '\' Then
    Begin
      Advance;
      Result := N1(opRefGen, ParseUnary());
      Exit;
    End;
    If Tok.S = '-' Then
    Begin
      Advance;
      PeekT;
      If (Tok.T = tkIdent) And (FindBiSimple(Tok.S) = 0) And Not ((SymFind(QualifyName(Tok.S)) <> Nil) And
         (SymFind(QualifyName(Tok.S))^.Cv <> Nil)) Then
      Begin
        Id := Tok.S;
        Advance;
        Result := NStr('-' + Id);
        Exit;
      End;
      E := ParseUnary();
      If (E^.Op = opConst) And (E^.V.K = vkInt) Then
      Begin
        E^.V.I := -E^.V.I;
        Result := E;
      End
      Else If (E^.Op = opConst) And (E^.V.K = vkNum) Then
      Begin
        E^.V.N := -E^.V.N;
        Result := E;
      End
      Else Result := N1(opNeg, E);
      Exit;
    End;
    If Tok.S = '+' Then
    Begin
      Advance;
      Result := ParseUnary();
      Exit;
    End;
  End;
  Result := ParsePow;
End;

{ =~ et !~ }
Function ParseBind : PNode;
Var L, R, N : PNode; Neg : Boolean;
Begin
  L := ParseUnary;
  While IsOp('=~') Or IsOp('!~') Do
  Begin
    Neg := Tok.S = '!~';
    Advance;
    R := ParseUnary();
    If R^.Op In [opMatch, opSubst, opTrans] Then
    Begin
      R^.A := L;
      N := R;
    End
    Else
    Begin
      { motif dynamique : $x =~ $re }
      N := NewNode(opMatch);
      N^.A := L;
      N^.B := R;
      N^.Fl := 2;
    End;
    If Neg Then N := N1(opNot, N);
    L := N;
  End;
  Result := L;
End;

Function ParseMul : PNode;
Var L : PNode; Op : AnsiString;
Begin
  L := ParseBind;
  While True Do
  Begin
    PeekO;
    If Tok.T <> tkOp Then Break;
    Op := Tok.S;
    If Op = '*' Then Begin Advance; L := NBin(boMul, L, ParseBind); End
    Else If Op = '/' Then Begin Advance; L := NBin(boDiv, L, ParseBind); End
    Else If Op = '%' Then Begin Advance; L := NBin(boMod, L, ParseBind); End
    Else If Op = 'x' Then
    Begin
      Advance;
      L := N2(opRepeat, L, ParseBind);
      If (L^.A^.Op = opList) And (L^.A^.I = 1) Then L^.J := 1;
      If L^.A^.Op = opListSlice Then ;
    End
    Else Break;
  End;
  Result := L;
End;

Function ParseAdd : PNode;
Var L : PNode; Op : AnsiString;
Begin
  L := ParseMul;
  While True Do
  Begin
    PeekO;
    If Tok.T <> tkOp Then Break;
    Op := Tok.S;
    If Op = '+' Then Begin Advance; L := NBin(boAdd, L, ParseMul); End
    Else If Op = '-' Then Begin Advance; L := NBin(boSub, L, ParseMul); End
    Else If Op = '.' Then Begin Advance; L := NBin(boConcat, L, ParseMul); End
    Else Break;
  End;
  Result := L;
End;

Function ParseShift : PNode;
Var L : PNode;
Begin
  L := ParseAdd;
  While True Do
  Begin
    If IsOp('<<') Then Begin Advance; L := NBin(boShl, L, ParseAdd); End
    Else If IsOp('>>') Then Begin Advance; L := NBin(boShr, L, ParseAdd); End
    Else Break;
  End;
  Result := L;
End;

Function ParseRel : PNode;
Var L : PNode; Op : AnsiString; Bo : LongInt;
Begin
  L := ParseShift;
  While True Do
  Begin
    PeekO;
    If Tok.T <> tkOp Then Break;
    Op := Tok.S;
    If Op = '<' Then Bo := boNumLt
    Else If Op = '>' Then Bo := boNumGt
    Else If Op = '<=' Then Bo := boNumLe
    Else If Op = '>=' Then Bo := boNumGe
    Else If Op = 'lt' Then Bo := boStrLt
    Else If Op = 'gt' Then Bo := boStrGt
    Else If Op = 'le' Then Bo := boStrLe
    Else If Op = 'ge' Then Bo := boStrGe
    Else If Op = 'isa' Then Bo := boIsa
    Else Break;
    Advance;
    If Bo = boIsa Then
    Begin
      PeekT;
      If Tok.T = tkIdent Then
      Begin
        L := NBin(Bo, L, NStr(Tok.S));
        Advance;
        Continue;
      End;
    End;
    L := NBin(Bo, L, ParseShift);
  End;
  Result := L;
End;

Function ParseEq : PNode;
Var L : PNode; Op : AnsiString; Bo : LongInt;
Begin
  L := ParseRel;
  While True Do
  Begin
    PeekO;
    If Tok.T <> tkOp Then Break;
    Op := Tok.S;
    If Op = '==' Then Bo := boNumEq
    Else If Op = '!=' Then Bo := boNumNe
    Else If Op = '<=>' Then Bo := boNumCmp
    Else If Op = 'eq' Then Bo := boStrEq
    Else If Op = 'ne' Then Bo := boStrNe
    Else If Op = 'cmp' Then Bo := boStrCmp
    Else If Op = '~~' Then Bo := boSmart
    Else Break;
    Advance;
    L := NBin(Bo, L, ParseRel);
  End;
  Result := L;
End;

Function ParseBitAnd : PNode;
Var L : PNode;
Begin
  L := ParseEq;
  While IsOp('&') Do
  Begin
    Advance;
    L := NBin(boBitAnd, L, ParseEq);
  End;
  Result := L;
End;

Function ParseBitOr : PNode;
Var L : PNode;
Begin
  L := ParseBitAnd;
  While True Do
  Begin
    If IsOp('|') Then Begin Advance; L := NBin(boBitOr, L, ParseBitAnd); End
    Else If IsOp('^') Then Begin Advance; L := NBin(boBitXor, L, ParseBitAnd); End
    Else Break;
  End;
  Result := L;
End;

Function ParseAndAnd : PNode;
Var L : PNode;
Begin
  L := ParseBitOr;
  While IsOp('&&') Do
  Begin
    Advance;
    L := N2(opLogAnd, L, ParseBitOr);
  End;
  Result := L;
End;

Function ParseOrOr : PNode;
Var L : PNode;
Begin
  L := ParseAndAnd;
  While True Do
  Begin
    If IsOp('||') Then Begin Advance; L := N2(opLogOr, L, ParseAndAnd); End
    Else If IsOp('//') Then Begin Advance; L := N2(opDefOr, L, ParseAndAnd); End
    Else Break;
  End;
  Result := L;
End;

Var
  FlipFlopCount : LongInt;

Function ParseRange : PNode;
Var L : PNode;
Begin
  L := ParseOrOr;
  If IsOp('..') Or IsOp('...') Then
  Begin
    If Tok.S = '...' Then
    Begin
      Advance;
      L := N2(opRange, L, ParseOrOr);
      L^.J := 1;
    End
    Else
    Begin
      Advance;
      L := N2(opRange, L, ParseOrOr);
    End;
    Inc(FlipFlopCount);
    L^.I := FlipFlopCount;
  End;
  Result := L;
End;

Function ParseTernary : PNode;
Var C, A, B, N : PNode;
Begin
  C := ParseRange;
  If IsOp('?') Then
  Begin
    Advance;
    A := ParseAssign;
    Expect(':');
    B := ParseAssign;
    N := NewNode(opCond);
    N^.A := C;
    N^.B := A;
    N^.C := B;
    Result := N;
  End
  Else Result := C;
End;

Function AssignOp(Const S : AnsiString) : LongInt;
Begin
  If S = '=' Then Result := 0
  Else If S = '+=' Then Result := boAdd
  Else If S = '-=' Then Result := boSub
  Else If S = '*=' Then Result := boMul
  Else If S = '/=' Then Result := boDiv
  Else If S = '%=' Then Result := boMod
  Else If S = '**=' Then Result := boPow
  Else If S = '.=' Then Result := boConcat
  Else If S = 'x=' Then Result := boRepeat
  Else If S = '&=' Then Result := boBitAnd
  Else If S = '|=' Then Result := boBitOr
  Else If S = '^=' Then Result := boBitXor
  Else If S = '<<=' Then Result := boShl
  Else If S = '>>=' Then Result := boShr
  Else If S = '&&=' Then Result := boLogAnd
  Else If S = '||=' Then Result := boLogOr
  Else If S = '//=' Then Result := boDefOr
  Else Result := -1;
End;

Function ParseAssign : PNode;
Var L, R, N : PNode; Bo : LongInt;
Begin
  L := ParseTernary;
  PeekO;
  If Tok.T = tkOp Then
  Begin
    Bo := AssignOp(Tok.S);
    If Bo >= 0 Then
    Begin
      Advance;
      R := ParseAssign();
      If (Bo = 0) And IsListLHS(L) Then
      Begin
        N := NewNode(opListAssign);
        N^.A := L;
        N^.B := R;
      End
      Else
      Begin
        N := NewNode(opAssign);
        N^.A := L;
        N^.B := R;
        N^.I := Bo;
        If (Bo = boRepeat) And IsListLHS(L) Then N^.J := 1;
      End;
      Result := N;
      Exit;
    End;
  End;
  Result := L;
End;

{ virgules : liste }
Function ParseComma : PNode;
Var E, L : PNode;
Begin
  E := ParseAssign();
  If Not (IsOp(',') Or IsOp('=>')) Then
  Begin
    Result := E;
    Exit;
  End;
  L := NList;
  NAdd(L, E);
  While IsOp(',') Or IsOp('=>') Do
  Begin
    Advance;
    { virgule finale }
    PeekT;
    If (Tok.T = tkEOF) Or ((Tok.T = tkOp) And ((Tok.S = ')') Or (Tok.S = ']') Or (Tok.S = '}') Or (Tok.S = ';') Or (Tok.S = ':'))) Then Break;
    If (Tok.T = tkIdent) And ((Tok.S = 'or') Or (Tok.S = 'and') Or (Tok.S = 'if') Or (Tok.S = 'unless') Or
       (Tok.S = 'for') Or (Tok.S = 'foreach') Or (Tok.S = 'while') Or (Tok.S = 'until')) And (CharAfterTok <> '=') Then Break;
    If IsOpT(',') Then Continue;
    NAdd(L, ParseAssign);
  End;
  Result := L;
End;

Function ParseLowNot : PNode;
Begin
  If IsIdent('not') Then
  Begin
    Advance;
    If IsOpT('(') And (CharAfterTok = ')') Then
    Begin
      Advance; Advance;
      Result := N1(opNot, NConst(UndefV));
      Exit;
    End;
    Result := N1(opNot, ParseLowNot());
  End
  Else Result := ParseComma;
End;

Function ParseLowAnd : PNode;
Var L : PNode;
Begin
  L := ParseLowNot;
  While IsOp('and') Do
  Begin
    Advance;
    L := N2(opLogAnd, L, ParseLowNot);
  End;
  Result := L;
End;

Function ParseExpr : PNode;
Var L : PNode;
Begin
  L := ParseLowAnd;
  While True Do
  Begin
    If IsOp('or') Then Begin Advance; L := N2(opLogOr, L, ParseLowAnd); End
    Else If IsOp('xor') Then Begin Advance; L := N2(opLogXor, L, ParseLowAnd); End
    Else Break;
  End;
  Result := L;
End;

{ ---- instructions ---- }

Var
  ProtoCVs : Array Of PCV;       { sous-routines anonymes compilees (racines) }
  NProtoCVs : LongInt;
  StateVars : Array Of PObj;     { variables state (racines) }
  NStateVars : LongInt;
  FeatureSay, FeatureSig : Boolean;

Procedure LexFail;
Var M : AnsiString;
Begin
  M := LxErr;
  LxErr := '';
  SynErr(M);
End;

Procedure AddProtoCV(C : PCV);
Begin
  If NProtoCVs >= Length(ProtoCVs) Then SetLength(ProtoCVs, NProtoCVs * 2 + 32);
  ProtoCVs[NProtoCVs] := C;
  Inc(NProtoCVs);
End;

{ bloc { ... } avec sa propre portee lexicale }
Function ParseBlock : PNode;
Var Save, SaveStrict, S0 : LongInt; SavePkg : AnsiString;
Begin
  PeekT;
  If Not ((Tok.T = tkOp) And (Tok.S = '{')) Then SynErr('');
  Advance;
  Save := LexTop;
  SaveStrict := StrictFlags;
  SavePkg := CurPkg;
  S0 := CompSubs[CompLevel]^.NSlots;
  Result := ParseStatements('}');
  Expect('}');
  If Result <> Nil Then
  Begin
    Result^.Sl0 := S0;
    Result^.Sl1 := CompSubs[CompLevel]^.NSlots;
  End;
  LexTop := Save;
  StrictFlags := SaveStrict;
  CurPkg := SavePkg;
End;

{ condition entre parentheses }
Function ParseCond : PNode;
Begin
  Expect('(');
  If IsOpT(')') Then Result := NConst(MkInt(1))
  Else Result := ParseExpr;
  Expect(')');
End;

{ while (<FH>) -> while (defined($_ = <FH>)) }
Function FixWhileCond(C : PNode) : PNode;
Var A, D : PNode;
Begin
  Result := C;
  If C = Nil Then Exit;
  If (C^.Op = opReadLine) Or (C^.Op = opGlobPat) Or ((C^.Op = opFunc) And ((C^.I = biReaddir) Or (C^.I = biReadline) Or (C^.I = biShift) And False)) Then
  Begin
    A := NewNode(opAssign);
    A^.A := DefaultUnder;
    A^.B := C;
    D := MkFunc(biDefined);
    NAdd(D, A);
    Result := D;
  End
  Else If (C^.Op = opAssign) And (C^.I = 0) And (C^.B <> Nil) And
          ((C^.B^.Op = opReadLine) Or (C^.B^.Op = opGlobPat) Or ((C^.B^.Op = opFunc) And ((C^.B^.I = biReaddir) Or (C^.B^.I = biReadline) Or (C^.B^.I = biShift) Or (C^.B^.I = biEach)))) Then
  Begin
    D := MkFunc(biDefined);
    NAdd(D, C);
    Result := D;
  End;
End;

{ corps de boucle : marque les controles au niveau expression }
Function LoopBody(Var NeedTry : Boolean) : PNode;
Var Before : LongInt;
Begin
  Before := LoopCtlExpr;
  Result := ParseBlock;
  NeedTry := LoopCtlExpr > Before;
  LoopCtlExpr := Before;
End;

Function ParseIf(Neg : Boolean) : PNode;
Var N, C : PNode; Save : LongInt;
Begin
  N := NewNode(opIf);
  Save := LexTop;
  C := ParseCond;
  If Neg Then C := NegateNode(C);
  NAdd(N, C);
  NAdd(N, ParseBlock);
  While True Do
  Begin
    If IsIdent('elsif') Then
    Begin
      Advance;
      NAdd(N, ParseCond);
      NAdd(N, ParseBlock);
    End
    Else If IsIdent('else') Then
    Begin
      Advance;
      NAdd(N, ParseBlock);
      Break;
    End
    Else Break;
  End;
  LexTop := Save;
  Result := N;
End;

Function ParseWhile(Neg : Boolean; Const Lbl : AnsiString) : PNode;
Var N, C : PNode; Save : LongInt; NT : Boolean;
Begin
  N := NewNode(opWhile);
  N^.S := Lbl;
  Save := LexTop;
  Expect('(');
  If IsOpT(')') Then C := Nil Else C := ParseExpr;
  Expect(')');
  C := FixWhileCond(C);
  If Neg Then C := NegateNode(C);
  N^.A := C;
  N^.B := LoopBody(NT);
  If NT Then N^.Fl := 1;
  If IsIdent('continue') Then
  Begin
    Advance;
    N^.C := ParseBlock;
  End;
  LexTop := Save;
  Result := N;
End;

Function ParseFor(Const Lbl : AnsiString) : PNode;
Var N, V, E : PNode; Save : LongInt; NT : Boolean; Kind, S : AnsiString;
Begin
  Save := LexTop;
  PeekT;
  V := Nil;
  If (Tok.T = tkIdent) And ((Tok.S = 'my') Or (Tok.S = 'our') Or (Tok.S = 'state')) Then
  Begin
    Kind := Tok.S;
    Advance;
    PeekT;
    If Tok.T <> tkVar Then SynErr('');
    S := Tok.S;
    Advance;
    V := DeclareVar(S, Kind);
  End
  Else If (Tok.T = tkVar) And (Tok.S[1] = '$') Then
  Begin
    V := VarNode('$', Copy(Tok.S, 2, Length(Tok.S)));
    Advance;
  End;
  Expect('(');
  If V = Nil Then
  Begin
    { for ( ; ; ) ou foreach (LISTE) }
    If IsOpT(';') Then E := Nil
    Else E := ParseExpr;
    If IsOp(';') Then
    Begin
      Advance;
      N := NewNode(opForC);
      N^.S := Lbl;
      N^.A := E;
      If Not IsOpT(';') Then N^.B := ParseExpr;
      Expect(';');
      If Not IsOpT(')') Then N^.C := ParseExpr;
      Expect(')');
      N^.D := LoopBody(NT);
      If NT Then N^.Fl := 1;
      LexTop := Save;
      Result := N;
      Exit;
    End;
    Expect(')');
  End
  Else
  Begin
    If IsOpT(')') Then E := NList Else E := ParseExpr;
    Expect(')');
  End;
  N := NewNode(opForeach);
  N^.S := Lbl;
  N^.A := V;
  N^.B := E;
  N^.C := LoopBody(NT);
  If NT Then N^.Fl := 1;
  If IsIdent('continue') Then
  Begin
    Advance;
    N^.D := ParseBlock;
  End;
  LexTop := Save;
  Result := N;
End;

{ signature : sub f ($x, $y = 1, @r) }
Function IsSignature(Const P : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := False;
  For K := 1 To Length(P) - 1 Do
    If (P[K] In ['$', '@', '%']) And IsIdStart(P[K + 1]) Then
    Begin
      Result := True;
      Exit;
    End;
End;

Function ParseSignature(Const SubName : AnsiString) : PNode;
Var Blk, L, D, Cnd, A, Cnt : PNode; S : AnsiString; NMin, NMax, K : LongInt; Slurpy : Boolean;
    Defs : Array Of PNode; DefIdx : TIntArr; ND : LongInt; Msg : PNode;
Begin
  Blk := NewNode(opBlock);
  L := NewNode(opMyList);
  L^.I := 1;
  NMin := 0; NMax := 0; Slurpy := False; ND := 0;
  Expect('(');
  While Not IsOpT(')') Do
  Begin
    PeekT;
    If Tok.T = tkVar Then
    Begin
      S := Tok.S;
      Advance;
      NAdd(L, DeclareVar(S, 'my'));
      If S[1] In ['@', '%'] Then Slurpy := True
      Else
      Begin
        Inc(NMax);
        If IsOp('=') Or IsOp('//=') Or IsOp('||=') Then
        Begin
          Advance;
          SetLength(Defs, ND + 1);
          SetLength(DefIdx, ND + 1);
          If IsOpT(',') Or IsOpT(')') Then Defs[ND] := NConst(UndefV) Else Defs[ND] := ParseAssign;
          DefIdx[ND] := NMax;
          Inc(ND);
        End
        Else NMin := NMax;
      End;
    End
    Else If (Tok.T = tkSigil) Or ((Tok.T = tkOp) And ((Tok.S = '$') Or (Tok.S = '@') Or (Tok.S = '%'))) Then
    Begin
      { parametre sans nom }
      If Tok.S = '$' Then Begin Inc(NMax); NMin := NMax; End Else Slurpy := True;
      NAdd(L, MkFunc(biUndef));
      Advance;
      If IsOp('=') Then Begin Advance; If Not (IsOpT(',') Or IsOpT(')')) Then ParseAssign; End;
    End
    Else SynErr('');
    If IsOpT(',') Then Advance;
  End;
  Advance;
  { verification du nombre d'arguments }
  Cnt := MkFunc(biScalar);
  NAdd(Cnt, VarNode('@', '_'));
  Cnd := NBin(boNumLt, Cnt, NConst(MkInt(NMin)));
  D := NewNode(opIf);
  NAdd(D, Cnd);
  A := MkFunc(biDie);
  Msg := NBin(boConcat, NStr('Too few arguments for subroutine ''' + SubName + ''' (got '), Cnt);
  Msg := NBin(boConcat, Msg, NStr('; expected ' + IfStr(Slurpy Or (NMax > NMin), 'at least ', '') + IntToStr(NMin) + ')'));
  NAdd(A, Msg);
  A^.Fl := 1;
  NAdd(D, StmtBlock(A));
  If NMin > 0 Then NAdd(Blk, D);
  If Not Slurpy Then
  Begin
    D := NewNode(opIf);
    NAdd(D, NBin(boNumGt, Cnt, NConst(MkInt(NMax))));
    A := MkFunc(biDie);
    Msg := NBin(boConcat, NStr('Too many arguments for subroutine ''' + SubName + ''' (got '), Cnt);
    Msg := NBin(boConcat, Msg, NStr('; expected ' + IfStr(NMax > NMin, 'at most ', '') + IntToStr(NMax) + ')'));
    NAdd(A, Msg);
    A^.Fl := 1;
    NAdd(D, StmtBlock(A));
    NAdd(Blk, D);
  End;
  A := NewNode(opListAssign);
  A^.A := L;
  A^.B := VarNode('@', '_');
  NAdd(Blk, A);
  For K := 0 To ND - 1 Do
  Begin
    D := NewNode(opIf);
    NAdd(D, NBin(boNumLt, Cnt, NConst(MkInt(DefIdx[K]))));
    A := NewNode(opAssign);
    A^.A := L^.L[DefIdx[K] - 1];
    A^.A := VarNode('$', Copy(A^.A^.S, 2, Length(A^.A^.S)));
    A^.B := Defs[K];
    NAdd(D, StmtBlock(A));
    NAdd(Blk, D);
  End;
  Result := Blk;
End;


{ corps d'une sous-routine : prototype/signature, attributs, bloc }
Function ParseSubBody(Const Name : AnsiString; IsAnon : Boolean) : PCV;
Var Info : PSubInfo; C : PCV; SaveLexTop, SaveSub, SaveLoop, SaveCtl, K, P : LongInt; Proto, Full : AnsiString;
    HasProto : Boolean; Sig, Body, B2 : PNode; Q : LongInt; Ok : Boolean; SaveStrict : LongInt;
Begin
  Proto := '';
  HasProto := False;
  Sig := Nil;
  If Pos('::', Name) > 0 Then Full := Name Else Full := CurPkg + '::' + Name;
  Info := NewSubInfo(CompSubs[CompLevel], Full);
  Inc(CompLevel);
  If CompLevel >= Length(CompSubs) Then SetLength(CompSubs, CompLevel + 8);
  CompSubs[CompLevel] := Info;
  SaveLexTop := LexTop;
  SaveStrict := StrictFlags;
  SaveSub := SubCtlExpr; SaveLoop := LoopCtlExpr; SaveCtl := CtlStmts;
  SubCtlExpr := 0; LoopCtlExpr := 0; CtlStmts := 0;
  PeekT;
  If (Tok.T = tkOp) And (Tok.S = '(') Then
  Begin
    { lire le texte brut entre parentheses }
    P := Tok.Pos;
    Q := P + 1;
    While (Q <= Length(LxSrc)) And (LxSrc[Q] <> ')') Do Inc(Q);
    Proto := Copy(LxSrc, P + 1, Q - P - 1);
    If IsSignature(Proto) Then
      Sig := ParseSignature(Full)
    Else
    Begin
      HasProto := True;
      K := 1;
      While K <= Length(Proto) Do
        If Proto[K] In [' ', #9, #10, #13] Then Delete(Proto, K, 1) Else Inc(K);
      TokValid := False;
      LxPos := Q + 1;
    End;
  End;
  { attributs : :lvalue :method :prototype($) }
  While IsOpT(':') Do
  Begin
    Advance;
    PeekT;
    If Tok.T = tkIdent Then
    Begin
      If Tok.S = 'prototype' Then
      Begin
        Advance;
        PeekT;
        P := Tok.Pos;
        Q := P + 1;
        While (Q <= Length(LxSrc)) And (LxSrc[Q] <> ')') Do Inc(Q);
        Proto := Copy(LxSrc, P + 1, Q - P - 1);
        HasProto := True;
        TokValid := False;
        LxPos := Q + 1;
      End
      Else
      Begin
        Advance;
        If (LxCh(LxPos) = '(') Then
        Begin
          While (LxPos <= Length(LxSrc)) And (LxSrc[LxPos] <> ')') Do Inc(LxPos);
          Inc(LxPos);
          TokValid := False;
        End;
      End;
    End;
  End;
  PeekT;
  If (Not IsAnon) And (Tok.T = tkOp) And (Tok.S = ';') Then
  Begin
    { declaration anticipee }
    Dec(CompLevel);
    LexTop := SaveLexTop;
    StrictFlags := SaveStrict;
    SubCtlExpr := SaveSub; LoopCtlExpr := SaveLoop; CtlStmts := SaveCtl;
    C := SymGet(Full)^.Cv;
    If C = Nil Then
    Begin
      C := NewCV;
      C^.Name := Full;
      C^.Pkg := CurPkg;
      SymGet(Full)^.Cv := C;
    End;
    C^.Proto := Proto;
    C^.HasProto := HasProto;
    Result := C;
    Exit;
  End;
  { le prototype doit etre connu pendant l'analyse du corps (recursion) }
  If (Not IsAnon) Then
  Begin
    C := SymGet(Full)^.Cv;
    If C = Nil Then
    Begin
      C := NewCV;
      SymGet(Full)^.Cv := C;
    End;
    C^.Name := Full;
    C^.Pkg := CurPkg;
    C^.Proto := Proto;
    C^.HasProto := HasProto;
  End;
  Body := ParseBlock;
  If Sig <> Nil Then
  Begin
    B2 := NewNode(opBlock);
    For K := 0 To High(Sig^.L) Do NAdd(B2, Sig^.L[K]);
    For K := 0 To High(Body^.L) Do NAdd(B2, Body^.L[K]);
    Body := B2;
  End;
  Info^.HasExprCtl := SubCtlExpr > 0;
  Dec(CompLevel);
  LexTop := SaveLexTop;
  StrictFlags := SaveStrict;
  SubCtlExpr := SaveSub; LoopCtlExpr := SaveLoop; CtlStmts := SaveCtl;
  If IsAnon Then
  Begin
    C := NewCV;
    C^.Name := CurPkg + '::__ANON__';
    C^.IsClosure := True;
    AddProtoCV(C);
  End
  Else
  Begin
    C := SymGet(Full)^.Cv;
    If C^.Defined Or (C^.Native <> 0) Then
    Begin
      { redefinition : nouvel objet (les references a l'ancien restent valides) }
      C := NewCV;
      SymGet(Full)^.Cv := C;
      C^.Name := Full;
    End;
    C^.Native := 0;
  End;
  C^.Pkg := CurPkg;
  C^.Proto := Proto;
  C^.HasProto := HasProto;
  C^.Body := Body;
  C^.Info := Info;
  If Not IsAnon And (Length(Full) > 9) And (Copy(Full, Length(Full) - 8, 9) = '::DESTROY') Then Inc(NumDestroyable);
  C^.FileName := FileName(LxFile);
  C^.Line := CurLine;
  C^.Defined := True;
  { captures des sous-routines nommees : prises dans le cadre du fichier }
  SetLength(C^.Caps, Length(Info^.Caps));
  If Not IsAnon Then
    For K := 0 To High(Info^.Caps) Do
    Begin
      If (CompLevel = 0) And (CompFrame <> Nil) Then
        C^.Caps[K] := FramePadSlot(CompFrame, Info^.Caps[K].Outer)
      Else
      Begin
        Case Info^.SlotKind[Info^.Caps[K].Inner + 1] Of
          '@' : C^.Caps[K] := PObj(NewAV);
          '%' : C^.Caps[K] := PObj(NewHV);
        Else
          C^.Caps[K] := PObj(NewSV);
        End;
      End;
    End;
  Result := C;
  If Ok Then ;
End;

{ nom de module : Foo::Bar -> Foo/Bar.pm }
Function ModuleFile(Const M : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(M, '::', '/') + '.pm';
End;

Function ParseUse(IsNo : Boolean) : PNode;
Var Module, Ver : AnsiString; Args : PNode; NoImport : Boolean; V : TValue;
Begin
  Result := Nil;
  PeekT;
  Ver := '';
  If Tok.T = tkNum Then
  Begin
    { use 5.010; }
    V := Tok.NV;
    Advance;
    If (ValNum(V) >= 5.009) Or (ValNum(V) >= 5.01) Then FeatureSay := True;
    If ValNum(V) >= 5.011 Then StrictFlags := 7;
    If ValNum(V) >= 5.035 Then FeatureSig := True;
    Expect(';');
    Exit;
  End;
  If (Tok.T = tkIdent) And (Length(Tok.S) > 1) And (Tok.S[1] = 'v') And (Tok.S[2] In ['0'..'9']) Then
  Begin
    { use v5.36; }
    Ver := Copy(Tok.S, 2, Length(Tok.S));
    Advance;
    While IsOp('.') Do
    Begin
      Advance;
      PeekT;
      If Tok.T = tkNum Then Begin Ver := Ver + '.' + ValStr(Tok.NV); Advance; End;
    End;
    FeatureSay := True;
    If (Pos('.', Ver) > 0) And (StrToIntDef0(Copy(Ver, Pos('.', Ver) + 1, 3)) >= 12) Then StrictFlags := 7;
    If (Pos('.', Ver) > 0) And (StrToIntDef0(Copy(Ver, Pos('.', Ver) + 1, 3)) >= 35) Then WarnFlags := 1;
    If (Pos('.', Ver) > 0) And (StrToIntDef0(Copy(Ver, Pos('.', Ver) + 1, 3)) >= 36) Then FeatureSig := True;
    Expect(';');
    Exit;
  End;
  If Tok.T <> tkIdent Then SynErr('');
  Module := Tok.S;
  Advance;
  PeekT;
  If (Tok.T = tkNum) And Not (CharAfterTok In [',', '=']) Then
  Begin
    Ver := ValStr(Tok.NV);
    Advance;
  End;
  Args := Nil;
  NoImport := False;
  If IsOpT('(') And (CharAfterTok = ')') Then
  Begin
    Advance; Advance;
    NoImport := True;
  End
  Else If Not IsOpT(';') And Not IsOpT('}') Then
  Begin
    PeekT;
    If Tok.T <> tkEOF Then Args := ParseExpr;
  End;
  If IsOpT(';') Then Advance;
  CompileUse(Module, Args, NoImport, IsNo, Ver);
End;

{ BEGIN / END / INIT / CHECK / UNITCHECK }
Function ParseSpecialBlock(Const Kind : AnsiString) : PNode;
Var C : PCV; K : LongInt;
Begin
  Result := Nil;
  C := ParseSubBody(Kind, True);
  If (Kind = 'BEGIN') Or (Kind = 'UNITCHECK') Then RunCompileTimeCV(C, Kind)
  Else If Kind = 'END' Then
  Begin
    K := Length(EndBlocks);
    SetLength(EndBlocks, K + 1);
    EndBlocks[K] := C;
  End
  Else
  Begin
    K := Length(InitBlocks);
    SetLength(InitBlocks, K + 1);
    InitBlocks[K] := C;
  End;
End;

{ modificateurs d'instruction }
Function ParseModifiers(E : PNode) : PNode;
Var N, B, C : PNode; Id : AnsiString;
Begin
  Result := E;
  While True Do
  Begin
    PeekO;
    If Tok.T <> tkIdent Then
    Begin
      If (Tok.T = tkOp) And IsWordOp(Tok.S) Then Break;
      Break;
    End;
    Id := Tok.S;
    If (Id = 'if') Or (Id = 'unless') Then
    Begin
      Advance;
      C := ParseExpr;
      If Id = 'unless' Then C := NegateNode(C);
      MarkStmtCtl(Result);
      N := NewNode(opIf);
      NAdd(N, C);
      NAdd(N, StmtBlock(Result));
      N^.Fl := 1;    { la valeur de l'instruction est celle de la condition si fausse }
      Result := N;
    End
    Else If (Id = 'while') Or (Id = 'until') Then
    Begin
      Advance;
      C := FixWhileCond(ParseExpr);
      If Id = 'until' Then C := NegateNode(C);
      MarkStmtCtl(Result);
      N := NewNode(opWhile);
      N^.A := C;
      If Result^.Op = opDoBlock Then
      Begin
        N^.B := Result^.A;
        N^.J := 1;
      End
      Else N^.B := StmtBlock(Result);
      N^.Fl := 2;    { pas une vraie boucle pour next/last }
      Result := N;
    End
    Else If (Id = 'for') Or (Id = 'foreach') Then
    Begin
      Advance;
      C := ParseExpr;
      MarkStmtCtl(Result);
      N := NewNode(opForeach);
      N^.B := C;
      B := StmtBlock(Result);
      N^.C := B;
      Result := N;
    End
    Else Break;
  End;
End;

{ une accolade en debut d'instruction ouvre-t-elle un hachage anonyme ?
  (premier element : mot, nombre, chaine ou scalaire suivi de , ou =>) }
Function LooksAnonHash(P : LongInt) : Boolean;
Var Q : Char;
Begin
  Result := False;
  While LxCh(P) In [' ', #9, #10, #13] Do Inc(P);
  If LxCh(P) In ['''', '"'] Then
  Begin
    Q := LxCh(P);
    Inc(P);
    While (P <= Length(LxSrc)) And (LxCh(P) <> Q) Do
    Begin
      If LxCh(P) = '\' Then Inc(P);
      Inc(P);
    End;
    Inc(P);
  End
  Else If LxCh(P) = '$' Then
  Begin
    Inc(P);
    If Not IsIdStart(LxCh(P)) Then Exit;
    While IsIdChar(LxCh(P)) Do Inc(P);
  End
  Else If IsIdStart(LxCh(P)) Or (LxCh(P) In ['0'..'9', '-']) Then
  Begin
    If LxCh(P) = '-' Then Inc(P);
    While IsIdChar(LxCh(P)) Do Inc(P);
  End
  Else Exit;
  While LxCh(P) In [' ', #9, #10, #13] Do Inc(P);
  Result := (LxCh(P) = ',') Or ((LxCh(P) = '=') And (LxCh(P + 1) = '>'));
End;

Function ParseStatement : PNode;
Var Id, Lbl : AnsiString; E, N : PNode; StartLine : LongInt; C : PCV; Save : LongInt; SavePkg : AnsiString;
    Ver : AnsiString; NT : Boolean;
Begin
  Result := Nil;
  PeekT;
  StartLine := CurLine;
  If Tok.T = tkOp Then
  Begin
    If Tok.S = ';' Then
    Begin
      Advance;
      Exit;
    End;
    If (Tok.S = '{') And Not LooksAnonHash(Tok.EndPos) Then
    Begin
      { bloc nu ou hachage anonyme ? un bloc en debut d'instruction }
      N := NewNode(opBareBlock);
      N^.A := LoopBody(NT);
      If NT Then N^.Fl := 1;
      N^.Line := StartLine;
      Result := N;
      Exit;
    End;
  End;
  If Tok.T = tkIdent Then
  Begin
    Id := Tok.S;
    { etiquette }
    If (CharAfterTok = ':') And (CharAfterTok2 <> ':') And (UpperS(Id) = Id) And IsIdStart(Id[1]) And
       (FindBiSimple(Id) = 0) And (Id <> 'BEGIN') And (Id <> 'END') Then
    Begin
      Advance;
      Advance;  { : }
      Lbl := Id;
      PeekT;
      If Tok.T = tkIdent Then
      Begin
        Id := Tok.S;
        If (Id = 'while') Or (Id = 'until') Then
        Begin
          Advance;
          Result := ParseWhile(Id = 'until', Lbl);
          Result^.Line := StartLine;
          Exit;
        End;
        If (Id = 'for') Or (Id = 'foreach') Then
        Begin
          Advance;
          Result := ParseFor(Lbl);
          Result^.Line := StartLine;
          Exit;
        End;
      End;
      If IsOpT('{') Then
      Begin
        N := NewNode(opBareBlock);
        N^.A := LoopBody(NT);
        N^.S := Lbl;
        If NT Then N^.Fl := 1;
        Result := N;
        Exit;
      End;
      Result := ParseStatement();
      Exit;
    End;
    If (Id = 'if') Or (Id = 'unless') Then
    Begin
      Advance;
      Result := ParseIf(Id = 'unless');
      Result^.Line := StartLine;
      Exit;
    End;
    If (Id = 'while') Or (Id = 'until') Then
    Begin
      Advance;
      Result := ParseWhile(Id = 'until', '');
      Result^.Line := StartLine;
      Exit;
    End;
    If (Id = 'for') Or (Id = 'foreach') Then
    Begin
      Advance;
      Result := ParseFor('');
      Result^.Line := StartLine;
      Exit;
    End;
    If (Id = 'sub') And IsIdStart(CharAfterTok) Then
    Begin
      Advance;
      PeekT;
      Id := Tok.S;
      Advance;
      ParseSubBody(Id, False);
      Exit;
    End;
    If Id = 'package' Then
    Begin
      Advance;
      PeekT;
      Id := Tok.S;
      Advance;
      PeekT;
      Ver := '';
      If Tok.T = tkNum Then
      Begin
        Ver := ValStr(Tok.NV);
        Advance;
      End
      Else If (Tok.T = tkIdent) And (Length(Tok.S) > 1) And (Tok.S[1] = 'v') Then Advance;
      If IsOpT('{') Then
      Begin
        SavePkg := CurPkg;
        CurPkg := Id;
        N := NewNode(opPackage);
        N^.S := Id;
        N^.A := ParseBlock;
        CurPkg := SavePkg;
        Result := N;
        Exit;
      End;
      Expect(';');
      CurPkg := Id;
      N := NewNode(opPackage);
      N^.S := Id;
      If Ver <> '' Then
      Begin
        SvSet(GvSV(SymGet(Id + '::VERSION')), MkStr(Ver));
      End;
      Result := N;
      Exit;
    End;
    If (Id = 'use') Or (Id = 'no') Then
    Begin
      Advance;
      ParseUse(Id = 'no');
      Exit;
    End;
    If ((Id = 'BEGIN') Or (Id = 'END') Or (Id = 'INIT') Or (Id = 'CHECK') Or (Id = 'UNITCHECK')) And (CharAfterTok = '{') Then
    Begin
      Advance;
      ParseSpecialBlock(Id);
      Exit;
    End;
    If (Id = 'try') And (CharAfterTok = '{') And Not ((SymFind(CurPkg + '::try') <> Nil) And (SymFind(CurPkg + '::try')^.Cv <> Nil)) Then
    Begin
      Advance;
      N := NewNode(opTry);
      N^.A := ParseBlock;
      If IsIdent('catch') Then
      Begin
        Advance;
        Save := LexTop;
        Expect('(');
        PeekT;
        N^.B := DeclareVar(Tok.S, 'my');
        Advance;
        Expect(')');
        N^.C := ParseBlock;
        LexTop := Save;
      End;
      If IsIdent('finally') Then
      Begin
        Advance;
        N^.D := ParseBlock;
      End;
      Result := N;
      Exit;
    End;
    If (Id = 'format') Then
      SynErr('format n''est pas pris en charge par Zero Perl');
  End;
  If (Tok.T = tkEOF) Then Exit;
  E := ParseExpr;
  E := ParseModifiers(E);
  E := ConvertCtl(E);
  PeekO;
  If (Tok.T = tkOp) And (Tok.S = ';') Then Advance
  Else If Not (((Tok.T = tkOp) And (Tok.S = '}')) Or (Tok.T = tkEOF)) Then SynErr('');
  E^.Line := StartLine;
  If E^.Op In [opIf, opWhile, opForeach] Then
  Begin
    If E^.L <> Nil Then ;
  End;
  Result := E;
  If C = Nil Then ;
End;

Function ParseStatements(Const EndTok : AnsiString) : PNode;
Var B, S : PNode;
Begin
  B := NewNode(opBlock);
  While True Do
  Begin
    PeekT;
    If Tok.T = tkEOF Then
    Begin
      If EndTok <> '' Then SynErr('Missing right curly or square bracket');
      Break;
    End;
    If (EndTok <> '') And (Tok.T = tkOp) And (Tok.S = EndTok) Then Break;
    S := ParseStatement;
    If S <> Nil Then NAdd(B, S);
  End;
  Result := B;
End;

{ ==================================================================== }
{ Partie 7 - Execution : etat, erreurs, entrees et sorties             }
{ ==================================================================== }

Const
  crNormal = 0; crNext = 1; crLast = 2; crRedo = 3; crReturn = 4;
  ekDie = 1; ekCtl = 2; ekExit = 3;
{$IFDEF OS2PC}
  MAX_DEPTH = 2500;
{$ELSE}
  MAX_DEPTH = 20000;
{$ENDIF}

{$IFNDEF OS2PC}
Type
  EPerl = Class(TObject) End;
{$ENDIF}

Var
  ExcKind : LongInt;
  CtlCode : LongInt;
  CtlLabel : AnsiString;
  ExitCode : LongInt;
  CurLn, CurFl : LongInt;
  RunPkg : AnsiString;
  CallDepth : LongInt;
  GvStdin, GvStdout, GvStderr, GvUnder, GvAt, GvBang, GvComma, GvOrs, GvIrs,
  GvListSep, GvSubSep, GvZero, GvArgv, GvEnv, GvInc, GvIncH, GvSig, GvMinus,
  GvPlus, GvPlusH, GvChild, GvArgvFH, GvData, GvAutoload, GvStdoutAlt : PGV;
  SelectedOut : PGV;
  LastReadIO : PIO;
  InDieHandler, InWarnHandler : Boolean;
  StartTime : Int64;
  ScriptName : AnsiString;
  TaintDummy : LongInt;

Procedure ThrowExc(Kind : LongInt);
{$IFDEF OS2PC}
Var X : PLWArr;
{$ENDIF}
Begin
  ExcKind := Kind;
{$IFDEF OS2PC}
  GetMem(X, 16);
  Raise Pointer(X);
{$ELSE}
  Raise EPerl.Create;
{$ENDIF}
End;

{ ---- entrees et sorties tamponnees ---- }

Function IoFlush(F : PIO) : Boolean;
Var N : LongInt;
Begin
  Result := True;
  If (F = Nil) Or (F^.WBuf = '') Then Exit;
  If F^.Fd < 0 Then
  Begin
    F^.WBuf := '';
    Result := False;
    Exit;
  End;
  N := OsWrite(F^.Fd, @F^.WBuf[1], Length(F^.WBuf));
  Result := N = Length(F^.WBuf);
  F^.WBuf := '';
End;

{ fichier en memoire : ecriture dans la chaine }
Procedure MemWrite(F : PIO; Const S : AnsiString);
Var T : AnsiString;
Begin
  T := ValStr(F^.MemSv^.V);
  If F^.MemPos > Length(T) Then F^.MemPos := Length(T);
  T := Copy(T, 1, F^.MemPos) + S + Copy(T, F^.MemPos + Length(S) + 1, MaxLongInt);
  F^.MemSv^.V := MkStr(T);
  Inc(F^.MemPos, Length(S));
End;

Function IoWrite(F : PIO; Const S : AnsiString) : Boolean;
Var T : AnsiString; K, N : LongInt;
Begin
  Result := False;
  If (F = Nil) Or ((F^.Mode And 2) = 0) Then
  Begin
    OsErrNo := 9;
    Exit;
  End;
  Result := True;
  If S = '' Then Exit;
  If F^.MemSv <> Nil Then
  Begin
    MemWrite(F, S);
    Exit;
  End;
  If F^.Crlf And Not F^.Binary Then
  Begin
    { mode texte : LF -> CR LF }
    N := 0;
    For K := 1 To Length(S) Do If S[K] = #10 Then Inc(N);
    If N > 0 Then
    Begin
      SetLength(T, Length(S) + N);
      N := 0;
      For K := 1 To Length(S) Do
      Begin
        If S[K] = #10 Then
        Begin
          Inc(N);
          T[N] := #13;
        End;
        Inc(N);
        T[N] := S[K];
      End;
      F^.WBuf := F^.WBuf + T;
    End
    Else F^.WBuf := F^.WBuf + S;
  End
  Else F^.WBuf := F^.WBuf + S;
  If F^.AutoFlush Or (Length(F^.WBuf) >= 8192) Or (F^.IsTTY And (Pos(#10, S) > 0)) Then
    Result := IoFlush(F);
End;

{ remplit le tampon de lecture ; False a la fin du fichier }
Function IoFill(F : PIO) : Boolean;
Var Buf : Array[0..8191] Of Char; N, K, W : LongInt; T, Line : AnsiString;
Begin
  Result := False;
  If F^.IsEof Then Exit;
  If F^.MemSv <> Nil Then
  Begin
    T := ValStr(F^.MemSv^.V);
    If F^.MemPos >= Length(T) Then
    Begin
      F^.IsEof := True;
      Exit;
    End;
    F^.RBuf := Copy(F^.RBuf, F^.RPos, MaxLongInt) + Copy(T, F^.MemPos + 1, MaxLongInt);
    F^.RPos := 1;
    F^.MemPos := Length(T);
    Result := True;
    Exit;
  End;
  If F^.Fd < 0 Then
  Begin
    F^.IsEof := True;
    Exit;
  End;
  If F^.IsStd And F^.IsTTY And (F^.Fd = OsStd(0)) Then
  Begin
    { console : une ligne a la fois }
    IoFlush(GvStdout^.Io);
    If Not ReadStdLine(Line) Then
    Begin
      F^.IsEof := True;
      Exit;
    End;
    F^.RBuf := Copy(F^.RBuf, F^.RPos, MaxLongInt) + Line + #10;
    F^.RPos := 1;
    Result := True;
    Exit;
  End;
  N := OsRead(F^.Fd, @Buf[0], SizeOf(Buf));
  If N <= 0 Then
  Begin
    F^.IsEof := True;
    Exit;
  End;
  SetLength(T, N);
  Move(Buf[0], T[1], N);
  If F^.Crlf And Not F^.Binary Then
  Begin
    { CR LF -> LF (un CR en fin de bloc reste pour le bloc suivant) }
    W := 0;
    K := 1;
    While K <= N Do
    Begin
      If (T[K] = #13) And (K < N) And (T[K + 1] = #10) Then Inc(K)
      Else If (T[K] = #13) And (K = N) Then
      Begin
        F^.UnRead := #13;
        Break;
      End;
      Inc(W);
      T[W] := T[K];
      Inc(K);
    End;
    SetLength(T, W);
  End;
  If F^.RPos > 1 Then F^.RBuf := Copy(F^.RBuf, F^.RPos, MaxLongInt);
  F^.RBuf := F^.RBuf + T;
  F^.RPos := 1;
  Result := True;
End;

Function IoAvail(F : PIO) : LongInt;
Begin
  Result := Length(F^.RBuf) - F^.RPos + 1;
End;

{ lit un enregistrement selon $/ (Sep) ; SlurpMode si $/ est undef }
Function IoReadRec(F : PIO; Const Sep : AnsiString; Slurp : Boolean; Var Rec : AnsiString) : Boolean;
Var P, Start, Rel : LongInt; Para : Boolean; Sp : AnsiString;
Begin
  Result := False;
  Rec := '';
  If (F = Nil) Or ((F^.Mode And 1) = 0) Then Exit;
  If F^.UnRead <> '' Then
  Begin
    If F^.RPos > 1 Then Begin F^.RBuf := Copy(F^.RBuf, F^.RPos, MaxLongInt); F^.RPos := 1; End;
    If F^.UnRead = #13 Then
    Begin
      { CR laisse en fin de bloc }
      IoFill(F);
      If (IoAvail(F) > 0) And (F^.RBuf[F^.RPos] = #10) Then F^.UnRead := ''
      Else Begin F^.RBuf := #13 + Copy(F^.RBuf, F^.RPos, MaxLongInt); F^.RPos := 1; F^.UnRead := ''; End;
    End
    Else
    Begin
      F^.RBuf := F^.UnRead + F^.RBuf;
      F^.UnRead := '';
    End;
  End;
  If Slurp Then
  Begin
    While IoFill(F) Do ;
    If IoAvail(F) <= 0 Then Exit;
    Rec := Copy(F^.RBuf, F^.RPos, MaxLongInt);
    F^.RBuf := '';
    F^.RPos := 1;
    Inc(F^.Line);
    Result := True;
    Exit;
  End;
  Para := Sep = '';
  If Para Then
  Begin
    { mode paragraphe : sauter les lignes vides du debut }
    While True Do
    Begin
      If IoAvail(F) <= 0 Then If Not IoFill(F) Then Exit;
      If F^.RBuf[F^.RPos] = #10 Then Inc(F^.RPos) Else Break;
    End;
    Sp := #10#10;
  End
  Else Sp := Sep;
  Start := F^.RPos;
  While True Do
  Begin
    P := PosFrom(Sp, F^.RBuf, Start);
    If P > 0 Then
    Begin
      Rec := Copy(F^.RBuf, F^.RPos, P + Length(Sp) - F^.RPos);
      F^.RPos := P + Length(Sp);
      If Para Then
        While True Do
        Begin
          If IoAvail(F) <= 0 Then If Not IoFill(F) Then Break;
          If F^.RBuf[F^.RPos] = #10 Then Inc(F^.RPos) Else Break;
        End;
      Inc(F^.Line);
      Result := True;
      If F^.RPos > 65536 Then
      Begin
        F^.RBuf := Copy(F^.RBuf, F^.RPos, MaxLongInt);
        F^.RPos := 1;
      End;
      Exit;
    End;
    Start := Length(F^.RBuf) - Length(Sp) + 2;
    If Start < F^.RPos Then Start := F^.RPos;
    Rel := Start - F^.RPos;
    If Not IoFill(F) Then
    Begin
      If IoAvail(F) > 0 Then
      Begin
        Rec := Copy(F^.RBuf, F^.RPos, MaxLongInt);
        F^.RBuf := '';
        F^.RPos := 1;
        Inc(F^.Line);
        Result := True;
      End;
      Exit;
    End;
    { IoFill ramene RPos a 1 }
    Start := F^.RPos + Rel;
  End;
End;

Function IoReadN(F : PIO; N : LongInt; Var S : AnsiString) : LongInt;
Begin
  S := '';
  Result := 0;
  If (F = Nil) Or ((F^.Mode And 1) = 0) Then Begin Result := -1; Exit; End;
  If F^.UnRead <> '' Then
  Begin
    If F^.UnRead <> #13 Then
    Begin
      F^.RBuf := F^.UnRead + Copy(F^.RBuf, F^.RPos, MaxLongInt);
      F^.RPos := 1;
    End;
    F^.UnRead := '';
  End;
  While IoAvail(F) < N Do
    If Not IoFill(F) Then Break;
  If IoAvail(F) < N Then N := IoAvail(F);
  If N <= 0 Then Exit;
  S := Copy(F^.RBuf, F^.RPos, N);
  Inc(F^.RPos, N);
  Result := N;
End;

Function IoEof(F : PIO) : Boolean;
Begin
  If (F = Nil) Or ((F^.Mode And 1) = 0) Then
  Begin
    Result := True;
    Exit;
  End;
  If IoAvail(F) > 0 Then Result := False
  Else If F^.UnRead <> '' Then Result := False
  Else If F^.IsStd And F^.IsTTY Then Result := F^.IsEof
  Else Result := Not IoFill(F);
End;

Procedure ResetIO(F : PIO);
Begin
  F^.Fd := -1;
  F^.Mode := 0;
  F^.IsEof := False;
  F^.Binary := False;
  F^.AutoFlush := False;
  F^.IsDir := False;
  F^.IsStd := False;
  F^.IsTTY := False;
  F^.Crlf := IS_OS2;
  F^.RBuf := '';
  F^.WBuf := '';
  F^.RPos := 1;
  F^.Line := 0;
  F^.MemSv := Nil;
  F^.MemPos := 0;
  F^.PipeCmd := '';
  F^.TmpFile := '';
  F^.PipeOut := False;
  F^.PipeIn := False;
  F^.UnRead := '';
  SetLength(F^.DirNames, 0);
End;

Var
  ChildStatus : LongInt;

Procedure SetChildStatus(Code : LongInt);
Begin
  If Code < 0 Then ChildStatus := -1 Else ChildStatus := (Code And 255) Shl 8;
  If GvChild <> Nil Then GvSV(GvChild)^.V := MkInt(ChildStatus);
End;

Function IoClose(F : PIO) : Boolean;
Var Rc : LongInt;
Begin
  Result := False;
  If F = Nil Then Exit;
  If F^.Mode = 0 Then
  Begin
    OsErrNo := 9;
    Exit;
  End;
  Result := True;
  If F^.WBuf <> '' Then Result := IoFlush(F);
  If F^.IsStd Then
  Begin
    { STDOUT ferme : on garde le descripteur du processus }
    F^.Mode := 0;
    Exit;
  End;
  If F^.Fd >= 0 Then OsClose(F^.Fd);
  F^.Fd := -1;
  If F^.PipeOut Then
  Begin
    { open(FH, "| commande") : la commande lit le fichier temporaire }
    Rc := ShellRun(F^.PipeCmd, '', F^.TmpFile);
    SetChildStatus(Rc);
    RemoveFile(F^.TmpFile);
    Result := Rc = 0;
  End
  Else If F^.PipeIn Then
  Begin
    RemoveFile(F^.TmpFile);
    Result := ChildStatus = 0;
  End;
  If F = LastReadIO Then ;
  F^.Mode := 0;
  F^.RBuf := '';
  F^.RPos := 1;
  F^.MemSv := Nil;
  F^.PipeOut := False;
  F^.PipeIn := False;
End;

Procedure FlushAll;
Var K : LongInt; G : PGV;
Begin
  For K := 0 To SymCnt - 1 Do
  Begin
    G := SymVals[K];
    If (G^.Io <> Nil) And (G^.Io^.WBuf <> '') Then IoFlush(G^.Io);
  End;
  { les handles lexicaux : parcourir les objets IO }
  G := Nil;
End;

Procedure FlushAllObjs;
Var O : PObj;
Begin
  O := AllObjs;
  While O <> Nil Do
  Begin
    If (O^.Kind = okIO) And (PIO(O)^.WBuf <> '') Then IoFlush(PIO(O));
    O := O^.Next;
  End;
End;

{ nom court d'un handle pour les messages : <STDIN>, <$fh> }
Function IoShortName(F : PIO) : AnsiString;
Begin
  Result := F^.Name;
  If StartsWith(Result, 'main::') Then Result := Copy(Result, 7, MaxLongInt);
End;

{ ---- erreurs ---- }

Function CallSV(Const Code : TValue; Base, Ctx : LongInt) : LongInt; Forward;

Function LocStr : AnsiString;
Begin
  Result := ' at ' + FileName(CurFl) + ' line ' + IntToStr(CurLn);
  If (LastReadIO <> Nil) And (LastReadIO^.Line > 0) And (LastReadIO^.Mode <> 0) Then
  Begin
    If (GvIrs <> Nil) And (GvIrs^.Sv <> Nil) And (ValStr(GvIrs^.Sv^.V) = #10) Then
      Result := Result + ', <' + IoShortName(LastReadIO) + '> line ' + IntToStr(LastReadIO^.Line)
    Else
      Result := Result + ', <' + IoShortName(LastReadIO) + '> chunk ' + IntToStr(LastReadIO^.Line);
  End;
  Result := Result + '.' + #10;
End;

Function SigHandler(Const Name : AnsiString) : TValue;
Var S : PSV;
Begin
  Result := UndefV;
  If (GvSig = Nil) Or (GvSig^.Hv = Nil) Then Exit;
  S := HvFetch(GvSig^.Hv, Name);
  If S <> Nil Then Result := SvGet(S);
End;

Procedure DieValue(Const V : TValue);
Var H : TValue; B : LongInt;
Begin
  If Not InDieHandler Then
  Begin
    H := SigHandler('__DIE__');
    If (H.K = vkRef) And (PObj(H.P)^.Kind = okCV) Then
    Begin
      InDieHandler := True;
      B := SP;
      Push(V);
      Try
        CallSV(H, B, cxVoid);
      Except
        InDieHandler := False;
        ThrowExc(ExcKind);
      End;
      InDieHandler := False;
      PopTo(B);
    End;
  End;
  DieVal := V;
  ThrowExc(ekDie);
End;

Procedure DieStr(Const Msg : AnsiString);
Var M : AnsiString;
Begin
  M := Msg;
  If M = '' Then M := 'Died';
  If M[Length(M)] <> #10 Then M := M + LocStr;
  DieValue(MkStr(M));
End;

Procedure WarnStr(Const Msg : AnsiString);
Var M : AnsiString; H : TValue; B : LongInt;
Begin
  M := Msg;
  If M = '' Then M := 'Warning: something''s wrong';
  If M[Length(M)] <> #10 Then M := M + LocStr;
  If Not InWarnHandler Then
  Begin
    H := SigHandler('__WARN__');
    If (H.K = vkRef) And (PObj(H.P)^.Kind = okCV) Then
    Begin
      InWarnHandler := True;
      B := SP;
      Push(MkStr(M));
      Try
        CallSV(H, B, cxVoid);
      Except
        InWarnHandler := False;
        ThrowExc(ExcKind);
      End;
      InWarnHandler := False;
      PopTo(B);
      Exit;
    End;
  End;
  IoFlush(GvStdout^.Io);
  IoWrite(GvStderr^.Io, M);
  IoFlush(GvStderr^.Io);
End;

{ ---- etat de la derniere reconnaissance ---- }

Var
  MSubj : AnsiString;
  MCaps : TIntArr;
  MProg : PRxProg;
  MValid : Boolean;

Function MGroup(N : LongInt) : TValue;
Begin
  Result := UndefV;
  If Not MValid Then Exit;
  If (N < 0) Or (2 * N + 1 >= Length(MCaps)) Then Exit;
  If (MCaps[2 * N] < 0) Or (MCaps[2 * N + 1] < 0) Then Exit;
  Result := MkStr(Copy(MSubj, MCaps[2 * N] + 1, MCaps[2 * N + 1] - MCaps[2 * N]));
End;

Function MagicGet(S : PSV) : TValue;
Var K : LongInt;
Begin
  Case S^.Magic Of
    mgErrno, mgOsErrX :
      If OsErrNo = 0 Then Result := MkDual('', 0)
      Else Result := MkDual(ErrText(OsErrNo), OsErrNo);
    mgMatchN : Result := MGroup(S^.Aux);
    mgAmp : Result := MGroup(0);
    mgPre :
      If MValid Then Result := MkStr(Copy(MSubj, 1, MCaps[0])) Else Result := UndefV;
    mgPost :
      If MValid Then Result := MkStr(Copy(MSubj, MCaps[1] + 1, MaxLongInt)) Else Result := UndefV;
    mgPlus, mgLastParen :
      Begin
        Result := UndefV;
        If MValid Then
          For K := (Length(MCaps) Div 2) - 1 DownTo 1 Do
            If MCaps[2 * K] >= 0 Then
            Begin
              Result := MGroup(K);
              Break;
            End;
      End;
    mgDot :
      If LastReadIO <> Nil Then Result := MkInt(LastReadIO^.Line) Else Result := UndefV;
    mgAutoFlush :
      If (SelectedOut <> Nil) And (SelectedOut^.Io <> Nil) And SelectedOut^.Io^.AutoFlush Then Result := MkInt(1)
      Else Result := MkInt(0);
  Else
    Result := S^.V;
  End;
End;

Procedure MagicSet(S : PSV; Const V : TValue);
Begin
  Case S^.Magic Of
    mgErrno, mgOsErrX : OsErrNo := ValInt(V);
    mgDot : If LastReadIO <> Nil Then LastReadIO^.Line := ValInt(V);
    mgAutoFlush :
      If (SelectedOut <> Nil) Then
      Begin
        GvIO(SelectedOut)^.AutoFlush := ValTrue(V);
        If ValTrue(V) Then IoFlush(SelectedOut^.Io);
      End;
    mgMatchN, mgAmp, mgPre, mgPost, mgPlus, mgLastParen :
      DieStr('Modification of a read-only value attempted');
  Else
    S^.V := Deref(V);
  End;
End;

{ magie des scalaires speciaux selon leur nom }
Procedure SetupMagic(G : PGV);
Var Nm : AnsiString; K : LongInt; Dig : Boolean; S : PSV;
Begin
  If G^.Sv <> Nil Then Exit;
  Nm := G^.Name;
  If Not StartsWith(Nm, 'main::') Then Exit;
  Nm := Copy(Nm, 7, MaxLongInt);
  If Nm = '' Then Exit;
  Dig := True;
  For K := 1 To Length(Nm) Do If Not (Nm[K] In ['0'..'9']) Then Dig := False;
  S := GvSV(G);
  If Dig And (Nm <> '0') Then
  Begin
    S^.Magic := mgMatchN;
    S^.Aux := StrToIntDef0(Nm);
  End
  Else If Nm = '&' Then S^.Magic := mgAmp
  Else If Nm = '`' Then S^.Magic := mgPre
  Else If Nm = '''' Then S^.Magic := mgPost
  Else If Nm = '+' Then S^.Magic := mgPlus
  Else If Nm = '^N' Then S^.Magic := mgLastParen
  Else If Nm = '!' Then S^.Magic := mgErrno
  Else If Nm = '^E' Then S^.Magic := mgOsErrX
  Else If Nm = '.' Then S^.Magic := mgDot
  Else If Nm = '|' Then S^.Magic := mgAutoFlush;
End;

Function SvNew(Const V : TValue) : PSV;
Begin
  Result := NewSV;
  Result^.V := Deref(V);
End;

{ ==================================================================== }
{ Partie 7b - Evaluation des expressions                               }
{ ==================================================================== }

Function EvalS(N : PNode) : TValue; Forward;
Procedure EvalL(N : PNode; Alias : Boolean); Forward;
Function EvalLV(N : PNode) : PSV; Forward;
Function EvalAV(N : PNode; Create : Boolean) : PAV; Forward;
Function EvalHV(N : PNode; Create : Boolean) : PHV; Forward;
Procedure EvalV(N : PNode); Forward;
Function ExecBlock(B : PNode) : LongInt; Forward;
Function Exec(N : PNode) : LongInt; Forward;
Function ExecFinal(B : PNode; Ctx : LongInt) : LongInt; Forward;
Procedure DoFunc(N : PNode; Ctx : LongInt); Forward;
Function CallSub(C : PCV; Base, Ctx : LongInt) : LongInt; Forward;
Procedure DoMatch(N : PNode; Ctx : LongInt); Forward;
Procedure DoSubst(N : PNode; Ctx : LongInt); Forward;
Procedure DoTrans(N : PNode; Ctx : LongInt); Forward;
Function DoFileTest(N : PNode) : TValue; Forward;
Procedure DoReadLine(N : PNode; Ctx : LongInt); Forward;
Procedure DoGlobPat(N : PNode; Ctx : LongInt); Forward;
Procedure DoBacktick(N : PNode; Ctx : LongInt); Forward;
Procedure DoEvalStr(N : PNode; Ctx : LongInt); Forward;
Procedure DoEvalBlock(N : PNode; Ctx : LongInt); Forward;
Procedure DoDoFile(N : PNode; Ctx : LongInt); Forward;
Function MakeQr(N : PNode) : TValue; Forward;
Function NativeCall(C : PCV; Base, Ctx : LongInt) : LongInt; Forward;
Function OverloadBin(Const Op : AnsiString; Const A, B : TValue; Var R : TValue) : Boolean; Forward;
Procedure RestoreSaves(ToTop : LongInt); Forward;
Function DoAssign(N : PNode) : TValue; Forward;

Var
  RetCtx : LongInt;
  FramePool : Array Of PFrame;
  FlipState : Array Of Boolean;
  ExprCtlDepth : LongInt;

Procedure SetRet(Base : LongInt);
Var K, N : LongInt;
Begin
  N := SP - Base;
  If N > Length(RetBuf) Then SetLength(RetBuf, N + 16);
  For K := 0 To N - 1 Do RetBuf[K] := Deref(Stk[Base + K]);
  For K := N To RetCnt - 1 Do RetBuf[K] := UndefV;
  RetCnt := N;
  PopTo(Base);
End;

Procedure SetRet1(Const V : TValue);
Var K : LongInt;
Begin
  If Length(RetBuf) < 1 Then SetLength(RetBuf, 16);
  For K := 1 To RetCnt - 1 Do RetBuf[K] := UndefV;
  RetBuf[0] := Deref(V);
  RetCnt := 1;
End;

Procedure ClearRet;
Var K : LongInt;
Begin
  For K := 0 To RetCnt - 1 Do RetBuf[K] := UndefV;
  RetCnt := 0;
End;

{ ---- noms symboliques ---- }

Function QualifyRun(Const Nm : AnsiString) : AnsiString;
Begin
  If Pos('::', Nm) > 0 Then
  Begin
    If Copy(Nm, 1, 2) = '::' Then Result := 'main' + Nm Else Result := Nm;
  End
  Else If IsSpecialVarName(Nm) Then Result := 'main::' + Nm
  Else Result := RunPkg + '::' + Nm;
  If StartsWith(Result, '*') Then Result := Copy(Result, 2, MaxLongInt);
End;

Function StrictRefErr(Const S, What : AnsiString) : AnsiString;
Var T : AnsiString;
Begin
  T := S;
  If Length(T) > 32 Then T := Copy(T, 1, 32) + '"...';
  If Length(S) > 32 Then
    Result := 'Can''t use string ("' + T + ') as ' + What + ' ref while "strict refs" in use'
  Else
    Result := 'Can''t use string ("' + T + '") as ' + What + ' ref while "strict refs" in use';
End;

{ ---- dereferences ---- }

Function DerefAV(Const V0 : TValue; N : PNode; Create : Boolean) : PAV;
Var V : TValue; O : PObj;
Begin
  Result := Nil;
  V := Deref(V0);
  Case V.K Of
    vkRef :
      Begin
        O := PObj(V.P);
        If O^.Kind = okAV Then Result := PAV(O)
        Else If O^.Kind = okGV Then Result := GvAV(PGV(O))
        Else DieStr('Not an ARRAY reference');
      End;
    vkGlob : Result := GvAV(PGV(V.P));
    vkUndef :
      Begin
        If Create Then Result := NewAV
        Else If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr('Can''t use an undefined value as an ARRAY reference');
      End;
  Else
    Begin
      If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr(StrictRefErr(ValStr(V), 'an ARRAY'));
      Result := GvAV(SymGet(QualifyRun(ValStr(V))));
    End;
  End;
End;

Function DerefHV(Const V0 : TValue; N : PNode; Create : Boolean) : PHV;
Var V : TValue; O : PObj;
Begin
  Result := Nil;
  V := Deref(V0);
  Case V.K Of
    vkRef :
      Begin
        O := PObj(V.P);
        If O^.Kind = okHV Then Result := PHV(O)
        Else If O^.Kind = okGV Then Result := GvHV(PGV(O))
        Else DieStr('Not a HASH reference');
      End;
    vkGlob : Result := GvHV(PGV(V.P));
    vkUndef :
      Begin
        If Create Then Result := NewHV
        Else If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr('Can''t use an undefined value as a HASH reference');
      End;
  Else
    Begin
      If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr(StrictRefErr(ValStr(V), 'a HASH'));
      Result := GvHV(SymGet(QualifyRun(ValStr(V))));
    End;
  End;
End;

Function DerefCV(Const V0 : TValue; N : PNode) : PCV;
Var V : TValue; O : PObj; G : PGV;
Begin
  Result := Nil;
  V := Deref(V0);
  Case V.K Of
    vkRef :
      Begin
        O := PObj(V.P);
        If O^.Kind = okCV Then Result := PCV(O)
        Else If O^.Kind = okGV Then Result := PGV(O)^.Cv
        Else If (O^.Bless <> '') And (OverloadClasses > 0) Then DieStr('Not a CODE reference')
        Else DieStr('Not a CODE reference');
      End;
    vkGlob : Result := PGV(V.P)^.Cv;
    vkUndef : DieStr('Can''t use an undefined value as a subroutine reference');
  Else
    Begin
      If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr(StrictRefErr(ValStr(V), 'a subroutine'));
      G := SymGet(QualifyRun(ValStr(V)));
      Result := G^.Cv;
      If Result = Nil Then DieStr('Undefined subroutine &' + G^.Name + ' called');
    End;
  End;
End;

Function DerefSV(Const V0 : TValue; N : PNode) : PSV;
Var V : TValue; O : PObj; G : PGV;
Begin
  Result := Nil;
  V := Deref(V0);
  Case V.K Of
    vkRef :
      Begin
        O := PObj(V.P);
        If O^.Kind = okSV Then Result := PSV(O)
        Else If O^.Kind = okGV Then Result := GvSV(PGV(O))
        Else DieStr('Not a SCALAR reference');
      End;
    vkGlob : Result := GvSV(PGV(V.P));
    vkUndef :
      If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr('Can''t use an undefined value as a SCALAR reference');
  Else
    Begin
      If (N <> Nil) And ((N^.Strict And 2) <> 0) Then DieStr(StrictRefErr(ValStr(V), 'a SCALAR'));
      G := SymGet(QualifyRun(ValStr(V)));
      SetupMagic(G);
      Result := GvSV(G);
    End;
  End;
End;

Function DerefGV(Const V0 : TValue; N : PNode) : PGV;
Var V : TValue; O : PObj;
Begin
  V := Deref(V0);
  Result := Nil;
  If V.K = vkGlob Then Result := PGV(V.P)
  Else If V.K = vkRef Then
  Begin
    O := PObj(V.P);
    If O^.Kind = okGV Then Result := PGV(O)
    Else If (O^.Kind = okSV) And (PSV(O)^.V.K = vkGlob) Then Result := PGV(PSV(O)^.V.P)
    Else DieStr('Not a GLOB reference');
  End
  Else
  Begin
    If (N <> Nil) And ((N^.Strict And 2) <> 0) And (V.K <> vkStr) Then DieStr(StrictRefErr(ValStr(V), 'a symbol'));
    Result := SymGet(QualifyRun(ValStr(V)));
  End;
End;

{ l'expression peut-elle recevoir une valeur (autovivification) ? }
Function IsLvalNode(N : PNode) : Boolean;
Begin
  Result := (N <> Nil) And (N^.Op In [opPadSv, opGvSv, opElem, opHElem, opRv2Sv, opMy, opLocal]);
End;

{ ---- variables lexicales ---- }

Function PadGet(N : PNode) : PObj;
Var F : PFrame;
Begin
  F := CurFrame;
  If (N^.I < Length(F^.Pad)) And (F^.Pad[N^.I] <> Nil) Then Result := F^.Pad[N^.I]
  Else Result := FramePadSlot(F, N^.I);
End;

Function DoMy(N : PNode) : PObj;
Var F : PFrame; O : PObj; Slot : LongInt; Kd : Char;
Begin
  F := CurFrame;
  Slot := N^.I;
  If Slot >= Length(F^.Pad) Then SetLength(F^.Pad, F^.Info^.NSlots + 8);
  Kd := N^.S[1];
  If N^.J = 1 Then
  Begin
    { state : une seule variable pour toute la vie du programme }
    If N^.Cache = Nil Then
    Begin
      Case Kd Of
        '@' : O := PObj(NewAV);
        '%' : O := PObj(NewHV);
      Else
        O := PObj(NewSV);
      End;
      N^.Cache := O;
      If NStateVars >= Length(StateVars) Then SetLength(StateVars, NStateVars * 2 + 16);
      StateVars[NStateVars] := O;
      Inc(NStateVars);
    End;
    F^.Pad[Slot] := PObj(N^.Cache);
    Result := PObj(N^.Cache);
    Exit;
  End;
  O := F^.Pad[Slot];
  If (O <> Nil) And ((O^.Flags And ofFresh) <> 0) Then
  Begin
    O^.Flags := O^.Flags And Not ofFresh;
    Result := O;
    Exit;
  End;
  Case Kd Of
    '@' : O := PObj(NewAV);
    '%' : O := PObj(NewHV);
  Else
    O := PObj(NewSV);
  End;
  F^.Pad[Slot] := O;
  Result := O;
End;

{ ---- local ---- }

Procedure SavePush(Kind : LongInt; G : PGV; O, Cont : PObj; Const Key : AnsiString; Idx : LongInt);
Begin
  If SaveTop >= Length(SaveStk) Then SetLength(SaveStk, SaveTop * 2 + 32);
  SaveStk[SaveTop].Kind := Kind;
  SaveStk[SaveTop].G := G;
  SaveStk[SaveTop].O := O;
  SaveStk[SaveTop].Cont := Cont;
  SaveStk[SaveTop].Key := Key;
  SaveStk[SaveTop].Idx := Idx;
  SaveStk[SaveTop].V := UndefV;
  Inc(SaveTop);
End;

Procedure RestoreSaves(ToTop : LongInt);
Var R : ^TSaveRec; H : PHV; A : PAV; G : PGV;
Begin
  While SaveTop > ToTop Do
  Begin
    Dec(SaveTop);
    R := @SaveStk[SaveTop];
    Case R^.Kind Of
      1 : R^.G^.Sv := PSV(R^.O);
      2 : R^.G^.Av := PAV(R^.O);
      3 : R^.G^.Hv := PHV(R^.O);
      4 :
        Begin
          H := PHV(R^.Cont);
          If R^.O = Nil Then HvDelete(H, R^.Key)
          Else HvStoreSV(H, R^.Key, PSV(R^.O));
          If (H^.H.Flags And ofEnv) <> 0 Then EnvChanged(R^.Key, PSV(R^.O));
        End;
      5 :
        Begin
          A := PAV(R^.Cont);
          If R^.Idx < AvLen(A) Then A^.Items[A^.Off + R^.Idx] := PSV(R^.O);
        End;
      6 : PSV(R^.O)^.V := R^.V;
      7 : R^.G^.Cv := PCV(R^.O);
      8 : R^.G^.Io := PIO(R^.O);
      10 :
        Begin
          { glob entier : O = copie de l'ancien GV }
          G := PGV(R^.O);
          R^.G^.Sv := G^.Sv; R^.G^.Av := G^.Av; R^.G^.Hv := G^.Hv;
          R^.G^.Cv := G^.Cv; R^.G^.Io := G^.Io;
        End;
      11 : RunPkg := R^.Key;
    End;
    R^.Key := '';
    R^.V := UndefV;
    R^.G := Nil; R^.O := Nil; R^.Cont := Nil;
  End;
End;

Function LocalizeSv(G : PGV) : PSV;
Var Old, S : PSV;
Begin
  Old := GvSV(G);
  SavePush(1, G, PObj(Old), Nil, '', 0);
  S := NewSV;
  S^.Magic := Old^.Magic;
  S^.Aux := Old^.Aux;
  If S^.Magic = mgAutoFlush Then S^.V := Old^.V;
  G^.Sv := S;
  Result := S;
End;

Function LocalizeOne(N : PNode) : PObj;
Var G, G2 : PGV; H : PHV; A : PAV; K : AnsiString; I : LongInt; Old, S : PSV;
Begin
  Result := Nil;
  Case N^.Op Of
    opGvSv : Result := PObj(LocalizeSv(PGV(N^.Cache)));
    opGvAv :
      Begin
        G := PGV(N^.Cache);
        SavePush(2, G, PObj(G^.Av), Nil, '', 0);
        G^.Av := NewAV;
        Result := PObj(G^.Av);
      End;
    opGvHv :
      Begin
        G := PGV(N^.Cache);
        SavePush(3, G, PObj(G^.Hv), Nil, '', 0);
        G^.Hv := NewHV;
        If (G = GvEnv) Then G^.Hv^.H.Flags := G^.Hv^.H.Flags Or ofEnv;
        Result := PObj(G^.Hv);
      End;
    opHElem :
      Begin
        H := EvalHV(N^.A, True);
        K := ValStr(EvalS(N^.B));
        Old := HvFetch(H, K);
        SavePush(4, Nil, PObj(Old), PObj(H), K, 0);
        S := NewSV;
        HvStoreSV(H, K, S);
        Result := PObj(S);
      End;
    opElem :
      Begin
        A := EvalAV(N^.A, True);
        I := ValInt(EvalS(N^.B));
        If I < 0 Then I := I + AvLen(A);
        Old := AvFetchLV(A, I);
        SavePush(5, Nil, PObj(Old), PObj(A), '', I);
        S := NewSV;
        A^.Items[A^.Off + I] := S;
        Result := PObj(S);
      End;
    opGlob, opRv2Gv :
      Begin
        If N^.Op = opGlob Then G := PGV(N^.Cache) Else G := DerefGV(EvalS(N^.A), N);
        G2 := NewGVObj;
        G2^.Sv := G^.Sv; G2^.Av := G^.Av; G2^.Hv := G^.Hv; G2^.Cv := G^.Cv; G2^.Io := G^.Io;
        SavePush(10, G, PObj(G2), Nil, '', 0);
        G^.Sv := Nil; G^.Av := Nil; G^.Hv := Nil; G^.Io := Nil;
        Result := PObj(G);
      End;
    opRv2Sv :
      Begin
        S := DerefSV(EvalS(N^.A), N);
        SavePush(6, Nil, PObj(S), Nil, '', 0);
        SaveStk[SaveTop - 1].V := S^.V;
        S^.V := UndefV;
        Result := PObj(S);
      End;
    opRv2Av :
      Begin
        A := EvalAV(N, True);
        Result := PObj(A);
      End;
    opRv2Hv :
      Begin
        H := EvalHV(N, True);
        Result := PObj(H);
      End;
    opPadSv, opPadAv, opPadHv :
      DieStr('Can''t localize lexical variable ' + N^.S);
    opAssign :
      Result := LocalizeOne(N^.A);
  Else
    DieStr('Can''t localize this expression');
  End;
End;

{ ---- conteneurs ---- }

Procedure RefreshMatchArrays(G : PGV; IsHash : Boolean);
Var A : PAV; H : PHV; K, N : LongInt;
Begin
  If IsHash Then
  Begin
    H := GvHV(G);
    HvClear(H);
    If MValid And (MProg <> Nil) Then
      For K := 0 To High(MProg^.Names) Do
        If (HvFind(H, MProg^.Names[K]) < 0) And (MCaps[2 * MProg^.NameGrp[K]] >= 0) Then
          HvStore(H, MProg^.Names[K], MGroup(MProg^.NameGrp[K]));
    Exit;
  End;
  A := GvAV(G);
  AvClear(A);
  If Not MValid Then Exit;
  N := Length(MCaps) Div 2;
  { @- et @+ s'arretent au dernier groupe reconnu }
  While (N > 1) And (MCaps[2 * (N - 1)] < 0) Do Dec(N);
  For K := 0 To N - 1 Do
  Begin
    If MCaps[2 * K] < 0 Then AvPush(A, UndefV)
    Else If G = GvMinus Then AvPush(A, MkInt(MCaps[2 * K]))
    Else AvPush(A, MkInt(MCaps[2 * K + 1]));
  End;
End;

Function EvalAV(N : PNode; Create : Boolean) : PAV;
Var S : PSV; V : TValue;
Begin
  Case N^.Op Of
    opPadAv : Result := PAV(PadGet(N));
    opGvAv :
      Begin
        If (PGV(N^.Cache) = GvMinus) Or (PGV(N^.Cache) = GvPlus) Then RefreshMatchArrays(PGV(N^.Cache), False);
        Result := GvAV(PGV(N^.Cache));
      End;
    opRv2Av :
      Begin
        If Create And IsLvalNode(N^.A) Then
        Begin
          S := EvalLV(N^.A);
          V := SvGet(S);
          If V.K = vkUndef Then
          Begin
            Result := NewAV;
            SvSet(S, MkRef(Result));
          End
          Else Result := DerefAV(V, N, True);
        End
        Else Result := DerefAV(EvalS(N^.A), N, Create);
      End;
    opMy : Result := PAV(DoMy(N));
    opLocal : Result := PAV(LocalizeOne(N^.A));
    opAnonArray :
      Begin
        V := EvalS(N);
        Result := PAV(V.P);
      End;
  Else
    Result := DerefAV(EvalS(N), N, Create);
  End;
End;

Function EvalHV(N : PNode; Create : Boolean) : PHV;
Var S : PSV; V : TValue;
Begin
  Case N^.Op Of
    opPadHv : Result := PHV(PadGet(N));
    opGvHv :
      Begin
        If PGV(N^.Cache) = GvPlusH Then RefreshMatchArrays(GvPlusH, True);
        Result := GvHV(PGV(N^.Cache));
      End;
    opRv2Hv :
      Begin
        If Create And IsLvalNode(N^.A) Then
        Begin
          S := EvalLV(N^.A);
          V := SvGet(S);
          If V.K = vkUndef Then
          Begin
            Result := NewHV;
            SvSet(S, MkRef(Result));
          End
          Else Result := DerefHV(V, N, True);
        End
        Else Result := DerefHV(EvalS(N^.A), N, Create);
      End;
    opMy : Result := PHV(DoMy(N));
    opLocal : Result := PHV(LocalizeOne(N^.A));
    opAnonHash :
      Begin
        V := EvalS(N);
        Result := PHV(V.P);
      End;
  Else
    Result := DerefHV(EvalS(N), N, Create);
  End;
End;

{ cle de hachage (les listes sont jointes par $;) }
Function HashKey(N : PNode) : AnsiString;
Var B, K : LongInt;
Begin
  If N^.Op = opConst Then
  Begin
    If N^.V.K = vkStr Then Result := N^.V.S Else Result := ValStr(N^.V);
  End
  Else If N^.Op = opList Then
  Begin
    B := SP;
    EvalL(N, False);
    Result := '';
    For K := B To SP - 1 Do
    Begin
      If K > B Then Result := Result + ValStr(SvGet(GvSV(GvSubSep)));
      Result := Result + ValStr(Stk[K]);
    End;
    PopTo(B);
  End
  Else Result := ValStr(EvalS(N));
End;

Function ElemIndex(A : PAV; N : PNode) : LongInt;
Var I : Int64;
Begin
  If (N^.Op = opConst) And (N^.V.K = vkInt) Then I := N^.V.I
  Else I := ValInt(EvalS(N));
  If I < 0 Then I := I + AvLen(A);
  Result := I;
End;

Function EvalLV(N : PNode) : PSV;
Var A : PAV; H : PHV; I : LongInt; S : PSV; V : TValue;
Begin
  Case N^.Op Of
    opPadSv : Result := PSV(PadGet(N));
    opGvSv : Result := GvSV(PGV(N^.Cache));
    opElem :
      Begin
        A := EvalAV(N^.A, True);
        I := ElemIndex(A, N^.B);
        If I < 0 Then DieStr('Modification of non-creatable array value attempted, subscript ' + IntToStr(I - AvLen(A)));
        Result := AvFetchLV(A, I);
      End;
    opHElem :
      Begin
        H := EvalHV(N^.A, True);
        Result := HvFetchLV(H, HashKey(N^.B));
      End;
    opRv2Sv :
      Begin
        If IsLvalNode(N^.A) Then
        Begin
          S := EvalLV(N^.A);
          V := SvGet(S);
          If V.K = vkUndef Then
          Begin
            Result := NewSV;
            SvSet(S, MkRef(Result));
            Exit;
          End;
          Result := DerefSV(V, N);
        End
        Else Result := DerefSV(EvalS(N^.A), N);
        If Result = Nil Then Result := NewSV;
      End;
    opMy : Result := PSV(DoMy(N));
    opLocal : Result := PSV(LocalizeOne(N^.A));
    opCond :
      If ValTrue(EvalS(N^.A)) Then Result := EvalLV(N^.B) Else Result := EvalLV(N^.C);
    opAssign :
      Begin
        DoAssign(N);
        If N^.A^.Op = opMy Then Result := PSV(CurFrame^.Pad[N^.A^.I])
        Else Result := EvalLV(N^.A);
      End;
    opPreInc, opPreDec :
      Begin
        EvalS(N);
        Result := EvalLV(N^.A);
      End;
    opList :
      If Length(N^.L) = 1 Then Result := EvalLV(N^.L[0])
      Else
      Begin
        Result := NewSV;
        Result^.V := EvalS(N);
      End;
  Else
    Begin
      Result := NewSV;
      Result^.V := EvalS(N);
    End;
  End;
End;

{ ---- operateurs ---- }

Function PowInt(B, E : Int64; Var Ok : Boolean) : Int64;
Var R : Int64;
Begin
  R := 1;
  Ok := True;
  While E > 0 Do
  Begin
    If (E And 1) <> 0 Then
    Begin
      If (B <> 0) And (Abs(R) > High(Int64) Div Abs(B)) Then Begin Ok := False; Result := 0; Exit; End;
      R := R * B;
    End;
    E := E Shr 1;
    If E > 0 Then
    Begin
      If (B <> 0) And (Abs(B) > 3037000499) Then Begin Ok := False; Result := 0; Exit; End;
      B := B * B;
    End;
  End;
  Result := R;
End;

Function PowD(X, Y : Double) : Double;
Var IY : Int64; R : Double; Neg : Boolean;
Begin
  If Y = 0 Then Begin Result := 1; Exit; End;
  If X = 0 Then
  Begin
    If Y < 0 Then Result := PosInf Else Result := 0;
    Exit;
  End;
  If (Frac(Y) = 0) And (Abs(Y) < 1.0E9) Then
  Begin
    IY := Trunc(Abs(Y));
    R := 1;
    Neg := Y < 0;
    While IY > 0 Do
    Begin
      If (IY And 1) <> 0 Then R := R * X;
      IY := IY Shr 1;
      If IY > 0 Then X := X * X;
      If (R > 1.0E300) Or (R < -1.0E300) Then Break;
    End;
    If Neg Then Result := 1 / R Else Result := R;
    Exit;
  End;
  If X < 0 Then
  Begin
    Result := NaNVal;
    Exit;
  End;
  Result := Exp(Y * Ln(X));
End;

Function ValUInt(Const V : TValue) : QWord;
Var D : Double;
Begin
  If (V.K = vkInt) Or (V.K = vkUInt) Then Result := QWord(V.I)
  Else
  Begin
    D := ValNum(V);
    If D < 0 Then Result := QWord(DblToInt64(D))
    Else If D >= 1.8446744073709552E19 Then Result := High(QWord)
    Else If D >= 9.2233720368547758E18 Then Result := QWord(DblToInt64(D - 9.2233720368547758E18)) + QWord($8000000000000000)
    Else Result := QWord(DblToInt64(D));
  End;
End;

Function MkNumResult(D : Double) : TValue;
Begin
  If (Frac(D) = 0) And (D < 9.0E15) And (D > -9.0E15) Then Result := MkInt(Trunc(D))
  Else Result := MkNum(D);
End;

Function NumCmp(Const A, B : TValue; Var Undef : Boolean) : LongInt;
Var IA, IB : Int64; DA, DB : Double; AI, BI : Boolean;
Begin
  Undef := False;
  AI := NumOf(A, IA, DA);
  BI := NumOf(B, IB, DB);
  If AI And BI Then
  Begin
    If IA < IB Then Result := -1 Else If IA > IB Then Result := 1 Else Result := 0;
    Exit;
  End;
  If AI Then DA := IA;
  If BI Then DB := IB;
  If (DA <> DA) Or (DB <> DB) Then
  Begin
    Undef := True;
    Result := 0;
    Exit;
  End;
  If DA < DB Then Result := -1 Else If DA > DB Then Result := 1 Else Result := 0;
End;

Function StrCmp(Const A, B : AnsiString) : LongInt;
Var K, N : LongInt;
Begin
  N := Length(A);
  If Length(B) < N Then N := Length(B);
  For K := 1 To N Do
    If A[K] <> B[K] Then
    Begin
      If Ord(A[K]) < Ord(B[K]) Then Result := -1 Else Result := 1;
      Exit;
    End;
  If Length(A) < Length(B) Then Result := -1
  Else If Length(A) > Length(B) Then Result := 1
  Else Result := 0;
End;

Function OvlName(Op : LongInt) : AnsiString;
Begin
  Case Op Of
    boAdd : Result := '+'; boSub : Result := '-'; boMul : Result := '*'; boDiv : Result := '/';
    boMod : Result := '%'; boPow : Result := '**'; boConcat : Result := '.'; boRepeat : Result := 'x';
    boNumEq : Result := '=='; boNumNe : Result := '!='; boNumLt : Result := '<'; boNumGt : Result := '>';
    boNumLe : Result := '<='; boNumGe : Result := '>='; boNumCmp : Result := '<=>';
    boStrEq : Result := 'eq'; boStrNe : Result := 'ne'; boStrLt : Result := 'lt'; boStrGt : Result := 'gt';
    boStrLe : Result := 'le'; boStrGe : Result := 'ge'; boStrCmp : Result := 'cmp';
    boBitAnd : Result := '&'; boBitOr : Result := '|'; boBitXor : Result := '^';
    boShl : Result := '<<'; boShr : Result := '>>';
  Else
    Result := '';
  End;
End;

Function IsaClass(Const Cls, Target : AnsiString; Depth : LongInt) : Boolean; Forward;

{ BinOpCore : une procedure par branche (temporaires geres) }
Procedure BOp0(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IA, IB, R : Int64; DA, DB : Double; AI, BI : Boolean; Q : QWord;
Begin
      Begin
        AI := NumOf(A, IA, DA);
        BI := NumOf(B, IB, DB);
        If AI And BI Then
        Begin
          Case Op Of
            boAdd :
              Begin
                R := IA + IB;
                If ((IA Xor R) And (IB Xor R)) < 0 Then
                Begin
                  If (IA >= 0) And (IB >= 0) Then Res := MkUInt(QWord(IA) + QWord(IB))
                  Else Res := MkNum(Double(IA) + Double(IB));
                End
                Else Res := MkInt(R);
              End;
            boSub :
              Begin
                R := IA - IB;
                If ((IA Xor IB) And (IA Xor R)) < 0 Then
                Begin
                  If (IA >= 0) And (IB < 0) And (IB <> Low(Int64)) Then Res := MkUInt(QWord(IA) + QWord(-IB))
                  Else Res := MkNum(Double(IA) - Double(IB));
                End
                Else Res := MkInt(R);
              End;
          Else
            Begin
              If (Abs(IA) < 3037000499) And (Abs(IB) < 3037000499) Then Res := MkInt(IA * IB)
              Else If (IA = 0) Or (IB = 0) Then Res := MkInt(0)
              Else If (IA <> Low(Int64)) And (IB <> Low(Int64)) And (QWord(Abs(IA)) <= High(QWord) Div QWord(Abs(IB))) Then
              Begin
                Q := QWord(Abs(IA)) * QWord(Abs(IB));
                If (IA < 0) <> (IB < 0) Then
                Begin
                  If Q <= QWord(High(Int64)) + 1 Then Res := MkInt(-Int64(Q - 1) - 1)
                  Else Res := MkNum(-(Double(Abs(IA)) * Double(Abs(IB))));
                End
                Else Res := MkUInt(Q);
              End
              Else Res := MkNum(Double(IA) * Double(IB));
            End;
          End;
          Exit;
        End;
        If AI Then DA := IA;
        If BI Then DB := IB;
        Case Op Of
          boAdd : Res := MkNum(DA + DB);
          boSub : Res := MkNum(DA - DB);
        Else
          Res := MkNum(DA * DB);
        End;
      End;
End;

Procedure BOp1(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IA, IB : Int64; DA, DB : Double; AI, BI : Boolean;
Begin
      Begin
        AI := NumOf(A, IA, DA);
        BI := NumOf(B, IB, DB);
        If BI Then DB := IB;
        If DB = 0 Then DieStr('Illegal division by zero');
        If AI And BI And (IB <> 0) And ((IA Mod IB) = 0) And Not ((IA = Low(Int64)) And (IB = -1)) Then
          Res := MkInt(IA Div IB)
        Else
        Begin
          If AI Then DA := IA;
          Res := MkNum(DA / DB);
        End;
      End;
End;

Procedure BOp2(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IA, IB, R : Int64; DA, DB : Double; AI, BI : Boolean;
Begin
      Begin
        AI := NumOf(A, IA, DA);
        BI := NumOf(B, IB, DB);
        If Not AI Then IA := DblToInt64(DA);
        If Not BI Then IB := DblToInt64(DB);
        If IB = 0 Then DieStr('Illegal modulus zero');
        If (IB = -1) Then R := 0
        Else R := IA Mod IB;
        If (R <> 0) And ((R < 0) <> (IB < 0)) Then R := R + IB;
        Res := MkInt(R);
      End;
End;

Procedure BOp3(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IA, IB, R : Int64; DA, DB : Double; AI, BI, Ok : Boolean; Q, Q2 : QWord; Bits : LongInt;
Begin
      Begin
        AI := NumOf(A, IA, DA);
        BI := NumOf(B, IB, DB);
        If AI And BI And (IB >= 0) And (IA <> Low(Int64)) Then
        Begin
          { regles de Perl : base puissance de 2 -> flottant ; sinon entier
            si (bits de la base) * exposant <= 64 }
          Q := QWord(Abs(IA));
          If (Q And (Q - 1)) <> 0 Then
          Begin
            Bits := 0;
            While (Q Shr Bits) <> 0 Do Inc(Bits);
            If Bits * IB <= 64 Then
            Begin
              R := PowInt(IA, IB, Ok);
              If Ok Then
              Begin
                Res := MkInt(R);
                Exit;
              End;
              If IA > 0 Then
              Begin
                Q2 := 1;
                For Bits := 1 To IB Do Q2 := Q2 * Q;
                Res := MkUInt(Q2);
                Exit;
              End;
            End;
          End;
        End;
        If AI Then DA := IA;
        If BI Then DB := IB;
        Res := MkNum(PowD(DA, DB));
      End;
End;

Procedure BOp4(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Begin
Res := MkStr(ValStr(A) + ValStr(B));
End;

Procedure BOp5(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IB : Int64; SA : AnsiString;
Begin
      Begin
        IB := ValInt(B);
        SA := ValStr(A);
        If (IB <= 0) Or (SA = '') Then Res := MkStr('')
        Else Res := MkStr(RepStr(SA, IB));
      End;
End;

Procedure BOp6(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var U : Boolean; C : LongInt;
Begin
      Begin
        C := NumCmp(A, B, U);
        If U Then
        Begin
          If Op = boNumCmp Then Res := UndefV
          Else Res := MkBool(Op = boNumNe);
          Exit;
        End;
        Case Op Of
          boNumEq : Res := MkBool(C = 0);
          boNumNe : Res := MkBool(C <> 0);
          boNumLt : Res := MkBool(C < 0);
          boNumGt : Res := MkBool(C > 0);
          boNumLe : Res := MkBool(C <= 0);
          boNumGe : Res := MkBool(C >= 0);
        Else
          Res := MkInt(C);
        End;
      End;
End;

Procedure BOp7(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Begin
Res := MkBool(ValStr(A) = ValStr(B));
End;

Procedure BOp8(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Begin
Res := MkBool(ValStr(A) <> ValStr(B));
End;

Procedure BOp9(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var C : LongInt;
Begin
      Begin
        C := StrCmp(ValStr(A), ValStr(B));
        Case Op Of
          boStrLt : Res := MkBool(C < 0);
          boStrGt : Res := MkBool(C > 0);
          boStrLe : Res := MkBool(C <= 0);
          boStrGe : Res := MkBool(C >= 0);
        Else
          Res := MkInt(C);
        End;
      End;
End;

Procedure BOp10(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var SA, SB, T : AnsiString; K : LongInt; QA, QB : QWord;
Begin
      Begin
        If (A.K = vkStr) And (B.K = vkStr) Then
        Begin
          SA := A.S; SB := B.S;
          If Op = boBitAnd Then
          Begin
            If Length(SB) < Length(SA) Then SetLength(SA, Length(SB));
            For K := 1 To Length(SA) Do SA[K] := Chr(Ord(SA[K]) And Ord(SB[K]));
            Res := MkStr(SA);
          End
          Else
          Begin
            If Length(SA) < Length(SB) Then Begin T := SA; SA := SB; SB := T; End;
            UniqueString(SA);
            For K := 1 To Length(SB) Do
              If Op = boBitOr Then SA[K] := Chr(Ord(SA[K]) Or Ord(SB[K]))
              Else SA[K] := Chr(Ord(SA[K]) Xor Ord(SB[K]));
            Res := MkStr(SA);
          End;
          Exit;
        End;
        QA := ValUInt(A);
        QB := ValUInt(B);
        Case Op Of
          boBitAnd : Res := MkUInt(QA And QB);
          boBitOr : Res := MkUInt(QA Or QB);
        Else
          Res := MkUInt(QA Xor QB);
        End;
      End;
End;

Procedure BOp11(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IB : Int64;
Begin
      Begin
        IB := ValInt(B);
        If IB >= 64 Then Res := MkInt(0)
        Else Res := MkUInt(ValUInt(A) Shl IB);
      End;
End;

Procedure BOp12(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var IB : Int64;
Begin
      Begin
        IB := ValInt(B);
        If IB >= 64 Then Res := MkInt(0)
        Else Res := MkUInt(ValUInt(A) Shr IB);
      End;
End;

Procedure BOp13(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var K : LongInt;
Begin
      Begin
        If (A.K = vkRef) And (PObj(A.P)^.Bless <> '') Then
          Res := MkBool(IsaClass(PObj(A.P)^.Bless, ValStr(B), 0))
        Else Res := MkBool(False);
      End;
End;

Procedure BOp14(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Var K : LongInt;
Begin
      Begin
        If ((A.K In [vkInt, vkNum]) Or (B.K In [vkInt, vkNum])) Then Res := MkBool(ValNum(A) = ValNum(B))
        Else Res := MkBool(ValStr(A) = ValStr(B));
      End;
End;

Procedure BOp15(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Begin
    Res := UndefV;
End;

Procedure BinOpCoreDisp(Op : LongInt; Const A, B : TValue; Var Res : TValue);
Begin
  Case Op Of
    boAdd, boSub, boMul : BOp0(Op, A, B, Res);
    boDiv : BOp1(Op, A, B, Res);
    boMod : BOp2(Op, A, B, Res);
    boPow : BOp3(Op, A, B, Res);
    boConcat : BOp4(Op, A, B, Res);
    boRepeat : BOp5(Op, A, B, Res);
    boNumEq, boNumNe, boNumLt, boNumGt, boNumLe, boNumGe, boNumCmp : BOp6(Op, A, B, Res);
    boStrEq : BOp7(Op, A, B, Res);
    boStrNe : BOp8(Op, A, B, Res);
    boStrLt, boStrGt, boStrLe, boStrGe, boStrCmp : BOp9(Op, A, B, Res);
    boBitAnd, boBitOr, boBitXor : BOp10(Op, A, B, Res);
    boShl : BOp11(Op, A, B, Res);
    boShr : BOp12(Op, A, B, Res);
    boIsa : BOp13(Op, A, B, Res);
    boSmart : BOp14(Op, A, B, Res);
  Else
    BOp15(Op, A, B, Res);
  End;
End;

Function BinOpCore(Op : LongInt; Const A, B : TValue) : TValue;
Begin
  BinOpCoreDisp(Op, A, B, Result);
End;

Function BinOpFull(Op : LongInt; Const A0, B0 : TValue) : TValue;
Var A, B : TValue;
Begin
  A := Deref(A0);
  B := Deref(B0);
  If (OverloadClasses > 0) And (((A.K = vkRef) And (PObj(A.P)^.Bless <> '')) Or ((B.K = vkRef) And (PObj(B.P)^.Bless <> ''))) Then
    If OverloadBin(OvlName(Op), A, B, Result) Then Exit;
  Result := BinOpCore(Op, A, B);
End;

{ affectations sans temporaire gere (voir EvalS) }
Procedure SetIntV(Var V : TValue; I : Int64);
Begin
  V.K := vkInt;
  V.I := I;
  V.N := 0;
  If Pointer(V.S) <> Nil Then V.S := '';
  V.P := Nil;
End;

Procedure SetBoolV(Var V : TValue; B : Boolean);
Begin
  If B Then SetIntV(V, 1)
  Else
  Begin
    V.K := vkStr;
    V.I := 0;
    V.N := 0;
    If Pointer(V.S) <> Nil Then V.S := '';
    V.P := Nil;
  End;
End;

Procedure BinOpFullV(Op : LongInt; Const A0, B0 : TValue; Var R : TValue);
Begin
  R := BinOpFull(Op, A0, B0);
End;

{ chemin rapide : deux entiers et une operation simple. Les autres cas vont
  a BinOpFull (ses nombreux temporaires geres coutent cher a chaque appel) }
Function BinOp(Op : LongInt; Const A0, B0 : TValue) : TValue;
Var IA, IB, R : Int64;
Begin
  If (A0.K = vkInt) And (B0.K = vkInt) Then
  Begin
    IA := A0.I;
    IB := B0.I;
    Case Op Of
      boAdd :
        Begin
          R := IA + IB;
          If ((IA Xor R) And (IB Xor R)) >= 0 Then Begin SetIntV(Result, R); Exit; End;
        End;
      boSub :
        Begin
          R := IA - IB;
          If ((IA Xor IB) And (IA Xor R)) >= 0 Then Begin SetIntV(Result, R); Exit; End;
        End;
      boMul :
        If (Abs(IA) < 3037000499) And (Abs(IB) < 3037000499) Then Begin SetIntV(Result, IA * IB); Exit; End;
      boNumEq : Begin SetBoolV(Result, IA = IB); Exit; End;
      boNumNe : Begin SetBoolV(Result, IA <> IB); Exit; End;
      boNumLt : Begin SetBoolV(Result, IA < IB); Exit; End;
      boNumGt : Begin SetBoolV(Result, IA > IB); Exit; End;
      boNumLe : Begin SetBoolV(Result, IA <= IB); Exit; End;
      boNumGe : Begin SetBoolV(Result, IA >= IB); Exit; End;
      boNumCmp :
        Begin
          If IA < IB Then SetIntV(Result, -1) Else If IA > IB Then Result := MkInt(1) Else Result := MkInt(0);
          Exit;
        End;
    End;
  End;
  BinOpFullV(Op, A0, B0, Result);
End;

Function NegValue(Const V0 : TValue) : TValue;
Var V, R : TValue; I : Int64; D : Double; S : AnsiString;
Begin
  V := Deref(V0);
  If (V.K = vkRef) And (PObj(V.P)^.Bless <> '') And (OverloadClasses > 0) Then
    If OverloadBin('neg', V, UndefV, R) Then Begin Result := R; Exit; End
    Else If OverloadBin('-', MkInt(0), V, R) Then Begin Result := R; Exit; End;
  If V.K = vkStr Then
  Begin
    S := V.S;
    If (S <> '') And IsIdStart(S[1]) Then Begin Result := MkStr('-' + S); Exit; End;
    If (S <> '') And (S[1] = '-') And (Length(S) > 1) And Not (S[2] In ['0'..'9', '.']) Then Begin Result := MkStr('+' + Copy(S, 2, MaxLongInt)); Exit; End;
    If (S <> '') And (S[1] = '+') And (Length(S) > 1) And Not (S[2] In ['0'..'9', '.']) Then Begin Result := MkStr('-' + Copy(S, 2, MaxLongInt)); Exit; End;
  End;
  If (V.K = vkUInt) And (QWord(V.I) = QWord($8000000000000000)) Then Result := MkInt(Low(Int64))
  Else If NumOf(V, I, D) And (I <> Low(Int64)) Then Result := MkInt(-I)
  Else
  Begin
    If NumOf(V, I, D) Then D := I;
    Result := MkNum(-D);
  End;
End;

{ ---- increment / decrement ---- }

Function IncValue(Const V : TValue; Delta : LongInt) : TValue;
Var I : Int64; D : Double;
Begin
  If (Delta > 0) And (V.K = vkStr) And (V.S <> '') And IsMagicIncStr(V.S) Then
  Begin
    Result := MkStr(MagicInc(V.S));
    Exit;
  End;
  If V.K = vkUndef Then
  Begin
    Result := MkInt(Delta);
    Exit;
  End;
  If NumOf(V, I, D) Then
  Begin
    If ((Delta > 0) And (I = High(Int64))) Or ((Delta < 0) And (I = Low(Int64))) Then Result := MkNum(Double(I) + Delta)
    Else Result := MkInt(I + Delta);
  End
  Else Result := MkNum(D + Delta);
End;

{ ---- appels ---- }

Function NewFrame : PFrame;
Begin
  Inc(FrameTop);
  If FrameTop >= Length(Frames) Then SetLength(Frames, FrameTop + 32);
  If FrameTop >= Length(FramePool) Then SetLength(FramePool, FrameTop + 32);
  Result := FramePool[FrameTop];
  If Result = Nil Then
  Begin
    New(Result);
    FillChar(Result^, SizeOf(TFrame), 0);
    FramePool[FrameTop] := Result;
  End;
  Frames[FrameTop] := Result;
End;

Procedure PopFrame;
Begin
  Frames[FrameTop] := Nil;
  Dec(FrameTop);
  CurFrame := Frames[FrameTop];
End;

{ AUTOLOAD d'une fonction : rend la sous-routine AUTOLOAD du paquet }
Function FindAutoload(Const FullName : AnsiString) : PCV;
Var P : LongInt; Pkg : AnsiString; G : PGV;
Begin
  Result := Nil;
  P := Length(FullName);
  While (P > 1) And Not ((FullName[P] = ':') And (FullName[P - 1] = ':')) Do Dec(P);
  If P <= 1 Then Exit;
  Pkg := Copy(FullName, 1, P - 2);
  G := SymFind(Pkg + '::AUTOLOAD');
  If (G <> Nil) And (G^.Cv <> Nil) And G^.Cv^.Defined Then
  Begin
    Result := G^.Cv;
    GvSV(SymGet(Pkg + '::AUTOLOAD'))^.V := MkStr(FullName);
  End;
End;

Function CallSub(C : PCV; Base, Ctx : LongInt) : LongInt;
Var A : PAV; K, N : LongInt; F : PFrame; SaveLn, SaveFl, SaveRetCtx, SaveTop0 : LongInt; SavePkg : AnsiString;
    V : TValue; R : LongInt; Info : PSubInfo; C2 : PCV; Done : Boolean;
    SaveFT, SaveSP, SaveDepth : LongInt;
Begin
  If C = Nil Then DieStr('Not a CODE reference');
  If C^.Native <> 0 Then
  Begin
    Result := NativeCall(C, Base, Ctx);
    Exit;
  End;
  If C^.IsConst Then
  Begin
    PopTo(Base);
    If Ctx = cxList Then
    Begin
      If Length(C^.ConstList) > 0 Then
        For K := 0 To High(C^.ConstList) Do Push(C^.ConstList[K])
      Else Push(C^.ConstV);
    End
    Else If Ctx = cxScalar Then
    Begin
      If Length(C^.ConstList) > 0 Then Push(C^.ConstList[High(C^.ConstList)]) Else Push(C^.ConstV);
    End;
    Result := SP - Base;
    Exit;
  End;
  If Not C^.Defined Then
  Begin
    C2 := FindAutoload(C^.Name);
    If C2 = Nil Then DieStr('Undefined subroutine &' + C^.Name + ' called');
    C := C2;
  End;
  If CallDepth >= MAX_DEPTH Then DieStr('Deep recursion limit (' + IntToStr(MAX_DEPTH) + ') exceeded in subroutine "' + C^.Name + '"');
  Inc(CallDepth);
  N := SP - Base;
  A := NewAV;
  AvReserve(A, N);
  For K := 0 To N - 1 Do
  Begin
    V := Stk[Base + K];
    If V.K = vkAlias Then A^.Items[K] := PSV(V.P)
    Else A^.Items[K] := SvNew(V);
  End;
  A^.Cnt := N;
  PopTo(Base);
  Info := C^.Info;
  F := NewFrame;
  F^.CV := C;
  F^.Info := Info;
  F^.Args := A;
  F^.Ctx := Ctx;
  F^.Pkg := RunPkg;
  F^.CallLine := CurLn;
  F^.CallFile := CurFl;
  F^.SubName := C^.Name;
  F^.IsEval := False;
  F^.HasArgs := True;
  SetLength(F^.Pad, Info^.NSlots);
  For K := 0 To Info^.NSlots - 1 Do F^.Pad[K] := Nil;
  For K := 0 To High(Info^.Caps) Do
    If K <= High(C^.Caps) Then F^.Pad[Info^.Caps[K].Inner] := C^.Caps[K];
  CurFrame := F;
  SaveLn := CurLn; SaveFl := CurFl; SavePkg := RunPkg; SaveRetCtx := RetCtx;
  SaveTop0 := SaveTop;
  RunPkg := C^.Pkg;
  RetCtx := Ctx;
  { @_ du cadre : la variable globale main::_ pointe sur le tableau }
  SavePush(2, GvUnder, PObj(GvUnder^.Av), Nil, '', 0);
  GvUnder^.Av := A;
  If Info^.HasExprCtl Then
  Begin
    SaveFT := FrameTop; SaveSP := SP; SaveDepth := CallDepth;
    Done := False;
    Try
      R := ExecFinal(C^.Body, Ctx);
      Done := True;
    Except
      If (ExcKind = ekCtl) And (CtlCode = crReturn) Then
      Begin
        While FrameTop > SaveFT Do PopFrame;
        CurFrame := Frames[FrameTop];
        PopTo(SaveSP);
        CallDepth := SaveDepth;
        R := crReturn;
      End
      Else ThrowExc(ExcKind);
    End;
    If Done Then ;
  End
  Else R := ExecFinal(C^.Body, Ctx);
  If (R = crNext) Or (R = crLast) Or (R = crRedo) Then
  Begin
    { next/last hors d'une boucle dans la sous-routine : remonte a l'appelant }
    RestoreSaves(SaveTop0);
    PopFrame;
    CurLn := SaveLn; CurFl := SaveFl; RunPkg := SavePkg; RetCtx := SaveRetCtx;
    Dec(CallDepth);
    CtlCode := R;
    ThrowExc(ekCtl);
  End;
  RestoreSaves(SaveTop0);
  PopFrame;
  CurLn := SaveLn; CurFl := SaveFl; RunPkg := SavePkg; RetCtx := SaveRetCtx;
  Dec(CallDepth);
  If NumDestroyable > 0 Then DestroyPending := True;
  { resultats }
  If Ctx = cxList Then
  Begin
    For K := 0 To RetCnt - 1 Do Push(RetBuf[K]);
  End
  Else If Ctx = cxScalar Then
  Begin
    If RetCnt > 0 Then Push(RetBuf[RetCnt - 1]) Else Push(UndefV);
  End;
  ClearRet;
  Result := SP - Base;
End;

Function CallSV(Const Code : TValue; Base, Ctx : LongInt) : LongInt;
Begin
  Result := CallSub(DerefCV(Code, Nil), Base, Ctx);
End;

{ appel avec les valeurs de la pile ; rend la valeur scalaire }
Function CallScalar(C : PCV; Base : LongInt) : TValue;
Begin
  CallSub(C, Base, cxScalar);
  Result := Stk[Base];
  PopTo(Base);
End;

{ ---- methodes ---- }

Function PkgExists(Const P : AnsiString) : Boolean;
Var K : LongInt; Pre : AnsiString;
Begin
  Pre := P + '::';
  Result := False;
  For K := 0 To SymCnt - 1 Do
    If StartsWith(SymKeys[K], Pre) Then
    Begin
      Result := True;
      Exit;
    End;
End;

Function FindMethodIn(Const Cls, Meth : AnsiString; Depth : LongInt) : PCV;
Var G : PGV; K : LongInt; A : PAV;
Begin
  Result := Nil;
  If Depth > 100 Then DieStr('Recursive inheritance detected in package ''' + Cls + '''');
  G := SymFind(Cls + '::' + Meth);
  If (G <> Nil) And (G^.Cv <> Nil) And (G^.Cv^.Defined Or (G^.Cv^.Native <> 0) Or G^.Cv^.IsConst) Then
  Begin
    Result := G^.Cv;
    Exit;
  End;
  G := SymFind(Cls + '::ISA');
  If (G <> Nil) And (G^.Av <> Nil) Then
  Begin
    A := G^.Av;
    For K := 0 To AvLen(A) - 1 Do
    Begin
      If AvFetch(A, K) = Nil Then Continue;
      Result := FindMethodIn(SvStr(AvFetch(A, K)), Meth, Depth + 1);
      If Result <> Nil Then Exit;
    End;
  End;
End;

Function FindMethod(Const Cls, Meth : AnsiString) : PCV;
Begin
  Result := FindMethodIn(Cls, Meth, 0);
  If Result = Nil Then Result := FindMethodIn('UNIVERSAL', Meth, 0);
End;

Function IsaClass(Const Cls, Target : AnsiString; Depth : LongInt) : Boolean;
Var G : PGV; K : LongInt; A : PAV;
Begin
  Result := Cls = Target;
  If Result Or (Depth > 100) Then Exit;
  G := SymFind(Cls + '::ISA');
  If (G <> Nil) And (G^.Av <> Nil) Then
  Begin
    A := G^.Av;
    For K := 0 To AvLen(A) - 1 Do
      If (AvFetch(A, K) <> Nil) And IsaClass(SvStr(AvFetch(A, K)), Target, Depth + 1) Then
      Begin
        Result := True;
        Exit;
      End;
  End;
End;

Function ClassHasDestroy(Const Pkg : AnsiString) : Boolean;
Begin
  Result := FindMethodIn(Pkg, 'DESTROY', 0) <> Nil;
End;

Function IsFileHandleValue(Const V : TValue; Var G : PGV) : Boolean; Forward;
Function IoMethod(G : PGV; Const Meth : AnsiString; Base, Ctx : LongInt) : LongInt; Forward;

Function DoMethodCall(N : PNode; Ctx : LongInt) : LongInt;
Var Base, K, P : LongInt; Inv, MV : TValue; Meth, Cls, Pkg : AnsiString; C : PCV; G : PGV; Super : Boolean;
Begin
  Base := SP;
  Inv := Deref(EvalS(N^.A));
  Push(Inv);
  For K := 0 To High(N^.L) Do EvalL(N^.L[K], True);
  If N^.B <> Nil Then
  Begin
    MV := Deref(EvalS(N^.B));
    If (MV.K = vkRef) And (PObj(MV.P)^.Kind = okCV) Then
    Begin
      Result := CallSub(PCV(MV.P), Base, Ctx);
      Exit;
    End;
    Meth := ValStr(MV);
  End
  Else Meth := N^.S;
  { classe de l'invoquant }
  If (Inv.K = vkRef) And (PObj(Inv.P)^.Bless <> '') Then Cls := PObj(Inv.P)^.Bless
  Else If IsFileHandleValue(Inv, G) Then
  Begin
    Result := IoMethod(G, Meth, Base, Ctx);
    Exit;
  End
  Else If Inv.K = vkRef Then
    DieStr('Can''t call method "' + Meth + '" on unblessed reference')
  Else If Inv.K = vkUndef Then
    DieStr('Can''t call method "' + Meth + '" on an undefined value')
  Else
  Begin
    Cls := ValStr(Inv);
    If Cls = '' Then DieStr('Can''t call method "' + Meth + '" without a package or object reference');
    If StartsWith(Cls, '::') Then Cls := 'main' + Cls;
  End;
  Super := StartsWith(Meth, 'SUPER::');
  C := Nil;
  If Super Then
  Begin
    Meth := Copy(Meth, 8, MaxLongInt);
    G := SymFind(N^.S2 + '::ISA');
    If (G <> Nil) And (G^.Av <> Nil) Then
      For K := 0 To AvLen(G^.Av) - 1 Do
      Begin
        C := FindMethodIn(SvStr(AvFetch(G^.Av, K)), Meth, 1);
        If C <> Nil Then Break;
      End;
    If C = Nil Then C := FindMethodIn('UNIVERSAL', Meth, 0);
  End
  Else If Pos('::', Meth) > 0 Then
  Begin
    { $obj->Paquet::methode }
    G := SymFind(Meth);
    If (G <> Nil) Then C := G^.Cv;
  End
  Else C := FindMethod(Cls, Meth);
  If C = Nil Then
  Begin
    { AUTOLOAD }
    If Meth <> 'DESTROY' Then
    Begin
      If Super Then C := Nil Else C := FindMethod(Cls, 'AUTOLOAD');
      If (C <> Nil) And (C^.Native = 0) Then
      Begin
        Pkg := C^.Pkg;
        GvSV(SymGet(Pkg + '::AUTOLOAD'))^.V := MkStr(Cls + '::' + Meth);
      End
      Else C := Nil;
    End;
    If C = Nil Then
    Begin
      If (Meth = 'DESTROY') Then
      Begin
        PopTo(Base);
        Result := 0;
        If Ctx = cxScalar Then Begin Push(UndefV); Result := 1; End;
        Exit;
      End;
      If (Inv.K <> vkRef) And Not PkgExists(Cls) Then
        DieStr('Can''t locate object method "' + Meth + '" via package "' + Cls + '" (perhaps you forgot to load "' + Cls + '"?)')
      Else
        DieStr('Can''t locate object method "' + Meth + '" via package "' + Cls + '"');
    End;
  End;
  Result := CallSub(C, Base, Ctx);
  If P = 0 Then ;
End;

{ arguments selon le prototype }
Procedure PushProtoArgs(N : PNode; Const Proto : AnsiString);
Var K, P : LongInt; Ch : Char; A : PNode;
Begin
  P := 1;
  K := 0;
  While K <= High(N^.L) Do
  Begin
    A := N^.L[K];
    While (P <= Length(Proto)) And (Proto[P] = ';') Do Inc(P);
    If P > Length(Proto) Then
    Begin
      EvalL(A, True);
      Inc(K);
      Continue;
    End;
    Ch := Proto[P];
    If Ch = '\' Then
    Begin
      Inc(P);
      If (P <= Length(Proto)) And (Proto[P] = '[') Then
      Begin
        While (P <= Length(Proto)) And (Proto[P] <> ']') Do Inc(P);
      End;
      Inc(P);
      Case A^.Op Of
        opPadAv, opGvAv, opRv2Av : Push(MkRef(EvalAV(A, True)));
        opPadHv, opGvHv, opRv2Hv : Push(MkRef(EvalHV(A, True)));
        opMy :
          If A^.S[1] = '@' Then Push(MkRef(EvalAV(A, True)))
          Else If A^.S[1] = '%' Then Push(MkRef(EvalHV(A, True)))
          Else Push(MkRef(EvalLV(A)));
      Else
        Push(MkRef(EvalLV(A)));
      End;
    End
    Else If (Ch = '$') Or (Ch = '_') Then
    Begin
      Inc(P);
      Push(EvalS(A));
    End
    Else If Ch = '+' Then
    Begin
      Inc(P);
      Case A^.Op Of
        opPadAv, opGvAv, opRv2Av : Push(MkRef(EvalAV(A, True)));
        opPadHv, opGvHv, opRv2Hv : Push(MkRef(EvalHV(A, True)));
      Else
        Push(EvalS(A));
      End;
    End
    Else If (Ch = '@') Or (Ch = '%') Then
    Begin
      EvalL(A, True);
    End
    Else
    Begin
      Inc(P);
      EvalL(A, True);
    End;
    Inc(K);
  End;
  { _ : $_ par defaut }
  While (P <= Length(Proto)) And (Proto[P] = ';') Do Inc(P);
  If (P <= Length(Proto)) And (Proto[P] = '_') And (K = Length(N^.L)) Then Push(SvGet(GvSV(GvUnder)));
End;

Function DoCall(N : PNode; Ctx : LongInt) : LongInt;
Var G : PGV; C : PCV; Base, K : LongInt; A : PAV;
Begin
  G := PGV(N^.Cache);
  C := G^.Cv;
  If (C = Nil) Or (Not C^.Defined And (C^.Native = 0) And Not C^.IsConst) Then
  Begin
    { fonction du paquet main appelee sans paquet depuis un autre ? non : AUTOLOAD }
    C := FindAutoload(G^.Name);
    If C = Nil Then
    Begin
      If (Pos('::', N^.S2) = 0) And (G^.Name <> 'main::' + N^.S2) Then
      Begin
        G := SymFind('main::' + N^.S2);
        If (G <> Nil) And (G^.Cv <> Nil) And (G^.Cv^.Native <> 0) And (StartsWith(N^.S2, 'CORE')) Then C := G^.Cv;
      End;
      If C = Nil Then DieStr('Undefined subroutine &' + PGV(N^.Cache)^.Name + ' called');
    End;
  End;
  Base := SP;
  If (N^.I And 2) <> 0 Then
  Begin
    { &foo; : partage @_ }
    A := CurFrame^.Args;
    If A <> Nil Then
      For K := 0 To AvLen(A) - 1 Do PushAlias(AvFetchLV(A, K));
  End
  Else If C^.HasProto And (C^.Proto <> '') And ((N^.I And 4) = 0) Then PushProtoArgs(N, C^.Proto)
  Else
    For K := 0 To High(N^.L) Do EvalL(N^.L[K], True);
  Result := CallSub(C, Base, Ctx);
End;

Function DoCallRef(N : PNode; Ctx : LongInt) : LongInt;
Var Base, K : LongInt; CV : TValue; C : PCV; A : PAV;
Begin
  CV := EvalS(N^.A);
  C := DerefCV(CV, N);
  Base := SP;
  If (N^.I And 2) <> 0 Then
  Begin
    A := CurFrame^.Args;
    If A <> Nil Then
      For K := 0 To AvLen(A) - 1 Do PushAlias(AvFetchLV(A, K));
  End
  Else
    For K := 0 To High(N^.L) Do EvalL(N^.L[K], True);
  Result := CallSub(C, Base, Ctx);
End;

{ fermeture : capture des variables du cadre courant }
Function MakeClosure(P : PCV) : TValue;
Var C : PCV; K : LongInt;
Begin
  If Length(P^.Info^.Caps) = 0 Then
  Begin
    Result := MkRef(P);
    Exit;
  End;
  C := NewCV;
  C^.Name := P^.Name; C^.Pkg := P^.Pkg; C^.Proto := P^.Proto; C^.FileName := P^.FileName;
  C^.Body := P^.Body; C^.Info := P^.Info; C^.HasProto := P^.HasProto; C^.Defined := True;
  C^.IsClosure := True; C^.Line := P^.Line;
  SetLength(C^.Caps, Length(P^.Info^.Caps));
  For K := 0 To High(P^.Info^.Caps) Do
    C^.Caps[K] := FramePadSlot(CurFrame, P^.Info^.Caps[K].Outer);
  Result := MkRef(C);
End;

{ ---- affectations ---- }

Procedure AssignGlob(G : PGV; Const V0 : TValue);
Var V : TValue; O : PObj; G2 : PGV;
Begin
  V := Deref(V0);
  If V.K = vkGlob Then
  Begin
    G2 := PGV(V.P);
    G^.Sv := GvSV(G2); G^.Av := GvAV(G2); G^.Hv := GvHV(G2); G^.Cv := G2^.Cv; G^.Io := G2^.Io;
    Exit;
  End;
  If V.K = vkRef Then
  Begin
    O := PObj(V.P);
    Case O^.Kind Of
      okSV : Begin G^.Sv := PSV(O); G^.Sv^.H.Flags := G^.Sv^.H.Flags Or ofWeak; End;
      okAV : Begin G^.Av := PAV(O); O^.Flags := O^.Flags Or ofWeak; End;
      okHV : Begin G^.Hv := PHV(O); O^.Flags := O^.Flags Or ofWeak; End;
      okCV :
        Begin
          G^.Cv := PCV(O);
          If (Pos('::DESTROY', G^.Name) > 0) Then Inc(NumDestroyable);
        End;
      okGV :
        Begin
          G2 := PGV(O);
          G^.Sv := GvSV(G2); G^.Av := GvAV(G2); G^.Hv := GvHV(G2); G^.Cv := G2^.Cv; G^.Io := G2^.Io;
        End;
      okIO : G^.Io := PIO(O);
    End;
    Exit;
  End;
  { *foo = "bar" : alias vers *bar }
  G2 := SymGet(QualifyRun(ValStr(V)));
  G^.Sv := GvSV(G2); G^.Av := GvAV(G2); G^.Hv := GvHV(G2); G^.Cv := G2^.Cv; G^.Io := G2^.Io;
End;

Function SubstrLV(N : PNode; Const V : TValue) : TValue; Forward;

Function DoAssignFull(N : PNode) : TValue;
Var A : PNode; S : PSV; V, Cur : TValue; G : PGV; Av : PAV; K : LongInt; T : AnsiString;
Begin
  A := N^.A;
  If N^.I = 0 Then
  Begin
    Case A^.Op Of
      opMy :
        Begin
          If (A^.J = 1) And (A^.Cache <> Nil) Then
          Begin
            { state deja initialisee }
            S := PSV(DoMy(A));
            Result := SvGet(S);
            Exit;
          End;
          V := EvalS(N^.B);
          S := PSV(DoMy(A));
          SvSet(S, V);
          Result := V;
          Exit;
        End;
      opPadSv :
        Begin
          V := EvalS(N^.B);
          SvSet(PSV(PadGet(A)), V);
          Result := V;
          Exit;
        End;
      opGlob, opRv2Gv :
        Begin
          V := EvalS(N^.B);
          If A^.Op = opGlob Then G := PGV(A^.Cache) Else G := DerefGV(EvalS(A^.A), A);
          AssignGlob(G, V);
          Result := MkGlob(G);
          Exit;
        End;
      opLastIdx :
        Begin
          V := EvalS(N^.B);
          Av := EvalAV(A^.A, True);
          AvSetLen(Av, ValInt(V) + 1);
          Result := V;
          Exit;
        End;
      opFunc :
        If A^.I = biSubstr Then
        Begin
          V := EvalS(N^.B);
          Result := SubstrLV(A, V);
          Exit;
        End
        Else If A^.I = biPos Then
        Begin
          V := EvalS(N^.B);
          If Length(A^.L) > 0 Then S := EvalLV(A^.L[0]) Else S := GvSV(GvUnder);
          If V.K = vkUndef Then S^.Aux := 0 Else S^.Aux := ValInt(V) + 1;
          Result := V;
          Exit;
        End
        Else If (A^.I = biLocaltime) Or (A^.I = biKeys) Then
        Begin
          Result := EvalS(N^.B);
          Exit;
        End;
      opLocal :
        Begin
          If A^.A^.Op In [opGlob, opRv2Gv] Then
          Begin
            V := EvalS(N^.B);
            LocalizeOne(A^.A);
            If A^.A^.Op = opGlob Then G := PGV(A^.A^.Cache) Else G := DerefGV(EvalS(A^.A^.A), A^.A);
            AssignGlob(G, V);
            Result := V;
            Exit;
          End;
        End;
    End;
    V := EvalS(N^.B);
    S := EvalLV(A);
    SvSet(S, V);
    Result := V;
    Exit;
  End;
  { affectation combinee }
  If N^.J = 1 Then
  Begin
    { @a x= 3 }
    Av := EvalAV(A, True);
    K := ValInt(EvalS(N^.B));
    T := '';
    Result := UndefV;
    Exit;
  End;
  S := EvalLV(A);
  Cur := SvGet(S);
  Case N^.I Of
    boLogAnd :
      If ValTrue(Cur) Then Begin V := EvalS(N^.B); SvSet(S, V); Result := V; End Else Result := Cur;
    boLogOr :
      If Not ValTrue(Cur) Then Begin V := EvalS(N^.B); SvSet(S, V); Result := V; End Else Result := Cur;
    boDefOr :
      If Cur.K = vkUndef Then Begin V := EvalS(N^.B); SvSet(S, V); Result := V; End Else Result := Cur;
    boConcat :
      Begin
        V := EvalS(N^.B);
        If (S^.Magic = mgNone) And (S^.V.K = vkStr) And ((S^.H.Flags And ofReadOnly) = 0) And
           Not ((V.K = vkRef) And (OverloadClasses > 0)) Then
        Begin
          If V.K = vkStr Then StrAppend(S^.V.S, V.S) Else StrAppend(S^.V.S, ValStr(V));
          If S^.Aux > 0 Then S^.Aux := 0;
          Result := S^.V;
        End
        Else
        Begin
          Result := BinOp(boConcat, Cur, V);
          SvSet(S, Result);
        End;
      End;
  Else
    Begin
      V := EvalS(N^.B);
      Result := BinOp(N^.I, Cur, V);
      SvSet(S, Result);
    End;
  End;
End;

{ affectation scalaire : chemin court sans les temporaires de DoAssignFull }
Procedure DoAssignPlain(N : PNode; Var Res : TValue);
Var S : PSV;
Begin
  Res := EvalS(N^.B);
  S := EvalLV(N^.A);
  SvSet(S, Res);
End;

Function DoAssign(N : PNode) : TValue;
Begin
  If (N^.I = 0) And Not (N^.A^.Op In [opMy, opGlob, opRv2Gv, opLastIdx, opFunc, opLocal]) Then
    DoAssignPlain(N, Result)
  Else Result := DoAssignFull(N);
End;

{ cibles d'une affectation de liste (aplaties) }
Procedure CollectTargets(N : PNode; Var T : TNodeArr; Var NT : LongInt);
Var K : LongInt;
Begin
  If (N^.Op = opList) Or (N^.Op = opMyList) Then
  Begin
    For K := 0 To High(N^.L) Do CollectTargets(N^.L[K], T, NT);
  End
  Else If (N^.Op = opLocal) And (N^.A^.Op = opList) Then
  Begin
    For K := 0 To High(N^.A^.L) Do
    Begin
      LocalizeOne(N^.A^.L[K]);
      CollectTargets(N^.A^.L[K], T, NT);
    End;
  End
  Else
  Begin
    If NT >= Length(T) Then SetLength(T, NT * 2 + 8);
    T[NT] := N;
    Inc(NT);
  End;
End;

Function DoListAssign(N : PNode; Ctx : LongInt) : LongInt;
Var Base, Cnt, Pos, K, J, NT, I : LongInt; T : TNodeArr; X : PNode; S : PSV; A : PAV; H : PHV;
    Key : AnsiString; Ix : PNode; Kd : Char; B2 : LongInt; V : TValue;
Begin
  Base := SP;
  EvalL(N^.B, False);
  Cnt := SP - Base;
  For K := Base To SP - 1 Do
    If Stk[K].K = vkAlias Then Stk[K] := SvGet(PSV(Stk[K].P));
  NT := 0;
  CollectTargets(N^.A, T, NT);
  Pos := Base;
  For J := 0 To NT - 1 Do
  Begin
    X := T[J];
    Kd := '$';
    Case X^.Op Of
      opPadAv, opGvAv, opRv2Av : Kd := '@';
      opPadHv, opGvHv, opRv2Hv : Kd := '%';
      opMy : Kd := X^.S[1];
      opLocal :
        Case X^.A^.Op Of
          opGvAv, opRv2Av : Kd := '@';
          opGvHv, opRv2Hv : Kd := '%';
        End;
      opFunc : If X^.I = biUndef Then Kd := 'u';
      opSlice, opHSlice : Kd := 's';
      opConst : Kd := 'u';
    End;
    Case Kd Of
      '@' :
        Begin
          A := EvalAV(X, True);
          AvClear(A);
          AvReserve(A, Base + Cnt - Pos);
          While Pos < Base + Cnt Do
          Begin
            AvPushSV(A, SvNew(Stk[Pos]));
            Inc(Pos);
          End;
        End;
      '%' :
        Begin
          H := EvalHV(X, True);
          HvClear(H);
          While Pos < Base + Cnt Do
          Begin
            Key := ValStr(Stk[Pos]);
            Inc(Pos);
            If Pos < Base + Cnt Then
            Begin
              HvStore(H, Key, Stk[Pos]);
              Inc(Pos);
            End
            Else HvStore(H, Key, UndefV);
          End;
        End;
      'u' : If Pos < Base + Cnt Then Inc(Pos);
      's' :
        Begin
          { tranche comme cible }
          B2 := SP;
          EvalL(X^.B, False);
          For I := B2 To SP - 1 Do
          Begin
            If X^.Op = opSlice Then
            Begin
              A := EvalAV(X^.A, True);
              K := ValInt(Stk[I]);
              If K < 0 Then K := K + AvLen(A);
              S := AvFetchLV(A, K);
            End
            Else
            Begin
              H := EvalHV(X^.A, True);
              S := HvFetchLV(H, ValStr(Stk[I]));
            End;
            If Pos < Base + Cnt Then Begin SvSet(S, Stk[Pos]); Inc(Pos); End
            Else SvSet(S, UndefV);
          End;
          PopTo(B2);
        End;
    Else
      Begin
        S := EvalLV(X);
        If Pos < Base + Cnt Then
        Begin
          SvSet(S, Stk[Pos]);
          Inc(Pos);
        End
        Else SvSet(S, UndefV);
      End;
    End;
  End;
  PopTo(Base);
  If Ctx = cxScalar Then
  Begin
    Push(MkInt(Cnt));
    Result := 1;
  End
  Else If Ctx = cxList Then
  Begin
    For J := 0 To NT - 1 Do
    Begin
      X := T[J];
      Case X^.Op Of
        opPadAv, opGvAv, opRv2Av, opPadHv, opGvHv, opRv2Hv : EvalL(X, False);
        opMy :
          If X^.S[1] = '$' Then Push(SvGet(PSV(CurFrame^.Pad[X^.I])))
          Else If X^.S[1] = '@' Then
          Begin
            A := PAV(CurFrame^.Pad[X^.I]);
            For K := 0 To AvLen(A) - 1 Do Push(SvGet(AvFetch(A, K)));
          End;
        opFunc, opConst : ;
      Else
        Push(SvGet(EvalLV(X)));
      End;
    End;
    Result := SP - Base;
  End
  Else Result := 0;
  If (Ix = Nil) And (V.K = 0) Then ;
End;

{ ---- intervalles ---- }

Procedure PushRange(Const A0, B0 : TValue);
Var A, B : TValue; I, J : Int64; S, E : AnsiString; N : LongInt;
Begin
  A := Deref(A0);
  B := Deref(B0);
  If (A.K = vkStr) And Not LooksNum(A.S) And (A.S <> '') Then
  Begin
    { intervalle de chaines : 'a'..'e', 'aa'..'zz' }
    S := A.S;
    E := ValStr(B);
    N := 0;
    If Length(S) > Length(E) Then
    Begin
      Exit;
    End;
    While True Do
    Begin
      Push(MkStr(S));
      If (S = E) Or (Length(S) > Length(E)) Then Break;
      S := MagicInc(S);
      If Length(S) > Length(E) Then Break;
      Inc(N);
      If N > 10000000 Then Break;
    End;
    Exit;
  End;
  If (A.K = vkStr) And (A.S = '') Then
  Begin
    Push(MkStr(''));
    Exit;
  End;
  I := ValInt(A);
  J := ValInt(B);
  If J - I > 50000000 Then DieStr('Out of memory in range');
  While I <= J Do
  Begin
    Push(MkInt(I));
    Inc(I);
  End;
End;

Function FlipFlop(N : PNode) : TValue;
Var Idx : LongInt; V : Boolean;

  Function Test(E : PNode) : Boolean;
  Var X : TValue;
  Begin
    If (E^.Op = opConst) And (E^.V.K = vkInt) Then
    Begin
      X := SvGet(GvSV(SymGet('main::.')));
      Result := ValInt(X) = E^.V.I;
    End
    Else Result := ValTrue(EvalS(E));
  End;

Begin
  Idx := N^.I;
  If Idx >= Length(FlipState) Then SetLength(FlipState, Idx + 16);
  If Not FlipState[Idx] Then
  Begin
    If Test(N^.A) Then
    Begin
      FlipState[Idx] := True;
      N^.Fl := 1;
      If (N^.J = 0) And Test(N^.B) Then
      Begin
        FlipState[Idx] := False;
        Result := MkStr('1E0');
        Exit;
      End;
      Result := MkInt(1);
    End
    Else Result := MkStr('');
  End
  Else
  Begin
    Inc(N^.Fl);
    If Test(N^.B) Then
    Begin
      FlipState[Idx] := False;
      Result := MkStr(IntToStr(N^.Fl) + 'E0');
    End
    Else Result := MkInt(N^.Fl);
  End;
  If V Then ;
End;

{ ---- evaluation scalaire ---- }

{ EvalSFull : une procedure par branche (temporaires geres) }
Procedure EvS0(N : PNode; Var Res : TValue);
Var V : TValue;
Begin
Res := N^.V;
End;

Procedure EvS1(N : PNode; Var Res : TValue);
Begin
Res := SvGet(PSV(PadGet(N)));
End;

Procedure EvS2(N : PNode; Var Res : TValue);
Begin
Res := SvGet(GvSV(PGV(N^.Cache)));
End;

Procedure EvS3(N : PNode; Var Res : TValue);
Var K : LongInt; T : AnsiString;
Begin
      Begin
        T := '';
        For K := 0 To High(N^.L) Do T := T + ValStr(EvalS(N^.L[K]));
        Res := MkStr(T);
      End;
End;

Procedure EvS4(N : PNode; Var Res : TValue);
Var I : LongInt; A : PAV;
Begin
      Begin
        If N^.A^.Op = opPadAv Then A := PAV(PadGet(N^.A))
        Else A := EvalAV(N^.A, N^.A^.Op = opRv2Av);
        If A = Nil Then Begin Res := UndefV; Exit; End;
        I := ElemIndex(A, N^.B);
        Res := SvGet(AvFetch(A, I));
      End;
End;

Procedure EvS5(N : PNode; Var Res : TValue);
Var A : PAV; H : PHV;
Begin
      Begin
        H := EvalHV(N^.A, N^.A^.Op = opRv2Hv);
        If H = Nil Then Begin Res := UndefV; Exit; End;
        Res := SvGet(HvFetch(H, HashKey(N^.B)));
      End;
End;

Procedure EvS6(N : PNode; Var Res : TValue);
Var A : PAV;
Begin
      Begin
        A := EvalAV(N, False);
        Res := MkInt(AvLen(A));
      End;
End;

Procedure EvS7(N : PNode; Var Res : TValue);
Var H : PHV;
Begin
      Begin
        H := EvalHV(N, False);
        If H = Nil Then Res := MkInt(0) Else Res := MkInt(H^.Cnt);
      End;
End;

Procedure EvS8(N : PNode; Var Res : TValue);
Var A : PAV;
Begin
      Begin
        A := EvalAV(N^.A, False);
        Res := MkInt(AvLen(A) - 1);
      End;
End;

Procedure EvS9(N : PNode; Var Res : TValue);
Var O : PObj;
Begin
      Begin
        O := DoMy(N);
        If O^.Kind = okSV Then Res := SvGet(PSV(O)) Else Res := MkInt(0);
      End;
End;

Procedure EvS10(N : PNode; Var Res : TValue);
Var K : LongInt;
Begin
      Begin
        For K := 0 To High(N^.L) Do
          If N^.L[K]^.Op = opMy Then DoMy(N^.L[K]);
        Res := UndefV;
      End;
End;

Procedure EvS11(N : PNode; Var Res : TValue);
Var A : PAV; O : PObj;
Begin
      Begin
        O := LocalizeOne(N^.A);
        If (O <> Nil) And (O^.Kind = okSV) Then Res := SvGet(PSV(O)) Else Res := UndefV;
      End;
End;

Procedure EvS12(N : PNode; Var Res : TValue);
Var A : PAV; S : PSV;
Begin
      Begin
        S := DerefSV(EvalS(N^.A), N);
        Res := SvGet(S);
      End;
End;

Procedure EvS13(N : PNode; Var Res : TValue);
Var Base, I : LongInt; A : PAV; O : PObj; G : PGV; S : PSV;
Begin
      Begin
        Case N^.A^.Op Of
          opPadAv, opGvAv, opRv2Av : Res := MkRef(EvalAV(N^.A, True));
          opPadHv, opGvHv, opRv2Hv : Res := MkRef(EvalHV(N^.A, True));
          opMy :
            Begin
              O := DoMy(N^.A);
              Res := MkRef(O);
            End;
          opCall :
            If (N^.A^.I And 2) <> 0 Then
            Begin
              G := PGV(N^.A^.Cache);
              If G^.Cv = Nil Then
              Begin
                G^.Cv := NewCV;
                G^.Cv^.Name := G^.Name;
              End;
              Res := MkRef(G^.Cv);
            End
            Else Res := MkRef(SvNew(EvalS(N^.A)));
          opCallRef :
            If (N^.A^.I And 2) <> 0 Then Res := MkRef(DerefCV(EvalS(N^.A^.A), N))
            Else Res := MkRef(SvNew(EvalS(N^.A)));
          opRv2Cv : Res := MkRef(DerefCV(EvalS(N^.A^.A), N));
          opFunc :
            If (N^.A^.I = biShift) Or (N^.A^.I = biPop) Then
            Begin
              { \ shift : reference a l'element lui-meme (alias de @_) }
              If Length(N^.A^.L) > 0 Then A := EvalAV(N^.A^.L[0], True)
              Else If (CurFrame <> Nil) And (CurFrame^.CV <> Nil) Then A := GvAV(GvUnder)
              Else A := GvAV(GvArgv);
              If N^.A^.I = biPop Then S := AvPop(A) Else S := AvShift(A);
              If S = Nil Then S := SvNew(UndefV);
              Res := MkRef(S);
            End
            Else Res := MkRef(SvNew(EvalS(N^.A)));
          opGlob : Res := MkRef(PGV(N^.A^.Cache));
          opRv2Gv : Res := MkRef(DerefGV(EvalS(N^.A^.A), N));
          opAnonSub : Res := EvalS(N^.A);
          opPadSv, opGvSv, opElem, opHElem, opRv2Sv, opLocal : Res := MkRef(EvalLV(N^.A));
          opList :
            Begin
              Base := SP;
              EvalL(N, True);
              If SP > Base Then Res := Stk[SP - 1] Else Res := UndefV;
              PopTo(Base);
            End;
          opAssign :
            Res := MkRef(EvalLV(N^.A));
          opListAssign :
            Begin
              EvalV(N^.A);
              Res := UndefV;
            End;
        Else
          Res := MkRef(SvNew(EvalS(N^.A)));
        End;
      End;
End;

Procedure EvS14(N : PNode; Var Res : TValue);
Var Base, K : LongInt; A : PAV;
Begin
      Begin
        Base := SP;
        If N^.A <> Nil Then EvalL(N^.A, False);
        A := NewAV;
        AvReserve(A, SP - Base);
        For K := Base To SP - 1 Do AvPushSV(A, SvNew(Stk[K]));
        PopTo(Base);
        Res := MkRef(A);
      End;
End;

Procedure EvS15(N : PNode; Var Res : TValue);
Var Base, K : LongInt; A : PAV; H : PHV;
Begin
      Begin
        Base := SP;
        If N^.A <> Nil Then EvalL(N^.A, False);
        H := NewHV;
        K := Base;
        While K < SP Do
        Begin
          If K + 1 < SP Then HvStore(H, ValStr(Stk[K]), Deref(Stk[K + 1]))
          Else HvStore(H, ValStr(Stk[K]), UndefV);
          Inc(K, 2);
        End;
        PopTo(Base);
        Res := MkRef(H);
      End;
End;

Procedure EvS16(N : PNode; Var Res : TValue);
Begin
Res := MakeClosure(PCV(N^.Cache));
End;

Procedure EvS17(N : PNode; Var Res : TValue);
Var Base : LongInt;
Begin
      Begin
        Base := SP;
        DoCall(N, cxScalar);
        Res := Stk[Base];
        PopTo(Base);
      End;
End;

Procedure EvS18(N : PNode; Var Res : TValue);
Var Base : LongInt;
Begin
      Begin
        Base := SP;
        DoCallRef(N, cxScalar);
        Res := Stk[Base];
        PopTo(Base);
      End;
End;

Procedure EvS19(N : PNode; Var Res : TValue);
Var Base : LongInt;
Begin
      Begin
        Base := SP;
        DoMethodCall(N, cxScalar);
        Res := Stk[Base];
        PopTo(Base);
      End;
End;

Procedure EvS20(N : PNode; Var Res : TValue);
Var Base : LongInt;
Begin
      Begin
        Base := SP;
        DoFunc(N, cxScalar);
        If SP > Base Then Res := Deref(Stk[SP - 1]) Else Res := UndefV;
        PopTo(Base);
      End;
End;

Procedure EvS21(N : PNode; Var Res : TValue);
Begin
Res := DoAssign(N);
End;

Procedure EvS22(N : PNode; Var Res : TValue);
Var Base : LongInt;
Begin
      Begin
        Base := SP;
        DoListAssign(N, cxScalar);
        Res := Stk[Base];
        PopTo(Base);
      End;
End;

Procedure EvS23(N : PNode; Var Res : TValue);
Var I : LongInt; A : PAV; V, W : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        W := EvalS(N^.B);
        Res := BinOp(N^.I, V, W);
      End;
End;

Procedure EvS24(N : PNode; Var Res : TValue);
Var A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If ValTrue(V) Then Res := EvalS(N^.B) Else Res := V;
      End;
End;

Procedure EvS25(N : PNode; Var Res : TValue);
Var A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If ValTrue(V) Then Res := V Else Res := EvalS(N^.B);
      End;
End;

Procedure EvS26(N : PNode; Var Res : TValue);
Var K : LongInt; A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If V.K <> vkUndef Then Res := V Else Res := EvalS(N^.B);
      End;
End;

Procedure EvS27(N : PNode; Var Res : TValue);
Var A : PAV;
Begin
Res := MkBool(ValTrue(EvalS(N^.A)) <> ValTrue(EvalS(N^.B)));
End;

Procedure EvS28(N : PNode; Var Res : TValue);
Var K : LongInt; A : PAV; V, W : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If (V.K = vkRef) And (OverloadClasses > 0) And (PObj(V.P)^.Bless <> '') And OverloadBin('!', V, UndefV, W) Then Res := W
        Else Res := MkBool(Not ValTrue(V));
      End;
End;

Procedure EvS29(N : PNode; Var Res : TValue);
Var A : PAV;
Begin
Res := NegValue(EvalS(N^.A));
End;

Procedure EvS30(N : PNode; Var Res : TValue);
Var K : LongInt; A : PAV; S : PSV; V : TValue; T : AnsiString;
Begin
      Begin
        V := EvalS(N^.A);
        If (V.K = vkStr) And Not LooksNum(V.S) Then
        Begin
          T := V.S;
          UniqueString(T);
          For K := 1 To Length(T) Do T[K] := Chr(255 - Ord(T[K]));
          Res := MkStr(T);
        End
        Else Res := MkUInt(Not ValUInt(V));
      End;
End;

Procedure EvS31(N : PNode; Var Res : TValue);
Var A : PAV; C : PCV;
Begin
      If ValTrue(EvalS(N^.A)) Then Res := EvalS(N^.B) Else Res := EvalS(N^.C);
End;

Procedure EvS32(N : PNode; Var Res : TValue);
Begin
Res := FlipFlop(N);
End;

Procedure EvS33(N : PNode; Var Res : TValue);
Var K : LongInt;
Begin
      Begin
        If Length(N^.L) = 0 Then Res := UndefV
        Else
        Begin
          For K := 0 To High(N^.L) - 1 Do EvalV(N^.L[K]);
          Res := EvalS(N^.L[High(N^.L)]);
        End;
      End;
End;

Procedure EvS34(N : PNode; Var Res : TValue);
Var A : PAV; S : PSV;
Begin
      Begin
        S := EvalLV(N^.A);
        If N^.Op = opPreInc Then Res := IncValue(SvGet(S), 1) Else Res := IncValue(SvGet(S), -1);
        SvSet(S, Res);
      End;
End;

Procedure EvS35(N : PNode; Var Res : TValue);
Var K : LongInt; A : PAV; S : PSV;
Begin
      Begin
        S := EvalLV(N^.A);
        Res := SvGet(S);
        If N^.Op = opPostInc Then SvSet(S, IncValue(Res, 1)) Else SvSet(S, IncValue(Res, -1));
        If Res.K = vkUndef Then Res := MkInt(0);
      End;
End;

Procedure EvS36(N : PNode; Var Res : TValue);
Var Base, K : LongInt; A : PAV;
Begin
      Begin
        Base := SP;
        Case N^.Op Of
          opMatch : DoMatch(N, cxScalar);
          opSubst : DoSubst(N, cxScalar);
          opTrans : DoTrans(N, cxScalar);
          opReadLine : DoReadLine(N, cxScalar);
          opGlobPat : DoGlobPat(N, cxScalar);
          opBacktick : DoBacktick(N, cxScalar);
          opDoBlock :
            Begin
              K := ExecFinal(N^.A, cxScalar);
              If K <> crNormal Then
              Begin
                CtlCode := K;
                ThrowExc(ekCtl);
              End;
              If RetCnt > 0 Then Push(RetBuf[RetCnt - 1]) Else Push(UndefV);
              ClearRet;
            End;
          opEvalBlock : DoEvalBlock(N, cxScalar);
          opEvalStr : DoEvalStr(N, cxScalar);
          opDoFile : DoDoFile(N, cxScalar);
        End;
        If SP > Base Then Res := Deref(Stk[SP - 1]) Else Res := UndefV;
        PopTo(Base);
      End;
End;

Procedure EvS37(N : PNode; Var Res : TValue);
Begin
Res := MakeQr(N);
End;

Procedure EvS38(N : PNode; Var Res : TValue);
Begin
Res := DoFileTest(N);
End;

Procedure EvS39(N : PNode; Var Res : TValue);
Var Base : LongInt; A : PAV;
Begin
      Begin
        If N^.J = 1 Then
        Begin
          Base := SP;
          EvalL(N, False);
          If SP > Base Then Res := Stk[SP - 1] Else Res := UndefV;
          PopTo(Base);
        End
        Else Res := BinOp(boRepeat, EvalS(N^.A), EvalS(N^.B));
      End;
End;

Procedure EvS40(N : PNode; Var Res : TValue);
Var Base : LongInt; S : PSV; G : PGV;
Begin
      Begin
        G := PGV(N^.Cache);
        If (G <> Nil) And (G^.Cv <> Nil) And (G^.Cv^.Defined Or (G^.Cv^.Native <> 0) Or G^.Cv^.IsConst) Then
        Begin
          Base := SP;
          CallSub(G^.Cv, Base, cxScalar);
          Res := Stk[Base];
          PopTo(Base);
        End
        Else
        Begin
          If (N^.Strict And 4) <> 0 Then DieStr('Bareword "' + N^.S + '" not allowed while "strict subs" in use');
          Res := MkStr(N^.S);
        End;
      End;
End;

Procedure EvS41(N : PNode; Var Res : TValue);
Begin
Res := MkGlob(PGV(N^.Cache));
End;

Procedure EvS42(N : PNode; Var Res : TValue);
Var A : PAV;
Begin
Res := MkGlob(DerefGV(EvalS(N^.A), N));
End;

Procedure EvS43(N : PNode; Var Res : TValue);
Var A : PAV; T : AnsiString; G : PGV;
Begin
      Begin
        G := PGV(N^.A^.Cache);
        If N^.A^.Op <> opGlob Then G := DerefGV(EvalS(N^.A), N);
        T := UpperS(ValStr(EvalS(N^.B)));
        Res := UndefV;
        If T = 'SCALAR' Then Res := MkRef(GvSV(G))
        Else If T = 'ARRAY' Then Begin If G^.Av <> Nil Then Res := MkRef(G^.Av); End
        Else If T = 'HASH' Then Begin If G^.Hv <> Nil Then Res := MkRef(G^.Hv); End
        Else If T = 'CODE' Then Begin If (G^.Cv <> Nil) And (G^.Cv^.Defined Or (G^.Cv^.Native <> 0)) Then Res := MkRef(G^.Cv); End
        Else If (T = 'IO') Or (T = 'FILEHANDLE') Then Begin If G^.Io <> Nil Then Res := MkRef(G^.Io); End
        Else If T = 'NAME' Then Res := MkStr(Copy(G^.Name, LastDelimPos(G^.Name) + 1, MaxLongInt))
        Else If T = 'PACKAGE' Then Res := MkStr(Copy(G^.Name, 1, LastDelimPos(G^.Name) - 2))
        Else If T = 'GLOB' Then Res := MkRef(G);
      End;
End;

Procedure EvS44(N : PNode; Var Res : TValue);
Var Base : LongInt;
Begin
      Begin
        Base := SP;
        EvalL(N, False);
        If SP > Base Then Res := Stk[SP - 1] Else Res := UndefV;
        PopTo(Base);
      End;
End;

Procedure EvS45(N : PNode; Var Res : TValue);
Begin
DieStr('Unimplemented');
End;

Procedure EvS46(N : PNode; Var Res : TValue);
Begin
Res := UndefV;
End;

Procedure EvS47(N : PNode; Var Res : TValue);
Var K : LongInt;
Begin
      Begin
        K := Exec(N);
        CtlCode := K;
        ThrowExc(ekCtl);
        Res := UndefV;
      End;
End;

Procedure EvS48(N : PNode; Var Res : TValue);
Var Base, K : LongInt; A : PAV; C : PCV;
Begin
      Begin
        C := DerefCV(EvalS(N^.A), N);
        Base := SP;
        A := CurFrame^.Args;
        If A <> Nil Then For K := 0 To AvLen(A) - 1 Do PushAlias(AvFetchLV(A, K));
        CallSub(C, Base, cxScalar);
        Res := Stk[Base];
        PopTo(Base);
      End;
End;

Procedure EvS49(N : PNode; Var Res : TValue);
Var K : LongInt;
Begin
      Begin
        K := Exec(N);
        If K <> crNormal Then
        Begin
          CtlCode := K;
          ThrowExc(ekCtl);
        End;
        Res := UndefV;
      End;
End;

Procedure EvS50(N : PNode; Var Res : TValue);
Begin
    Begin
      DieStr('Zero Perl : operation interne non prise en charge (' + IntToStr(N^.Op) + ')');
      Res := UndefV;
    End;
End;

Procedure EvalSFullDisp(N : PNode; Var Res : TValue);
Begin
  Case N^.Op Of
    opConst : EvS0(N, Res);
    opPadSv : EvS1(N, Res);
    opGvSv : EvS2(N, Res);
    opInterp : EvS3(N, Res);
    opElem : EvS4(N, Res);
    opHElem : EvS5(N, Res);
    opPadAv, opGvAv, opRv2Av : EvS6(N, Res);
    opPadHv, opGvHv, opRv2Hv : EvS7(N, Res);
    opLastIdx : EvS8(N, Res);
    opMy : EvS9(N, Res);
    opMyList : EvS10(N, Res);
    opLocal : EvS11(N, Res);
    opRv2Sv : EvS12(N, Res);
    opRefGen : EvS13(N, Res);
    opAnonArray : EvS14(N, Res);
    opAnonHash : EvS15(N, Res);
    opAnonSub : EvS16(N, Res);
    opCall : EvS17(N, Res);
    opCallRef : EvS18(N, Res);
    opMethod : EvS19(N, Res);
    opFunc : EvS20(N, Res);
    opAssign : EvS21(N, Res);
    opListAssign : EvS22(N, Res);
    opBinop : EvS23(N, Res);
    opLogAnd : EvS24(N, Res);
    opLogOr : EvS25(N, Res);
    opDefOr : EvS26(N, Res);
    opLogXor : EvS27(N, Res);
    opNot : EvS28(N, Res);
    opNeg : EvS29(N, Res);
    opBitNot : EvS30(N, Res);
    opCond : EvS31(N, Res);
    opRange : EvS32(N, Res);
    opList : EvS33(N, Res);
    opPreInc, opPreDec : EvS34(N, Res);
    opPostInc, opPostDec : EvS35(N, Res);
    opMatch, opSubst, opTrans, opReadLine, opGlobPat, opBacktick, opDoBlock, opEvalBlock, opEvalStr, opDoFile : EvS36(N, Res);
    opQr : EvS37(N, Res);
    opFileTest : EvS38(N, Res);
    opRepeat : EvS39(N, Res);
    opBareword : EvS40(N, Res);
    opGlob : EvS41(N, Res);
    opRv2Gv : EvS42(N, Res);
    opGlobSlot : EvS43(N, Res);
    opSlice, opHSlice, opKVHSlice, opKVASlice, opListSlice : EvS44(N, Res);
    opYada : EvS45(N, Res);
    opNop : EvS46(N, Res);
    opReturn, opNext, opLast, opRedo, opGoto : EvS47(N, Res);
    opRv2Cv : EvS48(N, Res);
    opIf, opWhile, opForC, opForeach, opBareBlock, opBlock, opPackage, opTry : EvS49(N, Res);
  Else
    EvS50(N, Res);
  End;
End;

Function EvalSFull(N : PNode) : TValue;
Begin
  EvalSFullDisp(N, Result);
End;

{ ---- evaluation en liste ---- }

{ valeur entiere d'un noeud simple, sans effet de bord ni temporaire }
Function IntOfNode(N : PNode; Var I : Int64) : Boolean;
Var S : PSV; F : PFrame; IA, IB, R : Int64;
Begin
  Result := False;
  Case N^.Op Of
    opConst :
      If N^.V.K = vkInt Then Begin I := N^.V.I; Result := True; End;
    opPadSv :
      Begin
        F := CurFrame;
        If (N^.I < Length(F^.Pad)) And (F^.Pad[N^.I] <> Nil) Then
        Begin
          S := PSV(F^.Pad[N^.I]);
          If (S^.H.Kind = okSV) And (S^.Magic = mgNone) And (S^.V.K = vkInt) Then
          Begin
            I := S^.V.I;
            Result := True;
          End;
        End;
      End;
    opBinop :
      If ((N^.I = boAdd) Or (N^.I = boSub) Or (N^.I = boMul)) And IntOfNode(N^.A, IA) And IntOfNode(N^.B, IB) Then
      Begin
        Case N^.I Of
          boAdd : Begin R := IA + IB; Result := ((IA Xor R) And (IB Xor R)) >= 0; End;
          boSub : Begin R := IA - IB; Result := ((IA Xor IB) And (IA Xor R)) >= 0; End;
        Else
          Begin
            Result := (Abs(IA) < 3037000499) And (Abs(IB) < 3037000499);
            If Result Then R := IA * IB;
          End;
        End;
        If Result Then I := R;
      End;
  End;
End;

{ $s .= expr en contexte vide, sur une variable simple : l'ajout se fait
  sur place (StrAppend) sans copier la valeur de $s dans un temporaire.
  Sous OS2PC, chaque TValue rendu par une fonction reste retenu dans le
  tampon de resultat de cette fonction : la chaine aurait un compteur de
  references de 2 et serait recopiee a chaque ajout. }
Procedure ConcatAssignVoid(N : PNode);
Var S : PSV; V, R : TValue;
Begin
  If N^.A^.Op = opPadSv Then S := PSV(PadGet(N^.A)) Else S := GvSV(PGV(N^.A^.Cache));
  V := EvalS(N^.B);
  If (S^.Magic = mgNone) And (S^.V.K = vkStr) And ((S^.H.Flags And ofReadOnly) = 0) And
     Not ((V.K = vkRef) And (OverloadClasses > 0)) Then
  Begin
    If V.K = vkStr Then StrAppend(S^.V.S, V.S) Else StrAppend(S^.V.S, ValStr(V));
    If S^.Aux > 0 Then S^.Aux := 0;
  End
  Else
  Begin
    R := BinOp(boConcat, SvGet(S), V);
    SvSet(S, R);
  End;
End;

Procedure EvalSDrop(N : PNode);
Var V : TValue;
Begin
  If (N^.Op = opAssign) And (N^.I = boConcat) And (N^.J = 0) And (N^.A^.Op In [opPadSv, opGvSv]) Then
  Begin
    ConcatAssignVoid(N);
    Exit;
  End;
  V := EvalS(N);
End;


Procedure EvalSFullV(N : PNode; Var R : TValue);
Begin
  R := EvalSFull(N);
End;

Procedure DoAssignV(N : PNode; Var R : TValue);
Begin
  R := DoAssign(N);
End;

Procedure MagicGetV(S : PSV; Var R : TValue);
Begin
  R := MagicGet(S);
End;

Procedure EvalSV(N : PNode; Var R : TValue);
Begin
  R := EvalS(N);
End;

{ EvalS : chemins rapides des noeuds les plus frequents ; le reste va a
  EvalSFull. Cette fonction garde tres peu de temporaires geres (le
  compilateur initialise et finalise tous ceux d'une fonction a chaque
  appel, ce qui coutait l'essentiel du temps des boucles) }
Function EvalS(N : PNode) : TValue;
Var S : PSV; IA, IB, R : Int64; Ok : Boolean;
Begin
  Case N^.Op Of
    opConst : Result := N^.V;
    opPadSv :
      Begin
        S := PSV(PadGet(N));
        If S^.Magic = mgNone Then Result := S^.V Else MagicGetV(S, Result);
      End;
    opBinop :
      If (N^.I <= boNumCmp) And (N^.I <> boConcat) And (N^.I <> boRepeat) And
         IntOfNode(N^.A, IA) And IntOfNode(N^.B, IB) Then
      Begin
        Ok := True;
        R := 0;
        Case N^.I Of
          boAdd :
            Begin
              R := IA + IB;
              Ok := ((IA Xor R) And (IB Xor R)) >= 0;
            End;
          boSub :
            Begin
              R := IA - IB;
              Ok := ((IA Xor IB) And (IA Xor R)) >= 0;
            End;
          boMul :
            Begin
              Ok := (Abs(IA) < 3037000499) And (Abs(IB) < 3037000499);
              If Ok Then R := IA * IB;
            End;
          boNumEq : Begin SetBoolV(Result, IA = IB); Exit; End;
          boNumNe : Begin SetBoolV(Result, IA <> IB); Exit; End;
          boNumLt : Begin SetBoolV(Result, IA < IB); Exit; End;
          boNumGt : Begin SetBoolV(Result, IA > IB); Exit; End;
          boNumLe : Begin SetBoolV(Result, IA <= IB); Exit; End;
          boNumGe : Begin SetBoolV(Result, IA >= IB); Exit; End;
        Else
          Ok := False;
        End;
        If Ok Then SetIntV(Result, R) Else EvalSFullV(N, Result);
      End
      Else EvalSFullV(N, Result);
    opAssign :
      If (N^.A^.Op = opPadSv) And (N^.I = 0) Then
      Begin
        EvalSV(N^.B, Result);
        S := PSV(PadGet(N^.A));
        If (S^.Magic = mgNone) And ((S^.H.Flags And ofReadOnly) = 0) And (S^.V.K <> vkRef) And
           (Result.K <> vkAlias) Then
        Begin
          S^.V := Result;
          If S^.Aux > 0 Then S^.Aux := 0;
        End
        Else SvSet(S, Result);
      End
      Else If (N^.A^.Op = opPadSv) And (N^.J = 0) And ((N^.I = boAdd) Or (N^.I = boSub) Or (N^.I = boMul)) And
              IntOfNode(N^.A, IA) And IntOfNode(N^.B, IB) Then
      Begin
        Ok := True;
        R := 0;
        Case N^.I Of
          boAdd : Begin R := IA + IB; Ok := ((IA Xor R) And (IB Xor R)) >= 0; End;
          boSub : Begin R := IA - IB; Ok := ((IA Xor IB) And (IA Xor R)) >= 0; End;
          boMul : Begin Ok := (Abs(IA) < 3037000499) And (Abs(IB) < 3037000499); If Ok Then R := IA * IB; End;
        End;
        S := PSV(PadGet(N^.A));
        If Ok And ((S^.H.Flags And ofReadOnly) = 0) Then
        Begin
          S^.V.I := R;
          If S^.Aux > 0 Then S^.Aux := 0;
          Result := S^.V;
        End
        Else DoAssignV(N, Result);
      End
      Else DoAssignV(N, Result);
  Else
    EvalSFullV(N, Result);
  End;
End;

Function MkRefNode(A : PNode) : PNode;
Begin
  New(Result);
  FillChar(Result^, SizeOf(TNode), 0);
  Result^.Op := opRefGen;
  Result^.A := A;
  Result^.Line := A^.Line;
  Result^.F := A^.F;
End;


Procedure PushAV(A : PAV; Alias : Boolean);
Var K : LongInt; S : PSV;
Begin
  If A = Nil Then Exit;
  For K := 0 To AvLen(A) - 1 Do
  Begin
    S := A^.Items[A^.Off + K];
    If Alias Then
    Begin
      If S = Nil Then S := AvFetchLV(A, K);
      PushAlias(S);
    End
    Else If S = Nil Then Push(UndefV)
    Else Push(SvGet(S));
  End;
End;

Procedure PushHV(H : PHV; Alias : Boolean);
Var K : LongInt;
Begin
  If H = Nil Then Exit;
  For K := 0 To H^.Used - 1 Do
    If H^.Vals[K] <> Nil Then
    Begin
      Push(MkStr(H^.Keys[K]));
      If Alias Then PushAlias(H^.Vals[K]) Else Push(SvGet(H^.Vals[K]));
    End;
End;

{ EvalL : une procedure par branche (temporaires geres) }
Procedure EvL0(N : PNode; Alias : Boolean);
Var K : LongInt;
Begin
For K := 0 To High(N^.L) Do EvalL(N^.L[K], Alias);
End;

Procedure EvL1(N : PNode; Alias : Boolean);
Var S : PSV;
Begin
  If Alias Then
  Begin
    { constante passee par alias (arguments, foreach) : lecture seule,
      comme perl ("Modification of a read-only value attempted") }
    S := SvNew(N^.V);
    S^.H.Flags := S^.H.Flags Or ofReadOnly;
    PushAlias(S);
  End
  Else Push(N^.V);
End;

Procedure EvL2(N : PNode; Alias : Boolean);
Begin
If Alias Then PushAlias(PSV(PadGet(N))) Else Push(SvGet(PSV(PadGet(N))));
End;

Procedure EvL3(N : PNode; Alias : Boolean);
Begin
If Alias Then PushAlias(GvSV(PGV(N^.Cache))) Else Push(SvGet(GvSV(PGV(N^.Cache))));
End;

Procedure EvL4(N : PNode; Alias : Boolean);
Begin
PushAV(EvalAV(N, False), Alias);
End;

Procedure EvL5(N : PNode; Alias : Boolean);
Begin
PushAV(EvalAV(N, Alias), Alias);
End;

Procedure EvL6(N : PNode; Alias : Boolean);
Begin
PushHV(EvalHV(N, False), Alias);
End;

Procedure EvL7(N : PNode; Alias : Boolean);
Begin
PushHV(EvalHV(N, Alias), Alias);
End;

Procedure EvL8(N : PNode; Alias : Boolean);
Var S : PSV;
Begin
      Case N^.S[1] Of
        '$' : If Alias Then PushAlias(PSV(DoMy(N))) Else Push(SvGet(PSV(DoMy(N))));
        '@' : PushAV(PAV(DoMy(N)), Alias);
      Else
        PushHV(PHV(DoMy(N)), Alias);
      End;
End;

Procedure EvL9(N : PNode; Alias : Boolean);
Var K : LongInt;
Begin
      For K := 0 To High(N^.L) Do EvalL(N^.L[K], Alias);
End;

Procedure EvL10(N : PNode; Alias : Boolean);
Var I : LongInt; A : PAV;
Begin
      If Alias Then
      Begin
        A := EvalAV(N^.A, True);
        I := ElemIndex(A, N^.B);
        If (I >= 0) Then PushAlias(AvFetchLV(A, I)) Else Push(UndefV);
      End
      Else Push(EvalS(N));
End;

Procedure EvL11(N : PNode; Alias : Boolean);
Var A : PAV; H : PHV; S : PSV; Key : AnsiString;
Begin
      If Alias Then
      Begin
        H := EvalHV(N^.A, True);
        Key := HashKey(N^.B);
        { comme l'element differe de perl : cree pour f($h{x}) = ... }
        If H <> Nil Then PushAlias(HvFetchLV(H, Key)) Else Push(UndefV);
      End
      Else Push(EvalS(N));
End;

Procedure EvL12(N : PNode; Alias : Boolean);
Begin
If Alias Then PushAlias(EvalLV(N)) Else Push(EvalS(N));
End;

Procedure EvL13(N : PNode; Alias : Boolean);
Var K, Base, I, Cnt : LongInt; A : PAV; S : PSV;
Begin
      Begin
        A := EvalAV(N^.A, False);
        Base := SP;
        EvalL(N^.B, False);
        Cnt := SP - Base;
        For K := 0 To Cnt - 1 Do
        Begin
          I := ValInt(Stk[Base + K]);
          If (A <> Nil) And (I < 0) Then I := I + AvLen(A);
          If Alias And (A <> Nil) And (I >= 0) Then
          Begin
            S := AvFetchLV(A, I);
            Stk[Base + K].K := vkAlias;
            Stk[Base + K].S := '';
            Stk[Base + K].P := S;
          End
          Else If (A <> Nil) Then Stk[Base + K] := SvGet(AvFetch(A, I))
          Else Stk[Base + K] := UndefV;
        End;
      End;
End;

Procedure EvL14(N : PNode; Alias : Boolean);
Var K, Base, Cnt : LongInt; A : PAV; H : PHV; S : PSV; Key : AnsiString;
Begin
      Begin
        H := EvalHV(N^.A, Alias);
        Base := SP;
        EvalL(N^.B, False);
        Cnt := SP - Base;
        If N^.Op = opKVHSlice Then
        Begin
          { cle, valeur }
          For K := 0 To Cnt - 1 Do Push(Stk[Base + K]);
          For K := 0 To Cnt - 1 Do
          Begin
            Key := ValStr(Stk[Base + Cnt + K]);
            Stk[Base + 2 * K] := MkStr(Key);
            If H <> Nil Then Stk[Base + 2 * K + 1] := SvGet(HvFetch(H, Key)) Else Stk[Base + 2 * K + 1] := UndefV;
          End;
          If Cnt = 0 Then PopTo(Base);
        End
        Else
          For K := 0 To Cnt - 1 Do
          Begin
            Key := ValStr(Stk[Base + K]);
            If (H <> Nil) And Alias Then
            Begin
              S := HvFetchLV(H, Key);
              Stk[Base + K].K := vkAlias;
              Stk[Base + K].S := '';
              Stk[Base + K].P := S;
            End
            Else If H <> Nil Then Stk[Base + K] := SvGet(HvFetch(H, Key))
            Else Stk[Base + K] := UndefV;
          End;
      End;
End;

Procedure EvL15(N : PNode; Alias : Boolean);
Var K, Base, I, Cnt : LongInt; A : PAV; V : TValue;
Begin
      Begin
        A := EvalAV(N^.A, False);
        Base := SP;
        EvalL(N^.B, False);
        Cnt := SP - Base;
        For K := 0 To Cnt - 1 Do Push(Stk[Base + K]);
        For K := 0 To Cnt - 1 Do
        Begin
          V := Stk[Base + Cnt + K];
          I := ValInt(V);
          If (A <> Nil) And (I < 0) Then I := I + AvLen(A);
          Stk[Base + 2 * K] := V;
          Stk[Base + 2 * K + 1] := SvGet(AvFetch(A, I));
        End;
      End;
End;

Procedure EvL16(N : PNode; Alias : Boolean);
Var K, Base, I, Cnt, J : LongInt; A : PAV;
Begin
      Begin
        Base := SP;
        EvalL(N^.A, False);
        Cnt := SP - Base;
        EvalL(N^.B, False);
        J := SP;
        For K := Base + Cnt To J - 1 Do
        Begin
          I := ValInt(Stk[K]);
          If I < 0 Then I := I + Cnt;
          If (I >= 0) And (I < Cnt) Then Push(Stk[Base + I]) Else Push(UndefV);
        End;
        { deplacer les resultats en bas }
        I := J - (Base + Cnt);
        If Cnt = 0 Then
        Begin
          PopTo(Base);
        End
        Else
        Begin
          For K := 0 To I - 1 Do Stk[Base + K] := Stk[J + K];
          PopTo(Base + I);
        End;
      End;
End;

Procedure EvL17(N : PNode; Alias : Boolean);
Var A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        PushRange(V, EvalS(N^.B));
      End;
End;

Procedure EvL18(N : PNode; Alias : Boolean);
Begin
DoCall(N, cxList);
End;

Procedure EvL19(N : PNode; Alias : Boolean);
Begin
DoCallRef(N, cxList);
End;

Procedure EvL20(N : PNode; Alias : Boolean);
Begin
DoMethodCall(N, cxList);
End;

Procedure EvL21(N : PNode; Alias : Boolean);
Begin
DoFunc(N, cxList);
End;

Procedure EvL22(N : PNode; Alias : Boolean);
Begin
DoMatch(N, cxList);
End;

Procedure EvL23(N : PNode; Alias : Boolean);
Begin
DoSubst(N, cxList);
End;

Procedure EvL24(N : PNode; Alias : Boolean);
Begin
DoTrans(N, cxList);
End;

Procedure EvL25(N : PNode; Alias : Boolean);
Begin
DoReadLine(N, cxList);
End;

Procedure EvL26(N : PNode; Alias : Boolean);
Begin
DoGlobPat(N, cxList);
End;

Procedure EvL27(N : PNode; Alias : Boolean);
Begin
DoBacktick(N, cxList);
End;

Procedure EvL28(N : PNode; Alias : Boolean);
Begin
DoEvalBlock(N, cxList);
End;

Procedure EvL29(N : PNode; Alias : Boolean);
Begin
DoEvalStr(N, cxList);
End;

Procedure EvL30(N : PNode; Alias : Boolean);
Begin
DoDoFile(N, cxList);
End;

Procedure EvL31(N : PNode; Alias : Boolean);
Var K : LongInt; A : PAV;
Begin
      Begin
        K := ExecFinal(N^.A, cxList);
        If K <> crNormal Then
        Begin
          CtlCode := K;
          ThrowExc(ekCtl);
        End;
        For K := 0 To RetCnt - 1 Do Push(RetBuf[K]);
        ClearRet;
      End;
End;

Procedure EvL32(N : PNode; Alias : Boolean);
Var A : PAV;
Begin
      If ValTrue(EvalS(N^.A)) Then EvalL(N^.B, Alias) Else EvalL(N^.C, Alias);
End;

Procedure EvL33(N : PNode; Alias : Boolean);
Var A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If ValTrue(V) Then Push(V) Else EvalL(N^.B, Alias);
      End;
End;

Procedure EvL34(N : PNode; Alias : Boolean);
Var A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If Not ValTrue(V) Then Push(V) Else EvalL(N^.B, Alias);
      End;
End;

Procedure EvL35(N : PNode; Alias : Boolean);
Var K : LongInt; A : PAV; V : TValue;
Begin
      Begin
        V := EvalS(N^.A);
        If V.K <> vkUndef Then Push(V) Else EvalL(N^.B, Alias);
      End;
End;

Procedure EvL36(N : PNode; Alias : Boolean);
Var I : LongInt; A : PAV; S : PSV;
Begin
      Begin
        If (N^.I = 0) And (N^.A^.Op In [opMy, opPadSv, opGvSv]) Then
        Begin
          DoAssign(N);
          If N^.A^.Op = opMy Then
          Begin
            S := PSV(CurFrame^.Pad[N^.A^.I]);
            If Alias Then PushAlias(S) Else Push(SvGet(S));
          End
          Else If Alias Then PushAlias(EvalLV(N^.A)) Else Push(EvalS(N^.A));
        End
        Else Push(DoAssign(N));
      End;
End;

Procedure EvL37(N : PNode; Alias : Boolean);
Begin
DoListAssign(N, cxList);
End;

Procedure EvL38(N : PNode; Alias : Boolean);
Var K : LongInt; A : PAV;
Begin
      Begin
        If N^.A^.Op = opList Then
        Begin
          For K := 0 To High(N^.A^.L) Do LocalizeOne(N^.A^.L[K]);
        End
        Else
        Begin
          LocalizeOne(N^.A);
          If N^.A^.Op In [opGvSv, opHElem, opElem] Then Push(UndefV);
        End;
      End;
End;

Procedure EvL39(N : PNode; Alias : Boolean);
Var K, Base, I, Cnt, J : LongInt; A : PAV;
Begin
      If N^.J = 1 Then
      Begin
        Base := SP;
        EvalL(N^.A, False);
        Cnt := SP - Base;
        I := ValInt(EvalS(N^.B));
        If I <= 0 Then PopTo(Base)
        Else
          For J := 2 To I Do
            For K := 0 To Cnt - 1 Do Push(Stk[Base + K]);
      End
      Else Push(EvalS(N));
End;

Procedure EvL40(N : PNode; Alias : Boolean);
Var K, Base, I : LongInt; A : PAV; V : TValue;
Begin
      If N^.A^.Op = opList Then
      Begin
        { \(@a) : references a chaque element }
        Base := SP;
        For K := 0 To High(N^.A^.L) Do
        Begin
          Case N^.A^.L[K]^.Op Of
            opPadAv, opGvAv, opRv2Av :
              Begin
                A := EvalAV(N^.A^.L[K], True);
                For I := 0 To AvLen(A) - 1 Do Push(MkRef(AvFetchLV(A, I)));
              End;
          Else
            Begin
              V := EvalS(MkRefNode(N^.A^.L[K]));
              Push(V);
            End;
          End;
        End;
      End
      Else Push(EvalS(N));
End;

Procedure EvL41(N : PNode; Alias : Boolean);
Begin
;
End;

Procedure EvL42(N : PNode; Alias : Boolean);
Begin
    Push(EvalS(N));
End;

Procedure EvalLDisp(N : PNode; Alias : Boolean);
Begin
  Case N^.Op Of
    opList : EvL0(N, Alias);
    opConst : EvL1(N, Alias);
    opPadSv : EvL2(N, Alias);
    opGvSv : EvL3(N, Alias);
    opPadAv, opGvAv : EvL4(N, Alias);
    opRv2Av : EvL5(N, Alias);
    opPadHv, opGvHv : EvL6(N, Alias);
    opRv2Hv : EvL7(N, Alias);
    opMy : EvL8(N, Alias);
    opMyList : EvL9(N, Alias);
    opElem : EvL10(N, Alias);
    opHElem : EvL11(N, Alias);
    opRv2Sv : EvL12(N, Alias);
    opSlice : EvL13(N, Alias);
    opHSlice, opKVHSlice : EvL14(N, Alias);
    opKVASlice : EvL15(N, Alias);
    opListSlice : EvL16(N, Alias);
    opRange : EvL17(N, Alias);
    opCall : EvL18(N, Alias);
    opCallRef : EvL19(N, Alias);
    opMethod : EvL20(N, Alias);
    opFunc : EvL21(N, Alias);
    opMatch : EvL22(N, Alias);
    opSubst : EvL23(N, Alias);
    opTrans : EvL24(N, Alias);
    opReadLine : EvL25(N, Alias);
    opGlobPat : EvL26(N, Alias);
    opBacktick : EvL27(N, Alias);
    opEvalBlock : EvL28(N, Alias);
    opEvalStr : EvL29(N, Alias);
    opDoFile : EvL30(N, Alias);
    opDoBlock : EvL31(N, Alias);
    opCond : EvL32(N, Alias);
    opLogOr : EvL33(N, Alias);
    opLogAnd : EvL34(N, Alias);
    opDefOr : EvL35(N, Alias);
    opAssign : EvL36(N, Alias);
    opListAssign : EvL37(N, Alias);
    opLocal : EvL38(N, Alias);
    opRepeat : EvL39(N, Alias);
    opRefGen : EvL40(N, Alias);
    opNop : EvL41(N, Alias);
  Else
    EvL42(N, Alias);
  End;
End;

Procedure EvalL(N : PNode; Alias : Boolean);
Begin
  EvalLDisp(N, Alias);
End;

{ ---- contexte vide ---- }

{ EvalVFull : une procedure par branche (temporaires geres) }
Procedure EvV0(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoCall(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV1(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoCallRef(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV2(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoMethodCall(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV3(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoFunc(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV4(N : PNode);
Begin
DoAssign(N);
End;

Procedure EvV5(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoListAssign(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV6(N : PNode);
Begin
If ValTrue(EvalS(N^.A)) Then EvalV(N^.B);
End;

Procedure EvV7(N : PNode);
Begin
If Not ValTrue(EvalS(N^.A)) Then EvalV(N^.B);
End;

Procedure EvV8(N : PNode);
Var K : LongInt;
Begin
If EvalS(N^.A).K = vkUndef Then EvalV(N^.B);
End;

Procedure EvV9(N : PNode);
Begin
If ValTrue(EvalS(N^.A)) Then EvalV(N^.B) Else EvalV(N^.C);
End;

Procedure EvV10(N : PNode);
Var K : LongInt;
Begin
For K := 0 To High(N^.L) Do EvalV(N^.L[K]);
End;

Procedure EvV11(N : PNode);
Var S : PSV;
Begin
      Begin
        S := EvalLV(N^.A);
        SvSet(S, IncValue(SvGet(S), 1));
      End;
End;

Procedure EvV12(N : PNode);
Var S : PSV;
Begin
      Begin
        S := EvalLV(N^.A);
        SvSet(S, IncValue(SvGet(S), -1));
      End;
End;

Procedure EvV13(N : PNode);
Begin
DoMy(N);
End;

Procedure EvV14(N : PNode);
Var K : LongInt;
Begin
For K := 0 To High(N^.L) Do If N^.L[K]^.Op = opMy Then DoMy(N^.L[K]);
End;

Procedure EvV15(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; EvalL(N, False); PopTo(Base); End;
End;

Procedure EvV16(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoSubst(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV17(N : PNode);
Var K : LongInt;
Begin
      Begin
        K := ExecFinal(N^.A, cxVoid);
        If K <> crNormal Then
        Begin
          CtlCode := K;
          ThrowExc(ekCtl);
        End;
        ClearRet;
      End;
End;

Procedure EvV18(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoEvalBlock(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV19(N : PNode);
Var Base : LongInt;
Begin
Begin Base := SP; DoEvalStr(N, cxVoid); PopTo(Base); End;
End;

Procedure EvV20(N : PNode);
Var V : TValue;
Begin
    V := EvalS(N);
End;

Procedure EvalVFullDisp(N : PNode);
Begin
  Case N^.Op Of
    opCall : EvV0(N);
    opCallRef : EvV1(N);
    opMethod : EvV2(N);
    opFunc : EvV3(N);
    opAssign : EvV4(N);
    opListAssign : EvV5(N);
    opLogAnd : EvV6(N);
    opLogOr : EvV7(N);
    opDefOr : EvV8(N);
    opCond : EvV9(N);
    opList : EvV10(N);
    opPostInc, opPreInc : EvV11(N);
    opPostDec, opPreDec : EvV12(N);
    opMy : EvV13(N);
    opMyList : EvV14(N);
    opLocal : EvV15(N);
    opSubst : EvV16(N);
    opDoBlock : EvV17(N);
    opEvalBlock : EvV18(N);
    opEvalStr : EvV19(N);
  Else
    EvV20(N);
  End;
End;

Procedure EvalVFull(N : PNode);
Begin
  EvalVFullDisp(N);
End;

{ contexte vide : l'affectation d'un scalaire lexical passe par EvalS
  (chemin rapide), le reste par EvalVFull }
Procedure EvalV(N : PNode);
Begin
  If (N^.Op = opAssign) And (N^.A^.Op In [opPadSv, opGvSv]) And (N^.J = 0) Then EvalSDrop(N)
  Else EvalVFull(N);
End;

{ ==================================================================== }
{ Partie 7c - Instructions, boucles, eval, compilation des fichiers    }
{ ==================================================================== }

Type
  TMachState = Record
    SP, FrameTop, SaveTop, CallDepth, TmpRootN, RetCtx, Ln, Fl : LongInt;
    Frame : PFrame;
    Pkg : AnsiString;
  End;

Procedure SaveMach(Var M : TMachState);
Begin
  M.SP := SP;
  M.FrameTop := FrameTop;
  M.SaveTop := SaveTop;
  M.CallDepth := CallDepth;
  M.TmpRootN := TmpRootN;
  M.RetCtx := RetCtx;
  M.Ln := CurLn;
  M.Fl := CurFl;
  M.Frame := CurFrame;
  M.Pkg := RunPkg;
End;

Procedure RestoreMach(Var M : TMachState);
Begin
  RestoreSaves(M.SaveTop);
  While FrameTop > M.FrameTop Do
  Begin
    Frames[FrameTop] := Nil;
    Dec(FrameTop);
  End;
  CurFrame := M.Frame;
  PopTo(M.SP);
  CallDepth := M.CallDepth;
  TmpRootN := M.TmpRootN;
  RetCtx := M.RetCtx;
  CurLn := M.Ln;
  CurFl := M.Fl;
  RunPkg := M.Pkg;
End;

{ ---- destructeurs ---- }

Procedure RunDestroyQueue;
Var O : PObj; C : PCV; Base : LongInt; M : TMachState; SaveAt : TValue;
Begin
  If DestroyQN = 0 Then Exit;
  Inc(GCDisabled);
  SaveAt := GvSV(GvAt)^.V;
  While DestroyQN > 0 Do
  Begin
    Dec(DestroyQN);
    O := DestroyQueue[DestroyQN];
    DestroyQueue[DestroyQN] := Nil;
    C := FindMethod(O^.Bless, 'DESTROY');
    If C = Nil Then Continue;
    SaveMach(M);
    Base := SP;
    Push(MkRef(O));
    Try
      CallSub(C, Base, cxVoid);
      PopTo(Base);
    Except
      RestoreMach(M);
      If ExcKind = ekDie Then WarnStr(#9 + '(in cleanup) ' + ValStr(DieVal))
      Else If ExcKind = ekExit Then
      Begin
        Dec(GCDisabled);
        ThrowExc(ekExit);
      End;
    End;
  End;
  GvSV(GvAt)^.V := SaveAt;
  Dec(GCDisabled);
End;

Procedure MaybeGC;
Begin
  If GCDisabled > 0 Then Exit;
  If GCStress Or (AllocSinceGC >= GCThreshold) Or (DestroyPending And (NumDestroyable > 0) And ((NumObjs < 20000) Or (AllocSinceGC > NumObjs Div 8))) Then
  Begin
    DestroyPending := False;
    GCCollect;
    RunDestroyQueue;
  End;
End;

Procedure MarkExtraRoots;
Var K : LongInt;
Begin
  For K := 0 To NProtoCVs - 1 Do MarkObj(PObj(ProtoCVs[K]));
  For K := 0 To NStateVars - 1 Do MarkObj(StateVars[K]);
  For K := 0 To High(EndBlocks) Do MarkObj(PObj(EndBlocks[K]));
  For K := 0 To High(InitBlocks) Do MarkObj(PObj(InitBlocks[K]));
  If CompFrame <> Nil Then MarkFrame(CompFrame);
  For K := 0 To High(FramePool) Do
    If (FramePool[K] <> Nil) And (K <= FrameTop) Then MarkFrame(FramePool[K]);
  MarkObj(PObj(LastReadIO));
  MarkObj(PObj(SelectedOut));
End;

Procedure MarkNode(N : PNode);
Begin
End;

{ ---- boucles ---- }

Function LabelOk(Const L : AnsiString) : Boolean;
Begin
  Result := (CtlLabel = '') Or (CtlLabel = L);
End;

{ execute un corps de boucle ; attrape next/last/redo au niveau expression }
Function RunBody(B : PNode; NeedTry : Boolean; Const Lbl : AnsiString) : LongInt;
Var M : TMachState; R : LongInt;
Begin
  If Not NeedTry Then
  Begin
    Result := ExecBlock(B);
    Exit;
  End;
  SaveMach(M);
  R := crNormal;
  Try
    R := ExecBlock(B);
  Except
    If (ExcKind = ekCtl) And (CtlCode <> crReturn) And LabelOk(Lbl) Then
    Begin
      RestoreMach(M);
      R := CtlCode;
    End
    Else ThrowExc(ExcKind);
  End;
  Result := R;
End;

Function ExecWhile(N : PNode) : LongInt;
Var R : LongInt; Post : Boolean;
Begin
  Result := crNormal;
  Post := N^.J = 1;
  While True Do
  Begin
    If Not Post Then
      If (N^.A <> Nil) And Not ValTrue(EvalS(N^.A)) Then Break;
    Post := False;
    CurLn := N^.Line;
    If N^.Fl = 2 Then
    Begin
      { modificateur : pas une boucle pour next/last }
      R := ExecBlock(N^.B);
      If R <> crNormal Then
      Begin
        Result := R;
        Exit;
      End;
      Continue;
    End;
    R := RunBody(N^.B, N^.Fl = 1, N^.S);
    If R = crRedo Then
    Begin
      If LabelOk(N^.S) Then Begin Post := True; Continue; End;
      Result := R;
      Exit;
    End;
    If (R = crNext) Or (R = crLast) Then
    Begin
      If Not LabelOk(N^.S) Then
      Begin
        Result := R;
        Exit;
      End;
      CtlLabel := '';
      If R = crLast Then Break;
    End
    Else If R <> crNormal Then
    Begin
      Result := R;
      Exit;
    End;
    If N^.C <> Nil Then
    Begin
      R := ExecBlock(N^.C);
      If R <> crNormal Then Begin Result := R; Exit; End;
    End;
  End;
End;

Function ExecForC(N : PNode) : LongInt;
Var R : LongInt;
Begin
  Result := crNormal;
  If N^.A <> Nil Then EvalV(N^.A);
  While True Do
  Begin
    If (N^.B <> Nil) And Not ValTrue(EvalS(N^.B)) Then Break;
    R := RunBody(N^.D, N^.Fl = 1, N^.S);
    If (R = crNext) Or (R = crLast) Or (R = crRedo) Then
    Begin
      If Not LabelOk(N^.S) Then
      Begin
        Result := R;
        Exit;
      End;
      CtlLabel := '';
      If R = crLast Then Break;
    End
    Else If R <> crNormal Then
    Begin
      Result := R;
      Exit;
    End;
    CurLn := N^.Line;
    If N^.C <> Nil Then EvalV(N^.C);
  End;
End;

Function ExecForeach(N : PNode) : LongInt;
Var Base, Cnt, K, R, Slot : LongInt; V : TValue; S : PSV; G : PGV; F : PFrame; OldPad : PObj;
    Lo, Hi, I : Int64; IsRange, IsGlobal : Boolean; OldSv : PSV; Rv : PNode; STop : LongInt;
Begin
  Result := crNormal;
  { variable de boucle }
  G := Nil;
  Slot := -1;
  IsGlobal := False;
  OldPad := Nil;
  OldSv := Nil;
  F := CurFrame;
  If N^.A = Nil Then
  Begin
    G := GvUnder;
    IsGlobal := True;
  End
  Else If N^.A^.Op = opMy Then Slot := N^.A^.I
  Else If N^.A^.Op = opPadSv Then Slot := N^.A^.I
  Else If N^.A^.Op = opGvSv Then
  Begin
    G := PGV(N^.A^.Cache);
    IsGlobal := True;
  End;
  If Slot >= 0 Then
  Begin
    If Slot >= Length(F^.Pad) Then SetLength(F^.Pad, F^.Info^.NSlots + 8);
    OldPad := F^.Pad[Slot];
  End;
  If IsGlobal Then
  Begin
    OldSv := GvSV(G);
    SavePush(1, G, PObj(OldSv), Nil, '', 0);
    STop := SaveTop - 1;
  End;
  { intervalle numerique : pas de liste en memoire }
  Rv := N^.B;
  If (Rv^.Op = opList) And (Length(Rv^.L) = 1) Then Rv := Rv^.L[0];
  IsRange := False;
  Base := SP;
  If Rv^.Op = opRange Then
  Begin
    V := Deref(EvalS(Rv^.A));
    If Not ((V.K = vkStr) And Not LooksNum(V.S)) Then
    Begin
      IsRange := True;
      Lo := ValInt(V);
      Hi := ValInt(EvalS(Rv^.B));
    End
    Else
    Begin
      PushRange(V, EvalS(Rv^.B));
    End;
  End
  Else EvalL(N^.B, True);
  Cnt := SP - Base;
  K := 0;
  I := Lo;
  While True Do
  Begin
    If IsRange Then
    Begin
      If I > Hi Then Break;
      S := NewSV;
      S^.V := MkInt(I);
    End
    Else
    Begin
      If K >= Cnt Then Break;
      V := Stk[Base + K];
      If V.K = vkAlias Then S := PSV(V.P)
      Else
      Begin
        S := NewSV;
        S^.V := V;
        { garder le conteneur pour les references a la variable de boucle }
        Stk[Base + K].K := vkAlias;
        Stk[Base + K].P := S;
        Stk[Base + K].S := '';
      End;
    End;
    If Slot >= 0 Then CurFrame^.Pad[Slot] := PObj(S)
    Else If IsGlobal Then G^.Sv := S;
    R := RunBody(N^.C, N^.Fl = 1, N^.S);
    If R = crRedo Then
    Begin
      If LabelOk(N^.S) Then Begin CtlLabel := ''; Continue; End;
    End;
    If (R = crNext) Or (R = crLast) Then
    Begin
      If Not LabelOk(N^.S) Then
      Begin
        Result := R;
        Break;
      End;
      CtlLabel := '';
      If R = crLast Then Break;
    End
    Else If R <> crNormal Then
    Begin
      Result := R;
      Break;
    End;
    If N^.D <> Nil Then
    Begin
      R := ExecBlock(N^.D);
      If R <> crNormal Then Begin Result := R; Break; End;
    End;
    Inc(K);
    Inc(I);
  End;
  PopTo(Base);
  If Slot >= 0 Then
  Begin
    If (N^.A <> Nil) And (N^.A^.Op = opMy) Then CurFrame^.Pad[Slot] := Nil
    Else CurFrame^.Pad[Slot] := OldPad;
  End;
  If IsGlobal Then RestoreSaves(STop);
End;

Function ExecBareBlock(N : PNode) : LongInt;
Var R : LongInt;
Begin
  { bloc etiquete (SKIP: ...) : un "last SKIP" peut venir d'une sous-routine
    appelee (skip de Test::More) : on l'attrape toujours }
  R := RunBody(N^.A, (N^.Fl = 1) Or (N^.S <> ''), N^.S);
  While (R = crRedo) And LabelOk(N^.S) Do
  Begin
    CtlLabel := '';
    R := RunBody(N^.A, (N^.Fl = 1) Or (N^.S <> ''), N^.S);
  End;
  If ((R = crNext) Or (R = crLast)) And LabelOk(N^.S) Then
  Begin
    CtlLabel := '';
    R := crNormal;
  End;
  Result := R;
End;

Procedure DoReturn(N : PNode);
Var Base : LongInt;
Begin
  If N^.A = Nil Then
  Begin
    ClearRet;
    Exit;
  End;
  Case RetCtx Of
    cxList :
      Begin
        Base := SP;
        EvalL(N^.A, False);
        SetRet(Base);
      End;
    cxScalar : SetRet1(EvalS(N^.A));
  Else
    Begin
      EvalV(N^.A);
      ClearRet;
    End;
  End;
End;

Function ExecTry(N : PNode) : LongInt;
Var M : TMachState; R : LongInt; Failed : Boolean; E : TValue; S : PSV;
Begin
  SaveMach(M);
  Failed := False;
  R := crNormal;
  Try
    R := ExecBlock(N^.A);
  Except
    If ExcKind = ekDie Then
    Begin
      RestoreMach(M);
      Failed := True;
      E := DieVal;
      DieVal := UndefV;
    End
    Else
    Begin
      If N^.D <> Nil Then ExecBlock(N^.D);
      ThrowExc(ExcKind);
    End;
  End;
  If Failed And (N^.C <> Nil) Then
  Begin
    S := PSV(DoMy(N^.B));
    SvSet(S, E);
    R := ExecBlock(N^.C);
  End
  Else If Failed Then ;
  If N^.D <> Nil Then ExecBlock(N^.D);
  Result := R;
End;

Function DoGoto(N : PNode) : LongInt;
Var V : TValue; C : PCV; Base, K : LongInt; A : PAV;
Begin
  V := EvalS(N^.A);
  If (V.K = vkRef) And (PObj(V.P)^.Kind = okCV) Then
  Begin
    { goto &sub : appel avec @_ courant, puis retour }
    C := PCV(V.P);
    Base := SP;
    A := CurFrame^.Args;
    If A <> Nil Then For K := 0 To AvLen(A) - 1 Do PushAlias(AvFetchLV(A, K));
    CallSub(C, Base, RetCtx);
    SetRet(Base);
    Result := crReturn;
    Exit;
  End;
  DieStr('goto LABEL n''est pas pris en charge par Zero Perl');
  Result := crNormal;
End;

{ Exec : une procedure par branche (temporaires geres) }
Procedure ExN0(N : PNode; Var Res : LongInt);
Var K : LongInt;
Begin
      Begin
        K := 0;
        While K < Length(N^.L) Do
        Begin
          If K = High(N^.L) Then
          Begin
            Res := ExecBlock(N^.L[K]);
            Exit;
          End;
          If ValTrue(EvalS(N^.L[K])) Then
          Begin
            Res := ExecBlock(N^.L[K + 1]);
            Exit;
          End;
          Inc(K, 2);
        End;
      End;
End;

Procedure ExN1(N : PNode; Var Res : LongInt);
Begin
Res := ExecWhile(N);
End;

Procedure ExN2(N : PNode; Var Res : LongInt);
Begin
Res := ExecForC(N);
End;

Procedure ExN3(N : PNode; Var Res : LongInt);
Begin
Res := ExecForeach(N);
End;

Procedure ExN4(N : PNode; Var Res : LongInt);
Begin
Res := ExecBareBlock(N);
End;

Procedure ExN5(N : PNode; Var Res : LongInt);
Begin
Res := ExecBlock(N);
End;

Procedure ExN6(N : PNode; Var Res : LongInt);
Var SavePkg : AnsiString;
Begin
      Begin
        If N^.A = Nil Then RunPkg := N^.S
        Else
        Begin
          SavePkg := RunPkg;
          RunPkg := N^.S;
          Res := ExecBlock(N^.A);
          RunPkg := SavePkg;
        End;
      End;
End;

Procedure ExN7(N : PNode; Var Res : LongInt);
Begin
      Begin
        DoReturn(N);
        Res := crReturn;
      End;
End;

Procedure ExN8(N : PNode; Var Res : LongInt);
Begin
Begin CtlLabel := N^.S; Res := crNext; End;
End;

Procedure ExN9(N : PNode; Var Res : LongInt);
Begin
Begin CtlLabel := N^.S; Res := crLast; End;
End;

Procedure ExN10(N : PNode; Var Res : LongInt);
Begin
Begin CtlLabel := N^.S; Res := crRedo; End;
End;

Procedure ExN11(N : PNode; Var Res : LongInt);
Begin
Res := DoGoto(N);
End;

Procedure ExN12(N : PNode; Var Res : LongInt);
Begin
;
End;

Procedure ExN13(N : PNode; Var Res : LongInt);
Begin
Res := ExecTry(N);
End;

Procedure ExN14(N : PNode; Var Res : LongInt);
Begin
DoMy(N);
End;

Procedure ExN15(N : PNode; Var Res : LongInt);
Begin
    EvalV(N);
End;

Procedure ExecDisp(N : PNode; Var Res : LongInt);
Begin
  Case N^.Op Of
    opIf : ExN0(N, Res);
    opWhile : ExN1(N, Res);
    opForC : ExN2(N, Res);
    opForeach : ExN3(N, Res);
    opBareBlock : ExN4(N, Res);
    opBlock : ExN5(N, Res);
    opPackage : ExN6(N, Res);
    opReturn : ExN7(N, Res);
    opNext : ExN8(N, Res);
    opLast : ExN9(N, Res);
    opRedo : ExN10(N, Res);
    opGoto : ExN11(N, Res);
    opNop : ExN12(N, Res);
    opTry : ExN13(N, Res);
    opMy : ExN14(N, Res);
  Else
    ExN15(N, Res);
  End;
End;

Function Exec(N : PNode) : LongInt;
Begin
  Result := crNormal;
  CurLn := N^.Line;
  CurFl := N^.F;
  If (AllocSinceGC >= GCThreshold) Or DestroyPending Or GCStress Then MaybeGC;
  ExecDisp(N, Result);
End;

{ fin d'un bloc : oublier ses variables my (DESTROY des objets qu'elles
  etaient seules a tenir) }
Procedure ClearBlockPad(B : PNode);
Var K : LongInt; F : PFrame;
Begin
  If (NumDestroyable = 0) Or (B^.Sl1 <= B^.Sl0) Then Exit;
  F := CurFrame;
  If (F = Nil) Or (F^.Info = Nil) Then Exit;
  For K := B^.Sl0 To B^.Sl1 - 1 Do
    If (K < Length(F^.Pad)) And (K < Length(F^.Info^.SlotKind)) And (F^.Pad[K] <> Nil) And Not (F^.Info^.SlotKind[K + 1] In ['&']) Then
      F^.Pad[K] := Nil;
  DestroyPending := True;
End;

Function ExecBlock(B : PNode) : LongInt;
Var K, Top0, R : LongInt;
Begin
  Top0 := SaveTop;
  R := crNormal;
  For K := 0 To High(B^.L) Do
  Begin
    R := Exec(B^.L[K]);
    If R <> crNormal Then Break;
  End;
  If SaveTop > Top0 Then RestoreSaves(Top0);
  ClearBlockPad(B);
  Result := R;
End;

{ execute un bloc ; la valeur de la derniere instruction va dans RetBuf }
{ ExecLastStmt : une procedure par branche (temporaires geres) }
Procedure ExL0(N : PNode; Ctx : LongInt; Var Res : LongInt);
Var K : LongInt; V : TValue; Done : Boolean;
Begin
      Begin
        K := 0;
        Done := False;
        V := UndefV;
        While K < Length(N^.L) Do
        Begin
          If K = High(N^.L) Then
          Begin
            Res := ExecFinal(N^.L[K], Ctx);
            Done := True;
            Break;
          End;
          V := EvalS(N^.L[K]);
          If ValTrue(V) Then
          Begin
            Res := ExecFinal(N^.L[K + 1], Ctx);
            Done := True;
            Break;
          End;
          Inc(K, 2);
        End;
        If Not Done Then
        Begin
          If Ctx = cxVoid Then ClearRet Else SetRet1(V);
        End;
      End;
End;

Procedure ExL1(N : PNode; Ctx : LongInt; Var Res : LongInt);
Begin
Res := ExecFinal(N, Ctx);
End;

Procedure ExL2(N : PNode; Ctx : LongInt; Var Res : LongInt);
Var M : TMachState;
Begin
      If (N^.Fl = 1) Or (N^.S <> '') Then
      Begin
        { comme ExecBareBlock : next/last venant d'une expression ou d'une
          sous-routine appelee (skip de Test::More) }
        SaveMach(M);
        Res := crNormal;
        Try
          Res := ExecFinal(N^.A, Ctx);
        Except
          If (ExcKind = ekCtl) And (CtlCode <> crReturn) And LabelOk(N^.S) Then
          Begin
            RestoreMach(M);
            Res := CtlCode;
          End
          Else ThrowExc(ExcKind);
        End;
      End
      Else Res := ExecFinal(N^.A, Ctx);
      Begin
        If ((Res = crNext) Or (Res = crLast)) And LabelOk(N^.S) Then
        Begin
          CtlLabel := '';
          Res := crNormal;
        End;
      End;
End;

Procedure ExL3(N : PNode; Ctx : LongInt; Var Res : LongInt);
Var SavePkg : AnsiString;
Begin
      If N^.A <> Nil Then
      Begin
        SavePkg := RunPkg;
        RunPkg := N^.S;
        Res := ExecFinal(N^.A, Ctx);
        RunPkg := SavePkg;
      End
      Else
      Begin
        RunPkg := N^.S;
        ClearRet;
      End;
End;

Procedure ExL4(N : PNode; Ctx : LongInt; Var Res : LongInt);
Begin
      Begin
        Res := Exec(N);
        If Res = crNormal Then ClearRet;
      End;
End;

Procedure ExL5(N : PNode; Ctx : LongInt; Var Res : LongInt);
Begin
Res := Exec(N);
End;

Procedure ExL6(N : PNode; Ctx : LongInt; Var Res : LongInt);
Var Base : LongInt;
Begin
    Begin
      Case Ctx Of
        cxList :
          Begin
            Base := SP;
            EvalL(N, False);
            SetRet(Base);
          End;
        cxScalar : SetRet1(EvalS(N));
      Else
        Begin
          EvalV(N);
          ClearRet;
        End;
      End;
    End;
End;

Procedure ExecLastStmtDisp(N : PNode; Ctx : LongInt; Var Res : LongInt);
Begin
  Case N^.Op Of
    opIf : ExL0(N, Ctx, Res);
    opBlock : ExL1(N, Ctx, Res);
    opBareBlock : ExL2(N, Ctx, Res);
    opPackage : ExL3(N, Ctx, Res);
    opWhile, opForC, opForeach, opTry, opNext, opLast, opRedo, opNop : ExL4(N, Ctx, Res);
    opReturn, opGoto : ExL5(N, Ctx, Res);
  Else
    ExL6(N, Ctx, Res);
  End;
End;

Function ExecLastStmt(N : PNode; Ctx : LongInt) : LongInt;
Begin
  Result := crNormal;
  CurLn := N^.Line;
  CurFl := N^.F;
  ExecLastStmtDisp(N, Ctx, Result);
End;

Function ExecFinal(B : PNode; Ctx : LongInt) : LongInt;
Var K, Top0, R : LongInt;
Begin
  Top0 := SaveTop;
  R := crNormal;
  ClearRet;
  For K := 0 To High(B^.L) - 1 Do
  Begin
    R := Exec(B^.L[K]);
    If R <> crNormal Then Break;
  End;
  If (R = crNormal) And (Length(B^.L) > 0) Then
  Begin
    If (AllocSinceGC >= GCThreshold) Or DestroyPending Or GCStress Then MaybeGC;
    R := ExecLastStmt(B^.L[High(B^.L)], Ctx);
  End;
  If SaveTop > Top0 Then RestoreSaves(Top0);
  ClearBlockPad(B);
  Result := R;
End;

{ ---- compilation d'un fichier ou d'une chaine ---- }

Type
  TParseState = Record
    Src : AnsiString;
    Pos, F, HdNL, HdSkip, Base, DataPos : LongInt;
    T : TTok;
    Valid, Term : Boolean;
    Ents : TLexEntArr;
    Top : LongInt;
    Subs : Array Of PSubInfo;
    Level : LongInt;
    Frame : PFrame;
    Pkg : AnsiString;
    Strict, Warn, SubC, LoopC, CtlC : LongInt;
    Say, Sig : Boolean;
  End;

Procedure SaveParse(Var P : TParseState);
Var K : LongInt;
Begin
  P.Src := LxSrc; P.Pos := LxPos; P.F := LxFile; P.HdNL := LxHdNL; P.HdSkip := LxHdSkip;
  P.Base := LxBase; P.DataPos := LxDataPos; P.T := Tok; P.Valid := TokValid; P.Term := TokTerm;
  SetLength(P.Ents, LexTop);
  For K := 0 To LexTop - 1 Do P.Ents[K] := LexEnts[K];
  P.Top := LexTop;
  SetLength(P.Subs, CompLevel + 1);
  For K := 0 To CompLevel Do
    If K < Length(CompSubs) Then P.Subs[K] := CompSubs[K] Else P.Subs[K] := Nil;
  P.Level := CompLevel;
  P.Frame := CompFrame;
  P.Pkg := CurPkg;
  P.Strict := StrictFlags; P.Warn := WarnFlags;
  P.SubC := SubCtlExpr; P.LoopC := LoopCtlExpr; P.CtlC := CtlStmts;
  P.Say := FeatureSay; P.Sig := FeatureSig;
End;

Procedure RestoreParse(Var P : TParseState);
Var K : LongInt;
Begin
  LxSrc := P.Src; LxPos := P.Pos; LxFile := P.F; LxHdNL := P.HdNL; LxHdSkip := P.HdSkip;
  LxBase := P.Base; LxDataPos := P.DataPos; Tok := P.T; TokValid := P.Valid; TokTerm := P.Term;
  If Length(LexEnts) < P.Top Then SetLength(LexEnts, P.Top + 16);
  For K := 0 To P.Top - 1 Do LexEnts[K] := P.Ents[K];
  LexTop := P.Top;
  If Length(CompSubs) < P.Level + 1 Then SetLength(CompSubs, P.Level + 8);
  For K := 0 To P.Level Do CompSubs[K] := P.Subs[K];
  CompLevel := P.Level;
  CompFrame := P.Frame;
  CurPkg := P.Pkg;
  StrictFlags := P.Strict; WarnFlags := P.Warn;
  SubCtlExpr := P.SubC; LoopCtlExpr := P.LoopC; CtlStmts := P.CtlC;
  FeatureSay := P.Say; FeatureSig := P.Sig;
End;

Var
  UnitDataPos : LongInt;
  UnitPkgAtEnd : AnsiString;

{ compile Src ; Frame est le cadre ou s'executera le code }
Function CompileUnit(Const Name, Src : AnsiString; Info : PSubInfo; Frame : PFrame; Snap : PLexSnap) : PNode;
Var P : TParseState; K, J, Lv, Outer, Steps : LongInt; Chain : Array Of PSubInfo; Found : Boolean;
    Nm : AnsiString; Inf : PSubInfo;
Begin
  SaveParse(P);
  Try
    LxSrc := Src;
    LxPos := 1;
    LxFile := AddSrcFile(Name, Src);
    LxHdNL := 0; LxHdSkip := 0; LxBase := 0; LxDataPos := 0;
    TokValid := False;
    LxErr := '';
    LexTop := 0;
    If Length(CompSubs) < 8 Then SetLength(CompSubs, 8);
    CompLevel := 0;
    CompSubs[0] := Info;
    CompFrame := Frame;
    SubCtlExpr := 0; LoopCtlExpr := 0; CtlStmts := 0;
    If Snap <> Nil Then
    Begin
      { eval CHAINE : portee lexicale de l'endroit de l'appel }
      CurPkg := Snap^.Pkg;
      StrictFlags := Snap^.Strict;
      For K := 0 To Snap^.N - 1 Do
      Begin
        If Snap^.Ents[K].OurPkg <> '' Then
        Begin
          LexPush(Snap^.Ents[K].Name, -1, 0, Snap^.Ents[K].OurPkg);
          Continue;
        End;
        Lv := Snap^.Ents[K].Level;
        Outer := Snap^.Ents[K].Slot;
        If Lv = Snap^.Level Then
        Begin
          LexPush(Snap^.Ents[K].Name, Outer, 0, '');
          Continue;
        End;
        { variable d'un niveau exterieur : chercher sa capture }
        Steps := Snap^.Level - Lv;
        SetLength(Chain, Steps + 1);
        Inf := Snap^.Info;
        For J := Steps DownTo 0 Do
        Begin
          Chain[J] := Inf;
          If Inf <> Nil Then Inf := Inf^.Parent;
        End;
        Found := True;
        For J := 1 To Steps Do
        Begin
          If Chain[J] = Nil Then Begin Found := False; Break; End;
          Nm := Snap^.Ents[K].Name + '#' + IntToStr(Outer);
          Found := False;
          For Lv := 0 To High(Chain[J]^.Caps) Do
            If Chain[J]^.Caps[Lv].Name = Nm Then
            Begin
              Outer := Chain[J]^.Caps[Lv].Inner;
              Found := True;
              Break;
            End;
          If Not Found Then Break;
        End;
        If Found Then LexPush(Snap^.Ents[K].Name, Outer, 0, '');
      End;
    End
    Else
    Begin
      CurPkg := 'main';
      StrictFlags := 0;
      WarnFlags := 0;
    End;
    Result := ParseStatements('');
    UnitDataPos := LxDataPos;
    UnitPkgAtEnd := CurPkg;
  Except
    RestoreParse(P);
    ThrowExc(ExcKind);
  End;
  RestoreParse(P);
End;

{ handle DATA : texte apres __DATA__ / __END__ }
Procedure SetupData(Const Pkg, Src : AnsiString; DataPos : LongInt);
Var G : PGV; F : PIO; S : PSV;
Begin
  If (DataPos <= 0) Or (DataPos > Length(Src) + 1) Then Exit;
  G := SymGet(Pkg + '::DATA');
  F := GvIO(G);
  ResetIO(F);
  S := NewSV;
  S^.V := MkStr(Copy(Src, DataPos, MaxLongInt));
  F^.MemSv := S;
  F^.MemPos := 0;
  F^.Mode := 1;
  F^.Name := 'DATA';
  F^.Crlf := False;
  { la chaine du fichier en memoire doit rester vivante }
  If NStateVars >= Length(StateVars) Then SetLength(StateVars, NStateVars * 2 + 16);
  StateVars[NStateVars] := PObj(S);
  Inc(NStateVars);
End;

{ execute un fichier dans un cadre neuf ; rend le code et la valeur dans RetBuf }
Function RunFileUnit(Const Name, Src : AnsiString; Ctx : LongInt) : LongInt;
Var Info : PSubInfo; F : PFrame; Body : PNode; K, SaveRetCtx : LongInt; SavePkg : AnsiString;
Begin
  Info := NewSubInfo(Nil, Name);
  New(F);
  FillChar(F^, SizeOf(TFrame), 0);
  F^.Info := Info;
  F^.Ctx := Ctx;
  F^.SubName := '(eval)';
  K := Length(FileFrames);
  SetLength(FileFrames, K + 1);
  FileFrames[K] := F;
  Body := CompileUnit(Name, Src, Info, F, Nil);
  If UnitDataPos > 0 Then SetupData(UnitPkgAtEnd, Src, UnitDataPos);
  Inc(FrameTop);
  If FrameTop >= Length(Frames) Then SetLength(Frames, FrameTop + 32);
  If FrameTop >= Length(FramePool) Then SetLength(FramePool, FrameTop + 32);
  Frames[FrameTop] := F;
  F^.Args := GvUnder^.Av;
  CurFrame := F;
  SavePkg := RunPkg;
  RunPkg := 'main';
  SaveRetCtx := RetCtx;
  RetCtx := Ctx;
  Result := ExecFinal(Body, Ctx);
  RetCtx := SaveRetCtx;
  RunPkg := SavePkg;
  Frames[FrameTop] := Nil;
  Dec(FrameTop);
  CurFrame := Frames[FrameTop];
End;

Var
  EvalSeq : LongInt;

Procedure SetEvalError(Const V : TValue);
Begin
  GvSV(GvAt)^.V := V;
End;

Procedure PushRet(Ctx : LongInt);
Var K : LongInt;
Begin
  If Ctx = cxList Then
  Begin
    For K := 0 To RetCnt - 1 Do Push(RetBuf[K]);
  End
  Else If Ctx = cxScalar Then
  Begin
    If RetCnt > 0 Then Push(RetBuf[RetCnt - 1]) Else Push(UndefV);
  End;
  ClearRet;
End;

Procedure DoEvalBlock(N : PNode; Ctx : LongInt);
Var M : TMachState; R : LongInt; Ok : Boolean;
Begin
  SaveMach(M);
  Ok := False;
  R := crNormal;
  RetCtx := Ctx;
  Try
    R := ExecFinal(N^.A, Ctx);
    Ok := True;
  Except
    If ExcKind = ekDie Then
    Begin
      RestoreMach(M);
      SetEvalError(DieVal);
      DieVal := UndefV;
    End
    Else ThrowExc(ExcKind);
  End;
  RetCtx := M.RetCtx;
  If Ok Then
  Begin
    If (R = crNext) Or (R = crLast) Or (R = crRedo) Then
    Begin
      CtlCode := R;
      ThrowExc(ekCtl);
    End;
    SetEvalError(MkStr(''));
    PushRet(Ctx);
  End
  Else If Ctx = cxScalar Then Push(UndefV);
End;

Procedure DoEvalStr(N : PNode; Ctx : LongInt);
Var M : TMachState; R : LongInt; Ok : Boolean; Src : AnsiString; Body : PNode; Snap : PLexSnap;
    SavePkg : AnsiString; Info : PSubInfo;
Begin
  Src := ValStr(EvalS(N^.A));
  Snap := PLexSnap(N^.Cache);
  SaveMach(M);
  Ok := False;
  R := crNormal;
  Try
    Info := CurFrame^.Info;
    If Info = Nil Then Info := Snap^.Info;
    Inc(EvalSeq);
    Body := CompileUnit('(eval ' + IntToStr(EvalSeq) + ')', Src, Info, CurFrame, Snap);
    SavePkg := RunPkg;
    RunPkg := Snap^.Pkg;
    RetCtx := Ctx;
    R := ExecFinal(Body, Ctx);
    RunPkg := SavePkg;
    Ok := True;
  Except
    If ExcKind = ekDie Then
    Begin
      RestoreMach(M);
      SetEvalError(DieVal);
      DieVal := UndefV;
    End
    Else ThrowExc(ExcKind);
  End;
  RetCtx := M.RetCtx;
  If Ok Then
  Begin
    If (R = crNext) Or (R = crLast) Or (R = crRedo) Then
    Begin
      CtlCode := R;
      ThrowExc(ekCtl);
    End;
    SetEvalError(MkStr(''));
    PushRet(Ctx);
  End
  Else If Ctx = cxScalar Then Push(UndefV);
End;

{ ---- require / do FICHIER / use ---- }

Function BuiltinModuleSrc(Const Name : AnsiString; Var Src : AnsiString) : Boolean; Forward;
Function NativeModule(Const Name : AnsiString) : Boolean; Forward;

{ $VERSION des modules integres (valeurs de perl 5.38.2), pour CPAN et
  "use Module VERSION" }
Procedure NativeModVersion(Const Name : AnsiString);
Var V, Pkg : AnsiString; S : PSV;
Begin
  V := '';
  If (Name = 'strict.pm') Then V := '1.12';
  If (Name = 'warnings.pm') Then V := '1.65';
  If (Name = 'utf8.pm') Then V := '1.25';
  If (Name = 'feature.pm') Then V := '1.82';
  If (Name = 'vars.pm') Then V := '1.05';
  If (Name = 'lib.pm') Then V := '0.65';
  If (Name = 'integer.pm') Then V := '1.01';
  If (Name = 'bytes.pm') Then V := '1.08';
  If (Name = 'less.pm') Then V := '0.03';
  If (Name = 'sort.pm') Then V := '2.05';
  If (Name = 'subs.pm') Then V := '1.04';
  If (Name = 'filetest.pm') Then V := '1.03';
  If (Name = 'locale.pm') Then V := '1.10';
  If (Name = 'open.pm') Then V := '1.13';
  If (Name = 'diagnostics.pm') Then V := '1.39';
  If (Name = 'parent.pm') Then V := '0.241';
  If (Name = 'base.pm') Then V := '2.27';
  If (Name = 'fields.pm') Then V := '2.24';
  If (Name = 'overloading.pm') Then V := '0.02';
  If (Name = 'version.pm') Then V := '0.9929';
  If (Name = 'experimental.pm') Then V := '0.031';
  If (Name = 'mro.pm') Then V := '1.28';
  If (Name = 're.pm') Then V := '0.44';
  If (Name = 'vmsish.pm') Then V := '1.04';
  If (Name = 'autouse.pm') Then V := '1.11';
  If (Name = 'warnings/register.pm') Then V := '1.05';
  If (Name = 'English.pm') Then V := '1.11';
  If (Name = 'if.pm') Then V := '0.0610';
  If (Name = 'constant.pm') Then V := '1.33';
  If (Name = 'overload.pm') Then V := '1.37';
  If (Name = 'Exporter.pm') Then V := '5.77';
  If (Name = 'Exporter/Heavy.pm') Then V := '5.77';
  If (Name = 'Scalar/Util.pm') Then V := '1.63';
  If (Name = 'List/Util.pm') Then V := '1.63';
  If (Name = 'POSIX.pm') Then V := '2.13';
  If (Name = 'Cwd.pm') Then V := '3.89';
  If (Name = 'Time/HiRes.pm') Then V := '1.9775';
  If (Name = 'Time/Local.pm') Then V := '1.30';
  If (Name = 'FileHandle.pm') Then V := '2.05';
  If (Name = 'IO/File.pm') Then V := '1.52';
  If (Name = 'IO/Handle.pm') Then V := '1.52';
  If (Name = 'IO/Seekable.pm') Then V := '1.52';
  If (Name = 'Storable.pm') Then V := '3.32';
  If (Name = 'Sys/Hostname.pm') Then V := '1.25';
  If (Name = 'Encode.pm') Then V := '3.19';
  If (Name = 'Fcntl.pm') Then V := '1.15';
  If (Name = 'Errno.pm') Then V := '1.37';
  If (Name = 'Config.pm') Then V := '5.038002';
  If (Name = 'FindBin.pm') Then V := '1.53';
  If V = '' Then Exit;
  Pkg := Copy(Name, 1, Length(Name) - 3);
  Pkg := ReplaceAll(Pkg, '/', '::');
  S := GvSV(SymGet(Pkg + '::VERSION'));
  If S^.V.K = vkUndef Then SvSet(S, MkStr(V));
End;


Function FindInInc(Const Rel : AnsiString; Var Full : AnsiString) : Boolean;
Var A : PAV; K : LongInt; D, R : AnsiString;
Begin
  Result := False;
  { pas de "R := Rel" suivi d'une nouvelle affectation : sous OS2PC, si Rel
    est une chaine temporaire de l'appelant (compteur 0), la liberation de
    R la detruirait (voir RequireFile) }
  If IS_OS2 Then R := ReplaceAll(Rel, '/', '\') Else R := Rel;
  If (Pos(':', R) = 2) Or StartsWith(R, '/') Or StartsWith(R, '\') Or StartsWith(R, './') Or StartsWith(R, '.\') Then
  Begin
    If FileExists(R) Then
    Begin
      Full := R;
      Result := True;
    End;
    Exit;
  End;
  A := GvAV(GvInc);
  For K := 0 To AvLen(A) - 1 Do
  Begin
    D := SvStr(AvFetch(A, K));
    If D = '' Then Continue;
    If Not (D[Length(D)] In ['/', '\']) Then D := D + DIRSEP;
    If FileExists(D + R) Then
    Begin
      Full := D + R;
      Result := True;
      Exit;
    End;
  End;
End;

{ charge un module ; rend False s'il est introuvable }
Function RequireFile(Const Rel0 : AnsiString; MustExist : Boolean) : Boolean;
Var H : PHV; S : PSV; Full, Src, Msg, Rel : AnsiString; R : LongInt; A : PAV; K : LongInt; V : TValue;
    M : TMachState;
Begin
  { copie locale : RequireFile(ModuleToFile(M)) passe une chaine temporaire
    (compteur 0 sous OS2PC) ; une routine appelee qui en prendrait puis
    rendrait une reference la liberait pendant que nous l'utilisons encore }
  Rel := Rel0;
  Result := True;
  H := GvHV(GvIncH);
  S := HvFetch(H, Rel);
  If S <> Nil Then
  Begin
    V := SvGet(S);
    If V.K = vkUndef Then DieStr('Attempt to reload ' + Rel + ' aborted.' + #10 + 'Compilation failed in require');
    Exit;
  End;
  { module integre a Zero Perl }
  If NativeModule(Rel) Then
  Begin
    NativeModVersion(Rel);
    HvStore(H, Rel, MkStr('(Zero Perl)/' + Rel));
    Exit;
  End;
  If FindInInc(Rel, Full) Then
  Begin
    If Not FileRead(Full, Src) Then DieStr('Can''t open ' + Full + ': ' + ErrText(OsErrNo));
  End
  Else If BuiltinModuleSrc(Rel, Src) Then Full := '(Zero Perl)/' + Rel
  Else
  Begin
    If Not MustExist Then
    Begin
      Result := False;
      Exit;
    End;
    Msg := 'Can''t locate ' + Rel + ' in @INC';
    If EndsWith(Rel, '.pm') Then
      Msg := Msg + ' (you may need to install the ' + ReplaceAll(Copy(Rel, 1, Length(Rel) - 3), '/', '::') + ' module)';
    Msg := Msg + ' (@INC entries checked:';
    A := GvAV(GvInc);
    For K := 0 To AvLen(A) - 1 Do Msg := Msg + ' ' + SvStr(AvFetch(A, K));
    Msg := Msg + ')';
    OsErrNo := 2;
    DieStr(Msg);
  End;
  { suppression des CR (fichiers DOS) }
  If Pos(#13, Src) > 0 Then Src := ReplaceAll(Src, #13#10, #10);
  HvStore(H, Rel, MkStr(Full));
  SaveMach(M);
  Try
    R := RunFileUnit(Full, Src, cxScalar);
  Except
    If ExcKind = ekDie Then
    Begin
      HvStore(H, Rel, UndefV);
      V := DieVal;
      If (V.K <> vkRef) Then
      Begin
        Msg := ValStr(V);
        If Not EndsWith(Msg, 'Compilation failed in require') Then
          V := MkStr(Msg + 'Compilation failed in require' + LocStr);
      End;
      RestoreMach(M);
      DieValue(V);
    End
    Else ThrowExc(ExcKind);
  End;
  If (RetCnt > 0) And Not ValTrue(RetBuf[RetCnt - 1]) And Not EndsWith(Full, '.pl') Then
  Begin
    ClearRet;
    DieStr(Rel + ' did not return a true value');
  End;
  ClearRet;
End;

Function ModuleToFile(Const M : AnsiString) : AnsiString;
Begin
  Result := ReplaceAll(M, '::', '/') + '.pm';
End;

Procedure DoDoFile(N : PNode; Ctx : LongInt);
Var F, Full, Src : AnsiString; M : TMachState; Ok : Boolean;
Begin
  F := ValStr(EvalS(N^.A));
  If Not FindInInc(F, Full) Then
  Begin
    If FileExists(F) Then Full := F
    Else
    Begin
      OsErrNo := 2;
      If Ctx = cxScalar Then Push(UndefV);
      Exit;
    End;
  End;
  If Not FileRead(Full, Src) Then
  Begin
    If Ctx = cxScalar Then Push(UndefV);
    Exit;
  End;
  If Pos(#13, Src) > 0 Then Src := ReplaceAll(Src, #13#10, #10);
  SaveMach(M);
  Ok := False;
  Try
    RunFileUnit(Full, Src, Ctx);
    Ok := True;
  Except
    If ExcKind = ekDie Then
    Begin
      RestoreMach(M);
      SetEvalError(DieVal);
      DieVal := UndefV;
    End
    Else ThrowExc(ExcKind);
  End;
  If Ok Then
  Begin
    SetEvalError(MkStr(''));
    PushRet(Ctx);
  End
  Else If Ctx = cxScalar Then Push(UndefV);
End;

{ BEGIN / UNITCHECK : execute la sous-routine immediatement }
Function RunCompileTimeCV(C : PCV; Const What : AnsiString) : Boolean;
Var Base : LongInt; M : TMachState; V : TValue; Msg : AnsiString;
Begin
  Result := True;
  SaveMach(M);
  Base := SP;
  Try
    CallSub(PCV(MakeClosure(C).P), Base, cxVoid);
    PopTo(Base);
  Except
    If ExcKind = ekDie Then
    Begin
      V := DieVal;
      RestoreMach(M);
      Msg := ValStr(V);
      DieStr(Msg + What + ' failed--compilation aborted' + ' at ' + FileName(LxFile) + ' line ' + IntToStr(CurLine) + '.' + #10);
    End
    Else ThrowExc(ExcKind);
  End;
End;

{ appelle Module->import(args) ou unimport }
Procedure CallImport(Const Module, Meth : AnsiString; Args : PNode);
Var C : PCV; Base, K : LongInt; SavePkg : AnsiString;
Begin
  C := FindMethod(Module, Meth);
  If C = Nil Then Exit;
  Base := SP;
  Push(MkStr(Module));
  If Args <> Nil Then EvalL(Args, False);
  SavePkg := RunPkg;
  RunPkg := CurPkg;
  CallSub(C, Base, cxVoid);
  RunPkg := SavePkg;
  PopTo(Base);
  If K = 0 Then ;
End;

Procedure CompileTimeUse(Const Module : AnsiString; Args : PNode; NoImport, IsNo : Boolean; Const Ver : AnsiString); Forward;

Procedure CompileUse(Const Module : AnsiString; Args : PNode; NoImport, IsNo : Boolean; Const Ver : AnsiString);
Var M : TMachState; SaveLn, SaveFl : LongInt;
Begin
  SaveLn := CurLn; SaveFl := CurFl;
  CurLn := CurLine; CurFl := LxFile;
  SaveMach(M);
  { la portee lexicale du fichier en cours d'analyse doit etre le cadre }
  Try
    CompileTimeUse(Module, Args, NoImport, IsNo, Ver);
  Except
    If ExcKind = ekDie Then
    Begin
      RestoreMach(M);
      If (DieVal.K <> vkRef) And Not EndsWith(ValStr(DieVal), 'compilation aborted at ' + FileName(LxFile) + ' line ' + IntToStr(CurLine) + '.' + #10) Then
        DieStr(ValStr(DieVal) + 'BEGIN failed--compilation aborted at ' + FileName(LxFile) + ' line ' + IntToStr(CurLine) + '.' + #10)
      Else ThrowExc(ekDie);
    End
    Else ThrowExc(ExcKind);
  End;
  CurLn := SaveLn; CurFl := SaveFl;
End;

{ ==================================================================== }
{ Partie 8d - Petits services pour les modules                         }
{ ==================================================================== }

Var
  StartTick : Int64;
  PerlHome : AnsiString;     { racine de C:\PERL (lib, site\lib) }

Function ArcTan2Perl(Y, X : Double) : Double;
Begin
  If X > 0 Then Result := ArcTan(Y / X)
  Else If X < 0 Then
  Begin
    If Y >= 0 Then Result := ArcTan(Y / X) + Pi Else Result := ArcTan(Y / X) - Pi;
  End
  Else
  Begin
    If Y > 0 Then Result := Pi / 2
    Else If Y < 0 Then Result := -Pi / 2
    Else Result := 0;
  End;
End;

Function ProcessMs : Int64;
Begin
  Result := TickMs - StartTick;
End;

Function HostName : AnsiString;
Begin
  Result := GetEnvVar('HOSTNAME');
  If Result = '' Then Result := GetEnvVar('COMPUTERNAME');
  If Result = '' Then Result := GetEnvVar('HOST');
  If Result = '' Then Result := 'os2zero';
End;

{ chemin a la maniere de Perl sur OS/2 : barres obliques }
Function PerlPath(Const S : AnsiString) : AnsiString;
Begin
  If IS_OS2 Then Result := ReplaceAll(S, '\', '/') Else Result := S;
End;

Function AbsPath(Const S0 : AnsiString) : AnsiString;
Var S, Cwd : AnsiString; Parts : TStrArr; N, K, P : LongInt; Item, Pre : AnsiString;
Begin
  S := ReplaceAll(S0, '\', '/');
  Cwd := ReplaceAll(GetCwd, '\', '/');
  Pre := '';
  If IS_OS2 Then
  Begin
    If (Length(S) >= 2) And (S[2] = ':') Then
    Begin
      Pre := Copy(S, 1, 2);
      S := Copy(S, 3, MaxLongInt);
      If (S = '') Or (S[1] <> '/') Then S := '/' + S;
    End
    Else
    Begin
      Pre := Copy(Cwd, 1, 2);
      If (S = '') Or (S[1] <> '/') Then S := Copy(Cwd, 3, MaxLongInt) + '/' + S;
    End;
  End
  Else If (S = '') Or (S[1] <> '/') Then S := Cwd + '/' + S;
  N := 0;
  SetLength(Parts, 0);
  P := 1;
  While P <= Length(S) + 1 Do
  Begin
    K := PosFrom('/', S, P);
    If K = 0 Then K := Length(S) + 1;
    Item := Copy(S, P, K - P);
    P := K + 1;
    If (Item = '') Or (Item = '.') Then Continue;
    If Item = '..' Then
    Begin
      If N > 0 Then Dec(N);
      Continue;
    End;
    If N >= Length(Parts) Then SetLength(Parts, N * 2 + 8);
    Parts[N] := Item;
    Inc(N);
  End;
  Result := '';
  For K := 0 To N - 1 Do Result := Result + '/' + Parts[K];
  If Result = '' Then Result := '/';
  Result := Pre + Result;
  If IS_OS2 Then Result := ReplaceAll(Result, '/', '\');
End;

Procedure SetupConfig;
Var H : PHV;
Begin
  H := GvHV(SymGet('Config::Config'));
  HvStore(H, 'version', MkStr(PERL_VERSION));
  HvStore(H, 'api_versionstring', MkStr(PERL_VERSION));
  HvStore(H, 'PERL_REVISION', MkStr('5'));
  HvStore(H, 'PERL_VERSION', MkStr('38'));
  HvStore(H, 'PERL_SUBVERSION', MkStr('2'));
  HvStore(H, 'ivsize', MkStr('8'));
  HvStore(H, 'uvsize', MkStr('8'));
  HvStore(H, 'nvsize', MkStr('8'));
  HvStore(H, 'ptrsize', MkStr('4'));
  HvStore(H, 'intsize', MkStr('4'));
  HvStore(H, 'longsize', MkStr('4'));
  HvStore(H, 'doublesize', MkStr('8'));
  HvStore(H, 'byteorder', MkStr('12345678'));
  HvStore(H, 'cc', MkStr('os2pc'));
  HvStore(H, 'useithreads', UndefV);
  HvStore(H, 'usethreads', UndefV);
  HvStore(H, 'd_fork', UndefV);
  HvStore(H, 'useperlio', MkStr('define'));
  If IS_OS2 Then
  Begin
    HvStore(H, 'osname', MkStr('os2'));
    HvStore(H, 'archname', MkStr('os2-zero'));
    HvStore(H, 'osvers', MkStr('4.0'));
    HvStore(H, 'path_sep', MkStr(';'));
    HvStore(H, 'exe_ext', MkStr('.exe'));
    HvStore(H, '_exe', MkStr('.exe'));
    HvStore(H, 'sh', MkStr('CMD.EXE'));
    HvStore(H, 'perlpath', MkStr('C:/PERL.EXE'));
    HvStore(H, 'privlib', MkStr('C:/PERL/LIB'));
    HvStore(H, 'privlibexp', MkStr('C:/PERL/LIB'));
    HvStore(H, 'sitelib', MkStr('C:/PERL/SITE/LIB'));
    HvStore(H, 'sitelibexp', MkStr('C:/PERL/SITE/LIB'));
    HvStore(H, 'installsitelib', MkStr('C:/PERL/SITE/LIB'));
    HvStore(H, 'installsitescript', MkStr('C:/PERL/SITE/BIN'));
    HvStore(H, 'scriptdir', MkStr('C:/PERL/BIN'));
    HvStore(H, 'bin', MkStr('C:/'));
  End
  Else
  Begin
    HvStore(H, 'osname', MkStr('linux'));
    HvStore(H, 'archname', MkStr('x86_64-linux'));
    HvStore(H, 'osvers', MkStr('6'));
    HvStore(H, 'path_sep', MkStr(':'));
    HvStore(H, 'exe_ext', MkStr(''));
    HvStore(H, '_exe', MkStr(''));
    HvStore(H, 'sh', MkStr('/bin/sh'));
    HvStore(H, 'perlpath', MkStr(GetExePath));
    HvStore(H, 'privlib', MkStr(PerlHome + '/lib'));
    HvStore(H, 'sitelib', MkStr(PerlHome + '/site/lib'));
    HvStore(H, 'sitelibexp', MkStr(PerlHome + '/site/lib'));
    HvStore(H, 'installsitelib', MkStr(PerlHome + '/site/lib'));
    HvStore(H, 'bin', MkStr('/usr/bin'));
  End;
End;

Procedure SetupFindBin;
Var Full, Dir, Base : AnsiString; K : LongInt;
Begin
  If (ScriptName = '-e') Or (ScriptName = '-') Or (ScriptName = '') Then Full := AbsPath('.') + DIRSEP + ScriptName
  Else Full := AbsPath(ScriptName);
  Full := PerlPath(Full);
  K := Length(Full);
  While (K > 0) And (Full[K] <> '/') Do Dec(K);
  Dir := Copy(Full, 1, K - 1);
  If (Dir = '') Or (Dir[Length(Dir)] = ':') Then Dir := Dir + '/';
  Base := Copy(Full, K + 1, MaxLongInt);
  GvSV(SymGet('FindBin::Bin'))^.V := MkStr(Dir);
  GvSV(SymGet('FindBin::RealBin'))^.V := MkStr(Dir);
  GvSV(SymGet('FindBin::Dir'))^.V := MkStr(Dir);
  GvSV(SymGet('FindBin::RealDir'))^.V := MkStr(Dir);
  GvSV(SymGet('FindBin::Script'))^.V := MkStr(Base);
  GvSV(SymGet('FindBin::RealScript'))^.V := MkStr(Base);
End;

{ chmod : lecture seule sous OS/2 ; mode complet sous Linux }
Procedure SetReadOnly(Const Path : AnsiString; RO : Boolean; Mode : Int64);
{$IFDEF OS2PC}
Var A : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  A := KGetFileAttributes(ZStr(Path));
  If A = -1 Then Exit;
  If RO Then A := A Or 1 Else A := A And Not 1;
  KSetFileAttributes(ZStr(Path), A);
{$ELSE}
  fpChmod(Path, Mode And 4095);
  If RO Then ;
{$ENDIF}
End;

{ ==================================================================== }
{ Partie 8 - Expressions regulieres, fichiers, surcharge               }
{ ==================================================================== }

{ ---- surcharge des operateurs (use overload) ---- }

Function FindOverloadIn(Const Cls, Op : AnsiString; Depth : LongInt) : TValue;
Var G : PGV; S : PSV; K : LongInt;
Begin
  Result := UndefV;
  If Depth > 50 Then Exit;
  G := SymFind(Cls + '::((OVL');
  If (G <> Nil) And (G^.Hv <> Nil) Then
  Begin
    S := HvFetch(G^.Hv, Op);
    If S <> Nil Then
    Begin
      Result := S^.V;
      Exit;
    End;
  End;
  G := SymFind(Cls + '::ISA');
  If (G <> Nil) And (G^.Av <> Nil) Then
    For K := 0 To AvLen(G^.Av) - 1 Do
    Begin
      Result := FindOverloadIn(SvStr(AvFetch(G^.Av, K)), Op, Depth + 1);
      If Result.K <> vkUndef Then Exit;
    End;
End;

Function FindOverload(Const V : TValue; Const Op : AnsiString) : TValue;
Begin
  Result := UndefV;
  If (V.K <> vkRef) Or (PObj(V.P)^.Bless = '') Then Exit;
  Result := FindOverloadIn(PObj(V.P)^.Bless, Op, 0);
  If (Result.K <> vkUndef) And Not ((Result.K = vkRef) And (PObj(Result.P)^.Kind = okCV)) Then
  Begin
    { nom de methode }
    If Result.K = vkStr Then
    Begin
      If FindMethod(PObj(V.P)^.Bless, Result.S) <> Nil Then Result := MkRef(FindMethod(PObj(V.P)^.Bless, Result.S))
      Else Result := UndefV;
    End
    Else Result := UndefV;
  End;
End;

Var
  OvlDepth : LongInt;

Function CallOverload(Const H, A, B : TValue; Swapped : Boolean) : TValue;
Var Base : LongInt;
Begin
  Inc(OvlDepth);
  If OvlDepth > 100 Then
  Begin
    OvlDepth := 0;
    DieStr('Deep recursion in overloaded operator');
  End;
  Base := SP;
  Push(A);
  Push(B);
  Push(MkBool(Swapped));
  CallSub(PCV(H.P), Base, cxScalar);
  Result := Stk[Base];
  PopTo(Base);
  Dec(OvlDepth);
End;

Function OverloadStr(Const V : TValue; Var R : AnsiString) : Boolean;
Var H, X : TValue;
Begin
  Result := False;
  H := FindOverload(V, '""');
  If H.K = vkUndef Then H := FindOverload(V, '0+');
  If H.K = vkUndef Then Exit;
  X := CallOverload(H, V, UndefV, False);
  If (X.K = vkRef) And (X.P = V.P) Then R := PObj(V.P)^.Bless + '=' + RefTypeName(PObj(V.P)) + '(' + HexAddr(V.P) + ')'
  Else R := ValStr(X);
  Result := True;
End;

Function OverloadNum(Const V : TValue; Var R : TValue) : Boolean;
Var H, X : TValue;
Begin
  Result := False;
  H := FindOverload(V, '0+');
  If H.K = vkUndef Then H := FindOverload(V, '""');
  If H.K = vkUndef Then H := FindOverload(V, 'bool');
  If H.K = vkUndef Then Exit;
  X := CallOverload(H, V, UndefV, False);
  If (X.K = vkRef) And (X.P = V.P) Then R := MkInt(Int64(PtrUInt(V.P)))
  Else R := X;
  Result := True;
End;

Function OverloadBool(Const V : TValue; Var R : Boolean) : Boolean;
Var H, X : TValue;
Begin
  Result := False;
  H := FindOverload(V, 'bool');
  If H.K = vkUndef Then H := FindOverload(V, '""');
  If H.K = vkUndef Then H := FindOverload(V, '0+');
  If H.K = vkUndef Then Exit;
  X := CallOverload(H, V, UndefV, False);
  If (X.K = vkRef) And (X.P = V.P) Then R := True
  Else R := ValTrue(X);
  Result := True;
End;

Function OverloadBin(Const Op : AnsiString; Const A, B : TValue; Var R : TValue) : Boolean;
Var H, X : TValue; C : LongInt; Swap : Boolean; Obj, Oth : TValue;

  Function Try1(Const O : AnsiString) : Boolean;
  Begin
    Result := False;
    H := FindOverload(A, O);
    If H.K <> vkUndef Then
    Begin
      Obj := A; Oth := B; Swap := False;
      Result := True;
      Exit;
    End;
    H := FindOverload(B, O);
    If H.K <> vkUndef Then
    Begin
      Obj := B; Oth := A; Swap := True;
      Result := True;
    End;
  End;

Begin
  Result := False;
  If Op = '' Then Exit;
  If Try1(Op) Then
  Begin
    R := CallOverload(H, Obj, Oth, Swap);
    Result := True;
    Exit;
  End;
  { derivations : == < ... par <=>, eq lt ... par cmp }
  If (Op = '==') Or (Op = '!=') Or (Op = '<') Or (Op = '>') Or (Op = '<=') Or (Op = '>=') Then
  Begin
    If Not Try1('<=>') Then Exit;
    X := CallOverload(H, Obj, Oth, Swap);
    C := ValInt(X);
    If Op = '==' Then R := MkBool(C = 0)
    Else If Op = '!=' Then R := MkBool(C <> 0)
    Else If Op = '<' Then R := MkBool(C < 0)
    Else If Op = '>' Then R := MkBool(C > 0)
    Else If Op = '<=' Then R := MkBool(C <= 0)
    Else R := MkBool(C >= 0);
    Result := True;
    Exit;
  End;
  If (Op = 'eq') Or (Op = 'ne') Or (Op = 'lt') Or (Op = 'gt') Or (Op = 'le') Or (Op = 'ge') Then
  Begin
    If Not Try1('cmp') Then Exit;
    X := CallOverload(H, Obj, Oth, Swap);
    C := ValInt(X);
    If Op = 'eq' Then R := MkBool(C = 0)
    Else If Op = 'ne' Then R := MkBool(C <> 0)
    Else If Op = 'lt' Then R := MkBool(C < 0)
    Else If Op = 'gt' Then R := MkBool(C > 0)
    Else If Op = 'le' Then R := MkBool(C <= 0)
    Else R := MkBool(C >= 0);
    Result := True;
    Exit;
  End;
  If Op = 'neg' Then
  Begin
    If Not Try1('-') Then Exit;
    R := CallOverload(H, A, MkInt(0), True);
    Result := True;
    Exit;
  End;
  If Op = '!' Then
  Begin
    H := FindOverload(A, 'bool');
    If H.K = vkUndef Then Exit;
    R := MkBool(Not ValTrue(CallOverload(H, A, UndefV, False)));
    Result := True;
  End;
End;

{ ---- expressions regulieres ---- }

Function RegexpStr(O : PObj) : AnsiString;
Begin
  Result := PSV(O)^.V.S;
End;

Function CompileFlags(Const F : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To Length(F) Do
    If F[K] In ['i', 'm', 's', 'x', 'n'] Then Result := Result + F[K];
End;

Function RxGet(N : PNode; Const Pat, Flags : AnsiString) : PRxProg;
Var P : PRxProg; F : AnsiString;
Begin
  F := CompileFlags(Flags);
  If (N^.Cache <> Nil) And (N^.CacheS = Pat + #0 + F) Then
  Begin
    Result := PRxProg(N^.Cache);
    Exit;
  End;
  P := RxCompilePat(Pat, F);
  If P^.Err <> '' Then
  Begin
    DieStr(P^.Err + '; marked by <-- HERE in m/' + Copy(Pat, 1, P^.ErrPos - 1) + ' <-- HERE ' +
      Copy(Pat, P^.ErrPos, MaxLongInt) + '/');
  End;
  If N^.Cache <> Nil Then RxFree(PRxProg(N^.Cache));
  N^.Cache := P;
  N^.CacheS := Pat + #0 + F;
  Result := P;
End;

Var
  LastPatProg : PRxProg;

{ programme du motif d'un noeud m// s/// qr// }
Function PatProg(N : PNode) : PRxProg;
Var V : TValue; Pat : AnsiString;
Begin
  If (N^.B^.Op = opConst) And (N^.Cache <> Nil) Then
  Begin
    Result := PRxProg(N^.Cache);
    LastPatProg := Result;
    Exit;
  End;
  V := Deref(EvalS(N^.B));
  Pat := ValStr(V);
  If (Pat = '') And (LastPatProg <> Nil) And (N^.Op <> opQr) Then
  Begin
    Result := LastPatProg;
    Exit;
  End;
  Result := RxGet(N, Pat, N^.S);
  LastPatProg := Result;
End;

Procedure SetMatch(P : PRxProg; Const S : AnsiString; Const Caps : TIntArr);
Var K : LongInt;
Begin
  MSubj := S;
  If Length(MCaps) <> Length(Caps) Then SetLength(MCaps, Length(Caps));
  For K := 0 To High(Caps) Do MCaps[K] := Caps[K];
  MProg := P;
  MValid := True;
End;

Function GetPos(S : PSV; Var Zero : Boolean) : LongInt;
Begin
  Zero := False;
  If (S = Nil) Or (S^.Aux <= 0) Then Result := 0
  Else
  Begin
    Result := (S^.Aux And $3FFFFFFF) - 1;
    Zero := (S^.Aux And $40000000) <> 0;
  End;
End;

Procedure SetPos(S : PSV; P : LongInt; Zero : Boolean);
Begin
  If S = Nil Then Exit;
  If S^.Magic <> mgNone Then Exit;
  If P < 0 Then S^.Aux := 0
  Else If Zero Then S^.Aux := (P + 1) Or $40000000
  Else S^.Aux := P + 1;
End;

Procedure DoMatch(N : PNode; Ctx : LongInt);
Var P : PRxProg; Sv : PSV; Subj : AnsiString; Caps : TIntArr; Ok, G, Zero, Cflag : Boolean; Start, NE, K, Base, Ng : LongInt;
    V : TValue;
Begin
  G := Pos('g', N^.S) > 0;
  Cflag := Pos('c', N^.S) > 0;
  Sv := Nil;
  If N^.A = Nil Then
  Begin
    Sv := GvSV(GvUnder);
    V := SvGet(Sv);
  End
  Else If G And IsLvalNode(N^.A) Then
  Begin
    Sv := EvalLV(N^.A);
    V := SvGet(Sv);
  End
  Else V := EvalS(N^.A);
  Subj := ValStr(V);
  P := PatProg(N);
  If Not G Then
  Begin
    Ok := RxExec(P, Subj, 0, 0, -1, Caps);
    If Ok Then SetMatch(P, Subj, Caps);
    If Ctx = cxList Then
    Begin
      If Ok Then
      Begin
        Ng := P^.NGroups;
        If Ng = 0 Then Push(MkInt(1))
        Else
          For K := 1 To Ng Do Push(MGroup(K));
      End;
    End
    Else Push(MkBool(Ok));
    Exit;
  End;
  Start := GetPos(Sv, Zero);
  If Start > Length(Subj) Then Start := Length(Subj);
  If Ctx = cxList Then
  Begin
    Base := SP;
    If Zero Then NE := Start Else NE := -1;
    While True Do
    Begin
      Ok := RxExec(P, Subj, Start, Start, NE, Caps);
      If Not Ok Then Break;
      SetMatch(P, Subj, Caps);
      If P^.NGroups = 0 Then Push(MGroup(0))
      Else For K := 1 To P^.NGroups Do Push(MGroup(K));
      If Caps[0] = Caps[1] Then NE := Caps[1] Else NE := -1;
      Start := Caps[1];
      If Start > Length(Subj) Then Break;
    End;
    SetPos(Sv, -1, False);
    Exit;
  End;
  If Zero Then NE := Start Else NE := -1;
  Ok := RxExec(P, Subj, Start, Start, NE, Caps);
  If Ok Then
  Begin
    SetMatch(P, Subj, Caps);
    SetPos(Sv, Caps[1], Caps[0] = Caps[1]);
  End
  Else If Not Cflag Then SetPos(Sv, -1, False);
  Push(MkBool(Ok));
End;

Procedure DoSubst(N : PNode; Ctx : LongInt);
Var P : PRxProg; Sv : PSV; Subj, Out, Repl : AnsiString; Caps : TIntArr; Ok, G, RFlag : Boolean;
    Start, NE, Last, Count : LongInt; B : TSBuf;
Begin
  G := Pos('g', N^.S) > 0;
  RFlag := Pos('r', N^.S) > 0;
  If N^.A = Nil Then Sv := GvSV(GvUnder)
  Else If RFlag Then
  Begin
    Sv := NewSV;
    Sv^.V := EvalS(N^.A);
  End
  Else Sv := EvalLV(N^.A);
  Subj := SvStr(Sv);
  P := PatProg(N);
  Start := 0;
  NE := -1;
  Last := 0;
  Count := 0;
  SBInit(B);
  While True Do
  Begin
    Ok := RxExec(P, Subj, Start, Start, NE, Caps);
    If Not Ok Then Break;
    SetMatch(P, Subj, Caps);
    Repl := ValStr(EvalS(N^.C));
    SBAdd(B, Copy(Subj, Last + 1, Caps[0] - Last));
    SBAdd(B, Repl);
    Last := Caps[1];
    Inc(Count);
    If Not G Then Break;
    If Caps[0] = Caps[1] Then NE := Caps[1] Else NE := -1;
    Start := Caps[1];
    If Start > Length(Subj) Then Break;
  End;
  If Count > 0 Then
  Begin
    SBAdd(B, Copy(Subj, Last + 1, MaxLongInt));
    Out := SBText(B);
    If RFlag Then Push(MkStr(Out))
    Else
    Begin
      SvSet(Sv, MkStr(Out));
      Push(MkInt(Count));
    End;
  End
  Else
  Begin
    If RFlag Then Push(MkStr(Subj)) Else Push(MkBool(False));
  End;
End;

Procedure DoTrans(N : PNode; Ctx : LongInt);
Var Map : Array[0..255] Of LongInt; Srch, Repl, Fl, S, T : AnsiString; Comp, Del, Sq, RFlag : Boolean;
    K, C, Count, LastC, W : LongInt; Sv : PSV; InSet : Array[0..255] Of Boolean; L : AnsiString;
Begin
  Srch := N^.S;
  Repl := N^.S2;
  Fl := N^.CacheS;
  Comp := Pos('c', Fl) > 0;
  Del := Pos('d', Fl) > 0;
  Sq := Pos('s', Fl) > 0;
  RFlag := Pos('r', Fl) > 0;
  For K := 0 To 255 Do Begin Map[K] := -1; InSet[K] := False; End;
  If Comp Then
  Begin
    For K := 1 To Length(Srch) Do InSet[Ord(Srch[K])] := True;
    L := '';
    For K := 0 To 255 Do If Not InSet[K] Then L := L + Chr(K);
    Srch := L;
  End;
  If (Repl = '') And Not Del Then Repl := Srch;
  For K := 1 To Length(Srch) Do
  Begin
    C := Ord(Srch[K]);
    If Map[C] <> -1 Then Continue;
    If K <= Length(Repl) Then Map[C] := Ord(Repl[K])
    Else If Del Then Map[C] := -2
    Else If Repl <> '' Then Map[C] := Ord(Repl[Length(Repl)])
    Else Map[C] := C;
  End;
  If N^.A = Nil Then Sv := GvSV(GvUnder)
  Else If RFlag Then
  Begin
    Sv := NewSV;
    Sv^.V := EvalS(N^.A);
  End
  Else Sv := EvalLV(N^.A);
  S := SvStr(Sv);
  SetLength(T, Length(S));
  W := 0;
  Count := 0;
  LastC := -1;
  For K := 1 To Length(S) Do
  Begin
    C := Map[Ord(S[K])];
    If C = -1 Then
    Begin
      Inc(W);
      T[W] := S[K];
      LastC := -1;
      Continue;
    End;
    Inc(Count);
    If C = -2 Then Continue;
    If Sq And (C = LastC) Then Continue;
    Inc(W);
    T[W] := Chr(C);
    LastC := C;
  End;
  SetLength(T, W);
  If RFlag Then Push(MkStr(T))
  Else
  Begin
    If (T <> S) Then SvSet(Sv, MkStr(T));
    Push(MkInt(Count));
  End;
End;

Function MakeQr(N : PNode) : TValue;
Var P : PRxProg; S : PSV; Pat, F : AnsiString;
Begin
  Pat := ValStr(EvalS(N^.B));
  F := CompileFlags(N^.S);
  P := RxGet(N, Pat, F);
  S := NewSV;
  S^.V := MkStr('(?^' + F + ':' + Pat + ')');
  S^.Aux := -7;
  S^.H.Bless := 'Regexp';
  Result := MkRef(S);
  If P = Nil Then ;
End;

{ ---- handles de fichiers ---- }

Function NewAnonGV(Const Name : AnsiString) : PGV;
Begin
  Result := NewGVObj;
  Result^.Name := Name;
End;

Function IsFileHandleValue(Const V : TValue; Var G : PGV) : Boolean;
Var O : PObj; S : AnsiString;
Begin
  Result := False;
  G := Nil;
  If V.K = vkGlob Then
  Begin
    G := PGV(V.P);
    Result := True;
  End
  Else If V.K = vkRef Then
  Begin
    O := PObj(V.P);
    If O^.Kind = okGV Then
    Begin
      G := PGV(O);
      Result := (O^.Bless = '') Or (O^.Bless = 'IO::Handle') Or (O^.Bless = 'IO::File') Or (PGV(O)^.Io <> Nil);
    End;
  End
  Else If V.K = vkStr Then
  Begin
    S := V.S;
    If (S = 'STDOUT') Or (S = 'STDERR') Or (S = 'STDIN') Then
    Begin
      G := SymGet('main::' + S);
      Result := True;
    End;
  End;
End;

{ handle designe par une valeur }
Function ValIO(Const V0 : TValue; Create : Boolean) : PIO;
Var V : TValue; O : PObj; G : PGV; S : AnsiString;
Begin
  Result := Nil;
  V := Deref(V0);
  Case V.K Of
    vkGlob : G := PGV(V.P);
    vkRef :
      Begin
        O := PObj(V.P);
        If O^.Kind = okGV Then G := PGV(O)
        Else If O^.Kind = okIO Then
        Begin
          Result := PIO(O);
          Exit;
        End
        Else If (O^.Kind = okSV) And (PSV(O)^.V.K = vkGlob) Then G := PGV(PSV(O)^.V.P)
        Else Exit;
      End;
    vkStr :
      Begin
        S := V.S;
        If S = '' Then Exit;
        If StartsWith(S, '*') Then S := Copy(S, 2, MaxLongInt);
        If StartsWith(S, 'main::') Then S := Copy(S, 7, MaxLongInt);
        If (S = 'STDIN') Or (S = 'STDOUT') Or (S = 'STDERR') Or (S = 'ARGV') Then G := SymGet('main::' + S)
        Else G := SymGet(QualifyRun(S));
      End;
  Else
    Exit;
  End;
  If Create Then Result := GvIO(G) Else Result := G^.Io;
End;

{ handle d'un argument de fonction (noeud) }
Function NodeIO(N : PNode; Create : Boolean) : PIO;
Begin
  If N^.Op = opGlob Then
  Begin
    If Create Or (PGV(N^.Cache) = GvArgvFH) Then Result := GvIO(PGV(N^.Cache)) Else Result := PGV(N^.Cache)^.Io;
    Exit;
  End;
  Result := ValIO(EvalS(N), Create);
End;

Function DefaultOut : PIO;
Begin
  Result := GvIO(SelectedOut);
End;

{ ---- lecture <FH> ---- }

Var
  ArgvStarted : Boolean;
  InplaceOn : Boolean;       { option -i : edition sur place }
  InplaceExt : AnsiString;
  InplaceOut : PGV;

Procedure InplaceFinish;
Begin
  If (InplaceOut <> Nil) And (InplaceOut^.Io <> Nil) And (InplaceOut^.Io^.Mode <> 0) Then IoClose(InplaceOut^.Io);
  If InplaceOut <> Nil Then SelectedOut := GvStdout;
End;

Function OpenPath(F : PIO; Const Mode, Path0 : AnsiString) : Boolean; Forward;

{ -i : lit le fichier en memoire puis le recree en sortie (ARGVOUT) }
Function InplaceStart(F : PIO; Const Name : AnsiString) : Boolean;
Var Data : AnsiString; S : PSV;
Begin
  Result := False;
  If Not FileRead(Name, Data) Then Exit;
  If InplaceExt <> '' Then
  Begin
    If Pos('*', InplaceExt) > 0 Then FileWrite(ReplaceAll(InplaceExt, '*', Name), Data)
    Else FileWrite(Name + InplaceExt, Data);
  End;
  If IS_OS2 Then Data := ReplaceAll(Data, #13#10, #10);
  If F^.Mode <> 0 Then IoClose(F);
  ResetIO(F);
  S := NewSV;
  S^.V := MkStr(Data);
  If NStateVars >= Length(StateVars) Then SetLength(StateVars, NStateVars * 2 + 16);
  StateVars[NStateVars] := PObj(S);
  Inc(NStateVars);
  F^.MemSv := S;
  F^.MemPos := 0;
  F^.Mode := 1;
  F^.Crlf := False;
  F^.Path := Name;
  If InplaceOut = Nil Then InplaceOut := SymGet('main::ARGVOUT');
  If Not OpenPath(GvIO(InplaceOut), '>', Name) Then Exit;
  SelectedOut := InplaceOut;
  Result := True;
End;

Function IrsInfo(Var Sep : AnsiString) : Boolean;
Var V : TValue;
Begin
  V := SvGet(GvSV(GvIrs));
  Result := V.K = vkUndef;
  If V.K = vkRef Then
  Begin
    { $/ = \N : enregistrements de N octets (non pris en charge : ligne) }
    Sep := #10;
    Result := False;
    Exit;
  End;
  Sep := ValStr(V);
End;

{ ouvre le fichier suivant de @ARGV pour <> }
Function ArgvNext : Boolean;
Var A : PAV; S : PSV; F : PIO; Name : AnsiString;
Begin
  Result := False;
  F := GvIO(GvArgvFH);
  A := GvAV(GvArgv);
  While True Do
  Begin
    If AvLen(A) = 0 Then
    Begin
      If Not ArgvStarted Then
      Begin
        ArgvStarted := True;
        { pas d'argument : STDIN }
        ResetIO(F);
        F^.Fd := OsStd(0);
        F^.Mode := 1;
        F^.IsStd := True;
        F^.IsTTY := GvStdin^.Io^.IsTTY;
        F^.Name := 'STDIN';
        GvSV(GvArgvFH)^.V := MkStr('-');
        Result := True;
      End;
      Exit;
    End;
    ArgvStarted := True;
    S := AvShift(A);
    Name := SvStr(S);
    GvSV(GvArgvFH)^.V := MkStr(Name);
    If Name = '-' Then
    Begin
      ResetIO(F);
      F^.Fd := OsStd(0);
      F^.Mode := 1;
      F^.IsStd := True;
      F^.Name := 'STDIN';
      Result := True;
      Exit;
    End;
    If InplaceOn Then
    Begin
      If InplaceStart(F, Name) Then
      Begin
        F^.Name := 'ARGV';
        Result := True;
        Exit;
      End;
    End
    Else If OpenPath(F, '<', Name) Then
    Begin
      F^.Name := 'ARGV';
      Result := True;
      Exit;
    End;
    FlushAll;
    OutRaw(2, 'Can''t open ' + Name + ': ' + ErrText(OsErrNo) + '.' + #10);
  End;
End;

Function ReadRecord(F : PIO; Var Rec : AnsiString) : Boolean;
Var Sep : AnsiString; Slurp : Boolean; L : Int64;
Begin
  Slurp := IrsInfo(Sep);
  If (F <> Nil) And (GvArgvFH^.Io = F) Then
  Begin
    { <> : enchaine les fichiers de @ARGV }
    L := F^.Line;
    While True Do
    Begin
      If F^.Mode <> 0 Then
      Begin
        If IoReadRec(F, Sep, Slurp, Rec) Then
        Begin
          LastReadIO := F;
          Result := True;
          Exit;
        End;
        L := F^.Line;
        If F^.IsStd Then F^.Mode := 0 Else IoClose(F);
        If InplaceOn Then InplaceFinish;
      End;
      If Not ArgvNext Then
      Begin
        F^.Line := L;
        Result := False;
        Exit;
      End;
      F^.Line := L;
    End;
  End;
  Result := IoReadRec(F, Sep, Slurp, Rec);
  If F <> Nil Then LastReadIO := F;
End;

Procedure DoReadLine(N : PNode; Ctx : LongInt);
Var F : PIO; Rec : AnsiString;
Begin
  If N^.A = Nil Then F := GvIO(GvArgvFH)
  Else F := NodeIO(N^.A, False);
  If (F = Nil) And (N^.S = 'ARGV') Then F := GvIO(GvArgvFH);
  If (F <> Nil) And (F = GvArgvFH^.Io) And (F^.Mode = 0) And Not ArgvStarted Then
    If Not ArgvNext Then
    Begin
      If Ctx = cxScalar Then Push(UndefV);
      Exit;
    End;
  If F = Nil Then
  Begin
    If Ctx = cxScalar Then Push(UndefV);
    Exit;
  End;
  If Ctx = cxList Then
  Begin
    While ReadRecord(F, Rec) Do Push(MkStr(Rec));
  End
  Else
  Begin
    If ReadRecord(F, Rec) Then Push(MkStr(Rec)) Else Push(UndefV);
  End;
End;

{ ---- glob ---- }

Function WildMatch(Const Pat, S : AnsiString; PI, SI : LongInt; NoCase : Boolean) : Boolean;
Var C : Char; K : LongInt; Neg, Hit : Boolean; A, B : Char;
Begin
  While PI <= Length(Pat) Do
  Begin
    C := Pat[PI];
    If C = '*' Then
    Begin
      While (PI <= Length(Pat)) And (Pat[PI] = '*') Do Inc(PI);
      If PI > Length(Pat) Then Begin Result := True; Exit; End;
      For K := SI To Length(S) + 1 Do
        If WildMatch(Pat, S, PI, K, NoCase) Then Begin Result := True; Exit; End;
      Result := False;
      Exit;
    End;
    If SI > Length(S) Then Begin Result := False; Exit; End;
    If C = '?' Then
    Begin
      Inc(PI); Inc(SI);
      Continue;
    End;
    If C = '[' Then
    Begin
      Inc(PI);
      Neg := (PI <= Length(Pat)) And ((Pat[PI] = '!') Or (Pat[PI] = '^'));
      If Neg Then Inc(PI);
      Hit := False;
      While (PI <= Length(Pat)) And (Pat[PI] <> ']') Do
      Begin
        A := Pat[PI];
        B := A;
        If (PI + 2 <= Length(Pat)) And (Pat[PI + 1] = '-') And (Pat[PI + 2] <> ']') Then
        Begin
          B := Pat[PI + 2];
          Inc(PI, 2);
        End;
        If NoCase Then
        Begin
          If (UpperCh(S[SI]) >= UpperCh(A)) And (UpperCh(S[SI]) <= UpperCh(B)) Then Hit := True;
        End
        Else If (S[SI] >= A) And (S[SI] <= B) Then Hit := True;
        Inc(PI);
      End;
      Inc(PI);
      If Hit = Neg Then Begin Result := False; Exit; End;
      Inc(SI);
      Continue;
    End;
    If C = '\' Then
    Begin
      Inc(PI);
      If PI <= Length(Pat) Then C := Pat[PI];
    End;
    If NoCase Then
    Begin
      If UpperCh(C) <> UpperCh(S[SI]) Then Begin Result := False; Exit; End;
    End
    Else If C <> S[SI] Then Begin Result := False; Exit; End;
    Inc(PI); Inc(SI);
  End;
  Result := SI > Length(S);
End;

Procedure SortStrs(Var A : TStrArr; N : LongInt);
Var I, J : LongInt; T : AnsiString;
Begin
  For I := 1 To N - 1 Do
  Begin
    T := A[I];
    J := I - 1;
    While (J >= 0) And (StrCmp(A[J], T) > 0) Do
    Begin
      A[J + 1] := A[J];
      Dec(J);
    End;
    A[J + 1] := T;
  End;
End;

{ developpe les accolades : a{b,c}d -> abd acd }
Procedure BraceExpand(Const P : AnsiString; Var Out : TStrArr; Var N : LongInt);
Var K, D, St, E : LongInt; Pre, Post, Alt : AnsiString; Parts : TStrArr; NP, J : LongInt;
Begin
  St := 0;
  For K := 1 To Length(P) Do
    If P[K] = '{' Then Begin St := K; Break; End;
  If St = 0 Then
  Begin
    If N >= Length(Out) Then SetLength(Out, N * 2 + 8);
    Out[N] := P;
    Inc(N);
    Exit;
  End;
  D := 0; E := 0;
  For K := St To Length(P) Do
  Begin
    If P[K] = '{' Then Inc(D)
    Else If P[K] = '}' Then
    Begin
      Dec(D);
      If D = 0 Then Begin E := K; Break; End;
    End;
  End;
  If E = 0 Then
  Begin
    If N >= Length(Out) Then SetLength(Out, N * 2 + 8);
    Out[N] := P;
    Inc(N);
    Exit;
  End;
  Pre := Copy(P, 1, St - 1);
  Post := Copy(P, E + 1, MaxLongInt);
  NP := 0;
  D := 0;
  Alt := '';
  For K := St + 1 To E - 1 Do
  Begin
    If (P[K] = ',') And (D = 0) Then
    Begin
      SetLength(Parts, NP + 1);
      Parts[NP] := Alt;
      Inc(NP);
      Alt := '';
      Continue;
    End;
    If P[K] = '{' Then Inc(D) Else If P[K] = '}' Then Dec(D);
    Alt := Alt + P[K];
  End;
  SetLength(Parts, NP + 1);
  Parts[NP] := Alt;
  Inc(NP);
  For J := 0 To NP - 1 Do BraceExpand(Pre + Parts[J] + Post, Out, N);
End;

Function HasWild(Const S : AnsiString) : Boolean;
Begin
  Result := (Pos('*', S) > 0) Or (Pos('?', S) > 0) Or (Pos('[', S) > 0);
End;

Procedure GlobOne(Const Pat : AnsiString; Var Res : TStrArr; Var NR : LongInt);
Var Dir, Base, Pre : AnsiString; K, P, I, NM : LongInt; Names : TStrArr; Kinds : TIntArr; M : TStrArr;
    Dirs : TStrArr; ND, J : LongInt;
Begin
  If Not HasWild(Pat) Then
  Begin
    If NR >= Length(Res) Then SetLength(Res, NR * 2 + 8);
    Res[NR] := Pat;
    Inc(NR);
    Exit;
  End;
  P := 0;
  For K := Length(Pat) DownTo 1 Do
    If Pat[K] In ['/', '\'] Then Begin P := K; Break; End;
  If (P = 0) And (Length(Pat) >= 2) And (Pat[2] = ':') Then P := 2;
  If P > 0 Then
  Begin
    Pre := Copy(Pat, 1, P);
    Base := Copy(Pat, P + 1, MaxLongInt);
    Dir := Pre;
    If HasWild(Copy(Pre, 1, Length(Pre) - 1)) Then
    Begin
      { joker dans le repertoire : developper d'abord le repertoire }
      ND := 0;
      SetLength(Dirs, 0);
      GlobOne(Copy(Pre, 1, Length(Pre) - 1), Dirs, ND);
      For J := 0 To ND - 1 Do
        If DirExists(Dirs[J]) Then GlobOne(Dirs[J] + Pre[Length(Pre)] + Base, Res, NR);
      Exit;
    End;
  End
  Else
  Begin
    Pre := '';
    Base := Pat;
    Dir := '.';
  End;
  If Not ListDir(Dir, Names, Kinds) Then Exit;
  NM := 0;
  SetLength(M, Length(Names));
  For I := 0 To High(Names) Do
  Begin
    If (Names[I] <> '') And (Names[I][1] = '.') And Not ((Base <> '') And (Base[1] = '.')) Then Continue;
    If WildMatch(Base, Names[I], 1, 1, IS_OS2) Then
    Begin
      M[NM] := Pre + Names[I];
      Inc(NM);
    End;
  End;
  SortStrs(M, NM);
  For I := 0 To NM - 1 Do
  Begin
    If NR >= Length(Res) Then SetLength(Res, NR * 2 + 8);
    Res[NR] := M[I];
    Inc(NR);
  End;
End;

Function GlobList(Const Pat : AnsiString; Var Res : TStrArr) : LongInt;
Var Words, Exp : TStrArr; NW, NE, K, J, P : LongInt; W : AnsiString; Q : Char;
Begin
  Result := 0;
  SetLength(Res, 0);
  NW := 0;
  K := 1;
  While K <= Length(Pat) Do
  Begin
    While (K <= Length(Pat)) And (Pat[K] In [' ', #9, #10]) Do Inc(K);
    If K > Length(Pat) Then Break;
    W := '';
    If Pat[K] In ['"', ''''] Then
    Begin
      Q := Pat[K];
      Inc(K);
      While (K <= Length(Pat)) And (Pat[K] <> Q) Do Begin W := W + Pat[K]; Inc(K); End;
      Inc(K);
    End
    Else
      While (K <= Length(Pat)) And Not (Pat[K] In [' ', #9, #10]) Do Begin W := W + Pat[K]; Inc(K); End;
    SetLength(Words, NW + 1);
    Words[NW] := W;
    Inc(NW);
  End;
  For K := 0 To NW - 1 Do
  Begin
    NE := 0;
    SetLength(Exp, 0);
    W := Words[K];
    If StartsWith(W, '~') Then
    Begin
      P := Pos('/', W);
      If P = 0 Then P := Length(W) + 1;
      If IS_OS2 Then W := GetEnvVar('HOME') + Copy(W, P, MaxLongInt)
      Else W := GetEnvVar('HOME') + Copy(W, P, MaxLongInt);
    End;
    BraceExpand(W, Exp, NE);
    For J := 0 To NE - 1 Do GlobOne(Exp[J], Res, Result);
  End;
End;

Procedure DoGlobPat(N : PNode; Ctx : LongInt);
Var Res : TStrArr; NR, K, P, Q : LongInt; Pat, Rest : AnsiString;
Begin
  If Ctx = cxList Then
  Begin
    Pat := ValStr(EvalS(N^.B));
    NR := GlobList(Pat, Res);
    For K := 0 To NR - 1 Do Push(MkStr(Res[K]));
    Exit;
  End;
  { contexte scalaire : iteration, etat dans le noeud }
  If N^.J = 0 Then
  Begin
    Pat := ValStr(EvalS(N^.B));
    NR := GlobList(Pat, Res);
    Rest := '';
    For K := 0 To NR - 1 Do Rest := Rest + Res[K] + #0;
    N^.CacheS := Rest;
    N^.J := 1;
  End;
  If N^.CacheS = '' Then
  Begin
    N^.J := 0;
    Push(UndefV);
    Exit;
  End;
  P := Pos(#0, N^.CacheS);
  Push(MkStr(Copy(N^.CacheS, 1, P - 1)));
  N^.CacheS := Copy(N^.CacheS, P + 1, MaxLongInt);
  If Q = 0 Then ;
End;

{ ---- commandes externes ---- }

Procedure SyncEnv;
Var H : PHV; K : LongInt; Names : TStrArr;
Begin
  If (GvEnv = Nil) Or (GvEnv^.Hv = Nil) Then Exit;
  H := GvEnv^.Hv;
  Names := EnvNames;
  For K := 0 To High(Names) Do
    If HvFind(H, Names[K]) < 0 Then SetEnvVar(Names[K], '');
  For K := 0 To H^.Used - 1 Do
    If H^.Vals[K] <> Nil Then SetEnvVar(H^.Keys[K], SvStr(H^.Vals[K]));
End;

Procedure EnvChanged(Const Key : AnsiString; S : PSV);
Begin
End;

{ commande d'une ligne : resultat sur la sortie dans un fichier temporaire }
Function RunCapture(Const Cmd : AnsiString; Var Output : AnsiString) : LongInt;
Var Tmp : AnsiString;
Begin
  FlushAll;
  SyncEnv;
  Tmp := TempName('.OUT');
  Result := ShellRun(Cmd, Tmp, '');
  Output := '';
  FileRead(Tmp, Output);
  RemoveFile(Tmp);
  If IS_OS2 And ShellInternal And (Length(Output) >= 2) And
     (Copy(Output, Length(Output) - 1, 2) = #13#10) Then SetLength(Output, Length(Output) - 2);
  If IS_OS2 And (Pos(#13, Output) > 0) Then Output := ReplaceAll(Output, #13#10, #10);
  SetChildStatus(Result);
End;

Procedure DoBacktick(N : PNode; Ctx : LongInt);
Var Cmd, Out : AnsiString; P, Q : LongInt;
Begin
  Cmd := ValStr(EvalS(N^.A));
  RunCapture(Cmd, Out);
  If Ctx = cxList Then
  Begin
    P := 1;
    While P <= Length(Out) Do
    Begin
      Q := PosFrom(#10, Out, P);
      If Q = 0 Then
      Begin
        Push(MkStr(Copy(Out, P, MaxLongInt)));
        Break;
      End;
      Push(MkStr(Copy(Out, P, Q - P + 1)));
      P := Q + 1;
    End;
  End
  Else Push(MkStr(Out));
End;

{ ---- tests de fichiers ---- }

Var
  LastStat : TStatInfo;
  LastStatOk : Boolean;

Function DoFileTest(N : PNode) : TValue;
Var Op : Char; V : TValue; Path, Ext : AnsiString; St : TStatInfo; Ok : Boolean; F : PIO; Data : AnsiString;
    K, Bin : LongInt;
Begin
  Op := N^.S[1];
  F := Nil;
  If (N^.A^.Op = opGlob) And (PGV(N^.A^.Cache)^.Name = 'main::_') Then
  Begin
    St := LastStat;
    Ok := LastStatOk;
    Path := '';
  End
  Else
  Begin
    If N^.A^.Op = opGlob Then
    Begin
      F := PGV(N^.A^.Cache)^.Io;
      Path := '';
    End
    Else
    Begin
      V := Deref(EvalS(N^.A));
      If (V.K = vkGlob) Or ((V.K = vkRef) And (PObj(V.P)^.Kind = okGV)) Then F := ValIO(V, False)
      Else Path := ValStr(V);
    End;
    If F <> Nil Then
    Begin
      If Op = 't' Then
      Begin
        Result := MkBool(F^.IsTTY);
        Exit;
      End;
      Path := F^.Path;
      If (Path = '') And F^.IsStd Then
      Begin
        Result := MkBool(Op In ['e', 'r', 'w']);
        Exit;
      End;
    End;
    If Op = 't' Then
    Begin
      Result := MkBool(DetectTTY(0));
      Exit;
    End;
    Ok := (Path <> '') And OsStat(Path, St);
    LastStat := St;
    LastStatOk := Ok;
  End;
  If Not Ok Then
  Begin
    If OsErrNo = 0 Then OsErrNo := 2;
    Result := UndefV;
    Exit;
  End;
  Case Op Of
    'e' : Result := MkInt(1);
    'f' : Result := MkBool(Not St.IsDir);
    'd' : Result := MkBool(St.IsDir);
    's' : If St.Size > 0 Then Result := MkInt(St.Size) Else Result := MkBool(False);
    'z' : Result := MkBool(St.Size = 0);
    'r', 'R' : Result := MkInt(1);
    'w', 'W' : Result := MkBool(Not St.ReadOnly);
    'x', 'X' :
      Begin
        If IS_OS2 Then
        Begin
          Ext := UpperS(Copy(Path, LastDelimDot(Path), MaxLongInt));
          Result := MkBool(St.IsDir Or (Ext = '.EXE') Or (Ext = '.COM') Or (Ext = '.CMD') Or (Ext = '.BAT'));
        End
        Else Result := MkBool(St.Exec);
      End;
    'o', 'O' : Result := MkInt(1);
    'l', 'p', 'S', 'b', 'c', 'u', 'g', 'k' : Result := MkBool(False);
    'M' : Result := MkNum((StartTime - St.MTime) / 86400.0);
    'A' : Result := MkNum((StartTime - St.ATime) / 86400.0);
    'C' : Result := MkNum((StartTime - St.CTime) / 86400.0);
    'T', 'B' :
      Begin
        If St.IsDir Then Begin Result := MkBool(False); Exit; End;
        Data := '';
        FileRead(Path, Data);
        Data := Copy(Data, 1, 512);
        Bin := 0;
        For K := 1 To Length(Data) Do
          If (Data[K] = #0) Or ((Ord(Data[K]) < 32) And Not (Data[K] In [#9, #10, #13, #12, #27, #8])) Then Inc(Bin);
        If Data = '' Then Result := MkInt(1)
        Else If Op = 'T' Then Result := MkBool(Bin * 10 < Length(Data))
        Else Result := MkBool(Bin * 10 >= Length(Data));
      End;
  Else
    Result := UndefV;
  End;
End;


{ ==================================================================== }
{ Partie 8b - sprintf, pack, tri, ouverture des fichiers               }
{ ==================================================================== }

Function Utf8Chr(V : LongInt) : AnsiString;
Begin
  If V < 0 Then V := $FFFD;
  If V < 256 Then Result := Chr(V)
  Else If V < $800 Then Result := Chr($C0 Or (V Shr 6)) + Chr($80 Or (V And $3F))
  Else If V < $10000 Then Result := Chr($E0 Or (V Shr 12)) + Chr($80 Or ((V Shr 6) And $3F)) + Chr($80 Or (V And $3F))
  Else Result := Chr($F0 Or (V Shr 18)) + Chr($80 Or ((V Shr 12) And $3F)) + Chr($80 Or ((V Shr 6) And $3F)) + Chr($80 Or (V And $3F));
End;

Function UIntToBase(Q : QWord; Base : LongInt; Upper : Boolean) : AnsiString;
Const D1 = '0123456789abcdef'; D2 = '0123456789ABCDEF';
Begin
  If Q = 0 Then Begin Result := '0'; Exit; End;
  Result := '';
  While Q > 0 Do
  Begin
    If Upper Then Result := D2[(Q Mod QWord(Base)) + 1] + Result
    Else Result := D1[(Q Mod QWord(Base)) + 1] + Result;
    Q := Q Div QWord(Base);
  End;
End;

Function PerlSprintf(Const Fmt : AnsiString; Base, Cnt : LongInt) : AnsiString;
Var K, ArgI, Width, Prec, Idx, J : LongInt; C : Char; Minus, Plus, Space, Zero, Alt, HasPrec, Vec, Neg : Boolean;
    V : TValue; S, Pfx, Num : AnsiString; B : TSBuf; I : Int64; D : Double; Q : QWord; IsI : Boolean;

  Function NextArg : TValue;
  Begin
    If ArgI < Cnt Then
    Begin
      Result := Deref(Stk[Base + ArgI]);
      Inc(ArgI);
    End
    Else Result := UndefV;
  End;

  Function ArgAt(N : LongInt) : TValue;
  Begin
    If (N >= 1) And (N <= Cnt) Then Result := Deref(Stk[Base + N - 1]) Else Result := UndefV;
  End;

  Function ReadNum : LongInt;
  Begin
    Result := 0;
    While (K <= Length(Fmt)) And (Fmt[K] In ['0'..'9']) Do
    Begin
      Result := Result * 10 + Ord(Fmt[K]) - 48;
      Inc(K);
    End;
  End;

  Function Pad(Const Body, Prefix : AnsiString; IsNum : Boolean) : AnsiString;
  Var L : LongInt;
  Begin
    L := Length(Body) + Length(Prefix);
    If L >= Width Then Result := Prefix + Body
    Else If Minus Then Result := Prefix + Body + RepStr(' ', Width - L)
    Else If Zero And (Not HasPrec Or Not IsNum) Then Result := Prefix + RepStr('0', Width - L) + Body
    Else Result := RepStr(' ', Width - L) + Prefix + Body;
  End;

Begin
  SBInit(B);
  ArgI := 0;
  K := 1;
  While K <= Length(Fmt) Do
  Begin
    C := Fmt[K];
    If C <> '%' Then
    Begin
      J := K;
      While (K <= Length(Fmt)) And (Fmt[K] <> '%') Do Inc(K);
      SBAdd(B, Copy(Fmt, J, K - J));
      Continue;
    End;
    J := K;
    Inc(K);
    If K > Length(Fmt) Then Begin SBAddC(B, '%'); Break; End;
    If Fmt[K] = '%' Then Begin SBAddC(B, '%'); Inc(K); Continue; End;
    { index explicite }
    Idx := 0;
    If Fmt[K] In ['1'..'9'] Then
    Begin
      Idx := K;
      Width := ReadNum;
      If (K <= Length(Fmt)) And (Fmt[K] = '$') Then
      Begin
        Inc(K);
        Idx := Width;
      End
      Else
      Begin
        K := Idx;
        Idx := 0;
      End;
    End;
    Minus := False; Plus := False; Space := False; Zero := False; Alt := False; Vec := False;
    While (K <= Length(Fmt)) And (Fmt[K] In ['-', '+', ' ', '0', '#']) Do
    Begin
      Case Fmt[K] Of
        '-' : Minus := True;
        '+' : Plus := True;
        ' ' : Space := True;
        '0' : Zero := True;
        '#' : Alt := True;
      End;
      Inc(K);
    End;
    If (K <= Length(Fmt)) And (Fmt[K] = 'v') Then Begin Vec := True; Inc(K); End;
    Width := 0;
    If (K <= Length(Fmt)) And (Fmt[K] = '*') Then
    Begin
      Inc(K);
      Width := ValInt(NextArg);
      If Width < 0 Then Begin Minus := True; Width := -Width; End;
    End
    Else Width := ReadNum;
    HasPrec := False;
    Prec := 0;
    If (K <= Length(Fmt)) And (Fmt[K] = '.') Then
    Begin
      Inc(K);
      HasPrec := True;
      If (K <= Length(Fmt)) And (Fmt[K] = '*') Then
      Begin
        Inc(K);
        Prec := ValInt(NextArg);
        If Prec < 0 Then HasPrec := False;
      End
      Else Prec := ReadNum;
    End;
    While (K <= Length(Fmt)) And (Fmt[K] In ['h', 'l', 'q', 'L', 'V', 'j', 'z', 't']) Do Inc(K);
    If K > Length(Fmt) Then
    Begin
      SBAdd(B, Copy(Fmt, J, MaxLongInt));
      Break;
    End;
    C := Fmt[K];
    Inc(K);
    If Idx > 0 Then V := ArgAt(Idx)
    Else If C In ['c', 's', 'd', 'i', 'u', 'o', 'x', 'X', 'e', 'E', 'f', 'F', 'g', 'G', 'b', 'B', 'D', 'U', 'O', 'a', 'A'] Then V := NextArg;
    If Vec And (C In ['d', 'i', 'u', 'x', 'X', 'o', 'b', 'B']) Then
    Begin
      S := ValStr(V);
      { $^V vaut la chaine "v5.38.2" : on la traite comme la v-chaine }
      If (Length(S) > 1) And (S[1] = 'v') And (S[2] In ['0'..'9']) Then
      Begin
        Num := '';
        Idx := 0;
        For J := 2 To Length(S) + 1 Do
          If (J > Length(S)) Or (S[J] = '.') Then
          Begin
            Num := Num + Chr(Idx And 255);
            Idx := 0;
          End
          Else If S[J] In ['0'..'9'] Then Idx := Idx * 10 + Ord(S[J]) - 48;
        S := Num;
      End;
      Num := '';
      For J := 1 To Length(S) Do
      Begin
        If J > 1 Then Num := Num + '.';
        Case C Of
          'x' : Num := Num + UIntToBase(Ord(S[J]), 16, False);
          'X' : Num := Num + UIntToBase(Ord(S[J]), 16, True);
          'o' : Num := Num + UIntToBase(Ord(S[J]), 8, False);
          'b', 'B' : Num := Num + UIntToBase(Ord(S[J]), 2, False);
        Else
          Num := Num + IntToStr(Ord(S[J]));
        End;
      End;
      SBAdd(B, Pad(Num, '', False));
      Continue;
    End;
    Case C Of
      '%' : SBAdd(B, Pad('%', '', False));
      'c' :
        Begin
          SBAdd(B, Pad(Utf8Chr(ValInt(V)), '', False));
        End;
      's' :
        Begin
          S := ValStr(V);
          If HasPrec And (Prec < Length(S)) Then S := Copy(S, 1, Prec);
          SBAdd(B, Pad(S, '', False));
        End;
      'd', 'i', 'D' :
        Begin
          IsI := NumOf(V, I, D);
          If Not IsI Then
          Begin
            If D <> D Then Begin SBAdd(B, Pad('-1', '', True)); Continue; End;
            If (D < 9.2233720368547758E18) And (D > -9.2233720368547758E18) Then
            Begin
              I := Trunc(D);
              IsI := True;
            End;
          End;
          If IsI Then
          Begin
            Neg := I < 0;
            If Neg Then
            Begin
              If I = Low(Int64) Then Num := '9223372036854775808' Else Num := IntToStr(-I);
            End
            Else Num := IntToStr(I);
          End
          Else
          Begin
            Neg := D < 0;
            Num := FmtF(Abs(D), 0, False);
          End;
          If HasPrec Then
          Begin
            If (Prec = 0) And (Num = '0') Then Num := '';
            While Length(Num) < Prec Do Num := '0' + Num;
          End;
          If Neg Then Pfx := '-' Else If Plus Then Pfx := '+' Else If Space Then Pfx := ' ' Else Pfx := '';
          SBAdd(B, Pad(Num, Pfx, True));
        End;
      'u', 'U' :
        Begin
          Q := ValUInt(V);
          Num := UIntToStr(Q);
          If HasPrec Then While Length(Num) < Prec Do Num := '0' + Num;
          SBAdd(B, Pad(Num, '', True));
        End;
      'o', 'O', 'x', 'X', 'b', 'B' :
        Begin
          Q := ValUInt(V);
          Pfx := '';
          Case C Of
            'o', 'O' : Begin Num := UIntToBase(Q, 8, False); If Alt And (Num[1] <> '0') Then Num := '0' + Num; End;
            'x' : Begin Num := UIntToBase(Q, 16, False); If Alt And (Q <> 0) Then Pfx := '0x'; End;
            'X' : Begin Num := UIntToBase(Q, 16, True); If Alt And (Q <> 0) Then Pfx := '0X'; End;
            'b' : Begin Num := UIntToBase(Q, 2, False); If Alt And (Q <> 0) Then Pfx := '0b'; End;
          Else
            Begin Num := UIntToBase(Q, 2, False); If Alt And (Q <> 0) Then Pfx := '0B'; End;
          End;
          If HasPrec Then
          Begin
            If (Prec = 0) And (Q = 0) Then Num := '';
            While Length(Num) < Prec Do Num := '0' + Num;
          End;
          SBAdd(B, Pad(Num, Pfx, True));
        End;
      'e', 'E', 'f', 'F', 'g', 'G', 'a', 'A' :
        Begin
          D := ValNum(V);
          If Not HasPrec Then Prec := 6;
          Neg := (D < 0) Or ((D = 0) And (1 / D < 0) And False);
          If D <> D Then Begin Num := 'NaN'; Neg := False; End
          Else If IsInf(D) Then Num := 'Inf'
          Else
            Case C Of
              'e' : Num := FmtE(Abs(D), Prec, False, Alt);
              'E' : Num := FmtE(Abs(D), Prec, True, Alt);
              'f', 'F' : Num := FmtF(Abs(D), Prec, Alt);
              'g' : Num := FmtG(Abs(D), Prec, False, Alt);
              'G' : Num := FmtG(Abs(D), Prec, True, Alt);
            Else
              Num := FmtE(Abs(D), Prec, False, Alt);
            End;
          If Neg Then Pfx := '-' Else If Plus Then Pfx := '+' Else If Space Then Pfx := ' ' Else Pfx := '';
          If (Num = 'Inf') Or (Num = 'NaN') Then
          Begin
            Zero := False;
            SBAdd(B, Pad(Num, Pfx, False));
          End
          Else SBAdd(B, Pad(Num, Pfx, False));
        End;
      'n' : ;
    Else
      SBAdd(B, Copy(Fmt, J, K - J));
    End;
  End;
  Result := SBText(B);
End;

{ ---- pack / unpack ---- }

Function PackInt(V : QWord; N : LongInt; Big : Boolean) : AnsiString;
Var K : LongInt;
Begin
  SetLength(Result, N);
  For K := 0 To N - 1 Do
    If Big Then Result[N - K] := Chr((V Shr (8 * K)) And 255)
    Else Result[K + 1] := Chr((V Shr (8 * K)) And 255);
End;

Function UnpackInt(Const S : AnsiString; P, N : LongInt; Big : Boolean) : QWord;
Var K : LongInt;
Begin
  Result := 0;
  For K := 0 To N - 1 Do
    If Big Then Result := (Result Shl 8) Or Ord(S[P + K])
    Else Result := Result Or (QWord(Ord(S[P + K])) Shl (8 * K));
End;

Function DblBits(D : Double) : QWord;
Begin
  Move(D, Result, 8);
End;

Function BitsDbl(Q : QWord) : Double;
Begin
  Move(Q, Result, 8);
End;

Function SglBits(D : Double) : LongWord;
Var F : Single;
Begin
  F := D;
  Move(F, Result, 4);
End;

Function BitsSgl(Q : LongWord) : Double;
Var F : Single;
Begin
  Move(Q, F, 4);
  Result := F;
End;

Function DoPack(Base, Cnt : LongInt) : AnsiString;
Var Tpl, S, T : AnsiString; K, ArgI, N, J, Sz : LongInt; C, Md : Char; Star, Big, Little : Boolean; B : TSBuf;
    V : TValue; Q : QWord; W : LongInt;

  Function NextV : TValue;
  Begin
    If ArgI < Cnt Then
    Begin
      Result := Deref(Stk[Base + ArgI]);
      Inc(ArgI);
    End
    Else Result := UndefV;
  End;

Begin
  Tpl := ValStr(Stk[Base]);
  ArgI := 1;
  SBInit(B);
  K := 1;
  While K <= Length(Tpl) Do
  Begin
    C := Tpl[K];
    Inc(K);
    If C In [' ', #9, #10, #13] Then Continue;
    If C = '#' Then
    Begin
      While (K <= Length(Tpl)) And (Tpl[K] <> #10) Do Inc(K);
      Continue;
    End;
    Big := False; Little := False;
    While (K <= Length(Tpl)) And (Tpl[K] In ['<', '>', '!']) Do
    Begin
      If Tpl[K] = '>' Then Big := True Else If Tpl[K] = '<' Then Little := True;
      Inc(K);
    End;
    Star := False;
    N := 1;
    If (K <= Length(Tpl)) And (Tpl[K] = '*') Then Begin Star := True; Inc(K); End
    Else If (K <= Length(Tpl)) And (Tpl[K] In ['0'..'9']) Then
    Begin
      N := 0;
      While (K <= Length(Tpl)) And (Tpl[K] In ['0'..'9']) Do Begin N := N * 10 + Ord(Tpl[K]) - 48; Inc(K); End;
    End
    Else If (K <= Length(Tpl)) And (Tpl[K] = '[') Then
    Begin
      Inc(K);
      N := 0;
      While (K <= Length(Tpl)) And (Tpl[K] In ['0'..'9']) Do Begin N := N * 10 + Ord(Tpl[K]) - 48; Inc(K); End;
      If (K <= Length(Tpl)) And (Tpl[K] = ']') Then Inc(K);
    End;
    { n/a* : longueur puis donnees }
    If (K <= Length(Tpl)) And (Tpl[K] = '/') Then
    Begin
      Inc(K);
      Md := Tpl[K];
      Inc(K);
      If (K <= Length(Tpl)) And (Tpl[K] = '*') Then Inc(K);
      V := NextV;
      S := ValStr(V);
      Case C Of
        'n' : SBAdd(B, PackInt(Length(S), 2, True));
        'N' : SBAdd(B, PackInt(Length(S), 4, True));
        'v' : SBAdd(B, PackInt(Length(S), 2, False));
        'V' : SBAdd(B, PackInt(Length(S), 4, False));
        'C' : SBAddC(B, Chr(Length(S) And 255));
        'w' : SBAdd(B, Chr(Length(S) And 127));
      Else
        SBAdd(B, IntToStr(Length(S)) + #0);
      End;
      SBAdd(B, S);
      If Md = 'Z' Then SBAddC(B, #0);
      Continue;
    End;
    Case C Of
      'a', 'A', 'Z' :
        Begin
          S := ValStr(NextV);
          If Star Then
          Begin
            N := Length(S);
            If C = 'Z' Then Inc(N);
          End;
          T := Copy(S, 1, N);
          If C = 'Z' Then
          Begin
            If Length(T) >= N Then T := Copy(T, 1, N - 1);
          End;
          While Length(T) < N Do If C = 'A' Then T := T + ' ' Else T := T + #0;
          SBAdd(B, T);
        End;
      'b', 'B' :
        Begin
          S := ValStr(NextV);
          If Star Then N := Length(S);
          W := 0;
          T := '';
          For J := 0 To N - 1 Do
          Begin
            If (J < Length(S)) And Odd(Ord(S[J + 1])) Then
            Begin
              If C = 'b' Then W := W Or (1 Shl (J Mod 8)) Else W := W Or (128 Shr (J Mod 8));
            End;
            If (J Mod 8 = 7) Or (J = N - 1) Then
            Begin
              T := T + Chr(W);
              W := 0;
            End;
          End;
          SBAdd(B, T);
        End;
      'h', 'H' :
        Begin
          S := ValStr(NextV);
          If Star Then N := Length(S);
          T := '';
          J := 0;
          While J < N Do
          Begin
            W := 0;
            If J < Length(S) Then W := HexDig(S[J + 1]) And 15;
            Sz := 0;
            If J + 1 < N Then If J + 1 < Length(S) Then Sz := HexDig(S[J + 2]) And 15;
            If C = 'H' Then T := T + Chr((W Shl 4) Or Sz) Else T := T + Chr((Sz Shl 4) Or W);
            Inc(J, 2);
          End;
          SBAdd(B, T);
        End;
      'c', 'C', 'W', 'U' :
        Begin
          If Star Then N := Cnt - ArgI;
          For J := 1 To N Do
          Begin
            W := ValInt(NextV);
            If C = 'U' Then SBAdd(B, Utf8Chr(W))
            Else If (C = 'W') And (W > 255) Then SBAdd(B, Utf8Chr(W))
            Else SBAddC(B, Chr(W And 255));
          End;
        End;
      's', 'S', 'l', 'L', 'q', 'Q', 'j', 'J', 'i', 'I', 'n', 'N', 'v', 'V' :
        Begin
          If Star Then N := Cnt - ArgI;
          Case C Of
            's', 'S', 'n', 'v' : Sz := 2;
            'l', 'L', 'N', 'V', 'i', 'I' : Sz := 4;
          Else
            Sz := 8;
          End;
          For J := 1 To N Do
          Begin
            V := NextV;
            If C In ['s', 'l', 'q', 'j', 'i'] Then Q := QWord(ValInt(V)) Else Q := ValUInt(V);
            If C In ['n', 'N'] Then SBAdd(B, PackInt(Q, Sz, True))
            Else If C In ['v', 'V'] Then SBAdd(B, PackInt(Q, Sz, False))
            Else SBAdd(B, PackInt(Q, Sz, Big));
          End;
        End;
      'f', 'F', 'd', 'D' :
        Begin
          If Star Then N := Cnt - ArgI;
          For J := 1 To N Do
          Begin
            V := NextV;
            If C = 'f' Then SBAdd(B, PackInt(SglBits(ValNum(V)), 4, Big))
            Else SBAdd(B, PackInt(DblBits(ValNum(V)), 8, Big));
          End;
        End;
      'w' :
        Begin
          If Star Then N := Cnt - ArgI;
          For J := 1 To N Do
          Begin
            Q := ValUInt(NextV);
            T := Chr(Q And 127);
            Q := Q Shr 7;
            While Q > 0 Do
            Begin
              T := Chr((Q And 127) Or 128) + T;
              Q := Q Shr 7;
            End;
            SBAdd(B, T);
          End;
        End;
      'x' :
        If Star Then Else SBAdd(B, RepStr(#0, N));
      'X' :
        Begin
          S := SBText(B);
          If N > Length(S) Then N := Length(S);
          SetLength(S, Length(S) - N);
          SBInit(B);
          SBAdd(B, S);
        End;
      '@' :
        Begin
          S := SBText(B);
          If Length(S) > N Then SetLength(S, N)
          Else S := S + RepStr(#0, N - Length(S));
          SBInit(B);
          SBAdd(B, S);
        End;
    Else
      DieStr('Invalid type ''' + C + ''' in pack');
    End;
  End;
  Result := SBText(B);
  If Little Then ;
End;

Procedure DoUnpack(Const Tpl0, S : AnsiString; Ctx : LongInt);
Var Tpl, T : AnsiString; K, P, N, J, Sz, W, Base : LongInt; C : Char; Star, Big : Boolean; Q : QWord;
    Cnt : Int64; HasLen : Boolean;
Begin
  Tpl := Tpl0;
  Base := SP;
  P := 1;
  K := 1;
  HasLen := False;
  Cnt := 0;
  While K <= Length(Tpl) Do
  Begin
    C := Tpl[K];
    Inc(K);
    If C In [' ', #9, #10, #13] Then Continue;
    If C = '#' Then
    Begin
      While (K <= Length(Tpl)) And (Tpl[K] <> #10) Do Inc(K);
      Continue;
    End;
    Big := False;
    While (K <= Length(Tpl)) And (Tpl[K] In ['<', '>', '!']) Do
    Begin
      If Tpl[K] = '>' Then Big := True;
      Inc(K);
    End;
    Star := False;
    N := 1;
    If HasLen Then
    Begin
      N := Cnt;
      HasLen := False;
      If (K <= Length(Tpl)) And (Tpl[K] = '*') Then Inc(K);
    End
    Else If (K <= Length(Tpl)) And (Tpl[K] = '*') Then Begin Star := True; Inc(K); End
    Else If (K <= Length(Tpl)) And (Tpl[K] In ['0'..'9']) Then
    Begin
      N := 0;
      While (K <= Length(Tpl)) And (Tpl[K] In ['0'..'9']) Do Begin N := N * 10 + Ord(Tpl[K]) - 48; Inc(K); End;
    End;
    Case C Of
      'a', 'A', 'Z' :
        Begin
          If Star Then N := Length(S) - P + 1;
          If N > Length(S) - P + 1 Then N := Length(S) - P + 1;
          If N < 0 Then N := 0;
          T := Copy(S, P, N);
          Inc(P, N);
          If C = 'A' Then
            While (T <> '') And (T[Length(T)] In [' ', #0, #10, #13, #9]) Do SetLength(T, Length(T) - 1)
          Else If C = 'Z' Then
          Begin
            J := Pos(#0, T);
            If J > 0 Then
            Begin
              If Star Then P := P - N + J;
              T := Copy(T, 1, J - 1);
            End;
          End;
          Push(MkStr(T));
        End;
      'b', 'B' :
        Begin
          If Star Then N := (Length(S) - P + 1) * 8;
          T := '';
          For J := 0 To N - 1 Do
          Begin
            If P + (J Div 8) > Length(S) Then Break;
            W := Ord(S[P + (J Div 8)]);
            If C = 'b' Then T := T + Chr(48 + ((W Shr (J Mod 8)) And 1))
            Else T := T + Chr(48 + ((W Shr (7 - (J Mod 8))) And 1));
          End;
          Inc(P, (N + 7) Div 8);
          Push(MkStr(T));
        End;
      'h', 'H' :
        Begin
          If Star Then N := (Length(S) - P + 1) * 2;
          T := '';
          For J := 0 To N - 1 Do
          Begin
            If P + (J Div 2) > Length(S) Then Break;
            W := Ord(S[P + (J Div 2)]);
            If C = 'H' Then
            Begin
              If J Mod 2 = 0 Then W := W Shr 4 Else W := W And 15;
            End
            Else
            Begin
              If J Mod 2 = 0 Then W := W And 15 Else W := W Shr 4;
            End;
            T := T + '0123456789abcdef'[W + 1];
          End;
          Inc(P, (N + 1) Div 2);
          Push(MkStr(T));
        End;
      'c', 'C', 'W', 'U' :
        Begin
          If Star Then N := MaxLongInt;
          J := 0;
          While (J < N) And (P <= Length(S)) Do
          Begin
            W := Ord(S[P]);
            Inc(P);
            If (C = 'U') And (W >= $C0) Then
            Begin
              If (W < $E0) And (P <= Length(S)) Then Begin W := ((W And $1F) Shl 6) Or (Ord(S[P]) And $3F); Inc(P); End
              Else If (W < $F0) And (P + 1 <= Length(S)) Then Begin W := ((W And $0F) Shl 12) Or ((Ord(S[P]) And $3F) Shl 6) Or (Ord(S[P + 1]) And $3F); Inc(P, 2); End
              Else If P + 2 <= Length(S) Then Begin W := ((W And 7) Shl 18) Or ((Ord(S[P]) And $3F) Shl 12) Or ((Ord(S[P + 1]) And $3F) Shl 6) Or (Ord(S[P + 2]) And $3F); Inc(P, 3); End;
            End;
            If (C = 'c') And (W > 127) Then W := W - 256;
            Push(MkInt(W));
            Inc(J);
          End;
        End;
      's', 'S', 'l', 'L', 'q', 'Q', 'j', 'J', 'i', 'I', 'n', 'N', 'v', 'V' :
        Begin
          Case C Of
            's', 'S', 'n', 'v' : Sz := 2;
            'l', 'L', 'N', 'V', 'i', 'I' : Sz := 4;
          Else
            Sz := 8;
          End;
          If Star Then N := MaxLongInt;
          J := 0;
          While (J < N) And (P + Sz - 1 <= Length(S)) Do
          Begin
            If C In ['n', 'N'] Then Q := UnpackInt(S, P, Sz, True)
            Else If C In ['v', 'V'] Then Q := UnpackInt(S, P, Sz, False)
            Else Q := UnpackInt(S, P, Sz, Big);
            Inc(P, Sz);
            If C In ['s', 'l', 'q', 'j', 'i'] Then
            Begin
              If (Sz < 8) And ((Q Shr (Sz * 8 - 1)) And 1 = 1) Then Push(MkInt(Int64(Q) - (Int64(1) Shl (Sz * 8))))
              Else Push(MkInt(Int64(Q)));
            End
            Else Push(MkUInt(Q));
            Inc(J);
          End;
        End;
      'f', 'F', 'd', 'D' :
        Begin
          If C = 'f' Then Sz := 4 Else Sz := 8;
          If Star Then N := MaxLongInt;
          J := 0;
          While (J < N) And (P + Sz - 1 <= Length(S)) Do
          Begin
            Q := UnpackInt(S, P, Sz, Big);
            Inc(P, Sz);
            If Sz = 4 Then Push(MkNum(BitsSgl(LongWord(Q)))) Else Push(MkNum(BitsDbl(Q)));
            Inc(J);
          End;
        End;
      'w' :
        Begin
          If Star Then N := MaxLongInt;
          J := 0;
          While (J < N) And (P <= Length(S)) Do
          Begin
            Q := 0;
            Repeat
              W := Ord(S[P]);
              Inc(P);
              Q := (Q Shl 7) Or QWord(W And 127);
            Until (W < 128) Or (P > Length(S));
            Push(MkUInt(Q));
            Inc(J);
          End;
        End;
      'x' : If Star Then P := Length(S) + 1 Else Inc(P, N);
      'X' : Begin Dec(P, N); If P < 1 Then P := 1; End;
      '@' : P := N + 1;
    Else
      DieStr('Invalid type ''' + C + ''' in unpack');
    End;
    { n/a* : la valeur lue donne la longueur suivante }
    If (K <= Length(Tpl)) And (Tpl[K] = '/') Then
    Begin
      Inc(K);
      Cnt := ValInt(Stk[SP - 1]);
      PopTo(SP - 1);
      HasLen := True;
    End;
  End;
  If Ctx <> cxList Then
  Begin
    If SP > Base Then
    Begin
      Stk[Base] := Stk[Base];
      PopTo(Base + 1);
    End
    Else Push(UndefV);
  End;
End;

{ ---- tri ---- }

Type
  TSortRec = Record
    V : TValue;
    S : PSV;
  End;
  TSortArr = Array Of TSortRec;

Var
  SortMode : LongInt;      { 0 chaines, 1 nombres croissants, 2 decroissants, 3 chaines decroissantes, 4 bloc, 5 sous-routine }
  SortBlock : PNode;
  SortCV : PCV;
  SortGA, SortGB : PGV;

Function SortCmp(Const X, Y : TSortRec) : LongInt;
Var U : Boolean; Base : LongInt; V : TValue; B : PNode;
Begin
  Case SortMode Of
    0 : Result := StrCmp(ValStr(X.V), ValStr(Y.V));
    3 : Result := StrCmp(ValStr(Y.V), ValStr(X.V));
    1 : Result := NumCmp(X.V, Y.V, U);
    2 : Result := NumCmp(Y.V, X.V, U);
  Else
    Begin
      SortGA^.Sv := X.S;
      SortGB^.Sv := Y.S;
      If SortMode = 5 Then
      Begin
        Base := SP;
        V := CallScalar(SortCV, Base);
      End
      Else
      Begin
        B := SortBlock;
        If (Length(B^.L) = 1) And Not (B^.L[0]^.Op In [opIf, opWhile, opForC, opForeach, opBareBlock, opReturn]) Then
          V := EvalS(B^.L[0])
        Else
        Begin
          If ExecFinal(B, cxScalar) = crNormal Then ;
          If RetCnt > 0 Then V := RetBuf[RetCnt - 1] Else V := UndefV;
          ClearRet;
        End;
      End;
      Result := ValInt(V);
    End;
  End;
End;

Procedure MergeSort(Var A, Tmp : TSortArr; Lo, Hi : LongInt);
Var Mid, I, J, K : LongInt;
Begin
  If Hi - Lo < 1 Then Exit;
  If Hi - Lo < 8 Then
  Begin
    { insertion }
    For I := Lo + 1 To Hi Do
    Begin
      Tmp[0] := A[I];
      J := I - 1;
      While (J >= Lo) And (SortCmp(A[J], Tmp[0]) > 0) Do
      Begin
        A[J + 1] := A[J];
        Dec(J);
      End;
      A[J + 1] := Tmp[0];
    End;
    Exit;
  End;
  Mid := (Lo + Hi) Div 2;
  MergeSort(A, Tmp, Lo, Mid);
  MergeSort(A, Tmp, Mid + 1, Hi);
  If SortCmp(A[Mid], A[Mid + 1]) <= 0 Then Exit;
  For K := Lo To Hi Do Tmp[K + 1] := A[K];
  I := Lo; J := Mid + 1; K := Lo;
  While (I <= Mid) And (J <= Hi) Do
  Begin
    If SortCmp(Tmp[J + 1], Tmp[I + 1]) < 0 Then
    Begin
      A[K] := Tmp[J + 1];
      Inc(J);
    End
    Else
    Begin
      A[K] := Tmp[I + 1];
      Inc(I);
    End;
    Inc(K);
  End;
  While I <= Mid Do Begin A[K] := Tmp[I + 1]; Inc(I); Inc(K); End;
  While J <= Hi Do Begin A[K] := Tmp[J + 1]; Inc(J); Inc(K); End;
End;

{ reconnait { $a <=> $b } et variantes }
Function SimpleSortMode(B : PNode; Const Pkg : AnsiString) : LongInt;
Var E : PNode; NA, NB : AnsiString;
Begin
  Result := 4;
  If (B = Nil) Or (Length(B^.L) <> 1) Then Exit;
  E := B^.L[0];
  If (E^.Op <> opBinop) Or Not ((E^.I = boNumCmp) Or (E^.I = boStrCmp)) Then Exit;
  If (E^.A^.Op <> opGvSv) Or (E^.B^.Op <> opGvSv) Then Exit;
  NA := E^.A^.S;
  NB := E^.B^.S;
  If (NA = Pkg + '::a') And (NB = Pkg + '::b') Then
  Begin
    If E^.I = boNumCmp Then Result := 1 Else Result := 0;
  End
  Else If (NA = Pkg + '::b') And (NB = Pkg + '::a') Then
  Begin
    If E^.I = boNumCmp Then Result := 2 Else Result := 3;
  End;
End;

Procedure DoSort(N : PNode; Ctx : LongInt);
Var Base, Cnt, K, Top0 : LongInt; A, Tmp : TSortArr; Pkg : AnsiString; SMode : LongInt; SBlock : PNode;
    SCV : PCV; SGA, SGB : PGV; V : TValue;
Begin
  Base := SP;
  For K := 0 To High(N^.L) Do EvalL(N^.L[K], False);
  Cnt := SP - Base;
  If Ctx <> cxList Then
  Begin
    PopTo(Base);
    Push(MkInt(Cnt));
    Exit;
  End;
  If Cnt < 2 Then Exit;
  Pkg := N^.S2;
  If Pkg = '' Then Pkg := 'main';
  { sauvegarde (tri imbrique) }
  SMode := SortMode; SBlock := SortBlock; SCV := SortCV; SGA := SortGA; SGB := SortGB;
  SortBlock := N^.A;
  SortCV := Nil;
  If N^.A <> Nil Then SortMode := SimpleSortMode(N^.A, Pkg)
  Else If N^.B <> Nil Then
  Begin
    V := EvalS(N^.B);
    If (V.K = vkRef) And (PObj(V.P)^.Kind = okCV) Then SortCV := PCV(V.P)
    Else SortCV := DerefCV(V, N);
    SortMode := 5;
    If SortCV^.Pkg <> '' Then Pkg := SortCV^.Pkg;
  End
  Else SortMode := 0;
  SortGA := SymGet(Pkg + '::a');
  SortGB := SymGet(Pkg + '::b');
  SetLength(A, Cnt);
  SetLength(Tmp, Cnt + 1);
  Top0 := SaveTop;
  If SortMode >= 4 Then
  Begin
    SavePush(1, SortGA, PObj(SortGA^.Sv), Nil, '', 0);
    SavePush(1, SortGB, PObj(SortGB^.Sv), Nil, '', 0);
  End;
  For K := 0 To Cnt - 1 Do
  Begin
    A[K].V := Deref(Stk[Base + K]);
    If SortMode >= 4 Then
    Begin
      A[K].S := SvNew(A[K].V);
      Stk[Base + K] := MkRef(A[K].S);
    End;
  End;
  MergeSort(A, Tmp, 0, Cnt - 1);
  For K := 0 To Cnt - 1 Do Stk[Base + K] := A[K].V;
  RestoreSaves(Top0);
  SortMode := SMode; SortBlock := SBlock; SortCV := SCV; SortGA := SGA; SortGB := SGB;
End;

{ map / grep }
Procedure DoMapGrep(N : PNode; Ctx : LongInt);
Var Base, Cnt, K, Top0, EndP, J, NRes : LongInt; S : PSV; V : TValue; B : PNode; Simple, IsMap : Boolean;
Begin
  IsMap := N^.I = biMap;
  Base := SP;
  For K := 0 To High(N^.L) Do EvalL(N^.L[K], True);
  Cnt := SP - Base;
  EndP := SP;
  B := N^.A;
  Simple := (Length(B^.L) = 1) And Not (B^.L[0]^.Op In [opIf, opWhile, opForC, opForeach, opBareBlock, opReturn, opPackage, opNop]);
  Top0 := SaveTop;
  SavePush(1, GvUnder, PObj(GvUnder^.Sv), Nil, '', 0);
  For K := 0 To Cnt - 1 Do
  Begin
    V := Stk[Base + K];
    If V.K = vkAlias Then S := PSV(V.P)
    Else
    Begin
      S := SvNew(V);
      Stk[Base + K] := MkRef(S);
      Stk[Base + K].K := vkAlias;
    End;
    GvUnder^.Sv := S;
    If IsMap Then
    Begin
      If Simple Then EvalL(B^.L[0], False)
      Else
      Begin
        J := ExecFinal(B, cxList);
        If J <> crNormal Then Begin CtlCode := J; ThrowExc(ekCtl); End;
        For J := 0 To RetCnt - 1 Do Push(RetBuf[J]);
        ClearRet;
      End;
    End
    Else
    Begin
      If Simple Then V := EvalS(B^.L[0])
      Else
      Begin
        J := ExecFinal(B, cxScalar);
        If J <> crNormal Then Begin CtlCode := J; ThrowExc(ekCtl); End;
        If RetCnt > 0 Then V := RetBuf[RetCnt - 1] Else V := UndefV;
        ClearRet;
      End;
      If ValTrue(V) Then PushAlias(S);
    End;
  End;
  RestoreSaves(Top0);
  NRes := SP - EndP;
  If Ctx = cxList Then
  Begin
    For K := 0 To NRes - 1 Do Stk[Base + K] := Stk[EndP + K];
    PopTo(Base + NRes);
    { valeurs (pas des alias) pour map ; grep rend des alias }
    If IsMap Then
      For K := Base To SP - 1 Do Stk[K] := Deref(Stk[K]);
  End
  Else
  Begin
    PopTo(Base);
    Push(MkInt(NRes));
  End;
End;

{ ---- ouverture ---- }

Function OpenPath(F : PIO; Const Mode, Path0 : AnsiString) : Boolean;
Var M, Fd : LongInt; Path : AnsiString;
Begin
  Result := False;
  If F^.Mode <> 0 Then IoClose(F);
  ResetIO(F);
  Path := Path0;
  If Mode = '<' Then M := 0
  Else If Mode = '>' Then M := 1
  Else If Mode = '>>' Then M := 2
  Else If Mode = '+<' Then M := 3
  Else If Mode = '+>' Then M := 4
  Else If Mode = '+>>' Then M := 5
  Else
  Begin
    OsErrNo := 22;
    Exit;
  End;
  If Path = '-' Then
  Begin
    F^.IsStd := True;
    If M = 0 Then Begin F^.Fd := OsStd(0); F^.Mode := 1; End
    Else Begin F^.Fd := OsStd(1); F^.Mode := 2; End;
    Result := True;
    Exit;
  End;
  If IS_OS2 Then Path := ReplaceAll(Path, '/', '\');
  Fd := OsOpen(Path, M);
  If Fd < 0 Then Exit;
  F^.Fd := Fd;
  Case M Of
    0 : F^.Mode := 1;
    1, 2 : F^.Mode := 2;
  Else
    F^.Mode := 3;
  End;
  F^.Path := Path;
  F^.Line := 0;
  Result := True;
End;

Function DupHandle(F : PIO; Const Mode, Spec : AnsiString) : Boolean;
Var Src : PIO; S : AnsiString; V : TValue;
Begin
  Result := False;
  S := TrimS(Spec);
  If StartsWith(S, '=') Then S := TrimS(Copy(S, 2, MaxLongInt));
  If (S <> '') And (S[1] In ['0'..'9']) Then
  Begin
    Case StrToIntDef0(S) Of
      0 : Src := GvStdin^.Io;
      1 : Src := GvStdout^.Io;
      2 : Src := GvStderr^.Io;
    Else
      Src := Nil;
    End;
  End
  Else
  Begin
    V := MkStr(S);
    Src := ValIO(V, False);
  End;
  If (Src = Nil) Or (Src^.Mode = 0) Then
  Begin
    OsErrNo := 9;
    Exit;
  End;
  IoFlush(Src);
  If F^.Mode <> 0 Then IoClose(F);
  ResetIO(F);
  F^.Fd := Src^.Fd;
  F^.Mode := Src^.Mode;
  F^.IsStd := True;
  F^.IsTTY := Src^.IsTTY;
  F^.MemSv := Src^.MemSv;
  F^.Path := Src^.Path;
  If Mode = '>>' Then ;
  Result := True;
End;

Function OpenPipe(F : PIO; ReadSide : Boolean; Const Cmd : AnsiString) : Boolean;
Var Tmp : AnsiString; Rc : LongInt;
Begin
  If F^.Mode <> 0 Then IoClose(F);
  ResetIO(F);
  Tmp := TempName('.PIP');
  FlushAll;
  SyncEnv;
  If ReadSide Then
  Begin
    Rc := ShellRun(Cmd, Tmp, '');
    SetChildStatus(Rc);
    Result := OpenPath(F, '<', Tmp);
    F^.PipeIn := True;
    F^.TmpFile := Tmp;
  End
  Else
  Begin
    Result := OpenPath(F, '>', Tmp);
    F^.PipeOut := True;
    F^.PipeCmd := Cmd;
    F^.TmpFile := Tmp;
  End;
End;

Function DoOpen(N : PNode) : Boolean;
Var F : PIO; G : PGV; Sv : PSV; V, PV : TValue; Mode, Spec, Path, Layers, Nm : AnsiString; K, Base, J : LongInt;
    Bin : Boolean;
Begin
  Result := False;
  If Length(N^.L) = 0 Then DieStr('Not enough arguments for open');
  { le handle }
  If N^.L[0]^.Op = opGlob Then F := GvIO(PGV(N^.L[0]^.Cache))
  Else If IsLvalNode(N^.L[0]) Then
  Begin
    Sv := EvalLV(N^.L[0]);
    V := SvGet(Sv);
    If V.K = vkUndef Then
    Begin
      Nm := N^.L[0]^.S;
      If Nm = '' Then Nm := '$fh';
      G := NewAnonGV('main::' + Nm);
      SvSet(Sv, MkRef(G));
      F := GvIO(G);
      F^.Name := Nm;
    End
    Else F := ValIO(V, True);
  End
  Else F := ValIO(EvalS(N^.L[0]), True);
  If F = Nil Then DieStr('Bad filehandle');
  Nm := F^.Name;
  Bin := False;
  If Length(N^.L) = 1 Then
  Begin
    { open FH : le nom est dans $FH }
    Spec := '';
    OsErrNo := 2;
    Exit;
  End;
  If Length(N^.L) >= 3 Then
  Begin
    Mode := TrimS(ValStr(EvalS(N^.L[1])));
    Layers := '';
    K := Pos(':', Mode);
    If K > 0 Then
    Begin
      Layers := Copy(Mode, K, MaxLongInt);
      Mode := TrimS(Copy(Mode, 1, K - 1));
      Bin := (Pos(':raw', Layers) > 0) Or (Pos(':bytes', Layers) > 0);
    End;
    If (Mode = '-|') Or (Mode = '|-') Then
    Begin
      Base := SP;
      For K := 2 To High(N^.L) Do EvalL(N^.L[K], False);
      Spec := '';
      For J := Base To SP - 1 Do
      Begin
        If J > Base Then Spec := Spec + ' ' + QuoteArg(ValStr(Stk[J]))
        Else Spec := ValStr(Stk[J]);
      End;
      PopTo(Base);
      Result := OpenPipe(F, Mode = '-|', Spec);
      F^.Name := Nm;
      Exit;
    End;
    PV := Deref(EvalS(N^.L[2]));
    If (PV.K = vkRef) And (PObj(PV.P)^.Kind = okSV) Then
    Begin
      { fichier en memoire }
      If F^.Mode <> 0 Then IoClose(F);
      ResetIO(F);
      F^.MemSv := PSV(PV.P);
      F^.Crlf := False;
      If Mode = '<' Then Begin F^.Mode := 1; F^.MemPos := 0; End
      Else If Mode = '>' Then Begin F^.Mode := 2; SvSet(F^.MemSv, MkStr('')); F^.MemPos := 0; End
      Else If Mode = '>>' Then Begin F^.Mode := 2; F^.MemPos := Length(SvStr(F^.MemSv)); End
      Else Begin F^.Mode := 3; F^.MemPos := 0; End;
      If SvGet(F^.MemSv).K = vkUndef Then SvSet(F^.MemSv, MkStr(''));
      F^.Name := Nm;
      Result := True;
      Exit;
    End;
    Path := ValStr(PV);
    If (Mode = '>&') Or (Mode = '<&') Or (Mode = '>&=') Or (Mode = '<&=') Or (Mode = '>>&') Then
    Begin
      If (PV.K = vkGlob) Or (PV.K = vkRef) Then
      Begin
        If (ValIO(PV, False) = Nil) Then Begin OsErrNo := 9; Exit; End;
        IoFlush(ValIO(PV, False));
        If F^.Mode <> 0 Then IoClose(F);
        ResetIO(F);
        F^.Fd := ValIO(PV, False)^.Fd;
        F^.Mode := ValIO(PV, False)^.Mode;
        F^.IsStd := True;
        F^.Name := Nm;
        Result := True;
        Exit;
      End;
      Result := DupHandle(F, Mode, Path);
      F^.Name := Nm;
      Exit;
    End;
  End
  Else
  Begin
    Spec := TrimS(ValStr(EvalS(N^.L[1])));
    If StartsWith(Spec, '|') Then
    Begin
      Result := OpenPipe(F, False, TrimS(Copy(Spec, 2, MaxLongInt)));
      F^.Name := Nm;
      Exit;
    End;
    If EndsWith(Spec, '|') Then
    Begin
      Result := OpenPipe(F, True, TrimS(Copy(Spec, 1, Length(Spec) - 1)));
      F^.Name := Nm;
      Exit;
    End;
    If StartsWith(Spec, '+>>') Then Begin Mode := '+>>'; Path := Copy(Spec, 4, MaxLongInt); End
    Else If StartsWith(Spec, '+<') Then Begin Mode := '+<'; Path := Copy(Spec, 3, MaxLongInt); End
    Else If StartsWith(Spec, '+>') Then Begin Mode := '+>'; Path := Copy(Spec, 3, MaxLongInt); End
    Else If StartsWith(Spec, '>>') Then Begin Mode := '>>'; Path := Copy(Spec, 3, MaxLongInt); End
    Else If StartsWith(Spec, '>') Then Begin Mode := '>'; Path := Copy(Spec, 2, MaxLongInt); End
    Else If StartsWith(Spec, '<') Then Begin Mode := '<'; Path := Copy(Spec, 2, MaxLongInt); End
    Else Begin Mode := '<'; Path := Spec; End;
    Path := TrimS(Path);
    If StartsWith(Path, '&') Then
    Begin
      Result := DupHandle(F, Mode, Copy(Path, 2, MaxLongInt));
      F^.Name := Nm;
      Exit;
    End;
  End;
  Result := OpenPath(F, Mode, Path);
  F^.Binary := Bin;
  F^.Name := Nm;
  If Result And (F^.Mode And 2 <> 0) Then F^.IsTTY := False;
End;

{ substr comme valeur gauche : substr($s, o, l) = v }
Function SubstrLV(N : PNode; Const V : TValue) : TValue;
Var S : PSV; Str : AnsiString; Off, Len, SL : Int64;
Begin
  S := EvalLV(N^.L[0]);
  Str := SvStr(S);
  SL := Length(Str);
  Off := ValInt(EvalS(N^.L[1]));
  If Off < 0 Then Off := Off + SL;
  If (Off < 0) Or (Off > SL) Then DieStr('substr outside of string');
  If Length(N^.L) > 2 Then
  Begin
    Len := ValInt(EvalS(N^.L[2]));
    If Len < 0 Then Len := SL - Off + Len;
    If Len < 0 Then Len := 0;
  End
  Else Len := SL - Off;
  If Off + Len > SL Then Len := SL - Off;
  SvSet(S, MkStr(Copy(Str, 1, Off) + ValStr(V) + Copy(Str, Off + Len + 1, MaxLongInt)));
  Result := V;
End;

{ ---- methodes des handles (IO::Handle) ---- }

Function IoMethod(G : PGV; Const Meth : AnsiString; Base, Ctx : LongInt) : LongInt;
Var F : PIO; K, Cnt : LongInt; S, Rec : AnsiString; V : TValue; Ok : Boolean;
Begin
  F := GvIO(G);
  Cnt := SP - Base;
  V := UndefV;
  If (Meth = 'autoflush') Then
  Begin
    If Cnt > 1 Then F^.AutoFlush := ValTrue(Stk[Base + 1]) Else F^.AutoFlush := True;
    If F^.AutoFlush Then IoFlush(F);
    V := MkInt(1);
  End
  Else If (Meth = 'print') Or (Meth = 'say') Or (Meth = 'printf') Then
  Begin
    S := '';
    If Meth = 'printf' Then
    Begin
      If Cnt > 1 Then S := PerlSprintf(ValStr(Stk[Base + 1]), Base + 2, Cnt - 2);
    End
    Else
    Begin
      For K := 1 To Cnt - 1 Do
      Begin
        If (K > 1) Then S := S + ValStr(SvGet(GvSV(GvComma)));
        S := S + ValStr(Stk[Base + K]);
      End;
      If Meth = 'say' Then S := S + #10 Else S := S + ValStr(SvGet(GvSV(GvOrs)));
    End;
    V := MkBool(IoWrite(F, S));
  End
  Else If Meth = 'close' Then V := MkBool(IoClose(F))
  Else If (Meth = 'flush') Or (Meth = 'printflush') Then V := MkBool(IoFlush(F))
  Else If Meth = 'binmode' Then Begin F^.Binary := True; V := MkInt(1); End
  Else If Meth = 'opened' Then V := MkBool(F^.Mode <> 0)
  Else If Meth = 'fileno' Then
  Begin
    If F = GvStdin^.Io Then V := MkInt(0)
    Else If F = GvStdout^.Io Then V := MkInt(1)
    Else If F = GvStderr^.Io Then V := MkInt(2)
    Else If F^.Mode <> 0 Then V := MkInt(3) Else V := UndefV;
  End
  Else If Meth = 'getline' Then
  Begin
    If ReadRecord(F, Rec) Then V := MkStr(Rec) Else V := UndefV;
  End
  Else If Meth = 'getlines' Then
  Begin
    PopTo(Base);
    While ReadRecord(F, Rec) Do Push(MkStr(Rec));
    Result := SP - Base;
    If Ctx <> cxList Then
    Begin
      K := Result;
      PopTo(Base);
      Push(MkInt(K));
      Result := 1;
    End;
    Exit;
  End
  Else If Meth = 'eof' Then V := MkBool(IoEof(F))
  Else If Meth = 'input_line_number' Then V := MkInt(F^.Line)
  Else If (Meth = 'blocking') Or (Meth = 'clearerr') Or (Meth = 'sync') Or (Meth = 'untaint') Then V := MkInt(1)
  Else If Meth = 'error' Then V := MkInt(0)
  Else If Meth = 'getc' Then
  Begin
    If IoReadN(F, 1, Rec) > 0 Then V := MkStr(Rec) Else V := UndefV;
  End
  Else If Meth = 'can' Then V := MkBool(True)
  Else If Meth = 'isa' Then V := MkBool((Cnt > 1) And ((ValStr(Stk[Base + 1]) = 'IO::Handle') Or (ValStr(Stk[Base + 1]) = 'GLOB')))
  Else DieStr('Can''t locate object method "' + Meth + '" via package "IO::File"');
  PopTo(Base);
  If Ctx <> cxVoid Then Push(V);
  Result := SP - Base;
  If Ok Then ;
End;

{ ==================================================================== }
{ Partie 8c - Fonctions integrees                                      }
{ ==================================================================== }

Var
  RandState : QWord;
  RandSeeded : Boolean;

Function RandNext : Double;
Begin
  If Not RandSeeded Then
  Begin
    RandState := QWord(UnixMs) * 6364136223846793005 + QWord(ProcessId);
    RandSeeded := True;
  End;
  RandState := RandState * 6364136223846793005 + 1442695040888963407;
  Result := (RandState Shr 11) / 9007199254740992.0;
End;

Function ArgN(N : PNode; K : LongInt) : TValue;
Begin
  If K <= High(N^.L) Then Result := Deref(EvalS(N^.L[K])) Else Result := UndefV;
End;

Function ArgStr(N : PNode; K : LongInt) : AnsiString;
Begin
  If K <= High(N^.L) Then Result := ValStr(EvalS(N^.L[K])) Else Result := ValStr(SvGet(GvSV(GvUnder)));
End;

{ pousse tous les arguments a partir de K (contexte de liste) }
Function PushArgs(N : PNode; K : LongInt) : LongInt;
Var J : LongInt;
Begin
  Result := SP;
  For J := K To High(N^.L) Do EvalL(N^.L[J], False);
End;

Function JoinStk(Base : LongInt; Const Sep : AnsiString) : AnsiString;
Var K : LongInt; B : TSBuf;
Begin
  SBInit(B);
  For K := Base To SP - 1 Do
  Begin
    If K > Base Then SBAdd(B, Sep);
    SBAdd(B, ValStr(Stk[K]));
  End;
  Result := SBText(B);
End;

Function IsHashNode(N : PNode) : Boolean;
Begin
  Result := (N^.Op In [opPadHv, opGvHv, opRv2Hv]) Or ((N^.Op = opMy) And (N^.S[1] = '%'));
End;

Function IsArrayNode(N : PNode) : Boolean;
Begin
  Result := (N^.Op In [opPadAv, opGvAv, opRv2Av]) Or ((N^.Op = opMy) And (N^.S[1] = '@'));
End;

{ chomp d'un conteneur ; rend le nombre de caracteres retires }
Function ChompSv(S : PSV) : LongInt;
Var T, Sep : AnsiString; V : TValue;
Begin
  Result := 0;
  V := SvGet(GvSV(GvIrs));
  If V.K = vkUndef Then Exit;
  Sep := ValStr(V);
  V := SvGet(S);
  If V.K = vkUndef Then Exit;
  T := ValStr(V);
  If Sep = '' Then
  Begin
    While (T <> '') And (T[Length(T)] = #10) Do
    Begin
      SetLength(T, Length(T) - 1);
      Inc(Result);
    End;
  End
  Else If EndsWith(T, Sep) Then
  Begin
    SetLength(T, Length(T) - Length(Sep));
    Result := Length(Sep);
  End;
  If Result > 0 Then SvSet(S, MkStr(T));
End;

Function ChopSv(S : PSV) : AnsiString;
Var T : AnsiString;
Begin
  T := SvStr(S);
  If T = '' Then Begin Result := ''; Exit; End;
  Result := T[Length(T)];
  SetLength(T, Length(T) - 1);
  SvSet(S, MkStr(T));
End;

{ applique chomp/chop a chaque argument }
Function ChompArgs(N : PNode; IsChop : Boolean) : TValue;
Var K, J, Cnt : LongInt; A : PAV; H : PHV; Last : AnsiString; X : PNode;
Begin
  Cnt := 0;
  Last := '';
  For K := 0 To High(N^.L) Do
  Begin
    X := N^.L[K];
    If X^.Op = opMyList Then X := X^.L[0];
    If IsArrayNode(X) Then
    Begin
      A := EvalAV(X, True);
      For J := 0 To AvLen(A) - 1 Do
        If IsChop Then Last := ChopSv(AvFetchLV(A, J)) Else Inc(Cnt, ChompSv(AvFetchLV(A, J)));
    End
    Else If IsHashNode(X) Then
    Begin
      H := EvalHV(X, True);
      For J := 0 To H^.Used - 1 Do
        If H^.Vals[J] <> Nil Then
          If IsChop Then Last := ChopSv(H^.Vals[J]) Else Inc(Cnt, ChompSv(H^.Vals[J]));
    End
    Else If X^.Op = opListAssign Then
    Begin
      EvalV(X);
      If (X^.A^.Op In [opList, opMyList]) Then
      Begin
        For J := 0 To High(X^.A^.L) Do
          If X^.A^.L[J]^.Op = opMy Then
          Begin
            If X^.A^.L[J]^.S[1] = '$' Then
            Begin
              If IsChop Then Last := ChopSv(PSV(CurFrame^.Pad[X^.A^.L[J]^.I]))
              Else Inc(Cnt, ChompSv(PSV(CurFrame^.Pad[X^.A^.L[J]^.I])));
            End
            Else If X^.A^.L[J]^.S[1] = '@' Then
            Begin
              A := PAV(CurFrame^.Pad[X^.A^.L[J]^.I]);
              For Cnt := 0 To AvLen(A) - 1 Do ChompSv(AvFetchLV(A, Cnt));
            End;
          End;
      End
      Else If IsArrayNode(X^.A) Then
      Begin
        If X^.A^.Op = opMy Then A := PAV(CurFrame^.Pad[X^.A^.I]) Else A := EvalAV(X^.A, True);
        For J := 0 To AvLen(A) - 1 Do
          If IsChop Then Last := ChopSv(AvFetchLV(A, J)) Else Inc(Cnt, ChompSv(AvFetchLV(A, J)));
      End;
    End
    Else
    Begin
      If IsChop Then Last := ChopSv(EvalLV(X)) Else Inc(Cnt, ChompSv(EvalLV(X)));
    End;
  End;
  If IsChop Then Result := MkStr(Last) Else Result := MkInt(Cnt);
End;

Function TimeList(T : Int64; Ctx : LongInt; IsGm : Boolean) : LongInt;
Const Days : Array[0..6] Of String[3] = ('Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat');
      Mons : Array[0..11] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec');
Var Days0, Secs, Y, M, D, Doe, Yoe, Era, Doy, Mp, Wd, YDay : Int64; H, Mi, S : LongInt; Str : AnsiString;
Begin
  Days0 := T Div 86400;
  Secs := T Mod 86400;
  If Secs < 0 Then Begin Inc(Secs, 86400); Dec(Days0); End;
  H := Secs Div 3600;
  Mi := (Secs Mod 3600) Div 60;
  S := Secs Mod 60;
  Wd := (Days0 + 4) Mod 7;
  If Wd < 0 Then Inc(Wd, 7);
  { date civile }
  D := Days0 + 719468;
  If D >= 0 Then Era := D Div 146097 Else Era := (D - 146096) Div 146097;
  Doe := D - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  YDay := Days0 - DaysFromCivil(Y, 1, 1);
  If Ctx = cxList Then
  Begin
    Push(MkInt(S)); Push(MkInt(Mi)); Push(MkInt(H)); Push(MkInt(D)); Push(MkInt(M - 1));
    Push(MkInt(Y - 1900)); Push(MkInt(Wd)); Push(MkInt(YDay)); Push(MkInt(0));
    Result := 9;
  End
  Else
  Begin
    Str := Days[Wd] + ' ' + Mons[M - 1] + ' ';
    If D < 10 Then Str := Str + ' ';
    Str := Str + IntToStr(D) + ' ';
    If H < 10 Then Str := Str + '0';
    Str := Str + IntToStr(H) + ':';
    If Mi < 10 Then Str := Str + '0';
    Str := Str + IntToStr(Mi) + ':';
    If S < 10 Then Str := Str + '0';
    Str := Str + IntToStr(S) + ' ' + IntToStr(Y);
    Push(MkStr(Str));
    Result := 1;
  End;
  If IsGm Then ;
End;

Function NowSecs : Int64;
Begin
  Result := UnixMs Div 1000;
End;

{ split }
Procedure DoSplit(N : PNode; Ctx : LongInt);
Var P : PRxProg; S : AnsiString; Limit, Base, Start, NE, FStart, K, Fields : LongInt; Caps : TIntArr;
    Awk, Ok : Boolean; PatN : PNode; V : TValue; PatS, Flags : AnsiString;
Begin
  Awk := False;
  P := Nil;
  If Length(N^.L) = 0 Then Awk := True
  Else
  Begin
    PatN := N^.L[0];
    If (PatN^.Op = opMatch) And (PatN^.A = Nil) Then
    Begin
      If (PatN^.B^.Op = opConst) And (ValStr(PatN^.B^.V) = ' ') Then Awk := True
      Else
      Begin
        V := EvalS(PatN^.B);
        PatS := ValStr(V);
        Flags := PatN^.S;
        If PatS = '^' Then Flags := Flags + 'm';
        If PatS = '' Then PatS := '(?:)';
        P := RxGet(PatN, PatS, Flags);
      End;
    End
    Else
    Begin
      V := EvalS(PatN);
      PatS := ValStr(V);
      If PatS = ' ' Then Awk := True
      Else
      Begin
        If PatS = '^' Then Flags := 'm' Else Flags := '';
        If PatS = '' Then PatS := '(?:)';
        P := RxGet(N, PatS, Flags);
      End;
    End;
  End;
  If Length(N^.L) > 1 Then S := ValStr(EvalS(N^.L[1])) Else S := ValStr(SvGet(GvSV(GvUnder)));
  If Length(N^.L) > 2 Then Limit := ValInt(EvalS(N^.L[2])) Else Limit := 0;
  If Awk Then
  Begin
    K := 1;
    While (K <= Length(S)) And (S[K] In [' ', #9, #10, #13, #12, #11]) Do Inc(K);
    S := Copy(S, K, MaxLongInt);
    If N^.Cache = Nil Then N^.Cache := RxCompilePat('\s+', '');
    P := PRxProg(N^.Cache);
  End;
  Base := SP;
  Fields := 0;
  If S <> '' Then
  Begin
    Start := 0;
    FStart := 0;
    NE := 0;
    While (Limit <= 0) Or (Fields < Limit - 1) Do
    Begin
      Ok := RxExec(P, S, Start, Start, NE, Caps);
      If Not Ok Then Break;
      If (Caps[0] = Caps[1]) And (Caps[0] >= Length(S)) Then Break;
      Push(MkStr(Copy(S, FStart + 1, Caps[0] - FStart)));
      Inc(Fields);
      For K := 1 To P^.NGroups Do
      Begin
        If (Caps[2 * K] >= 0) And (Caps[2 * K + 1] >= 0) Then Push(MkStr(Copy(S, Caps[2 * K] + 1, Caps[2 * K + 1] - Caps[2 * K])))
        Else Push(UndefV);
      End;
      FStart := Caps[1];
      Start := Caps[1];
      NE := Caps[1];
    End;
    Push(MkStr(Copy(S, FStart + 1, MaxLongInt)));
    If Limit = 0 Then
      While (SP > Base) And ((Stk[SP - 1].K = vkUndef) Or ((Stk[SP - 1].K = vkStr) And (Stk[SP - 1].S = ''))) Do PopTo(SP - 1);
  End;
  If Ctx <> cxList Then
  Begin
    K := SP - Base;
    PopTo(Base);
    Push(MkInt(K));
  End;
End;

Function StatList(Const St : TStatInfo; Ctx : LongInt) : LongInt;
Var Mode : Int64;
Begin
  If St.IsDir Then Mode := $41ED Else Mode := $81A4;
  If St.Mode <> 0 Then Mode := St.Mode;
  Push(MkInt(0)); Push(MkInt(0)); Push(MkInt(Mode)); Push(MkInt(1)); Push(MkInt(0)); Push(MkInt(0));
  Push(MkInt(0)); Push(MkInt(St.Size)); Push(MkInt(St.ATime)); Push(MkInt(St.MTime)); Push(MkInt(St.CTime));
  Push(MkInt(4096)); Push(MkInt((St.Size + 511) Div 512));
  Result := 13;
  If Ctx = 0 Then ;
End;

{ caller }
Procedure DoCaller(N : PNode; Ctx : LongInt);
Var Lvl, K, Cnt : LongInt; F : PFrame; HasArg : Boolean;
Begin
  HasArg := Length(N^.L) > 0;
  If HasArg Then Lvl := ValInt(EvalS(N^.L[0])) Else Lvl := 0;
  If N^.J = 99 Then
  Begin
    { __SUB__ }
    If (CurFrame <> Nil) And (CurFrame^.CV <> Nil) Then Push(MkRef(CurFrame^.CV)) Else Push(UndefV);
    Exit;
  End;
  Cnt := -1;
  F := Nil;
  For K := FrameTop DownTo 1 Do
  Begin
    If (Frames[K] <> Nil) And (Frames[K]^.CV <> Nil) Then
    Begin
      Inc(Cnt);
      If Cnt = Lvl Then
      Begin
        F := Frames[K];
        Break;
      End;
    End;
  End;
  If F = Nil Then
  Begin
    If Ctx = cxScalar Then Push(UndefV);
    Exit;
  End;
  If Ctx <> cxList Then
  Begin
    Push(MkStr(F^.Pkg));
    Exit;
  End;
  Push(MkStr(F^.Pkg));
  Push(MkStr(FileName(F^.CallFile)));
  Push(MkInt(F^.CallLine));
  If HasArg Then
  Begin
    Push(MkStr(F^.SubName));
    Push(MkBool(F^.HasArgs));
    If F^.Ctx = cxList Then Push(MkInt(1)) Else If F^.Ctx = cxScalar Then Push(MkStr('')) Else Push(UndefV);
    Push(UndefV); Push(UndefV); Push(UndefV); Push(UndefV); Push(UndefV);
  End;
End;

Function SprintfNode(N : PNode; K : LongInt) : AnsiString;
Var Base : LongInt; Fmt : AnsiString;
Begin
  Base := SP;
  PushArgs(N, K);
  If SP = Base Then Begin Result := ''; Exit; End;
  Fmt := ValStr(Stk[Base]);
  Result := PerlSprintf(Fmt, Base + 1, SP - Base - 1);
  PopTo(Base);
End;

{ DoFunc : une procedure par branche (temporaires geres) }
Procedure DFn0(N : PNode; Ctx : LongInt);
Var K : LongInt; V : TValue;
Begin
      Begin
        V := ArgN(N, 0);
        If V.K = vkUndef Then Push(UndefV) Else Push(MkInt(Length(ValStr(V))));
      End;
End;

Procedure DFn1(N : PNode; Ctx : LongInt);
Var K, Cnt, I : LongInt; V : TValue; S : AnsiString; A : PAV; H : PHV; X : PNode; G : PGV; P : LongInt;
Begin
      Begin
        If Length(N^.L) = 0 Then Begin Push(MkBool(SvGet(GvSV(GvUnder)).K <> vkUndef)); Exit; End;
        X := N^.L[0];
        Case X^.Op Of
          opCall :
            If (X^.I And 2) <> 0 Then
            Begin
              G := PGV(X^.Cache);
              Push(MkBool((G^.Cv <> Nil) And (G^.Cv^.Defined Or (G^.Cv^.Native <> 0) Or G^.Cv^.IsConst)));
            End
            Else Push(MkBool(EvalS(X).K <> vkUndef));
          opCallRef :
            If (X^.I And 2) <> 0 Then
            Begin
              V := Deref(EvalS(X^.A));
              If (V.K = vkRef) And (PObj(V.P)^.Kind = okCV) Then Push(MkBool(PCV(V.P)^.Defined Or (PCV(V.P)^.Native <> 0)))
              Else If V.K = vkStr Then
              Begin
                G := SymFind(QualifyRun(V.S));
                Push(MkBool((G <> Nil) And (G^.Cv <> Nil) And (G^.Cv^.Defined Or (G^.Cv^.Native <> 0))));
              End
              Else Push(MkBool(False));
            End
            Else Push(MkBool(EvalS(X).K <> vkUndef));
          opPadAv, opGvAv : Push(MkBool(AvLen(EvalAV(X, False)) > 0));
          opPadHv, opGvHv : Push(MkBool(EvalHV(X, False)^.Cnt > 0));
          opElem :
            Begin
              A := EvalAV(X^.A, X^.A^.Op = opRv2Av);
              If A = Nil Then Push(MkBool(False))
              Else
              Begin
                I := ElemIndex(A, X^.B);
                Push(MkBool(SvGet(AvFetch(A, I)).K <> vkUndef));
              End;
            End;
          opHElem :
            Begin
              H := EvalHV(X^.A, X^.A^.Op = opRv2Hv);
              If H = Nil Then Push(MkBool(False))
              Else Push(MkBool(SvGet(HvFetch(H, HashKey(X^.B))).K <> vkUndef));
            End;
        Else
          Push(MkBool(Deref(EvalS(X)).K <> vkUndef));
        End;
      End;
End;

Procedure DFn2(N : PNode; Ctx : LongInt);
Var I : LongInt; S : AnsiString; Sv : PSV; X : PNode; G : PGV;
Begin
      Begin
        If Length(N^.L) = 0 Then Begin Push(UndefV); Exit; End;
        X := N^.L[0];
        Case X^.Op Of
          opPadAv, opGvAv, opRv2Av : AvClear(EvalAV(X, True));
          opPadHv, opGvHv, opRv2Hv : HvClear(EvalHV(X, True));
          opMy :
            If X^.S[1] = '@' Then AvClear(EvalAV(X, True))
            Else If X^.S[1] = '%' Then HvClear(EvalHV(X, True))
            Else SvSet(EvalLV(X), UndefV);
          opCall :
            If (X^.I And 2) <> 0 Then
            Begin
              G := PGV(X^.Cache);
              If G^.Cv <> Nil Then
              Begin
                G^.Cv^.Defined := False;
                G^.Cv^.Body := Nil;
              End;
            End;
          opGlob :
            Begin
              G := PGV(X^.Cache);
              G^.Sv := Nil; G^.Av := Nil; G^.Hv := Nil; G^.Cv := Nil; G^.Io := Nil;
            End;
        Else
          SvSet(EvalLV(X), UndefV);
        End;
        Push(UndefV);
      End;
End;

Procedure DFn3(N : PNode; Ctx : LongInt);
Begin
      Begin
        If Length(N^.L) > 0 Then Push(EvalS(N^.L[0])) Else Push(UndefV);
      End;
End;

Procedure DFn4(N : PNode; Ctx : LongInt);
Var K : LongInt; V : TValue; P : LongInt;
Begin
      Begin
        V := ArgN(N, 0);
        If V.K = vkRef Then
        Begin
          If PObj(V.P)^.Bless <> '' Then Push(MkStr(PObj(V.P)^.Bless))
          Else Push(MkStr(RefTypeName(PObj(V.P))));
        End
        Else Push(MkStr(''));
      End;
End;

Procedure DFn5(N : PNode; Ctx : LongInt);
Var K : LongInt; V, W : TValue; S, T : AnsiString; P : LongInt;
Begin
      Begin
        V := ArgN(N, 0);
        If Length(N^.L) > 1 Then
        Begin
          W := ArgN(N, 1);
          If (W.K = vkRef) And (PObj(W.P)^.Bless <> '') Then S := PObj(W.P)^.Bless
          Else S := ValStr(W);
          If S = '' Then S := 'main';
        End
        Else S := N^.S2;
        If V.K <> vkRef Then DieStr('Can''t bless non-reference value');
        PObj(V.P)^.Bless := S;
        If (NumDestroyable > 0) And ClassHasDestroy(S) Then ;
        Push(V);
      End;
End;

Procedure DFn6(N : PNode; Ctx : LongInt);
Begin
      Begin
        If (CurFrame = Nil) Or (CurFrame^.CV = Nil) Then Push(UndefV)
        Else If RetCtx = cxList Then Push(MkInt(1))
        Else If RetCtx = cxScalar Then Push(MkBool(False))
        Else Push(UndefV);
      End;
End;

Procedure DFn7(N : PNode; Ctx : LongInt);
Var S, T : AnsiString; Sv : PSV; Off, Len : Int64;
Begin
      Begin
        If Length(N^.L) > 3 Then
        Begin
          { substr 4 arguments : remplacement }
          Sv := EvalLV(N^.L[0]);
          S := SvStr(Sv);
          Off := ValInt(EvalS(N^.L[1]));
          Len := ValInt(EvalS(N^.L[2]));
          T := ValStr(EvalS(N^.L[3]));
          If Off < 0 Then Off := Off + Length(S);
          If (Off < 0) Or (Off > Length(S)) Then DieStr('substr outside of string');
          If Len < 0 Then Len := Length(S) - Off + Len;
          If Len < 0 Then Len := 0;
          If Off + Len > Length(S) Then Len := Length(S) - Off;
          Push(MkStr(Copy(S, Off + 1, Len)));
          SvSet(Sv, MkStr(Copy(S, 1, Off) + T + Copy(S, Off + Len + 1, MaxLongInt)));
          Exit;
        End;
        S := ValStr(ArgN(N, 0));
        Off := ValInt(ArgN(N, 1));
        If Off < 0 Then Off := Off + Length(S);
        If Off < 0 Then
        Begin
          If Length(N^.L) > 2 Then
          Begin
            Len := ValInt(ArgN(N, 2));
            If Len >= 0 Then
            Begin
              Len := Len + Off;
              Off := 0;
              If Len < 0 Then Begin Push(UndefV); Exit; End;
            End
            Else Begin Push(UndefV); Exit; End;
          End
          Else Off := 0;
        End;
        If Off > Length(S) Then Begin Push(UndefV); Exit; End;
        If Length(N^.L) > 2 Then
        Begin
          Len := ValInt(ArgN(N, 2));
          If Len < 0 Then Len := Length(S) - Off + Len;
          If Len < 0 Then Len := 0;
        End
        Else Len := Length(S) - Off;
        Push(MkStr(Copy(S, Off + 1, Len)));
      End;
End;

Procedure DFn8(N : PNode; Ctx : LongInt);
Var K, I : LongInt; S, T : AnsiString; II : Int64; Off : Int64;
Begin
      Begin
        S := ValStr(ArgN(N, 0));
        T := ValStr(ArgN(N, 1));
        If N^.I = biIndex Then
        Begin
          If Length(N^.L) > 2 Then Off := ValInt(ArgN(N, 2)) Else Off := 0;
          If Off < 0 Then Off := 0;
          If Off > Length(S) Then Off := Length(S);
          If T = '' Then Push(MkInt(Off))
          Else Push(MkInt(PosFrom(T, S, Off + 1) - 1));
        End
        Else
        Begin
          If Length(N^.L) > 2 Then Off := ValInt(ArgN(N, 2)) Else Off := Length(S);
          If Off > Length(S) - Length(T) Then Off := Length(S) - Length(T);
          If Off < 0 Then
          Begin
            If T = '' Then Push(MkInt(0)) Else Push(MkInt(-1));
            Exit;
          End;
          II := -1;
          For K := Off + 1 DownTo 1 Do
            If Copy(S, K, Length(T)) = T Then
            Begin
              II := K - 1;
              Break;
            End;
          Push(MkInt(II));
        End;
      End;
End;

Procedure DFn9(N : PNode; Ctx : LongInt);
Begin
Push(MkStr(UpperS(ArgStr(N, 0))));
End;

Procedure DFn10(N : PNode; Ctx : LongInt);
Begin
Push(MkStr(LowerS(ArgStr(N, 0))));
End;

Procedure DFn11(N : PNode; Ctx : LongInt);
Var S : AnsiString;
Begin
      Begin
        S := ArgStr(N, 0);
        If S <> '' Then S[1] := UpperCh(S[1]);
        Push(MkStr(S));
      End;
End;

Procedure DFn12(N : PNode; Ctx : LongInt);
Var S : AnsiString;
Begin
      Begin
        S := ArgStr(N, 0);
        If S <> '' Then S[1] := LowerCh(S[1]);
        Push(MkStr(S));
      End;
End;

Procedure DFn13(N : PNode; Ctx : LongInt);
Begin
Push(MkStr(QuoteMeta(ArgStr(N, 0))));
End;

Procedure DFn14(N : PNode; Ctx : LongInt);
Begin
Push(MkStr(SprintfNode(N, 0)));
End;

Procedure DFn15(N : PNode; Ctx : LongInt);
Var Base : LongInt; S, T : AnsiString;
Begin
      Begin
        If Length(N^.L) = 0 Then Begin Push(MkStr('')); Exit; End;
        T := ValStr(EvalS(N^.L[0]));
        Base := PushArgs(N, 1);
        S := JoinStk(Base, T);
        PopTo(Base);
        Push(MkStr(S));
      End;
End;

Procedure DFn16(N : PNode; Ctx : LongInt);
Begin
DoSplit(N, Ctx);
End;

Procedure DFn17(N : PNode; Ctx : LongInt);
Var Base, K, J, I : LongInt; V : TValue; S, T : AnsiString;
Begin
      Begin
        Base := PushArgs(N, 0);
        If Ctx = cxList Then
        Begin
          I := Base; J := SP - 1;
          While I < J Do
          Begin
            V := Stk[I]; Stk[I] := Stk[J]; Stk[J] := V;
            Inc(I); Dec(J);
          End;
        End
        Else
        Begin
          If SP = Base Then S := ValStr(SvGet(GvSV(GvUnder))) Else S := JoinStk(Base, '');
          PopTo(Base);
          SetLength(T, Length(S));
          For K := 1 To Length(S) Do T[K] := S[Length(S) - K + 1];
          Push(MkStr(T));
        End;
      End;
End;

Procedure DFn18(N : PNode; Ctx : LongInt);
Begin
Push(ChompArgs(N, False));
End;

Procedure DFn19(N : PNode; Ctx : LongInt);
Begin
Push(ChompArgs(N, True));
End;

Procedure DFn20(N : PNode; Ctx : LongInt);
Var V : TValue;
Begin
      Begin
        V := ArgN(N, 0);
        If Length(N^.L) = 0 Then V := SvGet(GvSV(GvUnder));
        Push(MkStr(Utf8Chr(ValInt(V))));
      End;
End;

Procedure DFn21(N : PNode; Ctx : LongInt);
Var S : AnsiString;
Begin
      Begin
        S := ArgStr(N, 0);
        If S = '' Then Push(MkInt(0)) Else Push(MkInt(Ord(S[1])));
      End;
End;

Procedure DFn22(N : PNode; Ctx : LongInt);
Var K, J, I : LongInt; S : AnsiString; X : PNode; Q : QWord;
Begin
      Begin
        S := LowerS(TrimS(ArgStr(N, 0)));
        S := ReplaceAll(S, '_', '');
        Q := 0;
        K := 1;
        J := 8;
        If N^.I = biHex Then J := 16;
        If (N^.I = biHex) And StartsWith(S, '0x') Then K := 3
        Else If (N^.I = biHex) And StartsWith(S, 'x') Then K := 2
        Else If N^.I = biOct Then
        Begin
          If StartsWith(S, '0x') Then Begin J := 16; K := 3; End
          Else If StartsWith(S, 'x') Then Begin J := 16; K := 2; End
          Else If StartsWith(S, '0b') Then Begin J := 2; K := 3; End
          Else If StartsWith(S, 'b') Then Begin J := 2; K := 2; End
          Else If StartsWith(S, '0o') Then Begin K := 3; End;
        End;
        While K <= Length(S) Do
        Begin
          I := HexDig(S[K]);
          If (I < 0) Or (I >= J) Then Break;
          Q := Q * QWord(J) + QWord(I);
          Inc(K);
        End;
        Push(MkUInt(Q));
      End;
End;

Procedure DFn23(N : PNode; Ctx : LongInt);
Var V : TValue; D : Double; II : Int64;
Begin
      Begin
        If Length(N^.L) > 0 Then V := ArgN(N, 0) Else V := SvGet(GvSV(GvUnder));
        If NumOf(V, II, D) Then
        Begin
          If II = Low(Int64) Then Push(MkNum(9.2233720368547758E18)) Else Push(MkInt(Abs(II)));
        End
        Else Push(MkNum(Abs(D)));
      End;
End;

Procedure DFn24(N : PNode; Ctx : LongInt);
Var V : TValue; D : Double; II : Int64;
Begin
      Begin
        If Length(N^.L) > 0 Then V := ArgN(N, 0) Else V := SvGet(GvSV(GvUnder));
        If NumOf(V, II, D) Then Push(MkInt(II))
        Else If (D <> D) Or IsInf(D) Then Push(MkNum(D))
        Else If Abs(D) < 9.2E18 Then Push(MkInt(Trunc(D)))
        Else Push(MkNum(D));
      End;
End;

Procedure DFn25(N : PNode; Ctx : LongInt);
Var T : AnsiString; D : Double;
Begin
      Begin
        D := ValNum(ArgN(N, 0));
        If Length(N^.L) = 0 Then D := ValNum(SvGet(GvSV(GvUnder)));
        If D < 0 Then DieStr('Can''t take sqrt of ' + NumToStrPerl(D));
        Push(MkNumResult(Sqrt(D)));
      End;
End;

Procedure DFn26(N : PNode; Ctx : LongInt);
Begin
Push(MkNum(Sin(ValNum(ArgN(N, 0)))));
End;

Procedure DFn27(N : PNode; Ctx : LongInt);
Begin
Push(MkNum(Cos(ValNum(ArgN(N, 0)))));
End;

Procedure DFn28(N : PNode; Ctx : LongInt);
Var W : TValue; D : Double;
Begin
      Begin
        D := ValNum(ArgN(N, 0));
        W := ArgN(N, 1);
        Push(MkNum(ArcTan2Perl(D, ValNum(W))));
      End;
End;

Procedure DFn29(N : PNode; Ctx : LongInt);
Begin
Push(MkNum(Exp(ValNum(ArgN(N, 0)))));
End;

Procedure DFn30(N : PNode; Ctx : LongInt);
Var T : AnsiString; D : Double;
Begin
      Begin
        If Length(N^.L) > 0 Then D := ValNum(ArgN(N, 0)) Else D := ValNum(SvGet(GvSV(GvUnder)));
        If D <= 0 Then DieStr('Can''t take log of ' + NumToStrPerl(D));
        Push(MkNum(Ln(D)));
      End;
End;

Procedure DFn31(N : PNode; Ctx : LongInt);
Var D : Double;
Begin
      Begin
        If Length(N^.L) > 0 Then D := ValNum(ArgN(N, 0)) Else D := 1;
        If D = 0 Then D := 1;
        Push(MkNum(RandNext * D));
      End;
End;

Procedure DFn32(N : PNode; Ctx : LongInt);
Var Q : QWord;
Begin
      Begin
        If Length(N^.L) > 0 Then Q := ValUInt(ArgN(N, 0)) Else Q := QWord(UnixMs);
        RandState := Q * 2862933555777941757 + 3037000493;
        RandSeeded := True;
        Push(MkUInt(Q));
      End;
End;

Procedure DFn33(N : PNode; Ctx : LongInt);
Var Base, K, Cnt, I : LongInt; A : PAV; Off : Int64;
Begin
      Begin
        A := EvalAV(N^.L[0], True);
        Base := PushArgs(N, 1);
        Cnt := SP - Base;
        If N^.I = biPush Then
        Begin
          AvReserve(A, AvLen(A) + Cnt);
          For K := Base To SP - 1 Do AvPushSV(A, SvNew(Stk[K]));
        End
        Else
        Begin
          AvUnshiftN(A, Cnt);
          For K := 0 To Cnt - 1 Do A^.Items[A^.Off + K] := SvNew(Stk[Base + K]);
        End;
        PopTo(Base);
        Push(MkInt(AvLen(A)));
      End;
End;

Procedure DFn34(N : PNode; Ctx : LongInt);
Var I : LongInt; A : PAV; Sv : PSV;
Begin
      Begin
        If Length(N^.L) > 0 Then A := EvalAV(N^.L[0], True)
        Else If (CurFrame <> Nil) And (CurFrame^.CV <> Nil) Then A := GvAV(GvUnder)
        Else A := GvAV(GvArgv);
        If N^.I = biPop Then Sv := AvPop(A) Else Sv := AvShift(A);
        If Sv = Nil Then Push(UndefV) Else Push(SvGet(Sv));
      End;
End;

Procedure DFn35(N : PNode; Ctx : LongInt);
Var Base, K, J, Cnt, L2 : LongInt; V : TValue; A : PAV; Names : TStrArr; Off, Len : Int64;
Begin
      Begin
        A := EvalAV(N^.L[0], True);
        Cnt := AvLen(A);
        If Length(N^.L) > 1 Then Off := ValInt(EvalS(N^.L[1])) Else Off := 0;
        If Off < 0 Then Off := Off + Cnt;
        If Off > Cnt Then Off := Cnt;
        If Off < 0 Then DieStr('Modification of non-creatable array value attempted, subscript ' + IntToStr(Off));
        If Length(N^.L) > 2 Then
        Begin
          Len := ValInt(EvalS(N^.L[2]));
          If Len < 0 Then Len := Cnt - Off + Len;
          If Len < 0 Then Len := 0;
        End
        Else Len := Cnt - Off;
        If Off + Len > Cnt Then Len := Cnt - Off;
        Base := PushArgs(N, 3);
        L2 := SP - Base;
        { elements retires }
        For K := 0 To Len - 1 Do Push(SvGet(AvFetch(A, Off + K)));
        { nouveau contenu }
        SetLength(Names, 0);
        J := Cnt - Len + L2;
        If L2 > Len Then
        Begin
          AvReserve(A, J);
          For K := Cnt - 1 DownTo Off + Len Do A^.Items[A^.Off + K + L2 - Len] := A^.Items[A^.Off + K];
        End
        Else If L2 < Len Then
        Begin
          For K := Off + Len To Cnt - 1 Do A^.Items[A^.Off + K - (Len - L2)] := A^.Items[A^.Off + K];
          For K := J To Cnt - 1 Do A^.Items[A^.Off + K] := Nil;
        End;
        A^.Cnt := J;
        For K := 0 To L2 - 1 Do A^.Items[A^.Off + Off + K] := SvNew(Stk[Base + K]);
        { garder seulement les elements retires sur la pile }
        For K := 0 To Len - 1 Do Stk[Base + K] := Stk[Base + L2 + K];
        PopTo(Base + Len);
        If Ctx <> cxList Then
        Begin
          If Len > 0 Then V := Stk[SP - 1] Else V := UndefV;
          PopTo(Base);
          Push(V);
        End;
      End;
End;

Procedure DFn36(N : PNode; Ctx : LongInt);
Begin
DoSort(N, Ctx);
End;

Procedure DFn37(N : PNode; Ctx : LongInt);
Begin
DoMapGrep(N, Ctx);
End;

Procedure DFn38(N : PNode; Ctx : LongInt);
Var K, Cnt, I : LongInt; V : TValue; A : PAV; H : PHV; X : PNode; P : LongInt;
Begin
      Begin
        X := N^.L[0];
        If IsArrayNode(X) Then
        Begin
          A := EvalAV(X, True);
          If N^.I = biEach Then
          Begin
            DieStr('each sur un tableau n''est pas pris en charge');
          End;
          If Ctx <> cxList Then Begin Push(MkInt(AvLen(A))); Exit; End;
          For K := 0 To AvLen(A) - 1 Do
            If N^.I = biKeys Then Push(MkInt(K)) Else PushAlias(AvFetchLV(A, K));
          Exit;
        End;
        If IsHashNode(X) Then H := EvalHV(X, True)
        Else
        Begin
          V := Deref(EvalS(X));
          If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then
          Begin
            A := PAV(V.P);
            If Ctx <> cxList Then Begin Push(MkInt(AvLen(A))); Exit; End;
            For K := 0 To AvLen(A) - 1 Do If N^.I = biKeys Then Push(MkInt(K)) Else Push(SvGet(AvFetch(A, K)));
            Exit;
          End;
          H := DerefHV(V, N, False);
        End;
        If H = Nil Then
        Begin
          If Ctx <> cxList Then Push(MkInt(0));
          Exit;
        End;
        If N^.I = biEach Then
        Begin
          While (H^.Iter < H^.Used) And (H^.Vals[H^.Iter] = Nil) Do Inc(H^.Iter);
          If H^.Iter >= H^.Used Then
          Begin
            H^.Iter := 0;
            If Ctx = cxScalar Then Push(UndefV);
            Exit;
          End;
          Push(MkStr(H^.Keys[H^.Iter]));
          If Ctx = cxList Then Push(SvGet(H^.Vals[H^.Iter]));
          Inc(H^.Iter);
          Exit;
        End;
        H^.Iter := 0;
        If Ctx <> cxList Then
        Begin
          Push(MkInt(H^.Cnt));
          Exit;
        End;
        For K := 0 To H^.Used - 1 Do
          If H^.Vals[K] <> Nil Then
          Begin
            If N^.I = biKeys Then Push(MkStr(H^.Keys[K])) Else PushAlias(H^.Vals[K]);
          End;
      End;
End;

Procedure DFn39(N : PNode; Ctx : LongInt);
Var Base, K, Cnt, I : LongInt; V : TValue; A : PAV; H : PHV; Sv : PSV; X : PNode; Off : Int64;
Begin
      Begin
        X := N^.L[0];
        If X^.Op = opLocal Then X := X^.A;
        Case X^.Op Of
          opHElem :
            Begin
              H := EvalHV(X^.A, False);
              If H = Nil Then Begin Push(UndefV); Exit; End;
              Sv := HvDelete(H, HashKey(X^.B));
              If Sv = Nil Then Push(UndefV) Else Push(SvGet(Sv));
            End;
          opHSlice :
            Begin
              H := EvalHV(X^.A, False);
              Base := SP;
              EvalL(X^.B, False);
              Cnt := SP - Base;
              For K := 0 To Cnt - 1 Do
              Begin
                Sv := Nil;
                If H <> Nil Then Sv := HvDelete(H, ValStr(Stk[Base + K]));
                If Sv = Nil Then Stk[Base + K] := UndefV Else Stk[Base + K] := SvGet(Sv);
              End;
              If Ctx <> cxList Then
              Begin
                If Cnt > 0 Then V := Stk[SP - 1] Else V := UndefV;
                PopTo(Base);
                Push(V);
              End;
            End;
          opElem :
            Begin
              A := EvalAV(X^.A, False);
              If A = Nil Then Begin Push(UndefV); Exit; End;
              I := ElemIndex(A, X^.B);
              Sv := AvFetch(A, I);
              If Sv = Nil Then Push(UndefV) Else Push(SvGet(Sv));
              If (I >= 0) And (I < AvLen(A)) Then
              Begin
                If I = AvLen(A) - 1 Then
                Begin
                  AvPop(A);
                  While (AvLen(A) > 0) And (A^.Items[A^.Off + AvLen(A) - 1] = Nil) Do AvPop(A);
                End
                Else A^.Items[A^.Off + I] := Nil;
              End;
            End;
        Else
          DieStr('delete argument is not a HASH or ARRAY element or slice');
        End;
      End;
End;

Procedure DFn40(N : PNode; Ctx : LongInt);
Var K, I : LongInt; V : TValue; S : AnsiString; A : PAV; H : PHV; X : PNode; G : PGV; Off : Int64;
Begin
      Begin
        X := N^.L[0];
        Case X^.Op Of
          opHElem :
            Begin
              H := EvalHV(X^.A, X^.A^.Op = opRv2Hv);
              If H = Nil Then Push(MkBool(False)) Else Push(MkBool(HvFind(H, HashKey(X^.B)) >= 0));
            End;
          opElem :
            Begin
              A := EvalAV(X^.A, X^.A^.Op = opRv2Av);
              If A = Nil Then Push(MkBool(False))
              Else
              Begin
                I := ElemIndex(A, X^.B);
                Push(MkBool((I >= 0) And (I < AvLen(A)) And (A^.Items[A^.Off + I] <> Nil)));
              End;
            End;
          opCall :
            Begin
              G := PGV(X^.Cache);
              Push(MkBool((G^.Cv <> Nil)));
            End;
          opCallRef :
            Begin
              V := Deref(EvalS(X^.A));
              If V.K = vkStr Then
              Begin
                G := SymFind(QualifyRun(V.S));
                Push(MkBool((G <> Nil) And (G^.Cv <> Nil)));
              End
              Else Push(MkBool(V.K = vkRef));
            End;
        Else
          DieStr('exists argument is not a HASH or ARRAY element or a subroutine');
        End;
      End;
End;

Procedure DFn41(N : PNode; Ctx : LongInt);
Var Base, K, Cnt : LongInt; V : TValue; S : AnsiString;
Begin
      Begin
        Base := PushArgs(N, 0);
        Cnt := SP - Base;
        If (Cnt = 1) And (Deref(Stk[Base]).K = vkRef) Then
        Begin
          V := Deref(Stk[Base]);
          PopTo(Base);
          DieValue(V);
        End;
        S := JoinStk(Base, '');
        PopTo(Base);
        If S = '' Then
        Begin
          V := SvGet(GvSV(GvAt));
          If V.K = vkRef Then DieValue(V);
          If ValStr(V) <> '' Then S := ValStr(V) + #9 + '...propagated' + LocStr
          Else S := 'Died';
        End;
        DieStr(S);
      End;
End;

Procedure DFn42(N : PNode; Ctx : LongInt);
Var Base : LongInt; V : TValue; S : AnsiString;
Begin
      Begin
        Base := PushArgs(N, 0);
        S := JoinStk(Base, '');
        PopTo(Base);
        If S = '' Then
        Begin
          V := SvGet(GvSV(GvAt));
          If ValStr(V) <> '' Then S := ValStr(V) + #9 + '...caught' + LocStr
          Else S := 'Warning: something''s wrong';
        End;
        WarnStr(S);
        Push(MkInt(1));
      End;
End;

Procedure DFn43(N : PNode; Ctx : LongInt);
Var Base, K, I : LongInt; V : TValue; S : AnsiString; A : PAV; F : PIO;
Begin
      Begin
        If N^.A <> Nil Then F := NodeIO(N^.A, False) Else F := DefaultOut;
        If N^.I = biPrintf Then S := SprintfNode(N, 0)
        Else
        Begin
          If Length(N^.L) = 0 Then S := ValStr(SvGet(GvSV(GvUnder)))
          Else
          Begin
            Base := PushArgs(N, 0);
            V := SvGet(GvSV(GvComma));
            If V.K = vkUndef Then S := JoinStk(Base, '') Else S := JoinStk(Base, ValStr(V));
            PopTo(Base);
          End;
          If N^.I = biSay Then S := S + #10
          Else
          Begin
            V := SvGet(GvSV(GvOrs));
            If V.K <> vkUndef Then S := S + ValStr(V);
          End;
        End;
        If F = Nil Then
        Begin
          OsErrNo := 9;
          Push(MkBool(False));
          Exit;
        End;
        Push(MkBool(IoWrite(F, S)));
      End;
End;

Procedure DFn44(N : PNode; Ctx : LongInt);
Begin
Push(MkBool(DoOpen(N)));
End;

Procedure DFn45(N : PNode; Ctx : LongInt);
Var A : PAV; F : PIO;
Begin
      Begin
        If Length(N^.L) = 0 Then F := DefaultOut Else F := NodeIO(N^.L[0], False);
        If F = Nil Then Push(MkBool(False))
        Else
        Begin
          { close remet $. a zero (close ARGV entre deux fichiers) }
          F^.Line := 0;
          Push(MkBool(IoClose(F)));
        End;
      End;
End;

Procedure DFn46(N : PNode; Ctx : LongInt);
Var S : AnsiString; F : PIO;
Begin
      Begin
        F := NodeIO(N^.L[0], False);
        If F = Nil Then Begin Push(MkBool(False)); Exit; End;
        If Length(N^.L) > 1 Then S := ValStr(EvalS(N^.L[1])) Else S := ':raw';
        IoFlush(F);
        F^.Binary := Pos(':crlf', S) = 0;
        Push(MkInt(1));
      End;
End;

Procedure DFn47(N : PNode; Ctx : LongInt);
Var J : LongInt; F : PIO; Ok : Boolean;
Begin
      Begin
        If Length(N^.L) = 0 Then
        Begin
          If N^.J = 1 Then
          Begin
            { eof() : fin de tous les fichiers de <> }
            F := GvIO(GvArgvFH);
            If (F^.Mode = 0) And Not ArgvStarted Then ArgvNext;
            Ok := IoEof(F);
            While Ok And (AvLen(GvAV(GvArgv)) > 0) Do
            Begin
              If Not ArgvNext Then Break;
              Ok := IoEof(F);
            End;
            Push(MkBool(Ok));
            Exit;
          End;
          F := LastReadIO;
        End
        Else F := NodeIO(N^.L[0], False);
        If F = Nil Then Push(MkInt(1))
        Else If (F = GvArgvFH^.Io) And (F^.Mode = 0) And Not ArgvStarted Then
        Begin
          ArgvNext;
          Push(MkBool(IoEof(F)));
        End
        Else Push(MkBool(IoEof(F)));
      End;
End;

Procedure DFn48(N : PNode; Ctx : LongInt);
Var S : AnsiString; F : PIO;
Begin
      Begin
        If Length(N^.L) = 0 Then F := GvIO(GvArgvFH) Else F := NodeIO(N^.L[0], False);
        If F = Nil Then Begin If Ctx = cxScalar Then Push(UndefV); Exit; End;
        If (F = GvArgvFH^.Io) And (F^.Mode = 0) And Not ArgvStarted Then
          If Not ArgvNext Then Begin If Ctx = cxScalar Then Push(UndefV); Exit; End;
        If Ctx = cxList Then
        Begin
          While ReadRecord(F, S) Do Push(MkStr(S));
        End
        Else If ReadRecord(F, S) Then Push(MkStr(S)) Else Push(UndefV);
      End;
End;

Procedure DFn49(N : PNode; Ctx : LongInt);
Var S : AnsiString; F : PIO;
Begin
      Begin
        If Length(N^.L) = 0 Then F := GvStdin^.Io Else F := NodeIO(N^.L[0], False);
        If (F <> Nil) And (IoReadN(F, 1, S) > 0) Then Push(MkStr(S)) Else Push(UndefV);
      End;
End;

Procedure DFn50(N : PNode; Ctx : LongInt);
Var K, I : LongInt; S, T : AnsiString; Sv : PSV; F : PIO; Off, Len : Int64;
Begin
      Begin
        F := NodeIO(N^.L[0], False);
        Sv := EvalLV(N^.L[1]);
        Len := ValInt(EvalS(N^.L[2]));
        If Length(N^.L) > 3 Then Off := ValInt(EvalS(N^.L[3])) Else Off := 0;
        If F = Nil Then Begin Push(UndefV); Exit; End;
        If N^.I = biSysread Then IoFlush(F);
        K := IoReadN(F, Len, T);
        If K < 0 Then Begin Push(UndefV); Exit; End;
        S := SvStr(Sv);
        If Off < 0 Then Off := Off + Length(S);
        If Off > Length(S) Then S := S + RepStr(#0, Off - Length(S));
        SvSet(Sv, MkStr(Copy(S, 1, Off) + T));
        Push(MkInt(K));
      End;
End;

Procedure DFn51(N : PNode; Ctx : LongInt);
Var S : AnsiString; F : PIO;
Begin
      Begin
        F := NodeIO(N^.L[0], False);
        S := ValStr(EvalS(N^.L[1]));
        If Length(N^.L) > 2 Then S := Copy(S, 1, ValInt(EvalS(N^.L[2])));
        If (F = Nil) Then Begin Push(UndefV); Exit; End;
        If IoWrite(F, S) And IoFlush(F) Then Push(MkInt(Length(S))) Else Push(UndefV);
      End;
End;

Procedure DFn52(N : PNode; Ctx : LongInt);
Var K : LongInt; F : PIO; II : Int64;
Begin
      Begin
        F := NodeIO(N^.L[0], False);
        II := ValInt(EvalS(N^.L[1]));
        K := ValInt(EvalS(N^.L[2]));
        If F = Nil Then Begin Push(MkBool(False)); Exit; End;
        IoFlush(F);
        F^.RBuf := '';
        F^.RPos := 1;
        F^.UnRead := '';
        F^.IsEof := False;
        If F^.MemSv <> Nil Then
        Begin
          If K = 0 Then F^.MemPos := II
          Else If K = 1 Then F^.MemPos := F^.MemPos + II
          Else F^.MemPos := Length(SvStr(F^.MemSv)) + II;
          Push(MkInt(1));
        End
        Else Push(MkBool(OsSeek(F^.Fd, II, K) >= 0));
      End;
End;

Procedure DFn53(N : PNode; Ctx : LongInt);
Var F : PIO;
Begin
      Begin
        If Length(N^.L) = 0 Then F := LastReadIO Else F := NodeIO(N^.L[0], False);
        If (F = Nil) Or (F^.Mode = 0) Then Push(MkInt(-1))
        Else If F^.MemSv <> Nil Then Push(MkInt(F^.MemPos - IoAvail(F)))
        Else Push(MkInt(OsSeek(F^.Fd, 0, 1) - IoAvail(F) + Length(F^.WBuf)));
      End;
End;

Procedure DFn54(N : PNode; Ctx : LongInt);
Var F : PIO;
Begin
      Begin
        If Length(N^.L) = 0 Then F := Nil Else F := NodeIO(N^.L[0], False);
        If F = Nil Then Push(UndefV)
        Else If F = GvStdin^.Io Then Push(MkInt(0))
        Else If F = GvStdout^.Io Then Push(MkInt(1))
        Else If F = GvStderr^.Io Then Push(MkInt(2))
        Else If F^.Mode <> 0 Then Push(MkInt(3 + (F^.Fd And 255))) Else Push(UndefV);
      End;
End;

Procedure DFn55(N : PNode; Ctx : LongInt);
Var K : LongInt; S : AnsiString; Sv : PSV; F : PIO; X : PNode; G : PGV; Names : TStrArr; Kinds : TIntArr;
Begin
      Begin
        X := N^.L[0];
        If X^.Op = opGlob Then F := GvIO(PGV(X^.Cache))
        Else If IsLvalNode(X) Then
        Begin
          Sv := EvalLV(X);
          If SvGet(Sv).K = vkUndef Then
          Begin
            G := NewAnonGV('main::' + X^.S);
            SvSet(Sv, MkRef(G));
            F := GvIO(G);
          End
          Else F := ValIO(SvGet(Sv), True);
        End
        Else F := ValIO(EvalS(X), True);
        S := ValStr(EvalS(N^.L[1]));
        If IS_OS2 Then S := ReplaceAll(S, '/', '\');
        If (F <> Nil) And ListDir(S, Names, Kinds) Then
        Begin
          SetLength(F^.DirNames, Length(Names) + 2);
          F^.DirNames[0] := '.';
          F^.DirNames[1] := '..';
          For K := 0 To High(Names) Do F^.DirNames[K + 2] := Names[K];
          F^.DirPos := 0;
          F^.IsDir := True;
          Push(MkInt(1));
        End
        Else
        Begin
          If OsErrNo = 0 Then OsErrNo := 2;
          Push(MkBool(False));
        End;
      End;
End;

Procedure DFn56(N : PNode; Ctx : LongInt);
Var F : PIO;
Begin
      Begin
        F := NodeIO(N^.L[0], False);
        If (F = Nil) Or Not F^.IsDir Then Begin If Ctx = cxScalar Then Push(UndefV); Exit; End;
        If Ctx = cxList Then
        Begin
          While F^.DirPos < Length(F^.DirNames) Do
          Begin
            Push(MkStr(F^.DirNames[F^.DirPos]));
            Inc(F^.DirPos);
          End;
        End
        Else If F^.DirPos < Length(F^.DirNames) Then
        Begin
          Push(MkStr(F^.DirNames[F^.DirPos]));
          Inc(F^.DirPos);
        End
        Else Push(UndefV);
      End;
End;

Procedure DFn57(N : PNode; Ctx : LongInt);
Var I : LongInt; F : PIO;
Begin
      Begin
        F := NodeIO(N^.L[0], False);
        If (F <> Nil) And F^.IsDir Then
        Begin
          If N^.I = biClosedir Then Begin F^.IsDir := False; SetLength(F^.DirNames, 0); End;
          F^.DirPos := 0;
          Push(MkInt(1));
        End
        Else Push(MkBool(False));
      End;
End;

Procedure DFn58(N : PNode; Ctx : LongInt);
Var F : PIO;
Begin
Begin F := NodeIO(N^.L[0], False); If F <> Nil Then Push(MkInt(F^.DirPos)) Else Push(UndefV); End;
End;

Procedure DFn59(N : PNode; Ctx : LongInt);
Var F : PIO;
Begin
Begin F := NodeIO(N^.L[0], False); If F <> Nil Then F^.DirPos := ValInt(EvalS(N^.L[1])); Push(MkInt(1)); End;
End;

Procedure DFn60(N : PNode; Ctx : LongInt);
Var S : AnsiString; Ok : Boolean;
Begin
      Begin
        S := ArgStr(N, 0);
        If IS_OS2 Then S := ReplaceAll(S, '/', '\');
        OsErrNo := 0;
        If DirExists(S) Then Begin OsErrNo := 17; Push(MkBool(False)); End
        Else
        Begin
          Ok := MakeDir(S);
          If Not Ok And (OsErrNo = 0) Then OsErrNo := 2;
          Push(MkBool(Ok));
        End;
      End;
End;

Procedure DFn61(N : PNode; Ctx : LongInt);
Var S : AnsiString; Ok : Boolean;
Begin
      Begin
        S := ArgStr(N, 0);
        If IS_OS2 Then S := ReplaceAll(S, '/', '\');
        OsErrNo := 0;
        Ok := RemoveDir(S);
        If Not Ok And (OsErrNo = 0) Then OsErrNo := 2;
        Push(MkBool(Ok));
      End;
End;

Procedure DFn62(N : PNode; Ctx : LongInt);
Var Base, K, Cnt : LongInt; S : AnsiString;
Begin
      Begin
        Base := PushArgs(N, 0);
        If SP = Base Then Push(SvGet(GvSV(GvUnder)));
        Cnt := 0;
        For K := Base To SP - 1 Do
        Begin
          S := ValStr(Stk[K]);
          If IS_OS2 Then S := ReplaceAll(S, '/', '\');
          If FileExists(S) And RemoveFile(S) Then Inc(Cnt) Else If OsErrNo = 0 Then OsErrNo := 2;
        End;
        PopTo(Base);
        Push(MkInt(Cnt));
      End;
End;

Procedure DFn63(N : PNode; Ctx : LongInt);
Var S, T : AnsiString; Ok : Boolean;
Begin
      Begin
        S := ValStr(ArgN(N, 0));
        T := ValStr(ArgN(N, 1));
        If IS_OS2 Then Begin S := ReplaceAll(S, '/', '\'); T := ReplaceAll(T, '/', '\'); End;
        If IS_OS2 And FileExists(T) And (UpperS(S) <> UpperS(T)) Then RemoveFile(T);
        OsErrNo := 0;
        Ok := RenamePath(S, T);
        If Not Ok And (OsErrNo = 0) Then OsErrNo := 2;
        Push(MkBool(Ok));
      End;
End;

Procedure DFn64(N : PNode; Ctx : LongInt);
Var S : AnsiString;
Begin
      Begin
        If Length(N^.L) > 0 Then S := ValStr(ArgN(N, 0)) Else S := GetEnvVar('HOME');
        If IS_OS2 Then S := ReplaceAll(S, '/', '\');
        Push(MkBool(SetCwd(S)));
      End;
End;

Procedure DFn65(N : PNode; Ctx : LongInt);
Var S : AnsiString; F : PIO; X : PNode; St : TStatInfo; Ok : Boolean;
Begin
      Begin
        X := N^.L[0];
        If (X^.Op = opGlob) And (PGV(X^.Cache)^.Name = 'main::_') Then
        Begin
          St := LastStat;
          Ok := LastStatOk;
        End
        Else
        Begin
          If X^.Op = opGlob Then
          Begin
            F := PGV(X^.Cache)^.Io;
            If F <> Nil Then S := F^.Path Else S := '';
          End
          Else S := ValStr(EvalS(X));
          Ok := (S <> '') And OsStat(S, St);
          LastStat := St;
          LastStatOk := Ok;
        End;
        If Ok Then
        Begin
          If Ctx = cxList Then StatList(St, Ctx) Else Push(MkInt(1));
        End
        Else
        Begin
          If OsErrNo = 0 Then OsErrNo := 2;
          If Ctx <> cxList Then Push(MkBool(False));
        End;
      End;
End;

Procedure DFn66(N : PNode; Ctx : LongInt);
Var Base, Cnt : LongInt;
Begin
      Begin
        Base := PushArgs(N, 0);
        Cnt := SP - Base - 2;
        PopTo(Base);
        If Cnt < 0 Then Cnt := 0;
        Push(MkInt(Cnt));
      End;
End;

Procedure DFn67(N : PNode; Ctx : LongInt);
Var Base, K, Cnt : LongInt; II : Int64;
Begin
      Begin
        Base := PushArgs(N, 0);
        Cnt := 0;
        If SP > Base Then
        Begin
          II := ValInt(Stk[Base]);
          For K := Base + 1 To SP - 1 Do
            If FileExists(ValStr(Stk[K])) Or DirExists(ValStr(Stk[K])) Then
            Begin
              SetReadOnly(ValStr(Stk[K]), (II And $80) = 0, II);
              Inc(Cnt);
            End;
        End;
        PopTo(Base);
        Push(MkInt(Cnt));
      End;
End;

Procedure DFn68(N : PNode; Ctx : LongInt);
Var K, J, Cnt : LongInt; S, T : AnsiString; Names : TStrArr; C : PCV; P : LongInt;
Begin
      Begin
        S := ArgStr(N, 0);
        Cnt := GlobList(S, Names);
        If Ctx = cxList Then
        Begin
          For K := 0 To Cnt - 1 Do Push(MkStr(Names[K]));
        End
        Else
        Begin
          { glob scalaire : iteration comme <*.c> }
          If N^.J = 0 Then
          Begin
            T := '';
            For K := 0 To Cnt - 1 Do T := T + Names[K] + #0;
            N^.CacheS := T;
            N^.J := 2;
          End;
          If N^.CacheS = '' Then Begin N^.J := 0; Push(UndefV); End
          Else
          Begin
            P := Pos(#0, N^.CacheS);
            Push(MkStr(Copy(N^.CacheS, 1, P - 1)));
            N^.CacheS := Copy(N^.CacheS, P + 1, MaxLongInt);
          End;
        End;
      End;
End;

Procedure DFn69(N : PNode; Ctx : LongInt);
Var Base, K, J, Cnt, I : LongInt; Args : TStrArr;
Begin
      Begin
        Base := PushArgs(N, 0);
        Cnt := SP - Base;
        FlushAll;
        FlushAllObjs;
        SyncEnv;
        If Cnt = 1 Then K := ShellRun(ValStr(Stk[Base]), '', '')
        Else
        Begin
          SetLength(Args, Cnt);
          For J := 0 To Cnt - 1 Do Args[J] := ValStr(Stk[Base + J]);
          If Cnt = 0 Then K := -1 Else K := ProgRun(Args);
        End;
        PopTo(Base);
        SetChildStatus(K);
        If N^.I = biExec Then
        Begin
          If K < 0 Then Begin Push(MkBool(False)); Exit; End;
          ExitCode := K;
          ThrowExc(ekExit);
        End;
        Push(MkInt(ChildStatus));
      End;
End;

Procedure DFn70(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(NowSecs));
End;

Procedure DFn71(N : PNode; Ctx : LongInt);
Var D : Double;
Begin
      Begin
        D := (TickMs - StartTime * 0) / 1000.0;
        Push(MkNum(Int(ProcessMs / 10) / 100)); Push(MkNum(0)); Push(MkNum(0)); Push(MkNum(0));
      End;
End;

Procedure DFn72(N : PNode; Ctx : LongInt);
Var I : LongInt; II : Int64;
Begin
      Begin
        If Length(N^.L) > 0 Then II := ValInt(ArgN(N, 0)) Else II := NowSecs;
        TimeList(II, Ctx, N^.I = biGmtime);
        If Ctx = cxVoid Then ;
      End;
End;

Procedure DFn73(N : PNode; Ctx : LongInt);
Var D : Double;
Begin
      Begin
        If Length(N^.L) > 0 Then D := ValNum(ArgN(N, 0)) Else D := 1.0E9;
        FlushAll;
        SleepMs(Trunc(D * 1000));
        Push(MkInt(Trunc(D)));
      End;
End;

Procedure DFn74(N : PNode; Ctx : LongInt);
Begin
      Begin
        If Length(N^.L) > 0 Then ExitCode := ValInt(ArgN(N, 0)) Else ExitCode := 0;
        ThrowExc(ekExit);
      End;
End;

Procedure DFn75(N : PNode; Ctx : LongInt);
Var Base : LongInt; S : AnsiString;
Begin
      Begin
        Base := PushArgs(N, 0);
        S := DoPack(Base, SP - Base);
        PopTo(Base);
        Push(MkStr(S));
      End;
End;

Procedure DFn76(N : PNode; Ctx : LongInt);
Var S, T : AnsiString;
Begin
      Begin
        S := ValStr(ArgN(N, 0));
        If Length(N^.L) > 1 Then T := ValStr(ArgN(N, 1)) Else T := ValStr(SvGet(GvSV(GvUnder)));
        DoUnpack(S, T, Ctx);
      End;
End;

Procedure DFn77(N : PNode; Ctx : LongInt);
Var Sv : PSV;
Begin
      Begin
        If Length(N^.L) > 0 Then Sv := EvalLV(N^.L[0]) Else Sv := GvSV(GvUnder);
        If Sv^.Aux > 0 Then Push(MkInt((Sv^.Aux And $3FFFFFFF) - 1)) Else Push(UndefV);
      End;
End;

Procedure DFn78(N : PNode; Ctx : LongInt);
Begin
DoCaller(N, Ctx);
End;

Procedure DFn79(N : PNode; Ctx : LongInt);
Var K : LongInt; V : TValue; S : AnsiString;
Begin
      Begin
        If Length(N^.L) = 0 Then S := ValStr(SvGet(GvSV(GvUnder)))
        Else If N^.L[0]^.Op = opBareword Then S := ModuleToFile(N^.L[0]^.S)
        Else If (N^.L[0]^.Op = opCall) And (Length(N^.L[0]^.L) = 0) And ((N^.L[0]^.I And 7) = 0) Then S := ModuleToFile(N^.L[0]^.S2)
        Else
        Begin
          V := EvalS(N^.L[0]);
          If V.K In [vkInt, vkNum] Then Begin Push(MkInt(1)); Exit; End;
          S := ValStr(V);
          If (S <> '') And (S[1] = 'v') And (Length(S) > 1) And (S[2] In ['0'..'9']) Then Begin Push(MkInt(1)); Exit; End;
        End;
        RequireFile(S, True);
        Push(MkInt(1));
      End;
End;

Procedure DFn80(N : PNode; Ctx : LongInt);
Var K : LongInt; V : TValue; S, T : AnsiString; X : PNode; P : LongInt;
Begin
      Begin
        If Length(N^.L) >= 4 Then
        Begin
          V := ArgN(N, 3);
          If V.K <> vkUndef Then SleepMs(Trunc(ValNum(V) * 1000));
          Push(MkInt(0));
          Exit;
        End;
        If SelectedOut = GvStdout Then S := 'main::STDOUT' Else S := SelectedOut^.Name;
        If Length(N^.L) = 1 Then
        Begin
          X := N^.L[0];
          If X^.Op = opGlob Then SelectedOut := PGV(X^.Cache)
          Else
          Begin
            V := Deref(EvalS(X));
            If V.K = vkGlob Then SelectedOut := PGV(V.P)
            Else If (V.K = vkRef) And (PObj(V.P)^.Kind = okGV) Then SelectedOut := PGV(V.P)
            Else If V.K = vkStr Then
            Begin
              T := V.S;
              If StartsWith(T, 'main::') Then T := Copy(T, 7, MaxLongInt);
              If (T = 'STDOUT') Or (T = 'STDERR') Or (T = 'STDIN') Then SelectedOut := SymGet('main::' + T)
              Else SelectedOut := SymGet(QualifyRun(T));
            End;
          End;
        End;
        Push(MkStr(S));
      End;
End;

Procedure DFn81(N : PNode; Ctx : LongInt);
Var Pid, Code : LongInt;
Begin
  { wait / waitpid : seulement les pseudo-processus d'IPC::Open3 }
  If (N^.I = biWaitpid) And (Length(N^.L) > 0) Then Pid := ValInt(ArgN(N, 0)) Else Pid := -1;
  If TakePseudoPid(Pid, Code) Then
  Begin
    SetChildStatus(Code);
    Push(MkInt(Pid));
  End
  Else Push(MkInt(-1));
End;

Procedure DFn82(N : PNode; Ctx : LongInt);
Begin
      Begin
        OsErrNo := 38;
        Push(UndefV);
      End;
End;

Procedure DFn83(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(0));
End;

Procedure DFn84(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(18));
End;

Procedure DFn85(N : PNode; Ctx : LongInt);
Var K, J, I : LongInt; S : AnsiString; Q : QWord; Off : Int64;
Begin
      Begin
        S := ValStr(ArgN(N, 0));
        Off := ValInt(ArgN(N, 1));
        K := ValInt(ArgN(N, 2));
        Q := 0;
        If K >= 8 Then
        Begin
          J := K Div 8;
          For I := 0 To J - 1 Do
            If Off * J + I < Length(S) Then Q := (Q Shl 8) Or Ord(S[Off * J + I + 1]) Else Q := Q Shl 8;
        End
        Else
        Begin
          I := (Off * K) Div 8;
          If I < Length(S) Then Q := (Ord(S[I + 1]) Shr ((Off * K) Mod 8)) And ((1 Shl K) - 1);
        End;
        Push(MkUInt(Q));
      End;
End;

Procedure DFn86(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(0));
End;

Procedure DFn87(N : PNode; Ctx : LongInt);
Var K : LongInt; V : TValue; S : AnsiString; G : PGV; C : PCV; P : LongInt;
Begin
      Begin
        V := ArgN(N, 0);
        C := Nil;
        If (V.K = vkRef) And (PObj(V.P)^.Kind = okCV) Then C := PCV(V.P)
        Else
        Begin
          S := ValStr(V);
          If StartsWith(S, '&') Then S := Copy(S, 2, MaxLongInt);
          G := SymFind(QualifyRun(S));
          If G <> Nil Then C := G^.Cv;
        End;
        If (C <> Nil) And C^.HasProto Then Push(MkStr(C^.Proto)) Else Push(UndefV);
      End;
End;

Procedure DFn88(N : PNode; Ctx : LongInt);
Begin
      Begin
        OsErrNo := 38;
        Push(MkBool(False));
      End;
End;

Procedure DFn89(N : PNode; Ctx : LongInt);
Begin
Begin OsErrNo := 22; Push(UndefV); End;
End;

Procedure DFn90(N : PNode; Ctx : LongInt);
Begin
      Begin
        Push(MkBool(False));
      End;
End;

Procedure DFn91(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(1));
End;

Procedure DFn92(N : PNode; Ctx : LongInt);
Var K : LongInt; S, T : AnsiString; Sv : PSV; F : PIO; X : PNode; G : PGV;
Begin
      Begin
        X := N^.L[0];
        If IsLvalNode(X) Then
        Begin
          Sv := EvalLV(X);
          G := NewAnonGV('main::' + X^.S);
          SvSet(Sv, MkRef(G));
          F := GvIO(G);
        End
        Else F := NodeIO(X, True);
        S := ValStr(ArgN(N, 1));
        K := ValInt(ArgN(N, 2));
        If (K And 3) = 0 Then T := '<'
        Else If (K And $400) <> 0 Then T := '>>'
        Else If (K And $200) <> 0 Then T := '>'
        Else If (K And $40) <> 0 Then Begin If FileExists(S) Then T := '+<' Else T := '>'; End
        Else T := '+<';
        Push(MkBool(OpenPath(F, T, S)));
      End;
End;

Procedure DFn93(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(1));
End;

Procedure DFn94(N : PNode; Ctx : LongInt);
Var S, T : AnsiString; Q : QWord;
Begin
      Begin
        S := ValStr(ArgN(N, 0));
        T := ValStr(ArgN(N, 1));
        Q := StrHash(Copy(T, 1, 2) + S);
        Push(MkStr(Copy(T, 1, 2) + UIntToBase(Q, 16, False)));
      End;
End;

Procedure DFn95(N : PNode; Ctx : LongInt);
Var S : AnsiString;
Begin
      Begin
        S := GetEnvVar('USER');
        If S = '' Then S := GetEnvVar('USERNAME');
        If S = '' Then Push(UndefV) Else Push(MkStr(S));
      End;
End;

Procedure DFn96(N : PNode; Ctx : LongInt);
Begin
If Ctx = cxScalar Then Push(UndefV);
End;

Procedure DFn97(N : PNode; Ctx : LongInt);
Begin
DieStr('evalbytes n''est pas pris en charge');
End;

Procedure DFn98(N : PNode; Ctx : LongInt);
Begin
Push(MkInt(1));
End;

Procedure DFn99(N : PNode; Ctx : LongInt);
Var I : LongInt;
Begin
DieStr(BiName(N^.I) + ' n''est pas pris en charge par Zero Perl');
End;

Procedure DFn100(N : PNode; Ctx : LongInt);
Var I : LongInt;
Begin
    DieStr('Fonction integree non prise en charge : ' + BiName(N^.I));
End;

Procedure DoFuncDisp(N : PNode; Ctx : LongInt);
Begin
  Case N^.I Of
    biLength : DFn0(N, Ctx);
    biDefined : DFn1(N, Ctx);
    biUndef : DFn2(N, Ctx);
    biScalar : DFn3(N, Ctx);
    biRef : DFn4(N, Ctx);
    biBless : DFn5(N, Ctx);
    biWantarray : DFn6(N, Ctx);
    biSubstr : DFn7(N, Ctx);
    biIndex, biRindex : DFn8(N, Ctx);
    biUc : DFn9(N, Ctx);
    biLc, biFc : DFn10(N, Ctx);
    biUcfirst : DFn11(N, Ctx);
    biLcfirst : DFn12(N, Ctx);
    biQuotemeta : DFn13(N, Ctx);
    biSprintf : DFn14(N, Ctx);
    biJoin : DFn15(N, Ctx);
    biSplit : DFn16(N, Ctx);
    biReverse : DFn17(N, Ctx);
    biChomp : DFn18(N, Ctx);
    biChop : DFn19(N, Ctx);
    biChr : DFn20(N, Ctx);
    biOrd : DFn21(N, Ctx);
    biHex, biOct : DFn22(N, Ctx);
    biAbs : DFn23(N, Ctx);
    biInt : DFn24(N, Ctx);
    biSqrt : DFn25(N, Ctx);
    biSin : DFn26(N, Ctx);
    biCos : DFn27(N, Ctx);
    biAtan2 : DFn28(N, Ctx);
    biExp : DFn29(N, Ctx);
    biLog : DFn30(N, Ctx);
    biRand : DFn31(N, Ctx);
    biSrand : DFn32(N, Ctx);
    biPush, biUnshift : DFn33(N, Ctx);
    biPop, biShift : DFn34(N, Ctx);
    biSplice : DFn35(N, Ctx);
    biSort : DFn36(N, Ctx);
    biMap, biGrep : DFn37(N, Ctx);
    biKeys, biValues, biEach : DFn38(N, Ctx);
    biDelete : DFn39(N, Ctx);
    biExists : DFn40(N, Ctx);
    biDie : DFn41(N, Ctx);
    biWarn : DFn42(N, Ctx);
    biPrint, biSay, biPrintf : DFn43(N, Ctx);
    biOpen : DFn44(N, Ctx);
    biClose : DFn45(N, Ctx);
    biBinmode : DFn46(N, Ctx);
    biEof : DFn47(N, Ctx);
    biReadline : DFn48(N, Ctx);
    biGetc : DFn49(N, Ctx);
    biRead, biSysread : DFn50(N, Ctx);
    biSyswrite : DFn51(N, Ctx);
    biSeek, biSysseek : DFn52(N, Ctx);
    biTell : DFn53(N, Ctx);
    biFileno : DFn54(N, Ctx);
    biOpendir : DFn55(N, Ctx);
    biReaddir : DFn56(N, Ctx);
    biClosedir, biRewinddir : DFn57(N, Ctx);
    biTelldir : DFn58(N, Ctx);
    biSeekdir : DFn59(N, Ctx);
    biMkdir : DFn60(N, Ctx);
    biRmdir : DFn61(N, Ctx);
    biUnlink : DFn62(N, Ctx);
    biRename : DFn63(N, Ctx);
    biChdir : DFn64(N, Ctx);
    biStat, biLstat : DFn65(N, Ctx);
    biUtime, biChown : DFn66(N, Ctx);
    biChmod : DFn67(N, Ctx);
    biGlob : DFn68(N, Ctx);
    biSystem, biExec : DFn69(N, Ctx);
    biTime : DFn70(N, Ctx);
    biTimes : DFn71(N, Ctx);
    biLocaltime, biGmtime : DFn72(N, Ctx);
    biSleep : DFn73(N, Ctx);
    biExit : DFn74(N, Ctx);
    biPack : DFn75(N, Ctx);
    biUnpack : DFn76(N, Ctx);
    biPos : DFn77(N, Ctx);
    biCaller : DFn78(N, Ctx);
    biRequire : DFn79(N, Ctx);
    biSelect : DFn80(N, Ctx);
    biWait, biWaitpid : DFn81(N, Ctx);
    biFork : DFn82(N, Ctx);
    biKill : DFn83(N, Ctx);
    biUmask : DFn84(N, Ctx);
    biVec : DFn85(N, Ctx);
    biLock, biStudy, biAlarm, biBreak : DFn86(N, Ctx);
    biPrototype : DFn87(N, Ctx);
    biLink, biSymlink, biPipe, biChroot, biIoctl, biFcntl, biSyscall : DFn88(N, Ctx);
    biReadlink : DFn89(N, Ctx);
    biTruncate : DFn90(N, Ctx);
    biFlock : DFn91(N, Ctx);
    biSysopen : DFn92(N, Ctx);
    biGetppid : DFn93(N, Ctx);
    biCrypt : DFn94(N, Ctx);
    biGetlogin : DFn95(N, Ctx);
    biGetpwnam, biGetpwuid, biGetgrnam : DFn96(N, Ctx);
    biEvalbytes : DFn97(N, Ctx);
    biReset : DFn98(N, Ctx);
    biFormline, biDump : DFn99(N, Ctx);
  Else
    DFn100(N, Ctx);
  End;
End;

Procedure DoFunc(N : PNode; Ctx : LongInt);
Begin
  DoFuncDisp(N, Ctx);
End;

{ ---- modules ecrits en Perl (source dans le programme) ---- }

Procedure ZA(Var S : AnsiString; Const T : AnsiString);
Begin
  S := S + T;
End;

Procedure ModSrc0(Var S : AnsiString);
{ Carp.pm }
Begin
  S := '';
  ZA(S, 'package Carp;'#10'our $VERSION = ''1.54'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(confess croak carp);'#10'our @EXPORT_OK = qw(cluck verbose longmess shortmess);'#10'our $Verbose = 0;'#10'our $CarpLevel = 0;'#10);
  ZA(S, 'our %Internal = (Carp => 1, Exporter => 1);'#10'our %CarpInternal = (Carp => 1, warnings => 1);'#10#10'sub _fmt_args {'#10);
  ZA(S, '    my @a = map { !defined($_) ? ''undef'' : ref($_) ? "$_" : /^-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?$/ ? $_ : "''" . $_ . "''" } @_;'#10'    return join('', '', @a);'#10'}'#10#10'sub longmess {'#10);
  ZA(S, '    my $msg = join('''', @_);'#10'    my $i = 1;'#10'    my @c = caller($i);'#10'    my $out = $msg;'#10'    $out .= " at $c[1] line $c[2].\n" if @c;'#10'    $i++;'#10'    while (my @f = caller($i)) {'#10);
  ZA(S, '        my $sub = $f[3];'#10'        $out .= "\t$sub called at $f[1] line $f[2]\n";'#10'        $i++;'#10'    }'#10'    return $out;'#10'}'#10#10'sub shortmess {'#10'    my $msg = join('''', @_);'#10);
  ZA(S, '    return longmess($msg) if $Verbose;'#10'    my $i = 1;'#10'    my $pkg = (caller(1))[0];'#10'    $pkg = ''main'' unless defined $pkg;'#10'    my @c;'#10'    while (my @f = caller($i)) {'#10'        @c = @f;'#10);
  ZA(S, '        last if $f[0] ne $pkg && !$Internal{$f[0]} && !$CarpInternal{$f[0]};'#10'        $i++;'#10'    }'#10'    @c = caller(1) unless @c;'#10'    return "$msg at $c[1] line $c[2].\n" if @c;'#10'    return "$msg\n";'#10'}'#10#10);
  ZA(S, 'sub croak   { die shortmess(@_) }'#10'sub confess { die longmess(@_) }'#10'sub carp    { warn shortmess(@_) }'#10'sub cluck   { warn longmess(@_) }'#10'sub verbose { $Verbose = 1 }'#10'1;'#10#10);
End;

Procedure ModSrc1(Var S : AnsiString);
{ Data/Dumper.pm }
Begin
  S := '';
  ZA(S, 'package Data::Dumper;'#10'our $VERSION = ''2.188'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = (''Dumper'');'#10'our @EXPORT_OK = qw(DumperX);'#10'our $Indent = 2;'#10'our $Sortkeys = 0;'#10'our $Terse = 0;'#10);
  ZA(S, 'our $Useqq = 0;'#10'our $Maxdepth = 0;'#10'our $Pair = '' => '';'#10'our $Quotekeys = 1;'#10'our $Trailingcomma = 0;'#10'our $Purity = 0;'#10'our $Deepcopy = 0;'#10'our $Varname = ''VAR'';'#10#10'sub Dumper {'#10);
  ZA(S, '    return _dump([@_], [], $Indent, $Sortkeys, $Terse, $Useqq, $Maxdepth, $Pair, $Quotekeys, $Trailingcomma);'#10'}'#10'sub DumperX { return Dumper(@_) }'#10#10'sub new {'#10'    my ($class, $vals, $names) = @_;'#10);
  ZA(S, '    $names = [] unless defined $names;'#10'    my $s = { todump => $vals, names => $names, indent => $Indent, sortkeys => $Sortkeys,'#10'              terse => $Terse, useqq => $Useqq, maxdepth => $Maxdepth, pair => $Pair,'#10);
  ZA(S, '              quotekeys => $Quotekeys, trailingcomma => $Trailingcomma };'#10'    return bless $s, $class;'#10'}'#10#10'sub Dump {'#10'    my $s = shift;'#10'    $s = $s->new(@_) unless ref $s;'#10);
  ZA(S, '    return _dump($s->{todump}, $s->{names}, $s->{indent}, $s->{sortkeys}, $s->{terse},'#10'                 $s->{useqq}, $s->{maxdepth}, $s->{pair}, $s->{quotekeys}, $s->{trailingcomma});'#10'}'#10#10'sub _acc {'#10);
  ZA(S, '    my ($s, $k, @v) = @_;'#10'    if (@v) { $s->{$k} = $v[0]; return $s }'#10'    return $s->{$k};'#10'}'#10'sub Indent        { my $s = shift; _acc($s, ''indent'', @_) }'#10);
  ZA(S, 'sub Sortkeys      { my $s = shift; _acc($s, ''sortkeys'', @_) }'#10'sub Terse         { my $s = shift; _acc($s, ''terse'', @_) }'#10'sub Useqq         { my $s = shift; _acc($s, ''useqq'', @_) }'#10);
  ZA(S, 'sub Maxdepth      { my $s = shift; _acc($s, ''maxdepth'', @_) }'#10'sub Pair          { my $s = shift; _acc($s, ''pair'', @_) }'#10'sub Quotekeys     { my $s = shift; _acc($s, ''quotekeys'', @_) }'#10);
  ZA(S, 'sub Trailingcomma { my $s = shift; _acc($s, ''trailingcomma'', @_) }'#10'sub Purity        { my $s = shift; _acc($s, ''purity'', @_) }'#10'sub Deepcopy      { my $s = shift; _acc($s, ''deepcopy'', @_) }'#10);
  ZA(S, 'sub Varname       { my $s = shift; _acc($s, ''varname'', @_) }'#10'sub Names         { my $s = shift; _acc($s, ''names'', @_) }'#10'sub Values        { my $s = shift; _acc($s, ''todump'', @_) }'#10);
  ZA(S, 'sub Reset         { return $_[0] }'#10'1;'#10#10);
End;

Procedure ModSrc2(Var S : AnsiString);
{ Digest/MD5.pm }
Begin
  S := '';
  ZA(S, 'package Digest::MD5;'#10'our $VERSION = ''2.58'';'#10'sub new { my $class = shift; return bless { data => '''' }, ref($class) || $class }'#10'sub reset { $_[0]{data} = ''''; return $_[0] }'#10);
  ZA(S, 'sub add { my $s = shift; $s->{data} .= join('''', @_); return $s }'#10'sub addfile { my ($s, $fh) = @_; local $/; my $d = <$fh>; $s->{data} .= $d if defined $d; return $s }'#10);
  ZA(S, 'sub digest { my $s = shift; my $r = md5($s->{data}); $s->{data} = ''''; return $r }'#10'sub hexdigest { my $s = shift; my $r = md5_hex($s->{data}); $s->{data} = ''''; return $r }'#10);
  ZA(S, 'sub b64digest { my $s = shift; my $r = md5_base64($s->{data}); $s->{data} = ''''; return $r }'#10'1;'#10#10);
End;

Procedure ModSrc3(Var S : AnsiString);
{ ExtUtils/MakeMaker.pm }
Begin
  S := '';
  ZA(S, 'package ExtUtils::MakeMaker;'#10'our $VERSION = ''7.70'';'#10'# ExtUtils::MakeMaker reduit de Zero Perl : il n''y a pas de make sous'#10'# OS2-Zero ; CPAN.EXE construit et installe lui-meme les modules en Perl'#10);
  ZA(S, '# pur. Ce module sert aux tests (MM->parse_version, prompt) et aux'#10'# Makefile.PL lances a la main : WriteMakefile ecrit MYMETA.json.'#10'use strict;'#10'require Exporter;'#10'our @ISA = (''Exporter'');'#10);
  ZA(S, 'our @EXPORT = qw(WriteMakefile prompt);'#10'our @EXPORT_OK = qw(neatvalue os_unsupported);'#10'our %Args;'#10'sub prompt {'#10'    my ($msg, $def) = @_;'#10'    $def = '''' unless defined $def;'#10);
  ZA(S, '    print "$msg [$def] $def\n";'#10'    return $def;'#10'}'#10'sub os_unsupported { die "OS unsupported\n" }'#10'sub neatvalue { my $v = shift; return defined $v ? "q[$v]" : ''undef'' }'#10);
  ZA(S, 'sub _q { my $s = shift; $s =~ s/(["\\])/\\$1/g; return qq{"$s"} }'#10'sub _hash {'#10'    my ($h) = @_;'#10'    return ''{}'' unless ref $h eq ''HASH'';'#10);
  ZA(S, '    return ''{'' . join('','', map { _q($_) . '':'' . _q(defined $h->{$_} ? $h->{$_} : 0) } sort keys %$h) . ''}'';'#10'}'#10'sub WriteMakefile {'#10'    %Args = @_;'#10'    my $name = $Args{NAME} || ''Unknown'';'#10);
  ZA(S, '    (my $dist = $name) =~ s/::/-/g;'#10'    my $ver = $Args{VERSION};'#10'    if (!defined $ver && $Args{VERSION_FROM}) { $ver = MM->parse_version($Args{VERSION_FROM}) }'#10'    $ver = ''0'' unless defined $ver;'#10);
  ZA(S, '    print "Checking if your kit is complete...\nLooks good\n";'#10'    print "Zero Perl : pas de make ; utilisez CPAN.EXE pour installer $name.\n";'#10'    if (open my $fh, ''>'', ''MYMETA.json'') {'#10);
  ZA(S, '        print $fh ''{"name":'' . _q($dist) . '',"version":'' . _q($ver) . '',"x_module":'' . _q($name)'#10'          . '',"prereqs":{"runtime":{"requires":'' . _hash($Args{PREREQ_PM})'#10);
  ZA(S, '          . ''},"build":{"requires":'' . _hash($Args{BUILD_REQUIRES})'#10'          . ''},"test":{"requires":'' . _hash($Args{TEST_REQUIRES})'#10);
  ZA(S, '          . ''},"configure":{"requires":'' . _hash($Args{CONFIGURE_REQUIRES}) . "}}}\n";'#10'        close $fh;'#10'        print "Writing MYMETA.json\n";'#10'    }'#10'    return bless { %Args }, ''MM'';'#10'}'#10);
  ZA(S, 'package MM;'#10'our @ISA = ();'#10'sub parse_version {'#10'    my ($self, $file) = @_;'#10'    open my $fh, ''<'', $file or return undef;'#10'    my $inpod = 0;'#10'    my $result;'#10'    while (my $line = <$fh>) {'#10);
  ZA(S, '        $inpod = $line =~ /^=(?!cut)/ ? 1 : $line =~ /^=cut/ ? 0 : $inpod;'#10'        next if $inpod || $line =~ /^\s*#/;'#10'        if ($line =~ /^\s*package\s+[\w:]+\s+(v?[\d._]+)\s*[;{]/) { $result = $1; last }'#10);
  ZA(S, '        next unless $line =~ /(?<![\w\$])\$(?:[\w:]*::)?VERSION\b.*?=(?!=)/;'#10'        if ($line =~ /=\s*[''"]?(v?[\d._]+)[''"]?/) { $result = $1; last }'#10'    }'#10'    close $fh;'#10);
  ZA(S, '    $result = ''undef'' unless defined $result;'#10'    return $result;'#10'}'#10'sub maybe_command { my ($self, $f) = @_; return -x $f ? $f : undef }'#10'1;'#10#10);
End;

Procedure ModSrc4(Var S : AnsiString);
{ File/Basename.pm }
Begin
  S := '';
  ZA(S, 'package File::Basename;'#10'our $VERSION = ''2.86'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(fileparse fileparse_set_fstype basename dirname);'#10);
  ZA(S, 'my $Fstype = ($^O eq ''os2'' || $^O eq ''MSWin32'') ? ''OS2'' : ''Unix'';'#10#10'sub fileparse_set_fstype {'#10'    my $old = $Fstype;'#10'    $Fstype = $_[0] if @_;'#10'    return $old;'#10'}'#10#10'sub fileparse {'#10);
  ZA(S, '    my ($fullname, @suffices) = @_;'#10'    die "fileparse(): need a valid pathname" unless defined $fullname;'#10'    my ($dirpath, $basename);'#10'    if ($Fstype eq ''OS2'') {'#10);
  ZA(S, '        ($dirpath, $basename) = ($fullname =~ m{^((?:.*[:\\/])?)(.*)}s);'#10'        $dirpath = ''.\\'' if $dirpath eq '''';'#10'        $dirpath = ''./'' if $dirpath eq ''.\\'' && $fullname !~ /\\/ && $^O ne ''os2'';'#10);
  ZA(S, '    } else {'#10'        ($dirpath, $basename) = ($fullname =~ m{^(.*/)?(.*)}s);'#10'        $dirpath = ''./'' unless defined $dirpath && length $dirpath;'#10'    }'#10'    my $tail = '''';'#10);
  ZA(S, '    foreach my $suffix (@suffices) {'#10'        my $pat = ref($suffix) ? $suffix : "(?:$suffix)";'#10'        if ($basename =~ s/($pat)$//s) {'#10'            $tail = $1 . $tail;'#10'        }'#10'    }'#10);
  ZA(S, '    return wantarray ? ($basename, $dirpath, $tail) : $basename;'#10'}'#10#10'sub basename {'#10'    my ($path, @suffixes) = @_;'#10'    my $sep = $Fstype eq ''OS2'' ? ''[\\\\/]'' : ''/'';'#10);
  ZA(S, '    $path =~ s{($sep)+$}{} if length($path) > 1;'#10'    my ($basename, $dirname, $suffix) = fileparse($path, map { "\Q$_\E" } @suffixes);'#10'    if (length $suffix and !length $basename) { $basename = $suffix }'#10);
  ZA(S, '    if (!length $basename) { $basename = $dirname }'#10'    return $basename;'#10'}'#10#10'sub dirname {'#10'    my $path = shift;'#10'    if ($Fstype eq ''OS2'') {'#10);
  ZA(S, '        $path =~ s{([\\/])+$}{} if length($path) > 1 && $path !~ /^[A-Za-z]:[\\\/]$/;'#10'        my ($basename, $dirname) = fileparse($path);'#10);
  ZA(S, '        $dirname =~ s{([\\/])+$}{} unless $dirname =~ /^[A-Za-z]:[\\\/]$/ || $dirname =~ /^[\\\/]$/;'#10'        $dirname = ''.'' if $dirname eq ''.\\'' || $dirname eq ''./'';'#10'        return $dirname;'#10'    }'#10);
  ZA(S, '    my ($basename, $dirname) = fileparse($path);'#10'    $dirname =~ s{(.)/+$}{$1}s;'#10'    unless (length $basename) {'#10'        ($basename, $dirname) = fileparse($dirname);'#10'        $dirname =~ s{(.)/+$}{$1}s;'#10);
  ZA(S, '    }'#10'    $dirname = ''.'' if $dirname eq ''./'';'#10'    return $dirname;'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc5(Var S : AnsiString);
{ File/Copy.pm }
Begin
  S := '';
  ZA(S, 'package File::Copy;'#10'our $VERSION = ''2.41'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(copy move);'#10'our @EXPORT_OK = qw(cp mv);'#10#10'sub _target {'#10'    my ($from, $to) = @_;'#10);
  ZA(S, '    if (!ref($to) && -d $to) {'#10'        my $base = $from;'#10'        $base =~ s{.*[\\/]}{};'#10'        $to .= ''/'' . $base;'#10'    }'#10'    return $to;'#10'}'#10#10'sub copy {'#10'    my ($from, $to) = @_;'#10);
  ZA(S, '    my ($in, $out);'#10'    if (ref $from) { $in = $from } else { open($in, ''<'', $from) or return 0 }'#10'    binmode $in;'#10'    $to = _target($from, $to) unless ref $from;'#10);
  ZA(S, '    if (ref $to) { $out = $to } else { open($out, ''>'', $to) or return 0 }'#10'    binmode $out;'#10'    my $buf;'#10'    while (read($in, $buf, 65536)) { print $out $buf or return 0 }'#10'    close $in unless ref $from;'#10);
  ZA(S, '    close $out unless ref $to;'#10'    return 1;'#10'}'#10#10'sub move {'#10'    my ($from, $to) = @_;'#10'    $to = _target($from, $to);'#10'    return 1 if rename($from, $to);'#10'    copy($from, $to) or return 0;'#10);
  ZA(S, '    unlink $from or return 0;'#10'    return 1;'#10'}'#10'sub cp { copy(@_) }'#10'sub mv { move(@_) }'#10'1;'#10#10);
End;

Procedure ModSrc6(Var S : AnsiString);
{ File/Find.pm }
Begin
  S := '';
  ZA(S, 'package File::Find;'#10'our $VERSION = ''1.43'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(find finddepth);'#10'our ($name, $dir, $prune);'#10#10);
  ZA(S, '# Parcours d''une arborescence. Comme le vrai File::Find, le programme se'#10'# place (chdir) dans chaque repertoire visite, sauf avec no_chdir : $_ est'#10'# alors le nom simple, $File::Find::name le chemin complet et'#10);
  ZA(S, '# $File::Find::dir le repertoire.'#10#10'sub _abs {'#10'    my ($p) = @_;'#10'    return $p if $p =~ m{^([A-Za-z]:)?[/\\]};'#10'    require Cwd;'#10'    my $c = Cwd::getcwd();'#10);
  ZA(S, '    return $c =~ m{[/\\]$} ? "$c$p" : "$c/$p";'#10'}'#10#10'sub _visit {'#10'    my ($o, $k, $full, $dirname, $absdir) = @_;'#10'    local $dir = $dirname;'#10'    local $name = $full;'#10);
  ZA(S, '    chdir $absdir unless $o->{no_chdir};'#10'    local $_ = $o->{no_chdir} ? $full : $k;'#10'    $o->{wanted}->();'#10'}'#10#10'sub _walk {'#10'    my ($o, $d, $absd) = @_;'#10'    my @kids;'#10);
  ZA(S, '    if (opendir(my $dh, $absd)) {'#10'        @kids = grep { $_ ne ''.'' && $_ ne ''..'' } readdir($dh);'#10'        closedir $dh;'#10'    }'#10'    if ($o->{preprocess}) {'#10'        local $dir = $d;'#10);
  ZA(S, '        chdir $absd unless $o->{no_chdir};'#10'        @kids = $o->{preprocess}->(@kids);'#10'    }'#10'    foreach my $k (@kids) {'#10'        my $full = "$d/$k";'#10'        my $absk = "$absd/$k";'#10);
  ZA(S, '        if (-d $absk && !-l $absk) {'#10'            if ($o->{bydepth}) {'#10'                _walk($o, $full, $absk);'#10'                _visit($o, $k, $full, $d, $absd);'#10'            } else {'#10);
  ZA(S, '                $prune = 0;'#10'                _visit($o, $k, $full, $d, $absd);'#10'                _walk($o, $full, $absk) unless $prune;'#10'            }'#10'        } else {'#10);
  ZA(S, '            _visit($o, $k, $full, $d, $absd);'#10'        }'#10'    }'#10'    if ($o->{postprocess}) {'#10'        local $dir = $d;'#10'        chdir $absd unless $o->{no_chdir};'#10'        $o->{postprocess}->();'#10'    }'#10);
  ZA(S, '}'#10#10'sub find {'#10'    my $o = shift;'#10'    $o = { wanted => $o } if ref($o) eq ''CODE'';'#10'    require Cwd;'#10'    my $start = Cwd::getcwd();'#10'    foreach my $top (@_) {'#10'        my $t = $top;'#10);
  ZA(S, '        my $abst = _abs($t);'#10'        if (-d $abst) {'#10'            if ($o->{bydepth}) {'#10'                _walk($o, $t, $abst);'#10'                local $dir = $t; local $name = $t;'#10);
  ZA(S, '                chdir $abst unless $o->{no_chdir};'#10'                local $_ = $o->{no_chdir} ? $t : ''.'';'#10'                $o->{wanted}->();'#10'            } else {'#10'                $prune = 0;'#10);
  ZA(S, '                {'#10'                    local $dir = $t; local $name = $t;'#10'                    chdir $abst unless $o->{no_chdir};'#10'                    local $_ = $o->{no_chdir} ? $t : ''.'';'#10);
  ZA(S, '                    $o->{wanted}->();'#10'                }'#10'                _walk($o, $t, $abst) unless $prune;'#10'            }'#10'        } else {'#10);
  ZA(S, '            my ($dn) = $t =~ m{^(.*)[/\\]} ; $dn = ''.'' unless defined $dn;'#10'            local $dir = $dn; local $name = $t;'#10'            local $_ = $t;'#10'            $o->{wanted}->();'#10'        }'#10);
  ZA(S, '        chdir $start;'#10'    }'#10'    chdir $start;'#10'}'#10#10'sub finddepth {'#10'    my $o = shift;'#10'    $o = { wanted => $o } if ref($o) eq ''CODE'';'#10'    $o->{bydepth} = 1;'#10'    find($o, @_);'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc7(Var S : AnsiString);
{ File/Path.pm }
Begin
  S := '';
  ZA(S, 'package File::Path;'#10'our $VERSION = ''2.18'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(mkpath rmtree);'#10'our @EXPORT_OK = qw(make_path remove_tree);'#10#10);
  ZA(S, 'sub _opts { return (@_ && ref($_[-1]) eq ''HASH'') ? pop(@_) : {} }'#10#10'sub make_path {'#10'    my $o = {};'#10'    my @paths = @_;'#10'    if (@paths && ref($paths[-1]) eq ''HASH'') { $o = pop @paths }'#10);
  ZA(S, '    my @created;'#10'    foreach my $p (@paths) {'#10'        my $path = $p;'#10'        $path =~ s{\\}{/}g;'#10'        my @parts = split m{/}, $path;'#10'        my $cur = '''';'#10'        foreach my $i (0 .. $#parts) {'#10);
  ZA(S, '            my $part = $parts[$i];'#10'            if ($i == 0) { $cur = $part; if ($part eq '''') { $cur = ''/''; next } }'#10'            else { $cur .= ($cur =~ m{/$} ? '''' : ''/'') . $part }'#10);
  ZA(S, '            next if $part eq '''' || $cur =~ /^[A-Za-z]:$/;'#10'            next if -d $cur;'#10'            if (mkdir $cur) { push @created, $cur; print "mkdir $cur\n" if $o->{verbose} }'#10'            else {'#10);
  ZA(S, '                my $e = "mkdir $cur: $!";'#10'                if ($o->{error}) { push @{${$o->{error}}}, { $cur => $! } } else { warn "$e\n" }'#10'                last;'#10'            }'#10'        }'#10'    }'#10);
  ZA(S, '    return @created;'#10'}'#10#10'sub mkpath {'#10'    if (@_ && ref($_[0]) eq ''ARRAY'') { my ($p, $v, $m) = @_; return make_path(@$p, { verbose => $v }) }'#10'    return make_path(@_);'#10'}'#10#10'sub _rm {'#10);
  ZA(S, '    my ($p, $o, $cnt) = @_;'#10'    if (-d $p) {'#10'        opendir(my $dh, $p) or return;'#10'        my @e = grep { $_ ne ''.'' && $_ ne ''..'' } readdir($dh);'#10'        closedir $dh;'#10);
  ZA(S, '        _rm("$p/$_", $o, $cnt) foreach @e;'#10'        if (rmdir $p) { $$cnt++; print "rmdir $p\n" if $o->{verbose} }'#10'        else { warn "cannot remove directory $p: $!\n" }'#10'    } elsif (-e $p) {'#10);
  ZA(S, '        if (unlink $p) { $$cnt++; print "unlink $p\n" if $o->{verbose} }'#10'        else { warn "cannot unlink file $p: $!\n" }'#10'    }'#10'}'#10#10'sub remove_tree {'#10'    my @paths = @_;'#10);
  ZA(S, '    my $o = (@paths && ref($paths[-1]) eq ''HASH'') ? pop(@paths) : {};'#10'    my $cnt = 0;'#10'    _rm($_, $o, \$cnt) foreach @paths;'#10'    return $cnt;'#10'}'#10#10'sub rmtree {'#10);
  ZA(S, '    if (@_ && ref($_[0]) eq ''ARRAY'') { my ($p, $v) = @_; return remove_tree(@$p, { verbose => $v }) }'#10'    return remove_tree(@_);'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc8(Var S : AnsiString);
{ File/Spec.pm }
Begin
  S := '';
  ZA(S, 'package File::Spec;'#10'our $VERSION = ''3.88'';'#10'my $OS2 = ($^O eq ''os2'' || $^O eq ''MSWin32'');'#10#10'sub canonpath {'#10'    my ($self, $path) = @_;'#10'    return unless defined $path;'#10'    if ($OS2) {'#10);
  ZA(S, '        $path =~ s{\\}{/}g;'#10'        $path =~ s{(?<=.)/+}{/}g;'#10'        $path =~ s{(/\.)+(/|\z)}{/}g;'#10'        $path =~ s{^\./(?=.)}{};'#10'        $path =~ s{(?<=[^:/])/\z}{} if length($path) > 1;'#10);
  ZA(S, '        $path = ''.'' if $path eq '''';'#10'        return $path;'#10'    }'#10'    $path =~ s{/{2,}}{/}g;'#10'    $path =~ s{(?:/\.)+(?:/|\z)}{/}g;'#10'    $path =~ s{^(?:\./)+}{}s unless $path eq "./";'#10);
  ZA(S, '    $path =~ s{^/(?:\.\./)+}{/};'#10'    $path =~ s{^/\.\.$}{/};'#10'    $path =~ s{/\z}{} unless $path eq "/";'#10'    return $path;'#10'}'#10#10'sub catdir {'#10'    my $self = shift;'#10'    my @p = grep { defined } @_;'#10);
  ZA(S, '    return '''' unless @p;'#10'    return $self->canonpath(join(''/'', @p, ''''));'#10'}'#10#10'sub catfile {'#10'    my $self = shift;'#10'    my $file = $self->canonpath(pop @_);'#10'    return $file unless @_;'#10);
  ZA(S, '    my $dir = $self->catdir(@_);'#10'    $dir .= ''/'' unless substr($dir, -1) eq ''/'';'#10'    return $dir . $file;'#10'}'#10#10'sub curdir   { ''.'' }'#10'sub updir    { ''..'' }'#10'sub rootdir  { ''/'' }'#10);
  ZA(S, 'sub devnull  { $OS2 ? ''nul'' : ''/dev/null'' }'#10'sub case_tolerant { $OS2 ? 1 : 0 }'#10'sub tmpdir {'#10'    for my $d ($ENV{TMPDIR}, $ENV{TEMP}, $ENV{TMP}, ($OS2 ? (''C:/TEMP'', ''C:/'') : ''/tmp'')) {'#10);
  ZA(S, '        return $_[0]->canonpath($d) if defined $d && -d $d;'#10'    }'#10'    return ''.'';'#10'}'#10'sub file_name_is_absolute {'#10'    my ($self, $file) = @_;'#10'    return scalar($file =~ m{^([a-z]:)?[\\/]}is) if $OS2;'#10);
  ZA(S, '    return scalar($file =~ m{^/}s);'#10'}'#10'sub path {'#10'    my $sep = $OS2 ? '';'' : '':'';'#10'    my @path = split(/\Q$sep\E/, defined $ENV{PATH} ? $ENV{PATH} : '''');'#10);
  ZA(S, '    @path = map { $_ eq '''' ? ''.'' : $_ } @path;'#10'    unshift @path, ''.'' if $OS2;'#10'    return @path;'#10'}'#10'sub join { my $self = shift; return $self->catfile(@_) }'#10'sub splitpath {'#10);
  ZA(S, '    my ($self, $path, $nofile) = @_;'#10'    my ($volume, $directory, $file) = ('''', '''', '''');'#10'    if ($OS2 && $path =~ s{^([a-zA-Z]:)}{}) { $volume = $1 }'#10'    if ($nofile) { $directory = $path }'#10'    else {'#10);
  ZA(S, '        $path =~ m{^ ( (?: .* [\\/] (?: \.\.?\z )? )? ) ([^\\/]*) }xs;'#10'        $directory = $1;'#10'        $file = $2;'#10'    }'#10'    return ($volume, $directory, $file);'#10'}'#10'sub splitdir {'#10);
  ZA(S, '    my ($self, $dir) = @_;'#10'    return split m{[\\/]}, $dir, -1 if $OS2;'#10'    return split m|/|, $dir, -1;'#10'}'#10'sub catpath {'#10'    my ($self, $volume, $directory, $file) = @_;'#10);
  ZA(S, '    if ($directory ne '''' && $file ne '''' && substr($directory, -1) ne ''/'' && substr($directory, -1) ne ''\\'') {'#10'        $directory .= ''/'';'#10'    }'#10'    return $volume . $directory . $file;'#10'}'#10);
  ZA(S, 'sub no_upwards { my $self = shift; return grep { $_ !~ /^\.{1,2}\z/s } @_ }'#10'sub rel2abs {'#10'    my ($self, $path, $base) = @_;'#10'    if (!$self->file_name_is_absolute($path)) {'#10);
  ZA(S, '        $base = Cwd::getcwd() unless defined $base && length $base;'#10'        $base = $self->rel2abs($base) unless $self->file_name_is_absolute($base);'#10'        $path = $self->catdir($base, $path);'#10'    }'#10);
  ZA(S, '    return $self->canonpath($path);'#10'}'#10'sub abs2rel {'#10'    my ($self, $path, $base) = @_;'#10'    $base = Cwd::getcwd() unless defined $base && length $base;'#10'    $path = $self->rel2abs($path);'#10);
  ZA(S, '    $base = $self->rel2abs($base);'#10'    my @p = grep { length } $self->splitdir($path);'#10'    my @b = grep { length } $self->splitdir($base);'#10);
  ZA(S, '    while (@p && @b && ($OS2 ? lc($p[0]) eq lc($b[0]) : $p[0] eq $b[0])) { shift @p; shift @b }'#10'    my @r = ((map { ''..'' } @b), @p);'#10'    return @r ? join(''/'', @r) : ''.'';'#10'}'#10'require Cwd;'#10'1;'#10#10);
End;

Procedure ModSrc9(Var S : AnsiString);
{ File/Spec/Functions.pm }
Begin
  S := '';
  ZA(S, 'package File::Spec::Functions;'#10'use File::Spec;'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(canonpath catdir catfile curdir rootdir updir no_upwards file_name_is_absolute path);'#10);
  ZA(S, 'our @EXPORT_OK = qw(devnull tmpdir splitpath splitdir catpath abs2rel rel2abs case_tolerant);'#10'foreach my $meth (@EXPORT, @EXPORT_OK) {'#10'    no strict ''refs'';'#10'    *{$meth} = sub { File::Spec->$meth(@_) };'#10'}'#10);
  ZA(S, '1;'#10#10);
End;

Procedure ModSrc10(Var S : AnsiString);
{ File/Temp.pm }
Begin
  S := '';
  ZA(S, 'package File::Temp;'#10'our $VERSION = ''0.2311'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT_OK = qw(tempfile tempdir);'#10'my $Count = 0;'#10'my @Cleanup;'#10#10'sub _tmpdir {'#10);
  ZA(S, '    for my $d ($ENV{TMPDIR}, $ENV{TEMP}, $ENV{TMP}, ($^O eq ''os2'' ? ''C:/TEMP'' : ''/tmp'')) {'#10'        return $d if defined $d && -d $d;'#10'    }'#10'    return ''.'';'#10'}'#10#10'sub _name {'#10);
  ZA(S, '    my ($tpl, $dir, $suffix) = @_;'#10'    $tpl = ''TMPXXXXX'' unless defined $tpl;'#10'    $suffix = '''' unless defined $suffix;'#10'    while (1) {'#10'        my $n = $tpl;'#10);
  ZA(S, '        $n =~ s/X/(''A''..''Z'', 0..9)[int(rand(36))]/ge;'#10'        $n = "$dir/$n" if defined $dir && $n !~ m{[\\/]};'#10'        $n .= $suffix;'#10'        return $n unless -e $n;'#10'        $Count++;'#10'    }'#10'}'#10#10);
  ZA(S, 'sub tempfile {'#10'    my $tpl = (@_ % 2) ? shift : undef;'#10'    my %o = @_;'#10'    my $dir = $o{DIR};'#10'    $dir = _tmpdir() if !defined $dir && ($o{TMPDIR} || !defined $tpl);'#10);
  ZA(S, '    my $n = _name($tpl, $dir, $o{SUFFIX});'#10'    open(my $fh, ''+>'', $n) or die "Error in tempfile() using template $n: $!";'#10'    push @Cleanup, $n if $o{UNLINK};'#10'    return wantarray ? ($fh, $n) : $fh;'#10'}'#10#10);
  ZA(S, 'sub tempdir {'#10'    my $tpl = (@_ % 2) ? shift : undef;'#10'    my %o = @_;'#10'    my $dir = $o{DIR};'#10'    $dir = _tmpdir() if !defined $dir && ($o{TMPDIR} || !defined $tpl);'#10'    my $n = _name($tpl, $dir, '''');'#10);
  ZA(S, '    mkdir $n or die "Error in tempdir() using $n: $!";'#10'    return $n;'#10'}'#10#10'sub new {'#10'    my ($class, %o) = @_;'#10'    my ($fh, $n) = tempfile($o{TEMPLATE}, %o);'#10);
  ZA(S, '    return bless { fh => $fh, name => $n }, $class;'#10'}'#10'sub filename { $_[0]{name} }'#10'sub newdir { my ($class, @a) = @_; my $d = tempdir(@a); return bless { dirname => $d }, ''File::Temp::Dir'' }'#10);
  ZA(S, 'package File::Temp::Dir;'#10'sub dirname { $_[0]{dirname} }'#10'package File::Temp;'#10'END { unlink $_ foreach @Cleanup }'#10'1;'#10#10);
End;

Procedure ModSrc11(Var S : AnsiString);
{ Getopt/Long.pm }
Begin
  S := '';
  ZA(S, 'package Getopt::Long;'#10'our $VERSION = ''2.57'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(GetOptions);'#10'our @EXPORT_OK = qw(GetOptionsFromArray GetOptionsFromString Configure HelpMessage VersionMessage);'#10);
  ZA(S, 'our ($bundling, $ignorecase, $pass_through, $auto_abbrev, $permute, $getopt_compat, $auto_version, $auto_help) = (0, 1, 0, 1, 1, 1, 0, 0);'#10'our $error = 0;'#10#10'sub Configure {'#10'    foreach my $opt (@_) {'#10);
  ZA(S, '        my $o = lc $opt;'#10'        my $val = 1;'#10'        if ($o =~ s/^no_?//) { $val = 0 }'#10'        if ($o eq ''bundling'' || $o eq ''bundling_override'') { $bundling = $val }'#10);
  ZA(S, '        elsif ($o eq ''ignore_case'' || $o eq ''ignorecase'') { $ignorecase = $val }'#10'        elsif ($o eq ''pass_through'' || $o eq ''passthrough'') { $pass_through = $val }'#10);
  ZA(S, '        elsif ($o eq ''auto_abbrev'' || $o eq ''autoabbrev'') { $auto_abbrev = $val }'#10'        elsif ($o eq ''permute'') { $permute = $val }'#10'        elsif ($o eq ''require_order'') { $permute = !$val }'#10);
  ZA(S, '        elsif ($o eq ''getopt_compat'') { $getopt_compat = $val }'#10'        elsif ($o eq ''auto_version'') { $auto_version = $val }'#10'        elsif ($o eq ''auto_help'') { $auto_help = $val }'#10);
  ZA(S, '        elsif ($o eq ''gnu_getopt'') { $bundling = 1; $permute = 1; $getopt_compat = 0 }'#10'        elsif ($o eq ''gnu_compat'' || $o eq ''posix_default'' || $o eq ''debug'') { }'#10'    }'#10'    return 1;'#10'}'#10#10);
  ZA(S, 'sub import {'#10'    my $pkg = shift;'#10'    my @syms; my @config;'#10'    my $dest = \@syms;'#10'    foreach (@_) { if ($_ eq '':config'') { $dest = \@config } else { push @$dest, $_ } }'#10);
  ZA(S, '    Configure(@config) if @config;'#10'    local $Exporter::ExportLevel = 1;'#10'    @syms = @EXPORT unless @syms;'#10'    my $caller = caller;'#10'    no strict ''refs'';'#10);
  ZA(S, '    foreach my $s (@syms) { *{"${caller}::$s"} = \&{"Getopt::Long::$s"} }'#10'}'#10#10'sub GetOptions {'#10'    return GetOptionsFromArray(\@ARGV, @_);'#10'}'#10#10'sub GetOptionsFromString {'#10'    my $str = shift;'#10);
  ZA(S, '    my @a = split '' '', $str;'#10'    my $r = GetOptionsFromArray(\@a, @_);'#10'    return wantarray ? ($r, \@a) : $r;'#10'}'#10#10'sub GetOptionsFromArray {'#10'    my $argv = shift;'#10'    my $hash;'#10);
  ZA(S, '    $hash = shift if ref($_[0]) eq ''HASH'';'#10'    my (%spec, @names);'#10'    while (@_) {'#10'        my $s = shift;'#10'        my $dest;'#10'        $dest = shift if @_ && ref($_[0]);'#10);
  ZA(S, '        $s =~ /^([\w\-\|\?]+)([=:][sifo][@%]?(?:\{\d*,?\d*\})?|[!+])?$/ or die "Error in option spec: \"$s\"\n";'#10'        my ($nm, $type) = ($1, defined $2 ? $2 : '''');'#10'        my @al = split /\|/, $nm;'#10);
  ZA(S, '        my $primary = $al[0];'#10'        if (!defined $dest) {'#10'            if ($hash) { $dest = \$hash->{$primary}; $dest = $hash if 1 }'#10);
  ZA(S, '            else { no strict ''refs''; my $v = $primary; $v =~ s/\W/_/g; $dest = \${"main::opt_$v"} }'#10'        }'#10);
  ZA(S, '        my $info = { name => $primary, type => $type, dest => $dest, hash => ($hash && !ref($dest) ne ''HASH'' ? 1 : 0) };'#10'        $info->{inhash} = ($hash && $dest == $hash) ? 1 : 0;'#10'        foreach my $a (@al) {'#10);
  ZA(S, '            my $k = $ignorecase && length($a) > 1 ? lc $a : $a;'#10'            $spec{$k} = $info;'#10'            if ($type eq ''!'') { $spec{"no$k"} = { %$info, neg => 1 }; $spec{"no-$k"} = { %$info, neg => 1 } }'#10);
  ZA(S, '        }'#10'    }'#10'    my @rest;'#10'    $error = 0;'#10'    while (@$argv) {'#10'        my $arg = shift @$argv;'#10'        if ($arg eq ''--'') { push @rest, @$argv; @$argv = (); last }'#10);
  ZA(S, '        if ($arg !~ /^-/ || $arg eq ''-'') {'#10'            if ($permute) { push @rest, $arg; next }'#10'            unshift @$argv, $arg; last;'#10'        }'#10'        my ($name, $val);'#10'        my @opts;'#10);
  ZA(S, '        if ($arg =~ /^--([^=]+)(?:=(.*))?$/s) { ($name, $val) = ($1, $2); push @opts, [$name, $val] }'#10'        elsif ($bundling && $arg =~ /^-([^-].*)$/s) {'#10'            my $b = $1;'#10'            while (length $b) {'#10);
  ZA(S, '                my $c = substr($b, 0, 1, '''');'#10'                my $i = $spec{$c};'#10'                if ($i && $i->{type} =~ /^[=:]/ && length $b) { push @opts, [$c, $b]; last }'#10);
  ZA(S, '                push @opts, [$c, undef];'#10'            }'#10'        }'#10'        elsif ($arg =~ /^-([^=]+)(?:=(.*))?$/s) { ($name, $val) = ($1, $2); push @opts, [$name, $val] }'#10'        foreach my $o (@opts) {'#10);
  ZA(S, '            my ($n, $v) = @$o;'#10'            my $k = $ignorecase && length($n) > 1 ? lc $n : $n;'#10'            my $info = $spec{$k};'#10'            if (!$info && $auto_abbrev) {'#10);
  ZA(S, '                my @m = grep { index($_, $k) == 0 } keys %spec;'#10'                my %u = map { $spec{$_}{name} => $_ } @m;'#10'                $info = $spec{$m[0]} if keys(%u) == 1;'#10'            }'#10);
  ZA(S, '            if (!$info) {'#10'                if ($pass_through) { push @rest, $arg; last }'#10'                warn "Unknown option: $n\n";'#10'                $error++;'#10'                next;'#10'            }'#10);
  ZA(S, '            my $type = $info->{type};'#10'            my $value;'#10'            if ($type eq '''' || $type eq ''!'') {'#10'                $value = $info->{neg} ? 0 : 1;'#10'            } elsif ($type eq ''+'') {'#10);
  ZA(S, '                $value = undef;'#10'            } else {'#10'                my $opt = substr($type, 0, 1) eq '':'';'#10'                if (!defined $v) {'#10);
  ZA(S, '                    if (@$argv && ($argv->[0] !~ /^-./ || ($type =~ /i|f/ && $argv->[0] =~ /^-\d/))) { $v = shift @$argv }'#10'                    elsif ($opt) { $v = $type =~ /[if]/ ? 0 : '''' }'#10);
  ZA(S, '                    else { warn "Option $n requires an argument\n"; $error++; next }'#10'                }'#10);
  ZA(S, '                if ($type =~ /i/ && $v !~ /^[-+]?\d+$/) { warn "Value \"$v\" invalid for option $n (number expected)\n"; $error++; next }'#10);
  ZA(S, '                if ($type =~ /f/ && $v !~ /^[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?$/) { warn "Value \"$v\" invalid for option $n (real number expected)\n"; $error++; next }'#10'                $value = $v;'#10);
  ZA(S, '            }'#10'            _store($info, $value, $hash);'#10'        }'#10'    }'#10'    unshift @$argv, @rest;'#10'    return $error == 0;'#10'}'#10#10'sub _store {'#10'    my ($info, $value, $hash) = @_;'#10);
  ZA(S, '    my $d = $info->{dest};'#10'    my $type = $info->{type};'#10'    my $name = $info->{name};'#10'    if ($info->{inhash}) {'#10'        if ($type eq ''+'') { $hash->{$name}++ }'#10);
  ZA(S, '        elsif ($type =~ /\@/) { push @{$hash->{$name}}, $value }'#10'        elsif ($type =~ /%/) { my ($k, $v) = split /=/, $value, 2; $hash->{$name}{$k} = defined $v ? $v : 1 }'#10'        else { $hash->{$name} = $value }'#10);
  ZA(S, '        return;'#10'    }'#10'    my $r = ref $d;'#10'    if ($r eq ''CODE'') { $d->($name, $value) }'#10'    elsif ($r eq ''ARRAY'') { push @$d, $value }'#10);
  ZA(S, '    elsif ($r eq ''HASH'') { my ($k, $v) = split /=/, $value, 2; $d->{$k} = defined $v ? $v : 1 }'#10'    elsif ($type eq ''+'') { $$d++ }'#10);
  ZA(S, '    elsif ($type =~ /\@/) { if (ref $$d eq ''ARRAY'') { push @{$$d}, $value } else { $$d = [$value] } }'#10'    elsif ($type =~ /%/) { my ($k, $v) = split /=/, $value, 2; $$d->{$k} = defined $v ? $v : 1 }'#10);
  ZA(S, '    else { $$d = $value }'#10'}'#10#10'sub HelpMessage { print "Usage: $0 [options]\n"; exit(defined $_[0] ? $_[0] : 0) }'#10);
  ZA(S, 'sub VersionMessage { my $v = defined $main::VERSION ? $main::VERSION : ''?''; print "$0 version $v\n"; exit 0 }'#10'1;'#10#10);
End;

Procedure ModSrc12(Var S : AnsiString);
{ Getopt/Std.pm }
Begin
  S := '';
  ZA(S, 'package Getopt::Std;'#10'our $VERSION = ''1.13'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(getopt getopts);'#10'our $STANDARD_HELP_VERSION = 0;'#10#10'sub getopt {'#10'    my ($argumentative, $hash) = @_;'#10);
  ZA(S, '    $argumentative = '''' unless defined $argumentative;'#10'    my @args = split(//, $argumentative);'#10'    while (@ARGV && ($_ = $ARGV[0]) =~ /^-(.)(.*)/s) {'#10'        my ($first, $rest) = ($1, $2);'#10);
  ZA(S, '        if (/^--$/) { shift @ARGV; last }'#10'        if (index($argumentative, $first) >= 0) {'#10'            if ($rest ne '''') { shift @ARGV }'#10'            else { shift @ARGV; $rest = shift @ARGV }'#10);
  ZA(S, '            if (ref $hash) { $hash->{$first} = $rest }'#10'            else { no strict ''refs''; ${"main::opt_$first"} = $rest }'#10'        } else {'#10'            if (ref $hash) { $hash->{$first} = 1 }'#10);
  ZA(S, '            else { no strict ''refs''; ${"main::opt_$first"} = 1 }'#10'            if ($rest ne '''') { $ARGV[0] = "-$rest" } else { shift @ARGV }'#10'        }'#10'    }'#10'    return 1;'#10'}'#10#10'sub getopts {'#10);
  ZA(S, '    my ($argumentative, $hash) = @_;'#10'    my @args = split(//, $argumentative);'#10'    my $errs = 0;'#10'    while (@ARGV && ($_ = $ARGV[0]) =~ /^-(.)(.*)/s) {'#10'        my ($first, $rest) = ($1, $2);'#10);
  ZA(S, '        if (/^--$/) { shift @ARGV; last }'#10'        my $pos = index($argumentative, $first);'#10'        if ($pos >= 0 && $first ne '':'') {'#10'            if (defined($args[$pos + 1]) && $args[$pos + 1] eq '':'') {'#10);
  ZA(S, '                shift @ARGV;'#10'                if ($rest eq '''') {'#10'                    ++$errs unless @ARGV;'#10'                    $rest = shift @ARGV;'#10'                }'#10);
  ZA(S, '                if (ref $hash) { $hash->{$first} = $rest }'#10'                else { no strict ''refs''; ${"main::opt_$first"} = $rest }'#10'            } else {'#10'                if (ref $hash) { $hash->{$first} = 1 }'#10);
  ZA(S, '                else { no strict ''refs''; ${"main::opt_$first"} = 1 }'#10'                if ($rest eq '''') { shift @ARGV } else { $ARGV[0] = "-$rest" }'#10'            }'#10'        } else {'#10);
  ZA(S, '            if ($first eq ''-'' && $rest eq ''help'') { shift @ARGV; next }'#10'            warn "Unknown option: $first\n";'#10'            ++$errs;'#10);
  ZA(S, '            if ($rest ne '''') { $ARGV[0] = "-$rest" } else { shift @ARGV }'#10'        }'#10'    }'#10'    return $errs == 0;'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc13(Var S : AnsiString);
{ IPC/Open2.pm }
Begin
  S := '';
  ZA(S, 'package IPC::Open2;'#10'our $VERSION = ''1.06'';'#10'use strict;'#10'require Exporter;'#10'require IPC::Open3;'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(open2);'#10#10);
  ZA(S, '# open2($rdr, $wtr, @cmd) : voir IPC::Open3 (execution immediate, entree'#10'# standard vide)'#10'sub open2 {'#10'    my $pid = IPC::Open3::open3($_[1], $_[0], undef, @_[2 .. $#_]);'#10'    return $pid;'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc14(Var S : AnsiString);
{ IPC/Open3.pm }
Begin
  S := '';
  ZA(S, 'package IPC::Open3;'#10'our $VERSION = ''1.22'';'#10'use strict;'#10'require Exporter;'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(open3);'#10#10'# Zero Perl : pas de fork. La commande est executee tout de suite, sa'#10);
  ZA(S, '# sortie et ses erreurs vont dans des fichiers temporaires que les'#10'# handles rendus lisent ensuite ; son entree standard est vide (ce qui'#10'# est ecrit dans le handle d''entree est perdu). waitpid() rend le code'#10);
  ZA(S, '# de sortie de la commande dans $?.'#10#10'my $seq = 0;'#10#10'sub _tmp {'#10'    my $dir = $ENV{TMP} || $ENV{TEMP} || ($^O eq ''os2'' ? ''C:\\'' : ''/tmp'');'#10'    $dir =~ s/[\\\/]\z//;'#10);
  ZA(S, '    my $sep = ($^O eq ''os2'') ? ''\\'' : ''/'';'#10'    return $dir . $sep . ''ZO3'' . ($$ % 1000) . ''_'' . ($seq++) . ''.TMP'';'#10'}'#10#10'sub _dup_spec {'#10'    my ($h) = @_;'#10);
  ZA(S, '    return undef if ref $h || !defined $h;'#10'    return $1 if $h =~ /^[<>]&=?(\S+)\z/;'#10'    return undef;'#10'}'#10#10'sub _open_read {'#10'    my ($file) = @_;'#10);
  ZA(S, '    open(my $fh, ''<'', $file) or die "open3: $file: $!";'#10'    return $fh;'#10'}'#10#10'sub open3 {'#10'    my ($wtr, $rdr, $err, @cmd) = @_;'#10'    die "open3: command required" unless @cmd;'#10'    my $out = _tmp();'#10);
  ZA(S, '    my $errf = (defined $err && $err ne '''') ? _tmp() : ''*'';'#10'    my $pid = Internals::zrun(\@cmd, '''', $out, $errf);'#10'    die "open3: exec of @cmd failed: $!" if $pid < 0;'#10'    # sortie'#10);
  ZA(S, '    my $d = _dup_spec($rdr);'#10'    if (defined $d) {'#10'        open(my $in, ''<'', $out); local $/; my $t = <$in>; close $in;'#10'        if ($d eq ''STDERR'' || $d eq ''2'') { print STDERR $t } else { print STDOUT $t }'#10);
  ZA(S, '    } elsif (ref $rdr) {'#10'        open($rdr, ''<'', $out) or die "open3: $!";'#10'    } else {'#10'        $_[1] = _open_read($out);'#10'    }'#10'    # erreurs'#10'    if ($errf ne ''*'') {'#10);
  ZA(S, '        my $e = _dup_spec($err);'#10'        if (defined $e) {'#10'            open(my $in, ''<'', $errf); local $/; my $t = <$in>; close $in;'#10);
  ZA(S, '            if ($e eq ''STDOUT'' || $e eq ''1'') { print STDOUT $t } else { print STDERR $t }'#10'        } elsif (ref $err) {'#10'            open($err, ''<'', $errf) or die "open3: $!";'#10'        } else {'#10);
  ZA(S, '            $_[2] = _open_read($errf);'#10'        }'#10'    }'#10'    # entree : un handle d''ecriture vers un fichier temporaire ignore'#10'    if (!defined _dup_spec($wtr)) {'#10'        my $sink = _tmp();'#10);
  ZA(S, '        if (ref $wtr) { open($wtr, ''>'', $sink) } else { open(my $w, ''>'', $sink); $_[0] = $w }'#10'    }'#10'    return $pid;'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc15(Var S : AnsiString);
{ JSON/PP.pm }
Begin
  S := '';
  ZA(S, 'package JSON::PP;'#10'our $VERSION = ''4.16'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(encode_json decode_json);'#10'my $t1 = 1;'#10'my $f0 = 0;'#10'our $true = bless \$t1, ''JSON::PP::Boolean'';'#10);
  ZA(S, 'our $false = bless \$f0, ''JSON::PP::Boolean'';'#10'sub true { $true }'#10'sub false { $false }'#10'sub null { undef }'#10'sub is_bool { ref($_[0]) eq ''JSON::PP::Boolean'' }'#10#10);
  ZA(S, 'sub new { my $class = shift; return bless { pretty => 0, canonical => 0, indent_length => 3 }, $class }'#10);
  ZA(S, 'foreach my $opt (qw(pretty canonical utf8 allow_nonref allow_blessed convert_blessed relaxed ascii latin1 space_before space_after indent allow_unknown)) {'#10'    no strict ''refs'';'#10);
  ZA(S, '    *{"JSON::PP::$opt"} = sub { my $s = shift; $s->{$opt} = @_ ? $_[0] : 1; return $s };'#10'}'#10'sub indent_length { my $s = shift; $s->{indent_length} = shift; return $s }'#10#10);
  ZA(S, 'sub encode_json { return JSON::PP->new->encode($_[0]) }'#10'sub decode_json { return JSON::PP->new->decode($_[0]) }'#10#10'sub _str {'#10'    my $s = shift;'#10'    $s =~ s/([\\"])/\\$1/g;'#10);
  ZA(S, '    $s =~ s/\n/\\n/g; $s =~ s/\r/\\r/g; $s =~ s/\t/\\t/g; $s =~ s/\f/\\f/g; $s =~ s/\x08/\\b/g;'#10'    $s =~ s/([\x00-\x1f])/sprintf(''\\u%04x'', ord($1))/ge;'#10'    return "\"$s\"";'#10'}'#10#10'sub encode {'#10);
  ZA(S, '    my ($s, $v) = @_;'#10'    my $r = $s->_enc($v, 0);'#10'    $r .= "\n" if $s->{pretty};'#10'    return $r;'#10'}'#10#10'sub _enc {'#10'    my ($s, $v, $lvl) = @_;'#10'    return ''null'' unless defined $v;'#10);
  ZA(S, '    my $r = ref $v;'#10'    my $nl = $s->{pretty} ? "\n" : '''';'#10'    my $ind = $s->{pretty} ? '' '' x ($s->{indent_length} * ($lvl + 1)) : '''';'#10);
  ZA(S, '    my $cind = $s->{pretty} ? '' '' x ($s->{indent_length} * $lvl) : '''';'#10'    my $colon = $s->{pretty} ? '' : '' : '':'';'#10'    if ($r eq ''HASH'') {'#10'        my @k = keys %$v;'#10);
  ZA(S, '        @k = sort @k if $s->{canonical};'#10'        return ''{}'' unless @k;'#10'        return ''{'' . $nl . join(",$nl", map { $ind . _str($_) . $colon . $s->_enc($v->{$_}, $lvl + 1) } @k) . $nl . $cind . ''}'';'#10'    }'#10);
  ZA(S, '    if ($r eq ''ARRAY'') {'#10'        return ''[]'' unless @$v;'#10'        return ''['' . $nl . join(",$nl", map { $ind . $s->_enc($_, $lvl + 1) } @$v) . $nl . $cind . '']'';'#10'    }'#10);
  ZA(S, '    if ($r eq ''JSON::PP::Boolean'') { return $$v ? ''true'' : ''false'' }'#10'    if ($r eq ''SCALAR'') { return $$v ? ''true'' : ''false'' }'#10'    if ($r) {'#10);
  ZA(S, '        if ($s->{convert_blessed} && $v->can(''TO_JSON'')) { return $s->_enc($v->TO_JSON, $lvl) }'#10'        return ''null'' if $s->{allow_blessed};'#10);
  ZA(S, '        die "encountered object ''$v'', but neither allow_blessed, convert_blessed nor allow_tags settings are enabled";'#10'    }'#10'    return "$v" if JSON::PP::_is_num($v);'#10'    return _str($v);'#10'}'#10#10);
  ZA(S, 'sub decode {'#10'    my ($s, $text) = @_;'#10'    my $pos = 0;'#10'    my $v = _val(\$text, \$pos);'#10'    _ws(\$text, \$pos);'#10'    die "garbage after JSON object, at character offset $pos" if $pos < length $text;'#10);
  ZA(S, '    return $v;'#10'}'#10#10'sub _ws { my ($t, $p) = @_; pos($$t) = $$p; $$t =~ /\G\s*/gc; $$p = pos($$t) }'#10#10'sub _val {'#10'    my ($t, $p) = @_;'#10'    _ws($t, $p);'#10'    my $c = substr($$t, $$p, 1);'#10);
  ZA(S, '    if ($c eq ''{'') {'#10'        $$p++;'#10'        my %h;'#10'        _ws($t, $p);'#10'        if (substr($$t, $$p, 1) eq ''}'') { $$p++; return \%h }'#10'        while (1) {'#10'            _ws($t, $p);'#10);
  ZA(S, '            die "''\"'' expected, at character offset $$p" unless substr($$t, $$p, 1) eq ''"'';'#10'            my $k = _strv($t, $p);'#10'            _ws($t, $p);'#10);
  ZA(S, '            die "'':'' expected, at character offset $$p" unless substr($$t, $$p, 1) eq '':'';'#10'            $$p++;'#10'            $h{$k} = _val($t, $p);'#10'            _ws($t, $p);'#10);
  ZA(S, '            my $d = substr($$t, $$p++, 1);'#10'            last if $d eq ''}'';'#10'            die ", or } expected while parsing object/hash, at character offset " . ($$p - 1) unless $d eq '','';'#10'        }'#10);
  ZA(S, '        return \%h;'#10'    }'#10'    if ($c eq ''['') {'#10'        $$p++;'#10'        my @a;'#10'        _ws($t, $p);'#10'        if (substr($$t, $$p, 1) eq '']'') { $$p++; return \@a }'#10'        while (1) {'#10);
  ZA(S, '            push @a, _val($t, $p);'#10'            _ws($t, $p);'#10'            my $d = substr($$t, $$p++, 1);'#10'            last if $d eq '']'';'#10);
  ZA(S, '            die ", or ] expected while parsing array, at character offset " . ($$p - 1) unless $d eq '','';'#10'        }'#10'        return \@a;'#10'    }'#10'    if ($c eq ''"'') { return _strv($t, $p) }'#10);
  ZA(S, '    if (substr($$t, $$p, 4) eq ''true'') { $$p += 4; return $true }'#10'    if (substr($$t, $$p, 5) eq ''false'') { $$p += 5; return $false }'#10'    if (substr($$t, $$p, 4) eq ''null'') { $$p += 4; return undef }'#10);
  ZA(S, '    pos($$t) = $$p;'#10'    if ($$t =~ /\G(-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][-+]?\d+)?)/gc) { $$p = pos($$t); return $1 + 0 }'#10);
  ZA(S, '    die "malformed JSON string, neither tag, array, object, number, string or atom, at character offset $$p";'#10'}'#10#10'sub _strv {'#10'    my ($t, $p) = @_;'#10'    $$p++;'#10'    my $s = '''';'#10);
  ZA(S, '    while ($$p < length $$t) {'#10'        my $c = substr($$t, $$p++, 1);'#10'        return $s if $c eq ''"'';'#10'        if ($c eq ''\\'') {'#10'            my $e = substr($$t, $$p++, 1);'#10);
  ZA(S, '            if ($e eq ''n'') { $s .= "\n" } elsif ($e eq ''t'') { $s .= "\t" } elsif ($e eq ''r'') { $s .= "\r" }'#10'            elsif ($e eq ''b'') { $s .= "\x08" } elsif ($e eq ''f'') { $s .= "\f" }'#10);
  ZA(S, '            elsif ($e eq ''u'') { my $h = hex(substr($$t, $$p, 4)); $$p += 4; $s .= chr($h) }'#10'            else { $s .= $e }'#10'        } else { $s .= $c }'#10'    }'#10);
  ZA(S, '    die "unexpected end of string while parsing JSON string";'#10'}'#10'package JSON::PP::Boolean;'#10);
  ZA(S, 'use overload ''0+'' => sub { ${$_[0]} }, ''""'' => sub { ${$_[0]} ? ''true'' : ''false'' }, ''bool'' => sub { ${$_[0]} }, fallback => 1;'#10'1;'#10#10);
End;

Procedure ModSrc16(Var S : AnsiString);
{ Symbol.pm }
Begin
  S := '';
  ZA(S, 'package Symbol;'#10'our $VERSION = ''1.09'';'#10'use strict;'#10'require Exporter;'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(gensym ungensym qualify qualify_to_ref);'#10'our @EXPORT_OK = qw(delete_package geniosym);'#10);
  ZA(S, 'my $genseq = 0;'#10'my %global = map { $_ => 1 } qw(ARGV ARGVOUT ENV INC SIG STDERR STDIN STDOUT);'#10'sub gensym {'#10'    my $name = ''GEN'' . $genseq++;'#10'    no strict ''refs'';'#10'    return \*{"Symbol::$name"};'#10'}'#10);
  ZA(S, 'sub geniosym { my $sym = gensym(); return $sym }'#10'sub ungensym { }'#10'sub qualify {'#10'    my ($name) = @_;'#10'    if (!ref($name) && index($name, ''::'') == -1 && index($name, "''") == -1) {'#10'        my $pkg;'#10);
  ZA(S, '        if ($name =~ /^(([^a-z])|(\^[a-z_]+))\z/i || $global{$name}) { $pkg = ''main'' }'#10'        else { $pkg = (@_ > 1) ? $_[1] : caller }'#10'        $name = $pkg . ''::'' . $name;'#10'    }'#10'    return $name;'#10'}'#10);
  ZA(S, 'sub qualify_to_ref {'#10'    no strict ''refs'';'#10'    return \*{ qualify($_[0], @_ > 1 ? $_[1] : caller) };'#10'}'#10'sub delete_package {'#10'    my $pkg = shift;'#10'    no strict ''refs'';'#10'    %{"${pkg}::"} = ();'#10);
  ZA(S, '    return 1;'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc17(Var S : AnsiString);
{ Term/ANSIColor.pm }
Begin
  S := '';
  ZA(S, 'package Term::ANSIColor;'#10'our $VERSION = ''5.01'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(color colored);'#10'our @EXPORT_OK = qw(uncolor colorstrip colorvalid);'#10);
  ZA(S, 'our %ATTR = (clear => 0, reset => 0, bold => 1, dark => 2, faint => 2, italic => 3, underline => 4,'#10'  underscore => 4, blink => 5, reverse => 7, concealed => 8,'#10);
  ZA(S, '  black => 30, red => 31, green => 32, yellow => 33, blue => 34, magenta => 35, cyan => 36, white => 37,'#10'  on_black => 40, on_red => 41, on_green => 42, on_yellow => 43, on_blue => 44, on_magenta => 45,'#10);
  ZA(S, '  on_cyan => 46, on_white => 47,'#10'  bright_black => 90, bright_red => 91, bright_green => 92, bright_yellow => 93, bright_blue => 94,'#10'  bright_magenta => 95, bright_cyan => 96, bright_white => 97);'#10#10'sub color {'#10);
  ZA(S, '    my @codes = map { split } @_;'#10'    my @n;'#10'    foreach my $c (@codes) {'#10'        my $k = lc $c;'#10'        die "Invalid attribute name $c" unless exists $ATTR{$k};'#10'        push @n, $ATTR{$k};'#10'    }'#10);
  ZA(S, '    return '''' unless @n;'#10'    return "\e[" . join('';'', @n) . ''m'';'#10'}'#10#10'sub colored {'#10'    my ($first, @rest) = @_;'#10'    my ($string, @codes);'#10);
  ZA(S, '    if (ref $first eq ''ARRAY'') { @codes = @$first; $string = join('''', @rest) }'#10'    else { $string = $first; @codes = @rest }'#10'    return $string unless @codes;'#10'    return color(@codes) . $string . "\e[0m";'#10);
  ZA(S, '}'#10'sub uncolor { my @r; foreach my $s (@_) { $s =~ s/^\e\[//; $s =~ s/m$//; foreach my $n (split /;/, $s) { my ($k) = grep { $ATTR{$_} == $n } sort keys %ATTR; push @r, $k if $k } } r' + 'eturn @r }'#10);
  ZA(S, 'sub colorstrip { my @s = @_; s/\e\[[\d;]*m//g foreach @s; return wantarray ? @s : join('''', @s) }'#10'sub colorvalid { foreach my $c (map { split } @_) { return 0 unless exists $ATTR{lc $c} } return 1 }'#10'1;'#10#10);
End;

Procedure ModSrc18(Var S : AnsiString);
{ Test/More.pm }
Begin
  S := '';
  ZA(S, 'package Test::More;'#10'our $VERSION = ''1.302195'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(ok is isnt like unlike cmp_ok is_deeply pass fail plan done_testing diag note'#10);
  ZA(S, '  skip todo_skip BAIL_OUT use_ok require_ok can_ok isa_ok new_ok subtest explain eq_array eq_hash'#10'  eq_set $TODO);'#10'our $TODO;'#10'our $Count = 0;'#10'our $Failed = 0;'#10'our $Planned;'#10'our $NoPlan = 0;'#10);
  ZA(S, 'our $Done = 0;'#10'our $Level = 0;'#10'our $Indent = '''';'#10#10'sub import {'#10'    my $class = shift;'#10'    my $caller = caller;'#10'    if (@_) { plan(@_) }'#10'    no strict ''refs'';'#10'    foreach my $s (@EXPORT) {'#10);
  ZA(S, '        if ($s =~ /^\$(.*)/) { *{"${caller}::$1"} = \${"Test::More::$1"} }'#10'        else { *{"${caller}::$s"} = \&{"Test::More::$s"} }'#10'    }'#10'}'#10#10'sub plan {'#10'    my ($k, $v) = @_;'#10);
  ZA(S, '    return unless defined $k;'#10'    if ($k eq ''tests'') { $Planned = $v; print "${Indent}1..$v\n" }'#10'    elsif ($k eq ''no_plan'') { $NoPlan = 1 }'#10);
  ZA(S, '    elsif ($k eq ''skip_all'') { print "${Indent}1..0 # SKIP" . (defined $v ? " $v" : '''') . "\n"; exit 0 }'#10'}'#10#10'sub _where {'#10'    my $i = 1;'#10'    my @c;'#10);
  ZA(S, '    while (my @f = caller($i)) { @c = @f; last if $f[0] ne ''Test::More''; $i++ }'#10'    @c = caller(1) unless @c;'#10'    return ($c[1], $c[2]);'#10'}'#10#10'sub ok ($;$) {'#10'    my ($test, $name) = @_;'#10'    $Count++;'#10);
  ZA(S, '    my $out = $test ? ''ok'' : ''not ok'';'#10'    $out .= " $Count";'#10'    $out .= " - $name" if defined $name && length $name;'#10'    $out .= " # TODO $TODO" if defined $TODO;'#10'    print "$Indent$out\n";'#10);
  ZA(S, '    unless ($test) {'#10'        $Failed++ unless defined $TODO;'#10'        my ($f, $l) = _where();'#10'        my $msg = defined $name ? "  Failed test ''$name''\n  at $f line $l.\n" : "  Failed test at $f line $l.\n";'#10);
  ZA(S, '        $msg = "  Failed (TODO) test" . (defined $name ? " ''$name''" : '''') . "\n  at $f line $l.\n" if defined $TODO;'#10'        _diag($msg, defined $TODO);'#10'    }'#10'    return $test ? 1 : 0;'#10'}'#10#10'sub _diag {'#10);
  ZA(S, '    my ($msg, $todo) = @_;'#10'    my @l = split /\n/, $msg;'#10'    my $fh = $todo ? \*STDOUT : \*STDERR;'#10'    print $fh "$Indent# $_\n" foreach @l;'#10'}'#10#10);
  ZA(S, 'sub diag { _diag(join('''', map { defined $_ ? $_ : ''undef'' } @_), 0); return 0 }'#10'sub note { my @l = split /\n/, join('''', @_); print "$Indent# $_\n" foreach @l; return 0 }'#10);
  ZA(S, 'sub explain { require Data::Dumper; local $Data::Dumper::Indent = 1; local $Data::Dumper::Sortkeys = 1; local $Data::Dumper::Terse = 1; return map { ref $_ ? Data::Dumper::Dumper($' + '_) : $_ } @_ }'#10);
  ZA(S, 'sub _q { my $v = shift; return defined $v ? "''$v''" : ''undef'' }'#10#10'sub is ($$;$) {'#10'    my ($got, $exp, $name) = @_;'#10);
  ZA(S, '    my $t = (!defined $got && !defined $exp) || (defined $got && defined $exp && "$got" eq "$exp");'#10'    ok($t, $name) or diag(sprintf("%12s: %s\n%12s: %s", ''got'', _q($got), ''expected'', _q($exp)));'#10'    return $t;'#10);
  ZA(S, '}'#10#10'sub isnt ($$;$) {'#10'    my ($got, $exp, $name) = @_;'#10'    my $t = !((!defined $got && !defined $exp) || (defined $got && defined $exp && "$got" eq "$exp"));'#10);
  ZA(S, '    ok($t, $name) or diag(sprintf("%12s: %s\n%12s: anything else", ''got'', _q($got), ''expected''));'#10'    return $t;'#10'}'#10#10'sub like ($$;$) {'#10'    my ($got, $re, $name) = @_;'#10);
  ZA(S, '    my $t = defined $got && $got =~ $re;'#10'    ok($t, $name) or diag(sprintf("%18s\n%18s ''%s''", _q($got), "doesn''t match", $re));'#10'    return $t;'#10'}'#10#10'sub unlike ($$;$) {'#10'    my ($got, $re, $name) = @_;'#10);
  ZA(S, '    my $t = !defined $got || $got !~ $re;'#10'    ok($t, $name) or diag(sprintf("%18s\n%18s ''%s''", _q($got), "matches", $re));'#10'    return $t;'#10'}'#10#10'sub cmp_ok ($$$;$) {'#10'    my ($got, $op, $exp, $name) = @_;'#10);
  ZA(S, '    my $t;'#10'    if ($op eq ''=='') { $t = $got == $exp } elsif ($op eq ''!='') { $t = $got != $exp }'#10'    elsif ($op eq ''<'') { $t = $got < $exp } elsif ($op eq ''>'') { $t = $got > $exp }'#10);
  ZA(S, '    elsif ($op eq ''<='') { $t = $got <= $exp } elsif ($op eq ''>='') { $t = $got >= $exp }'#10'    elsif ($op eq ''eq'') { $t = $got eq $exp } elsif ($op eq ''ne'') { $t = $got ne $exp }'#10);
  ZA(S, '    elsif ($op eq ''lt'') { $t = $got lt $exp } elsif ($op eq ''gt'') { $t = $got gt $exp }'#10'    elsif ($op eq ''le'') { $t = $got le $exp } elsif ($op eq ''ge'') { $t = $got ge $exp }'#10);
  ZA(S, '    elsif ($op eq ''&&'' || $op eq ''and'') { $t = $got && $exp } elsif ($op eq ''||'' || $op eq ''or'') { $t = $got || $exp }'#10'    elsif ($op eq ''=~'') { $t = $got =~ $exp }'#10'    else { $t = eval "\$got $op \$exp" }'#10);
  ZA(S, '    ok($t, $name) or diag(sprintf("    %s\n        %s\n    %s", _q($got), $op, _q($exp)));'#10'    return $t;'#10'}'#10#10'sub _deep {'#10'    my ($a, $b, $path) = @_;'#10'    return '''' if !defined $a && !defined $b;'#10);
  ZA(S, '    return "$path" if !defined $a || !defined $b;'#10'    my ($ra, $rb) = (ref $a, ref $b);'#10'    if (!$ra && !$rb) { return $a eq $b ? '''' : $path }'#10'    return $path if $ra ne $rb;'#10);
  ZA(S, '    if ($ra eq ''ARRAY'' || UNIVERSAL::isa($a, ''ARRAY'')) {'#10'        return "$path" if @$a != @$b;'#10'        for my $i (0 .. $#$a) { my $r = _deep($a->[$i], $b->[$i], "$path\->[$i]"); return $r if length $r }'#10);
  ZA(S, '        return '''';'#10'    }'#10'    if ($ra eq ''HASH'' || UNIVERSAL::isa($a, ''HASH'')) {'#10'        return "$path" if keys(%$a) != keys(%$b);'#10);
  ZA(S, '        for my $k (sort keys %$a) { return "$path\->{$k}" unless exists $b->{$k}; my $r = _deep($a->{$k}, $b->{$k}, "$path\->{$k}"); return $r if length $r }'#10'        return '''';'#10'    }'#10);
  ZA(S, '    if ($ra eq ''SCALAR'' || $ra eq ''REF'') { return _deep($$a, $$b, "\${$path}") }'#10'    return $a == $b ? '''' : $path;'#10'}'#10#10'sub is_deeply {'#10'    my ($got, $exp, $name) = @_;'#10);
  ZA(S, '    my $r = _deep($got, $exp, ''$got'');'#10'    my $t = $r eq '''';'#10'    ok($t, $name) or diag("    Structures begin differing at:\n          $r");'#10'    return $t;'#10'}'#10);
  ZA(S, 'sub eq_array { return _deep($_[0], $_[1], '''') eq '''' }'#10'sub eq_hash { return _deep($_[0], $_[1], '''') eq '''' }'#10'sub eq_set { my ($a, $b) = @_; return eq_array([sort @$a], [sort @$b]) }'#10#10);
  ZA(S, 'sub pass (;$) { ok(1, $_[0]) }'#10'sub fail (;$) { ok(0, $_[0]) }'#10#10'sub skip {'#10'    my ($why, $n) = @_;'#10'    $n = 1 unless defined $n;'#10);
  ZA(S, '    for (1 .. $n) { $Count++; print "${Indent}ok $Count # skip" . (defined $why ? " $why" : '''') . "\n" }'#10'    no warnings;'#10'    last SKIP;'#10'}'#10'sub todo_skip { skip(@_) }'#10#10);
  ZA(S, 'sub BAIL_OUT { print "Bail out!  $_[0]\n"; exit 255 }'#10#10'sub use_ok ($;@) {'#10'    my ($mod, @imports) = @_;'#10'    my $caller = caller;'#10);
  ZA(S, '    my $code = "package $caller; use $mod" . (@imports ? '' @imports'' : '''') . "; 1";'#10'    my $r = eval $code;'#10'    ok($r, "use $mod;") or diag("    Tried to use ''$mod''.\n    Error:  $@");'#10'    return $r;'#10'}'#10);
  ZA(S, #10'sub require_ok ($) {'#10'    my $mod = shift;'#10'    my $r = eval "require $mod; 1";'#10'    ok($r, "require $mod;") or diag("    Tried to require ''$mod''.\n    Error:  $@");'#10'    return $r;'#10'}'#10#10);
  ZA(S, 'sub can_ok ($@) {'#10'    my ($proto, @methods) = @_;'#10'    my $class = ref $proto || $proto;'#10'    my @nok = grep { !$proto->can($_) } @methods;'#10);
  ZA(S, '    my $name = @methods == 1 ? "$class->can(''$methods[0]'')" : "$class->can(...)";'#10'    ok(!@nok, $name) or diag(join("\n", map { "    $class->can(''$_'') failed" } @nok));'#10'    return !@nok;'#10'}'#10#10);
  ZA(S, 'sub isa_ok ($$;$) {'#10'    my ($obj, $class, $what) = @_;'#10'    my $t = defined $obj && (ref $obj ? UNIVERSAL::isa($obj, $class) : UNIVERSAL::isa($obj, $class));'#10);
  ZA(S, '    my $desc = defined $what ? $what : (ref $obj ? ''An object of class \'''' . ref($obj) . ''\'''' : "The class (or class-like) ''$obj''");'#10'    ok($t, "$desc isa ''$class''");'#10'    return $t;'#10'}'#10#10'sub new_ok {'#10);
  ZA(S, '    my ($class, $args, $name) = @_;'#10'    $args = [] unless $args;'#10'    my $obj = eval { $class->new(@$args) };'#10'    isa_ok($obj, $class, defined $name ? $name : "The object");'#10'    return $obj;'#10'}'#10#10);
  ZA(S, 'sub subtest {'#10'    my ($name, $code) = @_;'#10'    my ($c, $f, $p, $np) = ($Count, $Failed, $Planned, $NoPlan);'#10'    my $ind = $Indent;'#10'    print "$Indent# Subtest: $name\n";'#10);
  ZA(S, '    $Count = 0; $Failed = 0; $Planned = undef;'#10'    {'#10'        local $Indent = "$ind    ";'#10'        eval { $code->(); 1 } or do { print "$Indent# died: $@" unless $@ =~ /^Test::More::skip/ };'#10);
  ZA(S, '        print "${Indent}1..$Count\n" unless defined $Planned;'#10'    }'#10'    my $ok = $Failed == 0 && (!defined $Planned || $Planned == $Count);'#10'    ($Count, $Failed, $Planned, $NoPlan) = ($c, $f, $p, $np);'#10);
  ZA(S, '    return ok($ok, $name);'#10'}'#10#10'sub done_testing {'#10'    my $n = shift;'#10'    $n = $Count unless defined $n;'#10'    print "${Indent}1..$n\n" unless defined $Planned;'#10'    $Planned = $n unless defined $Planned;'#10);
  ZA(S, '    $Done = 1;'#10'    return 1;'#10'}'#10#10'END {'#10'    if ($Indent eq '''') {'#10'        if (defined $Planned && $Planned != $Count) {'#10);
  ZA(S, '            print STDERR "# Looks like you planned $Planned test" . ($Planned == 1 ? '''' : ''s'') . " but ran $Count.\n";'#10'            $? = 255 unless $?;'#10'        } elsif ($NoPlan && !$Done) {'#10);
  ZA(S, '            print "1..$Count\n";'#10'        }'#10'        if ($Failed) {'#10'            print STDERR "# Looks like you failed $Failed test" . ($Failed == 1 ? '''' : ''s'') . " of $Count.\n";'#10);
  ZA(S, '            $? = $Failed > 254 ? 254 : $Failed;'#10'        }'#10'    }'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc19(Var S : AnsiString);
{ Test/Simple.pm }
Begin
  S := '';
  ZA(S, 'package Test::Simple;'#10'require Test::More;'#10'our $VERSION = ''1.302195'';'#10'sub import {'#10'    my $class = shift;'#10'    my $caller = caller;'#10'    Test::More::plan(@_) if @_;'#10'    no strict ''refs'';'#10);
  ZA(S, '    *{"${caller}::ok"} = \&Test::More::ok;'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc20(Var S : AnsiString);
{ Text/ParseWords.pm }
Begin
  S := '';
  ZA(S, 'package Text::ParseWords;'#10'our $VERSION = ''3.31'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(shellwords quotewords nested_quotewords parse_line);'#10'our @EXPORT_OK = qw(old_shellwords);'#10#10'sub shellwords {'#10);
  ZA(S, '    my @lines = @_;'#10'    my @all;'#10'    foreach my $l (@lines) {'#10'        $l =~ s/^\s+//;'#10'        my @w = parse_line(''\s+'', 0, $l);'#10'        pop @w if @w && !defined $w[-1];'#10'        push @all, @w;'#10);
  ZA(S, '    }'#10'    return @all;'#10'}'#10#10'sub quotewords {'#10'    my ($delim, $keep, @lines) = @_;'#10'    my @all;'#10'    foreach my $l (@lines) {'#10'        my @w = parse_line($delim, $keep, $l);'#10);
  ZA(S, '        return () unless @w || !length($l);'#10'        push @all, @w;'#10'    }'#10'    return @all;'#10'}'#10#10'sub nested_quotewords {'#10'    my ($delim, $keep, @lines) = @_;'#10'    my @all;'#10);
  ZA(S, '    for my $i (0 .. $#lines) { $all[$i] = [ parse_line($delim, $keep, $lines[$i]) ] }'#10'    return @all;'#10'}'#10#10'sub parse_line {'#10'    my ($delimiter, $keep, $line) = @_;'#10'    my @pieces;'#10'    my $word = '''';'#10);
  ZA(S, '    my $have = 0;'#10'    no warnings;'#10'    while (length $line) {'#10'        if ($line =~ s/^"((?:\\.|[^\\"])*)"//s) {'#10'            my $q = $1;'#10);
  ZA(S, '            if ($keep) { $word .= "\"$q\"" } else { $q =~ s/\\(.)/$1/gs; $word .= $q }'#10'            $have = 1;'#10'        } elsif ($line =~ s/^''((?:\\.|[^\\''])*)''//s) {'#10'            my $q = $1;'#10);
  ZA(S, '            if ($keep) { $word .= "''$q''" } else { $q =~ s/\\([\\''])/$1/g; $word .= $q }'#10'            $have = 1;'#10'        } elsif ($line =~ s/^($delimiter)//s) {'#10);
  ZA(S, '            push @pieces, $word if $have || length $word;'#10'            push @pieces, $1 if $keep eq ''delimiters'';'#10'            $word = '''';'#10'            $have = 0;'#10'        } elsif ($line =~ s/^\\(.)//s) {'#10);
  ZA(S, '            $word .= $keep ? "\\$1" : $1;'#10'            $have = 1;'#10'        } elsif ($line =~ s/^([^"''\\]+?)(?=$delimiter|["''\\]|\z)//s) {'#10'            $word .= $1;'#10'            $have = 1;'#10'        } else {'#10);
  ZA(S, '            $word .= substr($line, 0, 1, '''');'#10'            $have = 1;'#10'        }'#10'    }'#10'    push @pieces, $word if $have || length $word;'#10'    return @pieces;'#10'}'#10);
  ZA(S, 'sub old_shellwords { return shellwords(@_) }'#10'1;'#10#10);
End;

Procedure ModSrc21(Var S : AnsiString);
{ Text/Wrap.pm }
Begin
  S := '';
  ZA(S, 'package Text::Wrap;'#10'our $VERSION = ''2021.0814'';'#10'our @ISA = (''Exporter'');'#10'our @EXPORT = qw(wrap fill);'#10'our @EXPORT_OK = qw($columns $break $huge);'#10'our $columns = 76;'#10'our $break = ''\s'';'#10);
  ZA(S, 'our $huge = ''wrap'';'#10'our $unexpand = 1;'#10'our $tabstop = 8;'#10'our $separator = "\n";'#10#10'sub wrap {'#10'    my ($ip, $xp, @t) = @_;'#10'    my $text = join('' '', @t);'#10'    $text =~ s/\s+/ /g;'#10);
  ZA(S, '    $text =~ s/^ //;'#10'    my $out = '''';'#10'    my $lead = $ip;'#10'    my $width = $columns - 1;'#10'    while (length($lead) + length($text) > $width) {'#10'        my $room = $width - length($lead);'#10);
  ZA(S, '        if ($room < 1) { $room = 1 }'#10'        my $chunk = substr($text, 0, $room + 1);'#10'        my $p = rindex($chunk, '' '');'#10'        if ($p <= 0) {'#10);
  ZA(S, '            if ($huge eq ''overflow'') { $p = index($text, '' ''); last if $p < 0 }'#10'            else { $p = $room }'#10'            $out .= $lead . substr($text, 0, $p) . $separator;'#10);
  ZA(S, '            $text = substr($text, $p);'#10'            $text =~ s/^ //;'#10'        } else {'#10'            $out .= $lead . substr($text, 0, $p) . $separator;'#10'            $text = substr($text, $p + 1);'#10'        }'#10);
  ZA(S, '        $lead = $xp;'#10'    }'#10'    $out .= $lead . $text;'#10'    return $out;'#10'}'#10#10'sub fill {'#10'    my ($ip, $xp, @raw) = @_;'#10'    my @para;'#10'    foreach my $pp (split(/\n\s+/, join("\n", @raw))) {'#10);
  ZA(S, '        $pp =~ s/\s+/ /g;'#10'        push @para, wrap($ip, $xp, $pp);'#10'    }'#10'    return join("\n\n", @para);'#10'}'#10'1;'#10#10);
End;

Procedure ModSrc22(Var S : AnsiString);
{ blib.pm }
Begin
  S := '';
  ZA(S, 'package blib;'#10'our $VERSION = ''1.07'';'#10'# use blib / -Mblib : ajoute blib/lib et blib/arch a @INC (cherche blib'#10'# dans le repertoire courant et jusqu''a cinq repertoires parents)'#10'sub import {'#10);
  ZA(S, '    my ($class, $dir) = @_;'#10'    $dir = ''.'' unless defined $dir;'#10'    my $try = $dir;'#10'    for my $i (0 .. 5) {'#10'        if (-d "$try/blib") {'#10'            unshift @INC, "$try/blib/arch", "$try/blib/lib";'#10);
  ZA(S, '            return;'#10'        }'#10'        $try = "$try/..";'#10'    }'#10'    die "Cannot find blib even in $dir/../../../../..\n";'#10'}'#10'1;'#10#10);
End;

Function BuiltinModuleSrc(Const Name : AnsiString; Var Src : AnsiString) : Boolean;
Begin
  Result := True;
  If Name = 'Carp.pm' Then Begin ModSrc0(Src); Exit; End;
  If Name = 'Data/Dumper.pm' Then Begin ModSrc1(Src); Exit; End;
  If Name = 'Digest/MD5.pm' Then Begin ModSrc2(Src); Exit; End;
  If Name = 'ExtUtils/MakeMaker.pm' Then Begin ModSrc3(Src); Exit; End;
  If Name = 'File/Basename.pm' Then Begin ModSrc4(Src); Exit; End;
  If Name = 'File/Copy.pm' Then Begin ModSrc5(Src); Exit; End;
  If Name = 'File/Find.pm' Then Begin ModSrc6(Src); Exit; End;
  If Name = 'File/Path.pm' Then Begin ModSrc7(Src); Exit; End;
  If Name = 'File/Spec.pm' Then Begin ModSrc8(Src); Exit; End;
  If Name = 'File/Spec/Functions.pm' Then Begin ModSrc9(Src); Exit; End;
  If Name = 'File/Temp.pm' Then Begin ModSrc10(Src); Exit; End;
  If Name = 'Getopt/Long.pm' Then Begin ModSrc11(Src); Exit; End;
  If Name = 'Getopt/Std.pm' Then Begin ModSrc12(Src); Exit; End;
  If Name = 'IPC/Open2.pm' Then Begin ModSrc13(Src); Exit; End;
  If Name = 'IPC/Open3.pm' Then Begin ModSrc14(Src); Exit; End;
  If Name = 'JSON/PP.pm' Then Begin ModSrc15(Src); Exit; End;
  If Name = 'Symbol.pm' Then Begin ModSrc16(Src); Exit; End;
  If Name = 'Term/ANSIColor.pm' Then Begin ModSrc17(Src); Exit; End;
  If Name = 'Test/More.pm' Then Begin ModSrc18(Src); Exit; End;
  If Name = 'Test/Simple.pm' Then Begin ModSrc19(Src); Exit; End;
  If Name = 'Text/ParseWords.pm' Then Begin ModSrc20(Src); Exit; End;
  If Name = 'Text/Wrap.pm' Then Begin ModSrc21(Src); Exit; End;
  If Name = 'blib.pm' Then Begin ModSrc22(Src); Exit; End;
  Result := False;
End;

Function BuiltinModuleList : AnsiString;
Begin
  Result := 'Carp Data::Dumper Digest::MD5 ExtUtils::MakeMaker File::Basename File::Copy File::Find File::Path File::Spec File::Spec::Functions File::Temp Getopt::Long Getopt::Std IPC::Open2 IPC::Open3 JSON::PP Symbol Term::ANSIColor Test::More Test::Simple Text::ParseWords Text::Wrap blib';
End;

{ ==================================================================== }
{ Partie 9 - Modules integres (natifs et en Perl)                      }
{ ==================================================================== }

Const
  nfUnivIsa = 1; nfUnivCan = 2; nfUnivDoes = 3; nfUnivVersion = 4;
  nfExpImport = 10; nfExpToLevel = 11; nfExpOkTags = 12; nfExpTags = 13; nfExpRequireVersion = 14;
  nfBlessed = 20; nfReftype = 21; nfLooksNum = 22; nfRefaddr = 23; nfWeaken = 24; nfIsweak = 25;
  nfDualvar = 26; nfReadonly = 27; nfOpenhandle = 28; nfUnweaken = 29; nfIsvstring = 30; nfIsdual = 31;
  nfFirst = 40; nfAny = 41; nfAll = 42; nfNone = 43; nfNotall = 44; nfReduce = 45; nfReductions = 46;
  nfSum = 47; nfSum0 = 48; nfProduct = 49; nfMax = 50; nfMin = 51; nfMaxstr = 52; nfMinstr = 53;
  nfShuffle = 54; nfUniq = 55; nfUniqnum = 56; nfUniqint = 57; nfPairs = 58; nfPairkeys = 59;
  nfPairvalues = 60; nfPairmap = 61; nfPairgrep = 62; nfHead = 63; nfTail = 64; nfZip = 65; nfMesh = 66;
  nfUnpairs = 67; nfSample = 68;
  nfFloor = 80; nfCeil = 81; nfFmod = 82; nfPow = 83; nfStrftime = 84; nfMktime = 85; nfStrtol = 86;
  nfStrtod = 87; nfIsatty = 88; nfPExit = 89; nfSetlocale = 90; nfFabs = 91; nfLog10 = 92; nfTan = 93;
  nfAsin = 94; nfAcos = 95; nfAtan = 96; nfSinh = 97; nfCosh = 98; nfTanh = 99; nfToupper = 100;
  nfTolower = 101; nfDifftime = 102; nfCtime = 103; nfAsctime = 104; nfUname = 105; nfPGetcwd = 106;
  nfErrno = 107; nfRound = 108; nfTrunc = 109; nfLround = 110; nfIsnan = 111; nfIsinf = 112; nfLog2 = 113;
  nfCbrt = 114; nfLog1p = 115; nfExpm1 = 116; nfDup2 = 117; nfPGetpid = 118; nfFmin = 119; nfFmax = 120;
  nfCwd = 130; nfAbsPath = 131;
  nfHiTime = 140; nfHiSleep = 141; nfUsleep = 142; nfGettimeofday = 143; nfTvInterval = 144; nfNanosleep = 145;
  nfTimegm = 150; nfTimelocal = 151; nfTimegmNC = 152; nfTimelocalNC = 153; nfTimegmModern = 154;
  nfTimelocalModern = 155; nfTimegmPosix = 156; nfTimelocalPosix = 157;
  nfDump = 160;
  nfConstImport = 170; nfOvlImport = 171; nfOvlStrVal = 172; nfOvlOverloaded = 173; nfOvlMethod = 174;
  nfWarnEnabled = 175; nfWarnWarnif = 176; nfWarnWarn = 177;
  nfIOFileNew = 180; nfIOHandleNew = 181; nfIOFileTmp = 182; nfIOMeth = 183;
  nfUtf8Noop = 190; nfUtf8True = 191; nfUtf8False = 192; nfEncode = 193;
  nfDclone = 200; nfB64Enc = 201; nfB64Dec = 202; nfMd5Hex = 203; nfMd5 = 204; nfMd5B64 = 205;
  nfHostname = 206; nfInternalsSvRO = 207; nfMroGet = 208; nfMroSet = 209; nfReIsRegexp = 210;
  nfZRun = 211; nfIsNum = 212; nfZRunCmd = 213;

Var
  ModulesInit : Boolean;

Procedure DefNative(Const Full : AnsiString; Code : LongInt; Const Proto : AnsiString);
Var G : PGV; C : PCV; P : LongInt;
Begin
  G := SymGet(Full);
  C := NewCV;
  P := LastDelimPos(Full);
  If P > 0 Then
  Begin
    C^.Pkg := Copy(Full, 1, P - 2);
    C^.Name := Full;
  End
  Else
  Begin
    C^.Pkg := 'main';
    C^.Name := 'main::' + Full;
  End;
  C^.Native := Code;
  C^.Defined := True;
  If Proto <> '-' Then
  Begin
    C^.HasProto := True;
    C^.Proto := Proto;
  End;
  G^.Cv := C;
End;

Procedure DefConst(Const Full : AnsiString; Const V : TValue);
Var G : PGV; C : PCV;
Begin
  G := SymGet(Full);
  C := NewCV;
  C^.Name := Full;
  C^.Pkg := Copy(Full, 1, LastDelimPos(Full) - 2);
  C^.IsConst := True;
  C^.ConstV := V;
  C^.Defined := True;
  C^.HasProto := True;
  C^.Proto := '';
  G^.Cv := C;
End;

Procedure SetList(Const Full, Items : AnsiString);
Var A : PAV; P, Q : LongInt;
Begin
  A := GvAV(SymGet(Full));
  P := 1;
  While P <= Length(Items) Do
  Begin
    While (P <= Length(Items)) And (Items[P] = ' ') Do Inc(P);
    If P > Length(Items) Then Break;
    Q := P;
    While (Q <= Length(Items)) And (Items[Q] <> ' ') Do Inc(Q);
    AvPush(A, MkStr(Copy(Items, P, Q - P)));
    P := Q;
  End;
End;

Procedure SetIsa(Const Pkg, Parent : AnsiString);
Begin
  AvPush(GvAV(SymGet(Pkg + '::ISA')), MkStr(Parent));
End;

Procedure SetTag(Const Pkg, Tag, Items : AnsiString);
Var A : PAV; H : PHV; Tmp : AnsiString;
Begin
  Tmp := Pkg + '::(TAG' + Tag;
  SetList(Tmp, Items);
  A := GvAV(SymGet(Tmp));
  H := GvHV(SymGet(Pkg + '::EXPORT_TAGS'));
  HvStore(H, Tag, MkRef(A));
End;

{ ---- Exporter ---- }

Procedure ExportSym(Const FromPkg, ToPkg, Sym0 : AnsiString);
Var Sig : Char; Nm : AnsiString; Src, Dst : PGV;
Begin
  Nm := Sym0;
  Sig := '&';
  If (Nm <> '') And (Nm[1] In ['$', '@', '%', '&', '*']) Then
  Begin
    Sig := Nm[1];
    Nm := Copy(Nm, 2, MaxLongInt);
  End;
  Src := SymGet(FromPkg + '::' + Nm);
  Dst := SymGet(ToPkg + '::' + Nm);
  Case Sig Of
    { variable importee : declaree pour use strict (drapeau ofWeak) }
    '$' : Begin Dst^.Sv := GvSV(Src); Dst^.Sv^.H.Flags := Dst^.Sv^.H.Flags Or ofWeak; End;
    '@' : Begin Dst^.Av := GvAV(Src); Dst^.Av^.H.Flags := Dst^.Av^.H.Flags Or ofWeak; End;
    '%' : Begin Dst^.Hv := GvHV(Src); Dst^.Hv^.H.Flags := Dst^.Hv^.H.Flags Or ofWeak; End;
    '*' :
      Begin
        Dst^.Sv := GvSV(Src); Dst^.Av := GvAV(Src); Dst^.Hv := GvHV(Src); Dst^.Cv := Src^.Cv; Dst^.Io := Src^.Io;
      End;
  Else
    If Src^.Cv = Nil Then
      DieStr('Undefined subroutine &' + FromPkg + '::' + Nm + ' called')
    Else Dst^.Cv := Src^.Cv;
  End;
End;

Function ListHas(A : PAV; Const S : AnsiString) : Boolean;
Var K : LongInt; T, U : AnsiString;
Begin
  Result := False;
  If A = Nil Then Exit;
  U := S;
  If (U <> '') And (U[1] = '&') Then U := Copy(U, 2, MaxLongInt);
  For K := 0 To AvLen(A) - 1 Do
  Begin
    T := SvStr(AvFetch(A, K));
    If (T <> '') And (T[1] = '&') Then T := Copy(T, 2, MaxLongInt);
    If T = U Then Begin Result := True; Exit; End;
  End;
End;

Procedure AddNames(A : PAV; Var Names : TStrArr; Var N : LongInt);
Var K : LongInt;
Begin
  If A = Nil Then Exit;
  For K := 0 To AvLen(A) - 1 Do
  Begin
    If N >= Length(Names) Then SetLength(Names, N * 2 + 16);
    Names[N] := SvStr(AvFetch(A, K));
    Inc(N);
  End;
End;

Procedure ExporterImport(Const Pkg, Target : AnsiString; Base, Cnt : LongInt);
Var Exp, ExpOk : PAV; G : PGV; Names, Final : TStrArr; NN, NF, K, J : LongInt; S, Errs : AnsiString;
    Tags : PHV; Sv : PSV; V : TValue; P : PRxProg; Caps : TIntArr; Neg, Found : Boolean;
Begin
  G := SymFind(Pkg + '::EXPORT');
  If G <> Nil Then Exp := G^.Av Else Exp := Nil;
  G := SymFind(Pkg + '::EXPORT_OK');
  If G <> Nil Then ExpOk := G^.Av Else ExpOk := Nil;
  G := SymFind(Pkg + '::EXPORT_TAGS');
  If G <> Nil Then Tags := G^.Hv Else Tags := Nil;
  NN := 0;
  SetLength(Names, 16);
  If Cnt = 0 Then AddNames(Exp, Names, NN)
  Else
    For K := 0 To Cnt - 1 Do
    Begin
      S := ValStr(Stk[Base + K]);
      Neg := (S <> '') And (S[1] = '!');
      If Neg Then S := Copy(S, 2, MaxLongInt);
      If (K = 0) And Neg Then AddNames(Exp, Names, NN);
      If (S <> '') And (S[1] = ':') Then
      Begin
        S := Copy(S, 2, MaxLongInt);
        NF := NN;
        If S = 'DEFAULT' Then AddNames(Exp, Names, NN)
        Else If S = 'all' Then Begin AddNames(Exp, Names, NN); AddNames(ExpOk, Names, NN); End
        Else
        Begin
          Sv := Nil;
          If Tags <> Nil Then Sv := HvFetch(Tags, S);
          If Sv = Nil Then DieStr('"' + S + '" is not defined in %' + Pkg + '::EXPORT_TAGS');
          V := SvGet(Sv);
          If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then AddNames(PAV(V.P), Names, NN);
        End;
        If Neg Then
        Begin
          { retirer les noms ajoutes et leurs doubles }
          For J := NF To NN - 1 Do
          Begin
            S := Names[J];
            For NF := 0 To NN - 1 Do If Names[NF] = S Then Names[NF] := '';
          End;
        End;
        Continue;
      End;
      If (S <> '') And (S[1] = '/') Then
      Begin
        P := RxCompilePat(Copy(S, 2, Length(S) - 2), '');
        NF := NN;
        For J := 0 To AvLen(Exp) - 1 Do
          If RxExec(P, SvStr(AvFetch(Exp, J)), 0, 0, -1, Caps) Then
          Begin
            If NN >= Length(Names) Then SetLength(Names, NN * 2 + 16);
            Names[NN] := SvStr(AvFetch(Exp, J)); Inc(NN);
          End;
        If ExpOk <> Nil Then
          For J := 0 To AvLen(ExpOk) - 1 Do
            If RxExec(P, SvStr(AvFetch(ExpOk, J)), 0, 0, -1, Caps) Then
            Begin
              If NN >= Length(Names) Then SetLength(Names, NN * 2 + 16);
              Names[NN] := SvStr(AvFetch(ExpOk, J)); Inc(NN);
            End;
        If Neg Then
          For J := NF To NN - 1 Do
          Begin
            S := Names[J];
            For NF := 0 To NN - 1 Do If Names[NF] = S Then Names[NF] := '';
          End;
        Continue;
      End;
      If Neg Then
      Begin
        For J := 0 To NN - 1 Do If (Names[J] = S) Or (Names[J] = '&' + S) Then Names[J] := '';
        Continue;
      End;
      If NN >= Length(Names) Then SetLength(Names, NN * 2 + 16);
      Names[NN] := S;
      Inc(NN);
    End;
  Errs := '';
  NF := 0;
  For K := 0 To NN - 1 Do
  Begin
    S := Names[K];
    If S = '' Then Continue;
    If (Cnt > 0) And Not ListHas(Exp, S) And Not ListHas(ExpOk, S) Then
    Begin
      { version ? }
      If (S[1] In ['0'..'9']) Then Continue;
      Errs := Errs + '"' + S + '" is not exported by the ' + Pkg + ' module' + #10;
      Continue;
    End;
    Found := False;
    For J := 0 To NF - 1 Do If Final[J] = S Then Found := True;
    If Found Then Continue;
    SetLength(Final, NF + 1);
    Final[NF] := S;
    Inc(NF);
  End;
  If Errs <> '' Then
  Begin
    WarnStr(Copy(Errs, 1, Length(Errs) - 1));
    DieStr('Can''t continue after import errors');
  End;
  For K := 0 To NF - 1 Do ExportSym(Pkg, Target, Final[K]);
End;

{ ---- Data::Dumper ---- }

Type
  TDumpCfg = Record
    Indent, Terse, Useqq, Sortkeys, Maxdepth, Quotekeys, Trailing : LongInt;
    Pair : AnsiString;
    SeenP : Array Of Pointer;
    SeenPath : TStrArr;
    NSeen : LongInt;
  End;

Function DumpQuote(Const S : AnsiString; Qq : Boolean) : AnsiString;
Var K : LongInt; C : Char;
Begin
  If Not Qq Then
  Begin
    Result := '''';
    For K := 1 To Length(S) Do
    Begin
      If (S[K] = '''') Or (S[K] = '\') Then Result := Result + '\';
      Result := Result + S[K];
    End;
    Result := Result + '''';
    Exit;
  End;
  Result := '"';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    Case C Of
      '"', '\', '$', '@' : Result := Result + '\' + C;
      #10 : Result := Result + '\n';
      #13 : Result := Result + '\r';
      #9 : Result := Result + '\t';
      #12 : Result := Result + '\f';
      #8 : Result := Result + '\b';
      #7 : Result := Result + '\a';
      #27 : Result := Result + '\e';
    Else
      If (C < ' ') Or (C > '~') Then Result := Result + '\' + UIntToBase(Ord(C), 8, False)
      Else Result := Result + C;
    End;
  End;
  Result := Result + '"';
End;

Function IsDumpNum(Const S : AnsiString) : Boolean;
Var K, St : LongInt;
Begin
  Result := False;
  If S = '0' Then Begin Result := True; Exit; End;
  St := 1;
  If (S <> '') And (S[1] = '-') Then St := 2;
  If (Length(S) < St) Or (Length(S) - St + 1 > 9) Then Exit;
  If Not (S[St] In ['1'..'9']) Then Exit;
  For K := St + 1 To Length(S) Do If Not (S[K] In ['0'..'9']) Then Exit;
  Result := True;
End;

Function DumpVal(Var Cfg : TDumpCfg; Const V0 : TValue; Col, Level : LongInt; Const Path : AnsiString) : AnsiString;
Var V : TValue; O : PObj; K, NC, J, Cnt, InnerCol, Idx : LongInt; Pre, Post, Sep, Nl, Ind, CloseInd, S, Key, KS, Kp : AnsiString;
    A : PAV; H : PHV; Keys : TStrArr; T : AnsiString; Blessed : Boolean; Order : TIntArr;
Begin
  V := V0;
  If V.K = vkAlias Then V := PSV(V.P)^.V;
  Case V.K Of
    vkUndef : Begin Result := 'undef'; Exit; End;
    vkInt, vkUInt :
      Begin
        S := ValStr(V);
        If IsDumpNum(S) Then Result := S Else Result := DumpQuote(S, Cfg.Useqq <> 0);
        Exit;
      End;
    vkGlob :
      Begin
        T := PGV(V.P)^.Name;
        If StartsWith(T, 'main::') Then T := Copy(T, 5, MaxLongInt);
        Result := '\*' + T;
        Result := Copy(Result, 2, MaxLongInt);
        Exit;
      End;
    vkRef : ;
  Else
    S := ValStr(V);
    If IsDumpNum(S) And (V.K <> vkStr) Then Result := S
    Else If IsDumpNum(S) Then Result := '''' + S + ''''
    Else Result := DumpQuote(S, Cfg.Useqq <> 0);
    If (V.K = vkStr) And IsDumpNum(S) Then Result := '''' + S + '''';
    Exit;
  End;
  O := PObj(V.P);
  { deja vu ? }
  For K := 0 To Cfg.NSeen - 1 Do
    If Cfg.SeenP[K] = Pointer(O) Then
    Begin
      Result := Cfg.SeenPath[K];
      Exit;
    End;
  If Cfg.NSeen >= Length(Cfg.SeenP) Then
  Begin
    SetLength(Cfg.SeenP, Cfg.NSeen * 2 + 16);
    SetLength(Cfg.SeenPath, Cfg.NSeen * 2 + 16);
  End;
  Cfg.SeenP[Cfg.NSeen] := O;
  If (O^.Kind = okSV) Then Cfg.SeenPath[Cfg.NSeen] := '${' + Path + '}'
  Else Cfg.SeenPath[Cfg.NSeen] := Path;
  Inc(Cfg.NSeen);
  Blessed := (O^.Bless <> '') And Not ((O^.Kind = okSV) And (PSV(O)^.Aux = -7));
  If (Cfg.Maxdepth > 0) And (Level > Cfg.Maxdepth) Then
  Begin
    Result := '''' + ValStr(V) + '''';
    Exit;
  End;
  Pre := '';
  If Blessed Then
  Begin
    Pre := 'bless( ';
    Col := Col + 7;
  End;
  If Cfg.Indent >= 2 Then
  Begin
    InnerCol := Col + 2;
    Ind := RepStr(' ', InnerCol);
    CloseInd := RepStr(' ', Col);
    Nl := #10;
  End
  Else If Cfg.Indent = 1 Then
  Begin
    Ind := RepStr('  ', Level + 1);
    CloseInd := RepStr('  ', Level);
    Nl := #10;
    InnerCol := 0;
  End
  Else
  Begin
    Ind := '';
    CloseInd := '';
    Nl := '';
    InnerCol := 0;
  End;
  Case O^.Kind Of
    okAV :
      Begin
        A := PAV(O);
        Cnt := AvLen(A);
        If Cnt = 0 Then S := '[]'
        Else
        Begin
          S := '[' + Nl;
          For K := 0 To Cnt - 1 Do
          Begin
            If Level = 0 Then Kp := Path + '->[' + IntToStr(K) + ']' Else Kp := Path + '[' + IntToStr(K) + ']';
            S := S + Ind + DumpVal(Cfg, SvGet(AvFetch(A, K)), InnerCol, Level + 1, Kp);
            If (K < Cnt - 1) Or (Cfg.Trailing <> 0) Then S := S + ',';
            S := S + Nl;
          End;
          S := S + CloseInd + ']';
        End;
      End;
    okHV :
      Begin
        H := PHV(O);
        NC := 0;
        SetLength(Keys, H^.Cnt);
        For K := 0 To H^.Used - 1 Do
          If H^.Vals[K] <> Nil Then
          Begin
            Keys[NC] := H^.Keys[K];
            Inc(NC);
          End;
        If Cfg.Sortkeys <> 0 Then SortStrs(Keys, NC);
        If NC = 0 Then S := '{}'
        Else
        Begin
          S := '{' + Nl;
          For K := 0 To NC - 1 Do
          Begin
            Key := Keys[K];
            If (Cfg.Quotekeys = 0) And (IsDumpNum(Key) Or ((Key <> '') And IsIdStart(Key[1]) And (Pos('::', Key) = 0) And (Pos(' ', Key) = 0))) Then KS := Key
            Else KS := DumpQuote(Key, Cfg.Useqq <> 0);
            If Level = 0 Then Kp := Path + '->{' + DumpQuote(Key, False) + '}' Else Kp := Path + '{' + DumpQuote(Key, False) + '}';
            T := Ind + KS + Cfg.Pair;
            S := S + T + DumpVal(Cfg, SvGet(HvFetch(H, Key)), InnerCol + Length(KS) + Length(Cfg.Pair), Level + 1, Kp);
            If (K < NC - 1) Or (Cfg.Trailing <> 0) Then S := S + ',';
            S := S + Nl;
          End;
          S := S + CloseInd + '}';
        End;
      End;
    okCV : S := 'sub { "DUMMY" }';
    okGV :
      Begin
        T := PGV(O)^.Name;
        If StartsWith(T, 'main::') Then T := Copy(T, 5, MaxLongInt);
        S := '\*' + T;
      End;
    okSV :
      Begin
        If PSV(O)^.Aux = -7 Then
        Begin
          T := PSV(O)^.V.S;
          { (?^flags:pat) -> qr/pat/flags }
          If StartsWith(T, '(?^') Then
          Begin
            J := Pos(':', T);
            Kp := Copy(T, 4, J - 4);
            T := Copy(T, J + 1, Length(T) - J - 1);
          End
          Else Kp := '';
          S := 'qr/' + ReplaceAll(T, '/', '\/') + '/' + Kp;
          If O^.Bless <> 'Regexp' Then S := 'bless( ' + S + ', ''' + O^.Bless + ''' )';
        End
        Else S := '\' + DumpVal(Cfg, PSV(O)^.V, Col + 1, Level + 1, '${' + Path + '}');
      End;
  Else
    S := '''' + ValStr(V) + '''';
  End;
  If Blessed Then S := Pre + S + ', ''' + O^.Bless + ''' )';
  Result := S;
  If Idx = 0 Then ;
End;

Function DumpAll(Base, Cnt : LongInt; Names : PAV; Var Cfg : TDumpCfg) : AnsiString;
Var K : LongInt; Nm, Pre, S : AnsiString;
Begin
  Result := '';
  For K := 0 To Cnt - 1 Do
  Begin
    Nm := '';
    If (Names <> Nil) And (K < AvLen(Names)) Then Nm := SvStr(AvFetch(Names, K));
    If Nm = '' Then Nm := '$VAR' + IntToStr(K + 1)
    Else If Not (Nm[1] In ['$', '*']) Then Nm := '$' + Nm
    Else If Nm[1] = '*' Then Nm := '$' + Copy(Nm, 2, MaxLongInt);
    Cfg.NSeen := 0;
    If Cfg.Terse <> 0 Then
    Begin
      S := DumpVal(Cfg, Stk[Base + K], 0, 0, Nm);
      If Cfg.Indent > 0 Then S := S + #10;
    End
    Else
    Begin
      Pre := Nm + ' = ';
      If Cfg.Indent >= 2 Then S := Pre + DumpVal(Cfg, Stk[Base + K], Length(Pre), 0, Nm) + ';'
      Else S := Pre + DumpVal(Cfg, Stk[Base + K], 0, 0, Nm) + ';';
      If Cfg.Indent > 0 Then S := S + #10;
    End;
    Result := Result + S;
  End;
End;

Function PkgVarInt(Const Name : AnsiString; Def : LongInt) : LongInt;
Var G : PGV; V : TValue;
Begin
  G := SymFind(Name);
  If (G = Nil) Or (G^.Sv = Nil) Then Begin Result := Def; Exit; End;
  V := SvGet(G^.Sv);
  If V.K = vkUndef Then Result := Def Else Result := ValInt(V);
End;

{ ---- strftime ---- }

Function Pad2(N : LongInt) : AnsiString;
Begin
  Result := IntToStr(N);
  If Length(Result) < 2 Then Result := '0' + Result;
End;

Function PerlStrftime(Const Fmt : AnsiString; Sec, Mi, Hr, Md, Mo, Yr, Wd, Yd : LongInt) : AnsiString;
Const DayN : Array[0..6] Of String[9] = ('Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday');
      MonN : Array[0..11] Of String[9] = ('January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December');
Var K : LongInt; C : Char; Y : LongInt; Days : LongInt;
Begin
  Result := '';
  Y := Yr + 1900;
  { normalisation : recalculer jour de semaine et de l'annee }
  Days := DaysFromCivil(Y, Mo + 1, 1) + Md - 1;
  Wd := (Days + 4) Mod 7;
  If Wd < 0 Then Inc(Wd, 7);
  Yd := Days - DaysFromCivil(Y, 1, 1);
  K := 1;
  While K <= Length(Fmt) Do
  Begin
    C := Fmt[K];
    If (C <> '%') Or (K = Length(Fmt)) Then
    Begin
      Result := Result + C;
      Inc(K);
      Continue;
    End;
    Inc(K);
    C := Fmt[K];
    If (C In ['E', 'O']) And (K < Length(Fmt)) Then Begin Inc(K); C := Fmt[K]; End;
    Case C Of
      'a' : Result := Result + Copy(DayN[Wd], 1, 3);
      'A' : Result := Result + DayN[Wd];
      'b', 'h' : Result := Result + Copy(MonN[Mo Mod 12], 1, 3);
      'B' : Result := Result + MonN[Mo Mod 12];
      'c' : Result := Result + Copy(DayN[Wd], 1, 3) + ' ' + Copy(MonN[Mo Mod 12], 1, 3) + ' ' + IfStr(Md < 10, ' ', '') + IntToStr(Md) + ' ' + Pad2(Hr) + ':' + Pad2(Mi) + ':' + Pad2(Sec) + ' ' + IntToStr(Y);
      'C' : Result := Result + Pad2(Y Div 100);
      'd' : Result := Result + Pad2(Md);
      'D' : Result := Result + Pad2(Mo + 1) + '/' + Pad2(Md) + '/' + Pad2(Y Mod 100);
      'e' : Result := Result + IfStr(Md < 10, ' ', '') + IntToStr(Md);
      'F' : Result := Result + IntToStr(Y) + '-' + Pad2(Mo + 1) + '-' + Pad2(Md);
      'G' : Result := Result + IntToStr(Y);
      'g' : Result := Result + Pad2(Y Mod 100);
      'H' : Result := Result + Pad2(Hr);
      'I' : If Hr Mod 12 = 0 Then Result := Result + '12' Else Result := Result + Pad2(Hr Mod 12);
      'j' : Begin Result := Result + IntToStr(Yd + 1); While Length(IntToStr(Yd + 1)) < 3 Do Begin Insert('0', Result, Length(Result) - Length(IntToStr(Yd + 1)) + 1); Break; End; If Yd + 1 < 10 Then Insert('0', Result, Length(Result)); End;
      'k' : Result := Result + IfStr(Hr < 10, ' ', '') + IntToStr(Hr);
      'l' : If Hr Mod 12 = 0 Then Result := Result + '12' Else Result := Result + IfStr(Hr Mod 12 < 10, ' ', '') + IntToStr(Hr Mod 12);
      'm' : Result := Result + Pad2(Mo + 1);
      'M' : Result := Result + Pad2(Mi);
      'n' : Result := Result + #10;
      'p' : If Hr < 12 Then Result := Result + 'AM' Else Result := Result + 'PM';
      'P' : If Hr < 12 Then Result := Result + 'am' Else Result := Result + 'pm';
      'r' : Result := Result + PerlStrftime('%I:%M:%S %p', Sec, Mi, Hr, Md, Mo, Yr, Wd, Yd);
      'R' : Result := Result + Pad2(Hr) + ':' + Pad2(Mi);
      's' : Result := Result + IntToStr(Int64(Days) * 86400 + Hr * 3600 + Mi * 60 + Sec);
      'S' : Result := Result + Pad2(Sec);
      't' : Result := Result + #9;
      'T' : Result := Result + Pad2(Hr) + ':' + Pad2(Mi) + ':' + Pad2(Sec);
      'u' : If Wd = 0 Then Result := Result + '7' Else Result := Result + IntToStr(Wd);
      'U' : Result := Result + Pad2((Yd + 7 - Wd) Div 7);
      'W' : Result := Result + Pad2((Yd + 7 - ((Wd + 6) Mod 7)) Div 7);
      'V' : Result := Result + Pad2(((Yd + 7 - ((Wd + 6) Mod 7)) Div 7) + 1);
      'w' : Result := Result + IntToStr(Wd);
      'x' : Result := Result + Pad2(Mo + 1) + '/' + Pad2(Md) + '/' + Pad2(Y Mod 100);
      'X' : Result := Result + Pad2(Hr) + ':' + Pad2(Mi) + ':' + Pad2(Sec);
      'y' : Result := Result + Pad2(Y Mod 100);
      'Y' : Result := Result + IntToStr(Y);
      'z' : Result := Result + '+0000';
      'Z' : Result := Result + 'UTC';
      '%' : Result := Result + '%';
    Else
      Result := Result + '%' + C;
    End;
    Inc(K);
  End;
End;

Function FixJ(Const S : AnsiString) : AnsiString;
Begin
  Result := S;
End;

{ ---- base64 et MD5 ---- }

Const
  B64Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Function B64Encode(Const S, Eol : AnsiString) : AnsiString;
Var K, N, L : LongInt; W : LongWord; Line : AnsiString;
Begin
  Result := '';
  Line := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    N := Length(S) - K + 1;
    If N > 3 Then N := 3;
    W := Ord(S[K]) Shl 16;
    If N > 1 Then W := W Or (Ord(S[K + 1]) Shl 8);
    If N > 2 Then W := W Or Ord(S[K + 2]);
    Line := Line + B64Chars[(W Shr 18) And 63 + 1] + B64Chars[(W Shr 12) And 63 + 1];
    If N > 1 Then Line := Line + B64Chars[(W Shr 6) And 63 + 1] Else Line := Line + '=';
    If N > 2 Then Line := Line + B64Chars[W And 63 + 1] Else Line := Line + '=';
    Inc(K, 3);
    If Length(Line) >= 76 Then
    Begin
      Result := Result + Line + Eol;
      Line := '';
    End;
  End;
  If Line <> '' Then Result := Result + Line + Eol;
  L := 0;
  If L = 0 Then ;
End;

Function B64Decode(Const S : AnsiString) : AnsiString;
Var K, V, Bits, Acc : LongInt; C : Char;
Begin
  Result := '';
  Bits := 0;
  Acc := 0;
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    V := Pos(C, B64Chars) - 1;
    If V < 0 Then
    Begin
      If C = '=' Then Break;
      Continue;
    End;
    Acc := (Acc Shl 6) Or V;
    Inc(Bits, 6);
    If Bits >= 8 Then
    Begin
      Dec(Bits, 8);
      Result := Result + Chr((Acc Shr Bits) And 255);
    End;
  End;
End;

Function RolL(X : LongWord; N : LongInt) : LongWord;
Begin
  Result := (X Shl N) Or (X Shr (32 - N));
End;

Function Md5Raw(Const Msg : AnsiString) : AnsiString;
Const
  SS : Array[0..63] Of Byte = (7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,
    4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21);
Var KK : Array[0..63] Of LongWord; A0, B0, C0, D0, A, B, C, D, F, G, T : LongWord; M : AnsiString; I, J, Blk : LongInt;
    W : Array[0..15] Of LongWord; Len : QWord;
Begin
  For I := 0 To 63 Do KK[I] := LongWord(Trunc(Abs(Sin(I + 1)) * 4294967296.0));
  A0 := $67452301; B0 := $EFCDAB89; C0 := $98BADCFE; D0 := $10325476;
  M := Msg + #$80;
  While Length(M) Mod 64 <> 56 Do M := M + #0;
  Len := QWord(Length(Msg)) * 8;
  For I := 0 To 7 Do M := M + Chr((Len Shr (8 * I)) And 255);
  Blk := 0;
  While Blk < Length(M) Do
  Begin
    For I := 0 To 15 Do
      W[I] := LongWord(Ord(M[Blk + I * 4 + 1])) Or (LongWord(Ord(M[Blk + I * 4 + 2])) Shl 8) Or
              (LongWord(Ord(M[Blk + I * 4 + 3])) Shl 16) Or (LongWord(Ord(M[Blk + I * 4 + 4])) Shl 24);
    A := A0; B := B0; C := C0; D := D0;
    For I := 0 To 63 Do
    Begin
      Case I Div 16 Of
        0 : Begin F := (B And C) Or ((Not B) And D); G := I; End;
        1 : Begin F := (D And B) Or ((Not D) And C); G := (5 * I + 1) Mod 16; End;
        2 : Begin F := B Xor C Xor D; G := (3 * I + 5) Mod 16; End;
      Else
        Begin F := C Xor (B Or (Not D)); G := (7 * I) Mod 16; End;
      End;
      T := D;
      D := C;
      C := B;
      B := B + RolL(A + F + KK[I] + W[G], SS[I]);
      A := T;
    End;
    A0 := A0 + A; B0 := B0 + B; C0 := C0 + C; D0 := D0 + D;
    Inc(Blk, 64);
  End;
  Result := '';
  For J := 0 To 3 Do Result := Result + Chr((A0 Shr (8 * J)) And 255);
  For J := 0 To 3 Do Result := Result + Chr((B0 Shr (8 * J)) And 255);
  For J := 0 To 3 Do Result := Result + Chr((C0 Shr (8 * J)) And 255);
  For J := 0 To 3 Do Result := Result + Chr((D0 Shr (8 * J)) And 255);
End;

Function HexStr(Const S : AnsiString) : AnsiString;
Const HD = '0123456789abcdef';
Var K : LongInt;
Begin
  Result := '';
  For K := 1 To Length(S) Do Result := Result + HD[Ord(S[K]) Shr 4 + 1] + HD[Ord(S[K]) And 15 + 1];
End;

{ copie profonde (Storable::dclone) }
Function DeepCopy(Const V : TValue; Depth : LongInt) : TValue;
Var O, N : PObj; K : LongInt; A, A2 : PAV; H, H2 : PHV; S : PSV;
Begin
  Result := V;
  If (V.K <> vkRef) Or (Depth > 1000) Then Exit;
  O := PObj(V.P);
  Case O^.Kind Of
    okAV :
      Begin
        A := PAV(O);
        A2 := NewAV;
        RootTmp(MkRef(A2));
        For K := 0 To AvLen(A) - 1 Do AvPush(A2, DeepCopy(SvGet(AvFetch(A, K)), Depth + 1));
        N := PObj(A2);
      End;
    okHV :
      Begin
        H := PHV(O);
        H2 := NewHV;
        RootTmp(MkRef(H2));
        For K := 0 To H^.Used - 1 Do
          If H^.Vals[K] <> Nil Then HvStore(H2, H^.Keys[K], DeepCopy(SvGet(H^.Vals[K]), Depth + 1));
        N := PObj(H2);
      End;
    okSV :
      Begin
        S := NewSV;
        RootTmp(MkRef(S));
        S^.V := DeepCopy(PSV(O)^.V, Depth + 1);
        S^.Aux := PSV(O)^.Aux;
        N := PObj(S);
      End;
  Else
    Exit;
  End;
  N^.Bless := O^.Bless;
  Result := MkRef(N);
End;

{ ---- appel d'une fonction native ---- }

Function NArg(Base, Cnt, K : LongInt) : TValue;
Begin
  If K < Cnt Then Result := Deref(Stk[Base + K]) Else Result := UndefV;
End;

Function CallBlockScalar(Const Code : TValue) : TValue;
Var B : LongInt;
Begin
  B := SP;
  CallSV(Code, B, cxScalar);
  If SP > B Then Result := Stk[B] Else Result := UndefV;
  PopTo(B);
End;

Function TimeGmCalc(Sec, Mi, Hr, Md, Mo : LongInt; Yr : Int64) : Int64;
Begin
  { mois hors bornes : normaliser }
  Yr := Yr + (Mo Div 12);
  Mo := Mo Mod 12;
  If Mo < 0 Then Begin Inc(Mo, 12); Dec(Yr); End;
  Result := Int64(DaysFromCivil(Yr, Mo + 1, 1) + Md - 1) * 86400 + Int64(Hr) * 3600 + Int64(Mi) * 60 + Sec;
End;

Function TlYear(Y : Int64) : Int64;
Var Cur, Cen : Int64;
Begin
  If Y >= 1000 Then Result := Y
  Else If Y >= 100 Then Result := Y + 1900
  Else
  Begin
    Cur := 1970 + NowSecs Div 31556952;
    Cen := (Cur Div 100) * 100;
    Result := Cen + Y;
    If Result > Cur + 50 Then Dec(Result, 100)
    Else If Result <= Cur - 50 Then Inc(Result, 100);
  End;
End;

Function NativeCall(C : PCV; Base, Ctx : LongInt) : LongInt;
Var Cnt, K, J, R0, Top0, N2 : LongInt; V, W, Code : TValue; S, T, Cls : AnsiString; O : PObj; Sv, Acc : PSV;
    D, E : Double; I, II : Int64; G, GA, GB : PGV; IsI, Ok : Boolean; Cfg : TDumpCfg; A : PAV; H : PHV;
    Tm : Array[0..8] Of Int64; Cv : PCV; F : PIO; Names : TStrArr;
    Single : Boolean;

  Procedure Ret(Const X : TValue);
  Begin
    PopTo(Base);
    If Ctx <> cxVoid Then Push(X);
  End;

Begin
  Cnt := SP - Base;
  Single := True;
  Case C^.Native Of
    { ---- UNIVERSAL ---- }
    nfUnivIsa, nfUnivDoes :
      Begin
        V := NArg(Base, Cnt, 0);
        T := ValStr(NArg(Base, Cnt, 1));
        If V.K = vkRef Then
        Begin
          O := PObj(V.P);
          If O^.Bless <> '' Then Ok := IsaClass(O^.Bless, T, 0) Or (T = RefTypeName(O))
          Else Ok := RefTypeName(O) = T;
        End
        Else Ok := (ValStr(V) <> '') And IsaClass(ValStr(V), T, 0);
        Ret(MkBool(Ok));
      End;
    nfUnivCan :
      Begin
        V := NArg(Base, Cnt, 0);
        T := ValStr(NArg(Base, Cnt, 1));
        If V.K = vkRef Then
        Begin
          If PObj(V.P)^.Bless = '' Then Begin Ret(UndefV); Result := SP - Base; Exit; End;
          Cls := PObj(V.P)^.Bless;
        End
        Else Cls := ValStr(V);
        Cv := FindMethod(Cls, T);
        If Cv = Nil Then Ret(UndefV) Else Ret(MkRef(Cv));
      End;
    nfUnivVersion :
      Begin
        V := NArg(Base, Cnt, 0);
        If V.K = vkRef Then Cls := PObj(V.P)^.Bless Else Cls := ValStr(V);
        G := SymFind(Cls + '::VERSION');
        If (G <> Nil) And (G^.Sv <> Nil) Then W := SvGet(G^.Sv) Else W := UndefV;
        If Cnt > 1 Then
        Begin
          If (W.K = vkUndef) Then DieStr(Cls + ' does not define $' + Cls + '::VERSION--version check failed');
          If ValNum(W) < ValNum(NArg(Base, Cnt, 1)) Then
            DieStr(Cls + ' version ' + ValStr(NArg(Base, Cnt, 1)) + ' required--this is only version ' + ValStr(W));
        End;
        Ret(W);
      End;
    { ---- Exporter ---- }
    nfExpImport :
      Begin
        Cls := ValStr(NArg(Base, Cnt, 0));
        If (Cls = 'Exporter') And (Cnt > 1) Then
        Begin
          { use Exporter 'import' }
          For K := 1 To Cnt - 1 Do
            If ValStr(Stk[Base + K]) = 'import' Then SymGet(RunPkg + '::import')^.Cv := C;
        End
        Else If Cls <> 'Exporter' Then ExporterImport(Cls, RunPkg, Base + 1, Cnt - 1);
        Ret(UndefV);
      End;
    nfExpToLevel :
      Begin
        Cls := ValStr(NArg(Base, Cnt, 0));
        K := ValInt(NArg(Base, Cnt, 1));
        T := RunPkg;
        J := 0;
        For R0 := FrameTop DownTo 1 Do
          If (Frames[R0] <> Nil) And (Frames[R0]^.CV <> Nil) Then
          Begin
            Inc(J);
            If J = K Then Begin T := Frames[R0]^.Pkg; Break; End;
          End;
        ExporterImport(Cls, T, Base + 3, Cnt - 3);
        Ret(UndefV);
      End;
    nfExpOkTags, nfExpTags :
      Begin
        Cls := RunPkg;
        H := GvHV(SymGet(Cls + '::EXPORT_TAGS'));
        If C^.Native = nfExpOkTags Then A := GvAV(SymGet(Cls + '::EXPORT_OK')) Else A := GvAV(SymGet(Cls + '::EXPORT'));
        For K := 0 To Cnt - 1 Do
        Begin
          Sv := HvFetch(H, ValStr(Stk[Base + K]));
          If Sv = Nil Then Continue;
          V := SvGet(Sv);
          If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then
            For J := 0 To AvLen(PAV(V.P)) - 1 Do
              If Not ListHas(A, SvStr(AvFetch(PAV(V.P), J))) Then AvPush(A, SvGet(AvFetch(PAV(V.P), J)));
        End;
        Ret(UndefV);
      End;
    nfExpRequireVersion : Ret(MkInt(1));
    { ---- Scalar::Util ---- }
    nfBlessed :
      Begin
        V := NArg(Base, Cnt, 0);
        If (V.K = vkRef) And (PObj(V.P)^.Bless <> '') Then Ret(MkStr(PObj(V.P)^.Bless)) Else Ret(UndefV);
      End;
    nfReftype :
      Begin
        V := NArg(Base, Cnt, 0);
        If V.K = vkRef Then
        Begin
          S := RefTypeName(PObj(V.P));
          If S = 'Regexp' Then S := 'REGEXP';
          Ret(MkStr(S));
        End
        Else Ret(UndefV);
      End;
    nfLooksNum :
      Begin
        V := NArg(Base, Cnt, 0);
        If V.K In [vkInt, vkNum, vkUInt] Then Ret(MkBool(True))
        Else If V.K = vkUndef Then Ret(MkBool(False))
        Else If V.K = vkRef Then Ret(MkBool(False))
        Else
        Begin
          S := TrimS(ValStr(V));
          Ret(MkBool(LooksNum(ValStr(V)) And (S <> '')));
        End;
      End;
    nfRefaddr :
      Begin
        V := NArg(Base, Cnt, 0);
        If V.K = vkRef Then Ret(MkInt(Int64(PtrUInt(V.P)))) Else Ret(UndefV);
      End;
    nfWeaken, nfUnweaken : Ret(UndefV);
    nfIsweak, nfIsvstring : Ret(MkBool(False));
    nfIsdual : Ret(MkBool(NArg(Base, Cnt, 0).K = vkDual));
    nfDualvar : Ret(MkDual(ValStr(NArg(Base, Cnt, 1)), ValNum(NArg(Base, Cnt, 0))));
    nfReadonly :
      Begin
        If (Cnt > 0) And (Stk[Base].K = vkAlias) Then Ret(MkBool((PSV(Stk[Base].P)^.H.Flags And ofReadOnly) <> 0))
        Else Ret(MkBool(False));
      End;
    nfOpenhandle :
      Begin
        V := NArg(Base, Cnt, 0);
        F := ValIO(V, False);
        If (F <> Nil) And (F^.Mode <> 0) Then Ret(V) Else Ret(UndefV);
      End;
    { ---- List::Util ---- }
    nfFirst, nfAny, nfAll, nfNone, nfNotall :
      Begin
        Code := NArg(Base, Cnt, 0);
        Top0 := SaveTop;
        SavePush(1, GvUnder, PObj(GvUnder^.Sv), Nil, '', 0);
        R0 := -1;
        For K := 1 To Cnt - 1 Do
        Begin
          If Stk[Base + K].K = vkAlias Then GvUnder^.Sv := PSV(Stk[Base + K].P)
          Else GvUnder^.Sv := SvNew(Stk[Base + K]);
          Ok := ValTrue(CallBlockScalar(Code));
          If (C^.Native In [nfFirst, nfAny, nfNotall]) And Ok Then Begin R0 := K; Break; End;
          If (C^.Native In [nfAll, nfNone]) And Not Ok Then Begin R0 := K; Break; End;
          If (C^.Native = nfNotall) And Not Ok Then Begin R0 := K; Break; End;
        End;
        RestoreSaves(Top0);
        Case C^.Native Of
          nfFirst : If R0 >= 0 Then Ret(Deref(Stk[Base + R0])) Else Ret(UndefV);
          nfAny : Ret(MkBool(R0 >= 0));
          nfAll : Ret(MkBool(R0 < 0));
          nfNone : Ret(MkBool(R0 < 0));
        Else
          Ret(MkBool(R0 >= 0));
        End;
      End;
    nfReduce, nfReductions :
      Begin
        Code := NArg(Base, Cnt, 0);
        If (Code.K = vkRef) And (PObj(Code.P)^.Kind = okCV) Then S := PCV(Code.P)^.Pkg Else S := 'main';
        If S = '' Then S := 'main';
        GA := SymGet(S + '::a');
        GB := SymGet(S + '::b');
        Top0 := SaveTop;
        SavePush(1, GA, PObj(GA^.Sv), Nil, '', 0);
        SavePush(1, GB, PObj(GB^.Sv), Nil, '', 0);
        N2 := SP;
        If Cnt <= 1 Then
        Begin
          RestoreSaves(Top0);
          If C^.Native = nfReduce Then Ret(UndefV) Else PopTo(Base);
          Result := SP - Base;
          Exit;
        End;
        Acc := SvNew(Deref(Stk[Base + 1]));
        GA^.Sv := Acc;
        If C^.Native = nfReductions Then Push(Acc^.V);
        For K := 2 To Cnt - 1 Do
        Begin
          GB^.Sv := SvNew(Deref(Stk[Base + K]));
          V := CallBlockScalar(Code);
          Acc := SvNew(V);
          GA^.Sv := Acc;
          If C^.Native = nfReductions Then Push(V);
        End;
        V := Acc^.V;
        RestoreSaves(Top0);
        If C^.Native = nfReduce Then Ret(V)
        Else
        Begin
          J := SP - N2;
          For K := 0 To J - 1 Do Stk[Base + K] := Stk[N2 + K];
          PopTo(Base + J);
          If Ctx <> cxList Then Begin PopTo(Base); Push(MkInt(J)); End;
        End;
      End;
    nfSum, nfSum0, nfProduct :
      Begin
        If (Cnt = 0) And (C^.Native = nfSum) Then Begin Ret(UndefV); Result := SP - Base; Exit; End;
        If C^.Native = nfProduct Then V := MkInt(1) Else V := MkInt(0);
        For K := 0 To Cnt - 1 Do
          If C^.Native = nfProduct Then V := BinOp(boMul, V, Deref(Stk[Base + K]))
          Else V := BinOp(boAdd, V, Deref(Stk[Base + K]));
        Ret(V);
      End;
    nfMax, nfMin :
      Begin
        If Cnt = 0 Then Begin Ret(UndefV); Result := SP - Base; Exit; End;
        V := Deref(Stk[Base]);
        For K := 1 To Cnt - 1 Do
        Begin
          W := Deref(Stk[Base + K]);
          If C^.Native = nfMax Then Begin If NumCmp(W, V, Ok) > 0 Then V := W; End
          Else If NumCmp(W, V, Ok) < 0 Then V := W;
        End;
        Ret(V);
      End;
    nfMaxstr, nfMinstr :
      Begin
        If Cnt = 0 Then Begin Ret(UndefV); Result := SP - Base; Exit; End;
        V := Deref(Stk[Base]);
        For K := 1 To Cnt - 1 Do
        Begin
          W := Deref(Stk[Base + K]);
          If C^.Native = nfMaxstr Then Begin If StrCmp(ValStr(W), ValStr(V)) > 0 Then V := W; End
          Else If StrCmp(ValStr(W), ValStr(V)) < 0 Then V := W;
        End;
        Ret(V);
      End;
    nfShuffle, nfSample :
      Begin
        If C^.Native = nfSample Then
        Begin
          J := ValInt(NArg(Base, Cnt, 0));
          For K := Base To SP - 2 Do Stk[K] := Stk[K + 1];
          PopTo(SP - 1);
          Dec(Cnt);
        End
        Else J := Cnt;
        For K := Cnt - 1 DownTo 1 Do
        Begin
          R0 := Trunc(RandNext * (K + 1));
          V := Stk[Base + K]; Stk[Base + K] := Stk[Base + R0]; Stk[Base + R0] := V;
        End;
        For K := Base To SP - 1 Do Stk[K] := Deref(Stk[K]);
        If J < Cnt Then PopTo(Base + J);
        If Ctx <> cxList Then Begin K := SP - Base; PopTo(Base); Push(MkInt(K)); End;
      End;
    nfUniq, nfUniqnum, nfUniqint :
      Begin
        H := NewHV;
        RootTmp(MkRef(H));
        J := 0;
        For K := 0 To Cnt - 1 Do
        Begin
          V := Deref(Stk[Base + K]);
          If C^.Native = nfUniq Then
          Begin
            If V.K = vkUndef Then S := #0'undef' Else S := ValStr(V);
          End
          Else If C^.Native = nfUniqint Then S := IntToStr(ValInt(V))
          Else S := NumToStrPerl(ValNum(V));
          If HvFind(H, S) >= 0 Then Continue;
          HvStore(H, S, MkInt(1));
          If C^.Native = nfUniqint Then Stk[Base + J] := MkInt(ValInt(V)) Else Stk[Base + J] := V;
          Inc(J);
        End;
        Dec(TmpRootN);
        PopTo(Base + J);
        If Ctx <> cxList Then Begin PopTo(Base); Push(MkInt(J)); End;
      End;
    nfPairs, nfPairkeys, nfPairvalues :
      Begin
        N2 := SP;
        K := 0;
        While K < Cnt Do
        Begin
          V := Deref(Stk[Base + K]);
          If K + 1 < Cnt Then W := Deref(Stk[Base + K + 1]) Else W := UndefV;
          If C^.Native = nfPairkeys Then Push(V)
          Else If C^.Native = nfPairvalues Then Push(W)
          Else
          Begin
            A := NewAV;
            AvPush(A, V);
            AvPush(A, W);
            PObj(A)^.Bless := 'List::Util::_Pair';
            Push(MkRef(A));
          End;
          Inc(K, 2);
        End;
        J := SP - N2;
        For K := 0 To J - 1 Do Stk[Base + K] := Stk[N2 + K];
        PopTo(Base + J);
        If Ctx <> cxList Then Begin PopTo(Base); Push(MkInt(J)); End;
      End;
    nfUnpairs :
      Begin
        N2 := SP;
        For K := 0 To Cnt - 1 Do
        Begin
          V := Deref(Stk[Base + K]);
          If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then
          Begin
            Push(SvGet(AvFetch(PAV(V.P), 0)));
            Push(SvGet(AvFetch(PAV(V.P), 1)));
          End;
        End;
        J := SP - N2;
        For K := 0 To J - 1 Do Stk[Base + K] := Stk[N2 + K];
        PopTo(Base + J);
      End;
    nfPairmap, nfPairgrep :
      Begin
        Code := NArg(Base, Cnt, 0);
        If (Code.K = vkRef) And (PObj(Code.P)^.Kind = okCV) Then S := PCV(Code.P)^.Pkg Else S := 'main';
        GA := SymGet(S + '::a');
        GB := SymGet(S + '::b');
        Top0 := SaveTop;
        SavePush(1, GA, PObj(GA^.Sv), Nil, '', 0);
        SavePush(1, GB, PObj(GB^.Sv), Nil, '', 0);
        N2 := SP;
        K := 1;
        While K < Cnt Do
        Begin
          GA^.Sv := SvNew(Deref(Stk[Base + K]));
          If K + 1 < Cnt Then GB^.Sv := SvNew(Deref(Stk[Base + K + 1])) Else GB^.Sv := SvNew(UndefV);
          If C^.Native = nfPairmap Then
          Begin
            R0 := SP;
            CallSV(Code, R0, cxList);
          End
          Else
          Begin
            If ValTrue(CallBlockScalar(Code)) Then
            Begin
              Push(GA^.Sv^.V);
              Push(GB^.Sv^.V);
            End;
          End;
          Inc(K, 2);
        End;
        RestoreSaves(Top0);
        J := SP - N2;
        For K := 0 To J - 1 Do Stk[Base + K] := Stk[N2 + K];
        PopTo(Base + J);
        If Ctx <> cxList Then Begin PopTo(Base); Push(MkInt(J)); End;
      End;
    nfHead, nfTail :
      Begin
        J := ValInt(NArg(Base, Cnt, 0));
        Dec(Cnt);
        If J < 0 Then J := Cnt + J;
        If J > Cnt Then J := Cnt;
        If J < 0 Then J := 0;
        If C^.Native = nfHead Then
          For K := 0 To J - 1 Do Stk[Base + K] := Deref(Stk[Base + 1 + K])
        Else
          For K := 0 To J - 1 Do Stk[Base + K] := Deref(Stk[Base + 1 + Cnt - J + K]);
        PopTo(Base + J);
        If Ctx <> cxList Then Begin PopTo(Base); Push(MkInt(J)); End;
      End;
    nfZip, nfMesh :
      Begin
        N2 := SP;
        R0 := 0;
        For K := 0 To Cnt - 1 Do
        Begin
          V := Deref(Stk[Base + K]);
          If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) And (AvLen(PAV(V.P)) > R0) Then R0 := AvLen(PAV(V.P));
        End;
        For J := 0 To R0 - 1 Do
        Begin
          If C^.Native = nfZip Then A := NewAV Else A := Nil;
          For K := 0 To Cnt - 1 Do
          Begin
            V := Deref(Stk[Base + K]);
            If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then W := SvGet(AvFetch(PAV(V.P), J)) Else W := UndefV;
            If A <> Nil Then AvPush(A, W) Else Push(W);
          End;
          If A <> Nil Then Push(MkRef(A));
        End;
        J := SP - N2;
        For K := 0 To J - 1 Do Stk[Base + K] := Stk[N2 + K];
        PopTo(Base + J);
      End;
    { ---- POSIX ---- }
    nfFloor, nfCeil, nfRound, nfTrunc, nfLround :
      Begin
        V := NArg(Base, Cnt, 0);
        If NumOf(V, I, D) Then Ret(MkInt(I))
        Else
        Begin
          Case C^.Native Of
            nfFloor : E := Int(D) - Ord((D < 0) And (Frac(D) <> 0));
            nfCeil : E := Int(D) + Ord((D > 0) And (Frac(D) <> 0));
            nfTrunc : E := Int(D);
          Else
            If D >= 0 Then E := Int(D + 0.5) Else E := -Int(-D + 0.5);
          End;
          Ret(MkNumResult(E));
        End;
      End;
    nfFmod :
      Begin
        D := ValNum(NArg(Base, Cnt, 0));
        E := ValNum(NArg(Base, Cnt, 1));
        If E = 0 Then Ret(MkNum(NaNVal)) Else Ret(MkNum(D - E * Int(D / E)));
      End;
    nfPow : Ret(MkNum(PowD(ValNum(NArg(Base, Cnt, 0)), ValNum(NArg(Base, Cnt, 1)))));
    nfFabs : Ret(MkNum(Abs(ValNum(NArg(Base, Cnt, 0)))));
    nfFmin, nfFmax :
      Begin
        D := ValNum(NArg(Base, Cnt, 0)); E := ValNum(NArg(Base, Cnt, 1));
        If (C^.Native = nfFmin) = (E < D) Then D := E;
        Ret(MkNum(D));
      End;
    nfLog10 : Ret(MkNum(Ln(ValNum(NArg(Base, Cnt, 0))) / Ln(10)));
    nfLog2 : Ret(MkNum(Ln(ValNum(NArg(Base, Cnt, 0))) / Ln(2)));
    nfLog1p : Ret(MkNum(Ln(1 + ValNum(NArg(Base, Cnt, 0)))));
    nfExpm1 : Ret(MkNum(Exp(ValNum(NArg(Base, Cnt, 0))) - 1));
    nfCbrt :
      Begin
        D := ValNum(NArg(Base, Cnt, 0));
        If D = 0 Then Ret(MkNum(0)) Else If D > 0 Then Ret(MkNum(Exp(Ln(D) / 3))) Else Ret(MkNum(-Exp(Ln(-D) / 3)));
      End;
    nfTan : Ret(MkNum(Sin(ValNum(NArg(Base, Cnt, 0))) / Cos(ValNum(NArg(Base, Cnt, 0)))));
    nfAtan : Ret(MkNum(ArcTan(ValNum(NArg(Base, Cnt, 0)))));
    nfAsin, nfAcos :
      Begin
        D := ValNum(NArg(Base, Cnt, 0));
        If (D > 1) Or (D < -1) Then E := NaNVal
        Else If Abs(D) = 1 Then E := D * Pi / 2
        Else E := ArcTan(D / Sqrt(1 - D * D));
        If C^.Native = nfAcos Then E := Pi / 2 - E;
        Ret(MkNum(E));
      End;
    nfSinh : Begin D := ValNum(NArg(Base, Cnt, 0)); Ret(MkNum((Exp(D) - Exp(-D)) / 2)); End;
    nfCosh : Begin D := ValNum(NArg(Base, Cnt, 0)); Ret(MkNum((Exp(D) + Exp(-D)) / 2)); End;
    nfTanh : Begin D := ValNum(NArg(Base, Cnt, 0)); If Abs(D) > 40 Then Ret(MkNum(D / Abs(D))) Else Ret(MkNum((Exp(D) - Exp(-D)) / (Exp(D) + Exp(-D)))); End;
    nfIsnan : Begin D := ValNum(NArg(Base, Cnt, 0)); Ret(MkBool(D <> D)); End;
    nfIsinf : Ret(MkBool(IsInf(ValNum(NArg(Base, Cnt, 0)))));
    nfToupper : Ret(MkStr(UpperS(ValStr(NArg(Base, Cnt, 0)))));
    nfTolower : Ret(MkStr(LowerS(ValStr(NArg(Base, Cnt, 0)))));
    nfStrftime :
      Begin
        For K := 0 To 8 Do Tm[K] := ValInt(NArg(Base, Cnt, K + 1));
        Ret(MkStr(PerlStrftime(ValStr(NArg(Base, Cnt, 0)), Tm[0], Tm[1], Tm[2], Tm[3], Tm[4], Tm[5], Tm[6], Tm[7])));
      End;
    nfMktime, nfTimegmPosix, nfTimelocalPosix :
      Begin
        For K := 0 To 5 Do Tm[K] := ValInt(NArg(Base, Cnt, K));
        Ret(MkInt(TimeGmCalc(Tm[0], Tm[1], Tm[2], Tm[3], Tm[4], Tm[5] + 1900)));
      End;
    nfTimegm, nfTimelocal, nfTimegmNC, nfTimelocalNC, nfTimegmModern, nfTimelocalModern :
      Begin
        For K := 0 To 5 Do Tm[K] := ValInt(NArg(Base, Cnt, K));
        If C^.Native In [nfTimegmModern, nfTimelocalModern] Then I := Tm[5] Else I := TlYear(Tm[5]);
        If C^.Native In [nfTimegm, nfTimelocal, nfTimegmModern, nfTimelocalModern] Then
        Begin
          If (Tm[4] < 0) Or (Tm[4] > 11) Then DieStr('Month ''' + IntToStr(Tm[4]) + ''' out of range 0..11');
          If (Tm[3] < 1) Or (Tm[3] > 31) Then DieStr('Day ''' + IntToStr(Tm[3]) + ''' out of range 1..31');
          If (Tm[2] < 0) Or (Tm[2] > 23) Then DieStr('Hour ''' + IntToStr(Tm[2]) + ''' out of range 0..23');
          If (Tm[1] < 0) Or (Tm[1] > 59) Then DieStr('Minute ''' + IntToStr(Tm[1]) + ''' out of range 0..59');
          If (Tm[0] < 0) Or (Tm[0] > 59) Then DieStr('Second ''' + IntToStr(Tm[0]) + ''' out of range 0..59');
        End;
        Ret(MkInt(TimeGmCalc(Tm[0], Tm[1], Tm[2], Tm[3], Tm[4], I)));
      End;
    nfDifftime : Ret(MkNum(ValNum(NArg(Base, Cnt, 0)) - ValNum(NArg(Base, Cnt, 1))));
    nfCtime :
      Begin
        R0 := SP;
        TimeList(ValInt(NArg(Base, Cnt, 0)), cxScalar, False);
        V := Stk[R0];
        PopTo(R0);
        Ret(MkStr(ValStr(V) + #10));
      End;
    nfAsctime :
      Begin
        For K := 0 To 5 Do Tm[K] := ValInt(NArg(Base, Cnt, K));
        Ret(MkStr(PerlStrftime('%a %b %e %H:%M:%S %Y', Tm[0], Tm[1], Tm[2], Tm[3], Tm[4], Tm[5], 0, 0) + #10));
      End;
    nfStrtol :
      Begin
        S := TrimS(ValStr(NArg(Base, Cnt, 0)));
        If Cnt > 1 Then J := ValInt(NArg(Base, Cnt, 1)) Else J := 10;
        Ok := (S <> '') And (S[1] = '-');
        If (S <> '') And (S[1] In ['-', '+']) Then Delete(S, 1, 1);
        If ((J = 16) Or (J = 0)) And (StartsWith(LowerS(S), '0x')) Then Begin Delete(S, 1, 2); J := 16; End
        Else If (J = 0) And StartsWith(S, '0') And (Length(S) > 1) Then J := 8
        Else If J = 0 Then J := 10;
        I := 0;
        K := 1;
        While K <= Length(S) Do
        Begin
          R0 := HexDig(S[K]);
          If (R0 < 0) Or (R0 >= J) Then
          Begin
            If (S[K] In ['g'..'z', 'G'..'Z']) Then
            Begin
              R0 := Ord(UpperCh(S[K])) - 55;
              If R0 >= J Then Break;
            End
            Else Break;
          End;
          I := I * J + R0;
          Inc(K);
        End;
        If Ok Then I := -I;
        PopTo(Base);
        Push(MkInt(I));
        If Ctx = cxList Then Push(MkInt(Length(S) - K + 1));
      End;
    nfStrtod :
      Begin
        S := ValStr(NArg(Base, Cnt, 0));
        J := NumPrefix(S, I, D, IsI);
        PopTo(Base);
        If IsI Then Push(MkNum(I)) Else Push(MkNum(D));
        If Ctx = cxList Then Push(MkInt(Length(S) - J));
      End;
    nfIsatty :
      Begin
        V := NArg(Base, Cnt, 0);
        F := ValIO(V, False);
        If F <> Nil Then Ret(MkBool(F^.IsTTY))
        Else Ret(MkBool(DetectTTY(ValInt(V))));
      End;
    nfPExit :
      Begin
        FlushAll;
        ExitCode := ValInt(NArg(Base, Cnt, 0));
        Halt(ExitCode);
      End;
    nfSetlocale : Ret(MkStr('C'));
    nfUname :
      Begin
        PopTo(Base);
        If IS_OS2 Then
        Begin
          Push(MkStr('OS/2')); Push(MkStr(HostName)); Push(MkStr('4.0')); Push(MkStr('OS2-Zero')); Push(MkStr('i386'));
        End
        Else
        Begin
          Push(MkStr('Linux')); Push(MkStr(HostName)); Push(MkStr('6')); Push(MkStr('#1')); Push(MkStr('x86_64'));
        End;
      End;
    nfPGetcwd, nfCwd : Ret(MkStr(PerlPath(GetCwd)));
    nfAbsPath :
      Begin
        If Cnt > 0 Then S := ValStr(NArg(Base, Cnt, 0)) Else S := '.';
        Ret(MkStr(PerlPath(AbsPath(S))));
      End;
    nfErrno : Ret(MkInt(OsErrNo));
    nfDup2 : Ret(MkInt(1));
    nfPGetpid : Ret(MkInt(ProcessId));
    { ---- Time::HiRes ---- }
    nfHiTime : Ret(MkNum(UnixMs / 1000.0));
    nfHiSleep :
      Begin
        D := ValNum(NArg(Base, Cnt, 0));
        FlushAll;
        SleepMs(Trunc(D * 1000));
        Ret(MkNum(D));
      End;
    nfUsleep, nfNanosleep :
      Begin
        D := ValNum(NArg(Base, Cnt, 0));
        FlushAll;
        If C^.Native = nfUsleep Then SleepMs(Trunc(D / 1000)) Else SleepMs(Trunc(D / 1000000));
        Ret(MkNum(D));
      End;
    nfGettimeofday :
      Begin
        I := UnixMs;
        PopTo(Base);
        If Ctx = cxList Then
        Begin
          Push(MkInt(I Div 1000));
          Push(MkInt((I Mod 1000) * 1000));
        End
        Else Push(MkNum(I / 1000.0));
      End;
    nfTvInterval :
      Begin
        V := NArg(Base, Cnt, 0);
        If Cnt > 1 Then W := NArg(Base, Cnt, 1) Else W := UndefV;
        D := 0; E := 0;
        If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then
          D := ValNum(SvGet(AvFetch(PAV(V.P), 0))) + ValNum(SvGet(AvFetch(PAV(V.P), 1))) / 1.0E6;
        If (W.K = vkRef) And (PObj(W.P)^.Kind = okAV) Then
          E := ValNum(SvGet(AvFetch(PAV(W.P), 0))) + ValNum(SvGet(AvFetch(PAV(W.P), 1))) / 1.0E6
        Else E := UnixMs / 1000.0;
        Ret(MkNum(E - D));
      End;
    { ---- Data::Dumper ---- }
    nfDump :
      Begin
        { _dump(\@vals, \@names, indent, sortkeys, terse, useqq, maxdepth, pair, quotekeys, trailingcomma) }
        V := NArg(Base, Cnt, 0);
        W := NArg(Base, Cnt, 1);
        Cfg.Indent := ValInt(NArg(Base, Cnt, 2));
        Cfg.Sortkeys := Ord(ValTrue(NArg(Base, Cnt, 3)));
        Cfg.Terse := Ord(ValTrue(NArg(Base, Cnt, 4)));
        Cfg.Useqq := Ord(ValTrue(NArg(Base, Cnt, 5)));
        Cfg.Maxdepth := ValInt(NArg(Base, Cnt, 6));
        If NArg(Base, Cnt, 7).K = vkUndef Then Cfg.Pair := ' => ' Else Cfg.Pair := ValStr(NArg(Base, Cnt, 7));
        If NArg(Base, Cnt, 8).K = vkUndef Then Cfg.Quotekeys := 1 Else Cfg.Quotekeys := Ord(ValTrue(NArg(Base, Cnt, 8)));
        Cfg.Trailing := Ord(ValTrue(NArg(Base, Cnt, 9)));
        Cfg.NSeen := 0;
        R0 := SP;
        If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then
          For K := 0 To AvLen(PAV(V.P)) - 1 Do Push(SvGet(AvFetch(PAV(V.P), K)));
        If (W.K = vkRef) And (PObj(W.P)^.Kind = okAV) Then A := PAV(W.P) Else A := Nil;
        S := DumpAll(R0, SP - R0, A, Cfg);
        PopTo(R0);
        Ret(MkStr(S));
      End;
    { ---- pragmas ---- }
    nfConstImport :
      Begin
        If Cnt < 2 Then Begin Ret(UndefV); Result := SP - Base; Exit; End;
        V := NArg(Base, Cnt, 1);
        If (Cnt = 2) And (V.K = vkRef) And (PObj(V.P)^.Kind = okHV) Then
        Begin
          H := PHV(V.P);
          For K := 0 To H^.Used - 1 Do
            If H^.Vals[K] <> Nil Then DefConst(RunPkg + '::' + H^.Keys[K], SvGet(H^.Vals[K]));
        End
        Else
        Begin
          S := ValStr(V);
          If Not ((S <> '') And IsIdStart(S[1])) Then DieStr('Constant name ''' + S + ''' is invalid');
          DefConst(RunPkg + '::' + S, NArg(Base, Cnt, 2));
          If Cnt > 3 Then
          Begin
            Cv := SymGet(RunPkg + '::' + S)^.Cv;
            SetLength(Cv^.ConstList, Cnt - 2);
            For K := 2 To Cnt - 1 Do Cv^.ConstList[K - 2] := Deref(Stk[Base + K]);
          End
          Else If Cnt = 2 Then
          Begin
            Cv := SymGet(RunPkg + '::' + S)^.Cv;
            SetLength(Cv^.ConstList, 0);
            Cv^.ConstV := UndefV;
          End;
        End;
        Ret(UndefV);
      End;
    nfOvlImport :
      Begin
        H := GvHV(SymGet(RunPkg + '::((OVL'));
        K := 1;
        While K + 1 < Cnt Do
        Begin
          HvStore(H, ValStr(Stk[Base + K]), Deref(Stk[Base + K + 1]));
          Inc(K, 2);
        End;
        Inc(OverloadClasses);
        Ret(UndefV);
      End;
    nfOvlStrVal :
      Begin
        V := NArg(Base, Cnt, 0);
        If V.K = vkRef Then
        Begin
          O := PObj(V.P);
          If O^.Bless <> '' Then S := O^.Bless + '=' + RefTypeName(O) + '(' + HexAddr(V.P) + ')'
          Else S := RefTypeName(O) + '(' + HexAddr(V.P) + ')';
          Ret(MkStr(S));
        End
        Else Ret(MkStr(ValStr(V)));
      End;
    nfOvlOverloaded :
      Begin
        V := NArg(Base, Cnt, 0);
        If V.K = vkRef Then Cls := PObj(V.P)^.Bless Else Cls := ValStr(V);
        Ret(MkBool((Cls <> '') And (SymFind(Cls + '::((OVL') <> Nil)));
      End;
    nfOvlMethod :
      Begin
        V := NArg(Base, Cnt, 0);
        W := FindOverload(V, ValStr(NArg(Base, Cnt, 1)));
        Ret(W);
      End;
    nfWarnEnabled : Ret(MkBool(WarnFlags <> 0));
    nfWarnWarnif, nfWarnWarn :
      Begin
        S := ValStr(NArg(Base, Cnt, Cnt - 1));
        If (C^.Native = nfWarnWarn) Or (WarnFlags <> 0) Then WarnStr(S);
        Ret(UndefV);
      End;
    { ---- IO::File / IO::Handle ---- }
    nfIOFileNew, nfIOHandleNew, nfIOFileTmp :
      Begin
        Cls := ValStr(NArg(Base, Cnt, 0));
        G := NewAnonGV('IO::File::$fh');
        PObj(G)^.Bless := Cls;
        F := GvIO(G);
        Ok := True;
        If C^.Native = nfIOFileTmp Then
        Begin
          S := TempName('.TMP');
          Ok := OpenPath(F, '+>', S);
        End
        Else If (C^.Native = nfIOFileNew) And (Cnt > 1) Then
        Begin
          S := ValStr(NArg(Base, Cnt, 1));
          If Cnt > 2 Then T := ValStr(NArg(Base, Cnt, 2)) Else T := '';
          If T = '' Then
          Begin
            T := '<';
            S := TrimS(S);
            If StartsWith(S, '>>') Then Begin T := '>>'; S := TrimS(Copy(S, 3, MaxLongInt)); End
            Else If StartsWith(S, '>') Then Begin T := '>'; S := TrimS(Copy(S, 2, MaxLongInt)); End
            Else If StartsWith(S, '<') Then S := TrimS(Copy(S, 2, MaxLongInt));
          End
          Else If (T = 'r') Then T := '<'
          Else If (T = 'w') Then T := '>'
          Else If (T = 'a') Then T := '>>'
          Else If (T = 'r+') Then T := '+<'
          Else If (T = 'w+') Then T := '+>';
          If Pos(':', T) > 0 Then T := TrimS(Copy(T, 1, Pos(':', T) - 1));
          Ok := OpenPath(F, T, S);
        End;
        If Ok Then Ret(MkRef(G)) Else Ret(UndefV);
      End;
    nfIOMeth :
      Begin
        { IO::Handle::methode appele avec un handle }
        V := NArg(Base, Cnt, 0);
        S := C^.Name;
        S := Copy(S, LastDelimPos(S) + 1, MaxLongInt);
        If IsFileHandleValue(V, G) Then Result := IoMethod(G, S, Base, Ctx)
        Else
        Begin
          F := ValIO(V, False);
          If F = Nil Then DieStr('Not a filehandle');
          G := NewAnonGV('IO::Handle::tmp');
          G^.Io := F;
          Result := IoMethod(G, S, Base, Ctx);
        End;
        Exit;
      End;
    { ---- utf8 / Encode ---- }
    nfUtf8Noop : Ret(MkInt(1));
    nfUtf8True : Ret(MkBool(True));
    nfUtf8False : Ret(MkBool(False));
    nfEncode :
      Begin
        { Encode::encode/decode(ENC, s) : sans changement (octets) }
        S := C^.Name;
        If EndsWith(S, '_utf8') Then Ret(MkStr(ValStr(NArg(Base, Cnt, 0))))
        Else Ret(MkStr(ValStr(NArg(Base, Cnt, 1))));
      End;
    nfDclone : Ret(DeepCopy(NArg(Base, Cnt, 0), 0));
    nfB64Enc :
      Begin
        If Cnt > 1 Then T := ValStr(NArg(Base, Cnt, 1)) Else T := #10;
        Ret(MkStr(B64Encode(ValStr(NArg(Base, Cnt, 0)), T)));
      End;
    nfB64Dec : Ret(MkStr(B64Decode(ValStr(NArg(Base, Cnt, 0)))));
    nfMd5, nfMd5Hex, nfMd5B64 :
      Begin
        S := '';
        For K := 0 To Cnt - 1 Do S := S + ValStr(Stk[Base + K]);
        S := Md5Raw(S);
        If C^.Native = nfMd5Hex Then S := HexStr(S)
        Else If C^.Native = nfMd5B64 Then
        Begin
          S := B64Encode(S, '');
          While (S <> '') And (S[Length(S)] = '=') Do SetLength(S, Length(S) - 1);
        End;
        Ret(MkStr(S));
      End;
    nfHostname : Ret(MkStr(HostName));
    nfInternalsSvRO :
      Begin
        V := NArg(Base, Cnt, 0);
        If (V.K = vkRef) And (PObj(V.P)^.Kind = okSV) Then
        Begin
          If (Cnt > 1) Then
          Begin
            If ValTrue(NArg(Base, Cnt, 1)) Then PObj(V.P)^.Flags := PObj(V.P)^.Flags Or ofReadOnly
            Else PObj(V.P)^.Flags := PObj(V.P)^.Flags And Not ofReadOnly;
          End;
          Ret(MkBool((PObj(V.P)^.Flags And ofReadOnly) <> 0));
        End
        Else Ret(MkBool(False));
      End;
    nfMroGet :
      Begin
        S := ValStr(NArg(Base, Cnt, 0));
        A := NewAV;
        AvPush(A, MkStr(S));
        G := SymFind(S + '::ISA');
        If (G <> Nil) And (G^.Av <> Nil) Then
          For K := 0 To AvLen(G^.Av) - 1 Do AvPush(A, SvGet(AvFetch(G^.Av, K)));
        Ret(MkRef(A));
      End;
    nfMroSet : Ret(MkStr('dfs'));
    nfIsNum :
      Begin
        If Cnt > 0 Then V := Stk[Base] Else V := UndefV;
        If V.K = vkAlias Then V := PSV(V.P)^.V;
        Ret(MkBool(V.K In [vkInt, vkNum, vkUInt]));
      End;
    nfZRunCmd :
      Begin
        { Internals::zrun(\@cmd ou "ligne", entree, sortie, erreurs) : lance
          la commande et attend sa fin ; rend un numero de pseudo-processus
          que waitpid reconnait (code de sortie dans $?) }
        V := NArg(Base, Cnt, 0);
        SetLength(Names, 0);
        If (V.K = vkRef) And (PObj(V.P)^.Kind = okAV) Then
        Begin
          SetLength(Names, AvLen(PAV(V.P)));
          For K := 0 To High(Names) Do Names[K] := ValStr(SvGet(AvFetch(PAV(V.P), K)));
        End
        Else
        Begin
          SetLength(Names, 1);
          Names[0] := ValStr(V);
        End;
        FlushAll;
        SyncEnv;
        SpawnErrFile := ValStr(NArg(Base, Cnt, 3));
        K := ZRunCmd(Names, ValStr(NArg(Base, Cnt, 1)), ValStr(NArg(Base, Cnt, 2)));
        SpawnErrFile := '';
        If K < 0 Then Ret(MkInt(-1))
        Else Ret(MkInt(AddPseudoPid(K)));
      End;
    nfReIsRegexp :
      Begin
        V := NArg(Base, Cnt, 0);
        Ret(MkBool((V.K = vkRef) And (PObj(V.P)^.Kind = okSV) And (PSV(V.P)^.Aux = -7)));
      End;
  Else
    DieStr('Fonction native inconnue : ' + C^.Name);
  End;
  Result := SP - Base;
  If Single Or (II = 0) Or (Names = Nil) Then ;
End;

{ ---- definition des modules natifs ---- }

Function NativeLoaded(Const Key : AnsiString) : Boolean;
Begin
  Result := HvFind(GvHV(SymGet('main::(ZPMOD')), Key) >= 0;
  If Not Result Then HvStore(GvHV(SymGet('main::(ZPMOD')), Key, MkInt(1));
End;

Procedure DefPosix;
Const Fns : Array[0..45] Of String[12] = ('floor', 'ceil', 'fmod', 'pow', 'strftime', 'mktime', 'strtol',
  'strtod', 'isatty', '_exit', 'setlocale', 'fabs', 'log10', 'tan', 'asin', 'acos', 'atan', 'sinh', 'cosh',
  'tanh', 'toupper', 'tolower', 'difftime', 'ctime', 'asctime', 'uname', 'getcwd', 'errno', 'round', 'trunc',
  'lround', 'isnan', 'isinf', 'log2', 'cbrt', 'log1p', 'expm1', 'dup2', 'getpid', 'fmin', 'fmax', 'abs',
  'strstr', 'printf', 'sprintf', 'exit');
  Codes : Array[0..41] Of LongInt = (nfFloor, nfCeil, nfFmod, nfPow, nfStrftime, nfMktime, nfStrtol,
  nfStrtod, nfIsatty, nfPExit, nfSetlocale, nfFabs, nfLog10, nfTan, nfAsin, nfAcos, nfAtan, nfSinh, nfCosh,
  nfTanh, nfToupper, nfTolower, nfDifftime, nfCtime, nfAsctime, nfUname, nfPGetcwd, nfErrno, nfRound, nfTrunc,
  nfLround, nfIsnan, nfIsinf, nfLog2, nfCbrt, nfLog1p, nfExpm1, nfDup2, nfPGetpid, nfFmin, nfFmax, nfFabs);
Var K : LongInt; L : AnsiString;
Begin
  L := '';
  For K := 0 To 41 Do
  Begin
    DefNative('POSIX::' + Fns[K], Codes[K], '-');
    L := L + Fns[K] + ' ';
  End;
  DefConst('POSIX::INT_MAX', MkInt(2147483647));
  DefConst('POSIX::INT_MIN', MkInt(-2147483648));
  DefConst('POSIX::UINT_MAX', MkInt(4294967295));
  DefConst('POSIX::LONG_MAX', MkInt(2147483647));
  DefConst('POSIX::LONG_MIN', MkInt(-2147483648));
  DefConst('POSIX::DBL_MAX', MkNum(1.7976931348623157E308));
  DefConst('POSIX::DBL_MIN', MkNum(2.2250738585072014E-308));
  DefConst('POSIX::DBL_EPSILON', MkNum(2.220446049250313E-16));
  DefConst('POSIX::FLT_MAX', MkNum(3.40282346638529E38));
  DefConst('POSIX::FLT_EPSILON', MkNum(1.19209289550781E-07));
  DefConst('POSIX::DBL_DIG', MkInt(15));
  DefConst('POSIX::EXIT_SUCCESS', MkInt(0));
  DefConst('POSIX::EXIT_FAILURE', MkInt(1));
  DefConst('POSIX::RAND_MAX', MkInt(2147483647));
  DefConst('POSIX::CHAR_BIT', MkInt(8));
  DefConst('POSIX::BUFSIZ', MkInt(8192));
  DefConst('POSIX::EOF', MkInt(-1));
  DefConst('POSIX::PATH_MAX', MkInt(260));
  DefConst('POSIX::SEEK_SET', MkInt(0));
  DefConst('POSIX::SEEK_CUR', MkInt(1));
  DefConst('POSIX::SEEK_END', MkInt(2));
  DefConst('POSIX::ENOENT', MkInt(2));
  DefConst('POSIX::EEXIST', MkInt(17));
  DefConst('POSIX::EACCES', MkInt(13));
  DefConst('POSIX::EINVAL', MkInt(22));
  DefConst('POSIX::EINTR', MkInt(4));
  DefConst('POSIX::EAGAIN', MkInt(11));
  DefConst('POSIX::ENOTDIR', MkInt(20));
  DefConst('POSIX::EISDIR', MkInt(21));
  DefConst('POSIX::WNOHANG', MkInt(1));
  DefConst('POSIX::LC_ALL', MkInt(6));
  DefConst('POSIX::LC_NUMERIC', MkInt(4));
  DefConst('POSIX::LC_CTYPE', MkInt(0));
  DefConst('POSIX::LC_COLLATE', MkInt(3));
  DefConst('POSIX::LC_TIME', MkInt(5));
  DefConst('POSIX::O_RDONLY', MkInt(0));
  DefConst('POSIX::O_WRONLY', MkInt(1));
  DefConst('POSIX::O_RDWR', MkInt(2));
  DefConst('POSIX::O_CREAT', MkInt($40));
  DefConst('POSIX::O_TRUNC', MkInt($200));
  DefConst('POSIX::O_APPEND', MkInt($400));
  DefConst('POSIX::O_EXCL', MkInt($80));
  L := L + 'INT_MAX INT_MIN UINT_MAX LONG_MAX LONG_MIN DBL_MAX DBL_MIN DBL_EPSILON FLT_MAX FLT_EPSILON DBL_DIG ';
  L := L + 'EXIT_SUCCESS EXIT_FAILURE RAND_MAX CHAR_BIT BUFSIZ EOF PATH_MAX SEEK_SET SEEK_CUR SEEK_END ';
  L := L + 'ENOENT EEXIST EACCES EINVAL EINTR EAGAIN ENOTDIR EISDIR WNOHANG LC_ALL LC_NUMERIC LC_CTYPE ';
  L := L + 'LC_COLLATE LC_TIME O_RDONLY O_WRONLY O_RDWR O_CREAT O_TRUNC O_APPEND O_EXCL';
  SetList('POSIX::EXPORT', L);
  SetIsa('POSIX', 'Exporter');
End;

{ modules entierement natifs : rend True ; enregistre les fonctions natives
  d'un module en Perl (rend False pour qu'on charge sa source) }
Function NativeModule(Const Name : AnsiString) : Boolean;
Var K : LongInt;
Begin
  Result := True;
  If (Name = 'strict.pm') Or (Name = 'warnings.pm') Or (Name = 'utf8.pm') Or (Name = 'feature.pm') Or
     (Name = 'vars.pm') Or (Name = 'lib.pm') Or (Name = 'integer.pm') Or (Name = 'bytes.pm') Or
     (Name = 'less.pm') Or (Name = 'sort.pm') Or (Name = 'subs.pm') Or (Name = 'filetest.pm') Or
     (Name = 'locale.pm') Or (Name = 'open.pm') Or (Name = 'diagnostics.pm') Or (Name = 'parent.pm') Or
     (Name = 'base.pm') Or (Name = 'fields.pm') Or (Name = 'overloading.pm') Or (Name = 'version.pm') Or
     (Name = 'experimental.pm') Or (Name = 'mro.pm') Or (Name = 're.pm') Or (Name = 'vmsish.pm') Or
     (Name = 'autouse.pm') Or (Name = 'warnings/register.pm') Or (Name = 'English.pm') Or (Name = 'if.pm') Then
  Begin
    If Name = 'mro.pm' Then
    Begin
      DefNative('mro::get_linear_isa', nfMroGet, '-');
      DefNative('mro::set_mro', nfMroSet, '-');
      DefNative('mro::get_mro', nfMroSet, '-');
    End;
    If Name = 're.pm' Then
    Begin
      DefNative('re::is_regexp', nfReIsRegexp, '-');
      SetList('re::EXPORT_OK', 'is_regexp');
      SetIsa('re', 'Exporter');
    End;
    Exit;
  End;
  If Name = 'constant.pm' Then Begin DefNative('constant::import', nfConstImport, '-'); Exit; End;
  If Name = 'overload.pm' Then
  Begin
    DefNative('overload::import', nfOvlImport, '-');
    DefNative('overload::StrVal', nfOvlStrVal, '-');
    DefNative('overload::Overloaded', nfOvlOverloaded, '-');
    DefNative('overload::Method', nfOvlMethod, '-');
    Exit;
  End;
  If Name = 'Exporter.pm' Then
  Begin
    SetList('Exporter::EXPORT_OK', 'import');
    Exit;
  End;
  If Name = 'Exporter/Heavy.pm' Then Exit;
  If Name = 'Scalar/Util.pm' Then
  Begin
    DefNative('Scalar::Util::blessed', nfBlessed, '$');
    DefNative('Scalar::Util::reftype', nfReftype, '$');
    DefNative('Scalar::Util::looks_like_number', nfLooksNum, '$');
    DefNative('Scalar::Util::refaddr', nfRefaddr, '$');
    DefNative('Scalar::Util::weaken', nfWeaken, '$');
    DefNative('Scalar::Util::unweaken', nfUnweaken, '$');
    DefNative('Scalar::Util::isweak', nfIsweak, '$');
    DefNative('Scalar::Util::dualvar', nfDualvar, '$$');
    DefNative('Scalar::Util::isdual', nfIsdual, '$');
    DefNative('Scalar::Util::isvstring', nfIsvstring, '$');
    DefNative('Scalar::Util::readonly', nfReadonly, '$');
    DefNative('Scalar::Util::openhandle', nfOpenhandle, '$');
    SetList('Scalar::Util::EXPORT_OK', 'blessed reftype looks_like_number refaddr weaken unweaken isweak dualvar isdual isvstring readonly openhandle');
    SetIsa('Scalar::Util', 'Exporter');
    Exit;
  End;
  If Name = 'List/Util.pm' Then
  Begin
    DefNative('List::Util::first', nfFirst, '&@');
    DefNative('List::Util::any', nfAny, '&@');
    DefNative('List::Util::all', nfAll, '&@');
    DefNative('List::Util::none', nfNone, '&@');
    DefNative('List::Util::notall', nfNotall, '&@');
    DefNative('List::Util::reduce', nfReduce, '&@');
    DefNative('List::Util::reductions', nfReductions, '&@');
    DefNative('List::Util::sum', nfSum, '@');
    DefNative('List::Util::sum0', nfSum0, '@');
    DefNative('List::Util::product', nfProduct, '@');
    DefNative('List::Util::max', nfMax, '@');
    DefNative('List::Util::min', nfMin, '@');
    DefNative('List::Util::maxstr', nfMaxstr, '@');
    DefNative('List::Util::minstr', nfMinstr, '@');
    DefNative('List::Util::shuffle', nfShuffle, '@');
    DefNative('List::Util::sample', nfSample, '$@');
    DefNative('List::Util::uniq', nfUniq, '@');
    DefNative('List::Util::uniqstr', nfUniq, '@');
    DefNative('List::Util::uniqnum', nfUniqnum, '@');
    DefNative('List::Util::uniqint', nfUniqint, '@');
    DefNative('List::Util::pairs', nfPairs, '@');
    DefNative('List::Util::unpairs', nfUnpairs, '@');
    DefNative('List::Util::pairkeys', nfPairkeys, '@');
    DefNative('List::Util::pairvalues', nfPairvalues, '@');
    DefNative('List::Util::pairmap', nfPairmap, '&@');
    DefNative('List::Util::pairgrep', nfPairgrep, '&@');
    DefNative('List::Util::head', nfHead, '$@');
    DefNative('List::Util::tail', nfTail, '$@');
    DefNative('List::Util::zip', nfZip, '-');
    DefNative('List::Util::zip_longest', nfZip, '-');
    DefNative('List::Util::mesh', nfMesh, '-');
    DefNative('List::Util::mesh_longest', nfMesh, '-');
    SetList('List::Util::EXPORT_OK', 'first any all none notall reduce reductions sum sum0 product max min maxstr minstr shuffle sample uniq uniqstr uniqnum uniqint pairs unpairs pairkeys pairvalues pairmap pairgrep head tail zip zip_longest mesh mesh_longest');
    SetIsa('List::Util', 'Exporter');
    Exit;
  End;
  If Name = 'POSIX.pm' Then Begin DefPosix; Exit; End;
  If Name = 'Cwd.pm' Then
  Begin
    DefNative('Cwd::getcwd', nfCwd, '');
    DefNative('Cwd::cwd', nfCwd, '');
    DefNative('Cwd::fastcwd', nfCwd, '');
    DefNative('Cwd::abs_path', nfAbsPath, '-');
    DefNative('Cwd::realpath', nfAbsPath, '-');
    DefNative('Cwd::fast_abs_path', nfAbsPath, '-');
    SetList('Cwd::EXPORT', 'cwd getcwd fastcwd');
    SetList('Cwd::EXPORT_OK', 'abs_path realpath fast_abs_path');
    SetIsa('Cwd', 'Exporter');
    Exit;
  End;
  If Name = 'Time/HiRes.pm' Then
  Begin
    DefNative('Time::HiRes::time', nfHiTime, '');
    DefNative('Time::HiRes::sleep', nfHiSleep, '-');
    DefNative('Time::HiRes::usleep', nfUsleep, '-');
    DefNative('Time::HiRes::nanosleep', nfNanosleep, '-');
    DefNative('Time::HiRes::gettimeofday', nfGettimeofday, '');
    DefNative('Time::HiRes::tv_interval', nfTvInterval, '-');
    SetList('Time::HiRes::EXPORT_OK', 'time sleep usleep nanosleep gettimeofday tv_interval');
    SetIsa('Time::HiRes', 'Exporter');
    Exit;
  End;
  If Name = 'Time/Local.pm' Then
  Begin
    DefNative('Time::Local::timegm', nfTimegm, '-');
    DefNative('Time::Local::timelocal', nfTimelocal, '-');
    DefNative('Time::Local::timegm_nocheck', nfTimegmNC, '-');
    DefNative('Time::Local::timelocal_nocheck', nfTimelocalNC, '-');
    DefNative('Time::Local::timegm_modern', nfTimegmModern, '-');
    DefNative('Time::Local::timelocal_modern', nfTimelocalModern, '-');
    DefNative('Time::Local::timegm_posix', nfTimegmPosix, '-');
    DefNative('Time::Local::timelocal_posix', nfTimelocalPosix, '-');
    SetList('Time::Local::EXPORT', 'timegm timelocal');
    SetList('Time::Local::EXPORT_OK', 'timegm_nocheck timelocal_nocheck timegm_modern timelocal_modern timegm_posix timelocal_posix');
    SetIsa('Time::Local', 'Exporter');
    Exit;
  End;
  If (Name = 'IO/Handle.pm') Or (Name = 'IO/File.pm') Or (Name = 'IO/Seekable.pm') Or (Name = 'FileHandle.pm') Then
  Begin
    If Not NativeLoaded('IO') Then
    Begin
      DefNative('IO::File::new', nfIOFileNew, '-');
      DefNative('IO::File::new_tmpfile', nfIOFileTmp, '-');
      DefNative('IO::Handle::new', nfIOHandleNew, '-');
      DefNative('FileHandle::new', nfIOFileNew, '-');
      SetIsa('IO::File', 'IO::Handle');
      SetIsa('IO::File', 'IO::Seekable');
      SetIsa('FileHandle', 'IO::File');
      DefNative('IO::Handle::autoflush', nfIOMeth, '-');
      DefNative('IO::Handle::print', nfIOMeth, '-');
      DefNative('IO::Handle::printf', nfIOMeth, '-');
      DefNative('IO::Handle::say', nfIOMeth, '-');
      DefNative('IO::Handle::close', nfIOMeth, '-');
      DefNative('IO::Handle::flush', nfIOMeth, '-');
      DefNative('IO::Handle::binmode', nfIOMeth, '-');
      DefNative('IO::Handle::opened', nfIOMeth, '-');
      DefNative('IO::Handle::fileno', nfIOMeth, '-');
      DefNative('IO::Handle::getline', nfIOMeth, '-');
      DefNative('IO::Handle::getlines', nfIOMeth, '-');
      DefNative('IO::Handle::eof', nfIOMeth, '-');
      DefNative('IO::Handle::getc', nfIOMeth, '-');
    End;
    Exit;
  End;
  If Name = 'Data/Dumper.pm' Then
  Begin
    DefNative('Data::Dumper::_dump', nfDump, '-');
    Result := False;
    Exit;
  End;
  If Name = 'JSON/PP.pm' Then
  Begin
    DefNative('JSON::PP::_is_num', nfIsNum, '-');
    Result := False;
    Exit;
  End;
  If Name = 'Storable.pm' Then
  Begin
    DefNative('Storable::dclone', nfDclone, '$');
    SetList('Storable::EXPORT_OK', 'dclone');
    SetIsa('Storable', 'Exporter');
    Exit;
  End;
  If Name = 'MIME/Base64.pm' Then
  Begin
    DefNative('MIME::Base64::encode_base64', nfB64Enc, '-');
    DefNative('MIME::Base64::decode_base64', nfB64Dec, '-');
    SetList('MIME::Base64::EXPORT', 'encode_base64 decode_base64');
    SetIsa('MIME::Base64', 'Exporter');
    Exit;
  End;
  If Name = 'Digest/MD5.pm' Then
  Begin
    DefNative('Digest::MD5::md5', nfMd5, '-');
    DefNative('Digest::MD5::md5_hex', nfMd5Hex, '-');
    DefNative('Digest::MD5::md5_base64', nfMd5B64, '-');
    SetList('Digest::MD5::EXPORT_OK', 'md5 md5_hex md5_base64');
    SetIsa('Digest::MD5', 'Exporter');
    Result := False;
    Exit;
  End;
  If Name = 'Sys/Hostname.pm' Then
  Begin
    DefNative('Sys::Hostname::hostname', nfHostname, '');
    SetList('Sys::Hostname::EXPORT', 'hostname');
    SetIsa('Sys::Hostname', 'Exporter');
    Exit;
  End;
  If Name = 'Encode.pm' Then
  Begin
    DefNative('Encode::encode', nfEncode, '-');
    DefNative('Encode::decode', nfEncode, '-');
    DefNative('Encode::encode_utf8', nfEncode, '-');
    DefNative('Encode::decode_utf8', nfEncode, '-');
    SetList('Encode::EXPORT', 'encode decode encode_utf8 decode_utf8');
    SetIsa('Encode', 'Exporter');
    Exit;
  End;
  If Name = 'Fcntl.pm' Then
  Begin
    DefConst('Fcntl::O_RDONLY', MkInt(0)); DefConst('Fcntl::O_WRONLY', MkInt(1)); DefConst('Fcntl::O_RDWR', MkInt(2));
    DefConst('Fcntl::O_CREAT', MkInt($40)); DefConst('Fcntl::O_TRUNC', MkInt($200)); DefConst('Fcntl::O_APPEND', MkInt($400));
    DefConst('Fcntl::O_EXCL', MkInt($80)); DefConst('Fcntl::O_BINARY', MkInt(0)); DefConst('Fcntl::O_TEXT', MkInt(0));
    DefConst('Fcntl::O_NONBLOCK', MkInt($800));
    DefConst('Fcntl::SEEK_SET', MkInt(0)); DefConst('Fcntl::SEEK_CUR', MkInt(1)); DefConst('Fcntl::SEEK_END', MkInt(2));
    DefConst('Fcntl::LOCK_SH', MkInt(1)); DefConst('Fcntl::LOCK_EX', MkInt(2)); DefConst('Fcntl::LOCK_NB', MkInt(4));
    DefConst('Fcntl::LOCK_UN', MkInt(8));
    DefConst('Fcntl::S_IRUSR', MkInt($100)); DefConst('Fcntl::S_IWUSR', MkInt($80)); DefConst('Fcntl::S_IXUSR', MkInt($40));
    DefConst('Fcntl::S_IRWXU', MkInt($1C0)); DefConst('Fcntl::S_IFMT', MkInt($F000)); DefConst('Fcntl::S_IFDIR', MkInt($4000));
    DefConst('Fcntl::S_IFREG', MkInt($8000));
    SetList('Fcntl::EXPORT', 'O_RDONLY O_WRONLY O_RDWR O_CREAT O_TRUNC O_APPEND O_EXCL O_BINARY O_TEXT O_NONBLOCK');
    SetList('Fcntl::EXPORT_OK', 'SEEK_SET SEEK_CUR SEEK_END LOCK_SH LOCK_EX LOCK_NB LOCK_UN S_IRUSR S_IWUSR S_IXUSR S_IRWXU S_IFMT S_IFDIR S_IFREG');
    SetTag('Fcntl', 'flock', 'LOCK_SH LOCK_EX LOCK_NB LOCK_UN');
    SetTag('Fcntl', 'seek', 'SEEK_SET SEEK_CUR SEEK_END');
    SetTag('Fcntl', 'mode', 'S_IRUSR S_IWUSR S_IXUSR S_IRWXU S_IFMT S_IFDIR S_IFREG');
    SetIsa('Fcntl', 'Exporter');
    Exit;
  End;
  If Name = 'Errno.pm' Then
  Begin
    DefConst('Errno::ENOENT', MkInt(2)); DefConst('Errno::EEXIST', MkInt(17)); DefConst('Errno::EACCES', MkInt(13));
    DefConst('Errno::EINVAL', MkInt(22)); DefConst('Errno::EINTR', MkInt(4)); DefConst('Errno::EAGAIN', MkInt(11));
    DefConst('Errno::ENOTDIR', MkInt(20)); DefConst('Errno::EISDIR', MkInt(21)); DefConst('Errno::EPERM', MkInt(1));
    SetList('Errno::EXPORT_OK', 'ENOENT EEXIST EACCES EINVAL EINTR EAGAIN ENOTDIR EISDIR EPERM');
    SetTag('Errno', 'POSIX', 'ENOENT EEXIST EACCES EINVAL EINTR EAGAIN ENOTDIR EISDIR EPERM');
    SetIsa('Errno', 'Exporter');
    Exit;
  End;
  If Name = 'Config.pm' Then
  Begin
    SetList('Config::EXPORT', '%Config');
    SetIsa('Config', 'Exporter');
    SetupConfig;
    Exit;
  End;
  If Name = 'FindBin.pm' Then
  Begin
    SetupFindBin;
    SetList('FindBin::EXPORT_OK', '$Bin $Script $RealBin $RealScript $Dir $RealDir');
    SetIsa('FindBin', 'Exporter');
    Exit;
  End;
  Result := False;
  If K = 0 Then ;
End;

{ ---- use : traitement a la compilation ---- }

Procedure EnglishAlias(Const Target, Long, Short : AnsiString);
Var D, S : PGV; Sig : Char; Nm : AnsiString;
Begin
  Sig := Long[1];
  Nm := Copy(Long, 2, MaxLongInt);
  D := SymGet(Target + '::' + Nm);
  S := SymGet('main::' + Short);
  D^.H.Flags := D^.H.Flags Or ofWeak;
  Case Sig Of
    '$' : D^.Sv := GvSV(S);
    '@' : D^.Av := GvAV(S);
    '%' : D^.Hv := GvHV(S);
  End;
End;

Procedure UseEnglish(Const T : AnsiString);
Begin
  EnglishAlias(T, '$ARG', '_'); EnglishAlias(T, '@ARG', '_');
  EnglishAlias(T, '$LIST_SEPARATOR', '"');
  EnglishAlias(T, '$PROCESS_ID', '$'); EnglishAlias(T, '$PID', '$');
  EnglishAlias(T, '$PROGRAM_NAME', '0');
  EnglishAlias(T, '$ERRNO', '!'); EnglishAlias(T, '$OS_ERROR', '!');
  EnglishAlias(T, '$EVAL_ERROR', '@');
  EnglishAlias(T, '$CHILD_ERROR', '?');
  EnglishAlias(T, '$INPUT_RECORD_SEPARATOR', '/'); EnglishAlias(T, '$RS', '/');
  EnglishAlias(T, '$OUTPUT_RECORD_SEPARATOR', '\'); EnglishAlias(T, '$ORS', '\');
  EnglishAlias(T, '$OUTPUT_FIELD_SEPARATOR', ','); EnglishAlias(T, '$OFS', ',');
  EnglishAlias(T, '$OUTPUT_AUTOFLUSH', '|');
  EnglishAlias(T, '$MATCH', '&'); EnglishAlias(T, '$PREMATCH', '`'); EnglishAlias(T, '$POSTMATCH', '''');
  EnglishAlias(T, '$LAST_PAREN_MATCH', '+');
  EnglishAlias(T, '$SUBSCRIPT_SEPARATOR', ';'); EnglishAlias(T, '$SUBSEP', ';');
  EnglishAlias(T, '$INPUT_LINE_NUMBER', '.'); EnglishAlias(T, '$NR', '.');
  EnglishAlias(T, '$EXECUTABLE_NAME', '^X');
  EnglishAlias(T, '$OSNAME', '^O');
  EnglishAlias(T, '$BASETIME', '^T');
  EnglishAlias(T, '$PERL_VERSION', '^V');
  EnglishAlias(T, '$EXCEPTIONS_BEING_CAUGHT', '^S');
  EnglishAlias(T, '$WARNING', '^W');
  EnglishAlias(T, '@LAST_MATCH_START', '-'); EnglishAlias(T, '@LAST_MATCH_END', '+');
  EnglishAlias(T, '%ENV', 'ENV');
End;

Procedure CompileTimeUse(Const Module : AnsiString; Args : PNode; NoImport, IsNo : Boolean; Const Ver : AnsiString);
Var Base, K, Cnt, Bits : LongInt; S, T, Meth : AnsiString; G : PGV; A : PAV; NoReq : Boolean; V : TValue;
Begin
  Base := SP;
  If (Args <> Nil) And Not NoImport Then EvalL(Args, False);
  Cnt := SP - Base;
  If Module = 'strict' Then
  Begin
    Bits := 0;
    If Cnt = 0 Then Bits := 7
    Else
      For K := 0 To Cnt - 1 Do
      Begin
        S := ValStr(Stk[Base + K]);
        If S = 'vars' Then Bits := Bits Or 1
        Else If S = 'refs' Then Bits := Bits Or 2
        Else If S = 'subs' Then Bits := Bits Or 4
        Else DieStr('Unknown ''strict'' tag(s) ''' + S + '''');
      End;
    If IsNo Then StrictFlags := StrictFlags And Not Bits Else StrictFlags := StrictFlags Or Bits;
    PopTo(Base);
    HvStore(GvHV(GvIncH), 'strict.pm', MkStr('(Zero Perl)/strict.pm'));
    Exit;
  End;
  If Module = 'warnings' Then
  Begin
    If Not NativeLoaded('warnings') Then
    Begin
      DefNative('warnings::enabled', nfWarnEnabled, '-');
      DefNative('warnings::warnif', nfWarnWarnif, '-');
      DefNative('warnings::warn', nfWarnWarn, '-');
      DefNative('warnings::fatal_enabled', nfUtf8False, '-');
    End;
    If IsNo Then
    Begin
      If Cnt = 0 Then WarnFlags := 0;
    End
    Else WarnFlags := 1;
    PopTo(Base);
    HvStore(GvHV(GvIncH), 'warnings.pm', MkStr('(Zero Perl)/warnings.pm'));
    Exit;
  End;
  If Module = 'feature' Then
  Begin
    For K := 0 To Cnt - 1 Do
    Begin
      S := ValStr(Stk[Base + K]);
      If (S = 'say') Or StartsWith(S, ':5') Or (S = ':all') Then FeatureSay := Not IsNo;
      If (S = 'signatures') Or (S = ':all') Then FeatureSig := Not IsNo;
      If StartsWith(S, ':5.') And (StrToIntDef0(Copy(S, 4, 3)) >= 36) Then FeatureSig := Not IsNo;
    End;
    PopTo(Base);
    Exit;
  End;
  If Module = 'experimental' Then
  Begin
    For K := 0 To Cnt - 1 Do If ValStr(Stk[Base + K]) = 'signatures' Then FeatureSig := True;
    PopTo(Base);
    Exit;
  End;
  If (Module = 'vars') Or (Module = 'subs') Then
  Begin
    For K := 0 To Cnt - 1 Do
    Begin
      S := ValStr(Stk[Base + K]);
      T := '';
      If (S <> '') And (S[1] In ['$', '@', '%', '&', '*']) Then Begin T := S[1]; S := Copy(S, 2, MaxLongInt); End;
      If Pos('::', S) = 0 Then S := CurPkg + '::' + S;
      G := SymGet(S);
      G^.H.Flags := G^.H.Flags Or ofWeak;
      { la case de la variable declaree doit exister (GlobalDeclared) }
      If T = '$' Then GvSV(G)^.H.Flags := GvSV(G)^.H.Flags Or ofWeak
      Else If T = '@' Then GvAV(G)^.H.Flags := GvAV(G)^.H.Flags Or ofWeak
      Else If T = '%' Then GvHV(G)^.H.Flags := GvHV(G)^.H.Flags Or ofWeak;
      If Module = 'subs' Then
        If G^.Cv = Nil Then
        Begin
          G^.Cv := NewCV;
          G^.Cv^.Name := S;
          G^.Cv^.Pkg := CurPkg;
        End;
    End;
    PopTo(Base);
    Exit;
  End;
  If Module = 'lib' Then
  Begin
    A := GvAV(GvInc);
    For K := Cnt - 1 DownTo 0 Do
    Begin
      S := ValStr(Stk[Base + K]);
      If IsNo Then Continue;
      AvUnshiftN(A, 1);
      A^.Items[A^.Off] := SvNew(MkStr(S));
    End;
    PopTo(Base);
    Exit;
  End;
  If (Module = 'parent') Or (Module = 'base') Then
  Begin
    NoReq := False;
    A := GvAV(SymGet(CurPkg + '::ISA'));
    For K := 0 To Cnt - 1 Do
    Begin
      S := ValStr(Stk[Base + K]);
      If S = '-norequire' Then Begin NoReq := True; Continue; End;
      If Not NoReq Then
      Begin
        If Module = 'parent' Then RequireFile(ModuleToFile(S), True)
        Else If Not PkgExists(S) Then RequireFile(ModuleToFile(S), False);
      End;
      If Not ListHas(A, S) Then AvPush(A, MkStr(S));
    End;
    PopTo(Base);
    Exit;
  End;
  If Module = 'English' Then
  Begin
    UseEnglish(CurPkg);
    PopTo(Base);
    Exit;
  End;
  If (Module = 'utf8') Or (Module = 'integer') Or (Module = 'bytes') Or (Module = 'less') Or (Module = 'sort') Or
     (Module = 'filetest') Or (Module = 'locale') Or (Module = 'open') Or (Module = 'diagnostics') Or
     (Module = 'fields') Or (Module = 'overloading') Or (Module = 'version') Or (Module = 'vmsish') Or
     (Module = 'autouse') Or (Module = 'if') Then
  Begin
    If (Module = 'utf8') And Not NativeLoaded('utf8') Then
    Begin
      DefNative('utf8::encode', nfUtf8Noop, '-');
      DefNative('utf8::decode', nfUtf8True, '-');
      DefNative('utf8::upgrade', nfUtf8Noop, '-');
      DefNative('utf8::downgrade', nfUtf8True, '-');
      DefNative('utf8::is_utf8', nfUtf8False, '-');
      DefNative('utf8::valid', nfUtf8True, '-');
    End;
    PopTo(Base);
    Exit;
  End;
  { module ordinaire : require puis import }
  PopTo(Base);
  RequireFile(ModuleToFile(Module), True);
  If Ver <> '' Then
  Begin
    G := SymFind(Module + '::VERSION');
    If (G <> Nil) And (G^.Sv <> Nil) Then V := SvGet(G^.Sv) Else V := UndefV;
    If V.K = vkUndef Then
    Begin
      If HvFind(GvHV(SymGet('main::(ZPMOD')), ModuleToFile(Module)) < 0 Then ;
    End
    Else If ValNum(V) < StrToFloatPerl(Ver) Then
      DieStr(Module + ' version ' + Ver + ' required--this is only version ' + ValStr(V));
  End;
  If NoImport Then Exit;
  If IsNo Then Meth := 'unimport' Else Meth := 'import';
  If FindMethod(Module, Meth) <> Nil Then CallImport(Module, Meth, Args)
  Else If (Module = 'Exporter') Then ;
End;

{ ==================================================================== }
{ Partie 10 - Demarrage, options de la ligne de commande               }
{ ==================================================================== }

Procedure InitIOHandle(G : PGV; Fd, Mode : LongInt; Const Name : AnsiString);
Var F : PIO;
Begin
  F := GvIO(G);
  ResetIO(F);
  F^.Fd := OsStd(Fd);
  F^.Mode := Mode;
  F^.IsStd := True;
  F^.IsTTY := DetectTTY(Fd);
  F^.Name := Name;
  If Fd = 2 Then F^.AutoFlush := True;
End;

Procedure DefUniversal;
Begin
  DefNative('UNIVERSAL::isa', nfUnivIsa, '-');
  DefNative('UNIVERSAL::can', nfUnivCan, '-');
  DefNative('UNIVERSAL::DOES', nfUnivDoes, '-');
  DefNative('UNIVERSAL::VERSION', nfUnivVersion, '-');
  DefNative('Exporter::import', nfExpImport, '-');
  DefNative('Exporter::export_to_level', nfExpToLevel, '-');
  DefNative('Exporter::export_ok_tags', nfExpOkTags, '-');
  DefNative('Exporter::export_tags', nfExpTags, '-');
  DefNative('Exporter::require_version', nfExpRequireVersion, '-');
  DefNative('Internals::SvREADONLY', nfInternalsSvRO, '-');
  DefNative('Internals::zrun', nfZRunCmd, '-');
  DefNative('utf8::encode', nfUtf8Noop, '-');
  DefNative('utf8::decode', nfUtf8True, '-');
  DefNative('utf8::upgrade', nfUtf8Noop, '-');
  DefNative('utf8::downgrade', nfUtf8True, '-');
  DefNative('utf8::is_utf8', nfUtf8False, '-');
  DefNative('utf8::valid', nfUtf8True, '-');
  { IO::Handle : methodes sur STDOUT->autoflush meme sans use IO::Handle }
  NativeModule('IO/Handle.pm');
  SetList('Exporter::EXPORT_OK', 'import');
  HvStore(GvHV(GvIncH), 'Exporter.pm', MkStr('(Zero Perl)/Exporter.pm'));
End;

Procedure InitRuntime(Const Exe : AnsiString);
Var Names : TStrArr; K : LongInt; H : PHV; S : AnsiString;
Begin
  UndefV.K := vkUndef;
  SP := 0;
  SetLength(Stk, 4096);
  GCThreshold := 200000;
  InitBuiltins;
  GvStdin := SymGet('main::STDIN');
  GvStdout := SymGet('main::STDOUT');
  GvStderr := SymGet('main::STDERR');
  InitIOHandle(GvStdin, 0, 1, 'STDIN');
  InitIOHandle(GvStdout, 1, 2, 'STDOUT');
  InitIOHandle(GvStderr, 2, 2, 'STDERR');
  SymGet('main::stdin')^.Io := GvStdin^.Io;
  SymGet('main::stdout')^.Io := GvStdout^.Io;
  SymGet('main::stderr')^.Io := GvStderr^.Io;
  SelectedOut := GvStdout;
  GvUnder := SymGet('main::_');
  GvSV(GvUnder);
  GvAV(GvUnder);
  GvAt := SymGet('main::@');
  GvSV(GvAt)^.V := MkStr('');
  GvBang := SymGet('main::!');
  SetupMagic(GvBang);
  GvComma := SymGet('main::,');
  GvSV(GvComma);
  GvOrs := SymGet('main::\');
  GvSV(GvOrs);
  GvIrs := SymGet('main::/');
  GvSV(GvIrs)^.V := MkStr(#10);
  GvListSep := SymGet('main::"');
  GvSV(GvListSep)^.V := MkStr(' ');
  GvSubSep := SymGet('main::;');
  GvSV(GvSubSep)^.V := MkStr(#28);
  GvZero := SymGet('main::0');
  GvArgv := SymGet('main::ARGV');
  GvAV(GvArgv);
  GvArgvFH := GvArgv;
  GvEnv := SymGet('main::ENV');
  GvInc := SymGet('main::INC');
  GvIncH := GvInc;
  GvAV(GvInc);
  GvHV(GvInc);
  GvSig := SymGet('main::SIG');
  GvHV(GvSig);
  GvMinus := SymGet('main::-');
  GvPlus := SymGet('main::+');
  GvPlusH := GvPlus;
  GvChild := SymGet('main::?');
  GvSV(GvChild)^.V := MkInt(0);
  GvData := SymGet('main::DATA');
  GvAutoload := SymGet('main::AUTOLOAD');
  SetupMagic(SymGet('main::.'));
  SetupMagic(SymGet('main::|'));
  SetupMagic(SymGet('main::&'));
  SetupMagic(SymGet('main::`'));
  SetupMagic(SymGet('main::'''));
  SetupMagic(SymGet('main::^E'));
  SetupMagic(SymGet('main::^N'));
  { %ENV }
  H := GvHV(GvEnv);
  Names := EnvNames;
  For K := 0 To High(Names) Do
    If Names[K] <> '' Then HvStore(H, Names[K], MkStr(GetEnvVar(Names[K])));
  H^.H.Flags := H^.H.Flags Or ofEnv;
  { variables speciales }
  GvSV(SymGet('main::$'))^.V := MkInt(ProcessId);
  If IS_OS2 Then S := 'os2' Else S := 'linux';
  GvSV(SymGet('main::^O'))^.V := MkStr(S);
  GvSV(SymGet('main::^X'))^.V := MkStr(PerlPath(Exe));
  GvSV(SymGet('main::^T'))^.V := MkInt(NowSecs);
  GvSV(SymGet('main::]'))^.V := MkStr(PERL_NUMVER);
  GvSV(SymGet('main::^V'))^.V := MkStr('v' + PERL_VERSION);
  GvSV(SymGet('main::^W'))^.V := MkInt(0);
  GvSV(SymGet('main::;'))^.V := MkStr(#28);
  GvSV(SymGet('main::^H'))^.V := MkInt(0);
  GvSV(SymGet('main::^S'))^.V := MkInt(0);
  GvSV(SymGet('main::^R'));
  GvHV(SymGet('main::^H'));
  StartTime := NowSecs;
  StartTick := TickMs;
  RunPkg := 'main';
  CurPkg := 'main';
  { cadre d'amorcage }
  FrameTop := 0;
  SetLength(Frames, 64);
  SetLength(FramePool, 64);
  New(Frames[0]);
  FillChar(Frames[0]^, SizeOf(TFrame), 0);
  Frames[0]^.Info := NewSubInfo(Nil, 'main');
  Frames[0]^.Pkg := 'main';
  CurFrame := Frames[0];
  DefUniversal;
End;

Procedure SetupInc(Const Extra : TStrArr; NExtra : LongInt);
Var A : PAV; K, P : LongInt; S, Sep : AnsiString;
Begin
  A := GvAV(GvInc);
  For K := 0 To NExtra - 1 Do AvPush(A, MkStr(Extra[K]));
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  S := GetEnvVar('PERL5LIB');
  If S = '' Then S := GetEnvVar('PERLLIB');
  While S <> '' Do
  Begin
    P := Pos(Sep, S);
    If P = 0 Then P := Length(S) + 1;
    If P > 1 Then AvPush(A, MkStr(Copy(S, 1, P - 1)));
    S := Copy(S, P + 1, MaxLongInt);
  End;
  If IS_OS2 Then
  Begin
    AvPush(A, MkStr('C:/PERL/SITE/LIB'));
    AvPush(A, MkStr('C:/PERL/LIB'));
  End
  Else
  Begin
    AvPush(A, MkStr(PerlHome + '/site/lib'));
    AvPush(A, MkStr(PerlHome + '/lib'));
  End;
  AvPush(A, MkStr('.'));
End;

{ OutRaw ajoute deja CR devant LF sous OS/2 }
Function FixNL(Const S : AnsiString) : AnsiString;
Begin
  Result := S;
End;

Procedure ShowVersion;
Var T : AnsiString;
Begin
  T := #10 + 'This is perl 5, version 38, subversion 2 (v' + PERL_VERSION + ') built for ';
  If IS_OS2 Then T := T + 'os2-zero' Else T := T + 'x86_64-linux';
  T := T + #10 + '(Zero Perl ' + ZPERL_VERSION + ' : interpr'#130'teur Perl 5 d''OS2-Zero, ' +
    #130'crit en Pascal)' + #10#10;
  If Not IS_OS2 Then T := ReplaceAll(ReplaceAll(T, #130, 'e'), #138, 'e');
  T := T + 'Copyright 1987-2023, Larry Wall (langage Perl)' + #10;
  T := T + 'Zero Perl : Sylvain Maltais, 2026 (https://www.gladir.com/os2-0)' + #10#10;
  T := T + 'Perl may be copied only under the terms of either the Artistic License or the' + #10;
  T := T + 'GNU General Public License, which may be found in the Perl 5 source kit.' + #10#10;
  T := T + 'Complete documentation for Perl, including FAQ lists, should be found on' + #10;
  T := T + 'this system using "man perl" or "perldoc perl".  If you have access to the' + #10;
  T := T + 'Internet, point your browser at https://www.perl.org/, the Perl Home Page.' + #10#10;
  OutRaw(1, FixNL(T));
End;

Procedure ShowUsage;
Var T : AnsiString;
Begin
  T := #10 + 'Usage: perl [switches] [--] [programfile] [arguments]' + #10;
  T := T + '  -0[octal/hexadecimal] specify record separator (\0, if no argument)' + #10;
  T := T + '  -a                    autosplit mode with -n or -p (splits $_ into @F)' + #10;
  T := T + '  -c                    check syntax only (runs BEGIN and CHECK blocks)' + #10;
  T := T + '  -d[t][:MOD]           run program under debugger (not available)' + #10;
  T := T + '  -e commandline        one line of program (several -e''s allowed, omit programfile)' + #10;
  T := T + '  -E commandline        like -e, but enables all optional features' + #10;
  T := T + '  -F/pattern/           split() pattern for -a switch (//''s are optional)' + #10;
  T := T + '  -i[extension]         edit <> files in place (makes backup if extension supplied)' + #10;
  T := T + '  -Idirectory           specify @INC/#include directory (several -I''s allowed)' + #10;
  T := T + '  -l[octnum]            enable line ending processing, specifies line terminator' + #10;
  T := T + '  -[mM][-]module        execute "use/no module..." before executing program' + #10;
  T := T + '  -n                    assume "while (<>) { ... }" loop around program' + #10;
  T := T + '  -p                    assume loop like -n but print line also, like sed' + #10;
  T := T + '  -s                    enable rudimentary parsing for switches after programfile' + #10;
  T := T + '  -S                    look for programfile using PATH environment variable' + #10;
  T := T + '  -t / -T               enable tainting warnings / checks (ignored)' + #10;
  T := T + '  -u / -U               dump core / allow unsafe operations (ignored)' + #10;
  T := T + '  -v                    print version, patchlevel and license' + #10;
  T := T + '  -V[:configvar]        print configuration summary (or a single Config.pm variable)' + #10;
  T := T + '  -w                    enable many useful warnings' + #10;
  T := T + '  -W                    enable all warnings' + #10;
  T := T + '  -x[directory]         ignore text before #!perl line (optionally cd to directory)' + #10;
  T := T + '  -X                    disable all warnings' + #10;
  T := T + #10 + 'Run ''perldoc perl'' for more help with Perl.' + #10#10;
  OutRaw(1, FixNL(T));
End;

Procedure ShowConfig(Const Name : AnsiString);
Var H : PHV; S : PSV; T : AnsiString; K : LongInt; A : PAV;
Begin
  SetupConfig;
  H := GvHV(SymGet('Config::Config'));
  If Name <> '' Then
  Begin
    S := HvFetch(H, Name);
    If (S = Nil) Or (SvGet(S).K = vkUndef) Then T := Name + '=''UNKNOWN'';'
    Else T := Name + '=''' + SvStr(S) + ''';';
    OutRaw(1, FixNL(T + #10));
    Exit;
  End;
  T := 'Summary of my perl5 (revision 5 version 38 subversion 2) configuration:' + #10;
  T := T + '   ' + #10 + '  Platform:' + #10;
  T := T + '    osname=' + SvStr(HvFetch(H, 'osname')) + #10;
  T := T + '    archname=' + SvStr(HvFetch(H, 'archname')) + #10;
  T := T + '    uname=''' + SvStr(HvFetch(H, 'osname')) + ' zero perl ' + ZPERL_VERSION + '''' + #10;
  T := T + '    useithreads=undef' + #10 + '    usemultiplicity=undef' + #10;
  T := T + '    use64bitint=define' + #10 + '    uselongdouble=undef' + #10;
  T := T + '  Compiler:' + #10 + '    cc=''os2pc''' + #10;
  T := T + '    intsize=4' + #10 + '    ivsize=8' + #10 + '    nvsize=8' + #10;
  T := T + '  Characteristics of this binary (from libperl):' + #10;
  T := T + '    Compile-time options:' + #10 + '      ZERO_PERL (interpreteur ecrit en Pascal)' + #10;
  T := T + '  %ENV:' + #10;
  T := T + '    PERL5LIB="' + GetEnvVar('PERL5LIB') + '"' + #10;
  T := T + '  @INC:' + #10;
  A := GvAV(GvInc);
  For K := 0 To AvLen(A) - 1 Do T := T + '    ' + SvStr(AvFetch(A, K)) + #10;
  OutRaw(1, FixNL(T));
End;

{ fichier script cherche dans le PATH (-S) }
Function SearchPath(Const Name : AnsiString) : AnsiString;
Var P, Sep, D : AnsiString; K : LongInt;
Begin
  Result := Name;
  If FileExists(Name) Then Exit;
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  P := GetEnvVar('PATH');
  While P <> '' Do
  Begin
    K := Pos(Sep, P);
    If K = 0 Then K := Length(P) + 1;
    D := Copy(P, 1, K - 1);
    P := Copy(P, K + 1, MaxLongInt);
    If D = '' Then Continue;
    If FileExists(D + DIRSEP + Name) Then Begin Result := D + DIRSEP + Name; Exit; End;
    If IS_OS2 And FileExists(D + DIRSEP + Name + '.PL') Then Begin Result := D + DIRSEP + Name + '.PL'; Exit; End;
  End;
End;

{ valeur de -0 : chaine du separateur ; Undef si -0777 }
Procedure SetRecSep(Const Digits : AnsiString);
Var V : LongInt; K : LongInt; S : AnsiString;
Begin
  S := Digits;
  If (S <> '') And ((S[1] = 'x') Or (S[1] = 'X')) Then
  Begin
    V := 0;
    For K := 2 To Length(S) Do V := V * 16 + HexDig(S[K]);
    GvSV(GvIrs)^.V := MkStr(Utf8Chr(V));
    Exit;
  End;
  V := 0;
  For K := 1 To Length(S) Do V := V * 8 + Ord(S[K]) - 48;
  If V >= 256 Then GvSV(GvIrs)^.V := UndefV
  Else If (V = 0) And (S = '0') Then GvSV(GvIrs)^.V := MkStr('')
  Else GvSV(GvIrs)^.V := MkStr(Chr(V));
End;

Function QuoteSplitPat(Const P0 : AnsiString) : AnsiString;
Var P : AnsiString;
Begin
  P := P0;
  If (Length(P) >= 2) And (P[1] In ['/', '"', '''']) And (P[Length(P)] = P[1]) Then
  Begin
    If P[1] = '/' Then Result := P
    Else Result := '/' + QuoteMeta(Copy(P, 2, Length(P) - 2)) + '/';
    Exit;
  End;
  Result := '/' + P + '/';
End;

{ destruction globale : DESTROY des objets restants }
Procedure GlobalDestruct;
Var O : PObj; List : Array Of PObj; N, K, Base : LongInt; C : PCV;
Begin
  N := 0;
  O := AllObjs;
  While O <> Nil Do
  Begin
    If (O^.Bless <> '') And ((O^.Flags And ofDestroyed) = 0) And ClassHasDestroy(O^.Bless) Then
    Begin
      If N >= Length(List) Then SetLength(List, N * 2 + 16);
      List[N] := O;
      Inc(N);
    End;
    O := O^.Next;
  End;
  For K := 0 To N - 1 Do
  Begin
    O := List[K];
    If (O^.Flags And ofDestroyed) <> 0 Then Continue;
    O^.Flags := O^.Flags Or ofDestroyed;
    C := FindMethod(O^.Bless, 'DESTROY');
    If C = Nil Then Continue;
    Base := SP;
    Push(MkRef(O));
    Try
      CallSub(C, Base, cxVoid);
    Except
      If ExcKind = ekDie Then WarnStr(#9 + '(in cleanup) ' + ValStr(DieVal))
      Else If ExcKind = ekExit Then ;
    End;
    PopTo(Base);
  End;
End;

Procedure RunEndBlocks;
Var K, Base : LongInt; Saved : LongInt;
Begin
  For K := High(EndBlocks) DownTo 0 Do
  Begin
    Base := SP;
    GvSV(GvChild)^.V := MkInt(ExitCode);
    Try
      CallSub(PCV(MakeClosure(EndBlocks[K]).P), Base, cxVoid);
    Except
      If ExcKind = ekDie Then
      Begin
        OutRaw(2, FixNL(ValStr(DieVal)));
        ExitCode := 255;
        GvSV(GvChild)^.V := MkInt(ExitCode);
      End
      Else If ExcKind = ekExit Then GvSV(GvChild)^.V := MkInt(ExitCode);
    End;
    PopTo(Base);
    ExitCode := ValInt(SvGet(GvSV(GvChild))) And $FFFF;
    If ExitCode > 255 Then ExitCode := ExitCode Shr 8;
  End;
  Saved := 0;
  If Saved = 0 Then ;
End;

Function DieExitCode : LongInt;
Begin
  If OsErrNo <> 0 Then Result := OsErrNo And 255
  Else If (ChildStatus Shr 8) <> 0 Then Result := (ChildStatus Shr 8) And 255
  Else Result := 255;
  If Result = 0 Then Result := 255;
End;

Procedure PerlMain;
Var Args : TStrArr; K, J, NArgs, NInc : LongInt; A, Code, Prelude, Rest, ScriptFile, Src, Ext, Opt : AnsiString;
    HasE, CheckOnly, LoopN, LoopP, AutoSplit, LineEnd, SwitchS, SkipX, UseSearch : Boolean;
    SplitPat, LineSep, VName : AnsiString; IncDirs : TStrArr; Body : PNode; F : PFrame; Info : PSubInfo;
    ShowV, ShowH, ShowCfg : Boolean; Av : PAV; P : LongInt; R : LongInt; Done, Compiled : Boolean;
    Msg : AnsiString; Mods : AnsiString; G : PGV;
Begin
  { haut de la pile pour le balayage prudent du ramasse-miettes }
  StackBottom := PtrUInt(@Args) + 256;
  If GetEnvVar('ZPERL_GCSTRESS') <> '' Then GCStress := True;
  Args := ProgramArgs;
  NArgs := Length(Args);
  InitRuntime(GetExePath);
  If IS_OS2 Then PerlHome := 'C:/PERL'
  Else
  Begin
    PerlHome := GetEnvVar('ZPERL_HOME');
    If PerlHome = '' Then PerlHome := GetEnvVar('HOME') + '/.zperl';
  End;
  HasE := False; CheckOnly := False; LoopN := False; LoopP := False; AutoSplit := False;
  LineEnd := False; SwitchS := False; SkipX := False; UseSearch := False;
  ShowV := False; ShowH := False; ShowCfg := False;
  Code := ''; Mods := ''; SplitPat := ''; LineSep := ''; VName := '';
  NInc := 0;
  SetLength(IncDirs, 0);
  K := 0;
  While K < NArgs Do
  Begin
    A := Args[K];
    If (A = '') Or (A[1] <> '-') Or (A = '-') Then Break;
    Inc(K);
    If A = '--' Then Break;
    J := 2;
    While J <= Length(A) Do
    Begin
      Case A[J] Of
        'e', 'E' :
          Begin
            If A[J] = 'E' Then FeatureSay := True;
            Rest := Copy(A, J + 1, MaxLongInt);
            If Rest = '' Then
            Begin
              If K >= NArgs Then
              Begin
                OutRaw(2, FixNL('No code specified for -' + A[J] + '.' + #10));
                Halt(29);
              End;
              Rest := Args[K];
              Inc(K);
            End;
            Code := Code + Rest + #10;
            HasE := True;
            J := Length(A) + 1;
          End;
        'I' :
          Begin
            Rest := Copy(A, J + 1, MaxLongInt);
            If (Rest = '') And (K < NArgs) Then Begin Rest := Args[K]; Inc(K); End;
            SetLength(IncDirs, NInc + 1);
            IncDirs[NInc] := Rest;
            Inc(NInc);
            J := Length(A) + 1;
          End;
        'M', 'm' :
          Begin
            Rest := Copy(A, J + 1, MaxLongInt);
            If (Rest = '') And (K < NArgs) Then Begin Rest := Args[K]; Inc(K); End;
            If StartsWith(Rest, '-') Then Opt := 'no ' Else Opt := 'use ';
            If StartsWith(Rest, '-') Then Rest := Copy(Rest, 2, MaxLongInt);
            P := Pos('=', Rest);
            If P > 0 Then
              Mods := Mods + Opt + Copy(Rest, 1, P - 1) + ' split(/,/,q{' + Copy(Rest, P + 1, MaxLongInt) + '});'
            Else If (A[J] = 'm') And (Pos(' ', Rest) = 0) Then Mods := Mods + Opt + Rest + ' ();'
            Else Mods := Mods + Opt + Rest + ';';
            J := Length(A) + 1;
          End;
        'n' : Begin LoopN := True; Inc(J); End;
        'p' : Begin LoopP := True; Inc(J); End;
        'a' : Begin AutoSplit := True; LoopN := True; Inc(J); End;
        'F' :
          Begin
            SplitPat := Copy(A, J + 1, MaxLongInt);
            AutoSplit := True;
            LoopN := True;
            J := Length(A) + 1;
          End;
        'l' :
          Begin
            LineEnd := True;
            Inc(J);
            Rest := '';
            While (J <= Length(A)) And (A[J] In ['0'..'7']) Do Begin Rest := Rest + A[J]; Inc(J); End;
            If Rest <> '' Then
            Begin
              P := 0;
              For R := 1 To Length(Rest) Do P := P * 8 + Ord(Rest[R]) - 48;
              LineSep := Chr(P And 255);
            End
            Else LineSep := #1;
          End;
        '0' :
          Begin
            Inc(J);
            Rest := '';
            While (J <= Length(A)) And (A[J] In ['0'..'9', 'a'..'f', 'A'..'F', 'x', 'X']) Do Begin Rest := Rest + A[J]; Inc(J); End;
            If Rest = '' Then Rest := '0' Else If Rest[1] In ['x', 'X'] Then Else Rest := Rest;
            If (Rest = '0') Then GvSV(GvIrs)^.V := MkStr(#0)
            Else SetRecSep(Rest);
            If Rest = '0' Then ;
            If (Length(A) >= 3) And (Copy(A, 2, 2) = '00') And (Rest = '0') Then GvSV(GvIrs)^.V := MkStr('');
          End;
        'i' :
          Begin
            InplaceOn := True;
            InplaceExt := Copy(A, J + 1, MaxLongInt);
            J := Length(A) + 1;
          End;
        'c' : Begin CheckOnly := True; Inc(J); End;
        'w' : Begin WarnFlags := 1; GvSV(SymGet('main::^W'))^.V := MkInt(1); Inc(J); End;
        'W' : Begin WarnFlags := 1; GvSV(SymGet('main::^W'))^.V := MkInt(1); Inc(J); End;
        'X' : Begin WarnFlags := 0; Inc(J); End;
        's' : Begin SwitchS := True; Inc(J); End;
        'S' : Begin UseSearch := True; Inc(J); End;
        'x' :
          Begin
            SkipX := True;
            Rest := Copy(A, J + 1, MaxLongInt);
            If Rest <> '' Then SetCwd(Rest);
            J := Length(A) + 1;
          End;
        'v' : Begin ShowV := True; Inc(J); End;
        'V' :
          Begin
            ShowCfg := True;
            If (J < Length(A)) And (A[J + 1] = ':') Then VName := Copy(A, J + 2, MaxLongInt);
            J := Length(A) + 1;
          End;
        'h', '?' : Begin ShowH := True; Inc(J); End;
        'd' :
          Begin
            OutRaw(2, FixNL('Zero Perl : le d'#130'bogueur (-d) n''est pas disponible ; ex'#130'cution normale.' + #10));
            J := Length(A) + 1;
          End;
        'T', 't', 'u', 'U', 'C', 'D' : J := Length(A) + 1;
        '-' : J := Length(A) + 1;
      Else
        Begin
          OutRaw(2, FixNL('Unrecognized switch: -' + Copy(A, J, MaxLongInt) + '  (-h will show valid options).' + #10));
          Halt(29);
        End;
      End;
    End;
  End;
  SetupInc(IncDirs, NInc);
  If ShowH Then Begin ShowUsage; Halt(0); End;
  If ShowV Then Begin ShowVersion; Halt(0); End;
  If ShowCfg Then
  Begin
    ShowConfig(VName);
    Halt(0);
  End;
  { le programme }
  If HasE Then ScriptFile := '-e'
  Else If K < NArgs Then
  Begin
    ScriptFile := Args[K];
    Inc(K);
  End
  Else ScriptFile := '-';
  If HasE Then Src := Code
  Else If ScriptFile = '-' Then Src := OsReadAllStdin
  Else
  Begin
    If UseSearch Then ScriptFile := SearchPath(ScriptFile);
    If Not FileRead(ScriptFile, Src) Then
    Begin
      SetOsErr;
      OutRaw(2, FixNL('Can''t open perl script "' + ScriptFile + '": ' + ErrText(OsErrNo) + #10));
      Halt(2);
    End;
  End;
  If Pos(#13, Src) > 0 Then Src := ReplaceAll(Src, #13#10, #10);
  If SkipX Then
  Begin
    P := 1;
    While P <= Length(Src) Do
    Begin
      J := PosFrom(#10, Src, P);
      If J = 0 Then J := Length(Src) + 1;
      If StartsWith(Copy(Src, P, J - P), '#!') And (Pos('perl', Copy(Src, P, J - P)) > 0) Then Break;
      P := J + 1;
    End;
    If P > Length(Src) Then
    Begin
      OutRaw(2, FixNL('No Perl script found in input' + #10));
      Halt(255);
    End;
    { garder les numeros de ligne : lignes vides a la place }
    Src := Copy(Src, P, MaxLongInt);
  End;
  { options sur la ligne #! }
  If StartsWith(Src, '#!') Then
  Begin
    J := Pos(#10, Src);
    If J = 0 Then J := Length(Src) + 1;
    A := Copy(Src, 3, J - 3);
    P := Pos('perl', A);
    If P > 0 Then
    Begin
      A := Copy(A, P + 4, MaxLongInt);
      P := Pos(' -', A);
      While P > 0 Do
      Begin
        A := Copy(A, P + 2, MaxLongInt);
        J := 1;
        While (J <= Length(A)) And (A[J] <> ' ') Do
        Begin
          Case A[J] Of
            'w' : Begin WarnFlags := 1; GvSV(SymGet('main::^W'))^.V := MkInt(1); End;
            'n' : LoopN := True;
            'p' : LoopP := True;
            'a' : Begin AutoSplit := True; LoopN := True; End;
            's' : SwitchS := True;
            'l' : Begin LineEnd := True; LineSep := #1; End;
          End;
          Inc(J);
        End;
        P := Pos(' -', A);
      End;
    End;
  End;
  { -s : options du script }
  Av := GvAV(GvArgv);
  If SwitchS Then
    While K < NArgs Do
    Begin
      A := Args[K];
      If (A = '') Or (A[1] <> '-') Or (A = '-') Then Break;
      Inc(K);
      If A = '--' Then Break;
      A := Copy(A, 2, MaxLongInt);
      P := Pos('=', A);
      If P > 0 Then GvSV(SymGet('main::' + Copy(A, 1, P - 1)))^.V := MkStr(Copy(A, P + 1, MaxLongInt))
      Else GvSV(SymGet('main::' + A))^.V := MkInt(1);
    End;
  For J := K To NArgs - 1 Do AvPush(Av, MkStr(Args[J]));
  ScriptName := ScriptFile;
  GvSV(GvZero)^.V := MkStr(ScriptFile);
  { -l : $\ }
  If LineEnd Then
  Begin
    If LineSep = #1 Then GvSV(GvOrs)^.V := SvGet(GvSV(GvIrs)) Else GvSV(GvOrs)^.V := MkStr(LineSep);
  End;
  { enveloppe -n / -p }
  If LoopN Or LoopP Then
  Begin
    Prelude := 'LINE: while (defined($_ = readline ARGV)) {';
    If LineEnd Then Prelude := Prelude + 'chomp;';
    If AutoSplit Then
    Begin
      If SplitPat = '' Then Prelude := Prelude + 'our @F = split('' '', $_, 0);'
      Else Prelude := Prelude + 'our @F = split(' + QuoteSplitPat(SplitPat) + ', $_, 0);';
    End;
    If LoopP Then
      Src := Prelude + Src + #10 + ';}' + #10 + 'continue { die "-p destination: $!\n" unless print $_; }' + #10
    Else
      Src := Prelude + Src + #10 + ';}' + #10;
  End;
  If Mods <> '' Then
  Begin
    Src := Mods + ' ' + Src;
  End;
  { compilation }
  ExitCode := 0;
  Info := NewSubInfo(Nil, 'main');
  F := Frames[0];
  F^.Info := Info;
  F^.Ctx := cxVoid;
  F^.SubName := 'main';
  SetLength(FileFrames, 1);
  FileFrames[0] := F;
  F^.Args := GvUnder^.Av;
  Compiled := False;
  Done := False;
  Body := Nil;
  Try
    Body := CompileUnit(ScriptFile, Src, Info, F, Nil);
    If UnitDataPos > 0 Then SetupData(UnitPkgAtEnd, Src, UnitDataPos);
    Compiled := True;
  Except
    If ExcKind = ekDie Then
    Begin
      Msg := ValStr(DieVal);
      FlushAll;
      If CheckOnly Then OutRaw(2, FixNL(Msg + ScriptFile + ' had compilation errors.' + #10))
      Else If Pos('BEGIN failed--compilation aborted', Msg) > 0 Then OutRaw(2, FixNL(Msg))
      Else OutRaw(2, FixNL(Msg + 'Execution of ' + ScriptFile + ' aborted due to compilation errors.' + #10));
      FlushAll;
      If Pos('BEGIN failed--compilation aborted', Msg) > 0 Then Halt(DieExitCode);
      Halt(255);
    End
    Else If ExcKind = ekExit Then
    Begin
      Done := True;
    End;
  End;
  If CheckOnly And Not Done Then
  Begin
    FlushAll;
    OutRaw(2, FixNL(ScriptFile + ' syntax OK' + #10));
    Halt(0);
  End;
  { INIT / CHECK }
  If Compiled And Not Done Then
  Begin
    Try
      For J := 0 To High(InitBlocks) Do
      Begin
        P := SP;
        CallSub(PCV(MakeClosure(InitBlocks[J]).P), P, cxVoid);
        PopTo(P);
      End;
      FrameTop := 0;
      CurFrame := F;
      RunPkg := 'main';
      RetCtx := cxVoid;
      R := ExecFinal(Body, cxVoid);
      ClearRet;
      If (R = crNext) Or (R = crLast) Or (R = crRedo) Then
      Begin
        CtlCode := R;
        ThrowExc(ekCtl);
      End;
    Except
      If ExcKind = ekDie Then
      Begin
        FlushAll;
        OutRaw(2, FixNL(ValStr(DieVal)));
        ExitCode := DieExitCode;
      End
      Else If ExcKind = ekCtl Then
      Begin
        FlushAll;
        If CtlCode = crNext Then Msg := 'next' Else If CtlCode = crLast Then Msg := 'last' Else Msg := 'redo';
        If CtlLabel <> '' Then OutRaw(2, FixNL('Label not found for "' + Msg + ' ' + CtlLabel + '"' + LocStr + #10))
        Else OutRaw(2, FixNL('Can''t "' + Msg + '" outside a loop block' + LocStr + #10));
        ExitCode := 255;
      End;
    End;
  End;
  FrameTop := 0;
  CurFrame := F;
  RunEndBlocks;
  FlushAll;
  FlushAllObjs;
  Try
    GlobalDestruct;
  Except
  End;
  FlushAll;
  FlushAllObjs;
  If InplaceOn Then InplaceFinish;
  Halt(ExitCode And 255);
  If (G = Nil) And (Ext = '') And (Opt = '') Then ;
End;

Begin
  InitPlatform;
  PerlMain;
End.
