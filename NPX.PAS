{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: NPX - executeur de paquets de Zero Node.js, compatible avec
  la commande npx de Node.js (npm 10).
}

{ NPX.EXE fait partie de Zero Node.js (NODE.EXE, NPM.EXE, NPX.EXE), la
  plate-forme JavaScript d'OS2-Zero compatible avec Node.js 22 / npm 10.

  Fonctionnement
  --------------
  Le vrai npx de Node.js (npm/bin/npx-cli.js) n'est qu'un traducteur : il
  insere le mot "exec" devant les arguments, convertit quelques options
  propres a npx, puis passe la main a npm ("npm exec"). NPX.PAS fait
  exactement la meme chose : il traduit ses arguments avec les memes regles
  que npx-cli.js, puis lance NPM.EXE avec "exec ..." et rend son code de
  sortie. Tout le travail (recherche du paquet dans node_modules/.bin,
  installation dans le cache _npx, lancement du binaire par NODE.EXE) est
  donc fait par NPM.EXE, comme dans Node.js ; npx et "npm exec" se
  comportent a l'identique.

  Regles de traduction (identiques a npx-cli.js) :
    - les arguments sont parcourus jusqu'a "--" ou au premier argument
      positionnel, devant lequel on insere "--" (la suite appartient a la
      commande lancee : "npx cowsay -f tux salut" passe "-f" a cowsay) ;
    - -p X       -> --package X       (--package=X aussi) ;
    - --shell X  -> --script-shell X ;
    - --no-install -> --yes=false ;
    - les abreviations de npm sont developpees (-y -> --yes, -c -> --call,
      -q -> --loglevel warn, -h -> --usage, -v -> --version...) ;
    - les options retirees de npx (--always-spawn, --ignore-existing,
      --shell-auto-fallback, --npm, --node-arg, -n) affichent
      "npx: the --X argument has been removed." sur la sortie d'erreur et
      sont enlevees (avec leur valeur) ; puis "See `npm help exec` for more
      information" ;
    - une option qui n'est pas un interrupteur prend l'argument suivant
      comme valeur si elle est connue pour en prendre une, ou si cet
      argument ne commence pas par "-".

  Ajouts de Zero Node.js (absents du npx d'origine) :
    --zero-version  affiche la version de Zero Node.js et le message de
                    compatibilite ;
    ZERO_NPM        variable d'environnement : chemin de NPM.EXE a utiliser.
  "npx --help" affiche en plus, en tete, le message de compatibilite.

  Recherche de NPM.EXE : variable ZERO_NPM, puis le repertoire de NPX.EXE,
  puis le PATH. Sous Linux (essais avec Free Pascal), le programme "npm"
  place a cote de npx, puis celui du PATH ; npx y est remplace par npm
  (execve), comme le vrai npx qui s'execute dans le meme processus.

  Limite d'OS2-Zero : la ligne de commande d'un processus (CreateProcessA du
  noyau) tient en 255 caracteres ; une ligne plus longue est refusee avec un
  message clair plutot que tronquee en silence.

  Se compile avec OS2PC (-COS2) et avec Free Pascal sous Linux
  (fpc -Mobjfpc NPX.PAS) pour les essais.
}

Program NPX;

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-,Q-}

{$IFNDEF OS2PC}
Uses BaseUnix, Unix, Strings;
{$ENDIF}

Const
  NPM_VERSION = '10.9.0';
  NODE_VERSION = 'v22.12.0';
  ZERO_VERSION = '1.0';
{$IFDEF OS2PC}
  IS_OS2 = True;
{$ELSE}
  IS_OS2 = False;
{$ENDIF}

Type
  TStrArr = Array Of AnsiString;

{$IFDEF OS2PC}
Function KGetStdHandle(N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetStdHandle';
Function KWriteFile(H, Buf, N, PWritten, Ovl : LongInt) : LongInt; External 'DOSCALLS' Name 'WriteFile';
Function KGetFileAttributes(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileAttributesA';
Function KCreateProcess(App, Cmd, PAttr, TAttr, Inherit, Flags, Env, Dir, SInfo, PInfo : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateProcessA';
Function KWaitForSingleObject(H, Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'WaitForSingleObject';
Function KGetExitCodeProcess(H, PCode : LongInt) : LongInt; External 'DOSCALLS' Name 'GetExitCodeProcess';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KGetEnvironmentVariable(PName, Buf, Size : LongInt) : LongInt; External 'DOSCALLS' Name 'GetEnvironmentVariableA';
Function KGetCommandLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
Function KGetModuleFileName(H, Buf, N : LongInt) : LongInt; External 'DOSCALLS' Name 'GetModuleFileNameA';
{$ENDIF}

Var
  ZBuf : Array[0..1023] Of Char;
  ZBuf2 : Array[0..1023] Of Char;

{ ---- chaines et sorties ---- }

{ copie ASCIIZ dans le tampon 1 (ou 2) ; rend son adresse 32 bits }
Function ZStr(Const S : AnsiString; Second : Boolean) : PtrInt;
Var K, N : LongInt; P : PChar;
Begin
  If Second Then P := @ZBuf2[0] Else P := @ZBuf[0];
  N := Length(S);
  If N > 1023 Then N := 1023;
  For K := 1 To N Do P[K - 1] := S[K];
  P[N] := #0;
  Result := PtrInt(P);
End;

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

{ texte en page de code 850 -> UTF-8 sous Linux (OS2-Zero : tel quel) }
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
      130 : Result := Result + #195#169;
      138 : Result := Result + #195#168;
      136 : Result := Result + #195#170;
      133 : Result := Result + #195#160;
      135 : Result := Result + #195#167;
      147 : Result := Result + #195#180;
      139 : Result := Result + #195#175;
      Else Result := Result + S[K];
    End;
End;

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

Procedure OutLn(Const S : AnsiString);
Begin
  If IS_OS2 Then OutRaw(1, S + #13#10) Else OutRaw(1, S + #10);
End;

Procedure ErrLn(Const S : AnsiString);
Begin
  If IS_OS2 Then OutRaw(2, S + #13#10) Else OutRaw(2, S + #10);
End;

Procedure AddStr(Var A : TStrArr; Const S : AnsiString);
Begin
  SetLength(A, Length(A) + 1);
  A[High(A)] := S;
End;

{ insere S a la position K (0 = debut) }
Procedure InsStr(Var A : TStrArr; K : LongInt; Const S : AnsiString);
Var J : LongInt;
Begin
  SetLength(A, Length(A) + 1);
  For J := High(A) DownTo K + 1 Do A[J] := A[J - 1];
  A[K] := S;
End;

{ retire l'element K }
Procedure DelStr(Var A : TStrArr; K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K > High(A)) Then Exit;
  For J := K To High(A) - 1 Do A[J] := A[J + 1];
  SetLength(A, Length(A) - 1);
End;

Function InList(Const S, L : AnsiString) : Boolean;
Begin
  Result := Pos(' ' + S + ' ', ' ' + L + ' ') > 0;
End;

{ ---- systeme ---- }

Function GetEnvVar(Const Name : AnsiString) : AnsiString;
{$IFDEF OS2PC}
Var Buf : Array[0..1023] Of Char; N : LongInt;
{$ENDIF}
Begin
  Result := '';
{$IFDEF OS2PC}
  Buf[0] := #0;
  N := KGetEnvironmentVariable(ZStr(Name, False), LongInt(@Buf[0]), 1000);
  If (N > 0) And (N < 1000) Then Result := FromZ(LongInt(@Buf[0]));
{$ELSE}
  Result := fpGetEnv(Name);
{$ENDIF}
End;

Function FileExists(Const Path : AnsiString) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
{$ELSE}
Var St : Stat;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  A := KGetFileAttributes(ZStr(Path, False));
  Result := (A <> -1) And ((A And $10) = 0);
{$ELSE}
  Result := (fpStat(Path, St) = 0) And fpS_ISREG(St.st_mode);
{$ENDIF}
End;

Function ExePath : AnsiString;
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

Function DirOf(Const P : AnsiString) : AnsiString;
Var K : LongInt;
Begin
  Result := '';
  For K := Length(P) DownTo 1 Do
    If (P[K] = '\') Or (P[K] = '/') Or (P[K] = ':') Then
    Begin
      Result := Copy(P, 1, K);
      Exit;
    End;
End;

{ cherche Name dans le PATH }
Function InPath(Const Name : AnsiString) : AnsiString;
Var P, D : AnsiString; K : LongInt; Sep : Char;
Begin
  Result := '';
  P := GetEnvVar('PATH');
  If IS_OS2 Then Sep := ';' Else Sep := ':';
  P := P + Sep;
  While P <> '' Do
  Begin
    K := Pos(Sep, P);
    D := Copy(P, 1, K - 1);
    Delete(P, 1, K);
    If D = '' Then Continue;
    If (D[Length(D)] <> '/') And (D[Length(D)] <> '\') Then
    Begin
      If IS_OS2 Then D := D + '\' Else D := D + '/';
    End;
    If FileExists(D + Name) Then
    Begin
      Result := D + Name;
      Exit;
    End;
  End;
End;

{ chemin de NPM.EXE (vide : introuvable) }
Function FindNpm : AnsiString;
Var N : AnsiString;
Begin
  Result := GetEnvVar('ZERO_NPM');
  If (Result <> '') And FileExists(Result) Then Exit;
  If IS_OS2 Then N := 'NPM.EXE' Else N := 'npm';
  Result := DirOf(ExePath) + N;
  If FileExists(Result) Then Exit;
  Result := InPath(N);
End;

{ arguments de la ligne de commande }
Function ProgramArgs : TStrArr;
Var K : LongInt;
{$IFDEF OS2PC}
    L, Cur : AnsiString; InQ, Have : Boolean;
{$ENDIF}
Begin
  SetLength(Result, 0);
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
      If Have Then AddStr(Result, Cur);
      Cur := ''; Have := False;
    End
    Else
    Begin
      Cur := Cur + L[K]; Have := True;
    End;
    Inc(K);
  End;
  If Have Then AddStr(Result, Cur);
{$ELSE}
  For K := 1 To ParamCount Do AddStr(Result, ParamStr(K));
{$ENDIF}
End;

{ argument pour une ligne de commande d'OS2-Zero (lue par le ProgramArgs de
  NPM.EXE : guillemets, \" pour un guillemet) }
Function QuoteArg(Const S : AnsiString) : AnsiString;
Var K : LongInt; Need : Boolean;
Begin
  Need := S = '';
  For K := 1 To Length(S) Do
    If S[K] In [' ', #9, '"', '&', '|', '<', '>'] Then Need := True;
  If Not Need Then
  Begin
    Result := S;
    Exit;
  End;
  Result := '"';
  For K := 1 To Length(S) Do
    If S[K] = '"' Then Result := Result + '\"'
    Else Result := Result + S[K];
  Result := Result + '"';
End;

{ lance Prog avec Args ; rend le code de sortie (sous Linux, ne revient
  pas : npx est remplace par npm) }
Function RunNpm(Const Prog : AnsiString; Const Args : TStrArr) : LongInt;
Var K : LongInt;
{$IFDEF OS2PC}
    Line : AnsiString; PInfo : Array[0..3] Of LongInt;
    SInfo : Array[0..16] Of LongInt; Code : LongInt;
{$ELSE}
    Av : PPChar;
{$ENDIF}
Begin
  Result := 1;
{$IFDEF OS2PC}
  Line := QuoteArg(Prog);
  For K := 0 To High(Args) Do Line := Line + ' ' + QuoteArg(Args[K]);
  If Length(Line) > 255 Then
  Begin
    ErrLn(Fr('npx: ligne de commande trop longue pour OS2-Zero (255 caract'#138'res au plus).'));
    Exit;
  End;
  FillChar(PInfo, SizeOf(PInfo), 0);
  FillChar(SInfo, SizeOf(SInfo), 0);
  SInfo[0] := 68;
  If KCreateProcess(0, ZStr(Line, False), 0, 0, 1, 0, 0, 0, LongInt(@SInfo[0]), LongInt(@PInfo[0])) = 0 Then
  Begin
    ErrLn('npx: ' + Prog + Fr(' : impossible de lancer ce programme.'));
    Exit;
  End;
  KWaitForSingleObject(PInfo[0], -1);
  Code := 0;
  KGetExitCodeProcess(PInfo[0], LongInt(@Code));
  KCloseHandle(PInfo[0]);
  Result := Code;
{$ELSE}
  GetMem(Av, (Length(Args) + 2) * SizeOf(PChar));
  Av[0] := StrNew(PChar(Prog));
  For K := 0 To High(Args) Do Av[K + 1] := StrNew(PChar(Args[K]));
  Av[Length(Args) + 1] := Nil;
  fpExecve(PChar(Prog), Av, EnvP);
  ErrLn('npx: ' + Prog + Fr(' : impossible de lancer ce programme.'));
  Result := 127;
{$ENDIF}
End;

{ ---- messages ---- }

Procedure CompatMessage;
Begin
  OutLn(Fr('Zero Node.js ' + ZERO_VERSION + ' pour OS2-Zero - compatible Node.js ' + NODE_VERSION + ' (npm ' + NPM_VERSION + ')'));
  OutLn(Fr('Ce npx est compatible avec celui de Node.js : il traduit ses'));
  OutLn(Fr('arguments comme l''original et les confie '#133' "npm exec". Il peut'));
  OutLn(Fr('comporter quelques ajouts ou diff'#130'rences par rapport '#133' l''original'));
  OutLn(Fr('(marqu'#130's "(Zero Node.js)"). Ajouts (Zero Node.js) : --zero-version ;'));
  OutLn(Fr('variable ZERO_NPM (chemin de NPM.EXE).'));
End;

{ ---- traduction des arguments (npx-cli.js) ---- }

Const
  REMOVED_SWITCHES = 'always-spawn ignore-existing shell-auto-fallback';
  REMOVED_OPTS = 'npm node-arg n';
  { options booleennes de npm 10 (definitions de @npmcli/config) }
  NPM_SWITCHES1 = 'all allow-same-version audit bin-links browser color commit-hooks description dev diff-ignore-all-space diff-name-only diff-no-prefix';
  NPM_SWITCHES1B = 'diff-text dry-run engine-strict expect-results force foreground-scripts format-package-lock fund git-tag-version global global-style if-present';
  NPM_SWITCHES2 = 'ignore-scripts include-staged include-workspace-root install-links json legacy-bundling legacy-peer-deps link long offline';
  NPM_SWITCHES2B = 'omit-lockfile-registry-resolved optional package-lock package-lock-only parseable prefer-dedupe prefer-offline prefer-online production progress';
  NPM_SWITCHES3 = 'provenance read-only rebuild-bundle save save-bundle save-dev save-exact save-optional save-peer save-prod shrinkwrap sign-git-commit';
  NPM_SWITCHES3B = 'sign-git-tag strict-peer-deps strict-ssl timing unicode update-notifier usage version versions workspaces workspaces-update yes';
  NPX_SWITCHES = 'no-install quiet q version v help h zero-version';
  NPX_OPTS = 'package p cache userconfig call c shell npm node-arg n';

Function IsRemoved(Const K : AnsiString) : Boolean;
Begin
  Result := InList(K, REMOVED_SWITCHES) Or InList(K, REMOVED_OPTS);
End;

Function IsSwitch(Const K : AnsiString) : Boolean;
Begin
  { listes en deux morceaux : OS2PC limite une constante chaine a 255
    caracteres }
  Result := InList(K, REMOVED_SWITCHES) Or InList(K, NPM_SWITCHES1) Or InList(K, NPM_SWITCHES1B) Or
    InList(K, NPM_SWITCHES2) Or InList(K, NPM_SWITCHES2B) Or InList(K, NPM_SWITCHES3) Or
    InList(K, NPM_SWITCHES3B) Or InList(K, NPX_SWITCHES);
End;

{ abreviations de npm : rend la liste developpee (vide : aucune) }
Function Shorthand(Const K : AnsiString) : TStrArr;
Var S : AnsiString; P : LongInt;
Begin
  SetLength(Result, 0);
  S := '';
  If K = 'enjoy-by' Then S := '--before'
  Else If K = 'd' Then S := '--loglevel info'
  Else If K = 'dd' Then S := '--loglevel verbose'
  Else If K = 'ddd' Then S := '--loglevel silly'
  Else If (K = 'quiet') Or (K = 'q') Then S := '--loglevel warn'
  Else If (K = 's') Or (K = 'silent') Then S := '--loglevel silent'
  Else If K = 'verbose' Then S := '--loglevel verbose'
  Else If K = 'desc' Then S := '--description'
  Else If (K = 'help') Or (K = '?') Or (K = 'H') Or (K = 'h') Then S := '--usage'
  Else If K = 'local' Then S := '--no-global'
  Else If (K = 'n') Or (K = 'no') Then S := '--no-yes'
  Else If K = 'porcelain' Then S := '--parseable'
  Else If K = 'readonly' Then S := '--read-only'
  Else If K = 'reg' Then S := '--registry'
  Else If K = 'iwr' Then S := '--include-workspace-root'
  Else If K = 'a' Then S := '--all'
  Else If K = 'c' Then S := '--call'
  Else If K = 'f' Then S := '--force'
  Else If K = 'g' Then S := '--global'
  Else If K = 'L' Then S := '--location'
  Else If K = 'l' Then S := '--long'
  Else If K = 'm' Then S := '--message'
  Else If K = 'p' Then S := '--parseable'
  Else If K = 'C' Then S := '--prefix'
  Else If K = 'S' Then S := '--save'
  Else If K = 'B' Then S := '--save-bundle'
  Else If K = 'D' Then S := '--save-dev'
  Else If K = 'E' Then S := '--save-exact'
  Else If K = 'O' Then S := '--save-optional'
  Else If K = 'P' Then S := '--save-prod'
  Else If K = 'v' Then S := '--version'
  Else If K = 'w' Then S := '--workspace'
  Else If K = 'ws' Then S := '--workspaces'
  Else If K = 'y' Then S := '--yes';
  While S <> '' Do
  Begin
    P := Pos(' ', S);
    If P = 0 Then
    Begin
      AddStr(Result, S);
      S := '';
    End
    Else
    Begin
      AddStr(Result, Copy(S, 1, P - 1));
      Delete(S, 1, P);
    End;
  End;
End;

Var
  A, Sh : TStrArr;
  I, J, P, Code : LongInt;
  Arg, Key, Rest, Npm : AnsiString;
  HasV, SawRemoved, WantHelp, WantZero, NextDash : Boolean;

Begin
  { A[0] = "exec", puis les arguments de npx (npx-cli.js : argv[2]) }
  SetLength(A, 0);
  AddStr(A, 'exec');
  Sh := ProgramArgs;
  For I := 0 To High(Sh) Do AddStr(A, Sh[I]);
  SawRemoved := False;
  WantHelp := False;
  WantZero := False;
  I := 1;
  While I <= High(A) Do
  Begin
    Arg := A[I];
    If Arg = '--' Then Break;
    If (Arg <> '') And (Arg[1] = '-') Then
    Begin
      { cle = partie avant le premier "=", tirets de tete enleves }
      J := 1;
      While (J <= Length(Arg)) And (Arg[J] = '-') Do Inc(J);
      Key := Copy(Arg, J, Length(Arg));
      P := Pos('=', Key);
      HasV := P > 0;
      If HasV Then
      Begin
        Rest := Copy(Key, P + 1, Length(Key));
        Key := Copy(Key, 1, P - 1);
      End
      Else Rest := '';
      If Key = 'p' Then
      Begin
        If HasV Then A[I] := '--package=' + Rest Else A[I] := '--package';
      End
      Else If Key = 'shell' Then
      Begin
        If HasV Then A[I] := '--script-shell=' + Rest Else A[I] := '--script-shell';
      End
      Else If Key = 'no-install' Then A[I] := '--yes=false'
      Else If Not IsRemoved(Key) Then
      Begin
        Sh := Shorthand(Key);
        If Length(Sh) > 0 Then
        Begin
          If HasV Then AddStr(Sh, Rest);
          DelStr(A, I);
          For J := 0 To High(Sh) Do InsStr(A, I + J, Sh[J]);
          Continue;
        End;
      End;
      If Key = 'usage' Then WantHelp := True;
      If Key = 'zero-version' Then WantZero := True;
      If IsRemoved(Key) Then
      Begin
        ErrLn('npx: the --' + Key + ' argument has been removed.');
        SawRemoved := True;
        DelStr(A, I);
        Dec(I);
      End;
      If I + 1 <= High(A) Then NextDash := (A[I + 1] <> '') And (A[I + 1][1] = '-')
      Else NextDash := False;
      If Not HasV And Not IsSwitch(Key) And (InList(Key, NPX_OPTS) Or Not NextDash) Then
      Begin
        If IsRemoved(Key) Then DelStr(A, I + 1)
        Else Inc(I);
      End;
    End
    Else
    Begin
      { premier argument positionnel : "--" devant, et c'est fini }
      InsStr(A, I, '--');
      Break;
    End;
    Inc(I);
  End;
  If SawRemoved Then ErrLn('See `npm help exec` for more information');

  { ajouts de Zero Node.js }
  If WantZero Then
  Begin
    OutLn(Fr('Zero Node.js ' + ZERO_VERSION + ' pour OS2-Zero - compatible Node.js ' + NODE_VERSION + ' (npx ' + NPM_VERSION + ')'));
    OutLn(Fr('Ce npx est compatible avec celui de Node.js : un projet Node.js'));
    OutLn(Fr('s''utilise sans changement. Il peut toutefois comporter quelques'));
    OutLn(Fr('ajouts ou diff'#130'rences par rapport '#133' l''original.'));
    Halt(0);
  End;
  If WantHelp Then
  Begin
    CompatMessage;
    OutLn('');
  End;

  Npm := FindNpm;
  If Npm = '' Then
  Begin
    If IS_OS2 Then ErrLn(Fr('npx: NPM.EXE introuvable (r'#130'pertoire de NPX.EXE, PATH ou variable ZERO_NPM).'))
    Else ErrLn(Fr('npx: npm introuvable (r'#130'pertoire de npx, PATH ou variable ZERO_NPM).'));
    Halt(1);
  End;
  Code := RunNpm(Npm, A);
  Halt(Code);
End.
